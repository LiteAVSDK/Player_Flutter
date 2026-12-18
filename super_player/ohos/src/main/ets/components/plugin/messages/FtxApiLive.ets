/*
 * Copyright (c) 2026 Tencent. All rights reserved.
 *
 * 直播播放器 API：
 *  - HostApi: TXFlutterLivePlayerApi
 *  - FlutterApi: TXLivePlayerFlutterAPI
 *
 * 注：一期 OHOS 端 Live 全部 notImplemented，channel 仍需注册保证 Dart 调用不报 channel-error。
 */

import { BinaryMessenger } from '@ohos/flutter_ohos';
import {
  PigeonCodec,
  BoolPlayerMsg,
  StringPlayerMsg,
  IntPlayerMsg,
  PlayerMsg,
  PipParamsPlayerMsg,
  FTXLivePlayConfigPlayerMsg,
  IntMsg,
  BoolMsg,
  ListMsg,
} from './FtxMessages';
import { invokeFlutterApi, registerHostApi, unregisterHostApi } from './FtxApiHelper';

const PFX = 'dev.flutter.pigeon.super_player.';

// =============================================================
// HostApi: TXFlutterLivePlayerApi
// =============================================================

export interface TXFlutterLivePlayerApi {
  initialize(onlyAudio: BoolPlayerMsg): IntMsg;
  startLivePlay(playerMsg: StringPlayerMsg): BoolMsg;
  stop(isNeedClear: BoolPlayerMsg): BoolMsg;
  isPlaying(playerMsg: PlayerMsg): BoolMsg;
  pause(playerMsg: PlayerMsg): void;
  resume(playerMsg: PlayerMsg): void;
  setLiveMode(mode: IntPlayerMsg): void;
  setVolume(volume: IntPlayerMsg): void;
  setMute(mute: BoolPlayerMsg): void;
  switchStream(url: StringPlayerMsg): IntMsg;
  setAppID(appId: StringPlayerMsg): void;
  setConfig(config: FTXLivePlayConfigPlayerMsg): void;
  enableHardwareDecode(enable: BoolPlayerMsg): BoolMsg;
  enterPictureInPictureMode(pipParamsMsg: PipParamsPlayerMsg): IntMsg;
  exitPictureInPictureMode(playerMsg: PlayerMsg): void;
  enableReceiveSeiMessage(playerMsg: PlayerMsg, isEnabled: boolean, payloadType: number): number;
  showDebugView(playerMsg: PlayerMsg, isShow: boolean): void;
  setProperty(playerMsg: PlayerMsg, key: string, value: Object | null): number;
  getSupportedBitrate(playerMsg: PlayerMsg): ListMsg;
  setCacheParams(playerMsg: PlayerMsg, minTime: number, maxTime: number): number;
  enablePictureInPicture(msg: BoolPlayerMsg): IntMsg;
  setPlayerView(renderViewId: number): void;
  setRenderMode(renderMode: number): void;
  startLocalRecording(localRecordingParams: Map<string, Object | null>): void;
  stopLocalRecording(): void;
  snapshot(): void;
}

export class TXFlutterLivePlayerApiSetup {
  private static readonly C = 'TXFlutterLivePlayerApi';

