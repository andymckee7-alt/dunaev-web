import 'package:flutter/material.dart';
import 'content.dart';
import 'progress.dart';

class StatisticsScreen extends StatelessWidget {
  final List<Preparation> preparations;
  const StatisticsScreen({super.key, required this.preparations});

  static const Map<String, String> topicNames = {
    'general_histology': 'Общая гистология',
    'nervous_system': 'Нервная система',
    'immune_system': 'Иммунная система',
    'cardiovascular_system': 'Сердечно-сосудистая система',
    'endocrine_system': 'Эндокринная система',
    'skin': 'Кожа и её производные',
    'urinary_system': 'Мочевыделительная система',
    'reproductive_system': 'Репродуктивная система',
    'sensory': 'Органы чувств',
    'respiratory_system': 'Дыхательная система',
    'digestive_system': 'Пищеварительная система',
  };

  @override
  Widget build(BuildContext context) {
    final totalPreps = preparations.length;
    final learned = Progress.learnedPreparationsCount;
    final stars = Progress.totalStars;
    final hearts = Progress.totalHearts;

    // Считаем SRS-мастерство
    int masteredSrs = 0;
    for (var p in preparations) {
      if (Progress.getSrsLevel(p.slug) == 5) masteredSrs++;
    }

    // Собираем статистику по темам
    final Map<String, List<Preparation>> byTopic = {};
    for (var p in preparations) {
      byTopic.putIfAbsent(p.topic, () => []).add(p);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Моя статистика'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ОБЩИЙ ПРОГРЕСС
          _buildStatCard(
            title: 'Общий прогресс',
            icon: Icons.bar_chart,
            color: Colors.blue,
            child: Column(
              children: [
                _buildProgressRow('Изучено препаратов', learned, totalPreps, Colors.teal),
                const SizedBox(height: 12),
                _buildProgressRow('Собрано звезд ★', stars, totalPreps * 2, Colors.amber),
                const SizedBox(height: 12),
                _buildProgressRow('Собрано сердечек ❤️', hearts, totalPreps * 2, Colors.red),
              ],
            ),
          ),

          // SRS ПРОГРЕСС
          _buildStatCard(
            title: 'Умное повторение (SRS)',
            icon: Icons.autorenew,
            color: Colors.indigo,
            child: Column(
              children: [
                Text(
                  'Доведено до 5 уровня: $masteredSrs из $totalPreps',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                LinearProgressIndicator(
                  value: totalPreps > 0 ? masteredSrs / totalPreps : 0,
                  backgroundColor: Colors.indigo.shade100,
                  color: Colors.indigo,
                  minHeight: 10,
                  borderRadius: BorderRadius.circular(10),
                ),
                const SizedBox(height: 10),
                const Text(
                  '5-й уровень означает, что вы помните этот препарат идеально и не забудете его на экзамене.',
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                ),
              ],
            ),
          ),

          // ПРОГРЕСС ПО ТЕМАМ
          _buildStatCard(
            title: 'Прогресс по темам',
            icon: Icons.folder_special,
            color: Colors.orange,
            child: Column(
              children: byTopic.entries.map((entry) {
                final topic = entry.key;
                final preps = entry.value;
                int topicLearned = preps.where((p) => Progress.starsFor(p.slug) > 0).length;
                final displayName = topicNames[topic] ?? topic;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(child: Text(displayName, style: const TextStyle(fontWeight: FontWeight.bold))),
                          Text('$topicLearned / ${preps.length}', style: const TextStyle(color: Colors.grey)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      LinearProgressIndicator(
                        value: preps.isNotEmpty ? topicLearned / preps.length : 0,
                        backgroundColor: Colors.grey.shade300,
                        color: topicLearned == preps.length ? Colors.green : Colors.orange,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({required String title, required IconData icon, required Color color, required Widget child}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 28),
                const SizedBox(width: 10),
                Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
              ],
            ),
            const Divider(height: 24),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildProgressRow(String label, int current, int max, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
            Text('$current / $max', style: TextStyle(fontWeight: FontWeight.bold, color: color)),
          ],
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: max > 0 ? current / max : 0,
          backgroundColor: color.withOpacity(0.2),
          color: color,
          minHeight: 10,
          borderRadius: BorderRadius.circular(10),
        ),
      ],
    );
  }
}