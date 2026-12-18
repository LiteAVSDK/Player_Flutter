/*
 * Copyright (c) 2026 Tencent. All rights reserved.
 *
 * pigeon 协议复刻：与 Dart 端 lib/Core/txplayer_messages.dart 二进制兼容。
 * 字段顺序、typeId、channel name 与 SuperPlayer Android 端 FtxMessages.java 完全一致。
 *
 * 本文件包含：
 *  - Result / VoidResult / NullableResult 异步回包接口
 *  - wrapError（错误包装）
 *  - 27 个 PigeonMsg 数据类（fromList / toList）
 *  - PigeonCodec（StandardMessageCodec 子类，支持 typeId 129~155）
 */

import { StandardMessageCodec } from '@ohos/flutter_ohos';
import { ByteBuffer } from '@ohos/flutter_ohos';

// ====================== Result 接口 ======================

export interface Result<T> {
  success(result: T): void;
  error(error: Error): void;
}

export interface NullableResult<T> {
  success(result: T | null): void;
  error(error: Error): void;
}

export interface VoidResult {
  success(): void;
  error(error: Error): void;
}

/** 错误包装：返回 [errorCode, errorMessage, errorDetails] 三元组（pigeon 协议） */
export function wrapError(exception: Error): Array<Object | null> {
  const list: Array<Object | null> = new Array<Object | null>();
  list.push(exception.name);
  list.push(exception.message);
  list.push(exception.stack ?? '');
  return list;
}

// ====================== 数据类 ======================

export class PlayerMsg {
  playerId: number | null = null;

  static fromList(list: Array<Object | null>): PlayerMsg {
    const m = new PlayerMsg();
    m.playerId = list[0] as number | null;
    return m;
  }

  toList(): Array<Object | null> {
    const list: Array<Object | null> = new Array<Object | null>();
    list.push(this.playerId);
    return list;
  }
}

export class LicenseMsg {
  licenseUrl: string | null = null;
  licenseKey: string | null = null;

  static fromList(list: Array<Object | null>): LicenseMsg {
    const m = new LicenseMsg();
    m.licenseUrl = list[0] as string | null;
    m.licenseKey = list[1] as string | null;
    return m;
  }

  toList(): Array<Object | null> {
    const list: Array<Object | null> = new Array<Object | null>();
    list.push(this.licenseUrl);
    list.push(this.licenseKey);
    return list;
  }
}

export class TXPlayInfoParamsPlayerMsg {
  playerId: number | null = null;
  appId: number | null = null;
  fileId: string | null = null;
  psign: string | null = null;
  url: string | null = null;

  static fromList(list: Array<Object | null>): TXPlayInfoParamsPlayerMsg {
    const m = new TXPlayInfoParamsPlayerMsg();
    m.playerId = list[0] as number | null;
    m.appId = list[1] as number | null;
    m.fileId = list[2] as string | null;
    m.psign = list[3] as string | null;
    m.url = list[4] as string | null;
    return m;
  }

  toList(): Array<Object | null> {
    const list: Array<Object | null> = new Array<Object | null>();
    list.push(this.playerId);
    list.push(this.appId);
    list.push(this.fileId);
    list.push(this.psign);
    list.push(this.url);
    return list;
  }
}

export class TXPlayerDrmMsg {
  licenseUrl: string = '';
  playUrl: string = '';
  playerId: number | null = null;
  deviceCertificateUrl: string | null = null;

  static fromList(list: Array<Object | null>): TXPlayerDrmMsg {
    const m = new TXPlayerDrmMsg();
    m.licenseUrl = list[0] as string;
    m.playUrl = list[1] as string;
    m.playerId = list[2] as number | null;
    m.deviceCertificateUrl = list[3] as string | null;
    return m;
  }

  toList(): Array<Object | null> {
    const list: Array<Object | null> = new Array<Object | null>();
    list.push(this.licenseUrl);
    list.push(this.playUrl);
    list.push(this.playerId);
    list.push(this.deviceCertificateUrl);
    return list;
  }
}

