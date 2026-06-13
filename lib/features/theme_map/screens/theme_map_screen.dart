import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_drawing/path_drawing.dart';
import 'package:early_learning_flutter_app/l10n/app_localizations.dart';
import '../widgets/map_node_widget.dart';
import '../../../core/models/theme_model.dart';
import 'theme_intro_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';


final themeListProvider = Provider<List<ThemeModel>>((ref) {
  return [
    ThemeModel()..themeId = 'THEME_HOME'..titleKey = 'myHome'..iconPath = 'assets/icons/home.png',
    ThemeModel()..themeId = 'THEME_SCHOOL'..titleKey = 'mySchool'..iconPath = 'assets/icons/school.png',
    ThemeModel()..themeId = 'THEME_VILLAGE'..titleKey = 'myVillage'..iconPath = 'assets/icons/village.png',
    ThemeModel()..themeId = 'THEME_MARKET'..titleKey = 'theMarket'..iconPath = 'assets/icons/market.png',
  ];
});

class ThemeMapScreen extends ConsumerStatefulWidget {
  const ThemeMapScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ThemeMapScreen> createState() => _ThemeMapScreenState();
}

class _ThemeMapScreenState extends ConsumerState<ThemeMapScreen> {
  final ScrollController _scrollController = ScrollController();
  int _unlockedThemeCount = 1;

  @override
  void initState() {
    super.initState();
    _loadUnlockedCount();
  }

  Future<void> _loadUnlockedCount() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _unlockedThemeCount = prefs.getInt('unlockedThemeCount') ?? 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final themes = ref.watch(themeListProvider);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/adventure_map_bg.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: Stack(
          children: [
            SafeArea(
              child: Column(
                children: [
                // Top Header Bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))],
                            ),
                            margin: const EdgeInsets.only(right: 12),
                            child: IconButton(
                              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF2E7D32)),
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(30),
                              boxShadow: const [
                                BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4)),
                              ],
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.map, color: Color(0xFF4CAF50)),
                                const SizedBox(width: 8),
                                Text(
                                  l10n?.littleExplorerWorld ?? 'Little Explorer World',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF2E7D32),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))],
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.star_rounded, color: Colors.amber, size: 30),
                          onPressed: () {},
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Scrollable Map Layout
                Expanded(
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    physics: const BouncingScrollPhysics(),
                    child: SizedBox(
                      height: 1200, // Enough height for the adventure path
                      width: double.infinity,
                      child: CustomPaint(
                        painter: MapPathPainter(),
                        child: Stack(
                          children: _buildNodes(themes, context),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ), // Closes SafeArea
        ],
      ),
    ),
  );
}

  List<Widget> _buildNodes(List<ThemeModel> themes, BuildContext context) {
    // Relative coordinates for the path
    final List<Offset> positions = [
      const Offset(0.3, 0.1),
      const Offset(0.7, 0.3),
      const Offset(0.3, 0.5),
      const Offset(0.7, 0.7),
      const Offset(0.4, 0.9),
    ];

    List<Widget> nodes = [];
    for (int i = 0; i < themes.length; i++) {
      if (i < positions.length) {
        final pos = positions[i];
        final bool isLocked = i >= _unlockedThemeCount;
        nodes.add(
          Align(
            alignment: FractionalOffset(pos.dx, pos.dy),
            child: MapNodeWidget(
              theme: themes[i],
              isLocked: isLocked,
              index: i,
              onTap: () {
                Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => ThemeIntroScreen(theme: themes[i]),
                ));
              },
            ),
          ),
        );
      }
    }
    return nodes;
  }
}

class MapPathPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.9)
      ..strokeWidth = 16
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    path.moveTo(size.width * 0.3, size.height * 0.1 + 50); // Offset by node size roughly
    
    // Smooth S-curves down the map
    path.cubicTo(size.width * 0.3, size.height * 0.2, size.width * 0.7, size.height * 0.2, size.width * 0.7, size.height * 0.3 + 50);
    path.cubicTo(size.width * 0.7, size.height * 0.4, size.width * 0.3, size.height * 0.4, size.width * 0.3, size.height * 0.5 + 50);
    path.cubicTo(size.width * 0.3, size.height * 0.6, size.width * 0.7, size.height * 0.6, size.width * 0.7, size.height * 0.7 + 50);
    
    // Draw shadow for the dashed path
    final dashedPath = dashPath(
      path,
      dashArray: CircularIntervalList<double>([30, 20]),
    );

    // Glow Effect
    canvas.drawPath(
      dashedPath, 
      Paint()
        ..color = Colors.amberAccent.withOpacity(0.6)
        ..strokeWidth = 24
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10)
    );

    canvas.drawPath(
      dashedPath.shift(const Offset(0, 4)), 
      Paint()
        ..color = Colors.black26
        ..strokeWidth = 16
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
    );

    // Draw dashed path
    canvas.drawPath(dashedPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
