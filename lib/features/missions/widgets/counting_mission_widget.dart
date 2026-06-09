import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'feedback_popup.dart';
import 'dart:ui';
import '../../../core/models/mission_model.dart';
import '../screens/mission_screen.dart';

class CountingMissionWidget extends StatefulWidget {
  final MissionModel mission;
  final Function(double) onProgress;

  const CountingMissionWidget({Key? key, required this.mission, required this.onProgress}) : super(key: key);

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
      _actualCount = 5;
      _totalOptions = 6;
      _instruction = "ළමයි ගණන් කරමු.";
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
      _totalOptions = 6;
      _instruction = "ගෙවල් ගණන් කරමු.";
      _itemIcon = Icons.house_rounded;
      _nextMissionType = 'sorting_game';
    } else {
      _actualCount = 4;
      _totalOptions = 5;
      _instruction = "මේ රූපේ චිත්‍ර කීයක් තියේනවාද?";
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
      showDialog(
        context: context,
        builder: (_) => FeedbackPopup(
          isSuccess: false,
          onAction: () {
            setState(() {
              for (int i = 0; i < _totalOptions; i++) {
                _selectedItems[i] = false;
              }
              widget.onProgress(0.0);
            });
          },
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSchool = widget.mission.themeId == 'THEME_SCHOOL';
    final isVillage = widget.mission.themeId == 'THEME_VILLAGE';
    final isMarket = widget.mission.themeId == 'THEME_MARKET';
    final bgImage = isVillage ? 'assets/images/village_counting_bg.png'
        : isSchool ? 'assets/images/sl_classroom.png'
        : isMarket ? 'assets/images/market_counting_bg.png'
        : 'assets/images/living_room_bg_new.png';
    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(bgImage),
          fit: BoxFit.cover,
        ),
      ),
      child: Stack(
        children: [
          if (isSchool)
            // Luminous overlay for readability
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.indigo.shade900.withOpacity(0.5),
                    Colors.deepPurple.shade900.withOpacity(0.5),
                    Colors.black.withOpacity(0.7),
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
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withOpacity(0.3),
                    Colors.transparent,
                    Colors.purpleAccent.withOpacity(0.4),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          
          Column(
            children: [
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color: (isSchool || isVillage || isMarket) ? Colors.black.withOpacity(0.75) : Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(color: isVillage ? Colors.greenAccent.withOpacity(0.8) : (isMarket ? Colors.orangeAccent.withOpacity(0.8) : Colors.cyanAccent.withOpacity(0.8)), blurRadius: 20, spreadRadius: 2),
                    const BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 5))
                  ],
                  border: Border.all(color: isVillage ? Colors.greenAccent.shade400 : (isMarket ? Colors.orangeAccent.shade400 : Colors.cyanAccent.shade400), width: 3),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isVillage ? Colors.green.withOpacity(0.3) : Colors.cyan.withOpacity(isSchool ? 0.3 : 1.0),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.house_rounded, color: isVillage ? Colors.greenAccent : Colors.cyanAccent, size: 36),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _instruction,
                        style: TextStyle(
                          fontSize: 22, 
                          fontWeight: FontWeight.w900, 
                          color: isVillage ? Colors.greenAccent : (isSchool ? Colors.cyanAccent : const Color(0xFF00ACC1)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              const Spacer(),
              
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                    decoration: BoxDecoration(
                      color: (isSchool || isVillage) ? Colors.black.withOpacity(0.75) : (isMarket ? const Color(0xFFFFF3E0).withOpacity(0.95) : Colors.white.withOpacity(0.85)),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
                      border: Border(top: BorderSide(color: isVillage ? Colors.greenAccent.withOpacity(0.5) : (isMarket ? Colors.orangeAccent.withOpacity(0.6) : Colors.pinkAccent.withOpacity(0.5)), width: 3)),
                      boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 20)],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          alignment: WrapAlignment.center,
                          children: List.generate(_totalOptions, (index) {
                            final isSelected = _selectedItems[index];
                            return GestureDetector(
                              onTap: () => _toggleItem(index),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeOutBack,
                                padding: const EdgeInsets.all(12),
                                decoration: isSelected 
                                  ? BoxDecoration(
                                      gradient: isVillage ? LinearGradient(
                                        colors: [Colors.greenAccent.shade400, Colors.teal.shade300],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ) : (isMarket ? const LinearGradient(
                                        colors: [Colors.orangeAccent, Colors.deepOrangeAccent],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ) : const LinearGradient(
                                        colors: [Colors.pinkAccent, Colors.blueAccent],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      )),
                                      shape: BoxShape.circle,
                                      border: Border.all(color: Colors.white, width: 3),
                                      boxShadow: [
                                        BoxShadow(color: isVillage ? Colors.greenAccent.withOpacity(0.4) : (isMarket ? Colors.orangeAccent.withOpacity(0.5) : Colors.pinkAccent.withOpacity(0.6)), blurRadius: 15, spreadRadius: 4, offset: const Offset(0, 4)),
                                      ],
                                    )
                                  : BoxDecoration(
                                      color: isVillage ? Colors.teal.shade800 : (isSchool ? Colors.indigo.shade800 : (isMarket ? const Color(0xFFFFE0B2) : Colors.white)),
                                      shape: BoxShape.circle,
                                      border: Border.all(color: isVillage ? Colors.greenAccent.shade700 : (isMarket ? Colors.orange.shade400 : Colors.blue.shade300), width: 2),
                                      boxShadow: [
                                        if (!isSchool && !isVillage && !isMarket) BoxShadow(color: Colors.blue.shade50, blurRadius: 10, spreadRadius: 2, offset: const Offset(0, 4)),
                                      ],
                                    ),
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    Icon(
                                      _itemIcon,
                                      color: isSelected ? Colors.white : (isMarket ? Colors.deepOrange : Colors.cyanAccent.shade100),
                                      size: 36,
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
                              ) : const LinearGradient(
                                colors: [Color(0xFF00E5FF), Color(0xFF00B0FF)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(40),
                              boxShadow: [
                                BoxShadow(
                                  color: (isMarket ? Colors.deepOrange : const Color(0xFF00E5FF)).withOpacity(0.6),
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
