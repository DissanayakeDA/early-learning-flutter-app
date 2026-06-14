import 'package:flutter/material.dart';
import '../../models/theme_module.dart';
import '../../models/theme_activity.dart';
import 'theme_story_screen.dart';
import 'theme_game_screen.dart';
import 'avurudu_node_painters.dart';
import 'games/avurudu_moon_game.dart';
import 'games/avurudu_dawn_game.dart';
import 'games/avurudu_temple_game.dart';
import 'games/avurudu_hearth_game.dart';
import 'games/avurudu_sweets_game.dart';
import 'games/avurudu_work_game.dart';
import 'games/avurudu_plant_game.dart';
import 'games/avurudu_work_bag_game.dart';
import 'games/avurudu_elders_game.dart';
import 'games/avurudu_koha_game.dart';
import 'games/avurudu_prep_game.dart';
import 'games/eid_welcome_game.dart';
import 'games/eid_moon_game.dart';
import 'games/eid_mosque_game.dart';
import 'games/eid_charity_game.dart';
import 'games/eid_deeds_game.dart';
import 'games/eid_iftar_game.dart';
import 'games/eid_clothes_game.dart';
import 'games/vesak_counting_game.dart';
import 'games/vesak_sorting_game.dart';
import 'games/vesak_listening_game.dart';
import 'games/vesak_finding_game.dart';
import 'games/vesak_drawing_game.dart';
import 'games/vesak_pattern_game.dart';
import 'games/vesak_shadow_game.dart';
import 'games/vesak_memory_game.dart';
import 'games/vesak_size_game.dart';
import 'games/vesak_sharing_game.dart';
import 'games/christmas_counting_game.dart';
import 'games/christmas_sorting_game.dart';
import 'games/christmas_listening_game.dart';
import 'games/christmas_finding_game.dart';
import 'games/christmas_drawing_game.dart';
import 'games/christmas_pattern_game.dart';
import 'games/christmas_shadow_game.dart';
import 'games/christmas_memory_game.dart';
import 'games/christmas_size_game.dart';
import 'games/christmas_sharing_game.dart';
import 'games/deepawali_counting_diya_game.dart';
import 'games/deepawali_counting_flower_game.dart';
import 'games/deepawali_sorting_diya_game.dart';
import 'games/deepawali_rangoli_color_game.dart';
import 'games/deepawali_sweet_tray_game.dart';
import 'games/deepawali_listening_game.dart';
import 'games/deepawali_finding_diya_game.dart';
import 'games/deepawali_finding_star_game.dart';
import 'games/deepawali_pattern_game.dart';
import 'games/deepawali_shadow_game.dart';
import 'games/deepawali_memory_game.dart';
import 'games/deepawali_size_game.dart';
import 'games/deepawali_drawing_rangoli_game.dart';
import 'games/deepawali_decorate_diya_game.dart';
import 'games/deepawali_greeting_card_game.dart';
import 'fairy_guide.dart';

class ThemeDetailScreen extends StatefulWidget {
  final ThemeModule module;

  const ThemeDetailScreen({super.key, required this.module});

  @override
  State<ThemeDetailScreen> createState() => _ThemeDetailScreenState();
}

