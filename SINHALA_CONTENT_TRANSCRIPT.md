# Sinhala UI Content Transcript

This document is a complete transcription of all Sinhala-language UI text found in the
`lib/features/numeracy/` (Math Activities) and `lib/features/sel/` (Feelings Activities)
modules of the Early Learning Flutter app. It is intended for documentation and
dubbing-script purposes.

---

## Math Activities (Numeracy)

### Age Selection / Zone & Level Lists

#### Numeracy Age Selection Screen (`numeracy_age_selection_screen.dart`)

- **Title:** 🌼 වයස තෝරන්න 🌼
- **Initial instruction:** ආයුබෝවන්! අපි එකට ගණිත චාරිකාවක් යමුද? 🎉
- **Other UI text:**
  - අවුරුදු 3-4 — පුංචි ඉගෙනුම් ක්‍රීඩා
  - අවුරුදු 4-5 — තවත් අභියෝගාත්මක ක්‍රීඩා
  - ආරම්භ කරමු (Go / Start button, both cards)

#### Numeracy Level List — Age 3-4 (`numeracy_level_list_screen.dart`)

- **Title:** අංක සෙල්ලම් පිටිය (level-map title)
- **Levels (in order):**
  1. මල් ගණන් කරමු
  2. කුරුල්ලන්ට කෑම දෙමු
  3. බිස්කට් සංසන්දනය
  4. පළතුරු සහ එළවළු වර්ග කරමු
  5. ලොකු - පොඩි වර්ග කරමු
  6. හැඩතල වලින් ගෙයක්

#### Age 4-5 Zone List (`age_45_zone_list_screen.dart`)

- **Title:** වයස 4-5 ක්‍රීඩා මාවත (level-map title)
- **Zones (in order):**
  1. ගණන් කිරීමේ උයන
  2. වර්ග කිරීමේ පොළ
  3. හැඩ ගෙදර
  4. රටා මාවත
  5. තැන සහ දිශාව

#### Counting Garden — Level List (`counting_garden_level_list_screen.dart`)

- **Title:** ගණන් කිරීමේ උයන
- **Other UI text:** ගණන් කර නිවැරදි අංකය තෝරන්න
- (Levels are unnamed numbered nodes — no individual Sinhala titles)

#### Pattern Path — Level List (`pattern_path_level_list_screen.dart`)

- **Title:** රටා මාවත
- **Levels (in order):**
  1. රටාව සම්පූර්ණ කරමු — ඊළඟට එන දේ තෝරන්න
  2. කැඩුණු රටාව හදමු — අඩු හැඩය හරි තැනට දාන්න
  3. මගේ රටාව හදමු — ඔයාගේම රටාවක් හදන්න

#### Position & Direction — Level List (`position_direction_level_list_screen.dart`)

- **Title:** තැන සහ දිශාව
- **Levels (in order):**
  1. පූසා මේසය යටට දාන්න — යට කියන තැන අඳුරගමු
  2. මල කොළ දෙක අතරට දාන්න — අතර කියන තැන අඳුරගමු

#### Shape House — Level List (`shape_house_level_list_screen.dart`)

- **Title:** හැඩ ගෙදර
- **Other UI text:** හැඩ හොඳින් බලලා සෙල්ලම් කරමු (intro caption)
- **Levels (in order):**
  1. පැති තුනේ හැඩය — පැති තුනක් තියෙන හැඩය හොයමු
  2. හැඩ වලින් ක්‍රීඩා පිටියක් හදමු — හැඩ හරි තැනට දාලා ක්‍රීඩා පිටිය හදමු
  3. හැඩ හොයමු — පින්තූරයේ රවුම් 3ක් හොයා තෝරන්න

#### Sorting Market — Level List (`sorting_market_level_list_screen.dart`)

- **Title:** වර්ග කිරීමේ පොළ
- **Levels (in order):**
  1. පාට අනුව වෙන් කරමු — රතු, කහ, කොළ පාට දේවල් වෙන් කරන්න
  2. හැඩ අනුව වෙන් කරමු — රවුම්, චතුරස්ර, ත්රිකෝණ හැඩ වෙන් කරන්න

