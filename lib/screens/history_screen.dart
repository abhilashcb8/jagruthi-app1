import 'dart:io';
import 'package:flutter/material.dart';
import '../services/classifier.dart';
import '../services/store.dart';
import '../strings.dart';
import '../theme.dart';
import '../widgets/branded_scaffold.dart';
import 'result_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<HistoryItem>? _items;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final h = await LocalStore.history();
    if (mounted) setState(() => _items = h);
  }

  String _date(DateTime t) =>
      '${t.day.toString().padLeft(2, '0')}/${t.month.toString().padLeft(2, '0')}/${t.year}  '
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final kb = KnowledgeBase.instance;
    final items = _items;
    return BrandedScaffold(
      showBack: true,
      subtitle: tr('history'),
      body: items == null
          ? const Center(child: CircularProgressIndicator())
          : items.isEmpty
              ? Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.history_rounded, size: 56, color: AppColors.skySoft),
                    const SizedBox(height: 8),
                    Text(tr('noHistory'), style: Theme.of(context).textTheme.bodySmall),
                  ]),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length + 1,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    if (i == items.length) {
                      return TextButton.icon(
                        onPressed: () async {
                          await LocalStore.clearHistory();
                          _load();
                        },
                        icon: const Icon(Icons.delete_outline_rounded, color: AppColors.muted),
                        label: Text(tr('clear'), style: const TextStyle(color: AppColors.muted)),
                      );
                    }
                    final h = items[i];
                    final b = kb.breed(h.label);
                    final f = File(h.imagePath);
                    return Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(10),
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                            width: 60,
                            height: 60,
                            child: f.existsSync()
                                ? Image.file(f, fit: BoxFit.cover)
                                : Container(color: AppColors.skyLight, child: Center(child: Text(b['emoji']))),
                          ),
                        ),
                        title: Text(loc(b['name']), style: Theme.of(context).textTheme.titleMedium),
                        subtitle: Text('${loc(kb.species(b['species'])['name'])} · ${_date(h.time)}'),
                        trailing: Text('${(h.score * 100).round()}%',
                            style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.green)),
                        onTap: f.existsSync()
                            ? () => Navigator.of(context).push(MaterialPageRoute(
                                builder: (_) => ResultScreen(
                                    photo: f,
                                    preset: ClassifyResult([Prediction(h.label, h.score)], false))))
                            : null,
                      ),
                    );
                  },
                ),
    );
  }
}
