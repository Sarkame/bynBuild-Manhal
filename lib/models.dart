import 'dart:convert';

import 'package:crypto/crypto.dart';

class Lesson {
  const Lesson({required this.title, required this.url});

  final String title;
  final String url;

  String get key => sha1.convert(utf8.encode(url)).toString();

  factory Lesson.fromJson(Map<String, dynamic> j) => Lesson(
        title: (j['title'] ?? 'درس بدون عنوان').toString(),
        url: (j['url'] ?? '').toString(),
      );
}

class Book {
  const Book({required this.title, required this.lessons});

  final String title;
  final List<Lesson> lessons;

  factory Book.fromJson(Map<String, dynamic> j) => Book(
        title: (j['title'] ?? 'كتاب بدون عنوان').toString(),
        lessons: [
          for (final l in (j['lessons'] as List? ?? []))
            Lesson.fromJson(Map<String, dynamic>.from(l as Map)),
        ].where((l) => l.url.isNotEmpty).toList(),
      );
}

class Sheikh {
  const Sheikh({required this.name, required this.books});

  final String name;
  final List<Book> books;

  factory Sheikh.fromJson(Map<String, dynamic> j) => Sheikh(
        name: (j['name'] ?? 'شيخ بدون اسم').toString(),
        books: [
          for (final b in (j['books'] as List? ?? []))
            Book.fromJson(Map<String, dynamic>.from(b as Map)),
        ],
      );
}

class LibraryData {
  const LibraryData({required this.sheikhs});

  final List<Sheikh> sheikhs;

  factory LibraryData.fromJson(Map<String, dynamic> j) => LibraryData(
        sheikhs: [
          for (final s in (j['sheikhs'] as List? ?? []))
            Sheikh.fromJson(Map<String, dynamic>.from(s as Map)),
        ],
      );
}

class DownloadedItem {
  const DownloadedItem(this.sheikh, this.book, this.lesson);

  final Sheikh sheikh;
  final Book book;
  final Lesson lesson;
}

class SearchResult {
  const SearchResult({required this.sheikh, this.book, this.lesson});

  final Sheikh sheikh;
  final Book? book;
  final Lesson? lesson;
}
