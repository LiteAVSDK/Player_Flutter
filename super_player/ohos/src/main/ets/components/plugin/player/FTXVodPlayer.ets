/*
 * Copyright (c) 2026 Tencent. All rights reserved.
 *
 * 点播播放器封装 FTXVodPlayer：
 *  - 实现 TXFlutterVodPlayerApi（Dart → 鸿蒙）
 *  - 实现 ITXVodPlayCallback（接 SDK 事件）
 *  - 实现 FTXPlayerRenderHost（与 FTXRenderView 桥接 surface）
 *
 * 事件号与 Dart 端 TXVodPlayEvent.* 对齐，统一在 map 里塞 'event' 字段后透传。
 */

import { BinaryMessenger, TextureRegistry } from '@ohos/flutter_ohos';
import { common } from '@kit.AbilityKit';
import {
  TXVodPlayer,
  TXVodConstants,
  TXVodPlayConfig,
  ITXVodPlayCallback,
  TXVodDef,
} from '@tencentcloud/liteavsdk_professional';
import { FTXBasePlayer } from './FTXBasePlayer';
import { FTXPlayerRenderHost } from './FTXPlayerRenderHost';
import { FTXLog } from '../common/FTXLog';
import { FTXEvent } from '../common/FTXEvent';
import { FtxTextureRegistry } from '../common/FtxTextureRegistry';
import { FTXRenderViewFactory } from '../ui/render/FTXRenderViewFactory';
import { FTXRenderView } from '../ui/render/FTXRenderView';
import {
  TXFlutterVodPlayerApi,
  TXFlutterVodPlayerApiSetup,
  TXVodPlayerFlutterAPICaller,
} from '../messages/FtxApiVod';
import {
  BoolPlayerMsg, StringPlayerMsg, DoublePlayerMsg, IntPlayerMsg, PlayerMsg,
  TXPlayInfoParamsPlayerMsg, TXPlayerDrmMsg, PipParamsPlayerMsg,
  StringListPlayerMsg, SubTitlePlayerMsg, SubTitleRenderModelPlayerMsg,
  StringOptionPlayerMsg, FTXVodPlayConfigPlayerMsg,
  IntMsg, BoolMsg, DoubleMsg, ListMsg, UInt8ListMsg,
} from '../messages/FtxMessages';

const TAG = 'FTXVodPlayer';

export class FTXVodPlayer implements FTXBasePlayer, TXFlutterVodPlayerApi, FTXPlayerRenderHost {
  private readonly playerId: number;
  private readonly messenger: BinaryMessenger;
  private readonly flutterApi: TXVodPlayerFlutterAPICaller;
  private readonly factory: FTXRenderViewFactory;
  private readonly onlyAudio: boolean;
  private readonly player: TXVodPlayer;
  private readonly textureRegistry: TextureRegistry;
  private playConfig: TXVodPlayConfig | null = null;
  private boundView: FTXRenderView | null = null;

  /** The textureId bound by setPlayerView (used to update the texture size on CHANGE_RESOLUTION). */
  private boundTextureId: number = -1;
  /** Whether the player was already stopped because its render texture is being destroyed. */
  private renderStopped: boolean = false;

  // Render host state
  private renderMode: number = FTXEvent.RENDER_MODE_FULL_FILL_CONTAINER;
  private videoWidth: number = 0;
  private videoHeight: number = 0;

  constructor(
    messenger: BinaryMessenger,
    playerId: number,
    onlyAudio: boolean,
    factory: FTXRenderViewFactory,
    textureRegistry: TextureRegistry,
  ) {
    this.playerId = playerId;
    this.messenger = messenger;
    this.onlyAudio = onlyAudio;
    this.factory = factory;
    this.textureRegistry = textureRegistry;
    this.flutterApi = new TXVodPlayerFlutterAPICaller(messenger, playerId.toString());

    const ctx = getContext() as common.Context;
    this.player = new TXVodPlayer(ctx);

    // 注册 SDK 回调
    const cb: ITXVodPlayCallback = {
      onPlayEvent: (_player: TXVodPlayer, event: number, eventData?: Map<string, TXVodDef.ParamType>) => {
        this.handleOnPlayEvent(event, eventData);
      },
      onNetStatus: (_player: TXVodPlayer, statusData: Map<string, TXVodDef.ParamType>) => {
        this.handleOnNetStatus(statusData);
      },
    };
    this.player.setVodPlayCallback(cb);

    TXFlutterVodPlayerApiSetup.setUp(messenger, this, playerId.toString());
    FTXLog.i(TAG, `created playerId=${playerId} onlyAudio=${onlyAudio}`);
  }