export class PipParamsPlayerMsg {
  playerId: number | null = null;
  backIconForAndroid: string | null = null;
  playIconForAndroid: string | null = null;
  pauseIconForAndroid: string | null = null;
  forwardIconForAndroid: string | null = null;

  static fromList(list: Array<Object | null>): PipParamsPlayerMsg {
    const m = new PipParamsPlayerMsg();
    m.playerId = list[0] as number | null;
    m.backIconForAndroid = list[1] as string | null;
    m.playIconForAndroid = list[2] as string | null;
    m.pauseIconForAndroid = list[3] as string | null;
    m.forwardIconForAndroid = list[4] as string | null;
    return m;
  }

  toList(): Array<Object | null> {
    const list: Array<Object | null> = new Array<Object | null>();
    list.push(this.playerId);
    list.push(this.backIconForAndroid);
    list.push(this.playIconForAndroid);
    list.push(this.pauseIconForAndroid);
    list.push(this.forwardIconForAndroid);
    return list;
  }
}

export class StringListPlayerMsg {
  playerId: number | null = null;
  vvtUrl: string | null = null;
  imageUrls: Array<string | null> | null = null;

  static fromList(list: Array<Object | null>): StringListPlayerMsg {
    const m = new StringListPlayerMsg();
    m.playerId = list[0] as number | null;
    m.vvtUrl = list[1] as string | null;
    m.imageUrls = list[2] as Array<string | null> | null;
    return m;
  }

  toList(): Array<Object | null> {
    const list: Array<Object | null> = new Array<Object | null>();
    list.push(this.playerId);
    list.push(this.vvtUrl);
    list.push(this.imageUrls);
    return list;
  }
}

export class BoolPlayerMsg {
  playerId: number | null = null;
  value: boolean | null = null;

  static fromList(list: Array<Object | null>): BoolPlayerMsg {
    const m = new BoolPlayerMsg();
    m.playerId = list[0] as number | null;
    m.value = list[1] as boolean | null;
    return m;
  }

  toList(): Array<Object | null> {
    const list: Array<Object | null> = new Array<Object | null>();
    list.push(this.playerId);
    list.push(this.value);
    return list;
  }
}

export class StringPlayerMsg {
  playerId: number | null = null;
  value: string | null = null;

  static fromList(list: Array<Object | null>): StringPlayerMsg {
    const m = new StringPlayerMsg();
    m.playerId = list[0] as number | null;
    m.value = list[1] as string | null;
    return m;
  }

  toList(): Array<Object | null> {
    const list: Array<Object | null> = new Array<Object | null>();
    list.push(this.playerId);
    list.push(this.value);
    return list;
  }
}

export class DoublePlayerMsg {
  playerId: number | null = null;
  value: number | null = null;

  static fromList(list: Array<Object | null>): DoublePlayerMsg {
    const m = new DoublePlayerMsg();
    m.playerId = list[0] as number | null;
    m.value = list[1] as number | null;
    return m;
  }

  toList(): Array<Object | null> {
    const list: Array<Object | null> = new Array<Object | null>();
    list.push(this.playerId);
    list.push(this.value);
    return list;
  }
}

export class IntPlayerMsg {
  playerId: number | null = null;
  value: number | null = null;

  static fromList(list: Array<Object | null>): IntPlayerMsg {
    const m = new IntPlayerMsg();
    m.playerId = list[0] as number | null;
    m.value = list[1] as number | null;
    return m;
  }

  toList(): Array<Object | null> {
    const list: Array<Object | null> = new Array<Object | null>();
    list.push(this.playerId);
    list.push(this.value);
    return list;
  }
}

