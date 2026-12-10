import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../logger_service/app_logger.dart';
import 'base_app_info_service.dart';

/// [BaseAppInfoService] backed by `package_info_plus`. Reads the platform
/// info once in [init]; the values never change while the app runs.
///
/// `package_info_plus` only gives the SHA-256 signature, and Google key
/// restrictions need SHA-1, so [androidCertSha1] comes from `MainActivity`
/// over a method channel.
class PackageInfoAppInfoService implements BaseAppInfoService {
  static const MethodChannel _channel = MethodChannel(
    'com.luxenroute.driver/app_info',
  );
  static const String _signingCertSha1 = 'signingCertSha1';

  late final String _version;
  late final String _packageName;
  String? _androidCertSha1;

  @override
  String get version => _version;

  @override
  String get packageName => _packageName;

  @override
  String? get androidCertSha1 => _androidCertSha1;

  Future<PackageInfoAppInfoService> init() async {
    final info = await PackageInfo.fromPlatform();
    _version = info.version;
    _packageName = info.packageName;
    if (defaultTargetPlatform == TargetPlatform.android) {
      try {
        _androidCertSha1 = await _channel.invokeMethod<String>(
          _signingCertSha1,
        );
      } on Exception catch (e, s) {
        AppLogger.warning(
          'Signing cert unavailable',
          tag: 'AppInfo',
          error: e,
          stackTrace: s,
        );
      }
    }
    return this;
  }
}
