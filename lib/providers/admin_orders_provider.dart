import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:fooddeliveryapp/core/services/database.dart';

class AdminOrdersProvider extends ChangeNotifier {
  bool _disposed = false;
  Stream<QuerySnapshot>? orders;
  bool isLoading = true;
  String? error;

  Future<void> loadOrders() async {
    isLoading = true;
    error = null;
    if (!_disposed) notifyListeners();
    try {
      orders = await DataBaseMethods().getAdminOrders();
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
