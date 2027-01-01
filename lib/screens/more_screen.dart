import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../core/store.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('المزيد')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: cardDeco(context),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: const BoxDecoration(color: AppColors.navy, shape: BoxShape.circle),
                  child: const Icon(Icons.auto_stories_rounded, color: AppColors.gold, size: 28),
                ),
                const SizedBox(width: 14),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('منهل', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    Text('للدروس المسجلة', style: TextStyle(color: AppColors.gold)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          CardBlock(children: [
            _MoreTile(
              icon: Icons.info_outline_rounded,
              title: 'نبذة عن منهل',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const InfoPage(
                    title: 'نبذة عن منهل',
                    paragraphs: [
                      'منهل تطبيق للاستماع إلى الدروس الإسلامية المسجلة، مرتبة حسب الأقسام العلمية: العقيدة والفقه والسيرة والحديث واللغة والمحاضرات.',
                      'تهدف هذه النسخة إلى عرض الواجهة وتجربة التنقل بين الأقسام والكتب والدروس، وسيتم ربط المحتوى الحقيقي لاحقاً.',
                    ],
                  ),
                ),
              ),
            ),
            _MoreTile(
              icon: Icons.privacy_tip_outlined,
              title: 'سياسة الخصوصية',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const InfoPage(
                    title: 'سياسة الخصوصية',
                    paragraphs: [
                      'لا يطلب تطبيق منهل في هذه النسخة إنشاء حساب، ولا يجمع بيانات شخصية من المستخدم.',
                      'تُحفظ تفضيلات الإعدادات والتنزيلات داخل التطبيق فقط، وتُفقد عند إغلاقه.',
                    ],
                  ),
                ),
              ),
            ),
            _MoreTile(
              icon: Icons.mail_outline_rounded,
              title: 'تواصل معنا',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ContactPage()),
              ),
            ),
            _MoreTile(
              icon: Icons.share_rounded,
              title: 'مشاركة التطبيق',
              onTap: () => Share.share(
                'منهل - للدروس المسجلة: استمع إلى الدروس الإسلامية في مكان واحد.',
              ),
            ),
            _MoreTile(
              icon: Icons.star_outline_rounded,
              title: 'تقييم التطبيق',
              onTap: () => showRatingDialog(context),
            ),
          ]),
        ],
      ),
    );
  }
}

class _MoreTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  const _MoreTile({required this.icon, required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.gold),
      title: Text(title),
      trailing: const Icon(Icons.arrow_back_ios_new_rounded, size: 16, matchTextDirection: true),
      onTap: onTap,
    );
  }
}

class InfoPage extends StatelessWidget {
  final String title;
  final List<String> paragraphs;
  const InfoPage({super.key, required this.title, required this.paragraphs});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          for (final p in paragraphs)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Text(p, style: const TextStyle(fontSize: 15, height: 1.8)),
            ),
        ],
      ),
    );
  }
}

class ContactPage extends StatefulWidget {
  const ContactPage({super.key});

  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _message = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _message.dispose();
    super.dispose();
  }

  void _send() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    AppStore.instance.addMessage(_name.text.trim(), _message.text.trim());
    _name.clear();
    _message.clear();
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم تسجيل رسالتك، شكراً لتواصلك.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تواصل معنا')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _name,
              decoration: InputDecoration(
                labelText: 'الاسم',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'يرجى كتابة الاسم' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _message,
              maxLines: 5,
              decoration: InputDecoration(
                labelText: 'رسالتك',
                alignLabelWithHint: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
              validator: (v) =>
                  (v == null || v.trim().length < 5) ? 'يرجى كتابة رسالة أوضح' : null,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _send,
              icon: const Icon(Icons.send_rounded),
              label: const Text('إرسال'),
              style: FilledButton.styleFrom(minimumSize: const Size(double.infinity, 52)),
            ),
          ],
        ),
      ),
    );
  }
}
