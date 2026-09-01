import google.generativeai as genai

# API Anahtarını buraya gir
genai.configure(api_key="AQ.Ab8RN6J00OoeLO9U-G6m8trggdh0XX7Kf5Vkb39HN2-4J-Ro_Q")

print("--- ERİŞİLEBİLİR MODELLER (KAS GRUPLARI) ---")
try:
    for m in genai.list_models():
        if 'generateContent' in m.supported_generation_methods:
            print(m.name)
    print("------------------------------------------")
except Exception as e:
    print(f"Bağlantı Hatası: {e}")