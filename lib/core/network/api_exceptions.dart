class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;

  ApiException({
    required this.message,
    this.statusCode,
    this.data,
  });

  @override
  String toString() => 'ApiException: $message (status: $statusCode)';
}

class NetworkException extends ApiException {
  NetworkException({super.message = 'No internet connection'});
}

class UnauthorizedException extends ApiException {
  UnauthorizedException({super.message = 'Session expired. Please login again.'})
      : super(statusCode: 401);
}

class NotFoundException extends ApiException {
  NotFoundException({super.message = 'Resource not found'})
      : super(statusCode: 404);
}

class ServerException extends ApiException {
  ServerException({super.message = 'Server error. Please try again later.'})
      : super(statusCode: 500);
}

class TimeoutException extends ApiException {
  TimeoutException({super.message = 'Request timed out'});
}
