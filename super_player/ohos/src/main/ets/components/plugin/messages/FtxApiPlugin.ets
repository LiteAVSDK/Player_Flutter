/*
 * Copyright (c) 2026 Tencent. All rights reserved.
 *
 * 全局插件 API 与系统能力 API：
 *  - HostApi: TXFlutterSuperPlayerPluginAPI / TXFlutterNativeAPI
 *  - FlutterApi: TXPluginFlutterAPI / TXPipFlutterAPI
 *
 * channel name 与 SuperPlayer 协议保持一致：dev.flutter.pigeon.super_player.<APIClass>.<method>[.<suffix>]
 */

import { BinaryMessenger } from '@ohos/flutter_ohos';
import {
  PigeonCodec,
  StringMsg,
  PlayerMsg,
  BoolMsg,
  IntMsg,
  DoubleMsg,
  CachePathMsg,
  LicenseMsg,
} from './FtxMessages';
import { invokeFlutterApi, registerHostApi, unregisterHostApi } from './FtxApiHelper';

const PFX = 'dev.flutter.pigeon.super_player.';

// =============================================================
// HostApi: TXFlutterSuperPlayerPluginAPI
// =============================================================

export interface TXFlutterSuperPlayerPluginAPI {
  getPlatformVersion(): StringMsg;
  createVodPlayer(onlyAudio: boolean): PlayerMsg;
  createLivePlayer(onlyAudio: boolean): PlayerMsg;
  createOhosRenderView(): IntMsg;
  destroyOhosRenderView(textureId: IntMsg): void;
  setConsoleEnabled(enabled: BoolMsg): void;
  releasePlayer(playerId: PlayerMsg): void;
  setGlobalMaxCacheSize(size: IntMsg): void;
  setGlobalCacheFolderPath(postfixPath: StringMsg): BoolMsg;
  setGlobalCacheFolderCustomPath(cacheMsg: CachePathMsg): BoolMsg;
  setGlobalLicense(licenseMsg: LicenseMsg): void;
  setLogLevel(logLevel: IntMsg): void;
  getLiteAVSDKVersion(): StringMsg;
  setGlobalEnv(envConfig: StringMsg): IntMsg;
  startVideoOrientationService(): BoolMsg;
  setUserId(msg: StringMsg): void;
  setLicenseFlexibleValid(msg: BoolMsg): void;
  setDrmProvisionEnv(env: number): void;
}

export class TXFlutterSuperPlayerPluginAPISetup {
  private static readonly C = 'TXFlutterSuperPlayerPluginAPI';

