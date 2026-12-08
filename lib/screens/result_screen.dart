import 'dart:io';
import 'package:flutter/material.dart';
import '../services/classifier.dart';
import '../services/store.dart';
import '../strings.dart';
import '../theme.dart';
import '../widgets/branded_scaffold.dart';
import 'contact_screen.dart';

class ResultScreen extends StatefulWidget {
  final File photo;
  final ClassifyResult? preset; // when opened from history
  const ResultScreen({super.key, required this.photo, this.preset});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  ClassifyResult? _result;
  String? _error;
  final Set<int> _observed = {};
  final Set<int> _flags = {};

  @override
  void initState() {
    super.initState();
    if (widget.preset != null) {
      _result = widget.preset;
    } else {
      _run();
    }
  }

  Future<void> _run() async {
    try {
      final r = await BreedClassifier.instance.classifyFile(widget.photo);
      if (!r.lowConfidence) await LocalStore.addHistory(r.top.label, r.top.score, widget.photo);
      if (mounted) setState(() => _result = r);
    } catch (e) {
      if (mounted) setState(() => _error = tr('error'));
    }
  }

  void _contact() =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ContactScreen()));

  @override
  Widget build(BuildContext context) {
    return BrandedScaffold(
      showBack: true,
      subtitle: tr('result'),
      floating: _result == null
          ? null
          : FloatingActionButton.extended(
              backgroundColor: _flags.isNotEmpty ? AppColors.coral : AppColors.amber,
              foregroundColor: _flags.isNotEmpty ? Colors.white : AppColors.navy,
              onPressed: _contact,
              icon: const Icon(Icons.local_hospital_rounded),
              label: Text(tr('contactDoctor'), style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
      body: _error != null
          ? _Message(icon: Icons.error_outline_rounded, text: _error!)
          : _result == null
              ? _Loading(photo: widget.photo)
              : _buildResult(context, _result!),
    );
  }

  Widget _buildResult(BuildContext context, ClassifyResult r) {
    final kb = KnowledgeBase.instance;
    final b = kb.breed(r.top.label);
    final sp = kb.species(b['species']);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        // Photo + headline
        ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Stack(children: [
            AspectRatio(aspectRatio: 4 / 3, child: Image.file(widget.photo, fit: BoxFit.cover)),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, AppColors.navy.withValues(alpha: 0.85)],
                    stops: const [0.45, 1],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 18,
              right: 18,
              bottom: 16,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(r.lowConfidence ? '${loc(b['name'])} ?' : loc(b['name']),
                    style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Wrap(spacing: 8, runSpacing: 6, children: [
                  _Pill('${b['emoji']}  ${loc(sp['name'])}'),
                  _Pill(loc(b['type'])),
                ]),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 14),
        // Confidence
        SectionCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text(tr('confidence'), style: Theme.of(context).textTheme.titleMedium),
              const Spacer(),
              Text('${(r.top.score * 100).round()}%',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: r.lowConfidence ? AppColors.coral : AppColors.green)),
            ]),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: r.top.score,
                minHeight: 10,
                backgroundColor: AppColors.skySoft,
                color: r.lowConfidence ? AppColors.coral : AppColors.green,
              ),
            ),
            if (r.lowConfidence) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: AppColors.coral.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12)),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Icon(Icons.info_rounded, color: AppColors.coral, size: 20),
                  const SizedBox(width: 8),
                  Expanded(child: Text(tr('lowConf'))),
                ]),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.replay_rounded),
                label: Text(tr('retake')),
              ),
            ],
            if (r.ranked.length > 1) ...[
              const SizedBox(height: 14),
              Text(tr('otherMatches'), style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 6),
            ],
            for (final p in r.ranked.skip(1).take(2))
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(children: [
                  SizedBox(width: 96, child: Text(loc(kb.breed(p.label)['name']))),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                          value: p.score, minHeight: 6, backgroundColor: AppColors.skyLight, color: AppColors.sky),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                      width: 40,
                      child: Text('${(p.score * 100).round()}%',
                          textAlign: TextAlign.right, style: Theme.of(context).textTheme.bodySmall)),
                ]),
              ),
          ]),
        ),
        const SizedBox(height: 14),
        // About the breed
        SectionCard(
          title: tr('aboutBreed'),
          icon: Icons.menu_book_rounded,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(loc(b['about'])),
            const SizedBox(height: 12),
            _InfoRow(Icons.category_rounded, tr('species'), loc(sp['name'])),
            _InfoRow(Icons.work_rounded, tr('type'), loc(b['type'])),
            _InfoRow(Icons.place_rounded, tr('origin'), loc(b['origin'])),
            const SizedBox(height: 8),
            Text(tr('traits'), style: Theme.of(context).textTheme.titleSmall?.copyWith(color: AppColors.navy)),
            const SizedBox(height: 6),
            for (final t in (b['traits'][appLang.value] ?? b['traits']['en']) as List)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Padding(
                      padding: EdgeInsets.only(top: 7),
                      child: CircleAvatar(radius: 3, backgroundColor: AppColors.sky)),
                  const SizedBox(width: 10),
                  Expanded(child: Text(t.toString())),
                ]),
              ),
          ]),
        ),
        const SizedBox(height: 14),
        // Vitals
        SectionCard(
          title: '${tr('vitals')} · ${loc(sp['name'])}',
          icon: Icons.monitor_heart_rounded,
          accent: AppColors.green,
          child: GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.1,
            children: [
              for (final v in sp['vitals'] as List)
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: AppColors.skyLight, borderRadius: BorderRadius.circular(14)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(loc(v['label']), style: Theme.of(context).textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text(v['value'], style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.navy, fontSize: 15)),
                  ]),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Daily observation checklist
        SectionCard(
          title: tr('observe'),
          icon: Icons.fact_check_rounded,
          child: Column(children: [
            for (var i = 0; i < kb.observe.length; i++)
              CheckboxListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: AppColors.green,
                value: _observed.contains(i),
                onChanged: (v) => setState(() => v! ? _observed.add(i) : _observed.remove(i)),
                title: Text(loc(kb.observe[i])),
              ),
          ]),
        ),
        const SizedBox(height: 14),
        // Red flags
        SectionCard(
          title: tr('redFlags'),
          icon: Icons.warning_amber_rounded,
          accent: AppColors.coral,
          child: Column(children: [
            for (var i = 0; i < kb.redFlags.length; i++)
              CheckboxListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: AppColors.coral,
                value: _flags.contains(i),
                onChanged: (v) => setState(() => v! ? _flags.add(i) : _flags.remove(i)),
                title: Text(loc(kb.redFlags[i])),
              ),
            if (_flags.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppColors.coral, borderRadius: BorderRadius.circular(12)),
                child: Row(children: [
                  const Icon(Icons.call_rounded, color: Colors.white),
                  const SizedBox(width: 10),
                  Expanded(
                      child: Text(tr('redFlagTicked'),
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600))),
                ]),
              ),
            ],
          ]),
        ),
        const SizedBox(height: 14),
        // Vaccines
        SectionCard(
          title: tr('vaccines'),
          icon: Icons.vaccines_rounded,
          accent: AppColors.amber,
          child: Column(children: [
            for (final v in sp['vaccines'] as List)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Icon(Icons.event_available_rounded, size: 18, color: AppColors.amber),
                  const SizedBox(width: 10),
                  Expanded(child: Text(loc(v))),
                ]),
              ),
          ]),
        ),
        const SizedBox(height: 12),
        Text(tr('disclaimer'), textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  final String text;
  const _Pill(this.text);
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.92), borderRadius: BorderRadius.circular(20)),
        child: Text(text, style: const TextStyle(color: AppColors.navy, fontWeight: FontWeight.w600, fontSize: 13)),
      );
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _InfoRow(this.icon, this.label, this.value);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 18, color: AppColors.sky),
          const SizedBox(width: 10),
          SizedBox(width: 96, child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.ink))),
        ]),
      );
}

class _Loading extends StatelessWidget {
  final File photo;
  const _Loading({required this.photo});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: SizedBox(height: 220, width: double.infinity, child: Image.file(photo, fit: BoxFit.cover)),
          ),
          const SizedBox(height: 28),
          const CircularProgressIndicator(color: AppColors.sky),
          const SizedBox(height: 16),
          Text(tr('analysing'), style: Theme.of(context).textTheme.titleMedium),
        ]),
      );
}

class _Message extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Message({required this.icon, required this.text});
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 48, color: AppColors.coral),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center),
          ]),
        ),
      );
}