export class FTXVodPlayConfigPlayerMsg {
  playerId: number | null = null;
  connectRetryCount: number | null = null;
  connectRetryInterval: number | null = null;
  timeout: number | null = null;
  playerType: number | null = null;
  headers: Map<string | null, string | null> | null = null;
  enableAccurateSeek: boolean | null = null;
  autoRotate: boolean | null = null;
  smoothSwitchBitrate: boolean | null = null;
  cacheMp4ExtName: string | null = null;
  progressInterval: number | null = null;
  maxBufferSize: number | null = null;
  maxPreloadSize: number | null = null;
  firstStartPlayBufferTime: number | null = null;
  nextStartPlayBufferTime: number | null = null;
  overlayKey: string | null = null;
  overlayIv: string | null = null;
  extInfoMap: Map<string | null, Object | null> | null = null;
  enableRenderProcess: boolean | null = null;
  preferredResolution: number | null = null;
  mediaType: number | null = null;
  encryptedMp4Level: number | null = null;
  preferAudioTrack: string | null = null;

  static fromList(list: Array<Object | null>): FTXVodPlayConfigPlayerMsg {
    const m = new FTXVodPlayConfigPlayerMsg();
    m.playerId = list[0] as number | null;
    m.connectRetryCount = list[1] as number | null;
    m.connectRetryInterval = list[2] as number | null;
    m.timeout = list[3] as number | null;
    m.playerType = list[4] as number | null;
    m.headers = list[5] as Map<string | null, string | null> | null;
    m.enableAccurateSeek = list[6] as boolean | null;
    m.autoRotate = list[7] as boolean | null;
    m.smoothSwitchBitrate = list[8] as boolean | null;
    m.cacheMp4ExtName = list[9] as string | null;
    m.progressInterval = list[10] as number | null;
    m.maxBufferSize = list[11] as number | null;
    m.maxPreloadSize = list[12] as number | null;
    m.firstStartPlayBufferTime = list[13] as number | null;
    m.nextStartPlayBufferTime = list[14] as number | null;
    m.overlayKey = list[15] as string | null;
    m.overlayIv = list[16] as string | null;
    m.extInfoMap = list[17] as Map<string | null, Object | null> | null;
    m.enableRenderProcess = list[18] as boolean | null;
    m.preferredResolution = list[19] as number | null;
    m.mediaType = list[20] as number | null;
    m.encryptedMp4Level = list[21] as number | null;
    m.preferAudioTrack = list[22] as string | null;
    return m;
  }

  toList(): Array<Object | null> {
    const list: Array<Object | null> = new Array<Object | null>();
    list.push(this.playerId);
    list.push(this.connectRetryCount);
    list.push(this.connectRetryInterval);
    list.push(this.timeout);
    list.push(this.playerType);
    list.push(this.headers);
    list.push(this.enableAccurateSeek);
    list.push(this.autoRotate);
    list.push(this.smoothSwitchBitrate);
    list.push(this.cacheMp4ExtName);
    list.push(this.progressInterval);
    list.push(this.maxBufferSize);
    list.push(this.maxPreloadSize);
    list.push(this.firstStartPlayBufferTime);
    list.push(this.nextStartPlayBufferTime);
    list.push(this.overlayKey);
    list.push(this.overlayIv);
    list.push(this.extInfoMap);
    list.push(this.enableRenderProcess);
    list.push(this.preferredResolution);
    list.push(this.mediaType);
    list.push(this.encryptedMp4Level);
    list.push(this.preferAudioTrack);
    return list;
  }
}

export class FTXLivePlayConfigPlayerMsg {
  playerId: number | null = null;
  cacheTime: number | null = null;
  maxAutoAdjustCacheTime: number | null = null;
  minAutoAdjustCacheTime: number | null = null;
  videoBlockThreshold: number | null = null;
  connectRetryCount: number | null = null;
  connectRetryInterval: number | null = null;
  autoAdjustCacheTime: boolean | null = null;
  enableAec: boolean | null = null;
  enableMessage: boolean | null = null;
  enableMetaData: boolean | null = null;
  flvSessionKey: string | null = null;

