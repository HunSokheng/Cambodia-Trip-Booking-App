class TeacherProfile {
  const TeacherProfile({
    required this.id,
    required this.name,
    required this.roleEn,
    required this.roleKm,
    required this.bioEn,
    required this.bioKm,
    required this.initials,
  });

  final String id;
  final String name;
  final String roleEn;
  final String roleKm;
  final String bioEn;
  final String bioKm;
  final String initials;

  String roleFor(String languageCode) =>
      languageCode == 'km' ? roleKm : roleEn;

  String bioFor(String languageCode) =>
      languageCode == 'km' ? bioKm : bioEn;
}

class TeacherCourse {
  const TeacherCourse({
    required this.id,
    required this.teacherId,
    required this.titleEn,
    required this.titleKm,
    required this.descriptionEn,
    required this.descriptionKm,
    required this.categoryKey,
    required this.durationMinutes,
    required this.views,
  });

  final String id;
  final String teacherId;
  final String titleEn;
  final String titleKm;
  final String descriptionEn;
  final String descriptionKm;
  final String categoryKey;
  final int durationMinutes;
  final int views;

  String titleFor(String languageCode) =>
      languageCode == 'km' ? titleKm : titleEn;

  String descriptionFor(String languageCode) =>
      languageCode == 'km' ? descriptionKm : descriptionEn;
}
