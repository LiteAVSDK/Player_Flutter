// Copyright (c) 2026 Tencent. All rights reserved.
part of SuperPlayer;

/// OHOS 共享纹理渲染态：视频尺寸 + 渲染模式（平铺模式），由 controller 推送、TXPlayerVideo 监听。
///
/// OHOS 侧视频帧通过 Flutter 外接纹理（Texture）输出，SDK 只把画面铺满纹理 buffer；
/// 因此 ADJUST_RESOLUTION(contain) / FULL_FILL_CONTAINER(cover) 需要在 Dart 布局层按
/// 视频真实宽高做 FittedBox 适配。
class _TXRenderViewState extends ChangeNotifier {
  _TXRenderViewState({
    this.renderMode = FTXPlayerRenderMode.ADJUST_RESOLUTION,
    this.videoWidth = 0,
    this.videoHeight = 0,
  });

  FTXPlayerRenderMode renderMode;
  double videoWidth;
  double videoHeight;

  void update({
    FTXPlayerRenderMode? renderMode,
    double? width,
    double? height,
  }) {
    bool changed = false;
    if (renderMode != null && renderMode != this.renderMode) {
      this.renderMode = renderMode;
      changed = true;
    }
    if (width != null && width != videoWidth) {
      videoWidth = width;
      changed = true;
    }
    if (height != null && height != videoHeight) {
      videoHeight = height;
      changed = true;
    }
    if (changed) {
      notifyListeners();
    }
  }
}

/// viewId(textureId) -> _TXRenderViewState。widget 注销纹理时 release。
class _TXRenderViewStateRegistry {
  static final Map<int, _TXRenderViewState> _states = <int, _TXRenderViewState>{};

  static _TXRenderViewState acquire(int viewId) {
    return _states.putIfAbsent(viewId, () => _TXRenderViewState());
  }

  static void update(
    int viewId, {
    FTXPlayerRenderMode? renderMode,
    double? width,
    double? height,
  }) {
    final _TXRenderViewState? state = _states[viewId];
    state?.update(renderMode: renderMode, width: width, height: height);
  }

  static void release(int viewId) {
    final _TXRenderViewState? state = _states.remove(viewId);
    state?.dispose();
  }
}
