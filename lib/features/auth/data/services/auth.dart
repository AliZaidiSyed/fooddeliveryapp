import 'package:firebase_core/firebase_core.dart' show FirebaseException;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fooddeliveryapp/core/services/shared_pref.dart';

class AuthMethod {
  static bool interactiveAuth = false;
  final FirebaseAuth auth = FirebaseAuth.instance;
  final _users = FirebaseFirestore.instance.collection('users');

  Future<User?> getCurrentUser() async => auth.currentUser;

  Future<void> syncSession(User user, {String? enteredEmail}) async {
    final email = user.email;
    if (email == null) throw StateError('Account email unavailable');
    DocumentSnapshot<Map<String, dynamic>>? profile;
    final cachedId = await SharedpreferenceHelper.getUserId();
    for (final id in <String>{user.uid, if (cachedId != null) cachedId}) {
      try {
        final doc = await _users.doc(id).get(const GetOptions(source: Source.server));
        if (doc.exists && doc.data()?['Email']?.toString().trim().toLowerCase() == email.trim().toLowerCase()) {
          profile = doc;
          break;
        }
      } on FirebaseException catch (e) {
        if (e.code != 'permission-denied') rethrow;
      }
    }
    if (profile == null) {
      final candidates = <String>{email, email.trim().toLowerCase(), if (enteredEmail != null) enteredEmail, if (enteredEmail != null) enteredEmail.trim()};
      for (final candidate in candidates) {
        final result = await _users.where('Email', isEqualTo: candidate).get(const GetOptions(source: Source.server));
        if (result.docs.length > 1) throw StateError('Multiple profiles found for this account');
        if (result.docs.isNotEmpty) {
          profile = result.docs.first;
          break;
        }
      }
    }
    if (profile == null) throw StateError('User profile not found');
    final data = profile.data()!;
    final localAddress = await SharedpreferenceHelper.getLegacyAddress(profile.id, email);
    if (data['Address'] == null && localAddress != null) {
      try {
        final ref = profile.reference;
        final address = await FirebaseFirestore.instance.runTransaction<String?>((tx) async {
          final latest = await tx.get(ref);
          final existing = latest.data()?['Address']?.toString();
          if (existing != null) return existing;
          tx.update(ref, {'Address': localAddress});
          return localAddress;
        });
        if (address != null) data['Address'] = address;
      } on FirebaseException {
        data['Address'] = localAddress;
      }
    }
    if (auth.currentUser?.uid != user.uid) throw StateError('Session changed');
    await SharedpreferenceHelper.saveSession(user.uid, profile.id, data);
  }

  Future<void> SignOut() async {
    await auth.signOut();
    await SharedpreferenceHelper.clearSession();
  }

  Future<void> deleteUser() async {
    final user = auth.currentUser;
    if (user == null) throw StateError('User not logged in');
    await user.delete();
    await SharedpreferenceHelper.clearSession();
  }
}