  static setUp(
    messenger: BinaryMessenger,
    api: TXFlutterSuperPlayerPluginAPI | null,
    suffix: string = '',
  ): void {
    const sfx = suffix.length === 0 ? '' : '.' + suffix;
    const codec = PigeonCodec.INSTANCE;
    const C = TXFlutterSuperPlayerPluginAPISetup.C;

    const methods: Array<string> = [
      'getPlatformVersion', 'createVodPlayer', 'createLivePlayer',
      'createOhosRenderView', 'destroyOhosRenderView', 'setConsoleEnabled',
      'releasePlayer', 'setGlobalMaxCacheSize', 'setGlobalCacheFolderPath',
      'setGlobalCacheFolderCustomPath', 'setGlobalLicense', 'setLogLevel',
      'getLiteAVSDKVersion', 'setGlobalEnv', 'startVideoOrientationService',
      'setUserId', 'setLicenseFlexibleValid', 'setDrmProvisionEnv',
    ];

    if (api === null) {
      for (const m of methods) {
        unregisterHostApi(messenger, `${PFX}${C}.${m}${sfx}`, codec);
      }
      return;
    }

    registerHostApi(messenger, `${PFX}${C}.getPlatformVersion${sfx}`, codec,
      (_args: Array<Object | null>): Object | null => api.getPlatformVersion());

    registerHostApi(messenger, `${PFX}${C}.createVodPlayer${sfx}`, codec,
      (args: Array<Object | null>): Object | null => api.createVodPlayer(args[0] as boolean));

    registerHostApi(messenger, `${PFX}${C}.createLivePlayer${sfx}`, codec,
      (args: Array<Object | null>): Object | null => api.createLivePlayer(args[0] as boolean));

    registerHostApi(messenger, `${PFX}${C}.createOhosRenderView${sfx}`, codec,
      (_args: Array<Object | null>): Object | null => api.createOhosRenderView());

    registerHostApi(messenger, `${PFX}${C}.destroyOhosRenderView${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.destroyOhosRenderView(args[0] as IntMsg); return null; });

    registerHostApi(messenger, `${PFX}${C}.setConsoleEnabled${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.setConsoleEnabled(args[0] as BoolMsg); return null; });

    registerHostApi(messenger, `${PFX}${C}.releasePlayer${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.releasePlayer(args[0] as PlayerMsg); return null; });

    registerHostApi(messenger, `${PFX}${C}.setGlobalMaxCacheSize${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.setGlobalMaxCacheSize(args[0] as IntMsg); return null; });

    registerHostApi(messenger, `${PFX}${C}.setGlobalCacheFolderPath${sfx}`, codec,
      (args: Array<Object | null>): Object | null => api.setGlobalCacheFolderPath(args[0] as StringMsg));

    registerHostApi(messenger, `${PFX}${C}.setGlobalCacheFolderCustomPath${sfx}`, codec,
      (args: Array<Object | null>): Object | null => api.setGlobalCacheFolderCustomPath(args[0] as CachePathMsg));

    registerHostApi(messenger, `${PFX}${C}.setGlobalLicense${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.setGlobalLicense(args[0] as LicenseMsg); return null; });

    registerHostApi(messenger, `${PFX}${C}.setLogLevel${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.setLogLevel(args[0] as IntMsg); return null; });

    registerHostApi(messenger, `${PFX}${C}.getLiteAVSDKVersion${sfx}`, codec,
      (_args: Array<Object | null>): Object | null => api.getLiteAVSDKVersion());

    registerHostApi(messenger, `${PFX}${C}.setGlobalEnv${sfx}`, codec,
      (args: Array<Object | null>): Object | null => api.setGlobalEnv(args[0] as StringMsg));

    registerHostApi(messenger, `${PFX}${C}.startVideoOrientationService${sfx}`, codec,
      (_args: Array<Object | null>): Object | null => api.startVideoOrientationService());

    registerHostApi(messenger, `${PFX}${C}.setUserId${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.setUserId(args[0] as StringMsg); return null; });

    registerHostApi(messenger, `${PFX}${C}.setLicenseFlexibleValid${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.setLicenseFlexibleValid(args[0] as BoolMsg); return null; });

    registerHostApi(messenger, `${PFX}${C}.setDrmProvisionEnv${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.setDrmProvisionEnv(args[0] as number); return null; });
  }
}

// =============================================================
// HostApi: TXFlutterNativeAPI
// =============================================================

export interface TXFlutterNativeAPI {
  setBrightness(brightness: DoubleMsg): void;
  restorePageBrightness(): void;
  getBrightness(): DoubleMsg;
  getSysBrightness(): DoubleMsg;
  setSystemVolume(volume: DoubleMsg): void;
  getSystemVolume(): DoubleMsg;
  abandonAudioFocus(): void;
  requestAudioFocus(): void;
  isDeviceSupportPip(): IntMsg;
  registerSysBrightness(isRegister: BoolMsg): void;
}

export class TXFlutterNativeAPISetup {
  private static readonly C = 'TXFlutterNativeAPI';

  static setUp(
    messenger: BinaryMessenger,
    api: TXFlutterNativeAPI | null,
    suffix: string = '',
  ): void {
    const sfx = suffix.length === 0 ? '' : '.' + suffix;
    const codec = PigeonCodec.INSTANCE;
    const C = TXFlutterNativeAPISetup.C;
    const methods: Array<string> = [
      'setBrightness', 'restorePageBrightness', 'getBrightness', 'getSysBrightness',
      'setSystemVolume', 'getSystemVolume', 'abandonAudioFocus', 'requestAudioFocus',
      'isDeviceSupportPip', 'registerSysBrightness',
    ];

    if (api === null) {
      for (const m of methods) {
        unregisterHostApi(messenger, `${PFX}${C}.${m}${sfx}`, codec);
      }
      return;
    }

    registerHostApi(messenger, `${PFX}${C}.setBrightness${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.setBrightness(args[0] as DoubleMsg); return null; });

    registerHostApi(messenger, `${PFX}${C}.restorePageBrightness${sfx}`, codec,
      (_args: Array<Object | null>): Object | null => { api.restorePageBrightness(); return null; });

    registerHostApi(messenger, `${PFX}${C}.getBrightness${sfx}`, codec,
      (_args: Array<Object | null>): Object | null => api.getBrightness());

    registerHostApi(messenger, `${PFX}${C}.getSysBrightness${sfx}`, codec,
      (_args: Array<Object | null>): Object | null => api.getSysBrightness());

    registerHostApi(messenger, `${PFX}${C}.setSystemVolume${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.setSystemVolume(args[0] as DoubleMsg); return null; });

    registerHostApi(messenger, `${PFX}${C}.getSystemVolume${sfx}`, codec,
      (_args: Array<Object | null>): Object | null => api.getSystemVolume());

    registerHostApi(messenger, `${PFX}${C}.abandonAudioFocus${sfx}`, codec,
      (_args: Array<Object | null>): Object | null => { api.abandonAudioFocus(); return null; });

    registerHostApi(messenger, `${PFX}${C}.requestAudioFocus${sfx}`, codec,
      (_args: Array<Object | null>): Object | null => { api.requestAudioFocus(); return null; });

    registerHostApi(messenger, `${PFX}${C}.isDeviceSupportPip${sfx}`, codec,
      (_args: Array<Object | null>): Object | null => api.isDeviceSupportPip());

    registerHostApi(messenger, `${PFX}${C}.registerSysBrightness${sfx}`, codec,
      (args: Array<Object | null>): Object | null => { api.registerSysBrightness(args[0] as BoolMsg); return null; });
  }
}

// =============================================================
// FlutterApi: TXPluginFlutterAPI（鸿蒙 → Dart）
// =============================================================

export class TXPluginFlutterAPICaller {
  private static readonly C = 'TXPluginFlutterAPI';
  private readonly messenger: BinaryMessenger;
  private readonly suffix: string;

  constructor(messenger: BinaryMessenger, suffix: string = '') {
    this.messenger = messenger;
    this.suffix = suffix.length === 0 ? '' : '.' + suffix;
  }

  onSDKListener(event: Map<string, Object | null>): void {
    const args: Array<Object | null> = new Array<Object | null>();
    args.push(event);
    invokeFlutterApi(this.messenger,
      `${PFX}${TXPluginFlutterAPICaller.C}.onSDKListener${this.suffix}`,
      PigeonCodec.INSTANCE, args);
  }

  onNativeEvent(event: Map<string, Object | null>): void {
    const args: Array<Object | null> = new Array<Object | null>();
    args.push(event);
    invokeFlutterApi(this.messenger,
      `${PFX}${TXPluginFlutterAPICaller.C}.onNativeEvent${this.suffix}`,
      PigeonCodec.INSTANCE, args);
  }
}

// =============================================================
// FlutterApi: TXPipFlutterAPI（鸿蒙 → Dart）
// =============================================================

export class TXPipFlutterAPICaller {
  private static readonly C = 'TXPipFlutterAPI';
  private readonly messenger: BinaryMessenger;
  private readonly suffix: string;

  constructor(messenger: BinaryMessenger, suffix: string = '') {
    this.messenger = messenger;
    this.suffix = suffix.length === 0 ? '' : '.' + suffix;
  }

  onPipEvent(event: Map<string, Object | null>): void {
    const args: Array<Object | null> = new Array<Object | null>();
    args.push(event);
    invokeFlutterApi(this.messenger,
      `${PFX}${TXPipFlutterAPICaller.C}.onPipEvent${this.suffix}`,
      PigeonCodec.INSTANCE, args);
  }
}
