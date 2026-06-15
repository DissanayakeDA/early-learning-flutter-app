import 'package:flutter/material.dart';

import '../models/good_habit_model.dart';

// ─── Reusable cute card gradients ──────────────────────────────────────────
const _blue = [Color(0xFF81D4FA), Color(0xFF0288D1)];
const _pink = [Color(0xFFFFB7C5), Color(0xFFF06292)];
const _green = [Color(0xFFA5D6A7), Color(0xFF43A047)];
const _orange = [Color(0xFFFFCC80), Color(0xFFFB8C00)];
const _purple = [Color(0xFFCE93D8), Color(0xFF8E24AA)];
const _yellow = [Color(0xFFFFF59D), Color(0xFFFBC02D)];

const List<GoodHabitModel> goodHabits = [
  GoodHabitModel(
    id: 'wash_hands_before_eat',
    title: 'කෑමට කලින් අත් සෝදමු',
    emoji: '🧼',
    colors: _blue,
    videoPath: 'assets/videos/good_habits/wash_hands_before_eat.mp4',
    storyIdea: 'පුංචි නෙතුම් කෑම කන්න යනවා. අම්මා කියනවා "මුලින්ම අත් සෝදමු." '
        'නෙතුම් සබන් දාලා අත් සෝදලා පිරිසිදුව කෑම කනවා.',
    question: 'කෑමට කලින් මොකක් කරන්න ඕනේද?',
    options: ['අත් සෝදන්න', 'බිම සෙල්ලම් කරන්න', 'කෑම විසිකරන්න'],
    correctIndex: 0,
  ),
  GoodHabitModel(
    id: 'brushing',
    title: 'දත් මදින්න පුරුදු වෙමු',
    emoji: '🪥',
    colors: _purple,
    videoPath: 'assets/videos/good_habits/brushing.mp4',
    storyIdea: 'පුංචි සෙනුලි රෑට නිදාගන්න යද්දී දත් මදිනවා. '
        'එයාගේ දත් සුදුයි, ලස්සනයි.',
    question: 'රෑට නිදාගන්න කලින් මොකක් කරන්න ඕනේද?',
    options: ['දත් මදින්න', 'ටීවී බලන්න', 'සෙල්ලම් කරන්න'],
    correctIndex: 0,
  ),
  GoodHabitModel(
    id: 'arrange_toys',
    title: 'සෙල්ලම් බඩු එකතු කරමු',
    emoji: '🧸',
    colors: _orange,
    videoPath: 'assets/videos/good_habits/arrange_toys.mp4',
    storyIdea: 'කවිඳු සෙල්ලම් කරලා toys හැමතැනම දාලා යන්න හදනවා. '
        'එයාගේ teddy කියනවා "අපි toys box එකට දාමු."',
    question: 'සෙල්ලම් කරලා ඉවර උනාම toys මොකක් කරන්න ඕනේද?',
    options: ['box එකට දාන්න', 'බිම දාලා යන්න', 'විසි කරන්න'],
    correctIndex: 0,
  ),
  GoodHabitModel(
    id: 'say_thankyou',
    title: '"ස්තූතියි" කියන්න ඉගෙන ගමු',
    emoji: '🙏',
    colors: _pink,
    videoPath: 'assets/videos/good_habits/say_thankyou.mp4',
    storyIdea: 'මිතුරියක් සදීට pencil එකක් දෙනවා. '
        'සදී හිනාවෙලා "ස්තූතියි" කියනවා. දෙන්නම සතුටු වෙනවා.',
    question: 'කෙනෙක් උදව් කළාම මොකක් කියන්න ඕනේද?',
    options: ['ස්තූතියි', 'කිසිම දෙයක් නොකියන්න', 'තරහ වෙන්න'],
    correctIndex: 0,
  ),
  GoodHabitModel(
    id: 'requesting_for_toy',
    title: '"කරුණාකරලා" කියමු',
    emoji: '🤲',
    colors: _green,
    videoPath: 'assets/videos/good_habits/requesting_for_toy.mp4',
    storyIdea:
        'පුංචි මිනුල්ට ball එක ඕනේ. එයා "කරුණාකරලා ball එක දෙන්න" කියනවා. '
        'යාළුවා සතුටින් ball එක දෙනවා.',
    question: 'අපි දෙයක් ඉල්ලද්දී හොඳ වචනය මොකක්ද?',
    options: ['කරුණාකරලා', 'ඉක්මනට දෙන්න', 'දීපන්'],
    correctIndex: 0,
  ),
  GoodHabitModel(
    id: 'use_dustbin',
    title: 'කුණු dustbin එකට දාමු',
    emoji: '🗑️',
    colors: _yellow,
    videoPath: 'assets/videos/good_habits/use_dustbin.mp4',
    storyIdea: 'සෙනුලි juice box එක බිමට දාන්න යනවා. '
        'එයාගේ අයියා කියනවා "කුණු බඳුනට දාමු."',
    question: 'කුණු දාන්න ඕනේ කොහෙද?',
    options: ['කුණු බඳුනට', 'බිමට', 'මේසය උඩට'],
    correctIndex: 0,
  ),
  GoodHabitModel(
    id: 'crossing_road',
    title: 'පාර මාරුවෙද්දී වැඩිහිටියෙක් එක්ක යමු',
    emoji: '🚸',
    colors: _blue,
    videoPath: 'assets/videos/good_habits/crossing_road.mp4',
    storyIdea: 'පුංචි දිනු මාර්ගය මාරුවෙන්න හදනවා. '
        'අම්මාගේ අත අල්ලගෙන zebra crossing එකෙන් යනවා.',
    question: 'පාර මාරුවෙද්දී කාගේ අත අල්ලගන්න ඕනේද?',
    options: ['වැඩිහිටියෙක්ගේ', 'තනියම', 'දුවගෙන'],
    correctIndex: 0,
  ),
  GoodHabitModel(
    id: 'playing_with_friends',
    title: 'බෙදාගෙන සෙල්ලම් කරමු',
    emoji: '🤝',
    colors: _pink,
    videoPath: 'assets/videos/good_habits/playing_with_friends.mp4',
    storyIdea:
        'එක ball එකක් තියෙනවා. රිතු සහ කවිඳු එකට share කරලා සෙල්ලම් කරනවා.',
    question: 'යාළුවන් එක්ක සෙල්ලම් කරද්දී මොකක් හොඳද?',
    options: ['බෙදාගෙන සෙල්ලම් කරන්න', 'තනියම ගන්න', 'තරහ වෙන්න'],
    correctIndex: 0,
  ),
  GoodHabitModel(
    id: 'telling_truth',
    title: 'බොරු නොකියා ඇත්ත කියමු',
    emoji: '⭐',
    colors: _green,
    videoPath: 'assets/videos/good_habits/telling_truth.mp4',
    storyIdea: 'පුංචි තරුක cup එක අහම්බෙන් වැටෙනවා. '
        'එයා "මම වැරදීමෙන් දැම්මා" කියලා ඇත්ත කියනවා. '
        'අම්මා එයාව හොඳ ළමයෙක් කියලා අගය කරනවා.',
    question: 'වැරැද්දක් උනාම මොකක් කියන්න ඕනේද?',
    options: ['ඇත්ත කියන්න', 'හංගන්න', 'බොරුවක් කියන්න'],
    correctIndex: 0,
  ),
  GoodHabitModel(
    id: 'donot_waste',
    title: 'කෑම නාස්ති නොකරමු',
    emoji: '🍽️',
    colors: _orange,
    videoPath: 'assets/videos/good_habits/donot_waste.mp4',
    storyIdea: 'නෙතුම් plate එකට ගොඩක් කෑම දාගන්න යනවා. '
        'අම්මා කියනවා "මුලින් ටිකක් ගමු." '
        'නෙතුම් ටිකක් ගෙන ඉවර කරලා තව ගන්නවා.',
    question: 'කෑම ගන්නකොට හොඳ පුරුද්ද මොකක්ද?',
    options: ['කන්න පුළුවන් තරමක් ගන්න', 'ගොඩක් ගන්න', 'කෑම විසිකරන්න'],
    correctIndex: 0,
  ),
  GoodHabitModel(
    id: 'sleep_on_time',
    title: 'නිදාගන්න වෙලාවට නිදාගමු',
    emoji: '😴',
    colors: _purple,
    videoPath: 'assets/videos/good_habits/sleep_on_time.mp4',
    storyIdea: 'සඳුනි රෑට toys එක්ක තව සෙල්ලම් කරන්න හදනවා. '
        'එයා bedtime story එකක් අහලා නිදාගන්නවා.',
    question: 'රෑ උනාම මොකක් කරන්න ඕනේද?',
    options: ['නිදාගන්න', 'තවත් සෙල්ලම් කරන්න', 'ටීවී බලන්න'],
    correctIndex: 0,
  ),
  GoodHabitModel(
    id: 'helping_parents',
    title: 'අම්මා තාත්තාට උදව් කරමු',
    emoji: '💛',
    colors: _yellow,
    videoPath: 'assets/videos/good_habits/helping_parents.mp4',
    storyIdea: 'පුංචි දිනු කුඩා towel එක fold කරලා අම්මාට උදව් කරනවා. '
        'අම්මා "හොඳ ළමයා" කියනවා.',
    question: 'ගෙදරදී අපිට මොකක් කරන්න පුළුවන්ද?',
    options: ['උදව් කරන්න', 'සෙල්ලම් කරන්න විතරක්', 'නිදාගන්න විතරක්'],
    correctIndex: 0,
  ),
];
