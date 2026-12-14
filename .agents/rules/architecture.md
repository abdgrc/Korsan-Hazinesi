---
trigger: manual
description: Korsan Hazinesi için Clean Architecture katman sınırları, SOLID prensipleri ve Design Pattern kuralları.
---

# Mimari ve Kodlama Standartları

## 1. Katman Sınırları (Clean Architecture)
- `lib/domain/`: Saf Dart katmanıdır. `package:flutter/...` import etmek **kesinlikle yasaktır**. Tüm oyun kuralları, bölüm üretimi ve rakip algoritmaları (Random, Greedy, DP) burada yaşar.
- `lib/application/`: Oyun akışını, tur yönetimini ve UI durumunu yöneten katmandır (`ChangeNotifier` veya `Cubit`). Yalnızca `domain` katmanına bağımlıdır.
- `lib/presentation/`: Yalnızca ekranlar ve widget'lar bulunur. İş mantığı, DP hesabı veya sandık üretimi asla widget içine yazılmaz.

## 2. Zorunlu Design Pattern'ler
- **Strategy Pattern (`OpponentStrategy`):** `RandomStrategy`, `GreedyStrategy` ve `DpStrategy` ortak bir arayüzü uygular. Oyun motoru somut sınıflara değil arayüze bağımlıdır (OCP ve DIP).
- **Deterministic Generator (`LevelGenerator`):** Bölüm numarası (`1..200`) verildiğinde sabit bir seed ile her zaman aynı sandık dizilimini ve ilk başlayan tarafı üretir.
- **Immutable Value Objects:** `GameState`, `MoveChoice` ve `DpExplanationSnapshot` değişmez (immutable) tasarlanır; durum güncellemeleri yeni kopya üretilerek yapılır.

## 3. Tip Güvenliği ve Temiz Kod
- Altın miktarları, puanlar ve puan farkları yalnızca `int` ile tutulur (`double` kullanılmaz).
- Geçersiz bölüm numarası (`< 1` veya `> 200`) veya boş sandık listesi gibi hatalı durumlar kurucuda/metot girişinde `ArgumentError` ile engellenir.
- Her sınıf tek bir sorumluluk taşır (SRP); büyük widget'lar küçük, yeniden kullanılabilir bileşenlere bölünür.
- `flutter analyze` üzerinde sıfır uyarı hedeflenir.
