import 'package:flutter/material.dart';
import 'feedback_popup.dart';
import 'dart:math';
import '../../../core/models/mission_model.dart';
import '../screens/mission_screen.dart';

class HiddenItem {
  final String id;
  final IconData icon;
  final String name;
  final Offset position;
  bool isFound;

  HiddenItem({
    required this.id,
    required this.icon,
    required this.name,
    required this.position,
    this.isFound = false,
  });
}

class FindingMissionWidget extends StatefulWidget {
  final MissionModel mission;
  final Function(double) onProgress;

  const FindingMissionWidget({Key? key, required this.mission, required this.onProgress}) : super(key: key);

  @override
  State<FindingMissionWidget> createState() => _FindingMissionWidgetState();
}

class _FindingMissionWidgetState extends State<FindingMissionWidget> {
  late List<HiddenItem> _items;
  late String _backgroundImage;
  late String _instruction;

  @override
  void initState() {
    super.initState();
    if (widget.mission.themeId == 'THEME_SCHOOL') {
      _instruction = "හැංගිලා තියෙන දේවල් හොයමු.";
      _backgroundImage = 'assets/images/finding_classroom.png';
      _items = [
        HiddenItem(id: 'pen', icon: Icons.edit_rounded, name: 'පෑන', position: const Offset(0.3, 0.5)),
        HiddenItem(id: 'bag', icon: Icons.backpack_rounded, name: 'බෑගය', position: const Offset(0.7, 0.8)),
        HiddenItem(id: 'bottle', icon: Icons.local_drink_rounded, name: 'බෝතලය', position: const Offset(0.5, 0.7)),
        HiddenItem(id: 'pencilcase', icon: Icons.cases_rounded, name: 'පෙට්ටිය', position: const Offset(0.2, 0.2)),
        HiddenItem(id: 'globe', icon: Icons.public_rounded, name: 'ගෝලය', position: const Offset(0.6, 0.4)),
        HiddenItem(id: 'lamp', icon: Icons.light_rounded, name: 'ලාම්පුව', position: const Offset(0.8, 0.6)),
        HiddenItem(id: 'flowerpot', icon: Icons.local_florist_rounded, name: 'මල් පෝච්චිය', position: const Offset(0.1, 0.8)),
      ];
    } else if (widget.mission.themeId == 'THEME_VILLAGE') {
      _instruction = "ගමේ හැංගිලා තියෙන දේවල් හොයාගන්න.";
      _backgroundImage = 'assets/images/village_finding_bg.png';
      _items = [
        HiddenItem(id: 'boat', icon: Icons.sailing_rounded, name: 'බෝට්ටුව', position: const Offset(0.30, 0.78)),
        HiddenItem(id: 'bridge', icon: Icons.horizontal_split_rounded, name: 'පාලම', position: const Offset(0.15, 0.72)),
        HiddenItem(id: 'jackfruit', icon: Icons.eco_rounded, name: 'කොස්', position: const Offset(0.28, 0.85)),
        HiddenItem(id: 'crane', icon: Icons.flutter_dash_rounded, name: 'කොකා', position: const Offset(0.72, 0.82)),
        HiddenItem(id: 'duck', icon: Icons.pool_rounded, name: 'තාරාවා', position: const Offset(0.80, 0.40)),
        HiddenItem(id: 'bucket', icon: Icons.delete_outline_rounded, name: 'බාල්දිය', position: const Offset(0.50, 0.70)),
      ];
    } else if (widget.mission.themeId == 'THEME_MARKET') {
      _instruction = "පොළේ හැංගිලා තියෙන දේවල් හොයාගන්න.";
      _backgroundImage = 'assets/images/market_finding_bg.png';
      _items = [
        HiddenItem(id: 'mango', icon: Icons.spa_rounded, name: 'අඹ', position: const Offset(0.20, 0.40)),
        HiddenItem(id: 'pumpkin', icon: Icons.circle_rounded, name: 'වට්ටක්කා', position: const Offset(0.75, 0.45)),
        HiddenItem(id: 'fish', icon: Icons.set_meal_rounded, name: 'මාළු', position: const Offset(0.15, 0.70)),
        HiddenItem(id: 'flower', icon: Icons.local_florist_rounded, name: 'මල', position: const Offset(0.82, 0.75)),
        HiddenItem(id: 'basket', icon: Icons.shopping_basket_rounded, name: 'කූඩය', position: const Offset(0.48, 0.65)),
        HiddenItem(id: 'money', icon: Icons.monetization_on_rounded, name: 'සල්ලි', position: const Offset(0.32, 0.82)),
      ];
    } else {
      _instruction = "හැංගිලා තියෙන දේවල් හොයමු.";
      _backgroundImage = 'assets/images/cluttered_room_pink.png';
      _items = [
        HiddenItem(id: 'teddy', icon: Icons.smart_toy_rounded, name: 'ටෙඩි', position: const Offset(0.2, 0.8)),
        HiddenItem(id: 'shoe', icon: Icons.snowshoeing_rounded, name: 'සපත්තුව', position: const Offset(0.7, 0.6)),
        HiddenItem(id: 'ball', icon: Icons.sports_baseball_rounded, name: 'බෝලය', position: const Offset(0.4, 0.3)),
        HiddenItem(id: 'shirt', icon: Icons.checkroom_rounded, name: 'කමිසය', position: const Offset(0.8, 0.2)),
        HiddenItem(id: 'sock', icon: Icons.accessibility_new_rounded, name: 'මේස් එක', position: const Offset(0.5, 0.9)),
      ];
    }
  }

