# Panduan Git Praktikum

Jalankan perintah dari root proyek.

```bash
git init
git status
git add .
git commit -m "chore: initial KasirKu Mini project"
```

Gunakan commit kecil sesuai topik, misalnya:

```bash
git add lib/models
git commit -m "feat: implement OOP domain models"

git add lib/services
git commit -m "feat: add SQLite persistence"

git add lib/screens lib/widgets
git commit -m "feat: build cashier UI and navigation"

git add README.md docs test
git commit -m "docs: add project guide and model tests"
```

## Branch dan merge

```bash
git switch -c fitur-diskon
# lakukan perubahan
git add .
git commit -m "feat: add product discount mixin"

git switch main
git merge fitur-diskon
```

Jika terjadi konflik, baca kedua perubahan, pilih atau gabungkan kode yang benar, lalu:

```bash
git add .
git commit
```

Jangan meng-commit folder hasil build atau cache. Folder tersebut sudah dicantumkan dalam `.gitignore`.
