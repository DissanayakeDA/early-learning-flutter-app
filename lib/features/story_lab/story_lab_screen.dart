import 'package:flutter/material.dart';

import 'story_lab_story.dart';

class StoryLabScreen extends StatefulWidget {
  const StoryLabScreen({super.key});

  @override
  State<StoryLabScreen> createState() => _StoryLabScreenState();
}

class _StoryLabScreenState extends State<StoryLabScreen> {
  int _sceneIndex = 0;
  int _questionIndex = 0;
  int _promptIndex = 0;
  bool _isListening = false;
  bool _isRecording = false;
  String? _selectedAnswer;
  final List<String> _retellOrder = [];

  StoryLabStory get story => sampleStoryLabStory;
  StoryScene get scene => story.scenes[_sceneIndex];
  StoryQuestion get question => story.questions[_questionIndex];
  SpeakingPrompt get prompt => story.speakingPrompts[_promptIndex];

  void _toggleListen() {
    setState(() {
      _isListening = !_isListening;
    });
  }

  void _nextScene() {
    setState(() {
      _isListening = false;
      _sceneIndex = (_sceneIndex + 1).clamp(0, story.scenes.length - 1);
    });
  }

  void _previousScene() {
    setState(() {
      _isListening = false;
      _sceneIndex = (_sceneIndex - 1).clamp(0, story.scenes.length - 1);
    });
  }

  void _selectAnswer(String answer) {
    setState(() {
      _selectedAnswer = answer;
    });
  }

  void _nextQuestion() {
    setState(() {
      _selectedAnswer = null;
      _questionIndex =
          (_questionIndex + 1).clamp(0, story.questions.length - 1);
    });
  }

  void _nextPrompt() {
    setState(() {
      _isRecording = false;
      _promptIndex =
          (_promptIndex + 1).clamp(0, story.speakingPrompts.length - 1);
    });
  }

  void _toggleRecording() {
    setState(() {
      _isRecording = !_isRecording;
    });
  }