---

### Scenes

#### 🍎 පලතුරු - එළවළු (`fruit_vegetable_sort_scene.dart`)

- **Title:** 🍎 පලතුරු - එළවළු
- **Initial instruction:** පලතුරු එක කූඩයකට, එළවළු තවත් කූඩයකට දාමු.
- **Correct/progress feedback:**
  - හොඳයි! දිගටම කරමු.
  - හරිම හොඳයි! පලතුරු සහ එළවළු හරි ලෙස වෙන් කළා.
- **Incorrect feedback:**
  - තව වරක් උත්සාහ කරමු. මේක යන්නේ වෙන කූඩයට.
- **Completion message:** (default `CompletionPopup`)
  - හරිම හොඳයි! 🎉
  - ක්‍රියාකාරකම සම්පූර්ණයි!
  - ආයෙත් (replay button)
  - ඊළඟට (next button)

#### 🛝 ක්‍රීඩා පිටිය හදමු (`build_playground_shapes_scene.dart`)

- **Title:** 🛝 ක්‍රීඩා පිටිය හදමු
- **Initial instruction:** හැඩ හරි තැනට දාලා ක්‍රීඩා පිටිය හදමු.
- **Correct/progress feedback:**
  - හොඳයි! දිගටම හදමු.
  - හරිම හොඳයි! ඔයා හැඩ වලින් ලස්සන ක්‍රීඩා පිටියක් හැදුවා.
- **Incorrect feedback:**
  - එකම හැඩය තියෙන තැනට දාමු.
- **Completion message:** (default `CompletionPopup`)
  - හරිම හොඳයි! 🎉
  - ක්‍රියාකාරකම සම්පූර්ණයි!
  - ආයෙත් (replay button)
  - ඊළඟට (next button)
- **Other UI text:** (shape outline labels)
  - සරුංගල් වහල
  - සරුංගල් පාදම
  - රෝදය
  - සෙල්ලම් කුට්ටිය

#### ⭕ රවුම් හැඩ (`shape_three_sides_scene.dart`)

- **Title:** ⭕ රවුම් හැඩ
- **Initial instruction:** රවුම් හැඩයේ දේවල් තුනක් හොයාගෙන තට්ටු කරන්න.
- **Correct/progress feedback:**
  - සුපිරි! තවත් රවුම් හැඩයක් හොයමු.
  - හරිම හොඳයි! ඔයා රවුම් හැඩ තුනම හොයාගත්තා!
- **Incorrect feedback:**
  - තව වරක් බලමු. රවුම් හැඩය හොයමු.
- **Completion message:** (default `CompletionPopup`)
  - හරිම හොඳයි! 🎉
  - ක්‍රියාකාරකම සම්පූර්ණයි!
  - ආයෙත් (replay button)
  - ඊළඟට (next button)
- **Other UI text:**
  - රවුම් හැඩ 3ක් හොයාගන්න! (instructional caption above game area)

#### 🍃 අතරට දාමු (`position_between_leaves_scene.dart`)

- **Title:** 🍃 අතරට දාමු
- **Initial instruction:** මල කොළ දෙක අතරට දාන්න.
- **Correct/progress feedback:**
  - හරිම හොඳයි! මල කොළ දෙක අතරයි.
- **Incorrect feedback:**
  - තව වරක් බලමු. මල කොළ දෙක අතරට දාමු.
- **Completion message:** (default `CompletionPopup`)
  - හරිම හොඳයි! 🎉
  - ක්‍රියාකාරකම සම්පූර්ණයි!
  - ආයෙත් (replay button)
  - ඊළඟට (next button)
- **Other UI text:**
  - අතර (drop-target placeholder label, meaning "between")

#### 🎨 රටාව හදමු (`pattern_create_scene.dart`)

