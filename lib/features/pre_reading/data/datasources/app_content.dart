import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/features/pre_reading/domain/entities/app_models.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/constants/assets.dart';

// const bothLevels = {AgeLevel.nursery, AgeLevel.schoolReadiness};
// const nurseryOnly = {AgeLevel.nursery};
// const readinessOnly = {AgeLevel.schoolReadiness};

// class AppContent {
//   // Only real files from assets/images are referenced. No generated images are used.
//   // Labels, image paths and sound paths were remapped so the child sees a picture that matches the sound/activity.
//   static final soundItems = <SoundItem>[
//     // Animals
//     SoundItem(id: 'dog', labelSi: 'බල්ලා', imageAsset: ImgAssets.animalsDog, audioAsset: AudioAssets.dogBark, category: 'animals'),
//     SoundItem(id: 'cat', labelSi: 'බළලා', imageAsset: ImgAssets.animalsCat, audioAsset: AudioAssets.catMeow, category: 'animals'),
//     SoundItem(id: 'cow', labelSi: 'ගවයා', imageAsset: ImgAssets.animalsCow, audioAsset: AudioAssets.cowMoo, category: 'animals'),
//     SoundItem(id: 'bird', labelSi: 'කුරුල්ලා', imageAsset: ImgAssets.animalsBird, audioAsset: AudioAssets.birdChirp, category: 'animals'),
//     SoundItem(id: 'crow', labelSi: 'කාක්කා', imageAsset: ImgAssets.animalsParrot, audioAsset: AudioAssets.crowCaw, category: 'animals'),
//     SoundItem(id: 'lion', labelSi: 'සිංහයා', imageAsset: ImgAssets.animalsLion, audioAsset: AudioAssets.lionRoar, category: 'animals'),
//     SoundItem(id: 'duck', labelSi: 'තාරාවා', imageAsset: ImgAssets.animalsDuck, audioAsset: AudioAssets.duckQuack, category: 'animals'),

//     // Vehicles
//     SoundItem(id: 'bus', labelSi: 'බස් රථය', imageAsset: ImgAssets.vehiclesBus, audioAsset: AudioAssets.bus, category: 'vehicles'),
//     SoundItem(id: 'train', labelSi: 'දුම්රිය', imageAsset: ImgAssets.vehiclesTrain, audioAsset: AudioAssets.train, category: 'vehicles'),
//     SoundItem(id: 'car', labelSi: 'මෝටර් රථය', imageAsset: ImgAssets.vehiclesCar, audioAsset: AudioAssets.car, category: 'vehicles'),
//     SoundItem(id: 'three_wheeler', labelSi: 'ත්‍රීරෝද රථය', imageAsset: ImgAssets.vehiclesThreeWheeler, audioAsset: AudioAssets.threeWheeler, category: 'vehicles'),
//     SoundItem(id: 'airplane', labelSi: 'ගුවන් යානය', imageAsset: ImgAssets.vehiclesAirplane, audioAsset: AudioAssets.airplane, category: 'vehicles'),
//     SoundItem(id: 'boat', labelSi: 'බෝට්ටුව', imageAsset: ImgAssets.vehiclesBoat, audioAsset: AudioAssets.boat, category: 'vehicles'),

//     // Nature. These use the closest existing natural/sound images in assets/images.
//     SoundItem(id: 'rain', labelSi: 'වැස්ස', imageAsset: ImgAssets.soundRainSound, audioAsset: AudioAssets.rain, category: 'nature'),
//     SoundItem(id: 'thunder', labelSi: 'ගිගුරුම', imageAsset: ImgAssets.soundThunderSound, audioAsset: AudioAssets.thunder, category: 'nature'),
//     SoundItem(id: 'water', labelSi: 'වතුර බිංදු', imageAsset: ImgAssets.soundWaterDropsSound, audioAsset: AudioAssets.waterDrops, category: 'nature'),
//     SoundItem(id: 'wind', labelSi: 'සුළඟ', imageAsset: ImgAssets.soundWindSound, audioAsset: AudioAssets.wind, category: 'nature'),
//     SoundItem(id: 'waves', labelSi: 'ජල රළ', imageAsset: ImgAssets.soundSeaSound, audioAsset: AudioAssets.seaWaves, category: 'nature'),

//     // Home sounds. Mismatching labels were changed to match the existing sound-icon pictures.
//     SoundItem(id: 'knock', labelSi: 'දොර තට්ටුව', imageAsset: ImgAssets.soundKnockTheDoorSound, audioAsset: AudioAssets.doorKnock, category: 'home'),
//     SoundItem(id: 'page', labelSi: 'පිටුව හැරවීම', imageAsset: ImgAssets.soundPageTurningSound, audioAsset: AudioAssets.pageTurn, category: 'home'),
//     SoundItem(id: 'bottle_tap', labelSi: 'බෝතලය තට්ටු කිරීම', imageAsset: ImgAssets.soundBottleTapSound, audioAsset: AudioAssets.tap, category: 'home'),
//     SoundItem(id: 'table_tap', labelSi: 'මේසය තට්ටු කිරීම', imageAsset: ImgAssets.soundTableTapSound, audioAsset: AudioAssets.tap, category: 'home'),
//     SoundItem(id: 'box_tap', labelSi: 'පෙට්ටිය තට්ටු කිරීම', imageAsset: ImgAssets.soundBoxTapSound, audioAsset: AudioAssets.tap, category: 'home'),

//     // Rhythm and loud/soft
//     SoundItem(id: 'bell', labelSi: 'සීනුව', imageAsset: ImgAssets.soundBellSound, audioAsset: AudioAssets.bell, category: 'loud_soft'),
//     SoundItem(id: 'temple_bell', labelSi: 'පන්සල් සීනුව', imageAsset: ImgAssets.soundTempleBellSound, audioAsset: AudioAssets.templeBell, category: 'loud_soft'),
//     SoundItem(id: 'alarm', labelSi: 'අලාම් හඬ', imageAsset: ImgAssets.soundAlarmSound, audioAsset: AudioAssets.alarm, category: 'loud_soft'),
//     SoundItem(id: 'clap', labelSi: 'අත් ගැසීම', imageAsset: ImgAssets.soundClapSound, audioAsset: AudioAssets.clap, category: 'rhythm'),
//     SoundItem(id: 'tap', labelSi: 'තට්ටු කිරීම', imageAsset: ImgAssets.soundTableTapSound, audioAsset: AudioAssets.tap, category: 'rhythm'),
//     SoundItem(id: 'drum', labelSi: 'බෙර හඬ', imageAsset: ImgAssets.soundBoxTapSound, audioAsset: AudioAssets.drum, category: 'rhythm'),
//   ];

//   static List<SoundItem> get animalSounds => soundItems.where((e) => e.category == 'animals').toList();
//   static List<SoundItem> get vehicleSounds => soundItems.where((e) => e.category == 'vehicles').toList();
//   static List<SoundItem> get natureSounds => soundItems.where((e) => e.category == 'nature').toList();
//   static List<SoundItem> get homeSounds => soundItems.where((e) => e.category == 'home').toList();
//   static List<SoundItem> get instrumentSounds => const [
//         SoundItem(id: 'clap', labelSi: 'අත් ගැසීම', imageAsset: ImgAssets.soundClapSound, audioAsset: AudioAssets.clap, category: 'rhythm'),
//         SoundItem(id: 'tap', labelSi: 'තට්ටු හඬ', imageAsset: ImgAssets.soundTableTapSound, audioAsset: AudioAssets.tap, category: 'rhythm'),
//         SoundItem(id: 'drum', labelSi: 'බෙර හඬ', imageAsset: ImgAssets.instrumentsDrum, audioAsset: AudioAssets.drum, category: 'rhythm'),
//         SoundItem(id: 'bell', labelSi: 'සීනු හඬ', imageAsset: ImgAssets.soundBellSound, audioAsset: AudioAssets.bell, category: 'rhythm'),
//       ];
//   static List<SoundItem> get simpleSoundItems => [
//         soundItems.firstWhere((e) => e.id == 'dog'),
//         soundItems.firstWhere((e) => e.id == 'cat'),
//         soundItems.firstWhere((e) => e.id == 'cow'),
//         soundItems.firstWhere((e) => e.id == 'bird'),
//         soundItems.firstWhere((e) => e.id == 'bus'),
//         soundItems.firstWhere((e) => e.id == 'train'),
//         soundItems.firstWhere((e) => e.id == 'car'),
//         soundItems.firstWhere((e) => e.id == 'rain'),
//         soundItems.firstWhere((e) => e.id == 'bell'),
//         soundItems.firstWhere((e) => e.id == 'knock'),
//         soundItems.firstWhere((e) => e.id == 'page'),
//       ];

