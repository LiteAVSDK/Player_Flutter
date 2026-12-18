/*
 * Copyright (c) 2026 Tencent. All rights reserved.
 *
 * 播放器抽象基类，定义 SuperPlayerPlugin 入口需要的统一释放/视图绑定能力。
 * 与 SuperPlayer Android 端 com.tencent.vod.flutter.player.FTXBasePlayer 对齐。
 */

export interface FTXBasePlayer {
  /** 播放器唯一 id */
  getPlayerId(): number;

  /** 释放底层资源 */
  destroy(): void;

  /** 绑定渲染 viewId（PlatformView 的 viewId） */
  setPlayerView(renderViewId: number): void;

  /** 渲染视图（Flutter 纹理）即将销毁：若正绑定到该 viewId，停止渲染并返回 true */
  onRenderViewDestroyed(renderViewId: number): boolean;
}