  static fromList(list: Array<Object | null>): FTXLivePlayConfigPlayerMsg {
    const m = new FTXLivePlayConfigPlayerMsg();
    m.playerId = list[0] as number | null;
    m.cacheTime = list[1] as number | null;
    m.maxAutoAdjustCacheTime = list[2] as number | null;
    m.minAutoAdjustCacheTime = list[3] as number | null;
    m.videoBlockThreshold = list[4] as number | null;
    m.connectRetryCount = list[5] as number | null;
    m.connectRetryInterval = list[6] as number | null;
    m.autoAdjustCacheTime = list[7] as boolean | null;
    m.enableAec = list[8] as boolean | null;
    m.enableMessage = list[9] as boolean | null;
    m.enableMetaData = list[10] as boolean | null;
    m.flvSessionKey = list[11] as string | null;
    return m;
  }

  toList(): Array<Object | null> {
    const list: Array<Object | null> = new Array<Object | null>();
    list.push(this.playerId);
    list.push(this.cacheTime);
    list.push(this.maxAutoAdjustCacheTime);
    list.push(this.minAutoAdjustCacheTime);
    list.push(this.videoBlockThreshold);
    list.push(this.connectRetryCount);
    list.push(this.connectRetryInterval);
    list.push(this.autoAdjustCacheTime);
    list.push(this.enableAec);
    list.push(this.enableMessage);
    list.push(this.enableMetaData);
    list.push(this.flvSessionKey);
    return list;
  }
}

export class TXVodDownloadMediaMsg {
  playPath: string | null = null;
  progress: number | null = null;
  downloadState: number | null = null;
  userName: string | null = null;
  duration: number | null = null;
  playableDuration: number | null = null;
  size: number | null = null;
  downloadSize: number | null = null;
  url: string | null = null;
  appId: number | null = null;
  fileId: string | null = null;
  pSign: string | null = null;
  quality: number | null = null;
  token: string | null = null;
  speed: number | null = null;
  isResourceBroken: boolean | null = null;
  encryptedMp4Level: number | null = null;

  static fromList(list: Array<Object | null>): TXVodDownloadMediaMsg {
    const m = new TXVodDownloadMediaMsg();
    m.playPath = list[0] as string | null;
    m.progress = list[1] as number | null;
    m.downloadState = list[2] as number | null;
    m.userName = list[3] as string | null;
    m.duration = list[4] as number | null;
    m.playableDuration = list[5] as number | null;
    m.size = list[6] as number | null;
    m.downloadSize = list[7] as number | null;
    m.url = list[8] as string | null;
    m.appId = list[9] as number | null;
    m.fileId = list[10] as string | null;
    m.pSign = list[11] as string | null;
    m.quality = list[12] as number | null;
    m.token = list[13] as string | null;
    m.speed = list[14] as number | null;
    m.isResourceBroken = list[15] as boolean | null;
    m.encryptedMp4Level = list[16] as number | null;
    return m;
  }

  toList(): Array<Object | null> {
    const list: Array<Object | null> = new Array<Object | null>();
    list.push(this.playPath);
    list.push(this.progress);
    list.push(this.downloadState);
    list.push(this.userName);
    list.push(this.duration);
    list.push(this.playableDuration);
    list.push(this.size);
    list.push(this.downloadSize);
    list.push(this.url);
    list.push(this.appId);
    list.push(this.fileId);
    list.push(this.pSign);
    list.push(this.quality);
    list.push(this.token);
    list.push(this.speed);
    list.push(this.isResourceBroken);
    list.push(this.encryptedMp4Level);
    return list;
  }
}

export class TXDownloadListMsg {
  infoList: Array<TXVodDownloadMediaMsg | null> | null = null;

  static fromList(list: Array<Object | null>): TXDownloadListMsg {
    const m = new TXDownloadListMsg();
    m.infoList = list[0] as Array<TXVodDownloadMediaMsg | null> | null;
    return m;
  }

  toList(): Array<Object | null> {
    const list: Array<Object | null> = new Array<Object | null>();
    list.push(this.infoList);
    return list;
  }
}

export class UInt8ListMsg {
  value: Uint8Array | null = null;

