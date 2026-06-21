const fs = require('fs');

const FILE_PATH = 'lib/features/healthy_me/data/healthy_me_data.dart';
let content = fs.readFileSync(FILE_PATH, 'utf8');

const translations = {
  "handwash_storybook": {
    "title": "Story: Clean Bunny 🐰",
    "voicePrompt": "Sweetheart, shall we read the story of the bunny who forgot to wash his hands after playing today?",
    "pages": [
      {
        "text": "The little bunny came home in the evening after playing in the yard with his friends."
      },
      {
        "text": "But because he played, both of the bunny's hands were muddy and full of germs."
      },
      {
        "text": "When he tried to eat without washing his hands, his mother said, 'First wash your hands with soap and then come.'"
      },
      {
        "text": "The bunny applied soap and washed both his hands well. All the germs were washed away with the water!"
      },
      {
        "text": "What should the bunny do first after coming back from playing in the yard, before eating?",
        "choices": [
          {
            "text": "Eat quickly 🍌",
            "feedback": "No sweetheart, eating with dirty hands can give you a stomachache."
          },
          {
            "text": "Wash hands with soap 🧼",
            "feedback": "Very good! Washing hands with soap is the correct way."
          }
        ]
      }
    ]
  },
  "handwash_dirty_hands_storybook": {
    "title": "Story: Dirty Hands and Stomachache 🤢",
    "voicePrompt": "Sweetheart, shall we hear what happened to the bunny who ate without washing his hands after playing?",
    "pages": [
      {
        "text": "The little bunny played ball and dug sand hills in the yard with his sister."
      },
      {
        "text": "The bunny's hands were covered with dirt and dark germs."
      },
      {
        "text": "The bunny tried to eat a sandwich from the living room without washing his hands."
      },
      {
        "text": "His sister held his hands and washed them well with soap and water. Now his hands are clean!"
      },
      {
        "text": "What kind of illness can we get if we eat with dirty hands?",
        "choices": [
          {
            "text": "Severe stomachache 🤢",
            "feedback": "Exactly right! Germs from dirty hands can go to the stomach and cause stomachaches."
          },
          {
            "text": "Earache 👂",
            "feedback": "No sweetheart, eating with dirty hands causes a stomachache."
          }
        ]
      }
    ]
  },
  "handwash_steps_sequence": {
    "title": "Activity: Handwashing Steps 🧼",
    "voicePrompt": "Sweetheart, shall we arrange the correct steps of washing hands in order?",
    "steps": [
      {"id": "step1", "text": "Wet both hands with water and apply soap. 🧼"},
      {"id": "step2", "text": "Rub palms and fingers together thoroughly. 🖐️"},
      {"id": "step3", "text": "Clean nails and the back of the hands. ✨"},
      {"id": "step4", "text": "Rinse hands well under clean water. 💦"},
      {"id": "step5", "text": "Wipe and dry hands with a clean towel. 🧣"}
    ]
  },
  "brush_teeth_storybook": {
    "title": "Story: Lazy Lion Cub 🦁",
    "voicePrompt": "Sweetheart, shall we listen to the story of the lion cub who got a toothache because he was too lazy to brush his teeth?",
    "pages": [
      {
        "text": "The lion cub used to eat sweet candies every night and go to sleep without brushing his teeth."
      },
      {
        "text": "One morning when the lion cub woke up, his tooth started to ache badly due to cavities."
      },
      {
        "text": "Doctor Elephant uncle told him, 'If you brush your teeth in the morning and at night, they won't hurt' and taught him how to brush."
      },
      {
        "text": "From that day, the lion cub brushed his teeth morning and night without fail. Now he has beautiful white teeth!"
      },
      {
        "text": "How many times a day should we brush our teeth to keep them healthy and strong?",
        "choices": [
          {
            "text": "Only once 🪥",
            "feedback": "No sweetheart, once a day is not enough. To protect your teeth well, you need to brush once more."
          },
          {
            "text": "Twice (morning and night) 🪥🪥",
            "feedback": "Great! We must brush our teeth every morning after waking up and every night before going to bed."
          }
        ]
      }
    ]
  },
  "brush_teeth_dentist_storybook": {
    "title": "Story: Dentist Rabbit and Carrots 🥕",
    "voicePrompt": "Sweetheart, shall we listen to the story of Rosie rabbit who hesitated to brush her teeth and got a toothache?",
    "pages": [
      {
        "text": "Rosie rabbit loved to eat carrots every day, but she was lazy to brush her teeth."
      },
      {
        "text": "One day while chewing a carrot, Rosie's tooth started to hurt badly."
      },
      {
        "text": "Mother took Rosie to Dentist Owl. The doctor cleaned the tooth and put medicine."
      },
      {
        "text": "The doctor said brushing twice a day makes teeth strong. Rosie happily brushed her teeth."
      },
      {
        "text": "What will happen to our teeth if we eat sweet candies and chocolates too often?",
        "choices": [
          {
            "text": "Teeth become white and beautiful ✨",
            "feedback": "No sweetheart, sweet foods do not make teeth white."
          },
          {
            "text": "Teeth decay and get cavities 🦷",
            "feedback": "Great! Sweet foods cause teeth to decay, so we should brush twice a day."
          }
        ]
      }
    ]
  },
  "brush_teeth_steps_sequence": {
    "title": "Activity: Brushing Steps 🪥",
    "voicePrompt": "Sweetheart, shall we arrange the tooth brushing steps in the correct order?",
    "steps": [
      {"id": "step1", "text": "Put a pea-sized amount of toothpaste on the toothbrush. 🪥"},
      {"id": "step2", "text": "Brush front, back, and chewing surfaces of teeth. 🦷"},
      {"id": "step3", "text": "Gently brush the tongue for fresh breath. 👅"},
      {"id": "step4", "text": "Rinse mouth thoroughly with water and spit it out. 💦"},
      {"id": "step5", "text": "Wash the toothbrush and keep it in a clean place. 🪥"}
    ]
  },
  "healthy_food_storybook": {
    "title": "Story: The Mouse with a Bloated Stomach 🐭",
    "voicePrompt": "Sweetheart, shall we listen to the story of the mouse who got a stomachache after eating only sweet foods?",
    "pages": [
      {
        "text": "The little mouse loved to eat only sweet donuts, chocolate, and sugary drinks every day."
      },
      {
        "text": "He disliked and avoided eating the vegetables, fruits, and healthy rice his mother made."
      },
      {
        "text": "One night, the mouse got a severe stomachache, his stomach bloated, and he started crying."
      },
      {
        "text": "Doctor uncle told him to eat healthy food. From that day, the mouse ate fruits, milk, and vegetables."
      },
      {
        "text": "What kind of food should we eat most to make our body strong and grow healthy?",
        "choices": [
          {
            "text": "Donuts, candies, and soft drinks 🍩🍬🥤",
            "feedback": "No, eating those often will ruin your teeth and cause stomachaches."
          },
          {
            "text": "Vegetables, fruits, rice, and milk 🥦🍎🍚🥛",
            "feedback": "Very good! Vegetables, fruits, and milk make our body strong."
          }
        ]
      }
    ]
  },
  "healthy_food_fruits_storybook": {
    "title": "Story: Fruit Basket and Monkey Cub 🍌",
    "voicePrompt": "Sweetheart, shall we listen to the story of Mikey the monkey cub who ate a healthy fruit basket instead of sweets?",
    "pages": [
      {
        "text": "Mikey the monkey cub refused to eat the fruits his mother gave him and asked for candies every day."
      },
      {
        "text": "Because he ate too many candies and chocolates, Mikey got a stomachache and lost all his energy."
      },
      {
        "text": "Mother gave Mikey a fruit basket filled with delicious bananas, apples, and oranges."
      },
      {
        "text": "After eating the fruits, Mikey got a lot of energy and played happily."
      },
      {
        "text": "What is the benefit of eating fruits and vegetables regularly?",
        "choices": [
          {
            "text": "Getting healthy energy 🍎🥦",
            "feedback": "Exactly right! Fresh fruits and vegetables give us healthy energy and protect us from illnesses."
          },
          {
            "text": "Feeling lazy and sleepy 😴",
            "feedback": "No sweetheart, eating fruits and vegetables gives us fresh energy."
          }
        ]
      }
    ]
  },
  "healthy_food_sorting": {
    "title": "Activity: Healthy Food Sorting 🥦",
    "voicePrompt": "Sweetheart, shall we sort these foods into healthy and unhealthy baskets?",
    "categories": [
      {"id": "healthy", "name": "Healthy Food"},
      {"id": "unhealthy", "name": "Unhealthy Food"}
    ],
    "items": [
      {"emoji": "🍎", "name": "Apple"},
      {"emoji": "🥕", "name": "Carrot"},
      {"emoji": "🍩", "name": "Donut"},
      {"emoji": "🍭", "name": "Lollipop"},
      {"emoji": "🥛", "name": "Milk"},
      {"emoji": "🥤", "name": "Soda"}
    ]
  },
  "good_manners_storybook": {
    "title": "Story: Screaming Monkey Cub 🐒",
    "voicePrompt": "Sweetheart, shall we listen to the story of the monkey cub who talked while eating and got food stuck in his throat?",
    "pages": [
      {
        "text": "The monkey cub used to talk screamingly with a mouth full of food whenever he ate."
      },
      {
        "text": "One day while eating, he tried to talk loudly, and food got stuck in his throat, causing him to cough badly."
      },
      {
        "text": "Mother patted his back to save him and said, 'Do not make noise while eating, chew slowly.'"
      },
      {
        "text": "From that day, the monkey cub learned to eat quietly and chew well at the dining table."
      },
      {
        "text": "How should we behave correctly at meal times?",
        "choices": [
          {
            "text": "Scream with food in mouth 🗣️",
            "feedback": "Oh no, doing that can cause food to choke you."
          },
          {
            "text": "Chew quietly and slowly 🤫",
            "feedback": "Exactly right! We must eat quietly, sitting down and chewing slowly."
          }
        ]
      }
    ]
  },
  "good_manners_sharing_storybook": {
    "title": "Story: Sharing Squirrel Cub 🐿️",
    "voicePrompt": "Sweetheart, shall we listen to the story of the squirrel cub who shared his food with his friend?",
    "pages": [
      {
        "text": "Chippy the squirrel cub had a delicious apple. He tried to eat it alone."
      },
      {
        "text": "His friend Tippy, who came there, was watching very sadly."
      },
      {
        "text": "Chippy felt sorry for his friend and shared half of the apple with Tippy lovingly."
      },
      {
        "text": "Both of them ate the apple happily. Sharing food doubles the happiness!"
      },
      {
        "text": "What should we do when we have food or toys and our friends are nearby?",
        "choices": [
          {
            "text": "Hide and eat or play alone 🤫",
            "feedback": "No sweetheart, keeping everything to yourself is not a good habit."
          },
          {
            "text": "Share lovingly with friends 🤝",
            "feedback": "Exactly right! Sharing is a very noble and good habit."
          }
        ]
      }
    ]
  },
  "good_manners_polite_words_scenario": {
    "title": "Scenario: Polite Words 🌟",
    "voicePrompt": "Sweetheart, let's see which polite word we should use in this situation.",
    "question": "When a friend gives you a toy to play with, what is the polite word you should say?",
    "choices": [
      {"id": "choice1", "text": "Thank you! 🤝", "feedback": "Excellent! Saying 'Thank you' is a very polite habit when someone helps or gives you something."},
      {"id": "choice2", "text": "Give me more! 😡", "feedback": "No sweetheart, demanding more is impolite. We should show gratitude."}
    ]
  },
  "good_manners_turn_taking_scenario": {
    "title": "Scenario: Taking Turns 🧑‍🤝‍🧑",
    "voicePrompt": "Sweetheart, let's see how we should behave when playing.",
    "question": "When there is only one swing in the park and other children are waiting, what should you do?",
    "choices": [
      {"id": "choice1", "text": "Play on it all day 😭", "feedback": "No sweetheart, keeping the swing to yourself is not fair to others."},
      {"id": "choice2", "text": "Take turns and share 🔄", "feedback": "Great! Waiting for your turn and sharing the play equipment makes playing fun for everyone."}
    ]
  },
  "good_manners_respectful_meals_scenario": {
    "title": "Scenario: Respectful Meals 🍽️",
    "voicePrompt": "Sweetheart, let's see what is the correct table manner.",
    "question": "How should you ask for a dish of food that is far away from you at the table?",
    "choices": [
      {"id": "choice1", "text": "Reach over and grab it 😤", "feedback": "No sweetheart, stretching across the table might spill food and is not polite."},
      {"id": "choice2", "text": "Please pass the food 🍽️", "feedback": "Very good! Asking politely 'Please pass the food' is the correct table manner."}
    ]
  },
  "safe_home_storybook": {
    "title": "Story: Playful Squirrel Cub 🐿️",
    "voicePrompt": "Sweetheart, shall we hear the story of the squirrel cub who went to touch dangerous things at home?",
    "pages": [
      {
        "text": "The squirrel cub loved to run and play inside the house."
      },
      {
        "text": "One day he tried to play with a sharp pair of scissors and a matchbox in the living room."
      },
      {
        "text": "His sister saw this, ran over and said, 'Squirrel, scissors can cut you, matches can burn you!'"
      },
      {
        "text": "The squirrel put the scissors down and played with his toy bear. Now he is happy and safe."
      },
      {
        "text": "What is a safe and suitable toy for us to play with alone?",
        "choices": [
          {
            "text": "Sharp scissors and matchbox ✂️🔥",
            "feedback": "No, those are dangerous. You can get cut or burned."
          },
          {
            "text": "Soft toy bear 🧸",
            "feedback": "Exactly right! A toy bear is completely safe for us to play with."
          }
        ]
      }
    ]
  },
  "safe_home_knife_storybook": {
    "title": "Story: Sharp Knife and Kitten 🐱",
    "voicePrompt": "Sweetheart, shall we hear how Kitty the kitten was saved when she tried to touch a knife on the table?",
    "pages": [
      {
        "text": "Kitty the kitten was in the kitchen, watching her mother cut apples."
      },
      {
        "text": "While mother was out, Kitty tried to pick up the sharp knife left on the table."
      },
      {
        "text": "Mother ran in, took the knife away and said, 'The knife is very sharp, it can cut you!'"
      },
      {
        "text": "Kitty put the knife aside and started drawing with her color pencils. Now she is safe!"
      },
      {
        "text": "What should children like us do when we see sharp knives and scissors in the kitchen?",
        "choices": [
          {
            "text": "Leave them alone and let only adults use them 🚫",
            "feedback": "Excellent! Sharp tools are dangerous for children, so we should never touch them."
          },
          {
            "text": "Try to pick them up and play 🔪",
            "feedback": "Oh no! Touching sharp objects can cut your hands and cause injuries."
          }
        ]
      }
    ]
  },
  "safe_home_objects_sorting": {
    "title": "Activity: Safe Home Sorting 🏡",
    "voicePrompt": "Sweetheart, shall we sort these home items into safe toys and dangerous objects?",
    "categories": [
      {"id": "safe", "name": "Safe Toys"},
      {"id": "danger", "name": "Dangerous Objects"}
    ],
    "items": [
      {"emoji": "🚗", "name": "Toy Car"},
      {"emoji": "🔥", "name": "Matchbox"},
      {"emoji": "⚽", "name": "Soft Ball"},
      {"emoji": "🔪", "name": "Sharp Knife"},
      {"emoji": "✂", "name": "Scissors"},
      {"emoji": "🧱", "name": "Building Blocks"}
    ]
  },
  "medicine_safety_storybook": {
    "title": "Story: Bear Cub and Colorful Pills 🐻",
    "voicePrompt": "Sweetheart, shall we hear the story of the bear cub who thought colorful pills were sweet candies and tried to eat them?",
    "pages": [
      {
        "text": "The bear cub saw colorful medicine pills on the table and thought they were candies."
      },
      {
        "text": "Just as he was about to eat them, his mother ran over and said, 'Bear cub, those are not candies, they are medicine pills!'"
      },
      {
        "text": "Mother said, 'We should only take medicines given to us by mom or dad when we are sick.'"
      },
      {
        "text": "From that day, the bear cub never touched any medicine without asking his mother."
      },
      {
        "text": "Who should we take medicine from when we are sick?",
        "choices": [
          {
            "text": "Take it by ourselves from table 🚫",
            "feedback": "No, taking medicine by yourself is very dangerous and can make you sicker."
          },
          {
            "text": "Only from parents or doctor 👩‍⚕️",
            "feedback": "Correct! Only take medicine given by adults in the correct dose."
          }
        ]
      }
    ]
  },
  "medicine_safety_syrup_storybook": {
    "title": "Story: Sweet Syrup and Deer Cub 🦌",
    "voicePrompt": "Sweetheart, shall we hear the story of Bimba the deer cub who tried to drink sweet cough syrup by himself?",
    "pages": [
      {
        "text": "Bimba the deer cub got a severe cough one day."
      },
      {
        "text": "He tried to drink the sweet cough syrup bottle left on the table by himself."
      },
      {
        "text": "His father saw him, took the bottle and said, 'Never drink medicine alone. The wrong dose can make you sick!'"
      },
      {
        "text": "Father measured the correct amount in a spoon and gave it to Bimba. Bimba's cough was cured."
      },
      {
        "text": "Is it suitable to drink medicines or sweet syrups by ourselves without adults' permission?",
        "choices": [
          {
            "text": "No, never drink medicine alone 🚫",
            "feedback": "Exactly right! Taking the wrong dose can be harmful, so never drink medicine by yourself."
          },
          {
            "text": "Yes, because it tastes sweet 😋",
            "feedback": "Oh no! We should not touch any medicine without adults."
          }
        ]
      }
    ]
  },
  "medicine_safety_scenario": {
    "title": "Scenario: Medicine Cabinet 🏥",
    "voicePrompt": "Sweetheart, let's see what we should do when we find pills.",
    "question": "You find a bottle of colorful pills on the floor. What is the safest action to take?",
    "choices": [
      {"id": "choice1", "text": "Eat them because they look like candy 🍬", "feedback": "Oh no! Eating unknown pills can make you very sick. Never eat them."},
      {"id": "choice2", "text": "Tell a parent or adult immediately 🗣️", "feedback": "Very good! Informing a parent is the safest way to handle stray medicine."}
    ]
  },
  "electricity_safety_storybook": {
    "title": "Story: Shiny Switch Button ⚡",
    "voicePrompt": "Sweetheart, shall we hear the story of the curious kitten who tried to turn on a switch with wet hands?",
    "pages": [
      {
        "text": "The little kitten came after bathing and tried to turn on a beautiful wall switch with wet hands."
      },
      {
        "text": "Father saw him, ran over quickly and said, 'Kitten! Never touch electrical plugs with wet hands!'"
      },
      {
        "text": "Father explained that touching with wet hands can cause an electric shock, which is very dangerous."
      },
      {
        "text": "The kitten wiped his hands well with a towel and played with dry hands. Now he is safe!"
      },
      {
        "text": "Is it safe to touch electrical switches or appliances when our hands are wet?",
        "choices": [
          {
            "text": "No, hands must be dry 🚫",
            "feedback": "Exactly right! Water conducts electricity, so hands must always be dry."
          },
          {
            "text": "Yes, it is fine 🔌",
            "feedback": "Oh no! Wet hands can lead to electric shock and severe injury."
          }
        ]
      }
    ]
  },
  "electricity_safety_wire_storybook": {
    "title": "Story: Fallen Electric Wire 💨",
    "voicePrompt": "Sweetheart, shall we hear the story of the bird who was saved from touching a fallen wire after a storm?",
    "pages": [
      {
        "text": "Spari the little bird had a beautiful nest in a tree in the yard."
      },
      {
        "text": "One day after a storm, an electric wire broke, fell to the ground, and was smoking."
      },
      {
        "text": "When the bird went to touch the shiny wire, Owl uncle screamed, 'Do not touch! It has electricity!'"
      },
      {
        "text": "Owl uncle informed the electricity board and they fixed the wire. The little bird was saved!"
      },
      {
        "text": "What should we do if we see a broken or fallen electric wire on the street or at home?",
        "choices": [
          {
            "text": "Try to pick it up or go near it 🚫",
            "feedback": "Extremely dangerous! It can cause a severe electric shock."
          },
          {
            "text": "Stay away and tell an adult immediately 🗣️",
            "feedback": "Exactly right! Stay far away and inform adults to call for help."
          }
        ]
      }
    ]
  },
  "electricity_safety_scenario": {
    "title": "Scenario: Electrical Outlet 🔌",
    "voicePrompt": "Sweetheart, let's see what is safe around power sockets.",
    "question": "What should you do when you want to plug in a toy charger but the socket is high up?",
    "choices": [
      {"id": "choice1", "text": "Ask a parent or adult to plug it in 🧑‍🏫", "feedback": "Excellent! Children should always ask adults to handle electrical plugs."},
      {"id": "choice2", "text": "Climb on a chair and try to plug it yourself 🪑", "feedback": "No sweetheart, climbing and handling plugs yourself can cause falls or electric shocks."}
    ]
  },
  "trusted_adult_storybook": {
    "title": "Story: Lost Chick 🐥",
    "voicePrompt": "Sweetheart, shall we hear the story of the chick who got lost in a crowded market and found help?",
    "pages": [
      {
        "text": "The little chick went shopping with her mother in a crowded market."
      },
      {
        "text": "While looking at a toy, she suddenly lost sight of her mother and got very scared."
      },
      {
        "text": "A police uncle saw her, came near, and asked for her mother's phone number."
      },
      {
        "text": "He called the mother and brought her back. The chick ran happily to her mother."
      },
      {
        "text": "Who should we ask for help if we get lost from our parents in a public place?",
        "choices": [
          {
            "text": "Follow a stranger who offers help 🚶",
            "feedback": "No sweetheart, following strangers is dangerous and can lead to trouble."
          },
          {
            "text": "A police officer or a trusted adult 👮‍♂️",
            "feedback": "Correct! Speak to a police officer or a staff member at the location."
          }
        ]
      }
    ]
  },
  "trusted_adult_strangers_storybook": {
    "title": "Story: Rosie and the Clever Squirrel 🐿️",
    "voicePrompt": "Sweetheart, shall we hear the story of the squirrel who refused candy from a stranger?",
    "pages": [
      {
        "text": "A fox tried to give delicious candies to the little squirrel near the school."
      },
      {
        "text": "The fox said, 'I will drop you home in my car, come with me.'"
      },
      {
        "text": "The squirrel remembered her mother's advice and said, 'No, I don't take anything from strangers.'"
      },
      {
        "text": "The squirrel ran to her teacher. Later, her mother came and hugged her lovingly."
      },
      {
        "text": "What should we do if a stranger offers us candies or gifts?",
        "choices": [
          {
            "text": "Accept them because they look delicious 🍬",
            "feedback": "Oh no! It is dangerous. Strangers might harm or take you away."
          },
          {
            "text": "Refuse and tell a parent or teacher immediately 🗣️",
            "feedback": "Great! Never take anything from strangers and inform trusted adults immediately."
          }
        ]
      }
    ]
  },
  "stranger_safety_scenario": {
    "title": "Scenario: Stranger at Door 🚪",
    "voicePrompt": "Sweetheart, let's see what we should do when someone knocks.",
    "question": "A stranger knocks on the door when you are at home. What is the correct action?",
    "choices": [
      {"id": "choice1", "text": "Open the door and welcome them inside 🚪", "feedback": "No! Never open the door for strangers when you are home."},
      {"id": "choice2", "text": "Do not open, and call a parent or adult immediately 🗣️", "feedback": "Excellent! Keeping the door locked and calling an adult is the safest rule."}
    ]
  },
  "good_sleep_early_storybook": {
    "title": "Story: Night Owl Cub 🦉",
    "voicePrompt": "Sweetheart, shall we hear the story of the owl cub who stayed up late and felt sleepy at school the next day?",
    "pages": [
      {
        "text": "The little owl cub used to watch TV until midnight and go to sleep very late."
      },
      {
        "text": "Because he slept late, he felt very lazy and tired when waking up for school."
      },
      {
        "text": "He was sleepy in class and could not remember anything the teacher said."
      },
      {
        "text": "Mother said, 'If you sleep early, you wake up happy and energetic.' The owl cub started sleeping early."
      },
      {
        "text": "What should we do to keep our brain and body healthy?",
        "choices": [
          {
            "text": "Stay up late watching screens 🦉",
            "feedback": "No, lack of sleep makes you tired and affects your memory."
          },
          {
            "text": "Sleep early and get enough rest 💤",
            "feedback": "Exactly right! Sleeping early makes you wake up fresh and happy."
          }
        ]
      }
    ]
  },
  "body_safety_storybook": {
    "title": "Story: My Body is Mine 🌟",
    "voicePrompt": "Sweetheart, shall we listen to this important lesson about our body safety?",
    "pages": [
      {
        "text": "The areas of our body covered by a swimsuit are our private parts."
      },
      {
        "text": "No one is allowed to touch these private parts except parents or a doctor during checkups."
      },
      {
        "text": "If someone touches you in a way that makes you feel uncomfortable, say a loud 'No!' and walk away."
      },
      {
        "text": "Always tell a trusted adult (like mom, dad, or teacher) if anyone touches you unsafely."
      },
      {
        "text": "What should we do if someone tries to touch us in an uncomfortable way?",
        "choices": [
          {
            "text": "Keep it a secret and stay quiet 🤫",
            "feedback": "Oh no! Never keep body safety issues a secret. You must tell parents."
          },
          {
            "text": "Say 'No' loudly and tell a trusted adult 🗣️",
            "feedback": "Exactly right! Speak up loudly and tell a trusted adult immediately."
          }
        ]
      }
    ]
  }
};