//   static final pictureItems = <PictureItem>[
//     ...soundItems.map((s) => PictureItem(id: s.id, labelSi: s.labelSi, imageAsset: s.imageAsset, category: s.category)),
//     PictureItem(id: 'apple', labelSi: 'ඇපල්', imageAsset: ImgAssets.fruitsApple, category: 'fruits'),
//     PictureItem(id: 'mango', labelSi: 'අඹ', imageAsset: ImgAssets.fruitsMango, category: 'fruits'),
//     PictureItem(id: 'banana', labelSi: 'කෙසෙල්', imageAsset: ImgAssets.fruitsBanana, category: 'fruits'),
//     PictureItem(id: 'orange', labelSi: 'දොඩම්', imageAsset: ImgAssets.fruitsOrange, category: 'fruits'),
//     PictureItem(id: 'watermelon', labelSi: 'කොමඩු', imageAsset: ImgAssets.fruitsWatermelon, category: 'fruits'),
//     PictureItem(id: 'avocado', labelSi: 'අවකාඩෝ', imageAsset: ImgAssets.fruitsAvocado, category: 'fruits'),
//     PictureItem(id: 'mother', labelSi: 'අම්මා', imageAsset: ImgAssets.familyMother, category: 'family'),
//     PictureItem(id: 'father', labelSi: 'තාත්තා', imageAsset: ImgAssets.familyFather, category: 'family'),
//     PictureItem(id: 'sister', labelSi: 'අක්කා', imageAsset: ImgAssets.familySister, category: 'family'),
//     PictureItem(id: 'brother', labelSi: 'අයියා', imageAsset: ImgAssets.familyBrother, category: 'family'),
//     PictureItem(id: 'grandmother', labelSi: 'ආච්චි', imageAsset: ImgAssets.familyGrandmother, category: 'family'),
//     PictureItem(id: 'grandfather', labelSi: 'සීයා', imageAsset: ImgAssets.familyGrandfather, category: 'family'),
//     PictureItem(id: 'younger_sister', labelSi: 'නංගි', imageAsset: ImgAssets.familyYoungerSister, category: 'family'),
//     PictureItem(id: 'younger_brother', labelSi: 'මල්ලි', imageAsset: ImgAssets.familyYoungerBrother, category: 'family'),
//     PictureItem(id: 'panda', labelSi: 'පැන්ඩා', imageAsset: ImgAssets.animalsPanda, category: 'animals'),
//     PictureItem(id: 'bunny', labelSi: 'හාවා', imageAsset: ImgAssets.animalsBunny, category: 'animals'),
//     PictureItem(id: 'butterfly', labelSi: 'සමනලයා', imageAsset: ImgAssets.animalsButterfly, category: 'animals'),
//     PictureItem(id: 'fish', labelSi: 'මාළුවා', imageAsset: ImgAssets.animalsFish, category: 'animals'),
//     PictureItem(id: 'elephant', labelSi: 'අලියා', imageAsset: ImgAssets.animalsElephant, category: 'animals'),
//     PictureItem(id: 'monkey', labelSi: 'වඳුරා', imageAsset: ImgAssets.animalsMonkey, category: 'animals'),
//     PictureItem(id: 'frog', labelSi: 'ගෙම්බා', imageAsset: ImgAssets.animalsFrog, category: 'animals'),
//     PictureItem(id: 'tiger', labelSi: 'කොටියා', imageAsset: ImgAssets.animalsTiger, category: 'animals'),
//     PictureItem(id: 'bat', labelSi: 'වවුලා', imageAsset: ImgAssets.animalsBat, category: 'animals'),
//     PictureItem(id: 'giraffe', labelSi: 'ජිරාෆ්', imageAsset: ImgAssets.animalsGiraffe, category: 'animals'),
//     PictureItem(id: 'hedgehog', labelSi: 'හෙජ්හොග්', imageAsset: ImgAssets.animalsHedgehog, category: 'animals'),
//     PictureItem(id: 'squirrel', labelSi: 'ලේනා', imageAsset: ImgAssets.animalsSquirrel, category: 'animals'),
//     PictureItem(id: 'dozer', labelSi: 'ඩෝසර් රථය', imageAsset: ImgAssets.vehiclesDozer, category: 'vehicles'),
//     PictureItem(id: 'motorcycle', labelSi: 'මෝටර් සයිකලය', imageAsset: ImgAssets.vehiclesMotorcycle, category: 'vehicles'),
//     PictureItem(id: 'book', labelSi: 'පොත', imageAsset: ImgAssets.screensBookExploration, category: 'book'),
//     PictureItem(id: 'book_page', labelSi: 'පොතේ පිටුව', imageAsset: ImgAssets.soundPageTurningSound, category: 'book'),
//     PictureItem(id: 'flower', labelSi: 'මල', imageAsset: ImgAssets.backgroundFunction7Background, category: 'nature_picture'),
//     PictureItem(id: 'round_shape', labelSi: 'රවුම', imageAsset: ImgAssets.soundAlarmSound, category: 'shape'),
//     PictureItem(id: 'bell_symbol', labelSi: 'සීනු ලකුණ', imageAsset: ImgAssets.soundBellSound, category: 'symbol'),
//   ];

//   static final letters = <LetterItem>[
//     LetterItem(letter: 'අ', nameSi: 'අයන්න', imageAsset: ImgAssets.sinhalaLettersLetterAYanna, pictureWordSi: 'අඹ', pictureAsset: ImgAssets.fruitsMango),
//     LetterItem(letter: 'ම', nameSi: 'මයන්න', imageAsset: ImgAssets.sinhalaLettersLetterMaYanna, pictureWordSi: 'මල', pictureAsset: ImgAssets.backgroundFunction7Background),
//     LetterItem(letter: 'ග', nameSi: 'ගයන්න', imageAsset: ImgAssets.sinhalaLettersLetterGaYanna, pictureWordSi: 'ගවයා', pictureAsset: ImgAssets.animalsCow),
//     LetterItem(letter: 'ට', nameSi: 'ටයන්න', imageAsset: ImgAssets.sinhalaLettersLetterTaYanna, pictureWordSi: 'ටැප් හඬ', pictureAsset: ImgAssets.soundTableTapSound),
//     LetterItem(letter: 'ර', nameSi: 'රයන්න', imageAsset: ImgAssets.sinhalaLettersLetterRaYanna, pictureWordSi: 'රථය', pictureAsset: ImgAssets.vehiclesCar),
//   ];

//   // The uploaded assets have 3 story folders with 3 pictures each; each set uses only that folder.
//   static final stories = <StorySet>[
//     StorySet(
//       id: 'story_01',
//       titleSi: 'උදෑසන පුරුදු',
//       cards: const [
//         StoryCard(order: 1, captionSi: 'ළමයා උදේ නැගිට්ටා', imageAsset: ImgAssets.storiesStory0101),
//         StoryCard(order: 2, captionSi: 'ළමයා දත් මැද්දා', imageAsset: ImgAssets.storiesStory0102),
//         StoryCard(order: 3, captionSi: 'ළමයා උදෑසන ආහාර කෑවා', imageAsset: ImgAssets.storiesStory0103),
//       ],
//       narrationSi: 'මුලින් ළමයා උදේ නැගිට්ටා. ඊළඟට දත් මැද්දා. අවසානයේ උදෑසන ආහාර කෑවා.',
//       skills: ['daily routine vocabulary', 'beginning-middle-end', 'spoken narration'],
//     ),
//     StorySet(
//       id: 'story_02',
//       titleSi: 'වැස්ස දවස',
//       cards: const [
//         StoryCard(order: 1, captionSi: 'වලාකුළු ඇවිත් වැස්ස පටන් ගත්තා', imageAsset: ImgAssets.storiesStory0201),
//         StoryCard(order: 2, captionSi: 'ළමයා කුඩය ගත්තා', imageAsset: ImgAssets.storiesStory0202),
//         StoryCard(order: 3, captionSi: 'ළමයා සුරක්ෂිතව ගියා', imageAsset: ImgAssets.storiesStory0203),
//       ],
//       narrationSi: 'මුලින් වලාකුළු ආවා. ඊළඟට ළමයා කුඩය ගත්තා. අවසානයේ ළමයා සුරක්ෂිතව ගියා.',
//       skills: ['weather vocabulary', 'prediction', 'story order'],
//     ),
//     StorySet(
//       id: 'story_03',
//       titleSi: 'මලක් වවමු',
//       cards: const [
//         StoryCard(order: 1, captionSi: 'බීජය පසට දැම්මා', imageAsset: ImgAssets.storiesStory0301),
//         StoryCard(order: 2, captionSi: 'වතුර දැම්මා', imageAsset: ImgAssets.storiesStory0302),
//         StoryCard(order: 3, captionSi: 'මලක් පිපුණා', imageAsset: ImgAssets.storiesStory0303),
//       ],
//       narrationSi: 'මුලින් බීජය පසට දැම්මා. ඊළඟට වතුර දැම්මා. අවසානයේ ලස්සන මලක් පිපුණා.',
//       skills: ['cause and effect', 'nature vocabulary', 'story order'],
//     ),
//   ];

