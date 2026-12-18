/*
 * Copyright (c) 2026 Tencent. All rights reserved.
 *
 * 点播播放器 API：
 *  - HostApi: TXFlutterVodPlayerApi
 *  - FlutterApi: TXVodPlayerFlutterAPI
 *
 * channel suffix 为 playerId 字符串，每个点播实例一组独立 channel。
 */

import { BinaryMessenger } from '@ohos/flutter_ohos';
import {
  PigeonCodec,
  BoolPlayerMsg,
  StringPlayerMsg,
  DoublePlayerMsg,
  IntPlayerMsg,
  PlayerMsg,
  TXPlayInfoParamsPlayerMsg,
  TXPlayerDrmMsg,
  PipParamsPlayerMsg,
  StringListPlayerMsg,
  SubTitlePlayerMsg,
  SubTitleRenderModelPlayerMsg,
  StringOptionPlayerMsg,
  FTXVodPlayConfigPlayerMsg,
  IntMsg,
  BoolMsg,
  DoubleMsg,
  ListMsg,
  UInt8ListMsg,
} from './FtxMessages';
import { invokeFlutterApi, registerHostApi, unregisterHostApi } from './FtxApiHelper';

const PFX = 'dev.flutter.pigeon.super_player.';

// =============================================================
// HostApi: TXFlutterVodPlayerApi
// =============================================================

export interface TXFlutterVodPlayerApi {
  initialize(onlyAudio: BoolPlayerMsg): IntMsg;
  startVodPlay(url: StringPlayerMsg): BoolMsg;
  startVodPlayWithParams(params: TXPlayInfoParamsPlayerMsg): void;
  startPlayDrm(params: TXPlayerDrmMsg): IntMsg;
  setAutoPlay(isAutoPlay: BoolPlayerMsg): void;
  stop(isNeedClear: BoolPlayerMsg): BoolMsg;
  isPlaying(playerMsg: PlayerMsg): BoolMsg;
  pause(playerMsg: PlayerMsg): void;
  resume(playerMsg: PlayerMsg): void;
  setMute(mute: BoolPlayerMsg): void;
  setLoop(loop: BoolPlayerMsg): void;
  seek(progress: DoublePlayerMsg): void;
  seekToPdtTime(pdtTimeMs: IntPlayerMsg): void;
  setRate(rate: DoublePlayerMsg): void;
  getSupportedBitrate(playerMsg: PlayerMsg): ListMsg;
  getBitrateIndex(playerMsg: PlayerMsg): IntMsg;
  setBitrateIndex(index: IntPlayerMsg): void;
  setStartTime(startTime: DoublePlayerMsg): void;
  setAudioPlayOutVolume(volume: IntPlayerMsg): void;
  setRequestAudioFocus(focus: BoolPlayerMsg): BoolMsg;
  setConfig(config: FTXVodPlayConfigPlayerMsg): void;
  getCurrentPlaybackTime(playerMsg: PlayerMsg): DoubleMsg;
  getBufferDuration(playerMsg: PlayerMsg): DoubleMsg;
  getPlayableDuration(playerMsg: PlayerMsg): DoubleMsg;
  getWidth(playerMsg: PlayerMsg): IntMsg;
  getHeight(playerMsg: PlayerMsg): IntMsg;
  setToken(token: StringPlayerMsg): void;
  isLoop(playerMsg: PlayerMsg): BoolMsg;
  enableHardwareDecode(enable: BoolPlayerMsg): BoolMsg;
  enterPictureInPictureMode(pipParamsMsg: PipParamsPlayerMsg): IntMsg;
  exitPictureInPictureMode(playerMsg: PlayerMsg): void;
  initImageSprite(spriteInfo: StringListPlayerMsg): void;
  getImageSprite(time: DoublePlayerMsg): UInt8ListMsg;
  getDuration(playerMsg: PlayerMsg): DoubleMsg;
  addSubtitleSource(playerMsg: SubTitlePlayerMsg): void;
  getSubtitleTrackInfo(playerMsg: PlayerMsg): ListMsg;
  getAudioTrackInfo(playerMsg: PlayerMsg): ListMsg;
  selectTrack(playerMsg: IntPlayerMsg): void;
  deselectTrack(playerMsg: IntPlayerMsg): void;
  setSubtitleStyle(playerMsg: SubTitleRenderModelPlayerMsg): void;
  setStringOption(playerMsg: StringOptionPlayerMsg): void;
  setPlayerView(renderViewId: number): void;
  setRenderMode(renderMode: number): void;
  reDraw(): void;
  enableTRTC(isEnabled: boolean): void;
  publishVideo(): void;
  unpublishVideo(): void;
  publishAudio(): void;
  unpublishAudio(): void;
}

