import 'package:flutter/material.dart';
import 'dart:ui';
import 'feedback_popup.dart';
import '../../../core/models/mission_model.dart';
import '../screens/mission_screen.dart';

class SortingMissionWidget extends StatefulWidget {
  final MissionModel mission;
  final Function(double) onProgress;

  const SortingMissionWidget({Key? key, required this.mission, required this.onProgress}) : super(key: key);

  @override
  State<SortingMissionWidget> createState() => _SortingMissionWidgetState();
}

class _SortingMissionWidgetState extends State<SortingMissionWidget> {
  late Map<String, String> _items;
  late Map<String, String> _itemEmojis;
  late Map<String, String> _itemImages;
  late Map<String, String> _targetLabels;
  late Map<String, String> _targetImages;
  late Map<String, IconData> _targetIcons;
  late List<String> _remainingItems;
  late String _instruction;
  
  int _correctPlacements = 0;

  @override
  void initState() {
    super.initState();
    final isSchool = widget.mission.themeId == 'THEME_SCHOOL';
    final isVillage = widget.mission.themeId == 'THEME_VILLAGE';
    final isMarket = widget.mission.themeId == 'THEME_MARKET';
    if (isSchool) {
      _items = {
        'pencil': 'pencilcase',
        'book': 'bag',
        'chalk': 'board',
        'student': 'desk',
      };
      _itemEmojis = {
        'pencil': '✏️',
        'book': '📚',
        'chalk': '🖌️',
        'student': '🧑‍🎓',
      };
      _itemImages = {
        'chalk': 'assets/images/chalk_large.png',
        'student': 'assets/images/boy_studying.png',
      };
      _targetLabels = {
        'pencilcase': 'පෙන්සල් පෙට්ටිය',
        'bag': 'පාසල් බෑගය',
        'board': 'කලු ලෑල්ල',
        'desk': 'මේසය',
      };
      _targetIcons = {};
      _instruction = "පාසල් බඩු හරි තෙනට දාමු.";
      _targetImages = {
        'pencilcase': 'assets/images/pencil_case_real.png',
        'bag': 'assets/images/school_bag_real.png',
        'board': 'assets/images/blackboard_real.png',
        'desk': 'assets/images/empty_desk_with_books.png',
      };
    } else if (isMarket) {
      _items = {
        'apple': 'fruit_basket',
        'banana': 'fruit_basket',
        'mango': 'fruit_basket',
        'carrot': 'veg_basket',
        'pumpkin': 'veg_basket',
        'cabbage': 'veg_basket',
      };
      _itemEmojis = {
        'apple': '🍎',
        'banana': '🍌',
        'mango': '🥭',
        'carrot': '🥕',
        'pumpkin': '🎃',
        'cabbage': '🥬',
      };
      _itemImages = {
        'apple': 'assets/images/fruit_apple.png',
        'banana': 'assets/images/fruit_banana.png',
        'mango': 'assets/images/fruit_mango.png',
        'carrot': 'assets/images/veg_carrot.png',
        'pumpkin': 'assets/images/veg_pumpkin.png',
        'cabbage': 'assets/images/veg_cabbage.png',
      };
      _targetLabels = {
        'fruit_basket': 'පළතුරු කූඩය',
        'veg_basket': 'එළවළු කූඩය',
      };
      _targetImages = {
        'fruit_basket': 'assets/images/target_fruit_basket.png',
        'veg_basket': 'assets/images/target_veg_basket.png',
      };
      _targetIcons = {};
      _instruction = "පළතුරු සහ එළවළු වෙන් කරමු.";
    } else if (isVillage) {
      _items = {
        'cow': 'animals',
        'tree': 'nature',
        'house': 'home',
        'flower': 'nature',
        'chicken': 'animals',
        'well': 'home',
      };
      _itemEmojis = {
        'cow': '🐄',
        'tree': '🌳',
        'house': '🏠',
        'flower': '🌸',
        'chicken': '🐔',
        'well': '🪣',
      };
      _itemImages = {};
      _targetLabels = {
        'animals': 'සත්තු',
        'nature': 'පරිසරය',
        'home': 'ගෙදර',
      };
      _targetImages = {};
      _targetIcons = {
        'animals': Icons.pets_rounded,
        'nature': Icons.park_rounded,
        'home': Icons.house_rounded,
      };
      _instruction = "ගමේ දේවල් හරි කූඩයට දාමු.";
    } else {
      _items = {
        'apple': 'fruitbowl',
        'plate': 'table',
        'book': 'bookshelf',
        'toy': 'toybox',
      };
      _itemEmojis = {
        'apple': '🍎',
        'plate': '🍽️',
        'book': '📚',
        'toy': '🚗',
      };
      _targetLabels = {
        'fruitbowl': 'පලතුරු බඳුන',
        'table': 'කෑම මේසය',
        'bookshelf': 'පොත් රාක්කය',
        'toybox': 'සෙල්ලම් බඩු පෙට්ටිය',
      };
      _targetImages = {
        'fruitbowl': 'assets/images/target_fruitbowl.png',
        'table': 'assets/images/target_table.png',
        'bookshelf': 'assets/images/target_bookshelf.png',
        'toybox': 'assets/images/target_toybox.png',
      };
      _itemImages = {};
      _targetIcons = {};
      _instruction = "බඩු හරි තැනට දාමු.";
    }
    
    _remainingItems = _items.keys.toList();
    _remainingItems.shuffle();
  }

