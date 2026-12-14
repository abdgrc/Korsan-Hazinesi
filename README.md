# Korsan Hazinesi — CENG301 Algoritma Analizi ve Tasarımı (3. Ödev)

Bilgisayara karşı oynanan 200 bölümlük, üç farklı rakip stratejisine (Rastgele, Açgözlü, Dinamik Programlama) sahip Flutter mobil oyunu.

## Özellikler
- 200 Deterministik Bölüm: Bölüm L için sandık sayısı n = min(100, 4 + 2 * ((L - 1) ~/ 2)) kuralıyla 4'ten başlayıp 97-200. bölümlerde 100'de sabitlenir. Altın değerleri 1..2n arasından benzersiz seçilir. Aynı bölüm farklı zorluk modlarında açıldığında sandık dizilimi ve ilk hamleyi yapan taraf korunur.
- Üç Rakip Modu (Strategy Pattern):
  - Kolay (Rastgele): Sol veya sağ ucu eşit olasılıkla seçer.
  - Orta (Açgözlü / Greedy): İki uçtan altın değeri büyük olanı seçer.
  - Zor (Dinamik Programlama): Bottom-Up O(n^2) DP tablosuyla (dp[l][r] = max(a[l] - dp[l+1][r], a[r] - dp[l][r-1])) her iki ucun beklenen puan farkını hesaplar ve en yüksek farkı veren ucu alır.
- Görünür Dinamik Programlama ("Neden bu sandık?"): Zor modda bilgisayarın son hamlesinden önceki diziyi, sol ve sağ uç için beklenen puan farklarını ve seçilen ucu gösterir.
- 100 Sandık Ergonomisi: Yatay kaydırılabilir sandık şeridi (ListView.builder) ve ekranda sabit kalan "Solu al" / "Sağı al" düğmeleri.

## Mimari
- lib/domain/: Saf Dart oyun motoru, 200 bölüm üreteci ve strateji sınıfları (Flutter bağımlılığı yok).
- lib/application/: Oyun akışı, tur ve yarış durumu (race condition) yönetimini yapan GameController.
- lib/presentation/: Mobil oyun ekranı ve "Neden bu sandık?" açıklama ekranı.
- test/: Domain (200 bölüm, [4, 8, 1, 3] kontrol örneği, n=100 ölçek testi), Application ve Widget testleri.

## Çalıştırma ve Test

    flutter pub get
    flutter analyze
    flutter test
    flutter run
