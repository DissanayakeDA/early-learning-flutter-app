enum SizeCategory { big, small }

class SizeItem {
  final String id;
  final String imagePath;
  final SizeCategory category;

  const SizeItem({
    required this.id,
    required this.imagePath,
    required this.category,
  });
}
