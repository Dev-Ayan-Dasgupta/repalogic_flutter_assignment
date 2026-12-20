import 'package:dio/dio.dart';

sealed class ApiFailure implements Exception {
  const ApiFailure(this.message);
  final String message;
}

class NetworkFailure extends ApiFailure {
  const NetworkFailure(super.message);
}

class UnauthorizedFailure extends ApiFailure {
  const UnauthorizedFailure(super.message);
}

class ConflictFailure extends ApiFailure {
  const ConflictFailure(super.message);
}

class ServerFailure extends ApiFailure {
  const ServerFailure(super.message);
}

class ValidationFailure extends ApiFailure {
  const ValidationFailure(super.message);
}

ApiFailure mapDioFailure(DioException exception) {
  final status = exception.response?.statusCode;
  final message = exception.response?.data is Map
      ? (exception.response!.data['message'] as String? ?? 'Request failed')
      : 'Network request failed';
  if (status == 401) return UnauthorizedFailure(message);
  if (status == 409) return ConflictFailure(message);
  if (status == 400 || status == 422) return ValidationFailure(message);
  if (status != null && status >= 500) return ServerFailure(message);
  return NetworkFailure(message);
}
