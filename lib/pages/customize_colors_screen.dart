import 'package:flutter/material.dart';
import 'final_photo_strip_screen.dart';
import 'package:camera/camera.dart';
import '../design/colors.dart';

class CustomizeColorsScreen extends StatefulWidget {
  final List<XFile> photos;
  final String note;
  final Color photostripColor;
  final Color backgroundColor;
  final bool showDateStamp;

  const CustomizeColorsScreen({
    super.key,
    required this.photos,
    required this.note,
    required this.photostripColor,
    required this.backgroundColor,
    required this.showDateStamp,
  });

  @override
  State<CustomizeColorsScreen> createState() => _CustomizeColorsScreenState();
}

class _CustomizeColorsScreenState extends State<CustomizeColorsScreen> {
  late int _selectedPhotostripColor;
  late int _selectedBackgroundColor;
  late bool _showDateStamp;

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

  @override
  void initState() {
    super.initState();
    _selectedPhotostripColor =
        _photostripColors.indexOf(widget.photostripColor);
    _selectedBackgroundColor =
        _backgroundColors.indexOf(widget.backgroundColor);
    _showDateStamp = widget.showDateStamp;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorLightOrange,
      appBar: AppBar(
        title: const Text(
          'Customize',
          style: TextStyle(
            fontSize: 40,              // увеличенный размер, жирный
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
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Photostrip color section
                const Text(
                  'Photostrip Color',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,          // увеличенный размер
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_photostripColors.length, (index) {
                    return GestureDetector(
                      onTap: () => setState(() => _selectedPhotostripColor = index),
                      child: Container(
                        width: 40,
                        height: 40,
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                        decoration: BoxDecoration(
                          color: _photostripColors[index],
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _selectedPhotostripColor == index
                                ? const Color(0xFF8B6914)
                                : Colors.grey[300]!,
                            width: _selectedPhotostripColor == index ? 3 : 1,
                          ),
                        ),
                        child: _selectedPhotostripColor == index
                            ? Icon(
                          Icons.check,
                          color: _photostripColors[index] == Colors.black
                              ? Colors.white
                              : const Color(0xFF8B6914),
                          size: 24,
                        )
                            : null,
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 30),

                // Background color section
                const Text(
                  'Background Color',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,         // увеличенный размер
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_backgroundColors.length, (index) {
                    return GestureDetector(
                      onTap: () => setState(() => _selectedBackgroundColor = index),
                      child: Container(
                        width: 40,
                        height: 40,
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                        decoration: BoxDecoration(
                          color: _backgroundColors[index],
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _selectedBackgroundColor == index
                                ? const Color(0xFF8B6914)
                                : Colors.grey[300]!,
                            width: _selectedBackgroundColor == index ? 3 : 1,
                          ),
                        ),
                        child: _selectedBackgroundColor == index
                            ? const Icon(Icons.check,
                            color: Color(0xFF8B6914), size: 24)
                            : null,
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 30),

                // Date stamp toggle
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Display date stamp',
                      style: TextStyle(
                        fontSize: 22,           // увеличенный размер
                        color: Colors.black87,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Switch(
                      value: _showDateStamp,
                      onChanged: (value) =>
                          setState(() => _showDateStamp = value),
                      activeColor: const Color(0xFF8B6914),
                    ),
                  ],
                ),
                const SizedBox(height: 40),

                // Continue button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => FinalPhotoStripScreen(
                            photos: widget.photos,
                            note: widget.note,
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
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      textStyle: const TextStyle(
                        fontSize: 18,               // увеличенный размер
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