  static fromList(list: Array<Object | null>): UInt8ListMsg {
    const m = new UInt8ListMsg();
    m.value = list[0] as Uint8Array | null;
    return m;
  }

  toList(): Array<Object | null> {
    const list: Array<Object | null> = new Array<Object | null>();
    list.push(this.value);
    return list;
  }
}

export class ListMsg {
  value: Array<Object | null> | null = null;

  static fromList(list: Array<Object | null>): ListMsg {
    const m = new ListMsg();
    m.value = list[0] as Array<Object | null> | null;
    return m;
  }

  toList(): Array<Object | null> {
    const list: Array<Object | null> = new Array<Object | null>();
    list.push(this.value);
    return list;
  }
}

export class BoolMsg {
  value: boolean | null = null;

  static fromList(list: Array<Object | null>): BoolMsg {
    const m = new BoolMsg();
    m.value = list[0] as boolean | null;
    return m;
  }

  toList(): Array<Object | null> {
    const list: Array<Object | null> = new Array<Object | null>();
    list.push(this.value);
    return list;
  }
}

export class IntMsg {
  value: number | null = null;

  static fromList(list: Array<Object | null>): IntMsg {
    const m = new IntMsg();
    m.value = list[0] as number | null;
    return m;
  }

  toList(): Array<Object | null> {
    const list: Array<Object | null> = new Array<Object | null>();
    list.push(this.value);
    return list;
  }
}

export class StringMsg {
  value: string | null = null;

  static fromList(list: Array<Object | null>): StringMsg {
    const m = new StringMsg();
    m.value = list[0] as string | null;
    return m;
  }

  toList(): Array<Object | null> {
    const list: Array<Object | null> = new Array<Object | null>();
    list.push(this.value);
    return list;
  }
}

export class CachePathMsg {
  androidAbsolutePath: string | null = null;
  iOSAbsolutePath: string | null = null;

  static fromList(list: Array<Object | null>): CachePathMsg {
    const m = new CachePathMsg();
    m.androidAbsolutePath = list[0] as string | null;
    m.iOSAbsolutePath = list[1] as string | null;
    return m;
  }

  toList(): Array<Object | null> {
    const list: Array<Object | null> = new Array<Object | null>();
    list.push(this.androidAbsolutePath);
    list.push(this.iOSAbsolutePath);
    return list;
  }
}

export class DoubleMsg {
  value: number | null = null;

  static fromList(list: Array<Object | null>): DoubleMsg {
    const m = new DoubleMsg();
    m.value = list[0] as number | null;
    return m;
  }

  toList(): Array<Object | null> {
    const list: Array<Object | null> = new Array<Object | null>();
    list.push(this.value);
    return list;
  }
}

export class PreLoadMsg {
  playUrl: string | null = null;
  preloadSizeMB: number | null = null;
  preferredResolution: number | null = null;
  encryptedMp4Level: number | null = null;

  static fromList(list: Array<Object | null>): PreLoadMsg {
    const m = new PreLoadMsg();
    m.playUrl = list[0] as string | null;
    m.preloadSizeMB = list[1] as number | null;
    m.preferredResolution = list[2] as number | null;
    m.encryptedMp4Level = list[3] as number | null;
    return m;
  }

  toList(): Array<Object | null> {
    const list: Array<Object | null> = new Array<Object | null>();
    list.push(this.playUrl);
    list.push(this.preloadSizeMB);
    list.push(this.preferredResolution);
    list.push(this.encryptedMp4Level);
    return list;
  }
}

export class PreLoadInfoMsg {
  appId: number | null = null;
  fileId: string | null = null;
  pSign: string | null = null;
  playUrl: string | null = null;
  preloadSizeMB: number | null = null;
  preferredResolution: number | null = null;
  tmpPreloadTaskId: number | null = null;
  httpHeader: Map<string | null, string | null> | null = null;
  encryptedMp4Level: number | null = null;

