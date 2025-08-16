import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:camera/camera.dart';
import '../viewmodels/camera_viewmodel.dart';

class CameraPreviewWidget extends StatelessWidget {
  const CameraPreviewWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<CameraViewModel>(
      builder: (context, viewModel, child) {
        if (viewModel.cameraController == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return Positioned.fill(
          child: CameraPreview(viewModel.cameraController!),
        );
      },
    );
  }
}