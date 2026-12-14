---
name: verify-dp
description: Korsan Hazinesi Dinamik Programlama (DP) çözücüsünü, [4, 8, 1, 3] kontrol örneğini, sınır durumlarını ve 100 sandık performansını doğrulamak için kullanılır.
---

# DP Doğrulama Protokolü

Bu beceri çağrıldığında DP çözücüsünü ve ilgili testleri aşağıdaki kontrol listesine göre denetle:

## 1. Algoritma Yapısı Denetimi
- Çözüm **Bottom-Up** (kısa aralıklardan uzun aralıklara `len = 1..n`) olarak kurulmuş olmalı; saf özyineleme (memoization'sız recursion) veya stack overflow riski taşıyan yapı kabul edilmez.
- Tablo boyutu `n x n` ve zaman karmaşıklığı $O(n^2)$ olmalı.
- `dp[i][i] = a[i]` taban durumu ve `dp[l][r] = max(a[l] - dp[l+1][r], a[r] - dp[l][r-1])` geçişi birebir uygulanmalı.

## 2. Zorunlu Senaryo Kontrolleri
Test dosyalarında aşağıdaki durumların tamamının kapsandığını doğrula; eksik varsa test ekle:
1. **Hocanın Kontrol Örneği (`[4, 8, 1, 3]`):**
   - Bilgisayar ilk hamlede: `leftDiff = -2`, `rightDiff = +6`, seçilen uç `Sağ (3)`.
   - İki taraf da optimal oynadığında nihai skor `Bilgisayar 11 - Oyuncu 5`.
   - Aynı dizide Orta (Açgözlü) mod `Sol (4)` seçmeli.
2. **Sınır Durumları:**
   - Tek sandık (`[7]`): `leftDiff = 7`, `rightDiff = 7`.
   - İki sandık (`[5, 9]`): büyük olanı seçer, fark `+4`.
   - Eşit beklenen fark durumu: karar deterministik olmalı (tutarsız/rastgele davranış olmamalı).
   - Beraberlik senaryosu (ör. `[5, 5]`): fark `0` ve oyun berabere biter.
3. **Anlık Görüntü (Snapshot) Doğruluğu:**
   - "Neden bu sandık?" verisi hamleden **önceki** diziyi, `leftDiff`, `rightDiff` değerlerini ve seçilen ucu eksiksiz saklamalı.
4. **Ölçek ve Performans (`n = 100`):**
   - 97–200. bölümlerdeki 100 sandıklı bir dizide DP kararı milisaniyeler içinde (UI'ı dondurmadan) dönmeli.

## 3. Terminal Doğrulaması
- `flutter analyze`
- `flutter test`

Tüm maddeler geçtiğinde kısa bir doğrulama raporu sun.
