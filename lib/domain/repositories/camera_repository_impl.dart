import 'package:camera/camera.dart' hide CameraException;
import '../../domain/repositories/camera_repository.dart';
import '../../core/exceptions/camera_exceptions.dart';

class CameraRepositoryImpl implements CameraRepository {
  CameraController? _controller;
  Future<void>? _initializeControllerFuture;
  bool _isProcessing = false;

  @override
  CameraController? get controller => _controller;

  @override
  bool get isInitialized => _controller?.value.isInitialized ?? false;

  @override
  bool get isProcessing => _isProcessing;

  @override
  Future<void> initializeCamera(List<CameraDescription> cameras) async {
    try {
      if (cameras.isEmpty) {
        throw CameraException('No cameras available');
      }

      _controller = CameraController(
        cameras[0],
        ResolutionPreset.high,
      );
      
      _initializeControllerFuture = _controller!.initialize();
      await _initializeControllerFuture;
      await _controller!.setFlashMode(FlashMode.off);

    } catch (e) {
      throw CameraException('Failed to initialize camera: $e');
    }
  }

  @override
  Future<String> takePicture() async {
    if (_controller == null || !isInitialized || _isProcessing) {
      throw CameraException('Camera not ready');
    }

    try {
      _isProcessing = true;
      await _initializeControllerFuture;
      final XFile image = await _controller!.takePicture();
      return image.path;
    } catch (e) {
      throw CameraException('Failed to take picture: $e');
    } finally {
      _isProcessing = false;
    }
  }




  @override
  void dispose() {
    _controller?.dispose();
  }
}