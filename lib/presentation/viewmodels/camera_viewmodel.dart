import 'dart:async';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import '../../domain/repositories/camera_repository.dart';
import '../../domain/repositories/gallery_repository.dart';
import '../../domain/entities/overlay_config.dart';
import '../../data/services/overlay_service.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/constants/overlay_constants.dart';
import '../../core/constants/app_constants.dart';

class CameraViewModel extends ChangeNotifier {
  final CameraRepository _cameraRepository;
  final GalleryRepository _galleryRepository;
  final OverlayService _overlayService;

  Timer? _timer;
  String _dateTimeText = '';
  String? _errorMessage;
  bool _isInitialized = false;

  CameraViewModel({
    required CameraRepository cameraRepository,
    required GalleryRepository galleryRepository,
    required OverlayService overlayService,
  })  : _cameraRepository = cameraRepository,
        _galleryRepository = galleryRepository,
        _overlayService = overlayService;

  // Getters
  String get dateTimeText => _dateTimeText;
  String? get errorMessage => _errorMessage;
  bool get isInitialized => _isInitialized;
  bool get isProcessing => _cameraRepository.isProcessing;
  CameraController? get cameraController => _cameraRepository.controller;
  String _selectedSchool = 'Select School';
  final List<String> _schools = [
    'SDO Cadiz City',
    // DISTRICT I
    'Alimatoc Elementary School',
    'Cadiz East II Elementary School',
    'Hiyang-Hiyang Elem School',
    'Paniqui-on Elementary School',
    'Pedro Pitogo Elementary School',
    'San Andres Elementary School',
    'Tiglawigan Elementary School',
    'Manara Elementary School',

    // DISTRICT II
    'Agudo Elementary School',
    'Dr. V.F. Gustilo Elementary School',
    'Martin A. Quiachon Elementary School',
    'Pedro E. Ramos Elementary School',
    'Sewahon Elementary School',
    'SPED Training Center',
    'Villacin Elementary School',

    // DISTRICT III
    'Bayabas Elementary School',
    'Cadiz East I Elementary School',
    'Cabahug Elementary School',
    'Don Ricardo Jesena Elementary School',
    'Tres Andanas Elementary School',
    'Floro L. Reboton Elementary School',
    'V. Patricio Elementary School',
    'Yee-on Elementary School',

    // DISTRICT IV
    'Alingating Elementary School',
    'Cotcot Elementary School',
    'Escolastica Elementary School',
    'F.M Cabras Elementary School',
    'Igcamalig Elementary School',
    'Manuel J. Escalante Elementary School',
    'Sangay Elementary School',
    'Mabini Elementary School',

    // DISTRICT V
    'Cadiz West I Elementary School',
    'Don Luis Consing Elementary School',
    'Egido Fernandez Elementary School',
    'Progreso Elementary School',
    'San Rafael Elementary School',
    'Luis Uy Chiat Elementary School',

    // DISTRICT VI
    'Aluyan Elementary School',
    'Cadiz Viejo Elementary School',
    'Cadiz West II Elementary School',
    'Gen. A. Lacson Elementary School',
    'Hon. P. Villena Elementary School',
    'Sombito Elementary School',
    'Tagbanon Elementary School',

    // DISTRICT VII
    'Andres Bonifacio Elementary School',
    'Balandra Elementary School',
    'Burgos Elementary School',
    'Daga Elementary School',
    'Caduhaan Elementary School',
    'Severino Escaro Integrated School',
    'M.V. Gamboa Elementary School',
  ];

  String get selectedSchool => _selectedSchool;
  List<String> get schools => _schools;

  Future<void> initialize(List<CameraDescription> cameras) async {
    try {
      await _cameraRepository.initializeCamera(cameras);
      _isInitialized = true;
      _startDateTimeTimer();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  void selectSchool(String school) {
    _selectedSchool = school;
    notifyListeners();
  }

  void _startDateTimeTimer() {
    _updateDateTime();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateDateTime();
    });
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _updateDateTime() {
    _dateTimeText = DateFormatter.formatDateTime(DateTime.now());
    notifyListeners();
  }

  Future<void> takePictureWithOverlay() async {
    if (!_isInitialized || isProcessing) return;

    try {
      _errorMessage = null;
      notifyListeners();

      final imagePath = await _cameraRepository.takePicture();

      final overlayConfig = OverlayConfig(
        dateTime: _dateTimeText,
        schoolName: _selectedSchool,
        sbfpText: OverlayConstants.sbfpText,
        depedText: OverlayConstants.depedText,
      );

      final imageWithOverlay = await _overlayService.createImageWithOverlay(
        imagePath,
        overlayConfig,
      );

      await _galleryRepository.saveImageToGallery(imageWithOverlay);

      _errorMessage = AppConstants.photoSavedMessage;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error taking picture: $e';
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _cameraRepository.dispose();
    super.dispose();
  }
}
