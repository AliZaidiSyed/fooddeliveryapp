import 'package:flutter/foundation.dart';

import 'package:fooddeliveryapp/core/services/shared_pref.dart';
import 'package:fooddeliveryapp/core/services/profile_image_service.dart';

class ProfileProvider extends ChangeNotifier {
  bool _disposed = false;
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
      name = await SharedpreferenceHelper.getUserName();
      email = await SharedpreferenceHelper.getUserEmail();

      profileImageUrl = await _imageService.getProfileImage();
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      if (!_disposed) notifyListeners();
    }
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
    super.dispose();
  }
}
