import 'package:flutter/material.dart';
import '../strings.dart';
import '../services/store.dart';
import '../theme.dart';

/// Every screen shares the same header ("Veterinary College Bidar") and
/// footer ("Powered by AI-Powered Healthcare CoE, JSSATE Bengaluru").
class BrandedScaffold extends StatelessWidget {
  final Widget body;
  final String? subtitle;
  final bool showBack;
  final Widget? floating;
  const BrandedScaffold({super.key, required this.body, this.subtitle, this.showBack = false, this.floating});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        automaticallyImplyLeading: showBack,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Veterinary College Bidar',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, letterSpacing: 0.2)),
            const SizedBox(height: 2),
            Text(subtitle ?? 'Jagruthi · Livestock Breed ID',
                style: const TextStyle(fontSize: 12.5, color: AppColors.skySoft, fontWeight: FontWeight.w500)),
          ],
        ),
        actions: const [_LangToggle(), SizedBox(width: 8)],
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.navy, Color(0xFF14548A)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: SafeArea(bottom: false, child: body),
      floatingActionButton: floating,
      bottomNavigationBar: const _Footer(),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.skySoft)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(color: AppColors.skyLight, shape: BoxShape.circle),
                child: const Icon(Icons.memory_rounded, size: 16, color: AppColors.sky),
              ),
              const SizedBox(width: 10),
              const Flexible(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Powered by AI-Powered Healthcare CoE',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.navy)),
                    Text('JSSATE Bengaluru', style: TextStyle(fontSize: 11.5, color: AppColors.muted)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LangToggle extends StatelessWidget {
  const _LangToggle();
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: appLang,
      builder: (context, lang, _) => TextButton(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.navy,
          backgroundColor: Colors.white,
          minimumSize: const Size(52, 34),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        onPressed: () {
          appLang.value = lang == 'en' ? 'kn' : 'en';
          LocalStore.saveLang(appLang.value);
        },
        child: Text(lang == 'en' ? 'ಕನ್ನಡ' : 'EN', style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }
}

/// Rounded white card with an optional coloured title row.
class SectionCard extends StatelessWidget {
  final String? title;
  final IconData? icon;
  final Color accent;
  final Widget child;
  const SectionCard({super.key, this.title, this.icon, this.accent = AppColors.sky, required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null) ...[
              Row(children: [
                if (icon != null)
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(color: accent.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                    child: Icon(icon, size: 18, color: accent),
                  ),
                if (icon != null) const SizedBox(width: 10),
                Expanded(child: Text(title!, style: Theme.of(context).textTheme.titleMedium)),
              ]),
              const SizedBox(height: 12),
            ],
            child,
          ],
        ),
      ),
    );
  }
}
