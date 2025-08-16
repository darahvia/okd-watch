import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/camera_viewmodel.dart';

class OverlayPreviewWidget extends StatelessWidget {
  const OverlayPreviewWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<CameraViewModel>(
      builder: (context, viewModel, child) {
        return Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            height: MediaQuery.of(context).size.height * 0.12,
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.7),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (viewModel.selectedSchool != 'Select School')
                  Text(
                    viewModel.selectedSchool,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                const SizedBox(height: 4),
                Text(
                  viewModel.dateTimeText,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}