  // ===== FTXBasePlayer =====

  getPlayerId(): number {
    return this.playerId;
  }

  destroy(): void {
    FTXLog.i(TAG, `destroy playerId=${this.playerId}`);
    try {
      if (this.boundView !== null) {
        this.boundView.unbindPlayer();
        this.boundView = null;
      }
      if (!this.renderStopped) {
        this.player.stopPlay(true);
      }
    } catch (e) {
      FTXLog.e(TAG, `destroy stopPlay failed: ${(e as Error).message}`);
    }
    this.boundTextureId = -1;
    TXFlutterVodPlayerApiSetup.setUp(this.messenger, null, this.playerId.toString());
  }

  // ===== FTXPlayerRenderHost =====
  // 注：M3 阶段以后，player 已在构造函数里直接绑定到 Flutter Texture（TextureRegistry.registerTexture 拿到的 NativeImage）
  // 不再依赖 PlatformView 的 XComponent surface 通知。这两个方法保留为兼容空实现，
  // 让 FTXRenderView.bindPlayer / unbindPlayer 调用链不抛错；它们的执行不会改变 SDK 渲染目标。

  onSurfaceCreated(_surfaceId: string): void {
    // no-op since 13.3.1-ohos: player binds to Flutter texture directly on creation.
  }

  onSurfaceDestroyed(): void {
    // no-op since 13.3.1-ohos: player binds to Flutter texture directly on creation.
  }

  getRenderMode(): number {
    return this.renderMode;
  }

  getVideoWidth(): number {
    return this.videoWidth;
  }

  getVideoHeight(): number {
    return this.videoHeight;
  }

  // ===== SDK 回调处理 =====

  private handleOnPlayEvent(event: number, eventData?: Map<string, TXVodDef.ParamType>): void {
    const map = new Map<string, Object | null>();
    if (eventData !== undefined && eventData !== null) {
      eventData.forEach((v: TXVodDef.ParamType, k: string) => {
        map.set(k, v as Object);
      });
    }
    map.set(FTXEvent.EVT_KEY_PLAYER_EVENT, event);

    // 处理分辨率/旋转副作用
    if (event === TXVodConstants.VOD_PLAY_EVT_CHANGE_RESOLUTION) {
      // OHOS SDK 在 CHANGE_RESOLUTION 事件里推 EVT_PARAM1/EVT_PARAM2 作为宽/高，
      // 不推 EVT_WIDTH/EVT_HEIGHT；这里同时读两组 key 兼容。
      let w = (map.get(FTXEvent.EVT_KEY_PLAYER_WIDTH) as number | undefined) ?? 0;
      let h = (map.get(FTXEvent.EVT_KEY_PLAYER_HEIGHT) as number | undefined) ?? 0;
      if (w <= 0 || h <= 0) {
        w = (map.get('EVT_PARAM1') as number | undefined) ?? 0;
        h = (map.get('EVT_PARAM2') as number | undefined) ?? 0;
      }
      if (w > 0 && h > 0) {
        this.videoWidth = w;
        this.videoHeight = h;
        // 同时补回 EVT_WIDTH/EVT_HEIGHT key（与 Dart 主线协议对齐，便于上层统一读）
        map.set(FTXEvent.EVT_KEY_PLAYER_WIDTH, w);
        map.set(FTXEvent.EVT_KEY_PLAYER_HEIGHT, h);
        // 同步给 Flutter NativeImage —— 否则 ImageExternalTexture UpdateSurfaceImage
        // 因为 buffer size = 0x0 永远拿不到 SDK push 的帧（log 不停打 "No DlImage available"）。
        try {
          if (this.boundTextureId >= 0) {
            this.textureRegistry.setTextureBufferSize(this.boundTextureId, w, h);
            FTXLog.i(TAG, `setTextureBufferSize textureId=${this.boundTextureId} ${w}x${h}`);
          }
        } catch (e) {
          FTXLog.w(TAG, `setTextureBufferSize failed: ${(e as Error).message}`);
        }
        if (this.boundView !== null) {
          this.boundView.notifyVideoResolutionChanged(w, h);
        }
      }
    }

    // OHOS SDK 偏离主线 key 命名：进度/时长/可播时长只推 EVT_PLAY_*_MS（毫秒）字段，
    // 而 Dart 主线协议同时期待 EVT_PLAY_PROGRESS / EVT_PLAY_DURATION（秒）。
    // 这里做一次向上兼容映射：如果 _MS 字段存在但秒版字段缺失，按 ms/1000 自动补秒版字段。
    // 影响事件：PLAY_EVT_PLAY_PROGRESS(2005)、PLAY_EVT_VOD_LOADING_END(2014)、PLAY_EVT_VOD_PLAY_PREPARED(2013) 等。
    this.fillSecondsCompat(map, 'EVT_PLAY_PROGRESS_MS', 'EVT_PLAY_PROGRESS');
    this.fillSecondsCompat(map, 'EVT_PLAY_DURATION_MS', 'EVT_PLAY_DURATION');
    this.fillSecondsCompat(map, 'EVT_PLAYABLE_DURATION_MS', 'EVT_PLAYABLE_DURATION');

    this.flutterApi.onPlayerEvent(map);
  }