//   static final modules = <LearningModule>[
//     _module(
//       id: 'listen_sounds', number: 1, title: 'හඬ අහලා රූපය', meaning: 'Listen and Match Pictures',
//       purpose: 'දරුවා හඬ අසා ඒ හඬට ගැළපෙන රූපය තෝරමින් listening, attention සහ sound-picture association වර්ධනය කරයි.',
//       background: ImgAssets.backgroundFunction1Background, hero: ImgAssets.screensListenToSounds, icon: Icons.hearing_rounded, color: const Color(0xFFFF8A65),
//       skills: ['Environmental sound recognition', 'Sound-picture matching', 'Focused listening', 'Sound memory'],
//       prompts: ['හඬ අහලා රූපය තෝරමු.', 'හොඳට අහමු.', 'ගැළපෙන රූපය තට්ටු කරමු.'],
//       parent: 'ගෙදරදී safe sounds අසා ඒ හඬට ගැළපෙන වස්තුව pointing කරන්න.',
//       activities: [
//         _act('sound_animal', 'සත්ව හඬ', 'සත්ව හඬ අසා රූපය තෝරමු.', ActivityKind.listen, bothLevels, 'Environmental sound recognition'),
//         _act('sound_vehicle', 'වාහන හඬ', 'වාහන හඬ අසා රූපය තෝරමු.', ActivityKind.listen, bothLevels, 'Environmental sound recognition'),
//         _act('sound_nature', 'ස්වභාවික හඬ', 'ස්වභාවික හඬ අසා රූපය තෝරමු.', ActivityKind.listen, bothLevels, 'Focused listening'),
//         _act('sound_home', 'ගෙදර හඬ', 'ගෙදර හඬ අසා රූපය තෝරමු.', ActivityKind.listen, bothLevels, 'Vocabulary through sound'),
//         // _act('sp_tap_picture', 'හඬට රූපය', 'හඬ අසා ගැළපෙන රූපය තට්ටු කරන්න.', ActivityKind.soundPicture, bothLevels, 'Sound-picture association'),
//         // _act('sp_bubble', 'හඬට රූපය', 'හඬ අසා ගැළපෙන රූපය තෝරමු.', ActivityKind.soundPicture, bothLevels, 'Auditory-visual association'),
//         // _act('sp_two_choice', 'රූප දෙක', 'හඬ අසා රූප දෙකෙන් හරි එක තෝරමු.', ActivityKind.soundPicture, nurseryOnly, 'Decision making'),
//         _act('sp_four_choice', 'රූප හතර', 'හඬ අසා රූප හතර අතරින් හරි එක තෝරමු.', ActivityKind.soundPicture, readinessOnly, 'Listening comprehension'),
//         _act('sp_hidden_sound', 'සැඟවුණු හඬ', 'හඬ කරන රූපය හොයමු.', ActivityKind.soundPicture, readinessOnly, 'Picture recognition'),
//       ],
//     ),
//     _module(
//       id: 'rhythm_awareness', number: 2, title: 'තාලය හඳුනමු', meaning: 'Rhythm Awareness',
//       purpose: 'අත් ගසීම, තට්ටු කිරීම සහ කෙටි pattern මගින් phonological awareness සඳහා පදනම ගොඩනගයි.',
//       background: ImgAssets.backgroundFunction3Background, hero: ImgAssets.screensRhythmAwareness, icon: Icons.music_note_rounded, color: const Color(0xFFFFB74D),
//       skills: ['Rhythm awareness', 'Auditory memory', 'Listening sequence', 'Motor coordination'],
//       prompts: ['තාලයට අත් ගහමු.', 'මම කරන තාලය අහන්න.', 'දැන් ඔයා තට්ටු කරන්න.'],
//       parent: 'දරුවා සමඟ clap-clap-pause හෝ clap-tap-clap වගේ කෙටි pattern කරන්න.',
//       activities: [
//         _act('rh_clap_tap', 'අත්-තට්ටු තාලය', 'පැන්ඩා කරන සරල තාලය අසා නැවත කරන්න.', ActivityKind.rhythm, bothLevels, 'Rhythm awareness'),
//         _act('rh_drum', 'බෙර තාලය', 'ලොකු pad දෙක/තුන තට්ටු කර බෙර pattern එක නැවත කරන්න.', ActivityKind.rhythm, bothLevels, 'Auditory memory'),
//         _act('rh_slow_fast', 'මන්ද / වේග තාලය', 'මන්ද හෝ වේග තාලය අසා ගැළපෙන චලනය තෝරන්න.', ActivityKind.rhythm, readinessOnly, 'Pattern recognition'),
//         _act('rh_rhyme', 'කවි තාලය', 'කෙටි සිංහල කවි පේළියකට අත් ගසමු.', ActivityKind.rhythm, bothLevels, 'Motor coordination'),
//         // _act('rh_animal', 'සත්ව මිතුරාගේ තාලය', 'සත්ව මිතුරාගේ තාලය අනුගමනය කරන්න.', ActivityKind.rhythm, bothLevels, 'Listening sequence'),
//       ],
//     ),
//     _module(
//       id: 'same_different', number: 3, title: 'එක වගේ හඬ', meaning: 'Same or Different Sounds',
//       purpose: 'හඬ දෙක සසඳා එක වගේද වෙනස්ද, ලොකුද මෘදුද කියා play-based ලෙස තීරණය කරයි.',
//       background: ImgAssets.backgroundFunction4Background, hero: ImgAssets.screensSameOrDifferentSounds, icon: Icons.compare_arrows_rounded, color: const Color(0xFFBA68C8),
//       skills: ['Auditory comparison', 'Same/different judgement', 'Listening accuracy', 'Loud/soft awareness'],
//       prompts: ['හඬ දෙක අහලා තෝරමු.', 'මේ හඬ දෙක එක වගේද?', 'වෙනස්ද?', 'හඬ ලොකුද? මෘදුද?'],
//       parent: 'clap සහ clap, clap සහ tap වගේ හඬ දෙකක් කර එක වගේද වෙනස්ද අහන්න.',
//       activities: [
//         _act('sd_same', 'එකම හඬ දෙක', 'එකම හඬ දෙක අසා එක වගේ තෝරන්න.', ActivityKind.sameDifferent, bothLevels, 'Same/different sound comparison'),
//         _act('sd_diff', 'වෙනස් හඬ දෙක', 'වෙනස් හඬ දෙක අසා වෙනස් තෝරන්න.', ActivityKind.sameDifferent, bothLevels, 'Auditory comparison'),
//         _act('sd_loud_soft', 'ලොකු / මෘදු හඬ', 'ලොකු හඬ සහ මෘදු හඬ හඳුනා ගන්න.', ActivityKind.sameDifferent, bothLevels, 'Loud/soft awareness'),
//         _act('sd_replay', 'පළමු / දෙවන හඬ', 'පළමු සහ දෙවන හඬ වෙන වෙනම අසා තෝරන්න.', ActivityKind.sameDifferent, bothLevels, 'Listening accuracy'),
//         _act('sd_memory', 'හඬ යුගල් මතකය', 'හඬ යුගල් තුනක් අසා එක වගේ යුගල් මතක තබා ගන්න.', ActivityKind.sameDifferent, readinessOnly, 'Attention control'),
//       ],
//     ),
//     _module(
//       id: 'picture_story', number: 4, title: 'පින්තූර කතාව', meaning: 'Picture Story Builder',
//       purpose: 'පින්තූර කියවීම, story order, prediction සහ සිංහල කථනය වර්ධනය කරයි.',
//       background: ImgAssets.backgroundFunction5Background, hero: ImgAssets.screensPictureStoryBuilder, icon: Icons.auto_stories_rounded, color: const Color(0xFF4DB6AC),
//       skills: ['Picture reading', 'Story sequencing', 'Beginning-middle-end understanding', 'Expressive Sinhala speaking'],
//       prompts: ['පින්තූර බලමු.', 'මුලින් වෙන්නේ මොකක්ද?', 'ඊළඟට වෙන්නේ මොකක්ද?', 'කතාව පිළිවෙලට දමමු.'],
//       parent: 'ගෙදර photos වලින් මුලින්/ඊළඟට/අවසානයේ කියලා කතාවක් කියන්න.',
//       activities: [
//         _act('ps_story_01', 'උදෑසන කතාව', 'story_01 පින්තූර තුන ලොකුවට පිළිවෙලට දමන්න.', ActivityKind.pictureStory, bothLevels, 'Story sequence'),
//         _act('ps_story_02', 'වැස්ස කතාව', 'story_02 පින්තූර තුන ලොකුවට පිළිවෙලට දමන්න.', ActivityKind.pictureStory, bothLevels, 'Story sequence'),
//         _act('ps_story_03', 'මලක් වවමු', 'story_03 පින්තූර තුන ලොකුවට පිළිවෙලට දමන්න.', ActivityKind.pictureStory, bothLevels, 'Story sequence'),
//         _act('ps_next', 'ඊළඟ පින්තූරය', 'ඊළඟට එන පින්තූරය තෝරන්න.', ActivityKind.pictureStory, readinessOnly, 'Prediction'),
//         // _act('ps_tell', 'කතාව කියමු', 'දරුවාගේ හඬෙන් කෙටි කතාව record කරන්න.', ActivityKind.pictureStory, bothLevels, 'Voice narration'),
//         _act('ps_memory', 'කතාව මතකය', 'මුලින් සහ අවසානයේ සිදු වූ දේ මතක තබා ගන්න.', ActivityKind.pictureStory, readinessOnly, 'Memory'),
//       ],
//     ),
//     _module(
//       id: 'book_explore', number: 5, title: 'පොත බලමු', meaning: 'Book Exploration',
//       purpose: 'cover, page turning, pictures, words සහ read-aloud හරහා print awareness ගොඩනගයි.',
//       background: ImgAssets.backgroundFunction6Background, hero: ImgAssets.screensBookExploration, icon: Icons.menu_book_rounded, color: const Color(0xFFA1887F),
//       skills: ['Book handling awareness', 'Cover-page recognition', 'Page turning direction', 'Print awareness'],
//       prompts: ['පොත බලමු.', 'පිටුව හරවමු.', 'මෙතැන පින්තූරය තියෙනවා.', 'මෙතැන වචන තියෙනවා.'],
//       parent: 'කෙටි පොතක් කියවා දරුවාට පිටු හැරවීමට හා පින්තූර pointing කිරීමට දෙන්න.',
//       activities: [
//         _act('bk_cover', 'කවරය තෝරමු', 'front cover එක තෝරන්න.', ActivityKind.bookExplore, bothLevels, 'Book awareness'),
//         // _act('bk_turn', 'පිටුව හරවමු', 'tap/swipe මගින් පොතේ පිටුව හරවන්න.', ActivityKind.bookExplore, bothLevels, 'Page turning'),
//         _act('bk_area', 'රූපයද? වචනයද?', 'picture area සහ word area තට්ටු කරන්න.', ActivityKind.bookExplore, readinessOnly, 'Picture-word awareness'),
//         _act('bk_read', 'කතාව අහමු', 'කෙටි සිංහල story narration අසන්න.', ActivityKind.bookExplore, bothLevels, 'Listening comprehension'),
//         _act('bk_choose', 'පොතක් තෝරමු', 'කුඩා bookshelf එකෙන් පොතක් තෝරන්න.', ActivityKind.bookExplore, bothLevels, 'Interest in stories'),
//       ],
//     ),
//     _module(
//       id: 'visual_discrimination', number: 6, title: 'රූප හඳුනමු', meaning: 'Picture Recognition and Visual Discrimination',
//       purpose: 'එක වගේ/වෙනස් රූප, sorting, memory, හැඩය සහ ලකුණ හඳුනාගැනීමෙන් letter-shape noticing සඳහා සූදානම ලබා දෙයි.',
//       background: ImgAssets.backgroundFunction7Background, hero: ImgAssets.screensPictureRecognitionAndVisualDiscrimination, icon: Icons.visibility_rounded, color: const Color(0xFF81C784),
//       skills: ['Visual discrimination', 'Picture recognition', 'Matching', 'Sorting', 'Attention to detail'],
//       prompts: ['රූපය හඳුනා තෝරමු.', 'එක වගේ රූප දෙක ගළපමු.', 'වෙනස් රූපය හොයමු.', 'රූප වර්ග කරමු.'],
//       parent: 'ගෙදර කෝප්ප දෙක, පොත් දෙක වැනි එක වගේ වස්තු සොයා වෙනස් එකක් හඳුනා ගන්න.',
//       activities: [
//         _act('vd_same_fruit', 'එක වගේ පලතුර', 'එකම පලතුර දෙක ගළපන්න.', ActivityKind.visualDiscrimination, bothLevels, 'Picture match'),
//         _act('vd_same_animal', 'එක වගේ සත්වයා', 'එකම සත්ව රූපය හොයන්න.', ActivityKind.visualDiscrimination, bothLevels, 'Picture match'),
//         _act('vd_diff', 'වෙනස් රූපය', 'කණ්ඩායමක වෙනස් රූපය හොයන්න.', ActivityKind.visualDiscrimination, bothLevels, 'Visual discrimination'),
//         _act('vd_sort_fruit_animal', 'රූප වර්ග කරමු', 'පලතුරු සහ සතුන් වර්ග කරන්න.', ActivityKind.visualDiscrimination, readinessOnly, 'Sorting'),
//         _act('vd_sort_home', 'ගෙදර වස්තු', 'ගෙදර/දෛනික රූප වර්ග කරන්න.', ActivityKind.visualDiscrimination, readinessOnly, 'Sorting'),
//         _act('vd_memory', 'රූප මතකය', 'කාඩ් flip කර pair සොයන්න.', ActivityKind.visualDiscrimination, readinessOnly, 'Memory pair'),
//         _act('vd_scan_shape', 'හැඩය හොයමු', 'රවුම් හැඩය row එකෙන් හොයන්න.', ActivityKind.visualDiscrimination, bothLevels, 'Attention to detail'),
//         _act('vd_scan_symbol', 'ලකුණ හොයමු', 'සීනු ලකුණ row එකෙන් හොයන්න.', ActivityKind.visualDiscrimination, bothLevels, 'Attention to detail'),
//       ],
//     ),
//     _module(
//       id: 'letter_search', number: 7, title: 'අකුරු හොයමු', meaning: 'Sinhala Letter Search',
//       purpose: 'School Readiness දරුවන්ට selected Sinhala letters ක්‍රීඩාවෙන් හඳුනා ගැනීමට උපකාර කරයි.',
//       background: ImgAssets.backgroundFunction8Background, hero: ImgAssets.screensSinhalaLetterSearch, icon: Icons.abc_rounded, color: const Color(0xFFFFD54F),
//       skills: ['Letter shape awareness', 'Selected Sinhala letter recognition', 'Letter-sound connection', 'Visual discrimination'],
//       prompts: ['අකුර හොයලා තෝරමු.', 'මේ අකුර අහන්න.', 'හරි අකුර තෝරන්න.', 'අකුරට ගැළපෙන රූපය බලමු.'],
//       parent: 'සතියේ selected letter එක පොතක හෝ label එකක සොයන්න.',
//       activities: [
//         _act('lt_target', 'අකුර හොයමු', 'විශාල අකුරු අතරින් target අකුර හොයන්න.', ActivityKind.letterSearch, readinessOnly, 'Selected Sinhala letter recognition'),
//         _act('lt_sound', 'අකුරු හඬ', 'අකුරේ හඬ අසා matching letter තෝරන්න.', ActivityKind.letterSearch, readinessOnly, 'Letter-sound connection'),
//         _act('lt_picture', 'අකුරට රූපය', 'අකුර සහ රූප වචනය ගළපන්න.', ActivityKind.letterSearch, readinessOnly, 'Letter-picture connection'),
//         _act('lt_shadow', 'අකුරු සෙවණැල්ල', 'විවිධ ප්‍රමාණයේ එකම අකුර match කරන්න.', ActivityKind.letterSearch, readinessOnly, 'Letter shape awareness'),
//         _act('lt_odd', 'වෙනස් අකුර', 'කණ්ඩායමක වෙනස් Sinhala letter එක හොයන්න.', ActivityKind.letterSearch, readinessOnly, 'Visual discrimination'),
//         _act('lt_picture_drag', 'රූපයට අකුර ඇද දමමු', 'රූපයට ගැළපෙන මුල් අකුර drag කරන්න.', ActivityKind.letterSearch, readinessOnly, 'Letter-picture connection'),
//         _act('lt_memory', 'අකුරු මතකය', 'අකුරු කාඩ් memory game එකකින් යුගල් හොයන්න.', ActivityKind.letterSearch, readinessOnly, 'Letter recognition memory'),
//       ],
//     ),
//     _module(
//       id: 'word_picture', number: 8, title: 'වචන ගළපමු', meaning: 'Word-Picture Matching',
//       purpose: 'Level 2 දරුවන් simple familiar Sinhala words රූප සමඟ සම්බන්ධ කර beginning reading readiness වර්ධනය කරයි.',
//       background: ImgAssets.backgroundFunction10Background, hero: ImgAssets.screensWordPictureMatching, icon: Icons.label_rounded, color: const Color(0xFF9575CD),
//       skills: ['Simple word recognition', 'Word-picture association', 'Print carries meaning', 'Theme vocabulary'],
//       prompts: ['වචනය රූපයට ගළපමු.', 'වචනය අහලා බලමු.', 'ගැළපෙන රූපය තෝරමු.'],
//       parent: 'ගෙදර වස්තු labels රූප/වස්තු සමඟ match කර බලන්න.',
//       activities: [
//         _act('wp_match', 'වචනය රූපයට', 'අඹ, පොත, මල වචන රූපයට drag කරන්න.', ActivityKind.wordPicture, readinessOnly, 'Word-picture match'),
//         _act('wp_listen', 'අසා තෝරමු', 'රූපය/හඬ අසා ගැළපෙන වචනය තෝරන්න.', ActivityKind.wordPicture, readinessOnly, 'Listen choose'),
//         _act('wp_market', 'පොළේ වචන', 'fruits සහ market labels match කරන්න.', ActivityKind.wordPicture, readinessOnly, 'Theme vocabulary'),
//         _act('wp_home', 'ගෙදර ලේබල්', 'දොර, පොත, පිටුව, මේසය වගේ labels රූපයට match කරන්න.', ActivityKind.wordPicture, readinessOnly, 'Label match'),
//         _act('wp_memory', 'සත්ව වචන මතකය', 'animals images විතරක් පාවිච්චි කර word-picture flash card memory game එක සෙල්ලම් කරන්න.', ActivityKind.wordPicture, readinessOnly, 'Word memory'),
//       ],
//     ),
//   ];