- **Title:** 🎨 රටාව හදමු
- **Initial instruction:** දේවල් තෝරලා ඔයාගේම රටාවක් හදමු.
- **Correct/progress feedback:**
  - හරිම හොඳයි! ඔයා ලස්සන රටාවක් හැදුවා.
  - ඉතුරු තැන්වලටත් දේවල් දාමු.
- **Incorrect feedback:**
  - මේක රටාවක් නෙවෙයි. එකක් ඇර එකක් තියමු.
- **Completion message:** (default `CompletionPopup`)
  - හරිම හොඳයි! 🎉
  - ක්‍රියාකාරකම සම්පූර්ණයි!
  - ආයෙත් (replay button)
  - ඊළඟට (next button)

#### 🐱 යටට දාමු (`position_under_table_scene.dart`)

- **Title:** 🐱 යටට දාමු
- **Initial instruction:** පූසා මේසය යටට දාන්න.
- **Correct/progress feedback:** හරිම හොඳයි! පූසා මේසය යටයි.
- **Incorrect feedback:** තව වරක් උත්සාහ කරමු. යට කියන්නේ මේසයට පහළින්.
- **Completion message:** (default `CompletionPopup`)
  - හරිම හොඳයි! 🎉
  - ක්‍රියාකාරකම සම්පූර්ණයි!
  - ආයෙත් (replay button)
  - ඊළඟට (next button)
- **Other UI text:**
  - යට (label shown inside the empty drop target on the table)

#### 🍪 වැඩි බිස්කට් (`biscuit_compare_scene.dart`)

- **Title:** 🍪 වැඩි බිස්කට්
- **Initial instruction:** වැඩි බිස්කට් තියෙන තැටිය තෝරන්න.
- **Correct/progress feedback:** හරිම හොඳයි! මේ තැටියේ බිස්කට් වැඩියි.
- **Incorrect feedback:** තව වරක් බලමු. වැඩි බිස්කට් තියෙන්නේ කොහෙද?
- **Completion message:** (default `CompletionPopup`)
  - හරිම හොඳයි! 🎉
  - ක්‍රියාකාරකම සම්පූර්ණයි!
  - ආයෙත් (replay button)
  - ඊළඟට (next button)

#### 🧩 රටාව හරි කරමු (`pattern_fix_scene.dart`)

- **Title:** 🧩 රටාව හරි කරමු
- **Initial instruction:** කැඩුණු රටාවට අඩු දේ හරි තැනට දාමු.
- **Correct/progress feedback:** නියමයි! කැඩුණු රටාව හරි කළා.
- **Incorrect feedback:** එකම රටාව දිගටම යන්න හරි හැඩය තෝරමු.
- **Completion message:** (default `CompletionPopup`)
  - හරිම හොඳයි! 🎉
  - ක්‍රියාකාරකම සම්පූර්ණයි!
  - ආයෙත් (replay button)
  - ඊළඟට (next button)

#### 🎨 පාට අනුව වෙන් කරමු (`sort_by_color_scene.dart`)

- **Title:** 🎨 පාට අනුව වෙන් කරමු
- **Initial instruction:** රතු, කහ, කොළ පාට දේවල් හරි රවුමට දාමු.
- **Correct/progress feedback:**
  - හොඳයි! දිගටම කරමු.
  - හරිම හොඳයි! ඔයා පාට අනුව හරි ලෙස වෙන් කළා.
- **Incorrect feedback:** තව වරක් බලමු. මේකේ පාට මොකක්ද?
- **Completion message:** (default `CompletionPopup`)
  - හරිම හොඳයි! 🎉
  - ක්‍රියාකාරකම සම්පූර්ණයි!
  - ආයෙත් (replay button)
  - ඊළඟට (next button)

#### 🥭 අඹ ගණන් කරමු (`count_mango_scene.dart`)

- **Title:** 🥭 අඹ ගණන් කරමු
- **Initial instruction:** අඹ ගණන් කරමු. අඹ කීයක් තියෙනවාද?
- **Correct/progress feedback:**
  - හරි! $_tapCount ක් ගණන් කළා. දිගටම කරමු!
  - හරිම හොඳයි! අඹ හතයි.
