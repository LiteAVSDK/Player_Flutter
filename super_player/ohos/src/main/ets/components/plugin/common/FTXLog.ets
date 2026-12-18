/*
 * Copyright (c) 2026 Tencent. All rights reserved.
 *
 * 简单封装 hilog，便于后续切换日志实现。
 */
import { hilog } from '@kit.PerformanceAnalysisKit';

const DOMAIN: number = 0xC0FE;

export class FTXLog {
  public static i(tag: string, msg: string): void {
    hilog.info(DOMAIN, tag, '%{public}s', msg);
  }

  public static d(tag: string, msg: string): void {
    hilog.debug(DOMAIN, tag, '%{public}s', msg);
  }

  public static w(tag: string, msg: string): void {
    hilog.warn(DOMAIN, tag, '%{public}s', msg);
  }

  public static e(tag: string, msg: string): void {
    hilog.error(DOMAIN, tag, '%{public}s', msg);
  }
}
