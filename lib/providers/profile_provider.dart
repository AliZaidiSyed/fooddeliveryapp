import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fooddeliveryapp/core/services/database.dart';
import 'package:flutter/foundation.dart';

import 'package:fooddeliveryapp/core/services/shared_pref.dart';
import 'package:fooddeliveryapp/core/services/profile_image_service.dart';

class ProfileProvider extends ChangeNotifier {
  bool _disposed = false;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _subscription;
  final ProfileImageService _imageService = ProfileImageService();

  String? name;
  String? email;
  String? profileImageUrl;

  bool isLoading = true;
  bool isUploadingImage = false;

  String? error;

  Future<void> loadProfile() async {
    isLoading = true;
    error = null;
    if (!_disposed) notifyListeners();

    try {
      final id = await SharedpreferenceHelper.getUserId();
      if (id == null) throw StateError('User ID unavailable');
      final doc = await DataBaseMethods().userDocument(id).get();
      if (!doc.exists) throw StateError('Account not found');
      if (_disposed) return;
      _applyProfile(doc);
      await _subscription?.cancel();
      if (_disposed) return;
      _subscription = DataBaseMethods().watchUser(id).listen((snapshot) {
        if (_disposed) return;
        if (snapshot.exists) {
          _applyProfile(snapshot);
          error = null;
        } else {
          error = 'Account not found';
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

  void _applyProfile(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    name = data['Name']?.toString();
    email = data['Email']?.toString();
    profileImageUrl = data['ProfileImageUrl']?.toString();
  }

  Future<bool> changeProfileImage() async {
    if (isUploadingImage) return false;

    isUploadingImage = true;
    error = null;
    if (!_disposed) notifyListeners();

    try {
      final url = await _imageService.uploadProfileImage();

      if (url == null) return false;

      profileImageUrl = url;
      if (!_disposed) notifyListeners();

      return true;
    } catch (e) {
      error = e.toString();
      rethrow;
    } finally {
      isUploadingImage = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _subscription?.cancel();
    super.dispose();
  }
}