  void _handleTap(int index) {
    if (!_items[index].isFound) {
      setState(() {
        _items[index].isFound = true;
      });
      
      int foundCount = _items.where((item) => item.isFound).length;
      widget.onProgress(foundCount / _items.length);

      if (foundCount >= _items.length) {
        Future.delayed(const Duration(milliseconds: 1000), () {
          if (!mounted) return;
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => FeedbackPopup(
              isSuccess: true,
              onAction: () {
                final nextMission = MissionModel()
                  ..missionId = 'M_DEMO_004'
                  ..themeId = widget.mission.themeId
                  ..activityType = 'drawing_game';
                  
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => MissionScreen(mission: nextMission)),
                );
              },
            ),
          );
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSchool = widget.mission.themeId == 'THEME_SCHOOL';
    final isVillage = widget.mission.themeId == 'THEME_VILLAGE';
    final isMarket = widget.mission.themeId == 'THEME_MARKET';
    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(_backgroundImage),
          fit: BoxFit.cover,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 20,
            left: 24,
            right: 24,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: BoxDecoration(
                color: isVillage ? Colors.green.shade900.withOpacity(0.85) : (isSchool ? Colors.indigo.shade900.withOpacity(0.85) : (isMarket ? Colors.orange.shade900.withOpacity(0.85) : Colors.white.withOpacity(0.95))),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(color: isVillage ? Colors.tealAccent.withOpacity(0.6) : (isSchool ? Colors.cyanAccent.withOpacity(0.6) : (isMarket ? Colors.orangeAccent.withOpacity(0.6) : Colors.pinkAccent.withOpacity(0.6))), blurRadius: 20, offset: const Offset(0, 8))
                ],
                border: Border.all(color: isVillage ? Colors.tealAccent : (isSchool ? Colors.cyanAccent : (isMarket ? Colors.orangeAccent : Colors.pinkAccent.shade100)), width: 4),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search_rounded, color: isVillage ? Colors.tealAccent : (isSchool ? Colors.cyanAccent : (isMarket ? Colors.orangeAccent : Colors.pinkAccent)), size: 32),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      _instruction,
                      style: TextStyle(
                        fontSize: 22, 
                        fontWeight: FontWeight.w900, 
                        color: (isSchool || isVillage || isMarket) ? Colors.white : Colors.pink,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                children: _items.asMap().entries.map((entry) {
                  int index = entry.key;
                  HiddenItem item = entry.value;
                  return Positioned(
                    left: item.position.dx * constraints.maxWidth - 25,
                    top: item.position.dy * constraints.maxHeight - 25,
                    child: GestureDetector(
                      onTap: () => _handleTap(index),
                      child: AnimatedOpacity(
                        opacity: item.isFound ? 0.0 : 1.0,
                        duration: const Duration(milliseconds: 500),
                        child: AnimatedScale(
                          scale: item.isFound ? 2.0 : 1.0,
                          duration: const Duration(milliseconds: 500),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: (isSchool || isMarket) ? Colors.black.withOpacity(0.6) : Colors.white.withOpacity(0.9),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: isSchool ? Colors.cyanAccent.withOpacity(0.8) : (isMarket ? Colors.orangeAccent.withOpacity(0.8) : Colors.pinkAccent.withOpacity(0.8)),
                                  blurRadius: 15,
                                  spreadRadius: 2,
                                )
                              ],
                              border: Border.all(color: isSchool ? Colors.cyanAccent : (isMarket ? Colors.orangeAccent : Colors.pinkAccent), width: 2),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  item.icon,
                                  color: isSchool ? Colors.cyanAccent : (isMarket ? Colors.orangeAccent : Colors.pink),
                                  size: 30,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item.name,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: (isSchool || isMarket) ? Colors.white : Colors.pinkAccent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            }
          ),
          
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A237E).withOpacity(0.85),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.cyanAccent.shade400, width: 2),
                  boxShadow: [BoxShadow(color: Colors.cyanAccent.withOpacity(0.5), blurRadius: 10, spreadRadius: 2)],
                ),
                child: Text(
                  '${_items.where((i) => i.isFound).length} / ${_items.length}',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.cyanAccent,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
