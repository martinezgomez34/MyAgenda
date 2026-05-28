import 'package:flutter/material.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier { // Extiende ChangeNotifier [cite: 11]
  final AuthRepository repository;

  AuthProvider({required this.repository});

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<bool> login(String usuario, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners(); // Notifica a los listeners del cambio [cite: 12]

    try {
      final user = await repository.login(usuario, password);
      // Aquí normalmente guardarías el token (user.token) en almacenamiento local seguro

      _isLoading = false;
      notifyListeners();
      return true; // Login exitoso
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false; // Falló el login
    }
  }
}