  static fromList(list: Array<Object | null>): PreLoadInfoMsg {
    const m = new PreLoadInfoMsg();
    m.appId = list[0] as number | null;
    m.fileId = list[1] as string | null;
    m.pSign = list[2] as string | null;
    m.playUrl = list[3] as string | null;
    m.preloadSizeMB = list[4] as number | null;
    m.preferredResolution = list[5] as number | null;
    m.tmpPreloadTaskId = list[6] as number | null;
    m.httpHeader = list[7] as Map<string | null, string | null> | null;
    m.encryptedMp4Level = list[8] as number | null;
    return m;
  }

  toList(): Array<Object | null> {
    const list: Array<Object | null> = new Array<Object | null>();
    list.push(this.appId);
    list.push(this.fileId);
    list.push(this.pSign);
    list.push(this.playUrl);
    list.push(this.preloadSizeMB);
    list.push(this.preferredResolution);
    list.push(this.tmpPreloadTaskId);
    list.push(this.httpHeader);
    list.push(this.encryptedMp4Level);
    return list;
  }
}

export class MapMsg {
  map: Map<string | null, string | null> | null = null;

  static fromList(list: Array<Object | null>): MapMsg {
    const m = new MapMsg();
    m.map = list[0] as Map<string | null, string | null> | null;
    return m;
  }

  toList(): Array<Object | null> {
    const list: Array<Object | null> = new Array<Object | null>();
    list.push(this.map);
    return list;
  }
}

export class SubTitlePlayerMsg {
  url: string = '';
  name: string = '';
  mimeType: string | null = null;
  playerId: number | null = null;

  static fromList(list: Array<Object | null>): SubTitlePlayerMsg {
    const m = new SubTitlePlayerMsg();
    m.url = list[0] as string;
    m.name = list[1] as string;
    m.mimeType = list[2] as string | null;
    m.playerId = list[3] as number | null;
    return m;
  }

  toList(): Array<Object | null> {
    const list: Array<Object | null> = new Array<Object | null>();
    list.push(this.url);
    list.push(this.name);
    list.push(this.mimeType);
    list.push(this.playerId);
    return list;
  }
}

export class SubTitleRenderModelPlayerMsg {
  canvasWidth: number | null = null;
  canvasHeight: number | null = null;
  familyName: string | null = null;
  fontSize: number | null = null;
  fontScale: number | null = null;
  fontColor: number | null = null;
  isBondFontStyle: boolean | null = null;
  outlineWidth: number | null = null;
  outlineColor: number | null = null;
  lineSpace: number | null = null;
  startMargin: number | null = null;
  endMargin: number | null = null;
  verticalMargin: number | null = null;
  playerId: number | null = null;

  static fromList(list: Array<Object | null>): SubTitleRenderModelPlayerMsg {
    const m = new SubTitleRenderModelPlayerMsg();
    m.canvasWidth = list[0] as number | null;
    m.canvasHeight = list[1] as number | null;
    m.familyName = list[2] as string | null;
    m.fontSize = list[3] as number | null;
    m.fontScale = list[4] as number | null;
    m.fontColor = list[5] as number | null;
    m.isBondFontStyle = list[6] as boolean | null;
    m.outlineWidth = list[7] as number | null;
    m.outlineColor = list[8] as number | null;
    m.lineSpace = list[9] as number | null;
    m.startMargin = list[10] as number | null;
    m.endMargin = list[11] as number | null;
    m.verticalMargin = list[12] as number | null;
    m.playerId = list[13] as number | null;
    return m;
  }

  toList(): Array<Object | null> {
    const list: Array<Object | null> = new Array<Object | null>();
    list.push(this.canvasWidth);
    list.push(this.canvasHeight);
    list.push(this.familyName);
    list.push(this.fontSize);
    list.push(this.fontScale);
    list.push(this.fontColor);
    list.push(this.isBondFontStyle);
    list.push(this.outlineWidth);
    list.push(this.outlineColor);
    list.push(this.lineSpace);
    list.push(this.startMargin);
    list.push(this.endMargin);
    list.push(this.verticalMargin);
    list.push(this.playerId);
    return list;
  }
}

