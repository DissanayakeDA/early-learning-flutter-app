import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:early_learning_flutter_app/l10n/app_localizations.dart';
import '../../../core/localization/language_controller.dart';
import '../../../core/models/theme_model.dart';
import '../../../core/models/mission_model.dart';
import '../../../core/services/audio_playback_service.dart';
import '../../missions/screens/mission_screen.dart';
import '../../themes/presentation/widgets/fairy_instruction.dart';
import 'dart:math' as math;

import '../../missions/widgets/theme_environment_wrapper.dart';
import '../../little_explorer/widgets/explorer_title_bar.dart';

class ThemeIntroScreen extends ConsumerStatefulWidget {
  final ThemeModel theme;

  const ThemeIntroScreen({Key? key, required this.theme}) : super(key: key);

  @override
  ConsumerState<ThemeIntroScreen> createState() => _ThemeIntroScreenState();
}

class _ThemeIntroScreenState extends ConsumerState<ThemeIntroScreen> with SingleTickerProviderStateMixin {
  late AnimationController _btnController;
  late Animation<double> _btnScale;

  @override
  void initState() {
    super.initState();
    _btnController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
    
    _btnScale = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _btnController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _btnController.dispose();
    super.dispose();
  }

  String _getLocalizedTitle(BuildContext context, String key) {
    final l10n = AppLocalizations.of(context);
    switch (key) {
      case 'myHome': return l10n?.myHome ?? 'My Home';
      case 'mySchool': return l10n?.mySchool ?? 'My School';
      case 'theMarket': return l10n?.theMarket ?? 'The Market';
      case 'myVillage': return l10n?.myVillage ?? 'My Village';
      default: return key;
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = _getLocalizedTitle(context, widget.theme.titleKey);
    final currentLanguage = ref.watch(languageControllerProvider);
    final isTamil = currentLanguage.languageCode == AppLanguage.tamil.code;
    final isEnglish = currentLanguage.languageCode == AppLanguage.english.code;

    final isVillage = widget.theme.themeId == 'THEME_VILLAGE';
    final isSchool = widget.theme.themeId == 'THEME_SCHOOL';
    final isMarket = widget.theme.themeId == 'THEME_MARKET';
    
    final primaryColor = isVillage 
        ? Colors.green.shade600 
        : (isSchool 
            ? Colors.blue.shade600 
            : (isMarket 
                ? Colors.orange.shade700 
                : Colors.amber.shade700));
    final titleColor = isVillage 
        ? Colors.green.shade900 
        : (isSchool 
            ? Colors.blue.shade900 
            : (isMarket 
                ? Colors.orange.shade900 
                : Colors.amber.shade900));

    final activities = _getActivitiesForTheme(widget.theme.themeId);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: ExplorerBackButton(color: primaryColor),
        title: ExplorerTitlePill(
          text: title,
          color: primaryColor,
          decoration: '✨',
        ),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/background/main_bg.jpg',
              fit: BoxFit.cover,
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                // Activities List (Cards)
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 100),
                    physics: const BouncingScrollPhysics(),
                    itemCount: activities.length,
                    separatorBuilder: (_, __) => const _PathDivider(),
                    itemBuilder: (context, index) {
                      final act = activities[index];
                      return _ActivityCard(
                        act: act,
                        index: index,
                        themeId: widget.theme.themeId,
                        primaryColor: primaryColor,
                        titleColor: titleColor,
                        isEnglish: isEnglish,
                        isTamil: isTamil,
                      );
                    },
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

class _ActivityCard extends ConsumerWidget {
  final _ThemeActivityData act;
  final int index;
  final String themeId;
  final Color primaryColor;
  final Color titleColor;
  final bool isEnglish;
  final bool isTamil;

  const _ActivityCard({
    required this.act,
    required this.index,
    required this.themeId,
    required this.primaryColor,
    required this.titleColor,
    required this.isEnglish,
    required this.isTamil,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actTitle = isEnglish ? act.titleEn : (isTamil ? act.titleTa : act.titleSi);
    final actSubtitle = isEnglish ? act.subtitleEn : (isTamil ? act.subtitleTa : act.subtitleSi);
    final alignLeft = index.isEven;
    final color = primaryColor;

    return Align(
      alignment: alignLeft ? Alignment.centerLeft : Alignment.centerRight,
      child: FractionallySizedBox(
        widthFactor: 0.87,
        child: GestureDetector(
          onTap: () {
            ref.read(audioPlaybackProvider).stop();
            final mockMission = MissionModel()
              ..missionId = 'M_DEMO_${index.toString().padLeft(3, '0')}'
              ..themeId = themeId
              ..activityType = act.type
              ..learningOutcomes = []
              ..evidenceTypes = [];

            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => MissionScreen(mission: mockMission),
              ),
            );
          },
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.2),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(26),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.8), width: 2),
                  ),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(26),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 66,
                          height: 66,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.8),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white,
                              width: 2.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: color.withValues(alpha: 0.15),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Text(
                            act.emoji,
                            style: const TextStyle(fontSize: 34),
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Text(
                            actTitle,
                            style: TextStyle(
                              color: _darken(color, 0.25),
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              height: 1.1,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PathDivider extends StatelessWidget {
  const _PathDivider();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 26,
      child: Center(
        child: CustomPaint(
          size: const Size(6, 26),
          painter: _DashedLinePainter(),
        ),
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF88C9A2)
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;
    const dashH = 6.0;
    const gap = 5.0;
    double y = 0;
    while (y < size.height) {
      canvas.drawLine(
        Offset(size.width / 2, y),
        Offset(size.width / 2, math.min(y + dashH, size.height)),
        paint,
      );
      y += dashH + gap;
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter _) => false;
}

Color _darken(Color color, [double amount = 0.2]) {
  final hsv = HSVColor.fromColor(color);
  return hsv.withValue((hsv.value - amount).clamp(0.0, 1.0)).toColor();
}

class _ThemeActivityData {
  final String type;
  final String emoji;
  final String titleSi;
  final String titleEn;
  final String titleTa;
  final String subtitleSi;
  final String subtitleEn;
  final String subtitleTa;

  const _ThemeActivityData({
    required this.type,
    required this.emoji,
    required this.titleSi,
    required this.titleEn,
    required this.titleTa,
    required this.subtitleSi,
    required this.subtitleEn,
    required this.subtitleTa,
  });
}

List<_ThemeActivityData> _getActivitiesForTheme(String themeId) {
  if (themeId == 'THEME_HOME') {
    return const [
      _ThemeActivityData(type: 'counting_game', emoji: '🔢', titleSi: 'ගණන් කරමු', titleEn: 'Counting Game', titleTa: 'எண்ணுவோம்', subtitleSi: 'ගෙදර පින්තූර ගණන් කරමු 🏠', subtitleEn: "Let's count the pictures at home!", subtitleTa: 'வீட்டில் உள்ள படங்களை எண்ணுவோம்! 🏠'),
      _ThemeActivityData(type: 'sorting_game', emoji: '🧺', titleSi: 'වෙන් කරමු', titleEn: 'Sorting Game', titleTa: 'பிரிப்போம்', subtitleSi: 'ගැලපෙන දේවල් ගැලපෙන තැනට දාමු', subtitleEn: "Let's put matching things in matching places", subtitleTa: 'பொருத்தமான பொருட்களை பொருத்தமான இடத்தில் வைப்போம்'),
      _ThemeActivityData(type: 'listening_game', emoji: '🎧', titleSi: 'අහලා තෝරමු', titleEn: 'Listening Game', titleTa: 'கேட்டு தேர்ந்தெடுப்போம்', subtitleSi: 'ශබ්දය ශ්‍රවණය කර හරි දේ තෝරන්න 👂', subtitleEn: 'Listen to the sound and choose the correct object 👂', subtitleTa: 'ஒலியைக் கேட்டு சரியான பொருளைத் தேர்ந்தெடுக்கவும் 👂'),
      _ThemeActivityData(type: 'finding_game', emoji: '🔎', titleSi: 'හොයමු', titleEn: 'Finding Game', titleTa: 'தேடுவோம்', subtitleSi: 'කාමරේ හැංගිලා ඇති දේ හොයමු 🏠', subtitleEn: "Let's find the hidden objects in the room 🏠", subtitleTa: 'அறையில் மறைந்துள்ள பொருட்களைக் கண்டுபிடிப்போம் 🏠'),
      _ThemeActivityData(type: 'drawing_game', emoji: '🎨', titleSi: 'පාට කරමු', titleEn: 'Drawing Game', titleTa: 'வண்ணம் தீட்டுவோம்', subtitleSi: 'ඔයාගේ ලස්සන ගෙදර පාට පාටින් අඳින්න 🏠', subtitleEn: 'Draw your beautiful house in colorful shades 🏠', subtitleTa: 'உங்கள் அழகான வீட்டை வண்ணமயமாக வரையுங்கள் 🏠'),
      _ThemeActivityData(type: 'memory_game', emoji: '🧠', titleSi: 'මතකය', titleEn: 'Memory Game', titleTa: 'நினைவாற்றல்', subtitleSi: 'සමාන රූප ගලපමු, කාඩ් ඔබලා තෝරන්න', subtitleEn: "Let's match identical pictures", subtitleTa: 'ஒரே மாதிரியான படங்களை பொருத்துவோம்'),
      _ThemeActivityData(type: 'pattern_game', emoji: '🧩', titleSi: 'රටා', titleEn: 'Pattern Game', titleTa: 'வடிவமைப்பு', subtitleSi: 'රටාව හොඳින් හඳුනාගෙන ඊළඟ රූපය තෝරන්න', subtitleEn: 'Study the pattern carefully and choose the next picture', subtitleTa: 'அமைப்பை நன்றாகப் புரிந்து கொண்டு அடுத்து வரும் படத்தைத் தேர்ந்தெடுக்கவும்'),
      _ThemeActivityData(type: 'shadow_game', emoji: '👤', titleSi: 'හෙවනැලි', titleEn: 'Shadow Game', titleTa: 'நிழல்', subtitleSi: 'හරිම සෙවනැල්ල හොයාගමු', subtitleEn: "Let's find the correct shadow", subtitleTa: 'சரியான நிழலைக் கண்டுபிடிப்போம்'),
      _ThemeActivityData(type: 'size_game', emoji: '📏', titleSi: 'ප්‍රමාණය', titleEn: 'Size Game', titleTa: 'அளவு', subtitleSi: 'හරියටම ප්‍රමාණය හඳුනාගෙන හරිම තැනට අදින්න', subtitleEn: 'Identify the size correctly and drag it to the right place', subtitleTa: 'அளவைச் சரியாகக் கண்டறிந்து சரியான இடத்திற்கு இழுத்துச் செல்லவும்'),
      _ThemeActivityData(type: 'sharing_game', emoji: '🤝', titleSi: 'බෙදාගමු', titleEn: 'Sharing Game', titleTa: 'பகிர்ந்து கொள்வோம்', subtitleSi: 'පවුලට කෑම බෙදාදෙමු 🏠', subtitleEn: "Let's share food with the family 🏠", subtitleTa: 'குடும்பத்தினருக்கு உணவைப் பகிர்வோம் 🏠'),
    ];
  } else if (themeId == 'THEME_SCHOOL') {
    return const [
      _ThemeActivityData(type: 'counting_game', emoji: '🔢', titleSi: 'ගණන් කරමු', titleEn: 'Counting Game', titleTa: 'எண்ணுவோம்', subtitleSi: 'පන්ති කාමරයේ ළමයි ගණන් කරමු 🏫', subtitleEn: "Let's count the kids in the classroom! 🏫", subtitleTa: 'பள்ளிக்கூடத்தில் குழந்தைகள் எண்ணுவோம் 🏫'),
      _ThemeActivityData(type: 'sorting_game', emoji: '🧺', titleSi: 'වෙන් කරමු', titleEn: 'Sorting Game', titleTa: 'பிரிப்போம்', subtitleSi: 'ගැලපෙන දේවල් ගැලපෙන තැනට දාමු', subtitleEn: "Let's put matching things in matching places", subtitleTa: 'பொருத்தமான பொருட்களை பொருத்தமான இடத்தில் வைப்போம்'),
      _ThemeActivityData(type: 'listening_game', emoji: '🎧', titleSi: 'අහලා තෝරමු', titleEn: 'Listening Game', titleTa: 'கேட்டு தேர்ந்தெடுப்போம்', subtitleSi: 'ශබ්දය ශ්‍රවණය කර හරි පින්තූරය තෝරන්න 👂', subtitleEn: 'Listen to the sound and choose the correct picture 👂', subtitleTa: 'ஒலியைக் கேட்டு சரியான படத்தைத் தேர்ந்தெடுக்கவும் 👂'),
      _ThemeActivityData(type: 'finding_game', emoji: '🔎', titleSi: 'හොයමු', titleEn: 'Finding Game', titleTa: 'தேடுவோம்', subtitleSi: 'පන්ති කාමරේ හැංගිලා ඇති දේ හොයමු 🏫', subtitleEn: "Let's find the hidden objects in the classroom 🏫", subtitleTa: 'வகுப்பறையில் மறைந்துள்ள பொருட்களைக் கண்டுபிடிப்போம் 🏫'),
      _ThemeActivityData(type: 'drawing_game', emoji: '🎨', titleSi: 'පාට කරමු', titleEn: 'Drawing Game', titleTa: 'வண்ணம் தீட்டுவோம்', subtitleSi: 'ඔයාගේ පාසලේ ලස්සන පන්ති කාමරය අඳින්න 🏫', subtitleEn: 'Draw your cute classroom 🏫', subtitleTa: 'ஓயா பள்ளி மீண்டும் வகுப்பு அறை செல்ல 🏫'),
      _ThemeActivityData(type: 'memory_game', emoji: '🧠', titleSi: 'මතකය', titleEn: 'Memory Game', titleTa: 'நினைவாற்றல்', subtitleSi: 'පාසලේදී උදව් වෙන දේවල් වල සමාන පින්තූර සොයමු', subtitleEn: "Let's find identical pictures of things that help at school", subtitleTa: 'பள்ளிக்கு உதவும் பொருட்களின் ஒரே மாதிரியான படங்களைத் தேடுவோம்'),
      _ThemeActivityData(type: 'pattern_game', emoji: '🧩', titleSi: 'රටා', titleEn: 'Pattern Game', titleTa: 'வடிவமைப்பு', subtitleSi: 'රටාව හොඳින් හඳුනාගෙන ඊළඟ රූපය තෝරන්න', subtitleEn: 'Study the pattern carefully and choose the next picture', subtitleTa: 'அமைப்பை நன்றாகப் புரிந்து கொண்டு அடுத்து வரும் படத்தைத் தேர்ந்தெடுக்கவும்'),
      _ThemeActivityData(type: 'shadow_game', emoji: '👤', titleSi: 'හෙවනැලි', titleEn: 'Shadow Game', titleTa: 'நிழல்', subtitleSi: 'හරිම සෙවනැල්ල හොයාගමු', subtitleEn: "Let's find the correct shadow", subtitleTa: 'சரியான நிழலைக் கண்டுபிடிப்போம்'),
      _ThemeActivityData(type: 'size_game', emoji: '📏', titleSi: 'ප්‍රමාණය', titleEn: 'Size Game', titleTa: 'அளவு', subtitleSi: 'හරියටම ප්‍රමාණය හඳුනාගෙන හරිම තැනට අදින්න', subtitleEn: 'Identify the size correctly and drag it to the right place', subtitleTa: 'அளவைச் சரியாகக் கண்டறிந்து சரியான இடத்திற்கு இழுத்துச் செல்லவும்'),
      _ThemeActivityData(type: 'sharing_game', emoji: '🤝', titleSi: 'බෙදාගමු', titleEn: 'Sharing Game', titleTa: 'பகிர்ந்து கொள்வோம்', subtitleSi: 'යාළුවාට ඉගෙනගන්න ඕනේ දේවල් තෑගි දෙමු', subtitleEn: "Let's gift our friend the things they need for learning", subtitleTa: 'நமது நண்பருக்குக் கற்றலுக்குத் தேவையான பொருட்களைப் பரிசளிப்போம்'),
    ];
  } else if (themeId == 'THEME_VILLAGE') {
    return const [
      _ThemeActivityData(type: 'counting_game', emoji: '🔢', titleSi: 'ගණන් කරමු', titleEn: 'Counting Game', titleTa: 'எண்ணுவோம்', subtitleSi: 'ගමේ ගෙවල් ගණන් කරමු 🌳', subtitleEn: "Let's count the houses in the village! 🌳", subtitleTa: 'கிராமத்தின் வீடுகளை எண்ணலாம் 🌳'),
      _ThemeActivityData(type: 'sorting_game', emoji: '🧺', titleSi: 'වෙන් කරමු', titleEn: 'Sorting Game', titleTa: 'பிரிப்போம்', subtitleSi: 'ගැලපෙන දේවල් ගැලපෙන තැනට දාමු', subtitleEn: "Let's put matching things in matching places", subtitleTa: 'பொருத்தமான பொருட்களை பொருத்தமான இடத்தில் வைப்போம்'),
      _ThemeActivityData(type: 'listening_game', emoji: '🎧', titleSi: 'අහලා තෝරමු', titleEn: 'Listening Game', titleTa: 'கேட்டு தேர்ந்தெடுப்போம்', subtitleSi: 'ශබ්දය ශ්‍රවණය කර හරි සතා තෝරන්න 👂', subtitleEn: 'Listen to the sound and choose the correct animal 👂', subtitleTa: 'ஒலியைக் கேட்டு சரியான விலங்கினைத் தேர்ந்தெடுக்கவும் 👂'),
      _ThemeActivityData(type: 'finding_game', emoji: '🔎', titleSi: 'හොයමු', titleEn: 'Finding Game', titleTa: 'தேடுவோம்', subtitleSi: 'ගමේ හැංගිලා ඇති දේ හොයමු 🌳', subtitleEn: "Let's find the hidden objects in the village 🌳", subtitleTa: 'கிராமத்தில் மறைந்துள்ள பொருட்களைக் கண்டுபிடிப்போம் 🌳'),
      _ThemeActivityData(type: 'drawing_game', emoji: '🎨', titleSi: 'පාට කරමු', titleEn: 'Drawing Game', titleTa: 'வண்ணம் தீட்டுவோம்', subtitleSi: 'ඔයාගේ ලස්සන ගම අඳින්න 🌳', subtitleEn: "Let's draw the natural beauty of the village 🌳", subtitleTa: 'உங்கள் அழகான கிராமத்திற்கு கீழே 🌳'),
      _ThemeActivityData(type: 'memory_game', emoji: '🧠', titleSi: 'මතකය', titleEn: 'Memory Game', titleTa: 'நினைவாற்றல்', subtitleSi: 'ගමේදී දකින දේවල් වල සමාන රූප දෙක එකවර තෝරන්න', subtitleEn: 'Choose two identical village objects at the same time', subtitleTa: 'கிராமத்தில் காணப்படும் பொருட்களில் ஒரே மாதிரியான இரண்டு படங்களை தேர்ந்தெடுக்கவும்'),
      _ThemeActivityData(type: 'pattern_game', emoji: '🧩', titleSi: 'රටා', titleEn: 'Pattern Game', titleTa: 'வடிவமைப்பு', subtitleSi: 'රටාව හොඳින් හඳුනාගෙන ඊළඟ රූපය තෝරන්න', subtitleEn: 'Study the pattern carefully and choose the next picture', subtitleTa: 'அமைப்பை நன்றாகப் புரிந்து கொண்டு அடுத்து வரும் படத்தைத் தேர்ந்தெடுக்கவும்'),
      _ThemeActivityData(type: 'shadow_game', emoji: '👤', titleSi: 'හෙවනැලි', titleEn: 'Shadow Game', titleTa: 'நிழல்', subtitleSi: 'හරිම සෙවනැල්ල හොයාගමු', subtitleEn: "Let's find the correct shadow", subtitleTa: 'சரியான நிழலைக் கண்டுபிடிப்போம்'),
      _ThemeActivityData(type: 'size_game', emoji: '📏', titleSi: 'ප්‍රමාණය', titleEn: 'Size Game', titleTa: 'அளவு', subtitleSi: 'හරියටම ප්‍රමාණය හඳුනාගෙන හරිම තැනට අදින්න', subtitleEn: 'Identify the size correctly and drag it to the right place', subtitleTa: 'அளவைச் சரியாகக் கண்டறிந்து சரியான இடத்திற்கு இழுத்துச் செல்லவும்'),
      _ThemeActivityData(type: 'sharing_game', emoji: '🤝', titleSi: 'බෙදාගමු', titleEn: 'Sharing Game', titleTa: 'பகிர்ந்து கொள்வோம்', subtitleSi: 'ආච්චි අම්මාට අස්වැන්න ගන්න උදව් කරමු', subtitleEn: "Let's give the harvest to grandmother", subtitleTa: 'பாட்டிக்கு அறுவடை எடுக்க உதவுவோம்'),
    ];
  } else if (themeId == 'THEME_MARKET') {
    return const [
      _ThemeActivityData(type: 'counting_game', emoji: '🔢', titleSi: 'ගණන් කරමු', titleEn: 'Counting Game', titleTa: 'எண்ணுவோம்', subtitleSi: 'පොළේ තියෙන ඇපල් ගෙඩි ගණන් කරමු 🏪', subtitleEn: "Let's count the apples in the market! 🏪", subtitleTa: 'சந்தையில் இருக்கும் ஆப்பிள் பழங்களை எண்ணலாம் 🏪'),
      _ThemeActivityData(type: 'sorting_game', emoji: '🧺', titleSi: 'වෙන් කරමු', titleEn: 'Sorting Game', titleTa: 'பிரிப்போம்', subtitleSi: 'ගැලපෙන දේවල් ගැලපෙන තැනට දාමු', subtitleEn: "Let's put matching things in matching places", subtitleTa: 'பொருத்தமான பொருட்களை பொருத்தமான இடத்தில் வைப்போம்'),
      _ThemeActivityData(type: 'listening_game', emoji: '🎧', titleSi: 'අහලා තෝරමු', titleEn: 'Listening Game', titleTa: 'கேட்டு தேர்ந்தெடுப்போம்', subtitleSi: 'ශබ්දය ශ්‍රවණය කර හරි දේ තෝරන්න 👂', subtitleEn: 'Listen to the sound and choose the correct object 👂', subtitleTa: 'ஒலியைக் கேட்டு சரியான பொருளைத் தேர்ந்தெடுக்கவும் 👂'),
      _ThemeActivityData(type: 'finding_game', emoji: '🔎', titleSi: 'හොයමු', titleEn: 'Finding Game', titleTa: 'தேடுவோம்', subtitleSi: 'ගොවිපොළේ හැංගිලා ඇති දේ හොයමු 🏪', subtitleEn: "Let's find the hidden objects in the market 🏪", subtitleTa: 'பண்ணையிலுள் மறைக்கப்பட்டவை தேடுவோம் 🏪'),
      _ThemeActivityData(type: 'drawing_game', emoji: '🎨', titleSi: 'පාට කරමු', titleEn: 'Drawing Game', titleTa: 'வண்ணம் தீட்டுவோம்', subtitleSi: 'ගොවිපොළේ ශාකාහාර ඇඳීමු 🏪', subtitleEn: "Let's draw vegetables and plants in the farm/market 🏪", subtitleTa: 'பண்ணை/சந்தையில் உள்ள காய்கறிகள் மற்றும் தாவரங்களை வரைவோம் 🏪'),
      _ThemeActivityData(type: 'memory_game', emoji: '🧠', titleSi: 'මතකය', titleEn: 'Memory Game', titleTa: 'நினைவாற்றல்', subtitleSi: 'සමාන රූප ගලපමු, කාඩ් ඔබලා තෝරන්න', subtitleEn: "Let's match identical pictures", subtitleTa: 'ஒரே மாதிரியான படங்களை பொருத்துவோம்'),
      _ThemeActivityData(type: 'pattern_game', emoji: '🧩', titleSi: 'රටා', titleEn: 'Pattern Game', titleTa: 'வடிவமைப்பு', subtitleSi: 'රටාව හොඳින් හඳුනාගෙන ඊළඟ රූපය තෝරන්න', subtitleEn: 'Study the pattern carefully and choose the next picture', subtitleTa: 'அமைப்பை நன்றாகப் புரிந்து கொண்டு அடுத்து வரும் படத்தைத் தேர்ந்தெடுக்கவும்'),
      _ThemeActivityData(type: 'shadow_game', emoji: '👤', titleSi: 'හෙවනැලි', titleEn: 'Shadow Game', titleTa: 'நிழல்', subtitleSi: 'හරිම සෙවනැල්ල හොයාගමු', subtitleEn: "Let's find the correct shadow", subtitleTa: 'சரியான நிழலைக் கண்டுபிடிப்போம்'),
      _ThemeActivityData(type: 'size_game', emoji: '📏', titleSi: 'ප්‍රමාණය', titleEn: 'Size Game', titleTa: 'அளவு', subtitleSi: 'හරියටම ප්‍රමාණය හඳුනාගෙන හරිම තැනට අදින්න', subtitleEn: 'Identify the size correctly and drag it to the right place', subtitleTa: 'அளவைச் சரியாகக் கண்டறிந்து சரியான இடத்திற்கு இழுத்துச் செல்லவும்'),
      _ThemeActivityData(type: 'sharing_game', emoji: '🤝', titleSi: 'බෙදාගමු', titleEn: 'Sharing Game', titleTa: 'பகிர்ந்து கொள்வோம்', subtitleSi: 'ගනුදෙනුකරුට භාණ්ඩ ගන්න උදව් දෙමු', subtitleEn: "Let's give goods to the customer", subtitleTa: 'வாங்குபவருக்கு பொருட்கள் வாங்க உதவ போகிறோம்'),
    ];
  }
  
  // Default fallback
  return const [
    _ThemeActivityData(type: 'counting_game', emoji: '🔢', titleSi: 'ගණන් කරමු', titleEn: 'Counting Game', titleTa: 'எண்ணுவோம்', subtitleSi: 'ගණන් කරමු', subtitleEn: "Let's count!", subtitleTa: 'எண்ணுவோம்'),
    _ThemeActivityData(type: 'sorting_game', emoji: '🧺', titleSi: 'වෙන් කරමු', titleEn: 'Sorting Game', titleTa: 'பிரிப்போம்', subtitleSi: 'ගැලපෙන දේවල් ගැලපෙන තැනට දාමු', subtitleEn: "Let's put matching things in matching places", subtitleTa: 'பொருத்தமான பொருட்களை பொருத்தமான இடத்தில் வைப்போம்'),
    _ThemeActivityData(type: 'listening_game', emoji: '🎧', titleSi: 'අහලා තෝරමු', titleEn: 'Listening Game', titleTa: 'கேட்டு தேர்ந்தெடுப்போம்', subtitleSi: 'ශබ්දය ශ්‍රවණය කර හරි දේ තෝරන්න 👂', subtitleEn: 'Listen to the sound and choose the correct object 👂', subtitleTa: 'ஒலியைக் கேட்டு சரியான பொருளைத் தேர்ந்தெடுக்கவும் 👂'),
    _ThemeActivityData(type: 'finding_game', emoji: '🔎', titleSi: 'හොයමු', titleEn: 'Finding Game', titleTa: 'தேடுவோம்', subtitleSi: 'හැංගිලා ඇති දේ හොයමු', subtitleEn: "Let's find the hidden objects", subtitleTa: 'மறைந்துள்ள பொருட்களைக் கண்டுபிடிப்போம்'),
    _ThemeActivityData(type: 'drawing_game', emoji: '🎨', titleSi: 'පාට කරමු', titleEn: 'Drawing Game', titleTa: 'வண்ணம் தீட்டுவோம்', subtitleSi: 'ලස්සනට පාට කරමු', subtitleEn: 'Draw beautifully', subtitleTa: 'அழகாக வரையுங்கள்'),
    _ThemeActivityData(type: 'memory_game', emoji: '🧠', titleSi: 'මතකය', titleEn: 'Memory Game', titleTa: 'நினைவாற்றல்', subtitleSi: 'සමාන රූප ගලපමු, කාඩ් ඔබලා තෝරන්න', subtitleEn: "Let's match identical pictures", subtitleTa: 'ஒரே மாதிரியான படங்களை பொருத்துவோம்'),
    _ThemeActivityData(type: 'pattern_game', emoji: '🧩', titleSi: 'රටා', titleEn: 'Pattern Game', titleTa: 'வடிவமைப்பு', subtitleSi: 'රටාව හොඳින් හඳුනාගෙන ඊළඟ රූපය තෝරන්න', subtitleEn: 'Study the pattern carefully and choose the next picture', subtitleTa: 'அமைப்பை நன்றாகப் புரிந்து கொண்டு அடுத்து வரும் படத்தைத் தேர்ந்தெடுக்கவும்'),
    _ThemeActivityData(type: 'shadow_game', emoji: '👤', titleSi: 'හෙවනැලි', titleEn: 'Shadow Game', titleTa: 'நிழல்', subtitleSi: 'හරිම සෙවනැල්ල හොයාගමු', subtitleEn: "Let's find the correct shadow", subtitleTa: 'சரியான நிழலைக் கண்டுபிடிப்போம்'),
    _ThemeActivityData(type: 'size_game', emoji: '📏', titleSi: 'ප්‍රමාණය', titleEn: 'Size Game', titleTa: 'அளவு', subtitleSi: 'හරියටම ප්‍රමාණය හඳුනාගෙන හරිම තැනට අදින්න', subtitleEn: 'Identify the size correctly and drag it to the right place', subtitleTa: 'அளவைச் சரியாகக் கண்டறிந்து சரியான இடத்திற்கு இழுத்துச் செல்லவும்'),
    _ThemeActivityData(type: 'sharing_game', emoji: '🤝', titleSi: 'බෙදාගමු', titleEn: 'Sharing Game', titleTa: 'பகிர்ந்து கொள்வோம்', subtitleSi: 'යාළුවාට තෑගි දෙමු', subtitleEn: "Let's give a gift to our friend", subtitleTa: 'நமது நண்பருக்குப் பரிசளிப்போம்'),
  ];
}
