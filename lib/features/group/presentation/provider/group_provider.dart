import 'package:flutter/material.dart';
import '../../domain/entities/group_entity.dart';
import '../../domain/repositories/group_repository.dart';

class GroupProvider extends ChangeNotifier {
  final GroupRepository repository;

  GroupProvider({required this.repository});

  List<GroupEntity> _groups = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<GroupEntity> get groups => _groups;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchGroups() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _groups = await repository.getGroups();
    } catch (e) {
      _errorMessage = "No se pudieron cargar los grupos";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}