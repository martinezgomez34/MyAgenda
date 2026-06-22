import 'package:flutter/material.dart';
import '../../domain/entities/agenda_entity.dart';
import '../../domain/repositories/agenda_repository.dart';
import 'dart:typed_data';

class AgendaProvider extends ChangeNotifier {
  final AgendaRepository repository;

  AgendaProvider({required this.repository});

  List<AgendaEntity> _agendas = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<AgendaEntity> get agendas => _agendas;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchAgendas() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _agendas = await repository.getAgendas();
      print("✅ ÉXITO: Se cargaron ${_agendas.length} agendas desde el backend."); // <-- Testigo de éxito
    } catch (e, stacktrace) {
      _errorMessage = e.toString();
      print("🚨 ERROR FATAL AL LEER LAS AGENDAS: $e"); // <-- Aquí cantará el problema
      print(stacktrace);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // POST
  // 🔄 Cambiamos Future<void> por Future<bool>
  Future<bool> addAgenda(String titulo, String descripcion, String tipo) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await repository.createAgenda(titulo, descripcion, tipo);
      await fetchAgendas();

      // 🛑 NUEVO: Si fetchAgendas generó un error al mapear, devolvemos false
      if (_errorMessage != null) {
        return false;
      }

      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // DELETE
  Future<bool> deleteAgenda(int id) async {
    try {
      await repository.deleteAgenda(id);
      _agendas.removeWhere((agenda) => agenda.id == id); // Eliminamos de la lista local
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = "No se pudo eliminar la agenda";
      notifyListeners();
      return false;
    }
  }

  bool _isUploading = false;
  bool get isUploading => _isUploading;

  // PUT - Editar Agenda
  Future<bool> updateAgenda(int id, String titulo, String descripcion, String tipo) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Llamamos a tu repositorio para actualizar (Asegúrate de que también exista allí)
      await repository.updateAgenda(id, titulo, descripcion, tipo);

      // Refrescamos la lista para ver los cambios inmediatamente
      await fetchAgendas();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> uploadFileToAgenda(int agendaId, Uint8List bytes, String fileName) async {
    _isUploading = true;
    notifyListeners();

    try {
      final exito = await repository.uploadMedia(agendaId, bytes, fileName);

      // 🔥 NUEVO: Si tuvo éxito, descargamos de nuevo las agendas para ver el cambio
      if (exito) {
        await fetchAgendas();
      }

      return exito;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _isUploading = false;
      notifyListeners();
    }
  }
}