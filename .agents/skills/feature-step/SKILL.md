---
name: feature-step
description: Korsan Hazinesi projesinde kontrollü, plan onaylı ve test doğrulamalı özellik geliştirme iş akışı. Yeni bir modül, sınıf veya ekran eklerken kullanılır.
---

# Feature Step İş Akışı

Bu beceri çağrıldığında aşağıdaki 4 aşamayı sırayla uygula ve hiçbir aşamayı atlama:

## 1. Bağlam ve Sözleşme Kontrolü (Contract-First)
- İlgili mevcut dosyaları (`lib/` ve `test/` altında) oku; metot imzalarını veya sınıf isimlerini asla tahmin etme.
- Gerekli kural dosyalarını (`.agents/rules/architecture.md`, `.agents/rules/game-invariants.md`, `.agents/rules/ui-ux-standards.md`) dikkate al.

## 2. Kısa Uygulama Planı (Onay Kapısı)
Kod yazmadan önce kullanıcıya en fazla 10 satırlık net bir plan sun:
- Oluşturulacak/değiştirilecek dosyalar
- Eklenecek sınıflar ve temel metot imzaları
- Yazılacak birim veya widget testleri
- **Kullanıcıdan onay almadan dosya oluşturma veya değiştirme.**

## 3. Uygulama ve Test
- Onay sonrası yalnızca plandaki dosyaları üret.
- `lib/domain/` içinde hiçbir Flutter import'u bulunmadığından emin ol.
- Yeni davranış için mutlaka karşılık gelen `test/` dosyasını yaz veya güncelle.

## 4. Doğrulama Kapısı (Zorunlu)
Her uygulama sonunda terminalde şu iki komutu çalıştır:
1. `flutter analyze` → Sıfır hata ve sıfır uyarı olmalı.
2. `flutter test` → Tüm testler geçmeli.

Sonuçları özetle ve bir sonraki adım için bekle.
