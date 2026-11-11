import csv
import json
import os

def generate_content():
    csv_path = 'tools/metadata.csv'
    export_path = 'tools/export.json'
    output_path = 'assets/content.json'

    preparations = []
    print("⏳ Читаем таблицу и собираем JSON...")

    # 1. Загружаем разметку из Label Studio
    regions_by_filename = {}
    if os.path.exists(export_path):
        print("📖 Найден export.json, загружаем разметку...")
        with open(export_path, 'r', encoding='utf-8') as f:
            ls_data = json.load(f)
            for task in ls_data:
                image_path = task.get('data', {}).get('image', '')
                ls_filename = image_path.split('-')[-1] if '-' in image_path else image_path.split('/')[-1]
                
                regions = []
                for ann in task.get('annotations', []):
                    for res in ann.get('result', []):
                        # Обработка ПОЛИГОНОВ
                        if 'value' in res and 'polygonlabels' in res['value']:
                            labels = res['value']['polygonlabels']
                            points = res['value']['points']
                            poly = [{"x": p[0]/100.0, "y": p[1]/100.0} for p in points]
                            regions.append({
                                "type": "polygon",
                                "labels": {"ru": labels[0], "en": "", "zh": ""},
                                "polygon": poly
                            })
                        # Обработка ТОЧЕК (KeyPoint)
                        elif 'value' in res and 'keypointlabels' in res['value']:
                            labels = res['value']['keypointlabels']
                            x = res['value']['x'] / 100.0
                            y = res['value']['y'] / 100.0
                            regions.append({
                                "type": "point",
                                "labels": {"ru": labels[0], "en": "", "zh": ""},
                                "polygon": [{"x": x, "y": y}]
                            })
                regions_by_filename[ls_filename] = regions
    else:
        print("⚠️ export.json не найден. Разметка структур не будет добавлена.")

    # 2. Читаем CSV и собираем базу
    with open(csv_path, mode='r', encoding='utf-8-sig') as f:
        first_line = f.readline()
        delimiter = ';' if ';' in first_line else ','
        f.seek(0)
        reader = csv.DictReader(f, delimiter=delimiter)
        
        for row in reader:
            if not row.get('filename') or not row['filename'].strip():
                continue

            prep = {
                "slug": row.get('slug', '').strip(),
                "titles": {
                    "ru": row.get('title_ru', '').strip(),
                    "en": row.get('title_en', '').strip(),
                    "zh": row.get('title_zh', '').strip()
                },
                "organ": row.get('organ', '').strip(),
                "tissue": row.get('tissue', '').strip(),
                "stain": row.get('stain', '').strip(),
                "magnification": row.get('magnification', '').strip(),
                "topic": row.get('topic', '').strip(),
                "description": {"ru": row.get('description_ru', '').strip()},
                "image": f"images/{row['filename'].strip()}",
                "imageWidth": 1024, 
                "imageHeight": 768,
                "regions": []
            }

            img_med = row.get('image_medium', '').strip()
            if img_med: prep["image_medium"] = f"images/{img_med}"
            img_high = row.get('image_high', '').strip()
            if img_high: prep["image_high"] = f"images/{img_high}"

            csv_filename = row['filename'].strip().split('/')[-1]
            if csv_filename in regions_by_filename:
                prep["regions"] = regions_by_filename[csv_filename]
                print(f"  -> Добавлена разметка для {csv_filename} ({len(prep['regions'])} объектов)")

            preparations.append(prep)

    final_data = {"version": 1, "preparations": preparations}

    with open(output_path, mode='w', encoding='utf-8') as f:
        json.dump(final_data, f, ensure_ascii=False, indent=2)

    print(f"✅ Успешно! Сгенерировано препаратов: {len(preparations)}. Файл сохранен в {output_path}")

if __name__ == "__main__":
    generate_content()