class _ThemeDetailScreenState extends State<ThemeDetailScreen> {
  @override
  Widget build(BuildContext context) {
    int completedCount =
        widget.module.activities.where((a) => a.isCompleted).length;
    double progress = widget.module.activities.isEmpty
        ? 0
        : completedCount / widget.module.activities.length;

    return Scaffold(
      backgroundColor: Colors.green[50],
      appBar: AppBar(
        title: Text(widget.module.sinhalaTitle,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.green[400],
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Stack(
        children: [
          // Background image
          Positioned.fill(
            child: Image.asset(
              widget.module.background ?? 'assets/images/avurudu_map_bg.jpg',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(color: const Color(0xFFE8F5E9));
              },
            ),
          ),
          // Dark overlay for readability
          Positioned.fill(
            child: Container(color: Colors.black.withValues(alpha: 0.15)),
          ),

          // Activity nodes on the map
          ListView.builder(
            padding: const EdgeInsets.fromLTRB(16.0, 90.0, 16.0, 40.0),
            itemCount: widget.module.activities.length,
            itemBuilder: (context, index) {
              final activity = widget.module.activities[index];
              final isLeft = index % 2 == 0;

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Align(
                    alignment:
                        isLeft ? Alignment.centerLeft : Alignment.centerRight,
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: isLeft ? 16.0 : 0.0,
                        right: !isLeft ? 16.0 : 0.0,
                      ),
                      child: GestureDetector(
                        onTap: () => _navigateToGame(context, activity),
                        child: SizedBox(
                          width: 140,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 140,
                                height: 140,
                                decoration: BoxDecoration(
                                  color: Colors.transparent,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: const [
                                    BoxShadow(
                                        color: Colors.black26,
                                        blurRadius: 10,
                                        offset: Offset(0, 5))
                                  ],
                                ),
                                clipBehavior: Clip.hardEdge,
                                child: Stack(
                                  children: [
                                    Positioned.fill(
                                      child: activity.id.startsWith('avurudu_')
                                          ? AvuruduNodeIcon(
                                              activityId: activity.id)
                                          : Image.asset(
                                              _getImagePathForActivity(
                                                  activity.id),
                                              fit: BoxFit.cover,
                                              width: 140,
                                              height: 140,
                                              errorBuilder: (context, error,
                                                      stackTrace) =>
                                                  Center(
                                                child: Text(
                                                  _getEmojiForActivity(
                                                      activity.id),
                                                  style: const TextStyle(
                                                      fontSize: 60),
                                                ),
                                              ),
                                            ),
                                    ),
                                    // Number sequence badge
                                    Positioned(
                                      top: 8,
                                      left: 8,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 5),
                                        decoration: BoxDecoration(
                                          color: Colors.orange.shade700,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          boxShadow: const [
                                            BoxShadow(
                                              color: Colors.black26,
                                              blurRadius: 4,
                                              offset: Offset(0, 2),
                                            )
                                          ],
                                        ),
                                        child: Text(
                                          '${index + 1}',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w900,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                    ),
                                    if (activity.isCompleted)
                                      Positioned(
                                        top: 8,
                                        right: 8,
                                        child: Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: const BoxDecoration(
                                            color: Colors.green,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.check,
                                            color: Colors.white,
                                            size: 20,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  activity.title,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (index < widget.module.activities.length - 1)
                    MapPathConnector(fromLeftToRight: isLeft),
                ],
              );
            },
          ),

          // Fairy guide overlay
          const Positioned(
            bottom: 30,
            right: 20,
            child: FairyGuide(),
          ),

          // Top progress overlay
          Positioned(
            top: 10,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      offset: Offset(0, 4))
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'අවසන් කළ චාරිත්‍ර',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Colors.green[800],
                        ),
                      ),
                      Text(
                        '$completedCount / ${widget.module.activities.length}',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: Colors.green[950],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 10,
                      backgroundColor: Colors.grey[300],
                      valueColor:
                          AlwaysStoppedAnimation<Color>(Colors.green[600]!),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getEmojiForActivity(String id) {
    switch (id) {
      case 'avurudu_koha':
        return '🐦';
      case 'avurudu_prep':
        return '🧹';
      case 'avurudu_moon':
        return '🌙';
      case 'avurudu_dawn':
        return '🥛';
      case 'avurudu_temple':
        return '🌸';
      case 'avurudu_hearth':
        return '🔥';
      case 'avurudu_sweets':
        return '🥨';
      case 'avurudu_table':
        return '🍚';
      case 'avurudu_elders':
        return '🙏';
      case 'avurudu_work':
        return '💼';
      case 'avurudu_plant':
        return '🌱';

      // Eid Emojis
      case 'eid_welcome':
        return '🕌';
      case 'eid_moon':
        return '🌙';
      case 'eid_mosque':
        return '✨';
      case 'eid_charity':
        return '🪙';
      case 'eid_deeds':
        return '🤲';
      case 'eid_iftar':
        return '🍉';
      case 'eid_clothes':
        return '👕';

      // Vesak Emojis
      case 'vesak_counting':
        return '🔢';
      case 'vesak_sorting':
        return '🧺';
      case 'vesak_listening':
        return '🎧';
      case 'vesak_finding':
        return '🕵️';
      case 'vesak_drawing':
        return '🎨';
      case 'vesak_pattern':
        return '🧩';
      case 'vesak_shadow':
        return '🌓';
      case 'vesak_memory':
        return '🧠';
      case 'vesak_size':
        return '📏';
      case 'vesak_sharing':
        return '🍚';

      // Christmas Emojis
      case 'christmas_counting': return '🔢';
      case 'christmas_sorting': return '🎄';
      case 'christmas_listening': return '🎧';
      case 'christmas_finding': return '🕵️';
      case 'christmas_drawing': return '🎨';
      case 'christmas_pattern': return '🧩';
      case 'christmas_shadow': return '🌓';
      case 'christmas_memory': return '🧠';
      case 'christmas_size': return '📏';
      case 'christmas_sharing': return '💝';

      // Deepawali Emojis
      case 'deepawali_counting_diya': return '🪔';
      case 'deepawali_counting_flower': return '🌺';
      case 'deepawali_sorting_diya': return '📥';
      case 'deepawali_rangoli_color': return '🎨';
      case 'deepawali_sweet_tray': return '🥮';
      case 'deepawali_listening': return '🔔';
      case 'deepawali_finding_diya': return '🔎';
      case 'deepawali_finding_star': return '✨';
      case 'deepawali_pattern': return '💠';
      case 'deepawali_shadow': return '👤';
      case 'deepawali_memory': return '🧠';
      case 'deepawali_size': return '📏';
      case 'deepawali_drawing_rangoli': return '🖍️';
      case 'deepawali_decorate_diya': return '🎉';
      case 'deepawali_sharing': return '💖';

      default:
        return '⭐';
    }
  }

  String _getImagePathForActivity(String id) {
    if (id.startsWith('avurudu_') || id.startsWith('eid_') || id.startsWith('vesak_') || id.startsWith('christmas_') || id.startsWith('deepawali_')) {
      return '';
    }
    switch (id) {
      case 'avurudu_koha':
        return 'assets/images/avurudu_koha.png';
      case 'avurudu_prep':
        return 'assets/images/avurudu_prep.png';
      case 'avurudu_moon':
        return 'assets/images/avurudu_moon.jpg';
      case 'avurudu_dawn':
        return 'assets/images/avurudu_dawn.jpg';
      case 'avurudu_temple':
        return 'assets/images/avurudu_temple.png';
      case 'avurudu_hearth':
        return 'assets/images/avurudu_hearth.png';
      case 'avurudu_sweets':
        return 'assets/images/sweets.png';
      case 'avurudu_table':
        return 'assets/images/avurudu_table.jpg';
      case 'avurudu_elders':
        return 'assets/images/avurudu_elders.jpg';
      case 'avurudu_work':
        return 'assets/images/avurudu_work.png';
      case 'avurudu_plant':
        return 'assets/images/avurudu_plant.png';
      default:
        return 'assets/images/avurudu_moon.jpg';
    }
  }

  void _navigateToGame(BuildContext context, ThemeActivity activity) {
    if (activity.gameType == ThemeGameType.storybook) {
      Navigator.push(
              context,
              PageCurlRoute(
                  builder: (_) => ThemeStoryScreen(activity: activity)))
          .then((_) => setState(() {}));
    } else if (activity.gameType == ThemeGameType.custom) {
      Widget customGame;
      switch (activity.id) {
        case 'avurudu_koha':
          customGame =
              AvuruduKohaGame(activity: activity, module: widget.module);
          break;
        case 'avurudu_prep':
          customGame =
              AvuruduPrepGame(activity: activity, module: widget.module);
          break;
        case 'avurudu_moon':
          customGame =
              AvuruduMoonGame(activity: activity, module: widget.module);
          break;
        case 'avurudu_dawn':
          customGame =
              AvuruduDawnGame(activity: activity, module: widget.module);
          break;

        case 'avurudu_temple':
          customGame =
              AvuruduTempleGame(activity: activity, module: widget.module);
          break;
        case 'avurudu_hearth':
          customGame =
              AvuruduHearthGame(activity: activity, module: widget.module);
          break;
        case 'avurudu_sweets':
          customGame =
              AvuruduSweetsGame(activity: activity, module: widget.module);
          break;
        case 'avurudu_table':
          customGame =
              AvuruduWorkGame(activity: activity, module: widget.module);
          break;
        case 'avurudu_work':
          customGame =
              AvuruduWorkBagGame(activity: activity, module: widget.module);
          break;
        case 'avurudu_elders':
          customGame =
              AvuruduEldersGame(activity: activity, module: widget.module);
          break;
        case 'avurudu_plant':
          customGame =
              AvuruduPlantGame(activity: activity, module: widget.module);
          break;

        // Eid Activities
        case 'eid_welcome':
          customGame =
              EidWelcomeGame(activity: activity, module: widget.module);
          break;
        case 'eid_moon':
          customGame =
              EidMoonGame(activity: activity, module: widget.module);
          break;
        case 'eid_mosque':
          customGame =
              EidMosqueGame(activity: activity, module: widget.module);
          break;
        case 'eid_charity':
          customGame =
              EidCharityGame(activity: activity, module: widget.module);
          break;
        case 'eid_deeds':
          customGame =
              EidDeedsGame(activity: activity, module: widget.module);
          break;
        case 'eid_iftar':
          customGame =
              EidIftarGame(activity: activity, module: widget.module);
          break;
        case 'eid_clothes':
          customGame =
              EidClothesGame(activity: activity, module: widget.module);
          break;

        // Vesak Activities
        case 'vesak_counting':
          customGame = VesakCountingGame(activity: activity, module: widget.module);
          break;
        case 'vesak_sorting':
          customGame = VesakSortingGame(activity: activity, module: widget.module);
          break;
        case 'vesak_listening':
          customGame = VesakListeningGame(activity: activity, module: widget.module);
          break;
        case 'vesak_finding':
          customGame = VesakFindingGame(activity: activity, module: widget.module);
          break;
        case 'vesak_drawing':
          customGame = VesakDrawingGame(activity: activity, module: widget.module);
          break;
        case 'vesak_pattern':
          customGame = VesakPatternGame(activity: activity, module: widget.module);
          break;
        case 'vesak_shadow':
          customGame = VesakShadowGame(activity: activity, module: widget.module);
          break;
        case 'vesak_memory':
          customGame = VesakMemoryGame(activity: activity, module: widget.module);
          break;
        case 'vesak_size':
          customGame = VesakSizeGame(activity: activity, module: widget.module);
          break;
        case 'vesak_sharing':
          customGame = VesakSharingGame(activity: activity, module: widget.module);
          break;

        // Christmas Activities
        case 'christmas_counting':
          customGame = ChristmasCountingGame(activity: activity, module: widget.module);
          break;
        case 'christmas_sorting':
          customGame = ChristmasSortingGame(activity: activity, module: widget.module);
          break;
        case 'christmas_listening':
          customGame = ChristmasListeningGame(activity: activity, module: widget.module);
          break;
        case 'christmas_finding':
          customGame = ChristmasFindingGame(activity: activity, module: widget.module);
          break;
        case 'christmas_drawing':
          customGame = ChristmasDrawingGame(activity: activity, module: widget.module);
          break;
        case 'christmas_pattern':
          customGame = ChristmasPatternGame(activity: activity, module: widget.module);
          break;
        case 'christmas_shadow':
          customGame = ChristmasShadowGame(activity: activity, module: widget.module);
          break;
        case 'christmas_memory':
          customGame = ChristmasMemoryGame(activity: activity, module: widget.module);
          break;
        case 'christmas_size':
          customGame = ChristmasSizeGame(activity: activity, module: widget.module);
          break;
        case 'christmas_sharing':
          customGame = ChristmasSharingGame(activity: activity, module: widget.module);
          break;

        // Deepawali Activities
        case 'deepawali_counting_diya':
          customGame = DeepawaliCountingDiyaGame(activity: activity, module: widget.module);
          break;
        case 'deepawali_counting_flower':
          customGame = DeepawaliCountingFlowerGame(activity: activity, module: widget.module);
          break;
        case 'deepawali_sorting_diya':
          customGame = DeepawaliSortingDiyaGame(activity: activity, module: widget.module);
          break;
        case 'deepawali_rangoli_color':
          customGame = DeepawaliRangoliColorGame(activity: activity, module: widget.module);
          break;
        case 'deepawali_sweet_tray':
          customGame = DeepawaliSweetTrayGame(activity: activity, module: widget.module);
          break;
        case 'deepawali_listening':
          customGame = DeepawaliListeningGame(activity: activity, module: widget.module);
          break;
        case 'deepawali_finding_diya':
          customGame = DeepawaliFindingDiyaGame(activity: activity, module: widget.module);
          break;
        case 'deepawali_finding_star':
          customGame = DeepawaliFindingStarGame(activity: activity, module: widget.module);
          break;
        case 'deepawali_pattern':
          customGame = DeepawaliPatternGame(activity: activity, module: widget.module);
          break;
        case 'deepawali_shadow':
          customGame = DeepawaliShadowGame(activity: activity, module: widget.module);
          break;
        case 'deepawali_memory':
          customGame = DeepawaliMemoryGame(activity: activity, module: widget.module);
          break;
        case 'deepawali_size':
          customGame = DeepawaliSizeGame(activity: activity, module: widget.module);
          break;
        case 'deepawali_drawing_rangoli':
          customGame = DeepawaliDrawingRangoliGame(activity: activity, module: widget.module);
          break;
        case 'deepawali_decorate_diya':
          customGame = DeepawaliDecorateDiyaGame(activity: activity, module: widget.module);
          break;
        case 'deepawali_greeting_card':
          customGame = DeepawaliGreetingCardGame(activity: activity, module: widget.module);
          break;

        default:
          customGame = ThemeGameScreen(activity: activity);
      }
      Navigator.push(context, PageCurlRoute(builder: (_) => customGame))
          .then((_) => setState(() {}));
    } else {
      Navigator.push(
              context,
              PageCurlRoute(
                  builder: (_) => ThemeGameScreen(activity: activity)))
          .then((_) => setState(() {}));
    }
  }
}

// ── Scale & Fade transition ──────────────────────────────────────────
/// A custom [PageRoute] that uses a smooth scale and fade transition
/// for navigating between screens.
class PageCurlRoute<T> extends PageRouteBuilder<T> {
  final WidgetBuilder builder;

  PageCurlRoute({required this.builder})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
          transitionDuration: const Duration(milliseconds: 350),
          reverseTransitionDuration: const Duration(milliseconds: 250),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            );
            return FadeTransition(
              opacity: curved,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.95, end: 1.0).animate(curved),
                child: child,
              ),
            );
          },
        );
}

class MapPathConnector extends StatelessWidget {
  final bool fromLeftToRight;

  const MapPathConnector({super.key, required this.fromLeftToRight});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 50),
      child: CustomPaint(
        painter: PathPainter(fromLeftToRight: fromLeftToRight),
      ),
    );
  }
}

