class CameraException implements Exception {
  final String message;
  CameraException(this.message);
  
  @override
  String toString() => 'CameraException: $message';
}

class GalleryException implements Exception {
  final String message;
  GalleryException(this.message);
  
  @override
  String toString() => 'GalleryException: $message';
}
