import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:early_learning_flutter_app/l10n/app_localizations.dart';
import '../../../core/models/theme_model.dart';
import '../../../core/models/mission_model.dart';
import '../../../core/services/audio_playback_service.dart';
import '../../missions/screens/mission_screen.dart';
import '../../themes/presentation/widgets/fairy_instruction.dart';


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

    final isVillage = widget.theme.themeId == 'THEME_VILLAGE';
    final isSchool = widget.theme.themeId == 'THEME_SCHOOL';
    final isMarket = widget.theme.themeId == 'THEME_MARKET';
    
    final bgColor = isVillage 
        ? const Color(0xFFE8F5E9) 
        : (isSchool 
            ? const Color(0xFFE1F5FE) 
            : (isMarket 
                ? const Color(0xFFFFF3E0) // Warm orange/apricot for market
                : const Color(0xFFFFF9C4)));
    final circle1Color = isVillage 
        ? Colors.teal.withOpacity(0.2) 
        : (isSchool 
            ? Colors.cyan.withOpacity(0.2) 
            : (isMarket 
                ? Colors.orange.withOpacity(0.2) 
                : Colors.orange.withOpacity(0.2)));
    final circle2Color = isVillage 
        ? Colors.lightGreen.withOpacity(0.2) 
        : (isSchool 
            ? Colors.blue.withOpacity(0.1) 
            : (isMarket 
                ? Colors.amber.withOpacity(0.1) 
                : Colors.green.withOpacity(0.1)));
    final primaryColor = isVillage 
        ? Colors.green 
        : (isSchool 
            ? Colors.blue 
            : (isMarket 
                ? Colors.deepOrange 
                : Colors.orange));
    final titleColor = isVillage 
        ? Colors.green.shade800 
        : (isSchool 
            ? Colors.blue.shade800 
            : (isMarket 
                ? Colors.deepOrange.shade900 
                : Colors.deepOrange));

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          // Decorative background
          Positioned(
            top: -50,
            right: -50,
            child: CircleAvatar(radius: 150, backgroundColor: circle1Color),
          ),
          Positioned(
            bottom: -80,
            left: -80,
            child: CircleAvatar(radius: 200, backgroundColor: circle2Color),
          ),
          
          SafeArea(
            child: Column(
              children: [
                // Back button & Header
                Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8)],
                      ),
                      child: IconButton(
                        icon: Icon(Icons.arrow_back_rounded, color: primaryColor, size: 30),
                        onPressed: () {
                          ref.read(audioPlaybackProvider).stop();
                          Navigator.of(context).pop();
                        },
                      ),
                    ),
                  ),
                ),
                
                const Spacer(flex: 1),
                
                // Theme Icon/Image
                Hero(
                  tag: 'theme_icon_${widget.theme.themeId}',
                  child: Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: primaryColor, width: 6),
                      boxShadow: const [
                        BoxShadow(color: Colors.black26, blurRadius: 15, offset: Offset(0, 8)),
                      ],
                    ),
                    child: ClipOval(
                      child: widget.theme.iconPath != null 
                          ? Image.asset(widget.theme.iconPath!, fit: BoxFit.cover)
                          : Center(
                              child: Icon(Icons.storefront_rounded, size: 60, color: primaryColor),
                            ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Theme Title
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
                  ),
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: titleColor,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                
                const SizedBox(height: 20),
                
                // Activities Grid
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.6),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
                      border: Border(
                        top: BorderSide(color: primaryColor.withValues(alpha: 0.3), width: 3),
                      ),
                    ),
                    child: GridView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 30, 20, 100),
                      physics: const BouncingScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.95,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      itemCount: _activities.length,
                      itemBuilder: (context, index) {
                        final act = _activities[index];
                        return GestureDetector(
                          onTap: () {
                            ref.read(audioPlaybackProvider).stop();
                            
                            final mockMission = MissionModel()
                              ..missionId = 'M_DEMO_${index.toString().padLeft(3, '0')}'
                              ..themeId = widget.theme.themeId
                              ..activityType = act.type
                              ..learningOutcomes = []
                              ..evidenceTypes = [];

                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => MissionScreen(mission: mockMission),
                              ),
                            );
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: primaryColor.withValues(alpha: 0.4), width: 3),
                              boxShadow: [
                                BoxShadow(
                                  color: primaryColor.withValues(alpha: 0.2),
                                  blurRadius: 10,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: bgColor,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    act.emoji,
                                    style: const TextStyle(fontSize: 42),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  act.title,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                    color: titleColor,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Fairy overlay
          Positioned(
            bottom: 20, 
            right: 20,
            child: const FairyInstruction(audioPath: 'audio/fairy_lets_play.mp3'),
          ),
        ],
      ),
    );
  }
}

class _ThemeActivityData {
  final String type;
  final String title;
  final String emoji;
  const _ThemeActivityData(this.type, this.title, this.emoji);
}

final List<_ThemeActivityData> _activities = const [
  _ThemeActivityData('counting_game', 'ගණන් කරමු', '🔢'),
  _ThemeActivityData('sorting_game', 'වෙන් කරමු', '🧺'),
  _ThemeActivityData('listening_game', 'අහලා තෝරමු', '🎧'),
  _ThemeActivityData('finding_game', 'හොයමු', '🔎'),
  _ThemeActivityData('drawing_game', 'පාට කරමු', '🎨'),
  _ThemeActivityData('memory_game', 'මතකය', '🧠'),
  _ThemeActivityData('pattern_game', 'රටා', '🧩'),
  _ThemeActivityData('shadow_game', 'හෙවණැලි', '👤'),
  _ThemeActivityData('size_game', 'ප්‍රමාණය', '📏'),
  _ThemeActivityData('sharing_game', 'බෙදාගමු', '🤝'),
];
