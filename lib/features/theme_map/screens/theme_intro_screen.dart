import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:early_learning_flutter_app/l10n/app_localizations.dart';
import '../../../core/models/theme_model.dart';
import '../../../core/models/mission_model.dart';
import '../../../core/services/audio_playback_service.dart';
import '../../missions/screens/mission_screen.dart';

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

    // Play voice prompt on load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _playThemeIntroAudio();
    });
  }

  Future<void> _playThemeIntroAudio() async {
    try {
      final audioService = ref.read(audioPlaybackProvider);
      await audioService.playAssetAudio('audio/story_01/prompt.mp3');
    } catch (e) {
      // Ignored for demo since we don't have actual mp3 files yet
    }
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
                    width: 220,
                    height: 220,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: primaryColor, width: 8),
                      boxShadow: const [
                        BoxShadow(color: Colors.black26, blurRadius: 20, offset: Offset(0, 10)),
                      ],
                    ),
                    child: ClipOval(
                      child: widget.theme.iconPath != null 
                          ? Image.asset(widget.theme.iconPath!, fit: BoxFit.cover)
                          : Center(
                              child: Icon(Icons.storefront_rounded, size: 100, color: primaryColor),
                            ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 40),
                
                // Theme Title
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)],
                  ),
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: titleColor,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                
                const Spacer(flex: 2),
                
                // Play Button
                AnimatedBuilder(
                  animation: _btnScale,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _btnScale.value,
                      child: child,
                    );
                  },
                  child: GestureDetector(
                    onTap: () {
                      ref.read(audioPlaybackProvider).stop();
                      
                      // Create a mock mission for demonstration based on the theme
                      final mockMission = MissionModel()
                        ..missionId = 'M_DEMO_001'
                        ..themeId = widget.theme.themeId
                        ..activityType = 'counting_game'
                        ..learningOutcomes = ['Cognitive', 'Motor Skills']
                        ..evidenceTypes = ['score'];

                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => MissionScreen(mission: mockMission),
                        ),
                      );
                    },
                    child: Container(
                      width: 250,
                      height: 80,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isVillage 
                            ? [Colors.green.shade500, Colors.teal.shade700]
                            : isSchool ? [Colors.blue.shade400, Colors.blue.shade700]
                            : isMarket ? [Colors.deepOrange.shade400, Colors.deepOrange.shade700]
                            : const [Color(0xFFFF9800), Color(0xFFFF5722)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        borderRadius: BorderRadius.circular(40),
                        boxShadow: [
                          BoxShadow(
                            color: isVillage ? Colors.green.shade700 : (isSchool ? Colors.blue.shade700 : (isMarket ? Colors.deepOrange.shade700 : Colors.deepOrangeAccent)),
                            blurRadius: 15,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.play_arrow_rounded, color: Colors.white, size: 40),
                          SizedBox(width: 8),
                          Text(
                            "Let's Play!",
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 60),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
