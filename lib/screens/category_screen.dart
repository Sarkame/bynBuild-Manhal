import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../widgets/common.dart';

class CategoryScreen extends StatelessWidget {
  final int index;
  const CategoryScreen({super.key, required this.index});

  @override
  Widget build(BuildContext context) {
    final category = categories[index];
    final list = booksIn(index);
    return Scaffold(
      appBar: AppBar(title: Text(category.name)),
      body: list.isEmpty
          ? EmptyState(
              icon: category.icon,
              title: 'قريباً إن شاء الله',
              subtitle: 'سيتم إضافة كتب هذا القسم قريباً.',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              separatorBuilder: (context, i) => const SizedBox(height: 12),
              itemBuilder: (context, i) => BookTile(book: list[i]),
            ),
    );
  }
}
