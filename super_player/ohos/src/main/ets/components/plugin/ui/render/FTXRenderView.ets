/*
 * Copyright (c) 2026 Tencent. All rights reserved.
 *
 * PlatformView 渲染容器。
 *
 * 通过 XComponent (TEXTURE 类型) 给 TXVodPlayer 提供 surface。
 * Flutter PlatformView 走 TextureLayer 模式，要求 XComponent 参与 ArkUI paint 流，
 * 由 BuilderNode 离屏渲染到 Flutter 的 NativeImage NativeWindow 后回传 Flutter 引擎合成。
 * 因此必须用 XComponentType.TEXTURE，不可用 SURFACE（SURFACE 是独立硬件层不走 paint 流）。
 *
 * 平铺模式（renderMode）通过 setXComponentSurfaceRect 控制 surface 实际尺寸：
 *  - ADJUST_RESOLUTION：保持视频比例，等比缩放至完全可见，多余空间留黑（fit）
 *  - FULL_FILL_CONTAINER：保持视频比例，缩放至铺满容器，超出部分裁剪（cover）
 *
 * 平铺模式不依赖宿主 ArkUI 容器尺寸 —— XComponent surface rect 即视图实际渲染区域。
 */

import { BinaryMessenger, PlatformView } from '@ohos/flutter_ohos';
// NOTE: Params is a flutter_ohos internal type (NOT exported from the main package).
// This is the plugin's only deep-path import. The path and the `platformView` field have
// been verified stable from 3.7.x to 3.35.7, but they remain a compatibility risk across
// customer flutter_ohos versions (multi-version CI is the mitigation). Long-term options:
//  - request upstream to export Params from the main package, or
//  - drop FTXRenderView/PlatformViewFactory entirely if live can render via TextureRegistry
//    (currently NOT possible: V2TXLivePlayer has no setVideoRenderTarget, only setRenderView).
import { Params } from '@ohos/flutter_ohos/src/main/ets/plugin/platform/PlatformView';
import { common } from '@kit.AbilityKit';
import { FTXLog } from '../../common/FTXLog';
import { FTXEvent } from '../../common/FTXEvent';
import { FTXPlayerRenderHost } from '../../player/FTXPlayerRenderHost';

const TAG = 'FTXRenderView';

@Builder
function FTXRenderViewBuilder(params: Params) {
  XComponent({
    type: XComponentType.TEXTURE,
    controller: (params.platformView as FTXRenderView).xComponentController,
  })
    .onLoad(() => {
      (params.platformView as FTXRenderView).onXComponentLoad();
    })
    .onDestroy(() => {
      (params.platformView as FTXRenderView).onXComponentDestroy();
    });
}

@Observed
export class FTXRenderView extends PlatformView {
  private readonly viewId: number;
  private readonly renderType: number;
  xComponentController: XComponentController = new XComponentController();
  private surfaceId: string | null = null;
  private host: FTXPlayerRenderHost | null = null;

  // 容器尺寸（XComponent 节点所在容器的逻辑像素，用于平铺计算的"视图框"基准）。
  // M3 阶段简化：以视频实际像素为基准做 surface rect。容器尺寸等 M4 接入实际 layout 量级再补。
  // 这里保留一个默认基准，避免分辨率事件来时计算异常。
  private containerWidth: number = 0;
  private containerHeight: number = 0;

  constructor(_context: common.Context, viewId: number, args: Object | null, _messenger: BinaryMessenger) {
    super();
    this.viewId = viewId;
    let renderType: number = FTXEvent.VIEW_TYPE_TEXTURE;
    if (args !== null) {
      let v: Object | null | undefined = undefined;
      if (args instanceof Map) {
        v = (args as Map<string, Object | null>).get(FTXEvent.RENDER_TYPE_KEY);
      } else if (typeof args === 'object') {
        v = (args as Record<string, Object | null>)[FTXEvent.RENDER_TYPE_KEY];
      }
      if (typeof v === 'number') {
        renderType = v;
      }
    }
    this.renderType = renderType;
    FTXLog.i(TAG, `created viewId=${viewId} renderType=${renderType}`);
  }

  getView(): WrappedBuilder<[Params]> {
    return new WrappedBuilder(FTXRenderViewBuilder);
  }

  getViewId(): number {
    return this.viewId;
  }

  getSurfaceId(): string | null {
    return this.surfaceId;
  }

  // ===== Player 绑定 =====

