import 'package:flutter/material.dart';

class Lesson {
  final String id;
  final String title;
  final int seconds;
  const Lesson(this.id, this.title, this.seconds);
}

class Book {
  final String id;
  final String title;
  final String description;
  final int categoryIndex;
  final List<Lesson> lessons;

  const Book({
    required this.id,
    required this.title,
    required this.description,
    required this.categoryIndex,
    required this.lessons,
  });

  int get totalSeconds => lessons.fold(0, (sum, l) => sum + l.seconds);
}

class Category {
  final String name;
  final IconData icon;
  final Color color;
  const Category(this.name, this.icon, this.color);
}

const categories = <Category>[
  Category('العقيدة', Icons.verified_user_rounded, Color(0xFF0B1F45)),
  Category('الفقه', Icons.gavel_rounded, Color(0xFF7A5A16)),
  Category('السيرة', Icons.auto_stories_rounded, Color(0xFF1E3A70)),
  Category('الحديث', Icons.menu_book_rounded, Color(0xFF9A6F1F)),
  Category('اللغة', Icons.translate_rounded, Color(0xFF2C4C85)),
  Category('المحاضرات', Icons.record_voice_over_rounded, Color(0xFF5E4A1C)),
];

List<Lesson> _demoLessons(String bookId, int count, int baseSeconds) =>
    List.generate(
      count,
      (i) => Lesson(
        '$bookId-${i + 1}',
        'الدرس ${i + 1} (بيانات تجريبية)',
        baseSeconds + i * 60,
      ),
    );

final books = <Book>[
  Book(
    id: 'aqida-wajibat',
    title: 'واجبات المتحتمات',
    description: 'متن في العقيدة يعرض الواجبات العقلية المتحتمة على المكلف.',
    categoryIndex: 0,
    lessons: _demoLessons('aqida-wajibat', 6, 900),
  ),
  Book(
    id: 'fiqh-taharah',
    title: 'تبيين أحكام الملة – كتاب الطهارة',
    description: 'شرح مبسّط لمسائل الطهارة وأحكامها وأبوابها.',
    categoryIndex: 1,
    lessons: _demoLessons('fiqh-taharah', 8, 1200),
  ),
  Book(
    id: 'sirah-mukhtasar',
    title: 'مختصر سير الرسول صلى الله عليه وسلم',
    description: 'عرض موجز لأحداث السيرة النبوية ومحطاتها الكبرى.',
    categoryIndex: 2,
    lessons: _demoLessons('sirah-mukhtasar', 7, 1000),
  ),
  Book(
    id: 'umdat-ahkam',
    title: 'عمدة الأحكام',
    description: 'شرح لأحاديث الأحكام وما يستفاد منها من مسائل.',
    categoryIndex: 3,
    lessons: _demoLessons('umdat-ahkam', 10, 1100),
  ),
];

List<Book> booksIn(int index) =>
    books.where((b) => b.categoryIndex == index).toList();

String _two(int v) => v.toString().padLeft(2, '0');

String fmtTime(int s) {
  final h = s ~/ 3600;
  final m = (s % 3600) ~/ 60;
  final sec = s % 60;
  return h > 0 ? '$h:${_two(m)}:${_two(sec)}' : '${_two(m)}:${_two(sec)}';
}

String fmtSize(int seconds) =>
    '${(seconds * 16 / 1024).toStringAsFixed(1)} MB';