class PathPainter extends CustomPainter {
  final bool fromLeftToRight;

  PathPainter({required this.fromLeftToRight});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    final path = Path();
    if (fromLeftToRight) {
      path.moveTo(size.width * 0.15, 0);
      path.cubicTo(
        size.width * 0.15,
        size.height * 0.5,
        size.width * 0.85,
        size.height * 0.5,
        size.width * 0.85,
        size.height,
      );
    } else {
      path.moveTo(size.width * 0.85, 0);
      path.cubicTo(
        size.width * 0.85,
        size.height * 0.5,
        size.width * 0.15,
        size.height * 0.5,
        size.width * 0.15,
        size.height,
      );
    }

    // Draw dashed path
    const dashWidth = 8.0;
    const dashSpace = 6.0;
    double distance = 0.0;
    final pathMetrics = path.computeMetrics();
    for (final pdf in pathMetrics) {
      while (distance < pdf.length) {
        canvas.drawPath(
          pdf.extractPath(distance, distance + dashWidth),
          paint,
        );
        distance += dashWidth + dashSpace;
      }
    }

    // Draw arrowhead at the end
    final arrowPaint = Paint()
      ..color = Colors.orange.shade600
      ..style = PaintingStyle.fill;

    if (fromLeftToRight) {
      final arrowPath = Path()
        ..moveTo(size.width * 0.85, size.height)
        ..lineTo(size.width * 0.80, size.height - 12)
        ..lineTo(size.width * 0.90, size.height - 12)
        ..close();
      canvas.drawPath(arrowPath, arrowPaint);
    } else {
      final arrowPath = Path()
        ..moveTo(size.width * 0.15, size.height)
        ..lineTo(size.width * 0.10, size.height - 12)
        ..lineTo(size.width * 0.20, size.height - 12)
        ..close();
      canvas.drawPath(arrowPath, arrowPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