  /** 把 ms 字段按 /1000 转秒补到 secKey；secKey 已存在则不覆盖。 */
  private fillSecondsCompat(map: Map<string, Object | null>, msKey: string, secKey: string): void {
    if (map.has(secKey)) {
      return;
    }
    const v = map.get(msKey);
    if (typeof v === 'number') {
      map.set(secKey, v / 1000);
    }
  }

  private handleOnNetStatus(statusData: Map<string, TXVodDef.ParamType>): void {
    const map = new Map<string, Object | null>();
    statusData.forEach((v: TXVodDef.ParamType, k: string) => {
      map.set(k, v as Object);
    });
    this.flutterApi.onNetEvent(map);
  }

  // =============================================================
  // TXFlutterVodPlayerApi
  // =============================================================

  initialize(_onlyAudio: BoolPlayerMsg): IntMsg {
    // OHOS 端构造时已经初始化，返回 -1 与历史行为一致（Dart 端 @Deprecated 已不再调用）
    const m = new IntMsg(); m.value = -1; return m;
  }

  startVodPlay(url: StringPlayerMsg): BoolMsg {
    const m = new BoolMsg(); m.value = false;
    const u = url.value;
    if (typeof u !== 'string' || u.length === 0) {
      return m;
    }
    try {
      const params = TXVodDef.TXPlayInfoParams.createWithUrl(u);
      this.renderStopped = false;
      this.player.startVodPlay(params);
      m.value = true;
    } catch (e) {
      FTXLog.e(TAG, `startVodPlay failed: ${(e as Error).message}`);
    }
    return m;
  }

  startVodPlayWithParams(params: TXPlayInfoParamsPlayerMsg): void {
    try {
      let p: TXVodDef.TXPlayInfoParams;
      const url = params.url;
      if (typeof url === 'string' && url.length > 0) {
        p = TXVodDef.TXPlayInfoParams.createWithUrl(url);
      } else {
        const appId = params.appId ?? 0;
        const fileId = params.fileId ?? '';
        const psign = params.psign ?? '';
        p = TXVodDef.TXPlayInfoParams.createWithFileId(appId, fileId, psign);
      }
      this.renderStopped = false;
      this.player.startVodPlay(p);
    } catch (e) {
      FTXLog.e(TAG, `startVodPlayWithParams failed: ${(e as Error).message}`);
    }
  }

  startPlayDrm(_params: TXPlayerDrmMsg): IntMsg {
    // OHOS SDK 当前未暴露 DRM 起播接口
    const m = new IntMsg(); m.value = -1; return m;
  }

  setAutoPlay(isAutoPlay: BoolPlayerMsg): void {
    try {
      this.player.setAutoPlay(isAutoPlay.value === true);
    } catch (e) {
      FTXLog.e(TAG, `setAutoPlay failed: ${(e as Error).message}`);
    }
  }

