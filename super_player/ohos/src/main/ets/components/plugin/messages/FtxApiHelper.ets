/*
 * Copyright (c) 2026 Tencent. All rights reserved.
 *
 * pigeon HostApi 注册 / FlutterApi 触发的公共封装。
 */

import { BasicMessageChannel, BinaryMessenger, MessageCodec } from '@ohos/flutter_ohos';
import { Reply } from '@ohos/flutter_ohos';
import { wrapError } from './FtxMessages';
import { FTXLog } from '../common/FTXLog';

const TAG = 'FtxApiHelper';

/**
 * 注册一个 HostApi 同步处理器。
 * handler 入参为 Dart 端发来的参数列表，返回值会被包成 [result] 回包。
 * 对于 void 方法，handler 返回 null，wrapped 即为 [null]，与 pigeon 协议一致。
 */
export function registerHostApi(
  messenger: BinaryMessenger,
  channelName: string,
  codec: MessageCodec<Object | null>,
  handler: (args: Array<Object | null>) => Object | null,
): void {
  const channel = new BasicMessageChannel<Object | null>(messenger, channelName, codec);
  channel.setMessageHandler({
    onMessage: (message: Object | null, reply: Reply<Object | null>): void => {
      let wrapped: Array<Object | null>;
      try {
        const args: Array<Object | null> = (Array.isArray(message) ? message as Array<Object | null> : new Array<Object | null>());
        const out: Object | null = handler(args);
        wrapped = new Array<Object | null>();
        wrapped.push(out);
      } catch (e) {
        const err: Error = (e instanceof Error) ? e as Error : new Error(String(e));
        FTXLog.e(TAG, `host api '${channelName}' threw: ${err.message}`);
        wrapped = wrapError(err);
      }
      reply.reply(wrapped);
    }
  });
}

/** 取消注册一个 HostApi。 */
export function unregisterHostApi(
  messenger: BinaryMessenger,
  channelName: string,
  codec: MessageCodec<Object | null>,
): void {
  const channel = new BasicMessageChannel<Object | null>(messenger, channelName, codec);
  channel.setMessageHandler(null);
}

/** 触发一个 FlutterApi（鸿蒙原生 → Dart），不关心回包。 */
export function invokeFlutterApi(
  messenger: BinaryMessenger,
  channelName: string,
  codec: MessageCodec<Object | null>,
  args: Array<Object | null>,
): void {
  const channel = new BasicMessageChannel<Object | null>(messenger, channelName, codec);
  channel.send(args);
}
