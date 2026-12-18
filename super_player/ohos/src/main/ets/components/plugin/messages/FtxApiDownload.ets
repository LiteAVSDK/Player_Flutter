/*
 * Copyright (c) 2026 Tencent. All rights reserved.
 *
 * 视频下载 API：
 *  - HostApi: TXFlutterDownloadApi
 *  - FlutterApi: TXDownloadFlutterAPI
 *
 * 注：一期 OHOS 端 Download 全部 notImplemented。
 */

import { BinaryMessenger } from '@ohos/flutter_ohos';
import {
  PigeonCodec,
  PreLoadMsg,
  PreLoadInfoMsg,
  IntMsg,
  TXVodDownloadMediaMsg,
  TXDownloadListMsg,
  BoolMsg,
  MapMsg,
} from './FtxMessages';
import { invokeFlutterApi, registerHostApi, unregisterHostApi } from './FtxApiHelper';

const PFX = 'dev.flutter.pigeon.super_player.';

// =============================================================
// HostApi: TXFlutterDownloadApi
// =============================================================

export interface TXFlutterDownloadApi {
  startPreLoad(msg: PreLoadMsg): IntMsg;
  startPreLoadByParams(msg: PreLoadInfoMsg): void;
  stopPreLoad(msg: IntMsg): void;
  startDownload(msg: TXVodDownloadMediaMsg): void;
  resumeDownload(msg: TXVodDownloadMediaMsg): void;
  stopDownload(msg: TXVodDownloadMediaMsg): void;
  setDownloadHeaders(headers: MapMsg): void;
  getDownloadList(): TXDownloadListMsg;
  getDownloadInfo(msg: TXVodDownloadMediaMsg): TXVodDownloadMediaMsg;
  deleteDownloadMediaInfo(msg: TXVodDownloadMediaMsg): BoolMsg;
}

export class TXFlutterDownloadApiSetup {
  private static readonly C = 'TXFlutterDownloadApi';

  static setUp(
    messenger: BinaryMessenger,
    api: TXFlutterDownloadApi | null,
    suffix: string = '',
  ): void {
    const sfx = suffix.length === 0 ? '' : '.' + suffix;
    const codec = PigeonCodec.INSTANCE;
    const C = TXFlutterDownloadApiSetup.C;

    const methods: Array<string> = [
      'startPreLoad', 'startPreLoadByParams', 'stopPreLoad', 'startDownload', 'resumeDownload',
      'stopDownload', 'setDownloadHeaders', 'getDownloadList', 'getDownloadInfo',
      'deleteDownloadMediaInfo',
    ];

    if (api === null) {
      for (const m of methods) {
        unregisterHostApi(messenger, `${PFX}${C}.${m}${sfx}`, codec);
      }
      return;
    }

    registerHostApi(messenger, `${PFX}${C}.startPreLoad${sfx}`, codec,
      (args: Array<Object | null>): Object | null => api.startPreLoad(args[0] as PreLoadMsg));
    registerHostApi(messenger, `${PFX}${C}.startPreLoadByParams${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.startPreLoadByParams(args[0] as PreLoadInfoMsg); return null; });
    registerHostApi(messenger, `${PFX}${C}.stopPreLoad${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.stopPreLoad(args[0] as IntMsg); return null; });
    registerHostApi(messenger, `${PFX}${C}.startDownload${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.startDownload(args[0] as TXVodDownloadMediaMsg); return null; });
    registerHostApi(messenger, `${PFX}${C}.resumeDownload${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.resumeDownload(args[0] as TXVodDownloadMediaMsg); return null; });
    registerHostApi(messenger, `${PFX}${C}.stopDownload${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.stopDownload(args[0] as TXVodDownloadMediaMsg); return null; });
    registerHostApi(messenger, `${PFX}${C}.setDownloadHeaders${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.setDownloadHeaders(args[0] as MapMsg); return null; });
    registerHostApi(messenger, `${PFX}${C}.getDownloadList${sfx}`, codec,
      (_args: Array<Object | null>): Object | null => api.getDownloadList());
    registerHostApi(messenger, `${PFX}${C}.getDownloadInfo${sfx}`, codec,
      (args: Array<Object | null>): Object | null => api.getDownloadInfo(args[0] as TXVodDownloadMediaMsg));
    registerHostApi(messenger, `${PFX}${C}.deleteDownloadMediaInfo${sfx}`, codec,
      (args: Array<Object | null>): Object | null => api.deleteDownloadMediaInfo(args[0] as TXVodDownloadMediaMsg));
  }
}

// =============================================================
// FlutterApi: TXDownloadFlutterAPI（鸿蒙 → Dart）
// =============================================================

export class TXDownloadFlutterAPICaller {
  private static readonly C = 'TXDownloadFlutterAPI';
  private readonly messenger: BinaryMessenger;
  private readonly suffix: string;

  constructor(messenger: BinaryMessenger, suffix: string = '') {
    this.messenger = messenger;
    this.suffix = suffix.length === 0 ? '' : '.' + suffix;
  }

  onDownloadEvent(event: Map<string, Object | null>): void {
    const args: Array<Object | null> = new Array<Object | null>();
    args.push(event);
    invokeFlutterApi(this.messenger,
      `${PFX}${TXDownloadFlutterAPICaller.C}.onDownloadEvent${this.suffix}`,
      PigeonCodec.INSTANCE, args);
  }

  onPreDownloadEvent(event: Map<string, Object | null>): void {
    const args: Array<Object | null> = new Array<Object | null>();
    args.push(event);
    invokeFlutterApi(this.messenger,
      `${PFX}${TXDownloadFlutterAPICaller.C}.onPreDownloadEvent${this.suffix}`,
      PigeonCodec.INSTANCE, args);
  }
}
