/// Single source of truth for every bundled image asset.
/// Built directly around the supplied image folder so the UI is image-driven
/// (requirement: "no screen should feel empty / template-based").
class Assets {
  Assets._();

  static const String _img = 'assets/images';

  // My Drawing Book hint images
  static const String drawSunHint = '$_img/FM_DRAW_SUN_001.png';
  static const String drawTreeHint = '$_img/FM_DRAW_TREE_002.png';
  static const String drawFaceHint = '$_img/FM_DRAW_FACE_003.png';
  static const String drawHomeHint = '$_img/FM_DRAW_HOME_004.png';

  // Backgrounds / scenes
  static const String meadowOpen = '$_img/learning_meadow_open.png';
  static const String meadow1 = '$_img/learning_meadow_1.png';
  static const String meadow2 = '$_img/learning_meadow_2.png';
  static const String playBg = '$_img/kids_play_bg.jpg';
  static const String grassFrame = '$_img/kids_grass_frame.jpg';
  static const String whiteFrame = '$_img/kids_white_frame.webp';
  static const String frame = '$_img/kids_frame.webp';
  static const String uiBackground = '$_img/ui_global_background.jpg';

  // Module hero cards (one full illustrated scene per module)
  static const String fingerGym = '$_img/f7_finger_gym.png';
  static const String lineLand = '$_img/f7_line_land.png';
  static const String shapeGarden = '$_img/f7_shape_garden.png';
  static const String sandTray = '$_img/f7_sand_tray.png';
  static const String patternPath = '$_img/f7_pattern_path.png';
  static const String colourControl = '$_img/f7_colour_control.png';
  static const String pegBoard = '$_img/f7_peg_board.png';
  static const String puzzleCorner = '$_img/f7_puzzle_corner.png';
  static const String cuttingReadiness = '$_img/f7_cutting_readiness.png';
  static const String drawingBook = '$_img/f7_drawing_book.png';
  static const String letterPractice = '$_img/f7_letter_practice.png';

  // In-game reference / banners
  static const String fingerGymBanner = '$_img/finger-gym.png';
  static const String feedTheFish = '$_img/feed_the_fish.png';
  static const String fingerPathRef = '$_img/finger_path_ref.png';
  static const String pinchAndGrow = '$_img/pinch_and_grow.png';

  // Mascots & sprites
  static const String panda = '$_img/panda.png';
  static const String pandaWave = '$_img/panda-1.png';
  static const String rabbit = '$_img/rabbit.png';
  static const String rabbit1 = '$_img/rabbit-1.png';
  static const String elephant = '$_img/elephant.png';
  static const String elephant1 = '$_img/elephant-1.png';
  static const String lion = '$_img/lion.png';
  static const String bee = '$_img/bee.png';
  static const String bee1 = '$_img/bee-1.png';
  static const String butterfly = '$_img/butterfly.png';
  static const String snail = '$_img/snail.png';
  static const String snail1 = '$_img/snail-1.png';
  static const String crab = '$_img/crab.png';
  static const String fish = '$_img/fish.png';
  static const String flower = '$_img/flower.png';
  static const String star = '$_img/star.png';
  static const String robot = '$_img/robot.png';
  static const String caterpillar = '$_img/caterpillar.png';

  // Colour & Control SVG colouring guides
  static const colourBeachBallSvg = 'assets/images/colour_control/beach_ball.svg';
  static const colourFruitSvg = 'assets/images/colour_control/fruit.svg';
  static const colourHouseSvg = 'assets/images/colour_control/house.svg';
  static const colourFlowerSvg = 'assets/images/colour_control/flower.svg';
  static const colourButterflySvg = 'assets/images/colour_control/butterfly.svg';
  static const colourVehicleSvg = 'assets/images/colour_control/vehicle.svg';

  // Colour & Control JSON path data
  static const String colourControlPathsJson = 'assets/data/colour_control_paths.json';

  // Add these inside your Assets class in lib/core/constants/asset_paths.dart
// Puzzle Corner Play Store-ready assets.

  static const String puzzleRabbit4 = 'assets/images/puzzle_corner/puzzle_rabbit_4.png';
  static const String puzzleElephant16 = 'assets/images/puzzle_corner/puzzle_elephant_16.png';
  static const String puzzleLion25 = 'assets/images/puzzle_corner/puzzle_lion_25.png';
  static const String puzzleGiraffe36 = 'assets/images/puzzle_corner/puzzle_giraffe_36.png';

