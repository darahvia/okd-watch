import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:gal/gal.dart';
import 'dart:io';
import 'dart:ui' as ui;
import 'dart:typed_data';
import 'dart:async';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Get available cameras
  final cameras = await availableCameras();
  
  runApp(MyApp(cameras: cameras));
}

class MyApp extends StatelessWidget {
  final List<CameraDescription> cameras;
  
  const MyApp({Key? key, required this.cameras}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Camera with Overlay',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: CameraScreen(cameras: cameras),
    );
  }
}

class CameraScreen extends StatefulWidget {
  final List<CameraDescription> cameras;
  
  const CameraScreen({Key? key, required this.cameras}) : super(key: key);

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController? _controller;
  Future<void>? _initializeControllerFuture;
  bool _isProcessing = false;
  String _locationText = 'Getting location...';
  String _dateTimeText = '';
  final GlobalKey _overlayKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _initializeCamera();
    _updateDateTime();
    _getCurrentLocation();
    
    // Update time every second
    Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        _updateDateTime();
      } else {
        timer.cancel();
      }
    });
  }

  void _initializeCamera() {
    if (widget.cameras.isNotEmpty) {
      _controller = CameraController(
        widget.cameras[0],
        ResolutionPreset.high,
      );
      _initializeControllerFuture = _controller!.initialize();
    }
  }

  void _updateDateTime() {
    final now = DateTime.now();
    final formatter = DateFormat('MMM dd, yyyy • hh:mm:ss a');
    setState(() {
      _dateTimeText = formatter.format(now);
    });
  }

