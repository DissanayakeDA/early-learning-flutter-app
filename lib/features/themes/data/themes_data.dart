import '../models/theme_module.dart';
import '../models/theme_activity.dart';

final List<ThemeModule> themesData = [
  ThemeModule(
    id: 'avurudu',
    title: 'Sinhala-Tamil New Year',
    sinhalaTitle: 'අලුත් අවුරුද්ද',
    tamilTitle: 'சிங்கள தமிழ் புத்தாண்டு',
    icon: 'assets/images/avurudu_table.jpg',
    background: 'assets/images/avurudu_map_bg.jpg',
    description: 'සිංහල සහ දෙමළ අලුත් අවුරුදු චාරිත්‍ර ඉගෙන ගනිමු.',
    englishDescription: "Let's learn Sinhala and Tamil New Year traditions.",
    tamilDescription: 'சிங்கள மற்றும் தமிழ் புத்தாண்டு பழக்கவழக்கங்களைக் கற்றுக்கொள்வோம்.',
    activities: [
      ThemeActivity(
        id: 'avurudu_koha',
        title: 'කොහා සහ මල් සෙවීම',
        description: 'කොහා සහ මල් සෙවීම',
        gameType: ThemeGameType.custom,
        voicePrompt:
            'ගස් අතු අතර හැංගිලා ඉන්න කොහා කුරුල්ලාවයි, එරබදු මල් 2යි හොයාගමු!',
        gameData: {
          'english': {
            'title': 'Find the Koha Bird & Flowers',
            'description': 'Find the Koha bird and Erabadu flowers in the garden',
            'voicePrompt': 'Let\'s find the Koha bird hiding in the tree branches and 2 Erabadu flowers!',
          },
          'tamil': {
            'title': 'குயில் மற்றும் பூக்களைக் கண்டுபிடி',
            'description': 'தோட்டத்தில் குயில் மற்றும் எரபது பூக்களைத் தேடுதல்',
            'voicePrompt': 'மரக்கிளைகளில் மறைந்திருக்கும் குயிலையும் 2 எரபது பூக்களையும் கண்டுபிடிப்போம்!',
          },
          'demoArchetype': 'tapFind',
        },
      ),
      ThemeActivity(
        id: 'avurudu_prep',
        title: 'ගෙදර පිරිසිදු කරමු',
        description: 'ගෙදර සහ වත්ත පිරිසිදු කර මල් පෝච්චි පාට කරමු',
        gameType: ThemeGameType.custom,
        voicePrompt:
            'අවුරුද්දට ගෙදර පිරිසිදු කරලා, මිදුලේ තියෙන මල් පෝච්චිත් ලස්සනට පාට කරමු!',
        gameData: {
          'english': {
            'title': 'Clean the House',
            'description': 'Sweep the yard and color the flower pots',
            'voicePrompt': 'Let\'s clean the house for the New Year and paint the flower pots beautifully!',
          },
          'tamil': {
            'title': 'வீட்டைச் சுத்தம் செய்வோம்',
            'description': 'முற்றத்தைப் பெருக்கி பூந்தொட்டிகளுக்கு வண்ணம் தீட்டுதல்',
            'voicePrompt': 'புத்தாண்டுக்காக வீட்டைச் சுத்தம் செய்து பூந்தொட்டிகளுக்கு அழகாக வண்ணம் தீட்டுவோம்!',
          },
        },
      ),
      ThemeActivity(
        id: 'avurudu_moon',
        title: 'අලුත් හඳ බලමු',
        description: 'නව සඳ බැලීම',
        gameType: ThemeGameType.custom,
        voicePrompt:
            'අහසේ තියෙන අලුත් හඳයි තරුයි වලාකුළුයි හොයාගන්න!',
        gameData: {
          'english': {
            'title': 'Look at the New Moon',
            'description': 'Finding the new moon in the sky',
            'voicePrompt': 'Find the new moon, stars, and clouds in the sky!',
          },
          'tamil': {
            'title': 'புதிய நிலவைப் பார்ப்போம்',
            'description': 'வானத்தில் புதிய நிலவைக் கண்டுபிடித்தல்',
            'voicePrompt': 'வானத்தில் புதிய நிலவு, நட்சத்திரங்கள் மற்றும் மேகங்களைக் கண்டுபிடியுங்கள்!',
          },
          'demoArchetype': 'tapFind',
        },
      ),
      ThemeActivity(
        id: 'avurudu_dawn',
        title: 'අවුරුදු උදාව',
        description: 'අවුරුදු උදාව',
        gameType: ThemeGameType.custom,
        voicePrompt:
            'අලුත් අවුරුදු උදාවේදී කිරි උතුරවන්න අවශ්‍ය බඩු ටික වර්ග කරලා එකතු කරමු!',
        gameData: {
          'english': {
            'title': 'New Year Dawn',
            'description': 'Boiling milk at the New Year dawn',
            'voicePrompt': 'Let\'s sort and collect the items needed to boil milk at the dawn of the New Year!',
          },
          'tamil': {
            'title': 'புத்தாண்டு பிறப்பு',
            'description': 'புத்தாண்டு அதிகாலையில் பால் காய்ச்சுதல்',
            'voicePrompt': 'புத்தாண்டு அதிகாலையில் பால் காய்ச்சுவதற்குத் தேவையான பொருட்களை வகைப்படுத்தி சேகரிப்போம்!',
          },
          'demoArchetype': 'tapFind',
        },
      ),
      ThemeActivity(
        id: 'avurudu_temple',
        title: 'පන්සල් යමු',
        description: 'මල් වට්ටියක් සූදානම් කර පහන් පත්තු කරමු',
        gameType: ThemeGameType.custom,
        voicePrompt:
            'පන්සල් යන්න ලස්සන මල් වට්ටියක් ලෑස්ති කරලා, පහන් පත්තු කරමු!',
        gameData: {
          'english': {
            'title': 'Let\'s Go to the Temple',
            'description': 'Prepare a flower tray and light clay lamps',
            'voicePrompt': 'Let\'s prepare a beautiful flower tray and light clay lamps for the temple!',
          },
          'tamil': {
            'title': 'கோவிலுக்குச் செல்வோம்',
            'description': 'பூத்தட்டைத் தயாரித்து மண் விளக்குகளை ஏற்றுதல்',
            'voicePrompt': 'கோவிலுக்குச் செல்ல அழகான பூத்தட்டைத் தயாரித்து மண் விளக்குகளை ஏற்றுவோம்!',
          },
          'demoArchetype': 'tapFind',
        },
      ),
      ThemeActivity(
        id: 'avurudu_hearth',
        title: 'ළිප ගිනි මෙළවීම',
        description: 'ළිප ගිනි මෙළවීම සහ ආහාර පිසීම',
        gameType: ThemeGameType.custom,
        voicePrompt:
            'නැකත් වෙලාවට ලිප පත්තු කරලා කිරි උතුරවමු!',
        gameData: {
          'english': {
            'title': 'Lighting the Hearth',
            'description': 'Light the hearth and boil the milk',
            'voicePrompt': 'Let\'s light the hearth and boil the milk at the auspicious time!',
          },
          'tamil': {
            'title': 'அடுப்பு மூட்டுதல்',
            'description': 'அடுப்பை மூட்டிப் பால் காய்ச்சுதல்',
            'voicePrompt': 'சுப நேரத்தில் அடுப்பை மூட்டிப் பாலைப் பொங்க வைப்போம்!',
          },
          'demoArchetype': 'tapFind',
        },
      ),
      ThemeActivity(
        id: 'avurudu_table',
        title: 'වැඩ ඇල්ලීම සහ කෑම කෑම',
        description: 'වැඩ ඇල්ලීම සහ කෑම කෑම',
        gameType: ThemeGameType.custom,
        voicePrompt:
            'අවුරුද්දේ වැඩ අල්ලලා, එකට එකතු වෙලා කෑම කමු!',
        gameData: {
          'english': {
            'title': 'Starting Work & Eating',
            'description': 'Starting New Year work and eating together',
            'voicePrompt': 'Let\'s start our New Year work and eat together!',
          },
          'tamil': {
            'title': 'வேலையைத் தொடங்குதல் & உண்ணுதல்',
            'description': 'புத்தாண்டு வேலைகளைத் தொடங்குதல் மற்றும் ஒன்றாக உணவு உண்ணுதல்',
            'voicePrompt': 'நமது புத்தாண்டு வேலைகளைத் தொடங்கி ஒன்றாக உணவு உண்போம்!',
          },
          'demoArchetype': 'tapFind',
        },
      ),
      ThemeActivity(
        id: 'avurudu_sweets',
        title: 'අවුරුදු රස කැවිලි',
        description: 'කැවුම් කොකිස් රස බලමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'අවුරුදු කෑම මේසයේ තියෙන රස කැවිලි තෝරමු!',
        gameData: {
          'english': {
            'title': 'New Year Sweets',
            'description': 'Choose sweets from the table',
            'voicePrompt': 'Let\'s choose the sweets on the New Year food table!',
          },
          'tamil': {
            'title': 'புத்தாண்டுப் பலகாரங்கள்',
            'description': 'மேசையிலிருந்து பலகாரங்களைத் தேர்ந்தெடுங்கள்',
            'voicePrompt': 'புத்தாண்டு உணவு மேசையிலுள்ள பலகாரங்களைத் தேர்ந்தெடுப்போம்!',
          },
          'demoArchetype': 'tapFind',
        },
      ),
      ThemeActivity(
        id: 'avurudu_elders',
        title: 'වැඩිහිටියන්ට බුලත් දීම',
        description: 'බුලත් දීලා ආශිර්වාද ගමු',
        gameType: ThemeGameType.custom,
        voicePrompt:
            'වැඩිහිටියන්ට බුලත් දීලා ආශිර්වාද ලබා ගමු!',
        gameData: {
          'english': {
            'title': 'Offering Betel to Elders',
            'description': 'Offer betel and get blessings',
            'voicePrompt': 'Let\'s offer betel leaves to the elders and get their blessings!',
          },
          'tamil': {
            'title': 'பெரியவர்களுக்கு வெற்றிலை கொடுத்தல்',
            'description': 'வெற்றிலை கொடுத்து ஆசி பெறுதல்',
            'voicePrompt': 'பெரியவர்களுக்கு வெற்றிலை கொடுத்து அவர்களின் ஆசீர்வாதத்தைப் பெறுவோம்!',
          },
        },
      ),

      ThemeActivity(
        id: 'avurudu_plant',
        title: 'පැළයක් සිටුවීම',
        description: 'අලුත් පැළයක් සිටුවමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'අපේ වත්ත ලස්සන කරන්න අලුත් පැළයක් හිටවමු!',
        gameData: {
          'english': {
            'title': 'Planting a Sapling',
            'description': 'Plant a new sapling in the garden',
            'voicePrompt': 'Let\'s plant a new sapling to make our garden beautiful!',
          },
          'tamil': {
            'title': 'கன்று நடுதல்',
            'description': 'தோட்டத்தில் ஒரு புதிய மரக்கன்றை நடுதல்',
            'voicePrompt': 'நமது தோட்டத்தை அழகாக்க ஒரு புதிய மரக்கன்றை நடுவோம்!',
          },
          'demoArchetype': 'dragToTarget',
          'explanation':
              'පැළයක් සිටුවීම – පරිසරය ලස්සන කිරීමට හා රැක ගැනීමට.',
          'target': {'name': 'පෝච්චිය 🪴'},
          'items': [
            {
              'id': 'plant',
              'name': '🌱 පැළය',
              'isCorrect': true,
              'isDropped': false
            },
            {
              'id': 'stone',
              'name': '🪨 ගලක්',
              'isCorrect': false,
              'isDropped': false
            },
            {
              'id': 'pencil',
              'name': '✏️ පැන්සල',
              'isCorrect': false,
              'isDropped': false
            },
          ]
        },
      ),
    ],
  ),
  ThemeModule(
    id: 'eid',
    title: 'Ramadan & Eid al-Fitr',
    sinhalaTitle: 'රාමසාන් උත්සවය',
    tamilTitle: 'ரமலான் பெருநாள்',
    icon: 'assets/images/background/ramadan_cover.png',
    background: 'assets/images/background/ramadan_background.png',
    description: 'රාමසාන් උත්සවයේ අගය සහ සිරිත් විරිත් ඉගෙන ගනිමු.',
    englishDescription: "Let's learn about Ramadan and Eid al-Fitr traditions.",
    tamilDescription: 'ரமலான் பண்டிகையின் முக்கியத்துவம் மற்றும் பழக்கவழக்கங்களை கற்றுக்கொள்வோம்.',
    activities: [
      ThemeActivity(
        id: 'eid_drawing',
        title: 'ලන්තෑරුම පාට කරමු',
        description: 'ඔයා කැමති පාටකින් ලන්තෑරුම ලස්සන කරමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'ඔයාගේ ලන්තෑරුම ලස්සනට පාට කරමු.',
        gameData: {
          'english': {
            'title': 'Color the Lantern',
            'description': 'Color the lantern with your favorite colors',
            'voicePrompt': 'Let\'s color your lantern beautifully.',
          },
          'tamil': {
            'title': 'விளக்கிற்கு வண்ணம் தீட்டுங்கள்',
            'description': 'உங்களுக்குப் பிடித்த வண்ணங்களால் விளக்கிற்கு வண்ணம் தீட்டுங்கள்',
            'voicePrompt': 'விளக்கிற்கு அழகாக வண்ணம் தீட்டுவோம்.',
          },
        },
      ),
      ThemeActivity(
        id: 'eid_moon',
        title: 'අඩ සඳ සොයමු',
        description: 'රාමසාන් මාසය ආරම්භ කරන අඩ සඳ සොයමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'රාමසාන් මාසය ආරම්භ වෙන්නේ අඩ හඳ දැකීමෙන්. අහසේ තියෙන අඩ හඳ හොයාගමු!',
        gameData: {
          'english': {
            'title': 'Find the Crescent Moon',
            'description': 'Finding the Ramadan crescent moon',
            'voicePrompt': 'Ramadan starts with sighting the crescent moon. Let\'s find the crescent moon in the sky!',
          },
          'tamil': {
            'title': 'பிறை நிலவைத் தேடுவோம்',
            'description': 'ரமலான் பிறை நிலவைக் கண்டுபிடித்தல்',
            'voicePrompt': 'பிறை நிலவைக் காண்பதன் மூலம் ரமலான் தொடங்குகிறது. வானத்தில் பிறை நிலவைத் தேடிக் கண்டுபிடிப்போம்!',
          },
        },
      ),
      ThemeActivity(
        id: 'eid_mosque',
        title: 'පල්ලිය සරසමු',
        description: 'පල්ලියට තරු සහ සඳ ඇදලා දාමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'අපි පල්ලිය ලස්සනට සරසමු! තරු සහ සඳ පල්ලිය උඩට ඇදලා දාන්න!',
        gameData: {
          'english': {
            'title': 'Decorate the Mosque',
            'description': 'Drag stars and moon to decorate the mosque',
            'voicePrompt': 'Let\'s decorate the mosque beautifully! Drag the stars and moon onto the mosque!',
          },
          'tamil': {
            'title': 'பள்ளியை அலங்கரிப்போம்',
            'description': 'பள்ளியை அலங்கரிக்க நட்சத்திரங்கள் மற்றும் நிலவை இழுக்கவும்',
            'voicePrompt': 'பள்ளிவாசலை அழகாக அலங்கரிப்போம்! நட்சத்திரங்களையும் நிலவையும் பள்ளிவாசல் மீது இழுத்து வையுங்கள்!',
          },
        },
      ),
      ThemeActivity(
        id: 'eid_charity',
        title: 'සදකා දීම (Charity)',
        description: 'දුප්පත් අයට උදව් කරන්න අපි සදකා දෙමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'දුප්පත් අයට උදව් කරන්න අපි සදකා දෙමු! කාසි ටික පෙට්ටියට දාන්න.',
        gameData: {
          'english': {
            'title': 'Giving Charity (Sadakah)',
            'description': 'Give charity to help the poor',
            'voicePrompt': 'Let\'s give charity to help the poor! Drag the coins into the box.',
          },
          'tamil': {
            'title': 'தர்மம் செய்தல் (சதக்கா)',
            'description': 'ஏழைகளுக்கு உதவ தர்மம் செய்யுங்கள்',
            'voicePrompt': 'ஏழைகளுக்கு உதவ தர்மம் செய்வோம்! நாணயங்களை உண்டியலுக்குள் இழுத்து வையுங்கள்.',
          },
        },
      ),
      ThemeActivity(
        id: 'eid_deeds',
        title: 'යහපත් ක්‍රියා කරමු',
        description: 'රාමසාන් මාසයේ යහපත් ක්‍රියා හඳුනා ගනිමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'රාමසාන් මාසයේදී අපි කරන්න ඕනේ යහපත් ක්‍රියා තෝරමු!',
        gameData: {
          'english': {
            'title': 'Do Good Deeds',
            'description': 'Choose good deeds for Ramadan',
            'voicePrompt': 'Let\'s choose the good deeds we should do during Ramadan!',
          },
          'tamil': {
            'title': 'நற்செயல்கள் செய்வோம்',
            'description': 'ரமலானில் செய்ய வேண்டிய நற்செயல்களைத் தேர்ந்தெடுங்கள்',
            'voicePrompt': 'ரமலான் மாதத்தில் நாம் செய்ய வேண்டிய நற்செயல்களைத் தேர்ந்தெடுப்போம்!',
          },
        },
      ),
      ThemeActivity(
        id: 'eid_iftar',
        title: 'ඉෆ්තාර් ආහාර මේසය',
        description: 'කෑම මේසයට රටඉඳි, වතුර, පළතුරු එකතු කරමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'උපවාසය අවසන් කරන්න ඉෆ්තාර් මේසයට රටඉඳි, වතුර සහ පළතුරු එකතු කරමු!',
        gameData: {
          'english': {
            'title': 'Iftar Food Table',
            'description': 'Collect dates, water, and fruits for Iftar',
            'voicePrompt': 'Let\'s add dates, water, and fruits to the Iftar table to break the fast!',
          },
          'tamil': {
            'title': 'இப்தார் உணவு மேசை',
            'description': 'இப்தாருக்காக பேரீச்சம்பழம், தண்ணீர், பழங்களைச் சேகரிக்கவும்',
            'voicePrompt': 'நோன்பு திறக்க இப்தார் மேசையில் பேரீச்சம்பழம், தண்ணீர் மற்றும் பழங்களைச் சேர்ப்போம்!',
          },
        },
      ),

      ThemeActivity(
        id: 'eid_shadow',
        title: 'සෙවණැල්ල ගැළපෙමු',
        description: 'රාමසාන් දේවල සෙවනැලි ගැළපෙමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'පින්තූරයට ගැළපෙන සෙවණැල්ල තෝරන්න.',
        gameData: {
          'english': {
            'title': 'Match the Shadow',
            'description': 'Match the Ramadan items to their shadows',
            'voicePrompt': 'Choose the matching shadow for the image.',
          },
          'tamil': {
            'title': 'நிழலைப் பொருத்துக',
            'description': 'ரமலான் பொருட்களை அவற்றின் நிழல்களுடன் பொருத்துங்கள்',
            'voicePrompt': 'படத்திற்குப் பொருத்தமான நிழலைத் தேர்ந்தெடுங்கள்.',
          },
        },
      ),
      ThemeActivity(
        id: 'eid_memory',
        title: 'මතක ක්‍රීඩාව',
        description: 'එක වගේ රාමසාන් පින්තූර යුගල සොයමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'එක වගේ කාඩ් දෙක හොයමු.',
        gameData: {
          'english': {
            'title': 'Memory Game',
            'description': 'Find matching pairs of Ramadan cards',
            'voicePrompt': 'Let\'s find the pair of identical cards.',
          },
          'tamil': {
            'title': 'நினைவாற்றல் விளையாட்டு',
            'description': 'ஒரே மாதிரியான ரமலான் அட்டை ஜோடிகளைக் கண்டறியவும்',
            'voicePrompt': 'ஒரே மாதிரியான இரண்டு அட்டைகளைக் கண்டுபிடிப்போம்.',
          },
        },
      ),
    ],
  ),
  ThemeModule(
    id: 'THEME_VESAK',
    title: 'Vesak Festival',
    sinhalaTitle: 'වෙසක් සිරි',
    tamilTitle: 'விசாகப் பண்டிகை',
    icon: 'assets/images/background/vesak_cover.png',
    background: 'assets/images/background/vesak_background.png',
    description: 'වෙසක් උත්සවයේ සුන්දරත්වය අත්විඳිමු.',
    englishDescription: "Let's experience the beauty of Vesak Festival.",
    tamilDescription: 'விசாகப் பண்டிகையின் அழகை அனுபவிப்போம்.',
    activities: [
      ThemeActivity(
        id: 'vesak_counting',
        title: 'වෙසක් කූඩු ගණන් කරමු',
        description: 'වෙසක් කූඩු එකින් එක ඔබලා ගණන් කරමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'වෙසක් කූඩු එකින් එක ඔබලා ගණන් කරමු.',
        gameData: {
          'english': {
            'title': 'Count Vesak Lanterns',
            'description': 'Press and count Vesak lanterns one by one',
            'voicePrompt': 'Let\'s press and count the Vesak lanterns one by one.',
          },
          'tamil': {
            'title': 'விசாகக் கூடுகளை எண்ணுவோம்',
            'description': 'விசாகக் கூடுகளை ஒவ்வொன்றாக அழுத்தி எண்ணுவோம்',
            'voicePrompt': 'விசாகக் கூடுகளை ஒவ்வொன்றாக அழுத்தி எண்ணுவோம்.',
          },
        },
      ),

      ThemeActivity(
        id: 'vesak_listening',
        title: 'වෙසක් ශබ්ද පෙට්ටිය',
        description: 'වෙසක් ශබ්දය අහලා හරි පින්තූරය තෝරන්න',
        gameType: ThemeGameType.custom,
        voicePrompt: 'වෙසක් ශබ්දය අහලා හරි පින්තූරය තෝරන්න.',
        gameData: {
          'english': {
            'title': 'Vesak Sound Box',
            'description': 'Listen to the sound and choose the correct image',
            'voicePrompt': 'Listen to the Vesak sound and choose the correct image.',
          },
          'tamil': {
            'title': 'ஒலிப் பெட்டி',
            'description': 'ஒலியைக் கேட்டுச் சரியான படத்தைத் தேர்ந்தெடுக்கவும்',
            'voicePrompt': 'விசாக ஒலியைக் கேட்டுச் சரியான படத்தைத் தேர்ந்தெடுக்கவும்.',
          },
        },
      ),
      ThemeActivity(
        id: 'vesak_finding',
        title: 'හැංගිලා තියෙන දේවල්',
        description: 'වෙසක් රාත්රියේ හැංගිලා තියෙන දේවල් හොයාගන්න',
        gameType: ThemeGameType.custom,
        voicePrompt: 'වෙසක් රාත්රියේ හැංගිලා තියෙන දේවල් හොයාගන්න.',
        gameData: {
          'english': {
            'title': 'Hidden Objects',
            'description': 'Find flowers, lamps, rosary, and Pirith book',
            'voicePrompt': 'Let\'s find the hidden objects in the Vesak night. Find the flowers, lamp, rosary, and Pirith book!',
          },
          'tamil': {
            'title': 'மறைந்துள்ள பொருட்கள்',
            'description': 'மலர்கள், விளக்கு, மாலை மற்றும் பිරිத் புத்தகத்தைக் கண்டறியவும்',
            'voicePrompt': 'விசாக இரவில் மறைந்திருக்கும் பொருட்களைக் கண்டுபிடிப்போம். மலர்கள், விளக்கு, மாலை மற்றும் பිරිத் புத்தகத்தைக் கண்டறியுங்கள்!',
          },
        },
      ),

      ThemeActivity(
        id: 'vesak_pattern',
        title: 'තොරණේ රටා',
        description: 'වෙසක් තොරණේ රටා සම්පූර්ණ කරමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'වෙසක් තොරණේ රටා සම්පූර්ණ කරමු.',
        gameData: {
          'english': {
            'title': 'Pandol Patterns',
            'description': 'Complete the patterns of the Vesak pandol',
            'voicePrompt': 'Let\'s complete the patterns of the Vesak pandol.',
          },
          'tamil': {
            'title': 'தோரண வடிவங்கள்',
            'description': 'விசாகத் தோரணத்தின் வடிவங்களை நிறைவு செய்யவும்',
            'voicePrompt': 'விசாகத் தோரணத்தின் வடிவங்களை நிறைவு செய்வோம்.',
          },
        },
      ),
      ThemeActivity(
        id: 'vesak_shadow',
        title: 'සෙවනැලි ගැලපීම',
        description: 'වෙසක් දේවල සෙවනැලි හොයමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'වෙසක් දේවල සෙවනැලි හොයමු.',
        gameData: {
          'english': {
            'title': 'Match the Shadow',
            'description': 'Look at the shadow and choose the matching image',
            'voicePrompt': 'Look at the shadow and choose the matching image.',
          },
          'tamil': {
            'title': 'நிழலைப் பொருத்துக',
            'description': 'நிழலைப் பார்த்துப் பொருத்தமான படத்தைத் தேர்ந்தெடுக்கவும்',
            'voicePrompt': 'நிழலைப் பார்த்துப் பொருத்தமான படத்தைத் தேர்ந்தெடுக்கவும்.',
          },
        },
      ),
      ThemeActivity(
        id: 'vesak_memory',
        title: 'මතක ක්‍රීඩාව',
        description: 'සමාන වෙසක් පින්තූර යුගල හොයමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'සමාන වෙසක් පින්තූර යුගල හොයමු.',
        gameData: {
          'english': {
            'title': 'Memory Game',
            'description': 'Match identical Vesak cards',
            'voicePrompt': 'Let\'s match the identical Vesak cards.',
          },
          'tamil': {
            'title': 'நினைவாற்றல் விளையாட்டு',
            'description': 'ஒரே மாதிரியான விசாக அட்டைகளைப் பொருத்துங்கள்',
            'voicePrompt': 'ஒரே மாதிரியான விசாக அட்டைகளைப் பொருத்துவோம்.',
          },
        },
      ),
      ThemeActivity(
        id: 'vesak_size',
        title: 'ප්‍රමාණය අනුව පෙළගස්වමු',
        description: 'කුඩාම එකේ සිට විශාලම එක දක්වා පෙළගස්වමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'කුඩාම එකේ සිට විශාලම එක දක්වා පෙළගස්වමු.',
        gameData: {
          'english': {
            'title': 'Arrange by Size',
            'description': 'Arrange Vesak lanterns from smallest to largest',
            'voicePrompt': 'Arrange the Vesak lanterns from smallest to largest.',
          },
          'tamil': {
            'title': 'அளவின் படி அடுக்குதல்',
            'description': 'விசாகக் கூடுகளைச் சிறியது முதல் பெரியது வரை அடுக்குங்கள்',
            'voicePrompt': 'விசாகக் கூடுகளைச் சிறியது முதல் பெரியது வரை அடுக்குங்கள்.',
          },
        },
      ),
      ThemeActivity(
        id: 'vesak_sharing',
        title: 'දන්සල',
        description: 'දන්සලට එන අයට ඉල්ලන දේ දෙමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'දන්සලට එන අයට ඉල්ලන දේ දෙමු.',
        gameData: {
          'english': {
            'title': 'Dansala (Alms-giving)',
            'description': 'Serve alms to friends',
            'voicePrompt': 'Let\'s serve alms! Give rice, drinks, and ice cream to the friends.',
          },
          'tamil': {
            'title': 'தன்சல (அன்னதானம்)',
            'description': 'நண்பர்களுக்கு உணவு பரிமாறவும்',
            'voicePrompt': 'அன்னதானம் வழங்குவோம்! நண்பர்களுக்குச் சோறு, பானங்கள் மற்றும் ஐஸ்கிரீம் வழங்குங்கள்.',
          },
        },
      ),
    ],
  ),
  ThemeModule(
    id: 'THEME_CHRISTMAS',
    title: 'Christmas',
    sinhalaTitle: 'නත්තල් තරු ගමන',
    tamilTitle: 'கிறிஸ்துமஸ்',
    icon: 'assets/images/background/christmas_cover.png',
    background: 'assets/images/covers_and_bgs/christmas_map_bg.png',
    description: 'සෙල්ලම් කරමින් නත්තල් සතුට ඉගෙන ගනිමු',
    englishDescription: "Let's play and learn the joy of Christmas.",
    tamilDescription: 'விளையாடி கிறிஸ்துமஸ் மகிழ்ச்சியைக் கற்றுக்கொள்வோம்.',
    activities: [
      ThemeActivity(
        id: 'christmas_counting',
        title: 'තෑගි ගණන් කරමු',
        description: 'තෑගි එකින් එක ඔබලා ගණන් කරමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'තෑගි එකින් එක ඔබලා ගණන් කරමු.',
        gameData: {
          'english': {
            'title': 'Count the Gifts',
            'description': 'Press and count the gifts one by one',
            'voicePrompt': 'Let\'s press and count the gifts one by one.',
          },
          'tamil': {
            'title': 'பரிசுகளை எண்ணுவோம்',
            'description': 'பரிசுகளை ஒவ்வொன்றாக அழுத்தி எண்ணுவோம்',
            'voicePrompt': 'பரிசுகளை ஒவ்வொன்றாக அழுத்தி எண்ணுவோம்.',
          },
        },
      ),
      ThemeActivity(
        id: 'christmas_sorting',
        title: 'නත්තල් ගස සැරසමු',
        description: 'නත්තල් සැරසිලි හරි තැනට අදින්න',
        gameType: ThemeGameType.custom,
        voicePrompt: 'නත්තල් සැරසිලි හරි තැනට අදින්න.',
        gameData: {
          'english': {
            'title': 'Decorate the Christmas Tree',
            'description': 'Drag the Christmas decorations to the correct place',
            'voicePrompt': 'Drag the Christmas decorations to the correct place.',
          },
          'tamil': {
            'title': 'கிறிஸ்துமஸ் மரத்தை அலங்கரிப்போம்',
            'description': 'கிறிஸ்துமஸ் அலங்காரங்களைச் சரியான இடத்தில் இழுத்து வைக்கவும்',
            'voicePrompt': 'கிறிஸ்துமஸ் அலங்காரங்களைச் சரியான இடத்தில் இழுத்து வையுங்கள்.',
          },
        },
      ),

      ThemeActivity(
        id: 'christmas_finding',
        title: 'හැංගිලා තියෙන තෑගි හොයමු',
        description: 'නත්තල් කාමරයේ හැංගිලා තියෙන දේවල් හොයාගන්න',
        gameType: ThemeGameType.custom,
        voicePrompt: 'නත්තල් කාමරයේ හැංගිලා තියෙන දේවල් හොයාගන්න.',
        gameData: {
          'english': {
            'title': 'Find Hidden Gifts',
            'description': 'Find hidden gifts in the Christmas room',
            'voicePrompt': 'Find the hidden objects in the Christmas room.',
          },
          'tamil': {
            'title': 'மறைந்துள்ள பரிசுகளைத் தேடுவோம்',
            'description': 'கிறிஸ்துமஸ் அறையில் மறைந்துள்ள பரிசுகளைக் கண்டறியவும்',
            'voicePrompt': 'கிறிஸ்துமஸ் அறையில் மறைந்துள்ள பொருட்களைக் கண்டறியுங்கள்.',
          },
        },
      ),
      ThemeActivity(
        id: 'christmas_drawing',
        title: 'මගේ නත්තල් ගස පාට කරමු',
        description: 'ඔයා කැමති පාටෙන් නත්තල් ගස ලස්සන කරමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'ඔයා කැමති පාටෙන් නත්තල් ගස ලස්සන කරමු.',
        gameData: {
          'english': {
            'title': 'Color My Christmas Tree',
            'description': 'Color the Christmas tree beautifully',
            'voicePrompt': 'Let\'s color the Christmas tree beautifully with your favorite colors.',
          },
          'tamil': {
            'title': 'எனது கிறிஸ்துமஸ் மரத்திற்கு வண்ணம் தீட்டுங்கள்',
            'description': 'கிறிஸ்துமஸ் மரத்தை அழகாக வண்ணம் தீட்டுங்கள்',
            'voicePrompt': 'உங்களுக்குப் பிடித்த வண்ணங்களால் கிறிஸ்துமஸ் மரத்திற்கு அழகாக வண்ணம் தீட்டுவோம்.',
          },
        },
      ),
      ThemeActivity(
        id: 'christmas_pattern',
        title: 'රටාව සම්පූර්ණ කරමු',
        description: 'රටාව බලලා හිස් තැන පුරවන්න',
        gameType: ThemeGameType.custom,
        voicePrompt: 'රටාව බලලා හිස් තැන පුරවන්න.',
        gameData: {
          'english': {
            'title': 'Complete the Pattern',
            'description': 'Look at the pattern and fill in the blank space',
            'voicePrompt': 'Look at the pattern and fill in the blank space.',
          },
          'tamil': {
            'title': 'வடிவத்தை நிறைவு செய்க',
            'description': 'வடிவத்தைப் பார்த்து வெற்று இடத்தை நிரப்பவும்',
            'voicePrompt': 'வடிவத்தைப் பார்த்து வெற்று இடத்தை நிரப்புங்கள்.',
          },
        },
      ),
      ThemeActivity(
        id: 'christmas_shadow',
        title: 'සෙවණැල්ල ගැළපෙමු',
        description: 'පින්තූරයට ගැළපෙන සෙවණැල්ල තෝරන්න',
        gameType: ThemeGameType.custom,
        voicePrompt: 'පින්තූරයට ගැළපෙන සෙවණැල්ල තෝරන්න.',
        gameData: {
          'english': {
            'title': 'Match the Shadow',
            'description': 'Choose the matching shadow for the image',
            'voicePrompt': 'Choose the matching shadow for the image.',
          },
          'tamil': {
            'title': 'நிழலைப் பொருத்துக',
            'description': 'படத்திற்குப் பொருத்தமான நிழலைத் தேர்ந்தெடுக்கவும்',
            'voicePrompt': 'படத்திற்குப் பொருத்தமான நிழலைத் தேர்ந்தெடுக்கவும்.',
          },
        },
      ),
      ThemeActivity(
        id: 'christmas_memory',
        title: 'මතක කාඩ් සෙල්ලම',
        description: 'එක වගේ කාඩ් දෙක හොයමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'එක වගේ කාඩ් දෙක හොයමු.',
        gameData: {
          'english': {
            'title': 'Memory Card Game',
            'description': 'Find matching pairs of Christmas cards',
            'voicePrompt': 'Let\'s find the pair of identical cards.',
          },
          'tamil': {
            'title': 'நினைவாற்றல் விளையாட்டு',
            'description': 'கிறிஸ்துமஸ் அட்டைகளின் பொருந்தும் ஜோடிகளைக் கண்டறியவும்',
            'voicePrompt': 'ஒரே மாதிரியான இரண்டு அட்டைகளைக் கண்டுபிடிப்போம்.',
          },
        },
      ),
      ThemeActivity(
        id: 'christmas_size',
        title: 'කුඩා සිට ලොකු දක්වා',
        description: 'කුඩා එකෙන් ලොකු එකට පිළිවෙළට දාමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'කුඩා එකෙන් ලොකු එකට පිළිවෙළට දාමු.',
        gameData: {
          'english': {
            'title': 'Small to Large',
            'description': 'Arrange them in order from smallest to largest',
            'voicePrompt': 'Let\'s arrange them in order from smallest to largest.',
          },
          'tamil': {
            'title': 'சிறியது முதல் பெரியது வரை',
            'description': 'அவற்றைச் சிறியது முதல் பெரியது வரை வரிசைப்படுத்துங்கள்',
            'voicePrompt': 'அவற்றைச் சிறியது முதல் பெரியது வரை வரிசைப்படுத்துவோம்.',
          },
        },
      ),
    ],
  ),
  ThemeModule(
    id: 'THEME_DEEPAWALI',
    title: 'Deepawali',
    sinhalaTitle: 'දීපාවලි',
    tamilTitle: 'தீபாவளி',
    icon: 'assets/images/background/deepavali_cover.png',
    background: 'assets/images/covers_and_bgs/deepawali_map_bg.png',
    description: 'දීපාවලි සතුටින් ඉගෙන ගනිමු.',
    englishDescription: "Let's learn about Deepawali with joy.",
    tamilDescription: 'தீபாவளியை மகிழ்ச்சியோடு கற்றுக்கொள்வோம்.',
    activities: [
      ThemeActivity(
        id: 'deepawali_counting_diya',
        title: 'පහන් ගණන් කරමු',
        description: 'පහන් එකින් එක ඔබලා ගණන් කරමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'පහන් එකින් එක ඔබලා ගණන් කරමු.',
        gameData: {
          'english': {
            'title': 'Count the Diya Lamps',
            'description': 'Press and count the lamps one by one',
            'voicePrompt': 'Let\'s press and count the lamps one by one.',
          },
          'tamil': {
            'title': 'விளக்குகளை எண்ணுவோம்',
            'description': 'விளக்குகளை ஒவ்வொன்றாக அழுத்தி எண்ணுவோம்',
            'voicePrompt': 'விளக்குகளை ஒவ்வொன்றாக அழுத்தி எண்ணுவோம்.',
          },
        },
      ),


      ThemeActivity(
        id: 'deepawali_rangoli_color',
        title: 'රංගෝලි පාට ගැළපෙමු',
        description: 'ගැළපෙන පාට තෝරන්න',
        gameType: ThemeGameType.custom,
        voicePrompt: 'ගැළපෙන පාට තෝරන්න.',
        gameData: {
          'english': {
            'title': 'Match Rangoli Colors',
            'description': 'Choose the matching color',
            'voicePrompt': 'Choose the matching color.',
          },
          'tamil': {
            'title': 'கோலத்தின் வண்ணங்களைப் பொருத்துக',
            'description': 'பொருத்தமான வண்ணத்தைத் தேர்ந்தெடுக்கவும்',
            'voicePrompt': 'பொருத்தமான வண்ணத்தைத் தேர்ந்தெடுக்கவும்.',
          },
        },
      ),
      ThemeActivity(
        id: 'deepawali_sweet_tray',
        title: 'රසකැවිලි තැටිය සකස් කරමු',
        description: 'රසකැවිලි තැටියට අදින්න',
        gameType: ThemeGameType.custom,
        voicePrompt: 'රසකැවිලි තැටියට අදින්න.',
        gameData: {
          'english': {
            'title': 'Prepare the Sweet Tray',
            'description': 'Drag the sweets to the tray',
            'voicePrompt': 'Drag the sweets to the tray.',
          },
          'tamil': {
            'title': 'பலகாரத் தட்டைத் தயார் செய்வோம்',
            'description': 'பலகாரங்களைத் தட்டிற்குள் இழுக்கவும்',
            'voicePrompt': 'பலகாரங்களைத் தட்டிற்குள் இழுத்து வையுங்கள்.',
          },
        },
      ),

      ThemeActivity(
        id: 'deepawali_finding_diya',
        title: 'හැංගිලා තියෙන පහන් හොයමු',
        description: 'හැංගිලා තියෙන දේවල් හොයාගන්න',
        gameType: ThemeGameType.custom,
        voicePrompt: 'හැංගිලා තියෙන දේවල් හොයාගන්න.',
        gameData: {
          'english': {
            'title': 'Find Hidden Lamps',
            'description': 'Find the hidden objects',
            'voicePrompt': 'Find the hidden objects.',
          },
          'tamil': {
            'title': 'மறைந்துள்ள விளக்குகளைத் தேடுவோம்',
            'description': 'மறைந்துள்ள பொருட்களைக் கண்டறியவும்',
            'voicePrompt': 'மறைந்துள்ள பொருட்களைக் கண்டறியுங்கள்.',
          },
        },
      ),
      ThemeActivity(
        id: 'deepawali_finding_star',
        title: 'හැංගිලා තියෙන තරු හොයමු',
        description: 'හැංගිලා තියෙන තරු හොයාගන්න',
        gameType: ThemeGameType.custom,
        voicePrompt: 'හැංගිලා තියෙන තරු හොයාගන්න.',
        gameData: {
          'english': {
            'title': 'Find Hidden Stars',
            'description': 'Find the hidden stars',
            'voicePrompt': 'Find the hidden stars.',
          },
          'tamil': {
            'title': 'மறைந்துள்ள நட்சத்திரங்களைத் தேடுவோம்',
            'description': 'மறைந்துள்ள நட்சத்திரங்களைக் கண்டறியவும்',
            'voicePrompt': 'மறைந்துள்ள நட்சத்திரங்களைக் கண்டறியுங்கள்.',
          },
        },
      ),
      ThemeActivity(
        id: 'deepawali_pattern',
        title: 'රටාව සම්පූර්ණ කරමු',
        description: 'රටාව බලලා හිස් තැන පුරවන්න',
        gameType: ThemeGameType.custom,
        voicePrompt: 'රටාව බලලා හිස් තැන පුරවන්න.',
        gameData: {
          'english': {
            'title': 'Complete the Pattern',
            'description': 'Look at the pattern and fill in the blank space',
            'voicePrompt': 'Look at the pattern and fill in the blank space.',
          },
          'tamil': {
            'title': 'வடிவத்தை நிறைவு செய்க',
            'description': 'வடிவத்தைப் பார்த்து வெற்று இடத்தை நிரப்பவும்',
            'voicePrompt': 'வடிவத்தைப் பார்த்து வெற்று இடத்தை நிரப்புங்கள்.',
          },
        },
      ),
      ThemeActivity(
        id: 'deepawali_shadow',
        title: 'සෙවණැල්ල ගැළපෙමු',
        description: 'පින්තූරයට ගැළපෙන සෙවණැල්ල තෝරන්න',
        gameType: ThemeGameType.custom,
        voicePrompt: 'පින්තූරයට ගැළපෙන සෙවණැල්ල තෝරන්න.',
        gameData: {
          'english': {
            'title': 'Match the Shadow',
            'description': 'Choose the matching shadow for the image',
            'voicePrompt': 'Choose the matching shadow for the image.',
          },
          'tamil': {
            'title': 'நிழலைப் பொருத்துக',
            'description': 'படத்திற்குப் பொருத்தமான நிழலைத் தேர்ந்தெடுக்கவும்',
            'voicePrompt': 'படத்திற்குப் பொருத்தமான நிழலைத் தேர்ந்தெடுக்கவும்.',
          },
        },
      ),
      ThemeActivity(
        id: 'deepawali_memory',
        title: 'මතක කාඩ් සෙල්ලම',
        description: 'එක වගේ කාඩ් දෙක හොයමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'එක වගේ කාඩ් දෙක හොයමු.',
        gameData: {
          'english': {
            'title': 'Memory Card Game',
            'description': 'Find matching pairs of Deepawali cards',
            'voicePrompt': 'Let\'s find the pair of identical cards.',
          },
          'tamil': {
            'title': 'நினைவாற்றல் விளையாட்டு',
            'description': 'தீபாவளி அட்டைகளின் பொருந்தும் ஜோடிகளைக் கண்டறியவும்',
            'voicePrompt': 'ஒரே மாதிரியான இரண்டு அட்டைகளைக் கண்டுபிடிப்போம்.',
          },
        },
      ),
      ThemeActivity(
        id: 'deepawali_size',
        title: 'කුඩා සිට ලොකු දක්වා',
        description: 'කුඩා එකෙන් ලොකු එකට පිළිවෙළට දාමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'කුඩා එකෙන් ලොකු එකට පිළිවෙළට දාමු.',
        gameData: {
          'english': {
            'title': 'Small to Large',
            'description': 'Arrange them in order from smallest to largest',
            'voicePrompt': 'Let\'s arrange them in order from smallest to largest.',
          },
          'tamil': {
            'title': 'சிறியது முதல் பெரியது வரை',
            'description': 'அவற்றைச் சிறியது முதல் பெரியது வரை வரிசைப்படுத்துங்கள்',
            'voicePrompt': 'அவற்றைச் சிறியது முதல் பெரியது வரை வரிசைப்படுத்துவோம்.',
          },
        },
      ),
      ThemeActivity(
        id: 'deepawali_drawing_rangoli',
        title: 'මගේ රංගෝලිය පාට කරමු',
        description: 'ඔයා කැමති පාටෙන් රංගෝලිය ලස්සන කරමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'ඔයා කැමති පාටෙන් රංගෝලිය ලස්සන කරමු.',
        gameData: {
          'english': {
            'title': 'Color My Rangoli',
            'description': 'Color the Rangoli beautifully',
            'voicePrompt': 'Let\'s color the Rangoli beautifully with your favorite colors.',
          },
          'tamil': {
            'title': 'எனது கோலத்திற்கு வண்ணம் தீட்டுங்கள்',
            'description': 'கோலத்தை அழகாக வண்ணம் தீட்டுங்கள்',
            'voicePrompt': 'உங்களுக்குப் பிடித்த வண்ணங்களால் கோலத்திற்கு அழகாக வண்ணம் தீட்டுவோம்.',
          },
        },
      ),
      ThemeActivity(
        id: 'deepawali_decorate_diya',
        title: 'මගේ පහන සැරසමු',
        description: 'ඔයා කැමති විදිහට පහන ලස්සන කරමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'ඔයා කැමති විදිහට පහන ලස්සන කරමු.',
        gameData: {
          'english': {
            'title': 'Decorate My Diya Lamp',
            'description': 'Decorate the lamp the way you like',
            'voicePrompt': 'Let\'s decorate the lamp the way you like.',
          },
          'tamil': {
            'title': 'எனது விளக்கை அலங்கரிப்போம்',
            'description': 'விளக்கை உங்களுக்குப் பிடித்தவாறு அலங்கரிக்கவும்',
            'voicePrompt': 'விளக்கை உங்களுக்குப் பிடித்தவாறு அலங்கரிப்போம்.',
          },
        },
      ),
      ThemeActivity(
        id: 'deepawali_sharing',
        title: 'සතුට බෙදා දෙමු',
        description: 'සතුටින් තෑගි බෙදා දෙමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'සතුටින් තෑගි බෙදා දෙමු.',
        gameData: {
          'english': {
            'title': 'Share Happiness',
            'description': 'Share gifts with joy',
            'voicePrompt': 'Let\'s share gifts with joy.',
          },
          'tamil': {
            'title': 'மகிழ்ச்சியைப் பகிர்வோம்',
            'description': 'பரிசுகளை மகிழ்ச்சியோடு பகிர்ந்து கொள்ளுங்கள்',
            'voicePrompt': 'பரிசுகளை மகிழ்ச்சியோடு பகிர்ந்து கொள்வோம்.',
          },
        },
      ),
    ],
  ),
];
