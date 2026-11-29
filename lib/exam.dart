import 'dart:math';
import 'package:flutter/material.dart';
import 'content.dart';
import 'progress.dart'; 

class ExamScreen extends StatefulWidget {
  final List<Preparation> preparations;
  const ExamScreen({super.key, required this.preparations});

  @override
  State<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends State<ExamScreen> {
  final _rng = Random();
  final TransformationController _transformController = TransformationController();

  late Preparation currentPrep;
  late List<Preparation> examPool;
  
  int stage = 1; 
  Region? targetRegion;
  
  List<String> options = [];
  String? selectedOption;
  bool? isCorrect;
  String? regionFeedback;

  @override
  void initState() {
    super.initState();
    examPool = widget.preparations.where((p) => p.regions.isNotEmpty).toList();
    if (examPool.isEmpty) examPool = widget.preparations;
    
    _startNextPrep();
  }

  void _startNextPrep() {
    currentPrep = examPool[_rng.nextInt(examPool.length)];
    stage = 1;
    selectedOption = null;
    isCorrect = null;
    regionFeedback = null;
    _transformController.value = Matrix4.identity();
    _setupStage1Options();
    setState(() {});
  }

  void _setupStage1Options() {
    final set = <String>{currentPrep.titleRu};
    final sameTopic = widget.preparations.where((p) => p.topic == currentPrep.topic && p.slug != currentPrep.slug).toList();
    sameTopic.shuffle(_rng);
    for (var p in sameTopic) { if (set.length < 4) set.add(p.titleRu); }

    if (set.length < 4) {
      final sameTissue = widget.preparations.where((p) => p.tissue == currentPrep.tissue && p.slug != currentPrep.slug && !set.contains(p.titleRu)).toList();
      sameTissue.shuffle(_rng);
      for (var p in sameTissue) { if (set.length < 4) set.add(p.titleRu); }
    }

    while (set.length < 4 && set.length < widget.preparations.length) {
      set.add(widget.preparations[_rng.nextInt(widget.preparations.length)].titleRu);
    }
    options = set.toList()..shuffle(_rng);
  }

  void _answerStage1(String option) async {
    if (selectedOption != null) return;
    setState(() { selectedOption = option; isCorrect = option == currentPrep.titleRu; });

    if (isCorrect!) {
      await Future.delayed(const Duration(milliseconds: 1000));
      if (mounted) _setupStage2();
    }
  }

  void _setupStage2() {
    stage = 2;
    selectedOption = null;
    isCorrect = null;
    targetRegion = currentPrep.regions[_rng.nextInt(currentPrep.regions.length)];
    
    final set = <String>{targetRegion!.labels['ru'] ?? 'Структура'};
    for (var r in currentPrep.regions) {
      final label = r.labels['ru'];
      if (label != null) set.add(label);
    }
    
    if (set.length < 4) {
      final allRegions = widget.preparations.expand((p) => p.regions).toList();
      while (set.length < 4 && set.length < allRegions.length) {
        final regLabel = allRegions[_rng.nextInt(allRegions.length)].labels['ru'];
        if (regLabel != null) set.add(regLabel);
      }
    }
    options = set.toList()..shuffle(_rng);
    setState(() {});
  }

  void _answerStage2(String option) async {
    if (selectedOption != null) return;
    setState(() { selectedOption = option; isCorrect = option == targetRegion!.labels['ru']; });

    if (isCorrect!) {
      await Progress.addHearts(currentPrep.slug, 1); 
      
      await Future.delayed(const Duration(milliseconds: 1000));
      if (mounted) {
        final polygonRegions = currentPrep.regions.where((r) => r.type == 'polygon').toList();
        
        if (polygonRegions.isNotEmpty) {
          targetRegion = polygonRegions[_rng.nextInt(polygonRegions.length)];
          stage = 3;
          selectedOption = null;
          isCorrect = null;
          regionFeedback = null;
          setState(() {});
        } else {
          stage = 4;
          regionFeedback = '🎉 Отлично! Вы прошли этап 2.\nДля этого препарата нет полигональных структур для поиска.';
          setState(() {});
        }
      }
    }
  }

  void _handleTap(TapDownDetails details, Size imageSize) async {
    if (stage != 3 || targetRegion == null) return;

    final scenePoint = _transformController.toScene(details.localPosition);
    final tapX = scenePoint.dx / imageSize.width;
    final tapY = scenePoint.dy / imageSize.height;

    bool isInside = false;
    final poly = targetRegion!.polygon;
    for (int i = 0, j = poly.length - 1; i < poly.length; j = i++) {
      if (((poly[i].y > tapY) != (poly[j].y > tapY)) &&
          (tapX < (poly[j].x - poly[i].x) * (tapY - poly[i].y) / (poly[j].y - poly[i].y) + poly[i].x)) {
        isInside = !isInside;
      }
    }

    if (isInside) {
      await Progress.addHearts(currentPrep.slug, 1); 
      setState(() { stage = 4; regionFeedback = '🎉 Отлично! Вы нашли: ${targetRegion!.labels['ru']}'; });
    } else {
      setState(() { regionFeedback = '❌ Мимо. Попробуйте еще раз.'; });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (Progress.learnedPreparationsCount < 40) {
      return Scaffold(
        appBar: AppBar(title: const Text('Экзамен закрыт')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.lock, size: 100, color: Colors.grey),
                const SizedBox(height: 20),
                const Text('Симуляция экзамена заблокирована', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                const SizedBox(height: 10),
                Text('Чтобы сдавать экзамен, вам нужно изучить 40 препаратов в режиме тренировки.\nИзучено: ${Progress.learnedPreparationsCount} из 40', style: const TextStyle(fontSize: 16, color: Colors.grey), textAlign: TextAlign.center),
                const SizedBox(height: 30),
                ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Вернуться назад')),
              ],
            ),
          ),
        ),
      );
    }

