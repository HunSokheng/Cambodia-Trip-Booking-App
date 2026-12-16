import '../domain/entities/teacher_course.dart';

const sampleTeachers = [
  TeacherProfile(
    id: 'sokheng',
    name: 'Sokheng',
    roleEn: 'Brand & Marketing Designer',
    roleKm: 'អ្នករចនាម៉ាកយីហោ និងទីផ្សារ',
    bioEn:
        'I help Cambodian creators shape clear brands and share local stories '
        'with confidence.',
    bioKm:
        'ខ្ញុំជួយអ្នកបង្កើតមាតិកាកម្ពុជារៀបចំម៉ាកយីហោឲ្យច្បាស់ និងចែករំលែករឿងរ៉ាវក្នុងតំបន់ដោយទំនុកចិត្ត។',
    initials: 'S',
  ),
  TeacherProfile(
    id: 'visal-nhem',
    name: 'Visal Nhem',
    roleEn: 'Video Creator & Lighting Instructor',
    roleKm: 'អ្នកបង្កើតវីដេអូ និងគ្រូបង្រៀនបច្ចេកទេសពន្លឺ',
    bioEn:
        'I teach practical filming and lighting techniques that make '
        'professional-looking videos possible in small spaces.',
    bioKm:
        'ខ្ញុំបង្រៀនបច្ចេកទេសថត និងរៀបចំពន្លឺដែលអាចធ្វើឲ្យវីដេអូមើលទៅមានវិជ្ជាជីវៈ ទោះបីថតក្នុងកន្លែងតូចក៏ដោយ។',
    initials: 'VN',
  ),
];

const sampleTeacherCourses = [
  TeacherCourse(
    id: 'local-travel-brand',
    teacherId: 'sokheng',
    titleEn: 'Build a Travel Brand That Feels Local',
    titleKm: 'បង្កើតម៉ាកយីហោទេសចរណ៍ដែលបង្ហាញពីភាពជាអ្នកស្រុក',
    descriptionEn:
        'Shape a clear identity and tell the stories behind your local '
        'travel business.',
    descriptionKm:
        'រៀបចំអត្តសញ្ញាណម៉ាកឲ្យច្បាស់ និងរៀបរាប់រឿងរ៉ាវពីអាជីវកម្មទេសចរណ៍ក្នុងតំបន់។',
    categoryKey: 'marketing',
    durationMinutes: 22,
    views: 18400,
  ),
  TeacherCourse(
    id: 'clear-video-story',
    teacherId: 'sokheng',
    titleEn: 'Plan a Clear Story for Your Next Video',
    titleKm: 'រៀបចំសាច់រឿងឲ្យច្បាស់សម្រាប់វីដេអូបន្ទាប់របស់អ្នក',
    descriptionEn:
        'Turn your idea into a simple, memorable outline before you press '
        'record.',
    descriptionKm:
        'បម្លែងគំនិតរបស់អ្នកទៅជាគ្រោងរឿងសាមញ្ញ និងងាយចងចាំ មុនពេលថត។',
    categoryKey: 'storytelling',
    durationMinutes: 14,
    views: 9700,
  ),
  TeacherCourse(
    id: 'small-room-lighting',
    teacherId: 'visal-nhem',
    titleEn: 'Clean Studio Lighting in a Small Room',
    titleKm: 'រៀបចំពន្លឺស្ទូឌីយោស្អាតក្នុងបន្ទប់តូច',
    descriptionEn:
        'Practical camera angles, softbox placement, and audio treatment '
        'for crisp instructional videos.',
    descriptionKm:
        'ស្វែងយល់ពីមុំកាមេរ៉ា ការដាក់ភ្លើង Softbox និងការរៀបចំសំឡេងសម្រាប់វីដេអូបង្រៀនច្បាស់ល្អ។',
    categoryKey: 'videoProduction',
    durationMinutes: 19,
    views: 24100,
  ),
];

TeacherProfile? teacherById(String id) {
  for (final teacher in sampleTeachers) {
    if (teacher.id == id) return teacher;
  }
  return null;
}

List<TeacherCourse> coursesByTeacher(String teacherId) => sampleTeacherCourses
    .where((course) => course.teacherId == teacherId)
    .toList(growable: false);
