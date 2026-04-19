import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

/// Small wrapper around `image_picker` that returns the raw bytes so the
/// caller does not have to think about path vs blob URL (mobile vs web).
class UeImagePicker {
  UeImagePicker._();
  static final _picker = ImagePicker();

  static Future<Uint8List?> pickFromCamera({
    int quality = 85,
    double? maxWidth,
  }) =>
      _pick(ImageSource.camera, quality: quality, maxWidth: maxWidth);

  static Future<Uint8List?> pickFromGallery({
    int quality = 85,
    double? maxWidth,
  }) =>
      _pick(ImageSource.gallery, quality: quality, maxWidth: maxWidth);

  static Future<Uint8List?> _pick(
    ImageSource source, {
    required int quality,
    double? maxWidth,
  }) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        imageQuality: quality,
        maxWidth: maxWidth,
      );
      if (file == null) return null;
      return await file.readAsBytes();
    } catch (_) {
      return null;
    }
  }

  /// Shared bottom-sheet UI returning camera / gallery / cancel.
  static Future<Uint8List?> showPickerSheet(
    BuildContext context, {
    int quality = 85,
    double? maxWidth,
    bool allowRemove = false,
    VoidCallback? onRemove,
  }) async {
    final source = await showModalBottomSheet<ImageSource?>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('拍照'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('從相簿選取'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            if (allowRemove)
              ListTile(
                leading: const Icon(Icons.delete_outline,
                    color: Colors.redAccent),
                title: const Text('移除',
                    style: TextStyle(color: Colors.redAccent)),
                onTap: () {
                  Navigator.pop(ctx, null);
                  onRemove?.call();
                },
              ),
          ],
        ),
      ),
    );
    if (source == null) return null;
    return _pick(source, quality: quality, maxWidth: maxWidth);
  }
}
