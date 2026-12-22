import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../core/utils/local_image_helper.dart';
import '../models/student_profile.dart';
import 'local_storage_service.dart';

/// Handles selecting a profile image from device gallery or camera and
/// saving it privately in local app storage without uploading anywhere.
class ProfileImageService {
  ProfileImageService._();

  static final ProfileImageService instance = ProfileImageService._();

  final ImagePicker _picker = ImagePicker();

  Future<StudentProfile?> pickAndSaveProfilePhoto({
    ImageSource source = ImageSource.gallery,
  }) async {
    final XFile? picked = await _picker.pickImage(
      source: source,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
    );
    if (picked == null) return null;

    final bytes = await picked.readAsBytes();
    final encoded = base64Encode(bytes);

    String? savedPath;
    if (!kIsWeb) {
      savedPath = await saveAvatarBytesToDevice(bytes, 'profile_avatar.jpg');
    }

    final storage = LocalStorageService.instance;
    final updated = storage.profile.copyWith(
      avatarPath: savedPath ?? storage.profile.avatarPath,
      avatarBase64: encoded,
    );
    await storage.updateProfile(updated);
    return updated;
  }
}
