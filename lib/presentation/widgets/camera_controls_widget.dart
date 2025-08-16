import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/camera_viewmodel.dart';

class CameraControlsWidget extends StatelessWidget {
  const CameraControlsWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<CameraViewModel>(
      builder: (context, viewModel, child) {
        return Positioned(
          bottom: 120,
          left: 0,
          right: 0,
          child: Center(
            child: FloatingActionButton(
              onPressed: viewModel.isProcessing 
                ? null 
                : viewModel.takePictureWithOverlay,
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              child: viewModel.isProcessing
                ? const CircularProgressIndicator(color: Colors.black)
                : const Icon(Icons.camera_alt),
            ),
          ),
        );
      },
    );
  }
}
