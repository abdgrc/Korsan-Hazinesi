---
trigger: manual
description: Korsan Hazinesi CENG301 ödevinin matematiksel kuralları, 200 bölüm formülü, rakip stratejileri ve DP değişmezleri.
---

# Korsan Hazinesi — Oyun ve Algoritma Değişmezleri

## 1. Bölüm ve Sandık Üretimi (200 Bölüm)
- Toplam bölüm sayısı: `1` ile `200` arası (ikisi de dâhil).
- Bölüm `L` için sandık sayısı `n`:
  - `n = min(100, 4 + 2 * ((L - 1) ~/ 2))`
  - Kontrol noktaları: Bölüm 1-2 → 4, Bölüm 3-4 → 6, Bölüm 95-96 → 98, Bölüm 97-200 → 100.
- Altın değerleri: `1` ile `2 * n` arası (iki sınır dâhil) **n adet benzersiz (tekrarsız)** tam sayı seçilir ve rastgele sıralanır.
- **Determinizm Kuralı:** Aynı bölüm farklı bir rakip modunda (Kolay/Orta/Zor) açıldığında hem **sandık dizilimi** hem de **ilk hamleyi yapan taraf** (Oyuncu veya Bilgisayar) birebir aynı kalmalıdır.

## 2. Oyun Kuralları
- Oyuncu ve bilgisayar sırayla hamle yapar; sırası gelen taraf yalnızca **en soldaki** veya **en sağdaki** sandığı alabilir.
- Alınan sandık sıradan çıkar ve altın değeri o tarafın puanına eklenir.
- Son sandık alındığında yüksek puanlı taraf kazanır; puanlar eşitse oyun berabere biter.

## 3. Rakip Modları
- **Kolay (Rastgele):** Sol veya sağ ucu eşit olasılıkla (%50 / %50) seçer.
- **Orta (Açgözlü / Greedy):** Sol ve sağ uçtaki altın değerlerini karşılaştırır, büyük olanı seçer.
- **Zor (Dinamik Programlama):** Oyuncunun her zaman en iyi yanıtı vereceğini varsayarak her iki seçimin oyun sonunda sağlayacağı puan farkını hesaplar ve kendisi için en yüksek farkı veren ucu seçer.

## 4. Bottom-Up Dinamik Programlama Formülü ve Açıklanabilirlik
- `dp[l][r]`: `[l..r]` bitişik aralığında sırası gelen tarafın rakibine karşı elde edebileceği en iyi puan farkı.
- Taban durum: `dp[i][i] = a[i]`
- Geçiş (kısa aralıklardan uzun aralıklara Bottom-Up):
  - `leftDiff = a[l] - dp[l + 1][r]`
  - `rightDiff = a[r] - dp[l][r - 1]`
  - `dp[l][r] = max(leftDiff, rightDiff)`
- **Zor Mod Açıklaması ("Neden bu sandık?"):** Bilgisayar hamlesini yaptıktan sonra hamleden **önceki** diziyi, sol uç beklenen puan farkını (`leftDiff`), sağ uç beklenen puan farkını (`rightDiff`) ve seçilen ucu saklamalıdır.
- **Zorunlu Kontrol Örneği:** `[4, 8, 1, 3]` dizisinde bilgisayar ilk oynadığında:
  - Orta mod `4`'ü seçer.
  - Zor modda `leftDiff = -2`, `rightDiff = +6` hesaplanır; bilgisayar sağdaki `3`'ü seçer ve en iyi oyunda `11-5` kazanır.
