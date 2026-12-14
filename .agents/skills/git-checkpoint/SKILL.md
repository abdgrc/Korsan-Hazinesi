---
name: git-checkpoint
description: Faz veya özellik tamamlandığında seçici staging, Conventional Commit ve güvenli branch/merge akışını uygulamak için kullanılır.
---

# Git Checkpoint İş Akışı

Bu beceri çağrıldığında aşağıdaki adımları sırayla uygula:

## 1. Durum ve Dal Kontrolü
- `git branch --show-current` ve `git status` çalıştır.
- Eğer aktif dal `main` ise **dur** ve kullanıcıya uygun bir özellik dalı (`feat/...`, `fix/...`, `test/...`, `chore/...`) açmasını öner.

## 2. Kalite Kapısı (Commit Öncesi)
- `flutter analyze` ve `flutter test` komutlarının ikisi de hatasız geçmiş olmalı.

## 3. Seçici Staging ve Commit
- Asla körü körüne `git add .` kullanma; yalnızca görevle ilgili dosyaları tek tek stage et.
- Değişikliği tek satırda özetleyen Conventional Commit mesajı hazırla (`feat:`, `fix:`, `test:`, `refactor:`, `chore:`) ve kullanıcı onayından sonra commit at.

## 4. Merge Önerisi
- Faz tamamen bittiyse `main` dalına merge ve eski dalı temizleme komutlarını kullanıcıya sun.
