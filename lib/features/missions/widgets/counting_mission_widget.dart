import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'feedback_popup.dart';
import 'dart:ui';
import '../../../core/models/mission_model.dart';
import '../screens/mission_screen.dart';

class CountingMissionWidget extends StatefulWidget {
  final MissionModel mission;
  final Function(double) onProgress;
  final VoidCallback? onError;

  const CountingMissionWidget({Key? key, required this.mission, required this.onProgress, this.onError}) : super(key: key);

  @override
  State<CountingMissionWidget> createState() => _CountingMissionWidgetState();
}

class _CountingMissionWidgetState extends State<CountingMissionWidget> {
  late int _actualCount;
  late int _totalOptions;
  late String _instruction;
  late IconData _itemIcon;
  late String _nextMissionType;
  
  late List<bool> _selectedItems;
  final FlutterTts _tts = FlutterTts();

  final Map<int, String> _sinhalaNumbers = {
    1: 'එකයි',
    2: 'දෙකයි',
    3: 'තුනයි',
    4: 'හතරයි',
    5: 'පහයි',
    6: 'හයයි',
  };

  @override
  void initState() {
    super.initState();
    if (widget.mission.themeId == 'THEME_SCHOOL') {
      _actualCount = 3;
      _totalOptions = 4;
      _instruction = "හරි අපි දැන් ගණන් කරමු... පන්ති කාමරයේ ළමයි කීයක් ඉන්නවද? පහළින් උත්තරය තෝරන්න.";
      _itemIcon = Icons.person_rounded;
      _nextMissionType = 'sorting_game';
    } else if (widget.mission.themeId == 'THEME_MARKET') {
      _actualCount = 4;
      _totalOptions = 5;
      _instruction = "පොළේ පළතුරු වර්ග ගණන් කරමු";
      _itemIcon = Icons.shopping_basket_rounded;
      _nextMissionType = 'sorting_game';
    } else if (widget.mission.themeId == 'THEME_VILLAGE') {
      _actualCount = 4;
      _totalOptions = 5;
      _instruction = "ගෙවල් ගණන් කරමු.";
      _itemIcon = Icons.house_rounded;
      _nextMissionType = 'sorting_game';
    } else {
      _actualCount = 3;
      _totalOptions = 4;
      _instruction = "බිත්තියේ පාට කරපු පින්තූර කීයක් තියෙනවාද කියලා ගණන් කරන්න. ඒක පහළින් තෝරන්න.";
      _itemIcon = Icons.image_rounded;
      _nextMissionType = 'sorting_game';
    }
    _selectedItems = List.generate(_totalOptions, (_) => false);
  }

  void _toggleItem(int index) {
    setState(() {
      _selectedItems[index] = !_selectedItems[index];
    });
    
    int selectedCount = _selectedItems.where((selected) => selected).length;
    
    if (_selectedItems[index] && selectedCount <= _actualCount) {
      // Speak the number in Sinhala
      _speakNumber(selectedCount);
    }
    
    double currentProgress = (selectedCount / _actualCount).clamp(0.0, 1.0);
    widget.onProgress(currentProgress);
  }

  Future<void> _speakNumber(int number) async {
    await _tts.setLanguage("si-LK");
    await _tts.setSpeechRate(0.4); // Slower for clarity
    await _tts.setPitch(1.2); // Slightly higher pitch
    String text = _sinhalaNumbers[number] ?? number.toString();
    await _tts.speak(text);
  }

