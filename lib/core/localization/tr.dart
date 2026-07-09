import 'package:flutter/widgets.dart';

import 'localized_text.dart';

String tr(
  BuildContext context,
  String si, {
  String? ta,
  String? en,
}) {
  return LocalizedText(si, ta: ta, en: en).of(context);
}
