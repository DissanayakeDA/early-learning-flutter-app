/// Sinhala-first copy. Every string the child / teacher / parent can see.
/// The Sinhala prompts marked (spec) are taken directly from the requirements
/// document so the app speaks the language the document specifies.
///
/// Text on screen is kept minimal (requirement: avoid large amounts of text);
/// most of these strings are spoken aloud via [AudioService] rather than read.
class Str {
  Str._();

  // App
  static const appTitle = 'අත හුරු කරමු';
  static const appTitleEn = 'Little Hands Studio';

  // Home
  static const chooseActivity = 'සෙල්ලමක් තෝරන්න'; // "Choose a game"
  static const myStars = 'මගේ තරු';
  static const portfolio = 'මගේ පොත';
  static const teacher = 'ගුරුතුමා';
  static const parent = 'දෙමාපියන්';

  // Module names (child-facing)
  static const fingerGym = 'ඇඟිලි ව්‍යායාම';
  static const lineLand = 'රේඛා ලෝකය';
  static const shapeGarden = 'හැඩතල උයන';
  static const sandTray = 'වැලි තැටිය';
  static const patternPath = 'රටා මාවත';
  static const colourControl = 'පාට කරමු';
  static const pegBoard = 'Peg පුවරුව';
  static const puzzleCorner = 'ප්‍රහේලිකා';
  static const cuttingReadiness = 'කතුරෙන් කපමු';
  static const drawingBook = 'මගේ චිත්‍ර පොත';

  // Spoken activity prompts (spec, section 3 & 6)
  static const promptDrawLine = 'අපි රේඛාවක් අඳිමු.';
  static const promptDotToDot = 'බින්දුවෙන් බින්දුවට යමු.';
  static const promptColourInside = 'රවුම ඇතුළේ පාට කරමු.';
  static const promptDrawInSand = 'ඇඟිල්ලෙන් වැලි මත අඳිමු.';
  static const promptCopyShape = 'මෙම හැඩය පිටපත් කරමු.';
  static const promptTellAboutDrawing = 'ඔයා අඳපු දේ ගැන කියන්න.';
  static const promptDrawCircle = 'රවුමක් අඳිමු.';
  static const promptFollowCurve = 'වක්‍ර රේඛාව අනුගමනය කරමු.';
  static const promptRepeatPattern = 'මෙම රටාව නැවත අඳිමු.';

  // Gentle, no-fail feedback (spec, section 4.7 & 11 — never say "failed")
  static const goodEffort = 'හොඳ උත්සාහයක්!'; // "Good effort!"
  static const trySlowly = 'හෙමින් උත්සාහ කරමු.'; // "Try slowly"
  static const colourInsideShape = 'හැඩය ඇතුළේ පාට කරමු.';
  static const tryWithSupport = 'උදව්වක් එක්ක උත්සාහ කරමු.';
  static const wellDone = 'සුපිරියි!'; // "Wonderful!"
  static const youDidIt = 'ඔයා කළා!'; // "You did it!"
  static const oneMore = 'තව එකක් කරමු!';

  // Progress levels (Emerging / Developing / Achieved / Extending)
  static const emerging = 'ආරම්භක';
  static const developing = 'වර්ධනය වෙමින්';
  static const achieved = 'සාර්ථකයි';
  static const extending = 'ඉදිරියට';

  // Real-world / home extension prompts (spec, section 8 & 12)
  static const homeTaskTitle = 'ගෙදර කාර්යය';
  static const adultSupervision =
      'වැඩිහිටි අධීක්ෂණය අවශ්‍යයි. ළමා-ආරක්ෂිත කතුරු පමණක් භාවිතා කරන්න.';

  //"How to play" demo-video popup
  static const howToPlay = 'මෙහෙම සෙල්ලම් කරමු!'; // "Let's play like this!"
  static const letsStart = 'පටන් ගමු!'; // "Let's start!"
  static const watchAgain = 'නැවත බලමු'; // "Watch again"

}
