import 'package:flutter/material.dart';

import '../widgets/audio_button.dart';
import '../widgets/big_action_button.dart';
import '../widgets/kids_gradient_background.dart';
import '../widgets/kids_header.dart';
import '../widgets/mascot_bubble.dart';
import '../widgets/progress_badge.dart';
import '../widgets/rounded_learning_card.dart';
import '../../../core/assets/app_assets.dart';

/// A single new word the child is learning, with a picture and an
/// example sentence that shows how it is used.
class _VocabWord {
  const _VocabWord({
    required this.word,
    required this.example,
    required this.imagePath,
  });

  final String word;
  final String example;
  final String imagePath;
}

/// Shows new Sinhala words from a story — a big picture card, the word,
/// an audio button, an example sentence and previous/next navigation.
class VocabularyScreen extends StatefulWidget {
  const VocabularyScreen({super.key});

  @override
  State<VocabularyScreen> createState() => _VocabularyScreenState();
}

class _VocabularyScreenState extends State<VocabularyScreen> {
  static const _words = <_VocabWord>[
    _VocabWord(
      word: 'අත්',
      example: 'මගේ අත් දෙක පුංචියි.',
      imagePath: 'assets/images/animals_and_behaviors/bunny_washing_hands.png',
    ),
    _VocabWord(
      word: 'සබන්',
      example: 'අත් සෝදන්න සබන් භාවිතා කරමු.',
      imagePath: 'assets/images/items_and_objects/item_clean_nails.png',
    ),
    _VocabWord(
      word: 'ජලය',
      example: 'අත් සෝදන්න ජලය අවශ්‍යයි.',
      imagePath: 'assets/images/animals_and_behaviors/deer_drinking_water.png',
    ),
    _VocabWord(
      word: 'තුවාය',
      example: 'අත් සෝදාගත් පසු තුවායෙන් පිස දමන්න.',
      imagePath: 'assets/images/animals_and_behaviors/cat_drying_hands.png',
    ),
    _VocabWord(
      word: 'දත්',
      example: 'හැමදාම උදේ සවසේ දත් මදින්න.',
      imagePath: 'assets/images/animals_and_behaviors/bunny_smiling_teeth.png',
    ),
  ];

  int _index = 1;
  bool _isPlaying = false;

  void _toggleAudio() => setState(() => _isPlaying = !_isPlaying);

  void _goNext() {
    if (_index >= _words.length - 1) return;
    setState(() {
      _index++;
      _isPlaying = false;
    });
  }

  void _goPrevious() {
    if (_index <= 0) return;
    setState(() {
      _index--;
      _isPlaying = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final word = _words[_index];

    return Scaffold(
      body: KidsGradientBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const KidsHeader(
                  title: 'වචන සෙල්ලම',
                  trailing: ProgressBadge(
                    label: '12',
                    icon: Icons.star_rounded,
                    color: Color(0xFFFFB300),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isLandscape =
                          constraints.maxWidth > constraints.maxHeight;
                      return isLandscape
                          ? _buildLandscape(context, word)
                          : _buildPortrait(context, word);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPortrait(BuildContext context, _VocabWord word) {
    final isTablet = MediaQuery.sizeOf(context).shortestSide >= 600;

    return SingleChildScrollView(
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: ProgressBadge(
              label: 'වචන ${_index + 1}/${_words.length}',
              icon: Icons.menu_book_rounded,
              color: const Color(0xFF42A5F5),
            ),
          ),
          const SizedBox(height: 12),
          RoundedLearningCard(
            borderColor: const Color(0xFF66BB6A),
            child: Column(
              children: [
                AspectRatio(
                  aspectRatio: 1.4,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: _VocabImage(imagePath: word.imagePath),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  word.word,
                  style: TextStyle(
                    fontSize: isTablet ? 52 : 40,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF2E7D32),
                  ),
                ),
                const SizedBox(height: 14),
                AudioButton(
                  label: 'සවන් දෙමු',
                  isPlaying: _isPlaying,
                  onTap: _toggleAudio,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _ExampleSentenceCard(text: word.example),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: BigActionButton(
                  label: 'කලින් වචනය',
                  icon: Icons.chevron_left_rounded,
                  color: const Color(0xFF42A5F5),
                  outlined: true,
                  onTap: _index > 0 ? _goPrevious : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: BigActionButton(
                  label: 'ඊළඟ වචනය',
                  icon: Icons.chevron_right_rounded,
                  color: const Color(0xFF43A047),
                  onTap: _index < _words.length - 1 ? _goNext : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const MascotBubble(
            imagePath: 'assets/images/animals_and_behaviors/bunny_happy_face.png',
            message: 'හරිම ලස්සනයි! "සවන් දෙමු" බටන් එක ඔබලා\nවචනයේ හඬ අහන්න.',
          ),
          const SizedBox(height: 16),
          BigActionButton(
            label: 'නැවත කියමු',
            icon: Icons.replay_rounded,
            color: const Color(0xFFAB47BC),
            onTap: _toggleAudio,
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildLandscape(BuildContext context, _VocabWord word) {
    final isTablet = MediaQuery.sizeOf(context).shortestSide >= 600;

    return SingleChildScrollView(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: RoundedLearningCard(
              borderColor: const Color(0xFF66BB6A),
              child: AspectRatio(
                aspectRatio: 1,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: _VocabImage(imagePath: word.imagePath),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        word.word,
                        style: TextStyle(
                          fontSize: isTablet ? 54 : 38,
                          fontWeight: FontWeight.w900,
                          color: const Color(0xFF2E7D32),
                        ),
                      ),
                    ),
                    ProgressBadge(
                      label: 'වචන ${_index + 1}/${_words.length}',
                      icon: Icons.menu_book_rounded,
                      color: const Color(0xFF42A5F5),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                AudioButton(
                  label: 'සවන් දෙමු',
                  isPlaying: _isPlaying,
                  onTap: _toggleAudio,
                ),
                const SizedBox(height: 14),
                _ExampleSentenceCard(text: word.example),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: BigActionButton(
                        label: 'කලින් වචනය',
                        icon: Icons.chevron_left_rounded,
                        color: const Color(0xFF42A5F5),
                        outlined: true,
                        onTap: _index > 0 ? _goPrevious : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: BigActionButton(
                        label: 'ඊළඟ වචනය',
                        icon: Icons.chevron_right_rounded,
                        color: const Color(0xFF43A047),
                        onTap: _index < _words.length - 1 ? _goNext : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const MascotBubble(
                  imagePath: 'assets/images/animals_and_behaviors/bunny_happy_face.png',
                  message: 'හඬ අහලා  \nනැවත කියමු!',
                  size: 44,
                ),
                const SizedBox(height: 12),
                BigActionButton(
                  label: 'නැවත කියමු',
                  icon: Icons.replay_rounded,
                  color: const Color(0xFFAB47BC),
                  onTap: _toggleAudio,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VocabImage extends StatelessWidget {
  const _VocabImage({required this.imagePath});

  final String imagePath;

  @override
  Widget build(BuildContext context) {
    return Image(image: AppAssets.image(
      imagePath),
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        color: const Color(0xFFE8F5E9),
        child: const Center(
          child: Icon(Icons.image_rounded, size: 64, color: Color(0xFF81C784)),
        ),
      ),
    );
  }
}

class _ExampleSentenceCard extends StatelessWidget {
  const _ExampleSentenceCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return RoundedLearningCard(
      borderColor: const Color(0xFFFFB74D),
      color: const Color(0xFFFFF8E1),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.format_quote_rounded,
              color: Color(0xFFFF8F00), size: 28),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Color(0xFF5D4037),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
