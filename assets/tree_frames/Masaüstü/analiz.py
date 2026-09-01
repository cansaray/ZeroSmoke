import pandas as pd

# Veriyi oku
df = pd.read_excel('veri.csv')

# Tarih ve Saati birleştir
df['Tarih_Saat'] = pd.to_datetime(df['Teyit giriş tarihi'].dt.date.astype(str) + ' ' + df['Teyit giriş saati'].astype(str))

# Pivot tablo: Her Sipariş ve İşlem için "İşe Başladım" ve "Pozitif Kapama" süreleri
pivot = df.pivot_table(index=['Sipariş', 'İşlem'], columns='Teyit tipi tanımı', values='Tarih_Saat', aggfunc='min')

# MTTR (Müdahale Süresi) Hesapla
if 'POZİTİF KAPAMA' in pivot.columns and 'İŞE BAŞLADIM' in pivot.columns:
    pivot['Sure_Dk'] = (pivot['POZİTİF KAPAMA'] - pivot['İŞE BAŞLADIM']).dt.total_seconds() / 60

    # Negatif değerleri temizle (hata girişleri)
    pivot = pivot[pivot['Sure_Dk'] > 0]

    print("--- BAKIM PERFORMANS RAPORU ---")
    print(pivot[['Sure_Dk']].describe())

    # Yönetime sunulacak en uzun süren 5 işlem
    print("\n--- EN ÇOK VAKİT ALAN 5 İŞLEM ---")
    print(pivot.sort_values(by='Sure_Dk', ascending=False).head(5))
else:
    print("Hata: Teyit tipleri (İŞE BAŞLADIM/POZİTİF KAPAMA) bulunamadı.")