  stop(isNeedClear: BoolPlayerMsg): BoolMsg {
    const m = new BoolMsg();
    try {
      const ret = this.player.stopPlay(isNeedClear.value === true);
      m.value = ret === 0;
    } catch (e) {
      m.value = false;
      FTXLog.e(TAG, `stop failed: ${(e as Error).message}`);
    }
    return m;
  }

  isPlaying(_playerMsg: PlayerMsg): BoolMsg {
    const m = new BoolMsg();
    try {
      m.value = this.player.isPlaying();
    } catch (e) {
      m.value = false;
    }
    return m;
  }

  pause(_playerMsg: PlayerMsg): void {
    try { this.player.pause(); } catch (e) { FTXLog.e(TAG, `pause: ${(e as Error).message}`); }
  }

  resume(_playerMsg: PlayerMsg): void {
    try { this.player.resume(); } catch (e) { FTXLog.e(TAG, `resume: ${(e as Error).message}`); }
  }

  setMute(mute: BoolPlayerMsg): void {
    try { this.player.setMute(mute.value === true); } catch (e) { FTXLog.e(TAG, `setMute: ${(e as Error).message}`); }
  }

  setLoop(loop: BoolPlayerMsg): void {
    try { this.player.setLoop(loop.value === true); } catch (e) { FTXLog.e(TAG, `setLoop: ${(e as Error).message}`); }
  }

  seek(progress: DoublePlayerMsg): void {
    const v = progress.value;
    if (typeof v === 'number') {
      try { this.player.seek(v); } catch (e) { FTXLog.e(TAG, `seek: ${(e as Error).message}`); }
    }
  }

  seekToPdtTime(_pdtTimeMs: IntPlayerMsg): void {
    // OHOS SDK 未暴露
  }

  setRate(rate: DoublePlayerMsg): void {
    const v = rate.value;
    if (typeof v === 'number') {
      try { this.player.setRate(v); } catch (e) { FTXLog.e(TAG, `setRate: ${(e as Error).message}`); }
    }
  }

  getSupportedBitrate(_playerMsg: PlayerMsg): ListMsg {
    const m = new ListMsg();
    const list: Array<Object | null> = new Array<Object | null>();
    try {
      const items = this.player.getSupportedBitrates();
      for (const it of items) {
        const map = new Map<string, Object | null>();
        map.set('index', it.index);
        map.set('width', it.width);
        map.set('height', it.height);
        map.set('bitrate', it.bitrate);
        list.push(map);
      }
    } catch (e) {
      FTXLog.e(TAG, `getSupportedBitrate: ${(e as Error).message}`);
    }
    m.value = list;
    return m;
  }

  getBitrateIndex(_playerMsg: PlayerMsg): IntMsg {
    const m = new IntMsg(); m.value = -1;
    try { m.value = this.player.getBitrateIndex(); } catch (e) { /* ignore */ }
    return m;
  }

  setBitrateIndex(index: IntPlayerMsg): void {
    const v = index.value;
    if (typeof v === 'number') {
      try { this.player.setBitrateIndex(v); } catch (e) { FTXLog.e(TAG, `setBitrateIndex: ${(e as Error).message}`); }
    }
  }

  setStartTime(startTime: DoublePlayerMsg): void {
    const v = startTime.value;
    if (typeof v === 'number') {
      try { this.player.setStartTime(v); } catch (e) { FTXLog.e(TAG, `setStartTime: ${(e as Error).message}`); }
    }
  }

  setAudioPlayOutVolume(volume: IntPlayerMsg): void {
    const v = volume.value;
    if (typeof v === 'number') {
      try { this.player.setAudioPlayoutVolume(v); } catch (e) { FTXLog.e(TAG, `setAudioPlayoutVolume: ${(e as Error).message}`); }
    }
  }

  setRequestAudioFocus(_focus: BoolPlayerMsg): BoolMsg {
    // OHOS 端音频焦点策略由系统接管，返回 false 表示未主动请求
    const m = new BoolMsg(); m.value = false; return m;
  }

