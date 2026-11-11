import 'package:dio/dio.dart';

enum ErrorKind {
  network,
  unauthorized,
  forbidden,
  notFound,
  validation,
  conflict,
  rateLimited,
  server,
  unknown
}

class AppException implements Exception {
  AppException(this.kind, this.message, {this.fieldErrors = const {}});
  final ErrorKind kind;
  final String message;
  final Map<String, List<String>> fieldErrors;

  @override
  String toString() => message;

  /// Maps Dio failures to a consistent error type.
  /// Assumes ASP.NET ProblemDetails-style bodies ({title, detail, errors{}}); verify against the API.
  factory AppException.fromDio(DioException e) {
    final code = e.response?.statusCode;
    final data = e.response?.data;
    var msg = 'Something went wrong.';
    var fields = <String, List<String>>{};
    if (data is Map) {
      msg = (data['detail'] ?? data['title'] ?? data['message'] ?? msg)
          .toString();
      final errs = data['errors'];
      if (errs is Map) {
        fields = errs.map((k, v) => MapEntry(
            k.toString(), (v as List).map((x) => x.toString()).toList()));
      }
    }
    if (code == null)
      return AppException(
          ErrorKind.network, 'Cannot reach the server. Check your connection.');
    return switch (code) {
      400 ||
      422 =>
        AppException(ErrorKind.validation, msg, fieldErrors: fields),
      401 => AppException(ErrorKind.unauthorized, msg),
      403 => AppException(ErrorKind.forbidden, msg),
      404 => AppException(ErrorKind.notFound, msg),
      409 => AppException(ErrorKind.conflict, msg),
      429 => AppException(ErrorKind.rateLimited,
          'Too many attempts. Please wait and try again.'),
      >= 500 =>
        AppException(ErrorKind.server, 'Server error. Please try again later.'),
      _ => AppException(ErrorKind.unknown, msg),
    };
  }
}
