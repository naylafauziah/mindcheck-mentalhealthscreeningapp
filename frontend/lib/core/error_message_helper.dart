import '../services/api_exception.dart';

String friendlyErrorMessage(Object error, {String? fallback}) {
  final raw = error is ApiException ? error.message : error.toString();
  final statusCode = error is ApiException
      ? error.statusCode
      : int.tryParse(
          RegExp(r'statusCode:\s*(\d+)').firstMatch(raw)?.group(1) ?? '',
        );
  final message = _extractMessage(raw);
  final normalized = message.toLowerCase();

  if (normalized.contains('email') &&
      (normalized.contains('digunakan') ||
          normalized.contains('terdaftar') ||
          normalized.contains('already') ||
          normalized.contains('exist') ||
          normalized.contains('duplicate'))) {
    return 'Email sudah digunakan. Silakan gunakan email lain.';
  }

  if (statusCode == 401 ||
      normalized.contains('invalid credentials') ||
      normalized.contains('password salah') ||
      normalized.contains('email atau password')) {
    return 'Email atau password belum sesuai. Coba periksa kembali.';
  }

  if (normalized.contains('timeout') ||
      normalized.contains('tidak bisa terhubung') ||
      normalized.contains('socketexception') ||
      normalized.contains('connection refused')) {
    return 'Tidak bisa terhubung ke server. Periksa koneksi internet kamu lalu coba lagi.';
  }

  if (statusCode == 404) {
    return fallback ?? 'Data belum tersedia. Silakan coba lagi nanti.';
  }

  if (statusCode != null && statusCode >= 500) {
    return 'Server sedang bermasalah. Coba lagi beberapa saat lagi.';
  }

  if (_isTechnicalMessage(message)) {
    return fallback ?? 'Terjadi kesalahan. Silakan coba lagi.';
  }

  return message.isNotEmpty
      ? _capitalize(message)
      : (fallback ?? 'Terjadi kesalahan. Silakan coba lagi.');
}

String _extractMessage(String raw) {
  final match = RegExp(r'message:\s*(.*)\)$').firstMatch(raw);
  if (match != null) return match.group(1)?.trim() ?? raw;
  return raw.replaceFirst('Exception: ', '').trim();
}

bool _isTechnicalMessage(String message) {
  final normalized = message.toLowerCase();
  return normalized.contains('apiexception') ||
      normalized.contains('statuscode') ||
      normalized.startsWith('request gagal') ||
      normalized.contains('null') ||
      normalized.contains('exception:');
}

String _capitalize(String value) {
  if (value.isEmpty) return value;
  return value[0].toUpperCase() + value.substring(1);
}