function toDartLiteral(val, indent = '') {
  if (typeof val === 'string') {
    const escaped = val.replace(/\\/g, '\\\\').replace(/'/g, "\\'");
    return `'${escaped}'`;
  }
  if (typeof val === 'number' || typeof val === 'boolean' || val === null) {
    return String(val);
  }
  if (Array.isArray(val)) {
    if (val.length === 0) return '[]';
    const items = val.map(item => toDartLiteral(item, indent + '  '));
    return '[\n' + items.map(item => indent + '  ' + item).join(',\n') + '\n' + indent + ']';
  }
  if (typeof val === 'object') {
    const keys = Object.keys(val);
    if (keys.length === 0) return '{}';
    const entries = keys.map(key => {
      const formattedKey = `'${key.replace(/'/g, "\\'")}'`;
      return `${formattedKey}: ${toDartLiteral(val[key], indent + '  ')}`;
    });
    return '{\n' + entries.map(entry => indent + '  ' + entry).join(',\n') + '\n' + indent + '}';
  }
  return 'null';
}

// Insert each translation under the gameData map
for (const [id, englishObj] of Object.entries(translations)) {
  const gameDataIndex = content.indexOf(`id: '${id}',`);
  if (gameDataIndex !== -1) {
    const gameDataStr = 'gameData: {';
    const insertPos = content.indexOf(gameDataStr, gameDataIndex) + gameDataStr.length;
    if (insertPos !== -1) {
      const englishStr = `\n          'english': ${toDartLiteral(englishObj, '          ')},\n`;
      content = content.slice(0, insertPos) + englishStr + content.slice(insertPos);
      console.log(`Successfully patched English for ${id}`);
    }
  } else {
    console.warn(`Could not find activity with ID: ${id}`);
  }
}

fs.writeFileSync(FILE_PATH, content, 'utf8');
console.log('Patching completed successfully!');
