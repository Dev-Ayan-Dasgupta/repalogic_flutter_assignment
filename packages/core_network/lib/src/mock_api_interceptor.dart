import 'dart:math';
import 'dart:convert';

import 'package:dio/dio.dart';

import 'api_constants.dart';

class _MockLead {
  _MockLead(
    this.id,
    this.name,
    this.company,
    this.phone,
    this.status,
    this.assignedTo,
  ) : updatedAt = DateTime.now().toUtc().toIso8601String();
  final String id;
  String name;
  String company;
  String phone;
  String status;
  final String assignedTo;
  int version = 1;
  String updatedAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'company': company,
    'phone': phone,
    'status': status,
    'assignedTo': assignedTo,
    'version': version,
    'updatedAt': updatedAt,
  };
}

/// In-process demo backend. It keeps state for the current app process only.
class MockApiInterceptor extends Interceptor {
  MockApiInterceptor({
    Random? random,
    this.failRate = ApiConstants.mockFailureRate,
    DateTime Function()? now,
  }) : _random = random ?? Random(),
       _now = now ?? DateTime.now {
    const reps = ['rep1@tyrios.test', 'rep2@tyrios.test'];
    for (var i = 0; i < 30; i++) {
      final rep = reps[i % reps.length];
      // Stable IDs let the device cache match edits to the same demo leads
      // after the in-process mock backend is recreated on app restart.
      final id = 'demo-lead-${i + 1}';
      _leads[id] = _MockLead(
        id,
        'Retail customer ${i + 1}',
        'Store ${i + 1}',
        '98765${(10000 + i).toString()}',
        const ['new', 'contacted', 'qualified'][i % 3],
        rep,
      );
    }
  }

