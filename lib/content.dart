import 'dart:convert';
import 'package:flutter/services.dart';

class OffsetPoint {
  final double x, y;
  OffsetPoint(this.x, this.y);
}

class Region {
  final String type; // "polygon" или "point"
  final Map<String, String> labels;
  final List<OffsetPoint> polygon;
  
  Region({required this.type, required this.labels, required this.polygon});

  factory Region.fromJson(Map<String, dynamic> j) => Region(
        type: j['type'] as String? ?? 'polygon', // Если поля нет, считаем полигоном
        labels: Map<String, String>.from(j['labels'] as Map),
        polygon: (j['polygon'] as List)
            .map((p) => OffsetPoint(
                  (p['x'] as num).toDouble(),
                  (p['y'] as num).toDouble(),
                ))
            .toList(),
      );
}

class Preparation {
  final String slug;
  final Map<String, String> titles;
  final String organ;
  final String tissue;
  final String stain;
  final String magnification;
  final String topic;
  final String image;
  final String? imageMedium;
  final String? imageHigh;
  final int imageWidth;
  final int imageHeight;
  final List<Region> regions;
  final Map<String, String> description;

  Preparation({
    required this.slug,
    required this.titles,
    required this.organ,
    required this.tissue,
    required this.stain,
    required this.magnification,
    required this.topic,
    required this.image,
    this.imageMedium,
    this.imageHigh,
    required this.imageWidth,
    required this.imageHeight,
    required this.regions,
    required this.description,
  });

  String get titleRu => titles['ru'] ?? slug;

  factory Preparation.fromJson(Map<String, dynamic> j) => Preparation(
        slug: j['slug'] as String,
        titles: Map<String, String>.from(j['titles'] as Map),
        organ: j['organ'] ?? '',
        tissue: j['tissue'] ?? '',
        stain: j['stain'] ?? '',
        magnification: j['magnification'] ?? '',
        topic: j['topic'] ?? '',
        image: j['image'] as String,
        imageMedium: j['image_medium'] as String?,
        imageHigh: j['image_high'] as String?,
        imageWidth: j['imageWidth'] as int? ?? 1024,
        imageHeight: j['imageHeight'] as int? ?? 768,
        regions: (j['regions'] as List? ?? [])
            .map((r) => Region.fromJson(r))
            .toList(),
        description: Map<String, String>.from(j['description'] as Map? ?? {'ru': ''}),
      );
}

class Content {
  final int version;
  final List<Preparation> preparations;
  Content({required this.version, required this.preparations});

  static Future<Content> load() async {
    final s = await rootBundle.loadString('assets/content.json');
    final j = jsonDecode(s) as Map<String, dynamic>;
    return Content(
      version: j['version'] as int,
      preparations: (j['preparations'] as List)
          .map((p) => Preparation.fromJson(p))
          .toList(),
    );
  }
}