//   static LearningModule _module({
//     required String id,
//     required int number,
//     required String title,
//     required String meaning,
//     required String purpose,
//     required String background,
//     required String hero,
//     required IconData icon,
//     required Color color,
//     required List<String> skills,
//     required List<String> prompts,
//     required List<LearningActivity> activities,
//     required String parent,
//   }) => LearningModule(
//         id: id,
//         number: number,
//         titleSi: title,
//         developerMeaning: meaning,
//         purposeSi: purpose,
//         backgroundAsset: background,
//         heroAsset: hero,
//         icon: icon,
//         color: color,
//         skills: skills,
//         voicePrompts: prompts,
//         activities: activities.map((a) => LearningActivity(
//           id: a.id,
//           moduleId: id,
//           titleSi: a.titleSi,
//           descriptionSi: a.descriptionSi,
//           kind: a.kind,
//           levels: a.levels,
//           skillArea: a.skillArea,
//         )).toList(),
//         parentHomeTaskSi: parent,
//       );

//   static LearningActivity _act(String id, String title, String desc, ActivityKind kind, Set<AgeLevel> levels, String skill) => LearningActivity(
//         id: id,
//         moduleId: '',
//         titleSi: title,
//         descriptionSi: desc,
//         kind: kind,
//         levels: levels,
//         skillArea: skill,
//       );
// }










