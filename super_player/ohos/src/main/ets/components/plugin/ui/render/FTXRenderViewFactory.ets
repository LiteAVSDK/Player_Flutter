/*
 * Copyright (c) 2026 Tencent. All rights reserved.
 *
 * PlatformViewFactory：注册 FTXRenderViewType，每次 Dart 端 OhosView 创建都会走这里。
 */

import { BinaryMessenger, PlatformView, PlatformViewFactory, StandardMessageCodec } from '@ohos/flutter_ohos';
import { common } from '@kit.AbilityKit';
import { FTXRenderView } from './FTXRenderView';
import { FTXLog } from '../../common/FTXLog';

const TAG = 'FTXRenderViewFactory';

export class FTXRenderViewFactory extends PlatformViewFactory {
  private readonly binaryMessenger: BinaryMessenger;
  private readonly viewCache: Map<number, FTXRenderView> = new Map<number, FTXRenderView>();

  constructor(binaryMessenger: BinaryMessenger) {
    super(StandardMessageCodec.INSTANCE);
    this.binaryMessenger = binaryMessenger;
  }

  create(context: common.Context, viewId: number, args: Object | null): PlatformView {
    const view = new FTXRenderView(context, viewId, args, this.binaryMessenger);
    this.viewCache.set(viewId, view);
    FTXLog.i(TAG, `create viewId=${viewId}`);
    return view;
  }

  findById(viewId: number): FTXRenderView | undefined {
    return this.viewCache.get(viewId);
  }

  removeById(viewId: number): void {
    this.viewCache.delete(viewId);
  }
}
