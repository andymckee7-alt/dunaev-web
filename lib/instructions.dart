import 'package:flutter/material.dart';

class InstructionScreen extends StatelessWidget {
  const InstructionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Правила тренажёра'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildSection(
            icon: Icons.fitness_center,
            color: Colors.blue,
            title: '1. Режим «Тренировка» и Звёзды (★)',
            text: 'Выберите тему или тренируйте всё подряд. За узнавание препарата по фото вы получаете звёзды:\n'
                '• 2 звезды — если ответили с первой попытки.\n'
                '• 1 звезда — если со второй.\n\n'
                'Важно: звёзды начисляются за уникальные препараты! Чем больше разных препаратов вы узнали, тем выше ваш уровень.',
          ),
          _buildSection(
            icon: Icons.favorite,
            color: Colors.red,
            title: '2. Сердечки (❤️)',
            text: 'Звездочки показывают, как хорошо вы знаете названия. А сердечки — насколько хорошо вы разбираетесь в структурах препарата.\n\n'
                'Вы получаете сердечки, когда правильно находите структуры на фото (в Тренировке или на Экзамене). Максимум можно получить 2 сердечка за один препарат.\n\n'
                '⚠️ Обратите внимание: Сердечки появятся в игре только после того, как вы разблокируете продвинутые режимы!',
          ),
          _buildSection(
            icon: Icons.lock,
            color: Colors.orange,
            title: '3. Система разблокировки',
            text: 'Чтобы открыть продвинутые режимы, вам нужно изучить 40 препаратов (получить за них хотя бы по 1 звезде).\n\n'
                '• Уровень 2 (Тап по структурам) открывается в режиме Тренировки.\n'
                '• Симуляция экзамена становится доступной на главном экране.\n'
                '• Именно с этого момента вы сможете начать зарабатывать сердечки!',
          ),
          _buildSection(
            icon: Icons.school,
            color: Colors.teal,
            title: '4. Симуляция экзамена',
            text: 'Это реальный экзамен, состоящий из трёх этапов:\n'
                '• Этап 1 (Удовлетворительно): Узнать препарат по фото.\n'
                '• Этап 2 (Хорошо): Назвать структуру, которую подсветит приложение.\n'
                '• Этап 3 (Отлично): Найти эту структуру пальцем на фото и рассмотреть её на большом увеличении.',
          ),
          // НОВЫЙ РАЗДЕЛ ПРО SRS
          _buildSection(
            icon: Icons.autorenew,
            color: Colors.indigo,
            title: '5. Умное повторение (SRS)',
            text: 'Этот режим работает как личный репетитор. Приложение запоминает, как хорошо вы знаете каждый препарат (от 0 до 5 уровня мастерства), и подсовывает вам те карточки, которые пора повторить.\n\n'
                'Отвечайте честно: если ошибетесь, препарат вернется к вам быстрее. Если ответите правильно — увидите его не скоро, чтобы вы могли сосредоточиться на том, что действительно забываете.',
          ),
          const SizedBox(height: 30),
          const Center(
            child: Text('Удачи в обучении! 🎓', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.teal)),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildSection({required IconData icon, required Color color, required String title, required String text}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 28),
                const SizedBox(width: 12),
                Expanded(child: Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color))),
              ],
            ),
            const SizedBox(height: 12),
            Text(text, style: const TextStyle(fontSize: 15, height: 1.4)),
          ],
        ),
      ),
    );
  }
}