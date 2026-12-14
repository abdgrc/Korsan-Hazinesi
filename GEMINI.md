# Korsan Hazinesi — Proje Anayasası (Antigravity)

## Proje Özeti
İzmir Katip Çelebi Üniversitesi CENG301 (Algoritma Analizi ve Tasarımı) 3. Ödevi:
Bilgisayara karşı oynanan 200 bölümlük, 3 zorluk modlu (Rastgele, Açgözlü, Dinamik Programlama) mobil oyun.
Teknoloji: Flutter + Dart (yalnızca saf Dart domain katmanı + mobil uyumlu Flutter UI).

## Zorunlu Çalışma Kuralları
1. **Plan-First:** Kod yazmadan önce her zaman kısa bir uygulama planı (hangi dosyalar, hangi arayüzler, hangi testler) sun ve kullanıcı onayını bekle.
2. **Küçük ve Kontrollü Adımlar:** Tek seferde tüm uygulamayı üretme; yalnızca istenen faz/modül üzerinde çalış.
3. **Sıfır Tahmin (Contract-First):** Var olan sınıf veya metotlara bağlanmadan önce ilgili dosyayı mutlaka oku.
4. **Domain İzolasyonu:** `lib/domain/` altında `package:flutter/...` import etmek kesinlikle yasaktır. Tüm oyun kuralları ve algoritmalar saf Dart ile yazılır.
5. **Doğrulama Kapısı:** Her kod değişikliğinden sonra `flutter analyze` ve `flutter test` çalıştır; sıfır uyarı ve %100 geçen test olmadan adımı tamamlandı sayma.
6. **Git Disiplini:** `main` dalına doğrudan commit atma; yalnızca ilgili dosyaları stage et ve Conventional Commits (`feat:`, `fix:`, `test:`, `chore:`) kullan.

## Bağlam Kaynakları
- Mimari kurallar: `.agents/rules/architecture.md`
- Ödev ve algoritma değişmezleri: `.agents/rules/game-invariants.md`
- Mobil arayüz standartları: `.agents/rules/ui-ux-standards.md`
- İş akışı becerileri: `.agents/skills/`
