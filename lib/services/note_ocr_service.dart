import 'package:flutter/foundation.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

/// On-device OCR service powered by Google ML Kit Text Recognition.
class NoteOcrService {
  NoteOcrService._();

  static final NoteOcrService instance = NoteOcrService._();

  final ImagePicker _picker = ImagePicker();

  bool get isSupportedOnCurrentPlatform =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// Picks or captures an image and extracts Latin text offline on-device.
  Future<String?> scanTextFromImage({
    ImageSource source = ImageSource.camera,
  }) async {
    if (!isSupportedOnCurrentPlatform) {
      throw UnsupportedError(
        'On-device ML Kit text scanner runs on Android and iOS devices.',
      );
    }

    final XFile? picked = await _picker.pickImage(
      source: source,
      maxWidth: 1920,
      maxHeight: 1920,
      imageQuality: 88,
    );
    if (picked == null) return null;

    final inputImage = InputImage.fromFilePath(picked.path);
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final result = await recognizer.processImage(inputImage);
      return result.text.trim();
    } finally {
      await recognizer.close();
    }
  }
}
