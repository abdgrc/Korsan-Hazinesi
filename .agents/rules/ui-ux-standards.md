---
trigger: manual
description: Korsan Hazinesi mobil arayüz, 100 sandık kaydırma ergonomisi ve "Neden bu sandık?" ekranı standartları.
---

# Mobil Arayüz (UI/UX) Standartları

## 1. Ana Oyun Ekranı Bileşenleri
- **Üst Çubuk:** Oyun başlığı ("Korsan Hazinesi"), Bölüm seçici (`Bölüm 1..200`) ve Rakip Modu seçici (`Kolay`, `Orta`, `Zor`).
- **Skor Paneli:** `Oyuncu` ve `Bilgisayar` puanları yan yana, yüksek kontrastlı ve anlık güncellenir.
- **Sıra Göstergesi:** Sıranın kimde olduğu (`Sıra sizde`, `Bilgisayar düşünüyor...` veya oyun bitiş sonucu: Kazandınız / Bilgisayar Kazandı / Berabere) açıkça görünür.
- **Sandık Dizisi:**
  - Sandıklar içlerindeki altın miktarlarıyla tek sıra hâlinde yatay kaydırılabilir (`ListView.builder`) olarak gösterilir; 100 sandıkta performans düşüşü ve taşma (overflow) olmamalıdır.
  - Yalnızca **en soldaki** ve **en sağdaki** sandıklar alınabilir olarak vurgulanır (aktif çerçeve/parlaklık); ortadaki sandıklar pasif görünür.
  - Oyuncu dilerse doğrudan uç sandıklara dokunarak, dilerse sabit alt düğmelerle hamle yapabilir.
- **Sabit Kontrol Çubuğu:** Sandık dizisi kaydırılırken `Solu al` (sol uçtaki değerle) ve `Sağı al` (sağ uçtaki değerle) düğmeleri ekranın altında sabit kalır.
- **Açıklama Tetikleyicisi:** `Neden bu sandık?` düğmesi yalnızca Zor modda bilgisayar en az bir hamle yaptıktan sonra aktif olur.

## 2. "Neden bu sandık?" Ekranı
- Geri dönüş başlığı (`< Neden bu sandık?`).
- **Karar anındaki dizi:** Bilgisayarın hamlesinden hemen önceki sandık sırası (seçilen uç sandık belirgin çerçeveyle vurgulanmış). 100 sandıkta yatay kaydırılabilir olmalı ve seçilen uca kolayca odaklanabilmeli.
- **Beklenen puan farkı kartı:**
  - `Sol uç (<değer>)` → işaretli puan farkı (ör. `-2`, `+4`, `0`)
  - `Sağ uç (<değer>)` → işaretli puan farkı (ör. `+6`)
- **Sonuç bandı:** `Sol uç seçildi.` veya `Sağ uç seçildi.` bilgisi.

## 3. Görsel Dil ve Kullanılabilirlik
- Koyu tema (dark mode) destekli, temiz, minimalist ve okunabilir tipografi kullan; gereksiz görsel kalabalıktan kaçın.
- Bölüm veya mod değiştirildiğinde mevcut oyun temiz şekilde o bölümün deterministik başlangıç durumuna sıfırlanır.
- Mobil ekran boyutlarında (dar telefonlar dâhil) `RenderFlex overflow` hatası oluşmamalıdır.
