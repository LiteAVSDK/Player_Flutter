/*
 * Copyright (c) 2026 Tencent. All rights reserved.
 *
 * SuperPlayerPlugin：鸿蒙 Flutter 插件入口。
 *
 * 职责：
 *  - 实现 TXFlutterSuperPlayerPluginAPI（全局插件方法）
 *  - 实现 TXFlutterNativeAPI（系统能力：亮度/音量/PIP 探测）
 *  - 注册 PlatformViewFactory（FTXRenderViewType）
 *  - 维护 playerId → FTXBasePlayer 实例 Map
 *  - 维护 V2TXLivePremier 全局观察者，license 加载结果转发到 TXPluginFlutterAPI.onSDKListener
 */

import {
  FlutterPlugin,
  FlutterPluginBinding,
  AbilityAware,
  AbilityPluginBinding,
  TextureRegistry,
} from '@ohos/flutter_ohos';
import {
  getV2TXLivePremierShareInstance,
  V2TXLivePremierObserver,
  TXVodGlobalSetting,
  TXLiteAVBase,
} from '@tencentcloud/liteavsdk_professional';
import { common } from '@kit.AbilityKit';
import { FTXLog } from './common/FTXLog';
import { FTXEvent } from './common/FTXEvent';
import { FtxTextureRegistry } from './common/FtxTextureRegistry';
import {
  TXFlutterSuperPlayerPluginAPI,
  TXFlutterSuperPlayerPluginAPISetup,
  TXFlutterNativeAPI,
  TXFlutterNativeAPISetup,
  TXPluginFlutterAPICaller,
  TXPipFlutterAPICaller,
} from './messages/FtxApiPlugin';
import {
  StringMsg,
  PlayerMsg,
  BoolMsg,
  IntMsg,
  DoubleMsg,
  CachePathMsg,
  LicenseMsg,
} from './messages/FtxMessages';
import { FTXBasePlayer } from './player/FTXBasePlayer';
import { FTXVodPlayer } from './player/FTXVodPlayer';
import { FTXLivePlayer } from './player/FTXLivePlayer';
import { FTXDownloadManager } from './download/FTXDownloadManager';
import { FTXRenderViewFactory } from './ui/render/FTXRenderViewFactory';

const TAG = 'SuperPlayerPlugin';
const PLUGIN_VERSION = '13.3.1-ohos-0.1.0';

