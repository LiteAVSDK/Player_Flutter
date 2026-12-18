/*
 * Copyright (c) 2026 Tencent. All rights reserved.
 *
 * Live player wrapper FTXLivePlayer.
 *
 * Bridges non-render methods (startPlay/stopPlay/pause/resume/...) and maps
 * V2TXLivePlayerObserver callbacks to Dart events. Render (setPlayerView) binds the
 * Flutter texture surfaceId via V2TXLivePlayer.setRenderView — pending real-device
 * verification (SDK docs describe an XComponent id; the so also links
 * OH_NativeWindow_CreateNativeWindowFromSurfaceId, so a surfaceId may be accepted).
 */

import { BinaryMessenger, TextureRegistry } from '@ohos/flutter_ohos';
import { common } from '@kit.AbilityKit';
import {
  createV2TXLivePlayer,
  releaseV2TXLivePlayer,
  V2TXLivePlayer,
  V2TXLivePlayerObserver,
  V2TXLivePlayerStatistics,
  V2TXLiveFillMode,
} from '@tencentcloud/liteavsdk_professional';
import { FTXBasePlayer } from './FTXBasePlayer';
import { FTXLog } from '../common/FTXLog';
import { FTXEvent } from '../common/FTXEvent';
import { FtxTextureRegistry } from '../common/FtxTextureRegistry';
import {
  TXFlutterLivePlayerApi,
  TXFlutterLivePlayerApiSetup,
  TXLivePlayerFlutterAPICaller,
} from '../messages/FtxApiLive';
import {
  BoolPlayerMsg, StringPlayerMsg, IntPlayerMsg, PlayerMsg,
  PipParamsPlayerMsg, FTXLivePlayConfigPlayerMsg, IntMsg, BoolMsg, ListMsg,
} from '../messages/FtxMessages';

const TAG = 'FTXLivePlayer';

export class FTXLivePlayer implements FTXBasePlayer, TXFlutterLivePlayerApi {
  private readonly playerId: number;
  private readonly messenger: BinaryMessenger;
  private readonly flutterApi: TXLivePlayerFlutterAPICaller;
  private readonly player: V2TXLivePlayer;
  private readonly textureRegistry: TextureRegistry;
  private renderMode: number = FTXEvent.RENDER_MODE_ADJUST_RESOLUTION;
  private videoWidth: number = 0;
  private videoHeight: number = 0;
  private volume: number = 100;
  private muted: boolean = false;
  private lastPlayEvent: number = 0;
  /** The textureId bound by setPlayerView (used to update the texture size on resolution change). */
  private boundTextureId: number = -1;
  /** Whether the player was already stopped because its render texture is being destroyed. */
  private renderStopped: boolean = false;

  constructor(messenger: BinaryMessenger, playerId: number, _onlyAudio: boolean, textureRegistry: TextureRegistry) {
    this.playerId = playerId;
    this.messenger = messenger;
    this.textureRegistry = textureRegistry;
    this.flutterApi = new TXLivePlayerFlutterAPICaller(messenger, playerId.toString());

    const ctx = getContext() as common.Context;
    this.player = createV2TXLivePlayer(ctx);
    this.player.setObserver(this.buildObserver());
    try {
      // 与官方 tencent_rtc_sdk Flutter 直播实现一致：声明 Flutter 框架，SDK 内部走 Flutter 渲染适配路径
      this.player.setProperty('setFramework', JSON.stringify({ component: 1, framework: 23 }));
    } catch (e) {
      FTXLog.w(TAG, `setFramework failed: ${(e as Error).message}`);
    }

    TXFlutterLivePlayerApiSetup.setUp(messenger, this, playerId.toString());
    FTXLog.i(TAG, `created playerId=${playerId}`);
  }