  void _onItemDropped(String item, String targetId) {
    if (_items[item] == targetId) {
      // Correct!
      setState(() {
        _remainingItems.remove(item);
        _correctPlacements++;
        widget.onProgress(_correctPlacements / _items.length);
      });

      if (_correctPlacements == _items.length) {
        Future.delayed(const Duration(seconds: 1), () {
          if (!mounted) return;
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => FeedbackPopup(
              isSuccess: true,
              onAction: () {
                // Route to next game (Listening Mission, or skip to Finding for Market)
                final nextMission = MissionModel()
                  ..missionId = 'M_DEMO_003'
                  ..themeId = widget.mission.themeId
                  ..activityType = widget.mission.themeId == 'THEME_MARKET' ? 'finding_game' : 'listening_game';
                  
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => MissionScreen(mission: nextMission)),
                );
              },
            ),
          );
        });
      }
    } else {
      // Wrong placement
      showDialog(
        context: context,
        builder: (_) => FeedbackPopup(
          isSuccess: false,
          onAction: () {},
        ),
      );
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
          image: AssetImage(isVillage ? 'assets/images/village_finding_bg.png'
              : isSchool ? 'assets/images/adventure_map_bg.png'
              : isMarket ? 'assets/images/market_counting_bg.png'
              : 'assets/images/sorting_bg_purple.png'),
          fit: BoxFit.cover,
        ),
      ),
      child: Stack(
        children: [
          if (isSchool)
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.purple.shade900, Colors.pink.shade900, Colors.black],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
              ),
            )
          else if (isVillage)
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.green.shade900.withOpacity(0.6), Colors.teal.shade900.withOpacity(0.6), Colors.black.withOpacity(0.4)],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
              ),
            )
          else if (isMarket)
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.orange.withOpacity(0.25), Colors.amberAccent.withOpacity(0.15)],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
              ),
            )
          else
            Container(color: Colors.black.withOpacity(0.3)),
          
          Column(
            children: [
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color: isVillage ? Colors.green.shade900.withOpacity(0.85)
                      : isSchool ? Colors.purple.shade800.withOpacity(0.8)
                      : isMarket ? const Color(0xFFE0F2F1).withOpacity(0.95)
                      : Colors.white.withOpacity(0.85),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(color: isMarket ? Colors.tealAccent.withOpacity(0.8) : Colors.purpleAccent.withOpacity(0.8), blurRadius: 20, spreadRadius: 2),
                  ],
                  border: Border.all(color: isMarket ? Colors.tealAccent.shade400 : Colors.purpleAccent.shade100, width: 3),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: isMarket ? Colors.teal.shade100 : Colors.purple.shade100, shape: BoxShape.circle),
                      child: const DragAndDropIcon(),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        _instruction,
                        style: TextStyle(
                          fontSize: 22, 
                          fontWeight: FontWeight.w900, 
                          color: isVillage ? Colors.greenAccent : (isSchool ? Colors.white : (isMarket ? Colors.teal.shade900 : Colors.deepPurple)),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
              
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Align(
                    alignment: Alignment.center,
                    child: GridView.count(
                      shrinkWrap: true,
                      crossAxisCount: isVillage ? 3 : 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: isVillage ? 0.9 : 1.25,
                      physics: const NeverScrollableScrollPhysics(),
                      children: _targetLabels.keys.map((targetId) {
                        return DragTarget<String>(
                          onWillAccept: (data) => true,
                          onAccept: (data) => _onItemDropped(data, targetId),
                          builder: (context, candidateData, rejectedData) {
                            final isHovered = candidateData.isNotEmpty;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              decoration: BoxDecoration(
                                color: isSchool ? Colors.white.withOpacity(0.1) : null,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: isHovered ? Colors.amberAccent : Colors.purpleAccent.withOpacity(0.5), 
                                  width: isHovered ? 6 : 3,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: isHovered ? Colors.amberAccent.withOpacity(0.8) : Colors.black26,
                                    blurRadius: isHovered ? 20 : 10,
                                    spreadRadius: isHovered ? 5 : 0,
                                  )
                                ],
                                image: (_targetImages.containsKey(targetId)) ? DecorationImage(
                                  image: AssetImage(_targetImages[targetId]!),
                                  fit: BoxFit.cover,
                                  colorFilter: isHovered 
                                    ? null 
                                    : ColorFilter.mode(Colors.black.withOpacity(0.2), BlendMode.darken),
                                ) : null,
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  if (_targetIcons.containsKey(targetId))
                                    Icon(
                                      _targetIcons[targetId]!,
                                      size: 64,
                                      color: isVillage ? Colors.greenAccent.withOpacity(0.6) : Colors.purpleAccent.withOpacity(0.4),
                                    ),
                                  Positioned(
                                    bottom: 0, left: 0, right: 0,
                                    child: ClipRRect(
                                      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(21)),
                                      child: BackdropFilter(
                                        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(vertical: 8),
                                          color: isVillage ? Colors.green.shade900.withOpacity(0.8) : (isSchool ? Colors.purpleAccent.withOpacity(0.6) : Colors.white.withOpacity(0.7)),
                                          child: Text(
                                            _targetLabels[targetId]!,
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                              color: (isSchool || isVillage) ? Colors.white : Colors.deepPurple,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),
              
              // Draggable Items Area (Luminous Glass Tray)
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: SafeArea(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(20, 30, 20, 20), // Natural padding
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.85),
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
                        border: Border(top: BorderSide(color: Colors.purpleAccent.withOpacity(0.5), width: 3)),
                        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 20, offset: Offset(0, -5))],
                      ),
                      child: Center(
                        child: Wrap(
                          spacing: 20,
                          runSpacing: 20,
                          alignment: WrapAlignment.center,
                          children: _remainingItems.map((item) {
                            return Draggable<String>(
                              data: item,
                              feedback: Material(
                                color: Colors.transparent,
                                child: Transform.scale(
                                  scale: 1.2,
                                  child: _buildItemWidget(item, true),
                                ),
                              ),
                              childWhenDragging: Opacity(
                                opacity: 0.3,
                                child: _buildItemWidget(item, false),
                              ),
                              child: _buildItemWidget(item, false),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildItemWidget(String item, bool isDragging) {
    bool hasImage = _itemImages.containsKey(item) && _itemImages[item]!.isNotEmpty;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: EdgeInsets.all(hasImage ? 0 : 16),
      width: 80,
      height: 80,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: isDragging ? Colors.purpleAccent : Colors.deepPurple.shade100, width: 3),
        boxShadow: isDragging 
          ? [BoxShadow(color: Colors.purpleAccent.withOpacity(0.8), blurRadius: 15, spreadRadius: 4)]
          : const [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))],
      ),
      child: hasImage
          ? ClipOval(
              child: Image.asset(_itemImages[item]!, width: 80, height: 80, fit: BoxFit.cover),
            )
          : Text(
              _itemEmojis[item]!,
              style: const TextStyle(fontSize: 45),
            ),
    );
  }
}

// Drag and Drop Hand Icon Widget
class DragAndDropIcon extends StatefulWidget {
  const DragAndDropIcon({Key? key}) : super(key: key);

  @override
  State<DragAndDropIcon> createState() => _DragAndDropIconState();
}

class _DragAndDropIconState extends State<DragAndDropIcon> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))..repeat();
    _animation = Tween<Offset>(begin: const Offset(-0.4, 0.4), end: const Offset(0.4, -0.4)).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        // Fade out at the end of the drop to simulate resetting
        final opacity = 1.0 - (_controller.value > 0.8 ? (_controller.value - 0.8) * 5 : 0.0);
        return Opacity(
          opacity: opacity,
          child: FractionalTranslation(
            translation: _animation.value,
            child: const Icon(Icons.touch_app_rounded, color: Colors.purple, size: 32),
          ),
        );
      },
    );
  }
}
