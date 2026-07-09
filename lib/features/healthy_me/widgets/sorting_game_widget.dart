import 'package:flutter/material.dart';

class SortingGameWidget extends StatefulWidget {
  final Map<String, dynamic> gameData;
  final String languageCode;
  final VoidCallback onCompleted;

  const SortingGameWidget({
    required this.gameData,
    required this.onCompleted,
    this.languageCode = 'si',
    super.key,
  });

  @override
  State<SortingGameWidget> createState() => _SortingGameWidgetState();
}

class _SortingGameWidgetState extends State<SortingGameWidget> {
  late List<Map<String, dynamic>> _items;
  late List<Map<String, String>> _categories;
  int _currentIndex = 0;
  final Map<String, List<Map<String, dynamic>>> _sortedItems = {};
  bool _isSuccess = false;
  String? _feedbackText;

  @override
  void initState() {
    super.initState();
    _initializeGame();
  }

  void _initializeGame() {
    final originalItems = List<Map<String, dynamic>>.from(widget.gameData['items']);
    final originalCategories = List<Map<String, dynamic>>.from(widget.gameData['categories']);
    
    List<Map<String, dynamic>> resolvedItems = [];
    List<Map<String, String>> resolvedCategories = [];
    
    if (widget.languageCode == 'ta' && widget.gameData['tamil'] != null) {
      final tamilData = widget.gameData['tamil'];
      
      // Resolve Categories
      if (tamilData['categories'] != null) {
        final tamilCategories = List<Map<String, dynamic>>.from(tamilData['categories']);
        for (final orig in originalCategories) {
          final tam = tamilCategories.firstWhere(
            (c) => c['id'] == orig['id'],
            orElse: () => <String, dynamic>{},
          );
          resolvedCategories.add({
            'id': orig['id'] as String,
            'name': tam['name'] as String? ?? orig['name'] as String,
          });
        }
      } else {
        resolvedCategories = originalCategories.map((c) => {
          'id': c['id'] as String,
          'name': c['name'] as String,
        }).toList();
      }
      
      // Resolve Items
      if (tamilData['items'] != null) {
        final tamilItems = List<Map<String, dynamic>>.from(tamilData['items']);
        for (final orig in originalItems) {
          final tam = tamilItems.firstWhere(
            (t) => t['emoji'] == orig['emoji'] || t['name'] == orig['name'],
            orElse: () => <String, dynamic>{},
          );
          resolvedItems.add({
            ...orig,
            'name': tam['name'] ?? orig['name'],
          });
        }
      } else {
        resolvedItems = List.from(originalItems);
      }
      
    } else if (widget.languageCode == 'en' && widget.gameData['english'] != null) {
      final englishData = widget.gameData['english'];
      
      // Resolve Categories
      if (englishData['categories'] != null) {
        final englishCategories = List<Map<String, dynamic>>.from(englishData['categories']);
        for (final orig in originalCategories) {
          final eng = englishCategories.firstWhere(
            (c) => c['id'] == orig['id'],
            orElse: () => <String, dynamic>{},
          );
          resolvedCategories.add({
            'id': orig['id'] as String,
            'name': eng['name'] as String? ?? orig['name'] as String,
          });
        }
      } else {
        resolvedCategories = originalCategories.map((c) => {
          'id': c['id'] as String,
          'name': c['name'] as String,
        }).toList();
      }
      
      // Resolve Items
      if (englishData['items'] != null) {
        final englishItems = List<Map<String, dynamic>>.from(englishData['items']);
        for (final orig in originalItems) {
          final eng = englishItems.firstWhere(
            (t) => t['emoji'] == orig['emoji'] || t['name'] == orig['name'],
            orElse: () => <String, dynamic>{},
          );
          resolvedItems.add({
            ...orig,
            'name': eng['name'] ?? orig['name'],
          });
        }
      } else {
        resolvedItems = List.from(originalItems);
      }
      
    } else {
      resolvedCategories = originalCategories.map((c) => {
        'id': c['id'] as String,
        'name': c['name'] as String,
      }).toList();
      resolvedItems = List.from(originalItems);
    }
    
    _items = List.from(resolvedItems)..shuffle();
    _categories = resolvedCategories;
    _currentIndex = 0;
    _isSuccess = false;
    _feedbackText = null;
    _sortedItems.clear();
    for (var cat in _categories) {
      _sortedItems[cat['id']!] = [];
    }
  }