  private buildObserver(): V2TXLivePlayerObserver {
    return {
      onError: (_p: V2TXLivePlayer, code: number, msg: string, _extra: ESObject) => {
        this.notifyPlayerEvent(code, msg);
      },
      onWarning: (_p: V2TXLivePlayer, code: number, msg: string, _extra: ESObject) => {
        this.notifyPlayerEvent(code, msg);
      },
      onVideoResolutionChanged: (_p: V2TXLivePlayer, width: number, height: number) => {
        this.handleVideoResolution(width, height);
      },
      onConnected: (_p: V2TXLivePlayer, _extra: ESObject) => {
        this.notifyPlayerEvent(FTXEvent.PLAY_EVT_CONNECT_SUCC, '');
      },
      onVideoPlaying: (_p: V2TXLivePlayer, firstPlay: boolean, _extra: ESObject) => {
        if (this.lastPlayEvent === FTXEvent.PLAY_EVT_PLAY_LOADING) {
          this.notifyPlayerEvent(FTXEvent.PLAY_EVT_VOD_LOADING_END, '');
        }
        this.notifyPlayerEvent(FTXEvent.PLAY_EVT_PLAY_BEGIN, '');
        if (firstPlay) {
          this.notifyPlayerEvent(FTXEvent.PLAY_EVT_RCV_FIRST_I_FRAME, '');
        }
      },
      onAudioPlaying: (_p: V2TXLivePlayer, _firstPlay: boolean, _extra: ESObject) => {
        this.notifyPlayerEvent(FTXEvent.PLAY_EVT_RCV_FIRST_AUDIO_FRAME, '');
      },
      onVideoLoading: (_p: V2TXLivePlayer, _extra: ESObject) => {
        this.notifyPlayerEvent(FTXEvent.PLAY_EVT_PLAY_LOADING, '');
      },
      onAudioLoading: (_p: V2TXLivePlayer, _extra: ESObject) => {
        this.notifyPlayerEvent(FTXEvent.PLAY_EVT_PLAY_LOADING, '');
      },
      onStatisticsUpdate: (_p: V2TXLivePlayer, statistics: V2TXLivePlayerStatistics) => {
        // 兜底：SDK 的 onVideoResolutionChanged 在 OHOS 上可能不回调（或仅回调一次），
        // 从统计数据里同步一次视频宽高并补发 CHANGE_RESOLUTION，保证 Dart 侧能拿到尺寸做平铺适配。
        this.handleVideoResolution(statistics.width, statistics.height);
        this.notifyNetEvent(statistics);
      },
      onReceiveSeiMessage: (_p: V2TXLivePlayer, payloadType: number, data: ArrayBuffer) => {
        const m = new Map<string, Object | null>();
        m.set(FTXEvent.EVT_KEY_PLAYER_EVENT, FTXEvent.PLAY_EVT_GET_MESSAGE);
        m.set(FTXEvent.EVT_KEY_GET_MSG, data);
        m.set(FTXEvent.EVT_KEY_GET_MSG_TYPE, payloadType);
        this.flutterApi.onPlayerEvent(m);
      },
      onStreamSwitched: (_p: V2TXLivePlayer, _url: string, code: number) => {
        if (code === 0) {
          this.notifyPlayerEvent(FTXEvent.PLAY_EVT_STREAM_SWITCH_SUCC, 'Switch stream success.');
        } else {
          this.notifyPlayerEvent(FTXEvent.PLAY_ERR_STREAM_SWITCH_FAIL, 'Switch stream failed.');
        }
      },
    };
  }

  private notifyPlayerEvent(code: number, msg: string): void {
    this.lastPlayEvent = code;
    const m = new Map<string, Object | null>();
    m.set(FTXEvent.EVT_KEY_PLAYER_EVENT, code);
    m.set(FTXEvent.EVT_KEY_DESCRIPTION, msg);
    this.flutterApi.onPlayerEvent(m);
  }

  private handleVideoResolution(width: number, height: number): void {
    if (width <= 0 || height <= 0 || (this.videoWidth === width && this.videoHeight === height)) {
      return;
    }
    this.videoWidth = width;
    this.videoHeight = height;
    // Keep the Flutter texture buffer in sync with the video size, same as VOD.
    if (this.boundTextureId >= 0) {
      try {
        this.textureRegistry.setTextureBufferSize(this.boundTextureId, width, height);
      } catch (e) {
        FTXLog.w(TAG, `setTextureBufferSize failed: ${(e as Error).message}`);
      }
    }
    const m = new Map<string, Object | null>();
    m.set(FTXEvent.EVT_KEY_PLAYER_EVENT, FTXEvent.PLAY_EVT_CHANGE_RESOLUTION);
    m.set(FTXEvent.EVT_KEY_PLAYER_WIDTH, width);
    m.set(FTXEvent.EVT_KEY_PLAYER_HEIGHT, height);
    m.set(FTXEvent.EVT_KEY_PARAM1, width);
    m.set(FTXEvent.EVT_KEY_PARAM2, height);
    this.flutterApi.onPlayerEvent(m);
  }

