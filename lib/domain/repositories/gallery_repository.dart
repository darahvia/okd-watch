import 'dart:typed_data';

abstract class GalleryRepository {
  Future<void> saveImageToGallery(Uint8List imageBytes);
}