- **Incorrect feedback:** තව වරක් ගණන් කරමු.
- **Completion message:** (default `CompletionPopup`)
  - හරිම හොඳයි! 🎉
  - ක්‍රියාකාරකම සම්පූර්ණයි!
  - ආයෙත් (replay button)
  - ඊළඟට (next button)

#### 🔁 රටාව දිගටම (`pattern_continue_scene.dart`)

- **Title:** 🔁 රටාව දිගටම
- **Initial instruction:** රටාව බලලා ඊළඟට එන දේ තෝරන්න.
- **Correct/progress feedback:** හරිම හොඳයි! රටාව සම්පූර්ණයි.
- **Incorrect feedback:** තව වරක් බලමු. රටාව නැවත බලන්න.
- **Completion message:** (default `CompletionPopup`)
  - හරිම හොඳයි! 🎉
  - ක්‍රියාකාරකම සම්පූර්ණයි!
  - ආයෙත් (replay button)
  - ඊළඟට (next button)

#### 🔷 හැඩ අනුව වෙන් කරමු (`sort_by_shape_scene.dart`)

- **Title:** 🔷 හැඩ අනුව වෙන් කරමු
- **Initial instruction:** හැඩ හොඳින් බලලා හරි පෙට්ටියට දාමු.
- **Correct/progress feedback:** හොඳයි! දිගටම කරමු.
- **Incorrect feedback:** තව වරක් උත්සාහ කරමු. එකම හැඩය හොයාගමු.
- **Completion message:** හරිම හොඳයි! හැඩ අනුව වෙන් කළා.

#### 🍌 අංකයට ගැලපෙමු (`match_number_basket_scene.dart`)

- **Title:** 🍌 අංකයට ගැලපෙමු
- **Initial instruction:** අංක 5 ගැලපෙන කූඩයට දාමු.
- **Correct/progress feedback:** හරිම හොඳයි! අංක $_targetNumber කෙසෙල් ${_targetNumber}කට ගැලපෙනවා.
- **Incorrect feedback:** තව වරක් ගණන් කරමු. කෙසෙල් $_targetNumber තියෙන කූඩය තෝරන්න.

#### 🧩 හැඩ ගැලපෙමු (`shape_puzzle_scene.dart`)

- **Title:** 🧩 හැඩ ගැලපෙමු
- **Initial instruction:** හැඩ හරි තැනට ගැළෙමු.
- **Correct/progress feedback:** හොඳයි! දිගටම ගැළෙමු!
- **Incorrect feedback:** තව වරක් උත්සාහ කරමු. එකම හැඩය හොයාගමු.
- **Completion message:** හරිම හොඳයි! හැඩ හතරම හරි තැනට ගැලපුවා.

#### 🌸 මල් ගණන් කරමු (`flower_count_scene.dart`)

- **Title:** 🌸 මල් ගණන් කරමු
- **Initial instruction:** මල් ගණන් කරමු. මල් කීයක් තියෙනවාද?
- **Correct/progress feedback:** හරි! $_tapCount ක් ගණන් කළා. දිගටම කරමු!
- **Incorrect feedback:** තව වරක් උත්සාහ කරමු. මල් ගණන් කරමු!
- **Completion message:** හරිම හොඳයි! මල් තුනයි!

#### 🐦 කුරුල්ලන්ට කවමු (`bird_feeding_scene.dart`)

- **Title:** 🐦 කුරුල්ලන්ට කවමු
- **Initial instruction:** එක් කුරුල්ලෙකුට එක් කෑමක් දෙමු.
- **Correct/progress feedback:** හොඳයි! දිගටම කරමු.
- **Incorrect feedback:** කෑම කුරුල්ලා ළඟට දාමු.
- **Completion message:** හරිම හොඳයි! කුරුල්ලන් තුන්දෙනාටම කෑම ලැබුණා.