  final double failRate;
  final Random _random;
  final DateTime Function() _now;
  final Map<String, _MockLead> _leads = {};

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final path = options.path;
    final method = options.method.toUpperCase();
    if (_random.nextDouble() < failRate) {
      handler.reject(_error(options, 500, 'Temporary mock server error'));
      return;
    }
    try {
      late final dynamic body;
      if (method == 'POST' && path.endsWith('/auth/token')) {
        body = _login(options);
      } else if (method == 'POST' && path.endsWith('/auth/refresh')) {
        body = _refresh(options);
      } else {
        final session = _authorize(options);
        if (method == 'GET' && path.endsWith('/leads')) {
          body = _listLeads(options, session);
        } else if (method == 'POST' && path.endsWith('/leads')) {
          body = _createLead(options, session);
        } else if (method == 'PATCH' && path.contains('/leads/')) {
          body = _editLead(options, session, path.split('/').last);
        } else {
          handler.reject(_error(options, 404, 'Route not found'));
          return;
        }
      }
      handler.resolve(
        Response<dynamic>(requestOptions: options, data: body, statusCode: 200),
      );
    } on _MockException catch (error) {
      handler.reject(_error(options, error.status, error.message));
    }
  }

  Map<String, dynamic> _login(RequestOptions options) {
    final data = Map<String, dynamic>.from(options.data as Map);
    const emails = {
      'rep1@tyrios.test',
      'rep2@tyrios.test',
      'manager@tyrios.test',
    };
    if (!emails.contains(data['email']) || data['password'] != 'Pass@123') {
      throw _MockException(401, 'Invalid email or password');
    }
    final role = data['email'] == 'manager@tyrios.test' ? 'manager' : 'rep';
    return _newTokens(data['email'] as String, role);
  }

  Map<String, dynamic> _refresh(RequestOptions options) {
    final refresh = (options.data as Map)['refreshToken'] as String?;
    final session = refresh == null
        ? null
        : _readToken(refresh, expectedType: 'refresh');
    if (session == null) throw _MockException(401, 'Refresh token expired');
    return _newTokens(session.email, session.role);
  }

  Map<String, dynamic> _newTokens(String email, String role) {
    final accessExpiry =
        _now()
            .toUtc()
            .add(ApiConstants.accessTokenLifetime)
            .millisecondsSinceEpoch ~/
        1000;
    final refreshExpiry =
        _now().toUtc().add(const Duration(days: 30)).millisecondsSinceEpoch ~/
        1000;
    String token(String type, int expiry) {
      final payload = base64Url
          .encode(
            utf8.encode(
              jsonEncode({
                'sub': email,
                'role': role,
                'exp': expiry,
                'typ': type,
              }),
            ),
          )
          .replaceAll('=', '');
      return 'mock.$payload.signature';
    }

    final access = token('access', accessExpiry);
    final refresh = token('refresh', refreshExpiry);
    return {'accessToken': access, 'refreshToken': refresh};
  }

  ({String role, String email}) _authorize(RequestOptions options) {
    final auth = options.headers['Authorization'] as String?;
    final token = auth?.replaceFirst('Bearer ', '');
    final session = token == null
        ? null
        : _readToken(token, expectedType: 'access');
    if (session == null) throw _MockException(401, 'Access token expired');
    return session;
  }

  ({String role, String email})? _readToken(
    String token, {
    required String expectedType,
  }) {
    try {
      final parts = token.split('.');
      if (parts.length != 3 || parts.first != 'mock') return null;
      final payload = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
      ) as Map<String, dynamic>;
      final expiry = payload['exp'] as int;
      if (payload['typ'] != expectedType ||
          expiry <= _now().toUtc().millisecondsSinceEpoch ~/ 1000) {
        return null;
      }
      final email = payload['sub'] as String;
      final role = payload['role'] as String;
      if (role != 'rep' && role != 'manager') return null;
      return (role: role, email: email);
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic> _listLeads(
    RequestOptions options,
    ({String role, String email}) session,
  ) {
    final page =
        int.tryParse(options.queryParameters['page']?.toString() ?? '1') ?? 1;
    final query = (options.queryParameters['q']?.toString() ?? '')
        .toLowerCase();
    final visible =
        _leads.values
            .where(
              (lead) =>
                  (session.role == 'manager' ||
                      lead.assignedTo == session.email) &&
                  lead.name.toLowerCase().contains(query),
            )
            .toList()
          ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    final start = (page - 1) * ApiConstants.pageSize;
    return {
      'items': visible
          .skip(start)
          .take(ApiConstants.pageSize)
          .map((lead) => lead.toJson())
          .toList(),
      'page': page,
      'hasMore': start + ApiConstants.pageSize < visible.length,
    };
  }

  Map<String, dynamic> _createLead(
    RequestOptions options,
    ({String role, String email}) session,
  ) {
    final data = Map<String, dynamic>.from(options.data as Map);
    final id = data['id'] as String;
    final existing = _leads[id];
    if (existing != null) return existing.toJson();
    final status = data['status'] as String;
    if (status == 'won' || status == 'lost') _requireManager(session);
    final lead = _MockLead(
      id,
      data['name'] as String,
      data['company'] as String,
      data['phone'] as String,
      status,
      session.role == 'manager'
          ? (data['assignedTo'] as String? ?? session.email)
          : session.email,
    );
    _leads[id] = lead;
    return lead.toJson();
  }

  Map<String, dynamic> _editLead(
    RequestOptions options,
    ({String role, String email}) session,
    String id,
  ) {
    final lead = _leads[id];
    if (lead == null) throw _MockException(404, 'Lead not found');
    if (session.role != 'manager' && lead.assignedTo != session.email) {
      throw _MockException(403, 'Not your lead');
    }
    final data = Map<String, dynamic>.from(options.data as Map);
    if (data['version'] != lead.version) {
      throw _MockException(409, 'Lead version is stale');
    }
    final status = data['status'] as String? ?? lead.status;
    if (status == 'won' || status == 'lost') _requireManager(session);
    lead
      ..name = data['name'] as String? ?? lead.name
      ..company = data['company'] as String? ?? lead.company
      ..phone = data['phone'] as String? ?? lead.phone
      ..status = status
      ..updatedAt = _now().toUtc().toIso8601String();
    lead.version++;
    return lead.toJson();
  }

  void _requireManager(({String role, String email}) session) {
    if (session.role != 'manager') {
      throw _MockException(403, 'Only managers can close leads');
    }
  }

  DioException _error(RequestOptions options, int status, String message) =>
      DioException(
        requestOptions: options,
        response: Response<dynamic>(
          requestOptions: options,
          statusCode: status,
          data: {'message': message},
        ),
        type: DioExceptionType.badResponse,
      );
}

class _MockException implements Exception {
  const _MockException(this.status, this.message);
  final int status;
  final String message;
}
