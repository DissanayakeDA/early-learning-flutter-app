enum SortCategory { 
  fruit, 
  vegetable,
  colorRed,
  colorYellow,
  colorGreen,
  shapeCircle,
  shapeSquare,
  shapeTriangle,
}

class SortItem {
  final String id;
  final String imagePath;
  final SortCategory category;

  const SortItem({
    required this.id,
    required this.imagePath,
    required this.category,
  });
}
