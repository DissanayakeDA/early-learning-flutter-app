/// Maps each micro-activity id to its short "how to play" demo video
/// (bundled under `assets/videos/`). Activities without a mapped clip
/// return null, so callers can skip the popup gracefully.
class ActivityVideos {
  ActivityVideos._();

  static const String _dir = 'assets/videos';

  static const Map<String, String> _bySinhalaActivityId = {
    'FM_BUBBLE_POP_001': '$_dir/finger_gym_sinhala.mp4',
    'FM_FEED_FISH_002': '$_dir/finger_gym_sinhala.mp4',
    'FM_PICK_SEEDS_003': '$_dir/finger_gym_sinhala.mp4',
    'FM_BUBBLE_POP_004': '$_dir/finger_gym_sinhala.mp4',
    'FM_BUBBLE_POP_005': '$_dir/finger_gym_sinhala.mp4',
    'FM_BUBBLE_POP_006': '$_dir/finger_gym_sinhala.mp4',
    'FM_BUBBLE_POP_007': '$_dir/finger_gym_sinhala.mp4',
    'FM_BUBBLE_POP_008': '$_dir/finger_gym_sinhala.mp4',
    'FM_TRACE_VERTICAL_001': '$_dir/FM_TRACE_VERTICAL_001_sinhala.mp4',
    'FM_TRACE_HORIZONTAL_002': '$_dir/FM_TRACE_HORIZONTAL_002_sinhala.mp4',
    'FM_TRACE_DIAGONAL_003': '$_dir/FM_TRACE_DIAGONAL_003_sinhala.mp4',
    'FM_TRACE_CURVE_004': '$_dir/FM_TRACE_CURVE_004_sinhala.mp4',
    'FM_TRACE_VERTICAL_005': '$_dir/FM_TRACE_VERTICAL_005_sinhala.mp4',
    'FM_TRACE_HORIZONTAL_006': '$_dir/FM_TRACE_HORIZONTAL_006_sinhala.mp4',
    'FM_TRACE_DIAGONAL_007': '$_dir/FM_TRACE_DIAGONAL_007_sinhala.mp4',
    'FM_TRACE_CURVE_008': '$_dir/FM_TRACE_CURVE_008_sinhala.mp4',
    'FM_TRACE_ZIGZAG_009': '$_dir/FM_TRACE_ZIGZAG_009_sinhala.mp4',
    'FM_TRACE_WAVE_0010': '$_dir/FM_TRACE_WAVE_0010_sinhala.mp4',
    'FM_SHAPE_CIRCLE_001': '$_dir/FM_SHAPE_CIRCLE_001_sinhala.mp4',
    'FM_SHAPE_OVAL_002': '$_dir/FM_SHAPE_OVAL_002_sinhala.mp4',
    'FM_SHAPE_SQUARE_003': '$_dir/FM_SHAPE_SQUARE_003_sinhala.mp4',
    'FM_SHAPE_TRIANGLE_004': '$_dir/FM_SHAPE_TRIANGLE_004_sinhala.mp4',
    'FM_SHAPE_RECTANGLE_005': '$_dir/FM_SHAPE_RECTANGLE_005_sinhala.mp4',
    'FM_SHAPE_STAR_006': '$_dir/FM_SHAPE_STAR_006_sinhala.mp4',
    'FM_SAND_FREE_001': '$_dir/sand_tray_sinhala.mp4',
    'FM_SAND_CIRCLE_002': '$_dir/sand_tray_sinhala.mp4',
    'FM_SAND_SQUARE_003': '$_dir/sand_tray_sinhala.mp4',
    'FM_SAND_TRIANGLE_004': '$_dir/sand_tray_sinhala.mp4',
    'FM_SAND_LINE_005': '$_dir/sand_tray_sinhala.mp4',
    'FM_SAND_WAVE_006': '$_dir/sand_tray_sinhala.mp4',
    'FM_PATTERN_AB_001': '$_dir/pattern_path_sinhala.mp4',
    'FM_PATTERN_ABC_002': '$_dir/pattern_path_sinhala.mp4',
    'FM_PATTERN_AABB_003': '$_dir/pattern_path_sinhala.mp4',
    'FM_PATTERN_ABAB_004': '$_dir/pattern_path_sinhala.mp4',
    'FM_PATTERN_ABBA_005': '$_dir/pattern_path_sinhala.mp4',
    'FM_PATTERN_AAB_006': '$_dir/pattern_path_sinhala.mp4',
    'FM_COLOUR_CIRCLE_001': '$_dir/FM_COLOUR_CIRCLE_001_sinhala.mp4',
    'FM_COLOUR_FRUIT_002': '$_dir/FM_COLOUR_FRUIT_002_sinhala.mp4',
    'FM_COLOUR_HOUSE_003': '$_dir/FM_COLOUR_HOUSE_003_sinhala.mp4',
    'FM_COLOUR_FLOWER_004': '$_dir/FM_COLOUR_FLOWER_004_sinhala.mp4',
    'FM_COLOUR_BUTTERFLY_005': '$_dir/FM_COLOUR_BUTTERFLY_005_sinhala.mp4',
    'FM_COLOUR_VEHICLE_006': '$_dir/FM_COLOUR_VEHICLE_006_sinhala.mp4',
    'FM_PEG_COLOUR_001': '$_dir/peg_board_sinhala.mp4',
    'FM_PEG_SHAPE_002': '$_dir/peg_board_sinhala.mp4',
    'FM_PEG_NUMBER_003': '$_dir/peg_board_sinhala.mp4',
    'FM_PEG_LETTER_004': '$_dir/peg_board_sinhala.mp4',
    'FM_PEG_PATTERN_005': '$_dir/peg_board_sinhala.mp4',
    'FM_PEG_COUNTING_006': '$_dir/peg_board_sinhala.mp4',
    'FM_PUZZLE_2_001': '$_dir/FM_PUZZLE_2_001_sinhala.mp4',
    'FM_PUZZLE_4_002': '$_dir/FM_PUZZLE_4_002_sinhala.mp4',
    'FM_PUZZLE_6_003': '$_dir/FM_PUZZLE_6_003_sinhala.mp4',
    'FM_PUZZLE_8_004': '$_dir/FM_PUZZLE_8_004_sinhala.mp4',
    'FM_DRAW_FAMILY_001': '$_dir/FM_DRAW_FAMILY_001_sinhala.mp4',
    'FM_DRAW_RAIN_002': '$_dir/FM_DRAW_RAIN_002_sinhala.mp4',
    'FM_DRAW_FRIEND_003': '$_dir/FM_DRAW_FRIEND_003_sinhala.mp4',
    'FM_DRAW_TREE_004': '$_dir/FM_DRAW_TREE_004_sinhala.mp4',
    'FM_DRAW_ANIMALS_005': '$_dir/FM_DRAW_ANIMALS_005_sinhala.mp4',
    'FM_DRAW_HOME_006': '$_dir/FM_DRAW_HOME_006_sinhala.mp4',
  };

