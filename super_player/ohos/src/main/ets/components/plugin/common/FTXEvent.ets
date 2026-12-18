/*
 * Copyright (c) 2026 Tencent. All rights reserved.
 *
 * 通用事件码、key 常量。与 SuperPlayer Android 端 com.tencent.vod.flutter.FTXEvent 对齐。
 */
export class FTXEvent {
  public static readonly FTX_RENDER_VIEW: string = 'FTXRenderViewType';
  public static readonly RENDER_TYPE_KEY: string = 'renderViewType';

  // 渲染视图类型
  public static readonly VIEW_TYPE_TEXTURE: number = 0;
  public static readonly VIEW_TYPE_SURFACE: number = 1;
  public static readonly VIEW_TYPE_DRM_SURFACE: number = 2;

  // 平铺模式
  public static readonly RENDER_MODE_ADJUST_RESOLUTION: number = 0;
  public static readonly RENDER_MODE_FULL_FILL_CONTAINER: number = 1;

  // 通用错误码
  public static readonly NO_ERROR: number = 0;

  // SDK 事件
  public static readonly EVENT_ON_LOG: number = 501;
  public static readonly EVENT_ON_UPDATE_NETWORK_TIME: number = 502;
  public static readonly EVENT_ON_LICENCE_LOADED: number = 503;
  public static readonly EVENT_ON_CUSTOM_HTTP_DNS: number = 504;

  public static readonly EVENT_LOG_LEVEL: string = 'logLevel';
  public static readonly EVENT_LOG_MODULE: string = 'logModule';
  public static readonly EVENT_LOG_MSG: string = 'logMsg';
  public static readonly EVENT_ERR_CODE: string = 'errCode';
  public static readonly EVENT_ERR_MSG: string = 'errMsg';
  public static readonly EVENT_RESULT: string = 'result';
  public static readonly EVENT_REASON: string = 'reason';

  // PIP 错误码（OHOS 一期不支持，统一返回不支持错误）
  public static readonly ERROR_PIP_FEATURE_NOT_SUPPORT: number = -104;

  // player event key
  public static readonly EVT_KEY_PLAYER_EVENT: string = 'event';
  public static readonly EVT_KEY_PLAYER_WIDTH: string = 'EVT_WIDTH';
  public static readonly EVT_KEY_PLAYER_HEIGHT: string = 'EVT_HEIGHT';
  public static readonly EVT_KEY_DESCRIPTION: string = 'EVT_MSG';
  public static readonly EVT_KEY_PARAM1: string = 'EVT_PARAM1';
  public static readonly EVT_KEY_PARAM2: string = 'EVT_PARAM2';
  public static readonly EVT_KEY_GET_MSG: string = 'EVT_GET_MSG';
  public static readonly EVT_KEY_GET_MSG_TYPE: string = 'EVT_GET_MSG_TYPE';

  // Play event codes (aligned with SuperPlayer Dart TXVodPlayEvent).
  public static readonly PLAY_EVT_CONNECT_SUCC: number = 2001;
  public static readonly PLAY_EVT_RCV_FIRST_I_FRAME: number = 2003;
  public static readonly PLAY_EVT_PLAY_BEGIN: number = 2004;
  public static readonly PLAY_EVT_PLAY_LOADING: number = 2007;
  public static readonly PLAY_EVT_CHANGE_RESOLUTION: number = 2009;
  public static readonly PLAY_EVT_GET_MESSAGE: number = 2012;
  public static readonly PLAY_EVT_VOD_LOADING_END: number = 2014;
  public static readonly PLAY_EVT_STREAM_SWITCH_SUCC: number = 2015;
  public static readonly PLAY_EVT_RCV_FIRST_AUDIO_FRAME: number = 2026;
  public static readonly PLAY_ERR_NET_DISCONNECT: number = -2301;
  public static readonly PLAY_ERR_STREAM_SWITCH_FAIL: number = -2307;
  public static readonly PLAY_WARNING_RECONNECT: number = 2103;

  // subtitle data event
  public static readonly EVENT_SUBTITLE_DATA: number = 601;
  public static readonly EXTRA_SUBTITLE_DATA: string = 'subtitleData';
  public static readonly EXTRA_SUBTITLE_START_POSITION_MS: string = 'startPositionMs';
  public static readonly EXTRA_SUBTITLE_DURATION_MS: string = 'durationMs';
  public static readonly EXTRA_SUBTITLE_TRACK_INDEX: string = 'trackIndex';
}