Future<void> _getCurrentLocation() async {
  try {
    // Request location permission
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() {
          _locationText = 'Location permission denied';
        });
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      setState(() {
        _locationText = 'Location permissions are permanently denied';
      });
      return;
    }

    // Get current position with high accuracy
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
      timeLimit: Duration(seconds: 10), // Add timeout
    );

    // Get address from coordinates
    List<Placemark> placemarks = await placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );

    if (placemarks.isNotEmpty) {
      Placemark place = placemarks[0];
      
      // Build more specific location string
      List<String> locationParts = [];
      
      // Add street number and name if available
      if (place.street != null && place.street!.isNotEmpty) {
        locationParts.add(place.street!);
      }
      
      // Add sublocality (neighborhood/barangay) if available
      if (place.subLocality != null && place.subLocality!.isNotEmpty) {
        locationParts.add(place.subLocality!);
      }
      
      // Add locality (city/municipality)
      if (place.locality != null && place.locality!.isNotEmpty) {
        locationParts.add(place.locality!);
      }
      
      // Add administrative area (province/state)
      if (place.administrativeArea != null && place.administrativeArea!.isNotEmpty) {
        locationParts.add(place.administrativeArea!);
      }
      
      // Add country
      if (place.country != null && place.country!.isNotEmpty) {
        locationParts.add(place.country!);
      }
      
      // Join parts with commas, limit to prevent overflow
      String locationString = locationParts.take(4).join(', ');
      
      // If still too generic, add coordinates
      if (locationParts.length < 2) {
        locationString += ' (${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)})';
      }
      
      setState(() {
        _locationText = locationString;
      });
    } else {
      // Fallback to coordinates if no placemark found
      setState(() {
        _locationText = 'Lat: ${position.latitude.toStringAsFixed(6)}, Lng: ${position.longitude.toStringAsFixed(6)}';
      });
    }
  } catch (e) {
    setState(() {
      _locationText = 'Unable to get location: ${e.toString()}';
    });
  }
}

  Future<void> _takePictureWithOverlay() async {
    if (_controller == null || !_controller!.value.isInitialized || _isProcessing) {
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      // Ensure the camera is initialized
      await _initializeControllerFuture;

      // Take the picture
      final XFile image = await _controller!.takePicture();

      // Create overlay image
      await _createImageWithOverlay(image.path);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Photo saved to gallery!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error taking picture: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  Future<void> _createImageWithOverlay(String imagePath) async {
    // Read the original image
    File imageFile = File(imagePath);
    Uint8List imageBytes = await imageFile.readAsBytes();
    ui.Codec codec = await ui.instantiateImageCodec(imageBytes);
    ui.FrameInfo frameInfo = await codec.getNextFrame();
    ui.Image originalImage = frameInfo.image;

    // Load logos
    final depedLogoBytes = await rootBundle.load('assets/images/deped_logo.png');
    final sbfpLogoBytes = await rootBundle.load('assets/images/sbfp_logo.png');
    
    final depedCodec = await ui.instantiateImageCodec(depedLogoBytes.buffer.asUint8List());
    final sbfpCodec = await ui.instantiateImageCodec(sbfpLogoBytes.buffer.asUint8List());
    
    final depedFrame = await depedCodec.getNextFrame();
    final sbfpFrame = await sbfpCodec.getNextFrame();
    
    final depedLogo = depedFrame.image;
    final sbfpLogo = sbfpFrame.image;

    // Create a canvas to draw on
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final imageSize = Size(originalImage.width.toDouble(), originalImage.height.toDouble());

    // Draw the original image
    canvas.drawImage(originalImage, Offset.zero, Paint());

    // Create overlay
    _drawOverlay(canvas, imageSize, depedLogo, sbfpLogo);

    // Convert to image
    final picture = recorder.endRecording();
    final img = await picture.toImage(originalImage.width, originalImage.height);
    final pngBytes = await img.toByteData(format: ui.ImageByteFormat.png);

    // Save to temporary file
    final tempDir = await getTemporaryDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final tempFile = File('${tempDir.path}/photo_with_overlay_$timestamp.png');
    await tempFile.writeAsBytes(pngBytes!.buffer.asUint8List());

    // Save to gallery
    await Gal.putImageBytes(pngBytes!.buffer.asUint8List());

    // Clean up
    await imageFile.delete();
  }

  void _drawOverlay(Canvas canvas, Size imageSize, ui.Image depedLogo, ui.Image sbfpLogo) {
    // Create semi-transparent black background for text
    final overlayPaint = Paint()
      ..color = Colors.black.withOpacity(0.7)
      ..style = PaintingStyle.fill;

    final overlayHeight = imageSize.height * 0.12;
    final overlayRect = Rect.fromLTWH(
      0,
      imageSize.height - overlayHeight,
      imageSize.width,
      overlayHeight,
    );
    canvas.drawRect(overlayRect, overlayPaint);

    // Draw logos at top
    final logoSize = imageSize.width * 0.08;
    final logoY = imageSize.height * 0.02;
    final spacing = imageSize.width * 0.02;
    
    // Draw SBFP logo
    final sbfpRect = Rect.fromLTWH(spacing, logoY, logoSize, logoSize);
    canvas.drawImageRect(sbfpLogo, 
        Rect.fromLTWH(0, 0, sbfpLogo.width.toDouble(), sbfpLogo.height.toDouble()),
        sbfpRect, Paint());
    
    // Draw DepEd logo
    final depedRect = Rect.fromLTWH(spacing + logoSize + spacing, logoY, logoSize, logoSize);
    canvas.drawImageRect(depedLogo,
        Rect.fromLTWH(0, 0, depedLogo.width.toDouble(), depedLogo.height.toDouble()),
        depedRect, Paint());

    // Draw header text
    final headerFontSize = imageSize.width * 0.035;
    final headerTextStyle = TextStyle(
      color: Colors.white,
      fontSize: headerFontSize,
      fontWeight: FontWeight.bold,
    );

    final sbfpPainter = TextPainter(
      text: TextSpan(text: 'SBFP Implementation 2025-2026', style: headerTextStyle),
      textDirection: ui.TextDirection.ltr,
    );
    sbfpPainter.layout();
    sbfpPainter.paint(canvas, Offset(spacing + logoSize * 2 + spacing * 2, logoY));

    final depedPainter = TextPainter(
      text: TextSpan(text: 'DepEd Cadiz', style: headerTextStyle),
      textDirection: ui.TextDirection.ltr,
    );
    depedPainter.layout();
    depedPainter.paint(canvas, Offset(spacing + logoSize * 2 + spacing * 2, logoY + sbfpPainter.height + spacing * 0.3));

    // Calculate font size based on image size
    final fontSize = imageSize.width * 0.04;
    
    // Style for location text
    final locationTextStyle = TextStyle(
      color: Colors.white,
      fontSize: fontSize,
      fontWeight: FontWeight.w600,
    );

    // Style for date/time text
    final dateTimeTextStyle = TextStyle(
      color: Colors.white70,
      fontSize: fontSize * 0.8,
      fontWeight: FontWeight.w400,
    );

    // Draw location text
    final locationPainter = TextPainter(
      text: TextSpan(text: _locationText, style: locationTextStyle),
      textDirection: ui.TextDirection.ltr,
    );
    locationPainter.layout();
    
    final locationY = imageSize.height - overlayHeight + (overlayHeight * 0.25);
    locationPainter.paint(canvas, Offset(fontSize * 0.8, locationY));

    // Draw date/time text
    final dateTimePainter = TextPainter(
      text: TextSpan(text: _dateTimeText, style: dateTimeTextStyle),
      textDirection: ui.TextDirection.ltr,
    );
    dateTimePainter.layout();
    
    final dateTimeY = locationY + locationPainter.height + (fontSize * 0.2);
    dateTimePainter.paint(canvas, Offset(fontSize * 0.8, dateTimeY));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _controller == null
          ? Center(child: Text('No camera available'))
          : FutureBuilder<void>(
              future: _initializeControllerFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.done) {
                  return Stack(
                    children: [
                      // Camera preview
                      Positioned.fill(
                        child: CameraPreview(_controller!),
                      ),
                      
                      // Live overlay preview
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          height: MediaQuery.of(context).size.height * 0.12,
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.7),
                          ),
                          padding: EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _locationText,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                _dateTimeText,
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      
                      // Camera controls
                      Positioned(
                        bottom: 120,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: FloatingActionButton(
                            onPressed: _isProcessing ? null : _takePictureWithOverlay,
                            child: _isProcessing
                                ? CircularProgressIndicator(color: Colors.white)
                                : Icon(Icons.camera_alt),
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.black,
                          ),
                        ),
                      ),
                    ],
                  );
                } else {
                  return Center(child: CircularProgressIndicator());
                }
              },
            ),
    );
  }
}