  setConfig(config: FTXVodPlayConfigPlayerMsg): void {
    try {
      const c = new TXVodPlayConfig();
      if (typeof config.connectRetryCount === 'number') c.connectRetryCount = config.connectRetryCount;
      if (typeof config.connectRetryInterval === 'number') c.connectRetryInterval = config.connectRetryInterval;
      if (typeof config.timeout === 'number') c.timeout = config.timeout;
      if (config.headers !== null && config.headers !== undefined) {
        const h = new Map<string, string>();
        config.headers.forEach((v: string | null, k: string | null) => {
          if (k !== null && v !== null) h.set(k, v);
        });
        c.headers = h;
      }
      if (typeof config.enableAccurateSeek === 'boolean') c.enableAccurateSeek = config.enableAccurateSeek;
      if (typeof config.smoothSwitchBitrate === 'boolean') c.smoothSwitchBitrate = config.smoothSwitchBitrate;
      if (typeof config.progressInterval === 'number') c.progressInterval = config.progressInterval;
      if (typeof config.maxBufferSize === 'number') c.maxBufferSize = config.maxBufferSize;
      if (typeof config.maxPreloadSize === 'number') c.maxPreloadSize = config.maxPreloadSize;
      if (typeof config.preferredResolution === 'number') c.preferredResolution = config.preferredResolution;
      if (typeof config.mediaType === 'number') c.mediaType = config.mediaType;
      this.playConfig = c;
      this.player.setConfig(c);
    } catch (e) {
      FTXLog.e(TAG, `setConfig failed: ${(e as Error).message}`);
    }
  }

  getCurrentPlaybackTime(_playerMsg: PlayerMsg): DoubleMsg {
    const m = new DoubleMsg(); m.value = 0;
    try { m.value = this.player.getCurrentPlaybackTime(); } catch (e) { /* ignore */ }
    return m;
  }

  getBufferDuration(_playerMsg: PlayerMsg): DoubleMsg {
    const m = new DoubleMsg(); m.value = 0;
    try { m.value = this.player.getBufferDuration(); } catch (e) { /* ignore */ }
    return m;
  }

  getPlayableDuration(_playerMsg: PlayerMsg): DoubleMsg {
    const m = new DoubleMsg(); m.value = 0;
    try {
      m.value = this.player.getPlayableDuration();
    } catch (e) {
      FTXLog.w(TAG, `getPlayableDuration failed: ${(e as Error).message}`);
    }
    FTXLog.i(TAG, `getPlayableDuration playerId=${this.playerId} -> ${m.value}`);
    return m;
  }

  getWidth(_playerMsg: PlayerMsg): IntMsg {
    const m = new IntMsg(); m.value = 0;
    try { m.value = this.player.getWidth(); } catch (e) { /* ignore */ }
    return m;
  }

  getHeight(_playerMsg: PlayerMsg): IntMsg {
    const m = new IntMsg(); m.value = 0;
    try { m.value = this.player.getHeight(); } catch (e) { /* ignore */ }
    return m;
  }

  setToken(_token: StringPlayerMsg): void {
    // OHOS SDK 未暴露
  }

  isLoop(_playerMsg: PlayerMsg): BoolMsg {
    const m = new BoolMsg(); m.value = false;
    try { m.value = this.player.isLoop(); } catch (e) { /* ignore */ }
    return m;
  }

  enableHardwareDecode(_enable: BoolPlayerMsg): BoolMsg {
    // OHOS SDK 未暴露设置接口（默认硬解）
    const m = new BoolMsg(); m.value = true; return m;
  }

  enterPictureInPictureMode(_pipParamsMsg: PipParamsPlayerMsg): IntMsg {
    const m = new IntMsg(); m.value = FTXEvent.ERROR_PIP_FEATURE_NOT_SUPPORT; return m;
  }

  exitPictureInPictureMode(_playerMsg: PlayerMsg): void {}

  initImageSprite(_spriteInfo: StringListPlayerMsg): void {}

  getImageSprite(_time: DoublePlayerMsg): UInt8ListMsg {
    const m = new UInt8ListMsg(); m.value = null; return m;
  }

