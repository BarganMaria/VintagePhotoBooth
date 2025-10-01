import 'package:flutter/material.dart';
import 'design/colors.dart';


void main() {
  runApp(const VintagePhotoboothApp());
}

class VintagePhotoboothApp extends StatelessWidget {
  const VintagePhotoboothApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vintage Photobooth',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'ITCEDSCR', 
        primaryColor: accent,
        scaffoldBackgroundColor: ColorLightOrange,
      ),
      home: const HomeScreen(),
    );
  }
}

// -----------------------------------------------------------------------------
// HomeScreen
// -----------------------------------------------------------------------------

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // 1. Заголовок
            const Padding(
              padding: EdgeInsets.only(top: 40.0, bottom: 20.0),
              child: Text(
                'Vintage Photobooth',
                style: TextStyle(
                  fontSize: 60,
                  fontWeight: FontWeight.bold,
                  color: accent,
                  letterSpacing: 1.5,
                ),
              ),
            ),
            
            // 2. Основная область с переключением картинок
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
                child: PictureSwitcher(containerHeight: size.height * 0.6),
              ),
            ),
            
            // 3. Кнопки
            Padding(
              padding: const EdgeInsets.only(bottom: 30.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  CustomActionButton(text: 'Use camera', onPressed: () {
                    debugPrint('Use camera pressed');
                  }),
                  CustomActionButton(text: 'Upload photos', onPressed: () {
                    debugPrint('Upload photos pressed');
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// PictureSwitcher
// -----------------------------------------------------------------------------

class PictureSwitcher extends StatefulWidget {
  final double containerHeight;

  const PictureSwitcher({super.key, required this.containerHeight});

  @override
  State<PictureSwitcher> createState() => _PictureSwitcherState();
}

class _PictureSwitcherState extends State<PictureSwitcher> {
  // Теперь изначально активна Photostrip
  bool _isQuoteCardActive = false; 

  void _toggleLayout() {
    setState(() {
      _isQuoteCardActive = !_isQuoteCardActive;
    });
  }

  List<Widget> _buildCards() {
    final quoteCard = _buildAnimatedCard(
      imagePath: 'assets/images/Note.png',
      isActive: _isQuoteCardActive, 
      activeScale: 1.0, 
      activeRotation: 0.0,
      inactiveScale: 0.9, 
      inactiveRotation: 0.03,
    );

    final stripPhoto = _buildAnimatedCard(
      imagePath: 'assets/images/Photostrip.png',
      isActive: !_isQuoteCardActive, 
      activeScale: 1.0, 
      activeRotation: 0.0,
      inactiveScale: 0.9, 
      inactiveRotation: -0.03,
    );

    // Активная карточка всегда сверху
    if (!_isQuoteCardActive) {
      // Активна Photostrip → она сверху
      return [quoteCard, stripPhoto];
    } else {
      // Активна Note → она сверху
      return [stripPhoto, quoteCard];
    }
  }

  @override
  Widget build(BuildContext context) {
    final cards = _buildCards(); 

    return GestureDetector(
      onTap: _toggleLayout,
      child: Center(
        child: SizedBox(
          height: widget.containerHeight,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 350), 
            child: Stack(
              alignment: Alignment.center,
              children: cards,
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Исправленная функция _buildAnimatedCard без серых теней
  // ---------------------------------------------------------------------------

  Widget _buildAnimatedCard({
    required String imagePath,
    required bool isActive,
    required double activeScale,
    required double activeRotation,
    required double inactiveScale,
    required double inactiveRotation,
  }) {
    double targetScale = isActive ? activeScale : inactiveScale;
    double targetRotation = isActive ? activeRotation : inactiveRotation;

    return AnimatedScale(
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
      scale: targetScale,
      child: AnimatedRotation(
        duration: const Duration(milliseconds: 500),
        turns: targetRotation,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10), // Опционально
          child: Image.asset(
            imagePath,
            height: double.infinity,
            width: double.infinity,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// CustomActionButton
// -----------------------------------------------------------------------------

class CustomActionButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;

  const CustomActionButton({
    super.key,
    required this.text,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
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
      child: Text(text),
    );
  }
}
