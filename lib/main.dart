import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'content.dart';
import 'progress.dart';
import 'topic_selection.dart';
import 'exam.dart';
import 'instructions.dart';
import 'quiz.dart';
import 'statistics.dart';
import 'splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Progress.init();
  final content = await Content.load();
  runApp(HistoApp(content: content));
}

class HistoApp extends StatelessWidget {
  final Content content;
  const HistoApp({super.key, required this.content});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dunaev',
      theme: ThemeData(
        colorSchemeSeed: Colors.teal, 
        useMaterial3: true,
      ),
      home: SplashScreen(content: content),
    );
  }
}

class HomeScreen extends StatelessWidget {
  final Content content;
  const HomeScreen({super.key, required this.content});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // Увеличиваем высоту шапки, чтобы поместились две строки
        toolbarHeight: 80, 
        title: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Dunaev',
              style: TextStyle(
                fontSize: 24, 
                fontWeight: FontWeight.bold, 
                letterSpacing: 1.5, 
                color: Colors.black87 // Темный цвет для читаемости
              ),
            ),
            Text(
              'гистологический тренажёр',
              style: TextStyle(
                fontSize: 12, 
                fontWeight: FontWeight.normal, 
                color: Colors.black54 // Темно-серый цвет
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart),
            tooltip: 'Моя статистика',
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(
                builder: (context) => StatisticsScreen(preparations: content.preparations),
              ));
            },
          ),
          IconButton(
            icon: const Icon(Icons.help_outline),
            tooltip: 'Правила игры',
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(
                builder: (context) => const InstructionScreen(),
              ));
            },
          ),
        ],
      ),
      body: OrientationBuilder(
        builder: (context, orientation) {
          final isLandscape = orientation == Orientation.landscape;
          
          final buttons = [
            ElevatedButton.icon(
              icon: const Icon(Icons.fitness_center),
              label: const Text('Тренировка (Звёзды)', style: TextStyle(fontSize: 18)),
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(20)),
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(
                  builder: (context) => TopicSelectionScreen(preparations: content.preparations),
                ));
              },
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: const Icon(Icons.autorenew),
              label: const Text('Умное повторение (SRS)', style: TextStyle(fontSize: 18)),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(20),
                backgroundColor: Colors.indigo.shade400,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(
                  builder: (context) => QuizScreen(preparations: content.preparations, isSrsMode: true),
                ));
              },
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: const Icon(Icons.school),
              label: const Text('Симуляция экзамена', style: TextStyle(fontSize: 18)),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(20),
                backgroundColor: Colors.teal.shade700,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(
                  builder: (context) => ExamScreen(preparations: content.preparations),
                ));
              },
            ),
          ];

          if (isLandscape) {
            return Row(
              children: [
                const Expanded(
                  flex: 1, 
                  child: Center(
                    child: Icon(Icons.science, size: 100, color: Colors.teal)
                  )
                ),
                Expanded(
                  flex: 2,
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center, 
                        crossAxisAlignment: CrossAxisAlignment.stretch, 
                        children: buttons
                      ),
                    ),
                  ),
                ),
              ],
            );
          }

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.science, size: 80, color: Colors.teal),
                  const SizedBox(height: 30),
                  ...buttons,
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}