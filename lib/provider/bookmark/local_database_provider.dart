// todo-02-provider-01: create a new provider that handle dependency injection
import 'package:flutter/widgets.dart';
import 'package:s2/data/local/local_database_service.dart';
import 'package:s2/data/model/resto.dart';

class LocalDatabaseProvider extends ChangeNotifier {
  // todo-02-provider-02: inject sqlite service
  final LocalDatabaseService _service;

  LocalDatabaseProvider(this._service);

  // todo-02-provider-03: add a state to load a saving process and load a getting value process
  String _message = "";
  String get message => _message;

  List<Resto>? _restoList;
  List<Resto>? get restoList => _restoList;

  Resto? _resto;
  Resto? get resto => _resto;

  // todo-02-provider-04: add a function to save a tourism value
  Future<void> saveRestoValue(Resto value) async {
    try {
      final result = await _service.insertItem(value);

      final isError = result == 0;
      if (isError) {
        _message = "Failed to save your data";
        notifyListeners();
      } else {
        _message = "Your data is saved";
        notifyListeners();
      }
    } catch (e) {
      _message = "Failed to save your data";
      notifyListeners();
    }
  }

  // todo-02-provider-05: add a function to load all tourism value
  Future<void> loadAllRestoValue() async {
    try {
      _restoList = await _service.getAllItems();
      _message = "All of your data is loaded";
      notifyListeners();
    } catch (e) {
      _message = "Failed to load your all data";
      notifyListeners();
    }
  }

  // todo-02-provider-06: add a function to load tourism value based on id
  Future<void> loadRestoValueById(String id) async {
    try {
      _resto = await _service.getItemById(id);
      _message = "Your data is loaded";
      notifyListeners();
    } catch (e) {
      _message = "Failed to load your data";
      notifyListeners();
    }
  }

  // todo-02-provider-07: add a function to remove tourism value based on id
  Future<void> removeRestoValueById(String id) async {
    try {
      await _service.removeItem(id);

      _message = "Your data is removed";
      notifyListeners();
    } catch (e) {
      _message = "Failed to remove your data";
      notifyListeners();
    }
  }

  bool checkItemFavorite(String id) {
    final isSameResto = _resto?.id == id;
    return isSameResto;
  }
}
