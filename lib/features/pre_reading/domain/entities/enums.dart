// enum AppLanguage { sinhala, english, tamil }

// enum AgeLevel { nursery, schoolReadiness }

// enum ActivityKind {
//   listen,
//   soundPicture,
//   rhythm,
//   sameDifferent,
//   pictureStory,
//   bookExplore,
//   visualDiscrimination,
//   letterSearch,
//   myName,
//   wordPicture,
// }

// extension AgeLevelText on AgeLevel {
//   String title(AppLanguage language) => switch (language) {
//         AppLanguage.sinhala => titleSi,
//         AppLanguage.english => titleEn,
//         AppLanguage.tamil => titleTa,
//       };

//   String subtitle(AppLanguage language) => switch (language) {
//         AppLanguage.sinhala => subtitleSi,
//         AppLanguage.english => subtitleEn,
//         AppLanguage.tamil => subtitleTa,
//       };

//   String get titleSi => switch (this) {
//         AgeLevel.nursery => 'මට්ටම 01 - Nursery',
//         AgeLevel.schoolReadiness => 'මට්ටම 02 - School Readiness',
//       };

//   String get titleEn => switch (this) {
//         AgeLevel.nursery => 'Level 01 - Nursery',
//         AgeLevel.schoolReadiness => 'Level 02 - School Readiness',
//       };

//   String get titleTa => switch (this) {
//         AgeLevel.nursery => 'நிலை 01 - Nursery',
//         AgeLevel.schoolReadiness => 'நிலை 02 - School Readiness',
//       };

//   String get subtitleSi => switch (this) {
//         AgeLevel.nursery => 'වයස 3 - 4: සරල තේරීම්, විශාල රූප, කෙටි ක්‍රීඩා',
//         AgeLevel.schoolReadiness => 'වයස 4 - 5: පිළිවෙල, අකුරු, සරල වචන, ස්වාධීන උත්සාහ',
//       };

//   String get subtitleEn => switch (this) {
//         AgeLevel.nursery => 'Age 3 - 4: simple choices, big pictures, short play activities',
//         AgeLevel.schoolReadiness => 'Age 4 - 5: sequence, letters, simple words, independent practice',
//       };

//   String get subtitleTa => switch (this) {
//         AgeLevel.nursery => 'வயது 3 - 4: எளிய தேர்வு, பெரிய படங்கள், சிறிய விளையாட்டுகள்',
//         AgeLevel.schoolReadiness => 'வயது 4 - 5: வரிசை, எழுத்து, எளிய சொற்கள், தனியாக முயற்சி',
//       };

//   int get choiceCount => this == AgeLevel.nursery ? 2 : 4;
// }

// extension AppLanguageText on AppLanguage {
//   String get title => switch (this) {
//         AppLanguage.sinhala => 'සිංහල',
//         AppLanguage.english => 'English',
//         AppLanguage.tamil => 'தமிழ்',
//       };

//   String get childTitle => switch (this) {
//         AppLanguage.sinhala => 'සිංහලෙන් ඉගෙන ගමු',
//         AppLanguage.english => "Let\'s learn in English",
//         AppLanguage.tamil => 'தமிழில் கற்போம்',
//       };
// }








enum AppLanguage { sinhala, english, tamil }

enum AgeLevel { nursery, schoolReadiness }

enum ActivityKind {
  listen,
  soundPicture,
  rhythm,
  sameDifferent,
  pictureStory,
  bookExplore,
  visualDiscrimination,
  letterSearch,
  myName,
  wordPicture,
}

extension AgeLevelText on AgeLevel {
  String title(AppLanguage language) => switch (language) {
        AppLanguage.sinhala => titleSi,
        AppLanguage.english => titleEn,
        AppLanguage.tamil => titleTa,
      };

  String subtitle(AppLanguage language) => switch (language) {
        AppLanguage.sinhala => subtitleSi,
        AppLanguage.english => subtitleEn,
        AppLanguage.tamil => subtitleTa,
      };

  String get titleSi => switch (this) {
        AgeLevel.nursery => 'මට්ටම 01 - Nursery',
        AgeLevel.schoolReadiness => 'මට්ටම 02 - School Readiness',
      };

  String get titleEn => switch (this) {
        AgeLevel.nursery => 'Level 01 - Nursery',
        AgeLevel.schoolReadiness => 'Level 02 - School Readiness',
      };

  String get titleTa => switch (this) {
        AgeLevel.nursery => 'நிலை 01 - Nursery',
        AgeLevel.schoolReadiness => 'நிலை 02 - School Readiness',
      };

  String get subtitleSi => switch (this) {
        AgeLevel.nursery => 'වයස 3 - 4: සරල තේරීම්, විශාල රූප, කෙටි ක්‍රීඩා',
        AgeLevel.schoolReadiness => 'වයස 4 - 5: පිළිවෙල, අකුරු, සරල වචන, ස්වාධීන උත්සාහ',
      };

  String get subtitleEn => switch (this) {
        AgeLevel.nursery => 'Age 3 - 4: simple choices, big pictures, short play activities',
        AgeLevel.schoolReadiness => 'Age 4 - 5: sequence, letters, simple words, independent practice',
      };

  String get subtitleTa => switch (this) {
        AgeLevel.nursery => 'வயது 3 - 4: எளிய தேர்வு, பெரிய படங்கள், சிறிய விளையாட்டுகள்',
        AgeLevel.schoolReadiness => 'வயது 4 - 5: வரிசை, எழுத்து, எளிய சொற்கள், தனியாக முயற்சி',
      };

  int get choiceCount => this == AgeLevel.nursery ? 2 : 4;
}

extension AppLanguageText on AppLanguage {
  String get title => switch (this) {
        AppLanguage.sinhala => 'සිංහල',
        AppLanguage.english => 'English',
        AppLanguage.tamil => 'தமிழ்',
      };

  String get childTitle => switch (this) {
        AppLanguage.sinhala => 'සිංහලෙන් ඉගෙන ගමු',
        AppLanguage.english => "Let\'s learn in English",
        AppLanguage.tamil => 'தமிழில் கற்போம்',
      };
}
