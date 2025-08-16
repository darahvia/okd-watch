import 'package:camera_overlay_app/presentation/widgets/school_selector_widget.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/camera_viewmodel.dart';
import '../widgets/camera_preview_widget.dart';
import '../widgets/overlay_preview_widget.dart';
import '../widgets/camera_controls_widget.dart';
import '../../core/constants/app_constants.dart';

class CameraScreen extends StatelessWidget {
  const CameraScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<CameraViewModel>(
        builder: (context, viewModel, child) {
          if (!viewModel.isInitialized) {
            return Center(
              child: viewModel.errorMessage != null
                ? const Text(AppConstants.noCameraMessage)
                : const CircularProgressIndicator(),
            );
          }

          return Stack(
            children: [
              const CameraPreviewWidget(),
              const OverlayPreviewWidget(),
              const SchoolSelectorWidget(),
              const CameraControlsWidget(),
              if (viewModel.errorMessage != null)
                _buildSnackBar(context, viewModel.errorMessage!),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSnackBar(BuildContext context, String message) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final isSuccess = message == AppConstants.photoSavedMessage;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isSuccess ? Colors.green : Colors.red,
        ),
      );
      Provider.of<CameraViewModel>(context, listen: false).clearError();
    });
    return const SizedBox.shrink();
  }
}