# 3D Derinlik Efekti Uygulama Planı

Bu plan, mevcut Glassmorphism (Cam Efekti) tasarımını bir adım öteye taşıyarak kartlara gerçekçi bir **3D derinlik ve hacim** kazandırmayı hedefler.

## Kullanıcı İncelemesi Gerekenler
- **Işık ve Gölge Hiyerarşisi:** 3D hissi için kartların sol üst köşelerine parlak "ışık vurması" (highlight), sağ alt köşelerine ise yumuşak "gölge" (depth shadow) efektleri eklenecektir.
- **Katmanlı Yapı:** Kartlar yeşil zeminden fiziksel olarak yukarıda duruyormuş hissi vermek için çok katmanlı gölge (multi-layered shadows) tekniği kullanılacaktır.

## Önerilen Değişiklikler

### Dashboard Ekranı

#### [MODIFY] [DashboardScreen.kt](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/app/src/main/java/com/example/zerosmoke/features/dashboard/DashboardScreen.kt)
- **Çok Katmanlı Gölgeler:** Kartların `border` ve `background` bileşenleri, derinlik hissini artırmak için farklı opaklık değerlerine sahip üst üste binen degradelerle güncellenecek.
- **İç Derinlik (Inner Shadow):** `TimeUnitBox` ve ana kartların içine, çukurdaymış veya yükseltilmişmiş hissi veren ince iç gölgeler eklenecek.
- **3D Yüzey Eğimi:** Kart arka planlarındaki degradeler, ışığın belli bir açıdan (genellikle 45 derece) geliyormuş gibi görünmesi için yeniden yönlendirilecek.
- **Metrik Kartları:** Bu kartlar, üzerine tıklandığında hafifçe içeri çöken veya dışarı çıkan bir yaylanma (spring) animasyonu ile desteklenebilir (opsiyonel görsel derinlik).

## Doğrulama Planı

### Manuel Doğrulama
- Kartların ekranda düz birer yüzey değil, fiziksel birer nesne (cam bloklar) gibi göründüğü doğrulanacak.
- Yeşil zemin üzerindeki gölgelerin doğal ve derinlikli durup durmadığı kontrol edilecek.
- Takvim yaprağı animasyonunun bu yeni 3D hacimli kutucuklar içinde daha etkileyici göründüğü teyit edilecek.
