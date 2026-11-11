import 'dart:math';
import 'package:flutter/material.dart';
import 'content.dart';
import 'progress.dart';

class QuizScreen extends StatefulWidget {
  final List<Preparation> preparations;
  final bool isSrsMode; 

  const QuizScreen({super.key, required this.preparations, this.isSrsMode = false});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final _rng = Random();
  final TransformationController _transformController = TransformationController();
  
  late Preparation current;
  late List<Preparation> options;
  Preparation? answered;
  int attemptNumber = 1;
  bool _isFirstQuestion = true;

  bool isRegionMode = false;
  Region? currentRegionToFind;
  String? regionFeedback;
  bool? isRegionCorrect;

  bool isFinished = false; 

  @override
  void initState() {
    super.initState();
    _next();
  }

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  void _next() {
    final pool = widget.preparations;
    Preparation nextPrep;

    if (widget.isSrsMode) {
      final allSlugs = widget.preparations.map((p) => p.slug).toList();
      final dueSlugs = Progress.getDuePreparations(allSlugs);
      
      if (dueSlugs.isEmpty) {
        setState(() => isFinished = true);
        return;
      }
      
      final randomDueSlug = dueSlugs[_rng.nextInt(dueSlugs.length)];
      nextPrep = widget.preparations.firstWhere((p) => p.slug == randomDueSlug);
    } else {
      if (_isFirstQuestion) {
        nextPrep = pool[_rng.nextInt(pool.length)];
        _isFirstQuestion = false;
      } else {
        do {
          nextPrep = pool[_rng.nextInt(pool.length)];
        } while (pool.length > 1 && nextPrep.slug == current.slug);
      }
    }

    current = nextPrep;

    final set = <Preparation>{current};
    final sameTopic = widget.preparations.where((p) => p.topic == current.topic && p.slug != current.slug).toList();
    sameTopic.shuffle(_rng);
    for (var p in sameTopic) { if (set.length < 4) set.add(p); }

    if (set.length < 4) {
      final sameTissue = widget.preparations.where((p) => p.tissue == current.tissue && p.slug != current.slug && !set.contains(p)).toList();
      sameTissue.shuffle(_rng);
      for (var p in sameTissue) { if (set.length < 4) set.add(p); }
    }

    while (set.length < 4 && set.length < widget.preparations.length) {
      final randomP = widget.preparations[_rng.nextInt(widget.preparations.length)];
      if (!set.contains(randomP)) { set.add(randomP); }
    }

    options = set.toList()..shuffle(_rng);
    
    answered = null;
    attemptNumber = 1;
    isRegionMode = false;
    currentRegionToFind = null;
    regionFeedback = null;
    isRegionCorrect = null;
    _transformController.value = Matrix4.identity(); 
    
    setState(() {});
  }

  void _answer(Preparation p) async {
    if (answered != null) return;
    final correct = p.slug == current.slug;
    setState(() => answered = p);
    
    int oldLearnedCount = Progress.learnedPreparationsCount;

    if (widget.isSrsMode) {
      await Progress.updateSrs(current.slug, correct);
    } else if (correct) {
      final stars = attemptNumber == 1 ? 2 : (attemptNumber == 2 ? 1 : 0);
      if (stars > 0) await Progress.addStars(current.slug, stars);
    }

    int newLearnedCount = Progress.learnedPreparationsCount;
    if (oldLearnedCount < 40 && newLearnedCount >= 40) {
      if (mounted) _showAchievementDialog(context);
    }

    if (correct) {
      setState(() {});
      await Future.delayed(const Duration(milliseconds: 1200));
      if (mounted) _next();
    }
  }

