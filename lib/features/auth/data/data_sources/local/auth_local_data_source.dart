import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../../../config/env/environment_config.dart';

import '../../../../../core/constants/key_constants.dart';
import '../../../../../core/services/logger_service/logger_service.dart';
import '../../../../../core/services/storage_service/storage_service.dart';
import '../../../domain/entities/session_entity.dart';
import '../../models/session_model.dart';

/// Session persistence in **secure** storage (tokens never go in Hive).
abstract class AuthLocalDataSource {
  Future<SessionEntity?> readSession();
  Future<void> saveSession(SessionEntity session);
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  AuthLocalDataSourceImpl(this._storage);

  final BaseStorageService _storage;

  @override
  Future<SessionEntity?> readSession() async {
    final raw = await _storage.getSecureString(KeyConstants.authSession);
    if (raw == null || raw.isEmpty) return null;
    try {
      final json = jsonDecode(raw);
      if (json is! Map<String, dynamic>) return null;
      final session = SessionModel.fromJson(json);
      if (session.accessToken.isEmpty) return null;
      _logTokenForTesting(session);
      return session;
    } on FormatException catch (e) {
      // A corrupt session signs the driver out instead of failing start-up.
      AppLogger.warning('Stored session unreadable', tag: 'Auth', error: e);
      return null;
    }
  }

  @override
  Future<void> saveSession(SessionEntity session) async {
    await _storage.setSecureString(
      KeyConstants.authSession,
      jsonEncode(SessionModel.fromEntity(session).toJson()),
    );
    _logTokenForTesting(session);
  }

  /// Testing aid: prints the access token so it can be used in API tools.
  /// Debug builds of the development flavor only; never staging/production.
  void _logTokenForTesting(SessionEntity session) {
    if (!kDebugMode || !EnvironmentConfig.instance.environment.isDevelopment) {
      return;
    }
    AppLogger.debug('Access token: ${session.accessToken}', tag: 'Auth');
  }
}
