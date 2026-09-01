from PIL import Image
import os

# Büyük şablon görselinin yolu (masaüstündeki kiraz.jpeg dosyası)
image_path = os.path.expanduser("~/Desktop/kiraz.jpeg")
output_dir = os.path.expanduser("~/Desktop/frames")

# Çıkış klasörünü kontrol et, yoksa oluştur
os.makedirs(output_dir, exist_ok=True)

# Görseli aç
img = Image.open(image_path)
width, height = img.size

# Şablondaki grid yapısı: 6 satır, 10 sütun (toplam 60 kare)
rows = 6
cols = 10

tile_width = width // cols
tile_height = height // rows

frame_count = 1

for r in range(rows):
    for c in range(cols):
        left = c * tile_width
        upper = r * tile_height
        right = (c + 1) * tile_width
        lower = (r + 1) * tile_height

        # İlgili kareyi kırp
        tile = img.crop((left, upper, right, lower))

        # İki haneli isimlendirme (frame_01.png, frame_02.png ... frame_60.png)
        file_name = f"frame_{frame_count:02d}.png"
        tile.save(os.path.join(output_dir, file_name))
        
        frame_count += 1

print(f"Başarılı! Toplam {frame_count - 1} adet kare '{output_dir}' klasörüne kaydedildi.")