  void _checkAnswer() {
    int selectedCount = _selectedItems.where((selected) => selected).length;
    
    if (selectedCount == _actualCount) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => FeedbackPopup(
          isSuccess: true,
          onAction: () {
            final nextMission = MissionModel()
              ..missionId = 'M_DEMO_002'
              ..themeId = widget.mission.themeId
              ..activityType = _nextMissionType;
              
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => MissionScreen(mission: nextMission)),
            );
          },
        ),
      );
    } else {
      setState(() {
        for (int i = 0; i < _totalOptions; i++) {
          _selectedItems[i] = false;
        }
        widget.onProgress(0.0);
      });
      widget.onError?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSchool = widget.mission.themeId == 'THEME_SCHOOL';
    final isVillage = widget.mission.themeId == 'THEME_VILLAGE';
    final isMarket = widget.mission.themeId == 'THEME_MARKET';
    final bgImage = isVillage ? 'assets/images/village_counting_bg.png'
        : isSchool ? 'assets/images/school_count_kids_4.png'
        : isMarket ? 'assets/images/market_count_fruits_4.png'
        : 'assets/images/playroom_4_paintings.png';
    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(bgImage),
          fit: BoxFit.cover,
          alignment: isMarket ? const Alignment(0, 0.4) : Alignment.center,
        ),
      ),
      child: Stack(
        children: [
          if (isSchool)
            // Luminous chalkboard green overlay for school readability
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF1B5E20).withOpacity(0.42),
                    const Color(0xFF003300).withOpacity(0.72),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            )
          else if (isVillage)
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.green.shade900.withOpacity(0.5),
                    Colors.teal.shade900.withOpacity(0.5),
                    Colors.black.withOpacity(0.65),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            )
          else
            // Cozy warm gradient overlay for My Home
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.amber.shade900.withOpacity(0.12),
                    Colors.deepOrange.shade800.withOpacity(0.20),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          
          Column(
            children: [
              const Spacer(),
              
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
                child: BackdropFilter(
                  filter: isVillage
                      ? ImageFilter.blur(sigmaX: 0, sigmaY: 0)
                      : ImageFilter.blur(sigmaX: 10, sigmaY: 10), // Blur for glassmorphism/slate
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                    decoration: BoxDecoration(
                      color: isSchool
                          ? const Color(0xFF263238).withOpacity(0.85) // Slate chalkboard color
                          : (isVillage
                              ? Colors.black.withOpacity(0.75)
                              : (isMarket
                                  ? const Color(0xFFFFF3E0).withOpacity(0.95)
                                  : Colors.white.withOpacity(0.82))), // Cozy frosted glass opacity
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
                      border: Border(
                        top: BorderSide(
                          color: isSchool
                              ? const Color(0xFF8D6E63) // Slate wooden frame border
                              : (isVillage
                                  ? Colors.greenAccent.withOpacity(0.5)
                                  : (isMarket
                                      ? Colors.orangeAccent.withOpacity(0.6)
                                      : const Color(0xFFFFB74D).withOpacity(0.65))), // Warm amber top border
                          width: 3,
                        ),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: (isSchool || isVillage)
                              ? Colors.black26
                              : const Color(0xFFFF8F00).withOpacity(0.12),
                          blurRadius: 20,
                          offset: const Offset(0, -5),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isVillage)
                          // Single row for village - 5 icons fit in one line
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(_totalOptions, (index) {
                              final isSelected = _selectedItems[index];
                              return GestureDetector(
                                onTap: () => _toggleItem(index),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeOutBack,
                                  margin: const EdgeInsets.symmetric(horizontal: 4.0),
                                  width: 56,
                                  height: 56,
                                  decoration: isSelected
                                    ? BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [Colors.greenAccent.shade400, Colors.teal.shade300],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        ),
                                        shape: BoxShape.circle,
                                        border: Border.all(color: Colors.white, width: 3),
                                        boxShadow: [
                                          BoxShadow(color: Colors.greenAccent.withOpacity(0.4), blurRadius: 15, spreadRadius: 4, offset: const Offset(0, 4)),
                                        ],
                                      )
                                    : BoxDecoration(
                                        color: Colors.teal.shade800,
                                        shape: BoxShape.circle,
                                        border: Border.all(color: Colors.greenAccent.shade700, width: 2),
                                      ),
                                  child: Icon(
                                    _itemIcon,
                                    color: isSelected ? Colors.white : Colors.orangeAccent.shade200,
                                    size: 28,
                                  ),
                                ),
                              );
                            }),
                          )
                        else
                          Wrap(
                            spacing: isMarket ? 10 : 16,
                            runSpacing: 16,
                            alignment: WrapAlignment.center,
                            children: List.generate(_totalOptions, (index) {
                              final isSelected = _selectedItems[index];
                              return GestureDetector(
                                onTap: () => _toggleItem(index),
                                child: AnimatedScale(
                                  scale: (!isMarket && isSelected) ? 1.15 : 1.0,
                                  duration: const Duration(milliseconds: 200),
                                  curve: Curves.easeOutBack,
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 300),
                                    curve: Curves.easeOutBack,
                                    padding: EdgeInsets.all(isMarket ? 10 : 12),
                                    decoration: isSelected 
                                      ? BoxDecoration(
                                          gradient: isMarket ? const LinearGradient(
                                            colors: [Colors.orangeAccent, Colors.deepOrangeAccent],
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          ) : (isSchool ? const LinearGradient(
                                            colors: [Colors.yellowAccent, Colors.amberAccent], // High-contrast school yellow sticker glow
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          ) : const LinearGradient(
                                            colors: [Color(0xFF8D6E63), Color(0xFF5D4037)], // Wooden frame colors
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          )),
                                          shape: (isSchool || isMarket) ? BoxShape.circle : BoxShape.rectangle,
                                          borderRadius: (isSchool || isMarket) ? null : BorderRadius.circular(16),
                                          border: Border.all(
                                            color: Colors.white, // Badge white border
                                            width: 3.5,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: isMarket 
                                                  ? Colors.orangeAccent.withOpacity(0.5) 
                                                  : (isSchool 
                                                      ? Colors.yellowAccent.withOpacity(0.8) // School yellow glow
                                                      : const Color(0xFFFFD54F).withOpacity(0.75)), // Gold glow for painting
                                              blurRadius: 15, 
                                              spreadRadius: 4, 
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        )
                                      : BoxDecoration(
                                          color: isSchool 
                                              ? const Color(0xFF0D47A1) // Deep educational blue for School unselected
                                              : (isMarket 
                                                  ? const Color(0xFFFFE0B2) 
                                                  : Colors.amber.shade50), // Cozy canvas backing
                                          shape: (isSchool || isMarket) ? BoxShape.circle : BoxShape.rectangle,
                                          borderRadius: (isSchool || isMarket) ? null : BorderRadius.circular(16),
                                          border: Border.all(
                                            color: isMarket 
                                                ? Colors.orange.shade400 
                                                : (isSchool 
                                                    ? Colors.cyanAccent.withOpacity(0.8) // Slate chalkboard cyan accent
                                                    : const Color(0xFF8D6E63)), // Light wood border
                                            width: 2.5,
                                          ),
                                          boxShadow: [
                                            if (!isSchool && !isMarket) 
                                              BoxShadow(
                                                color: Colors.brown.shade200.withOpacity(0.35), 
                                                blurRadius: 8, 
                                                spreadRadius: 1, 
                                                offset: const Offset(0, 3),
                                              ),
                                          ],
                                        ),
                                    child: Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        Icon(
                                          _itemIcon,
                                          color: isSelected 
                                              ? (isSchool ? const Color(0xFF0D47A1) : Colors.white) // Deep blue icon on yellow background for School
                                              : (isMarket 
                                                  ? Colors.deepOrange 
                                                  : (isSchool 
                                                      ? Colors.yellowAccent // Bright yellow icon on deep blue background for School
                                                      : const Color(0xFF6D4C41))), // Dark wood/brown icon color
                                          size: isMarket ? 32 : 36,
                                        ),
                                        if (isSelected && isSchool)
                                          Positioned(
                                            right: -10,
                                            top: -10,
                                            child: Container(
                                              padding: const EdgeInsets.all(4),
                                              decoration: const BoxDecoration(
                                                color: Colors.orangeAccent,
                                                shape: BoxShape.circle,
                                              ),
                                              child: Text(
                                                '${_selectedItems.sublist(0, index + 1).where((e) => e).length}',
                                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        
                        const SizedBox(height: 16),
                        
                        GestureDetector(
                          onTap: _checkAnswer,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 16),
                            decoration: BoxDecoration(
                              gradient: isMarket ? const LinearGradient(
                                colors: [Colors.orangeAccent, Colors.deepOrange],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ) : (isSchool ? const LinearGradient(
                                colors: [Colors.cyan, Colors.blueAccent], // Blue/cyan gradient for School
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ) : (!isSchool && !isVillage ? const LinearGradient(
                                colors: [Color(0xFFFFB74D), Color(0xFFE65100)], // Gold-orange for My Home
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ) : const LinearGradient(
                                colors: [Colors.orangeAccent, Colors.orange],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ))),
                              borderRadius: BorderRadius.circular(40),
                              boxShadow: [
                                BoxShadow(
                                  color: isMarket 
                                      ? Colors.deepOrange 
                                      : (isSchool 
                                          ? Colors.blue.withOpacity(0.8) // Blue/cyan shadow
                                          : (!isSchool && !isVillage ? const Color(0xFFE65100) : Colors.orangeAccent)),
                                  blurRadius: 20,
                                  spreadRadius: 2,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.check_circle_rounded, color: Colors.white, size: 30),
                                SizedBox(width: 12),
                                Text(
                                  "හරි",
                                  style: TextStyle(
                                    fontSize: 26, 
                                    fontWeight: FontWeight.w900, 
                                    color: Colors.white,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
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
}
