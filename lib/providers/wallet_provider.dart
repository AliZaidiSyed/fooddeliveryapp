import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:fooddeliveryapp/core/services/database.dart';
import 'package:fooddeliveryapp/core/services/shared_pref.dart';

class WalletProvider extends ChangeNotifier {
  bool _disposed = false;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _subscription;
  String? email;
  String? userId;
  String? wallet;
  Stream<QuerySnapshot>? transactions;
  bool isLoading = true;
  bool isProcessingPayment = false;
  String? error;

  Future<void> loadWallet() async {
    isLoading = true;
    error = null;
    if (!_disposed) notifyListeners();
    try {
      final loadedEmail = await SharedpreferenceHelper.getUserEmail();
      final loadedId = await SharedpreferenceHelper.getUserId();
      if (loadedEmail == null || loadedId == null) {
        throw StateError('Wallet user details are unavailable');
      }
      final loadedTransactions = await DataBaseMethods.getUsersTransactions(
        loadedId,
      );
      final doc = await DataBaseMethods().userDocument(loadedId).get();
      if (!doc.exists) throw StateError('Wallet account not found');
      if (_disposed) return;
      email = loadedEmail;
      userId = loadedId;
      transactions = loadedTransactions;
      wallet = doc.data()?['Wallet']?.toString() ?? '0';
      await _subscription?.cancel();
      if (_disposed) return;
      _subscription = DataBaseMethods().watchUser(loadedId).listen((snapshot) {
        if (_disposed) return;
        if (!snapshot.exists) {
          error = 'Wallet account not found';
        } else {
          wallet = snapshot.data()?['Wallet']?.toString() ?? '0';
          error = null;
        }
        notifyListeners();
      }, onError: (Object e) {
        if (_disposed) return;
        error = e.toString();
        notifyListeners();
      });
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      if (!_disposed) notifyListeners();
    }
  }

  void setProcessingPayment(bool value) {
    if (isProcessingPayment == value) return;
    isProcessingPayment = value;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _subscription?.cancel();
    super.dispose();
  }
}