export class StringOptionPlayerMsg {
  key: string | null = null;
  value: Array<Object | null> | null = null;
  playerId: number | null = null;

  static fromList(list: Array<Object | null>): StringOptionPlayerMsg {
    const m = new StringOptionPlayerMsg();
    m.key = list[0] as string | null;
    m.value = list[1] as Array<Object | null> | null;
    m.playerId = list[2] as number | null;
    return m;
  }

  toList(): Array<Object | null> {
    const list: Array<Object | null> = new Array<Object | null>();
    list.push(this.key);
    list.push(this.value);
    list.push(this.playerId);
    return list;
  }
}

// ====================== PigeonCodec ======================

/**
 * 与 SuperPlayer Android FtxMessages.PigeonCodec / iOS PigeonCodec 二进制兼容。
 * typeId 129~155 各代表一个数据类。
 */
export class PigeonCodec extends StandardMessageCodec {
  public static readonly INSTANCE: PigeonCodec = new PigeonCodec();

  readValueOfType(type: number, buffer: ByteBuffer): Object | null {
    switch (type) {
      case 129:
        return PlayerMsg.fromList(super.readValue(buffer) as Array<Object | null>);
      case 130:
        return LicenseMsg.fromList(super.readValue(buffer) as Array<Object | null>);
      case 131:
        return TXPlayInfoParamsPlayerMsg.fromList(super.readValue(buffer) as Array<Object | null>);
      case 132:
        return TXPlayerDrmMsg.fromList(super.readValue(buffer) as Array<Object | null>);
      case 133:
        return PipParamsPlayerMsg.fromList(super.readValue(buffer) as Array<Object | null>);
      case 134:
        return StringListPlayerMsg.fromList(super.readValue(buffer) as Array<Object | null>);
      case 135:
        return BoolPlayerMsg.fromList(super.readValue(buffer) as Array<Object | null>);
      case 136:
        return StringPlayerMsg.fromList(super.readValue(buffer) as Array<Object | null>);
      case 137:
        return DoublePlayerMsg.fromList(super.readValue(buffer) as Array<Object | null>);
      case 138:
        return IntPlayerMsg.fromList(super.readValue(buffer) as Array<Object | null>);
      case 139:
        return FTXVodPlayConfigPlayerMsg.fromList(super.readValue(buffer) as Array<Object | null>);
      case 140:
        return FTXLivePlayConfigPlayerMsg.fromList(super.readValue(buffer) as Array<Object | null>);
      case 141:
        return TXVodDownloadMediaMsg.fromList(super.readValue(buffer) as Array<Object | null>);
      case 142:
        return TXDownloadListMsg.fromList(super.readValue(buffer) as Array<Object | null>);
      case 143:
        return UInt8ListMsg.fromList(super.readValue(buffer) as Array<Object | null>);
      case 144:
        return ListMsg.fromList(super.readValue(buffer) as Array<Object | null>);
      case 145:
        return BoolMsg.fromList(super.readValue(buffer) as Array<Object | null>);
      case 146:
        return IntMsg.fromList(super.readValue(buffer) as Array<Object | null>);
      case 147:
        return StringMsg.fromList(super.readValue(buffer) as Array<Object | null>);
      case 148:
        return CachePathMsg.fromList(super.readValue(buffer) as Array<Object | null>);
      case 149:
        return DoubleMsg.fromList(super.readValue(buffer) as Array<Object | null>);
      case 150:
        return PreLoadMsg.fromList(super.readValue(buffer) as Array<Object | null>);
      case 151:
        return PreLoadInfoMsg.fromList(super.readValue(buffer) as Array<Object | null>);
      case 152:
        return MapMsg.fromList(super.readValue(buffer) as Array<Object | null>);
      case 153:
        return SubTitlePlayerMsg.fromList(super.readValue(buffer) as Array<Object | null>);
      case 154:
        return SubTitleRenderModelPlayerMsg.fromList(super.readValue(buffer) as Array<Object | null>);
      case 155:
        return StringOptionPlayerMsg.fromList(super.readValue(buffer) as Array<Object | null>);
      default:
        return super.readValueOfType(type, buffer);
    }
  }

