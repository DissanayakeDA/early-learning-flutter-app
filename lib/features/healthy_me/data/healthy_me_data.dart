import '../models/health_activity.dart';
import '../models/health_module.dart';

final List<HealthModule> healthyMeModules = [
  // Module 1: Handwashing Hero
  HealthModule(
    id: 'handwashing_hero',
    title: 'Handwashing Hero',
    sinhalaTitle: '',
    icon: '🧼',
    description: 'නිවැරදිව අත් සෝදා පිරිසිදු වෙන ආකාරය ඉගෙන ගනිමු.',
    activities: [
      HealthActivity(
        id: 'handwash_storybook',
        title: 'කතන්දරය: පිරිසිදු හාවා 🐰',
        description: 'මිදුලේ සෙල්ලම් කර ආ පසු අත් සේදීම පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, අපි අද සෙල්ලම් කරන්න ගිහින් ආවම අත් හෝදන්න අමතක වුණ හාවා පැටියාගේ කතන්දරය කියවමුද?',
        gameData: {
          'english': {
            'title': 'Story: Clean Bunny 🐰',
            'voicePrompt': 'Sweetheart, shall we read the story of the bunny who forgot to wash his hands after playing today?',
            'pages': [
              {
                'text': 'The little bunny came home in the evening after playing in the yard with his friends.'
              },
              {
                'text': 'But because he played, both of the bunny\'s hands were muddy and full of germs.'
              },
              {
                'text': 'When he tried to eat without washing his hands, his mother said, \'First wash your hands with soap and then come.\''
              },
              {
                'text': 'The bunny applied soap and washed both his hands well. All the germs were washed away with the water!'
              },
              {
                'text': 'What should the bunny do first after coming back from playing in the yard, before eating?',
                'choices': [
                  {
                    'text': 'Eat quickly 🍌',
                    'feedback': 'No sweetheart, eating with dirty hands can give you a stomachache.'
                  },
                  {
                    'text': 'Wash hands with soap 🧼',
                    'feedback': 'Very good! Washing hands with soap is the correct way.'
                  }
                ]
              }
            ]
          },

          'tamil': {
            'title': 'கதை: சுத்தமான முயல் 🐰',
            'voicePrompt': 'தங்கம், நாம் இன்று விளையாடச் சென்று வந்ததும் கை கழுவ மறந்த முயல் குட்டியின் கதையைப் படிப்போமா?',
            'pages': [
              {
                'text': 'சின்ன முயல் குட்டி தன் நண்பர்களுடன் சேர்ந்து மாலையில் முற்றத்தில் விளையாடிவிட்டு வீட்டிற்கு வந்தது.'
              },
              {
                'text': 'ஆனால் விளையாடியதால் முயல் குட்டியின் இரண்டு கைகளிலும் சேறு பட்டு, கிருமிகள் நிறைந்திருந்தன.'
              },
              {
                'text': 'கை கழுவாமல் சாப்பிட முயன்றபோது அம்மா கூறினார், "முதலில் சோப்பு போட்டு கை கழுவிவிட்டு வா" என்று.'
              },
              {
                'text': 'முயல் குட்டி சோப்பு போட்டு நன்றாக இரண்டு கைகளையும் தேய்த்து கழுவியது. கிருமிகள் அனைத்தும் தண்ணீருடன் கழுவிச் சென்றன!'
              },
              {
                'text': 'முயல் குட்டி முற்றத்தில் விளையாடிவிட்டு வந்ததும் சாப்பிட முன் முதலில் என்ன செய்ய வேண்டும்?',
                'choices': [
                  {
                    'text': 'வேகமாகச் சாப்பிடுவது 🍌',
                    'feedback': 'இல்லை தங்கம், அழுக்கு கைகளுடன் சாப்பிட்டால் வயிற்று வலி வரலாம்.'
                  },
                  {
                    'text': 'சோப்பு போட்டு கை கழுவுவது 🧼',
                    'feedback': 'மிகவும் நன்று! சோப்பு போட்டு கை கழுவுவது தான் சரியான முறை.'
                  }
                ]
              }
            ]
          },
          'pages': [
            {
              'emoji': '🐰🏡',
              'text':
                  'චූටි හාවා පැටියා යාළුවොත් එක්ක එකතු වෙලා හවස් වරුවේ මිදුලේ සෙල්ලම් කරලා ගෙදර ආවා.'
            },
            {
              'emoji': '🖐️🦠',
              'text':
                  'නමුත් සෙල්ලම් කරපු නිසා හාවා පැටියාගේ අත් දෙකේම මඩ ගෑවිලා, විෂබීජ පිරිලා තිබුණා.'
            },
            {
              'emoji': '🧼🚿',
              'text':
                  'අත් හෝදන්නේ නැතුව කෑම කන්න හදද්දී අම්මා කිව්වා, "මුලින්ම සබන් ගාලා අත් හෝදලා එන්න" කියලා.'
            },
            {
              'emoji': '💦✨',
              'text':
                  'හාවා පැටියා සබන් ගාලා හොඳින් අත් දෙක අතුල්ලා සෝදා ගත්තා. විෂබීජ හැමෝම වතුරෙන් සේදිලා ගියා!'
            },
            {
              'emoji': '❓',
              'text':
                  'හාවා පැටියා මිදුලේ සෙල්ලම් කරලා ආවම කෑම කන්න කලින් මුලින්ම කරන්න ඕනේ මොකක්ද?',
              'choices': [
                {
                  'text': 'ඉක්මනින්ම කෑම කනවා 🍌',
                  'imagePath': 'assets/images/animals_and_behaviors/bunny_eating_sticker.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ පැටියෝ, අපිරිසිදු අත්වලින් කෑවොත් බඩේ අමාරු හැදෙන්න පුළුවන්.'
                },
                {
                  'text': 'සබන් ගාලා අත් සෝදනවා 🧼',
                  'imagePath': 'assets/images/animals_and_behaviors/bunny_wash_sticker.png',
                  'isCorrect': true,
                  'feedback':
                      'හරිම ශෝක්! සබන් ගාලා අත් හෝදන එක තමයි නිවැරදිම ක්‍රමය.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'handwash_dirty_hands_storybook',
        title: 'කතන්දරය: අපිරිසිදු අත් සහ බඩේ අමාරුව 🤢',
        description: 'අපිරිසිදු අත්වලින් කෑම කෑමේ ආදීන පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, සෙෙල්ලම් කරලා ඇවිත් අත් නොසෝදා කෑම කාපු බනී පැටියාට සිද්ධ වුණු දේ අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Dirty Hands and Stomachache 🤢',
            'voicePrompt': 'Sweetheart, shall we hear what happened to the bunny who ate without washing his hands after playing?',
            'pages': [
              {
                'text': 'The little bunny played ball and dug sand hills in the yard with his sister.'
              },
              {
                'text': 'The bunny\'s hands were covered with dirt and dark germs.'
              },
              {
                'text': 'The bunny tried to eat a sandwich from the living room without washing his hands.'
              },
              {
                'text': 'His sister held his hands and washed them well with soap and water. Now his hands are clean!'
              },
              {
                'text': 'What kind of illness can we get if we eat with dirty hands?',
                'choices': [
                  {
                    'text': 'Severe stomachache 🤢',
                    'feedback': 'Exactly right! Germs from dirty hands can go to the stomach and cause stomachaches.'
                  },
                  {
                    'text': 'Earache 👂',
                    'feedback': 'No sweetheart, eating with dirty hands causes a stomachache.'
                  }
                ]
              }
            ]
          },

          'tamil': {
            'title': 'கதை: அழுக்கு கைகளும் வயிற்று வலியும் 🤢',
            'voicePrompt': 'தங்கம், விளையாடிவிட்டு வந்து கைகளைக் கழுவாமல் சாப்பிட்ட பன்னிக்குட்டிக்கு என்ன நடந்தது என்று கேட்போமா?',
            'pages': [
              {
                'text': 'சின்ன பன்னிக்குட்டி தன் அக்காவுடன் சேர்ந்து முற்றத்தில் மணல் குன்றுகளை தோண்டி பந்து விளையாடியது.'
              },
              {
                'text': 'பன்னிக்குட்டியின் கைகளில் மணலும் கருமையான கிருமிகளும் நிறைந்திருந்தன.'
              },
              {
                'text': 'பன்னிக்குட்டி கை கழுவாமல் வரவேற்பறையில் இருந்த சாண்ட்விச்சை சாப்பிட முயன்றது.'
              },
              {
                'text': 'அக்கா பன்னியின் கைகளைப் பிடித்து சோப்பு மற்றும் தண்ணீர் ஊற்றி நன்றாகக் கழுவினார். இப்போது கைகள் சுத்தமாக உள்ளன!'
              },
              {
                'text': 'அழுக்கு கைகளுடன் சாப்பிட்டால் நமக்கு என்ன நோய் வரக்கூடும்?',
                'choices': [
                  {
                    'text': 'கடுமையான வயிற்று வலி 🤢',
                    'feedback': 'மிகவும் சரி! அழுக்கு கைகளில் உள்ள கிருமிகள் வயிற்றுக்குள் சென்று வயிற்று வலியை ஏற்படுத்தலாம்.'
                  },
                  {
                    'text': 'காது வலி 👂',
                    'feedback': 'இல்லை தங்கம், அழுக்கு கைகளுடன் சாப்பிட்டால் வயிற்று வலி தான் வரும்.'
                  }
                ]
              }
            ]
          },
          'pages': [
            {
              'emoji': '🧑‍🤝‍🧑⚽',
              'text':
                  'චූටි බනී පැටියා අක්කා එක්ක මිදුලේ පස් කඳු හාරමින් බෝල සෙල්ලම් කළා.'
            },
            {
              'emoji': '🖐️🤢',
              'text':
                  'බනී පැටියාගේ අත්වල පස් සහ අඳුරු විෂබීජ ගොඩක් ගෑවිලා තිබුණා.'
            },
            {
              'emoji': '🥪😋',
              'text':
                  'බනී පැටියා අත් හෝදන්නේ නැතුව සාලේ තිබුණු සැන්ඩ්විච් එකක් කන්න හැදුවා.'
            },
            {
              'emoji': '🧼💦',
              'text':
                  'අක්කා බනීගේ අතින් අල්ලගෙන සබන් සහ වතුර දාලා හොඳින් සෝදා හැරියා. දැන් අත් පිරිසිදුයි!'
            },
            {
              'emoji': '❓',
              'text':
                  'අපිරිසිදු අත්වලින් කෑම කෑවොත් අපට මොන වගේ ලෙඩක් හැදෙන්න පුළුවන්ද?',
              'choices': [
                {
                  'text': 'තද බඩේ අමාරුවක් 🤢',
                  'imagePath': 'assets/images/animals_and_behaviors/bunny_stomachache_sticker.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! අපිරිසිදු අත්වල ඇති විෂබීජ බඩට ගොස් බඩේ අමාරු හැදෙන්න පුළුවන්.'
                },
                {
                  'text': 'කන් කැක්කුමක් 👂',
                  'imagePath': 'assets/images/animals_and_behaviors/bunny_earache_sticker.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ පැටියෝ, අපිරිසිදු අත්වලින් කෑවොත් හැදෙන්නේ බඩේ අමාරුවක්.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'handwash_steps_sequence',
        title: 'ක්‍රියාකාරකම: අත් සෝදන පියවර 🧼',
        description: 'නිවැරදිව අත් සෝදන පියවර පිළිවෙළට සකසන්න.',
        gameType: HealthGameType.sequence,
        voicePrompt: 'පැටියෝ, අපි අත් සෝදන නිවැරදි පියවර පිළිවෙළට සකසමුද?',
        gameData: {
          'english': {
            'title': 'Activity: Handwashing Steps 🧼',
            'voicePrompt': 'Sweetheart, shall we arrange the correct steps of washing hands in order?',
            'steps': [
              {
                'id': 'step1',
                'text': 'Wet both hands with water and apply soap. 🧼'
              },
              {
                'id': 'step2',
                'text': 'Rub palms and fingers together thoroughly. 🖐️'
              },
              {
                'id': 'step3',
                'text': 'Clean nails and the back of the hands. ✨'
              },
              {
                'id': 'step4',
                'text': 'Rinse hands well under clean water. 💦'
              },
              {
                'id': 'step5',
                'text': 'Wipe and dry hands with a clean towel. 🧣'
              }
            ]
          },

          'tamil': {
            'title': 'செயல்பாடு: கை கழுவும் படிகள் 🧼',
            'voicePrompt': 'தங்கம், நாம் கை கழுவும் சரியான படிகளை வரிசைப்படுத்துவோமா?',
            'steps': [
              {'id': 'step1', 'text': 'இரு கைகளையும் நீரினால் நனைத்து சோப்பு தேய்க்கவும். 🧼'},
              {'id': 'step2', 'text': 'உள்ளங்கைகளையும் விரல்களையும் நன்றாகத் தேய்க்கவும். 🖐️'},
              {'id': 'step3', 'text': 'நகங்களையும் கைகளின் பின்புறத்தையும் சுத்தம் செய்யவும். ✨'},
              {'id': 'step4', 'text': 'சுத்தமான நீரினால் கைகளை நன்றாகக் கழுவவும். 💦'},
              {'id': 'step5', 'text': 'சுத்தமான துண்டினால் கைகளைத் துடைத்து உலர்த்தவும். 🧣'},
            ]
          },
          'steps': [
            {
              'id': 'step1',
              'text': 'අත් දෙක වතුරෙන් තෙත් කර සබන් ගාන්න. 🧼',
              'correctOrder': 0,
            },
            {
              'id': 'step2',
              'text': 'අත්ල සහ ඇඟිලි හොඳින් අතුල්ලන්න. 🖐️',
              'correctOrder': 1,
            },
            {
              'id': 'step3',
              'text': 'නියපොතු සහ අත්වල පිටුපස පිරිසිදු කරන්න. ✨',
              'correctOrder': 2,
            },
            {
              'id': 'step4',
              'text': 'පිරිසිදු ජලයෙන් අත් හොඳින් සෝදා හරින්න. 💦',
              'correctOrder': 3,
            },
            {
              'id': 'step5',
              'text': 'පිරිසිදු තුවායකින් අත් පිසදා වේලන්න. 🧣',
              'correctOrder': 4,
            },
          ]
        },
      ),
    ],
  ),

  // Module 2: Bright Smile
  HealthModule(
    id: 'bright_smile',
    title: 'Bright Smile',
    sinhalaTitle: 'දත් මදින්න',
    icon: '😁',
    description: 'දත් මදින නිවැරදි පිළිවෙළ ඉගෙන ගෙන ලස්සන සිනහවක් ලබා ගනිමු.',
    activities: [
      HealthActivity(
        id: 'brush_teeth_storybook',
        title: 'කතන්දරය: කම්මැලි සිංහ පැටියා 🦁',
        description: 'දිනපතා දත් මැදීමේ වැදගත්කම පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, දත් මදින්න කම්මැලි වෙලා දතක් රිදුණු සිංහ පැටියාගේ කතාව අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Lazy Lion Cub 🦁',
            'voicePrompt': 'Sweetheart, shall we listen to the story of the lion cub who got a toothache because he was too lazy to brush his teeth?',
            'pages': [
              {
                'text': 'The lion cub used to eat sweet candies every night and go to sleep without brushing his teeth.'
              },
              {
                'text': 'One morning when the lion cub woke up, his tooth started to ache badly due to cavities.'
              },
              {
                'text': 'Doctor Elephant uncle told him, \'If you brush your teeth in the morning and at night, they won\'t hurt\' and taught him how to brush.'
              },
              {
                'text': 'From that day, the lion cub brushed his teeth morning and night without fail. Now he has beautiful white teeth!'
              },
              {
                'text': 'How many times a day should we brush our teeth to keep them healthy and strong?',
                'choices': [
                  {
                    'text': 'Only once 🪥',
                    'feedback': 'No sweetheart, once a day is not enough. To protect your teeth well, you need to brush once more.'
                  },
                  {
                    'text': 'Twice (morning and night) 🪥🪥',
                    'feedback': 'Great! We must brush our teeth every morning after waking up and every night before going to bed.'
                  }
                ]
              }
            ]
          },

          'tamil': {
          'title': 'கதை: சோம்பேறி சிங்கக்குட்டி 🦁',
          'voicePrompt': 'தங்கம், பல் துலக்க சோம்பேறித்தனம் பட்டு பல் வலி வந்த சிங்கக்குட்டியின் கதையைக் கேட்போமா?',
          'pages': [
                    {
                              'text': 'சிங்கக்குட்டி தினமும் இரவில் இனிப்பான மிட்டாய்களைச் சாப்பிட்டுவிட்டு பல் துலக்காமல் தூங்கும் பழக்கத்தைக் கொண்டிருந்தது.'
                    },
                    {
                              'text': 'ஒரு நாள் காலையில் சிங்கக்குட்டி எழுந்தபோது, சொத்தைப் பல் காரணமாக பல் கடுமையாக வலிக்கத் தொடங்கியது.'
                    },
                    {
                              'text': 'யானை மருத்துவர் மாமா, \'காலையிலும் இரவிலும் பல் துலக்கினால் பல் வலிக்காது\' என்று கூறி பல் துலக்கும் முறையைக் கற்றுக் கொடுத்தார்.'
                    },
                    {
                              'text': 'அன்று முதல் சிங்கக்குட்டி காலையிலும் இரவிலும் தவறாமல் பல் துலக்கியது. இப்போது அதற்கு அழகான வெள்ளை பற்கள் உள்ளன!'
                    },
                    {
                              'text': 'நமது பற்களை ஆரோக்கியமாகவும் வலுவாகவும் வைத்திருக்க ஒரு நாளைக்கு எத்தனை முறை பல் துலக்க வேண்டும்?',
                              'choices': [
                                        {
                                                  'text': 'ஒரு முறை மட்டும் 🪥',
                                                  'feedback': 'இல்லை தங்கம், ஒரு நாளைக்கு ஒரு முறை மட்டும் போதாது. பற்களை நன்றாகப் பாதுகாக்க மேலும் ஒரு முறை துலக்க வேண்டும்.'
                                        },
                                        {
                                                  'text': 'இரு முறை (காலையிலும் இரவிலும்) 🪥🪥',
                                                  'feedback': 'அருமை! தினமும் காலையில் எழுந்த பிறகும் இரவில் தூங்குவதற்கு முன்பும் பல் துலக்க வேண்டும்.'
                                        }
                              ]
                    }
          ]
          },

          'pages': [
            {
              'emoji': '🦁🍬',
              'text':
                  'සිංහ පැටියා හැමදාම රෑට පැණිරස ටොෆි කාලා දත් මදින්නේ නැතුව නිදි යන්න පුරුදු වෙලා හිටියා.'
            },
            {
              'emoji': '🦷😢',
              'text':
                  'දවසක් උදේ සිංහ පැටියා ඇහැරෙනකොට දතක් පණුවෝ කාලා තදින් රිදෙන්න ගත්තා.'
            },
            {
              'emoji': '🪥🥛',
              'text':
                  'දොස්තර අලි මාමා කිව්වා, "උදේ සහ රෑට දත් මැද්දොත් දත් රිදෙන්නේ නැහැ" කියලා දත් මදින හැටි කියා දුන්නා.'
            },
            {
              'emoji': '✨😁',
              'text':
                  'එදා ඉඳන් සිංහ පැටියා උදේ සහ රෑට නොවරදවාම දත් මැද්දා. දැන් එයාට ලස්සන සුදු දත් තියෙනවා!'
            },
            {
              'emoji': '❓',
              'text':
                  'අපේ දත් නීරෝගීව සහ ශක්තිමත්ව තියාගන්න දිනකට කී පාරක් දත් මදින්න ඕනෙද?',
              'choices': [
                {
                  'text': 'එක් වරක් පමණක් 🪥',
                  'imagePath': 'assets/images/animals_and_behaviors/lion_one_finger.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ පැටියෝ, දවසකට එක පාරක් විතරක් මදි. හොඳින් දත් ආරක්ෂා කරන්න තව පාරක් මදින්න ඕනේ.'
                },
                {
                  'text': 'දෙපාරක් (උදේ සහ රෑ) 🪥🪥',
                  'imagePath': 'assets/images/animals_and_behaviors/lion_two_fingers.png',
                  'isCorrect': true,
                  'feedback':
                      'නියමයි! හැමදාම උදේ අවදි වූ පසු සහ රෑ නින්දට පෙර දත් මැදිය යුතුමයි.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'brush_teeth_dentist_storybook',
        title: 'කතන්දරය: දන්ත වෛද්‍ය හාවා සහ කැරට් 🥕',
        description: 'නීරෝගී දත් සහ වෛද්‍ය හමුව පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, දත් මදින්න අදිමදි කරලා දතක් රිදුණු රෝසි හාවා පැටියාගේ කතාව අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Dentist Rabbit and Carrots 🥕',
            'voicePrompt': 'Sweetheart, shall we listen to the story of Rosie rabbit who hesitated to brush her teeth and got a toothache?',
            'pages': [
              {
                'text': 'Rosie rabbit loved to eat carrots every day, but she was lazy to brush her teeth.'
              },
              {
                'text': 'One day while chewing a carrot, Rosie\'s tooth started to hurt badly.'
              },
              {
                'text': 'Mother took Rosie to Dentist Owl. The doctor cleaned the tooth and put medicine.'
              },
              {
                'text': 'The doctor said brushing twice a day makes teeth strong. Rosie happily brushed her teeth.'
              },
              {
                'text': 'What will happen to our teeth if we eat sweet candies and chocolates too often?',
                'choices': [
                  {
                    'text': 'Teeth become white and beautiful ✨',
                    'feedback': 'No sweetheart, sweet foods do not make teeth white.'
                  },
                  {
                    'text': 'Teeth decay and get cavities 🦷',
                    'feedback': 'Great! Sweet foods cause teeth to decay, so we should brush twice a day.'
                  }
                ]
              }
            ]
          },

          'tamil': {
          'title': 'கதை: பல் மருத்துவர் முயலும் கேரட்டும் 🥕',
          'voicePrompt': 'தங்கம், பல் துலக்க மறுத்து பல் வலி வந்த ரோசி முயல்குட்டியின் கதையைக் கேட்போமா?',
          'pages': [
                    {
                              'text': 'ரோசி முயல்குட்டி தினமும் கேரட் சாப்பிட விரும்பினாலும், பல் துலக்க சோம்பேறித்தனம் பட்டது.'
                    },
                    {
                              'text': 'ஒரு நாள் கேரட்டை மெல்லும்போது ரோசியின் பல் கடுமையாக வலிக்கத் தொடங்கியது.'
                    },
                    {
                              'text': 'அம்மா ரோசியை ஆந்தை பல் மருத்துவரிடம் அழைத்துச் சென்றார். மருத்துவர் பல்லை சுத்தம் செய்து மருந்து போட்டார்.'
                    },
                    {
                              'text': 'தினமும் இருமுறை பல் துலக்கினால் பற்கள் வலுவடையும் என்று மருத்துவர் கூறினார். ரோசி மகிழ்ச்சியுடன் பல் துலக்கியது.'
                    },
                    {
                              'text': 'அடிக்கடி இனிப்பு மிட்டாய்கள், சாக்லேட்டுகளை சாப்பிட்டால் நமது பற்களுக்கு என்ன ஆகும்?',
                              'choices': [
                                        {
                                                  'text': 'பற்கள் வெள்ளையாகி அழகாவது ✨',
                                                  'feedback': 'இல்லை தங்கம், இனிப்பு உணவுகளால் பற்கள் வெள்ளையாகாது.'
                                        },
                                        {
                                                  'text': 'சொத்தை விழுந்து பற்கள் மட்கிப்போவது 🦷',
                                                  'feedback': 'அருமை! இனிப்பு உணவுகளால் பற்கள் சொத்தையாகும் என்பதால் ஒரு நாளைக்கு இருமுறை பல் துலக்க வேண்டும்.'
                                        }
                              ]
                    }
          ]
          },

          'pages': [
            {
              'emoji': '🐰🥕',
              'text':
                  'රෝසි හාවා පැටියා හැමදාම කැරට් කන්න ආස වුණත් දත් මදින්න කම්මැලි කළා.'
            },
            {
              'emoji': '🦷😢',
              'text': 'දවසක් කැරට් හපද්දී රෝසිගේ දතක් තදින් රිදෙන්න ගත්තා.'
            },
            {
              'emoji': '🏥👩‍⚕️',
              'text':
                  'අම්මා රෝසිව දන්ත වෛද්‍ය බකමූණා ළඟට එක්ක ගියා. වෛද්‍යතුමා දත පිරිසිදු කර බේත් දැම්මා.'
            },
            {
              'emoji': '🪥✨',
              'text':
                  'වෛද්‍යතුමා කිව්වා දිනපතා දෙවරක් දත් මැද්දොත් දත් ශක්තිමත් වෙනවා කියලා. රෝසි සතුටින් දත් මැද්දා.'
            },
            {
              'emoji': '❓',
              'text':
                  'නිතරම පැණිරස ටොෆි, චොක්ලට් කෑවොත් අපේ දත්වලට මොකද වෙන්නේ?',
              'choices': [
                {
                  'text': 'දත් සුදු වී ලස්සන වීම ✨',
                  'imagePath': 'assets/images/animals_and_behaviors/bunny_smiling_teeth.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ පැටියෝ, පැණිරස කෑමවලින් දත් සුදු වෙන්නේ නැහැ.'
                },
                {
                  'text': 'දත් පණුවෝ කාලා දිරා යාම 🦷',
                  'imagePath': 'assets/images/animals_and_behaviors/bunny_toothache.png',
                  'isCorrect': true,
                  'feedback':
                      'නියමයි! පැණිරස කෑමවලින් දත් දිරා යන නිසා දවසට දෙපාරක් දත් මදින්න ඕනේ.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'brush_teeth_steps_sequence',
        title: 'ක්‍රියාකාරකම: දත් මදින පියවර 🪥',
        description: 'නිවැරදිව දත් මදින පියවර පිළිවෙළට සකසන්න.',
        gameType: HealthGameType.sequence,
        voicePrompt: 'පැටියෝ, අපි දත් මදින නිවැරදි පියවර පිළිවෙළට සකසමුද?',
        gameData: {
          'english': {
            'title': 'Activity: Brushing Steps 🪥',
            'voicePrompt': 'Sweetheart, shall we arrange the tooth brushing steps in the correct order?',
            'steps': [
              {
                'id': 'step1',
                'text': 'Put a pea-sized amount of toothpaste on the toothbrush. 🪥'
              },
              {
                'id': 'step2',
                'text': 'Brush front, back, and chewing surfaces of teeth. 🦷'
              },
              {
                'id': 'step3',
                'text': 'Gently brush the tongue for fresh breath. 👅'
              },
              {
                'id': 'step4',
                'text': 'Rinse mouth thoroughly with water and spit it out. 💦'
              },
              {
                'id': 'step5',
                'text': 'Wash the toothbrush and keep it in a clean place. 🪥'
              }
            ]
          },

          'tamil': {
            'title': 'செயல்பாடு: பல் துலக்கும் படிகள் 🪥',
            'voicePrompt': 'தங்கம், நாம் பல் துலக்கும் சரியான படிகளை வரிசைப்படுத்துவோமா?',
            'steps': [
              {'id': 'step1', 'text': 'பல் துலக்கியில் பற்பசையை வைக்கவும். 🪥'},
              {'id': 'step2', 'text': 'முன் பற்களையும் மேல் பற்களையும் வட்டமாகத் துலக்கவும். 😁'},
              {'id': 'step3', 'text': 'உள் பற்களையும் தாடைகளையும் நன்றாகத் துலக்கவும். 🦷'},
              {'id': 'step4', 'text': 'நீரினால் வாயை நன்றாகக் கழுவவும். 💦'},
              {'id': 'step5', 'text': 'பல் துலக்கியைக் கழுவி சுத்தமாக வைக்கவும். ✨'},
            ]
          },
          'steps': [
            {
              'id': 'step1',
              'text': 'දත් බුරුසුවට දන්තාලේප ස්වල්පයක් දමන්න. 🪥',
              'correctOrder': 0,
            },
            {
              'id': 'step2',
              'text': 'මුල් දත් සහ උඩ දත් රවුමට මදින්න. 😁',
              'correctOrder': 1,
            },
            {
              'id': 'step3',
              'text': 'ඇතුල් පැත්තේ දත් සහ හක්ක හොඳින් මදින්න. 🦷',
              'correctOrder': 2,
            },
            {
              'id': 'step4',
              'text': 'වතුරෙන් කට හොඳින් සෝදා හරින්න. 💦',
              'correctOrder': 3,
            },
            {
              'id': 'step5',
              'text': 'දත් බුරුසුව සෝදා පිරිසිදු කර තබන්න. ✨',
              'correctOrder': 4,
            },
          ]
        },
      ),
    ],
  ),

  // Module 3: Healthy Plate
  HealthModule(
    id: 'healthy_plate',
    title: 'Healthy Plate',
    sinhalaTitle: 'සෞඛ්‍ය ආහාර',
    icon: '🥗',
    description: 'ශරීරයට හිතකර ගුණදායක කෑම වර්ග තෝරන්න ඉගෙන ගනිමු.',
    activities: [
      HealthActivity(
        id: 'healthy_food_storybook',
        title: 'කතන්දරය: බඩ පිපුනු මී පැටියා 🐭',
        description: 'ගුණදායක ආහාර ගැනීමේ වැදගත්කම පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, පැණිරස කෑම විතරක් කන්න ගිහින් බඩේ අමාරුවක් හැදුණු මී පැටියාගේ කතාව අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: The Mouse with a Bloated Stomach 🐭',
            'voicePrompt': 'Sweetheart, shall we listen to the story of the mouse who got a stomachache after eating only sweet foods?',
            'pages': [
              {
                'text': 'The little mouse loved to eat only sweet donuts, chocolate, and sugary drinks every day.'
              },
              {
                'text': 'He disliked and avoided eating the vegetables, fruits, and healthy rice his mother made.'
              },
              {
                'text': 'One night, the mouse got a severe stomachache, his stomach bloated, and he started crying.'
              },
              {
                'text': 'Doctor uncle told him to eat healthy food. From that day, the mouse ate fruits, milk, and vegetables.'
              },
              {
                'text': 'What kind of food should we eat most to make our body strong and grow healthy?',
                'choices': [
                  {
                    'text': 'Donuts, candies, and soft drinks 🍩🍬🥤',
                    'feedback': 'No, eating those often will ruin your teeth and cause stomachaches.'
                  },
                  {
                    'text': 'Vegetables, fruits, rice, and milk 🥦🍎🍚🥛',
                    'feedback': 'Very good! Vegetables, fruits, and milk make our body strong.'
                  }
                ]
              }
            ]
          },

          'tamil': {
          'title': 'கதை: வயிறு உப்பிய எலிக்குட்டி 🐭',
          'voicePrompt': 'தங்கம், இனிப்பு உணவுகளை மட்டுமே சாப்பிட்டு வயிற்று வலி வந்த எலிக்குட்டியின் கதையைக் கேட்போமா?',
          'pages': [
                    {
                              'text': 'சின்ன எலிக்குட்டி தினமும் இனிப்பு டோனட்ஸ், சாக்லேட் மற்றும் குளிர்பானங்களை மட்டுமே சாப்பிட விரும்பியது.'
                    },
                    {
                              'text': 'அது அம்மா தயாரிக்கும் காய்கறிகள், பழங்கள் மற்றும் சத்தான சாதத்தை சாப்பிட விரும்பாமல் எப்போதும் தவிர்த்தது.'
                    },
                    {
                              'text': 'ஒரு நாள் இரவு எலிக்குட்டிக்கு கடுமையான வயிற்று வலி ஏற்பட்டு, வயிறு உப்பி அழத் தொடங்கியது.'
                    },
                    {
                              'text': 'சத்தான உணவை சாப்பிடுமாறு மருத்துவர் மாமா கூறினார். அன்று முதல் எலிக்குட்டி பழங்கள், பால் மற்றும் காய்கறிகளைச் சாப்பிட்டது.'
                    },
                    {
                              'text': 'நமது உடல் வலுவடைந்து ஆரோக்கியமாக வளர நாம் எந்த வகையான உணவுகளை அதிகம் சாப்பிட வேண்டும்?',
                              'choices': [
                                        {
                                                  'text': 'டோனட்ஸ், மிட்டாய்கள் மற்றும் குளிர்பானங்கள் 🍩🍬🥤',
                                                  'feedback': 'இல்லை, அவற்றை அடிக்கடி சாப்பிட்டால் பற்கள் கெட்டுப்போவதோடு வயிற்று வலியும் ஏற்படும்.'
                                        },
                                        {
                                                  'text': 'காய்கறிகள், பழங்கள், சாதம் மற்றும் பால் 🥦🍎🍚🥛',
                                                  'feedback': 'மிகவும் நன்று! காய்கறிகள், பழங்கள் மற்றும் பால் நமது உடலை வலுவாக்குகின்றன.'
                                        }
                              ]
                    }
          ]
          },

          'pages': [
            {
              'emoji': '🍩🥤',
              'text':
                  'චූටි මී පැටියා හැමදාම පැණිරස ඩෝනට්ස්, චොක්ලට් සහ පැණි බීම ජාති විතරක් කන්න ආස කලා.'
            },
            {
              'emoji': '🥗❌',
              'text':
                  'එයා අම්මා හදන එළවළු, පළතුරු සහ ගුණදායක බත් කන්න අකමැති වෙලා හැමවෙලේම මඟ හැරියා.'
            },
            {
              'emoji': '😢🏥',
              'text':
                  'එක් දවසක් රෑ වෙද්දී මී පැටියට දරුණු බඩේ අමාරුවක් හැදිලා බඩ පිපිලා අඬන්න ගත්තා.'
            },
            {
              'emoji': '🍎🥛',
              'text':
                  'දොස්තර මාමා කිව්වා ගුණදායක කෑම කන්න කියලා. එදා ඉඳන් මී පැටියා පළතුරු, කිරි සහ එළවළු කෑවා.'
            },
            {
              'emoji': '❓',
              'text':
                  'අපේ ඇඟ ශක්තිමත් වෙලා නීරෝගීව වැඩෙන්න අපි වැඩියෙන්ම කන්න ඕනේ මොන වගේ කෑමද?',
              'choices': [
                {
                  'text': 'ඩෝනට්ස්, ටොෆි සහ පැණි බීම 🍩🍬🥤',
                  'imagePath': 'assets/images/animals_and_behaviors/mouse_sweet_junk.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ, ඒවා නිතරම කෑවොත් දත් නරක් වෙනවා වගේම බඩේ අමාරු හැදෙනවා.'
                },
                {
                  'text': 'එළවළු, පළතුරු, බත් සහ කිරි 🥦🍎🍚🥛',
                  'imagePath': 'assets/images/animals_and_behaviors/mouse_healthy_food.png',
                  'isCorrect': true,
                  'feedback':
                      'හරිම ශෝක්! එළවළු, පළතුරු සහ කිරි අපේ ඇඟ ශක්තිමත් කරනවා.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'healthy_food_fruits_storybook',
        title: 'කතන්දරය: පලතුරු කූඩය සහ වඳුරු පැටියා 🍌',
        description: 'පලතුරු සහ එළවළු ආහාරයට ගැනීමේ ගුණය පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, පැණිරස කෑම වෙනුවට ගුණදායක පලතුරු කූඩයක් කෑව මිකී වඳුරු පැටියාගේ කතාව අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Fruit Basket and Monkey Cub 🍌',
            'voicePrompt': 'Sweetheart, shall we listen to the story of Mikey the monkey cub who ate a healthy fruit basket instead of sweets?',
            'pages': [
              {
                'text': 'Mikey the monkey cub refused to eat the fruits his mother gave him and asked for candies every day.'
              },
              {
                'text': 'Because he ate too many candies and chocolates, Mikey got a stomachache and lost all his energy.'
              },
              {
                'text': 'Mother gave Mikey a fruit basket filled with delicious bananas, apples, and oranges.'
              },
              {
                'text': 'After eating the fruits, Mikey got a lot of energy and played happily.'
              },
              {
                'text': 'What is the benefit of eating fruits and vegetables regularly?',
                'choices': [
                  {
                    'text': 'Getting healthy energy 🍎🥦',
                    'feedback': 'Exactly right! Fresh fruits and vegetables give us healthy energy and protect us from illnesses.'
                  },
                  {
                    'text': 'Feeling lazy and sleepy 😴',
                    'feedback': 'No sweetheart, eating fruits and vegetables gives us fresh energy.'
                  }
                ]
              }
            ]
          },

          'tamil': {
          'title': 'கதை: பழக் கூடையும் குரங்குக்குட்டியும் 🍌',
          'voicePrompt': 'தங்கம், இனிப்பு உணவுகளுக்கு பதிலாக சத்தான பழக் கூடையை சாப்பிட்ட மிகி குரங்குக்குட்டியின் கதையைக் கேட்போமா?',
          'pages': [
                    {
                              'text': 'மிகி குரங்குக்குட்டி தினமும் அம்மா கொடுக்கும் பழங்களை சாப்பிட விரும்பாமல் மிட்டாய் கேட்டது.'
                    },
                    {
                              'text': 'மிட்டாய் மற்றும் சாக்லேட்டுகளை அதிகம் சாப்பிட்டதால் மிகிக்கு வயிற்று வலி ஏற்பட்டு உடல் சோர்வடைந்தது.'
                    },
                    {
                              'text': 'அம்மா மிகிக்கு சுவையான வாழைப்பழம், ஆப்பிள் மற்றும் ஆரஞ்சு நிறைந்த பழக் கூடையை அளித்தார்.'
                    },
                    {
                              'text': 'பழங்களைச் சாப்பிட்ட பிறகு மிகிக்கு அதிக ஆற்றல் கிடைத்தது. அது மகிழ்ச்சியுடன் விளையாடியது.'
                    },
                    {
                              'text': 'பழங்கள் மற்றும் காய்கறிகளை அடிக்கடி சாப்பிடுவதால் நமக்கு கிடைக்கும் நன்மை என்ன?',
                              'choices': [
                                        {
                                                  'text': 'ஆரோக்கியமான ஆற்றல் கிடைப்பது 🍎🥦',
                                                  'feedback': 'முற்றிலும் சரி! புதிய பழங்கள் மற்றும் காய்கறிகள் நமக்கு ஆரோக்கியமான ஆற்றலை வழங்கி நோய்களிலிருந்து பாதுகாக்கின்றன.'
                                        },
                                        {
                                                  'text': 'உடல் சோம்பேறியாகி தூக்கம் வருவது 😴',
                                                  'feedback': 'இல்லை தங்கம், பழங்கள் மற்றும் காய்கறிகளைச் சாப்பிடுவதால் நமக்கு புதிய புத்துணர்ச்சி கிடைக்கிறது.'
                                        }
                              ]
                    }
          ]
          },

          'pages': [
            {
              'emoji': '🐒🍌',
              'text':
                  'මිකී වඳුරු පැටියා හැමදාම අම්මා දෙන පලතුරු කන්න අකමැති වෙලා ටොෆි ඉල්ලුවා.'
            },
            {
              'emoji': '🍭😢',
              'text':
                  'ටොෆි සහ චොක්ලට් ගොඩක් කෑව නිසා මිකීගේ බඩ රිදෙන්න ගත්තා, ඇඟට පණ නැති වුණා.'
            },
            {
              'emoji': '🍎🧺',
              'text':
                  'අම්මා මිකීට රසවත් කෙසෙල්, ඇපල් සහ දොඩම් පිරුණු පලතුරු කූඩයක් දුන්නා.'
            },
            {
              'emoji': '🏃✨',
              'text':
                  'පලතුරු කෑවට පස්සේ මිකීට ගොඩක් ශක්තිය ලැබුණා. එයා සන්තෝසෙන් සෙල්ලම් කළා.'
            },
            {
              'emoji': '❓',
              'text':
                  'පලතුරු සහ එළවළු නිතර ආහාරයට ගැනීමෙන් අපට ලැබෙන වාසිය මොකක්ද?',
              'choices': [
                {
                  'text': 'නීරෝගී ශක්තියක් ලැබීම 🍎🥦',
                  'imagePath': 'assets/images/animals_and_behaviors/monkey_fit_gym.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! නැවුම් පළතුරු සහ එළවළු අපිට නීරෝගී ශක්තියක් ලබා දී ලෙඩ රෝගවලින් ආරක්ෂා කරයි.'
                },
                {
                  'text': 'ඇඟ කම්මැලි වී නිදිමත වීම 😴',
                  'imagePath': 'assets/images/animals_and_behaviors/monkey_lazy_sleep.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ පැටියෝ, පළතුරු සහ එළවළු කෑමෙන් අපට ලැබෙන්නේ නැවුම් ප්‍රබෝධයක්.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'healthy_food_sorting',
        title: 'ක්‍රියාකාරකම: ගුණදායක සහ අහිතකර ආහාර 🥦🍭',
        description: 'ආහාර වර්ග ගුණදායක සහ අහිතකර ලෙස වෙන් කර කූඩයට දමන්න.',
        gameType: HealthGameType.sorting,
        voicePrompt: 'පැටියෝ, අපි කෑම වර්ග ගුණදායක සහ අහිතකර ලෙස වෙන් කරමුද?',
        gameData: {
          'english': {
            'title': 'Activity: Healthy Food Sorting 🥦',
            'voicePrompt': 'Sweetheart, shall we sort these foods into healthy and unhealthy baskets?',
            'categories': [
              {
                'id': 'healthy',
                'name': 'Healthy Food'
              },
              {
                'id': 'unhealthy',
                'name': 'Unhealthy Food'
              }
            ],
            'items': [
              {
                'emoji': '🍎',
                'name': 'Apple'
              },
              {
                'emoji': '🥕',
                'name': 'Carrot'
              },
              {
                'emoji': '🍩',
                'name': 'Donut'
              },
              {
                'emoji': '🍭',
                'name': 'Lollipop'
              },
              {
                'emoji': '🥛',
                'name': 'Milk'
              },
              {
                'emoji': '🥤',
                'name': 'Soda'
              }
            ]
          },

          'tamil': {
            'title': 'செயல்பாடு: ஆரோக்கியமான மற்றும் ஆரோக்கியமற்ற உணவுகள் 🥦🍭',
            'voicePrompt': 'தங்கம், நாம் உணவுகளை ஆரோக்கியமானது மற்றும் ஆரோக்கியமற்றது என வகைப்படுத்துவோமா?',
            'categories': [
              {'id': 'healthy', 'name': 'ஆரோக்கியமான உணவுகள் 🥦'},
              {'id': 'unhealthy', 'name': 'ஆரோக்கியமற்ற உணவுகள் 🍭'}
            ],
            'items': [
              {'name': 'ஆப்பிள் 🍎', 'emoji': '🍎'},
              {'name': 'கேரட் 🥕', 'emoji': '🥕'},
              {'name': 'பால் 🥛', 'emoji': '🥛'},
              {'name': 'மீன் 🐟', 'emoji': '🐟'},
              {'name': 'லாலிபாப் 🍭', 'emoji': '🍭'},
              {'name': 'டோனட் 🍩', 'emoji': '🍩'},
              {'name': 'குளிர்பானம் 🥤', 'emoji': '🥤'},
              {'name': 'மிட்டாய் 🍬', 'emoji': '🍬'}
            ]
          },
          'categories': [
            {
              'id': 'healthy',
              'name': 'ගුණදායක ආහාර 🥦',
            },
            {
              'id': 'unhealthy',
              'name': 'අහිතකර ආහාර 🍭',
            },
          ],
          'items': [
            {
              'name': 'ඇපල් 🍎',
              'emoji': '🍎',
              'category': 'healthy',
            },
            {
              'name': 'කැරට් 🥕',
              'emoji': '🥕',
              'category': 'healthy',
            },
            {
              'name': 'එළකිරි 🥛',
              'emoji': '🥛',
              'category': 'healthy',
            },
            {
              'name': 'මාළු 🐟',
              'emoji': '🐟',
              'category': 'healthy',
            },
            {
              'name': 'ලොලිපොප් 🍭',
              'emoji': '🍭',
              'category': 'unhealthy',
            },
            {
              'name': 'ඩෝනට් 🍩',
              'emoji': '🍩',
              'category': 'unhealthy',
            },
            {
              'name': 'පැණි බීම 🥤',
              'emoji': '🥤',
              'category': 'unhealthy',
            },
            {
              'name': 'රසකැවිලි 🍬',
              'emoji': '🍬',
              'category': 'unhealthy',
            },
          ]
        },
      ),
    ],
  ),

  // Module 4: Good Manners
  HealthModule(
    id: 'good_manners',
    title: 'Good Manners',
    sinhalaTitle: 'හොඳ හැසිරීම්',
    icon: '🍽️',
    description: 'කෑම කන වෙලාවට පිළිපැදිය යුතු හොඳ පුරුදු ඉගෙන ගනිමු.',
    activities: [
      HealthActivity(
        id: 'good_manners_storybook',
        title: 'කතන්දරය: කෑගසන වඳුරු පැටියා 🐒',
        description: 'කෑම මේසයේ සිරිත් පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, කෑම කනකොට කතා කරන්න ගිහින් උගුරේ කෑම හිරවුණු වඳුරු පැටියාගේ කතාව අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Screaming Monkey Cub 🐒',
            'voicePrompt': 'Sweetheart, shall we listen to the story of the monkey cub who talked while eating and got food stuck in his throat?',
            'pages': [
              {
                'text': 'The monkey cub used to talk screamingly with a mouth full of food whenever he ate.'
              },
              {
                'text': 'One day while eating, he tried to talk loudly, and food got stuck in his throat, causing him to cough badly.'
              },
              {
                'text': 'Mother patted his back to save him and said, \'Do not make noise while eating, chew slowly.\''
              },
              {
                'text': 'From that day, the monkey cub learned to eat quietly and chew well at the dining table.'
              },
              {
                'text': 'How should we behave correctly at meal times?',
                'choices': [
                  {
                    'text': 'Scream with food in mouth 🗣️',
                    'feedback': 'Oh no, doing that can cause food to choke you.'
                  },
                  {
                    'text': 'Chew quietly and slowly 🤫',
                    'feedback': 'Exactly right! We must eat quietly, sitting down and chewing slowly.'
                  }
                ]
              }
            ]
          },

          'tamil': {
          'title': 'கதை: கத்தும் குரங்குக்குட்டி 🐒',
          'voicePrompt': 'தங்கம், சாப்பிடும்போது பேசி தொண்டையில் உணவு சிக்கிய குரங்குக்குட்டியின் கதையைக் கேட்போமா?',
          'pages': [
                    {
                              'text': 'குரங்குக்குட்டி சாப்பிடும்போது எப்போதும் வாயில் உணவை நிரப்பிக்கொண்டு கத்திப் பேசும் வழக்கத்தைக் கொண்டிருந்தது.'
                    },
                    {
                              'text': 'ஒரு நாள் சாப்பிடும்போது சத்தமாகப் பேச முயன்று, குரங்குக்குட்டியின் தொண்டையில் உணவு அடைத்துக்கொண்டு கடுமையாக இருமியது.'
                    },
                    {
                              'text': 'அம்மா குரங்குக்குட்டியின் முதுகில் தட்டி அதைக் காப்பாற்றி, \'சாப்பிடும்போது சத்தம் போடாமல் மெதுவாக மெல்ல வேண்டும்\' என்று கூறினார்.'
                    },
                    {
                              'text': 'அன்று முதல் குரங்குக்குட்டி உணவு மேஜையில் அமைதியாகவும் நன்றாக மென்றும் சாப்பிடப் பழகியது.'
                    },
                    {
                              'text': 'சாப்பிடும் நேரத்தில் நாம் எவ்வாறு சரியாக நடந்து கொள்ள வேண்டும்?',
                              'choices': [
                                        {
                                                  'text': 'வாயில் உணவை வைத்துக்கொண்டு கத்துவது 🗣️',
                                                  'feedback': 'ஐயோ இல்லை, அப்படிச் செய்தால் உணவு மூச்சுக்குழாயில் அடைக்கலாம்.'
                                        },
                                        {
                                                  'text': 'அமைதியாக, நன்றாக மென்று சாப்பிடுவது 🤫',
                                                  'feedback': 'மிகவும் சரி! சத்தம் போடாமல், அமர்ந்து மெதுவாக மென்று சாப்பிட வேண்டும்.'
                                        }
                              ]
                    }
          ]
          },

          'pages': [
            {
              'emoji': '🐒🍌',
              'text':
                  'වඳුරු පැටියා කෑම කනකොට හැමවෙලේම කටේ කෑම පුරවාගෙන කෑගසමින් කතා කරන්න පුරුදු වෙලා හිටියා.'
            },
            {
              'emoji': '🗣️❌',
              'text':
                  'දවසක් කෑම කද්දී හයියෙන් කතා කරන්න ගිහින් වඳුරු පැටියාගේ උගුරේ කෑම හිරවෙලා හොඳටම කැස්සා.'
            },
            {
              'emoji': '🤫🍽️',
              'text':
                  'අම්මා වඳුරු පැටියාගේ පිටට තට්ටු කරලා බේරගෙන කිව්වා, "කෑම කනකොට ශබ්ද නොකර හිමින් හපන්න" කියලා.'
            },
            {
              'emoji': '🌟🐒',
              'text':
                  'එදා ඉඳන් වඳුරු පැටියා කෑම මේසයේදී නිශ්ශබ්දව, හොඳින් හපලා කෑම කන්න පුරුදු වුණා.'
            },
            {
              'emoji': '❓',
              'text': 'කෑම කන වෙලාවට අපි නිවැරදිව හැසිරෙන්න ඕනේ කොහොමද?',
              'choices': [
                {
                  'text': 'කටේ කෑම තියාගෙන කෑගසනවා 🗣️',
                  'imagePath': 'assets/images/animals_and_behaviors/monkey_mouth_full.png',
                  'isCorrect': false,
                  'feedback':
                      'අපොයි නැහැ, එහෙම කලොත් කෑම හුස්ම හිරවෙන්න පුළුවන්.'
                },
                {
                  'text': 'නිශ්ශබ්දව, හොඳින් හපලා කනවා 🤫',
                  'imagePath': 'assets/images/animals_and_behaviors/monkey_eating_quietly.png',
                  'isCorrect': true,
                  'feedback':
                      'ඉතාම නිවැරදියි! ශබ්ද නොකර, වාඩිවෙලා හිමින් හපලා කන්න ඕනේ.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'good_manners_sharing_storybook',
        title: 'කතන්දරය: බෙදා හදා ගන්නා ලේන් පැටියා 🐿️',
        description: 'මිතුරන් සමඟ බෙදාගෙන ආහාර ගැනීමේ වැදගත්කම.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, තමන් ළඟ තිබුණු කෑම යාළුවා එක්ක බෙදාගෙන කාපු ලේන් පැටියාගේ කතාව අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Sharing Squirrel Cub 🐿️',
            'voicePrompt': 'Sweetheart, shall we listen to the story of the squirrel cub who shared his food with his friend?',
            'pages': [
              {
                'text': 'Chippy the squirrel cub had a delicious apple. He tried to eat it alone.'
              },
              {
                'text': 'His friend Tippy, who came there, was watching very sadly.'
              },
              {
                'text': 'Chippy felt sorry for his friend and shared half of the apple with Tippy lovingly.'
              },
              {
                'text': 'Both of them ate the apple happily. Sharing food doubles the happiness!'
              },
              {
                'text': 'What should we do when we have food or toys and our friends are nearby?',
                'choices': [
                  {
                    'text': 'Hide and eat or play alone 🤫',
                    'feedback': 'No sweetheart, keeping everything to yourself is not a good habit.'
                  },
                  {
                    'text': 'Share lovingly with friends 🤝',
                    'feedback': 'Exactly right! Sharing is a very noble and good habit.'
                  }
                ]
              }
            ]
          },

          'tamil': {
          'title': 'கதை: பகிர்ந்து கொள்ளும் அணில் குட்டி 🐿️',
          'voicePrompt': 'தங்கம், தன்னிடம் இருந்த உணவை நண்பனுடன் பகிர்ந்து சாப்பிட்ட அணில் குட்டியின் கதையைக் கேட்போமா?',
          'pages': [
                    {
                              'text': 'சிப்பி அணில் குட்டியிடம் ஒரு சுவையான ஆப்பிள் இருந்தது. அது அதைத் தனியாகச் சாப்பிட முயன்றது.'
                    },
                    {
                              'text': 'அங்கு வந்த அதன் நண்பன் திப்பி மிகவும் கவலையுடன் பார்த்துக் கொண்டிருந்தான்.'
                    },
                    {
                              'text': 'சிப்பிக்கு நண்பனைப் பார்த்து வருத்தம் ஏற்பட்டு, ஆப்பிளில் பாதியை திப்பியுடன் அன்போடு பகிர்ந்து கொண்டது.'
                    },
                    {
                              'text': 'இருவரும் சேர்ந்து மகிழ்ச்சியுடன் ஆப்பிளைச் சாப்பிட்டனர். பகிர்ந்து உண்ணும்போது மகிழ்ச்சி இரட்டிப்பாகும்!'
                    },
                    {
                              'text': 'நம்மிடம் உணவோ அல்லது பொம்மையோ இருக்கும்போது நண்பர்களுடன் என்ன செய்ய வேண்டும்?',
                              'choices': [
                                        {
                                                  'text': 'தனியாக மறைத்து வைத்து சாப்பிடுவது அல்லது விளையாடுவது 🤫',
                                                  'feedback': 'இல்லை தங்கம், எல்லாவற்றையும் தனியாக வைத்திருப்பது நல்ல பழக்கமல்ல.'
                                        },
                                        {
                                                  'text': 'நண்பர்களுடன் அன்போடு பகிர்ந்து கொள்வது 🤝',
                                                  'feedback': 'முற்றிலும் சரி! பகிர்ந்து கொள்வது மிகவும் உன்னதமான நல்ல பழக்கமாகும்.'
                                        }
                              ]
                    }
          ]
          },

          'pages': [
            {
              'emoji': '🐿️🍎',
              'text':
                  'චිප්පි ලේන් පැටියා ළඟ රසවත් ඇපල් ගෙඩියක් තිබුණා. එයා ඒක තනියම කන්න හැදුවා.'
            },
            {
              'emoji': '😢🐿️',
              'text':
                  'එතනට ආපු එයාගේ යාළුවා ටිප්පි බලාගෙන හිටියේ හරිම කණගාටුවෙන්.'
            },
            {
              'emoji': '🤝🐿️',
              'text':
                  'චිප්පිට යාළුවා ගැන දුක හිතිලා ඇපල් ගෙඩියෙන් බාගයක් ටිප්පිට ආදරයෙන් බෙදා දුන්නා.'
            },
            {
              'emoji': '🥳✨',
              'text':
                  'දෙන්නත් එක්ක සතුටින් ඇපල් කෑවා. බෙදාගෙන කනකොට සතුට දෙගුණ වෙනවා!'
            },
            {
              'emoji': '❓',
              'text':
                  'අප ළඟ කෑමක් හෝ සෙල්ලම් බඩුවක් ඇති විට යාළුවන් සමඟ කළ යුත්තේ කුමක්ද?',
              'choices': [
                {
                  'text': 'තනියම සඟවාගෙන කනවා හෝ සෙල්ලම් කරනවා 🤫',
                  'imagePath': 'assets/images/animals_and_behaviors/squirrel_greedy.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ පැටියෝ, තනියම හැමදේම තබා ගැනීම හොඳ පුරුද්දක් නොවේ.'
                },
                {
                  'text': 'යාළුවන් සමඟ ආදරයෙන් බෙදා හදා ගන්නවා 🤝',
                  'imagePath': 'assets/images/animals_and_behaviors/squirrels_sharing.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! බෙදා හදා ගැනීම ඉතාමත් උතුම් යහපත් පුරුද්දකි.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'good_manners_polite_words_scenario',
        title: 'ක්‍රියාකාරකම: සුහදශීලී සහ යහපත් වදන් 🤝',
        description: 'මිතුරන් සමඟ කතා කරන විට භාවිත කළ යුතු හොඳ වදන් ඉගෙන ගන්න.',
        gameType: HealthGameType.scenario,
        voicePrompt: 'පැටියෝ, යාළුවෙක් ඔයාට ලස්සන තෑග්ගක් දුන්නොත් ඔයා කියන්න ඕනේ මොකක්ද?',
        gameData: {
          'english': {
            'title': 'Scenario: Polite Words 🌟',
            'voicePrompt': 'Sweetheart, let\'s see which polite word we should use in this situation.',
            'question': 'When a friend gives you a toy to play with, what is the polite word you should say?',
            'choices': [
              {
                'id': 'choice1',
                'text': 'Thank you! 🤝',
                'feedback': 'Excellent! Saying \'Thank you\' is a very polite habit when someone helps or gives you something.'
              },
              {
                'id': 'choice2',
                'text': 'Give me more! 😡',
                'feedback': 'No sweetheart, demanding more is impolite. We should show gratitude.'
              }
            ]
          },

          'tamil': {
            'title': 'செயல்பாடு: அன்பான மற்றும் நல்ல வார்த்தைகள் 🤝',
            'voicePrompt': 'தங்கம், நண்பர் ஒருவர் உங்களுக்கு ஒரு அழகான பரிசு அளித்தால் நீங்கள் என்ன கூற வேண்டும்?',
            'question': 'உங்கள் நண்பர் உங்களுக்கு ஒரு அழகான பொம்மையை விளையாடக் கொடுத்தால் நீங்கள் என்ன சொல்ல வேண்டும்?',
            'choices': [
              {
                'id': 'rude',
                'text': 'ஒன்றும் சொல்லாமல் பொம்மையைப் பறிப்பது 🤫',
                'feedback': 'இல்லை தங்கம், அது ஒரு கெட்ட பழக்கம். நாம் எப்போதும் அன்பாக இருக்க வேண்டும்.'
              },
              {
                'id': 'polite',
                'text': 'அன்புடன் "நன்றி" (Thank you) சொல்வது ❤️',
                'feedback': 'அருமை! யாராவது ஒரு உதவி அல்லது பரிசு தரும் போது எப்போதும் நன்றியோடு நன்றி கூற வேண்டும்.'
              }
            ]
          },
          'emoji': '🤝🎁',
          'question': 'ඔබේ යාළුවෙක් ඔබට ලස්සන සෙල්ලම් බඩුවක් සෙල්ලම් කිරීමට දුන්නොත් ඔබ පැවසිය යුත්තේ කුමක්ද?',
          'choices': [
            {
              'id': 'rude',
              'text': 'කිසිවක් නොකියා සෙල්ලම් බඩුව උදුරා ගැනීම 🤫',
              'isCorrect': false,
              'feedback': 'නැහැ පැටියෝ, එය අයහපත් හැසිරීමකි. අපි සැමවිටම කාරුණික විය යුතුය.',
            },
            {
              'id': 'polite',
              'text': 'ආදරයෙන් "ස්තූතියි" (Thank you) පැවසීම ❤️',
              'isCorrect': true,
              'feedback': 'නියමයි! යමෙකු උදව්වක් හෝ තෑග්ගක් දුන් විට සැමවිටම කෘතඥපූර්වකව ස්තූති කළ යුතුය.',
            }
          ]
        },
      ),
      HealthActivity(
        id: 'good_manners_turn_taking_scenario',
        title: 'ක්‍රියාකාරකම: සෙල්ලම් කරන විට වාරය එනතෙක් සිටීම 🎡',
        description: 'ක්‍රීඩා පිටියේදී අනෙක් මිතුරන්ට ගරු කරමින් සෙල්ලම් කිරීම.',
        gameType: HealthGameType.scenario,
        voicePrompt: 'පැටියෝ, ඔන්චිල්ලාවේ සෙල්ලම් කරන්න තව යාළුවෝ ඉන්නකොට අපි මොකද කරන්න ඕනේ?',
        gameData: {
          'english': {
            'title': 'Scenario: Taking Turns 🧑‍🤝‍🧑',
            'voicePrompt': 'Sweetheart, let\'s see how we should behave when playing.',
            'question': 'When there is only one swing in the park and other children are waiting, what should you do?',
            'choices': [
              {
                'id': 'choice1',
                'text': 'Play on it all day 😭',
                'feedback': 'No sweetheart, keeping the swing to yourself is not fair to others.'
              },
              {
                'id': 'choice2',
                'text': 'Take turns and share 🔄',
                'feedback': 'Great! Waiting for your turn and sharing the play equipment makes playing fun for everyone.'
              }
            ]
          },

          'tamil': {
            'title': 'செயல்பாடு: விளையாடும்போது நமது முறைக்காக காத்திருத்தல் 🎡',
            'voicePrompt': 'தங்கம், ஊஞ்சலில் விளையாட மற்ற நண்பர்கள் இருக்கும்போது நாம் என்ன செய்ய வேண்டும்?',
            'question': 'முற்றத்தில் உள்ள ஊஞ்சலில் விளையாட மற்ற குழந்தைகள் வரிசையில் நிற்கும் போது நீங்கள் என்ன செய்ய வேண்டும்?',
            'choices': [
              {
                'id': 'push',
                'text': 'வரிசையில் நிற்கும் குழந்தைகளைத் தள்ளிவிட்டு முன்னால் செல்வது 😡',
                'feedback': 'ஐயோ இல்லை! அது ஆபத்தானது மற்றும் தவறான பழக்கமாகும். நண்பர்கள் கோபப்படலாம்.'
              },
              {
                'id': 'wait',
                'text': 'வரிசையில் நின்று உங்களது முறை வரும் வரை பொறுமையாகக் காத்திருப்பது 🚶',
                'feedback': 'மிகவும் சரி! எப்போதும் விளையாடும்போது நமது முறைக்காக காத்திருக்க வேண்டும்.'
              }
            ]
          },
          'emoji': '🎡🚶',
          'question': 'මිදුලේ ඇති ඔන්චිල්ලාවේ සෙල්ලම් කිරීමට තවත් ළමයින් පෙළ ගැසී සිටින විට ඔබ කළ යුත්තේ කුමක්ද?',
          'choices': [
            {
              'id': 'push',
              'text': 'පෙළ ගැසී සිටින ළමයින් තල්ලු කර පෙරමුණට යාම 😡',
              'isCorrect': false,
              'feedback': 'අපොයි නැහැ! එය අනතුරුදායක මෙන්ම අශෝභන හැසිරීමකි. යාළුවෝ තරහ වෙන්න පුළුවන්.',
            },
            {
              'id': 'wait',
              'text': 'පෝලිමේ සිට ඔබේ වාරය පැමිණෙන තෙක් ඉවසයෙන් බලා සිටීම 🚶',
              'isCorrect': true,
              'feedback': 'හරියටම හරි! සැමවිටම සෙල්ලම් කරන විට වාරය එනතෙක් (Turn-taking) බලා සිටිය යුතුය.',
            }
          ]
        },
      ),
      HealthActivity(
        id: 'good_manners_respectful_meals_scenario',
        title: 'ක්‍රියාකාරකම: කෑම මේසයේ ගරුත්වය 🍽️',
        description: 'කෑම කන වෙලාවට පිළිපැදිය යුතු හොඳ සිරිත් විරිත්.',
        gameType: HealthGameType.scenario,
        voicePrompt: 'පැටියෝ, කෑම කන ගමන් අපිට කතා කරන්න හිතුණොත් අපි කරන්න ඕනේ මොකක්ද?',
        gameData: {
          'english': {
            'title': 'Scenario: Respectful Meals 🍽️',
            'voicePrompt': 'Sweetheart, let\'s see what is the correct table manner.',
            'question': 'How should you ask for a dish of food that is far away from you at the table?',
            'choices': [
              {
                'id': 'choice1',
                'text': 'Reach over and grab it 😤',
                'feedback': 'No sweetheart, stretching across the table might spill food and is not polite.'
              },
              {
                'id': 'choice2',
                'text': 'Please pass the food 🍽️',
                'feedback': 'Very good! Asking politely \'Please pass the food\' is the correct table manner.'
              }
            ]
          },

          'tamil': {
            'title': 'செயல்பாடு: உணவு மேசை ஒழுக்கம் 🍽️',
            'voicePrompt': 'தங்கம், உணவு சாப்பிடும் போது பேசத் தோன்றினால் நாம் என்ன செய்ய வேண்டும்?',
            'question': 'உணவு மேசையில் அமர்ந்து சாப்பிடும் போது பேச விரும்பினால் நீங்கள் என்ன செய்ய வேண்டும்?',
            'choices': [
              {
                'id': 'talk_full',
                'text': 'வாயில் உணவை வைத்துக்கொண்டு சத்தமாகப் பேசுவது 🗣️',
                'feedback': 'ஆபத்தானது! வாயில் உணவுடன் பேசினால் மூச்சு அடைக்கலாம் அல்லது உணவு சிதறலாம்.'
              },
              {
                'id': 'swallow_first',
                'text': 'வாயில் உள்ள உணவை விழுங்கிய பின்னர் மெதுவாகப் பேசுவது 🤫',
                'feedback': 'மிகவும் சரியானது! எப்போதும் உணவு மெல்லும்போது பேசுவதைத் தவிர்க்க வேண்டும்.'
              }
            ]
          },
          'emoji': '🍽️🤫',
          'question': 'කෑම මේසයේ වාඩි වී කෑම කන අතරතුර කතා කිරීමට අවශ්‍ය වුවහොත් ඔබ කළ යුත්තේ කුමක්ද?',
          'choices': [
            {
              'id': 'talk_full',
              'text': 'කට පුරා කෑම තබාගෙන ශබ්ද නගමින් කතා කිරීම 🗣️',
              'isCorrect': false,
              'feedback': 'භයානකයි! කටේ කෑම තිබියදී කතා කිරීමෙන් කෑම හුස්ම හිරවීමට හෝ අපිරිසිදු වීමට පුළුවන.',
            },
            {
              'id': 'swallow_first',
              'text': 'කටේ ඇති කෑම ගිල අවසන් වූ පසු සෙමින් කතා කිරීම 🤫',
              'isCorrect': true,
              'feedback': 'ඉතාමත් නිවැරදියි! සැමවිටම කෑම හපන අතරතුර කතා කිරීමෙන් වැළකී සිටිය යුතුය.',
            }
          ]
        },
      ),
    ],
  ),

  // Module 5: Safe Home
  HealthModule(
    id: 'safe_home',
    title: 'Safe Home',
    sinhalaTitle: 'ආරක්ෂිත ගෙදර',
    icon: '🏠',
    description: 'නිවසේදී අනතුරු වළක්වා ගනිමින් ආරක්ෂා වන ක්‍රම ඉගෙන ගනිමු.',
    activities: [
      HealthActivity(
        id: 'safe_home_storybook',
        title: 'කතන්දරය: දඟකාර ලේන් පැටියා 🐿️',
        description: 'නිවසේ ඇති අනතුරුදායක ද්‍රව්‍ය හඳුනා ගැනීම පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, නිවසේදී අනතුරුදායක දේවල් අල්ලන්න ගිය ලේන් පැටියාගේ කතාව අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Playful Squirrel Cub 🐿️',
            'voicePrompt': 'Sweetheart, shall we hear the story of the squirrel cub who went to touch dangerous things at home?',
            'pages': [
              {
                'text': 'The squirrel cub loved to run and play inside the house.'
              },
              {
                'text': 'One day he tried to play with a sharp pair of scissors and a matchbox in the living room.'
              },
              {
                'text': 'His sister saw this, ran over and said, \'Squirrel, scissors can cut you, matches can burn you!\''
              },
              {
                'text': 'The squirrel put the scissors down and played with his toy bear. Now he is happy and safe.'
              },
              {
                'text': 'What is a safe and suitable toy for us to play with alone?',
                'choices': [
                  {
                    'text': 'Sharp scissors and matchbox ✂️🔥',
                    'feedback': 'No, those are dangerous. You can get cut or burned.'
                  },
                  {
                    'text': 'Soft toy bear 🧸',
                    'feedback': 'Exactly right! A toy bear is completely safe for us to play with.'
                  }
                ]
              }
            ]
          },

          'tamil': {
          'title': 'கதை: குறும்புக்கார அணில் குட்டி 🐿️',
          'voicePrompt': 'தங்கம், வீட்டில் ஆபத்தான பொருட்களைத் தொட முயன்ற அணில் குட்டியின் கதையைக் கேட்போமா?',
          'pages': [
                    {
                              'text': 'அணில் குட்டி வீட்டுக்குள் ஓடி விளையாட மிகவும் விரும்பியது.'
                    },
                    {
                              'text': 'ஒரு நாள் அது வரவேற்பறையில் இருந்த கூர்மையான கத்தரிக்கோலையும் தீப்பெட்டியையும் கொண்டு விளையாட முயன்றது.'
                    },
                    {
                              'text': 'அக்கா அதைப் பார்த்து ஓடிவந்து, \'அணில் குட்டியே, கத்தரிக்கோலால் உடல் காயம்படலாம், தீக்குச்சியால் தீப்பற்றலாம்\' என்றார்.'
                    },
                    {
                              'text': 'அணில் குட்டி கத்தரிக்கோலை வைத்துவிட்டு பொம்மை கரடியுடன் விளையாடியது. இப்போது அது ஆபத்தின்றி மகிழ்ச்சியாக இருக்கிறது.'
                    },
                    {
                              'text': 'நாம் தனியாகத் தொட்டு விளையாடத் தகுந்த பாதுகாப்பான பொருள் எது?',
                              'choices': [
                                        {
                                                  'text': 'கூர்மையான கத்தரிக்கோல் மற்றும் தீப்பெட்டி ✂️🔥',
                                                  'feedback': 'இல்லை, அவை ஆபத்தானவை. உடல் காயம்படலாம் அல்லது தீப்பற்றலாம்.'
                                        },
                                        {
                                                  'text': 'மென்மையான பொம்மை கரடி 🧸',
                                                  'feedback': 'முற்றிலும் சரி! பொம்மை கரடி நாம் விளையாடுவதற்கு முற்றிலும் பாதுகாப்பானது.'
                                        }
                              ]
                    }
          ]
          },

          'pages': [
            {
              'emoji': '🐿️🏠',
              'text': 'ලේන් පැටියා ගෙදර ඇතුලේ දුවලා සෙල්ලම් කරන්න හරිම ආසයි.'
            },
            {
              'emoji': '✂️🔥',
              'text':
                  'දවසක් එයා සාලේ තිබුණු මුවහත් කතුරක් සහ ගිනිපෙට්ටියක් අරන් සෙල්ලම් කරන්න හැදුවා.'
            },
            {
              'emoji': '⚠️🐿️',
              'text':
                  'අක්කා ඒක දැකලා දිව ඇවිත් කිව්වා, "ලේන් පැටියෝ, කතුරෙන් ඇඟ කැපෙන්න පුළුවන්, ගිනිකූරෙන් පිච්චෙන්න පුළුවන්" කියලා.'
            },
            {
              'emoji': '🧸🐿️',
              'text':
                  'ලේන් පැටියා කතුර තියලා සෙල්ලම් වලහා අරන් සෙල්ලම් කළා. දැන් එයා අනතුරක් නැතිව සතුටින් ඉන්නවා.'
            },
            {
              'emoji': '❓',
              'text':
                  'අපිට තනිවම අල්ලලා සෙල්ලම් කරන්න සුදුසු ආරක්ෂිත දේ මොකක්ද?',
              'choices': [
                {
                  'text': 'මුවහත් කතුර සහ ගිනිපෙට්ටි ✂️🔥',
                  'imagePath': 'assets/images/items_and_objects/item_scissors_matches.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ, ඒවා අනතුරුදායකයි. ඇඟ කැපෙන්න හෝ ගිනි ගන්න පුළුවන්.'
                },
                {
                  'text': 'මෘදු සෙල්ලම් වලහා 🧸',
                  'imagePath': 'assets/images/items_and_objects/item_teddy_bear.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! සෙල්ලම් වලහා අපිට සෙල්ලම් කරන්න සම්පූර්ණයෙන්ම ආරක්ෂිතයි.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'safe_home_knife_storybook',
        title: 'කතන්දරය: තියුණු පිහිය සහ බළල් පැටියා 🐱',
        description: 'මුවහත් මුළුතැන්ගෙයි ආයුධවල අනතුරුදායක බව පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, මේසය උඩ තිබුණු පිහියක් අල්ලන්න ගිය කිටී බළල් පැටියා බේරුණු හැටි අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Sharp Knife and Kitten 🐱',
            'voicePrompt': 'Sweetheart, shall we hear how Kitty the kitten was saved when she tried to touch a knife on the table?',
            'pages': [
              {
                'text': 'Kitty the kitten was in the kitchen, watching her mother cut apples.'
              },
              {
                'text': 'While mother was out, Kitty tried to pick up the sharp knife left on the table.'
              },
              {
                'text': 'Mother ran in, took the knife away and said, \'The knife is very sharp, it can cut you!\''
              },
              {
                'text': 'Kitty put the knife aside and started drawing with her color pencils. Now she is safe!'
              },
              {
                'text': 'What should children like us do when we see sharp knives and scissors in the kitchen?',
                'choices': [
                  {
                    'text': 'Leave them alone and let only adults use them 🚫',
                    'feedback': 'Excellent! Sharp tools are dangerous for children, so we should never touch them.'
                  },
                  {
                    'text': 'Try to pick them up and play 🔪',
                    'feedback': 'Oh no! Touching sharp objects can cut your hands and cause injuries.'
                  }
                ]
              }
            ]
          },

          'tamil': {
          'title': 'கதை: கூர்மையான கத்தியும் பூனைக்குட்டியும் 🐱',
          'voicePrompt': 'தங்கம், மேஜையில் இருந்த கத்தியைத் தொட முயன்று கிட்டி பூனைக்குட்டி தப்பிய கதையைக் கேட்போமா?',
          'pages': [
                    {
                              'text': 'கிட்டி பூனைக்குட்டி சமையலறையில் அம்மா ஆப்பிள் வெட்டுவதைப் பார்த்துக் கொண்டிருந்தது.'
                    },
                    {
                              'text': 'அம்ம வெளியே சென்ற நேரத்தில், மேஜையில் இருந்த கூர்மையான கத்தியை கிட்டி எடுக்க முயன்றது.'
                    },
                    {
                              'text': 'அம்மா ஓடிவந்து கத்தியைப் பறித்து, \'கத்தி மிகவும் கூர்மையானது, உடல் காயம்படலாம்\' என்றார்.'
                    },
                    {
                              'text': 'கிட்டி கத்தியை ஓரமாய் வைத்துவிட்டு தன் வண்ண பென்சில்களை எடுத்து படம் வரையத் தொடங்கியது. இப்போது அது பாதுகாப்பானது!'
                    },
                    {
                              'text': 'சமையலறையில் உள்ள கூர்மையான கத்திகள், கத்தரிக்கோல் போன்றவற்றை சிறு பிள்ளைகளாகிய நாம் என்ன செய்ய வேண்டும்?',
                              'choices': [
                                        {
                                                  'text': 'கைகளால் தொடாமல் பெரியவர்கள் மட்டுமே பயன்படுத்த அனுமதிப்பது 🚫',
                                                  'feedback': 'அруமை! கூர்மையான ஆயுதங்கள் குழந்தைகளுக்கு ஆபத்தானவை என்பதால் ஒருபோதும் தொடக்கூடாது.'
                                        },
                                        {
                                                  'text': 'தனியாக எடுத்து விளையாட முயல்வது 🔪',
                                                  'feedback': 'ஐயோ ஆபத்து நேரலாம்! கூர்மையான பொருட்களால் கைகள் வெட்டுப்பட்டு காயம் ஏற்படலாம்.'
                                        }
                              ]
                    }
          ]
          },

          'pages': [
            {
              'emoji': '🐱🍎',
              'text':
                  'කිටී බළල් පැටියා කුස්සියට වෙලා අම්මා ඇපල් කපන දිහා බලාගෙන හිටියා.'
            },
            {
              'emoji': '🔪⚠️',
              'text':
                  'අම්මා එළියට ගිය වෙලාවේ මේසය උඩ තිබුණු මුවහත් පිහිය කිටී අතට ගන්න හැදුවා.'
            },
            {
              'emoji': '😿🚫',
              'text':
                  'අම්මා දුව ඇවිත් පිහිය උදුරාගෙන කිව්වා, "පිහිය හරිම මුවහත්, ඇඟ කැපෙන්න පුළුවන්" කියලා.'
            },
            {
              'emoji': '🎨🐱',
              'text':
                  'කිටී පිහිය පැත්තකින් තියලා එයාගේ පාට පැන්සල් අරන් චිත්‍ර අඳින්න ගත්තා. දැන් එයා ආරක්ෂිතයි!'
            },
            {
              'emoji': '❓',
              'text':
                  'කුස්සියේ ඇති මුවහත් පිහි සහ කතුරු වැනි දේවල් කුඩා දරුවන් වන අප විසින් කළ යුත්තේ කුමක්ද?',
              'choices': [
                {
                  'text':
                      'අතින් නොඅල්ලා වැඩිහිටියන්ට පමණක් භාවිත කිරීමට ඉඩ දීම 🚫',
                  'imagePath': 'assets/images/animals_and_behaviors/cat_safe_knife.png',
                  'isCorrect': true,
                  'feedback':
                      'නියමයි! මුවහත් ආයුධ දරුවන්ට අනතුරුදායක බැවින් කිසිවිටක අත නොතැබිය යුතුය.'
                },
                {
                  'text': 'තනියම ගෙන සෙල්ලම් කිරීමට උත්සාහ කිරීම 🔪',
                  'imagePath': 'assets/images/animals_and_behaviors/cat_playing_knife.png',
                  'isCorrect': false,
                  'feedback':
                      'අපොයි අනතුරක් විය හැක! තියුණු දේවලින් අත් කැපී තුවාල සිදුවිය හැක.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'safe_home_objects_sorting',
        title: 'ක්‍රියාකාරකම: ආරක්ෂිත සහ අනතුරුදායක දේ 🧸🔪',
        description: 'නිවසේ ඇති ද්‍රව්‍ය ආරක්ෂිත සහ අනතුරුදායක ලෙස වෙන් කර කූඩයට දමන්න.',
        gameType: HealthGameType.sorting,
        voicePrompt: 'පැටියෝ, අපි සෙල්ලම් කරන්න ආරක්ෂිත සහ අනතුරුදායක දේවල් වෙන් කරමුද?',
        gameData: {
          'english': {
            'title': 'Activity: Safe Home Sorting 🏡',
            'voicePrompt': 'Sweetheart, shall we sort these home items into safe toys and dangerous objects?',
            'categories': [
              {
                'id': 'safe',
                'name': 'Safe Toys'
              },
              {
                'id': 'danger',
                'name': 'Dangerous Objects'
              }
            ],
            'items': [
              {
                'emoji': '🚗',
                'name': 'Toy Car'
              },
              {
                'emoji': '🔥',
                'name': 'Matchbox'
              },
              {
                'emoji': '⚽',
                'name': 'Soft Ball'
              },
              {
                'emoji': '🔪',
                'name': 'Sharp Knife'
              },
              {
                'emoji': '✂',
                'name': 'Scissors'
              },
              {
                'emoji': '🧱',
                'name': 'Building Blocks'
              }
            ]
          },

          'tamil': {
            'title': 'செயல்பாடு: பாதுகாப்பானது மற்றும் ஆபத்தானது 🧸🔪',
            'voicePrompt': 'தங்கம், விளையாடப் பாதுகாப்பான மற்றும் ஆபத்தான பொருட்களை நாம் வகைப்படுத்துவோமா?',
            'categories': [
              {'id': 'safe', 'name': 'விளையாடுவதற்குப் பாதுகாப்பானது 🧸'},
              {'id': 'danger', 'name': 'ஆபத்தானது / தொட வேண்டாம் ⚠️'}
            ],
            'items': [
              {'name': 'விளையாட்டு கரடி 🧸', 'emoji': '🧸'},
              {'name': 'விளையாட்டு கட்டைகள் 🧱', 'emoji': '🧱'},
              {'name': 'பந்து ⚽', 'emoji': '⚽'},
              {'name': 'கத்தி 🔪', 'emoji': '🔪'},
              {'name': 'கத்தரிக்கோல் ✂️', 'emoji': '✂️'},
              {'name': 'தீப்பெட்டி 🔥', 'emoji': '🔥'}
            ]
          },
          'categories': [
            {
              'id': 'safe',
              'name': 'සෙල්ලම් කිරීමට ආරක්ෂිතයි 🧸',
            },
            {
              'id': 'danger',
              'name': 'අනතුරුදායකයි / අල්ලන්න එපා ⚠️',
            },
          ],
          'items': [
            {
              'name': 'සෙල්ලම් වලහා 🧸',
              'emoji': '🧸',
              'category': 'safe',
            },
            {
              'name': 'සෙල්ලම් ගඩොල් 🧱',
              'emoji': '🧱',
              'category': 'safe',
            },
            {
              'name': 'බෝලය ⚽',
              'emoji': '⚽',
              'category': 'safe',
            },
            {
              'name': 'පිහිය 🔪',
              'emoji': '🔪',
              'category': 'danger',
            },
            {
              'name': 'කතුර ✂️',
              'emoji': '✂️',
              'category': 'danger',
            },
            {
              'name': 'ගිනිපෙට්ටිය 🔥',
              'emoji': '🔥',
              'category': 'danger',
            },
          ]
        },
      ),
    ],
  ),

  // Module 6: Medicine Safety
  HealthModule(
    id: 'medicine_safety',
    title: 'Medicine Safety',
    sinhalaTitle: 'බෙහෙත් ආරක්ෂාව',
    icon: '💊',
    description: 'ඖෂධ නිවැරදිව භාවිත කරන ආකාරය සහ අනතුරු වළක්වා ගැනීම.',
    activities: [
      HealthActivity(
        id: 'medicine_safety_storybook',
        title: 'කතන්දරය: වර්ණවත් පෙති වර්ග 💊',
        description: 'වැඩිහිටියන්ගේ මගපෙන්වීම් යටතේ ඖෂධ ගැනීම පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, පාට පාට බේත් පෙති පැණිරස රසකැවිලි කියලා හිතලා බොන්න ගිය වලස් පැටියාගේ කතාව අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Bear Cub and Colorful Pills 🐻',
            'voicePrompt': 'Sweetheart, shall we hear the story of the bear cub who thought colorful pills were sweet candies and tried to eat them?',
            'pages': [
              {
                'text': 'The bear cub saw colorful medicine pills on the table and thought they were candies.'
              },
              {
                'text': 'Just as he was about to eat them, his mother ran over and said, \'Bear cub, those are not candies, they are medicine pills!\''
              },
              {
                'text': 'Mother said, \'We should only take medicines given to us by mom or dad when we are sick.\''
              },
              {
                'text': 'From that day, the bear cub never touched any medicine without asking his mother.'
              },
              {
                'text': 'Who should we take medicine from when we are sick?',
                'choices': [
                  {
                    'text': 'Take it by ourselves from table 🚫',
                    'feedback': 'No, taking medicine by yourself is very dangerous and can make you sicker.'
                  },
                  {
                    'text': 'Only from parents or doctor 👩‍⚕️',
                    'feedback': 'Correct! Only take medicine given by adults in the correct dose.'
                  }
                ]
              }
            ]
          },
          'tamil': {
            'title': 'கதை: வண்ண வண்ண மாத்திரைகள் 💊',
            'voicePrompt': 'தங்கம், வண்ண வண்ண மாத்திரைகளை மிட்டாய் என்று நினைத்து சாப்பிட முயன்ற கரடி குட்டியின் கதையைக் கேட்போமா?',
            'pages': [
              {
                'text': 'கரடி குட்டி மேசையில் இருந்த வண்ண வண்ண மாத்திரைகளைப் பார்த்து, அவை மிட்டாய்கள் என்று நினைத்தது.'
              },
              {
                'text': 'கரடி குட்டி அவற்றைச் சாப்பிட முயன்றபோது, அம்மா ஓடிவந்து, "கரடி குட்டியே, அவை மிட்டாய்கள் அல்ல, மருந்துகள்!" என்றார்.'
              },
              {
                'text': 'அம்மா கூறினார், "நமக்கு உடம்பு சரியில்லாதபோது அப்பா அல்லது அம்மா தரும் மருந்துகளை மட்டுமே நாம் உட்கொள்ள வேண்டும்."'
              },
              {
                'text': 'அன்று முதல், கரடி குட்டி அம்மாவிடம் கேட்காமல் எந்த மருந்தையும் தொடவே இல்லை.'
              },
              {
                'text': 'நமக்கு உடம்பு சரியில்லாதபோது மருந்து யாரிடமிருந்து பெற வேண்டும்?',
                'choices': [
                  {
                    'text': 'நாமாகவே எடுத்து உட்கொள்வது 💊',
                    'feedback': 'இல்லை, நாமாகவே மருந்து உட்கொள்வது மிகவும் ஆபத்தானது, நோய் அதிகரிக்கலாம்.'
                  },
                  {
                    'text': 'பெற்றோர் அல்லது மருத்துவரிடம் மட்டும் 👩‍⚕️',
                    'feedback': 'சரி! பெரியவர்கள் தரும் மருந்துகளை மட்டுமே சரியான அளவில் உட்கொள்ள வேண்டும்.'
                  }
                ]
              }
            ]
          },
          'english': {
            'title': 'Story: Bear Cub and Colorful Pills 🐻',
            'voicePrompt': 'Sweetheart, shall we hear the story of the bear cub who thought colorful pills were sweet candies and tried to eat them?',
            'pages': [
              {
                'text': 'The bear cub saw colorful medicine pills on the table and thought they were candies.'
              },
              {
                'text': 'Just as he was about to eat them, his mother ran over and said, \'Bear cub, those are not candies, they are medicine pills!\''
              },
              {
                'text': 'Mother said, \'We should only take medicines given to us by mom or dad when we are sick.\''
              },
              {
                'text': 'From that day, the bear cub never touched any medicine without asking his mother.'
              },
              {
                'text': 'Who should we take medicine from when we are sick?',
                'choices': [
                  {
                    'text': 'Take it by ourselves from table 🚫',
                    'feedback': 'No, taking medicine by yourself is very dangerous and can make you sicker.'
                  },
                  {
                    'text': 'Only from parents or doctor 👩‍⚕️',
                    'feedback': 'Correct! Only take medicine given by adults in the correct dose.'
                  }
                ]
              }
            ]
          },

          'pages': [
            {
              'emoji': '🐻🍬',
              'text':
                  'වලස් පැටියා මේසය උඩ තිබුණු පාට පාට බේත් පෙති වගයක් දැකලා, ඒවා ටොෆි කියලා හිතුවා.'
            },
            {
              'emoji': '🐻🚫',
              'text':
                  'වලස් පැටියා ඒවා කන්න හදද්දීම අම්මා දුවගෙන ඇවිත් කිව්වා, "වලස් පැටියෝ, ඕවා ටොෆි නෙමෙයි, බෙහෙත් පෙති" කියලා.'
            },
            {
              'emoji': '👵❤️',
              'text':
                  'අම්මා කිව්වා, "අසනීප වුණාම අම්මා හෝ තාත්තා දෙන බෙහෙත් විතරයි අපි බොන්න ඕනේ" කියලා.'
            },
            {
              'emoji': '🐻🌟',
              'text':
                  'වලස් පැටියා එදා ඉඳන් අම්මාගෙන් අහන්නේ නැතුව කිසිම බෙහෙතක් අල්ලන්න ගියේ නැහැ.'
            },
            {
              'emoji': '❓',
              'text': 'අපිට අසනීප වුණාම ඖෂධ ලබාගත යුත්තේ කාගෙන්ද?',
              'choices': [
                {
                  'text': 'තනියම සොයාගෙන බොනවා 💊',
                  'imagePath': 'assets/images/animals_and_behaviors/bear_taking_medicine.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ, තනියම බෙහෙත් බීම ඉතා භයානකයි, ලෙඩේ වැඩි වෙන්න පුළුවන්.'
                },
                {
                  'text': 'අම්මා, තාත්තා හෝ වෛද්‍යවරයාගෙන් 👩‍⚕️',
                  'imagePath': 'assets/images/animals_and_behaviors/bear_parents_medicine.png',
                  'isCorrect': true,
                  'feedback':
                      'නිවැරදියි! වැඩිහිටියන් දෙන බෙහෙත් පමණක් නිවැරදි මාත්‍රාවෙන් ගත යුතුයි.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'medicine_safety_syrup_storybook',
        title: 'කතන්දරය: සිරප් බෝතලය සහ මුවන් පැටියා 🦌',
        description: 'තනිව ඖෂධ භාවිතයේ අනතුරුදායක බව පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, තනිවම කැස්ස සිරප් බෝතලයක් බොන්න ගිය බිම්බා මුවන් පැටියාගේ කතාව අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Sweet Syrup and Deer Cub 🦌',
            'voicePrompt': 'Sweetheart, shall we hear the story of Bimba the deer cub who tried to drink sweet cough syrup by himself?',
            'pages': [
              {
                'text': 'Bimba the deer cub got a severe cough one day.'
              },
              {
                'text': 'He tried to drink the sweet cough syrup bottle left on the table by himself.'
              },
              {
                'text': 'His father saw him, took the bottle and said, \'Never drink medicine alone. The wrong dose can make you sick!\''
              },
              {
                'text': 'Father measured the correct amount in a spoon and gave it to Bimba. Bimba\'s cough was cured.'
              },
              {
                'text': 'Is it suitable to drink medicines or sweet syrups by ourselves without adults\' permission?',
                'choices': [
                  {
                    'text': 'No, never drink medicine alone 🚫',
                    'feedback': 'Exactly right! Taking the wrong dose can be harmful, so never drink medicine by yourself.'
                  },
                  {
                    'text': 'Yes, because it tastes sweet 😋',
                    'feedback': 'Oh no! We should not touch any medicine without adults.'
                  }
                ]
              }
            ]
          },
          'tamil': {
            'title': 'கதை: இனிப்பு சிரப்பும் மான் குட்டியும் 🦌',
            'voicePrompt': 'தங்கம், இனிப்பான இருமல் சிரப்பைத் தானே குடிக்க முயன்ற பிம்பா மான் குட்டியின் கதையைக் கேட்போமா?',
            'pages': [
              {
                'text': 'மான் குட்டி பிம்பாவிற்கு ஒரு நாள் கடுமையான இருமல் ஏற்பட்டது.'
              },
              {
                'text': 'அவன் மேசையில் இருந்த இனிப்பான இருமல் சிரப் பாட்டிலைத் தானே குடிக்க முயன்றான்.'
              },
              {
                'text': 'அவனது தந்தை அதைப் பார்த்து பாட்டிலை வாங்கி, "ஒருபோதும் தனியாக மருந்து குடிக்காதே. அளவு மாறினால் அது உடம்பைக் கெடுத்துவிடும்!" என்றார்.'
              },
              {
                'text': 'தந்தை ஒரு கரண்டியில் சரியான அளவை அளந்து பிம்பாவிற்கு ஊட்டினார். பிம்பாவின் இருமல் குணமாகியது.'
              },
              {
                'text': 'பெரியவர்களின் அனுமதியின்றி நாமாகவே மருந்துகள் அல்லது இனிப்பு சிரப்புகளைக் குடிப்பது சரியா?',
                'choices': [
                  {
                    'text': 'இல்லை, அது மிகவும் ஆபத்தானது 🚫',
                    'feedback': 'மிகவும் சரி! தவறான அளவு ஆபத்தை விளைவிக்கும் என்பதால் ஒருபோதும் தனியாக மருந்து உட்கொள்ளக் கூடாது.'
                  },
                  {
                    'text': 'ஆம், அது இனிப்பாக இருப்பதால் 😋',
                    'feedback': 'ஐயோ வேண்டாம்! பெரியவர்கள் இல்லாமல் நாம் எந்த மருந்தையும் தொடக் கூடாது.'
                  }
                ]
              }
            ]
          },
          'english': {
            'title': 'Story: Sweet Syrup and Deer Cub 🦌',
            'voicePrompt': 'Sweetheart, shall we hear the story of Bimba the deer cub who tried to drink sweet cough syrup by himself?',
            'pages': [
              {
                'text': 'Bimba the deer cub got a severe cough one day.'
              },
              {
                'text': 'He tried to drink the sweet cough syrup bottle left on the table by himself.'
              },
              {
                'text': 'His father saw him, took the bottle and said, \'Never drink medicine alone. The wrong dose can make you sick!\''
              },
              {
                'text': 'Father measured the correct amount in a spoon and gave it to Bimba. Bimba\'s cough was cured.'
              },
              {
                'text': 'Is it suitable to drink medicines or sweet syrups by ourselves without adults\' permission?',
                'choices': [
                  {
                    'text': 'No, never drink medicine alone 🚫',
                    'feedback': 'Exactly right! Taking the wrong dose can be harmful, so never drink medicine by yourself.'
                  },
                  {
                    'text': 'Yes, because it tastes sweet 😋',
                    'feedback': 'Oh no! We should not touch any medicine without adults.'
                  }
                ]
              }
            ]
          },

          'pages': [
            {
              'emoji': '🦌🤒',
              'text': 'බිම්බා මුවන් පැටියාට දවසක් තදින්ම කැස්ස හැදුණා.'
            },
            {
              'emoji': '🧴⚠️',
              'text':
                  'එයා මේසය උඩ තිබුණු පැණිරස කැස්ස සිරප් බෝතලයක් තනියම බොන්න හැදුවා.'
            },
            {
              'emoji': '🦌🚫',
              'text':
                  'තාත්තා දැකලා බෝතලය අරන් කිව්වා, "බේත් තනියම බොන්න එපා, මාත්‍රාව වැරදුනොත් ලෙඩ වෙනවා" කියලා.'
            },
            {
              'emoji': '🥄✨',
              'text':
                  'තාත්තා නිවැරදි ප්‍රමාණය හැන්දකට මැනලා බිම්බාට දුන්නා. බිම්බාගේ කැස්ස සුව වුණා.'
            },
            {
              'emoji': '❓',
              'text':
                  'වැඩිහිටියන්ගේ අවසරයකින් තොරව තනිවම ඖෂධ හෝ පැණිරස සිරප් බීම සුදුසුද?',
              'choices': [
                {
                  'text': 'නැත, එය ඉතා අනතුරුදායක විය හැක 🚫',
                  'imagePath': 'assets/images/animals_and_behaviors/deer_safe_medicine.png',
                  'isCorrect': true,
                  'feedback':
                      'ඉතාමත් නිවැරදියි! වැරදි මාත්‍රාවක් ශරීරගත වීමෙන් අනතුරු විය හැකි බැවින් තනිවම බෙහෙත් නොබිය යුතුය.'
                },
                {
                  'text': 'ඔව්, පැණිරස නිසා තනිවම බීව යුතුය 🧴',
                  'imagePath': 'assets/images/animals_and_behaviors/deer_drinking_syrup.png',
                  'isCorrect': false,
                  'feedback':
                      'අපොයි නැහැ! වැඩිහිටියන් නොමැතිව කිසිම බෙහෙතක් අල්ලන්නවත් හොඳ නැත.'
                }
              ]
            }
          ]
        },
      ),
    ],
  ),

  // Module 7: Electricity Safety
  HealthModule(
    id: 'electricity_safety',
    title: 'Electricity Safety',
    sinhalaTitle: 'විදුලි ආරක්ෂාව',
    icon: '⚡',
    description: 'විදුලි උපකරණ සහ ප්ලග් පොයින්ට් වලින් ආරක්ෂා වන ක්‍රම.',
    activities: [
      HealthActivity(
        id: 'electricity_safety_storybook',
        title: 'කතන්දරය: දිලිසෙන ස්විච් බොත්තම ⚡',
        description: 'තෙත අතින් විදුලි ප්ලග් ස්පර්ශ නොකිරීම පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, තෙත අත්වලින් විදුලි ස්විච් දාන්න ගිය කුතුහලයෙන් පිරුණු පූස් පැටියාගේ කතාව අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Shiny Switch Button ⚡',
            'voicePrompt': 'Sweetheart, shall we hear the story of the curious kitten who tried to turn on a switch with wet hands?',
            'pages': [
              {
                'text': 'The little kitten came after bathing and tried to turn on a beautiful wall switch with wet hands.'
              },
              {
                'text': 'Father saw him, ran over quickly and said, \'Kitten! Never touch electrical plugs with wet hands!\''
              },
              {
                'text': 'Father explained that touching with wet hands can cause an electric shock, which is very dangerous.'
              },
              {
                'text': 'The kitten wiped his hands well with a towel and played with dry hands. Now he is safe!'
              },
              {
                'text': 'Is it safe to touch electrical switches or appliances when our hands are wet?',
                'choices': [
                  {
                    'text': 'No, hands must be dry 🚫',
                    'feedback': 'Exactly right! Water conducts electricity, so hands must always be dry.'
                  },
                  {
                    'text': 'Yes, it is fine 🔌',
                    'feedback': 'Oh no! Wet hands can lead to electric shock and severe injury.'
                  }
                ]
              }
            ]
          },

          'tamil': {
          'title': 'கதை: ஒளிரும் சுவிட்ச் பொத்தான் ⚡',
          'voicePrompt': 'தங்கம், ஈரமான கைகளுடன் மின் சுவிட்சைத் தொட முயன்ற பூனைக்குட்டியின் கதையைக் கேட்போமா?',
          'pages': [
                    {
                              'text': 'சின்ன பூனைக்குட்டி குளித்துவிட்டு வந்து ஈரமான கைகளுடன் சுவரில் இருந்த அழகான சுவிட்சைப் போட முயன்றது.'
                    },
                    {
                              'text': 'அப்பா அதைப் பார்த்து வேகமாக ஓடிவந்து, \'பூனைக்குட்டியே! ஈரமான கைகளுடன் மின் பிளக்குகளைத் தொடாதே\' என்றார்.'
                    },
                    {
                              'text': 'ஈரமான கைகளுடன் தொட்டால் மின்சாரம் தாக்கி பெரிய ஆபத்து நேரலாம் என்று அப்பா கற்றுக் கொடுத்தார்.'
                    },
                    {
                              'text': 'பூனைக்குட்டி துண்டால் கைகளை நன்றாகத் துடைத்துவிட்டு உலர்வான கைகளுடன் விளையாடியது. இப்போது அது பாதுகாப்பானது!'
                    },
                    {
                              'text': 'நமது கைகள் ஈரமாக இருக்கும்போது மின் சாதனங்களையோ அல்லது சுவிட்சுகளையோ தொடுவது சரியா?',
                              'choices': [
                                        {
                                                  'text': 'இல்லை, கைகளை நன்றாகத் துடைக்க வேண்டும் 🚫',
                                                  'feedback': 'முற்றிலும் சரி! ஈரமான நீரில் மின்சாரம் பாயும் என்பதால் எப்போதுமே கைகள் உலர்ந்து இருக்க வேண்டும்.'
                                        },
                                        {
                                                  'text': 'ஆம், பரவாயில்லை 🔌',
                                                  'feedback': 'ஐயோ இல்லை! ஈரமான கைகளுடன் தொட்டால் மின்சாரம் தாக்கி ஆபத்து ஏற்படலாம்.'
                                        }
                              ]
                    }
          ]
          },

          'pages': [
            {
              'emoji': '🐱💦',
              'text':
                  'චූටි පූස් පැටියා නාලා ඇවිත් තෙත අත්පිටින්ම බිත්තියේ තිබුණ ලස්සන ස්විච් එකක් දාන්න හැදුවා.'
            },
            {
              'emoji': '🐱🚫',
              'text':
                  'තාත්තා දැකලා බෝතලය වගේම වේගයෙන් දුවලා ඇවිත් කිව්වා, "පූස් පැටියෝ! තෙත අත්වලින් විදුලි ප්ලග් අල්ලන්න එපා" කියලා.'
            },
            {
              'emoji': '🔌⚠️',
              'text':
                  'තෙත අතින් ඇල්ලුවොත් කරන්ට් එක වැදිලා ලොකු අනතුරක් වෙන්න පුළුවන් කියලා තාත්තා කියා දුන්නා.'
            },
            {
              'emoji': '🧣🐱',
              'text':
                  'පූස් පැටියා තුවායෙන් අත් හොඳින් පිහිදාගෙන වියලි අතින් සෙල්ලම් කළා. දැන් එයා ආරක්ෂිතයි!'
            },
            {
              'emoji': '❓',
              'text':
                  'අපේ අත් තෙත වෙලාවට විදුලි උපකරණ හෝ ස්විච් ස්පර්ශ කිරීම සුදුසුද?',
              'choices': [
                {
                  'text': 'නැත, අත් හොඳින් වියලා ගත යුතුයි 🚫',
                  'imagePath': 'assets/images/animals_and_behaviors/cat_drying_hands.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! තෙත වතුරෙන් විදුලිය ගමන් කරන නිසා හැමවිටම අත් වියලිව තියෙන්න ඕනේ.'
                },
                {
                  'text': 'ඔව්, කමක් නැත 🔌',
                  'imagePath': 'assets/images/animals_and_behaviors/cat_touching_plug.png',
                  'isCorrect': false,
                  'feedback':
                      'අපොයි නැහැ! තෙත අතින් ඇල්ලුවොත් කරන්ට් එක වැදී අනතුරක් විය හැක.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'electricity_safety_wire_storybook',
        title: 'කතන්දරය: විදුලි කම්බි සහ කුරුළු කූඩුව 🦅',
        description: 'එළිමහනේ කැඩී වැටී ඇති විදුලි කම්බි පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, කුණාටුවෙන් පසු බිම වැටුණු විදුලි කම්බියක් අල්ලන්න ගිය කුරුළු පැටියාගේ කතාව අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Fallen Electric Wire 💨',
            'voicePrompt': 'Sweetheart, shall we hear the story of the bird who was saved from touching a fallen wire after a storm?',
            'pages': [
              {
                'text': 'Spari the little bird had a beautiful nest in a tree in the yard.'
              },
              {
                'text': 'One day after a storm, an electric wire broke, fell to the ground, and was smoking.'
              },
              {
                'text': 'When the bird went to touch the shiny wire, Owl uncle screamed, \'Do not touch! It has electricity!\''
              },
              {
                'text': 'Owl uncle informed the electricity board and they fixed the wire. The little bird was saved!'
              },
              {
                'text': 'What should we do if we see a broken or fallen electric wire on the street or at home?',
                'choices': [
                  {
                    'text': 'Try to pick it up or go near it 🚫',
                    'feedback': 'Extremely dangerous! It can cause a severe electric shock.'
                  },
                  {
                    'text': 'Stay away and tell an adult immediately 🗣️',
                    'feedback': 'Exactly right! Stay far away and inform adults to call for help.'
                  }
                ]
              }
            ]
          },
          'tamil': {
            'title': 'கதை: அறுந்து விழுந்த மின்சாரக் கம்பி ⚡',
            'voicePrompt': 'தங்கம், புயலுக்குப் பிறகு தரையில் விழுந்த மின்சாரக் கம்பியைத் தொடப் போன பறவைக் குட்டியின் கதையைக் கேட்போமா?',
            'pages': [
              {
                'text': 'சின்ன பறவைக் குட்டி முற்றத்தில் இருந்த ஒரு மரத்தில் அழகான கூடு கட்டி வாழ்ந்தது.'
              },
              {
                'text': 'ஒரு நாள் புயலுக்குப் பிறகு, ஒரு மின்சாரக் கம்பி அறுந்து தரையில் விழுந்து புகைந்து கொண்டிருந்தது.'
              },
              {
                'text': 'பறவைக் குட்டி அந்தப் பளபளப்பான கம்பியைத் தொடச் சென்றபோது, ஆந்தை மாமா கத்தினார், "தொடாதே! அதில் மின்சாரம் இருக்கிறது!" என்று.'
              },
              {
                'text': 'ஆந்தை மாமா உடனடியாக மின்சாரச் சபைக்குத் தெரிவித்து கம்பியைச் சரிசெய்தார். பறவைக் குட்டி தப்பியது!'
              },
              {
                'text': 'தெருவிலோ அல்லது வீட்டிலோ அறுந்து விழுந்த மின்சாரக் கம்பியைக் கண்டால் நாம் என்ன செய்ய வேண்டும்?',
                'choices': [
                  {
                    'text': 'அருகில் சென்று அதைத் தொட முயல்வது 🔌',
                    'feedback': 'மிகவும் ஆபத்தானது! கடுமையான மின்சார அதிர்ச்சி (electric shock) ஏற்படலாம்.'
                  },
                  {
                    'text': 'தள்ளி இருந்து உடனடியாக ஒரு பெரியவரிடம் கூறுவது 🗣️',
                    'feedback': 'மிகவும் சரி! தூரமாக நின்று பெரியவர்களிடம் கூறி உதவி பெற வேண்டும்.'
                  }
                ]
              }
            ]
          },
          'english': {
            'title': 'Story: Fallen Electric Wire 💨',
            'voicePrompt': 'Sweetheart, shall we hear the story of the bird who was saved from touching a fallen wire after a storm?',
            'pages': [
              {
                'text': 'Spari the little bird had a beautiful nest in a tree in the yard.'
              },
              {
                'text': 'One day after a storm, an electric wire broke, fell to the ground, and was smoking.'
              },
              {
                'text': 'When the bird went to touch the shiny wire, Owl uncle screamed, \'Do not touch! It has electricity!\''
              },
              {
                'text': 'Owl uncle informed the electricity board and they fixed the wire. The little bird was saved!'
              },
              {
                'text': 'What should we do if we see a broken or fallen electric wire on the street or at home?',
                'choices': [
                  {
                    'text': 'Try to pick it up or go near it 🚫',
                    'feedback': 'Extremely dangerous! It can cause a severe electric shock.'
                  },
                  {
                    'text': 'Stay away and tell an adult immediately 🗣️',
                    'feedback': 'Exactly right! Stay far away and inform adults to call for help.'
                  }
                ]
              }
            ]
          },

          'pages': [
            {
              'emoji': '🦅🌳',
              'text':
                  'ස්පාරි කුරුළු පැටියා වත්තේ ගහක් උඩ ලස්සන කූඩුවක් හදාගෙන හිටියා.'
            },
            {
              'emoji': '🔌⚡',
              'text':
                  'දවසක් කුණාටුවකට පස්සේ ගහ ළඟින් ගිය විදුලි කම්බියක් කැඩිලා බිමට වැටිලා දුම් දමමින් තිබුණා.'
            },
            {
              'emoji': '🦅🚫',
              'text':
                  'කුරුළු පැටියා ඒ දිලිසෙන කම්බිය අල්ලන්න යද්දී බකමූණු මාමා කෑගැසුවා, "අල්ලන්න එපා! ඕකේ විදුලිය තියෙනවා" කියලා.'
            },
            {
              'emoji': '🚨✨',
              'text':
                  'බකමූණු මාමා වහාම විදුලි බල මණ්ඩලයට දැනුම් දීලා කම්බිය හැදෙව්වා. කුරුළු පැටියා බේරුණා!'
            },
            {
              'emoji': '❓',
              'text':
                  'මඟ තොටේදී හෝ නිවසේදී කැඩී වැටී ඇති විදුලි කම්බි දුටුවහොත් අප කළ යුත්තේ කුමක්ද?',
              'choices': [
                {
                  'text': 'ළඟට ගොස් අතින් ඇද බැලීම හෝ සෙල්ලම් කිරීම 🔌',
                  'imagePath': 'assets/images/animals_and_behaviors/bird_playing_wire.png',
                  'isCorrect': false,
                  'feedback':
                      'අතිශයින්ම අනතුරුදායකයි! දරුණු විදුලි සැර වැදීමක් (electric shock) සිදුවිය හැක.'
                },
                {
                  'text': 'කිසිවිටක ළඟට නොගොස් වහාම වැඩිහිටියෙකුට පැවසීම 🗣️',
                  'imagePath': 'assets/images/animals_and_behaviors/bird_reporting_danger.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! විදුලි කම්බි අසලට නොගොස් වහාම වැඩිහිටියන් දැනුවත් කළ යුතුය.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'electricity_safety_scenario',
        title: 'ක්‍රියාකාරකම: විදුලි උපකරණ සහ ආරක්ෂාව ⚡',
        description: 'විදුලි උපකරණ ආරක්ෂිතව හැසිරවීම ඉගෙන ගන්න.',
        gameType: HealthGameType.scenario,
        voicePrompt: 'පැටියෝ, තෙත අත්වලින් විදුලි ප්ලග් ස්විච් අල්ලන්න හොඳද?',
        gameData: {
          'english': {
            'title': 'Scenario: Electrical Outlet 🔌',
            'voicePrompt': 'Sweetheart, let\'s see what is safe around power sockets.',
            'question': 'What should you do when you want to plug in a toy charger but the socket is high up?',
            'choices': [
              {
                'id': 'choice1',
                'text': 'Ask a parent or adult to plug it in 🧑‍🏫',
                'feedback': 'Excellent! Children should always ask adults to handle electrical plugs.'
              },
              {
                'id': 'choice2',
                'text': 'Climb on a chair and try to plug it yourself 🪑',
                'feedback': 'No sweetheart, climbing and handling plugs yourself can cause falls or electric shocks.'
              }
            ]
          },

          'tamil': {
            'title': 'செயல்பாடு: மின்சார சாதனங்கள் மற்றும் பாதுகாப்பு ⚡',
            'voicePrompt': 'தங்கம், ஈரமான கைகளுடன் மின்சார சுவிட்சுகளைத் தொடுவது நல்லதா?',
            'question': 'உங்கள் கைகள் ஈரமாக இருக்கும்போது மின் சுவிட்சைப் போட விரும்பினால் நீங்கள் என்ன செய்ய வேண்டும்?',
            'choices': [
              {
                'id': 'wet',
                'text': 'அப்படியே ஈரமான கைகளுடன் சுவிட்சைப் போடுவது 🔌',
                'feedback': 'ஆபத்தானது! ஈரமான கைகளுடன் மின் சாதனங்களைத் தொடுத்தால் மின்சாரம் தாக்கலாம்.'
              },
              {
                'id': 'dry',
                'text': 'துண்டினால் கைகளை நன்றாகத் துடைத்த பின்னர் சுவிட்சைப் போடுவது 🧣',
                'feedback': 'மிகவும் சரி! எப்போதும் உலர்வான கைகளுடன் மட்டுமே மின் சுவிட்சுகளைப் போட வேண்டும்.'
              }
            ]
          },
          'emoji': '⚡🔌',
          'question': 'ඔබේ දෑත් තෙතමනය සහිතව තිබෙන විට විදුලි ස්විචයක් ක්‍රියාත්මක කිරීමට අවශ්‍ය වුවහොත් ඔබ කළ යුත්තේ කුමක්ද?',
          'choices': [
            {
              'id': 'wet',
              'text': 'එලෙසම තෙත අතින් ස්විචය ක්‍රියාත්මක කිරීම 🔌',
              'isCorrect': false,
              'feedback': 'භයානකයි! තෙත අතින් විදුලි උපකරණ ඇල්ලුවහොත් විදුලි සැර වැදීමට (Current) පුළුවන.',
            },
            {
              'id': 'dry',
              'text': 'තුවායෙන් අත් හොඳින් වියලා ගෙන ස්විචය ක්‍රියාත්මක කිරීම 🧣',
              'isCorrect': true,
              'feedback': 'හරියටම හරි! සැමවිටම වියලි දෑතින් පමණක් විදුලි ස්විච ක්‍රියාත්මක කළ යුතුය.',
            }
          ]
        },
      ),
    ],
  ),

  // Module 8: Trusted Adult
  HealthModule(
    id: 'trusted_adult',
    title: 'Trusted Adult',
    sinhalaTitle: 'විශ්වාසවන්තයින්',
    icon: '🤝',
    description: 'අතරමං වූ විට හෝ බියක් දැනුණු විට උදව් ලබාගත යුතු ආකාරය.',
    activities: [
      HealthActivity(
        id: 'trusted_adult_storybook',
        title: 'කතන්දරය: අතරමං වූ කුකුළු පැටියා 🐥',
        description:
            'විශ්වාස කළ හැකි වැඩිහිටියන්ගෙන් උපකාර ලැබීම පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, සෙනඟ පිරිච්ච පොළේදී අම්මාව නැතිවෙලා පසුව උදව් ලබාගත් කුකුළු පැටියාගේ කතාව අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Lost Chick 🐥',
            'voicePrompt': 'Sweetheart, shall we hear the story of the chick who got lost in a crowded market and found help?',
            'pages': [
              {
                'text': 'The little chick went shopping with her mother in a crowded market.'
              },
              {
                'text': 'While looking at a toy, she suddenly lost sight of her mother and got very scared.'
              },
              {
                'text': 'A police uncle saw her, came near, and asked for her mother\'s phone number.'
              },
              {
                'text': 'He called the mother and brought her back. The chick ran happily to her mother.'
              },
              {
                'text': 'Who should we ask for help if we get lost from our parents in a public place?',
                'choices': [
                  {
                    'text': 'Follow a stranger who offers help 🚶',
                    'feedback': 'No sweetheart, following strangers is dangerous and can lead to trouble.'
                  },
                  {
                    'text': 'A police officer or a trusted adult 👮‍♂️',
                    'feedback': 'Correct! Speak to a police officer or a staff member at the location.'
                  }
                ]
              }
            ]
          },

          'tamil': {
          'title': 'கதை: வழிதவறிய கோழிக்குஞ்சு 🐥',
          'voicePrompt': 'தங்கம், மக்கள் கூட்டத்தில் அம்மாவைத் தவறவிட்டு பின்னர் உதவி பெற்ற கோழிக்குஞ்சின் கதையைக் கேட்போமா?',
          'pages': [
                    {
                              'text': 'சின்ன கோழிக்குஞ்சு தன் அம்மாவுடன் மக்கள் கூட்டமுள்ள சந்தைக்குப் பொருட்கள் வாங்கச் சென்றது.'
                    },
                    {
                              'text': 'ஒரு பொம்மையைப் பார்த்துக் கொண்டிருந்தபோது திடீரென்று அம்மாவைத் தவறவிட்டு கோழிக்குஞ்சு மிகவும் பயந்தது.'
                    },
                    {
                              'text': 'அங்கிருந்த போலீஸ் மாமா அதைப் பார்த்துவிட்டு அருகில் வந்து அம்மாவின் தொலைபேசி எண்ணைக் கேட்டார்.'
                    },
                    {
                              'text': 'தொலைபேசி மூலம் தொடர்பு கொண்டு அம்மாவை வரவழைத்தார். கோழிக்குஞ்சு மகிழ்ச்சியுடன் அம்மாவிடம் ஓடியது.'
                    },
                    {
                              'text': 'வெளியில் செல்லும்போது நாம் பெற்றோரைத் தவறவிட்டால் யாரிடம் உதவி கேட்க வேண்டும்?',
                              'choices': [
                                        {
                                                  'text': 'தெரியாத நபர் பின்னால் செல்வது 🚶',
                                                  'feedback': 'இல்லை தங்கம், தெரியாத நபர்களின் பின்னால் செல்வது ஆபத்தானது, பெரிய பிரச்சனை நேரலாம்.'
                                        },
                                        {
                                                  'text': 'போலீஸ் அதிகாரி அல்லது ஒரு பெண் போன்ற நம்பகமானவரிடம் 👮‍♀️',
                                                  'feedback': 'சரி! ஒரு போலீஸ் அதிகாரியிடம் அல்லது அங்குள்ள நம்பகமான ஒருவரிடம் கூற வேண்டும்.'
                                        }
                              ]
                    }
          ]
          },

          'pages': [
            {
              'emoji': '🐥🛒',
              'text':
                  'චූටි කුකුළු පැටියා අම්මා එක්ක සෙනඟ ගොඩක් හිටපු පොළකට බඩු ගන්න ගියා.'
            },
            {
              'emoji': '😢🐥',
              'text':
                  'සෙල්ලම් බඩුවක් දෙස බලාගෙන සිටිද්දී එකපාරටම අම්මා නැතිවෙලා කුකුළු පැටියා හොඳටම බය වුණා.'
            },
            {
              'emoji': '👮🤝',
              'text':
                  'එතන හිටපු පොලිස් මාමා කෙනෙක් දැකලා ලඟට ඇවිත් අම්මාගේ දුරකථන අංකය ඇහුවා.'
            },
            {
              'emoji': '👩‍👦🐥',
              'text':
                  'දුරකථනයෙන් අමතලා අම්මාව ගෙන්නලා දුන්නා. කුකුළු පැටියා සතුටින් අම්මා ළඟට දිව ගියා.'
            },
            {
              'emoji': '❓',
              'text':
                  'අපිට මඟතොටදී දෙමාපියන් නැතිවුවහොත් උදව් ඉල්ලා සිටිය යුත්තේ කාගෙන්ද?',
              'choices': [
                {
                  'text': 'නාඳුනන ඕනෑම කෙනෙක් පිටුපස යනවා 🚶',
                  'imagePath': 'assets/images/animals_and_behaviors/chick_with_stranger.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ පැටියෝ, නාඳුනන අය පිටුපස යාම අනතුරුදායකයි, ලොකු කරදරයක් වෙන්න පුළුවන්.'
                },
                {
                  'text':
                      'පොලිස් නිලධාරියෙක් හෝ කාන්තාවක් වැනි විශ්වාසවන්තයෙකුගෙන් 👮‍♀️',
                  'imagePath': 'assets/images/animals_and_behaviors/chick_with_police.png',
                  'isCorrect': true,
                  'feedback':
                      'නිවැරදියි! පොලිස් නිලධාරියෙක් හෝ එතන සිටින විශ්වාසවන්තයෙකුට පැවසිය යුතුයි.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'trusted_adult_strangers_storybook',
        title: 'කතන්දරය: නාඳුනන අයගෙන් රසකැවිලි නොගැනීම 🍬',
        description: 'නාඳුනන පුද්ගලයන් මඟහැරීම සහ ආරක්ෂාවීම පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, නාඳුනන කෙනෙක් දුන්න රසකැවිලි ප්‍රතික්ෂේප කරපු හාවා පැටියාගේ කතාව අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Rosie and the Clever Squirrel 🐿️',
            'voicePrompt': 'Sweetheart, shall we hear the story of the squirrel who refused candy from a stranger?',
            'pages': [
              {
                'text': 'A fox tried to give delicious candies to the little squirrel near the school.'
              },
              {
                'text': 'The fox said, \'I will drop you home in my car, come with me.\''
              },
              {
                'text': 'The squirrel remembered her mother\'s advice and said, \'No, I don\'t take anything from strangers.\''
              },
              {
                'text': 'The squirrel ran to her teacher. Later, her mother came and hugged her lovingly.'
              },
              {
                'text': 'What should we do if a stranger offers us candies or gifts?',
                'choices': [
                  {
                    'text': 'Accept them because they look delicious 🍬',
                    'feedback': 'Oh no! It is dangerous. Strangers might harm or take you away.'
                  },
                  {
                    'text': 'Refuse and tell a parent or teacher immediately 🗣️',
                    'feedback': 'Great! Never take anything from strangers and inform trusted adults immediately.'
                  }
                ]
              }
            ]
          },
          'tamil': {
            'title': 'கதை: தெரியாத நபரிடம் மிட்டாய் பெறாமை 🍬',
            'voicePrompt': 'தங்கம், தெரியாத ஒரு நபர் தந்த மிட்டாய்களை வாங்க மறுத்த முயல் குட்டியின் கதையைக் கேட்போமா?',
            'pages': [
              {
                'text': 'பள்ளிக்கு அருகில் நரி மாமா சின்ன முயல் குட்டிக்கு இனிப்பான மிட்டாய்களைத் தர முயன்றார்.'
              },
              {
                'text': 'நரி மாமா கூறினார், "நான் உன்னை எனது காரில் வீட்டில் விடுகிறேன், என்னோடு வா" என்று.'
              },
              {
                'text': 'முயல் குட்டி அம்மா சொன்ன அறிவுரையை நினைத்து, "வேண்டாம், தெரியாதவர்களிடம் நான் எதுவும் வாங்க மாட்டேன்" என்று மறுத்தது.'
              },
              {
                'text': 'முயல் குட்டி உடனடியாகத் தன் ஆசிரியரிடம் ஓடிச் சென்றது. பின்னர் அம்மா வந்து அவளை அன்போடு அணைத்துக் கொண்டார்.'
              },
              {
                'text': 'யாராவது தெரியாத நபர் நமக்கு மிட்டாய்கள் அல்லது பரிசுகள் தர முயன்றால் நாம் என்ன செய்ய வேண்டும்?',
                'choices': [
                  {
                    'text': 'மகிழ்ச்சியாகப் பெற்றுக்கொண்டு அவர்களுடன் செல்வது 🚗',
                    'feedback': 'ஐயோ வேண்டாம்! அது மிகவும் ஆபத்தானது, அவர்கள் நம்மை கடத்திச் செல்லலாம்.'
                  },
                  {
                    'text': 'மறுத்துவிட்டு உடனடியாகப் பெற்றோர் அல்லது ஆசிரியரிடம் கூறுவது 🗣️',
                    'feedback': 'அருமை! தெரியாதவர்களிடம் எதுவும் வாங்காமல் உடனடியாகப் பெரியவர்களிடம் கூற வேண்டும்.'
                  }
                ]
              }
            ]
          },
          'english': {
            'title': 'Story: Rosie and the Clever Squirrel 🐿️',
            'voicePrompt': 'Sweetheart, shall we hear the story of the squirrel who refused candy from a stranger?',
            'pages': [
              {
                'text': 'A fox tried to give delicious candies to the little squirrel near the school.'
              },
              {
                'text': 'The fox said, \'I will drop you home in my car, come with me.\''
              },
              {
                'text': 'The squirrel remembered her mother\'s advice and said, \'No, I don\'t take anything from strangers.\''
              },
              {
                'text': 'The squirrel ran to her teacher. Later, her mother came and hugged her lovingly.'
              },
              {
                'text': 'What should we do if a stranger offers us candies or gifts?',
                'choices': [
                  {
                    'text': 'Accept them because they look delicious 🍬',
                    'feedback': 'Oh no! It is dangerous. Strangers might harm or take you away.'
                  },
                  {
                    'text': 'Refuse and tell a parent or teacher immediately 🗣️',
                    'feedback': 'Great! Never take anything from strangers and inform trusted adults immediately.'
                  }
                ]
              }
            ]
          },

          'pages': [
            {
              'emoji': ' foxes🍬',
              'text':
                  'නරියා මාමා පාසල ළඟදී චූටි හාවා පැටියාට රසවත් පැණිරස ටොෆි වගයක් දෙන්න හැදුවා.'
            },
            {
              'emoji': '🦊🚗',
              'text':
                  'නරියා මාමා කිව්වා, "මම ඔයාව කාර් එකෙන් ගෙදරට ඇරලවන්නම්, එන්න යන්න" කියලා.'
            },
            {
              'emoji': '🐰🚫',
              'text':
                  'හාවා පැටියා අම්මා දුන් උපදෙස් මතක් කරලා, "එපා, මම නාඳුනන අයගෙන් කිසිම දෙයක් ගන්නේ නැහැ" කියා ප්‍රතික්ෂේප කළා.'
            },
            {
              'emoji': '👩‍👦✨',
              'text':
                  'හාවා පැටියා වහාම ගුරුතුමිය ළඟට දිව ගියා. පසුව අම්මා ඇවිත් හාවා පැටියාව ආදරයෙන් වැළඳගත්තා.'
            },
            {
              'emoji': '❓',
              'text':
                  'අප නොදන්නා නාඳුනන කෙනෙකු අපට රසකැවිලි හෝ තෑගි දීමට හැදුවහොත් අප කළ යුත්තේ කුමක්ද?',
              'choices': [
                {
                  'text': 'ඒවා සතුටින් ලබාගෙන ඔවුන් සමඟ යාම 🚗',
                  'imagePath': 'assets/images/animals_and_behaviors/rabbit_with_stranger.png',
                  'isCorrect': false,
                  'feedback':
                      'අපොයි එපා! එය ඉතා අනතුරුදායකයි, නාඳුනන අය අපව පැහැර ගැනීමට ඉඩ ඇත.'
                },
                {
                  'text':
                      'ස්ථිරවම "එපා" කියා ප්‍රතික්ෂේප කර වහාම විශ්වාසවන්ත වැඩිහිටියෙකු ළඟට යාම 🚶',
                  'imagePath': 'assets/images/animals_and_behaviors/rabbit_refusing_stranger.png',
                  'isCorrect': true,
                  'feedback':
                      'නියමයි! නාඳුනන අයගෙන් කිසිවක් නොගෙන වහාම මව්පියන් හෝ ගුරුවරුන් දැනුවත් කළ යුතුය.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'stranger_safety_scenario',
        title: 'ක්‍රියාකාරකම: නාඳුනන අයගෙන් ආරක්ෂා වෙමු 🚫',
        description: 'නාඳුනන පුද්ගලයින් මුණගැසුණු විට ආරක්ෂා විය යුතු ආකාරය ඉගෙන ගන්න.',
        gameType: HealthGameType.scenario,
        voicePrompt: 'පැටියෝ, පාරේ ඉන්න නාඳුනන කෙනෙක් කෑමක් දීලා එන්න කිව්වොත් යන්න හොඳද?',
        gameData: {
          'english': {
            'title': 'Scenario: Stranger at Door 🚪',
            'voicePrompt': 'Sweetheart, let\'s see what we should do when someone knocks.',
            'question': 'A stranger knocks on the door when you are at home. What is the correct action?',
            'choices': [
              {
                'id': 'choice1',
                'text': 'Open the door and welcome them inside 🚪',
                'feedback': 'No! Never open the door for strangers when you are home.'
              },
              {
                'id': 'choice2',
                'text': 'Do not open, and call a parent or adult immediately 🗣️',
                'feedback': 'Excellent! Keeping the door locked and calling an adult is the safest rule.'
              }
            ]
          },

          'tamil': {
            'title': 'செயல்பாடு: அறிமுகமில்லாதவர்களிடம் ஜாக்கிரதை 🚫',
            'voicePrompt': 'தங்கம், தெருவில் அறிமுகமில்லாத ஒருவர் உணவு தந்து தன்னோடு அழைத்தால் நாம் செல்லலாமா?',
            'question': 'தெருவில் உள்ள அறிமுகமில்லாத ஒருவர் உங்களுக்கு சாக்லேட் கொடுத்துத் தன்னுடன் வருமாறு அழைத்தால் நீங்கள் என்ன செய்ய வேண்டும்?',
            'choices': [
              {
                'id': 'accept',
                'text': 'மகிழ்ச்சியுடன் சாக்லேட்டைப் பெற்றுக்கொண்டு அவரோடு செல்வது 🍫',
                'feedback': 'ஐயோ வேண்டாம்! அறிமுகமில்லாதவர்களிடம் இருந்து உணவுகளை வாங்கவோ அவரோடு செல்லவோ கூடாது.'
              },
              {
                'id': 'refuse',
                'text': 'வேண்டாம் என்று கூறிவிட்டு உடனடியாக அம்மா அல்லது அப்பாவிடம் ஓடிவிடுவது 🏃‍♂️',
                'feedback': 'அருமை! அறிமுகமில்லாதவர்களிடம் இருந்து விலகி உடனடியாகப் பெற்றோர் அல்லது ஆசிரியரிடம் கூற வேண்டும்.'
              }
            ]
          },
          'emoji': '🚫🍬',
          'question': 'පාරේ සිටින නාඳුනන කෙනෙක් ඔබට රසවත් චොක්ලට් එකක් දී ඔවුන් සමඟ එන්නැයි පැවසුවහොත් ඔබ කළ යුත්තේ කුමක්ද?',
          'choices': [
            {
              'id': 'accept',
              'text': 'සතුටින් චොක්ලට් එක ගෙන ඔවුන් සමඟ යාම 🍫',
              'isCorrect': false,
              'feedback': 'අපොයි නැහැ! කිසිවිටකත් නාඳුනන අයගෙන් කෑම වර්ග නොගත යුතු අතර ඔවුන් සමඟ නොයා යුතුය.',
            },
            {
              'id': 'refuse',
              'text': 'එපා යැයි පවසා වහාම අම්මා හෝ තාත්තා ළඟට දිව යාම 🏃‍♂️',
              'isCorrect': true,
              'feedback': 'නියමයි! නාඳුනන අයගෙන් ඈත් වී වහාම දෙමාපියන්ට හෝ ගුරුවරුන්ට පැවසිය යුතුය.',
            }
          ]
        },
      ),
    ],
  ),

  // Module 9: Body Safety
  HealthModule(
    id: 'body_safety',
    title: 'Body Safety',
    sinhalaTitle: 'ශරීර ආරක්ෂාව',
    icon: '🛡️',
    description: 'අකමැති ස්පර්ශ ප්‍රතික්ෂේප කිරීම සහ ශරීර අයිතිවාසිකම්.',
    activities: [
      HealthActivity(
        id: 'body_safety_storybook',
        title: 'කතන්දරය: මගේ ශරීරය මට අයිතියි 🛡️',
        description: 'සුරක්ෂිත ස්පර්ශ සහ නරක ස්පර්ශ හඳුනා ගැනීම පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, අපේ ශරීරයේ අයිතිය සහ ආරක්ෂාව ගැන කතා කරන මේ වැදගත් පාඩම අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: My Body is Mine 🌟',
            'voicePrompt': 'Sweetheart, shall we listen to this important lesson about our body safety?',
            'pages': [
              {
                'text': 'The areas of our body covered by a swimsuit are our private parts.'
              },
              {
                'text': 'No one is allowed to touch these private parts except parents or a doctor during checkups.'
              },
              {
                'text': 'If someone touches you in a way that makes you feel uncomfortable, say a loud \'No!\' and walk away.'
              },
              {
                'text': 'Always tell a trusted adult (like mom, dad, or teacher) if anyone touches you unsafely.'
              },
              {
                'text': 'What should we do if someone tries to touch us in an uncomfortable way?',
                'choices': [
                  {
                    'text': 'Keep it a secret and stay quiet 🤫',
                    'feedback': 'Oh no! Never keep body safety issues a secret. You must tell parents.'
                  },
                  {
                    'text': 'Say \'No\' loudly and tell a trusted adult 🗣️',
                    'feedback': 'Exactly right! Speak up loudly and tell a trusted adult immediately.'
                  }
                ]
              }
            ]
          },
          'tamil': {
            'title': 'கதை: எனது உடல் எனது உரிமை 🛡️',
            'voicePrompt': 'தங்கம், நமது உடலின் பாதுகாப்பு மற்றும் உரிமை பற்றிய இந்த முக்கிய கதையைக் கேட்போமா?',
            'pages': [
              {
                'text': 'நமது உடலின் நீச்சல் உடையால் மறையக்கூடிய பகுதிகள் நமது அந்தரங்கப் பகுதிகளாகும்.'
              },
              {
                'text': 'அம்மா, அப்பா அல்லது மருத்துவர் தவிர வேறு யாரும் அந்த அந்தரங்கப் பகுதிகளைத் தொட அனுமதிக்கக் கூடாது.'
              },
              {
                'text': 'யாராவது நமக்கு அசௌகரியம் ஏற்படும் வகையில் தொட்டால், சத்தமாக "வேண்டாம்!" என்று கூறி விலகிச் செல்ல வேண்டும்.'
              },
              {
                'text': 'அசௌகரியமான தொடுதல் ஏற்பட்டால் அதை மறைக்காமல் உடனடியாக அம்மா, அப்பா அல்லது ஆசிரியரிடம் கூற வேண்டும்.'
              },
              {
                'text': 'யாராவது நமக்கு அசௌகரியம் ஏற்படும் வகையில் தொட்டால் நாம் என்ன செய்ய வேண்டும்?',
                'choices': [
                  {
                    'text': 'பயந்துபோய் யாரிடமும் சொல்லாமல் அமைதியாக இருப்பது 🤐',
                    'feedback': 'ஐயோ வேண்டாம்! பயப்படாமல் உடனடியாக அம்மா, அப்பா அல்லது ஆசிரியரிடம் கூற வேண்டும்.'
                  },
                  {
                    'text': 'சத்தமாக "வேண்டாம்" என்று கூறி பெரியவர்களிடம் தெரிவிப்பது 🗣️',
                    'feedback': 'மிகவும் சரி! சத்தமாக மறுத்துவிட்டு உடனடியாகப் பெரியவர்களிடம் கூற வேண்டும்.'
                  }
                ]
              }
            ]
          },
          'english': {
            'title': 'Story: My Body is Mine 🌟',
            'voicePrompt': 'Sweetheart, shall we listen to this important lesson about our body safety?',
            'pages': [
              {
                'text': 'The areas of our body covered by a swimsuit are our private parts.'
              },
              {
                'text': 'No one is allowed to touch these private parts except parents or a doctor during checkups.'
              },
              {
                'text': 'If someone touches you in a way that makes you feel uncomfortable, say a loud \'No!\' and walk away.'
              },
              {
                'text': 'Always tell a trusted adult (like mom, dad, or teacher) if anyone touches you unsafely.'
              },
              {
                'text': 'What should we do if someone tries to touch us in an uncomfortable way?',
                'choices': [
                  {
                    'text': 'Keep it a secret and stay quiet 🤫',
                    'feedback': 'Oh no! Never keep body safety issues a secret. You must tell parents.'
                  },
                  {
                    'text': 'Say \'No\' loudly and tell a trusted adult 🗣️',
                    'feedback': 'Exactly right! Speak up loudly and tell a trusted adult immediately.'
                  }
                ]
              }
            ]
          },

          'pages': [
            {
              'emoji': '🛡️✨',
              'text':
                  'අපේ ශරීරයේ නාන ඇඳුමෙන් වැසෙන ප්‍රදේශ (පිහිනුම් ඇඳුම් අඳින කොටස්) අපේම රහස් ප්‍රදේශයි.'
            },
            {
              'emoji': '🤝❌',
              'text':
                  'අම්මා, තාත්තා හෝ වෛද්‍යවරයා හැර වෙනත් කිසිවෙකුට ඒ රහස් කොටස් ස්පර්ශ කිරීමට ඉඩ නොදිය යුතුය.'
            },
            {
              'emoji': '🗣️📢',
              'text':
                  'යම් කෙනෙක් අපහසුතාවයක් දැනෙන ලෙස ස්පර්ශ කළහොත් වහාම හයියෙන් "එපා" කියා එතනින් ඉවත් විය යුතුයි.'
            },
            {
              'emoji': '👩‍👦🛡️',
              'text':
                  'ඒ ගැන කිසිම රහසක් සඟවන්නේ නැතුව වහාම අම්මාට, තාත්තාට හෝ ගුරුතුමියට කිව යුතුමයි.'
            },
            {
              'emoji': '❓',
              'text':
                  'කවුරුන් හෝ අපහසුතාවයක් දැනෙන ලෙස අපව ස්පර්ශ කිරීමට හැදුවොත් අපි කළ යුත්තේ කුමක්ද?',
              'choices': [
                {
                  'text': 'බය වෙලා කාටවත් නොකියා නිශ්ශබ්දව ඉන්නවා 🤐',
                  'imagePath': 'assets/images/animals_and_behaviors/cub_scared_silent.png',
                  'isCorrect': false,
                  'feedback':
                      'අපොයි එපා! බිය නොවී වහාම ඒ ගැන අම්මාට, තාත්තාට හෝ ගුරුතුමියට කිව යුතුමයි.'
                },
                {
                  'text':
                      'හයියෙන් "එපා!" කියා වහාම ඈතට දුව ගොස් දෙමාපියන්ට පවසනවා 🗣️',
                  'imagePath': 'assets/images/animals_and_behaviors/cub_brave_shout.png',
                  'isCorrect': true,
                  'feedback':
                      'ඉතාම නිවැරදියි! ඔයාගේ ශරීරයේ අයිතිය තියෙන්නේ ඔයාටම විතරයි.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'body_safety_secrets_storybook',
        title: 'කතන්දරය: රහස් ස්පර්ශ සහ විශ්වාසවන්ත අම්මා 👩',
        description: 'වැරදි රහස් සඟවා නොගෙන දෙමාපියන්ට පැවසීම පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, තමන්ට සිදුවූ නරක රහසක් අම්මාට පවසලා ආරක්ෂා වුණු බනී පැටියාගේ කතාව අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Body Secrets and Trusted Mom 👩',
            'voicePrompt': 'Sweetheart, shall we hear the story of the bunny who was protected by sharing a bad secret with her mother?',
            'pages': [
              {
                'text': 'Bunny learned that her body is a private area that belongs only to her.'
              },
              {
                'text': 'If someone touches you in an uncomfortable way and says, "This is our secret, don\'t tell anyone," don\'t be scared.'
              },
              {
                'text': 'As soon as Bunny felt an uncomfortable touch, she told her mother the secret.'
              },
              {
                'text': 'Mother said, "Bunny, you did the right thing. Never keep any bad secrets in your heart," and protected her.'
              },
              {
                'text': 'Who has the right to touch the private parts of our body covered by a swimsuit?',
                'choices': [
                  {
                    'text': 'Only ourselves, and parents/doctor only for medical needs 🛡️',
                    'feedback': 'Exactly right! Our body is a private area that belongs only to us.'
                  },
                  {
                    'text': 'Anyone we know 🤝',
                    'feedback': 'Oh no! No one has the right to touch our private parts without our permission.'
                  }
                ]
              }
            ]
          },
          'tamil': {
            'title': 'கதை: உடலின் ரகசியங்களும் நம்பிக்கையான அம்மாவும் 👩',
            'voicePrompt': 'தங்கம், தனக்கு நேர்ந்த அசௌகரியமான ரகசியத்தை அம்மாவிடம் கூறி பாதுகாப்படைந்த முயல் குட்டியின் கதையைக் கேட்போமா?',
            'pages': [
              {
                'text': 'முயல் குட்டி தன் உடல் தனக்கு மட்டுமே உரிமையான ஒரு அந்தரங்கப் பகுதி என்பதைப் புரிந்துகொண்டது.'
              },
              {
                'text': 'யாராவது நமக்கு அசௌகரியம் தரும்படி தொட்டுவிட்டு "இதை யாரிடமும் சொல்லாதே, இது ரகசியம்" என்று கூறினால் பயப்படக் கூடாது.'
              },
              {
                'text': 'முயல் குட்டி தனக்கு அசௌகரியமான தொடுதல் ஏற்பட்டவுடன் அம்மாவிடம் அந்த ரகசியத்தைக் கூறியது.'
              },
              {
                'text': 'அம்மா கூறினார், "முயல் குட்டியே, நீ செய்தது தான் சரி. எந்தவொரு கெட்ட ரகசியத்தையும் மனதில் மறைத்து வைக்கக் கூடாது" என்று அவளைப் பாதுகாத்தார்.'
              },
              {
                'text': 'நமது உடலின் நீச்சல் உடையால் மறையக்கூடிய அந்தரங்கப் பகுதிகளைத் தொட யாருக்கு உரிமை உண்டு?',
                'choices': [
                  {
                    'text': 'நமக்கு மட்டுமே, தேவைப்பட்டால் பெற்றோர்/மருத்துவருக்கு மட்டுமே 🛡️',
                    'feedback': 'மிகவும் சரி! நமது உடல் நமக்கு மட்டுமே உரிமையான அந்தரங்கப் பகுதியாகும்.'
                  },
                  {
                    'text': 'நமக்குத் தெரிந்த எவருக்கும் 🤝',
                    'feedback': 'ஐயோ இல்லை! நமது அனுமதியின்றி வேறு எவருக்கும் நமது அந்தரங்கப் பகுதிகளைத் தொட உரிமை இல்லை.'
                  }
                ]
              }
            ]
          },
          'pages': [
            {
              'emoji': '🐰🛡️',
              'text':
                  'බනී පැටියා ඉගෙන ගත්තා තමන්ගේ ශරීරය තමන්ටම පමණක් අයිති රහස් කොටසක් කියලා.'
            },
            {
              'emoji': '🤫🚫',
              'text':
                  'කවුරුන් හෝ තමන් අකමැති විදිහට ස්පර්ශ කරලා "මේක කාටවත් කියන්න එපා රහසක්" කිව්වොත් බය වෙන්න එපා.'
            },
            {
              'emoji': '🗣️👩',
              'text':
                  'බනී පැටියා තමන්ට අකමැති ස්පර්ශයක් දැනුණු වහාම අම්මාට ඒ රහස පැවසුවා.'
            },
            {
              'emoji': '❤️✨',
              'text':
                  'අම්මා කිව්වා, "බනී ඔයා කළේ හරිම දේ, කිසිම නරක රහසක් හිතේ හංගන් ඉන්න එපා" කියලා බනීව ආරක්ෂා කළා.'
            },
            {
              'emoji': '❓',
              'text':
                  'අපේ සිරුරේ පිහිනුම් ඇඳුමෙන් වැසෙන රහස් කොටස් ස්පර්ශ කිරීමට අයිතිය ඇත්තේ කාටද?',
              'choices': [
                {
                  'text':
                      'අපිටම පමණක් වන අතර අවශ්‍යතාවයකදී මව්පියන්ට/වෛද්‍යවරයාට පමණි 🛡️',
                  'imagePath': 'assets/images/animals_and_behaviors/cub_safe_shield.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! අපේ ශරීරය අපිටම පමණක් අයිති රහස් ප්‍රදේශයකි.'
                },
                {
                  'text': 'අප හඳුනන ඕනෑම කෙනෙකුට 🤝',
                  'imagePath': 'assets/images/animals_and_behaviors/cub_shaking_hands.png',
                  'isCorrect': false,
                  'feedback':
                      'අපොයි නැහැ! කිසිම කෙනෙකුට අපේ අවසරයකින් තොරව අපේ රහස් ප්‍රදේශ ස්පර්ශ කිරීමට අයිතියක් නැත.'
                }
              ]
            }
          ]
        },
      ),
    ],
  ),

  // Module 10: Mosquito Detective
  HealthModule(
    id: 'mosquito_detective',
    title: 'Mosquito Detective',
    sinhalaTitle: 'මදුරු මාරකයා',
    icon: '🦟',
    description:
        'මදුරුවන් බෝවන ස්ථාන හඳුනාගෙන ඒවා පිරිසිදු කරන හැටි ඉගෙන ගනිමු.',
    activities: [
      HealthActivity(
        id: 'mosquito_detective_storybook',
        title: 'කතන්දරය: මදුරු දඩයම් කුරුල්ලා 🐦',
        description: 'වත්තේ මදුරුවන් බෝවන ස්ථාන පිරිසිදු කිරීම පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, වත්තේ වතුර පිරෙන බඳුන් ඉවත් කර ඩෙංගු මදුරුවන් පලවා හැරීමට උදව් කළ කුරුළු පැටියාගේ කතාව අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Mosquito Hunting Bird 🐦',
            'voicePrompt': 'Sweetheart, shall we listen to the story of the bird who helped chase away dengue mosquitoes by clearing water containers in the garden?',
            'pages': [
              {
                'text': 'The little bird was flying over the trees in the garden and singing happily.'
              },
              {
                'text': 'Because it was the rainy season, empty coconut shells and tires in the garden filled with water, and mosquitoes started breeding.'
              },
              {
                'text': 'The little bird worked with friends to empty all the water-filled coconut shells and clean the garden.'
              },
              {
                'text': 'Now mosquitoes don\'t breed in the garden, and the little bird stays healthy and safe.'
              },
              {
                'text': 'What should we do to completely prevent dengue mosquitoes from breeding in our garden?',
                'choices': [
                  {
                    'text': 'Leave water-filled shells and tires as they are 🦟',
                    'feedback': 'No, mosquitoes lay eggs in stagnant water and spread diseases like dengue.'
                  },
                  {
                    'text': 'Remove water containers and keep the garden clean and dry 🧹',
                    'feedback': 'Excellent! Removing water-storing items prevents mosquitoes from breeding.'
                  }
                ]
              }
            ]
          },
          'tamil': {
            'title': 'கதை: கொசுக்களை ஒழித்த பறவை 🐦',
            'voicePrompt': 'தங்கம், தோட்டத்தில் தேங்கியிருந்த தண்ணீரை அகற்றி டெங்கு கொசுக்களை விரட்ட உதவிய பறவைக் குட்டியின் கதையைக் கேட்போமா?',
            'pages': [
              {
                'text': 'சின்ன பறவைக் குட்டி தோட்டத்தில் மரங்களுக்கு மேலே பறந்து மகிழ்ச்சியாகப் பாடியது.'
              },
              {
                'text': 'மழைக்காலம் என்பதால் தோட்டத்தில் இருந்த வெற்று சிரட்டைகள் மற்றும் டயர்களில் தண்ணீர் தேங்கி கொசுக்கள் பெருகத் தொடங்கின.'
              },
              {
                'text': 'பறவைக் குட்டி நண்பர்களுடன் சேர்ந்து தண்ணீர் தேங்கிய சிரட்டைகளைக் கவிழ்த்து, தோட்டத்தைச் சுத்தம் செய்தது.'
              },
              {
                'text': 'இப்போது தோட்டத்தில் கொசுக்கள் பெருகுவதில்லை. பறவைக் குட்டி ஆரோக்கியமாக இருக்கிறது.'
              },
              {
                'text': 'தோட்டத்தில் டெங்கு கொசுக்கள் பெருகுவதைத் தடுக்க நாம் என்ன செய்ய வேண்டும்?',
                'choices': [
                  {
                    'text': 'தண்ணீர் தேங்கிய சிரட்டைகள் மற்றும் டயர்களை அப்படியே வைப்பது 🦟',
                    'feedback': 'இல்லை, தேங்கிய தண்ணீரில் கொசுக்கள் முட்டையிட்டு டெங்கு போன்ற நோய்களைப் பரப்பும்.'
                  },
                  {
                    'text': 'தண்ணீர் தேங்கும் பொருட்களை அகற்றி தோட்டத்தைச் சுத்தமாகவும் உலர்வாகவும் வைப்பது 🧹',
                    'feedback': 'அருமை! தண்ணீர் தேங்கும் பொருட்களை அகற்றுவதன் மூலம் கொசுக்கள் பெருகுவதைத் தடுக்கலாம்.'
                  }
                ]
              }
            ]
          },
          'pages': [
            {
              'emoji': '🐦🏡',
              'text':
                  'කුරුලු පැටියා වත්තේ ගස් උඩ පියාඹමින් සතුටින් සින්දු කිව්වා.'
            },
            {
              'emoji': '🦟⛈️',
              'text':
                  'වහින කාලේ නිසා වත්තේ තිබුණු හිස් බඳුන් සහ ටයර්වල වතුර පිරිලා මදුරුවන් බෝවෙන්න ගත්තා.'
            },
            {
              'emoji': '🧹🐦',
              'text':
                  'කුරුලු පැටියා යාළුවෝ එක්ක එකතු වෙලා වතුර පිරුණු පොල්කටු හලලා, වත්ත පිරිසිදු කළා.'
            },
            {
              'emoji': '🏡✨',
              'text':
                  'දැන් වත්තේ මදුරුවෝ බෝවෙන්නේ නැහැ. කුරුලු පැටියාට කිසිම ලෙඩක් හැදෙන්නේ නැහැ.'
            },
            {
              'emoji': '❓',
              'text':
                  'වත්තේ ඩෙංගු මදුරුවන් බෝවීම සම්පූර්ණයෙන්ම වළක්වන්න අපි කරන්න ඕනේ මොකක්ද?',
              'choices': [
                {
                  'text': 'වතුර පිරුණු පොල්කටු සහ ටයර් ඒ ආකාරයෙන්ම තබනවා 🦟',
                  'imagePath': 'assets/images/items_and_objects/item_stagnant_water.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ, ඒ වතුරේ මදුරුවන් බිත්තර දමා ඩෙංගු වැනි රෝග බෝවිය හැකියි.'
                },
                {
                  'text':
                      'වතුර පිරෙන බඳුන් ඉවත් කර වත්ත නිතරම වියලිව පිරිසිදුව තබනවා 🧹',
                  'imagePath': 'assets/images/items_and_objects/item_clean_garden.png',
                  'isCorrect': true,
                  'feedback':
                      'නියමයි! වතුර එකතු වන දේවල් ඉවත් කිරීමෙන් මදුරුවන් බෝවීම වැළැක්විය හැකියි.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'mosquito_detective_flowerpot_storybook',
        title: 'කතන්දරය: මල් පෝච්චිවල වතුර සහ කූඹි පැටියා 🐜',
        description:
            'නිවස තුළ වතුර එකතු වන ස්ථාන පිරිසිදු කිරීම පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, මල් පෝච්චි යට පිඟන්වල වතුර හලලා මදුරුවන් බෝවීම වැළැක්වූ කූඹි පැටියාගේ කතාව අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Flowerpot Water and Little Ant 🐜',
            'voicePrompt': 'Sweetheart, shall we listen to the story of the little ant who prevented mosquitoes by throwing away water from flowerpot trays?',
            'pages': [
              {
                'text': 'The little ant was playing and walking along the beautiful flowerpots in the living room.'
              },
              {
                'text': 'The ant noticed that water had accumulated in the tray under the flowerpot for many days.'
              },
              {
                'text': 'In that stagnant water, dengue mosquitoes had laid eggs and larvae had started to form.'
              },
              {
                'text': 'The ant showed it to his mother and cleaned it by emptying the water. Now the home is safe from mosquitoes!'
              },
              {
                'text': 'What should we do if we see water collected in indoor flowerpot trays or containers?',
                'choices': [
                  {
                    'text': 'Immediately empty the water and keep it dry and clean 🧹',
                    'feedback': 'Excellent! Regularly cleaning indoor water-holding spots completely prevents mosquitoes.'
                  },
                  {
                    'text': 'Leave them as they are 💧',
                    'feedback': 'No, mosquitoes can breed inside the house and cause dengue fever.'
                  }
                ]
              }
            ]
          },
          'tamil': {
            'title': 'கதை: பூந்தொட்டி தண்ணீரும் எறும்பு குட்டியும் 🐜',
            'voicePrompt': 'தங்கம், பூந்தொட்டியின் கீழ் தட்டில் தேங்கிய தண்ணீரை அகற்றி கொசுக்கள் பெருகுவதைத் தடுத்த எறும்பு குட்டியின் கதையைக் கேட்போமா?',
            'pages': [
              {
                'text': 'சின்ன எறும்பு குட்டி வரவேற்பறையில் இருந்த அழகான பூந்தொட்டிகளில் ஏறி விளையாடியது.'
              },
              {
                'text': 'பூந்தொட்டியின் கீழ் இருந்த தட்டில் பல நாட்களாகத் தண்ணீர் தேங்கியிருப்பதை எறும்பு குட்டி பார்த்தது.'
              },
              {
                'text': 'தேங்கியிருந்த அந்தத் தண்ணீரில் டெங்கு கொசுக்கள் முட்டையிட்டுப் புழுக்கள் உருவாகத் தொடங்கியிருந்தன.'
              },
              {
                'text': 'எறும்பு குட்டி அதை அம்மாவிடம் காட்டி, தட்டில் இருந்த தண்ணீரை ஊற்றிச் சுத்தம் செய்தது. இப்போது வீடு பாதுகாப்பாக உள்ளது!'
              },
              {
                'text': 'வீட்டிற்குள் இருக்கும் பூந்தொட்டிகள் அல்லது பாத்திரங்களில் தண்ணீர் தேங்கியிருப்பதை கண்டால் நாம் என்ன செய்ய வேண்டும்?',
                'choices': [
                  {
                    'text': 'உடனடியாக அந்தத் தண்ணீரை அகற்றி உலர்வாகச் சுத்தம் செய்வது 🧹',
                    'feedback': 'அருமை! வீட்டிற்குள் தண்ணீர் தேங்கும் இடங்களை அடிக்கடி சுத்தம் செய்வதன் மூலம் கொசுக்கள் பெருகுவதைத் தடுக்கலாம்.'
                  },
                  {
                    'text': 'அப்படியே விட்டுவிடுவது 💧',
                    'feedback': 'இல்லை, வீட்டிற்குள்ளேயே கொசுக்கள் பெருகி டெங்கு காய்ச்சல் வரக்கூடும்.'
                  }
                ]
              }
            ]
          },
          'pages': [
            {
              'emoji': '🐜🏡',
              'text':
                  'චූටි කූඹි පැටියා සාලයේ තිබුණු ලස්සන මල් පෝච්චි දිගේ ඇවිද යමින් සෙල්ලම් කළා.'
            },
            {
              'emoji': '🪴💧',
              'text':
                  'මල් පෝච්චිය යට තියෙන පිඟානේ දින ගණනාවක් වතුර එකතු වෙලා තියෙනවා කූඹි පැටියා දැක්කා.'
            },
            {
              'emoji': '🦟⚠️',
              'text':
                  'ඒ එකතු වුණු වතුරේ ඩෙංගු මදුරුවන් බිත්තර දමා පණුවන් හැදෙන්න පටන් අරන් තිබුණා.'
            },
            {
              'emoji': '🧹✨',
              'text':
                  'කූඹි පැටියා අම්මාට පෙන්වලා ඒ පිඟානේ වතුර හලලා පිරිසිදු කළා. දැන් ගෙදර මදුරුවන්ගෙන් ආරක්ෂිතයි!'
            },
            {
              'emoji': '❓',
              'text':
                  'නිවස ඇතුලත ඇති මල් පෝච්චිවල හෝ බඳුන්වල වතුර එකතු වී තිබෙනු දුටුවහොත් කළ යුත්තේ කුමක්ද?',
              'choices': [
                {
                  'text': 'වහාම ඒ වතුර ඉවත් කර වියලිව පිරිසිදුව තැබීම 🧹',
                  'imagePath': 'assets/images/items_and_objects/item_clean_flowerpot.png',
                  'isCorrect': true,
                  'feedback':
                      'නියමයි! නිවස තුළ වතුර රැඳෙන ස්ථාන නිතර පිරිසිදු කිරීමෙන් මදුරුවන් බෝවීම සම්පූර්ණයෙන්ම වැළැක්විය හැක.'
                },
                {
                  'text': 'ඒවා එලෙසම තිබෙන්නට හැරීම 💧',
                  'imagePath': 'assets/images/items_and_objects/item_dirty_flowerpot.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ, නිවස තුළම මදුරුවන් බෝවී ඩෙංගු උණ වැළඳීමට ඉඩ ඇත.'
                }
              ]
            }
          ]
        },
      ),
    ],
  ),

  // Module 11: Road Safety
  HealthModule(
    id: 'road_safety',
    title: 'Road Safety',
    sinhalaTitle: 'පාරේ ආරක්ෂාව',
    icon: '🚦',
    description: 'පාරේ ආරක්ෂිතව ගමන් කරන සහ පාර මාරු වන ක්‍රම ඉගෙන ගනිමු.',
    activities: [
      HealthActivity(
        id: 'road_safety_zebra_storybook',
        title: 'කතන්දරය: කහ ඉරි පාර සහ පැන්ඩා පැටියා 🐼',
        description: 'කහ ඉරි උඩින් පමණක් පාර මාරු වීම පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, අනතුරක් නැතිව කහ ඉරි උඩින් පාර පැනපු පැන්ඩා පැටියාගේ කතන්දරය අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Zebra Crossing and Panda Cub 🐼',
            'voicePrompt': 'Sweetheart, shall we listen to the story of the panda cub who crossed the road safely on the zebra crossing?',
            'pages': [
              {
                'text': 'Little panda cub went to the city with his mother in the afternoon to buy tasty buns.'
              },
              {
                'text': 'Seeing the shop on the other side of the road, the panda cub let go of his mother\'s hand and tried to cross the road.'
              },
              {
                'text': 'Mother held panda and said, "Son, you must only cross the busy road on the zebra crossing."'
              },
              {
                'text': 'Both went to the zebra crossing, and crossed safely after the vehicles stopped. Now the panda cub is eating buns happily.'
              },
              {
                'text': 'What should we use to cross the road safely without any danger?',
                'choices': [
                  {
                    'text': 'Run across the middle of the road when vehicles are coming 🏃',
                    'feedback': 'No sweetheart, running across the middle of the road when vehicles are coming is very dangerous.'
                  },
                  {
                    'text': 'Cross only on the zebra crossing 🦓',
                    'feedback': 'Exactly right! You must always cross the road only on the zebra crossing.'
                  }
                ]
              }
            ]
          },
          'tamil': {
            'title': 'கதை: கறுப்பு வெள்ளை கோடுகளும் பாண்டா குட்டியும் 🐼',
            'voicePrompt': 'தங்கம், ஆபத்து இல்லாமல் கறுப்பு வெள்ளை கோடுகள் மூலம் பாதையைக் கடந்த பாண்டா குட்டியின் கதையைக் கேட்போமா?',
            'pages': [
              {
                'text': 'சின்ன பாண்டா குட்டி தன் அம்மாவுடன் மாலையில் நகரத்திற்கு சுவையான பன்கள் வாங்கச் சென்றது.'
              },
              {
                'text': 'பாதையின் மறுபுறத்தில் கடை இருப்பதைப் பார்த்து, பாண்டா குட்டி அம்மாவின் கையை விட்டுவிட்டு பாதையைக் கடக்க முயன்றது.'
              },
              {
                'text': 'அம்மா பாண்டாவைத் தடுத்து, "மகனே, வாகனங்கள் வேகமாகச் செல்லும் பாதையில் நாம் கறுப்பு வெள்ளை கோடுகள் (வரிக்குதிரை கடவை) வழியாக மட்டுமே கடக்க வேண்டும்" என்று கூறினார்.'
              },
              {
                'text': 'இருவரும் கறுப்பு வெள்ளை கோடுகளுக்குச் சென்று, வாகனங்கள் நின்ற பிறகு பாதுகாப்பாகப் பாதையைக் கடந்தனர். இப்போது பாண்டா குட்டி மகிழ்ச்சியுடன் பன் சாப்பிடுகிறது.'
              },
              {
                'text': 'ஆபத்து இல்லாமல் பாதுகாப்பாகப் பாதையைக் கடக்க நாம் எதைப் பயன்படுத்த வேண்டும்?',
                'choices': [
                  {
                    'text': 'வாகனங்கள் வரும்போது பாதையின் நடுவே ஓடுவது 🏃',
                    'feedback': 'இல்லை தங்கம், வாகனங்கள் வரும்போது பாதையின் நடுவே ஓடுவது மிகவும் ஆபத்தானது.'
                  },
                  {
                    'text': 'கறுப்பு வெள்ளை கோடுகள் வழியாக மட்டுமே பாதையைக் கடப்பது 🦓',
                    'feedback': 'சரியாகச் சொன்னாய்! எப்போதும் கறுப்பு வெள்ளை கோடுகள் வழியாக மட்டுமே பாதையைக் கடக்க வேண்டும்.'
                  }
                ]
              }
            ]
          },
          'pages': [
            {
              'emoji': '🐼🏙️',
              'text':
                  'චූටි පැන්ඩා පැටියා අම්මාත් එක්ක හවස් වරුවේ නගරයට ගියේ රසවත් බනිස් ගන්නයි.'
            },
            {
              'emoji': '🐼🚦',
              'text':
                  'පාරෙන් එහා පැත්තේ කඩේ තියෙනවා දැකලා පැන්ඩා පැටියා අම්මාගේ අත හැරලා පාර පනින්න හැදුවා.'
            },
            {
              'emoji': '🐼⛔',
              'text':
                  'අම්මා පැන්ඩාව අල්ලාගෙන කිව්වා, "පුතේ, වාහන වේගයෙන් යන පාරෙන් පනින්න ඕනේ කහ ඉරි උඩින් විතරයි" කියලා.'
            },
            {
              'emoji': '🐼🦓',
              'text':
                  'දෙන්නාම කහ ඉරි ගාවට ගිහින්, වාහන නතර වුණාට පස්සේ ආරක්ෂිතව පාර පැන්නා. දැන් පැන්ඩා පැටියා සතුටින් බනිස් කනවා.'
            },
            {
              'emoji': '❓',
              'text':
                  'අපි පාරේ අනතුරක් නැතිව ආරක්ෂිතව පාර මාරු වෙන්න භාවිතා කළ යුත්තේ කුමක්ද?',
              'choices': [
                {
                  'text': 'වාහන එනකොට පාර මැදින් දුවනවා 🏃',
                  'imagePath': 'assets/images/animals_and_behaviors/panda_running_road.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ පැටියෝ, වාහන එනකොට පාර මැදින් දිවීම ඉතා භයානකයි.'
                },
                {
                  'text': 'කහ ඉරි උඩින් පමණක් පාර මාරු වෙනවා 🦓',
                  'imagePath': 'assets/images/animals_and_behaviors/panda_zebra_crossing.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! හැමවිටම කහ ඉරි උඩින් පමණක් පාර මාරු විය යුතුය.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'road_safety_lights_storybook',
        title: 'කතන්දරය: රතු එළිය සහ හාවා පැටියා 🐰',
        description: 'මාර්ග සංඥා ආලෝක වර්ණ පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, නගරයේ පාර පනින්න සංඥා එළි වැටෙනකන් ඉවසගෙන හිටපු හාවා පැටියාගේ කතාව අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Red Light and Bunny Cub 🐰',
            'voicePrompt': 'Sweetheart, shall we listen to the story of the bunny cub who waited for the traffic lights to turn green before crossing?',
            'pages': [
              {
                'text': 'Little bunny cub was walking in the city with his father.'
              },
              {
                'text': 'When they tried to cross the road, a red light turned on on a tall pole by the side of the road.'
              },
              {
                'text': 'Father said, "Son, when the red light is on for pedestrians we must stop, and we should only go when the green light is on."'
              },
              {
                'text': 'Bunny cub waited patiently for the green light, and then crossed the road safely holding his father\'s hand.'
              },
              {
                'text': 'What is the correct color that should light up on the signal tower for pedestrians to cross the road?',
                'choices': [
                  {
                    'text': 'Green signal for pedestrians 🟢',
                    'feedback': 'Excellent! After the green light turns on, you should cross safely looking both sides.'
                  },
                  {
                    'text': 'Red signal for pedestrians 🔴',
                    'feedback': 'No sweetheart, you should never cross the road when the red light is on.'
                  }
                ]
              }
            ]
          },
          'tamil': {
            'title': 'கதை: சிவப்பு விளக்கும் முயல் குட்டியும் 🐰',
            'voicePrompt': 'தங்கம், நகரத்தில் பாதையைக் கடக்க சமிஞ்ஞை விளக்குகள் ஒளிரும் வரை பொறுமையாக இருந்த முயல் குட்டியின் கதையைக் கேட்போமா?',
            'pages': [
              {
                'text': 'சின்ன முயல் குட்டி தன் தந்தையுடன் நகரத்தில் நடந்து சென்று கொண்டிருந்தது.'
              },
              {
                'text': 'பாதையைக் கடக்க முயன்றபோது, பாதையோரத்தில் இருந்த பெரிய கம்பத்தில் சிவப்பு விளக்கு எரிந்தது.'
              },
              {
                'text': 'தந்தை கூறினார், "மகனே, பாதசாரிகளுக்குச் சிவப்பு விளக்கு எரியும்போது நாம் நிற்க வேண்டும், பச்சை விளக்கு எரியும்போது மட்டுமே செல்ல வேண்டும்" என்று.'
              },
              {
                'text': 'முயல் குட்டி பச்சை விளக்கு எரியும் வரை பொறுமையாகக் காத்திருந்து, தந்தையின் கையைப் பிடித்துக்கொண்டு பாதுகாப்பாகப் பாதையைக் கடந்தது.'
              },
              {
                'text': 'பாதசாரிகள் பாதையைக் கடக்க சமிஞ்ஞை விளக்கில் எரிய வேண்டிய சரியான நிறம் எது?',
                'choices': [
                  {
                    'text': 'பாதசாரிகளுக்குப் பச்சை விளக்கு எளிர்வது 🟢',
                    'feedback': 'அருமை! பச்சை விளக்கு எரிந்ததும் இருபுறமும் பார்த்துப் பாதுகாப்பாகக் கடக்க வேண்டும்.'
                  },
                  {
                    'text': 'பாதசாரிகளுக்குச் சிவப்பு விளக்கு ஒளிர்வது 🔴',
                    'feedback': 'இல்லை தங்கம், சிவப்பு விளக்கு எரியும்போது ஒருபோதும் பாதையைக் கடக்கக் கூடாது.'
                  }
                ]
              }
            ]
          },
          'pages': [
            {
              'emoji': '🐰🚶',
              'text':
                  'චූටි හාවා පැටියා තාත්තාත් එක්ක නගරයේ පයින් ඇවිදගෙන යමින් හිටියා.'
            },
            {
              'emoji': '🚦🐰',
              'text':
                  'පාර හරහා පනින්න හදද්දී පාර අයිනේ තිබුණු ලොකු කණුවක රතු පාට එළියක් දැල්වුණා.'
            },
            {
              'emoji': '🚦🚫',
              'text':
                  'තාත්තා කිව්වා, "පුතේ, පයින් යන අයට රතු එළිය වැටුණාම අපි නතර වෙන්න ඕනේ, කොළ එළිය වැටුණාමයි යන්න ඕනේ" කියලා.'
            },
            {
              'emoji': '🚦🚶',
              'text':
                  'හාවා පැටියා කොළ එළිය වැටෙනකන් ඉවසගෙන ඉඳලා, තාත්තාගේ අතින් අල්ලගෙන ආරක්ෂිතව පාර පැන්නා.'
            },
            {
              'emoji': '❓',
              'text':
                  'මඟීන්ට පාර පැනීම සඳහා සංඥා කුළුණේ දැල්විය යුතු නිවැරදි වර්ණය කුමක්ද?',
              'choices': [
                {
                  'text': 'පයින් යන අයට කොළ පැහැති සංඥාව වැටීම 🟢',
                  'imagePath': 'assets/images/animals_and_behaviors/rabbit_green_light.png',
                  'isCorrect': true,
                  'feedback':
                      'නියමයි! කොළ එළිය වැටුණු පසු ආරක්ෂිතව දෙපස බලා පාර පැනිය යුතුය.'
                },
                {
                  'text': 'පයින් යන අයට රතු පැහැති සංඥාව වැටීම 🔴',
                  'imagePath': 'assets/images/animals_and_behaviors/rabbit_red_light.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ පැටියෝ, රතු එළිය වැටී ඇති විට කිසිවිටක පාර පැනීම නොකළ යුතුය.'
                }
              ]
            }
          ]
        },
      )
    ],
  ),

  // Module 12: Fire Safety
  HealthModule(
    id: 'fire_safety',
    title: 'Fire Safety',
    sinhalaTitle: 'ගින්නෙන් ආරක්ෂාව',
    icon: '🔥',
    description: 'ගින්දර සහ උණුසුම් දේවලින් සිදුවන අනතුරු වළක්වා ගන්නා ක්‍රම.',
    activities: [
      HealthActivity(
        id: 'fire_safety_matches_storybook',
        title: 'කතන්දරය: ගිනිකූර සහ බළල් පැටියා 🐱',
        description:
            'ගිනිපෙට්ටි සහ ලයිටර් භාවිතයේ අනතුරුදායක බව පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, ගිනිකූරු එක්ක සෙල්ලම් කරන්න ගිහින් අනතුරක් කරගන්න හැදුව බළල් පැටියාගේ කතාව අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Matches and Kitten 🐱',
            'voicePrompt': 'Sweetheart, shall we hear the story of the kitten who tried to play with matches and almost had an accident?',
            'pages': [
              {
                'text': 'The little kitten was playing in the kitchen and saw a matchbox on the table.'
              },
              {
                'text': '"I can light a beautiful fire with this," the kitten thought and tried to strike a match.'
              },
              {
                'text': 'His mother ran over, took the match, and said, "Children should not touch matches; the whole house can catch fire!"'
              },
              {
                'text': 'The kitten understood that fire is dangerous, took his toy ball, and went to the living room.'
              },
              {
                'text': 'Is it suitable for young children to play with matches or lighters?',
                'choices': [
                  {
                    'text': 'Yes, playing with fire is fun 🔥',
                    'feedback': 'Oh no! Fire is very dangerous and can burn your skin.'
                  },
                  {
                    'text': 'No, fire is dangerous and we should never touch it 🚫',
                    'feedback': 'Exactly right! Children should never touch matchboxes or lighters.'
                  }
                ]
              }
            ]
          },
          'tamil': {
            'title': 'கதை: தீக்குச்சியும் பூனைக்குட்டியும் 🐱',
            'voicePrompt': 'தங்கம், தீக்குச்சிகளுடன் விளையாடப் போய் ஆபத்தில் மாட்டிக் கொள்ளவிருந்த பூனைக்குட்டியின் கதையைக் கேட்போமா?',
            'pages': [
              {
                'text': 'சின்ன பூனைக்குட்டி சமையலறையில் விளையாடும்போது மேசையில் இருந்த தீப்பெட்டியைக் கண்டது.'
              },
              {
                'text': '"இதனால் என்னால் அழகான நெருப்பை உண்டாக்க முடியும்" என்று நினைத்து பூனைக்குட்டி தீக்குச்சியை உரச முயன்றது.'
              },
              {
                'text': 'அம்மா ஓடிவந்து தீக்குச்சியை வாங்கி, "குழந்தைகள் தீப்பெட்டியைத் தொடக் கூடாது. வீடு முழுவதும் தீப்பற்றிக் கொள்ளலாம்!" என்றார்.'
              },
              {
                'text': 'நெருப்பு ஆபத்தானது என்பதைப் புரிந்துகொண்ட பூனைக்குட்டி, தன் விளையாட்டுப் பந்தை எடுத்துக்கொண்டு வரவேற்பறைக்குச் சென்றது.'
              },
              {
                'text': 'சிறு குழந்தைகளாகிய நாம் தீக்குச்சி அல்லது லைட்டர்களைப் பயன்படுத்தி விளையாடுவது சரியா?',
                'choices': [
                  {
                    'text': 'ஆம், நெருப்புடன் விளையாடுவது வேடிக்கையானது 🔥',
                    'feedback': 'ஐயோ வேண்டாம்! நெருப்பு மிகவும் ஆபத்தானது, உடல் பொங்கிவிடும்.'
                  },
                  {
                    'text': 'இல்லை, நெருப்பு ஆபத்தானது என்பதால் அதைத் தொடவே கூடாது 🚫',
                    'feedback': 'மிகவும் சரி! தீக்குச்சிகள் அல்லது லைட்டர்களைக் குழந்தைகள் தொடவே கூடாது.'
                  }
                ]
              }
            ]
          },
          'pages': [
            {
              'emoji': '🐱📦',
              'text':
                  'චූටි බළල් පැටියා කුස්සියේ සෙල්ලම් කරමින් ඉන්නකොට මේසය උඩ තිබුණු ගිනිකූරු පෙට්ටියක් දැක්කා.'
            },
            {
              'emoji': '🐱🔥',
              'text':
                  '"මේකෙන් ලස්සනට ගින්දර දල්වන්න පුළුවන්" කියලා බළල් පැටියා ගිනිකූරක් අරන් ගසන්න හැදුවා.'
            },
            {
              'emoji': '🐱🚫',
              'text':
                  'අම්මා දුවගෙන ඇවිත් ගිනිකූර අතින් අරන් කිව්වා, "ළමයි ගිනිකූරු අල්ලන්න හොඳ නැහැ, මුළු ගෙදරම ගිනි ගන්න පුළුවන්" කියලා.'
            },
            {
              'emoji': '🐱⚽',
              'text':
                  'බළල් පැටියා ගින්දර භයානකයි කියලා තේරුම් අරන්, එයාගේ සෙල්ලම් බෝලය අරන් සාලෙට ගියා.'
            },
            {
              'emoji': '❓',
              'text':
                  'කුඩා දරුවන් වන අප විසින් ගිනිකූරු හෝ ලයිටර භාවිත කර සෙල්ලම් කිරීම සුදුසුද?',
              'choices': [
                {
                  'text': 'ඔව්, ගින්දර සමඟ සෙල්ලම් කිරීම විනෝදජනකයි 🔥',
                  'imagePath': 'assets/images/animals_and_behaviors/cat_playing_fire.png',
                  'isCorrect': false,
                  'feedback':
                      'අපොයි නැහැ! ගින්දර ඉතා අනතුරුදායකයි, සිරුර පිච්චී යා හැක.'
                },
                {
                  'text':
                      'නැත, ගින්දර අනතුරුදායක බැවින් කිසිවිටක අත නොතැබිය යුතුය 🚫',
                  'imagePath': 'assets/images/animals_and_behaviors/cat_safe_fire.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! ගිනිකූරු හෝ ලයිටර ළමයින් ස්පර්ශ නොකළ යුතුය.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'fire_safety_hot_stove_storybook',
        title: 'කතන්දරය: රත් වූ ලිප සහ මී පැටියා 🐭',
        description: 'රත් වූ ලිප සහ උණුසුම් භාජන අසලින් ආරක්ෂා වීම.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, කුස්සියේ රත් වුණු ලිප ළඟට ගිය චූටි මී පැටියා බේරුණු කතාව අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Hot Stove and Little Mouse 🐭',
            'voicePrompt': 'Sweetheart, shall we hear the story of the mouse who was saved from the hot stove in the kitchen?',
            'pages': [
              {
                'text': 'The little mouse smelled the delicious soup his mother was making in the kitchen and ran there.'
              },
              {
                'text': 'He reached out to touch the hot soup pot warming on the stove.'
              },
              {
                'text': 'Mother screamed, "Little mouse, don\'t touch the hot stove or pots! You can burn your hand badly!"'
              },
              {
                'text': 'The mouse pulled his hand back. Mother gave him a cup of cooled soup on the table to drink.'
              },
              {
                'text': 'What should we do when we see a hot stove, kettle, or pot in the kitchen?',
                'choices': [
                  {
                    'text': 'Stay away and do not touch them 🚫',
                    'feedback': 'Correct! Touching hot appliances can cause severe burns.'
                  },
                  {
                    'text': 'Try to touch them to see if they are hot 🖐️',
                    'feedback': 'Oh no, you could get hurt! It can cause a severe burn.'
                  }
                ]
              }
            ]
          },
          'tamil': {
            'title': 'கதை: சூடான அடுப்பும் எலிக்குட்டியும் 🐭',
            'voicePrompt': 'தங்கம், சமையலறையில் சூடான அடுப்பின் அருகில் சென்ற எலிக்குட்டி தப்பிய கதையைக் கேட்போமா?',
            'pages': [
              {
                'text': 'சின்ன எலிக்குட்டி சமையலறையில் அம்மா தயாரித்த சுவையான சூப்பின் வாசனையை உணர்ந்து அங்கு ஓடி வந்தது.'
              },
              {
                'text': 'அடுப்பில் சூடேறிக் கொண்டிருந்த சூப் பாத்திரத்தைத் தொட்டுப் பார்க்க எலிக்குட்டி கையை நீட்டியது.'
              },
              {
                'text': 'அம்மா கத்தினார், "எலிக்குட்டியே, சூடான அடுப்பு அல்லது பாத்திரங்களைத் தொடாதே! கை வெந்துவிடும்!" என்று.'
              },
              {
                'text': 'எலிக்குட்டி கையைத் திரும்பப் பெற்றது. அம்மா மேசையில் இருந்த ஆறிய சூப் கிண்ணத்தை எலிக்குட்டிக்குக் குடிக்கக் கொடுத்தார்.'
              },
              {
                'text': 'சமையலறையில் சூடான அடுப்பு, கெட்டில் அல்லது பாத்திரத்தைக் காணும்போது நாம் என்ன செய்ய வேண்டும்?',
                'choices': [
                  {
                    'text': 'அவற்றைத் தொடாமல் தள்ளி நிற்பது 🚫',
                    'feedback': 'மிகவும் சரி! சூடான பொருட்களைத் தொடுவதால் கடுமையான காயங்கள் ஏற்படலாம்.'
                  },
                  {
                    'text': 'சூடாக இருக்கிறதா என்று தொட்டுப் பார்க்க முயல்வது 🖐️',
                    'feedback': 'ஐயோ ஆபத்து வரலாம்! கை கடுமையாக வெந்துவிடக்கூடும்.'
                  }
                ]
              }
            ]
          },
          'pages': [
            {
              'emoji': '🐭🍲',
              'text':
                  'චූටි මී පැටියා කුස්සියේ අම්මා රසවත් සුප් හදන සුවඳ දැනී එතැනට දිව ආවා.'
            },
            {
              'emoji': '🐭🔥',
              'text':
                  'ලිප උඩ රත් වෙමින් තිබුණු සුප් තාච්චිය අල්ලලා බලන්න මී පැටියා අත දිගු කළා.'
            },
            {
              'emoji': '🐭🚫',
              'text':
                  'අම්මා කෑගැසුවා, "මී පැටියෝ, රත් වූ ලිප හෝ තාච්චි අල්ලන්න එපා! අත තදින් පිච්චෙන්න පුළුවන්" කියලා.'
            },
            {
              'emoji': '🐭🍲',
              'text':
                  'මී පැටියා අත පස්සට ගත්තා. අම්මා මේසය උඩ නිවෙන්න තිබුණු සුප් කෝප්පය මී පැටියාට බොන්න දුන්නා.'
            },
            {
              'emoji': '❓',
              'text':
                  'මුළුතැන්ගෙයි ඇති රත් වූ ලිප, කේතලය හෝ තාච්චි වැනි දේ දුටු විට අප කළ යුත්තේ කුමක්ද?',
              'choices': [
                {
                  'text': 'ඒවා ස්පර්ශ නොකර ඈතින් සිටීම 🚫',
                  'imagePath': 'assets/images/animals_and_behaviors/mouse_safe_stove.png',
                  'isCorrect': true,
                  'feedback':
                      'නිවැරදියි! රත් වූ උපකරණ ස්පර්ශ කිරීමෙන් බරපතල තුවාල සිදුවිය හැක.'
                },
                {
                  'text':
                      'ඒවායේ රස්නය බැලීමට අතින් අල්ලා බැලීමට උත්සාහ කිරීම 🖐️',
                  'imagePath': 'assets/images/animals_and_behaviors/mouse_touching_stove.png',
                  'isCorrect': false,
                  'feedback':
                      'අපොයි අනතුරක් විය හැක! තදින් පිළිස්සීමට ලක්විය හැක.'
                }
              ]
            }
          ]
        },
      ),
    ],
  ),

  // Module 13: Active Body
  HealthModule(
    id: 'active_body',
    title: 'Active Body',
    sinhalaTitle: 'ක්‍රියාශීලී දිවිය',
    icon: '🏃',
    description: 'ශාරීරික ක්‍රියාකාරකම් සහ සෙල්ලම් කිරීමේ වැදගත්කම ඉගෙන ගනිමු.',
    activities: [
      HealthActivity(
        id: 'active_body_screen_time_storybook',
        title: 'කතන්දරය: දවස පුරා ටැබ් එක බලපු බනී 🐰',
        description: 'ජංගම දුරකථන සහ ටැබ් භාවිතය සීමා කිරීම පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, දවස පුරාම ෆෝන් එක බලලා ඔලුව රිදුණු බනී පැටියාගේ කතාව අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Bunny Who Watched Tab All Day 🐰',
            'voicePrompt': 'Sweetheart, shall we hear the story of the bunny whose head and eyes hurt from watching the phone all day?',
            'pages': [
              {
                'text': 'Little bunny got used to watching videos on the phone from morning till night.'
              },
              {
                'text': 'Because he kept watching the phone continuously without playing, his head and eyes started to hurt.'
              },
              {
                'text': 'Father came and said, "Son, don\'t watch the phone all the time. Go play in the yard."'
              },
              {
                'text': 'Bunny put the phone away and played in the yard. Now his eyes don\'t hurt, and he feels very healthy!'
              },
              {
                'text': 'How should we manage our daily phone or tablet use to be healthy children?',
                'choices': [
                  {
                    'text': 'Watch videos continuously all day 📱',
                    'feedback': 'No, watching continuously strains your eyesight and makes your brain tired.'
                  },
                  {
                    'text': 'Watch for a very short time and play outdoors 🏃',
                    'feedback': 'Exactly right! Limiting screen time and playing outdoors is very healthy.'
                  }
                ]
              }
            ]
          },
          'tamil': {
            'title': 'கதை: நாள் முழுவதும் டேப்லெட் பார்த்த முயல் 🐰',
            'voicePrompt': 'தங்கம், நாள் முழுவதும் போன் பார்த்துவிட்டு தலைவலி மற்றும் கண்வலி வந்த முயல் குட்டியின் கதையைக் கேட்போமா?',
            'pages': [
              {
                'text': 'சின்ன முயல் குட்டி காலையிலிருந்து இரவு வரை போனில் வீடியோ பார்க்கும் பழக்கத்தைக் கொண்டிருந்தது.'
              },
              {
                'text': 'விளையாடாமல் தொடர்ந்து போன் பார்த்ததால் முயல் குட்டிக்குத் தலையும் கண்களும் வலிக்கத் தொடங்கின.'
              },
              {
                'text': 'அப்பா வந்து கூறினார், "மகனே, எப்போதும் போன் பார்க்காமல் முற்றத்திற்குச் சென்று விளையாடு" என்று.'
              },
              {
                'text': 'முயல் குட்டி போனை வைத்துவிட்டு முற்றத்தில் விளையாடியது. இப்போது கண்வலி இல்லை, உடலும் புத்துணர்ச்சியாக உள்ளது!'
              },
              {
                'text': 'ஆரோக்கியமான குழந்தையாக இருக்க நாம் போன் அல்லது டேப்லெட்டை எவ்வாறு பயன்படுத்த வேண்டும்?',
                'choices': [
                  {
                    'text': 'நாள் முழுவதும் தொடர்ந்து வீடியோ பார்ப்பது 📱',
                    'feedback': 'இல்லை, தொடர்ந்து பார்ப்பதால் கண் பார்வை பாதிக்கப்பட்டு மூளை சோர்வடையும்.'
                  },
                  {
                    'text': 'மிகக் குறைந்த நேரம் மட்டும் பார்த்துவிட்டு வெளியில் விளையாடுவது 🏃',
                    'feedback': 'மிகவும் சரி! குறைந்த நேரம் மட்டும் பார்த்துவிட்டு வெளியில் விளையாடுவது ஆரோக்கியத்திற்கு நல்லது.'
                  }
                ]
              }
            ]
          },
          'pages': [
            {
              'emoji': '🐰📱',
              'text':
                  'චූටි බනී පැටියා උදේ ඉඳන් රෑ වෙනකන් ෆෝන් එකෙන් වීඩියෝ බලන්න පුරුදු වෙලා හිටියා.'
            },
            {
              'emoji': '🐰😢',
              'text':
                  'සෙල්ලම් කරන්නේ නැතුව එක දිගටම ෆෝන් එක බලපු නිසා බනීගේ ඔලුව සහ ඇස් රිදෙන්න ගත්තා.'
            },
            {
              'emoji': '🐰🌳',
              'text':
                  'තාත්තා ඇවිත් කිව්වා, "පුතේ, හැමතිස්සෙම ෆෝන් බලන්නේ නැතුව මිදුලට ගිහින් සෙල්ලම් කරන්න" කියලා.'
            },
            {
              'emoji': '🐰🏃',
              'text':
                  'බනී ෆෝන් එක තියලා මිදුලේ සෙල්ලම් කළා. දැන් එයාගේ ඇස් රිදෙන්නෙත් නැහැ, ඇඟටත් හරි සනීපයි.'
            },
            {
              'emoji': '❓',
              'text':
                  'නීරෝගී දරුවෙකු වීමට නම් අප දිනපතා ජංගම දුරකථන හෝ ටැබ් භාවිතය කළ යුත්තේ කෙසේද?',
              'choices': [
                {
                  'text': 'දවස පුරාම එක දිගටම වීඩියෝ බලනවා 📱',
                  'imagePath': 'assets/images/animals_and_behaviors/rabbit_glued_screen.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ, එක දිගටම බැලීමෙන් ඇස් පෙනීම සහ මොළය වෙහෙසට පත්වේ.'
                },
                {
                  'text':
                      'ඉතා කෙටි වෙලාවක් පමණක් බලා ඉතිරි කාලයේ සෙල්ලම් කරනවා 🏃',
                  'imagePath': 'assets/images/animals_and_behaviors/rabbit_playing_ball.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! සීමිත වෙලාවක් බලා එළිමහනේ ක්‍රීඩා කිරීම ඉතා ගුණදායකයි.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'active_body_outdoor_play_storybook',
        title: 'කතන්දරය: මිදුලේ සෙල්ලම් කළ සිංහ පැටියා 🦁',
        description: 'එළිමහන් ක්‍රීඩා මඟින් ශරීරය ශක්තිමත් වීම පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, එළිමහනේ දුව පැන සෙල්ලම් කරලා ශක්තිමත් වුණු සිංහ පැටියාගේ කතාව අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Lion Cub Who Played in the Yard 🦁',
            'voicePrompt': 'Sweetheart, shall we hear the story of the lion cub who became strong by running and playing outdoors?',
            'pages': [
              {
                'text': 'Every evening, the little lion cub gathered with friends in the yard to play.'
              },
              {
                'text': 'Because he ran, jumped, and played ball, the lion cub\'s body became very strong.'
              },
              {
                'text': 'The lion cub invited the little koala, who always stayed inside the house, to come and play.'
              },
              {
                'text': 'They both ran and played happily. Now the koala\'s laziness is gone, and he is very happy!'
              },
              {
                'text': 'What should we tell a friend who always stays inside watching the phone and feels lazy?',
                'choices': [
                  {
                    'text': 'Invite them to come outdoors in the evening and play together 🦁🥳',
                    'feedback': 'Exactly right! Getting them to play outdoors removes laziness and keeps them healthy.'
                  },
                  {
                    'text': 'Tell them to stay inside and play more games on the phone 📱',
                    'feedback': 'No sweetheart, that will make your friend even more tired and lazy.'
                  }
                ]
              }
            ]
          },
          'tamil': {
            'title': 'கதை: வெளியில் விளையாடிய சிங்கக் குட்டி 🦁',
            'voicePrompt': 'தங்கம், வெளியில் ஓடி விளையாடி உடலை ஆரோக்கியமாக்கிக் கொண்ட சிங்கக் குட்டியின் கதையைக் கேட்போமா?',
            'pages': [
              {
                'text': 'சின்ன சிங்கக் குட்டி ஒவ்வொரு நாளும் மாலையில் நண்பர்களுடன் சேர்ந்து தோட்டத்தில் விளையாடியது.'
              },
              {
                'text': 'ஓடி, சாடி, பந்து விளையாடியதால் சிங்கக் குட்டியின் உடல் மிகவும் வலிமையாகியது.'
              },
              {
                'text': 'எப்போதும் வீட்டிற்குள்ளேயே இருக்கும் கோலா குட்டியை விளையாட வருமாறு சிங்கக் குட்டி அழைத்தது.'
              },
              {
                'text': 'இருவரும் சேர்ந்து மகிழ்ச்சியாக ஓடினர். இப்போது கோலா குட்டியின் சோர்வு நீங்கி மகிழ்ச்சியாக இருக்கிறது.'
              },
              {
                'text': 'வீட்டிற்குள்ளேயே இருந்து போன் பார்த்துச் சோம்பேறியாக இருக்கும் நண்பனிடம் நாம் என்ன கூற வேண்டும்?',
                'choices': [
                  {
                    'text': 'மாலை வேளையில் வெளியில் வந்து சேர்ந்து விளையாடுமாறு அழைப்பது 🦁🥳',
                    'feedback': 'மிகவும் சரி! நண்பனின் சோர்வை நீக்கி ஆரோக்கியமாக வைக்க அவனை வெளியில் விளையாட அழைக்க வேண்டும்.'
                  },
                  {
                    'text': 'வீட்டிற்குள்ளேயே இருந்து இன்னும் அதிகமாக கேம்ஸ் விளையாடச் சொல்வது 📱',
                    'feedback': 'இல்லை தங்கம், அது நண்பனை மேலும் சோம்பேறியாகவும் நோய்வாய்ப்படவும் செய்யும்.'
                  }
                ]
              }
            ]
          },
          'pages': [
            {
              'emoji': '🦁⚽',
              'text':
                  'චූටි සිංහ පැටියා හැමදාම හවස් වෙද්දී යාළුවෝ එක්ක වත්තට එකතු වෙලා සෙල්ලම් කරනවා.'
            },
            {
              'emoji': '🦁💪',
              'text':
                  'දුවලා, පැනලා, බෝල සෙල්ලම් කරපු නිසා සිංහ පැටියාගේ ඇඟ හරිම ශක්තිමත් වුණා.'
            },
            {
              'emoji': '🦁🐨',
              'text':
                  'හැමදාම ගෙට වෙලා ඉන්න කෝලා පැටියාට සෙල්ලම් කරන්න එන්න කියලා සිංහ පැටියා ආරාධනා කළා.'
            },
            {
              'emoji': '🦁🥳',
              'text':
                  'දෙන්නත් එක්ක සතුටින් දිව්වා. දැන් කෝලා පැටියාගේ කම්මැලිකම නැතිවෙලා හරිම සතුටින් ඉන්නවා.'
            },
            {
              'emoji': '❓',
              'text':
                  'හැමදාම ගෙට වී ජංගම දුරකථනය බලමින් කම්මැලි වී සිටින යාළුවෙකුට අප පැවසිය යුත්තේ කුමක්ද?',
              'choices': [
                {
                  'text':
                      'සවස් වරුවේ එළිමහනට පැමිණ එකතු වී සෙල්ලම් කිරීමට පැවසීම 🦁🥳',
                  'imagePath': 'assets/images/animals_and_behaviors/lion_outdoor_play.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! යාළුවාගේ කම්මැලිකම නැති කර සනීපයෙන් තැබීමට එළිමහන් සෙල්ලම්වලට එක් කරගත යුතුය.'
                },
                {
                  'text': 'නිවස තුළම වී තව තවත් ගේම් සෙල්ලම් කිරීමට පැවසීම 📱',
                  'imagePath': 'assets/images/animals_and_behaviors/lion_lazy_couch.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ පැටියෝ, එය යාළුවා තවත් අසනීප හා කම්මැලි කිරීමට හේතු වේ.'
                }
              ]
            }
          ]
        },
      ),
    ],
  ),

  // Module 14: Good Sleep
  HealthModule(
    id: 'good_sleep',
    title: 'Good Sleep',
    sinhalaTitle: 'සුව නින්ද',
    icon: '💤',
    description: 'වේලාසනින් නිදාගැනීමේ සහ හොඳ නින්දක ඇති වැදගත්කම.',
    activities: [
      HealthActivity(
        id: 'good_sleep_early_storybook',
        title: 'කතන්දරය: රෑ වෙනකන් නිදි නැති බකමූණා 🦉',
        description: 'වේලාසනින් නින්දට යාමේ වැදගත්කම පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, රෑ පරක්කු වෙලා නිදාගෙන පහුවදා පාසලේදී නිදිමත වුණු බකමූණු පැටියාගේ කතාව අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Night Owl Cub 🦉',
            'voicePrompt': 'Sweetheart, shall we hear the story of the owl cub who stayed up late and felt sleepy at school the next day?',
            'pages': [
              {
                'text': 'The little owl cub used to watch TV until midnight and go to sleep very late.'
              },
              {
                'text': 'Because he slept late, he felt very lazy and tired when waking up for school.'
              },
              {
                'text': 'He was sleepy in class and could not remember anything the teacher said.'
              },
              {
                'text': 'Mother said, \'If you sleep early, you wake up happy and energetic.\' The owl cub started sleeping early.'
              },
              {
                'text': 'What should we do to keep our brain and body healthy?',
                'choices': [
                  {
                    'text': 'Stay up late watching screens 🦉',
                    'feedback': 'No, lack of sleep makes you tired and affects your memory.'
                  },
                  {
                    'text': 'Sleep early and get enough rest 💤',
                    'feedback': 'Exactly right! Sleeping early makes you wake up fresh and happy.'
                  }
                ]
              }
            ]
          },

          'tamil': {
          'title': 'கதை: இரவு வரை தூங்காத ஆந்தை குட்டி 🦉',
          'voicePrompt': 'தங்கம், இரவில் தாமதமாகத் தூங்கி மறுநாள் பள்ளியில் தூக்கக் கலக்கத்துடன் இருந்த ஆந்தை குட்டியின் கதையைக் கேட்போமா?',
          'pages': [
                    {
                              'text': 'சின்ன ஆந்தை குட்டி இரவு பன்னிரண்டு மணி வரை டிவி பார்த்துக் கொண்டு தூங்காமல் இருக்கும் வழக்கத்தைக் கொண்டிருந்தது.'
                    },
                    {
                              'text': 'தாமதமாகத் தூங்கியதால் மறுநாள் காலை பள்ளிக்கு எழும்போது ஆந்தைக்கு மிகவும் சோம்பலாக இருந்தது.'
                    },
                    {
                              'text': 'பள்ளியில் தூக்கக் கலக்கத்துடன் இருந்ததால் ஆந்தை குட்டிக்கு ஆசிரியர் கூறிய எதுவும் நினைவில் நிற்கவில்லை.'
                    },
                    {
                              'text': 'அம்மா, \'ஒவ்வொரு இரவும் சீக்கிரம் தூங்கினால் காலையில் மகிழ்ச்சியாக எழலாம்\' என்று கூறினார். ஆந்தை சீக்கிரம் தூங்கப் பழகியது.'
                    },
                    {
                              'text': 'நமது மூளையையும் உடலையும் ஆரோக்கியமாக வைத்திருக்க நாம் தினமும் என்ன செய்ய வேண்டும்?',
                              'choices': [
                                        {
                                                  'text': 'இரவு தாமதமாகும் வரை விழித்திருந்து தாமதமாகத் தூங்குவது 🦉',
                                                  'feedback': 'இல்லை, தூக்கமின்மையால் நினைவாற்றல் குறைந்து உடல் சோர்வடையும்.'
                                        },
                                        {
                                                  'text': 'இரவில் சீக்கிரம் தூங்கி போதுமான அளவு தூங்குவது 💤',
                                                  'feedback': 'முற்றிலும் சரி! சீக்கிரம் தூங்குவதால் மறுநாள் காலை மகிழ்ச்சியுடன் எழலாம்.'
                                        }
                              ]
                    }
          ]
          },

          'pages': [
            {
              'emoji': '🦉📺',
              'text':
                  'චූටි බකමූණු පැටියා රෑ දොළහ වෙනකන් ටීවී බලමින් නිදි නැතිව ඉන්න පුරුදු වෙලා හිටියා.'
            },
            {
              'emoji': '🦉😴',
              'text':
                  'පරක්කු වෙලා නිදාගත්ත නිසා පහුවදා උදේ පාසල් යන්න ඇහැරෙනකොට බකමූණාට තදින්ම කම්මැලිකමක් දැනුණා.'
            },
            {
              'emoji': '🦉🏫',
              'text':
                  'පාසලේදී නිදිමත නිසා ගුරුතුමිය කියපු කිසිම දෙයක් බකමූණු පැටියාට මතක හිටියේ නැහැ.'
            },
            {
              'emoji': '🦉💤',
              'text':
                  'අම්මා කිව්වා, "හැමදාම රෑට කලින් නිදාගත්තොත් උදේට සතුටින් ඇහැරෙන්න පුළුවන්" කියලා. බකමූණා කලින් නිදාගන්න පුරුදු වුණා.'
            },
            {
              'emoji': '❓',
              'text':
                  'අපේ මොළය සහ ශරීරය නීරෝගීව තබාගැනීමට අප දිනපතා කළ යුත්තේ කුමක්ද?',
              'choices': [
                {
                  'text': 'රෑ බෝවන තෙක් අවදි වී සිට පරක්කු වී නිදාගැනීම 🦉',
                  'imagePath': 'assets/images/animals_and_behaviors/owl_tired_sleepy.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ, නිදි වැරීම නිසා මතක ශක්තිය අඩුවී ඇඟ විඩාවට පත්වේ.'
                },
                {
                  'text':
                      'රාත්‍රී කාලයේ වේලාසනින් නින්දට ගොස් ප්‍රමාණවත් නින්දක් ලැබීම 💤',
                  'imagePath': 'assets/images/animals_and_behaviors/owl_sleeping_cozy.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! වේලාසනින් නිදාගැනීමෙන් පසුදින උදේ සතුටින් අවදි විය හැක.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'good_sleep_screens_storybook',
        title: 'කතන්දරය: මිහිරි හීන දකින වලස් පැටියා 🐻',
        description: 'නින්දට පෙර දුරකථන/ටැබ් භාවිතය නතර කිරීම පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, නින්දට කලින් ෆෝන් එක තියලා සුව නින්දක් ලබාගත්ත වලස් පැටියාගේ කතාව අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Bear Cub Having Sweet Dreams 🐻',
            'voicePrompt': 'Sweetheart, shall we hear the story of the bear cub who put the phone away before bed and got a good sleep?',
            'pages': [
              {
                'text': 'Every night before going to sleep, the little bear cub played games on the phone in bed.'
              },
              {
                'text': 'Because of the blue light from the phone, the bear cub couldn\'t sleep easily at night.'
              },
              {
                'text': 'Father said, "We must put phones and tablets away an hour before sleep," and kept them away.'
              },
              {
                'text': 'The bear cub closed his eyes peacefully. He had beautiful dreams and got a great sleep.'
              },
              {
                'text': 'What should we do before going to sleep at night to get a peaceful sleep?',
                'choices': [
                  {
                    'text': 'Stop using phones and tablets before sleeping 💤',
                    'feedback': 'Exactly right! Stopping screen time before sleep helps your brain rest.'
                  },
                  {
                    'text': 'Listen to music or play games in bed 📱',
                    'feedback': 'No, looking at screens before sleep disturbs your sleep cycle.'
                  }
                ]
              }
            ]
          },
          'tamil': {
            'title': 'கதை: இனிமையான கனவுகள் கண்ட கரடி குட்டி 🐻',
            'voicePrompt': 'தங்கம், தூங்குவதற்கு முன் போனை வைத்துவிட்டு நன்றாக உறங்கிய கரடி குட்டியின் கதையைக் கேட்போமா?',
            'pages': [
              {
                'text': 'சின்ன கரடி குட்டி ஒவ்வொரு நாளும் இரவு தூங்கச் செல்வதற்கு முன் கட்டிலில் இருந்து போனில் கேம்ஸ் விளையாடியது.'
              },
              {
                'text': 'போனின் நீல நிற ஒளியால் கரடி குட்டிக்கு இரவில் எளிதாகத் தூக்கம் வரவில்லை.'
              },
              {
                'text': 'அப்பா கூறினார், "தூங்குவதற்கு ஒரு மணி நேரத்திற்கு முன் போன் மற்றும் டேப்லெட்டுகளை ஒதுக்கி வைக்க வேண்டும்" என்று அவற்றை வாங்கி வைத்தார்.'
              },
              {
                'text': 'கரடி குட்டி நிம்மதியாகக் கண்களை மூடியது. அது அழகான கனவுகளைக் கண்டு நன்றாக உறங்கியது.'
              },
              {
                'text': 'இரவில் நல்ல உறக்கத்தைப் பெற தூங்குவதற்கு முன் நாம் என்ன செய்ய வேண்டும்?',
                'choices': [
                  {
                    'text': 'போன் மற்றும் டேப்லெட் பயன்பாட்டை நிறுத்திவிட்டுத் தூங்குவது 💤',
                    'feedback': 'மிகவும் சரி! தூங்குவதற்கு முன் திரைகளைப் பார்ப்பதை நிறுத்துவது மூளைக்கு ஓய்வைத் தரும்.'
                  },
                  {
                    'text': 'கட்டிலில் அமர்ந்து பாட்டு கேட்பது அல்லது விளையாடுவது 📱',
                    'feedback': 'இல்லை, தூங்குவதற்கு முன் திரைகளைப் பார்ப்பது தூக்கத்திற்கு இடையூறு விளைவிக்கும்.'
                  }
                ]
              }
            ]
          },
          'pages': [
            {
              'emoji': '🐻📱',
              'text':
                  'චූටි වලස් පැටියා හැමදාම රෑ නින්දට යන්න කලින් ඇඳ උඩ ඉඳන් ෆෝන් එකෙන් ගේම් ගැහුවා.'
            },
            {
              'emoji': '🐻👀',
              'text':
                  'ෆෝන් එකේ නිල් ආලෝකය නිසා වලස් පැටියාට රෑට ලෙහෙසියෙන් නින්ද ගියේ නැහැ.'
            },
            {
              'emoji': '🐻🚫',
              'text':
                  'තාත්තා කිව්වා, "නින්දට පැයකට කලින් ෆෝන් සහ ටැබ් පැත්තකින් තියන්න ඕනේ" කියලා ඒවා අරන් තැබුවා.'
            },
            {
              'emoji': '🐻💤',
              'text':
                  'වලස් පැටියා සන්සුන්ව ඇස් පියාගත්තා. එයාට ලස්සන හීන පෙනී සුව නින්දක් ලැබුණා.'
            },
            {
              'emoji': '❓',
              'text':
                  'සුව නින්දක් ලබාගැනීම සඳහා රාත්‍රී නින්දට පෙර අප කළ යුත්තේ කුමක්ද?',
              'choices': [
                {
                  'text': 'ජංගම දුරකථන සහ ටැබ් භාවිතය නතර කර නිදාගැනීම 💤',
                  'imagePath': 'assets/images/animals_and_behaviors/bear_sleeping_peacefully.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! නින්දට පෙර තිර (screens) භාවිතය නැවැත්වීමෙන් මොළයට විවේකයක් ලැබේ.'
                },
                {
                  'text': 'ඇඳ මත සිට සින්දු ඇසීම හෝ ක්‍රීඩා කිරීම 📱',
                  'imagePath': 'assets/images/animals_and_behaviors/bear_screen_bed.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ, නින්දට පෙර තිර දෙස බැලීමෙන් නින්දට බාධා ඇතිවේ.'
                }
              ]
            }
          ]
        },
      ),
    ],
  ),

  // Module 15: Hydration Hero
  HealthModule(
    id: 'hydration_hero',
    title: 'Hydration Hero',
    sinhalaTitle: 'නීරෝගී පැන්',
    icon: '💧',
    description: 'කෘත්‍රිම බීම වෙනුවට පිරිසිදු වතුර බීමේ වැදගත්කම ඉගෙන ගනිමු.',
    activities: [
      HealthActivity(
        id: 'hydration_hero_sodas_storybook',
        title: 'කතන්දරය: කෝලා බීම බීපු මුව පැටියා 🦌',
        description: 'පැණි බීම සීමා කිරීම සහ පිරිසිදු ජලය පානය කිරීම.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, තිබහට සෝඩා බීලා බඩ රිදුණු මුව පැටියා වතුර බොන්න පුරුදු වුණු හැටි අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Deer Cub Who Drank Sweet Drinks 🦌',
            'voicePrompt': 'Sweetheart, shall we hear how the deer cub whose stomach hurt from drinking soda learned to drink water?',
            'pages': [
              {
                'text': 'Every time the little deer cub felt thirsty after playing, he asked for sweet soda bottles.'
              },
              {
                'text': 'Because he drank a lot of sweet drinks, the deer cub got frequent stomachaches and felt very tired.'
              },
              {
                'text': 'Doctor Elephant uncle said, "Sweet drinks contain harmful sugar; the best thing for thirst is clean water."'
              },
              {
                'text': 'From that day on, whenever he was thirsty, the deer cub drank clean water. Now he is very active!'
              },
              {
                'text': 'What is the best drink for us when we feel tired and thirsty after playing?',
                'choices': [
                  {
                    'text': 'Artificial sweet drinks and sodas 🥤',
                    'feedback': 'No, the harmful chemicals and sugars in them are bad for your body.'
                  },
                  {
                    'text': 'Clean and healthy water 🥛',
                    'feedback': 'Excellent! Clean water keeps our body healthy and refreshed.'
                  }
                ]
              }
            ]
          },
          'tamil': {
            'title': 'கதை: இனிப்பு பானங்கள் குடித்த மான் குட்டி 🦌',
            'voicePrompt': 'தங்கம், தாகத்திற்கு சோடா குடித்து வயிற்று வலி வந்த மான் குட்டி, தண்ணீர் குடிக்கப் பழகிய கதையைக் கேட்போமா?',
            'pages': [
              {
                'text': 'சின்ன மான் குட்டி விளையாடிவிட்டு தாகமாக இருக்கும் போதெல்லாம் இனிப்பு பானங்களை குடிக்கக் கேட்டது.'
              },
              {
                'text': 'இனிப்பு பானங்களை அதிகமாகக் குடித்ததால் மான் குட்டிக்கு அடிக்கடி வயிற்று வலி ஏற்பட்டு உடல் சோர்வடைந்தது.'
              },
              {
                'text': 'யானை மருத்துவர் மாமா கூறினார், "இனிப்பு பானங்களில் உடலுக்குக் கேடான சர்க்கரை உள்ளது, தாகத்திற்குச் சிறந்த பொருள் சுத்தமான தண்ணீர்" என்று.'
              },
              {
                'text': 'அன்று முதல் தாகம் ஏற்படும் போதெல்லாம் மான் குட்டி சுத்தமான தண்ணீரைக் குடித்தது. இப்போது அது மிகவும் சுறுசுறுப்பாக உள்ளது!'
              },
              {
                'text': 'விளையாடிவிட்டுச் சோர்வடைந்து தாகமாக இருக்கும்போது நாம் குடிக்க வேண்டிய சிறந்த பானம் எது?',
                'choices': [
                  {
                    'text': 'செயற்கை இனிப்பு பானங்கள் மற்றும் சோடாக்கள் 🥤',
                    'feedback': 'இல்லை, அவற்றில் உள்ள இரசாயனங்கள் மற்றும் சர்க்கரை உடலுக்குக் கெடுதியானவை.'
                  },
                  {
                    'text': 'சுத்தமான மற்றும் ஆரோக்கியமான தண்ணீர் 🥛',
                    'feedback': 'அருமை! சுத்தமான தண்ணீர் உடலை ஆரோக்கியமாகவும் புத்துணர்ச்சியுடனும் வைத்திருக்கும்.'
                  }
                ]
              }
            ]
          },
          'pages': [
            {
              'emoji': '🦌🥤',
              'text':
                  'චූටි මුව පැටියා සෙල්ලම් කරලා ඇවිත් තිබහ වුණාම හැමවෙලේම පැණි බීම බෝතල් බොන්න ඉල්ලුවා.'
            },
            {
              'emoji': '🦌😢',
              'text':
                  'පැණි බීම ගොඩක් බීපු නිසා මුව පැටියාට නිතරම බඩ රිදෙන්න ගත්තා, ඇඟට මහන්සියක් දැනුණා.'
            },
            {
              'emoji': '🦌💧',
              'text':
                  'වෛද්‍ය අලි මාමා කිව්වා, "පැණි බීමවල අහිතකර සීනි තියෙනවා, තිබහට හොඳම දේ පිරිසිදු වතුර" කියලා.'
            },
            {
              'emoji': '🦌✨',
              'text':
                  'එදා ඉඳන් තිබහ හැදුණු හැමවෙලේම මුව පැටියා පිරිසිදු වතුර බීවා. දැන් එයා හරිම ක්‍රියාශීලීයි!'
            },
            {
              'emoji': '❓',
              'text':
                  'සෙල්ලම් කරලා මහන්සි වී තිබහ දැනුණු විට අප පානය කළ යුතු හොඳම පානය කුමක්ද?',
              'choices': [
                {
                  'text': 'කෘත්‍රිම පැණි බීම සහ සෝඩා වර්ග 🥤',
                  'imagePath': 'assets/images/animals_and_behaviors/deer_unhealthy_drink.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ, ඒවායේ අඩංගු අහිතකර රසායනික ද්‍රව්‍ය සිරුරට අහිතකරයි.'
                },
                {
                  'text': 'පිරිසිදු සහ නීරෝගී වතුර 🥛',
                  'imagePath': 'assets/images/animals_and_behaviors/deer_drinking_water.png',
                  'isCorrect': true,
                  'feedback':
                      'නියමයි! පිරිසිදු ජලය අපගේ ශරීරය නිරෝගීව හා ප්‍රබෝධමත්ව තබයි.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'hydration_hero_importance_storybook',
        title: 'කතන්දරය: කම්මැලි ඔටු පැටියා සහ වතුර වීදුරුව 🐪',
        description: 'දිනපතා සිරුරට අවශ්‍ය ප්‍රමාණයට ජලය පානය කිරීම.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, වතුර බොන්න අමතක කරලා ඇඟට පණ නැති වුණු ඔටු පැටියාගේ කතාව අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Lazy Camel and the Glass of Water 🐪',
            'voicePrompt': 'Sweetheart, shall we listen to the story of the camel cub who felt weak because he forgot to drink water?',
            'pages': [
              {
                'text': 'The little camel cub kept playing all day and forgot to drink water.'
              },
              {
                'text': 'Because he didn\'t drink water, the camel cub\'s lips became dry, and his body started hurting.'
              },
              {
                'text': 'Mother said, "When our body lacks water, we feel tired. We should drink at least 6 glasses of water a day."'
              },
              {
                'text': 'The camel cub immediately drank a glass of water. Now his lips are not dry, and he has got his energy back!'
              },
              {
                'text': 'How many glasses of water should we drink daily to keep our body healthy?',
                'choices': [
                  {
                    'text': 'About 6 to 8 glasses of water 🥛',
                    'feedback': 'Excellent! Drinking enough water is essential to keep the body refreshed and healthy.'
                  },
                  {
                    'text': 'Not drinking even a single glass of water 🚫',
                    'feedback': 'No, not drinking water makes the body dehydrated and sick.'
                  }
                ]
              }
            ]
          },
          'tamil': {
            'title': 'கதை: சோம்பேறி ஒட்டகக் குட்டியும் தண்ணீர் குவளையும் 🐪',
            'voicePrompt': 'தங்கம், தண்ணீர் குடிக்க மறந்து சோர்வடைந்த ஒட்டகக் குட்டியின் கதையைக் கேட்போமா?',
            'pages': [
              {
                'text': 'சின்ன ஒட்டகக் குட்டி நாள் முழுவதும் தண்ணீர் குடிக்க மறந்து விளையாடிக்கொண்டே இருந்தது.'
              },
              {
                'text': 'தண்ணீர் குடிக்காததால் ஒட்டகக் குட்டியின் உதடுகள் வறண்டு, உடல் வலிக்கத் தொடங்கியது.'
              },
              {
                'text': 'அம்மா கூறினார், "உடலில் தண்ணீர் குறையும் போது நமக்குச் சோர்வு ஏற்படும். ஒரு நாளைக்குக் குறைந்தபட்சம் 6 குவளை தண்ணீராவது குடிக்க வேண்டும்" என்று.'
              },
              {
                'text': 'ஒட்டகக் குட்டி உடனடியாக ஒரு குவளைத் தண்ணீரைக் குடித்தது. இப்போது அதன் உதடுகள் வறண்டு போகவில்லை, உடலும் புத்துணர்ச்சி பெற்றது!'
              },
              {
                'text': 'உடலை ஆரோக்கியமாக வைத்திருக்க ஒரு நாளைக்குக் குறைந்தபட்சம் எத்தனை குவளை தண்ணீர் குடிக்க வேண்டும்?',
                'choices': [
                  {
                    'text': '6 அல்லது 8 குவளைகள் 🥛',
                    'feedback': 'அருமை! உடலைச் சுறுசுறுப்பாக வைத்திருக்கத் தேவையான அளவு தண்ணீர் குடிப்பது அவசியம்.'
                  },
                  {
                    'text': 'ஒரு குவளை கூட குடிக்காமல் இருப்பது 🚫',
                    'feedback': 'இல்லை, தண்ணீர் குடிக்காமல் இருந்தால் உடல் வறண்டு நோய்கள் வரக்கூடும்.'
                  }
                ]
              }
            ]
          },
          'pages': [
            {
              'emoji': '🐪☀️',
              'text':
                  'චූටි ඔටු පැටියා දවස පුරාම වතුර බොන්න අමතක කරලා සෙල්ලම් කරමින් හිටියා.'
            },
            {
              'emoji': '🐪😢',
              'text':
                  'වතුර නොබීපු නිසා ඔටු පැටියාගේ තොල් වියලිලා, ඇඟ තදින්ම රිදෙන්න ගත්තා.'
            },
            {
              'emoji': '🐪🥛',
              'text':
                  'අම්මා කිව්වා, "අපේ ඇඟ ඇතුලේ වතුර අඩුවුණාම අපිට මහන්සි වෙනවා, දවසට වතුර වීදුරු 6ක්වත් බොන්න ඕනේ" කියලා.'
            },
            {
              'emoji': '🐪✨',
              'text':
                  'ඔටු පැටියා වහාම වතුර වීදුරුවක් බීවා. දැන් එයාගේ තොල් වියලි නැහැ, ඇඟට පණ ආවා.'
            },
            {
              'emoji': '❓',
              'text':
                  'අපේ ශරීරය නීරෝගීව තබාගැනීමට දිනකට අවම වශයෙන් වතුර වීදුරු කීයක්වත් පානය කළ යුතුද?',
              'choices': [
                {
                  'text': 'වතුර වීදුරු 6ක් හෝ 8ක් පමණ 🥛',
                  'imagePath': 'assets/images/animals_and_behaviors/camel_drinking_water.png',
                  'isCorrect': true,
                  'feedback':
                      'නියමයි! සිරුර ප්‍රබෝධමත්ව තබා ගැනීමට ප්‍රමාණවත් වතුර ප්‍රමාණයක් පානය කිරීම අත්‍යවශ්‍ය වේ.'
                },
                {
                  'text': 'එක වතුර වීදුරුවක්වත් නොබී සිටීම 🚫',
                  'imagePath': 'assets/images/animals_and_behaviors/camel_dehydrated.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ, වතුර නොබී සිටීමෙන් සිරුර වියලි වී ලෙඩ රෝග සාදයි.'
                }
              ]
            }
          ]
        },
      ),
    ],
  ),

  // Module 16: Animal Safety
  HealthModule(
    id: 'animal_safety',
    title: 'Animal Safety',
    sinhalaTitle: 'සත්ව ආරක්ෂාව',
    icon: '🐕',
    description: 'සුරතල් සතුන් සහ මඟතොට සතුන් සමඟ ආරක්ෂිතව කටයුතු කරන ක්‍රම.',
    activities: [
      HealthActivity(
        id: 'animal_safety_dogs_storybook',
        title: 'කතන්දරය: බල්ලන් කුපිත නොකළ ලේන් පැටියා 🐿️',
        description: 'මඟතොට සිටින බල්ලන්ට ගල් නොගැසීම පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, පාරේ ඉන්න බල්ලෙක් කුපිත කරන්න ගිහින් බේරුණු ලේන් පැටියාගේ කතාව අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Squirrel Who Didn\'t Tease Dogs 🐿️',
            'voicePrompt': 'Sweetheart, shall we hear the story of the squirrel who learned not to tease street dogs?',
            'pages': [
              {
                'text': 'The little squirrel saw an unknown, untied dog on the street and tried to throw a stone at it.'
              },
              {
                'text': 'The dog got angry, barked loudly, and chased after the squirrel to bite him.'
              },
              {
                'text': 'Father picked up the squirrel and saved him, saying, "Son, we should not throw stones at street animals and tease them."'
              },
              {
                'text': 'The squirrel learned to love animals. The dog calmly walked away.'
              },
              {
                'text': 'What should we avoid doing when we see dogs on the street?',
                'choices': [
                  {
                    'text': 'Throwing stones or teasing them with sticks 🐕',
                    'feedback': 'Oh no! The dog can get angry and bite you, which is very dangerous.'
                  },
                  {
                    'text': 'Walking past quietly from a distance without disturbing them 🚶',
                    'feedback': 'Exactly right! Passing quietly without provoking animals is the safest way.'
                  }
                ]
              }
            ]
          },
          'tamil': {
            'title': 'கதை: நாய்களைத் தொந்தரவு செய்யாத அணில் 🐿️',
            'voicePrompt': 'தங்கம், தெருவில் இருந்த நாயை வம்புக்கு இழுக்கப் போய் தப்பிய அணில் குட்டியின் கதையைக் கேட்போமா?',
            'pages': [
              {
                'text': 'சின்ன அணில் குட்டி தெருவில் கட்டப்படாமல் நின்ற ஒரு நாய் மீது கல்லை எறிய முயன்றது.'
              },
              {
                'text': 'நாய் கோபமடைந்து அணில் குட்டியைக் கடிக்க உரக்கக் குரைத்துக்கொண்டு பின்னால் ஓடிவந்தது.'
              },
              {
                'text': 'அப்பா அணில் குட்டியைத் தூக்கி காப்பாற்றி, "மகனே, தெருவில் இருக்கும் விலங்குகள் மீது கல்லெறிந்து அவற்றை வம்புக்கு இழுக்கக் கூடாது" என்றார்.'
              },
              {
                'text': 'அணில் குட்டி விலங்குகளிடம் அன்பு செலுத்தக் கற்றுக்கொண்டது. நாய் அமைதியாக அங்கிருந்து சென்றது.'
              },
              {
                'text': 'தெருவில் இருக்கும் நாய்களைக் காணும்போது நாம் செய்யக் கூடாதது எது?',
                'choices': [
                  {
                    'text': 'கல் எறிவது அல்லது குச்சியால் குத்தி கோபமூட்டுவது 🐕',
                    'feedback': 'ஐயோ வேண்டாம்! நாய் கோபமடைந்து கடிக்கக்கூடும், அது மிகவும் ஆபத்தானது.'
                  },
                  {
                    'text': 'அவற்றுக்குத் தொந்தரவு தராமல் தள்ளி அமைதியாக நடப்பது 🚶',
                    'feedback': 'மிகவும் சரி! விலங்குகளைக் கோபமூட்டாமல் நம் வழியே செல்வதே பாதுகாப்பான முறை.'
                  }
                ]
              }
            ]
          },
          'pages': [
            {
              'emoji': '🐿️🐕',
              'text':
                  'චූටි ලේන් පැටියා පාරේ බැඳලා නැති නන්නාදුනන බල්ලෙක් ඉන්නවා දැකලා ගලක් අරන් ගහන්න හැදුවා.'
            },
            {
              'emoji': '🐕🐿️',
              'text':
                  'බල්ලා කේන්ති ගිහින් ලේන් පැටියා පසුපස හපා කන්න වේගයෙන් බුරමින් දුවගෙන ආවා.'
            },
            {
              'emoji': '🐿️🚫',
              'text':
                  'තාත්තා ලේන් පැටියාව වඩාගෙන බේරගෙන කිව්වා, "පුතේ, පාරේ ඉන්න සත්තුන්ට ගල් ගහලා කුපිත කරන්න හොඳ නැහැ" කියලා.'
            },
            {
              'emoji': '🐿️🐕',
              'text':
                  'ලේන් පැටියා සත්තුන්ට ආදරය කරන්න ඉගෙන ගත්තා. බල්ලා සන්සුන්ව එතැනින් යන්න ගියා.'
            },
            {
              'emoji': '❓',
              'text':
                  'මඟ තොටේදී පාරේ සිටින සුනඛයන් (බල්ලන්) දුටු විට අප නොකළ යුත්තේ කුමක්ද?',
              'choices': [
                {
                  'text': 'උන්ට ගල් ගැසීම හෝ කූරු වලින් ඇන කුපිත කිරීම 🐕',
                  'imagePath': 'assets/images/animals_and_behaviors/squirrel_teasing_dog.png',
                  'isCorrect': false,
                  'feedback':
                      'අපොයි එපා! බල්ලා කෝප වී සපා කෑමට ඉඩ ඇති අතර එය අනතුරුදායකයි.'
                },
                {
                  'text': 'උන්ට කරදර නොකර ඈතින් නිහඬව ගමන් කිරීම 🚶',
                  'imagePath': 'assets/images/animals_and_behaviors/squirrel_safe_dog.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! සතුන් කුපිත නොකර අපගේ ගමන යාම ආරක්ෂිතම ක්‍රමයයි.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'animal_safety_cats_storybook',
        title: 'කතන්දරය: වල් බළලෙක් අල්ලන්න ගිය කිටී 🐱',
        description: 'නන්නාදුනන සතුන් ස්පර්ශ නොකිරීම පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, පාරේ ඉන්න වල් බළලෙක් වඩාගන්න ගිහින් නියපොතු පාර කන්න හැදුව කිටීගේ කතාව අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Kitty and the Wild Cat 🐱',
            'voicePrompt': 'Sweetheart, shall we hear the story of Kitty who tried to carry a stray cat and almost got scratched?',
            'pages': [
              {
                'text': 'Little Kitty saw a dirty stray cat on the side of the road and tried to carry it.'
              },
              {
                'text': 'The stray cat got scared, growled, and reached out with its claws to scratch Kitty.'
              },
              {
                'text': 'Sister pulled Kitty back and said, "Unknown animals can carry diseases; do not touch them unnecessarily."'
              },
              {
                'text': 'Kitty washed her hands and played with her pet dog at home. Now she is safe.'
              },
              {
                'text': 'What should we do when we see unknown or stray animals?',
                'choices': [
                  {
                    'text': 'Try to touch and carry them 🐈',
                    'feedback': 'No sweetheart, stray animals might scratch, bite or spread diseases.'
                  },
                  {
                    'text': 'Avoid touching them and stay away 🚫',
                    'feedback': 'Exactly right! Avoid touching unknown animals for your safety.'
                  }
                ]
              }
            ]
          },
          'tamil': {
            'title': 'கதை: காட்டுப் பூனையைத் தொட முயன்ற கிட்டி 🐱',
            'voicePrompt': 'தங்கம், தெருவில் இருந்த காட்டுப் பூனையைத் தூக்கப் போய் நகக்கடி வாங்கவிருந்த கிட்டியின் கதையைக் கேட்போமா?',
            'pages': [
              {
                'text': 'சின்ன பூனைக்குட்டி (கிட்டி) தெருவோரத்தில் இருந்த அழுக்கான காட்டுப் பூனையைப் பார்த்து அதைத் தூக்க முயன்றது.'
              },
              {
                'text': 'காட்டுப் பூனை பயந்து, உறுமி, கிட்டியின் கையைச் கீற நகங்களை நீட்டியது.'
              },
              {
                'text': 'அக்கா கிட்டியைப் பின்னால் இழுத்து, "தெரியாத விலங்குகள் நோய்களைப் பரப்பலாம், தேவையின்றி அவற்றைத் தொடாதே" என்றார்.'
              },
              {
                'text': 'கிட்டி கைகளைக் கழுவிவிட்டு வீட்டில் இருக்கும் செல்ல நாயுடன் விளையாடியது. இப்போது அவள் பாதுகாப்பாக இருக்கிறாள்!'
              },
              {
                'text': 'தெரியாத அல்லது காட்டு விலங்குகளைக் காணும்போது நாம் என்ன செய்ய வேண்டும்?',
                'choices': [
                  {
                    'text': 'அவற்றைத் தொட்டுத் தூக்க முயல்வது 🐈',
                    'feedback': 'இல்லை தங்கம், காட்டு விலங்குகள் கீறலாம், கடிக்கலாம் அல்லது நோய்களைப் பரப்பலாம்.'
                  },
                  {
                    'text': 'அவற்றைத் தொடாமல் தள்ளி இருப்பது 🚫',
                    'feedback': 'மிகவும் சரி! நமது பாதுகாப்பிற்காகத் தெரியாத விலங்குகளைத் தொடக் கூடாது.'
                  }
                ]
              }
            ]
          },
          'pages': [
            {
              'emoji': '🐱🐈',
              'text':
                  'චූටි පූස් පැටියා (කිටී) පාර අයිනේ හිටපු අපිරිසිදු වල් බළලෙක් දැකලා වඩාගන්න හැදුවා.'
            },
            {
              'emoji': '🐈😿',
              'text':
                  'වල් බළලා බය වෙලා කිටීගේ අත සූරන්න නියපොතු digu කරලා ගොරවන්න ගත්තා.'
            },
            {
              'emoji': '🐱🚫',
              'text':
                  'අක්කා කිටීව පස්සට ඇදලා කිව්වා, "නන්නාදුනන සත්තු අපිට ලෙඩ බෝ කරන්න පුළුවන්, අනවශ්‍ය ලෙස අල්ලන්න එපා" කියලා.'
            },
            {
              'emoji': '🐱🐕',
              'text':
                  'කිටී අත හෝදගෙන ගෙදර සුරතල් බල්ලා එක්ක සෙල්ලම් කළා. දැන් එයා ආරක්ෂිතයි.'
            },
            {
              'emoji': '❓',
              'text':
                  'නන්නාදුනන හෝ වල් සතුන් අපව සපා කෑමට හෝ සූරා දැමීමට උත්සාහ කරන්නේ ඇයි?',
              'choices': [
                {
                  'text':
                      'ඔවුන් අප දැක බිය වී තමන්ව ආරක්ෂා කර ගැනීමට උත්සාහ කරන නිසා 🚫',
                  'imagePath': 'assets/images/items_and_objects/item_friendly_cat.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! සතුන් බිය වූ විට ප්‍රහාර එල්ල කරන බැවින් ඔවුන්ට කරදර නොකර ඈතින් සිටිය යුතුය.'
                },
                {
                  'text': 'ඔවුන් අප සමඟ සෙල්ලම් කිරීමට ආදරයෙන් පැමිණෙන නිසා 🐈',
                  'imagePath': 'assets/images/items_and_objects/item_angry_wild_cat.png',
                  'isCorrect': false,
                  'feedback':
                      'අපොයි නැහැ, නන්නාදුනන සතුන් බිය වී අපට හානි කළ හැකි බැවින් ළඟට නොයා යුතුය.'
                }
              ]
            }
          ]
        },
      ),
    ],
  ),

  // Module 17: Eye Care
  HealthModule(
    id: 'eye_care',
    title: 'Eye Care',
    sinhalaTitle: 'නෙත් සුරකිමු',
    icon: '👁️',
    description: 'ඇස් පෙනීම සුරක්ෂිත කරගන්නා සහ ඇස් ආරක්ෂා කරන ක්‍රම.',
    activities: [
      HealthActivity(
        id: 'eye_care_rubbing_storybook',
        title: 'කතන්දරය: අපිරිසිදු දෑතින් ඇස් පිස දැමූ වඳුරා 🐒',
        description: 'කුණු දෑත්වලින් ඇස් ඇතිල්ලීමෙන් වැළකීම.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, මඩ ගෑවුණු අත්වලින් ඇස් අතුල්ලා ලෙඩ වුණු වඳුරු පැටියාගේ කතාව අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Deer Cub Rubbing His Eyes 🦌',
            'voicePrompt': 'Sweetheart, shall we hear the story of the deer cub who rubbed his eyes with dirty hands and got a red eye?',
            'pages': [
              {
                'text': 'The little deer cub was playing in the dust and got dirt in his eyes.'
              },
              {
                'text': 'Without washing his hands, he rubbed his eyes hard with his dirty fingers.'
              },
              {
                'text': 'His eyes became red and started hurting. Mother washed his eyes with clean water.'
              },
              {
                'text': 'Doctor said, "Never rub your eyes with dirty hands. It spreads germs and hurts them."'
              },
              {
                'text': 'What should we do when dust gets in our eyes or they itch?',
                'choices': [
                  {
                    'text': 'Rub hard with our hands 🚫',
                    'feedback': 'No! Rubbing damages the eyes and spreads germs.'
                  },
                  {
                    'text': 'Wash eyes gently with clean water 💧',
                    'feedback': 'Exactly right! Washing gently with clean water cleans dust safely.'
                  }
                ]
              }
            ]
          },
          'tamil': {
            'title': 'கதை: கண்ணைத் தேய்த்த மான் குட்டி 🦌',
            'voicePrompt': 'தங்கம், அழுக்கு கைகளால் கண்களைத் தேய்த்து கண் சிவந்து போன மான் குட்டியின் கதையைக் கேட்போமா?',
            'pages': [
              {
                'text': 'சின்ன மான் குட்டி தூசியில் விளையாடும்போது அதன் கண்ணில் தூசு விழுந்தது.'
              },
              {
                'text': 'கைகளைக் கழுவாமல், தன் அழுக்கு விரல்களால் கண்களைப் பலமாகத் தேய்த்தது.'
              },
              {
                'text': 'அதன் கண்கள் சிவந்து வலிக்கத் தொடங்கின. அம்மா சுத்தமான தண்ணீரால் கண்களைக் கழுவினார்.'
              },
              {
                'text': 'மருத்துவர் கூறினார், "அழுக்கு கைகளால் கண்களைத் தேய்க்கக் கூடாது. அது கிருமிகளைப் பரப்பி கண்களைப் பாதிக்கும்" என்று.'
              },
              {
                'text': 'கண்ணில் தூசு விழுந்தால் அல்லது அரிப்பு ஏற்பட்டால் நாம் என்ன செய்ய வேண்டும்?',
                'choices': [
                  {
                    'text': 'கைகளால் பலமாகத் தேய்ப்பது 🚫',
                    'feedback': 'இல்லை! தேய்ப்பதால் கண் பாதிக்கப்பட்டு கிருமிகள் பரவக்கூடும்.'
                  },
                  {
                    'text': 'சுத்தமான நீரால் மெதுவாகக் கழுவுவது 💧',
                    'feedback': 'மிகவும் சரி! சுத்தமான நீரால் மெதுவாகக் கழுவுவது தூசியை அகற்றும்.'
                  }
                ]
              }
            ]
          },
          'pages': [
            {
              'emoji': '🐒🪵',
              'text':
                  'චූටි වඳුරු පැටියා වත්තේ පස් සෙල්ලම් කරලා අත් දෙකේම කුණු ගෑවිලා තිබුණා.'
            },
            {
              'emoji': '🐒😢',
              'text':
                  'එකපාරටම ඇහේ යමක් ගෑවුණා කියලා වඳුරු පැටියා අපිරිසිදු දෑතින් ඇස තදින් පිස දැම්මා.'
            },
            {
              'emoji': '🐒👀',
              'text':
                  'අපිරිසිදු අත්වල තිබුණු විෂබීජ නිසා වඳුරු පැටියාගේ ඇස රතු වෙලා තදින් රිදෙන්න ගත්තා.'
            },
            {
              'emoji': '🐒✨',
              'text':
                  'අම්මා වතුරෙන් ඇස සෝදලා බෙහෙත් දැම්මා. එදා ඉඳන් කුණු අත්වලින් ඇස් අල්ලන්නේ නැහැ කියලා වඳුරා පොරොන්දු වුණා.'
            },
            {
              'emoji': '❓',
              'text':
                  'අපේ ඇස්වලට කුණු හෝ දූවිලි ගිය විට අප කිසිවිටක නොකළ යුත්තේ කුමක්ද?',
              'choices': [
                {
                  'text': 'අපිරිසිදු දෑත්වලින් ඇස් තදින් ඇතිල්ලීම 🚫',
                  'imagePath': 'assets/images/animals_and_behaviors/monkey_rubbing_eyes.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ, ඇස් ඇතිල්ලීමෙන් විෂබීජ ඇතුළු වී පෙනීම හානි විය හැක.'
                },
                {
                  'text': 'පිරිසිදු සීතල වතුරෙන් ඇස සෝදා දෙමාපියන්ට පැවසීම 💦',
                  'imagePath': 'assets/images/animals_and_behaviors/monkey_washing_eyes.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! වතුරෙන් සෝදා වහාම දෙමාපියන්ගේ සහය ලබාගත යුතුය.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'eye_care_light_storybook',
        title: 'කතන්දරය: අඳුරේ පොත් කියවූ පූස් පැටියා 🐱',
        description: 'ප්‍රමාණවත් ආලෝකයක් යටතේ පොත් කියවීම.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, අඳුරේ පොත් කියවන්න ගිහින් ඇස් රිදුණු පූස් පැටියාගේ කතාව අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Owl Uncle and Bright Light 🦉',
            'voicePrompt': 'Sweetheart, shall we listen to Owl uncle\'s story about keeping eyes safe in bright light?',
            'pages': [
              {
                'text': 'The little owl loved reading books but read under very dim light.'
              },
              {
                'text': 'Sometimes, he also looked directly at the bright sun and mobile screens.'
              },
              {
                'text': 'His eyes got tired and started tearing. Owl uncle said, "Dim light and looking directly at very bright light damage eyes."'
              },
              {
                'text': 'From that day, the little owl read books under proper light and wore sunglasses in bright sun.'
              },
              {
                'text': 'What is the correct way to read and protect our eyes from bright light?',
                'choices': [
                  {
                    'text': 'Read books in proper light and avoid looking directly at the sun 💡🌞',
                    'feedback': 'Exactly right! Proper light keeps your eyes healthy and strain-free.'
                  },
                  {
                    'text': 'Read in the dark and look directly at bright light 🚫',
                    'feedback': 'No! Doing this can weaken your eyesight.'
                  }
                ]
              }
            ]
          },
          'tamil': {
            'title': 'கதை: ஆந்தை மாமாவும் பிரகாசமான வெளிச்சமும் 🦉',
            'voicePrompt': 'தங்கம், பிரகாசமான வெளிச்சத்தில் கண்களைப் பாதுகாப்பது குறித்து ஆந்தை மாமா கூறிய கதையைக் கேட்போமா?',
            'pages': [
              {
                'text': 'சின்ன ஆந்தைக்குப் புத்தகங்கள் படிப்பது மிகவும் பிடிக்கும், ஆனால் இருட்டான வெளிச்சத்தில் படித்தது.'
              },
              {
                'text': 'சில நேரங்களில், அது பிரகாசமான சூரியனையும் மொபைல் திரைகளையும் நேரடியாகப் பார்த்தது.'
              },
              {
                'text': 'அதன் கண்கள் சோர்வடைந்து தண்ணீர் வரத் தொடங்கின. ஆந்தை மாமா கூறினார், "போதிய வெளிச்சமின்மையும், பிரகாசமான ஒளியை நேரடியாகப் பார்ப்பதும் கண்களைப் பாதிக்கும்" என்று.'
              },
              {
                'text': 'அன்று முதல், சின்ன ஆந்தை சரியான வெளிச்சத்தில் படித்தது, சூரிய ஒளியில் கூலிங் கிளாஸ் அணிந்தது.'
              },
              {
                'text': 'புத்தகங்கள் படிப்பதற்கும் கண்களைப் பாதுகாப்பதற்கும் சரியான வழி எது?',
                'choices': [
                  {
                    'text': 'சரியான வெளிச்சத்தில் படிப்பது, சூரியனை நேரடியாகப் பார்க்காமல் இருப்பது 💡🌞',
                    'feedback': 'மிகவும் சரி! சரியான வெளிச்சம் கண்களை ஆரோக்கியமாக வைத்திருக்கும்.'
                  },
                  {
                    'text': 'இருட்டில் படிப்பது மற்றும் பிரகாசமான வெளிச்சத்தை நேரடியாகப் பார்ப்பது 🚫',
                    'feedback': 'இல்லை! அப்படிச் செய்வதால் கண் பார்வை பலவீனமடையக்கூடும்.'
                  }
                ]
              }
            ]
          },
          'pages': [
            {
              'emoji': '🐱📖',
              'text':
                  'චූටි පූස් පැටියා රෑ වෙලා කාමරයේ ලයිට් එක දාන්නේ නැතුව අඳුරේම පොතක් කියවන්න හැදුවා.'
            },
            {
              'emoji': '🐱😢',
              'text':
                  'අඳුරේ පොත බලන්න ඇස් වෙහෙසපු නිසා පූස් පැටියාගේ ඇස්වලින් කඳුළු වැක්කෙරෙන්න ගත්තා.'
            },
            {
              'emoji': '🐱💡',
              'text':
                  'තාත්තා ඇවිත් කාමරයේ ලයිට් එක දාලා කිව්වා, "අඳුරේ පොත් කියෙව්වොත් ඇස් පෙනීම දුර්වල වෙනවා" කියලා.'
            },
            {
              'emoji': '🐱📖',
              'text':
                  'පූස් පැටියා හොඳ එළියක් යට සන්තෝසෙන් පොත කියෙව්වා. දැන් එයාගේ ඇස් රිදෙන්නේ නැහැ.'
            },
            {
              'emoji': '❓',
              'text':
                  'අපේ ඇස් පෙනීම සුරක්ෂිත කරගැනීම සඳහා පොත් කියවිය යුත්තේ කෙසේද?',
              'choices': [
                {
                  'text': 'ප්‍රමාණවත් ආලෝකයක් ඇති ස්ථානයක පමණක් කියවීම 💡',
                  'imagePath': 'assets/images/animals_and_behaviors/cat_reading_lamp.png',
                  'isCorrect': true,
                  'feedback':
                      'නියමයි! හොඳ ආලෝකයක් ඇති තැනක කියවීමෙන් ඇස් ආරක්ෂා වේ.'
                },
                {
                  'text': 'රූපවාහිනිය ළඟටම වී හෝ අඳුරේ පොත් කියවීම 📺',
                  'imagePath': 'assets/images/animals_and_behaviors/cat_watching_tv.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ, එයින් ඇස්වලට දැඩි තෙරපුමක් සහ හානියක් සිදුවේ.'
                }
              ]
            }
          ]
        },
      ),
    ],
  ),

  // Module 18: Nail Care
  HealthModule(
    id: 'nail_care',
    title: 'Nail Care',
    sinhalaTitle: 'පිරිසිදු නියපොතු',
    icon: '💅',
    description: 'නියපොතු කපා පිරිසිදුව තබාගැනීම සහ හොඳ පුරුදු.',
    activities: [
      HealthActivity(
        id: 'nail_care_cutting_storybook',
        title: 'කතන්දරය: දිගු නියපොතු වල සඟවුණු විෂබීජ 🦠',
        description: 'සතිපතා නියපොතු කැපීමේ වැදගත්කම.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, දිගු නියපොතු නිසා කෑම කද්දී විෂබීජ බඩට ගිය කුරුළු පැටියාගේ කතාව අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Monkey Cub and Long Nails 🐒',
            'voicePrompt': 'Sweetheart, shall we hear the story of the monkey cub who got sick because of long, dirty nails?',
            'pages': [
              {
                'text': 'The little monkey had long nails and loved playing in the mud.'
              },
              {
                'text': 'Black dirt and germs got collected inside his long nails.'
              },
              {
                'text': 'He ate fruits using his hands without cutting his nails. The germs went into his stomach.'
              },
              {
                'text': 'He got a stomachache. Mother cut his nails short and clean. He promised to keep them cut!'
              },
              {
                'text': 'Why should we cut our nails short and keep them clean?',
                'choices': [
                  {
                    'text': 'So that germs do not collect inside them and make us sick 🧼',
                    'feedback': 'Exactly right! Short, clean nails prevent germs from entering our food.'
                  },
                  {
                    'text': 'So that we can scratch ourselves 🚫',
                    'feedback': 'No! Long nails collect dirt and cause diseases.'
                  }
                ]
              }
            ]
          },
          'tamil': {
            'title': 'கதை: நீண்ட நகங்களும் குரங்கு குட்டியும் 🐒',
            'voicePrompt': 'தங்கம், நீண்ட அழுக்கு நகங்களால் நோய்வாய்ப்பட்ட குரங்கு குட்டியின் கதையைக் கேட்போமா?',
            'pages': [
              {
                'text': 'சின்ன குரங்கு குட்டி நீண்ட நகங்களை வைத்திருந்ததுடன், மண்ணில் விளையாடவும் விரும்பியது.'
              },
              {
                'text': 'அதன் நீண்ட நகங்களுக்குள் கருமையான அழுக்குகளும் கிருமிகளும் சேர்ந்திருந்தன.'
              },
              {
                'text': 'நகங்களை வெட்டாமல் கைகளால் பழங்களைச் சாப்பிட்டது. கிருமிகள் அதன் வயிற்றுக்குள் சென்றன.'
              },
              {
                'text': 'அதற்கு வயிற்று வலி ஏற்பட்டது. அம்மா நகங்களை வெட்டிச் சுத்தப்படுத்தினார். நகங்களை எப்போதும் வெட்டி வைப்பதாக அது உறுதியளித்தது!'
              },
              {
                'text': 'நாம் ஏன் நகங்களை வெட்டிச் சுத்தமாக வைத்திருக்க வேண்டும்?',
                'choices': [
                  {
                    'text': 'நகங்களுக்குள் கிருமிகள் சேர்ந்து நோய் வராமல் தடுக்க 🧼',
                    'feedback': 'மிகவும் சரி! குட்டையான சுத்தமான நகங்கள் கிருமிகள் உணவில் கலப்பதைத் தடுக்கும்.'
                  },
                  {
                    'text': 'உடம்பைச் கீறிக் கொள்வதற்கு 🚫',
                    'feedback': 'இல்லை! நீண்ட நகங்கள் அழுக்கைச் சேகரித்து நோய்களை உண்டாக்கும்.'
                  }
                ]
              }
            ]
          },
          'pages': [
            {
              'emoji': '🐦🌳',
              'text':
                  'චූටි කුරුළු පැටියාගේ නියපොතු සති ගණනාවකින් කපලා තිබුණේ නැහැ.'
            },
            {
              'emoji': '🐦🦠',
              'text':
                  'දිග නියපොතු අස්සේ මඩ සහ නොපෙනෙන කළු විෂබීජ ගොඩක් පිරිලා තිබුණා.'
            },
            {
              'emoji': '🐦✂️',
              'text':
                  'අම්මා නියපොතු කපනය අරන් කුරුළු පැටියාගේ නියපොතු ලස්සනට කපලා පිරිසිදු කළා.'
            },
            {
              'emoji': '🐦✨',
              'text':
                  'දැන් නියපොතු කොටයි, පිරිසිදුයි. කෑම කනකොට විෂබීජ බඩට යන්නේ නැහැ.'
            },
            {
              'emoji': '❓',
              'text':
                  'අපේ නියපොතු අතර විෂබීජ රැඳීම වැළැක්වීමට අප කළ යුත්තේ කුමක්ද?',
              'choices': [
                {
                  'text': 'නියපොතු නොකපා දිගටම වර්ධනය වීමට හැරීම 💅',
                  'imagePath': 'assets/images/item_dirty_nails.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ, දිගු නියපොතුවල රැඳෙන කුණු ආහාර සමඟ බඩට යා හැක.'
                },
                {
                  'text': 'සතිපතා නියපොතු කපා පිරිසිදුව තබාගැනීම ✂️',
                  'imagePath': 'assets/images/items_and_objects/item_clean_nails.png',
                  'isCorrect': true,
                  'feedback':
                      'නියමයි! නියපොතු කොටට කපා පිරිසිදුව තැබීම සෞඛ්‍යාරක්ෂිතයි.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'nail_care_biting_storybook',
        title: 'කතන්දරය: නියපොතු හපපු කම්මැලි පැන්ඩා 🐼',
        description: 'කටින් නියපොතු හැපීමේ නරක පුරුද්ද.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, නියපොතු හපලා බඩේ අමාරුවක් හැදුණු පැන්ඩා පැටියාගේ කතාව අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Squirrel Who Bit Her Nails 🐿️',
            'voicePrompt': 'Sweetheart, shall we hear the story of the squirrel who got hurt by biting her nails?',
            'pages': [
              {
                'text': 'The little squirrel had a bad habit of biting her nails when she was nervous.'
              },
              {
                'text': 'One day, she bit too deep, and her finger started bleeding and hurting.'
              },
              {
                'text': 'The doctor said, "Biting nails introduces germs into your mouth and damages your fingers."'
              },
              {
                'text': 'Mother put a nice sticker on her finger, and the squirrel stopped biting her nails.'
              },
              {
                'text': 'Is biting nails a good habit?',
                'choices': [
                  {
                    'text': 'No, it is a bad habit that spreads germs and hurts fingers 🚫',
                    'feedback': 'Exactly right! We should always use a nail clipper instead of biting.'
                  },
                  {
                    'text': 'Yes, it is an easy way to cut nails 😋',
                    'feedback': 'Oh no! Biting nails is unhygienic and dangerous.'
                  }
                ]
              }
            ]
          },
          'tamil': {
            'title': 'கதை: நகம் கடித்த அணில் குட்டி 🐿️',
            'voicePrompt': 'தங்கம், நகம் கடிக்கும் பழக்கத்தால் விரலில் காயம் பட்ட அணில் குட்டியின் கதையைக் கேட்போமா?',
            'pages': [
              {
                'text': 'சின்ன அணில் குட்டிக்குக் கவலையாக இருக்கும்போது நகம் கடிக்கும் கெட்ட பழக்கம் இருந்தது.'
              },
              {
                'text': 'ஒரு நாள், அது நகத்தை ஆழமாகக் கடித்ததால் விரலில் இரத்தம் வந்து வலிக்கத் தொடங்கியது.'
              },
              {
                'text': 'மருத்துவர் கூறினார், "நகம் கடிப்பதால் வாய்க்குள் கிருமிகள் சென்று விரல்களும் காயமடையும்" என்று.'
              },
              {
                'text': 'அம்மா விரலில் ஒரு அழகான ஸ்டிக்கரை ஒட்டினார், அணில் குட்டி நகம் கடிப்பதை நிறுத்தியது.'
              },
              {
                'text': 'நகம் கடிப்பது நல்ல பழக்கமா?',
                'choices': [
                  {
                    'text': 'இல்லை, அது கிருமிகளைப் பரப்பும் கெட்ட பழக்கம் 🚫',
                    'feedback': 'மிகவும் சரி! நகம் கடிக்காமல் நகவெட்டியால் மட்டுமே நகங்களை வெட்ட வேண்டும்.'
                  },
                  {
                    'text': 'ஆம், நகத்தை வெட்ட அது எளிதான வழி 😋',
                    'feedback': 'ஐயோ இல்லை! நகம் கடிப்பது அசுத்தமானது மற்றும் ஆபத்தானது.'
                  }
                ]
              }
            ]
          },
          'pages': [
            {
              'emoji': '🐼🎋',
              'text':
                  'චූටි පැන්ඩා පැටියා නිතරම කම්මැලි හිතුණාම නියපොතු හපන්න පුරුදු වෙලා හිටියා.'
            },
            {
              'emoji': '🐼🤢',
              'text':
                  'නියපොතු හපද්දී නියපොතුවල තිබුණු විෂබීජ පැන්ඩාගේ බඩ ඇතුලට ගියා.'
            },
            {
              'emoji': '🐼😢',
              'text': 'එදා රෑ පැන්ඩාට දරුණු බඩේ අමාරුවක් හැදිලා අඬන්න ගත්තා.'
            },
            {
              'emoji': '🐼✨',
              'text':
                  'අම්මා කිව්වා නියපොතු හැපීම ඉතා නරක පුරුද්දක් කියලා. එදා ඉඳන් පැන්ඩා නියපොතු හැපුවේ නැහැ.'
            },
            {
              'emoji': '❓',
              'text':
                  'නියපොතු හැපීම හෝ කටින් නියපොතු කඩා දැමීම සුදුසු ක්‍රියාවක්ද?',
              'choices': [
                {
                  'text': 'නැත, නියපොතුවල ඇති විෂබීජ බඩට ගොස් ලෙඩ විය හැක 🚫',
                  'imagePath': 'assets/images/animals_and_behaviors/panda_refusing_bite.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! නියපොතු හැපීමෙන් දත්වලට මෙන්ම බඩටද හානි සිදුවේ.'
                },
                {
                  'text': 'ඔව්, එය පහසු ක්‍රමයකි 🐼',
                  'imagePath': 'assets/images/animals_and_behaviors/panda_biting_nails.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ පැටියෝ, එය ඉතා අපිරිසිදු සහ සෞඛ්‍යයට අහිතකර පුරුද්දකි.'
                }
              ]
            }
          ]
        },
      ),
    ],
  ),

  // Module 19: Ear Care
  HealthModule(
    id: 'ear_care',
    title: 'Ear Care',
    sinhalaTitle: 'කන් සුරකිමු',
    icon: '👂',
    description: 'කන් ආරක්ෂා කරගන්නා සහ ශ්‍රවණ සෞඛ්‍යය පවත්වා ගන්නා ක්‍රම.',
    activities: [
      HealthActivity(
        id: 'ear_care_safe_storybook',
        title: 'කතන්දරය: කන ඇතුලට පැන්සල් දාපු මී පැටියා 🐭',
        description: 'තියුණු උපකරණ කන තුළට ඇතුළු නොකිරීම.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, කන ඇතුලට කූරක් දාන්න ගිහින් බේරුණු මී පැටියාගේ කතාව අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Kitten and the Hairpin 🐱',
            'voicePrompt': 'Sweetheart, shall we hear the story of the kitten who tried to clean his ear with a hairpin and was saved?',
            'pages': [
              {
                'text': 'The little kitten felt an itch in his ear and saw a hairpin on the table.'
              },
              {
                'text': 'He tried to insert the sharp hairpin into his ear to scratch it.'
              },
              {
                'text': 'His father stopped him immediately and said, "Never insert sharp objects into your ears! It can make you deaf!"'
              },
              {
                'text': 'Father cleaned his ear gently using a soft cloth on the outside. The kitten promised to keep ears safe.'
              },
              {
                'text': 'What should we use to clean or scratch our ears?',
                'choices': [
                  {
                    'text': 'Sharp objects like hairpins or matchsticks 🚫',
                    'feedback': 'Never do this! Sharp objects can damage your eardrum permanently.'
                  },
                  {
                    'text': 'Ask parents to clean gently with a soft towel or cloth 🧼',
                    'feedback': 'Exactly right! Only clean the outer ear gently with an adult\'s help.'
                  }
                ]
              }
            ]
          },
          'tamil': {
            'title': 'கதை: ஹேர்பின்னும் பூனைக்குட்டியும் 🐱',
            'voicePrompt': 'தங்கம், ஹேர்பின்னை காதில் நுழைக்கப் போய் தப்பிய பூனைக்குட்டியின் கதையைக் கேட்போமா?',
            'pages': [
              {
                'text': 'சின்ன பூனைக்குட்டிக்குக் காதில் அரிப்பு ஏற்பட்டது, அது மேசையில் இருந்த ஹேர்பின்னைக் கண்டது.'
              },
              {
                'text': 'அரிப்பை நீக்க அந்த கூர்மையான ஹேர்பின்னை காதுக்குள் நுழைக்க முயன்றது.'
              },
              {
                'text': 'தந்தை உடனடியாக அதைத் தடுத்து, "கூர்மையான பொருட்களைக் காதுக்குள் நுழைக்கக் கூடாது! காது கேளாமல் போய்விடும்!" என்றார்.'
              },
              {
                'text': 'தந்தை ஒரு மென்மையான துணியால் காதின் வெளிப்புறத்தைச் சுத்தப்படுத்தினார். பூனைக்குட்டி காதுகளைப் பாதுகாக்க உறுதியளித்தது.'
              },
              {
                'text': 'காதினைச் சுத்தம் செய்ய அல்லது அரிப்பை நீக்க நாம் எதைப் பயன்படுத்த வேண்டும்?',
                'choices': [
                  {
                    'text': 'ஹேர்பின் அல்லது தீக்குச்சி போன்ற கூர்மையான பொருட்களை 🚫',
                    'feedback': 'ஒருபோதும் செய்யக் கூடாது! கூர்மையான பொருட்கள் காதுச் சவ்வைக் கிழிக்கக்கூடும்.'
                  },
                  {
                    'text': 'பெற்றோரை மென்மையான துணியால் சுத்தப்படுத்துமாறு கேட்பது 🧼',
                    'feedback': 'மிகவும் சரி! பெரியவர்களின் உதவியுடன் வெளிப்புறத்தை மட்டுமே சுத்தம் செய்ய வேண்டும்.'
                  }
                ]
              }
            ]
          },
          'pages': [
            {
              'emoji': '🐭🏡',
              'text':
                  'චූටි මී පැටියා සාලේ මේසය උඩ තිබුණු කොණ්ඩා කූරක් අරන් කන ඇතුලට දාන්න හැදුවා.'
            },
            {
              'emoji': '🐭🚫',
              'text':
                  'ඒක දැකලා අම්මා බය වෙලා දුවගෙන ඇවිත් මී පැටියාගේ අතින් කොණ්ඩා කූර ගත්තා.'
            },
            {
              'emoji': '🐭⚠️',
              'text':
                  'අම්මා කිව්වා, "කන ඇතුලට හෙයාපින්, පැන්සල් හෝ කූරු වගේ තියුණු දේවල් දැම්මොත් කන පැලෙන්න පුළුවන්" කියලා.'
            },
            {
              'emoji': '🐭✨',
              'text':
                  'අම්මා මෘදු රෙදි කැබැල්ලකින් කන පිටතින් පිසදා පිරිසිදු කළා. මී පැටියා බේරුණා.'
            },
            {
              'emoji': '❓',
              'text':
                  'අපගේ කන් කැසීමක් හෝ අපිරිසිදු බවක් දැනෙන විට කිසිවිටක නොකළ යුත්තේ කුමක්ද?',
              'choices': [
                {
                  'text': 'කන ඇතුළට පැන්සල්, කූරු හෝ තියුණු දේවල් දැමීම 🚫',
                  'imagePath': 'assets/images/animals_and_behaviors/mouse_pencil_ear.png',
                  'isCorrect': false,
                  'feedback':
                      'අතිශයින්ම අනතුරුදායකයි! කන් බෙරයට හානි වී ඇසීම නැතිවිය හැක.'
                },
                {
                  'text':
                      'තියුණු දේවල් නොදමා දෙමාපියන්ට පවසා පිරිසිදු කරගැනීම 👂',
                  'imagePath': 'assets/images/animals_and_behaviors/mouse_safe_ear.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! හැමවිටම වැඩිහිටියෙකු ලවා මෘදු ලෙස පිරිසිදු කරගත යුතුය.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'ear_care_loud_sounds_storybook',
        title: 'කතන්දරය: සද්දෙට සින්දු ඇසූ වලහා 🐻',
        description: 'අධික ශබ්දවලින් කන් ආරක්ෂා කරගැනීම.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, හෙඩ්ෆෝන් එකෙන් සද්දෙට සින්දු අහලා කන් රිදුණු වලස් පැටියාගේ කතාව අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Puppy and the Loud Speaker 🐶',
            'voicePrompt': 'Sweetheart, shall we hear the story of the puppy whose ears hurt because of loud speaker music?',
            'pages': [
              {
                'text': 'The little puppy loved listening to music and turned up the TV volume very high.'
              },
              {
                'text': 'He stood right next to the loud speaker. Soon, his ears started paining.'
              },
              {
                'text': 'Mother came and turned down the volume, saying, "Loud sounds damage our ears. Listen to music at a low volume."'
              },
              {
                'text': 'The puppy felt better. From that day, he always kept the volume low and safe.'
              },
              {
                'text': 'How should we listen to TV or music to protect our ears?',
                'choices': [
                  {
                    'text': 'Keep the volume low and stay away from speakers 🔊',
                    'feedback': 'Exactly right! Safe volume levels protect your hearing.'
                  },
                  {
                    'text': 'Listen at full volume next to the speaker 🚫',
                    'feedback': 'No! Loud sounds can permanently damage your ears.'
                  }
                ]
              }
            ]
          },
          'tamil': {
            'title': 'கதை: நாய்க்குட்டியும் சத்தமான ஸ்பீக்கரும் 🐶',
            'voicePrompt': 'தங்கம், சத்தமாகப் பாட்டு கேட்டு காது வலி வந்த நாய்க்குட்டியின் கதையைக் கேட்போமா?',
            'pages': [
              {
                'text': 'சின்ன நாய்க்குட்டிக்குப் பாட்டு கேட்பது பிடிக்கும், அதனால் டிவியின் சத்தத்தை அதிகமாக வைத்தது.'
              },
              {
                'text': 'அது சத்தமாக ஒலித்த ஸ்பீக்கரின் அருகிலேயே நின்றது. சிறிது நேரத்தில் அதன் காதுகள் வலிக்கத் தொடங்கின.'
              },
              {
                'text': 'அம்மா வந்து சத்தத்தைக் குறைத்து, "அதிக சத்தம் காதுகளைப் பாதிக்கும். குறைந்த சத்தத்தில் பாட்டுக் கேள்" என்றார்.'
              },
              {
                'text': 'நாய்க்குட்டிக்கு வலி குறைந்தது. அன்று முதல் அது எப்போதும் சத்தத்தைக் குறைவாகவே வைத்தது.'
              },
              {
                'text': 'காதுகளைப் பாதுகாக்க டிவி அல்லது பாட்டினை நாம் எவ்வாறு கேட்க வேண்டும்?',
                'choices': [
                  {
                    'text': 'குறைந்த சத்தத்தில் கேட்பது, ஸ்பீக்கர்களில் இருந்து தள்ளி இருப்பது 🔊',
                    'feedback': 'மிகவும் சரி! பாதுகாப்பான சத்தம் நமது கேட்கும் திறனைப் பாதுகாக்கும்.'
                  },
                  {
                    'text': 'முழு சத்தத்தில் ஸ்பீக்கரின் அருகில் நிற்பது 🚫',
                    'feedback': 'இல்லை! அதிக சத்தம் காதுகளை நிரந்தரமாகப் பாதிக்கும்.'
                  }
                ]
              }
            ]
          },
          'pages': [
            {
              'emoji': '🐻🎧',
              'text':
                  'චූටි වලස් පැටියා හෙඩ්ෆෝන් එකක් දාලා සින්දුවක් අහන්න පටන් ගත්තා.'
            },
            {
              'emoji': '🐻😢',
              'text':
                  'සින්දුව ලස්සන නිසා වලස් පැටියා සද්දේ උපරිමයටම වැඩි කළා. සද්දේ වැඩිකමට වලහගේ කන් රිදුණා.'
            },
            {
              'emoji': '🐻🚫',
              'text':
                  'තාත්තා හෙඩ්ෆෝන් එක ගලවලා කිව්වා, "සද්දෙට සින්දු ඇහුවොත් කන් ඇසීම නැතිවෙන්න පුළුවන්" කියලා.'
            },
            {
              'emoji': '🐻🎶',
              'text':
                  'වලස් පැටියා හෙඩ්ෆෝන් එක ගලවලා සාමාන්‍ය සද්දෙන් සින්දු ඇහුවා. දැන් වලස් පැටියා සතුටින්.'
            },
            {
              'emoji': '❓',
              'text':
                  'හෙඩ්ෆෝන් හෝ ස්පීකර් භාවිතයෙන් ඉතා අධික ශබ්දයකින් සංගීතය ඇසීමෙන් අපට සිදුවන හානිය කුමක්ද?',
              'choices': [
                {
                  'text':
                      'කන් ඇසීමේ ස්නායු දුර්වල වී ශ්‍රවණ ශක්තිය නැති වී යා හැක 🎧',
                  'imagePath': 'assets/images/animals_and_behaviors/bear_loud_headphones.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! අධික ශබ්දය අපගේ කන් බෙර සහ ඇසීමේ හැකියාව සදහටම අඩපණ කළ හැක.'
                },
                {
                  'text': 'කන් පිරිසිදු වී ශබ්ද වඩාත් හොඳින් ඇසීමට පටන් ගනී 🎶',
                  'imagePath': 'assets/images/animals_and_behaviors/bear_soft_music.png',
                  'isCorrect': false,
                  'feedback': 'අපොයි නැහැ, අධික ශබ්දය කන්වලට ඉතා හානිකර වේ.'
                }
              ]
            }
          ]
        },
      ),
    ],
  ),

  // Module 20: Clean Surroundings
  HealthModule(
    id: 'clean_surroundings',
    title: 'Clean Surroundings',
    sinhalaTitle: 'පිරිසිදු වටපිටාව',
    icon: '🧹',
    description:
        'නිවස සහ පරිසරය පිරිසිදුව තබාගෙන ලෙඩ රෝග සහ අනතුරු වළක්වා ගනිමු.',
    activities: [
      HealthActivity(
        id: 'clean_surroundings_toys_storybook',
        title: 'කතන්දරය: සෙල්ලම් බඩු විසිරවූ කුරුළු පැටියා 🐦',
        description: 'සෙල්ලම් බඩු නැවත අස් කර තැබීමේ පුරුද්ද.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, සෙල්ලම් බඩු බිම දාලා තාත්තාව ඇදගෙන වැටෙන්න ගිය කුරුළු පැටියාගේ කතාව අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Piggy and the Messy Room 🐷',
            'voicePrompt': 'Sweetheart, shall we hear the story of the piggy who learned to clean his surroundings after stepping on a toy?',
            'pages': [
              {
                'text': 'The little piggy played with his toys and threw them all over the living room floor.'
              },
              {
                'text': 'While running to get water, he stepped on a toy block, slipped, and fell down.'
              },
              {
                'text': 'It hurt a lot! Mother said, "We must always tidy our play areas so no one gets hurt."'
              },
              {
                'text': 'Piggy gathered all the toys and kept them in the toy box. Now the floor is clean and safe!'
              },
              {
                'text': 'What should we do with our toys after we finish playing?',
                'choices': [
                  {
                    'text': 'Keep them neatly back in the toy box 📦',
                    'feedback': 'Exactly right! Keeping surroundings clean prevents accidents.'
                  },
                  {
                    'text': 'Leave them scattered on the floor 🚫',
                    'feedback': 'No! Someone might step on them, fall down, and get hurt.'
                  }
                ]
              }
            ]
          },
          'tamil': {
            'title': 'கதை: பொம்மைகளும் பன்றிக்குட்டியும் 🐷',
            'voicePrompt': 'தங்கம், பொம்மைகளைத் தரையில் போட்டு மிதித்து விழுந்த பன்றிக்குட்டி, சுற்றப்புறத்தைச் சுத்தம் செய்யக் கற்றுக் கொண்ட கதையைக் கேட்போமா?',
            'pages': [
              {
                'text': 'சின்ன பன்றிக்குட்டி பொம்மைகளுடன் விளையாடிவிட்டு அவற்றை வரவேற்பறை தரை முழுவதும் வீசி எறிந்தது.'
              },
              {
                'text': 'தண்ணீர் குடிக்க ஓடும்போது, அது ஒரு பொம்மையை மிதித்து வழுக்கி கீழே விழுந்தது.'
              },
              {
                'text': 'அதற்குப் பலத்த காயம் ஏற்பட்டது! அம்மா கூறினார், "யாரும் காயமடையாமல் இருக்க விளையாடும் இடத்தை எப்போதும் சுத்தமாக வைக்க வேண்டும்" என்று.'
              },
              {
                'text': 'பன்றிக்குட்டி பொம்மைகளைச் சேகரித்துப் பெட்டியில் வைத்தது. இப்போது தரை சுத்தமாகவும் பாதுகாப்பாகவும் உள்ளது!'
              },
              {
                'text': 'விளையாடி முடிந்ததும் பொம்மைகளை நாம் என்ன செய்ய வேண்டும்?',
                'choices': [
                  {
                    'text': 'அவற்றை ஒழுங்காகப் பெட்டியில் அடுக்கி வைப்பது 📦',
                    'feedback': 'மிகவும் சரி! சுற்றப்புறத்தைச் சுத்தமாக வைப்பது விபத்துகளைத் தடுக்கும்.'
                  },
                  {
                    'text': 'தரையிலேயே சிதறிக்கிடக்க விடுவது 🚫',
                    'feedback': 'இல்லை! யாராவது அதை மிதித்து விழுந்து காயமடையலாம்.'
                  }
                ]
              }
            ]
          },
          'pages': [
            {
              'emoji': '🐦🧸',
              'text':
                  'චූටි කුරුළු පැටියා සාලේ පුරාම සෙල්ලම් බඩු විසුරුවලා සෙල්ලම් කළා.'
            },
            {
              'emoji': '🐦🏃',
              'text':
                  'සෙල්ලම් කරලා ඉවර වෙලා සෙල්ලම් බඩු බිම තියලා කුරුළු පැටියා කුස්සියට දිව්වා.'
            },
            {
              'emoji': '🐦⚠️',
              'text':
                  'එකපාරටම ආපු තාත්තා බිම තිබුණු සෙල්ලම් බඩුවක පය පැටලී ලිස්සා වැටෙන්න ගියා.'
            },
            {
              'emoji': '🐦📦',
              'text':
                  'කුරුළු පැටියා බය වෙලා දුව ඇවිත් සෙල්ලම් බඩු පෙට්ටියට දැම්මා. දැන් සාලේ ලස්සනයි, පිරිසිදුයි.'
            },
            {
              'emoji': '❓',
              'text':
                  'සෙල්ලම් බඩු වලින් සෙල්ලම් කර අවසන් වූ පසු අප වහාම කළ යුත්තේ කුමක්ද?',
              'choices': [
                {
                  'text':
                      'වෙනත් අය ලිස්සා වැටෙන ලෙස බිම විසිර තිබෙන්නට හැරීම 🧸',
                  'imagePath': 'assets/images/items_and_objects/item_scattered_toys.png',
                  'isCorrect': false,
                  'feedback':
                      'අපොයි එපා! බිම ඇති සෙල්ලම් බඩුවල පය පැටලී ඕනෑම අයෙක් වැටී තුවාල විය හැක.'
                },
                {
                  'text': 'සෙල්ලම් බඩු පෙට්ටියක දමා නියමිත ස්ථානයේ තැබීම 📦',
                  'imagePath': 'assets/images/items_and_objects/item_clean_toybox.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! සෙල්ලම් බඩු නිවැරදි තැන තැබීමෙන් අනතුරු වළක්වා ගත හැක.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'clean_surroundings_garbage_storybook',
        title: 'කතන්දරය: ලෙලි බිම දැමූ දඟකාර වඳුරා 🐒',
        description: 'කුණු බක්කියට පමණක් කසළ බැහැර කිරීම.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, පාරට විසි කරපු කෙසෙල් ලෙල්ලක් නිසා යාළුවෙක් ලිස්සලා වැටුණු වඳුරු පැටියාගේ කතාව අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Squirrel and the Fruit Peel 🐿️',
            'voicePrompt': 'Sweetheart, shall we hear the story of the squirrel who threw a banana peel on the road and learned a lesson?',
            'pages': [
              {
                'text': 'The little squirrel ate a banana and threw the peel on the garden path.'
              },
              {
                'text': 'His friend the rabbit came running, stepped on the peel, slipped, and got hurt.'
              },
              {
                'text': 'The squirrel felt very sorry. He helped the rabbit get up and threw the peel in the bin.'
              },
              {
                'text': 'He promised never to throw garbage on the ground. Keeping surroundings clean protects everyone!'
              },
              {
                'text': 'Where should we throw fruit peels and garbage?',
                'choices': [
                  {
                    'text': 'Only inside the garbage bin 🗑️',
                    'feedback': 'Exactly right! Throwing garbage in the bin keeps the environment clean and safe.'
                  },
                  {
                    'text': 'Throw them on the ground or street 🚫',
                    'feedback': 'No! It makes the place dirty and can cause accidents or diseases.'
                  }
                ]
              }
            ]
          },
          'tamil': {
            'title': 'கதை: பழத்தோலும் அணில் குட்டியும் 🐿️',
            'voicePrompt': 'தங்கம், வாழைப்பழத் தோலைத் தெருவில் போட்டுவிட்டுப் பின்னர் பாடம் கற்றுக் கொண்ட அணில் குட்டியின் கதையைக் கேட்போமா?',
            'pages': [
              {
                'text': 'சின்ன அணில் குட்டி வாழைப்பழம் சாப்பிட்டுவிட்டு அதன் தோலைத் தோட்டப் பாதையில் வீசியது.'
              },
              {
                'text': 'அதன் நண்பனான முயல் குட்டி ஓடிவரும்போது, அந்தத் தோலை மிதித்து வழுக்கி விழுந்து காயமடைந்தது.'
              },
              {
                'text': 'அணில் குட்டி மிகவும் வருந்தியது. அது முயலுக்கு உதவி செய்துவிட்டு பழத்தோலைக் குப்பைத் தொட்டியில் போட்டது.'
              },
              {
                'text': 'குப்பைகளைத் தரையில் போடுவதில்லை என்று அது உறுதியளித்தது. சுற்றப்புறத்தைச் சுத்தமாக வைப்பது அனைவரையும் பாதுகாக்கும்!'
              },
              {
                'text': 'பழத்தோல் மற்றும் குப்பைகளை நாம் எங்கே போட வேண்டும்?',
                'choices': [
                  {
                    'text': 'குப்பைத் தொட்டியில் மட்டுமே போட வேண்டும் 🗑️',
                    'feedback': 'மிகவும் சரி! குப்பைத் தொட்டியில் போடுவது சுற்றுப்புறத்தைத் தூய்மையாகவும் பாதுகாப்பாகவும் வைத்திருக்கும்.'
                  },
                  {
                    'text': 'தரையிலோ அல்லது தெருவிலோ வீசுவது 🚫',
                    'feedback': 'இல்லை! அது இடத்தை அழுக்காக்கி விபத்து அல்லது நோய்களை உண்டாக்கும்.'
                  }
                ]
              }
            ]
          },
          'pages': [
            {
              'emoji': '🐒🍌',
              'text':
                  'චූටි වඳුරු පැටියා කෙසෙල් ගෙඩියක් කාලා ලෙල්ල පාර මැදට විසි කළා.'
            },
            {
              'emoji': '🐿️😢',
              'text':
                  'ඒ පාරෙන්ම ආපු චූටි ලේන් පැටියා කෙසෙල් ලෙල්ලට ලිස්සලා බිම වැටුණා.'
            },
            {
              'emoji': '🐒🗑️',
              'text':
                  'වඳුරු පැටියා දිව ඇවිත් යාළුවාව නැගිට්ටවලා කෙසෙල් ලෙල්ල අරන් කුණු බක්කියට දැම්මා.'
            },
            {
              'emoji': '🐒🧹',
              'text':
                  'යාළුවන්ගෙන් සමාව ගත්තා. එදා ඉඳන් කුණු හැමවෙලේම කුණු බක්කියට විතරයි දාන්නේ.'
            },
            {
              'emoji': '❓',
              'text':
                  'අප ගන්නා ආහාරවල ඉතුරු කොටස් හෝ කෙසෙල් ලෙලි වැනි දේවල් දැමිය යුත්තේ කොහේටද?',
              'choices': [
                {
                  'text': 'කුණු කූඩයට (කුණු බක්කියට) පමණක් දැමීම 🗑️',
                  'imagePath': 'assets/images/animals_and_behaviors/monkey_trash_bin.png',
                  'isCorrect': true,
                  'feedback':
                      'නියමයි! කසළ නිවැරදිව බැහැර කිරීමෙන් පරිසරය මෙන්ම අපද නිරෝගී වේ.'
                },
                {
                  'text': 'පාර මැදට හෝ බිමට විසි කිරීම 🍌',
                  'imagePath': 'assets/images/animals_and_behaviors/monkey_littering.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ, එයින් පරිසරය අපිරිසිදු වන අතර අනෙකුත් අයට අනතුරු විය හැක.'
                }
              ]
            }
          ]
        },
      ),
    ],
  ),
  // Module 21: Sneeze Safe
  HealthModule(
    id: 'sneeze_safe',
    title: 'Sneeze Safe',
    sinhalaTitle: 'කිවිසුම් සහ කැස්ස',
    icon: '🤧',
    description: 'කිවිසුම් යැවීමේදී සහ කහින විට නිවැරදි සෞඛ්‍ය පුරුදු අනුගමනය කරමු.',
    activities: [
      HealthActivity(
        id: 'sneeze_safe_storybook',
        title: 'කතන්දරය: කහින කොට කට වහන වලස් පැටියා 🐻',
        description: 'අන් අයට ලෙඩ රෝග බෝ නොකිරීමට කිවිසුම් යැවීමේ නිවැරදි පුරුදු.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, කැස්සක් හැදුණාම අනිත් අයට ලෙඩේ බෝ නොකර ඉන්න වලස් පැටියා කරපු දේ අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Sneezing Bear Cub 🐻',
            'voicePrompt': 'Sweetheart, shall we listen to the story of the bear cub who covered his mouth when coughing?',
            'pages': [
              {
                'text': 'Little bear cub caught a cold one day and started coughing and sneezing heavily.'
              },
              {
                'text': 'When coughing without covering, germs flew everywhere and made others sick too.'
              },
              {
                'text': 'Mother came and gave him a handkerchief, saying "Cover your mouth with this when coughing or sneezing."'
              },
              {
                'text': 'When he didn\'t have a handkerchief, he practiced covering his mouth with his elbow.'
              },
              {
                'text': 'What must we do when we cough or sneeze?',
                'choices': [
                  {
                    'text': 'Sneeze loudly without covering mouth and nose 🚫',
                    'feedback': 'No sweetheart, doing this releases germs into the air and makes others sick.'
                  },
                  {
                    'text': 'Cover mouth and nose with a handkerchief, tissue or elbow 🧻',
                    'feedback': 'Excellent! Doing this prevents germs from spreading and protects others.'
                  }
                ]
              }
            ]
          },
          'tamil': {
            'title': 'கதை: இருமும் கரடி குட்டி 🐻',
            'voicePrompt': 'தங்கம், இருமல் வந்தபோது மற்றவர்களுக்குப் பரவாமல் தடுக்க கரடி குட்டி என்ன செய்தது என்று கேட்போமா?',
            'pages': [
              {
                'text': 'சின்ன கரடி குட்டிக்கு ஒரு நாள் சளி பிடித்து, பலமாக இருமவும் தும்மவும் தொடங்கியது.'
              },
              {
                'text': 'கரடி குட்டி வாயை மூடாமல் இருமியதால், வாயிலிருந்து கிருமிகள் எங்கும் பரவி மற்றவர்களுக்கும் நோய் வரத் தொடங்கியது.'
              },
              {
                'text': 'அம்மா வந்து கரடி குட்டிக்கு ஒரு கைக்குட்டை தந்து, "இருமும்போது தும்மும்போது இதைக்கொண்டு வாயை மூடிக்கொள்" என்றார்.'
              },
              {
                'text': 'கைக்குட்டை இல்லாதபோது கரடி குட்டி தன் முழங்கையால் வாயை மூடி இருமப் பழகியது.'
              },
              {
                'text': 'நமக்கு இருமல் அல்லது தும்மல் வரும்போது நாம் என்ன செய்ய வேண்டும்?',
                'choices': [
                  {
                    'text': 'வாயையும் மூக்கையும் மூடாமல் பலமாகத் தும்முவது 🚫',
                    'feedback': 'ஐயோ வேண்டாம், அப்படிச் செய்வதால் கிருமிகள் காற்றில் பரவி மற்றவர்களையும் நோய்வாய்ப்படுத்தும்.'
                  },
                  {
                    'text': 'கைக்குட்டை, டிஷ்யூ அல்லது முழங்கையால் வாயையும் மூக்கையும் மூடுவது 🧻',
                    'feedback': 'அருமை! அப்படிச் செய்வதால் கிருமிகள் பரவுவதைத் தடுத்து மற்றவர்களையும் பாதுகாக்கலாம்.'
                  }
                ]
              }
            ]
          },
          'pages': [
            {
              'emoji': '🐻🤧',
              'text':
                  'චූටි වලස් පැටියාට දවසක් හෙම්බිරිස්සාව හැදිලා තදින් කිවිසුම් යන්නයි, කහින්නයි පටන් ගත්තා.'
            },
            {
              'emoji': '🐻💦',
              'text':
                  'වලස් පැටියා කහිනකොට එයාගේ කටින් විෂබීජ හැමතැනම විසිවෙලා අනිත් අයටත් බෝවෙන්න ගියා.'
            },
            {
              'emoji': '🐻🧻',
              'text':
                  'අම්මා ඇවිත් වලස් පැටියාට ලේන්සුවක් දීලා කිව්වා, "කහිනකොටයි කිවිසුම් යවනකොටයි මේකෙන් කට වහගන්න" කියලා.'
            },
            {
              'emoji': '🐻💪',
              'text':
                  'ලේන්සුවක් නැති වුණොත් වලස් පැටියා තමන්ගේ වැලමිටෙන් කට ආවරණය කරගෙන කහින්න පුරුදු වුණා.'
            },
            {
              'emoji': '❓',
              'text':
                  'අපට කැස්සක් හෝ කිවිසුමක් යන විට අප අනිවාර්යයෙන්ම කළ යුත්තේ කුමක්ද?',
              'choices': [
                {
                  'text': 'කට සහ නාසය ආවරණය නොකර හයියෙන් කිවිසුම් යැවීම 🚫',
                  'imagePath': 'assets/images/animals_and_behaviors/bunny_earache_sticker.png',
                  'isCorrect': false,
                  'feedback':
                      'අපොයි නැහැ, එසේ කිරීමෙන් විෂබීජ වාතයට එකතු වී අන් අයද රෝගී වේ.'
                },
                {
                  'text': 'ලේන්සුවකින්, ටිෂූ එකකින් හෝ වැලමිටෙන් කට සහ නාසය ආවරණය කිරීම 🧻',
                  'imagePath': 'assets/images/animals_and_behaviors/bunny_wash_sticker.png',
                  'isCorrect': true,
                  'feedback':
                      'නියමයි! එසේ කිරීමෙන් විෂබීජ පැතිරීම වළක්වා අන් අයවද ආරක්ෂා කළ හැක.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'sneeze_safe_wash_hands_storybook',
        title: 'කතන්දරය: අත් සෝදන බලු පැටියා 🐶',
        description: 'කිවිසුම් යැවීමෙන් පසු අත් සේදීමේ වැදගත්කම.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, කිවිසුම් යවලා අත් සෝදන්නේ නැතුව යාළුවොත් එක්ක සෙල්ලම් කරන්න ගිය බලු පැටියාගේ කතාව අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Handwashing Puppy 🐶',
            'voicePrompt': 'Sweetheart, shall we listen to the story of the puppy who went to play without washing his hands after sneezing?',
            'pages': [
              {
                'text': 'Little puppy sneezed right onto both of his hands while playing.'
              },
              {
                'text': 'Without washing his hands, the puppy went to play ball with his friends.'
              },
              {
                'text': 'The next day, his friend the kitten got sick because of the puppy\'s germs.'
              },
              {
                'text': 'The puppy felt very sad. From that day on, he always washed his hands with soap after sneezing.'
              },
              {
                'text': 'What should we do after sneezing or coughing on our hands?',
                'choices': [
                  {
                    'text': 'Play with others without washing hands ⚽',
                    'feedback': 'No sweetheart, doing this spreads the germs on our hands to others.'
                  },
                  {
                    'text': 'Wash hands well with soap 🧼',
                    'feedback': 'Excellent! Washing hands kills germs and keeps you and others safe.'
                  }
                ]
              }
            ]
          },
          'tamil': {
            'title': 'கதை: கைகழுவும் நாய்க்குட்டி 🐶',
            'voicePrompt': 'தங்கம், தும்மிய பிறகு கைகழுவாமல் நண்பர்களுடன் விளையாடச் சென்ற நாய்க்குட்டியின் கதையைக் கேட்போமா?',
            'pages': [
              {
                'text': 'சின்ன நாய்க்குட்டி விளையாடும்போது தன் இரு கைகளிலும் தும்மியது.'
              },
              {
                'text': 'கைகளைக் கழுவாமல் நாய்க்குட்டி நண்பர்களுடன் பந்து விளையாடச் சென்றது.'
              },
              {
                'text': 'அடுத்த நாள், நாய்க்குட்டியின் கிருமிகளால் அவனது நண்பனான பூனைக்குட்டிக்கும் உடல்நிலை சரியில்லாமல் போனது.'
              },
              {
                'text': 'நாய்க்குட்டி மிகவும் வருத்தப்பட்டது. அன்று முதல் தும்மிய பிறகு எப்போதும் சோப்பு போட்டு கைகளைக் கழுவியது.'
              },
              {
                'text': 'கைகளில் தும்மிய அல்லது இருமிய பிறகு நாம் என்ன செய்ய வேண்டும்?',
                'choices': [
                  {
                    'text': 'கைகளைக் கழுவாமல் மற்றவர்களுடன் விளையாடுவது ⚽',
                    'feedback': 'ஐயோ வேண்டாம், அப்படிச் செய்வதால் நம் கைகளில் உள்ள கிருமிகள் மற்றவர்களுக்கும் பரவும்.'
                  },
                  {
                    'text': 'சோப்பு போட்டு கைகளை நன்றாகக் கழுவுவது 🧼',
                    'feedback': 'அருமை! கைகளைக் கழுவுவதன் மூலம் கிருமிகள் அழிந்து நம்மையும் மற்றவர்களையும் பாதுகாக்கும்.'
                  }
                ]
              }
            ]
          },
          'pages': [
            {
              'emoji': '🐶🤧',
              'text':
                  'චූටි බලු පැටියා සෙල්ලම් කරන ගමන් එයාගේ අත් දෙකටම කිවිසුම් යැව්වා.'
            },
            {
              'emoji': '🐶⚽',
              'text':
                  'අත් සෝදන්නේ නැතුව බලු පැටියා යාළුවොත් එක්ක බෝල ගහන්න ගියා.'
            },
            {
              'emoji': '🤒🐱',
              'text':
                  'පහුවදා බලු පැටියාගේ විෂබීජ නිසා යාළුවා වුණු පූස් පැටියාටත් ලෙඩ වුණා.'
            },
            {
              'emoji': '🐶🧼',
              'text':
                  'බලු පැටියාට ගොඩක් දුක හිතුණා. එදා ඉඳන් කිවිසුම් යැව්වට පස්සේ හැමවෙලේම සබන් දාලා අත් හේදුවා.'
            },
            {
              'emoji': '❓',
              'text':
                  'අතට කිවිසුම් යැවීමෙන් හෝ කැස්සෙන් පසුව අප කළ යුත්තේ කුමක්ද?',
              'choices': [
                {
                  'text': 'අත් නොසෝදා අනෙක් අය සමඟ සෙල්ලම් කිරීම ⚽',
                  'imagePath': 'assets/images/animals_and_behaviors/bunny_eating_sticker.png',
                  'isCorrect': false,
                  'feedback':
                      'අපොයි නැහැ, එසේ කිරීමෙන් අපේ අතේ ඇති විෂබීජ අන් අයටද බෝ වේ.'
                },
                {
                  'text': 'සබන් දා අත් හොඳින් සෝදා පිරිසිදු කරගැනීම 🧼',
                  'imagePath': 'assets/images/animals_and_behaviors/bunny_washing_hands.png',
                  'isCorrect': true,
                  'feedback':
                      'නියමයි! අත් සේදීමෙන් විෂබීජ විනාශ වී අපත් අන් අයත් ආරක්ෂා වේ.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'spit_safety_germ_storybook',
        title: 'කතන්දරය: පුංචි කෙළ බිඳුවේ රහස 🦠',
        description: 'හැමතැනම කෙළ ගැසීමෙන් විෂබීජ පැතිරෙන ආකාරය සහ එය වැළැක්වීම.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, බිමට කෙළ ගහන්න ගිහින් ජර්ම් බබාගෙන් බේරුණු චූටි බනී පැටියාගේ කතන්දරය කියවමුද?',
        gameData: {
          'english': {
            'title': 'Story: Secret of the Little Spit 🦠',
            'voicePrompt': 'Sweetheart, shall we read the story of the bunny who was saved from Baby Germ by not spitting on the floor?',
            'pages': [
              {
                'text': 'Little bunny went to school happily. But he had a little cough.'
              },
              {
                'text': 'The bunny spat on the floor during his cough. A tiny germ named "Baby Germ" fell on the floor and laughed loudly.'
              },
              {
                'text': 'Baby Germ said, "Haha! Now I can travel from this floor onto other friends\' hands, shoes, and toys!"'
              },
              {
                'text': 'Seeing this, Owl uncle, the health hero, told bunny, "Bunny, spitting everywhere is not good. It spreads germs. If you need to spit, go to the washroom or use a tissue."'
              },
              {
                'text': 'Bunny immediately wiped his mouth with a tissue, threw it in the trash bin, and washed his hands with soap. Now Baby Germ had nowhere to go!'
              },
              {
                'text': 'What should we do when we cough or feel like spitting?',
                'choices': [
                  {
                    'text': 'Spit on the floor everywhere 🚫',
                    'feedback': 'No sweetheart, spitting on the floor spreads germs and makes others sick.'
                  },
                  {
                    'text': 'Use a washroom or a tissue, and then wash hands 🧻🧼',
                    'feedback': 'Exactly right! Safely disposing of spit and washing hands stops germs from spreading.'
                  }
                ]
              }
            ]
          },
          'tamil': {
            'title': 'கதை: உமிழ்நீரின் ரகசியம் 🦠',
            'voicePrompt': 'தங்கம், தரையில் உமிழாமல் கிருமிக்குட்டியிடம் இருந்து தப்பிய முயல் குட்டியின் கதையைப் படிப்போமா?',
            'pages': [
              {
                'text': 'சின்ன முயல் குட்டி அன்று மகிழ்ச்சியாகப் பள்ளிக்குச் சென்றது. ஆனால் அவனுக்குச் சிறிய இருமல் இருந்தது.'
              },
              {
                'text': 'இருமும்போது முயல் குட்டி தரையில் உமிழ்ந்தது. அப்போது "கிருமிக்குட்டி" எனப்படும் சிறிய கிருமி தரையில் விழுந்து பலமாகச் சிரித்தது.'
              },
              {
                'text': 'கிருமிக்குட்டி கூறியது, "ஹாஹா! இப்போது என்னால் இந்தத் தரையில் இருந்து மற்ற நண்பர்களின் கைகள், காலணிகள் மற்றும் பொம்மைகளுக்குச் செல்ல முடியும்!" என்று.'
              },
              {
                'text': 'அதைக் கண்ட சுகாதார வீரரான ஆந்தை மாமா முயல் குட்டியிடம் கூறினார், "முயலே, கண்ட இடங்களில் உமிழ்வது நல்லதல்ல. அது கிருமிகளைப் பரப்பும். உமிழ வேண்டும் என்றால் கழிவறைக்குச் செல் அல்லது டிஷ்யூவைப் பயன்படுத்து" என்று.'
              },
              {
                'text': 'முயல் குட்டி உடனடியாக ஒரு டிஷ்யூவை எடுத்து வாயைத் துடைத்து குப்பைத் தொட்டியில் போட்டு சோப்பு போட்டுக் கைகளைக் கழுவியது. இப்போது கிருமிக்குட்டிக்குச் செல்ல இடமில்லாமல் போனது!'
              },
              {
                'text': 'நமக்கு இருமல் வரும்போது அல்லது உமிழ வேண்டும் என்று தோன்றும்போது நாம் என்ன செய்ய வேண்டும்?',
                'choices': [
                  {
                    'text': 'தரையில் எல்லா இடங்களிலும் உமிழ்வது 🚫',
                    'feedback': 'இல்லை தங்கம், தரையில் உமிழ்வதால் கிருமிகள் பரவி மற்றவர்களும் நோய்வாய்ப்படலாம்.'
                  },
                  {
                    'text': 'கழிவறை அல்லது டிஷ்யூவைப் பயன்படுத்திவிட்டு பின்னர் கைகளைக் கழுவுவது 🧻🧼',
                    'feedback': 'சரியாகச் சொன்னாய்! பாதுகாப்பாக உமிழ்ந்து கைகளைக் கழுவுவது கிருமிகள் பரவுவதைத் தடுக்கும்.'
                  }
                ]
              }
            ]
          },
          'pages': [
            {
              'emoji': '🐰🏫',
              'text':
                  'චූටි බනී පැටියා එදා සන්තෝසෙන් පාසලට ගියා. නමුත් බනී පැටියාට පොඩි කැස්සක් තිබුණා.'
            },
            {
              'emoji': '🐰🦠',
              'text':
                  'බනී පැටියා කැස්ස අතරතුර බිමට කෙළ ගැහුවා. ඒ වෙලාවේ "ජර්ම් බබා" කියන පුංචි විෂබීජයා බිමට වැටිලා හයියෙන් හිනා වුණා.'
            },
            {
              'emoji': '🦠👣',
              'text':
                  'ජර්ම් බබා කිව්වා, "හහ් හහ්! දැන් මට මේ බිමෙන් වෙනත් යාළුවන්ගේ අත්වලටයි, සපත්තු සහ සෙල්ලම් බඩුවලටයි යන්න පුළුවන්!" කියලා.'
            },
            {
              'emoji': '🦉🧻',
              'text':
                  'ඒක දැක්ක සෞඛ්‍ය වීරයා වන බකමූණු මාමා බනී පැටියාට කිව්වා, "බනී, හැමතැනම කෙළ ගහන එක හොඳ නැහැ. ඒකෙන් විෂබීජ පැතිරෙනවා. කෙළ දාන්න ඕනේ නම් වැසිකිළියට (washroom) යන්න හෝ ටිෂූ එකක් පාවිච්චි කරන්න" කියලා.'
            },
            {
              'emoji': '🧼💦',
              'text':
                  'බනී පැටියා වහාම ටිෂූ එකක් අරන් කට පිසදමා කුණු කූඩයට දමා සබන් ගා අත් සෝදාගත්තා. දැන් ජර්ම් බබාට යන්න තැනක් නැති වුණා!'
            },
            {
              'emoji': '❓',
              'text':
                  'අපට කැස්සක් ඇති විට හෝ කෙළ ගැසීමට අවශ්‍ය වූ විට අප කළ යුත්තේ කුමක්ද?',
              'choices': [
                {
                  'text': 'හැමතැනම බිමට කෙළ ගැසීම 🚫',
                  'imagePath': 'assets/images/animals_and_behaviors/bunny_earache_sticker.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ පැටියෝ, බිමට කෙළ ගැසීමෙන් විෂබීජ පැතිරී අන් අය ලෙඩ විය හැක.'
                },
                {
                  'text': 'වැසිකිළියක් (washroom) හෝ ටිෂූ එකක් භාවිතා කර පසුව අත් සේදීම 🧻🧼',
                  'imagePath': 'assets/images/animals_and_behaviors/bunny_washing_hands.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! සෞඛ්‍යාරක්ෂිතව කෙළ බැහැර කර අත් සේදීමෙන් විෂබීජ පැතිරීම වළක්වයි.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'spit_safety_friend_storybook',
        title: 'කතන්දරය: පිරිසිදු මිතුරා සහ බැජ් එක 🥇',
        description: 'පන්තිය පිරිසිදුව තබා ගැනීමට කෙළ බිමට නොගසා සිටීම.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, පන්තිය පිරිසිදුව තියලා Healthy Me බැජ් එකක් ලැබුණු චූටි ලේන් පැටියාගේ කතන්දරය අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Clean Friend and the Badge 🥇',
            'voicePrompt': 'Sweetheart, shall we listen to the story of the squirrel who kept the classroom clean and got a Healthy Me badge?',
            'pages': [
              {
                'text': 'Little squirrel was playing in the class with friends. While playing, he tried to spit on the floor.'
              },
              {
                'text': 'Seeing this, his best friend Rosie Bunny said, "Squirrel, don\'t! Spitting on the floor makes it dirty. Other friends might touch it or step on it."'
              },
              {
                'text': 'Squirrel stopped and asked, "Then what should I do, friend?"'
              },
              {
                'text': 'Rosie said, "If you need to spit, go to the washroom. Or use a tissue and throw it in the trash. Then wash your hands with soap."'
              },
              {
                'text': 'Squirrel did exactly that. He received a beautiful "Healthy Me" badge for keeping the class clean!'
              },
              {
                'text': 'What happens to the environment and friends when we spit on the floor?',
                'choices': [
                  {
                    'text': 'The environment becomes beautiful and friends are happy ✨',
                    'feedback': 'No sweetheart, spitting makes the environment dirty and spreads diseases.'
                  },
                  {
                    'text': 'The environment gets dirty and germs spread 🦠',
                    'feedback': 'Excellent! Keeping it clean without spitting everywhere keeps everyone healthy.'
                  }
                ]
              }
            ]
          },
          'tamil': {
            'title': 'கதை: சுத்தமான நண்பனும் பதக்கமும் 🥇',
            'voicePrompt': 'தங்கம், வகுப்பறையைச் சுத்தமாக வைத்திருந்ததற்காக Healthy Me பதக்கம் பெற்ற அணில் குட்டியின் கதையைக் கேட்போமா?',
            'pages': [
              {
                'text': 'சின்ன அணில் குட்டி நண்பர்களுடன் வகுப்பில் விளையாடிக் கொண்டிருந்தது. விளையாடும்போது அணில் குட்டி தரையில் உமிழ முயன்றது.'
              },
              {
                'text': 'அதைக் கண்ட அவனது சிறந்த நண்பனான ரோசி முயல் குட்டி கூறியது, "அணில் குட்டியே, வேண்டாம்! தரையில் உமிழ்ந்தால் அந்த இடம் அழுக்காகும். மற்ற நண்பர்கள் அதைத் தொடலாம் அல்லது காலணியில் படலாம்" என்று.'
              },
              {
                'text': 'அணில் குட்டி நின்றுவிட்டு, "அப்படியானால் நான் என்ன செய்ய வேண்டும் நண்பா?" என்று கேட்டது.'
              },
              {
                'text': 'ரோசி கூறியது, "உமிழ வேண்டும் என்றால் கழிவறைக்குச் செல். அல்லது டிஷ்யூவைப் பயன்படுத்தி குப்பைத் தொட்டியில் போடு. பின்னர் சோப்பு போட்டுக் கைகளைக் கழுவு" என்று.'
              },
              {
                'text': 'அணில் குட்டி அப்படியே செய்தது. வகுப்பறையைச் சுத்தமாக வைத்திருந்ததற்காக அவனுக்கு ஒரு அழகான "Healthy Me" பதக்கம் கிடைத்தது!'
              },
              {
                'text': 'தரையில் உமிழ்வதால் சுற்றுச்சூழல் மற்றும் நண்பர்களுக்கு ஏற்படும் பாதிப்பு என்ன?',
                'choices': [
                  {
                    'text': 'சுற்றுச்சூழல் அழகாகும் மற்றும் நண்பர்கள் மகிழ்ச்சியடைவார்கள் ✨',
                    'feedback': 'இல்லை தங்கம், உமிழ்வதால் சுற்றுச்சூழல் அழுக்காகி நோய்கள் பரவும்.'
                  },
                  {
                    'text': 'சுற்றுச்சூழல் அழுக்காகி கிருமிகள் பரவும் 🦠',
                    'feedback': 'அருமை! கண்ட இடங்களில் உமிழாமல் சுத்தமாக வைத்திருப்பதால் நாம் அனைவரும் ஆரோக்கியமாக இருக்கலாம்.'
                  }
                ]
              }
            ]
          },
          'english': {
            'title': 'Story: Clean Friend and the Badge 🥇',
            'voicePrompt': 'Sweetheart, shall we listen to the story of the squirrel who kept the classroom clean and got a Healthy Me badge?',
            'pages': [
              {
                'text': 'Little squirrel was playing in the class with friends. While playing, he tried to spit on the floor.'
              },
              {
                'text': 'Seeing this, his best friend Rosie Bunny said, "Squirrel, don\'t! Spitting on the floor makes it dirty. Other friends might touch it or step on it."'
              },
              {
                'text': 'Squirrel stopped and asked, "Then what should I do, friend?"'
              },
              {
                'text': 'Rosie said, "If you need to spit, go to the washroom. Or use a tissue and throw it in the trash. Then wash your hands with soap."'
              },
              {
                'text': 'Squirrel did exactly that. He received a beautiful "Healthy Me" badge for keeping the class clean!'
              },
              {
                'text': 'What happens to the environment and friends when we spit on the floor?',
                'choices': [
                  {
                    'text': 'The environment becomes beautiful and friends are happy ✨',
                    'feedback': 'No sweetheart, spitting makes the environment dirty and spreads diseases.'
                  },
                  {
                    'text': 'The environment gets dirty and germs spread 🦠',
                    'feedback': 'Excellent! Keeping it clean without spitting everywhere keeps everyone healthy.'
                  }
                ]
              }
            ]
          },
          'tamil': {
            'title': 'கதை: சுத்தமான நண்பனும் பதக்கமும் 🥇',
            'voicePrompt': 'தங்கம், வகுப்பறையைச் சுத்தமாக வைத்திருந்ததற்காக Healthy Me பதக்கம் பெற்ற அணில் குட்டியின் கதையைக் கேட்போமா?',
            'pages': [
              {
                'text': 'சின்ன அணில் குட்டி நண்பர்களுடன் வகுப்பில் விளையாடிக் கொண்டிருந்தது. விளையாடும்போது அணில் குட்டி தரையில் உமிழ முயன்றது.'
              },
              {
                'text': 'அதைக் கண்ட அவனது சிறந்த நண்பனான ரோசி முயல் குட்டி கூறியது, "அணில் குட்டியೇ, வேண்டாம்! தரையில் உமிழ்ந்தால் அந்த இடம் அழுக்காகும். மற்ற நண்பர்கள் அதைத் தொடலாம் அல்லது காலணியில் படலாம்" என்று.'
              },
              {
                'text': 'அணில் குட்டி நின்றுவிட்டு, "அப்படியானால் நான் என்ன செய்ய வேண்டும் நண்பா?" என்று கேட்டது.'
              },
              {
                'text': 'ரோசி கூறியது, "உமிழ வேண்டும் என்றால் கழிவறைக்குச் செல். அல்லது டிஷ்யூவைப் பயன்படுத்தி குப்பைத் தொட்டியில் போடு. பின்னர் சோப்பு போட்டுக் கைகளைக் கழுவு" என்று.'
              },
              {
                'text': 'அணில் குட்டி அப்படியே செய்தது. வகுப்பறையைச் சுத்தமாக வைத்திருந்ததற்காக அவனுக்கு ஒரு அழகான "Healthy Me" பதக்கம் கிடைத்தது!'
              },
              {
                'text': 'தரையில் உமிழ்வதால் சுற்றுச்சூழல் மற்றும் நண்பர்களுக்கு ஏற்படும் பாதிப்பு என்ன?',
                'choices': [
                  {
                    'text': 'சுற்றுச்சூழல் அழகாகும் மற்றும் நண்பர்கள் மகிழ்ச்சியடைவார்கள் ✨',
                    'feedback': 'இல்லை தங்கம், உமிழ்வதால் சுற்றுச்சூழல் அழுக்காகி நோய்கள் பரவும்.'
                  },
                  {
                    'text': 'சுற்றுச்சூழல் அழுக்காகி கிருமிகள் பரவும் 🦠',
                    'feedback': 'அருமை! கண்ட இடங்களில் உமிழாமல் சுத்தமாக வைத்திருப்பதால் நாம் அனைவரும் ஆரோக்கியமாக இருக்கலாம்.'
                  }
                ]
              }
            ]
          },
          'pages': [
            {
              'emoji': '🐿️🏫',
              'text':
                  'චූටි ලේන් පැටියා යාළුවොත් එක්ක පන්තියේ සෙල්ලම් කරමින් සිටියා. සෙල්ලම් කරන අතරතුර ලේන් පැටියා බිමට කෙළ ගසන්න හැදුවා.'
            },
            {
              'emoji': '🐰🚫',
              'text':
                  'ඒක දැක්ක එයාගේ හොඳම යාළුවා වුණ රෝසි හාවා පැටියා කිව්වා, "ලේන් පැටියෝ, එපා! බිමට කෙළ ගැහුවොත් ඒ තැන අපිරිසිදු වෙනවා. වෙන යාළුවෙක් ඒක අල්ලන්න හෝ සපත්තුවේ ගෑවෙන්න පුළුවන්" කියලා.'
            },
            {
              'emoji': '🐿️❓',
              'text':
                  'ලේන් පැටියා නැවතිලා ඇහුවා, "එහෙනම් මම මොකක්ද කරන්න ඕනේ යාළුවේ?" කියලා.'
            },
            {
              'emoji': '🧻🗑️',
              'text':
                  'රෝසි කිව්වා, "කෙළ දාන්න ඕනේ නම් වැසිකිළියට (washroom) යන්න. නැත්නම් ටිෂූ එකක් පාවිච්චි කරලා කුණු කූඩයට දාන්න. පස්සේ සබන් ගාලා අත් සෝදන්න" කියලා.'
            },
            {
              'emoji': '🥇🐿️',
              'text':
                  'ලේන් පැටියා ඒ විදිහටම කළා. එයාට පන්තිය පිරිසිදුව තැබූ නිසා ලස්සන "Healthy Me" පදක්කමක් (badge) ලැබුණා!'
            },
            {
              'emoji': '❓',
              'text':
                  'බිමට කෙළ ගැසීමෙන් පරිසරයට සහ අපේ යාළුවන්ට සිදුවන හානිය කුමක්ද?',
              'choices': [
                {
                  'text': 'පරිසරය ලස්සන වීම සහ යාළුවන් සතුටු වීම ✨',
                  'imagePath': 'assets/images/animals_and_behaviors/bunny_eating_sticker.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ පැටියෝ, කෙළ ගැසීමෙන් පරිසරය අපිරිසිදු වන අතර ලෙඩ රෝග පැතිරේ.'
                },
                {
                  'text': 'පරිසරය අපිරිසිදු වීම සහ විෂබීජ පැතිරීම 🦠',
                  'imagePath': 'assets/images/animals_and_behaviors/bunny_wash_sticker.png',
                  'isCorrect': true,
                  'feedback':
                      'නියමයි! හැමතැනම කෙළ නොගසා පිරිසිදුව තැබීමෙන් අප හැමෝම නිරෝගීව සිටී.'
                }
              ]
            }
          ]
        },
      ),
    ],
  ),
  // Module 22: Clean Belongings
  HealthModule(
    id: 'clean_belongings',
    title: 'Clean Belongings',
    sinhalaTitle: 'බඩුමුට්ටු පරිස්සම් කරමු',
    icon: '🎒',
    description: 'අපේ සෙල්ලම් බඩු සහ පොත්පත් පිරිසිදුව හා ආරක්ෂිතව තබා ගනිමු.',
    activities: [
      HealthActivity(
        id: 'clean_belongings_storybook',
        title: 'කතන්දරය: සෙල්ලම් බඩු කඩපු වඳුරු පැටියා 🐒',
        description: 'තමන්ගේ බඩුමුට්ටු ආරක්ෂා කරගැනීමේ පුරුද්ද.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, තමන්ගේ ආසම සෙල්ලම් බඩුව බිම දාලා කඩාගත්ත වඳුරු පැටියාගේ කතාව අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Monkey and the Broken Toy 🐒',
            'voicePrompt': 'Sweetheart, shall we listen to the story of the monkey who left his toy on the floor and broke it?',
            'pages': [
              {
                'text': 'Little monkey played with his favorite toy car and left it on the floor.'
              },
              {
                'text': 'Later while running, the monkey stepped on the car himself and it broke.'
              },
              {
                'text': 'Monkey was very sad and cried. Father came and fixed the car for him.'
              },
              {
                'text': 'From that day on, after playing, the monkey kept all his toys safely in the toy box.'
              },
              {
                'text': 'What should we do to save our toys and books from breaking or getting dirty?',
                'choices': [
                  {
                    'text': 'Keep them in the right place after playing 📦',
                    'feedback': 'Excellent! Keeping our things clean and safe is a very good habit.'
                  },
                  {
                    'text': 'Throw them anywhere 🏎️',
                    'feedback': 'No, doing this might break them or lose them.'
                  }
                ]
              }
            ]
          },
          'tamil': {
            'title': 'கதை: உடைந்த பொம்மையும் குரங்கு குட்டியும் 🐒',
            'voicePrompt': 'தங்கம், தனக்குப் பிடித்த பொம்மையைத் தரையில் போட்டு உடைத்துக் கொண்ட குரங்கு குட்டியின் கதையைக் கேட்போமா?',
            'pages': [
              {
                'text': 'சின்ன குரங்கு குட்டி தனக்குப் பிடித்த பொம்மை காரை விளையாடிவிட்டு அப்படியே தரையில் போட்டுவிட்டுச் சென்றது.'
              },
              {
                'text': 'பின்னர் ஓடிவரும்போது குரங்கு குட்டியේ காரை மிதித்ததால் அது உடைந்து போனது.'
              },
              {
                'text': 'குரங்கு குட்டி மிகவும் வருத்தப்பட்டு அழுதது. தந்தை வந்து காரைச் சரிசெய்து கொடுத்தார்.'
              },
              {
                'text': 'அன்று முதல், குரங்கு குட்டி விளையாடி முடிந்ததும் பொம்மைகள் அனைத்தையும் பெட்டியில் போட்டுப் பாதுகாத்தது.'
              },
              {
                'text': 'நமது பொம்மைகளும் பொத்தகங்களும் உடையாமல் அழுக்காகாமல் பாதுகாக்க நாம் என்ன செய்ய வேண்டும்?',
                'choices': [
                  {
                    'text': 'விளையாடி முடிந்ததும் அவற்றைச் சரியான இடத்தில் அடுக்கி வைப்பது 📦',
                    'feedback': 'அருமை! நமது பொருட்களைச் சுத்தமாகவும் பாதுகாப்பாகவும் வைத்திருப்பது ஒரு நல்ல பழக்கம்.'
                  },
                  {
                    'text': 'எங்கேயாவது வீசி எறிவது 🏎️',
                    'feedback': 'இல்லை, அப்படிச் செய்வதால் அவை உடையலாம் அல்லது தொலைந்து போகலாம்.'
                  }
                ]
              }
            ]
          },
          'pages': [
            {
              'emoji': '🐒🏎️',
              'text':
                  'චූටි වඳුරු පැටියා එයාගේ ආසම සෙල්ලම් කාර් එකෙන් සෙල්ලම් කරලා ඒක බිමම දාලා ගියා.'
            },
            {
              'emoji': '🐒💥',
              'text':
                  'පස්සේ දුවගෙන එනකොට වඳුරු පැටියාටම කාර් එක පෑගිලා ඒක කැඩිලා ගියා.'
            },
            {
              'emoji': '🐒😭',
              'text':
                  'වඳුරු පැටියා ගොඩක් දුක් වෙලා ඇඬුවා. තාත්තා ඇවිත් කාර් එක හදලා දුන්නා.'
            },
            {
              'emoji': '🐒📦',
              'text':
                  'එදා ඉඳන් වඳුරු පැටියා සෙල්ලම් කරලා ඉවර වුණාම සෙල්ලම් බඩු ඔක්කොම පෙට්ටියට දාලා පරිස්සම් කළා.'
            },
            {
              'emoji': '❓',
              'text':
                  'අපේ සෙල්ලම් බඩු සහ පොත්පත් කැඩීමෙන් හා අපිරිසිදු වීමෙන් බේරා ගැනීමට අප කළ යුත්තේ කුමක්ද?',
              'choices': [
                {
                  'text': 'සෙල්ලම් කර අවසන් වූ පසු ඒවා නිසි තැනක අසුරා තැබීම 📦',
                  'imagePath': 'assets/images/items_and_objects/item_clean_toybox.png',
                  'isCorrect': true,
                  'feedback':
                      'නියමයි! අපේ දේවල් පිරිසිදුව හා ආරක්ෂිතව තබා ගැනීම ඉතා හොඳ පුරුද්දක්.'
                },
                {
                  'text': 'ඕනෑම තැනක විසි කර දැමීම 🏎️',
                  'imagePath': 'assets/images/items_and_objects/item_scattered_toys.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ, එසේ කිරීමෙන් ඒවා කැඩී යාමට හෝ නැතිවී යාමට ඉඩ ඇත.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'clean_belongings_books_storybook',
        title: 'කතන්දරය: පොත් ඉරාගත් පූස් පැටියා 🐱',
        description: 'පොත්පත් පරිස්සම් කිරීමේ පුරුද්ද.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, තමන්ගේ කතන්දර පොත බිම දාලා ඉරාගත්ත පූස් පැටියාගේ කතාව අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Kitten and Torn Book 🐱',
            'voicePrompt': 'Sweetheart, shall we listen to the story of the kitten who left his storybook on the floor and tore it?',
            'pages': [
              {
                'text': 'Little kitten read a storybook and went to sleep leaving it on the floor.'
              },
              {
                'text': 'A puppy running by stepped on the book and tore the pages.'
              },
              {
                'text': 'When the kitten woke up in the morning, his favorite book was torn. He felt very sad.'
              },
              {
                'text': 'From that day on, after reading, the kitten kept his books neatly on the shelf.'
              },
              {
                'text': 'What should we do with books after we finish reading them?',
                'choices': [
                  {
                    'text': 'Keep them neatly on a bookshelf or table 📚',
                    'feedback': 'Exactly right! Doing this saves books from tearing or getting dirty.'
                  },
                  {
                    'text': 'Leave them on the floor where we read 📖',
                    'feedback': 'No, leaving them on the floor can make them get stepped on, torn, or dirty.'
                  }
                ]
              }
            ]
          },
          'tamil': {
            'title': 'கதை: கிழிந்த புத்தகமும் பூனைக்குட்டியும் 🐱',
            'voicePrompt': 'தங்கம், தன் கதைப் புத்தகத்தைத் தரையில் போட்டுக் கிழித்துக் கொண்ட பூனைக்குட்டியின் கதையைக் கேட்போமா?',
            'pages': [
              {
                'text': 'சின்ன பூனைக்குட்டி கதைப் புத்தகத்தைப் படித்துவிட்டு அதைத் தரையிலேயே போட்டுவிட்டு உறங்கச் சென்றது.'
              },
              {
                'text': 'அங்கிருந்து ஓடிவந்த நாய்க்குட்டி மிதித்ததால் புத்தகத்தின் பக்கங்கள் கிழிந்து போயின.'
              },
              {
                'text': 'பூனைக்குட்டி காலையில் எழுந்து பார்க்கும்போது தனக்குப் பிடித்த புத்தகம் கிழிந்திருந்தது. அது மிகவும் வருத்தப்பட்டது.'
              },
              {
                'text': 'அன்று முதல், பூனைக்குட்டி படித்து முடிந்ததும் புத்தகங்களை அழகாகத் தட்டில் (shelf) அடுக்கிப் பாதுகாத்தது.'
              },
              {
                'text': 'புத்தகங்களைப் படித்து முடித்த பிறகு நாம் என்ன செய்ய வேண்டும்?',
                'choices': [
                  {
                    'text': 'புத்தகத் தட்டில் அல்லது மேசையில் ஒழுங்காக வைப்பது 📚',
                    'feedback': 'சரியாகச் சொன்னாய்! அப்படிச் செய்வதால் புத்தகங்கள் கிழிவதையும் அழுக்காவதையும் தடுக்கலாம்.'
                  },
                  {
                    'text': 'படித்த இடத்திலேயே தரையில் போட்டுச் செல்வது 📖',
                    'feedback': 'இல்லை, தரையில் போடுவதால் புத்தகங்கள் மிதிபட்டு கிழியலாம் அல்லது அழுக்காகலாம்.'
                  }
                ]
              }
            ]
          },
          'pages': [
            {
              'emoji': '🐱📖',
              'text':
                  'චූටි පූස් පැටියා කතන්දර පොතක් කියවලා ඒක බිමම දාලා නිදාගන්න ගියා.'
            },
            {
              'emoji': '🐱🐕',
              'text':
                  'එතනින් දුවගෙන ආපු බලු පැටියාට පෑගිලා පොතේ පිටු ඉරිලා ගියා.'
            },
            {
              'emoji': '🐱😭',
              'text':
                  'පූස් පැටියා උදේ නැගිටලා බලනකොට ආසම පොත ඉරිලා. එයාට ගොඩක් දුක හිතුණා.'
            },
            {
              'emoji': '🐱📚',
              'text':
                  'එදා ඉඳන් පූස් පැටියා පොත් කියවලා ඉවර වුණාම ලස්සනට රාක්කයෙන් තියලා පරිස්සම් කළා.'
            },
            {
              'emoji': '❓',
              'text':
                  'අප පොත් කියවා අවසන් වූ පසු ඒවාට කුමක් කළ යුතුද?',
              'choices': [
                {
                  'text': 'පොත් රාක්කයක හෝ මේසයක් මත පිළිවෙලට තැබීම 📚',
                  'imagePath': 'assets/images/animals_and_behaviors/cat_reading_lamp.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! එසේ කිරීමෙන් පොත් ඉරීමෙන් හා අපිරිසිදු වීමෙන් බේරාගත හැක.'
                },
                {
                  'text': 'කියවූ තැනම බිම දමා යාම 📖',
                  'imagePath': 'assets/images/items_and_objects/item_angry_wild_cat.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ, බිම දැමීමෙන් පොත් පෑගී ඉරී යාමට හෝ කුණු වීමට පුළුවන්.'
                }
              ]
            }
          ]
        },
      ),
    ],
  ),
  
  // Module 23: Clean Surroundings (Room)
  HealthModule(
    id: 'clean_room',
    title: 'Clean Room',
    sinhalaTitle: 'පිරිසිදු කාමරය',
    icon: '🧹',
    description: 'අපේ කාමරය සහ වටපිටාව පිරිසිදුව තබා ගනිමු.',
    activities: [
      HealthActivity(
        id: 'clean_room_storybook',
        title: 'කතන්දරය: අපිරිසිදු කාමරය සහ හාවා 🐰',
        description: 'තම කාමරය අස්පස් කර පිරිසිදුව තබා ගැනීම.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, කාමරය අපිරිසිදු නිසා තමන්ගේ ආසම පොත හොයාගන්න බැරිවුණ හාවා පැටියාගේ කතාව අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Messy Room and Bunny 🐰',
            'voicePrompt': 'Sweetheart, shall we listen to the story of the bunny who couldn\'t find his favorite book because his room was messy?',
            'pages': [
              {
                'text': 'Little bunny\'s room had clothes and books scattered everywhere. The room was very messy.'
              },
              {
                'text': 'One day, bunny wanted to find his favorite storybook. But because the room was messy, he couldn\'t find it.'
              },
              {
                'text': 'Bunny worked with his mother to fold the clothes and put the books on the shelf.'
              },
              {
                'text': 'After cleaning the room, he found the storybook easily. Now the room is very beautiful!'
              },
              {
                'text': 'Why is it important to always tidy and clean our room?',
                'choices': [
                  {
                    'text': 'Because diseases and insects can breed in a dirty room 🚫',
                    'feedback': 'That\'s true, but try to find the best answer.'
                  },
                  {
                    'text': 'Because a clean room is beautiful and we can easily find things we need ✨',
                    'feedback': 'Exactly right! Being in a clean environment is very good for health and mind.'
                  }
                ]
              }
            ]
          },
          'tamil': {
            'title': 'கதை: அழுக்கான அறையும் முயலும் 🐰',
            'voicePrompt': 'தங்கம், அறை அழுக்காக இருந்ததால் தனக்குப் பிடித்த புத்தகத்தைக் கண்டுபிடிக்க முடியாமல் போன முயல் குட்டியின் கதையைக் கேட்போமா?',
            'pages': [
              {
                'text': 'சின்ன முயல் குட்டியின் அறை முழுவதும் ஆடைகளும் புத்தகங்களும் சிதறிக்கிடந்தன. அறை மிகவும் அழுக்காக இருந்தது.'
              },
              {
                'text': 'ஒரு நாள், முயல் குட்டிக்குத் தனக்குப் பிடித்த கதைப் புத்தகத்தைக் கண்டுபிடிக்க வேண்டும் போல் இருந்தது. ஆனால் அறை ஒழுங்கற்று இருந்ததால் அவனால் அதைக் கண்டுபிடிக்க முடியவில்லை.'
              },
              {
                'text': 'முயல் குட்டி தன் அம்மாவுடன் சேர்ந்து ஆடைகளை மடித்து வைத்து, புத்தகங்களைத் தட்டில் (shelf) அடுக்கியது.'
              },
              {
                'text': 'அறையைச் சுத்தம் செய்த பிறகு கதைப் புத்தகத்தை எளிதாகக் கண்டுபிடித்தது. இப்போது அறை மிகவும் அழகாக இருக்கிறது!'
              },
              {
                'text': 'நமது அறையை எப்போதும் ஒழுங்குபடுத்திச் சுத்தமாக வைத்திருப்பது ஏன் முக்கியம்?',
                'choices': [
                  {
                    'text': 'அழுக்கான அறையில் நோய்களும் பூச்சிகளும் பெருகக்கூடும் என்பதால் 🚫',
                    'feedback': 'அது உண்மைதான், ஆனால் சரியான விடையைத் தேர்ந்தெடுக்க முயற்சி செய்.'
                  },
                  {
                    'text': 'சுத்தமான அறை அழகாக இருக்கும் மற்றும் நமக்குத் தேவையான பொருட்களை எளிதாகக் கண்டுபிடிக்க முடியும் என்பதால் ✨',
                    'feedback': 'சரியாகச் சொன்னாய்! சுத்தமான சூழலில் இருப்பது ஆரோக்கியத்திற்கும் மனத்திற்கும் மிகவும் நல்லது.'
                  }
                ]
              }
            ]
          },
          'pages': [
            {
              'emoji': '🐰👗',
              'text':
                  'චූටි හාවා පැටියාගේ කාමරය පුරාම ඇඳුම් සහ පොත්පත් විසිරිලා තිබුණේ. කාමරය ගොඩක් අපිරිසිදුයි.'
            },
            {
              'emoji': '🐰📖',
              'text':
                  'දවසක් හාවාට එයාගේ ආසම කතන්දර පොත හොයාගන්න ඕනේ වුණා. ඒත් කාමරේ අවුල් නිසා හොයාගන්න බැරි වුණා.'
            },
            {
              'emoji': '🐰🧹',
              'text':
                  'හාවා පැටියා අම්මත් එක්ක එකතු වෙලා කාමරයේ ඇඳුම් නමලා තියලා, පොත් ටික රාක්කයට දැම්මා.'
            },
            {
              'emoji': '🐰✨',
              'text':
                  'කාමරය පිරිසිදු කළාට පස්සේ කතන්දර පොත ලේසියෙන්ම හොයාගත්තා. දැන් කාමරය ගොඩක් ලස්සනයි!'
            },
            {
              'emoji': '❓',
              'text':
                  'අපේ කාමරය නිතරම අස්පස් කර පිරිසිදුව තබා ගැනීම වැදගත් වන්නේ ඇයි?',
              'choices': [
                {
                  'text': 'අපිරිසිදු කාමරයක ලෙඩ රෝග සහ කෘමීන් බෝ විය හැකි නිසා 🚫',
                  'imagePath': 'assets/images/home_games/cluttered_room_pink.png',
                  'isCorrect': false,
                  'feedback':
                      'ඒක ඇත්ත, ඒත් නිවැරදිම පිළිතුර තෝරන්න බලන්න.'
                },
                {
                  'text': 'පිරිසිදු කාමරයක් ලස්සන වන අතර අපට අවශ්‍ය දේවල් පහසුවෙන් සොයාගත හැකි නිසා ✨',
                  'imagePath': 'assets/images/home_games/living_room_bg_new.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! පිරිසිදු වටපිටාවක සිටීම සෞඛ්‍යයටත්, මනසටත් ඉතා හොඳයි.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'clean_room_bugs_storybook',
        title: 'කතන්දරය: කූඹි ආපු ඌරු පැටියාගේ කාමරය 🐷',
        description: 'කෑම කා කාමරය අපිරිසිදු නොකිරීම.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, කාමරේ පුරාම කෑම කොළ දාලා කූඹි කාපු ඌරු පැටියාගේ කතාව අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Piggy\'s Room with Ants 🐷',
            'voicePrompt': 'Sweetheart, shall we listen to the story of the piggy whose bed got infested with ants because he ate in his room?',
            'pages': [
              {
                'text': 'Little piggy sat on the bed and ate toffees, leaving all the wrappers on the bed.'
              },
              {
                'text': 'After a while, a group of ants came onto the bed to get the toffee wrappers.'
              },
              {
                'text': 'The piggy came to sleep and was bitten by ants, hurting him a lot.'
              },
              {
                'text': 'Piggy quickly cleaned the bed and the room, removing all the trash. Now there are no ants in the room!'
              },
              {
                'text': 'What happens when we eat in our room and throw wrappers and crumbs on the floor?',
                'choices': [
                  {
                    'text': 'The room becomes beautiful 🍬',
                    'feedback': 'No, throwing wrappers makes the room dirty.'
                  },
                  {
                    'text': 'Ants, cockroaches and other bugs can come and trouble us 🐜',
                    'feedback': 'Excellent! That\'s why keeping the room clean after eating is very important.'
                  }
                ]
              }
            ]
          },
          'tamil': {
            'title': 'கதை: எறும்புகள் வந்த பன்றிக்குட்டியின் அறை 🐷',
            'voicePrompt': 'தங்கம், அறையில் உணவுப் பொதிகளைப் போட்டு எறும்புகளிடம் கடி வாங்கிய பன்றிக்குட்டியின் கதையைக் கேட்போமா?',
            'pages': [
              {
                'text': 'சின்ன பன்றிக்குட்டி கட்டிலில் அமர்ந்து மிட்டாய்களைச் சாப்பிட்டுவிட்டு, பொதிகள் அனைத்தையும் கட்டிலிலேயே போட்டது.'
              },
              {
                'text': 'சிறிது நேரத்தில் மிட்டாய் பொதிகளுக்காக எறும்பு கூட்டம் கட்டிலுக்கு வந்தது.'
              },
              {
                'text': 'உறங்க வந்த பன்றிக்குட்டியை எறும்புகள் கடித்ததால் அதற்கு மிகவும் வலித்தது.'
              },
              {
                'text': 'பன்றிக்குட்டி விரைவாகக் கட்டிலையும் அறையையும் சுத்தம் செய்து குப்பைகள் அனைத்தையும் அகற்றியது. இப்போது அறையில் எறும்புகள் இல்லை!'
              },
              {
                'text': 'நமது அறையில் சாப்பிட்டுவிட்டுப் பொதிகளையும் துண்டுகளையும் தரையில் போடுவதால் என்ன நடக்கும்?',
                'choices': [
                  {
                    'text': 'அறை அழகாகும் 🍬',
                    'feedback': 'இல்லை, பொதிகளைத் தரையில் போடுவதால் அறை அழுக்காகும்.'
                  },
                  {
                    'text': 'எறும்புகள், கரப்பான்கள் போன்ற பூச்சிகள் வந்து நமக்குத் தொந்தரவு தரலாம் 🐜',
                    'feedback': 'அருமை! அதனால்தான் சாப்பிட்ட பிறகு அறையைச் சுத்தமாக வைத்திருப்பது மிகவும் முக்கியம்.'
                  }
                ]
              }
            ]
          },
          'pages': [
            {
              'emoji': '🐷🍬',
              'text':
                  'චූටි ඌරු පැටියා ඇඳ උඩ ඉඳගෙන ටොෆි කාලා කොළ ඔක්කොම ඇඳ උඩම දැම්මා.'
            },
            {
              'emoji': '🐜🛏️',
              'text':
                  'ටික වෙලාවකින් ටොෆි කොළ වලට කූඹි රංචුවක්ම ඇඳට ආවා.'
            },
            {
              'emoji': '🐷🐜',
              'text':
                  'නිදාගන්න ආපු ඌරු පැටියාව කූඹි කාලා එයාට ගොඩක් රිදුණා.'
            },
            {
              'emoji': '🐷🧹',
              'text':
                  'ඌරු පැටියා ඉක්මනට ඇඳයි කාමරෙයි පිරිසිදු කරලා කුණු ඔක්කොම අයින් කළා. දැන් කාමරේ කූඹි නැහැ!'
            },
            {
              'emoji': '❓',
              'text':
                  'අපේ කාමරයේ කෑම කා කොළ සහ කැබලි බිම දැමීමෙන් කුමක් සිදුවේද?',
              'choices': [
                {
                  'text': 'කාමරය ලස්සන වේ 🍬',
                  'imagePath': 'assets/images/home_games/cluttered_room_bg.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ, කෑම කොළ බිම දැමීමෙන් කාමරය අපිරිසිදු වේ.'
                },
                {
                  'text': 'කූඹීන්, කැරපොත්තන් වැනි සතුන් පැමිණ අපට කරදර විය හැක 🐜',
                  'imagePath': 'assets/images/animals_and_behaviors/bear_screen_bed.png',
                  'isCorrect': true,
                  'feedback':
                      'නියමයි! ඒ නිසා කෑම කෑ පසු කාමරය පිරිසිදුව තබා ගැනීම ඉතා වැදගත්.'
                }
              ]
            }
          ]
        },
      ),
    ],
  ),

  // Module 24: Garbage Disposal
  HealthModule(
    id: 'garbage_disposal',
    title: 'Garbage Disposal',
    sinhalaTitle: 'කසළ බඳුනට දමමු',
    icon: '🗑️',
    description: 'කසළ නිසි පරිදි බැහැර කර පරිසරය රකිමු.',
    activities: [
      HealthActivity(
        id: 'garbage_disposal_storybook',
        title: 'කතන්දරය: කෙසෙල් ලෙල්ල සහ අලි පැටියා 🐘',
        description: 'කුණු කූඩයට පමණක් කසළ දැමීම.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, කෙසෙල් ලෙල්ලක් බිමට විසි කරලා යාළුවෙක්ට කරදරයක් කරපු අලි පැටියාගේ කතාව අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Squirrel and the Trash Bin 🐿️',
            'voicePrompt': 'Sweetheart, shall we hear the story of the squirrel who learned to separate plastic and paper garbage?',
            'pages': [
              {
                'text': 'The little squirrel ate biscuits and sweets, throwing all wrappers in the garden.'
              },
              {
                'text': 'Rosie rabbit came and showed him two bins: a blue one for plastics and a green one for organic waste.'
              },
              {
                'text': 'Squirrel learned that throwing garbage correctly helps recycle and keeps the garden clean.'
              },
              {
                'text': 'From that day, he always separated trash and put it in the right bin.'
              },
              {
                'text': 'What should we do with dry plastic wrappers and papers?',
                'choices': [
                  {
                    'text': 'Throw them in the recycling or plastic bin 🗑️',
                    'feedback': 'Exactly right! Sorting waste protects nature and keeps the environment clean.'
                  },
                  {
                    'text': 'Throw them in the garden or on the lawn 🚫',
                    'feedback': 'No! Plastic does not decay and pollutes the earth.'
                  }
                ]
              }
            ]
          },
          'tamil': {
            'title': 'கதை: அணில் குட்டியும் குப்பைத் தொட்டியும் 🐿️',
            'voicePrompt': 'தங்கம், பிளாஸ்டிக் மற்றும் காகிதக் குப்பைகளைப் பிரித்துப் போடக் கற்றுக் கொண்ட அணில் குட்டியின் கதையைக் கேட்போமா?',
            'pages': [
              {
                'text': 'சின்ன அணில் குட்டி பிஸ்கட் மற்றும் மிட்டாய்களைச் சாப்பிட்டுவிட்டு, பொதிகள் அனைத்தையும் தோட்டத்தில் வீசியது.'
              },
              {
                'text': 'ரோசி முயல் வந்து அவனுக்கு இரண்டு தொட்டிகளைக் காட்டியது: பிளாஸ்டிக்குகளுக்கு நீல நிறத் தொட்டியும், மட்கும் குப்பைகளுக்குப் பச்சை நிறத் தொட்டியும்.'
              },
              {
                'text': 'சரியான முறையில் குப்பைகளைப் போடுவது மறுசுழற்சிக்கு உதவுவதுடன் தோட்டத்தையும் சுத்தமாக வைத்திருக்கும் என்பதை அணில் புரிந்துகொண்டது.'
              },
              {
                'text': 'அன்று முதல், அது எப்போதும் குப்பைகளைப் பிரித்துச் சரியான தொட்டியில் போட்டது.'
              },
              {
                'text': 'உலர்வான பிளாஸ்டிக் பொதிகள் மற்றும் காகிதங்களை நாம் என்ன செய்ய வேண்டும்?',
                'choices': [
                  {
                    'text': 'மறுசுழற்சி அல்லது பிளாஸ்டிக் தொட்டியில் போடுவது 🗑️',
                    'feedback': 'மிகவும் சரி! குப்பைகளைப் பிரித்துப் போடுவது இயற்கையைப் பாதுகாப்பதுடன் சுற்றுப்புறத்தையும் சுத்தமாக வைத்திருக்கும்.'
                  },
                  {
                    'text': 'தோட்டத்திலோ அல்லது புல்வெளியிலோ வீசுவது 🚫',
                    'feedback': 'இல்லை! பிளாஸ்டிக் மட்காது என்பதால் பூமியை மாசுபடுத்தும்.'
                  }
                ]
              }
            ]
          },
          'pages': [
            {
              'emoji': '🐘🍌',
              'text':
                  'චූටි අලි පැටියා කෙසෙල් ගෙඩියක් කාලා ලෙල්ල පාර අයිනේ බිමට විසි කළා.'
            },
            {
              'emoji': '🐒💥',
              'text':
                  'ටික වෙලාවකින් දුවගෙන ආපු වඳුරු පැටියාගේ පය කෙසෙල් ලෙල්ලේ ලිස්සලා ගිහින් බිම වැටුණා.'
            },
            {
              'emoji': '🐘😢',
              'text':
                  'අලි පැටියාට ගොඩක් දුක හිතුණා. එයා වඳුරු පැටියාව නැගිට්ටවලා සමාව ගත්තා.'
            },
            {
              'emoji': '🐘🗑️',
              'text':
                  'අලි පැටියා කෙසෙල් ලෙල්ල අරගෙන ගිහින් කසළ බඳුනට දැම්මා. එදා ඉඳන් කවදාවත් කුණු බිම දැම්මේ නැහැ.'
            },
            {
              'emoji': '❓',
              'text':
                  'අප කෑම කා අවසන් වූ පසු ඉතුරු වන දේවල් සහ කොළ කැබලි දැමිය යුත්තේ කොතැනටද?',
              'choices': [
                {
                  'text': 'පාරට, මිදුලට හෝ බිමට විසි කිරීම 🍌',
                  'imagePath': 'assets/images/animals_and_behaviors/monkey_littering.png',
                  'isCorrect': false,
                  'feedback':
                      'අපොයි නැහැ, එසේ කිරීමෙන් අන් අයට අනතුරු විය හැකි අතර පරිසරයද අපිරිසිදු වේ.'
                },
                {
                  'text': 'නිතරම නිසි කසළ බඳුනකට දැමීම 🗑️',
                  'imagePath': 'assets/images/animals_and_behaviors/monkey_trash_bin.png',
                  'isCorrect': true,
                  'feedback':
                      'නියමයි! කසළ නිවැරදිව බැහැර කිරීමෙන් අපේ පරිසරය ලස්සනට තියාගන්න පුළුවන්.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'garbage_disposal_pond_storybook',
        title: 'කතන්දරය: විල අපිරිසිදු කළ තාරා පැටියා 🦆',
        description: 'ජලයට සහ පරිසරයට කසළ නොදැමීම.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, ලස්සන විලට ප්ලාස්ටික් බෝතල් විසි කරපු තාරා පැටියාගේ කතාව අහමුද?',
        gameData: {
          'english': {
            'title': 'Story: Fish in the Dirty Pond 🐟',
            'voicePrompt': 'Sweetheart, shall we hear the story of the fish who got sick because people threw trash into the pond?',
            'pages': [
              {
                'text': 'Little fish lived happily in a clear pond in the village.'
              },
              {
                'text': 'People started throwing plastic bottles and garbage bags into the pond, making it very dirty.'
              },
              {
                'text': 'The little fish couldn\'t breathe properly and got sick. He asked the villagers for help.'
              },
              {
                'text': 'The villagers realized their mistake, cleaned the pond, and promised never to throw garbage in water.'
              },
              {
                'text': 'What happens when we throw trash or plastics into ponds and rivers?',
                'choices': [
                  {
                    'text': 'The water gets polluted and aquatic animals get sick or die 🦠',
                    'feedback': 'Exactly right! Water pollution harms fish and other living beings.'
                  },
                  {
                    'text': 'It makes the pond beautiful and fish happy 🚫',
                    'feedback': 'No! Garbage pollutes the water and kills the fish.'
                  }
                ]
              }
            ]
          },
          'tamil': {
            'title': 'கதை: அழுக்கான குளத்து மீன் 🐟',
            'voicePrompt': 'தங்கம், மக்கள் குளத்தில் குப்பை போட்டதால் நோய்வாய்ப்பட்ட மீனின் கதையைக் கேட்போமா?',
            'pages': [
              {
                'text': 'சின்ன மீன் கிராமத்தில் இருந்த தெளிவான குளத்தில் மகிழ்ச்சியாக வாழ்ந்தது.'
              },
              {
                'text': 'மக்கள் குளத்திற்குள் பிளாஸ்டிக் பாட்டில்களையும் குப்பைப்பைகளையும் வீசத் தொடங்கியதால் குளம் மிகவும் அழுக்காகியது.'
              },
              {
                'text': 'சின்ன மீனால் சரியாக சுவாசிக்க முடியாமல் நோய்வாய்ப்பட்டது. அது கிராம மக்களிடம் உதவி கேட்டது.'
              },
              {
                'text': 'கிராம மக்கள் தங்கள் தவறை உணர்ந்து, குளத்தைச் சுத்தம் செய்து, இனி தண்ணீரில் குப்பை போடுவதில்லை என்று உறுதியளித்தனர்.'
              },
              {
                'text': 'குளங்கள் மற்றும் ஆறுகளில் குப்பைகள் அல்லது பிளாஸ்டிக்குகளை வீசுவதால் என்ன நடக்கும்?',
                'choices': [
                  {
                    'text': 'தண்ணீர் மாசுபட்டு நீர்வாழ் விலங்குகள் நோய்வாய்ப்படும் அல்லது இறக்கும் 🦠',
                    'feedback': 'மிகவும் சரி! நீர் மாசுபாடு மீன்கள் மற்றும் இதர உயிரினங்களுக்குப் பெரும் தீங்கை விளைவிக்கும்.'
                  },
                  {
                    'text': 'அது குளத்தை அழகாக்கி மீன்களை மகிழ்ச்சியாக்கும் 🚫',
                    'feedback': 'இல்லை! குப்பைகள் தண்ணீரை மாசுபடுத்தி மீன்களைக் கொன்றுவிடும்.'
                  }
                ]
              }
            ]
          },
          'pages': [
            {
              'emoji': '🦆🧃',
              'text':
                  'චූටි තාරා පැටියා බීම එකක් බීලා ප්ලාස්ටික් බෝතලේ විලට විසි කළා.'
            },
            {
              'emoji': '🐟🤒',
              'text':
                  'විලේ හිටපු මාළු යාළුවන්ට ඒ ප්ලාස්ටික් බෝතලේ නිසා ගොඩක් අමාරු වුණා.'
            },
            {
              'emoji': '🦆😢',
              'text':
                  'මාළු යාළුවෝ ලෙඩ වෙලා ඉන්නවා දැකලා තාරා පැටියාට ගොඩක් දුක හිතුණා.'
            },
            {
              'emoji': '🦆🗑️',
              'text':
                  'තාරා පැටියා ඉක්මනට විලේ තිබුණු බෝතල් ඔක්කොම අරන් කුණු කූඩයට දැම්මා.'
            },
            {
              'emoji': '❓',
              'text':
                  'ගංගා, ඇළ දොළ හෝ පරිසරයට ප්ලාස්ටික් වැනි කසළ දැමීම සුදුසුද?',
              'choices': [
                {
                  'text': 'ඔව්, එයින් ජලය ලස්සන වේ 🧃',
                  'imagePath': 'assets/images/items_and_objects/item_dirty_flowerpot.png',
                  'isCorrect': false,
                  'feedback':
                      'අපොයි නැහැ, ජලයට කසළ දැමීමෙන් එහි සිටින සතුන්ට හානි සිදුවේ.'
                },
                {
                  'text': 'නැත, කසළ සෑමවිටම කසළ බඳුනකටම දැමිය යුතුය 🗑️',
                  'imagePath': 'assets/images/items_and_objects/item_clean_flowerpot.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! ජලය සහ පරිසරය ආරක්ෂා කිරීම අප සැමගේ යුතුකමක්.'
                }
              ]
            }
          ]
        },
      ),
    ],
  ),
];
