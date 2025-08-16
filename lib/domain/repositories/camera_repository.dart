import 'package:camera/camera.dart';

abstract class CameraRepository {
  Future<void> initializeCamera(List<CameraDescription> cameras);
  Future<String> takePicture();
  bool get isInitialized;
  bool get isProcessing;
  CameraController? get controller;
  void dispose();
}