  void _addRetellCard(String card) {
    setState(() {
      if (_retellOrder.contains(card)) {
        _retellOrder.remove(card);
      } else {
        _retellOrder.add(card);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: 176,
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsetsDirectional.only(
                  start: 20,
                  bottom: 16,
                  end: 20,
                ),
                title: Text(
                  'කතා මිතුරා',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                ),
                background: DecoratedBox(
                  decoration: const BoxDecoration(
                    color: Color(0xFF0D8B6F),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 64),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        story.title,
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList.list(
                children: [
                  _StoryPlayerCard(
                    scene: scene,
                    sceneNumber: _sceneIndex + 1,
                    sceneCount: story.scenes.length,
                    isListening: _isListening,
                    canGoBack: _sceneIndex > 0,
                    canGoNext: _sceneIndex < story.scenes.length - 1,
                    onListen: _toggleListen,
                    onPrevious: _previousScene,
                    onNext: _nextScene,
                  ),
                  const SizedBox(height: 16),
                  _QuestionCard(
                    question: question,
                    questionNumber: _questionIndex + 1,
                    questionCount: story.questions.length,
                    selectedAnswer: _selectedAnswer,
                    onSelectAnswer: _selectAnswer,
                    onNext: _questionIndex < story.questions.length - 1
                        ? _nextQuestion
                        : null,
                  ),
                  const SizedBox(height: 16),
                  _VocabularySection(items: story.vocabulary),
                  const SizedBox(height: 16),
                  _SpeakingCard(
                    prompt: prompt,
                    promptNumber: _promptIndex + 1,
                    promptCount: story.speakingPrompts.length,
                    isRecording: _isRecording,
                    onRecord: _toggleRecording,
                    onNext: _promptIndex < story.speakingPrompts.length - 1
                        ? _nextPrompt
                        : null,
                  ),
                  const SizedBox(height: 16),
                  _RetellSection(
                    cards: story.retellCards,
                    selectedCards: _retellOrder,
                    onCardTap: _addRetellCard,
                  ),
                  const SizedBox(height: 16),
                  _PortfolioSection(
                    parentActivity: story.parentActivity,
                    teacherRubric: story.teacherRubric,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StoryPlayerCard extends StatelessWidget {
  const _StoryPlayerCard({
    required this.scene,
    required this.sceneNumber,
    required this.sceneCount,
    required this.isListening,
    required this.canGoBack,
    required this.canGoNext,
    required this.onListen,
    required this.onPrevious,
    required this.onNext,
  });

  final StoryScene scene;
  final int sceneNumber;
  final int sceneCount;
  final bool isListening;
  final bool canGoBack;
  final bool canGoNext;
  final VoidCallback onListen;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _SceneBadge(visual: scene.visual),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        scene.title,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      Text('$sceneNumber / $sceneCount'),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              scene.text,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(height: 1.45),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                FilledButton.icon(
                  onPressed: onListen,
                  icon: Icon(isListening
                      ? Icons.pause_rounded
                      : Icons.volume_up_rounded),
                  label: Text(isListening ? 'නවත්වන්න' : 'සවන් දෙමු'),
                ),
                const Spacer(),
                IconButton.filledTonal(
                  onPressed: canGoBack ? onPrevious : null,
                  icon: const Icon(Icons.arrow_back_rounded),
                  tooltip: 'පෙර කොටස',
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  onPressed: canGoNext ? onNext : null,
                  icon: const Icon(Icons.arrow_forward_rounded),
                  tooltip: 'ඊළඟ කොටස',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    required this.question,
    required this.questionNumber,
    required this.questionCount,
    required this.selectedAnswer,
    required this.onSelectAnswer,
    required this.onNext,
  });

  final StoryQuestion question;
  final int questionNumber;
  final int questionCount;
  final String? selectedAnswer;
  final ValueChanged<String> onSelectAnswer;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final selected = selectedAnswer;
    final isCorrect = selected == question.correctOption;

    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'තේරුම් ගනිමු $questionNumber / $questionCount',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 8),
            Text(question.prompt,
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final option in question.options)
                  ChoiceChip(
                    label: Text(option),
                    selected: option == selected,
                    onSelected: (_) => onSelectAnswer(option),
                  ),
              ],
            ),
            if (selected != null) ...[
              const SizedBox(height: 12),
              Text(
                isCorrect ? 'හොඳයි. නිවැරදි පිළිතුරක්.' : 'තව වරක් හිතලා බලමු.',
                style: TextStyle(
                  color: isCorrect
                      ? const Color(0xFF0D8B6F)
                      : const Color(0xFFB45309),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            if (onNext != null) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.tonalIcon(
                  onPressed: onNext,
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: const Text('ඊළඟ ප්‍රශ්නය'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _VocabularySection extends StatelessWidget {
  const _VocabularySection({required this.items});

  final List<VocabularyItem> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'පද සෙල්ලම්',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 1.55,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemBuilder: (context, index) {
            final item = items[index];
            return Card(
              elevation: 0,
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () {},
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(_iconFor(item.visual),
                          color: const Color(0xFF0D8B6F)),
                      const SizedBox(height: 8),
                      Text(
                        item.word,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      Text(item.meaning),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _SpeakingCard extends StatelessWidget {
  const _SpeakingCard({
    required this.prompt,
    required this.promptNumber,
    required this.promptCount,
    required this.isRecording,
    required this.onRecord,
    required this.onNext,
  });

  final SpeakingPrompt prompt;
  final int promptNumber;
  final int promptCount;
  final bool isRecording;
  final VoidCallback onRecord;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'කතා කරමු $promptNumber / $promptCount',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 12),
            Text(prompt.label),
            const SizedBox(height: 6),
            Text(
              prompt.prompt,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                FilledButton.icon(
                  onPressed: onRecord,
                  icon: Icon(
                      isRecording ? Icons.stop_rounded : Icons.mic_rounded),
                  label: Text(isRecording ? 'සුරකින්න' : 'හඬ පටිගත කරන්න'),
                ),
                const Spacer(),
                IconButton.filledTonal(
                  onPressed: () {},
                  icon: const Icon(Icons.play_arrow_rounded),
                  tooltip: 'මගේ හඬ අහමු',
                ),
                if (onNext != null) ...[
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    onPressed: onNext,
                    icon: const Icon(Icons.arrow_forward_rounded),
                    tooltip: 'ඊළඟ කතා අභ්‍යාසය',
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RetellSection extends StatelessWidget {
  const _RetellSection({
    required this.cards,
    required this.selectedCards,
    required this.onCardTap,
  });

  final List<String> cards;
  final List<String> selectedCards;
  final ValueChanged<String> onCardTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'මගේ කතාව',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 8),
            const Text('කතාවේ සිදුවීම් අනුපිළිවෙලට තෝරන්න.'),
            const SizedBox(height: 12),
            for (final card in cards)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  tileColor: selectedCards.contains(card)
                      ? const Color(0xFFE0F2EE)
                      : Theme.of(context).colorScheme.surfaceContainerHighest,
                  leading: CircleAvatar(
                    child: Text(
                      selectedCards.contains(card)
                          ? '${selectedCards.indexOf(card) + 1}'
                          : '${cards.indexOf(card) + 1}',
                    ),
                  ),
                  title: Text(card),
                  onTap: () => onCardTap(card),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PortfolioSection extends StatelessWidget {
  const _PortfolioSection({
    required this.parentActivity,
    required this.teacherRubric,
  });

  final String parentActivity;
  final List<String> teacherRubric;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Card(
          elevation: 0,
          child: ListTile(
            leading: const Icon(Icons.home_rounded),
            title: const Text('දෙමාපිය කාර්යය'),
            subtitle: Text(parentActivity),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          elevation: 0,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'ගුරු නිරීක්ෂණය',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 8),
                for (final item in teacherRubric)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle_outline_rounded,
                            size: 20),
                        const SizedBox(width: 8),
                        Expanded(child: Text(item)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SceneBadge extends StatelessWidget {
  const _SceneBadge({required this.visual});

  final String visual;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: const Color(0xFFE0F2EE),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(_iconFor(visual), size: 36, color: const Color(0xFF0D8B6F)),
    );
  }
}

IconData _iconFor(String key) {
  return switch (key) {
    'play' => Icons.sports_kabaddi_rounded,
    'meal' => Icons.restaurant_rounded,
    'wash' => Icons.wash_rounded,
    'hands' => Icons.back_hand_rounded,
    'soap' => Icons.soap_rounded,
    'water' => Icons.water_drop_rounded,
    'clean' => Icons.auto_awesome_rounded,
    _ => Icons.image_rounded,
  };
}
