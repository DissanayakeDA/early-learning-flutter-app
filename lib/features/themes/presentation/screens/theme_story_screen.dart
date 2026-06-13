import 'package:flutter/material.dart';
import '../../models/theme_activity.dart';

class ThemeStoryScreen extends StatefulWidget {
  final ThemeActivity activity;

  const ThemeStoryScreen({Key? key, required this.activity}) : super(key: key);

  @override
  _ThemeStoryScreenState createState() => _ThemeStoryScreenState();
}

class _ThemeStoryScreenState extends State<ThemeStoryScreen> {
  int _currentPage = 0;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    // Here we would normally play the audio for the first page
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
      // Mark as completed and go back
      widget.activity.isCompleted = true;
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = widget.activity.gameData['pages'] as List;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(widget.activity.title),
        backgroundColor: Colors.orange,
      ),
      body: PageView.builder(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
            _currentPage = index;
          });
          // Normally trigger audio here for the new page
        },
        itemCount: pages.length,
        itemBuilder: (context, index) {
          final page = pages[index];
          return Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                page['imagePath'],
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const Center(
                    child: Icon(Icons.image_not_supported,
                        color: Colors.white, size: 100),
                  );
                },
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withOpacity(0.9),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  child: Text(
                    page['text'],
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _nextPage,
        backgroundColor: Colors.orange,
        label: Text(
            _currentPage == pages.length - 1 ? 'ඉවරයි (Done)' : 'ඊළඟ (Next)'),
        icon: Icon(_currentPage == pages.length - 1
            ? Icons.check
            : Icons.arrow_forward),
      ),
    );
  }
}