  writeValue(stream: ByteBuffer, value: Object | null): Object | null {
    if (value instanceof PlayerMsg) {
      stream.writeInt8(129);
      return super.writeValue(stream, value.toList());
    } else if (value instanceof LicenseMsg) {
      stream.writeInt8(130);
      return super.writeValue(stream, value.toList());
    } else if (value instanceof TXPlayInfoParamsPlayerMsg) {
      stream.writeInt8(131);
      return super.writeValue(stream, value.toList());
    } else if (value instanceof TXPlayerDrmMsg) {
      stream.writeInt8(132);
      return super.writeValue(stream, value.toList());
    } else if (value instanceof PipParamsPlayerMsg) {
      stream.writeInt8(133);
      return super.writeValue(stream, value.toList());
    } else if (value instanceof StringListPlayerMsg) {
      stream.writeInt8(134);
      return super.writeValue(stream, value.toList());
    } else if (value instanceof BoolPlayerMsg) {
      stream.writeInt8(135);
      return super.writeValue(stream, value.toList());
    } else if (value instanceof StringPlayerMsg) {
      stream.writeInt8(136);
      return super.writeValue(stream, value.toList());
    } else if (value instanceof DoublePlayerMsg) {
      stream.writeInt8(137);
      return super.writeValue(stream, value.toList());
    } else if (value instanceof IntPlayerMsg) {
      stream.writeInt8(138);
      return super.writeValue(stream, value.toList());
    } else if (value instanceof FTXVodPlayConfigPlayerMsg) {
      stream.writeInt8(139);
      return super.writeValue(stream, value.toList());
    } else if (value instanceof FTXLivePlayConfigPlayerMsg) {
      stream.writeInt8(140);
      return super.writeValue(stream, value.toList());
    } else if (value instanceof TXVodDownloadMediaMsg) {
      stream.writeInt8(141);
      return super.writeValue(stream, value.toList());
    } else if (value instanceof TXDownloadListMsg) {
      stream.writeInt8(142);
      return super.writeValue(stream, value.toList());
    } else if (value instanceof UInt8ListMsg) {
      stream.writeInt8(143);
      return super.writeValue(stream, value.toList());
    } else if (value instanceof ListMsg) {
      stream.writeInt8(144);
      return super.writeValue(stream, value.toList());
    } else if (value instanceof BoolMsg) {
      stream.writeInt8(145);
      return super.writeValue(stream, value.toList());
    } else if (value instanceof IntMsg) {
      stream.writeInt8(146);
      return super.writeValue(stream, value.toList());
    } else if (value instanceof StringMsg) {
      stream.writeInt8(147);
      return super.writeValue(stream, value.toList());
    } else if (value instanceof CachePathMsg) {
      stream.writeInt8(148);
      return super.writeValue(stream, value.toList());
    } else if (value instanceof DoubleMsg) {
      stream.writeInt8(149);
      return super.writeValue(stream, value.toList());
    } else if (value instanceof PreLoadMsg) {
      stream.writeInt8(150);
      return super.writeValue(stream, value.toList());
    } else if (value instanceof PreLoadInfoMsg) {
      stream.writeInt8(151);
      return super.writeValue(stream, value.toList());
    } else if (value instanceof MapMsg) {
      stream.writeInt8(152);
      return super.writeValue(stream, value.toList());
    } else if (value instanceof SubTitlePlayerMsg) {
      stream.writeInt8(153);
      return super.writeValue(stream, value.toList());
    } else if (value instanceof SubTitleRenderModelPlayerMsg) {
      stream.writeInt8(154);
      return super.writeValue(stream, value.toList());
    } else if (value instanceof StringOptionPlayerMsg) {
      stream.writeInt8(155);
      return super.writeValue(stream, value.toList());
    } else {
      return super.writeValue(stream, value);
    }
  }
}