const bothLevels = {AgeLevel.nursery, AgeLevel.schoolReadiness};
const nurseryOnly = {AgeLevel.nursery};
const readinessOnly = {AgeLevel.schoolReadiness};

class AppContent {
  // Only real files from assets/images are referenced. No generated images are used.
  // Labels, image paths and sound paths were remapped so the child sees a picture that matches the sound/activity.
  static final soundItems = <SoundItem>[
    // Animals
    SoundItem(id: 'dog', labelSi: 'බල්ලා', imageAsset: ImgAssets.animalsDog, audioAsset: AudioAssets.dogBark, category: 'animals'),
    SoundItem(id: 'cat', labelSi: 'බළලා', imageAsset: ImgAssets.animalsCat, audioAsset: AudioAssets.catMeow, category: 'animals'),
    SoundItem(id: 'cow', labelSi: 'ගවයා', imageAsset: ImgAssets.animalsCow, audioAsset: AudioAssets.cowMoo, category: 'animals'),
    SoundItem(id: 'bird', labelSi: 'කුරුල්ලා', imageAsset: ImgAssets.animalsBird, audioAsset: AudioAssets.birdChirp, category: 'animals'),
    SoundItem(id: 'crow', labelSi: 'කාක්කා', imageAsset: ImgAssets.animalsParrot, audioAsset: AudioAssets.crowCaw, category: 'animals'),
    SoundItem(id: 'lion', labelSi: 'සිංහයා', imageAsset: ImgAssets.animalsLion, audioAsset: AudioAssets.lionRoar, category: 'animals'),
    SoundItem(id: 'duck', labelSi: 'තාරාවා', imageAsset: ImgAssets.animalsDuck, audioAsset: AudioAssets.duckQuack, category: 'animals'),

    // Vehicles
    SoundItem(id: 'bus', labelSi: 'බස් රථය', imageAsset: ImgAssets.vehiclesBus, audioAsset: AudioAssets.bus, category: 'vehicles'),
    SoundItem(id: 'train', labelSi: 'දුම්රිය', imageAsset: ImgAssets.vehiclesTrain, audioAsset: AudioAssets.train, category: 'vehicles'),
    SoundItem(id: 'car', labelSi: 'මෝටර් රථය', imageAsset: ImgAssets.vehiclesCar, audioAsset: AudioAssets.car, category: 'vehicles'),
    SoundItem(id: 'three_wheeler', labelSi: 'ත්‍රීරෝද රථය', imageAsset: ImgAssets.vehiclesThreeWheeler, audioAsset: AudioAssets.threeWheeler, category: 'vehicles'),
    SoundItem(id: 'airplane', labelSi: 'ගුවන් යානය', imageAsset: ImgAssets.vehiclesAirplane, audioAsset: AudioAssets.airplane, category: 'vehicles'),
    SoundItem(id: 'boat', labelSi: 'බෝට්ටුව', imageAsset: ImgAssets.vehiclesBoat, audioAsset: AudioAssets.boat, category: 'vehicles'),

    // Nature. These use the closest existing natural/sound images in assets/images.
    SoundItem(id: 'rain', labelSi: 'වැස්ස', imageAsset: ImgAssets.soundRainSound, audioAsset: AudioAssets.rain, category: 'nature'),
    SoundItem(id: 'thunder', labelSi: 'ගිගුරුම', imageAsset: ImgAssets.soundThunderSound, audioAsset: AudioAssets.thunder, category: 'nature'),
    SoundItem(id: 'water', labelSi: 'වතුර බිංදු', imageAsset: ImgAssets.soundWaterDropsSound, audioAsset: AudioAssets.waterDrops, category: 'nature'),
    SoundItem(id: 'wind', labelSi: 'සුළඟ', imageAsset: ImgAssets.soundWindSound, audioAsset: AudioAssets.wind, category: 'nature'),
    SoundItem(id: 'waves', labelSi: 'ජල රළ', imageAsset: ImgAssets.soundSeaSound, audioAsset: AudioAssets.seaWaves, category: 'nature'),

    // Home sounds. Mismatching labels were changed to match the existing sound-icon pictures.
    SoundItem(id: 'knock', labelSi: 'දොර තට්ටුව', imageAsset: ImgAssets.soundKnockTheDoorSound, audioAsset: AudioAssets.doorKnock, category: 'home'),
    SoundItem(id: 'page', labelSi: 'පිටුව හැරවීම', imageAsset: ImgAssets.soundPageTurningSound, audioAsset: AudioAssets.pageTurn, category: 'home'),
    SoundItem(id: 'bottle_tap', labelSi: 'බෝතලය තට්ටු කිරීම', imageAsset: ImgAssets.soundBottleTapSound, audioAsset: AudioAssets.tap, category: 'home'),
    SoundItem(id: 'table_tap', labelSi: 'මේසය තට්ටු කිරීම', imageAsset: ImgAssets.soundTableTapSound, audioAsset: AudioAssets.tap, category: 'home'),
    SoundItem(id: 'box_tap', labelSi: 'පෙට්ටිය තට්ටු කිරීම', imageAsset: ImgAssets.soundBoxTapSound, audioAsset: AudioAssets.tap, category: 'home'),

    // Rhythm and loud/soft
    SoundItem(id: 'bell', labelSi: 'සීනුව', imageAsset: ImgAssets.soundBellSound, audioAsset: AudioAssets.bell, category: 'loud_soft'),
    SoundItem(id: 'temple_bell', labelSi: 'පන්සල් සීනුව', imageAsset: ImgAssets.soundTempleBellSound, audioAsset: AudioAssets.templeBell, category: 'loud_soft'),
    SoundItem(id: 'alarm', labelSi: 'අලාම් හඬ', imageAsset: ImgAssets.soundAlarmSound, audioAsset: AudioAssets.alarm, category: 'loud_soft'),
    SoundItem(id: 'clap', labelSi: 'අත් ගැසීම', imageAsset: ImgAssets.soundClapSound, audioAsset: AudioAssets.clap, category: 'rhythm'),
    SoundItem(id: 'tap', labelSi: 'තට්ටු කිරීම', imageAsset: ImgAssets.soundTableTapSound, audioAsset: AudioAssets.tap, category: 'rhythm'),
    SoundItem(id: 'drum', labelSi: 'බෙර හඬ', imageAsset: ImgAssets.soundBoxTapSound, audioAsset: AudioAssets.drum, category: 'rhythm'),
  ];

  static List<SoundItem> get animalSounds => soundItems.where((e) => e.category == 'animals').toList();
  static List<SoundItem> get vehicleSounds => soundItems.where((e) => e.category == 'vehicles').toList();
  static List<SoundItem> get natureSounds => soundItems.where((e) => e.category == 'nature').toList();
  static List<SoundItem> get homeSounds => soundItems.where((e) => e.category == 'home').toList();
  static List<SoundItem> get instrumentSounds => const [
        SoundItem(id: 'clap', labelSi: 'අත් ගැසීම', imageAsset: ImgAssets.soundClapSound, audioAsset: AudioAssets.clap, category: 'rhythm'),
        SoundItem(id: 'tap', labelSi: 'තට්ටු හඬ', imageAsset: ImgAssets.soundTableTapSound, audioAsset: AudioAssets.tap, category: 'rhythm'),
        SoundItem(id: 'drum', labelSi: 'බෙර හඬ', imageAsset: ImgAssets.instrumentsDrum, audioAsset: AudioAssets.drum, category: 'rhythm'),
        SoundItem(id: 'bell', labelSi: 'සීනු හඬ', imageAsset: ImgAssets.soundBellSound, audioAsset: AudioAssets.bell, category: 'rhythm'),
      ];
  static List<SoundItem> get simpleSoundItems => [
        soundItems.firstWhere((e) => e.id == 'dog'),
        soundItems.firstWhere((e) => e.id == 'cat'),
        soundItems.firstWhere((e) => e.id == 'cow'),
        soundItems.firstWhere((e) => e.id == 'bird'),
        soundItems.firstWhere((e) => e.id == 'bus'),
        soundItems.firstWhere((e) => e.id == 'train'),
        soundItems.firstWhere((e) => e.id == 'car'),
        soundItems.firstWhere((e) => e.id == 'rain'),
        soundItems.firstWhere((e) => e.id == 'bell'),
        soundItems.firstWhere((e) => e.id == 'knock'),
        soundItems.firstWhere((e) => e.id == 'page'),
      ];