  static const List<String> puzzleRabbit4Pieces = [
    'assets/images/puzzle_corner/pieces/rabbit_4/rabbit_4_piece_00.png',
    'assets/images/puzzle_corner/pieces/rabbit_4/rabbit_4_piece_01.png',
    'assets/images/puzzle_corner/pieces/rabbit_4/rabbit_4_piece_02.png',
    'assets/images/puzzle_corner/pieces/rabbit_4/rabbit_4_piece_03.png',
  ];

  static const List<String> puzzleElephant16Pieces = [
    'assets/images/puzzle_corner/pieces/elephant_16/elephant_16_piece_00.png',
    'assets/images/puzzle_corner/pieces/elephant_16/elephant_16_piece_01.png',
    'assets/images/puzzle_corner/pieces/elephant_16/elephant_16_piece_02.png',
    'assets/images/puzzle_corner/pieces/elephant_16/elephant_16_piece_03.png',
    'assets/images/puzzle_corner/pieces/elephant_16/elephant_16_piece_04.png',
    'assets/images/puzzle_corner/pieces/elephant_16/elephant_16_piece_05.png',
    'assets/images/puzzle_corner/pieces/elephant_16/elephant_16_piece_06.png',
    'assets/images/puzzle_corner/pieces/elephant_16/elephant_16_piece_07.png',
    'assets/images/puzzle_corner/pieces/elephant_16/elephant_16_piece_08.png',
    'assets/images/puzzle_corner/pieces/elephant_16/elephant_16_piece_09.png',
    'assets/images/puzzle_corner/pieces/elephant_16/elephant_16_piece_10.png',
    'assets/images/puzzle_corner/pieces/elephant_16/elephant_16_piece_11.png',
    'assets/images/puzzle_corner/pieces/elephant_16/elephant_16_piece_12.png',
    'assets/images/puzzle_corner/pieces/elephant_16/elephant_16_piece_13.png',
    'assets/images/puzzle_corner/pieces/elephant_16/elephant_16_piece_14.png',
    'assets/images/puzzle_corner/pieces/elephant_16/elephant_16_piece_15.png',
  ];

  static const List<String> puzzleLion25Pieces = [
    'assets/images/puzzle_corner/pieces/lion_25/lion_25_piece_00.png',
    'assets/images/puzzle_corner/pieces/lion_25/lion_25_piece_01.png',
    'assets/images/puzzle_corner/pieces/lion_25/lion_25_piece_02.png',
    'assets/images/puzzle_corner/pieces/lion_25/lion_25_piece_03.png',
    'assets/images/puzzle_corner/pieces/lion_25/lion_25_piece_04.png',
    'assets/images/puzzle_corner/pieces/lion_25/lion_25_piece_05.png',
    'assets/images/puzzle_corner/pieces/lion_25/lion_25_piece_06.png',
    'assets/images/puzzle_corner/pieces/lion_25/lion_25_piece_07.png',
    'assets/images/puzzle_corner/pieces/lion_25/lion_25_piece_08.png',
    'assets/images/puzzle_corner/pieces/lion_25/lion_25_piece_09.png',
    'assets/images/puzzle_corner/pieces/lion_25/lion_25_piece_10.png',
    'assets/images/puzzle_corner/pieces/lion_25/lion_25_piece_11.png',
    'assets/images/puzzle_corner/pieces/lion_25/lion_25_piece_12.png',
    'assets/images/puzzle_corner/pieces/lion_25/lion_25_piece_13.png',
    'assets/images/puzzle_corner/pieces/lion_25/lion_25_piece_14.png',
    'assets/images/puzzle_corner/pieces/lion_25/lion_25_piece_15.png',
    'assets/images/puzzle_corner/pieces/lion_25/lion_25_piece_16.png',
    'assets/images/puzzle_corner/pieces/lion_25/lion_25_piece_17.png',
    'assets/images/puzzle_corner/pieces/lion_25/lion_25_piece_18.png',
    'assets/images/puzzle_corner/pieces/lion_25/lion_25_piece_19.png',
    'assets/images/puzzle_corner/pieces/lion_25/lion_25_piece_20.png',
    'assets/images/puzzle_corner/pieces/lion_25/lion_25_piece_21.png',
    'assets/images/puzzle_corner/pieces/lion_25/lion_25_piece_22.png',
    'assets/images/puzzle_corner/pieces/lion_25/lion_25_piece_23.png',
    'assets/images/puzzle_corner/pieces/lion_25/lion_25_piece_24.png',
  ];

