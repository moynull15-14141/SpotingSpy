class APIException implements Exception {
  final String message;
  final String code;
  final String? details;

  APIException(this.message, this.code, [this.details]);

  @override
  String toString() => message;

  String get userFriendlyMessage {
    switch (code) {
      case 'timeout':
        return 'Request timed out. Please check your connection and try again.';
      case 'network_error':
        return 'Network error. Please check your internet connection.';
      case 'not_found':
        return 'The requested content was not found.';
      case 'server_error':
        return 'Server error. Please try again later.';
      case 'search_error':
        return 'Search failed. Please try again.';
      case 'invalid_response':
        return 'Invalid response from server.';
      default:
        return message;
    }
  }

  bool get isNetworkError => code == 'network_error' || code == 'timeout';
  bool get isServerError => code == 'server_error';
  bool get isNotFound => code == 'not_found';
}

class ErrorHandler {
  static String getErrorMessage(dynamic error) {
    if (error is APIException) {
      return error.userFriendlyMessage;
    }

    if (error.toString().contains('SocketException')) {
      return 'No internet connection. Please check your network.';
    }

    if (error.toString().contains('TimeoutException')) {
      return 'Request timed out. Please try again.';
    }

    return 'An unexpected error occurred. Please try again.';
  }

  static String getErrorTitle(dynamic error) {
    if (error is APIException) {
      switch (error.code) {
        case 'timeout':
          return 'Timeout';
        case 'network_error':
          return 'No Connection';
        case 'not_found':
          return 'Not Found';
        case 'server_error':
          return 'Server Error';
        default:
          return 'Error';
      }
    }
    return 'Error';
  }
}
