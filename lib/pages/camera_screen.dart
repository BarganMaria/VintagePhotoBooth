// lib/screens/camera_screen.dart
import 'dart:async';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:permission_handler/permission_handler.dart';
import '../design/colors.dart';
import 'photo_preview_screen.dart';
import 'package:geolocator/geolocator.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  bool _isInitialized = false;
  String? _errorMessage;

  int _countdown = 0;
  List<XFile> _photos = [];
  bool _isTakingPhotos = false;
  int _currentCameraIndex = 0;

  late stt.SpeechToText _speech;
  bool _isListening = false;
  bool _speechAvailable = false;
  String _lastWords = '';

  Position? _photoLocation;     // <-- coordonatele
  String? _address;             // <-- adresa (din GPS)

  @override
  void initState() {
    super.initState();
    _initCamera();
    _initSpeech();
  }

  Future<void> _initCamera([int cameraIndex = 0]) async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        setState(() {
          _errorMessage = 'No cameras found';
          _isInitialized = true;
        });
        return;
      }

      if (cameraIndex >= _cameras.length) cameraIndex = 0;
      _currentCameraIndex = cameraIndex;

      _controller = CameraController(
        _cameras[cameraIndex],
        ResolutionPreset.high,
        enableAudio: false,
      );

      await _controller!.initialize();
      if (!mounted) return;

      setState(() => _isInitialized = true);
    } catch (e) {
      setState(() {
        _errorMessage = 'Camera error: $e';
        _isInitialized = true;
      });
    }
  }

  Future<void> _switchCamera() async {
    if (_cameras.isEmpty || _controller == null) return;
    int newIndex = (_currentCameraIndex + 1) % _cameras.length;

    setState(() => _isInitialized = false);
    await _controller?.dispose();
    await _initCamera(newIndex);
  }

  Future<void> _initSpeech() async {
    _speech = stt.SpeechToText();
    _speechAvailable = await _speech.initialize(
      onError: (error) {
        if (mounted) setState(() => _isListening = false);
      },
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          if (mounted && _isListening && !_isTakingPhotos) {
            Future.delayed(const Duration(milliseconds: 500), _startListening);
          }
        }
      },
    );
  }

  void _startListening() async {
    if (_isListening || _isTakingPhotos) return;

    final status = await Permission.microphone.request();
    if (!status.isGranted) return;

    if (!_speechAvailable) _speechAvailable = await _speech.initialize();
    if (!_speechAvailable) return;

    setState(() {
      _isListening = true;
      _lastWords = '';
    });

    _speech.listen(
      onResult: (result) {
        if (!mounted) return;

        setState(() => _lastWords = result.recognizedWords);
        if (result.recognizedWords.toLowerCase().contains("cheese")) {
          _stopListening();
          _takePhotoSequence();
        }
      },
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 5),
      partialResults: true,
      cancelOnError: true,
      listenMode: stt.ListenMode.confirmation,
    );
  }

  void _stopListening() {
    if (_speech.isListening) _speech.stop();
    if (mounted) {
      setState(() {
        _isListening = false;
        _lastWords = '';
      });
    }
  }

  Future<Position?> _getPhotoLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      debugPrint('Location service is disabled');
      return null;
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        debugPrint('Location permission denied');
        return null;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      debugPrint('Location permission denied forever');
      return null;
    }

    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    debugPrint('Poză făcută la: ${position.latitude}, ${position.longitude}');
    return position;
  }

  Future<String> _getAddressFromPosition(Position position) async {
    try {
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        return "${p.street}, ${p.locality}, ${p.country}";
      }
    } catch (e) {
      debugPrint("Reverse geocoding failed: $e");
    }
    return "Locație necunoscută";
  }

  Future<void> _takePhotoSequence() async {
    if (_isTakingPhotos ||
        _controller == null ||
        !_controller!.value.isInitialized) return;

    setState(() {
      _isTakingPhotos = true;
      _photos.clear();
    });

    try {
      // 1. GPS înainte de countdown
      final position = await _getPhotoLocation();
      if (position != null) {
        _photoLocation = position;
        _address = await _getAddressFromPosition(position);
        debugPrint('Photo sequence location: $_address');
      }

      // 2. 3-2-1 countdown
      for (int i = 3; i > 0; i--) {
        if (!mounted) return;
        setState(() => _countdown = i);
        await Future.delayed(const Duration(seconds: 1));
      }
      setState(() => _countdown = 0);

      // 3. Faci 3 poze
      for (int i = 0; i < 3; i++) {
        if (!mounted) break;
        final file = await _controller!.takePicture();
        _photos.add(file);

        if (mounted) {
          setState(() => _countdown = -1);
          await Future.delayed(const Duration(milliseconds: 100));
          setState(() => _countdown = 0);
        }
        if (i < 2) await Future.delayed(const Duration(milliseconds: 800));
      }

      // 4. mergi la PhotoPreviewScreen cu address + location
      if (mounted && _photos.isNotEmpty) {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PhotoPreviewScreen(
              photos: _photos,
              location: _photoLocation,
              address: _address,
            ),
          ),
        );
        setState(() => _photos.clear());
      }
    } finally {
      if (mounted) {
        setState(() {
          _countdown = 0;
          _isTakingPhotos = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _stopListening();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Text(
            _errorMessage!,
            style: const TextStyle(color: Colors.white, fontSize: 18),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        alignment: Alignment.center,
        children: [
          if (_controller != null && _controller!.value.isInitialized)
            SizedBox.expand(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: _controller!.value.previewSize!.height,
                  height: _controller!.value.previewSize!.width,
                  child: CameraPreview(_controller!),
                ),
              ),
            ),
          if (_countdown == -1)
            Container(color: Colors.white.withOpacity(0.7)),
          if (_countdown > 0)
            Text(
              '$_countdown',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 120,
                fontWeight: FontWeight.bold,
                shadows: [
                  Shadow(
                    blurRadius: 10,
                    color: Colors.black,
                    offset: Offset(3, 3),
                  )
                ],
              ),
            ),
          if (_isListening)
            Positioned(
              top: 60,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'Say "CHEESE"',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_lastWords.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Text(
                        _lastWords,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          Positioned(
            bottom: 50,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // mic
                GestureDetector(
                  onTap: _speechAvailable
                      ? (_isListening ? _stopListening : _startListening)
                      : null,
                  child: Container(
                    width: 65,
                    height: 65,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _isListening
                          ? Colors.red.withOpacity(0.9)
                          : Colors.white.withOpacity(0.3),
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                    child: Icon(
                      _isListening ? Icons.mic : Icons.mic_none,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                ),
                const SizedBox(width: 30),
                // buton poză
                GestureDetector(
                  onTap: _isTakingPhotos ? null : _takePhotoSequence,
                  child: Container(
                    width: 85,
                    height: 85,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.3),
                      border: Border.all(color: Colors.white, width: 4),
                    ),
                    child: const Icon(
                      Icons.camera_alt,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                ),
                const SizedBox(width: 30),
                // switch camera
                GestureDetector(
                  onTap: _switchCamera,
                  child: Container(
                    width: 65,
                    height: 65,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.3),
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                    child: const Icon(
                      Icons.cameraswitch,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
