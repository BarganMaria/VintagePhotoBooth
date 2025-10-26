import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:camera/camera.dart';
import 'package:gal/gal.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import '../design/colors.dart';

class FinalPhotoStripScreen extends StatefulWidget {
  final List<XFile> photos;
  final String note;
  final Color photostripColor;
  final Color backgroundColor;
  final bool showDateStamp;
  final bool useBlackAndWhite;

  const FinalPhotoStripScreen({
    super.key,
    required this.photos,
    required this.note,
    required this.photostripColor,
    required this.backgroundColor,
    required this.showDateStamp,
    this.useBlackAndWhite = true,
  });

  @override
  State<FinalPhotoStripScreen> createState() => _FinalPhotoStripScreenState();
}

class _FinalPhotoStripScreenState extends State<FinalPhotoStripScreen> {
  final GlobalKey _stripKey = GlobalKey();
  bool _saving = false;

  String _formatDate(DateTime date) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  Future<bool> _requestPermission() async {
    if (Platform.isAndroid) {
      var status = await Permission.photos.status;
      if (status.isGranted) return true;

      status = await Permission.photos.request();
      if (status.isGranted) return true;

      status = await Permission.storage.status;
      if (status.isGranted) return true;

      status = await Permission.storage.request();
      if (status.isGranted) return true;

      if (status.isPermanentlyDenied) {
        await _showPermissionDeniedDialog();
        return false;
      }
      return false;
    } else if (Platform.isIOS) {
      var status = await Permission.photos.status;
      if (status.isGranted || status.isLimited) return true;

      status = await Permission.photos.request();
      if (status.isGranted || status.isLimited) return true;

      if (status.isPermanentlyDenied) {
        await _showPermissionDeniedDialog();
        return false;
      }
      return false;
    }
    return true;
  }

  Future<void> _showPermissionDeniedDialog() async {
    if (!mounted) return;
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Permission Required'),
        content: const Text(
          'Storage permission is required to save your photostrip to the gallery. Please enable it in app settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveStripAsImage() async {
    if (_saving) return;

    try {
      setState(() => _saving = true);

      final hasPermission = await _requestPermission();
      if (!hasPermission) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Row(
                children: [
                  Icon(Icons.warning, color: Colors.white),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text('Permission denied. Please enable storage access in settings.'),
                  ),
                ],
              ),
              backgroundColor: Colors.orange,
              duration: const Duration(seconds: 4),
              action: SnackBarAction(
                label: 'Settings',
                textColor: Colors.white,
                onPressed: () => openAppSettings(),
              ),
            ),
          );
        }
        return;
      }

      await Future.delayed(const Duration(milliseconds: 300));
      final boundary = _stripKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) throw Exception('Could not find render boundary');

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) throw Exception('Failed to convert image to bytes');

      final pngBytes = byteData.buffer.asUint8List();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final tempDir = await getTemporaryDirectory();
      final filePath = '${tempDir.path}/photostrip_$timestamp.png';
      final file = File(filePath);
      await file.writeAsBytes(pngBytes);

      await Gal.putImage(filePath, album: 'Photostrips');

      try {
        await file.delete();
      } catch (_) {}

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Expanded(
                  child: Text('Photostrip saved to gallery!'),
                ),
              ],
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text('Failed to save: ${e.toString()}'),
                ),
              ],
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _buildPhotoStripContent() {
    return Container(
      width: 220,
      decoration: BoxDecoration(
        color: widget.photostripColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 10,
            offset: const Offset(2, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          ...widget.photos.map((photo) {
            final imageWidget = AspectRatio(
              aspectRatio: 1,
              child: Image.file(
                File(photo.path),
                fit: BoxFit.cover,
              ),
            );

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 6.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: widget.useBlackAndWhite
                    ? ColorFiltered(
                  colorFilter: const ColorFilter.matrix([
                    0.2126, 0.7152, 0.0722, 0, 0,
                    0.2126, 0.7152, 0.0722, 0, 0,
                    0.2126, 0.7152, 0.0722, 0, 0,
                    0, 0, 0, 1, 0,
                  ]),
                  child: imageWidget,
                )
                    : imageWidget,
              ),
            );
          }).toList(),

          if (widget.note.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Text(
                widget.note,
                style: const TextStyle(
                  fontFamily: 'ITCEDSCR',
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),
            ),

          if (widget.showDateStamp)
            Padding(
              padding: const EdgeInsets.only(bottom: 12, top: 6),
              child: Text(
                _formatDate(DateTime.now()),
                style: const TextStyle(
                  fontFamily: 'ITCEDSCR',
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: widget.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Your Photostrip',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: accent,
        foregroundColor: ColorLightOrange,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: RepaintBoundary(
              key: _stripKey,
              child: Container(
                color: widget.backgroundColor,
                padding: const EdgeInsets.all(24.0),
                child: _buildPhotoStripContent(),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: ColorLightOrange,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.0),
                    side: const BorderSide(color: accent, width: 2),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                child: const Text('Home'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: _saving ? null : _saveStripAsImage,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8B6914),
                  foregroundColor: ColorLightOrange,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.0),
                    side: const BorderSide(color: Color(0xFF8B6914), width: 2),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                child: Text(_saving ? 'Saving...' : 'Save'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
