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
  const Book({required this.title, required this.author, required this.lessons});

  final String title;
  final String author;
  final List<Lesson> lessons;

  factory Book.fromJson(Map<String, dynamic> j) => Book(
        title: (j['title'] ?? 'كتاب بدون عنوان').toString(),
        author: (j['author'] ?? j['sheikh'] ?? '').toString(),
        lessons: [
          for (final l in (j['lessons'] as List? ?? []))
            Lesson.fromJson(Map<String, dynamic>.from(l as Map)),
        ].where((l) => l.url.isNotEmpty).toList(),
      );
}

class Category {
  const Category({required this.name, required this.books});

  final String name;
  final List<Book> books;

  factory Category.fromJson(Map<String, dynamic> j) => Category(
        name: (j['name'] ?? 'قسم بدون اسم').toString(),
        books: [
          for (final b in (j['books'] as List? ?? []))
            Book.fromJson(Map<String, dynamic>.from(b as Map)),
        ],
      );
}

class LibraryData {
  const LibraryData({required this.categories});

  final List<Category> categories;

  factory LibraryData.fromJson(Map<String, dynamic> j) => LibraryData(
        categories: [
          for (final c in (j['categories'] as List? ?? []))
            Category.fromJson(Map<String, dynamic>.from(c as Map)),
        ],
      );
}

class DownloadedItem {
  const DownloadedItem(this.book, this.lesson);

  final Book book;
  final Lesson lesson;
}

class SearchResult {
  const SearchResult({required this.category, this.book, this.lesson});

  final Category category;
  final Book? book;
  final Lesson? lesson;
}
