import 'dart:typed_data';
import 'package:gal/gal.dart';
import '../../domain/repositories/gallery_repository.dart';
import '../../core/exceptions/camera_exceptions.dart';

class GalleryRepositoryImpl implements GalleryRepository {
  @override
  Future<void> saveImageToGallery(Uint8List imageBytes) async {
    try {
      await Gal.putImageBytes(imageBytes);
    } catch (e) {
      throw GalleryException('Failed to save image to gallery: $e');
    }
  }
}