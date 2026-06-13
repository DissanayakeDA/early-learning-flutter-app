import 'dart:io';
import 'lib/features/healthy_me/data/healthy_me_data.dart';
import 'lib/features/stories/data/stories_data.dart';

void main() {
  final buffer = StringBuffer();
  buffer.writeln('# Early Learning App - Voice Dubbing Script\n');

  int activityCounter = 1;

  // 1. Stories
  buffer.writeln('==================================================');
  buffer.writeln('කතන්දර අංශය (Stories)');
  buffer.writeln('==================================================\n');

  for (final story in allStories) {
    buffer.writeln('## Activity $activityCounter: ${story.title}');

    // Pages
    for (var i = 0; i < story.scriptPages.length; i++) {
      buffer.writeln(
          'පිටුව ${i + 1} (Page ${i + 1}): ${story.scriptPages[i].text.replaceAll('\n', ' ')}');
    }

    // Questions
    if (story.questions.isNotEmpty) {
      buffer.writeln('\n-- ප්‍රශ්න (Questions) --');
      for (var i = 0; i < story.questions.length; i++) {
        buffer.writeln('ප්‍රශ්නය: ${story.questions[i].question}');
      }
    }

    // Speak After Me
    if (story.speakAfterMe != null && story.speakAfterMe!.isNotEmpty) {
      buffer.writeln('\n-- මා පසුපස කියන්න (Speak After Me) --');
      buffer.writeln('${story.speakAfterMe}');
    }
    buffer.writeln('\n--------------------------------------------------\n');
    activityCounter++;
  }

  // 2. Healthy Me Quest
  buffer.writeln('==================================================');
  buffer.writeln('සෞඛ්‍ය පුරුදු අංශය (Healthy Me Quest)');
  buffer.writeln('==================================================\n');

  for (final module in healthyMeModules) {
    for (final activity in module.activities) {
      buffer.writeln('## Activity $activityCounter: ${activity.title}');

      // Voice Prompt
      buffer.writeln('හඳුන්වාදීම (Intro Voice): ${activity.voicePrompt}\n');

      // Pages
      if (activity.gameData != null && activity.gameData!['pages'] != null) {
        final pages = activity.gameData!['pages'] as List;
        int pageNum = 1;
        for (final page in pages) {
          if (page['choices'] == null) {
            // Normal page
            buffer.writeln(
                'පිටුව ${pageNum} (Page ${pageNum}): ${page['text'].toString().replaceAll('\n', ' ')}');
            pageNum++;
          } else {
            // Question page
            buffer.writeln('\n-- ප්‍රශ්නය සහ පිළිතුරු (Question & Answers) --');
            buffer.writeln(
                'ප්‍රශ්නය (Question): ${page['text'].toString().replaceAll('\n', ' ')}');
            final choices = page['choices'] as List;
            for (var i = 0; i < choices.length; i++) {
              final choice = choices[i];
              buffer.writeln(
                  'පිළිතුර ${i + 1} (Answer ${i + 1}): ${choice['text'].toString().replaceAll('\n', ' ')}');
              buffer.writeln(
                  'ප්‍රතිචාරය (Feedback): ${choice['feedback'].toString().replaceAll('\n', ' ')}\n');
            }
          }
        }
      }
      buffer.writeln('--------------------------------------------------\n');
      activityCounter++;
    }
  }

  File('D:/app/documentation part/Voice_Dubbing_Script.md')
      .writeAsStringSync(buffer.toString());
  print('Script generated successfully with Activity numbers!');
}