#### 🔍 රවුම් හොයමු (`shape_hunt_scene.dart`)

- **Title:** 🔍 රවුම් හොයමු
- **Initial instruction:** පින්තූරයේ රවුම් 3ක් හොයා තෝරන්න.
- **Correct/progress feedback:** හොඳයි! දිගටම හොයමු.
- **Incorrect feedback:** තව වරක් බලමු. රවුම් හැඩය හොයමු.
- **Completion message:** හරිම හොඳයි! ඔයා රවුම් තුනම හොයාගත්තා.

#### 📏 ලොකු - කුඩා (`big_small_sort_scene.dart`)

- **Title:** 📏 ලොකු - කුඩා
- **Initial instruction:** ලොකු බෙයා, ලොකු පොල් ගෙඩිය ලොකු කූඩයටත්, පොඩි ලෙමන් ගෙඩිය පොඩි බෝලය පොඩි කූඩයටත් දාමු.
- **Correct/progress feedback:** හොඳයි! දිගටම කරමු.
- **Incorrect feedback:** තව වරක් බලමු. මේක ලොකුද කුඩාද?
- **Completion message:** හරිම හොඳයි! ලොකු සහ කුඩා දේවල් හරි ලෙස වෙන් කළා.

#### 🐱 පූසාගේ මුහුණ (`build_shape_house_scene.dart`)

- **Title:** 🐱 පූසාගේ මුහුණ
- **Initial instruction:** පූසාගේ මුහුණ හදමු! හැඩතල හරි තැන්වලට දාන්න.
- **Correct/progress feedback:** හොඳයි! දිගටම මුහුණ හදමු!
- **Incorrect feedback:** ආයෙ උත්සාහ කරමු. හරි තැනට දාන්න.
- **Completion message:** පූසාගේ මුහුණ හැදුවා! ඉතාම ලස්සනයි!

---

### Shared / Reusable Default Strings (Numeracy Widgets)

These are reusable default strings defined in shared widgets, used across multiple scenes
unless a scene overrides them.

#### `completion_popup.dart`
- Default title: **හරිම හොඳයි! 🎉**
- Default subtitle: **ක්‍රියාකාරකම සම්පූර්ණයි!**
- Replay button: **ආයෙත්**
- Next button: **ඊළඟට**

#### `answer_feedback_popup.dart`
- Default next button text: **ඊළඟට  ➜**

#### `level_card.dart`
- Start button label: **ආරම්භ කරමු**

#### `math_loading_screen.dart` / `math_loading_transition.dart`
- Default loading message: **සූදානම් වෙමින්... 🎈**

#### `size_sorting_basket.dart`
- Big basket label: **ලොකු**
- Small basket label: **කුඩා**

---

## Feelings Activities (SEL)

### Feelings Home Screen (`feelings_home_screen.dart`)

- **Title:** මගේ හිත
- **Activity cards (in order):**
  1. සෙල්ලම් බඩුව බෙදාගමු
  2. උදව් කිරීම
  3. සන්සුන් වෙමු
  4. සමාව ඉල්ලමු
  5. කරුණාවන්ත වචන
  6. ගරු කරමු
  7. මට පුළුවන්
  8. යාළුවන්ට හිරිහැර නොකරමු

Three of these cards (ගරු කරමු, මට පුළුවන්, යාළුවන්ට හිරිහැර නොකරමු) embed their own
`VideoQuestionScene` configuration directly in this file. Their content is transcribed
below.

#### ගරු කරමු (embedded scene config)

- **Initial instruction:** යාළුවා කෑම ආඩුවෙන් ගෙනල්ල තිබ්බොත් ඔයා මොකද කරන්නේ?
- **Correct/progress feedback:** හරිම හොඳයි! යාළුවත් එක්ක කෑම බෙදාගන්න එක නියමයි.
- **Incorrect feedback:** තව වරක් බලමු. යාළුවා කෑම ආඩුවෙන් ගෙනල්ල තිබ්බොත් ඔයා මොකද කරන්නේ?
- **Other UI text (answer options):**
  - යාළුවත් එක්ක කෑම එක බෙදාගන්නවා
  - යාළුවට කෑම දෙන් නැතුව හිනා වෙනවා

