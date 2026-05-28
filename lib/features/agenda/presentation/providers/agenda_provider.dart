import 'package:flutter/material.dart';
import '../../domain/entities/agenda_entity.dart';
import '../../domain/repositories/agenda_repository.dart';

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
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // POST
  Future<bool> addAgenda(String titulo, String desc, String tipo) async {
    try {
      final newAgenda = await repository.createAgenda(titulo, desc, tipo);
      _agendas.add(newAgenda); // Agregamos a la lista local
      notifyListeners(); // La lista en el Dashboard se actualiza mágicamente
      return true;
    } catch (e) {
      _errorMessage = "No se pudo crear la agenda";
      notifyListeners();
      return false;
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

  Future<bool> uploadFileToAgenda(int agendaId, String filePath) async {
    _isUploading = true;
    notifyListeners(); // Notificamos a la UI para mostrar un "Cargando..."

    try {
      final exito = await repository.uploadMedia(agendaId, filePath);
      return exito;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _isUploading = false;
      notifyListeners(); // Ocultamos el indicador de carga
    }
  }
}