  private notifyNetEvent(statistics: V2TXLivePlayerStatistics): void {
    const m = new Map<string, Object | null>();
    m.set('NET_STATUS_VIDEO_WIDTH', statistics.width);
    m.set('NET_STATUS_VIDEO_HEIGHT', statistics.height);
    m.set('NET_STATUS_VIDEO_FPS', statistics.fps);
    m.set('NET_STATUS_VIDEO_BITRATE', statistics.videoBitrate);
    m.set('NET_STATUS_AUDIO_BITRATE', statistics.audioBitrate);
    m.set('NET_STATUS_NET_SPEED', statistics.netSpeed);
    m.set('NET_STATUS_RTT', statistics.rtt);
    this.flutterApi.onNetEvent(m);
  }

  getPlayerId(): number {
    return this.playerId;
  }

  destroy(): void {
    FTXLog.i(TAG, `destroy playerId=${this.playerId}`);
    try {
      if (!this.renderStopped) {
        this.player.stopPlay();
      }
    } catch (e) {
      FTXLog.w(TAG, `destroy stopPlay ignored: ${(e as Error).message}`);
    }
    this.boundTextureId = -1;
    releaseV2TXLivePlayer(this.player);
    TXFlutterLivePlayerApiSetup.setUp(this.messenger, null, this.playerId.toString());
  }

  // ===== TXFlutterLivePlayerApi =====

  initialize(_onlyAudio: BoolPlayerMsg): IntMsg {
    const m = new IntMsg();
    m.value = 0;
    return m;
  }

  startLivePlay(playerMsg: StringPlayerMsg): BoolMsg {
    const url = playerMsg.value ?? '';
    const m = new BoolMsg();
    if (url.length === 0) {
      m.value = false;
      return m;
    }
    m.value = this.player.startPlay(url) === 0;
    this.renderStopped = false;
    return m;
  }

  stop(_isNeedClear: BoolPlayerMsg): BoolMsg {
    const m = new BoolMsg();
    m.value = this.player.stopPlay() === 0;
    return m;
  }

  isPlaying(_playerMsg: PlayerMsg): BoolMsg {
    const m = new BoolMsg();
    m.value = this.player.isPlaying() === 1;
    return m;
  }

  pause(_playerMsg: PlayerMsg): void {
    this.player.pauseAudio();
    this.player.pauseVideo();
  }

  resume(_playerMsg: PlayerMsg): void {
    this.player.resumeAudio();
    this.player.resumeVideo();
  }

  setLiveMode(_mode: IntPlayerMsg): void {
    // Live mode is auto-detected from the startPlay url protocol, no explicit setter needed.
    FTXLog.d(TAG, 'setLiveMode ignored (mode auto-detected by url)');
  }

  setVolume(volume: IntPlayerMsg): void {
    this.volume = volume.value ?? 100;
    if (!this.muted) {
      this.player.setPlayoutVolume(this.volume);
    }
  }

  setMute(mute: BoolPlayerMsg): void {
    this.muted = mute.value ?? false;
    this.player.setPlayoutVolume(this.muted ? 0 : this.volume);
  }

  switchStream(url: StringPlayerMsg): IntMsg {
    const m = new IntMsg();
    m.value = this.player.switchStream(url.value ?? '');
    return m;
  }

  setAppID(_appId: StringPlayerMsg): void {
    // appId is VOD-only, ignored for live.
    FTXLog.d(TAG, 'setAppID ignored');
  }

  setConfig(_config: FTXLivePlayConfigPlayerMsg): void {
    // Stage 1: live play config is mostly not applicable to V2TXLivePlayer; ignore for now.
    FTXLog.d(TAG, 'setConfig ignored (partial support)');
  }

  enableHardwareDecode(_enable: BoolPlayerMsg): BoolMsg {
    // V2TXLivePlayer uses hardware decoding by default with no toggle API.
    const m = new BoolMsg();
    m.value = true;
    return m;
  }