  static final pictureItems = <PictureItem>[
    ...soundItems.map((s) => PictureItem(id: s.id, labelSi: s.labelSi, imageAsset: s.imageAsset, category: s.category)),
    PictureItem(id: 'apple', labelSi: 'ඇපල්', imageAsset: ImgAssets.fruitsApple, category: 'fruits'),
    PictureItem(id: 'mango', labelSi: 'අඹ', imageAsset: ImgAssets.fruitsMango, category: 'fruits'),
    PictureItem(id: 'banana', labelSi: 'කෙසෙල්', imageAsset: ImgAssets.fruitsBanana, category: 'fruits'),
    PictureItem(id: 'orange', labelSi: 'දොඩම්', imageAsset: ImgAssets.fruitsOrange, category: 'fruits'),
    PictureItem(id: 'watermelon', labelSi: 'කොමඩු', imageAsset: ImgAssets.fruitsWatermelon, category: 'fruits'),
    PictureItem(id: 'avocado', labelSi: 'අවකාඩෝ', imageAsset: ImgAssets.fruitsAvocado, category: 'fruits'),
    PictureItem(id: 'mother', labelSi: 'අම්මා', imageAsset: ImgAssets.familyMother, category: 'family'),
    PictureItem(id: 'father', labelSi: 'තාත්තා', imageAsset: ImgAssets.familyFather, category: 'family'),
    PictureItem(id: 'sister', labelSi: 'අක්කා', imageAsset: ImgAssets.familySister, category: 'family'),
    PictureItem(id: 'brother', labelSi: 'අයියා', imageAsset: ImgAssets.familyBrother, category: 'family'),
    PictureItem(id: 'grandmother', labelSi: 'ආච්චි', imageAsset: ImgAssets.familyGrandmother, category: 'family'),
    PictureItem(id: 'grandfather', labelSi: 'සීයා', imageAsset: ImgAssets.familyGrandfather, category: 'family'),
    PictureItem(id: 'younger_sister', labelSi: 'නංගි', imageAsset: ImgAssets.familyYoungerSister, category: 'family'),
    PictureItem(id: 'younger_brother', labelSi: 'මල්ලි', imageAsset: ImgAssets.familyYoungerBrother, category: 'family'),
    PictureItem(id: 'panda', labelSi: 'පැන්ඩා', imageAsset: ImgAssets.animalsPanda, category: 'animals'),
    PictureItem(id: 'bunny', labelSi: 'හාවා', imageAsset: ImgAssets.animalsBunny, category: 'animals'),
    PictureItem(id: 'butterfly', labelSi: 'සමනලයා', imageAsset: ImgAssets.animalsButterfly, category: 'animals'),
    PictureItem(id: 'fish', labelSi: 'මාළුවා', imageAsset: ImgAssets.animalsFish, category: 'animals'),
    PictureItem(id: 'elephant', labelSi: 'අලියා', imageAsset: ImgAssets.animalsElephant, category: 'animals'),
    PictureItem(id: 'monkey', labelSi: 'වඳුරා', imageAsset: ImgAssets.animalsMonkey, category: 'animals'),
    PictureItem(id: 'frog', labelSi: 'ගෙම්බා', imageAsset: ImgAssets.animalsFrog, category: 'animals'),
    PictureItem(id: 'tiger', labelSi: 'කොටියා', imageAsset: ImgAssets.animalsTiger, category: 'animals'),
    PictureItem(id: 'bat', labelSi: 'වවුලා', imageAsset: ImgAssets.animalsBat, category: 'animals'),
    PictureItem(id: 'giraffe', labelSi: 'ජිරාෆ්', imageAsset: ImgAssets.animalsGiraffe, category: 'animals'),
    PictureItem(id: 'hedgehog', labelSi: 'හෙජ්හොග්', imageAsset: ImgAssets.animalsHedgehog, category: 'animals'),
    PictureItem(id: 'squirrel', labelSi: 'ලේනා', imageAsset: ImgAssets.animalsSquirrel, category: 'animals'),
    PictureItem(id: 'dozer', labelSi: 'ඩෝසර් රථය', imageAsset: ImgAssets.vehiclesDozer, category: 'vehicles'),
    PictureItem(id: 'motorcycle', labelSi: 'මෝටර් සයිකලය', imageAsset: ImgAssets.vehiclesMotorcycle, category: 'vehicles'),
    PictureItem(id: 'book', labelSi: 'පොත', imageAsset: ImgAssets.screensBookExploration, category: 'book'),
    PictureItem(id: 'book_page', labelSi: 'පොතේ පිටුව', imageAsset: ImgAssets.soundPageTurningSound, category: 'book'),
    PictureItem(id: 'flower', labelSi: 'මල', imageAsset: ImgAssets.backgroundFunction7Background, category: 'nature_picture'),
    PictureItem(id: 'round_shape', labelSi: 'රවුම', imageAsset: ImgAssets.soundAlarmSound, category: 'shape'),
    PictureItem(id: 'bell_symbol', labelSi: 'සීනු ලකුණ', imageAsset: ImgAssets.soundBellSound, category: 'symbol'),
  ];

  static final letters = <LetterItem>[
    LetterItem(letter: 'අ', nameSi: 'අයන්න', imageAsset: ImgAssets.sinhalaLettersLetterAYanna, pictureWordSi: 'අඹ', pictureAsset: ImgAssets.fruitsMango),
    LetterItem(letter: 'ම', nameSi: 'මයන්න', imageAsset: ImgAssets.sinhalaLettersLetterMaYanna, pictureWordSi: 'මල', pictureAsset: ImgAssets.backgroundFunction7Background),
    LetterItem(letter: 'ග', nameSi: 'ගයන්න', imageAsset: ImgAssets.sinhalaLettersLetterGaYanna, pictureWordSi: 'ගවයා', pictureAsset: ImgAssets.animalsCow),
    LetterItem(letter: 'ට', nameSi: 'ටයන්න', imageAsset: ImgAssets.sinhalaLettersLetterTaYanna, pictureWordSi: 'ටැප් හඬ', pictureAsset: ImgAssets.soundTableTapSound),
    LetterItem(letter: 'ර', nameSi: 'රයන්න', imageAsset: ImgAssets.sinhalaLettersLetterRaYanna, pictureWordSi: 'රථය', pictureAsset: ImgAssets.vehiclesCar),
  ];

  // The uploaded assets have 3 story folders with 3 pictures each; each set uses only that folder.
  static final stories = <StorySet>[
    StorySet(
      id: 'story_01',
      titleSi: 'උදෑසන පුරුදු',
      cards: const [
        StoryCard(order: 1, captionSi: 'ළමයා උදේ නැගිට්ටා', imageAsset: ImgAssets.storiesStory0101),
        StoryCard(order: 2, captionSi: 'ළමයා දත් මැද්දා', imageAsset: ImgAssets.storiesStory0102),
        StoryCard(order: 3, captionSi: 'ළමයා උදෑසන ආහාර කෑවා', imageAsset: ImgAssets.storiesStory0103),
      ],
      narrationSi: 'මුලින් ළමයා උදේ නැගිට්ටා. ඊළඟට දත් මැද්දා. අවසානයේ උදෑසන ආහාර කෑවා.',
      skills: ['daily routine vocabulary', 'beginning-middle-end', 'spoken narration'],
    ),
    StorySet(
      id: 'story_02',
      titleSi: 'වැස්ස දවස',
      cards: const [
        StoryCard(order: 1, captionSi: 'වලාකුළු ඇවිත් වැස්ස පටන් ගත්තා', imageAsset: ImgAssets.storiesStory0201),
        StoryCard(order: 2, captionSi: 'ළමයා කුඩය ගත්තා', imageAsset: ImgAssets.storiesStory0202),
        StoryCard(order: 3, captionSi: 'ළමයා සුරක්ෂිතව ගියා', imageAsset: ImgAssets.storiesStory0203),
      ],
      narrationSi: 'මුලින් වලාකුළු ආවා. ඊළඟට ළමයා කුඩය ගත්තා. අවසානයේ ළමයා සුරක්ෂිතව ගියා.',
      skills: ['weather vocabulary', 'prediction', 'story order'],
    ),
    StorySet(
      id: 'story_03',
      titleSi: 'මලක් වවමු',
      cards: const [
        StoryCard(order: 1, captionSi: 'බීජය පසට දැම්මා', imageAsset: ImgAssets.storiesStory0301),
        StoryCard(order: 2, captionSi: 'වතුර දැම්මා', imageAsset: ImgAssets.storiesStory0302),
        StoryCard(order: 3, captionSi: 'මලක් පිපුණා', imageAsset: ImgAssets.storiesStory0303),
      ],
      narrationSi: 'මුලින් බීජය පසට දැම්මා. ඊළඟට වතුර දැම්මා. අවසානයේ ලස්සන මලක් පිපුණා.',
      skills: ['cause and effect', 'nature vocabulary', 'story order'],
    ),
  ];

