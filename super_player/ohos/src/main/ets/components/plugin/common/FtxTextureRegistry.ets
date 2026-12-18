/*
 * Copyright (c) 2026 Tencent. All rights reserved.
 *
 * Registry of OHOS render views (textureId -> SurfaceTextureEntry).
 * Registered by SuperPlayerPlugin.createOhosRenderView, queried by FTXVodPlayer.setPlayerView for the surfaceId.
 *
 * Kept as a standalone module to avoid a circular dependency between SuperPlayerPlugin and FTXVodPlayer.
 */

import { SurfaceTextureEntry } from '@ohos/flutter_ohos';

export class FtxTextureRegistry {
  private static readonly entries: Map<number, SurfaceTextureEntry> = new Map<number, SurfaceTextureEntry>();

  static put(textureId: number, entry: SurfaceTextureEntry): void {
    FtxTextureRegistry.entries.set(textureId, entry);
  }

  static remove(textureId: number): void {
    FtxTextureRegistry.entries.delete(textureId);
  }

  static getSurfaceId(textureId: number): string | null {
    const entry = FtxTextureRegistry.entries.get(textureId);
    return entry ? entry.getSurfaceId().toString() : null;
  }
}
