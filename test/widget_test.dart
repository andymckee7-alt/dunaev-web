import 'package:flutter_test/flutter_test.dart';
import 'package:histo_trainer/content.dart';

void main() {
  test('Preparation parses from JSON', () {
    final prep = Preparation.fromJson({
      'slug': 'x',
      'titles': {'ru': 'Тест'},
      'image': 'images/x.jpg',
      'imageWidth': 10,
      'imageHeight': 10,
      'regions': [],
    });
    expect(prep.slug, 'x');
    expect(prep.titleRu, 'Тест');
  });
}