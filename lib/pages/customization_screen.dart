// lib/screens/customization_screen.dart
import 'package:flutter/material.dart';
import 'customize_colors_screen.dart';
import '../design/colors.dart';
import 'package:camera/camera.dart';

class CustomizationScreen extends StatefulWidget {
  final List<XFile> photos;
  final String? address; // <-- adresa venită din GPS

  const CustomizationScreen({
    super.key,
    required this.photos,
    this.address,
  });

  @override
  State<CustomizationScreen> createState() => _CustomizationScreenState();
}

class _CustomizationScreenState extends State<CustomizationScreen> {
  final TextEditingController _noteController = TextEditingController();

  final List<Color> _photostripColors = [
    const Color(0xFFF5E6D3),
    const Color(0xFFFFFFFF),
    const Color(0xFFFFC0CB),
    const Color(0xFF000000),
  ];

  final List<Color> _backgroundColors = [
    const Color(0xFFF5E6D3),
    const Color(0xFFE8F4F8),
    const Color(0xFFFFF0F5),
    const Color(0xFFFFFFFF),
  ];

  int _selectedPhotostripColor = 0;
  int _selectedBackgroundColor = 0;
  bool _showDateStamp = true;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorLightOrange,
      appBar: AppBar(
        title: const Text(
          'Add a Note',
          style: TextStyle(
            fontSize: 35,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: accent,
        foregroundColor: ColorLightOrange,
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Note input container
                Container(
                  padding: const EdgeInsets.all(24),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: _backgroundColors[_selectedBackgroundColor],
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Text(
                        'Add a note to your photos',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                              color: Color(0xFF8B6914), width: 2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: TextField(
                          controller: _noteController,
                          maxLength: 50,
                          maxLines: 4,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 20,
                            color: Colors.black87,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Write your note here...',
                            hintStyle: TextStyle(
                              fontSize: 30,
                              color: Colors.black38,
                              fontStyle: FontStyle.italic,
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.all(12),
                            counterStyle: TextStyle(fontSize: 20),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                // Continue button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      final rawNote = _noteController.text.trim();
                      final addr = widget.address ??
                          'Strada Studenților 7, UTM blocul 3'; // fallback

                      // nota finală: NOTA (opțional) + ADRESA de la GPS
                      final fullNote = rawNote.isEmpty
                          ? addr
                          : '$rawNote\n$addr';

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CustomizeColorsScreen(
                            photos: widget.photos,
                            note: fullNote,
                            photostripColor:
                            _photostripColors[_selectedPhotostripColor],
                            backgroundColor:
                            _backgroundColors[_selectedBackgroundColor],
                            showDateStamp: _showDateStamp,
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF8B6914),
                      foregroundColor: ColorLightOrange,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      textStyle: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    child: const Text('Continue'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
