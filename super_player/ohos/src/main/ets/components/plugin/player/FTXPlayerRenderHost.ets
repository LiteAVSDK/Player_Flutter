/*
 * Copyright (c) 2026 Tencent. All rights reserved.
 *
 * RenderView 与 Player 的桥接接口。
 * Player 实现该接口，view 在 surface 生命周期变化时调用。
 */
export interface FTXPlayerRenderHost {
  /** XComponent surface 已就绪。 */
  onSurfaceCreated(surfaceId: string): void;

  /** XComponent surface 已销毁。 */
  onSurfaceDestroyed(): void;

  /** 当前渲染模式（与 Dart 端 FTXPlayerRenderMode index 对齐：0=ADJUST_RESOLUTION, 1=FULL_FILL_CONTAINER） */
  getRenderMode(): number;

  /** 当前视频原始宽高（无视频时返回 0） */
  getVideoWidth(): number;
  getVideoHeight(): number;
}
