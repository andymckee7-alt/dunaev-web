import 'package:flutter/material.dart';
import 'content.dart';
import 'quiz.dart';

class TopicSelectionScreen extends StatelessWidget {
  final List<Preparation> preparations;
  const TopicSelectionScreen({super.key, required this.preparations});

  // Словарь для перевода технических названий тем в красивые русские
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
    // Получаем уникальный список всех тем из базы
    final uniqueTopics = preparations.map((p) => p.topic).where((t) => t.isNotEmpty).toSet().toList();
    uniqueTopics.sort(); // Сортируем по алфавиту

    return Scaffold(
      appBar: AppBar(
        title: const Text('Выбор темы тренировки'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Кнопка "Все темы" (как было раньше)
          Card(
            color: Colors.teal.shade50,
            child: ListTile(
              leading: const Icon(Icons.all_inclusive, color: Colors.teal),
              title: const Text('Все темы (Случайно)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              subtitle: Text('${preparations.length} препаратов'),
              onTap: () {
                Navigator.pushReplacement(context, MaterialPageRoute(
                  builder: (context) => QuizScreen(preparations: preparations),
                ));
              },
            ),
          ),
          const SizedBox(height: 16),
          const Text('Или выберите конкретную систему:', style: TextStyle(fontSize: 16, color: Colors.grey)),
          const SizedBox(height: 8),
          
          // Список конкретных тем
          ...uniqueTopics.map((topic) {
            final filteredPreps = preparations.where((p) => p.topic == topic).toList();
            final displayName = topicNames[topic] ?? topic; // Берем красивое имя из словаря
            
            return Card(
              child: ListTile(
                leading: const Icon(Icons.folder, color: Colors.blueGrey),
                title: Text(displayName),
                subtitle: Text('${filteredPreps.length} препаратов'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.pushReplacement(context, MaterialPageRoute(
                    builder: (context) => QuizScreen(preparations: filteredPreps),
                  ));
                },
              ),
            );
          }),
        ],
      ),
    );
  }
}