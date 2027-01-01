import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../core/store.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: ListenableBuilder(
        listenable: AppStore.instance,
        builder: (context, _) {
          final s = AppStore.instance;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const SectionTitle('الصوت'),
              CardBlock(children: [
                ListTile(
                  leading: const Icon(Icons.high_quality_rounded, color: AppColors.gold),
                  title: const Text('جودة الصوت'),
                  trailing: DropdownButton<String>(
                    value: s.quality,
                    underline: const SizedBox.shrink(),
                    items: const ['منخفضة', 'متوسطة', 'عالية']
                        .map((q) => DropdownMenuItem(value: q, child: Text(q)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) s.setQuality(v);
                    },
                  ),
                ),
              ]),
              const SectionTitle('التنزيل'),
              CardBlock(children: [
                SwitchListTile(
                  secondary: const Icon(Icons.autorenew_rounded, color: AppColors.gold),
                  title: const Text('التحميل التلقائي'),
                  subtitle: const Text('تنزيل الدروس الجديدة تلقائياً عند توفرها'),
                  value: s.autoDownload,
                  activeColor: AppColors.gold,
                  onChanged: s.setAutoDownload,
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.wifi_rounded, color: AppColors.gold),
                  title: const Text('التنزيل عبر الواي فاي فقط'),
                  value: s.wifiOnly,
                  activeColor: AppColors.gold,
                  onChanged: s.setWifiOnly,
                ),
              ]),
              const SectionTitle('المظهر'),
              CardBlock(children: [
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_rounded, color: AppColors.gold),
                  title: const Text('الوضع الليلي'),
                  value: s.themeMode == ThemeMode.dark,
                  activeColor: AppColors.gold,
                  onChanged: s.setDark,
                ),
                const ListTile(
                  leading: Icon(Icons.language_rounded, color: AppColors.gold),
                  title: Text('اللغة'),
                  trailing: Text('العربية'),
                ),
              ]),
              const SectionTitle('التطبيق'),
              CardBlock(children: [
                const ListTile(
                  leading: Icon(Icons.info_outline_rounded, color: AppColors.gold),
                  title: Text('إصدار التطبيق'),
                  trailing: Text('1.0.0'),
                ),
                ListTile(
                  leading: const Icon(Icons.star_outline_rounded, color: AppColors.gold),
                  title: const Text('تقييم التطبيق'),
                  subtitle: s.rating > 0 ? Text('تقييمك: ${s.rating}/5') : null,
                  onTap: () => showRatingDialog(context),
                ),
                ListTile(
                  leading: const Icon(Icons.share_rounded, color: AppColors.gold),
                  title: const Text('مشاركة التطبيق'),
                  onTap: () => Share.share(
                    'منهل - للدروس المسجلة: استمع إلى الدروس الإسلامية في مكان واحد.',
                  ),
                ),
              ]),
            ],
          );
        },
      ),
    );
  }
}
