// Copyright (c) 2022 Tencent. All rights reserved.
part of SuperPlayer;

typedef FTXOnRenderViewCreatedListener = void Function(int viewId);

class TXPlayerVideo extends StatefulWidget {

  final FTXAndroidRenderViewType renderViewType;
  final FTXOnRenderViewCreatedListener? onRenderViewCreatedListener;

  /// When enabled, video is rendered directly by the SDK, bypassing the OES pipeline for better performance.
  /// SurfaceView passthrough does not support rotation/mirror; TextureView passthrough supports rotation via Matrix.
  final bool androidSurfacePassThrough;

  ///
  /// 从 12.4.1 版本开始，移除传入 controller 的绑定纹理方式，该方式由于不可预见问题太多，所以移除。推荐使用 TXPlayerVideo
  /// 的 onRenderViewCreatedListener 回调，在获取到 viewId 后，使用 controller#setPlayerView 进行播放器和纹理的绑定
  ///
  /// Starting from version 12.4.1, the method of binding textures by passing in a controller has been removed.
  /// This method is removed due to too many unforeseen issues. It is recommended to use the `onRenderViewCreatedListener`
  /// callback of `TXPlayerVideo`. After obtaining the `viewId`, use `controller#setPlayerView` to bind the player
  /// and texture.
  ///
  /// e.g:
  /// TXPlayerVideo(
  ///    onRenderViewCreatedListener: (viewId) {
  ///      /// 此处只展示了最基础的纹理和播放器的配置方式。 这里可记录下来 viewId，在多纹理之间进行切换，比如横竖屏切换场景，竖屏的画面，
  ///      /// 要切换到横屏的画面，可以在切换到横屏之后， 拿到横屏的viewId 设置上去。回到竖屏的时候，再通过 viewId 切换回来。
  ///      /// Only the most basic configuration methods for textures and the player are shown here.
  ///      /// The `viewId` can be recorded here to switch between multiple textures. For example, in the scenario
  ///      /// of switching between portrait and landscape orientations:
  ///      /// To switch from the portrait view to the landscape view, obtain the `viewId` of the landscape view
  ///      /// after switching to landscape orientation and set it.  When switching back to portrait orientation,
  ///      /// switch back using the recorded `viewId`.
  ///      _controller.setPlayerView(viewId);
  ///    },
  ///  )
  ///
  TXPlayerVideo({
    this.onRenderViewCreatedListener,
    this.androidSurfacePassThrough = false,
    FTXAndroidRenderViewType? androidRenderType, Key? viewKey})
      : renderViewType = androidRenderType ?? FTXAndroidRenderViewType.TEXTURE_VIEW, super(key: viewKey);

  @override
  TXPlayerVideoState createState() => TXPlayerVideoState();
}

class TXPlayerVideoState extends State<TXPlayerVideo> {
  static const TAG = "TXPlayerVideo";

  int _viewId = -1;
  Completer<int> _viewIdCompleter = Completer();
  // for force rebuild
  Key _platformViewKey = UniqueKey();

  /// OHOS only.
  int? _ohosTextureId;
  _TXRenderViewState? _renderState;

  @override
  void initState() {
    super.initState();
    if (kTXIsOhosPlatform) {
      _createOhosRenderView();
    }
  }

