/*
 * Copyright (c) 2026 Tencent. All rights reserved.
 *
 * 视频下载/预下载管理。一期 OHOS 端全部 stub。
 */

import { BinaryMessenger } from '@ohos/flutter_ohos';
import { FTXLog } from '../common/FTXLog';
import {
  TXFlutterDownloadApi,
  TXFlutterDownloadApiSetup,
  TXDownloadFlutterAPICaller,
} from '../messages/FtxApiDownload';
import {
  PreLoadMsg, PreLoadInfoMsg, IntMsg, TXVodDownloadMediaMsg,
  TXDownloadListMsg, BoolMsg, MapMsg,
} from '../messages/FtxMessages';

const TAG = 'FTXDownloadManager';

export class FTXDownloadManager implements TXFlutterDownloadApi {
  private readonly messenger: BinaryMessenger;
  private readonly flutterApi: TXDownloadFlutterAPICaller;

  constructor(messenger: BinaryMessenger) {
    this.messenger = messenger;
    this.flutterApi = new TXDownloadFlutterAPICaller(messenger);
    TXFlutterDownloadApiSetup.setUp(messenger, this);
    FTXLog.i(TAG, 'created (stub)');
  }

  destroy(): void {
    TXFlutterDownloadApiSetup.setUp(this.messenger, null);
  }

  startPreLoad(_msg: PreLoadMsg): IntMsg {
    const m = new IntMsg(); m.value = -1; return m;
  }

  startPreLoadByParams(_msg: PreLoadInfoMsg): void {}
  stopPreLoad(_msg: IntMsg): void {}
  startDownload(_msg: TXVodDownloadMediaMsg): void {}
  resumeDownload(_msg: TXVodDownloadMediaMsg): void {}
  stopDownload(_msg: TXVodDownloadMediaMsg): void {}
  setDownloadHeaders(_headers: MapMsg): void {}

  getDownloadList(): TXDownloadListMsg {
    const m = new TXDownloadListMsg(); m.infoList = []; return m;
  }

  getDownloadInfo(msg: TXVodDownloadMediaMsg): TXVodDownloadMediaMsg {
    return msg;
  }

  deleteDownloadMediaInfo(_msg: TXVodDownloadMediaMsg): BoolMsg {
    const m = new BoolMsg(); m.value = false; return m;
  }
}