  static setUp(
    messenger: BinaryMessenger,
    api: TXFlutterLivePlayerApi | null,
    suffix: string = '',
  ): void {
    const sfx = suffix.length === 0 ? '' : '.' + suffix;
    const codec = PigeonCodec.INSTANCE;
    const C = TXFlutterLivePlayerApiSetup.C;

    const methods: Array<string> = [
      'initialize', 'startLivePlay', 'stop', 'isPlaying', 'pause', 'resume', 'setLiveMode',
      'setVolume', 'setMute', 'switchStream', 'setAppID', 'setConfig', 'enableHardwareDecode',
      'enterPictureInPictureMode', 'exitPictureInPictureMode', 'enableReceiveSeiMessage',
      'showDebugView', 'setProperty', 'getSupportedBitrate', 'setCacheParams',
      'enablePictureInPicture', 'setPlayerView', 'setRenderMode',
      'startLocalRecording', 'stopLocalRecording', 'snapshot',
    ];

    if (api === null) {
      for (const m of methods) {
        unregisterHostApi(messenger, `${PFX}${C}.${m}${sfx}`, codec);
      }
      return;
    }

    registerHostApi(messenger, `${PFX}${C}.initialize${sfx}`, codec,
      (args: Array<Object | null>): Object | null => api.initialize(args[0] as BoolPlayerMsg));
    registerHostApi(messenger, `${PFX}${C}.startLivePlay${sfx}`, codec,
      (args: Array<Object | null>): Object | null => api.startLivePlay(args[0] as StringPlayerMsg));
    registerHostApi(messenger, `${PFX}${C}.stop${sfx}`, codec,
      (args: Array<Object | null>): Object | null => api.stop(args[0] as BoolPlayerMsg));
    registerHostApi(messenger, `${PFX}${C}.isPlaying${sfx}`, codec,
      (args: Array<Object | null>): Object | null => api.isPlaying(args[0] as PlayerMsg));
    registerHostApi(messenger, `${PFX}${C}.pause${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.pause(args[0] as PlayerMsg); return null; });
    registerHostApi(messenger, `${PFX}${C}.resume${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.resume(args[0] as PlayerMsg); return null; });
    registerHostApi(messenger, `${PFX}${C}.setLiveMode${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.setLiveMode(args[0] as IntPlayerMsg); return null; });
    registerHostApi(messenger, `${PFX}${C}.setVolume${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.setVolume(args[0] as IntPlayerMsg); return null; });
    registerHostApi(messenger, `${PFX}${C}.setMute${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.setMute(args[0] as BoolPlayerMsg); return null; });
    registerHostApi(messenger, `${PFX}${C}.switchStream${sfx}`, codec,
      (args: Array<Object | null>): Object | null => api.switchStream(args[0] as StringPlayerMsg));
    registerHostApi(messenger, `${PFX}${C}.setAppID${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.setAppID(args[0] as StringPlayerMsg); return null; });
    registerHostApi(messenger, `${PFX}${C}.setConfig${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.setConfig(args[0] as FTXLivePlayConfigPlayerMsg); return null; });
    registerHostApi(messenger, `${PFX}${C}.enableHardwareDecode${sfx}`, codec,
      (args: Array<Object | null>): Object | null => api.enableHardwareDecode(args[0] as BoolPlayerMsg));
    registerHostApi(messenger, `${PFX}${C}.enterPictureInPictureMode${sfx}`, codec,
      (args: Array<Object | null>): Object | null => api.enterPictureInPictureMode(args[0] as PipParamsPlayerMsg));
    registerHostApi(messenger, `${PFX}${C}.exitPictureInPictureMode${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.exitPictureInPictureMode(args[0] as PlayerMsg); return null; });
    registerHostApi(messenger, `${PFX}${C}.enableReceiveSeiMessage${sfx}`, codec,
      (args: Array<Object | null>): Object | null => api.enableReceiveSeiMessage(
        args[0] as PlayerMsg, args[1] as boolean, args[2] as number));
    registerHostApi(messenger, `${PFX}${C}.showDebugView${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.showDebugView(args[0] as PlayerMsg, args[1] as boolean); return null; });
    registerHostApi(messenger, `${PFX}${C}.setProperty${sfx}`, codec,
      (args: Array<Object | null>): Object | null => api.setProperty(args[0] as PlayerMsg, args[1] as string, args[2]));
    registerHostApi(messenger, `${PFX}${C}.getSupportedBitrate${sfx}`, codec,
      (args: Array<Object | null>): Object | null => api.getSupportedBitrate(args[0] as PlayerMsg));
    registerHostApi(messenger, `${PFX}${C}.setCacheParams${sfx}`, codec,
      (args: Array<Object | null>): Object | null => api.setCacheParams(
        args[0] as PlayerMsg, args[1] as number, args[2] as number));
    registerHostApi(messenger, `${PFX}${C}.enablePictureInPicture${sfx}`, codec,
      (args: Array<Object | null>): Object | null => api.enablePictureInPicture(args[0] as BoolPlayerMsg));
    registerHostApi(messenger, `${PFX}${C}.setPlayerView${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.setPlayerView(args[0] as number); return null; });
    registerHostApi(messenger, `${PFX}${C}.setRenderMode${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.setRenderMode(args[0] as number); return null; });
    registerHostApi(messenger, `${PFX}${C}.startLocalRecording${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.startLocalRecording(args[0] as Map<string, Object | null>); return null; });
    registerHostApi(messenger, `${PFX}${C}.stopLocalRecording${sfx}`, codec,
      (_args: Array<Object | null>): Object | null => { api.stopLocalRecording(); return null; });
    registerHostApi(messenger, `${PFX}${C}.snapshot${sfx}`, codec,
      (_args: Array<Object | null>): Object | null => { api.snapshot(); return null; });
  }
}

// =============================================================
// FlutterApi: TXLivePlayerFlutterAPI（鸿蒙 → Dart）
// =============================================================

export class TXLivePlayerFlutterAPICaller {
  private static readonly C = 'TXLivePlayerFlutterAPI';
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
      `${PFX}${TXLivePlayerFlutterAPICaller.C}.onPlayerEvent${this.suffix}`,
      PigeonCodec.INSTANCE, args);
  }

  onNetEvent(event: Map<string, Object | null>): void {
    const args: Array<Object | null> = new Array<Object | null>();
    args.push(event);
    invokeFlutterApi(this.messenger,
      `${PFX}${TXLivePlayerFlutterAPICaller.C}.onNetEvent${this.suffix}`,
      PigeonCodec.INSTANCE, args);
  }

  onLocalRecordBegin(code: number, storagePath: string): void {
    const args: Array<Object | null> = new Array<Object | null>();
    args.push(code);
    args.push(storagePath);
    invokeFlutterApi(this.messenger,
      `${PFX}${TXLivePlayerFlutterAPICaller.C}.onLocalRecordBegin${this.suffix}`,
      PigeonCodec.INSTANCE, args);
  }

  onLocalRecording(durationMs: number, storagePath: string): void {
    const args: Array<Object | null> = new Array<Object | null>();
    args.push(durationMs);
    args.push(storagePath);
    invokeFlutterApi(this.messenger,
      `${PFX}${TXLivePlayerFlutterAPICaller.C}.onLocalRecording${this.suffix}`,
      PigeonCodec.INSTANCE, args);
  }

  onLocalRecordComplete(code: number, storagePath: string): void {
    const args: Array<Object | null> = new Array<Object | null>();
    args.push(code);
    args.push(storagePath);
    invokeFlutterApi(this.messenger,
      `${PFX}${TXLivePlayerFlutterAPICaller.C}.onLocalRecordComplete${this.suffix}`,
      PigeonCodec.INSTANCE, args);
  }

  onSnapshotComplete(imageBytes: Uint8Array | null): void {
    const args: Array<Object | null> = new Array<Object | null>();
    args.push(imageBytes);
    invokeFlutterApi(this.messenger,
      `${PFX}${TXLivePlayerFlutterAPICaller.C}.onSnapshotComplete${this.suffix}`,
      PigeonCodec.INSTANCE, args);
  }
}