#### මට පුළුවන් (embedded scene config)

- **Initial instruction:** එක පාරක් ඔයාට වැඩක් වැරදුනොත් ඔයා මොකක්ද කරන්න ඕන?
- **Correct/progress feedback:** හරිම හොඳයි! ආයෙත් උත්සහ කරන එක නියමයි.
- **Incorrect feedback:** තව වරක් බලමු. එක පාරක් ඔයාට වැඩක් වැරදුනොත් ඔයා මොකක්ද කරන්න ඕන?
- **Other UI text (answer options):**
  - ආයෙත් කරලා බලනවා
  - වැඩේ අත අරලා දානවා

#### යාළුවන්ට හිරිහැර නොකරමු (embedded scene config)

- **Initial instruction:** යාළුවා එයාගේ චිත්‍රයක් ඔයාට පෙන්නුවොත් ඔයා මොකද කරන්න ඕන?
- **Correct/progress feedback:** හරිම හොඳයි! යාළුවාගේ චිත්‍රයට ලස්සනයි කියන එක නියමයි.
- **Incorrect feedback:** තව වරක් බලමු. යාළුවා එයාගේ චිත්‍රයක් ඔයාට පෙන්නුවොත් ඔයා මොකද කරන්න ඕන?
- **Other UI text (answer options):**
  - යාළුවාගේ චිත්‍රයට හිනා වෙනවා
  - යාළුවාගේ චිත්‍රයට ලස්සනයි කියනවා

---

### Amali Feeling Question Scene (`amali_feeling_question_scene.dart`)

- **Initial instruction:** අමාලිට කොහොම දැනෙනවාද?
- **Correct/progress feedback:** හරිම හොඳයි! අමාලිට දුකයි.
- **Incorrect feedback:** තව වරක් බලමු. අමාලිගේ මුහුණ බලන්න.
- **Other UI text (answer choices):**
  - සතුටුයි 😄
  - දුකයි 😢
  - තරහයි 😠

---

### Kavi Choice Question Scene (`kavi_choice_question_scene.dart`)

- **Initial instruction:** කවි මොකක් කරන්න හොඳද?
- **Correct/progress feedback:** නියමයි! යාළුවන්ට සමගියෙන් සෙල්ලම් කරන්න පුළුවන්.
- **Incorrect feedback:** තව වරක් හිතමු. යාළුවාට කරුණාවෙන් උදව් කරමු.
- **Other UI text (choice options):**
  - කාර් එක සඟවන්න
  - සමගියෙන් සෙල්ලම් කරන්න
  - අමාලිට කෑ ගහන්න

---

### Kind Words Home Scene (`kind_words_home_scene.dart`)

- **Title:** කරුණාවන්ත වචන
- **Other UI text (sub-activity card titles):**
  - අහලා ඉමු
  - ස්තූතියි කියමු

#### Ask sub-scene (embedded `VideoQuestionScene` config)

- **Initial instruction:** ඔයාට යාළුවෙක්ගේ දෙයක් ඕනේ උනොත් ඔයා මොකද කරන්නේ?
- **Correct/progress feedback:** හරිම හොඳයි! යාළුවාගෙන් අහලා ගන්න එක නියමයි.
- **Incorrect feedback:** තව වරක් බලමු. ඔයාට යාළුවෙක්ගේ දෙයක් ඕනේ උනොත් ඔයා මොකද කරන්නේ?
- **Other UI text (answer options):**
  - හොරෙන් ගන්නවා
  - යාළුවාගෙන් අහලා ගන්නවා

#### Thanks sub-scene (embedded `VideoQuestionScene` config)