    if (examPool.isEmpty) return Scaffold(appBar: AppBar(), body: const Center(child: Text('Нет данных для экзамена')));

    return Scaffold(
      appBar: AppBar(
        title: _buildAppBarTitle(),
        centerTitle: true,
        leading: IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
      ),
      body: OrientationBuilder(
        builder: (context, orientation) {
          if (orientation == Orientation.landscape) {
            return Row(
              children: [
                Expanded(flex: 3, child: _buildImageArea()),
                Expanded(flex: 2, child: Padding(padding: const EdgeInsets.all(8.0), child: _buildBottomPanel())),
              ],
            );
          }
          return Column(
            children: [
              Expanded(flex: 3, child: _buildImageArea()),
              Expanded(flex: 2, child: Padding(padding: const EdgeInsets.all(12), child: _buildBottomPanel())),
            ],
          );
        },
      ),
    );
  }

  Widget _buildImageArea() {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth <= 0 || constraints.maxHeight <= 0) return const Center(child: CircularProgressIndicator());
        final aspectRatio = (currentPrep.imageWidth / currentPrep.imageHeight);
        double displayWidth = constraints.maxWidth;
        double displayHeight = displayWidth / aspectRatio;
        if (displayHeight > constraints.maxHeight) { displayHeight = constraints.maxHeight; displayWidth = displayHeight * aspectRatio; }
        final imageSize = Size(displayWidth, displayHeight);

        String imageToShow = currentPrep.image;
        if (stage == 4 && currentPrep.imageHigh != null) imageToShow = currentPrep.imageHigh!;

        return GestureDetector(
          onTapDown: (details) => _handleTap(details, imageSize),
          child: Container(
            color: Colors.grey.shade200,
            child: InteractiveViewer(
              transformationController: _transformController,
              minScale: 1.0, maxScale: 4.0,
              child: Center(
                child: SizedBox(
                  width: displayWidth,
                  height: displayHeight,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset('assets/$imageToShow', fit: BoxFit.fill),
                      if (stage == 2 && targetRegion != null)
                        CustomPaint(painter: PolygonPainter(polygon: targetRegion!.polygon, color: Colors.yellow.withValues(alpha: 0.5))),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }
    );
  }

  Widget _buildAppBarTitle() {
    final stats = '★ ${Progress.totalStars} | ❤️ ${Progress.totalHearts}';
    switch (stage) {
      case 1: return Text('Этап 1: Узнайте препарат\n$stats', textAlign: TextAlign.center, style: const TextStyle(fontSize: 16));
      case 2: return Text('Этап 2: Что за структура?\n$stats', textAlign: TextAlign.center, style: const TextStyle(fontSize: 16));
      case 3: return Text('Найдите: ${targetRegion!.labels['ru']}\n$stats', textAlign: TextAlign.center, style: const TextStyle(fontSize: 16));
      case 4: return const Text('Экзамен сдан! 🎓');
      default: return const Text('Экзамен');
    }
  }

  Widget _buildBottomPanel() {
    if (stage == 4) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(regionFeedback ?? '', textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, color: Colors.green, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          ElevatedButton(onPressed: _startNextPrep, child: const Text('Следующий препарат')),
        ],
      );
    }

    if (stage == 3) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (regionFeedback != null)
            Text(regionFeedback!, textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: regionFeedback!.contains('❌') ? Colors.red : Colors.green)),
          const SizedBox(height: 16),
          const Text('Тапните по фото, чтобы найти структуру', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            children: options.map((o) {
              Color? color;
              if (selectedOption != null) {
                if (o == (stage == 1 ? currentPrep.titleRu : targetRegion!.labels['ru'])) {
                  color = Colors.green.shade200;
                } else if (o == selectedOption) {
                  color = Colors.red.shade200;
                }
              }
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 0),
                color: color,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 0),
                  title: Text(o, style: const TextStyle(fontSize: 14)),
                  onTap: selectedOption == null ? () => (stage == 1 ? _answerStage1(o) : _answerStage2(o)) : null,
                ),
              );
            }).toList(),
          ),
        ),
        if (selectedOption != null && !isCorrect!)
          TextButton(onPressed: () => setState(() { selectedOption = null; isCorrect = null; }), child: const Text('Попробовать ещё раз')),
      ],
    );
  }
}

class PolygonPainter extends CustomPainter {
  final List<OffsetPoint> polygon;
  final Color color;
  PolygonPainter({required this.polygon, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color..style = PaintingStyle.fill;
    final outlinePaint = Paint()
      ..color = Colors.orange.shade700
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    if (polygon.isNotEmpty) {
      if (polygon.length == 1) {
        final center = Offset(polygon[0].x * size.width, polygon[0].y * size.height);
        canvas.drawCircle(center, 25, paint);
        canvas.drawCircle(center, 25, outlinePaint);
        return;
      }
      
      final path = Path();
      path.moveTo(polygon[0].x * size.width, polygon[0].y * size.height);
      for (int i = 1; i < polygon.length; i++) {
        path.lineTo(polygon[i].x * size.width, polygon[i].y * size.height);
      }
      path.close();
      canvas.drawPath(path, paint);
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}