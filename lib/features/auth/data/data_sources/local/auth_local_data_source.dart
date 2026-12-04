import 'dart:convert';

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
      return session.accessToken.isEmpty ? null : session;
    } on FormatException catch (e) {
      // A corrupt session signs the driver out instead of failing start-up.
      AppLogger.warning('Stored session unreadable', tag: 'Auth', error: e);
      return null;
    }
  }

  @override
  Future<void> saveSession(SessionEntity session) => _storage.setSecureString(
    KeyConstants.authSession,
    jsonEncode(SessionModel.fromEntity(session).toJson()),
  );
}
