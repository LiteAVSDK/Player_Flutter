// Copyright (c) 2022 Tencent. All rights reserved.
part of SuperPlayer;

// const reg = "{@}";
const reg = r'\{\@\}';

/// The OHOS platform name (the value of `TargetPlatform.name`).
/// Avoid referencing the `TargetPlatform.ohos` enum directly to prevent conflicts
/// with future Flutter additions or customer custom definitions.
const String kTXPlatformNameOhos = 'ohos';

/// Whether the current platform is OHOS (runtime check).
bool get kTXIsOhosPlatform => defaultTargetPlatform.name == kTXPlatformNameOhos;

// extension for string format
extension StringExt on String {
  String txFormat(List<String> args) {
    String str = this;
    if (str.isNotEmpty) {
      int index = 0;
      str = str.replaceAllMapped(RegExp(reg), (match) {
        if (index < args.length) {
          return args[index++];
        } else {
          return match[0]!;
        }
      });
    }
    return str;
  }
}