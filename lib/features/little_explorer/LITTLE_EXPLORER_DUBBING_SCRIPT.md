# Little Explorer — Voice Dubbing Script (Sinhala)

Voice-over script for every zone and activity in Little Explorer, so children who
cannot yet read can hear titles, prompts, instructions, quiz questions and answer
options read aloud instead.

**How to use this document**
- Each row is one line of on-screen text that a child sees during Little Explorer.
- `ID` = the audio filename this line already uses in the app code (with the
  `assets/audio/little_explorer/sinhala/` folder prefix and the file extension
  stripped off), or a suggested new filename when nothing is recorded yet.
- **Already has an ID that looks like a real file path** (e.g.
  `nature_detective/natural_vs_manmade/natural_vs_manmade_q1`) → **already
  recorded.** Use this script to double-check the recorded wording still matches
  the text shown here; re-record only if it drifted.
- **`[NEEDS RECORDING]`** → no audio file exists in the code for this line yet.
  Record a new clip and save it at the suggested path.
- **English meaning** = a faithful translation of the Sinhala (not necessarily
  identical to the developer's own English label in the code).
- **Say it like** = delivery direction for the voice artist.
- **When it plays** = the moment in the game the line appears.

**Tone for the whole script:** warm, curious narrator voice, like a friendly
science-and-nature guide for ages 3–6 — a little wonder in the voice, unhurried,
smiling. Questions ("කොහෙන් ලැබෙයිද?", "මොකද වෙන්නේ?") should sound genuinely
curious, not like a test. "හරි", "නියමයි", "හරිම හොඳයි" lines = warm and
celebratory. Safety/eco lines (mosquitoes, hygiene, electricity-adjacent topics
in other features) should sound caring, not scary.

> **Note on shared clips:** in a few activities, two different on-screen options
> (e.g. the correct and incorrect answer in a quiz) currently point at the
> *same* recorded file (typically a generic "here are the options" clip rather
> than two separate option read-outs). Where you see the same ID repeating
> across two rows below, that's not a copy-paste error in this document — it's
> what the app code currently does. Flag these to the studio; ideally each
> option gets its own clip.

> No runtime-substituted **[DYNAMIC]** lines (like numeracy's changing counts)
> were found in Little Explorer — every line below is fixed text.

---

## 🍃 Zone 1 — Nature Detective (`nature_detective`)
*Theme: observing plants, animals, leaves and the surroundings around us.*

### Zone introduction

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `nature_detective/nature_detective` | ස්වභාවික ගවේෂකයා | Nature Detective | Zone title, menu card / zone intro | Inviting, warm |
| `nature_detective/nature_detective_des` | පැළ, සතුන්, කොළ සහ වටපිටාව නිරීක්ෂණය කරමු. | Let's observe plants, animals, leaves and our surroundings. | Zone intro description | Warm, curious |

### Activity 1.1 — අපිම හදපු දේවල් හඳුනාගමු (Natural vs Man-made) — `leaf_living_sort`

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `leaf_living_sort_tile` [NEEDS RECORDING] | දේවල් | Things | Tile label on zone map | Simple, clear |
| [NEEDS RECORDING] | වටපිටාවේ දේවල් පොළොවෙන් ලැබෙනවාද අපි හදනවාද බලමු. | Let's see whether the things around us come from the earth, or we make them. | Activity description (before start) | Curious |
| `nature_detective/natural_vs_manmade/natural_vs_manmade_title1` | අපිම හදපු දේවල් හඳුනාගමු | Let's identify the things we ourselves made | Activity title / intro narration | Inviting |
| `nature_detective/natural_vs_manmade/natural_vs_manmade_ins` | මේ දේ පොළොවෙන් ලැබෙන දෙයක්ද? අපිම හදපු දෙයක්ද? බලලා දමමු. | Is this something that comes from nature, or something we made ourselves? Let's look and sort it. | Prompt, start of activity | Curious, inviting |
| `nature_detective/natural_vs_manmade/natural_vs_manmade_ins` | දේවල් හරි කූඩයට ඇදලා දමන්න. | Drag the things into the correct basket. | Sorting instruction | Clear instruction |
| `nature_detective/natural_vs_manmade/natural_vs_manmade_q1` | කොළය කොහෙන් ලැබෙයිද? | Where does a leaf come from? | Video quiz, question 1 | Curious, questioning |
| `nature_detective/natural_vs_manmade/natural_vs_manmade_options` | පොළොවෙන් | From nature | Q1 option (correct) | Clear, cheerful |
| `nature_detective/natural_vs_manmade/natural_vs_manmade_options` | අපි හදනවා | We make it | Q1 option (incorrect) | Clear |
| `nature_detective/natural_vs_manmade/natural_vs_manmade_q2` | පුටුව කොහොම ලැබෙයිද? | How do we get a chair? | Video quiz, question 2 | Curious |
| `nature_detective/natural_vs_manmade/natural_vs_manmade_q2_options` | අපි හදනවා | We make it | Q2 option (correct) | Clear, cheerful |
| `nature_detective/natural_vs_manmade/natural_vs_manmade_q2_options` | පොළොවෙන් | From nature | Q2 option (incorrect) | Clear |
| `nature_detective/natural_vs_manmade/natural_vs_manmade_category` | පොළොවෙන් ලැබෙන දේවල් | Things that come from nature | Sorting basket 1 label | Clear, cheerful |
| `nature_detective/natural_vs_manmade/natural_vs_manmade_category2` | අපිම හදපු දේවල් | Things we made ourselves | Sorting basket 2 label | Clear, cheerful |
| `nature_detective/natural_vs_manmade/natural_vs_manmade_tree` | ගස | Tree | Sortable item | Simple, friendly |
| `nature_detective/natural_vs_manmade/natural_vs_manmade_flower` | මල් | Flowers | Sortable item | Simple, friendly |
| `nature_detective/natural_vs_manmade/natural_vs_manmade_water` | වතුර | Water | Sortable item | Simple, friendly |
| `nature_detective/natural_vs_manmade/natural_vs_manmade_chair` | පුටුව | Chair | Sortable item | Simple, friendly |
| `nature_detective/natural_vs_manmade/natural_vs_manmade_bus` | බස් රථය | Bus | Sortable item | Simple, friendly |

### Activity 1.2 — පැළයට ඕනෑ මොනවාද? (What does a plant need?) — `plant_needs`

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `nature_detective/plant_needs/plant_needs_title2` | පැළයට ඕනෑ මොනවාද? | What does a plant need? | Activity title | Curious, warm |
| `plant_needs_tile` [NEEDS RECORDING] | පැළ | Plant | Tile label on zone map | Simple |
| [NEEDS RECORDING] | පැළ වර්ධනයට අවශ්‍ය දේ තෝරමු. | Let's pick what's needed for a plant to grow. | Activity description | Inviting |
| `nature_detective/plant_needs/plant_needs_prompt` | පැළයට වතුර, හිරු එළිය සහ පස් ඕනේ. හරි දේ තෝරමු. | A plant needs water, sunlight and soil. Let's pick the right things. | Prompt, start of activity | Warm, informative |
| `nature_detective/plant_needs/plant_needs_instruction` | පැළයට උදව් කරන දේවල් කොළ පැත්තට දමන්න. | Put the things that help the plant on the green side. | Sorting instruction | Clear instruction |
| `nature_detective/plant_needs/plant_needs_q1` | පැළයට ජීවිතය දෙන්නේ... | What gives life to a plant... | Video quiz, question 1 | Curious |
| `nature_detective/plant_needs/plant_needs_options_q1` | වතුර | Water | Q1 option (correct) | Clear, cheerful |
| `nature_detective/plant_needs/plant_needs_options_q1` | ගිනි | Fire | Q1 option (incorrect) | Clear |
| `nature_detective/plant_needs/plant_needs_q2` | හිරු පැළයට... | Sunlight for a plant is... | Video quiz, question 2 | Curious |
| `nature_detective/plant_needs/plant_needs_options_q2` | හොඳයි | Good | Q2 option (correct) | Clear, cheerful |
| `nature_detective/plant_needs/plant_needs_options_q2` | ඕනෑ නෑ | Not needed | Q2 option (incorrect) | Clear |
| `nature_detective/plant_needs/plant_needs_category1` | පැළයට උදව් කරයි | Helps the plant | Sorting basket 1 label | Clear, cheerful |
| `nature_detective/plant_needs/plant_needs_category2` | ඕනෑ නැහැ | Not needed | Sorting basket 2 label | Clear |
| `nature_detective/plant_needs/plant_needs_category2_water` | වතුර | Water | Sortable item | Simple, friendly |
| `nature_detective/plant_needs/plant_needs_category2_sun` | හිරු එළිය | Sunlight | Sortable item | Simple, friendly |
| `nature_detective/plant_needs/plant_needs_category2_soil` | පස් | Soil | Sortable item | Simple, friendly |
| `nature_detective/plant_needs/plant_needs_category2_plastic` | ප්ලාස්ටික් | Plastic | Sortable item | Simple, friendly |
| `nature_detective/plant_needs/plant_needs_category2_smoke` | දුම් | Smoke | Sortable item | Simple, friendly |

### Activity 1.3 — කැලෑ සතෙක්ද? සුරතල් සතෙක්ද? (Wild animal or pet?) — `wild_or_domestic`

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `nature_detective/wild_or_domestic/wild_or_domestic_title` | කැලෑ සතෙක්ද? සුරතල් සතෙක්ද? | Is it a wild animal, or a pet? | Activity title | Curious |
| `wild_or_domestic_tile` [NEEDS RECORDING] | සතුන් | Animals | Tile label on zone map | Simple |
| [NEEDS RECORDING] | වීඩියෝවේ දකින සතුන් කැලෑ සතුන්ද සුරතල් සතුන්ද කියා වර්ග කරමු. | Let's sort the animals we see in the video into wild animals or pets. | Activity description | Inviting |
| `nature_detective/wild_or_domestic/wild_or_domestic_prompt` | සතුන් බලමු. ඒවා කැලෑ සතුන්ද? සුරතල් සතුන්ද? | Let's look at the animals. Are they wild animals, or pets? | Prompt, start of activity | Curious |
| `nature_detective/wild_or_domestic/wild_or_domestic_instruction` | සතුන් නිවැරදි පැත්තට ඇද දමන්න. | Drag the animals to the correct side. | Sorting instruction | Clear instruction |
| `nature_detective/wild_or_domestic/wild_or_domestic_q1` | වීඩියෝවේ සතුන් ඉන්නේ... | The animals in the video live in... | Video quiz, question 1 | Curious |
| `nature_detective/wild_or_domestic/wild_or_domestic_q1_options` | ස්වභාවික පරිසරයේ | In a natural habitat | Q1 option (correct) | Clear, cheerful |
| `nature_detective/wild_or_domestic/wild_or_domestic_q1_options` | කඩයක | In a shop | Q1 option (incorrect) | Clear |
| `nature_detective/wild_or_domestic/wild_or_domestic_q2` | සිංහයා වාසය කරන්නේ... | The lion lives in... | Video quiz, question 2 | Curious |
| `nature_detective/wild_or_domestic/wild_or_domestic_q2_options` | වනාන්තරයේ | The forest | Q2 option (correct) | Clear, cheerful |
| `nature_detective/wild_or_domestic/wild_or_domestic_q2_options` | ගෙදර | At home | Q2 option (incorrect) | Clear |
| `nature_detective/wild_or_domestic/wild_or_domestic_category_01` | කැලෑ සතුන් | Wild animals | Sorting basket 1 label | Clear, cheerful |
| `nature_detective/wild_or_domestic/wild_or_domestic_category_02` | සුරතල් සතුන් | Pets | Sorting basket 2 label | Clear, cheerful |
| `nature_detective/wild_or_domestic/wild_or_domestic_lion` | සිංහයා | Lion | Sortable item | Simple, friendly |
| `nature_detective/wild_or_domestic/wild_or_domestic_monkey` | වඳුරා | Monkey | Sortable item | Simple, friendly |
| `nature_detective/wild_or_domestic/wild_or_domestic_elephant` | අලියා | Elephant | Sortable item | Simple, friendly |
| `nature_detective/wild_or_domestic/wild_or_domestic_dog` | බල්ලා | Dog | Sortable item | Simple, friendly |
| `nature_detective/wild_or_domestic/wild_or_domestic_cat` | පූසා | Cat | Sortable item | Simple, friendly |
| `nature_detective/wild_or_domestic/wild_or_domestic_cock` | කුකුළා | Rooster | Sortable item | Simple, friendly |

---

## 🐝 Zone 2 — Learn About Animals (`animal_body_parts`)
*Theme: identifying animal body parts and what they do.*

### Zone introduction

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `nature_detective/learn_about_animals/learn_about_animals` | සතුන් හඳුනා ගැනීමු | Let's learn to identify animals | Zone title / zone intro | Inviting, warm |
| [NEEDS RECORDING] | සතුන්ගේ ශරීර කොටස් හඳුනාගෙන ඒවා ගැන ඉගෙන ගනිමු. | Let's identify animals' body parts and learn about them. | Zone intro description | Warm, curious |

### Activity 2.1 — මී මැස්සා (Bee) — `bee_body_parts`
*(Hotspot labels below already cover the tappable body-part audio for this animal-exploration screen.)*

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| [NEEDS RECORDING] | මී මැස්සා | Bee | Activity title | Friendly |
| [NEEDS RECORDING] | මී මැස්සාගේ ශරීර කොටස් ගැන ඉගෙන ගනිමු. | Let's learn about the bee's body parts. | Activity description | Warm, curious |
| `hurt-animals/bee` | මී මැස්සාගේ ශරීර කොටස් මත ඔබන්න. | Tap on the bee's body parts. | Prompt, start of activity / video intro audio | Inviting |
| `hurt-animals/wings` | පියාපත් | Wings | Tap hotspot: wings | Simple, friendly |
| `hurt-animals/antena-help` | ඇන්ටෙනා | Antenna | Tap hotspot: antenna | Simple, friendly |
| `hurt-animals/kaduwa` | කටුව | Stinger | Tap hotspot: stinger | Simple, friendly, then cautionary |

> **Note:** the stinger hotspot also plays a second existing clip,
> `hurt-animals/warn.mp3`, right after the label — presumably a short safety
> reminder about the stinger. Its script text isn't stored anywhere in the
> Dart source, so it can't be quoted verbatim here; check the file itself (or
> re-record it) to confirm the wording, e.g. something like "ප්‍රවේශමෙන්! මේකෙන් අනිත් සතුන්ට තුවාල විය හැක."

### Activity 2.2 — මීයා (Rat) — `rat_body_parts`

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| [NEEDS RECORDING] | මීයා | Rat | Activity title | Friendly |
| [NEEDS RECORDING] | මීයාගේ ශරීර කොටස් ගැන ඉගෙන ගනිමු. | Let's learn about the rat's body parts. | Activity description | Warm, curious |
| `hurt-animals/rat` | මීයාගේ ශරීර කොටස් මත ඔබන්න. | Tap on the rat's body parts. | Prompt, start of activity / video intro audio | Inviting |
| `hurt-animals/rat-nose` | නාසය | Nose | Tap hotspot: nose | Simple, friendly |
| `hurt-animals/rat-waligaya` | වලිගය | Tail | Tap hotspot: tail | Simple, friendly |
| `hurt-animals/rat-legs` | පාද | Legs | Tap hotspot: legs | Simple, friendly |
| `hurt-animals/rat-ear` | කන | Ear | Tap hotspot: ear | Simple, friendly |

> **Note:** `hurt-animals/rat-warn.mp3` plays on completion but has no literal
> script text in the source — likely a closing cheer or a small safety note;
> confirm wording by listening to the existing file before re-recording.

---

## 🌦️ Zone 3 — Weather Watcher (`weather_watcher`)
*Theme: looking at the sky and learning about rain, sun, clouds and wind.*

### Zone introduction

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `weather_watcher_title` [NEEDS RECORDING] | අද කාලගුණය | Today's Weather | Zone title | Inviting, warm |
| `weather_watcher_description` [NEEDS RECORDING] | අහස බලලා වැසි, හිරු, වලාකුළු සහ සුළඟ හඳුනා ගනිමු. | Let's look at the sky and learn to recognise rain, sun, clouds and wind. | Zone intro description | Warm, curious |

### Activity 3.1 — අද අහස කොහොමද? (How is the sky today?) — `today_weather`

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `today_weather_title` | අද අහස කොහොමද? | How is the sky today? | Activity title | Curious |
| [NEEDS RECORDING] | අද කාලගුණ ස්ටිකරය තෝරා කුඩා විස්තරයක් කියමු. | Let's pick today's weather sticker and say a short description. | Activity description | Inviting |
| `today_weather_prompt` | අපි ජනේලයෙන් හෝ මිදුලෙන් අහස බලමු. අද අහස කොහොමද? | Let's look at the sky from the window or the yard. How is the sky today? | Prompt, start of activity | Curious, warm |
| `today_weather_question` | අද කාලගුණය තෝරන්න. | Pick today's weather. | Question before options | Clear, inviting |
| `today_weather_option_sunny` | හිරුයි | Sunny | Weather option | Bright, cheerful |
| `today_weather_option_cloudy` | වලාකුළුයි | Cloudy | Weather option | Calm |
| `today_weather_option_rainy` | වැස්සයි | Rainy | Weather option | Calm |
| `today_weather_option_windy` | සුළඟයි | Windy | Weather option | Playful |
| `today_weather_reflection` [NEEDS RECORDING] | මම අද අහස නිරීක්ෂණය කළා. | I observed the sky today. | Reflection line, end of activity | Proud, satisfied |

### Activity 3.2 — වැසි දවසේ වෙන දේ (What happens on a rainy day) — `rainy_day_effects`

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `rainy_day_effects_` | වැසි දවසේ වෙන දේ | What happens on a rainy day | Activity title | Curious |
| [NEEDS RECORDING] | වැසි වැටෙන විට සිදුවන දේ තෝරමු. | Let's pick what happens when it rains. | Activity description | Inviting |
| `rainy_day_effects_quiz_prompt` | වැස්ස වැටුණාම පරිසරයේ වෙනස්කම් මොනවාද? | What changes happen in the surroundings when it rains? | Prompt, start of activity | Curious |
| `rainy_day_effects_quiz_prompt` | වැස්සට සම්බන්ධ දේ වැසි පැත්තට දමන්න. | Put the things related to rain on the rain side. | Sorting instruction | Clear instruction |
| `rainy_day_effects_quiz_v_q1` | වැස්සෙන් පිටිය... | Because of the rain, the yard gets... | Video quiz, question 1 | Curious |
| `rainy_day_effects_quiz_q1_option_wet` | තෙත් වෙයි | Wet | Q1 option (correct) | Clear, cheerful |
| `rainy_day_effects_quiz_q1_options` | වියළෙයි | Dry | Q1 option (incorrect) | Clear |
| `rainy_day_effects_quiz_v_q2` | වැස්ස පැළට... | Rain for a plant is... | Video quiz, question 2 | Curious |
| `rainy_day_effects_quiz_q2_option_not_needed` | හොඳයි | Good | Q2 option (correct) | Clear, cheerful |
| `rainy_day_effects_quiz_q2_option_not_needed` | ඕනෑ නෑ | Not needed | Q2 option (incorrect) | Clear |
| `rainy_day_effects_category_happens` | වැස්සෙන් වෙන දේ | Things that happen because of rain | Sorting basket 1 label | Clear, cheerful |
| `rainy_day_effects_category_other` | වෙනත් දේ | Other things | Sorting basket 2 label | Clear, cheerful |
| `rainy_day_effects_item_wet_clothes` | තෙත් ඇඳුම් | Wet clothes | Sortable item | Simple, friendly |
| `rainy_day_effects_item_water_for_plants` | පැළට වතුර | Water for the plant | Sortable item | Simple, friendly |
| `rainy_day_effects_item_dry_soil` | වියළි වැලි | Dry soil | Sortable item | Simple, friendly |

> Note: `rainy_day_effects_quiz_q2_option_not_needed.mp3` is reused for both the
> "Good" and "Not needed" options in Q2 in the current code — flag for the
> studio to split into two distinct clips.

---

## 🌱 Zone 4 — Plant Growth Lab (`plant_lab`)
*Theme: planting a seed and observing how it changes over time.*

### Zone introduction

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `seed_diary_main` | පැළ පරීක්ෂණාගාරය | Plant Growth Lab | Zone title / zone intro | Inviting, warm |
| [NEEDS RECORDING] | බීජයක් සිටුවලා වෙනස්කම් නිරීක්ෂණය කරමු. | Let's plant a seed and observe the changes. | Zone intro description | Warm, curious |

### Activity 4.1 — මගේ බීජ දිනපොත (My Seed Diary) — `seed_diary`

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `seed_diary` | මගේ බීජ දිනපොත | My Seed Diary | Activity title | Warm, inviting |
| [NEEDS RECORDING] | බීජයක් සිටුවලා වෙනස්කම් නිරීක්ෂණය කරමු. | Let's plant a seed and observe the changes. | Activity description | Warm |
| `seed_diary_plant_transition` | බීජයට වතුර දුන්නොත් මොකද වෙයි කියලා හිතනවාද? | What do you think will happen if we give the seed some water? | Prompt, start of activity | Curious, wondering |
| `seed_diary_question` [NEEDS RECORDING] | අද පැළයේ වෙනස කුමක්ද? | What changed in the plant today? | Daily observation question | Curious |
| `seed_diary_see_differences` | උස වුණා | Grew taller | Observation option | Cheerful |
| `seed_diary_plant_transition` | කොළ වැඩි වුණා | Got more leaves | Observation option | Cheerful |
| `seed_diary_see_differences` | වෙනසක් නැහැ | No change | Observation option | Gentle, reassuring |
| `seed_diary_plant_transition` | මගේ පැළය ගැන මම නැවත බලනවා. | I'll check on my plant again. | Reflection line | Warm, hopeful |

#### Seed Diary flow screens — additional on-screen text (no recorded Sinhala audio yet)
*These strings live in the `seed_diary_*_screen.dart` files rather than the data file above. None of them
currently have a Sinhala audio file wired up (only Tamil/English are spoken via text-to-speech), so every
row below is `[NEEDS RECORDING]`.*

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `seed_diary_intro_button` [NEEDS RECORDING] | බීජය සිටුවමු | Let's plant a seed | Intro screen — start button | Inviting, playful |
| `seed_diary_instruction_title` [NEEDS RECORDING] | බීජය සිටුවමු | Let's plant it | Instruction screen — title bar | Inviting |
| `seed_diary_step_1` [NEEDS RECORDING] | කුඩා බඳුනක් ගන්න. | Take a small pot. | Instruction screen — step 1/6 | Clear, gentle |
| `seed_diary_step_2` [NEEDS RECORDING] | පස් ටිකක් දමන්න. | Add a bit of soil. | Instruction screen — step 2/6 | Clear, gentle |
| `seed_diary_step_3` [NEEDS RECORDING] | බීජයක් දමන්න. | Put in a seed. | Instruction screen — step 3/6 | Clear, gentle |
| `seed_diary_step_4` [NEEDS RECORDING] | වතුර ටිකක් දමන්න. | Add a little water. | Instruction screen — step 4/6 | Clear, gentle |
| `seed_diary_step_5` [NEEDS RECORDING] | හිරු එළිය ලැබෙන තැනක තබන්න. | Place it somewhere it gets sunlight. | Instruction screen — step 5/6 | Clear, gentle |
| `seed_diary_step_6` [NEEDS RECORDING] | දින කිහිපයක් හොඳින් බලමු. | Let's watch it carefully for a few days. | Instruction screen — step 6/6 | Warm, anticipating |
| `seed_diary_next_button` [NEEDS RECORDING] | ඊළඟට | Next | Instruction screen — Next button (steps 1–5) | Simple, upbeat |
| `seed_diary_finished_planting` [NEEDS RECORDING] | මම බීජය සිටුවා අවසන් | I've finished planting the seed | Instruction screen (last step) / Prediction screen — confirm button | Proud, upbeat |
| `seed_diary_prediction_title` [NEEDS RECORDING] | අනුමානය | Prediction | Prediction screen — title bar | Curious |
| `seed_diary_prediction_question` [NEEDS RECORDING] | බීජයට වතුර දුන්නොත් මොකද වෙන්නේ? | What will happen if we give the seed some water? | Prediction screen — question | Curious, wondering |
| `seed_diary_prediction_success` [NEEDS RECORDING] | නියමයි! බීජය සිටුවා අවසන්. | Great! The seed is planted. | Prediction screen — success dialog | Celebratory |
| `seed_diary_view_calendar` [NEEDS RECORDING] | කැලැන්ඩරය බලන්න | View the calendar | Success dialog — button (both prediction & observation flows) | Upbeat, inviting |
| `seed_diary_seed_planted_label` [NEEDS RECORDING] | බීජය සිටුවා ඇත | Seed has been planted | Stored record label shown on calendar/observation card | Warm, matter-of-fact |
| `seed_diary_observation_title` [NEEDS RECORDING] | අද වෙනස | Today's change | Observation screen — title bar | Curious |
| `seed_diary_save_observation` [NEEDS RECORDING] | නිරීක්ෂණය සුරකින්න | Save the observation | Observation screen — save button | Clear, encouraging |
| `seed_diary_observation_success` [NEEDS RECORDING] | නියමයි! අද නිරීක්ෂණය සුරක්ෂිතයි. | Great! Today's observation is saved. | Observation screen — success dialog | Celebratory |
| `seed_diary_check_again_later` [NEEDS RECORDING] | නැවත පැළය බලන්න | Check the plant again | Success dialog — secondary button | Gentle, inviting |
| `seed_diary_add_details` [NEEDS RECORDING] | විස්තර එකතු කරන්න (විකල්ප) | Add details (optional) | Observation form — section heading | Neutral, informative |
| `seed_diary_note_hint` [NEEDS RECORDING] | සටහනක්... | A note... | Observation form — note field placeholder | Neutral |
| `seed_diary_leaf_count_label` [NEEDS RECORDING] | කොළ ගණන | Number of leaves | Observation form — field label | Neutral, clear |
| `seed_diary_height_label` [NEEDS RECORDING] | උස | Height | Observation form — field label | Neutral, clear |
| `seed_diary_height_small` [NEEDS RECORDING] | කුඩායි | Small | Height chip option | Simple |
| `seed_diary_height_medium` [NEEDS RECORDING] | මධ්‍යම | Medium | Height chip option | Simple |
| `seed_diary_height_tall` [NEEDS RECORDING] | උසයි | Tall | Height chip option | Simple |
| `seed_diary_photo_label` [NEEDS RECORDING] | ඡායාරූපය | Photo | Observation form — field label | Neutral, clear |
| `seed_diary_camera_button` [NEEDS RECORDING] | කැමරාව | Camera | Observation form — photo source button | Simple |
| `seed_diary_gallery_button` [NEEDS RECORDING] | ගැලරිය | Gallery | Observation form — photo source button | Simple |
| `seed_diary_add_today` [NEEDS RECORDING] | අද සටහන | Today's entry | Calendar screen — floating "add" button | Upbeat, inviting |
| `seed_diary_growth_timeline` [NEEDS RECORDING] | වර්ධන ගමන | Growth journey | Calendar screen — timeline section heading | Warm, proud |

---

## 💧 Zone 5 — Water Explorer (`water_explorer`)
*Theme: testing what floats, what sinks, and how water changes.*

### Zone introduction

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `water_explorer_title` [NEEDS RECORDING] | වතුර ගවේෂකයා | Water Explorer | Zone title | Inviting, warm |
| `water_explorer_description` [NEEDS RECORDING] | පාවෙන දේ, ගිලෙන දේ සහ වතුරේ වෙනස්කම් පරීක්ෂා කරමු. | Let's test things that float, things that sink, and changes in water. | Zone intro description | Warm, curious |

### Activity 5.1 — පාවෙයිද? ගිලෙයිද? (Does it float? Does it sink?) — `float_or_sink`

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `float_or_sink` | පාවෙයිද? ගිලෙයිද? | Does it float? Does it sink? | Activity title | Curious, playful |
| `float_or_sink_tile` [NEEDS RECORDING] | පාවීම | Floating | Tile label on zone map | Simple |
| [NEEDS RECORDING] | කොළ, ගල්, කඩදාසි බෝට්ටුව වතුරේ පරීක්ෂා කරමු. | Let's test a leaf, rocks and a paper boat in water. | Activity description | Inviting |
| `float_or_sink_test` | මේ දේ වතුරේ පාවෙයිද? ගිලෙයිද? මුලින්ම හිතමු, පසුව පරීක්ෂා කරමු. | Will this float or sink in the water? Let's guess first, then test it. | Prompt, start of activity | Curious, playful |
| `float_or_sink_quiz_q1` | කඩදාසි බෝට්ටුව වතුරේ... | The paper boat in water... | Video quiz, question 1 | Curious |
| `float_or_sink_quiz_q1_paper_boat` | පාවෙයි | Floats | Q1 option (correct) | Clear, cheerful |
| `float_or_sink_quiz_q1_paper_boat_options` | ගිලෙයි | Sinks | Q1 option (incorrect) | Clear |
| `float_or_sink_quiz_q2` | ගල් වතුරේ දැම්මොත්... | If we put rocks in the water... | Video quiz, question 2 | Curious |
| `float_or_sink_quiz_q2_options` | ගිලෙයි | Sinks | Q2 option (correct) | Clear, cheerful |
| `float_or_sink_quiz_q2_options` | පාවෙයි | Floats | Q2 option (incorrect) | Clear |
| `float_or_sink_item_leaf` | කොළය | The leaf | Test object | Simple, friendly |
| `float_or_sink_item_rocks` | ගල් | Rocks | Test object | Simple, friendly |
| `float_or_sink_item_paper_boat` | කඩදාසි බෝට්ටුව | Paper boat | Test object | Simple, friendly |
| `float_or_sink_item_coin` | කාසිය | Coin | Test object | Simple, friendly |
| `ui_strings/floats` | පාවෙයි | Floats | Generic "result: float" label *(inferred wording — same word used in the quiz options above)* | Cheerful |
| `ui_strings/sinks` | ගිලෙයි | Sinks | Generic "result: sink" label *(inferred wording — same word used in the quiz options above)* | Cheerful |
| `float_or_sink_q1_ac01` | පරීක්ෂා කළාම මොකද වුණේ? | What happened when we tested it? | Result question, after prediction | Curious, encouraging |

---

## 🔦 Zone 6 — Shadow and Light Lab (`shadow_light`)
*Theme: the sun, moon, stars, light and shadows.*

### Zone introduction

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `shadow_light_title` [NEEDS RECORDING] | ආලෝකය සහ සෙවන | Light and Shadow | Zone title | Inviting, warm |
| `shadow_light_description` [NEEDS RECORDING] | හිරු, සඳ, තරු, ආලෝකය සහ සෙවන ගැන බලමු. | Let's learn about the sun, moon, stars, light and shadows. | Zone intro description | Warm, curious |

### Activity 6.1 — දවල්ද? රෑද? (Day or night?) — `day_night_sort`

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `day_night_sort_title` | දවල්ද? රෑද? | Day or night? | Activity title | Curious, playful |
| [NEEDS RECORDING] | දවල් සහ රෑ සිදුවන දේ වර්ග කරමු. | Let's sort things that happen during the day and at night. | Activity description | Inviting |
| `day_night_sort_prompt` | හිරු දවල්ට. සඳ සහ තරු රෑට. අපි හරි තැනට දමමු. | Sun during the day. Moon and stars at night. Let's put them in the right place. | Prompt, start of activity | Warm, informative |
| `day_night_sort_instruction` | දේවල් දවල්/රෑ පැත්තට ඇද දමන්න. | Drag things to the day or night side. | Sorting instruction | Clear instruction |
| `day_night_sort_quiz_q1` | හිරු පායලා තියෙන්නේ... | The sun shines during... | Video quiz, question 1 | Curious |
| `day_night_sort_quiz_q1_option_daytime` | දවල්ට | Daytime | Q1 option (correct) | Clear, cheerful |
| `day_night_sort_quiz_q1_option_night` | රෑට | Night | Q1 option (incorrect) | Clear |
| `day_night_sort_quiz_q2` | අපි නිදාගන්නේ... | We sleep during... | Video quiz, question 2 | Curious |
| `day_night_sort_quiz_q2_option_night` | රෑට | Night | Q2 option (correct) | Clear, cheerful |
| `day_night_sort_quiz_q2_option_daytime` | දවල්ට | Daytime | Q2 option (incorrect) | Clear |
| `day_night_sort_category_day` | දවල් | Day | Sorting basket 1 label | Bright, cheerful |
| `day_night_sort_category_night` | රෑ | Night | Sorting basket 2 label | Calm, soothing |
| `day_night_sort_item_sun` | හිරු | Sun | Sortable item | Simple, friendly |
| `day_night_sort_item_play` | සෙල්ලම් | Playing | Sortable item | Simple, friendly |
| `day_night_sort_item_moon` | සඳ | Moon | Sortable item | Simple, friendly |
| `day_night_sort_item_stars` | තරු | Stars | Sortable item | Simple, friendly |
| `day_night_sort_item_sleep` | නිදාගැනීම | Sleeping | Sortable item | Simple, friendly |

### Activity 6.2 — සෙවන රූකඩය (Shadow Puppet) — `shadow_puppet`

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `shadow_puppet_title` | සෙවන රූකඩය | Shadow Puppet | Activity title | Playful, curious |
| [NEEDS RECORDING] | වැඩිහිටියෙකු සමඟ අත් සෙවනක් හදා බලමු. | Let's make a hand shadow with an adult. | Activity description | Inviting |
| `shadow_puppet_prompt` | අපි ආලෝකයක් ඉදිරියේ අත තබලා සෙවනක් හැදෙන්නේ කොහොමද බලමු. | Let's put our hand in front of a light and see how a shadow forms. | Prompt, start of activity | Curious, wondering |
| `shadow_puppet_material_torch` | ටෝච් එකක් | A torch | Materials list | Simple, friendly |
| `shadow_puppet_material_wall` | බිත්තියක් | A wall | Materials list | Simple, friendly |
| `shadow_puppet_material_adult_help` | වැඩිහිටි සහාය | An adult's help | Materials list | Simple, friendly |
| `shadow_puppet_step_1` | බිත්තියකට ආලෝකය දමන්න. | Shine the light on a wall. | Step 1/4 | Clear, gentle |
| `shadow_puppet_step_2` | අත ආලෝකය ඉදිරියට ගෙන යන්න. | Move your hand in front of the light. | Step 2/4 | Clear, gentle |
| `shadow_puppet_step_3` | සෙවන ලොකු/පොඩි වෙන හැටි බලන්න. | Watch how the shadow gets bigger and smaller. | Step 3/4 | Curious, playful |
| `shadow_puppet_step_4` | ඔයාගේ සෙවන රූකඩයට නමක් දෙන්න. | Give your shadow puppet a name. | Step 4/4 | Playful, inviting |
| `shadow_puppet_share` | මගේ සෙවන රූකඩය ගැන මම කියනවා. | I'll tell you about my shadow puppet. | Share/reflection line | Proud, cheerful |

**Puppet gallery page** (after step 4) — a grid of hand-shadow photos; the child
taps one and hears its name and how to make it. Each row below is one clip
covering the animal name *and* its how-to line, in that order.

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `shadow_puppet_puppets_hint` [NEEDS RECORDING] | රූකඩයක් තට්ටු කරලා හදන හැටි බලමු! | Let's tap a puppet and see how to make it! | Puppet gallery page opens | Inviting, playful |
| `shadow_puppet_dog` [NEEDS RECORDING] | බල්ලා. අත් දෙක එකට තියන්න. මාපටැඟිලි දෙක උඩට - ඒවා බල්ලාගේ කන්! | Dog. Put both hands together. Two thumbs up — those are the dog's ears! | Child taps the dog card | Playful, guiding |
| `shadow_puppet_bird` [NEEDS RECORDING] | කුරුල්ලා. මැණික්කටු දෙක හරස් කරන්න. දැන් අත් දෙක පියාපත් වගේ සෙමින් සලන්න! | Bird. Cross your wrists. Now wave both hands slowly like wings! | Child taps the bird card | Playful, guiding |
| `shadow_puppet_giraffe` [NEEDS RECORDING] | ජිරාෆ්. අත උඩට දිගු කරන්න. ඇඟිලි එකට තිබ්බාම දිග බෙල්ලක්, මාපටැඟිල්ල උඩට කනක්! | Giraffe. Stretch your arm up. Fingers together make a long neck, thumb up makes an ear! | Child taps the giraffe card | Playful, guiding |
| `shadow_puppet_elephant` [NEEDS RECORDING] | අලියා. අත ඉදිරියට දිගු කරන්න. ඇඟිලි දෙක පහළට එල්ලෙන්න තිබ්බාම දිග හොඬක්! | Elephant. Stretch your arm out in front. Two fingers hanging down make a long trunk! | Child taps the elephant card | Playful, guiding |
| `shadow_puppet_snail` [NEEDS RECORDING] | ගොළුබෙල්ලා. එක අතක් මිට මොළවලා කටුව හදන්න. අනෙක් අතේ ඇඟිලි දෙක උඩට - ඒවා අං! | Snail. Make a fist for the shell. Two fingers up on the other hand — those are the horns! | Child taps the snail card | Playful, guiding |

> Wire these in as `'puppetsSiAudio'` (the hint) and a `'siAudioPath'` on each
> entry of the `'puppets'` list in `little_explorer_data.dart`.

> `shadow_puppet_material_ins.mp3` (materials-intro audio) and
> `ui_strings/challenge_complete.mp3` (generic STEAM completion cheer, shared
> with the Build a Bridge challenge below) exist in the code with no literal
> script text stored alongside them — listen to the existing files to confirm
> wording before re-recording.

---

## 🏠 Zone 7 — Man-Made World (`made_world`)
*Theme: telling the difference between vehicles, houses, tools and natural things.*

### Zone introduction

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `made_world_title` [NEEDS RECORDING] | මිනිසා හැදූ ලෝකය | The World Humans Made | Zone title | Inviting, warm |
| `made_world_description` [NEEDS RECORDING] | වාහන, ගෙවල්, මෙවලම් සහ ස්වභාවික දේ වෙනස හඳුනා ගනිමු. | Let's learn the difference between vehicles, houses, tools and natural things. | Zone intro description | Warm, curious |

### Activity 7.1 — ස්වභාවිකද? මිනිසා හැදූද? (Natural, or made by humans?) — `natural_or_made`

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `natural_or_made_title` | ස්වභාවිකද? මිනිසා හැදූද? | Is it natural, or made by humans? | Activity title | Curious |
| [NEEDS RECORDING] | ගස, ගඟ, කාර්, නිවස වැනි දේ වර්ග කරමු. | Let's sort things like trees, rivers, cars and houses. | Activity description | Inviting |
| `natural_or_made_prompt` | මෙය ස්වභාවිකව තියෙන දෙයක්ද? මිනිසා හැදූ දෙයක්ද? | Is this something natural, or something made by humans? | Prompt, start of activity | Curious |
| `natural_or_made_instruction` | නිවැරදි කණ්ඩායම තෝරන්න. | Choose the correct group. | Sorting instruction | Clear instruction |
| `natural_or_made_natural` | ස්වභාවික | Natural | Sorting basket 1 label | Clear, cheerful |
| `natural_or_made_man_made` | මිනිසා හැදූ | Made by humans | Sorting basket 2 label | Clear, cheerful |
| `natural_or_made_item_tree` | ගස | Tree | Sortable item | Simple, friendly |
| `natural_or_made_item_river` | ගඟ | River | Sortable item | Simple, friendly |
| `natural_or_made_item_rocks` | ගල් | Rocks | Sortable item | Simple, friendly |
| `natural_or_made_item_car` | කාර් | Car | Sortable item | Simple, friendly |
| `natural_or_made_item_home` | නිවස | House | Sortable item | Simple, friendly |
| `natural_or_made_item_bus` | බස් රථය | Bus | Sortable item | Simple, friendly |

---

## 🗺️ Zone 8 — Community Helpers (`community_helpers`)
*Theme: the work of doctors, teachers, farmers and other people who help us.*

### Zone introduction

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `community_helpers_title` [NEEDS RECORDING] | අපේ ගමේ උදව්කරුවන් | Our Village's Helpers | Zone title | Inviting, warm |
| `community_helpers_description` [NEEDS RECORDING] | වෛද්‍යවරයා, ගුරුවරයා, ගොවියා සහ තවත් අයගේ වැඩ හඳුනා ගනිමු. | Let's learn about the work of the doctor, the teacher, the farmer and others. | Zone intro description | Warm, curious |

### Activity 8.1 — කවුද අපට උදව් කරන්නේ? (Who helps us?) — `helper_match`

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `helper_match_title` | කවුද අපට උදව් කරන්නේ? | Who helps us? | Activity title | Curious, warm |
| [NEEDS RECORDING] | ප්‍රජා සහායකයා නිවැරදි ස්ථානයට හෝ මෙවලමට ගලපමු. | Let's match the community helper to the right place or tool. | Activity description | Inviting |
| `helper_match_prompt` | අපේ ගමේ අපට උදව් කරන අය කවුද? ඔවුන් කරන වැඩ මොනවාද? | Who are the people who help us in our village? What work do they do? | Prompt, start of activity | Curious, warm |
| `helper_quiz_q1` | වෛද්‍යවරයා වැඩ කරන්නේ... | The doctor works at... | Video quiz, question 1 | Curious |
| `helper_quiz_q1_options` | රෝහලේ | The hospital | Q1 option (correct) | Clear, cheerful |
| `helper_quiz_q1_options` | කුඹුරේ | The paddy field | Q1 option (incorrect) | Clear |
| `helper_quiz_q2` | අසනීප වුණාම අපි යන්නේ... | When we're sick, we go to... | Video quiz, question 2 | Curious |
| `helper_quiz_q2_options` | වෛද්‍යවරයා ළඟට | The doctor | Q2 option (correct) | Clear, cheerful |
| `helper_quiz_q2_options` | බස් නැවතුමට | The bus stop | Q2 option (incorrect) | Clear |
| `helper_doctor` | වෛද්‍යවරයා | Doctor | Matching pair — helper | Warm, friendly |
| `helper_hospital` | රෝහල | Hospital | Matching pair — place | Warm, friendly |
| `helper_teacher` | ගුරුවරයා | Teacher | Matching pair — helper | Warm, friendly |
| `helper_school` | පාසල | School | Matching pair — place | Warm, friendly |
| `helper_farmer` | ගොවියා | Farmer | Matching pair — helper | Warm, friendly |
| `helper_paddy_field` | කුඹුර | Paddy field | Matching pair — place | Warm, friendly |
| `helper_bus_driver` | බස් රියදුරු | Bus driver | Matching pair — helper | Warm, friendly |
| `helper_bus_stand` | බස් නැවතුම | Bus stop | Matching pair — place | Warm, friendly |

---

## ♻️ Zone 9 — Eco Hero Missions (`eco_hero`)
*Theme: keeping the environment clean and preventing mosquitoes.*

### Zone introduction

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `eco_hero_title` [NEEDS RECORDING] | පරිසර වීරයා | Eco Hero | Zone title | Inviting, warm |
| `eco_hero_description` [NEEDS RECORDING] | පිරිසිදු පරිසරයක් සහ මදුරු වළක්වා ගැනීම. | A clean environment, and preventing mosquitoes. | Zone intro description | Warm, caring |

### Activity 9.1 — මදුරු රහස් පරීක්ෂක (Mosquito Detective) — `mosquito_detective`

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `mosquito_detective_title` | මදුරු රහස් පරීක්ෂක | Mosquito Detective | Activity title | Curious, playful |
| [NEEDS RECORDING] | නැවතී තිබෙන වතුර ඇති තැන් හඳුනා ගනිමු. | Let's identify places where water is stagnant. | Activity description | Inviting |
| `mosquito_detective_prompt` | මදුරුවන් බෝවෙන්න වතුර නැවතී තිබෙන තැන් ඉවත් කරමු. වැඩිහිටියෙකු සමඟ බලමු. | Let's get rid of the stagnant water where mosquitoes breed. Check with an adult. | Prompt, start of activity | Caring, encouraging |
| `mosquito_detective_quiz_q1` | මදුරුවන් බෝ වෙන්නේ... | Mosquitoes breed in... | Video quiz, question 1 | Curious |
| `mosquito_detective_quize_q1_options` | නැවතුණු වතුරේ | Stagnant water | Q1 option (correct) | Clear, cheerful |
| `mosquito_detective_quize_q1_options` | වියළි පස්වල | Dry soil | Q1 option (incorrect) | Clear |
| `mosquito_detective_quiz_q2` | මදුරුවන්ගෙන් බේරෙන්න අපි... | To protect ourselves from mosquitoes, we... | Video quiz, question 2 | Curious |
| `mosquito_detective_quiz_q2_options` | වතුර ඉවත් කරමු | Remove the water | Q2 option (correct) | Clear, cheerful |
| `mosquito_detective_quiz_q2_options` | වතුර තියාගමු | Keep the water | Q2 option (incorrect) | Clear |
| `mosquito_detective_mission` | වතුර නැවතී තිබෙන තැන් තෝරන්න. | Choose the places where water is stagnant. | Mission instruction | Clear, inviting |
| `mosquito_detective_coconut_shell` | පොල් කටුව | Coconut shell | Mission choice | Simple, friendly |
| `mosquito_detective_covered_bucket` | ආවරණය කළ බාල්දිය | Covered bucket | Mission choice | Simple, friendly |
| `mosquito_detective_flower_vase` | මල් පෝච්චියේ වතුර | Water in the flower pot | Mission choice | Simple, friendly |
| `mosquito_detective_clean_bin` | පිරිසිදු කුණු බක්කිය | Clean rubbish bin | Mission choice | Simple, friendly |
| `mosquito_detective_promise` | මම පරිසරය පිරිසිදුව තබාගන්නම්. | I will keep the environment clean. | Promise line, end of activity | Proud, sincere |

### Activity 9.2 — පිරිසිදු පුරුදු (Clean Habits) — `clean_habits`

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `clean_habits_title` | පිරිසිදු පුරුදු | Clean Habits | Activity title | Warm, encouraging |
| [NEEDS RECORDING] | වීඩියෝව බලලා, විෂබීජ පැතිරෙන පුරුදු තෝරමු. | Let's watch the video and pick out the habits that spread germs. | Activity description | Inviting |
| `clean_habits_prompt` | හොඳ පිරිසිදුකම් පුරුදු මොනවාද? නරක පුරුදු මොනවාද? | What are good hygiene habits? What are bad habits? | Prompt, start of activity | Curious |
| `clean_habits_quiz_q1` | කෑමට කලින් අත් සෝදන එක... | Washing hands before eating is... | Video quiz, question 1 | Curious |
| `clean_habits_quiz_q1_options` | හොඳ පුරුද්දක් | A good habit | Q1 option (correct) | Clear, cheerful |
| `clean_habits_quiz_q1_options` | වැදගත් නෑ | Not important | Q1 option (incorrect) | Clear |
| `clean_habits_quiz_q2` | කුණු එහෙට මෙහෙට දැමීම... | Throwing rubbish everywhere is... | Video quiz, question 2 | Curious |
| `clean_habits_quiz_q2_options` | නරක පුරුද්දක් | A bad habit | Q2 option (correct) | Clear, cheerful |
| `clean_habits_quiz_q2_options` | හොඳයි | Good | Q2 option (incorrect) | Clear |
| `clean_habits_prompt` | විෂබීජ පැතිරෙන නරක පුරුදු තෝරන්න. | Pick the bad habits that spread germs. | Mission instruction | Clear, inviting |
| `clean_habits_choice_washing_hands` | අත් සේදීම | Washing hands | Mission choice | Simple, friendly |
| `clean_habits_choice_don't_wash_hands` | අත් නොසෝදා කෑම | Eating without washing hands | Mission choice | Simple, friendly |
| `clean_habits_choice_putting_rubbish_in_bin` | කුණු බක්කියට දැමීම | Putting rubbish in the bin | Mission choice | Simple, friendly |
| `clean_habits_choice_rubbish_everywhere` | කුණු එහෙට මෙහෙට දැමීම | Littering everywhere | Mission choice | Simple, friendly |
| `clean_habits_promise` | මම සෑම විටම අත් සෝදා පිරිසිදුව ඉන්නම්. | I will always wash my hands and stay clean. | Promise line, end of activity | Proud, sincere |

---

## 🧪 Zone 10 — STEAM Challenge Lab (`steam_lab`)
*Theme: ask, imagine, build, test and improve.*

### Zone introduction

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `steam_lab_title` [NEEDS RECORDING] | STEAM අභියෝග | STEAM Challenges | Zone title | Inviting, energetic |
| `steam_lab_description` [NEEDS RECORDING] | අසමු, හිතමු, හදමු, පරීක්ෂා කරමු, නැවත හොඳ කරමු. | Let's ask, think, build, test, and improve. | Zone intro description | Warm, encouraging |

### Activity 10.1 — පාලමක් හදමු (Let's Build a Bridge) — `build_bridge`

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `build_bridge_title` | පාලමක් හදමු | Let's build a bridge | Activity title | Playful, inviting |
| [NEEDS RECORDING] | කූරු සහ බ්ලොක් වලින් ශක්තිමත් පාලමක් හදමු. | Let's build a strong bridge out of sticks and blocks. | Activity description | Inviting |
| `build_bridge_prompt` | අපි කුඩා පාලමක් හදලා එය ශක්තිමත්ද බලමු. | Let's build a small bridge and see if it's strong. | Prompt, start of activity | Curious, playful |
| `build_bridge_quiz_q1` | පාලමක් ශක්තිමත් වෙන්නේ... | A bridge becomes strong when... | Video quiz, question 1 | Curious |
| `build_bridge_quiz_q1_options` | හොඳට හදුවොත් | If it's built well | Q1 option (correct) | Clear, cheerful |
| `build_bridge_quiz_q1_options` | ඉක්මනින් හැදුවොත් | If it's built quickly | Q1 option (incorrect) | Clear |
| `build_bridge_quiz_q2_` | පාලම වැටුණොත් අපි... | If the bridge falls, we... | Video quiz, question 2 | Curious |
| `build_bridge_quiz_q2_options` | නැවත හදමු | Build it again | Q2 option (correct) | Clear, encouraging |
| `build_bridge_quiz_q2_options` | නවත්වමු | Give up | Q2 option (incorrect) | Clear |
| `build_bridge_material_block` | බ්ලොක් | Blocks | Materials list | Simple, friendly |
| `build_bridge_material_icecream_sticks` | අයිස්ක්‍රීම් කූරු | Ice-cream sticks | Materials list | Simple, friendly |
| `build_bridge_material_paper` [NEEDS RECORDING] | කඩදාසි | Paper | Materials list | Simple, friendly |
| `build_bridge_material_small_toy` | කුඩා සෙල්ලම් වස්තුවක් | A small toy | Materials list | Simple, friendly |
| `build_bridge_step_1` | පාලමක් කොහොමද හදන්නේ කියලා හිතන්න. | Think about how to build the bridge. | Step 1/4 | Curious, thoughtful |
| `build_bridge_step_2` | බ්ලොක් සහ කූරු භාවිතයෙන් හදන්න. | Build it using blocks and sticks. | Step 2/4 | Clear, encouraging |
| `build_bridge_step_3` | කුඩා සෙල්ලම් වස්තුවක් මත තබා බලන්න. | Place a small toy on top to test it. | Step 3/4 | Curious, playful |
| `build_bridge_step_4` | වැටුණොත් තවත් ශක්තිමත් කරලා නැවත බලන්න. | If it falls, make it stronger and try again. | Step 4/4 | Encouraging, resilient |
| `build_bridge_share` | මගේ පාලම හදන්න භාවිත කළ කෑලි ගණන් කරමි. | I'll count how many pieces I used to build my bridge. | Share/reflection line | Proud, cheerful |

### Activity 10.2 — උසම කුළුණ හදමු (Build the Tallest Tower) — `tallest_tower`

Video-led challenge (`assets/videos/steam/build_the_tallest_tower.mp4`, 10 s).
**Nothing in this activity is recorded yet** — every line below is new. The
video's own soundtrack is music with English on-screen wording, so a Sinhala
narration clip for the video itself is also needed.

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `tallest_tower_video` [NEEDS RECORDING] | බ්ලොක්, රෝල්, කෝප්ප! කොච්චර උසට හදන්න පුළුවන්ද? ලොකු ඒවා යටින්, පොඩි ඒවා උඩින්. හෙල්ලෙනවා... ඒත් වැටුණේ නෑ! නියමයි! | Blocks, tubes and cups! How tall can we build? Big ones at the bottom, small ones on top. It wobbles… but it didn't fall! Wonderful! | Over the 10-second intro video | Excited, wondering |
| `tallest_tower_title` [NEEDS RECORDING] | උසම කුළුණ හදමු | Let's build the tallest tower | Activity title | Playful, energetic |
| `tallest_tower_description` [NEEDS RECORDING] | බ්ලොක් වලින් උස කුළුණක් හදමු. | Let's build a tall tower with blocks. | Activity description | Inviting |
| `tallest_tower_prompt` [NEEDS RECORDING] | කොච්චර උසට හදන්න පුළුවන්ද බලමු! | Let's see how tall we can build! | Prompt, start of activity | Playful, curious |
| `tallest_tower_quiz_q1` [NEEDS RECORDING] | ලොකු බ්ලොක් තියන්නේ කොහෙද? | Where do the big blocks go? | Video quiz, question 1 | Curious |
| `tallest_tower_quiz_q1_bottom` [NEEDS RECORDING] | යටින් | At the bottom | Q1 option (correct) | Clear, cheerful |
| `tallest_tower_quiz_q1_top` [NEEDS RECORDING] | උඩින් | On top | Q1 option (incorrect) | Clear |
| `tallest_tower_quiz_q2` [NEEDS RECORDING] | කුළුණ වැටුණොත් අපි... | If the tower falls, we... | Video quiz, question 2 | Curious |
| `tallest_tower_quiz_q2_again` [NEEDS RECORDING] | නැවත හදමු | Build it again | Q2 option (correct) | Encouraging |
| `tallest_tower_quiz_q2_stop` [NEEDS RECORDING] | නවත්වමු | Give up | Q2 option (incorrect) | Clear |
| `tallest_tower_material_blocks` [NEEDS RECORDING] | බ්ලොක් | Blocks | Materials list | Simple, friendly |
| `tallest_tower_material_tubes` [NEEDS RECORDING] | කඩදාසි රෝල් | Paper tubes | Materials list | Simple, friendly |
| `tallest_tower_material_cups` [NEEDS RECORDING] | කෝප්ප | Cups | Materials list | Simple, friendly |
| `tallest_tower_step_1` [NEEDS RECORDING] | හදන දේවල් එකතු කරන්න. | Gather the things you'll build with. | Step 1/4 | Clear, inviting |
| `tallest_tower_step_2` [NEEDS RECORDING] | ලොකු බ්ලොක් යටින් තියන්න. | Put the big blocks at the bottom. | Step 2/4 | Clear, guiding |
| `tallest_tower_step_3` [NEEDS RECORDING] | එකක් උඩ එකක් තියන්න. | Stack one on top of another. | Step 3/4 | Gentle, careful |
| `tallest_tower_step_4` [NEEDS RECORDING] | වැටුණොත් නැවත හදන්න! | If it falls, build it again! | Step 4/4 | Encouraging, resilient |
| `tallest_tower_share` [NEEDS RECORDING] | මගේ කුළුණේ කෑලි ගණන් කරමි. | I'll count the pieces in my tower. | Share/reflection line | Proud, cheerful |

### Activity 10.3 — පාට මිශ්‍ර කරමු (Colour Mixing Lab) — `colour_mixing`

Video-led challenge (`assets/videos/steam/colour_mixing_lab.mp4`, 10 s).
**Nothing in this activity is recorded yet.**

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `colour_mixing_video` [NEEDS RECORDING] | අලුත් පාටක් හදන්න පුළුවන්ද? මුලින්ම කහ ටිකක්. ඊට පස්සේ නිල් ටිකක්. දැන් හොඳට කලවම් කරමු. බලන්න! කොළ පාට! | Can we make a new colour? First a little yellow. Then a little blue. Now let's mix it well. Look! Green! | Over the 10-second intro video | Wondering, delighted |
| `colour_mixing_title` [NEEDS RECORDING] | පාට මිශ්‍ර කරමු | Let's mix colours | Activity title | Playful, curious |
| `colour_mixing_description` [NEEDS RECORDING] | පාට දෙකක් මිශ්‍ර කරලා අලුත් පාටක් හදමු. | Let's mix two colours and make a new one. | Activity description | Inviting |
| `colour_mixing_prompt` [NEEDS RECORDING] | කහ සහ නිල් මිශ්‍ර කළොත් මොකද වෙන්නේ? | What happens if we mix yellow and blue? | Prompt, start of activity | Genuinely curious |
| `colour_mixing_quiz_q1` [NEEDS RECORDING] | කහ සහ නිල් මිශ්‍ර කළොත්? | Yellow mixed with blue makes? | Video quiz, question 1 | Curious |
| `colour_mixing_quiz_q1_green` [NEEDS RECORDING] | කොළ | Green | Q1 option (correct) | Clear, cheerful |
| `colour_mixing_quiz_q1_red` [NEEDS RECORDING] | රතු | Red | Q1 option (incorrect) | Clear |
| `colour_mixing_quiz_q2` [NEEDS RECORDING] | පාට කලවම් කරන්නේ මොකෙන්ද? | What do we mix the paint with? | Video quiz, question 2 | Curious |
| `colour_mixing_quiz_q2_brush` [NEEDS RECORDING] | බුරුසුවෙන් | With a brush | Q2 option (correct) | Clear, cheerful |
| `colour_mixing_quiz_q2_hands` [NEEDS RECORDING] | අතින් | With our hands | Q2 option (incorrect) | Clear |
| `colour_mixing_material_yellow` [NEEDS RECORDING] | කහ පාට | Yellow paint | Materials list | Simple, friendly |
| `colour_mixing_material_blue` [NEEDS RECORDING] | නිල් පාට | Blue paint | Materials list | Simple, friendly |
| `colour_mixing_material_brush` [NEEDS RECORDING] | බුරුසුව | A brush | Materials list | Simple, friendly |
| `colour_mixing_material_plate` [NEEDS RECORDING] | තැටියක් | A plate | Materials list | Simple, friendly |
| `colour_mixing_step_1` [NEEDS RECORDING] | කහ පාට ටිකක් දාන්න. | Put a little yellow paint. | Step 1/4 | Clear, gentle |
| `colour_mixing_step_2` [NEEDS RECORDING] | නිල් පාට ටිකක් දාන්න. | Put a little blue paint. | Step 2/4 | Clear, gentle |
| `colour_mixing_step_3` [NEEDS RECORDING] | බුරුසුවෙන් කලවම් කරන්න. | Mix it with the brush. | Step 3/4 | Encouraging |
| `colour_mixing_step_4` [NEEDS RECORDING] | බලන්න! අලුත් පාටක්! | Look! A new colour! | Step 4/4 | Delighted, surprised |
| `colour_mixing_share` [NEEDS RECORDING] | මම හැදූ අලුත් පාට කියන්නම්. | I'll tell you the new colour I made. | Share/reflection line | Proud, cheerful |

### Activity 10.4 — බෑවුම් රේස් එක (Ramp Race) — `ramp_race`

Video-led challenge (`assets/videos/steam/ramp_race.mp4`, 10 s).
**Nothing in this activity is recorded yet.**

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `ramp_race_video` [NEEDS RECORDING] | පොත් ගොඩක් උඩ කාඩ්බෝඩ් එකක් හේත්තු කරමු — බෑවුමක්! දැන් කාර් එක උඩින් අත් අරිමු. ගිහින්! බෑවුම උස වැඩි වුණාම කාර් එක වේගෙන් යනවා! | Let's lean a piece of cardboard on a stack of books — a ramp! Now let the car go from the top. Off it goes! When the ramp is higher, the car goes faster! | Over the 10-second intro video | Excited, playful |
| `ramp_race_title` [NEEDS RECORDING] | බෑවුම් රේස් එක | The ramp race | Activity title | Energetic, playful |
| `ramp_race_description` [NEEDS RECORDING] | පොත් සහ කාඩ්බෝඩ් වලින් බෑවුමක් හදලා කාර් යවමු. | Let's make a ramp with books and cardboard and send cars down. | Activity description | Inviting |
| `ramp_race_prompt` [NEEDS RECORDING] | කාර් එක බෑවුමෙන් පහළට යවමු! | Let's send the car down the ramp! | Prompt, start of activity | Playful, energetic |
| `ramp_race_quiz_q1` [NEEDS RECORDING] | කාර් එක යන්නේ කොහාටද? | Which way does the car go? | Video quiz, question 1 | Curious |
| `ramp_race_quiz_q1_down` [NEEDS RECORDING] | පහළට | Down | Q1 option (correct) | Clear, cheerful |
| `ramp_race_quiz_q1_up` [NEEDS RECORDING] | උඩට | Up | Q1 option (incorrect) | Clear |
| `ramp_race_quiz_q2` [NEEDS RECORDING] | බෑවුම උස වැඩි වුණොත් කාර් එක... | If the ramp is higher, the car... | Video quiz, question 2 | Curious |
| `ramp_race_quiz_q2_faster` [NEEDS RECORDING] | වේගෙන් යයි | Goes faster | Q2 option (correct) | Clear, excited |
| `ramp_race_quiz_q2_stops` [NEEDS RECORDING] | නවතී | Stops | Q2 option (incorrect) | Clear |
| `ramp_race_material_books` [NEEDS RECORDING] | පොත් | Books | Materials list | Simple, friendly |
| `ramp_race_material_cardboard` [NEEDS RECORDING] | කාඩ්බෝඩ් | Cardboard | Materials list | Simple, friendly |
| `ramp_race_material_cars` [NEEDS RECORDING] | සෙල්ලම් කාර් | Toy cars | Materials list | Simple, friendly |
| `ramp_race_step_1` [NEEDS RECORDING] | පොත් ටිකක් ගොඩ ගසන්න. | Stack up some books. | Step 1/4 | Clear, guiding |
| `ramp_race_step_2` [NEEDS RECORDING] | කාඩ්බෝඩ් එක හේත්තු කරන්න. | Lean the cardboard on them. | Step 2/4 | Clear, guiding |
| `ramp_race_step_3` [NEEDS RECORDING] | කාර් එක උඩින් අත් අරින්න. | Let the car go from the top. | Step 3/4 | Playful, excited |
| `ramp_race_step_4` [NEEDS RECORDING] | උස වැඩි කරලා නැවත බලන්න. | Make it higher and try again. | Step 4/4 | Curious, encouraging |
| `ramp_race_share` [NEEDS RECORDING] | වේගෙන් ගියේ මොන කාර් එකද කියන්නම්. | I'll tell you which car went faster. | Share/reflection line | Proud, cheerful |

> **How to wire these in** (`little_explorer_data.dart`, zone `steam_lab`):
> the title/prompt clips go in `siIntroAudio` plus `'titleSiAudio'` /
> `'promptSiAudio'`, the quiz clips in `'videoQuestionAudioPaths'` (question
> first, then one entry per option), and the rest as a `'siAudioPath'` on each
> material / step / share entry. The three activities deliberately carry **no**
> `siAudioPath` keys today so Sinhala stays silent rather than stalling on files
> that don't exist yet.
>
> The `*_video` rows are the exception: the player keeps a video's own audio
> track for Sinhala (and mutes it for Tamil/English, which get TTS instead), so
> a Sinhala video narration has to be **muxed into the mp4 itself**, replacing
> the current music track — the same as every other Little Explorer video.
> `voiceOverPaths` is only consulted for non-Sinhala languages.

---

## Recording checklist

- [ ] One audio file per `ID` above (`.mp3`, mono, normalised) saved under
      `assets/audio/little_explorer/sinhala/<id>.mp3` for IDs that already
      contain a folder path, matching what the app already expects.
- [ ] For every row **without** `[NEEDS RECORDING]`, play back the existing
      file and confirm it still says exactly the Sinhala text shown here
      before treating it as done — some filenames (e.g.
      `rainy_day_effects_quiz_q2_option_not_needed`) are reused for two
      different lines and may need to be split into two clips.
  - [ ] Re-record every activity's intro/prompt/instruction line with extra
      clarity — these tell the child what to do next.
- [ ] Fill in the `[NEEDS RECORDING]` rows: every zone/activity description,
      the seed-diary flow-screen UI text, and the handful of items noted with
      unknown/no source text (bee stinger warning, rat completion audio,
      float/sink generic result words, shadow-puppet materials intro, STEAM
      challenge-complete cheer).
- [ ] After recording, place files under
      `assets/audio/little_explorer/sinhala/` (matching each ID's folder
      structure) and confirm the folder is registered in `pubspec.yaml`.

- [ ] The three video-led STEAM challenges (10.2–10.4) and the shadow-puppet
      gallery are **fully unrecorded** — they show text and pictures only until
      these clips land, so they are the highest-value batch to record next.

*Total activities covered: 10 zones, 19 activities (including the two
animal-exploration hotspot screens), plus the seed-diary flow screens' UI text.*