  getDuration(_playerMsg: PlayerMsg): DoubleMsg {
    const m = new DoubleMsg(); m.value = 0;
    try { m.value = this.player.getDuration(); } catch (e) { /* ignore */ }
    return m;
  }

  addSubtitleSource(playerMsg: SubTitlePlayerMsg): void {
    try {
      this.player.addSubtitleSource(playerMsg.url, playerMsg.name, playerMsg.mimeType ?? '');
    } catch (e) {
      FTXLog.e(TAG, `addSubtitleSource: ${(e as Error).message}`);
    }
  }

  getSubtitleTrackInfo(_playerMsg: PlayerMsg): ListMsg {
    return this.collectTrackInfo(true);
  }

  getAudioTrackInfo(_playerMsg: PlayerMsg): ListMsg {
    return this.collectTrackInfo(false);
  }

  private collectTrackInfo(isSubtitle: boolean): ListMsg {
    const m = new ListMsg();
    const list: Array<Object | null> = new Array<Object | null>();
    try {
      const tracks = isSubtitle ? this.player.getSubtitleTrackInfo() : this.player.getAudioTrackInfo();
      for (const t of tracks) {
        const map = new Map<string, Object | null>();
        map.set('name', t.name ?? '');
        map.set('trackIndex', t.trackIndex);
        map.set('trackType', t.trackType);
        map.set('isSelected', t.isSelected);
        map.set('isExclusive', t.isExclusive);
        map.set('isInternal', t.isInternal);
        list.push(map);
      }
    } catch (e) {
      FTXLog.e(TAG, `collectTrackInfo: ${(e as Error).message}`);
    }
    m.value = list;
    return m;
  }

  selectTrack(playerMsg: IntPlayerMsg): void {
    const v = playerMsg.value;
    if (typeof v === 'number') {
      try { this.player.selectTrack(v); } catch (e) { FTXLog.e(TAG, `selectTrack: ${(e as Error).message}`); }
    }
  }

  deselectTrack(playerMsg: IntPlayerMsg): void {
    const v = playerMsg.value;
    if (typeof v === 'number') {
      try { this.player.deselectTrack(v); } catch (e) { FTXLog.e(TAG, `deselectTrack: ${(e as Error).message}`); }
    }
  }

  setSubtitleStyle(_playerMsg: SubTitleRenderModelPlayerMsg): void {
    // OHOS SDK 未暴露字幕样式接口
  }

  setStringOption(_playerMsg: StringOptionPlayerMsg): void {
    // OHOS SDK 未暴露 setStringOption
  }

  setPlayerView(renderViewId: number): void {
    // OHOS: renderViewId is the textureId. Look up the surfaceId from FtxTextureRegistry and bind the SDK render target.
    const surfaceId = FtxTextureRegistry.getSurfaceId(renderViewId);
    if (surfaceId === null) {
      FTXLog.e(TAG, `setPlayerView: surfaceId not found for textureId=${renderViewId}`);
      return;
    }
    this.boundTextureId = renderViewId;
    try {
      this.player.setVideoRenderTarget(surfaceId);
      FTXLog.i(TAG, `setPlayerView playerId=${this.playerId} textureId=${renderViewId} surfaceId=${surfaceId}`);
    } catch (e) {
      FTXLog.e(TAG, `setPlayerView setVideoRenderTarget failed: ${(e as Error).message}`);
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
      this.player.stopPlay(true);
    } catch (e) {
      FTXLog.w(TAG, `onRenderViewDestroyed stopPlay ignored: ${(e as Error).message}`);
    }
    return true;
  }

  setRenderMode(renderMode: number): void {
    if (this.renderMode !== renderMode) {
      this.renderMode = renderMode;
      if (this.boundView !== null) {
        this.boundView.updateRenderMode(renderMode);
      }
    }
  }

  reDraw(): void {
    // OHOS SDK 未暴露强制刷新帧；setXComponentSurfaceRect 重新触发即可。
    if (this.boundView !== null) {
      this.boundView.notifyVideoResolutionChanged(this.videoWidth, this.videoHeight);
    }
  }

  enableTRTC(_isEnabled: boolean): void {}
  publishVideo(): void {}
  unpublishVideo(): void {}
  publishAudio(): void {}
  unpublishAudio(): void {}
}
