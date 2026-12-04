import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:fooddeliveryapp/core/services/shared_pref.dart';

class DataBaseMethods {
  final _db = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> userDocument(String id) => _db.collection('users').doc(id);

  Stream<DocumentSnapshot<Map<String, dynamic>>> watchUser(String id) => userDocument(id).snapshots();

  Future<void> _checkSession(String id) async {
    if (FirebaseAuth.instance.currentUser == null || await SharedpreferenceHelper.getUserId() != id) {
      throw StateError('Session unavailable');
    }
  }

  int _walletAmount(Map<String, dynamic>? data) {
    final amount = int.tryParse(data?['Wallet']?.toString() ?? '');
    if (amount == null || amount < 0) throw StateError('Invalid wallet balance');
    return amount;
  }

  Future<void> saveAddress(String id, String address) async {
    await _checkSession(id);
    await userDocument(id).update({'Address': address});
  }

  Future<void> creditWallet(String id, String paymentId, int amount, String date) async {
    await _checkSession(id);
    if (amount <= 0 || paymentId.isEmpty || paymentId.contains('/')) throw StateError('Invalid payment');
    final user = userDocument(id);
    final entry = user.collection('Transaction').doc(paymentId);
    await _db.runTransaction<void>((tx) async {
      final profile = await tx.get(user);
      final previous = await tx.get(entry);
      if (previous.exists) return;
      final balance = _walletAmount(profile.data());
      tx.update(user, {'Wallet': (balance + amount).toString()});
      tx.set(entry, {'Amount': amount.toString(), 'Date': date, 'Timestamp': FieldValue.serverTimestamp(), 'Type': 'Added'});
    });
  }

  Future<void> placeOrder(String id, String orderId, Map<String, dynamic> order) async {
    await _checkSession(id);
    final amount = int.tryParse(order['Total'].toString());
    if (amount == null || amount <= 0) throw StateError('Invalid order amount');
    final user = userDocument(id);
    final ownOrder = user.collection('Orders').doc(orderId);
    final adminOrder = _db.collection('Orders').doc(orderId);
    await _db.runTransaction<void>((tx) async {
      final profile = await tx.get(user);
      final existing = await tx.get(ownOrder);
      if (existing.exists) return;
      final balance = _walletAmount(profile.data());
      if (balance < amount) throw StateError('Add Some Money to Your Wallet');
      tx.update(user, {'Wallet': (balance - amount).toString()});
      tx.set(ownOrder, order);
      tx.set(adminOrder, order);
    });
  }

  Future<int> refundOrder(String id, String orderId, String date) async {
    await _checkSession(id);
    final user = userDocument(id);
    final ownOrder = user.collection('Orders').doc(orderId);
    final adminOrder = _db.collection('Orders').doc(orderId);
    final entry = user.collection('Transaction').doc('refund_$orderId');
    return _db.runTransaction<int>((tx) async {
      final profile = await tx.get(user);
      final order = await tx.get(ownOrder);
      final admin = await tx.get(adminOrder);
      final data = order.data();
      if (data == null || data['Status'] != 'Pending' || admin.data()?['Status'] != 'Pending') throw StateError('Order is no longer pending');
      final amount = int.tryParse(data['Total'].toString());
      if (amount == null || amount <= 0) throw StateError('Invalid refund amount');
      final balance = _walletAmount(profile.data());
      tx.update(user, {'Wallet': (balance + amount).toString()});
      tx.update(ownOrder, {'Status': 'Cancelled'});
      tx.update(adminOrder, {'Status': 'Cancelled'});
      tx.set(entry, {'Amount': amount.toString(), 'Type': 'Refund', 'Date': date, 'Timestamp': FieldValue.serverTimestamp()});
      return amount;
    });
  }

  Future<void> deliverOrder(String id, String orderId) async {
    final ownOrder = userDocument(id).collection('Orders').doc(orderId);
    final adminOrder = _db.collection('Orders').doc(orderId);
    await _db.runTransaction<void>((tx) async {
      final order = await tx.get(ownOrder);
      final admin = await tx.get(adminOrder);
      if (order.data()?['Status'] != 'Pending' || admin.data()?['Status'] != 'Pending') {
        throw StateError('Order is no longer pending');
      }
      tx.update(ownOrder, {'Status': 'Delivered'});
      tx.update(adminOrder, {'Status': 'Delivered'});
    });
  }

  Future addUserDetails(Map<String, dynamic> userInfoMap, String id) async {
    return await FirebaseFirestore.instance
        .collection("users")
        .doc(id)
        .set(userInfoMap);
  }

  Future addUserOrderDetails(
    Map<String, dynamic> userOrderMap,
    String id,
    String orderId,
  ) async {
    return await FirebaseFirestore.instance
        .collection("users")
        .doc(id)
        .collection('Orders')
        .doc(orderId)
        .set(userOrderMap);
  }

  Future addAdminOrderDetails(
    Map<String, dynamic> userOrderMap,
    String orderId,
  ) async {
    return await FirebaseFirestore.instance
        .collection("Orders")
        .doc(orderId)
        .set(userOrderMap);
  }

  static Future<Stream<QuerySnapshot>> getUserOrders(String id) async {
    return await FirebaseFirestore.instance
        .collection('users')
        .doc(id)
        .collection('Orders')
        .orderBy('Timestamp', descending: true)
        .snapshots();
  }

  Future<QuerySnapshot> getUserWalletbyemail(String email) async {
    return await FirebaseFirestore.instance
        .collection('users')
        .where("Email", isEqualTo: email)
        .get();
  }

  Future updateUserWallet(String amount, String id) async {
    return await FirebaseFirestore.instance.collection('users').doc(id).update({
      "Wallet": amount,
    });
  }

  Future<Stream<QuerySnapshot>> getAdminOrders() async {
    return await FirebaseFirestore.instance
        .collection('Orders')
        .where("Status", isEqualTo: "Pending")
        .snapshots();
  }

  Future updateAdminOrder(String id) async {
    return await FirebaseFirestore.instance.collection('Orders').doc(id).update(
      {"Status": 'Delivered'},
    );
  }

  Future updateUserOrder(String userid, String docid) async {
    return await FirebaseFirestore.instance
        .collection('users')
        .doc(userid)
        .collection("Orders")
        .doc(docid)
        .update({"Status": 'Delivered'});
  }

  Future DeleteUser(String id) async {
    return await FirebaseFirestore.instance
        .collection('users')
        .doc(id)
        .delete();
  }

  Future<Stream<QuerySnapshot>> getAllUsers() async {
    return await FirebaseFirestore.instance.collection('users').snapshots();
  }

  static Future addUserTransaction(
    Map<String, dynamic> userTransactionMap,
    String id,
  ) async {
    return await FirebaseFirestore.instance
        .collection("users")
        .doc(id)
        .collection('Transaction')
        .add(userTransactionMap);
  }

  static Future<Stream<QuerySnapshot>> getUsersTransactions(String id) async {
    return await FirebaseFirestore.instance
        .collection('users')
        .doc(id)
        .collection('Transaction')
        .orderBy('Timestamp', descending: true)
        .snapshots();
  }

  Future cancelAdminOrder(String orderId) async {
    return await FirebaseFirestore.instance
        .collection('Orders')
        .doc(orderId)
        .update({"Status": "Cancelled"});
  }

  Future cancelUserOrder(String userId, String orderId) async {
    return await FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('Orders')
        .doc(orderId)
        .update({"Status": "Cancelled"});
  }
}