export class TXFlutterVodPlayerApiSetup {
  private static readonly C = 'TXFlutterVodPlayerApi';

  static setUp(
    messenger: BinaryMessenger,
    api: TXFlutterVodPlayerApi | null,
    suffix: string = '',
  ): void {
    const sfx = suffix.length === 0 ? '' : '.' + suffix;
    const codec = PigeonCodec.INSTANCE;
    const C = TXFlutterVodPlayerApiSetup.C;

    const methods: Array<string> = [
      'initialize', 'startVodPlay', 'startVodPlayWithParams', 'startPlayDrm', 'setAutoPlay',
      'stop', 'isPlaying', 'pause', 'resume', 'setMute', 'setLoop', 'seek', 'seekToPdtTime',
      'setRate', 'getSupportedBitrate', 'getBitrateIndex', 'setBitrateIndex', 'setStartTime',
      'setAudioPlayOutVolume', 'setRequestAudioFocus', 'setConfig', 'getCurrentPlaybackTime',
      'getBufferDuration', 'getPlayableDuration', 'getWidth', 'getHeight', 'setToken', 'isLoop',
      'enableHardwareDecode', 'enterPictureInPictureMode', 'exitPictureInPictureMode',
      'initImageSprite', 'getImageSprite', 'getDuration', 'addSubtitleSource',
      'getSubtitleTrackInfo', 'getAudioTrackInfo', 'selectTrack', 'deselectTrack',
      'setSubtitleStyle', 'setStringOption', 'setPlayerView', 'setRenderMode', 'reDraw',
      'enableTRTC', 'publishVideo', 'unpublishVideo', 'publishAudio', 'unpublishAudio',
    ];

    if (api === null) {
      for (const m of methods) {
        unregisterHostApi(messenger, `${PFX}${C}.${m}${sfx}`, codec);
      }
      return;
    }

    registerHostApi(messenger, `${PFX}${C}.initialize${sfx}`, codec,
      (args: Array<Object | null>): Object | null => api.initialize(args[0] as BoolPlayerMsg));
    registerHostApi(messenger, `${PFX}${C}.startVodPlay${sfx}`, codec,
      (args: Array<Object | null>): Object | null => api.startVodPlay(args[0] as StringPlayerMsg));
    registerHostApi(messenger, `${PFX}${C}.startVodPlayWithParams${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.startVodPlayWithParams(args[0] as TXPlayInfoParamsPlayerMsg); return null; });
    registerHostApi(messenger, `${PFX}${C}.startPlayDrm${sfx}`, codec,
      (args: Array<Object | null>): Object | null => api.startPlayDrm(args[0] as TXPlayerDrmMsg));
    registerHostApi(messenger, `${PFX}${C}.setAutoPlay${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.setAutoPlay(args[0] as BoolPlayerMsg); return null; });
    registerHostApi(messenger, `${PFX}${C}.stop${sfx}`, codec,
      (args: Array<Object | null>): Object | null => api.stop(args[0] as BoolPlayerMsg));
    registerHostApi(messenger, `${PFX}${C}.isPlaying${sfx}`, codec,
      (args: Array<Object | null>): Object | null => api.isPlaying(args[0] as PlayerMsg));
    registerHostApi(messenger, `${PFX}${C}.pause${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.pause(args[0] as PlayerMsg); return null; });
    registerHostApi(messenger, `${PFX}${C}.resume${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.resume(args[0] as PlayerMsg); return null; });
    registerHostApi(messenger, `${PFX}${C}.setMute${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.setMute(args[0] as BoolPlayerMsg); return null; });
    registerHostApi(messenger, `${PFX}${C}.setLoop${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.setLoop(args[0] as BoolPlayerMsg); return null; });
    registerHostApi(messenger, `${PFX}${C}.seek${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.seek(args[0] as DoublePlayerMsg); return null; });
    registerHostApi(messenger, `${PFX}${C}.seekToPdtTime${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.seekToPdtTime(args[0] as IntPlayerMsg); return null; });
    registerHostApi(messenger, `${PFX}${C}.setRate${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.setRate(args[0] as DoublePlayerMsg); return null; });
    registerHostApi(messenger, `${PFX}${C}.getSupportedBitrate${sfx}`, codec,
      (args: Array<Object | null>): Object | null => api.getSupportedBitrate(args[0] as PlayerMsg));
    registerHostApi(messenger, `${PFX}${C}.getBitrateIndex${sfx}`, codec,
      (args: Array<Object | null>): Object | null => api.getBitrateIndex(args[0] as PlayerMsg));
    registerHostApi(messenger, `${PFX}${C}.setBitrateIndex${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.setBitrateIndex(args[0] as IntPlayerMsg); return null; });
    registerHostApi(messenger, `${PFX}${C}.setStartTime${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.setStartTime(args[0] as DoublePlayerMsg); return null; });
    registerHostApi(messenger, `${PFX}${C}.setAudioPlayOutVolume${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.setAudioPlayOutVolume(args[0] as IntPlayerMsg); return null; });
    registerHostApi(messenger, `${PFX}${C}.setRequestAudioFocus${sfx}`, codec,
      (args: Array<Object | null>): Object | null => api.setRequestAudioFocus(args[0] as BoolPlayerMsg));
    registerHostApi(messenger, `${PFX}${C}.setConfig${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.setConfig(args[0] as FTXVodPlayConfigPlayerMsg); return null; });
    registerHostApi(messenger, `${PFX}${C}.getCurrentPlaybackTime${sfx}`, codec,
      (args: Array<Object | null>): Object | null => api.getCurrentPlaybackTime(args[0] as PlayerMsg));
    registerHostApi(messenger, `${PFX}${C}.getBufferDuration${sfx}`, codec,
      (args: Array<Object | null>): Object | null => api.getBufferDuration(args[0] as PlayerMsg));
    registerHostApi(messenger, `${PFX}${C}.getPlayableDuration${sfx}`, codec,
      (args: Array<Object | null>): Object | null => api.getPlayableDuration(args[0] as PlayerMsg));
    registerHostApi(messenger, `${PFX}${C}.getWidth${sfx}`, codec,
      (args: Array<Object | null>): Object | null => api.getWidth(args[0] as PlayerMsg));
    registerHostApi(messenger, `${PFX}${C}.getHeight${sfx}`, codec,
      (args: Array<Object | null>): Object | null => api.getHeight(args[0] as PlayerMsg));
    registerHostApi(messenger, `${PFX}${C}.setToken${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.setToken(args[0] as StringPlayerMsg); return null; });
    registerHostApi(messenger, `${PFX}${C}.isLoop${sfx}`, codec,
      (args: Array<Object | null>): Object | null => api.isLoop(args[0] as PlayerMsg));
    registerHostApi(messenger, `${PFX}${C}.enableHardwareDecode${sfx}`, codec,
      (args: Array<Object | null>): Object | null => api.enableHardwareDecode(args[0] as BoolPlayerMsg));
    registerHostApi(messenger, `${PFX}${C}.enterPictureInPictureMode${sfx}`, codec,
      (args: Array<Object | null>): Object | null => api.enterPictureInPictureMode(args[0] as PipParamsPlayerMsg));
    registerHostApi(messenger, `${PFX}${C}.exitPictureInPictureMode${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.exitPictureInPictureMode(args[0] as PlayerMsg); return null; });
    registerHostApi(messenger, `${PFX}${C}.initImageSprite${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.initImageSprite(args[0] as StringListPlayerMsg); return null; });
    registerHostApi(messenger, `${PFX}${C}.getImageSprite${sfx}`, codec,
      (args: Array<Object | null>): Object | null => api.getImageSprite(args[0] as DoublePlayerMsg));
    registerHostApi(messenger, `${PFX}${C}.getDuration${sfx}`, codec,
      (args: Array<Object | null>): Object | null => api.getDuration(args[0] as PlayerMsg));
    registerHostApi(messenger, `${PFX}${C}.addSubtitleSource${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.addSubtitleSource(args[0] as SubTitlePlayerMsg); return null; });
    registerHostApi(messenger, `${PFX}${C}.getSubtitleTrackInfo${sfx}`, codec,
      (args: Array<Object | null>): Object | null => api.getSubtitleTrackInfo(args[0] as PlayerMsg));
    registerHostApi(messenger, `${PFX}${C}.getAudioTrackInfo${sfx}`, codec,
      (args: Array<Object | null>): Object | null => api.getAudioTrackInfo(args[0] as PlayerMsg));
    registerHostApi(messenger, `${PFX}${C}.selectTrack${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.selectTrack(args[0] as IntPlayerMsg); return null; });
    registerHostApi(messenger, `${PFX}${C}.deselectTrack${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.deselectTrack(args[0] as IntPlayerMsg); return null; });
    registerHostApi(messenger, `${PFX}${C}.setSubtitleStyle${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.setSubtitleStyle(args[0] as SubTitleRenderModelPlayerMsg); return null; });
    registerHostApi(messenger, `${PFX}${C}.setStringOption${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.setStringOption(args[0] as StringOptionPlayerMsg); return null; });
    registerHostApi(messenger, `${PFX}${C}.setPlayerView${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.setPlayerView(args[0] as number); return null; });
    registerHostApi(messenger, `${PFX}${C}.setRenderMode${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.setRenderMode(args[0] as number); return null; });
    registerHostApi(messenger, `${PFX}${C}.reDraw${sfx}`, codec,
      (_args: Array<Object | null>): Object | null => { api.reDraw(); return null; });
    registerHostApi(messenger, `${PFX}${C}.enableTRTC${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.enableTRTC(args[0] as boolean); return null; });
    registerHostApi(messenger, `${PFX}${C}.publishVideo${sfx}`, codec,
      (_args: Array<Object | null>): Object | null => { api.publishVideo(); return null; });
    registerHostApi(messenger, `${PFX}${C}.unpublishVideo${sfx}`, codec,
      (_args: Array<Object | null>): Object | null => { api.unpublishVideo(); return null; });
    registerHostApi(messenger, `${PFX}${C}.publishAudio${sfx}`, codec,
      (_args: Array<Object | null>): Object | null => { api.publishAudio(); return null; });
    registerHostApi(messenger, `${PFX}${C}.unpublishAudio${sfx}`, codec,
      (_args: Array<Object | null>): Object | null => { api.unpublishAudio(); return null; });
  }
}

// =============================================================
// FlutterApi: TXVodPlayerFlutterAPI（鸿蒙 → Dart）
// =============================================================

export class TXVodPlayerFlutterAPICaller {
  private static readonly C = 'TXVodPlayerFlutterAPI';
  private readonly messenger: BinaryMessenger;
  private readonly suffix: string;

  constructor(messenger: BinaryMessenger, suffix: string = '') {
    this.messenger = messenger;
    this.suffix = suffix.length === 0 ? '' : '.' + suffix;
  }

  onPlayerEvent(event: Map<string, Object | null>): void {
    const args: Array<Object | null> = new Array<Object | null>();
    args.push(event);
    invokeFlutterApi(this.messenger,
      `${PFX}${TXVodPlayerFlutterAPICaller.C}.onPlayerEvent${this.suffix}`,
      PigeonCodec.INSTANCE, args);
  }

  onNetEvent(event: Map<string, Object | null>): void {
    const args: Array<Object | null> = new Array<Object | null>();
    args.push(event);
    invokeFlutterApi(this.messenger,
      `${PFX}${TXVodPlayerFlutterAPICaller.C}.onNetEvent${this.suffix}`,
      PigeonCodec.INSTANCE, args);
  }
}
