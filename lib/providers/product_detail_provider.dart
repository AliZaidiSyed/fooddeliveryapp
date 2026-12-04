import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:fooddeliveryapp/core/services/database.dart';
import 'package:fooddeliveryapp/core/services/shared_pref.dart';

class ProductDetailProvider extends ChangeNotifier {
  final int unitPrice;
  ProductDetailProvider(this.unitPrice);

  int _quantity = 1;
  int get quantity => _quantity;
  int get totalPrice => _quantity * unitPrice;
  String? name, id, email, address, wallet;
  bool isLoading = true;
  String? error;
  bool _disposed = false;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _subscription;
  bool isOrdering = false;

  void increment() {
    _quantity++;
    notifyListeners();
  }

  void decrement() {
    if (_quantity <= 1) return;
    _quantity--;
    notifyListeners();
  }

  Future<void> loadCheckoutDetails() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      final loadedId = await SharedpreferenceHelper.getUserId();
      if (loadedId == null) throw StateError('User ID unavailable');
      final doc = await DataBaseMethods().userDocument(loadedId).get();
      if (!doc.exists) throw StateError('Account not found');
      if (_disposed) return;
      id = loadedId;
      _applyProfile(doc);
      address ??= await SharedpreferenceHelper.getUserAddress();
      await _subscription?.cancel();
      if (_disposed) return;
      _subscription = DataBaseMethods().watchUser(loadedId).listen((snapshot) {
        if (_disposed) return;
        if (!snapshot.exists) {
          error = 'Account not found';
        } else {
          _applyProfile(snapshot);
          error = null;
        }
        notifyListeners();
      }, onError: (Object e) {
        if (_disposed) return;
        error = e.toString();
        notifyListeners();
      });
    } catch (e) {
      if (_disposed) return;
      error = e.toString();
    } finally {
      if (!_disposed) {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  void _applyProfile(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    name = data['Name']?.toString();
    email = data['Email']?.toString();
    address = data['Address']?.toString() ?? address;
    wallet = data['Wallet']?.toString() ?? '0';
  }

  Future<void> updateAddress(String newAddress) async {
    final userId = id;
    if (userId == null) throw StateError('User ID unavailable');
    await DataBaseMethods().saveAddress(userId, newAddress);
    if (_disposed) return;
    address = newAddress;
    await SharedpreferenceHelper.saveUserAddress(newAddress);
    if (!_disposed) notifyListeners();
  }

  void setOrdering(bool value) {
    if (_disposed) return;
    isOrdering = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _subscription?.cancel();
    super.dispose();
  }
}
