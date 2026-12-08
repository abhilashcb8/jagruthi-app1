import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Bundled breed + health knowledge base (assets/data/breeds.json).
class KnowledgeBase {
  KnowledgeBase._();
  static final KnowledgeBase instance = KnowledgeBase._();
  Map<String, dynamic>? _data;

  Future<void> load() async {
    _data ??= jsonDecode(await rootBundle.loadString('assets/data/breeds.json'));
  }

  Map<String, dynamic> get data => _data!;
  List<String> get labels => List<String>.from(data['labels']);
  Map<String, dynamic> breed(String label) => Map<String, dynamic>.from(data['breeds'][label]);
  Map<String, dynamic> species(String key) => Map<String, dynamic>.from(data['species'][key]);
  List<dynamic> get observe => data['observe'];
  List<dynamic> get redFlags => data['redFlags'];
}

class HistoryItem {
  final String label;
  final double score;
  final String imagePath;
  final DateTime time;
  HistoryItem(this.label, this.score, this.imagePath, this.time);

  Map<String, dynamic> toJson() =>
      {'label': label, 'score': score, 'image': imagePath, 'time': time.toIso8601String()};
  static HistoryItem fromJson(Map<String, dynamic> j) =>
      HistoryItem(j['label'], (j['score'] as num).toDouble(), j['image'], DateTime.parse(j['time']));
}

/// Local-only storage: history and the user's own vet contact. Nothing leaves the phone.
class LocalStore {
  static const _kHistory = 'history_v1';
  static const _kVetName = 'vet_name';
  static const _kVetPhone = 'vet_phone';
  static const _kLang = 'lang';

  static Future<List<HistoryItem>> history() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getStringList(_kHistory) ?? [];
    return raw.map((s) => HistoryItem.fromJson(jsonDecode(s))).toList();
  }

  static Future<void> addHistory(String label, double score, File photo) async {
    final dir = await getApplicationDocumentsDirectory();
    final name = 'id_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final saved = await photo.copy('${dir.path}/$name');
    final p = await SharedPreferences.getInstance();
    final list = p.getStringList(_kHistory) ?? [];
    list.insert(0, jsonEncode(HistoryItem(label, score, saved.path, DateTime.now()).toJson()));
    await p.setStringList(_kHistory, list.take(50).toList());
  }

  static Future<void> clearHistory() async {
    final p = await SharedPreferences.getInstance();
    for (final h in await history()) {
      final f = File(h.imagePath);
      if (await f.exists()) await f.delete();
    }
    await p.remove(_kHistory);
  }

  static Future<(String, String)> vet() async {
    final p = await SharedPreferences.getInstance();
    return (p.getString(_kVetName) ?? '', p.getString(_kVetPhone) ?? '');
  }

  static Future<void> saveVet(String name, String phone) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_kVetName, name);
    await p.setString(_kVetPhone, phone);
  }

  static Future<String> lang() async =>
      (await SharedPreferences.getInstance()).getString(_kLang) ?? 'en';
  static Future<void> saveLang(String l) async =>
      (await SharedPreferences.getInstance()).setString(_kLang, l);
}
