import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/store.dart';
import '../strings.dart';
import '../theme.dart';
import '../widgets/branded_scaffold.dart';
import 'contact_screen.dart';
import 'history_screen.dart';
import 'result_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _pick(BuildContext context, ImageSource source) async {
    final picked = await ImagePicker().pickImage(source: source, maxWidth: 1600, imageQuality: 92);
    if (picked == null || !context.mounted) return;
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ResultScreen(photo: File(picked.path))));
  }

  @override
  Widget build(BuildContext context) {
    final kb = KnowledgeBase.instance;
    return BrandedScaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
        children: [
          // Hero
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                colors: [Color(0xFF5BB3EA), AppColors.sky],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [BoxShadow(color: AppColors.sky.withValues(alpha: 0.25), blurRadius: 18, offset: const Offset(0, 8))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Text(tr('appName'),
                      style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: AppColors.amber, borderRadius: BorderRadius.circular(8)),
                    child: Text(tr('beta'),
                        style: const TextStyle(color: AppColors.navy, fontSize: 11, fontWeight: FontWeight.w800)),
                  ),
                ]),
                const SizedBox(height: 6),
                Text(tr('tagline'), style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.35)),
                const SizedBox(height: 20),
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppColors.navy),
                  onPressed: () => _pick(context, ImageSource.camera),
                  icon: const Icon(Icons.photo_camera_rounded),
                  label: Text(tr('takePhoto')),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white, side: const BorderSide(color: Colors.white, width: 1.5)),
                  onPressed: () => _pick(context, ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_rounded),
                  label: Text(tr('gallery')),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Quick actions
          Row(children: [
            Expanded(
              child: _QuickAction(
                icon: Icons.local_hospital_rounded,
                label: tr('contactDoctor'),
                color: AppColors.coral,
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ContactScreen())),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _QuickAction(
                icon: Icons.history_rounded,
                label: tr('history'),
                color: AppColors.sky,
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const HistoryScreen())),
              ),
            ),
          ]),
          const SizedBox(height: 16),
          SectionCard(
            title: tr('tipsTitle'),
            icon: Icons.tips_and_updates_rounded,
            accent: AppColors.amber,
            child: Column(children: [
              for (final k in ['tip1', 'tip2', 'tip3'])
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(children: [
                    const Icon(Icons.check_circle_rounded, size: 18, color: AppColors.green),
                    const SizedBox(width: 10),
                    Expanded(child: Text(tr(k))),
                  ]),
                ),
            ]),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: tr('breedsCovered'),
            icon: Icons.pets_rounded,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final label in kb.labels)
                  _BreedChip(
                    emoji: kb.breed(label)['emoji'],
                    name: loc(kb.breed(label)['name']),
                    species: loc(kb.species(kb.breed(label)['species'])['name']),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QuickAction({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.skySoft),
          ),
          child: Column(children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: color.withValues(alpha: 0.12),
              child: Icon(icon, color: color),
            ),
            const SizedBox(height: 8),
            Text(label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.navy)),
          ]),
        ),
      ),
    );
  }
}

class _BreedChip extends StatelessWidget {
  final String emoji, name, species;
  const _BreedChip({required this.emoji, required this.name, required this.species});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: AppColors.skyLight, borderRadius: BorderRadius.circular(14)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Text(emoji, style: const TextStyle(fontSize: 18)),
        const SizedBox(width: 6),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(name, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.navy)),
          Text(species, style: const TextStyle(fontSize: 11.5, color: AppColors.muted)),
        ]),
      ]),
    );
  }
}
