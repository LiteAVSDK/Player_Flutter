// Copyright (c) 2026 Tencent. All rights reserved.

#import <Foundation/Foundation.h>
#import <Flutter/Flutter.h>

NS_ASSUME_NONNULL_BEGIN

/// Wraps FlutterBinaryMessenger so native-initiated messages never crash when the engine
/// context has been destroyed (FlutterEngine raises NSInternalInconsistencyException).
@interface FTXSafeBinaryMessenger : NSObject <FlutterBinaryMessenger>

- (instancetype)initWithMessenger:(NSObject<FlutterBinaryMessenger> *)messenger;

@end

NS_ASSUME_NONNULL_END
