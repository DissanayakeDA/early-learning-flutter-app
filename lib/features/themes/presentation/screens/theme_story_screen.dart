import 'package:flutter/material.dart';
import '../../models/theme_activity.dart';
import '../widgets/theme_header_bar.dart';
import '../../../../core/localization/tr.dart';
import '../../../../core/assets/app_assets.dart';

class ThemeStoryScreen extends StatefulWidget {
  final ThemeActivity activity;

  const ThemeStoryScreen({super.key, required this.activity});

  @override
  State<ThemeStoryScreen> createState() => _ThemeStoryScreenState();
}

class _ThemeStoryScreenState extends State<ThemeStoryScreen> {
  int _currentPage = 0;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    final pages = widget.activity.gameData['pages'] as List;
    if (_currentPage < pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      widget.activity.isCompleted = true;
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = widget.activity.gameData['pages'] as List;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: ThemeAppBar(
        title: widget.activity.title,
        themeColor: Colors.orange,
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 800),
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemCount: pages.length,
            itemBuilder: (context, index) {
              final page = pages[index];
              return Stack(
                fit: StackFit.expand,
                children: [
                  Image(image: AppAssets.image(
                    page['imagePath']),
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Center(
                        child: Icon(Icons.image_not_supported,
                            color: Colors.white, size: 100),
                      );
                    },
                  ),
                  // Frosted / dark gradient background for text
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(24, 60, 24, 32),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Colors.black.withOpacity(0.9),
                            Colors.black.withOpacity(0.5),
                            Colors.transparent,
                          ],
                        ),
                      ),
                      child: Text(
                        page['text'],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          height: 1.4,
                          shadows: [
                            Shadow(
                              color: Colors.black54,
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _nextPage,
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        label: Text(
          _currentPage == pages.length - 1 ? tr(context, 'ඉවරයි', ta: 'முடிந்தது', en: 'Done') : tr(context, 'ඊළඟ', ta: 'அடுத்தது', en: 'Next'),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        icon: Icon(_currentPage == pages.length - 1
            ? Icons.check
            : Icons.arrow_forward),
      ),
    );
  }
}
