import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

class ErrorHandler {
  static String getMessage(Object error) {
    if (error is SocketException) {
      return 'Sin conexión a internet. Verifica tu red e intenta nuevamente.';
    }
    if (error is AuthException) {
      final msg = error.message.toLowerCase();
      if (msg.contains('invalid login credentials')) {
        return 'Correo o contraseña incorrectos.';
      }
      if (msg.contains('user already registered')) {
        return 'Este correo ya está registrado.';
      }
      if (msg.contains('password should be at least')) {
        return 'La contraseña debe tener al menos 6 caracteres.';
      }
      return 'Error de autenticación: ${error.message}';
    }
    if (error is PostgrestException) {
      if (error.code == '23505') {
        return 'Ya existe un registro duplicado (cédula, número de lista o voto ya emitido).';
      }
      return 'Error en el servidor remoto: ${error.message}';
    }
    final text = error.toString();
    if (text.contains('SocketException') ||
        text.contains('Failed host lookup') ||
        text.contains('ClientException')) {
      return 'No se pudo conectar con el servidor. Revisa tu conexión a internet.';
    }
    return text.replaceFirst('Exception: ', '');
  }
}