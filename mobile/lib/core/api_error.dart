import 'package:dio/dio.dart';

/// Extrait un message lisible d'une erreur renvoyée par l'API Daret.
String errorMessage(Object error) {
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map && data['message'] is String) {
      final details = data['details'];
      if (details is Map && details.isNotEmpty) {
        return details.values.first.toString();
      }
      return data['message'] as String;
    }
    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return 'Impossible de joindre le serveur';
    }
  }
  return 'Une erreur est survenue';
}