export default class SuperPlayerPlugin
  implements FlutterPlugin, AbilityAware, TXFlutterSuperPlayerPluginAPI, TXFlutterNativeAPI {

  private binding: FlutterPluginBinding | null = null;
  private abilityContext: common.UIAbilityContext | null = null;
  private renderViewFactory: FTXRenderViewFactory | null = null;
  private textureRegistry: TextureRegistry | null = null;
  private downloadManager: FTXDownloadManager | null = null;
  private pluginFlutterApi: TXPluginFlutterAPICaller | null = null;
  private pipFlutterApi: TXPipFlutterAPICaller | null = null;

  private readonly players: Map<number, FTXBasePlayer> = new Map<number, FTXBasePlayer>();
  private nextPlayerId: number = 1;
  /** textureId -> timer id; textures kept alive briefly after their bound player stopped. */
  private readonly pendingTextureUnregisters: Map<number, number> = new Map<number, number>();

  static getRenderViewFactoryFromInstance(plugin: SuperPlayerPlugin): FTXRenderViewFactory | null {
    return plugin.renderViewFactory;
  }

  getRenderViewFactory(): FTXRenderViewFactory | null {
    return this.renderViewFactory;
  }

  getUniqueClassName(): string {
    return 'SuperPlayerPlugin';
  }

  // =============================================================
  // FlutterPlugin lifecycle
  // =============================================================

  onAttachedToEngine(binding: FlutterPluginBinding): void {
    FTXLog.i(TAG, `onAttachedToEngine, version=${PLUGIN_VERSION}`);
    this.binding = binding;
    this.textureRegistry = binding.getTextureRegistry();
    const messenger = binding.getBinaryMessenger();

    // 注册 PlatformViewFactory
    this.renderViewFactory = new FTXRenderViewFactory(messenger);
    binding.getPlatformViewRegistry().registerViewFactory(
      FTXEvent.FTX_RENDER_VIEW, this.renderViewFactory);

    // 注册全局 HostApi
    TXFlutterSuperPlayerPluginAPISetup.setUp(messenger, this);
    TXFlutterNativeAPISetup.setUp(messenger, this);

    // 注册 download 全局
    this.downloadManager = new FTXDownloadManager(messenger);

    // FlutterApi caller（鸿蒙 → Dart）
    this.pluginFlutterApi = new TXPluginFlutterAPICaller(messenger);
    this.pipFlutterApi = new TXPipFlutterAPICaller(messenger);

    // 注：V2TXLivePremier 观察者需要 UIAbilityContext 才能注册，延迟到 onAttachedToAbility 安装。
  }

  onDetachedFromEngine(_binding: FlutterPluginBinding): void {
    FTXLog.i(TAG, 'onDetachedFromEngine');
    if (this.binding !== null) {
      const messenger = this.binding.getBinaryMessenger();
      TXFlutterSuperPlayerPluginAPISetup.setUp(messenger, null);
      TXFlutterNativeAPISetup.setUp(messenger, null);
    }
    if (this.downloadManager !== null) {
      this.downloadManager.destroy();
      this.downloadManager = null;
    }
    this.pendingTextureUnregisters.forEach((timer: number) => clearTimeout(timer));
    this.pendingTextureUnregisters.clear();
    this.players.forEach((p: FTXBasePlayer) => p.destroy());
    this.players.clear();
    this.pluginFlutterApi = null;
    this.pipFlutterApi = null;
    this.renderViewFactory = null;
    this.textureRegistry = null;
    this.binding = null;
  }

  // =============================================================
  // AbilityAware lifecycle —— 拿到 UIAbilityContext 后再初始化 LiteAVSDK
  // =============================================================

  onAttachedToAbility(binding: AbilityPluginBinding): void {
    FTXLog.i(TAG, 'onAttachedToAbility');
    this.abilityContext = binding.getAbility().context;
    // 安装 V2TXLivePremier 观察者，license 加载结果转发给 Dart
    this.installPremierObserver();
  }

  onDetachedFromAbility(): void {
    FTXLog.i(TAG, 'onDetachedFromAbility');
    this.abilityContext = null;
  }

  /** 拿到 LiteAVSDK 可用的 UIAbilityContext，优先取 onAttachedToAbility 缓存的实例。 */
  private getAbilityContext(): common.Context {
    if (this.abilityContext !== null) {
      return this.abilityContext;
    }
    return getContext() as common.Context;
  }

  private installPremierObserver(): void {
    try {
      const ctx = this.getAbilityContext();
      const observer: V2TXLivePremierObserver = {
        onLicenceLoaded: (result: number, reason: string) => {
          FTXLog.i(TAG, `onLicenceLoaded result=${result} reason=${reason}`);
          const m = new Map<string, Object | null>();
          m.set('event', FTXEvent.EVENT_ON_LICENCE_LOADED);
          m.set(FTXEvent.EVENT_RESULT, result);
          m.set(FTXEvent.EVENT_REASON, reason);
          this.pluginFlutterApi?.onSDKListener(m);
        },
      };
      getV2TXLivePremierShareInstance(ctx).setObserver(observer);
    } catch (e) {
      FTXLog.e(TAG, `installPremierObserver failed: ${(e as Error).message}`);
    }
  }

  // =============================================================
  // TXFlutterSuperPlayerPluginAPI
  // =============================================================

  getPlatformVersion(): StringMsg {
    const m = new StringMsg();
    m.value = `OpenHarmony Plugin ${PLUGIN_VERSION}`;
    return m;
  }

  createVodPlayer(onlyAudio: boolean): PlayerMsg {
    if (this.binding === null) {
      throw new Error('plugin not attached to engine');
    }
    if (this.textureRegistry === null) {
      throw new Error('textureRegistry not ready');
    }
    const id = this.nextPlayerId++;
    const player = new FTXVodPlayer(
      this.binding.getBinaryMessenger(),
      id,
      onlyAudio,
      this.renderViewFactory!,
      this.textureRegistry,
    );
    this.players.set(id, player);
    const m = new PlayerMsg();
    m.playerId = id;
    return m;
  }

  createLivePlayer(onlyAudio: boolean): PlayerMsg {
    if (this.binding === null) {
      throw new Error('plugin not attached to engine');
    }
    if (this.textureRegistry === null) {
      throw new Error('textureRegistry not ready');
    }
    const id = this.nextPlayerId++;
    const player = new FTXLivePlayer(this.binding.getBinaryMessenger(), id, onlyAudio, this.textureRegistry);
    this.players.set(id, player);
    const m = new PlayerMsg();
    m.playerId = id;
    return m;
  }

  createOhosRenderView(): IntMsg {
    const m = new IntMsg();
    m.value = -1;
    if (this.textureRegistry === null) {
      FTXLog.e(TAG, 'createOhosRenderView: textureRegistry not ready');
      return m;
    }
    try {
      const textureId = this.textureRegistry.getTextureId();
      const entry = this.textureRegistry.registerTexture(textureId);
      // Pre-set the buffer size so ImageExternalTexture can get frames before the resolution event arrives.
      this.textureRegistry.setTextureBufferSize(textureId, 1280, 720);
      FtxTextureRegistry.put(textureId, entry);
      m.value = textureId;
      FTXLog.i(TAG, `createOhosRenderView textureId=${textureId}`);
    } catch (e) {
      FTXLog.e(TAG, `createOhosRenderView failed: ${(e as Error).message}`);
    }
    return m;
  }

  destroyOhosRenderView(textureId: IntMsg): void {
    const id = textureId.value;
    if (typeof id !== 'number' || this.textureRegistry === null) {
      return;
    }
    // Stop players bound to this texture first: the SDK render thread keeps calling
    // eglSwapBuffers on the texture surface, and destroying the surface underneath it
    // crashes (SIGSEGV in GetBufferHandleFromNative).
    let detached = false;
    this.players.forEach((p: FTXBasePlayer) => {
      if (p.onRenderViewDestroyed(id)) {
        detached = true;
      }
    });
    if (!detached) {
      this.unregisterRenderTexture(id);
      return;
    }
    // SDK stop/teardown is asynchronous; keep the surface alive briefly so the render
    // thread has exited before the Flutter texture is unregistered.
    const timer = setTimeout(() => {
      this.pendingTextureUnregisters.delete(id);
      this.unregisterRenderTexture(id);
    }, 300);
    this.pendingTextureUnregisters.set(id, timer);
  }

  private unregisterRenderTexture(id: number): void {
    if (this.textureRegistry === null) {
      return;
    }
    try {
      this.textureRegistry.unregisterTexture(id);
    } catch (e) {
      FTXLog.w(TAG, `destroyOhosRenderView unregisterTexture ignored: ${(e as Error).message}`);
    }
    FtxTextureRegistry.remove(id);
    FTXLog.i(TAG, `destroyOhosRenderView textureId=${id}`);
  }

  setConsoleEnabled(_enabled: BoolMsg): void {}

  releasePlayer(playerIdMsg: PlayerMsg): void {
    const id = playerIdMsg.playerId;
    if (id === null || id === undefined) {
      return;
    }
    const player = this.players.get(id);
    if (player !== undefined) {
      player.destroy();
      this.players.delete(id);
    }
  }

  setGlobalMaxCacheSize(size: IntMsg): void {
    const v = size.value;
    if (typeof v === 'number') {
      try {
        TXVodGlobalSetting.setMaxCacheSize(v);
      } catch (e) {
        FTXLog.e(TAG, `setGlobalMaxCacheSize failed: ${(e as Error).message}`);
      }
    }
  }

  setGlobalCacheFolderPath(postfixPath: StringMsg): BoolMsg {
    const result = new BoolMsg();
    result.value = false;
    const postfix = postfixPath.value;
    if (typeof postfix !== 'string' || postfix.length === 0) {
      return result;
    }
    try {
      const ctx = this.getAbilityContext();
      const baseDir = ctx?.filesDir ?? '';
      const fullPath = baseDir.length > 0 ? `${baseDir}/${postfix}` : postfix;
      TXVodGlobalSetting.setCacheFolderPath(fullPath);
      result.value = true;
    } catch (e) {
      FTXLog.e(TAG, `setGlobalCacheFolderPath failed: ${(e as Error).message}`);
    }
    return result;
  }

  setGlobalCacheFolderCustomPath(cacheMsg: CachePathMsg): BoolMsg {
    const result = new BoolMsg();
    result.value = false;
    // OHOS 端复用 androidAbsolutePath 字段（一期约定）
    const path = cacheMsg.androidAbsolutePath;
    if (typeof path === 'string' && path.length > 0) {
      try {
        TXVodGlobalSetting.setCacheFolderPath(path);
        result.value = true;
      } catch (e) {
        FTXLog.e(TAG, `setGlobalCacheFolderCustomPath failed: ${(e as Error).message}`);
      }
    }
    return result;
  }

  setGlobalLicense(licenseMsg: LicenseMsg): void {
    const url = licenseMsg.licenseUrl ?? '';
    const key = licenseMsg.licenseKey ?? '';
    FTXLog.i(TAG, `setGlobalLicense urlLen=${url.length} keyLen=${key.length} url=${url} key=${key}`);
    try {
      const ctx = this.getAbilityContext();
      getV2TXLivePremierShareInstance(ctx).setLicence(url, key);
      FTXLog.i(TAG, 'setGlobalLicense done');
    } catch (e) {
      FTXLog.e(TAG, `setGlobalLicense failed: ${(e as Error).message}`);
    }
  }

  setLogLevel(_logLevel: IntMsg): void {
    // OHOS SDK 没有等价开关，留空。
  }

  getLiteAVSDKVersion(): StringMsg {
    const m = new StringMsg();
    try {
      const ctx = this.getAbilityContext();
      m.value = getV2TXLivePremierShareInstance(ctx).getSDKVersionStr();
    } catch (e) {
      m.value = '';
      FTXLog.e(TAG, `getLiteAVSDKVersion failed: ${(e as Error).message}`);
    }
    return m;
  }

  setGlobalEnv(envConfig: StringMsg): IntMsg {
    const m = new IntMsg();
    m.value = 0;
    const v = envConfig.value;
    if (typeof v === 'string' && v.length > 0) {
      try {
        TXLiteAVBase.setGlobalEnv(v);
      } catch (e) {
        m.value = -1;
        FTXLog.e(TAG, `setGlobalEnv failed: ${(e as Error).message}`);
      }
    }
    return m;
  }

  startVideoOrientationService(): BoolMsg {
    const m = new BoolMsg(); m.value = false; return m;
  }

  setUserId(msg: StringMsg): void {
    const v = msg.value;
    if (typeof v === 'string') {
      try {
        const ctx = this.getAbilityContext();
        getV2TXLivePremierShareInstance(ctx).setUserId(v);
      } catch (e) {
        FTXLog.e(TAG, `setUserId failed: ${(e as Error).message}`);
      }
    }
  }

  setLicenseFlexibleValid(_msg: BoolMsg): void {
    // OHOS SDK 无对应接口
  }

  setDrmProvisionEnv(_env: number): void {
    // OHOS SDK 无对应接口
  }

  // =============================================================
  // TXFlutterNativeAPI（一期亮度/音量保留 stub，等需要时再接 OHOS @ohos.brightness/@ohos.multimedia.audio）
  // =============================================================

  setBrightness(_brightness: DoubleMsg): void {}
  restorePageBrightness(): void {}

  getBrightness(): DoubleMsg {
    const m = new DoubleMsg(); m.value = -1; return m;
  }

  getSysBrightness(): DoubleMsg {
    const m = new DoubleMsg(); m.value = -1; return m;
  }

  setSystemVolume(_volume: DoubleMsg): void {}

  getSystemVolume(): DoubleMsg {
    const m = new DoubleMsg(); m.value = -1; return m;
  }

  abandonAudioFocus(): void {}
  requestAudioFocus(): void {}

  isDeviceSupportPip(): IntMsg {
    const m = new IntMsg(); m.value = FTXEvent.ERROR_PIP_FEATURE_NOT_SUPPORT; return m;
  }

  registerSysBrightness(_isRegister: BoolMsg): void {}
}
