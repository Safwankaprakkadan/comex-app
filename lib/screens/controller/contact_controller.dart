import 'package:flutter/cupertino.dart';
import '../models/contact_model.dart';
import '../services/storage_info_services.dart';

class ContactController with ChangeNotifier {
  final ComexService _service = ComexService();
  List<ComexVisitor> _visitors = [];

  bool _isLoading = false;

  List<ComexVisitor> get visitors => _visitors;
  bool get isLoading => _isLoading;

  Future<void> loadVisitors() async {
    _isLoading = true;
    notifyListeners();

    try {
      _visitors = await _service.fetchVisitors();
    } catch (e) {
      print("Error loading visitors: $e");
      _visitors = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Refresh visitor list
  Future<void> refreshVisitors() async {
    await loadVisitors();
  }

  /// Add a new visitor
  /// Returns true if successfully saved to server and list updated
  // Future<bool> addVisitor(ComexVisitor visitor) async {
  //   final success = await _service.saveComexVisitor(visitor);
  //   if (success) {
  //     await loadVisitors(); // refresh list from server after adding
  //   }
  //   return success;
  // }

  void addVisitor(ComexVisitor visitor) {
    _visitors.insert(0, visitor);
    notifyListeners();
  }

  /// Clear local visitor list (does not affect server data)
  void clearVisitors() {
    _visitors.clear();
    notifyListeners();
  }
}