  static final modules = <LearningModule>[
    _module(
      id: 'listen_sounds', number: 1, title: 'හඬ අහලා රූපය', meaning: 'Listen and Match Pictures',
      purpose: 'දරුවා හඬ අසා ඒ හඬට ගැළපෙන රූපය තෝරමින් listening, attention සහ sound-picture association වර්ධනය කරයි.',
      background: ImgAssets.backgroundFunction1Background, hero: ImgAssets.screensListenToSounds, icon: Icons.hearing_rounded, color: const Color(0xFFFF8A65),
      skills: ['Environmental sound recognition', 'Sound-picture matching', 'Focused listening', 'Sound memory'],
      prompts: ['හඬ අහලා රූපය තෝරමු.', 'හොඳට අහමු.', 'ගැළපෙන රූපය තට්ටු කරමු.'],
      parent: 'ගෙදරදී safe sounds අසා ඒ හඬට ගැළපෙන වස්තුව pointing කරන්න.',
      activities: [
        _act('sound_animal', 'සත්ව හඬ', 'සත්ව හඬ අසා රූපය තෝරමු.', ActivityKind.listen, bothLevels, 'Environmental sound recognition'),
        _act('sound_vehicle', 'වාහන හඬ', 'වාහන හඬ අසා රූපය තෝරමු.', ActivityKind.listen, bothLevels, 'Environmental sound recognition'),
        _act('sound_nature', 'ස්වභාවික හඬ', 'ස්වභාවික හඬ අසා රූපය තෝරමු.', ActivityKind.listen, bothLevels, 'Focused listening'),
        _act('sound_home', 'ගෙදර හඬ', 'ගෙදර හඬ අසා රූපය තෝරමු.', ActivityKind.listen, bothLevels, 'Vocabulary through sound'),
        // _act('sp_tap_picture', 'හඬට රූපය', 'හඬ අසා ගැළපෙන රූපය තට්ටු කරන්න.', ActivityKind.soundPicture, bothLevels, 'Sound-picture association'),
        // _act('sp_bubble', 'හඬට රූපය', 'හඬ අසා ගැළපෙන රූපය තෝරමු.', ActivityKind.soundPicture, bothLevels, 'Auditory-visual association'),
        // _act('sp_two_choice', 'රූප දෙක', 'හඬ අසා රූප දෙකෙන් හරි එක තෝරමු.', ActivityKind.soundPicture, nurseryOnly, 'Decision making'),
        _act('sp_four_choice', 'රූප හතර', 'හඬ අසා රූප හතර අතරින් හරි එක තෝරමු.', ActivityKind.soundPicture, readinessOnly, 'Listening comprehension'),
        _act('sp_hidden_sound', 'සැඟවුණු හඬ', 'හඬ කරන රූපය හොයමු.', ActivityKind.soundPicture, readinessOnly, 'Picture recognition'),
      ],
    ),
    _module(
      id: 'rhythm_awareness', number: 2, title: 'තාලය හඳුනමු', meaning: 'Rhythm Awareness',
      purpose: 'අත් ගසීම, තට්ටු කිරීම සහ කෙටි pattern මගින් phonological awareness සඳහා පදනම ගොඩනගයි.',
      background: ImgAssets.backgroundFunction3Background, hero: ImgAssets.screensRhythmAwareness, icon: Icons.music_note_rounded, color: const Color(0xFFFFB74D),
      skills: ['Rhythm awareness', 'Auditory memory', 'Listening sequence', 'Motor coordination'],
      prompts: ['තාලයට අත් ගහමු.', 'මම කරන තාලය අහන්න.', 'දැන් ඔයා තට්ටු කරන්න.'],
      parent: 'දරුවා සමඟ clap-clap-pause හෝ clap-tap-clap වගේ කෙටි pattern කරන්න.',
      activities: [
        _act('rh_clap_tap', 'අත්-තට්ටු තාලය', 'පැන්ඩා කරන සරල තාලය අසා නැවත කරන්න.', ActivityKind.rhythm, bothLevels, 'Rhythm awareness'),
        _act('rh_drum', 'බෙර තාලය', 'ලොකු pad දෙක/තුන තට්ටු කර බෙර pattern එක නැවත කරන්න.', ActivityKind.rhythm, bothLevels, 'Auditory memory'),
        _act('rh_slow_fast', 'මන්ද / වේග තාලය', 'මන්ද හෝ වේග තාලය අසා ගැළපෙන චලනය තෝරන්න.', ActivityKind.rhythm, readinessOnly, 'Pattern recognition'),
        _act('rh_rhyme', 'කවි තාලය', 'කෙටි සිංහල කවි පේළියකට අත් ගසමු.', ActivityKind.rhythm, bothLevels, 'Motor coordination'),
        // _act('rh_animal', 'සත්ව මිතුරාගේ තාලය', 'සත්ව මිතුරාගේ තාලය අනුගමනය කරන්න.', ActivityKind.rhythm, bothLevels, 'Listening sequence'),
      ],
    ),
    _module(
      id: 'same_different', number: 3, title: 'එක වගේ හඬ', meaning: 'Same or Different Sounds',
      purpose: 'හඬ දෙක සසඳා එක වගේද වෙනස්ද, ලොකුද මෘදුද කියා play-based ලෙස තීරණය කරයි.',
      background: ImgAssets.backgroundFunction4Background, hero: ImgAssets.screensSameOrDifferentSounds, icon: Icons.compare_arrows_rounded, color: const Color(0xFFBA68C8),
      skills: ['Auditory comparison', 'Same/different judgement', 'Listening accuracy', 'Loud/soft awareness'],
      prompts: ['හඬ දෙක අහලා තෝරමු.', 'මේ හඬ දෙක එක වගේද?', 'වෙනස්ද?', 'හඬ ලොකුද? මෘදුද?'],
      parent: 'clap සහ clap, clap සහ tap වගේ හඬ දෙකක් කර එක වගේද වෙනස්ද අහන්න.',
      activities: [
        _act('sd_same', 'එකම හඬ දෙක', 'එකම හඬ දෙක අසා එක වගේ තෝරන්න.', ActivityKind.sameDifferent, bothLevels, 'Same/different sound comparison'),
        _act('sd_diff', 'වෙනස් හඬ දෙක', 'වෙනස් හඬ දෙක අසා වෙනස් තෝරන්න.', ActivityKind.sameDifferent, bothLevels, 'Auditory comparison'),
        _act('sd_loud_soft', 'ලොකු / මෘදු හඬ', 'ලොකු හඬ සහ මෘදු හඬ හඳුනා ගන්න.', ActivityKind.sameDifferent, bothLevels, 'Loud/soft awareness'),
        _act('sd_replay', 'පළමු / දෙවන හඬ', 'පළමු සහ දෙවන හඬ වෙන වෙනම අසා තෝරන්න.', ActivityKind.sameDifferent, bothLevels, 'Listening accuracy'),
        _act('sd_memory', 'හඬ යුගල් මතකය', 'හඬ යුගල් තුනක් අසා එක වගේ යුගල් මතක තබා ගන්න.', ActivityKind.sameDifferent, readinessOnly, 'Attention control'),
      ],
    ),
    _module(
      id: 'picture_story', number: 4, title: 'පින්තූර කතාව', meaning: 'Picture Story Builder',
      purpose: 'පින්තූර කියවීම, story order, prediction සහ සිංහල කථනය වර්ධනය කරයි.',
      background: ImgAssets.backgroundFunction5Background, hero: ImgAssets.screensPictureStoryBuilder, icon: Icons.auto_stories_rounded, color: const Color(0xFF4DB6AC),
      skills: ['Picture reading', 'Story sequencing', 'Beginning-middle-end understanding', 'Expressive Sinhala speaking'],
      prompts: ['පින්තූර බලමු.', 'මුලින් වෙන්නේ මොකක්ද?', 'ඊළඟට වෙන්නේ මොකක්ද?', 'කතාව පිළිවෙලට දමමු.'],
      parent: 'ගෙදර photos වලින් මුලින්/ඊළඟට/අවසානයේ කියලා කතාවක් කියන්න.',
      activities: [
        _act('ps_story_01', 'උදෑසන කතාව', 'story_01 පින්තූර තුන ලොකුවට පිළිවෙලට දමන්න.', ActivityKind.pictureStory, bothLevels, 'Story sequence'),
        _act('ps_story_02', 'වැස්ස කතාව', 'story_02 පින්තූර තුන ලොකුවට පිළිවෙලට දමන්න.', ActivityKind.pictureStory, bothLevels, 'Story sequence'),
        _act('ps_story_03', 'මලක් වවමු', 'story_03 පින්තූර තුන ලොකුවට පිළිවෙලට දමන්න.', ActivityKind.pictureStory, bothLevels, 'Story sequence'),
        _act('ps_next', 'ඊළඟ පින්තූරය', 'ඊළඟට එන පින්තූරය තෝරන්න.', ActivityKind.pictureStory, readinessOnly, 'Prediction'),
        // _act('ps_tell', 'කතාව කියමු', 'දරුවාගේ හඬෙන් කෙටි කතාව record කරන්න.', ActivityKind.pictureStory, bothLevels, 'Voice narration'),
        _act('ps_memory', 'කතාව මතකය', 'මුලින් සහ අවසානයේ සිදු වූ දේ මතක තබා ගන්න.', ActivityKind.pictureStory, readinessOnly, 'Memory'),
      ],
    ),
    _module(
      id: 'book_explore', number: 5, title: 'පොත බලමු', meaning: 'Book Exploration',
      purpose: 'cover, page turning, pictures, words සහ read-aloud හරහා print awareness ගොඩනගයි.',
      background: ImgAssets.backgroundFunction6Background, hero: ImgAssets.screensBookExploration, icon: Icons.menu_book_rounded, color: const Color(0xFFA1887F),
      skills: ['Book handling awareness', 'Cover-page recognition', 'Page turning direction', 'Print awareness'],
      prompts: ['පොත බලමු.', 'පිටුව හරවමු.', 'මෙතැන පින්තූරය තියෙනවා.', 'මෙතැන වචන තියෙනවා.'],
      parent: 'කෙටි පොතක් කියවා දරුවාට පිටු හැරවීමට හා පින්තූර pointing කිරීමට දෙන්න.',
      activities: [
        _act('bk_cover', 'කවරය තෝරමු', 'front cover එක තෝරන්න.', ActivityKind.bookExplore, bothLevels, 'Book awareness'),
        // _act('bk_turn', 'පිටුව හරවමු', 'tap/swipe මගින් පොතේ පිටුව හරවන්න.', ActivityKind.bookExplore, bothLevels, 'Page turning'),
        _act('bk_area', 'රූපයද? වචනයද?', 'picture area සහ word area තට්ටු කරන්න.', ActivityKind.bookExplore, readinessOnly, 'Picture-word awareness'),
        _act('bk_read', 'කතාව අහමු', 'කෙටි සිංහල story narration අසන්න.', ActivityKind.bookExplore, bothLevels, 'Listening comprehension'),
        _act('bk_choose', 'පොතක් තෝරමු', 'කුඩා bookshelf එකෙන් පොතක් තෝරන්න.', ActivityKind.bookExplore, bothLevels, 'Interest in stories'),
      ],
    ),
    _module(
      id: 'visual_discrimination', number: 6, title: 'රූප හඳුනමු', meaning: 'Picture Recognition and Visual Discrimination',
      purpose: 'එක වගේ/වෙනස් රූප, sorting, memory, හැඩය සහ ලකුණ හඳුනාගැනීමෙන් letter-shape noticing සඳහා සූදානම ලබා දෙයි.',
      background: ImgAssets.backgroundFunction7Background, hero: ImgAssets.screensPictureRecognitionAndVisualDiscrimination, icon: Icons.visibility_rounded, color: const Color(0xFF81C784),
      skills: ['Visual discrimination', 'Picture recognition', 'Matching', 'Sorting', 'Attention to detail'],
      prompts: ['රූපය හඳුනා තෝරමු.', 'එක වගේ රූප දෙක ගළපමු.', 'වෙනස් රූපය හොයමු.', 'රූප වර්ග කරමු.'],
      parent: 'ගෙදර කෝප්ප දෙක, පොත් දෙක වැනි එක වගේ වස්තු සොයා වෙනස් එකක් හඳුනා ගන්න.',
      activities: [
        _act('vd_same_fruit', 'එක වගේ පලතුර', 'එකම පලතුර දෙක ගළපන්න.', ActivityKind.visualDiscrimination, bothLevels, 'Picture match'),
        _act('vd_same_animal', 'එක වගේ සත්වයා', 'එකම සත්ව රූපය හොයන්න.', ActivityKind.visualDiscrimination, bothLevels, 'Picture match'),
        _act('vd_diff', 'වෙනස් රූපය', 'කණ්ඩායමක වෙනස් රූපය හොයන්න.', ActivityKind.visualDiscrimination, bothLevels, 'Visual discrimination'),
        _act('vd_sort_fruit_animal', 'රූප වර්ග කරමු', 'පලතුරු සහ සතුන් වර්ග කරන්න.', ActivityKind.visualDiscrimination, readinessOnly, 'Sorting'),
        _act('vd_sort_home', 'ගෙදර වස්තු', 'ගෙදර/දෛනික රූප වර්ග කරන්න.', ActivityKind.visualDiscrimination, readinessOnly, 'Sorting'),
        _act('vd_memory', 'රූප මතකය', 'කාඩ් flip කර pair සොයන්න.', ActivityKind.visualDiscrimination, readinessOnly, 'Memory pair'),
        _act('vd_scan_shape', 'හැඩය හොයමු', 'රවුම් හැඩය row එකෙන් හොයන්න.', ActivityKind.visualDiscrimination, bothLevels, 'Attention to detail'),
        _act('vd_scan_symbol', 'ලකුණ හොයමු', 'සීනු ලකුණ row එකෙන් හොයන්න.', ActivityKind.visualDiscrimination, bothLevels, 'Attention to detail'),
      ],
    ),
    _module(
      id: 'letter_search', number: 7, title: 'අකුරු හොයමු', meaning: 'Sinhala Letter Search',
      purpose: 'School Readiness දරුවන්ට selected Sinhala letters ක්‍රීඩාවෙන් හඳුනා ගැනීමට උපකාර කරයි.',
      background: ImgAssets.backgroundFunction8Background, hero: ImgAssets.screensSinhalaLetterSearch, icon: Icons.abc_rounded, color: const Color(0xFFFFD54F),
      skills: ['Letter shape awareness', 'Selected Sinhala letter recognition', 'Letter-sound connection', 'Visual discrimination'],
      prompts: ['අකුර හොයලා තෝරමු.', 'මේ අකුර අහන්න.', 'හරි අකුර තෝරන්න.', 'අකුරට ගැළපෙන රූපය බලමු.'],
      parent: 'සතියේ selected letter එක පොතක හෝ label එකක සොයන්න.',
      activities: [
        _act('lt_target', 'අකුර හොයමු', 'විශාල අකුරු අතරින් target අකුර හොයන්න.', ActivityKind.letterSearch, readinessOnly, 'Selected Sinhala letter recognition'),
        _act('lt_sound', 'අකුරු හඬ', 'අකුරේ හඬ අසා matching letter තෝරන්න.', ActivityKind.letterSearch, readinessOnly, 'Letter-sound connection'),
        _act('lt_picture', 'අකුරට රූපය', 'අකුර සහ රූප වචනය ගළපන්න.', ActivityKind.letterSearch, readinessOnly, 'Letter-picture connection'),
        _act('lt_shadow', 'අකුරු සෙවණැල්ල', 'විවිධ ප්‍රමාණයේ එකම අකුර match කරන්න.', ActivityKind.letterSearch, readinessOnly, 'Letter shape awareness'),
        _act('lt_odd', 'වෙනස් අකුර', 'කණ්ඩායමක වෙනස් Sinhala letter එක හොයන්න.', ActivityKind.letterSearch, readinessOnly, 'Visual discrimination'),
        _act('lt_picture_drag', 'රූපයට අකුර ඇද දමමු', 'රූපයට ගැළපෙන මුල් අකුර drag කරන්න.', ActivityKind.letterSearch, readinessOnly, 'Letter-picture connection'),
        _act('lt_memory', 'අකුරු මතකය', 'අකුරු කාඩ් memory game එකකින් යුගල් හොයන්න.', ActivityKind.letterSearch, readinessOnly, 'Letter recognition memory'),
      ],
    ),
    _module(
      id: 'word_picture', number: 8, title: 'වචන ගළපමු', meaning: 'Word-Picture Matching',
      purpose: 'Level 2 දරුවන් simple familiar Sinhala words රූප සමඟ සම්බන්ධ කර beginning reading readiness වර්ධනය කරයි.',
      background: ImgAssets.backgroundFunction10Background, hero: ImgAssets.screensWordPictureMatching, icon: Icons.label_rounded, color: const Color(0xFF9575CD),
      skills: ['Simple word recognition', 'Word-picture association', 'Print carries meaning', 'Theme vocabulary'],
      prompts: ['වචනය රූපයට ගළපමු.', 'වචනය අහලා බලමු.', 'ගැළපෙන රූපය තෝරමු.'],
      parent: 'ගෙදර වස්තු labels රූප/වස්තු සමඟ match කර බලන්න.',
      activities: [
        _act('wp_match', 'වචනය රූපයට', 'අඹ, පොත, මල වචන රූපයට drag කරන්න.', ActivityKind.wordPicture, readinessOnly, 'Word-picture match'),
        _act('wp_listen', 'අසා තෝරමු', 'රූපය/හඬ අසා ගැළපෙන වචනය තෝරන්න.', ActivityKind.wordPicture, readinessOnly, 'Listen choose'),
        _act('wp_market', 'පොළේ වචන', 'fruits සහ market labels match කරන්න.', ActivityKind.wordPicture, readinessOnly, 'Theme vocabulary'),
        _act('wp_home', 'ගෙදර ලේබල්', 'දොර, පොත, පිටුව, මේසය වගේ labels රූපයට match කරන්න.', ActivityKind.wordPicture, readinessOnly, 'Label match'),
        _act('wp_memory', 'සත්ව වචන මතකය', 'animals images විතරක් පාවිච්චි කර word-picture flash card memory game එක සෙල්ලම් කරන්න.', ActivityKind.wordPicture, readinessOnly, 'Word memory'),
      ],
    ),
  ];

  static LearningModule _module({
    required String id,
    required int number,
    required String title,
    required String meaning,
    required String purpose,
    required String background,
    required String hero,
    required IconData icon,
    required Color color,
    required List<String> skills,
    required List<String> prompts,
    required List<LearningActivity> activities,
    required String parent,
  }) => LearningModule(
        id: id,
        number: number,
        titleSi: title,
        developerMeaning: meaning,
        purposeSi: purpose,
        backgroundAsset: background,
        heroAsset: hero,
        icon: icon,
        color: color,
        skills: skills,
        voicePrompts: prompts,
        activities: activities.map((a) => LearningActivity(
          id: a.id,
          moduleId: id,
          titleSi: a.titleSi,
          descriptionSi: a.descriptionSi,
          kind: a.kind,
          levels: a.levels,
          skillArea: a.skillArea,
        )).toList(),
        parentHomeTaskSi: parent,
      );

  static LearningActivity _act(String id, String title, String desc, ActivityKind kind, Set<AgeLevel> levels, String skill) => LearningActivity(
        id: id,
        moduleId: '',
        titleSi: title,
        descriptionSi: desc,
        kind: kind,
        levels: levels,
        skillArea: skill,
      );
}
