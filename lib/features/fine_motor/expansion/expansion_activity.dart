import 'package:flutter/material.dart';

import '../domain/entities/enums.dart';

/// New activities live in a separate model so the original Activity,
/// ActivityKind, catalog and activity engines remain untouched.
enum ExpansionActivityKind {
  feedFish,
  pickSeeds,
  pinchGrow,
  tapRhythm,
  digitalDough,
  threadBeads,
  pourToLine,
  spoonTransfer,
  cutPath,
  gluePaste,
  memoryCopy,
  shadowMatch,
  cleanPath,
  openCloseContainers,
  drawAndTell,
}

class ExpansionActivity {
  const ExpansionActivity({
    required this.id,
    required this.kind,
    required this.icon,
    required this.skill,
    required this.ageBands,
    required this.titleSi,
    required this.titleTa,
    required this.titleEn,
    required this.promptSi,
    required this.promptTa,
    required this.promptEn,
    required this.homeTaskSi,
    required this.homeTaskTa,
    required this.homeTaskEn,
  });

  final String id;
  final ExpansionActivityKind kind;
  final IconData icon;
  final FineMotorSkill skill;
  final Set<AgeBand> ageBands;

  final String titleSi;
  final String titleTa;
  final String titleEn;
  final String promptSi;
  final String promptTa;
  final String promptEn;
  final String homeTaskSi;
  final String homeTaskTa;
  final String homeTaskEn;

  String title(AppLanguage language) => switch (language) {
        AppLanguage.sinhala => titleSi,
        AppLanguage.tamil => titleTa,
        AppLanguage.english => titleEn,
      };

  String prompt(AppLanguage language) => switch (language) {
        AppLanguage.sinhala => promptSi,
        AppLanguage.tamil => promptTa,
        AppLanguage.english => promptEn,
      };

  String homeTask(AppLanguage language) => switch (language) {
        AppLanguage.sinhala => homeTaskSi,
        AppLanguage.tamil => homeTaskTa,
        AppLanguage.english => homeTaskEn,
      };
}