  static const List<String> puzzleGiraffe36Pieces = [
    'assets/images/puzzle_corner/pieces/giraffe_36/giraffe_36_piece_00.png',
    'assets/images/puzzle_corner/pieces/giraffe_36/giraffe_36_piece_01.png',
    'assets/images/puzzle_corner/pieces/giraffe_36/giraffe_36_piece_02.png',
    'assets/images/puzzle_corner/pieces/giraffe_36/giraffe_36_piece_03.png',
    'assets/images/puzzle_corner/pieces/giraffe_36/giraffe_36_piece_04.png',
    'assets/images/puzzle_corner/pieces/giraffe_36/giraffe_36_piece_05.png',
    'assets/images/puzzle_corner/pieces/giraffe_36/giraffe_36_piece_06.png',
    'assets/images/puzzle_corner/pieces/giraffe_36/giraffe_36_piece_07.png',
    'assets/images/puzzle_corner/pieces/giraffe_36/giraffe_36_piece_08.png',
    'assets/images/puzzle_corner/pieces/giraffe_36/giraffe_36_piece_09.png',
    'assets/images/puzzle_corner/pieces/giraffe_36/giraffe_36_piece_10.png',
    'assets/images/puzzle_corner/pieces/giraffe_36/giraffe_36_piece_11.png',
    'assets/images/puzzle_corner/pieces/giraffe_36/giraffe_36_piece_12.png',
    'assets/images/puzzle_corner/pieces/giraffe_36/giraffe_36_piece_13.png',
    'assets/images/puzzle_corner/pieces/giraffe_36/giraffe_36_piece_14.png',
    'assets/images/puzzle_corner/pieces/giraffe_36/giraffe_36_piece_15.png',
    'assets/images/puzzle_corner/pieces/giraffe_36/giraffe_36_piece_16.png',
    'assets/images/puzzle_corner/pieces/giraffe_36/giraffe_36_piece_17.png',
    'assets/images/puzzle_corner/pieces/giraffe_36/giraffe_36_piece_18.png',
    'assets/images/puzzle_corner/pieces/giraffe_36/giraffe_36_piece_19.png',
    'assets/images/puzzle_corner/pieces/giraffe_36/giraffe_36_piece_20.png',
    'assets/images/puzzle_corner/pieces/giraffe_36/giraffe_36_piece_21.png',
    'assets/images/puzzle_corner/pieces/giraffe_36/giraffe_36_piece_22.png',
    'assets/images/puzzle_corner/pieces/giraffe_36/giraffe_36_piece_23.png',
    'assets/images/puzzle_corner/pieces/giraffe_36/giraffe_36_piece_24.png',
    'assets/images/puzzle_corner/pieces/giraffe_36/giraffe_36_piece_25.png',
    'assets/images/puzzle_corner/pieces/giraffe_36/giraffe_36_piece_26.png',
    'assets/images/puzzle_corner/pieces/giraffe_36/giraffe_36_piece_27.png',
    'assets/images/puzzle_corner/pieces/giraffe_36/giraffe_36_piece_28.png',
    'assets/images/puzzle_corner/pieces/giraffe_36/giraffe_36_piece_29.png',
    'assets/images/puzzle_corner/pieces/giraffe_36/giraffe_36_piece_30.png',
    'assets/images/puzzle_corner/pieces/giraffe_36/giraffe_36_piece_31.png',
    'assets/images/puzzle_corner/pieces/giraffe_36/giraffe_36_piece_32.png',
    'assets/images/puzzle_corner/pieces/giraffe_36/giraffe_36_piece_33.png',
    'assets/images/puzzle_corner/pieces/giraffe_36/giraffe_36_piece_34.png',
    'assets/images/puzzle_corner/pieces/giraffe_36/giraffe_36_piece_35.png',
  ];

  static const List<String> mascots = [
    panda,
    rabbit,
    elephant,
    lion,
    bee,
    butterfly,
    snail,
    crab,
    fish,
  ];
}
