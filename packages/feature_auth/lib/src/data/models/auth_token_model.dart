import 'dart:convert';

import '../../domain/entities/auth_models.dart';

class AuthTokenModel {
  const AuthTokenModel({required this.accessToken, required this.refreshToken});

  final String accessToken;
  final String refreshToken;

  bool isAccessTokenExpired([DateTime? now]) {
    final claims = _claims(accessToken);
    final expiry = claims['exp'] as int?;
    if (expiry == null) throw const FormatException('Token has no expiry');
    return expiry <=
        (now ?? DateTime.now()).toUtc().millisecondsSinceEpoch ~/ 1000;
  }

  factory AuthTokenModel.fromJson(Map<String, dynamic> json) => AuthTokenModel(
    accessToken: json['accessToken'] as String,
    refreshToken: json['refreshToken'] as String,
  );

  AuthUser toEntity() {
    final claims = _claims(accessToken);
    final email = claims['sub'] as String?;
    final role = claims['role'] as String?;
    if (email == null || role == null) {
      throw const FormatException('Session token is missing identity claims');
    }
    return AuthUser(
      email: email,
      role: role == 'manager' ? UserRole.manager : UserRole.rep,
    );
  }

  Map<String, dynamic> _claims(String token) {
    final parts = token.split('.');
    if (parts.length != 3) throw const FormatException('Invalid session token');
    return jsonDecode(
      utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
    ) as Map<String, dynamic>;
  }
}