  @override
  void didUpdateWidget(covariant TXPlayerVideo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.renderViewType != widget.renderViewType) {
      setState(() {
        _platformViewKey = UniqueKey();
      });
    }
  }

  /// OHOS: create the render view (registerTexture), then render Texture with the textureId and notify the listener.
  /// Uses the library-private `_playerPluginApi` instead of the public `SuperPlayerPlugin` facade to avoid exposing it externally.
  Future<void> _createOhosRenderView() async {
    try {
      final IntMsg msg = await _playerPluginApi.createOhosRenderView();
      final int textureId = msg.value ?? -1;
      if (!mounted || textureId < 0) {
        return;
      }
      final _TXRenderViewState renderState = _TXRenderViewStateRegistry.acquire(textureId);
      renderState.addListener(_onRenderStateChanged);
      setState(() {
        _ohosTextureId = textureId;
        _viewId = textureId;
        _renderState = renderState;
        if (!_viewIdCompleter.isCompleted) {
          _viewIdCompleter.complete(textureId);
        }
      });
      widget.onRenderViewCreatedListener?.call(textureId);
    } catch (e) {
      LogUtils.e(TAG, "createOhosRenderView failed: $e");
    }
  }

  void _onRenderStateChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    if (kTXIsOhosPlatform) {
      // OHOS: render video frames written by the SDK into the Flutter NativeImage via Texture(textureId).
      // The textureId is obtained in initState via createOhosRenderView; a black placeholder is shown before it is ready.
      if (_ohosTextureId == null) {
        return const ColoredBox(color: Color(0xFF000000));
      }
      final _TXRenderViewState? renderState = _renderState;
      final double videoWidth = renderState?.videoWidth ?? 0;
      final double videoHeight = renderState?.videoHeight ?? 0;
      final Widget texture = Texture(textureId: _ohosTextureId!);
      return LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          // 先把画布撑满父约束再应用 fit：若父级给的是松约束（如包在 Center 里），
          // 裸 FittedBox 会按视频自身宽高比收缩，contain/cover 看起来完全一样（renderMode 切换无效）。
          final double boxWidth = constraints.hasBoundedWidth ? constraints.maxWidth : videoWidth;
          final double boxHeight = constraints.hasBoundedHeight ? constraints.maxHeight : videoHeight;
          if (videoWidth <= 0 || videoHeight <= 0 || boxWidth <= 0 || boxHeight <= 0) {
            return ColoredBox(color: const Color(0xFF000000), child: texture);
          }
          final bool fill = renderState?.renderMode == FTXPlayerRenderMode.FULL_FILL_CONTAINER;
          return SizedBox(
            width: boxWidth,
            height: boxHeight,
            child: ColoredBox(
              color: const Color(0xFF000000),
              child: FittedBox(
                fit: fill ? BoxFit.cover : BoxFit.contain,
                clipBehavior: Clip.hardEdge,
                child: SizedBox(width: videoWidth, height: videoHeight, child: texture),
              ),
            ),
          );
        },
      );
    } else if (defaultTargetPlatform == TargetPlatform.android) {
      final Map<String, dynamic> creationParams = <String, dynamic>{
        _kFTXAndroidRenderTypeKey: widget.renderViewType.index,
        _kFTXAndroidSurfacePassThroughKey: widget.androidSurfacePassThrough,
      };

      // DRM_SURFACE_VIEW 走 HC，保证 SurfaceView 生命周期不受 Flutter 渲染树影响。
      final Widget platformView = widget.renderViewType ==
              FTXAndroidRenderViewType.DRM_SURFACE_VIEW
          ? PlatformViewLink(
              key: _platformViewKey,
              viewType: _kFTXPlayerRenderViewType,
              surfaceFactory: (BuildContext context,
                  PlatformViewController controller) {
                return AndroidViewSurface(
                  controller: controller as AndroidViewController,
                  gestureRecognizers: const <Factory<
                      OneSequenceGestureRecognizer>>{},
                  hitTestBehavior: PlatformViewHitTestBehavior.transparent,
                );
              },
              onCreatePlatformView: (PlatformViewCreationParams params) {
                return PlatformViewsService.initSurfaceAndroidView(
                  id: params.id,
                  viewType: _kFTXPlayerRenderViewType,
                  layoutDirection: TextDirection.ltr,
                  creationParams: creationParams,
                  creationParamsCodec: const StandardMessageCodec(),
                  onFocus: () => params.onFocusChanged(true),
                )
                  ..addOnPlatformViewCreatedListener(
                      params.onPlatformViewCreated)
                  ..addOnPlatformViewCreatedListener(_onCreateAndroidView)
                  ..create();
              },
            )
          : AndroidView(
              key: _platformViewKey,
              onPlatformViewCreated: _onCreateAndroidView,
              viewType: _kFTXPlayerRenderViewType,
              layoutDirection: TextDirection.ltr,
              creationParams: creationParams,
              creationParamsCodec: const StandardMessageCodec(),
            );

      return IgnorePointer(
        ignoring: true,
        child: platformView,
      );
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      return IgnorePointer(
        ignoring: true,
        child: UiKitView(
            key: _platformViewKey,
            viewType: _kFTXPlayerRenderViewType,
            layoutDirection: TextDirection.ltr,
            creationParams: const {},
            creationParamsCodec: const StandardMessageCodec(),
            onPlatformViewCreated: _onCreateIOSView
        ),
      );
    } else {
      throw ArgumentError("platform not support: $defaultTargetPlatform");
    }
  }

  void _onCreateAndroidView(int id) {
    if (_viewIdCompleter.isCompleted) {
      _viewIdCompleter = Completer();
    }
    _viewId = id;
    _viewIdCompleter.complete(id);
    widget.onRenderViewCreatedListener?.call(id);
  }

  void _onCreateIOSView(int id) {
    if (_viewIdCompleter.isCompleted) {
      _viewIdCompleter = Completer();
    }
    _viewId = id;
    _viewIdCompleter.complete(id);
    widget.onRenderViewCreatedListener?.call(id);
  }

  Future<int> getViewId() async {
    await _viewIdCompleter.future;
    return _viewId;
  }

  @override
  void dispose() {
    if (kTXIsOhosPlatform && _ohosTextureId != null) {
      final _TXRenderViewState? renderState = _renderState;
      if (renderState != null) {
        renderState.removeListener(_onRenderStateChanged);
        _TXRenderViewStateRegistry.release(_ohosTextureId!);
        _renderState = null;
      }
      _playerPluginApi.destroyOhosRenderView(IntMsg()..value = _ohosTextureId);
    }
    super.dispose();
  }
}
