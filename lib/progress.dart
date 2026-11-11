import 'dart:math';
import 'package:hive_flutter/hive_flutter.dart';

class Progress {
  static const _boxName = 'progress';

  static Future<void> init() async {
    await Hive.openBox(_boxName);
  }

  static Box get _box => Hive.box(_boxName);

  // --- ЗВЕЗДЫ И СЕРДЕЧКИ ---
  static int starsFor(String slug) => _box.get('stars_$slug', defaultValue: 0) as int;
  static Future<void> addStars(String slug, int n) async {
    int current = starsFor(slug);
    if (current < 2) { await _box.put('stars_$slug', min(current + n, 2)); }
  }

  static int heartsFor(String slug) => _box.get('hearts_$slug', defaultValue: 0) as int;
  static Future<void> addHearts(String slug, int n) async {
    int current = heartsFor(slug);
    if (current < 2) { await _box.put('hearts_$slug', min(current + n, 2)); }
  }

  static int get totalStars {
    var total = 0;
    for (final k in _box.keys) { if (k is String && k.startsWith('stars_')) total += _box.get(k) as int; }
    return total;
  }

  static int get totalHearts {
    var total = 0;
    for (final k in _box.keys) { if (k is String && k.startsWith('hearts_')) total += _box.get(k) as int; }
    return total;
  }

  static int get learnedPreparationsCount {
    int count = 0;
    for (final k in _box.keys) { if (k is String && k.startsWith('stars_') && (_box.get(k) as int) > 0) count++; }
    return count;
  }

  // --- ИНТЕРВАЛЬНОЕ ПОВТОРЕНИЕ (SRS) ---
  
  static int getSrsLevel(String slug) => _box.get('srs_level_$slug', defaultValue: 0) as int;
  
  static DateTime getSrsDueDate(String slug) {
    final timestamp = _box.get('srs_due_$slug', defaultValue: 0) as int;
    return DateTime.fromMillisecondsSinceEpoch(timestamp);
  }

  static Future<void> updateSrs(String slug, bool isCorrect) async {
    int currentLevel = getSrsLevel(slug);
    int newLevel = currentLevel;
    int daysToAdd = 0;

    if (isCorrect) {
      if (currentLevel == 0) { newLevel = 1; daysToAdd = 1; }
      else if (currentLevel == 1) { newLevel = 2; daysToAdd = 3; }
      else if (currentLevel == 2) { newLevel = 3; daysToAdd = 7; }
      else if (currentLevel == 3) { newLevel = 4; daysToAdd = 21; }
      else if (currentLevel == 4) { newLevel = 5; daysToAdd = 60; }
      else { newLevel = 5; daysToAdd = 60; }
    } else {
      newLevel = max(0, currentLevel - 1);
      daysToAdd = 0; 
    }

    // ВНИМАНИЕ: Для тестов мы используем минуты вместо дней! 
    // В релизе замените Duration(minutes: daysToAdd) на Duration(days: daysToAdd)
    final dueDate = DateTime.now().add(Duration(minutes: daysToAdd)); 
    
    await _box.put('srs_level_$slug', newLevel);
    await _box.put('srs_due_$slug', dueDate.millisecondsSinceEpoch);
  }

  // Получаем список слагов препаратов, которые пора повторить
  static List<String> getDuePreparations(List<String> allSlugs) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return allSlugs.where((slug) {
      final due = _box.get('srs_due_$slug', defaultValue: 0) as int;
      return due <= now;
    }).toList();
  }
}