- **Initial instruction:** යාළුවෙක් ඔයාට දෙයක් දුන්නොත් මොකද කියන්නේ?
- **Correct/progress feedback:** හරිම හොඳයි! ස්තූතියි කියන එක නියමයි.
- **Incorrect feedback:** තව වරක් බලමු. යාළුවෙක් ඔයාට දෙයක් දුන්නොත් මොකද කියන්නේ?
- **Other UI text (answer options):**
  - ස්තූතියි
  - මට එපා

---

### Share Toy Story Scene (`share_toy_story_scene.dart`)

- **Initial instruction:**
  - කවි රතු කාර් එකෙන් සෙල්ලම් කරනවා. අමාලිටත් ඒකෙන් සෙල්ලම් කරන්න ඕනේ.
  - අමාලිට කොහොම දැනෙනවාද?
- **Correct/progress feedback:** හරිම හොඳයි! අමාලිට දුකයි.
- **Incorrect feedback:** තව වරක් බලමු. අමාලිගේ මුහුණ බලන්න.
- **Other UI text (answer choices):**
  - සතුටුයි 😄
  - දුකයි 😢
  - තරහයි 😠

---

### Share Toy Happy Ending Scene (`share_toy_happy_ending_scene.dart`)

- **Other UI text (narration):**
  - මෙන්න මෙහෙමයි යාළුවෝ දෙන්නා සමගියෙන් සෙල්ලම් කළේ

---

### Calm Down Video Scene (`calm_down_video_scene.dart`)

No Sinhala UI strings found (all content passed in via parameters from elsewhere /
not hardcoded in this file).

---

### Help Friend Video Scene (`help_friend_video_scene.dart`)

- **Initial instruction:** යාළුවා වැටුණා නම් ඔයා මොකද කරන්නේ?
- **Correct/progress feedback:** හරිම හොඳයි! යාළුවාට උදව් කරන එක නියමයි.
- **Incorrect feedback:** තව වරක් බලමු. යාළුවා වැටුණා නම් ඔයා මොකද කරන්නේ?
- **Other UI text (answer choices):**
  - උදව් කරනවා
  - උදව් නොකර දුවනවා
  - සිනාසෙනවා

---

### Share Toy Video Scene (`share_toy_video_scene.dart`)

- **Initial instruction:** සතුටු මුහුණ කොයිකද? තෝරන්න.
- **Correct/progress feedback:** හරිම හොඳයි! මේක තමයි සතුටු මුහුණ.
- **Incorrect feedback:** තව වරක් බලමු. සතුටු මුහුණ කොයිකද?
- **Other UI text (answer choices):**
  - සතුටුයි
  - දුකයි
  - තරහයි
  - බයයි

---

### Sorry Video Scene (`sorry_video_scene.dart`)

- **Initial instruction:** ඔයා අතින් වැරැද්දක් උනොත් ඔයා මොකද කරන්නේ?
- **Correct/progress feedback:** හරිම හොඳයි! සමාව ඉල්ලන එක නියමයි.
- **Incorrect feedback:** තව වරක් බලමු. ඔයා අතින් වැරැද්දක් උනොත් ඔයා මොකද කරන්නේ?
- **Other UI text (answer choices):**
  - සමාව ඉල්ලනවා
  - හිනා වෙනවා

---

### Video Question Scene (`video_question_scene.dart`)

Generic/reusable scene — all displayed Sinhala text (question, feedback, answer
labels) is injected via constructor parameters from the calling scenes above. No
hardcoded Sinhala UI strings of its own.

---

### Shared / Reusable Default Strings (SEL Widgets)

#### `sel_reward_popup.dart`
- Completion message: **ඔයා එක කළා!**
- Back button label (returns to feelings home): **මගේ හිත වෙත**

All other SEL widget/model files (`photo_answer_card.dart`, `sel_points_card.dart`,
`story_image_card.dart`, `heart_progress_widget.dart`, `sel_completion.dart`,
`sel_summary.dart`, `sel_attempt.dart`, `sel_progress.dart`, `sel_service.dart`)
contain no hardcoded Sinhala UI strings.
