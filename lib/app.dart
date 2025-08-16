import 'package:camera_overlay_app/domain/repositories/camera_repository_impl.dart';
import 'package:camera_overlay_app/domain/repositories/gallery_repository_impl.dart';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:provider/provider.dart';
import 'data/services/overlay_service.dart';
import 'presentation/viewmodels/camera_viewmodel.dart';
import 'presentation/screens/camera_screen.dart';

class MyApp extends StatelessWidget {
  final List<CameraDescription> cameras;
  
  const MyApp({Key? key, required this.cameras}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Camera with Overlay',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: MultiProvider(
        providers: [
          Provider<CameraRepositoryImpl>(
            create: (_) => CameraRepositoryImpl(),
          ),
          Provider<GalleryRepositoryImpl>(
            create: (_) => GalleryRepositoryImpl(),
          ),
          Provider<OverlayService>(
            create: (_) => OverlayService(),
          ),
          ChangeNotifierProvider<CameraViewModel>(
            create: (context) => CameraViewModel(
              cameraRepository: context.read<CameraRepositoryImpl>(),
              galleryRepository: context.read<GalleryRepositoryImpl>(),
              overlayService: context.read<OverlayService>(),
            )..initialize(cameras),
          ),
        ],
        child: const CameraScreen(),
      ),
    );
  }
}