  enterPictureInPictureMode(_pipParamsMsg: PipParamsPlayerMsg): IntMsg {
    const m = new IntMsg();
    m.value = FTXEvent.ERROR_PIP_FEATURE_NOT_SUPPORT;
    return m;
  }

  exitPictureInPictureMode(_playerMsg: PlayerMsg): void {}

  enableReceiveSeiMessage(_playerMsg: PlayerMsg, isEnabled: boolean, payloadType: number): number {
    return this.player.enableReceiveSeiMessage(isEnabled, payloadType);
  }

  showDebugView(_playerMsg: PlayerMsg, isShow: boolean): void {
    this.player.showDebugView(isShow);
  }

  setProperty(_playerMsg: PlayerMsg, key: string, value: Object | null): number {
    if (value === null) {
      return -1;
    }
    try {
      const ret = this.player.setProperty(key, value);
      FTXLog.i(TAG, `setProperty key=${key} ret=${ret}`);
      return ret;
    } catch (e) {
      FTXLog.w(TAG, `setProperty failed key=${key}: ${(e as Error).message}`);
      return -1;
    }
  }

  getSupportedBitrate(_playerMsg: PlayerMsg): ListMsg {
    // V2TXLivePlayer has no API to list supported bitrates.
    const m = new ListMsg();
    m.value = new Array<Object | null>();
    return m;
  }

  setCacheParams(_playerMsg: PlayerMsg, minTime: number, maxTime: number): number {
    return this.player.setCacheParams(minTime, maxTime);
  }

  enablePictureInPicture(_msg: BoolPlayerMsg): IntMsg {
    const m = new IntMsg();
    m.value = FTXEvent.ERROR_PIP_FEATURE_NOT_SUPPORT;
    return m;
  }

  setPlayerView(renderViewId: number): void {
    // OHOS: renderViewId is the textureId. V2TXLivePlayer.setRenderView 只认 XComponent id，
    // 对共享纹理 surfaceId 不生效（渲染器拿不到 native window）；这里改用 SDK 的 OHOS 私有属性
    // setOHOSSurface 传入 Flutter 外接纹理的 surfaceId（与 tencent_rtc_sdk 鸿蒙实现一致）。
    const surfaceId = FtxTextureRegistry.getSurfaceId(renderViewId);
    if (surfaceId === null) {
      FTXLog.e(TAG, `setPlayerView: surfaceId not found for textureId=${renderViewId}`);
      return;
    }
    this.boundTextureId = renderViewId;
    try {
      const params = `{"surfaceId":${Number(surfaceId)}}`;
      const ret = this.player.setProperty('setOHOSSurface', params);
      FTXLog.i(TAG, `setPlayerView playerId=${this.playerId} textureId=${renderViewId} surfaceId=${surfaceId} setOHOSSurface ret=${ret}`);
    } catch (e) {
      FTXLog.e(TAG, `setPlayerView setOHOSSurface failed: ${(e as Error).message}`);
    }
  }

  onRenderViewDestroyed(renderViewId: number): boolean {
    if (this.boundTextureId !== renderViewId) {
      return false;
    }
    this.boundTextureId = -1;
    this.renderStopped = true;
    FTXLog.i(TAG, `onRenderViewDestroyed textureId=${renderViewId}, stopPlay`);
    try {
      this.player.stopPlay();
    } catch (e) {
      FTXLog.w(TAG, `onRenderViewDestroyed stopPlay ignored: ${(e as Error).message}`);
    }
    return true;
  }

  setRenderMode(renderMode: number): void {
    if (this.renderMode === renderMode) {
      return;
    }
    this.renderMode = renderMode;
    if (renderMode === FTXEvent.RENDER_MODE_FULL_FILL_CONTAINER) {
      this.player.setRenderFillMode(V2TXLiveFillMode.V2TXLiveFillModeFill);
    } else {
      this.player.setRenderFillMode(V2TXLiveFillMode.V2TXLiveFillModeFit);
    }
  }

  startLocalRecording(_localRecordingParams: Map<string, Object | null>): void {
    FTXLog.w(TAG, 'startLocalRecording not implemented yet');
  }

  stopLocalRecording(): void {
    FTXLog.w(TAG, 'stopLocalRecording not implemented yet');
  }

  snapshot(): void {
    FTXLog.w(TAG, 'snapshot not implemented yet');
  }
}