  void _showDescriptionDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.5,
          maxChildSize: 0.9,
          minChildSize: 0.3,
          builder: (context, scrollController) {
            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: ListView(
                controller: scrollController,
                children: [
                  Center(child: Container(width: 50, height: 5, decoration: BoxDecoration(color: Colors.grey.shade400, borderRadius: BorderRadius.circular(10)))),
                  const SizedBox(height: 20),
                  Text(current.titleRu, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.teal)),
                  const SizedBox(height: 16),
                  const Text('Описание препарата:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey)),
                  const SizedBox(height: 8),
                  Text(current.description['ru']?.isNotEmpty == true ? current.description['ru']! : 'Описание для этого препарата пока не добавлено.', style: const TextStyle(fontSize: 16, height: 1.5)),
                  const Divider(height: 40),
                  _buildInfoRow(Icons.color_lens, 'Окраска', current.stain),
                  _buildInfoRow(Icons.zoom_in, 'Увеличение', current.magnification),
                  _buildInfoRow(Icons.folder, 'Тема', current.topic),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.teal),
          const SizedBox(width: 10),
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.bold)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  void _showAchievementDialog(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Achievement',
      barrierColor: Colors.black.withOpacity(0.8),
      transitionDuration: const Duration(milliseconds: 500),
      pageBuilder: (ctx, anim1, anim2) => const SizedBox(),
      transitionBuilder: (ctx, anim1, anim2, child) {
        final curve = CurvedAnimation(parent: anim1, curve: Curves.elasticOut);
        return ScaleTransition(
          scale: curve,
          child: Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            backgroundColor: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [Colors.amber.shade300, Colors.orange.shade600], begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [BoxShadow(color: Colors.orange.withOpacity(0.6), blurRadius: 30, spreadRadius: 10)]
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.emoji_events, size: 80, color: Colors.white),
                  const SizedBox(height: 16),
                  const Text('ДОСТИЖЕНИЕ!', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                  const SizedBox(height: 8),
                  const Text('Уровень «Платина»', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  const Text('Вы изучили 40 препаратов!\nТеперь вам доступны:\n\n🔍 Поиск структур на фото\n🎓 Симуляция экзамена', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 15, height: 1.4)),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.orange.shade800, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Забрать награду!', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  )
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _retry() {
    setState(() {
      answered = null;
      attemptNumber++;
    });
  }

  void _startRegionMode() {
    if (current.regions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Для этого препарата пока нет разметки структур.')));
      return;
    }
    final randomRegion = current.regions[_rng.nextInt(current.regions.length)];
    setState(() {
      isRegionMode = true;
      currentRegionToFind = randomRegion;
      regionFeedback = null;
      isRegionCorrect = null;
      _transformController.value = Matrix4.identity();
    });
  }

  // === ОБНОВЛЕННЫЙ МЕТОД ПРОВЕРКИ ТАПА ===
  void _handleTap(TapDownDetails details, Size imageSize) async {
    if (!isRegionMode || currentRegionToFind == null) return;

    final scenePoint = _transformController.toScene(details.localPosition);
    final tapX = scenePoint.dx / imageSize.width;
    final tapY = scenePoint.dy / imageSize.height;

    bool isInside = false;

    if (currentRegionToFind!.type == 'point') {
      // ЛОГИКА ДЛЯ ТОЧКИ: проверяем расстояние
      final point = currentRegionToFind!.polygon.first;
      // Радиус допуска — 3% от ширины картинки (обычно это ~30-40 пикселей)
      final double hitRadius = 0.03; 
      
      final dist = sqrt(pow(tapX - point.x, 2) + pow(tapY - point.y, 2));
      
      if (dist <= hitRadius) {
        isInside = true;
      }
    } else {
      // ЛОГИКА ДЛЯ ПОЛИГОНА: Ray Casting
      final poly = currentRegionToFind!.polygon;
      for (int i = 0, j = poly.length - 1; i < poly.length; j = i++) {
        if (((poly[i].y > tapY) != (poly[j].y > tapY)) &&
            (tapX < (poly[j].x - poly[i].x) * (tapY - poly[i].y) / (poly[j].y - poly[i].y) + poly[i].x)) {
          isInside = !isInside;
        }
      }
    }

    if (isInside && isRegionCorrect != true) {
      await Progress.addHearts(current.slug, 1);
    }

    setState(() {
      isRegionCorrect = isInside;
      regionFeedback = isInside ? '✅ Верно! Вы нашли: ${currentRegionToFind!.labels['ru']}' : '❌ Мимо. Попробуйте еще раз.';
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isFinished) {
      return Scaffold(
        appBar: AppBar(title: const Text('Умное повторение')),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle, size: 100, color: Colors.green),
              SizedBox(height: 20),
              Text('На сегодня всё!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              SizedBox(height: 10),
              Text('Вы повторили все запланированные карточки.\nВозвращайтесь завтра!', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      );
    }

    final isCorrect = answered?.slug == current.slug;
    final srsLevel = Progress.getSrsLevel(current.slug);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(isRegionMode ? 'Найдите: ${currentRegionToFind!.labels['ru']}' : widget.isSrsMode ? 'SRS: Уровень $srsLevel/5' : '★ ${Progress.totalStars}  |  ❤️ ${Progress.totalHearts}'),
        centerTitle: true,
        leading: isRegionMode ? IconButton(icon: const Icon(Icons.arrow_back), onPressed: _next) : null,
      ),
      body: OrientationBuilder(
        builder: (context, orientation) {
          if (orientation == Orientation.landscape) {
            return Row(
              children: [
                Expanded(flex: 3, child: _buildImageArea()),
                Expanded(flex: 2, child: Padding(padding: const EdgeInsets.all(8.0), child: isRegionMode ? _buildRegionModePanel() : _buildQuizPanel(isCorrect))),
              ],
            );
          }
          return Column(
            children: [
              Expanded(flex: 3, child: _buildImageArea()),
              Expanded(flex: 2, child: Padding(padding: const EdgeInsets.all(12), child: isRegionMode ? _buildRegionModePanel() : _buildQuizPanel(isCorrect))),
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
        final aspectRatio = (current.imageWidth / current.imageHeight);
        double displayWidth = constraints.maxWidth;
        double displayHeight = displayWidth / aspectRatio;
        if (displayHeight > constraints.maxHeight) { displayHeight = constraints.maxHeight; displayWidth = displayHeight * aspectRatio; }
        final imageSize = Size(displayWidth, displayHeight);

        return GestureDetector(
          onTapDown: (details) => _handleTap(details, imageSize),
          child: Container(
            color: Colors.grey.shade200,
            child: InteractiveViewer(
              transformationController: _transformController,
              minScale: 1.0, maxScale: 4.0,
              child: Center(
                child: SizedBox(
                  width: displayWidth, height: displayHeight,
                  child: Image.asset('assets/${current.image}', fit: BoxFit.fill),
                ),
              ),
            ),
          ),
        );
      }
    );
  }

  Widget _buildQuizPanel(bool isCorrect) {
    final hasEnoughProgress = Progress.learnedPreparationsCount >= 40;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!isRegionMode)
          Text(widget.isSrsMode ? 'Вспомните препарат' : 'Что на препарате?', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Expanded(
          child: ListView(
            children: options.map((o) {
              Color? color;
              if (answered != null) {
                final isThisTheAnswerUserClicked = o.slug == answered!.slug;
                final isThisTheCorrectAnswer = o.slug == current.slug;

                if (isThisTheAnswerUserClicked) {
                  if (isThisTheCorrectAnswer) { color = Colors.green.shade200; } 
                  else { color = Colors.red.shade200; }
                } else if (isThisTheCorrectAnswer && !isCorrect && attemptNumber >= 3) {
                  color = Colors.green.shade200;
                }
              }

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 0),
                color: color,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 0),
                  title: Text(o.titleRu, style: const TextStyle(fontSize: 14)),
                  onTap: answered == null ? () => _answer(o) : null,
                ),
              );
            }).toList(),
          ),
        ),
        
        if (answered != null)
          TextButton.icon(
            icon: const Icon(Icons.menu_book, color: Colors.teal),
            label: const Text('Посмотреть теорию', style: TextStyle(color: Colors.teal, fontSize: 16, fontWeight: FontWeight.bold)),
            onPressed: _showDescriptionDialog,
          ),

        if (answered != null && !isCorrect)
          TextButton(onPressed: _retry, child: const Text('Попробовать ещё раз')),
          
        if (!widget.isSrsMode && answered == null && current.regions.isNotEmpty)
          TextButton.icon(
            icon: Icon(hasEnoughProgress ? Icons.search : Icons.lock, color: hasEnoughProgress ? Colors.blue : Colors.grey),
            label: Text(hasEnoughProgress ? 'Режим поиска структур' : 'Поиск структур (Изучено ${Progress.learnedPreparationsCount}/40)', style: TextStyle(color: hasEnoughProgress ? Colors.blue : Colors.grey, fontSize: 13)),
            onPressed: hasEnoughProgress ? _startRegionMode : () {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Изучите 40 препаратов, чтобы открыть этот режим!'), backgroundColor: Colors.orange));
            },
          ),
      ],
    );
  }

  Widget _buildRegionModePanel() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (regionFeedback != null)
          Text(regionFeedback!, textAlign: TextAlign.center, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isRegionCorrect! ? Colors.green : Colors.red)),
        const SizedBox(height: 16),
        ElevatedButton(onPressed: _next, child: const Text('Вернуться к тесту')),
      ],
    );
  }
}