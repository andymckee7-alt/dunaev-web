import json
import os

def check_assets():
    json_path = 'assets/content.json'
    
    print("🔍 Проверяем наличие всех картинок из JSON...")
    
    try:
        with open(json_path, 'r', encoding='utf-8') as f:
            data = json.load(f)
            
        missing_files = []
        
        for prep in data['preparations']:
            for key in ['image', 'image_medium', 'image_high']:
                if key in prep and prep[key]:
                    # В JSON путь выглядит как 'images/папка/файл.webp'
                    # А физически файл лежит в 'assets/images/папка/файл.webp'
                    file_path = f"assets/{prep[key]}"
                    if not os.path.exists(file_path):
                        missing_files.append(file_path)

        if not missing_files:
            print("✅ Ура! Все картинки на месте, ни одной ошибки не найдено!")
        else:
            print(f"⚠️ Найдено {len(missing_files)} отсутствующих или неправильно названных файлов:")
            for f in missing_files:
                print(f" - {f}")
                
    except FileNotFoundError:
        print("❌ Ошибка: Файл assets/content.json не найден. Сначала запустите generate_content.py")

if __name__ == "__main__":
    check_assets()