  static const Map<String, String> _byTamilActivityId = {
    'FM_BUBBLE_POP_001': '$_dir/finger_gym_tamil.mp4',
    'FM_FEED_FISH_002': '$_dir/finger_gym_tamil.mp4',
    'FM_PICK_SEEDS_003': '$_dir/finger_gym_tamil.mp4',
    'FM_BUBBLE_POP_004': '$_dir/finger_gym_tamil.mp4',
    'FM_BUBBLE_POP_005': '$_dir/finger_gym_tamil.mp4',
    'FM_BUBBLE_POP_006': '$_dir/finger_gym_tamil.mp4',
    'FM_BUBBLE_POP_007': '$_dir/finger_gym_tamil.mp4',
    'FM_BUBBLE_POP_008': '$_dir/finger_gym_tamil.mp4',
    'FM_SAND_FREE_001': '$_dir/sand_tray_tamil.mp4',
    'FM_SAND_CIRCLE_002': '$_dir/sand_tray_tamil.mp4',
    'FM_SAND_SQUARE_003': '$_dir/sand_tray_tamil.mp4',
    'FM_SAND_TRIANGLE_004': '$_dir/sand_tray_tamil.mp4',
    'FM_SAND_LINE_005': '$_dir/sand_tray_tamil.mp4',
    'FM_SAND_WAVE_006': '$_dir/sand_tray_tamil.mp4',
    'FM_PATTERN_AB_001': '$_dir/pattern_path_tamil.mp4',
    'FM_PATTERN_ABC_002': '$_dir/pattern_path_tamil.mp4',
    'FM_PATTERN_AABB_003': '$_dir/pattern_path_tamil.mp4',
    'FM_PATTERN_ABAB_004': '$_dir/pattern_path_tamil.mp4',
    'FM_PATTERN_ABBA_005': '$_dir/pattern_path_tamil.mp4',
    'FM_PATTERN_AAB_006': '$_dir/pattern_path_tamil.mp4',
  };

  /// Returns the bundled demo-video asset path for [activityId], or null if
  /// this activity doesn't have one for the selected language.
  static String? forActivity(String activityId, {bool tamil = false}) =>
      tamil ? _byTamilActivityId[activityId] : _bySinhalaActivityId[activityId];

  static bool hasVideo(String activityId, {bool tamil = false}) =>
      tamil ? _byTamilActivityId.containsKey(activityId) : _bySinhalaActivityId.containsKey(activityId);
}
