# Stories — Voice Dubbing Script (Sinhala)

Voice-over script for all 9 storybooks, so children who cannot yet read can
hear the narration, vocabulary words, picture questions and activities read
aloud instead.

**How to use this document**
- Each row is one line of on-screen text that a child sees or hears while
  reading a story.
- `ID` = the audio filename this line already uses in the app code (with the
  `assets/audio/` prefix and the file extension stripped off), or a suggested
  new filename when nothing is recorded yet.
- **Already has an ID that looks like a real file path** (e.g.
  `story_01/sinhala/pg_01_sin`) → **already recorded.** Use this script to
  double-check the recorded wording still matches the text shown here.
- **`[NEEDS RECORDING]`** → no Sinhala audio file exists in the code for this
  line yet (in every story, the vocabulary list, "speak after me" line and
  parent activity currently only have *Tamil* audio wired up — the Sinhala
  slot is empty). Record a new clip and save it at the suggested path.
- **English meaning** = a faithful translation of the Sinhala (not necessarily
  identical to the developer's own English text in the code).
- **Say it like** = delivery direction for the voice artist.
- **When it plays** = the moment in the story the line appears.

**Tone for the whole script:** warm, expressive storyteller voice for ages
3–6 — slower pace than the numeracy/game scripts, real narrative shape (build
a little suspense, land the resolution warmly). Give each recurring character
(Binu, Nethu, Ravi, Kavi, Ranu, Mum, Grandpa, the teacher, the vendor) a
light, consistent character voice where the dialogue calls for it — nothing
cartoonish, just enough to tell speakers apart for a 3–6-year-old listener.
Quoted dialogue in the text (inside `"…"`) should be voiced distinctly from
the narration around it. Questions at the end of each story ("What is Binu
doing?") should sound like a warm adult inviting the child to answer, with a
natural pause afterwards for the child to respond before the answer plays.

> No runtime-substituted **[DYNAMIC]** lines were found in the stories data —
> every line below is fixed text specific to its story.

---

## Story 1 — කෑමට කලින් අත් සෝදමු (Let's wash hands before eating)
*Theme: සෞඛ්‍යය සහ පිරිසිදුකම (Health and cleanliness)*

### Story pages

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story_01/sinhala/pg_01_sin` | බිනු උදේ සෙල්ලම් බඩුත් එක්ක සෙල්ලම් කළා. ඊට පස්සේ බිනුට බඩගිනි වුණා. | Binu played with his toys in the morning. After that, Binu got hungry. | Page 1 | Warm, narrating |
| `story_01/sinhala/pg_02_sin` | "අම්මා… මට කෑම ඕනේ," බිනු කිව්වා. අම්මා ආදරෙන් හිනාවුණා. "හරි මගේ පැටියෝ. ඒත් කෑමට කලින් අපි මොනවා කරන්න ඕනේද?" බිනු ටිකක් හිතුවා. "අත් සෝදන්න ඕනේද අම්මා?" | "Mum… I want food," said Binu. Mum smiled lovingly. "Okay, my little one. But what should we do before we eat?" Binu thought for a moment. "Should we wash our hands, Mum?" | Page 2 | Binu: sweet, hungry; Mum: warm, playful |
| `story_01/sinhala/pg_03_sin` | "ඔව් බිනු. අපි සෙල්ලම් කළාම අත්වල කුණුත්, පුංචි ජීවාණුත් තියෙන්න පුළුවන්." බිනු අම්මා එක්ක සින්ක් එක ළඟට ගියා. | "Yes, Binu. After we play, our hands can have dirt and tiny germs on them." Binu went with Mum to the sink. | Page 3 | Mum: gentle, explaining; narration: light |
| `story_01/sinhala/pg_04_sin` | "දැන් මගේ අත් පිරිසිදුයි!" බිනු සතුටින් කිව්වා. බිනු පිරිසිදු අත්වලින් රසවත් කෑම කෑවා. "කෑමට කලින් හැමදාම අත් සෝදන්න ඕනේ!" | "Now my hands are clean!" said Binu happily. Binu ate delicious food with clean hands. "We must always wash our hands before eating!" | Page 4 | Cheerful, proud, a little sing-song on the last line |

### Vocabulary

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story01_vocab_1` [NEEDS RECORDING] | අත් | Hands | Vocabulary word 1 | Clear, simple |
| `story01_vocab_2` [NEEDS RECORDING] | සබන් | Soap | Vocabulary word 2 | Clear, simple |
| `story01_vocab_3` [NEEDS RECORDING] | කෑම | Food | Vocabulary word 3 | Clear, simple |

### Picture questions

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story_01/sinhala/q_01` | මේ පින්තූරේ බිනු මොනවද කරන්නේ? | What is Binu doing in this picture? | Picture question 1 | Curious, inviting |
| `stories/story_01_q_ans_01.m4a` | බිනු සෙල්ලම් බඩු සමඟ සෙල්ලම් කරනවා. | Binu is playing with his toys. | Picture question 1 — answer | Warm, confirming |
| `story_01/sinhala/q_02` | බිනු කන්න කලින් කොහෙටද ගියේ? | Where did Binu go before eating? | Picture question 2 | Curious |
| `stories/story_01_q_ans_02.m4a` | බිනු සින්ක් එක ළඟට ගියා — අත් සෝදන්න. | Binu went to the sink — to wash his hands. | Picture question 2 — answer | Warm, confirming |
| `story_01/sinhala/q_03` | බිනු අත් සෝදන්නේ ඇයි? | Why does Binu wash his hands? | Picture question 3 | Curious |
| `stories/story_01_q_ans_03.m4a` | අතේ කුණු සහ ජීවාණු ඇතිවෙන නිසා. | Because dirt and germs can be on his hands. | Picture question 3 — answer | Warm, informative |
| `story_01/sinhala/q_04` | අත් පිරිසිදු කරගෙන බිනු මොනවද කළේ? | What did Binu do after cleaning his hands? | Picture question 4 | Curious |
| `stories/story_01_q_ans_04.m4a` | බිනු රසවත් කෑම කෑවා. | Binu ate delicious food. | Picture question 4 — answer | Warm, satisfied |

### Speak after me

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story01_speak_after_me` [NEEDS RECORDING] | කෑමට කලින් මම අත් සෝදනවා. | I wash my hands before eating. | Speak-after-me prompt | Clear, inviting repetition |

### Parent activity

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story01_parent_activity` [NEEDS RECORDING] | අද කෑමට කලින් දරුවා සමඟ අත් සෝදන පුංචි ගීතයක් කියන්න. උදාහරණය: "අත් සෝදමු, සබන් ගාමු, පිරිසිදු වෙමු." ඊට පස්සේ දරුවාට අත් සෝදන පියවර කියන්න දෙන්න. | Sing a little hand-washing song with your child before eating today. Example: "Let's wash our hands, use soap, and get clean." Then let your child describe the hand-washing steps. | Parent activity card | Warm, addressing the parent |

---

## Story 2 — නෙතු පොළට යනවා (Nethu goes to the market)
*Theme: පලතුරු සහ පොළ (Fruits and the market)*

### Story pages

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story_02/sinhala/pg_01_sin` | නෙතු අද අම්මා එක්ක පොළට ගියා. | Nethu went to the market with Mum today. | Page 1 | Warm, narrating |
| `story_02/sinhala/pg_02_sin` | පොළේ පලතුරු ගොඩක් තිබුණා. | There were lots of fruits at the market. | Page 2 | Bright, curious |
| `story_02/sinhala/pg_03_sin` | නෙතු ලස්සන කහ පාට අඹ දැක්කා. | Nethu saw beautiful yellow mangoes. | Page 3 | Delighted |
| `story_02/sinhala/pg_04_sin` | ඇය කෙසෙල් ගොඩක් ද දැක්කා. | She also saw lots of bananas. | Page 4 | Bright, curious |
| `story_02/sinhala/pg_05_sin` | "අම්මා, මේ පලතුරු ලස්සනයි," නෙතු කිව්වා. අම්මා සිනාසී කිව්වා, "ඔව් නෙතු. අපි පලතුරු කූඩයට දාමු." | "Mum, these fruits are beautiful," said Nethu. Mum smiled and said, "Yes, Nethu. Let's put the fruits in the basket." | Page 5 | Nethu: delighted; Mum: warm, smiling |
| `story_02/sinhala/pg_06_sin` | නෙතු අඹ තුනක් අරගෙන කූඩයට දැම්මා. වෙළෙන්දා සිනාසී කිව්වා, "ස්තුතියි පුංචි දුව." නෙතුත් සිනාසී කිව්වා, "ස්තුතියි." | Nethu took three mangoes and put them in the basket. The vendor smiled and said, "Thank you, little one." Nethu smiled too and said, "Thank you." | Page 6 | Vendor: kindly; Nethu: polite, sweet |
| `story_02/sinhala/pg_07_sin` | අම්මා කිව්වා, "හොඳයි නෙතු. ඔයා හොඳට පලතුරු හඳුනාගත්තා." නෙතු සතුටින් කූඩය අරගෙන අම්මා එක්ක ගෙදර ගියා. | Mum said, "Well done, Nethu. You recognised the fruits so well." Nethu happily took the basket and went home with Mum. | Page 7 | Proud, warm, satisfying close |

### Vocabulary

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story02_vocab_1` [NEEDS RECORDING] | පොළ | Market | Vocabulary word 1 | Clear, simple |
| `story02_vocab_2` [NEEDS RECORDING] | අඹ | Mango | Vocabulary word 2 | Clear, simple |
| `story02_vocab_3` [NEEDS RECORDING] | කෙසෙල් | Banana | Vocabulary word 3 | Clear, simple |
| `story02_vocab_4` [NEEDS RECORDING] | කූඩය | Basket | Vocabulary word 4 | Clear, simple |

### Picture questions

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story_02/sinhala/q_01_sin` | නෙතු අද කොහෙටද ගියේ? | Where did Nethu go today? | Picture question 1 | Curious |
| `stories/story_02_q_ans_01.m4a` | නෙතු අම්මා සමඟ පොළට ගියා. | Nethu went to the market with Mum. | Picture question 1 — answer | Warm, confirming |
| `story_02/sinhala/q_02_sin` | නෙතු පොළේ දැක්කේ කුමන පාට අඹද? | What colour mangoes did Nethu see at the market? | Picture question 2 | Curious |
| `stories/story_02_q_ans_02.m4a` | ලස්සන කහ පාට අඹ. | Beautiful yellow mangoes. | Picture question 2 — answer | Warm, delighted |
| `story_02/sinhala/q_03_sin` | නෙතු කූඩයට දැම්මේ මොනවාද? | What did Nethu put in the basket? | Picture question 3 | Curious |
| `stories/story_02_q_ans_03.m4a` | නෙතු අඹ තුනක් කූඩයට දැම්මා. | Nethu put three mangoes in the basket. | Picture question 3 — answer | Warm, confirming |

### Speak after me

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story02_speak_after_me` [NEEDS RECORDING] | පලතුරු තෝරමු. | Let's choose fruits. | Speak-after-me prompt | Clear, inviting repetition |

### Parent activity

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story02_parent_activity` [NEEDS RECORDING] | ගෙදර ඇති පලතුරු දරුවාට පෙන්වා ඒවායේ නම් සිංහලෙන් කියන්නට ඉල්ලන්න. ඊට පස්සේ දරුවා සමඟ කඩේට ගොස් දරුවාට පලතුරු තෝරන්නට ඉඩ දෙන්න. "මේ මොකද?" කියලා අහලා දරුවා කියන එක ඇහෙන්න. | Show your child the fruits at home and ask them to say their names in Sinhala. Then go to the shop together and let your child choose fruits. Ask "What is this?" and listen to what your child says. | Parent activity card | Warm, addressing the parent |

---

## Story 3 — විදුලි පේනු ළඟ සෙල්ලම් නොකරමු (Don't play near power sockets)
*Theme: ආරක්ෂාව (Safety)*

### Story pages

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story_03/sinhala/pg_01_sin` | බිනු ගෙදර සෙල්ලම් කරමින් හිටියා | Binu was playing at home | Page 1 | Light, playful |
| `story_03/sinhala/pg_02_sin` | ඔහු විදුලි පේනුවක් දැක්කා. | He saw a power socket. | Page 2 | Curious, slightly cautious |
| `story_03/sinhala/pg_03_sin` | බිනු ඒ ළඟට ගියා. | Binu went near it. | Page 3 | Building tension, gentle |
| `story_03/sinhala/pg_04_sin` | සීයා කිව්වා, "බිනු, විදුලි පේනු අල්ලන්න එපා. ඒක අනතුරුදායකයි." | Grandpa said, "Binu, don't touch the power socket. It's dangerous." | Page 4 | Grandpa: firm but loving |
| `story_03/sinhala/pg_05_sin` | බිනු පසුපසට ගියා. ඔහු කිව්වා, "මම වැඩිහිටියෙකුට කියනවා." | Binu stepped back. He said, "I'll tell a grown-up." | Page 5 | Binu: sensible, reassured |
| `story_03/sinhala/pg_06_sin` | සීයා බිනුට ආදරයෙන් සිනාසුණා. | Grandpa smiled at Binu lovingly. | Page 6 | Warm, affectionate close |

### Vocabulary

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story03_vocab_1` [NEEDS RECORDING] | පේනුව | Socket | Vocabulary word 1 | Clear, simple |
| `story03_vocab_2` [NEEDS RECORDING] | අනතුර | Danger | Vocabulary word 2 | Clear, simple |
| `story03_vocab_3` [NEEDS RECORDING] | වැඩිහිටියා | Adult | Vocabulary word 3 | Clear, simple |

### Picture questions

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story_03/sinhala/q_01_sin` | බිනු අල්ලන්න ගියේ මොකක්ද? | What did Binu try to touch? | Picture question 1 | Curious |
| `stories/story_03_q_ans_01.m4a` | බිනු විදුලි පේනුව අල්ලන්න ගියා. | Binu tried to touch the power socket. | Picture question 1 — answer | Warm, informative |
| `story_03/sinhala/q_02_sin` | සීයා බිනුට මොනවද කිව්වේ? | What did Grandpa tell Binu? | Picture question 2 | Curious |
| `stories/story_03_q_ans_02.m4a` | "විදුලි පේනු අල්ලන්න එපා — ඒක අනතුරුදායකයි." | "Don't touch the power socket — it's dangerous." | Picture question 2 — answer | Firm but gentle |
| `story_03/sinhala/q_03_sin` | අනතුරක් දැක්කම බිනු මොකද කළේ? | What did Binu do when he saw the danger? | Picture question 3 | Curious |
| `stories/story_03_q_ans_03.m4a` | බිනු පසුපසට ගොස් වැඩිහිටියෙකුට කිව්වා. | Binu stepped back and told a grown-up. | Picture question 3 — answer | Warm, approving |

### Speak after me

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story03_speak_after_me` [NEEDS RECORDING] | අනතුරක් නම් වැඩිහිටියෙකුට කියනවා. | If there is danger, I tell a grown-up. | Speak-after-me prompt | Clear, confident repetition |

### Parent activity

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story03_parent_activity` [NEEDS RECORDING] | ගෙදර ඇති ආරක්ෂිත සහ අනතුරුදායක දේවල් දරුවාට පෙන්වන්න. විදුලි පේනු, කත්තරිය, ගිනිකූරු වැනි දේවල් ළඟ නොයන්නේ ඇයිද කියා කතා කරන්න. "අනතුරක් නම් කාට කියන්නද?" කියා දරුවාගෙන් අහන්න. | Show your child the safe and dangerous things at home. Talk about why we don't go near power sockets, scissors, matches and similar things. Ask your child, "If there's danger, who would you tell?" | Parent activity card | Warm but serious, addressing the parent |

---

## Story 4 — දුකින් හිටපු යාලුවා (The sad friend)
*Theme: හැඟීම් සහ කරුණාව (Feelings and kindness)*

### Story pages

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story_04/sinhala/pg_01_sin` | රවි පාසලට ආවා. | Ravi came to school. | Page 1 | Light, everyday |
| `story_04/sinhala/pg_02_sin` | එයා ටිකක් දුකින් හිටියා. | He was a little sad. | Page 2 | Gentle, subdued |
| `story_04/sinhala/pg_03_sin` | කවි රවි ළඟට ආවා. | Kavi came over to Ravi. | Page 3 | Warm, caring |
| `story_04/sinhala/pg_04_sin` | කවි ඇහුවා, "ඔයා දුකින්ද?" | Kavi asked, "Are you sad?" | Page 4 | Kavi: gentle, concerned |
| `story_04/sinhala/pg_05_sin` | රවි කිව්වා, "මගේ සෙල්ලම් බෝලය නැතිවුණා." | Ravi said, "I lost my play ball." | Page 5 | Ravi: sad, quiet |
| `story_04/sinhala/pg_06_sin` | කවි කිව්වා, "අපි එකට සොයමු." | Kavi said, "Let's look for it together." | Page 6 | Kavi: encouraging, warm |
| `story_04/sinhala/pg_07_sin` | දෙන්නා බෝලය සොයාගත්තා. | The two of them found the ball. | Page 7 | Bright, relieved |
| `story_04/sinhala/pg_08_sin` | රවි සතුටු වුණා. කවි හොඳ මිතුරෙක් වුණා. | Ravi became happy. Kavi was a good friend. | Page 8 | Warm, satisfying close |

### Vocabulary

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story04_vocab_1` [NEEDS RECORDING] | දුක | Sadness | Vocabulary word 1 | Clear, simple |
| `story04_vocab_2` [NEEDS RECORDING] | සතුට | Happiness | Vocabulary word 2 | Clear, simple |
| `story04_vocab_3` [NEEDS RECORDING] | මිතුරා | Friend | Vocabulary word 3 | Clear, simple |
| `story04_vocab_4` [NEEDS RECORDING] | බෝලය | Ball | Vocabulary word 4 | Clear, simple |

### Picture questions

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story_04/sinhala/q_01_sin` | රවි දුකින් හිටියේ ඇයි? | Why was Ravi sad? | Picture question 1 | Curious, gentle |
| `stories/story_04_q_ans_01.m4a` | රවිගේ සෙල්ලම් බෝලය නැතිවූ නිසා. | Because his play ball was lost. | Picture question 1 — answer | Gentle, empathetic |
| `story_04/sinhala/q_02_sin` | කවි රවිට උදව් කළේ කොහොමද? | How did Kavi help Ravi? | Picture question 2 | Curious |
| `stories/story_04_q_ans_02.m4a` | කවි රවි සමඟ එකට බෝලය සොයාගත්තා. | Kavi searched for the ball together with Ravi. | Picture question 2 — answer | Warm, approving |
| `story_04/sinhala/q_03_sin` | දවස අන්තිමට රවි කොහොමද හිටියේ? | How was Ravi at the end of the day? | Picture question 3 | Curious |
| `stories/story_04_q_ans_03.m4a` | රවි සතුටු වුණා. | Ravi was happy. | Picture question 3 — answer | Cheerful |

### Speak after me

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story04_speak_after_me` [NEEDS RECORDING] | මම මිතුරාට උදව් කරනවා. | I help my friend. | Speak-after-me prompt | Clear, warm repetition |

### Parent activity

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story04_parent_activity` [NEEDS RECORDING] | දරුවා සමඟ හැඟීම් ගැන කතා කරන්න. "ඔයා දුකින් ඉන්නකොට කාට කියනවාද?" කියා අහන්න. දරුවාගේ මිතුරෙකු ගැන කතා කර, "ඔයාගේ යාළුවා දුකින් ඉන්නකොට ඔයා මොනවා කරනවාද?" යැයි විමසන්න. | Talk with your child about feelings. Ask, "When you're sad, who do you tell?" Talk about one of your child's friends and ask, "What would you do if your friend was sad?" | Parent activity card | Warm, gentle, addressing the parent |

---

## Story 5 — වැස්ස දවසේ පුංචි ගමන (A little trip on a rainy day)
*Theme: ස්වභාවය සහ කාලගුණය (Nature and weather)*

### Story pages

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story_05/sinhala/pg_01_sin` | අද උදේ අහස අඳුරු වුණා. පුංචි වැස්සක් වැටුණා. | The sky turned dark this morning. A little rain fell. | Page 1 | Calm, scene-setting |
| `story_05/sinhala/pg_02_sin` | නෙතු ජනේලයෙන් පිටත බැලුවා. | Nethu looked outside through the window. | Page 2 | Curious, quiet |
| `story_05/sinhala/pg_03_sin` | ඇය කිව්වා, "අම්මා, වැස්ස වැටෙනවා." | She said, "Mum, it's raining." | Page 3 | Nethu: bright, noticing |
| `story_05/sinhala/pg_04_sin` | අම්මා කිව්වා, "වැස්සට අපි කුඩයක් ගන්නවා." | Mum said, "For the rain, we'll take an umbrella." | Page 4 | Mum: warm, practical |
| `story_05/sinhala/pg_05_sin` | නෙතු කුඩය අරගෙන අම්මා එක්ක ගියා. | Nethu took the umbrella and went with Mum. | Page 5 | Light, cheerful |
| `story_05/sinhala/pg_06_sin` | පාරේ වතුර බිංදු දිලිසුණා. | Water drops sparkled on the road. | Page 6 | Gentle wonder |
| `story_05/sinhala/pg_07_sin` | නෙතු වැස්ස හඬ අහලා සතුටු වුණා. | Nethu was happy hearing the sound of the rain. | Page 7 | Calm, contented close |

### Vocabulary

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story05_vocab_1` [NEEDS RECORDING] | වැස්ස | Rain | Vocabulary word 1 | Clear, simple |
| `story05_vocab_2` [NEEDS RECORDING] | කුඩය | Umbrella | Vocabulary word 2 | Clear, simple |
| `story05_vocab_3` [NEEDS RECORDING] | අහස | Sky | Vocabulary word 3 | Clear, simple |
| `story05_vocab_4` [NEEDS RECORDING] | ජනේලය | Window | Vocabulary word 4 | Clear, simple |

### Picture questions

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story_05/sinhala/q_01_sin` | වැස්ස වෙලාවට අපි මොකක්ද ගන්නේ? | What do we take when it's raining? | Picture question 1 | Curious |
| `stories/story_05_q_ans_01.m4a` | කුඩයක් ගන්නවා. | We take an umbrella. | Picture question 1 — answer | Warm, confirming |
| `story_05/sinhala/q_02_sin` | නෙතු ජනේලයෙන් දැක්කේ මොකක්ද? | What did Nethu see from the window? | Picture question 2 | Curious |
| `stories/story_05_q_ans_02.m4a` | නෙතු ජනේලයෙන් වැස්ස දැක්කා. | Nethu saw the rain from the window. | Picture question 2 — answer | Warm |
| `story_05/sinhala/q_03_sin` | නෙතු සතුටු වුණේ ඇයි? | Why was Nethu happy? | Picture question 3 | Curious |
| `stories/story_05_q_ans_03.m4a` | නෙතු වැස්ස හඬ අහලා සතුටු වුණා. | Nethu was happy hearing the sound of the rain. | Picture question 3 — answer | Warm, contented |

### Speak after me

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story05_speak_after_me` [NEEDS RECORDING] | වැස්සට මම කුඩයක් ගන්නවා. | I take an umbrella for the rain. | Speak-after-me prompt | Clear, cheerful repetition |

### Parent activity

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story05_parent_activity` [NEEDS RECORDING] | වැස්ස දවසක ජනේලය ළඟ දරුවා සමඟ ඉඳ, "ඔයාට ඇහෙනවාද?" කියා අහන්න. වැස්ස හඬ, ගිගුරුම, වතුර ගලා යාම ගැන කතා කරන්න. "වැස්සට ගෙදරින් යනකොට අපි මොනවා ගන්නවාද?" කියා දරුවාගෙන් අහන්න. | On a rainy day, sit with your child by the window and ask, "Can you hear it?" Talk about the sound of rain, thunder, and water flowing. Ask your child, "What do we take when we leave home in the rain?" | Parent activity card | Warm, gentle, addressing the parent |

---

## Story 6 — මගේ පළමු පාසල් දවස (My first school day)
*Theme: පාසල් ජීවිතය (School life)*

### Story pages

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story_06/sinhala/pg_01_sin` | රනු අද පළමු වතාවට පාසලට ආවා. එයාට ටිකක් බය හිතුණා. | Ranu came to school for the first time today. He felt a little scared. | Page 1 | Gentle, nervous |
| `story_06/sinhala/pg_02_sin` | ගුරුවරිය සිනාසී කිව්වා, "ආයුබෝවන් රනු." රනුත් සිනාසුණා. | The teacher smiled and said, "Welcome, Ranu." Ranu smiled too. | Page 2 | Teacher: warm, welcoming; Ranu: relieved |
| `story_06/sinhala/pg_03_sin` | පාසලේ ළමයි ගීයක් ගැයුවා. රනුත් අහගෙන හිටියා. | The school children sang a song. Ranu listened along. | Page 3 | Bright, communal |
| `story_06/sinhala/pg_04_sin` | රනුත් අත් තට්ටු කළා. | Ranu clapped too. | Page 4 | Cheerful, joining in |
| `story_06/sinhala/pg_05_sin` | දවස අවසානයේ රනු කිව්වා, "මට පාසලට එන්න කැමතියි." | At the end of the day, Ranu said, "I like coming to school." | Page 5 | Proud, happy close |

### Vocabulary

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story06_vocab_1` [NEEDS RECORDING] | පාසල | School | Vocabulary word 1 | Clear, simple |
| `story06_vocab_2` [NEEDS RECORDING] | ගුරුවරිය | Teacher | Vocabulary word 2 | Clear, simple |
| `story06_vocab_3` [NEEDS RECORDING] | ළමයි | Children | Vocabulary word 3 | Clear, simple |
| `story06_vocab_4` [NEEDS RECORDING] | ගීතය | Song | Vocabulary word 4 | Clear, simple |

### Picture questions

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story_06/sinhala/q_01_sin` | රනුට ආයුබෝවන් කිව්වේ කවුද? | Who said welcome to Ranu? | Picture question 1 | Curious |
| `stories/story_06_q_ans_01.m4a` | ගුරුවරිය රනුට ආයුබෝවන් කිව්වා. | The teacher said welcome to Ranu. | Picture question 1 — answer | Warm |
| `story_06/sinhala/q_02_sin` | රනු පාසලේදී මොකද කළේ? | What did Ranu do at school? | Picture question 2 | Curious |
| `stories/story_06_q_ans_02.m4a` | රනු ගීයට අත් තට්ටු කළා. | Ranu clapped along to the song. | Picture question 2 — answer | Cheerful |
| `story_06/sinhala/q_03_sin` | දවස අන්තිමට රනු මොකක්ද කිව්වේ? | What did Ranu say at the end of the day? | Picture question 3 | Curious |
| `stories/story_06_q_ans_03.m4a` | "මට පාසලට එන්න කැමතියි" කිව්වා. | He said, "I like coming to school." | Picture question 3 — answer | Warm, proud |

### Speak after me

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story06_speak_after_me` [NEEDS RECORDING] | මට පාසලට එන්න කැමතියි. | I like coming to school. | Speak-after-me prompt | Clear, happy repetition |

### Parent activity

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story06_parent_activity` [NEEDS RECORDING] | දරුවා සමඟ පාසල ගැන කතා කරන්න. "ඔයාගේ ගුරුවරියගේ නම මොකද?" "ඔයාගේ යාළුවෝ කවුද?" කියා අහන්න. පාසලේ ළමයෙකුගේ දෙස, ගුරුවරිය, පාසල යන පින්තූර ඇඟිල්ලෙන් පෙන්නන්නට කියන්න. | Talk with your child about school. Ask, "What's your teacher's name?" "Who are your friends?" Ask your child to point at pictures of a child, a teacher, and a school. | Parent activity card | Warm, curious, addressing the parent |

---

## Story 7 — කුරුල්ලාගේ අලුත් මිතුරා (The bird's new friend)
*Theme: සතුන් සහ මිතුරුකම (Animals and friendship)*

### Story pages

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story_07/sinhala/pg_01_sin` | පුංචි කුරුල්ලා ගසක ඉඳගෙන හිටියා. | The little bird was sitting on a tree. | Page 1 | Gentle, scene-setting |
| `story_07/sinhala/pg_02_sin` | එයාට සෙල්ලම් කරන්න මිතුරෙක් ඕන වුණා. | It wanted a friend to play with. | Page 2 | Wistful, hopeful |
| `story_07/sinhala/pg_03_sin` | එතකොට පුංචි හාවා වත්තට ආවා. | Just then, a little rabbit came into the garden. | Page 3 | Bright, a small surprise |
| `story_07/sinhala/pg_04_sin` | කුරුල්ලා කිව්වා, "ආයුබෝවන් හාවෝ." හාවා කිව්වා, "අපි එකට සෙල්ලම් කරමු." | The bird said, "Hello, Rabbit." The rabbit said, "Let's play together." | Page 4 | Bird: friendly; Rabbit: eager, warm |
| `story_07/sinhala/pg_05_sin` | කුරුල්ලා ගීයක් ගැයුවා. | The bird sang a song. | Page 5 | Light, musical |
| `story_07/sinhala/pg_06_sin` | හාවා සතුටින් නැටුවා. | The rabbit danced happily. | Page 6 | Playful, joyful |
| `story_07/sinhala/pg_07_sin` | දෙන්නා හොඳ මිතුරෝ වුණා. | The two of them became good friends. | Page 7 | Warm, satisfying close |

### Vocabulary

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story07_vocab_1` [NEEDS RECORDING] | කුරුල්ලා | Bird | Vocabulary word 1 | Clear, simple |
| `story07_vocab_2` [NEEDS RECORDING] | හාවා | Rabbit | Vocabulary word 2 | Clear, simple |
| `story07_vocab_3` [NEEDS RECORDING] | මල් | Flower | Vocabulary word 3 | Clear, simple |
| `story07_vocab_4` [NEEDS RECORDING] | ගස | Tree | Vocabulary word 4 | Clear, simple |

### Picture questions

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story_07/sinhala/q_01_sin` | කුරුල්ලාට හමුවුණේ කවුද? | Who did the bird meet? | Picture question 1 | Curious |
| `stories/story_07_q_ans_01.m4a` | කුරුල්ලාට හාවා හමු වුණා. | The bird met the rabbit. | Picture question 1 — answer | Warm |
| `story_07/sinhala/q_02_sin` | කුරුල්ලා මොකක්ද කළේ? | What did the bird do? | Picture question 2 | Curious |
| `stories/story_07_q_ans_02.m4a` | කුරුල්ලා ගීයක් ගැයුවා. | The bird sang a song. | Picture question 2 — answer | Bright |
| `story_07/sinhala/q_03_sin` | හාවා සතුටින් කළේ මොකක්ද? | What did the rabbit do happily? | Picture question 3 | Curious |
| `stories/story_07_q_ans_03.m4a` | හාවා සතුටින් නැටුවා. | The rabbit danced happily. | Picture question 3 — answer | Playful, cheerful |

### Speak after me

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story07_speak_after_me` [NEEDS RECORDING] | ඔයා මගේ මිතුරා. | You are my friend. | Speak-after-me prompt | Warm, sincere repetition |

### Parent activity

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story07_parent_activity` [NEEDS RECORDING] | සතුන්ගේ හඬවලින් සෙල්ලමක් කරමු. "කිවි කිවි" කියලා කුරුල්ලාගේ හඬ කියලා, ඒ හඬට ගැලපෙන කුරුල්ලාගේ පින්තූරය දරුවාට පෙන්වන්න කියන්න. ඊට පස්සේ හාවාගේ පින්තූරය පෙන්නලා, "හාවා මොන හඬක් දෙයිද?" කියා දරුවාගෙන් අහන්න. | Let's play a game with animal sounds. Say "tweet tweet" for the bird's sound and ask your child to point at the picture that matches that sound. Then show the rabbit's picture and ask your child, "What sound does the rabbit make?" | Parent activity card | Playful, addressing the parent |

---

## Story 8 — වත්ත පිරිසිදු කරමු (Let's clean the garden)
*Theme: පරිසරය (Environment)*

### Story pages

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story_08/sinhala/pg_01_sin` | බිනු වත්තේ කොළ වැටී තිබෙනවා දැක්කා. | Binu saw that leaves had fallen in the garden. | Page 1 | Observant, calm |
| `story_08/sinhala/pg_02_sin` | ඔහු අම්මාට කිව්වා, "වත්ත අපිරිසිදුයි." | He told Mum, "The garden is dirty." | Page 2 | Binu: matter-of-fact |
| `story_08/sinhala/pg_03_sin` | අම්මා කිව්වා, "අපි එකට පිරිසිදු කරමු." | Mum said, "Let's clean it up together." | Page 3 | Mum: warm, inviting |
| `story_08/sinhala/pg_04_sin` | බිනු කොළ ටික කූඩයට දැම්මා. | Binu put the leaves in the basket. | Page 4 | Busy, helpful |
| `story_08/sinhala/pg_05_sin` | අම්මා මල් පැළයට වතුර දැම්මා. | Mum watered the flower plant. | Page 5 | Gentle, caring |
| `story_08/sinhala/pg_06_sin` | වත්ත ලස්සන වුණා. බිනු කිව්වා, "මම වත්තට ආදරෙයි." | The garden became beautiful. Binu said, "I love the garden." | Page 6 | Warm, proud close |

### Vocabulary

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story08_vocab_1` [NEEDS RECORDING] | කොළ | Leaves | Vocabulary word 1 | Clear, simple |
| `story08_vocab_2` [NEEDS RECORDING] | මල් | Flower | Vocabulary word 2 | Clear, simple |
| `story08_vocab_3` [NEEDS RECORDING] | වත්ත | Garden | Vocabulary word 3 | Clear, simple |

### Picture questions

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story_08/sinhala/q_01_sin` | බිනු කොළ දැම්මේ කොහෙටද? | Where did Binu put the leaves? | Picture question 1 | Curious |
| `stories/story_08_q_ans_01.m4a` | බිනු කොළ කූඩයට දැම්මා. | Binu put the leaves in the basket. | Picture question 1 — answer | Warm |
| `story_08/sinhala/q_02_sin` | අම්මා මොකටද වතුර දැම්මේ? | What did Mum water? | Picture question 2 | Curious |
| `stories/story_08_q_ans_02.m4a` | අම්මා මල් පැළයට වතුර දැම්මා. | Mum watered the flower plant. | Picture question 2 — answer | Warm |
| `story_08/sinhala/q_03_sin` | වත්ත අන්තිමේ කොහොමද වුණේ? | How did the garden turn out in the end? | Picture question 3 | Curious |
| `stories/story_08_q_ans_03.m4a` | වත්ත ලස්සන (පිරිසිදු) වුණා. | The garden became beautiful (clean). | Picture question 3 — answer | Warm, satisfied |

### Speak after me

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story08_speak_after_me` [NEEDS RECORDING] | මම වත්ත පිරිසිදු කරනවා. | I clean the garden. | Speak-after-me prompt | Clear, proud repetition |

### Parent activity

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story08_parent_activity` [NEEDS RECORDING] | කොළ, මල් පැළ සහ කසළ පින්තූර කපාගෙන වර්ග කරමු. "මේක කූඩයට දාන්න ඕනේද, නැත්නම් වතුර දාන්න ඕනේද?" කියා දරුවාගෙන් අහන්න. ඊට පස්සේ දරුවා සමඟ ගෙදර වත්තේ පුංචි පිරිසිදු කිරීමේ වැඩක් කරන්න. | Cut out pictures of leaves, flower plants and rubbish and sort them. Ask your child, "Should this go in the basket, or should we water it?" Then do a little cleaning job in the home garden together with your child. | Parent activity card | Warm, practical, addressing the parent |

---

## Story 9 — අඹ බෙදාගත් නෙතු (Nethu who shared the mango)
*Theme: බෙදාගැනීම සහ වටිනාකම් (Sharing and values)*

### Story pages

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story_09/sinhala/pg_01_sin` | නෙතුට අඹ දෙකක් තිබුණා. රවිට අඹ තිබුණේ නැහැ. | Nethu had two mangoes. Ravi had no mangoes. | Page 1 | Neutral, scene-setting |
| `story_09/sinhala/pg_02_sin` | නෙතු රවි දිහා බැලුවා. රවි ටිකක් නිහඬව හිටියා. | Nethu looked at Ravi. Ravi was quiet for a moment. | Page 2 | Thoughtful, a little wistful |
| `story_09/sinhala/pg_03_sin` | නෙතු කිව්වා, "රවි, මේ අඹ එක ඔයාට." | Nethu said, "Ravi, this mango is for you." | Page 3 | Nethu: warm, generous |
| `story_09/sinhala/pg_04_sin` | රවි සතුටින් කිව්වා, "ස්තුතියි නෙතු." | Ravi said happily, "Thank you, Nethu." | Page 4 | Ravi: grateful, delighted |
| `story_09/sinhala/pg_05_sin` | දෙන්නා එකට අඹ කෑවා. බෙදාගන්න එක හොඳ දෙයක්. | They ate the mangoes together. Sharing is a good thing. | Page 5 | Warm, satisfying close |

### Vocabulary

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story09_vocab_1` [NEEDS RECORDING] | අඹ | Mango | Vocabulary word 1 | Clear, simple |
| `story09_vocab_2` [NEEDS RECORDING] | බෙදාගන්න | Share | Vocabulary word 2 | Clear, simple |

### Picture questions

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story_09/sinhala/q_01_sin` | නෙතුට මුලින් තිබුණේ මොනවාද? | What did Nethu have at first? | Picture question 1 | Curious |
| `stories/story_09_q_ans_01.m4a` | නෙතුට අඹ දෙකක් තිබුණා. | Nethu had two mangoes. | Picture question 1 — answer | Warm |
| `story_09/sinhala/q_02_sin` | නෙතු රවිට මොකක්ද දුන්නේ? | What did Nethu give Ravi? | Picture question 2 | Curious |
| `stories/story_09_q_ans_02.m4a` | නෙතු රවිට අඹ එකක් දුන්නා. | Nethu gave Ravi one mango. | Picture question 2 — answer | Warm |
| `story_09/sinhala/q_03_sin` | අන්තිමට දෙන්නා මොකද කළේ? | What did the two of them do at the end? | Picture question 3 | Curious |
| `stories/story_09_q_ans_03.m4a` | දෙන්නා එකට අඹ කෑවා. | They ate the mangoes together. | Picture question 3 — answer | Warm, satisfied |

### Speak after me

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story09_speak_after_me` [NEEDS RECORDING] | මම මගේ මිතුරා සමඟ බෙදාගන්නවා. | I share with my friend. | Speak-after-me prompt | Warm, sincere repetition |

### Parent activity

| ID | Sinhala (record this) | English meaning | When it plays | Say it like |
|----|------------------------|-----------------|---------------|-------------|
| `story09_parent_activity` [NEEDS RECORDING] | හොඳ ක්‍රියාවක් සහ නරක ක්‍රියාවක් පෙන්වන පින්තූර දෙකක් දරුවාට පෙන්වන්න. "කුමන එකද හොඳ ක්‍රියාව?" කියා දරුවාගෙන් අහන්න. දරුවා මොකක් හරි බෙදාගත් අවස්ථාවක් මතක් කරලා, "ඔයා බෙදාගත්තාම ඔයාටත් යාළුවාටත් සතුටුද?" කියා කතා කරන්න. | Show your child two pictures — one of a good deed and one of a bad deed. Ask your child, "Which one is the good deed?" Remind your child of a time they shared something, and ask, "When you shared, were both you and your friend happy?" | Parent activity card | Warm, reflective, addressing the parent |

---

## Story titles (cover / menu)

Each story's cover screen plays a short narrated title before the story
starts — these already have dedicated recordings.

| ID | Sinhala (record this) | English meaning | When it plays |
|----|------------------------|-----------------|---------------|
| `stories/story_01_title.m4a` | කෑමට කලින් අත් සෝදමු | Let's wash hands before eating | Story 1 cover |
| `stories/story_02_title.m4a` | නෙතු පොළට යනවා | Nethu goes to the market | Story 2 cover |
| `stories/story_03_title.m4a` | විදුලි පේනු ළඟ සෙල්ලම් නොකරමු | Don't play near power sockets | Story 3 cover |
| `stories/story_04_title.m4a` | දුකින් හිටපු යාලුවා | The sad friend | Story 4 cover |
| `stories/story_05_title.m4a` | වැස්ස දවසේ පුංචි ගමන | A little trip on a rainy day | Story 5 cover |
| `stories/story_06_title.m4a` | මගේ පළමු පාසල් දවස | My first school day | Story 6 cover |
| `stories/story_07_title.m4a` | කුරුල්ලාගේ අලුත් මිතුරා | The bird's new friend | Story 7 cover |
| `stories/story_08_title.m4a` | වත්ත පිරිසිදු කරමු | Let's clean the garden | Story 8 cover |
| `stories/story_09_title.m4a` | අඹ බෙදාගත් නෙතු | Nethu who shared the mango | Story 9 cover |

---

## Recording checklist

- [ ] One audio file per `ID` above (`.mp3`, mono, normalised).
- [ ] For every row **without** `[NEEDS RECORDING]` (all story-page lines,
      all picture questions and answers, all 9 titles), play back the
      existing file and confirm it still matches the text shown here.
- [ ] Every story's **vocabulary words**, **speak-after-me** line, and
      **parent activity** paragraph currently have *no* Sinhala recording at
      all (only Tamil) — these are the priority `[NEEDS RECORDING]` items:
      31 vocabulary words, 9 speak-after-me lines and 9 parent-activity
      paragraphs (49 clips in total) across the 9 stories.
- [ ] Keep the character voicing consistent across all 9 stories where the
      same character reappears in spirit (Mum, a grandparent, a teacher) even
      though names differ story to story.
- [ ] After recording, place files under `assets/audio/story_XX/sinhala/`
      (page/question lines) or `assets/audio/stories/` (titles, answers,
      and the new vocabulary/speak-after-me/parent-activity clips) to match
      the existing folder conventions.

*Total covered: 9 stories — 55 story-page lines, 31 vocabulary words, 28
picture questions (with 28 answers), 9 speak-after-me lines, 9 parent-activity
paragraphs, and 9 story titles.*