  /** 绑定 player（host）。如 surface 已就绪，立即通知 host。 */
  bindPlayer(host: FTXPlayerRenderHost | null): void {
    if (this.host === host) {
      // 同一 host 重新绑定，可能是 view 重建后回流，仅在 surface 已就绪时再通知一次
      if (host !== null && this.surfaceId !== null) {
        host.onSurfaceCreated(this.surfaceId);
      }
      return;
    }
    if (this.host !== null) {
      // 解绑老 host
      this.host.onSurfaceDestroyed();
    }
    this.host = host;
    FTXLog.i(TAG, `bindPlayer viewId=${this.viewId} host=${host !== null}`);
    if (host !== null && this.surfaceId !== null) {
      host.onSurfaceCreated(this.surfaceId);
      this.applySurfaceRectFromHost();
    }
  }

  unbindPlayer(): void {
    this.bindPlayer(null);
  }

  // ===== XComponent 生命周期 =====

  onXComponentLoad(): void {
    this.surfaceId = this.xComponentController.getXComponentSurfaceId();
    FTXLog.i(TAG, `xcomponent loaded viewId=${this.viewId} surfaceId=${this.surfaceId}`);
    if (this.host !== null && this.surfaceId !== null) {
      this.host.onSurfaceCreated(this.surfaceId);
      this.applySurfaceRectFromHost();
    }
  }

  onXComponentDestroy(): void {
    FTXLog.i(TAG, `xcomponent destroyed viewId=${this.viewId}`);
    this.surfaceId = null;
    if (this.host !== null) {
      this.host.onSurfaceDestroyed();
    }
  }

  // ===== Player 调用 =====

  /** 视频分辨率变化（来自 onPlayEvent PLAY_EVT_CHANGE_RESOLUTION）。 */
  notifyVideoResolutionChanged(_videoWidth: number, _videoHeight: number): void {
    this.applySurfaceRectFromHost();
  }

  /** 渲染模式变化（来自 setRenderMode）。 */
  updateRenderMode(_renderMode: number): void {
    this.applySurfaceRectFromHost();
  }

  /** 容器尺寸变化（M4 起从 ArkUI 容器 onAreaChange 注入；M3 默认按视频原始尺寸做 surface 基准） */
  notifyContainerSizeChanged(width: number, height: number): void {
    if (this.containerWidth === width && this.containerHeight === height) {
      return;
    }
    this.containerWidth = width;
    this.containerHeight = height;
    this.applySurfaceRectFromHost();
  }

  /**
   * 根据 host 当前 renderMode + 视频原始尺寸 + 容器尺寸，计算 surface rect 并设给 XComponent。
   * 容器尺寸为 0 时，退化为按视频原始尺寸设 surface（避免画面异常拉伸）。
   */
  private applySurfaceRectFromHost(): void {
    if (this.host === null) {
      return;
    }
    const videoW = this.host.getVideoWidth();
    const videoH = this.host.getVideoHeight();
    if (videoW <= 0 || videoH <= 0) {
      return;
    }
    const containerW = this.containerWidth;
    const containerH = this.containerHeight;
    let targetW = videoW;
    let targetH = videoH;

    if (containerW > 0 && containerH > 0) {
      const videoRatio = videoW / videoH;
      const containerRatio = containerW / containerH;
      const renderMode = this.host.getRenderMode();
      if (renderMode === FTXEvent.RENDER_MODE_ADJUST_RESOLUTION) {
        // fit: 完整显示
        if (videoRatio > containerRatio) {
          targetW = containerW;
          targetH = Math.floor(containerW / videoRatio);
        } else {
          targetH = containerH;
          targetW = Math.floor(containerH * videoRatio);
        }
      } else {
        // FULL_FILL_CONTAINER (cover): 铺满裁剪
        if (videoRatio > containerRatio) {
          targetH = containerH;
          targetW = Math.floor(containerH * videoRatio);
        } else {
          targetW = containerW;
          targetH = Math.floor(containerW / videoRatio);
        }
      }
    }

    try {
      this.xComponentController.setXComponentSurfaceRect({
        surfaceWidth: targetW,
        surfaceHeight: targetH,
      });
      FTXLog.d(TAG, `surfaceRect -> ${targetW}x${targetH} (video=${videoW}x${videoH}, container=${containerW}x${containerH})`);
    } catch (e) {
      FTXLog.e(TAG, `setXComponentSurfaceRect failed: ${(e as Error).message}`);
    }
  }

  dispose(): void {
    FTXLog.i(TAG, `dispose viewId=${this.viewId}`);
    if (this.host !== null) {
      this.host.onSurfaceDestroyed();
      this.host = null;
    }
    this.surfaceId = null;
  }
}
