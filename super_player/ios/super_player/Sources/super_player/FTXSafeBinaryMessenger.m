// Copyright (c) 2026 Tencent. All rights reserved.

#import "FTXSafeBinaryMessenger.h"
#import "FTXLog.h"

@interface FTXSafeBinaryMessenger ()
@property (nonatomic, strong) NSObject<FlutterBinaryMessenger> *messenger;
@end

@implementation FTXSafeBinaryMessenger

- (instancetype)initWithMessenger:(NSObject<FlutterBinaryMessenger> *)messenger {
    self = [super init];
    if (self) {
        _messenger = messenger;
    }
    return self;
}

- (NSObject<FlutterTaskQueue> *)makeBackgroundTaskQueue {
    if ([self.messenger respondsToSelector:@selector(makeBackgroundTaskQueue)]) {
        return [self.messenger makeBackgroundTaskQueue];
    }
    return nil;
}

- (FlutterBinaryMessengerConnection)setMessageHandlerOnChannel:(NSString *)channel
                                          binaryMessageHandler:(FlutterBinaryMessageHandler _Nullable)handler {
    return [self.messenger setMessageHandlerOnChannel:channel binaryMessageHandler:handler];
}

- (FlutterBinaryMessengerConnection)setMessageHandlerOnChannel:(NSString *)channel
                                          binaryMessageHandler:(FlutterBinaryMessageHandler _Nullable)handler
                                                     taskQueue:(NSObject<FlutterTaskQueue> * _Nullable)taskQueue {
    if ([self.messenger respondsToSelector:@selector(setMessageHandlerOnChannel:binaryMessageHandler:taskQueue:)]) {
        return [self.messenger setMessageHandlerOnChannel:channel binaryMessageHandler:handler taskQueue:taskQueue];
    }
    return [self.messenger setMessageHandlerOnChannel:channel binaryMessageHandler:handler];
}

- (void)cleanUpConnection:(FlutterBinaryMessengerConnection)connection {
    [self.messenger cleanUpConnection:connection];
}

- (void)sendOnChannel:(NSString *)channel message:(NSData * _Nullable)message {
    [self sendOnChannel:channel message:message binaryReply:nil];
}

- (void)sendOnChannel:(NSString *)channel
              message:(NSData * _Nullable)message
          binaryReply:(FlutterBinaryReply _Nullable)callback {
    if (!self.messenger) {
        return;
    }
    @try {
        [self.messenger sendOnChannel:channel message:message binaryReply:callback];
    } @catch (NSException *exception) {
        FTXLOGE(@"safeSend native event failed, channel=%@, exception=%@, reason=%@",
                channel, exception.name, exception.reason);
    }
}

@end
