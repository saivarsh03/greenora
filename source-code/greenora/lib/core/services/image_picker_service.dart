import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

/// Cross-platform representation of an image chosen from the user's device.
final class PickedImageData {
  const PickedImageData({
    required this.bytes,
    required this.name,
  });

  final Uint8List bytes;
  final String name;
}

/// Abstraction over platform image picking so Create Post remains testable.
abstract interface class ImagePickerService {
  Future<PickedImageData?> pickFromGallery();
  Future<PickedImageData?> pickFromCamera();
}

/// Production [ImagePickerService] backed by `image_picker`.
///
/// Reads raw bytes so previews and published feed posts work identically on
/// Android, iOS, and Flutter Web without `dart:io` dependencies.
final class PlatformImagePickerService implements ImagePickerService {
  PlatformImagePickerService({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<PickedImageData?> _pick(ImageSource source) async {
    final file = await _picker.pickImage(
      source: source,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    return PickedImageData(
      bytes: bytes,
      name: file.name.isNotEmpty ? file.name : 'garden_photo.jpg',
    );
  }

  @override
  Future<PickedImageData?> pickFromGallery() => _pick(ImageSource.gallery);

  @override
  Future<PickedImageData?> pickFromCamera() => _pick(ImageSource.camera);
}

/// Riverpod provider supplying [ImagePickerService]. Override in tests.
final imagePickerServiceProvider = Provider<ImagePickerService>(
  (ref) => PlatformImagePickerService(),
);