  void _handleSort(Map<String, dynamic> item, String targetCategory) {
    final isTamil = widget.languageCode == 'ta';
    final isEnglish = widget.languageCode == 'en';
    if (item['category'] == targetCategory) {
      // Correct!
      setState(() {
        _sortedItems[targetCategory]!.add(item);
        _feedbackText = isEnglish
            ? 'Great! ${item['name']} fell into the correct basket! 🎉'
            : isTamil
                ? 'மிகவும் நன்று! ${item['name']} சரியான கூடையில் விழுந்தது! 🎉'
                : 'නියමයි! ${item['name']} නිවැරදි කූඩයට වැටුණා! 🎉';

        if (_currentIndex < _items.length - 1) {
          _currentIndex++;
        } else {
          _isSuccess = true;
          Future.delayed(const Duration(milliseconds: 1200), () {
            widget.onCompleted();
          });
        }
      });
    } else {
      // Incorrect!
      setState(() {
        _feedbackText = isEnglish
            ? 'Oh no! ${item['name']} does not go there, try again. 🤔'
            : isTamil
                ? 'ஐயோ! ${item['name']} அங்கு இல்லை, மீண்டும் முயற்சிக்கவும். 🤔'
                : 'අපොයි! ${item['name']} එතනට නෙවෙයි, නැවත උත්සාහ කරන්න. 🤔';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) return const SizedBox();
    final isTamil = widget.languageCode == 'ta';

    final currentItem = _currentIndex < _items.length && !_isSuccess
        ? _items[_currentIndex]
        : null;

    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 850),
        child: Column(
          children: [
            // Feedback Bar
            Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _feedbackText == null
                    ? const Color(0xFFFFF9C4)
                    : (_feedbackText!.contains('නියමයි') ||
                            _feedbackText!.contains('நன்று') ||
                            _feedbackText!.contains('Great!')
                        ? const Color(0xFFC8E6C9)
                        : const Color(0xFFFFCDD2)),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                _feedbackText ??
                    (widget.languageCode == 'en'
                        ? 'Drag and drop items into the correct basket! 🧺'
                        : isTamil
                            ? 'உணவு அல்லது பொருட்களை பொருத்தமான கூடைக்குள் இழுத்து விடுங்கள் (Drag & Drop)! 🧺'
                            : 'කෑම හෝ බඩු අදාළ කූඩය වෙත ඇද දමන්න (Drag & Drop)! 🧺'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Draggable Area
            Expanded(
              flex: 2,
              child: Center(
                child: _isSuccess
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('🌟 🌟 🌟', style: TextStyle(fontSize: 48)),
                          const SizedBox(height: 12),
                          Text(
                            widget.languageCode == 'en'
                                ? 'All items sorted successfully!'
                                : isTamil
                                    ? 'அனைத்தும் வெற்றிகரமாக வகைப்படுத்தப்பட்டுவிட்டன!'
                                    : 'සියලුම දේ සාර්ථකව වර්ග කර අවසන්!',
                            style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.green),
                          ),
                        ],
                      )
                    : currentItem != null
                        ? Draggable<Map<String, dynamic>>(
                            data: currentItem,
                            feedback: Material(
                              color: Colors.transparent,
                              child: _buildItemCard(currentItem, dragging: true),
                            ),
                            childWhenDragging: Opacity(
                              opacity: 0.3,
                              child: _buildItemCard(currentItem),
                            ),
                            child: _buildItemCard(currentItem),
                          )
                        : const SizedBox(),
              ),
            ),

            const SizedBox(height: 24),

            // Baskets/Targets Area
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  children: _categories.map((cat) {
                    final catId = cat['id']!;
                    final catName = cat['name']!;
                    final isUnhealthyOrDanger = catId == 'unhealthy' ||
                        catId == 'unsafe' ||
                        catId == 'danger' ||
                        catId == 'remove';

                    return Expanded(
                      child: DragTarget<Map<String, dynamic>>(
                        onWillAcceptWithDetails: (details) => !_isSuccess,
                        onAcceptWithDetails: (details) =>
                            _handleSort(details.data, catId),
                        builder: (context, candidateData, rejectedData) {
                          final isOver = candidateData.isNotEmpty;

                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 8),
                            decoration: BoxDecoration(
                              color: isOver
                                  ? (isUnhealthyOrDanger
                                      ? Colors.red.shade100
                                      : Colors.green.shade100)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: isOver
                                    ? (isUnhealthyOrDanger
                                        ? Colors.red
                                        : Colors.green)
                                    : Colors.grey.shade300,
                                width: isOver ? 3 : 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 6,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                const SizedBox(height: 12),
                                // Basket Header
                                Text(
                                  catName,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: isUnhealthyOrDanger
                                        ? Colors.red.shade800
                                        : Colors.green.shade800,
                                  ),
                                ),
                                const Divider(indent: 16, endIndent: 16),
                                // Items in Basket
                                Expanded(
                                  child: GridView.builder(
                                    padding: const EdgeInsets.all(8),
                                    gridDelegate:
                                        const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 2,
                                      mainAxisSpacing: 8,
                                      crossAxisSpacing: 8,
                                      childAspectRatio: 1,
                                    ),
                                    itemCount: _sortedItems[catId]?.length ?? 0,
                                    itemBuilder: (context, idx) {
                                      final item = _sortedItems[catId]![idx];
                                      return Container(
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade100,
                                          shape: BoxShape.circle,
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          item['emoji'] ?? '',
                                          style: const TextStyle(fontSize: 24),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            // Reset Button
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: TextButton.icon(
                onPressed: _initializeGame,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(widget.languageCode == 'en'
                    ? 'Reset'
                    : isTamil
                        ? 'மீண்டும் அமை'
                        : 'නැවත සකසන්න'),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF0D8B6F),
                  textStyle:
                      const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemCard(Map<String, dynamic> item, {bool dragging = false}) {
    return Container(
      width: dragging ? 130 : 150,
      height: dragging ? 130 : 150,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dragging ? 0.3 : 0.1),
            blurRadius: dragging ? 12 : 6,
            offset: Offset(0, dragging ? 8 : 4),
          ),
        ],
        border: Border.all(
            color: const Color(0xFF0D8B6F).withValues(alpha: 0.3), width: 2),
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            item['emoji'] ?? '',
            style: const TextStyle(fontSize: 48),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Text(
              item['name'] ?? '',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
                decoration: TextDecoration.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
