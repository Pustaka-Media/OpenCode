# OpenCode Cloud via GitHub Actions (Docker) 📱

Repo ini menjalankan **[OpenCode](https://opencode.ai)** sepenuhnya di cloud
**GitHub Actions** memakai **image Docker resmi** `ghcr.io/anomalyco/opencode` —
**tanpa install apa pun di komputer/HP Anda**. Tujuannya: Anda bisa **ngobrol
dengan OpenCode langsung dari aplikasi OpenCode di HP** (Android/iOS).

Ada 2 workflow, keduanya murni GitHub Actions:

| Workflow | Untuk apa |
| --- | --- |
| **OpenCode Server (Docker - untuk aplikasi HP)** | Server OpenCode yang menyala di runner GitHub dan bisa dihubungkan ke **aplikasi HP** |
| **opencode** (`/opencode` di komentar) | Agent otomatis: membaca Issue/PR, membuat branch & Pull Request |

---

## 📱 Cara 1 — Ngobrol dari aplikasi HP (workflow utama)

Alurnya:

```
Aplikasi HP ──► https://….trycloudflare.com ──► Cloudflare Tunnel ──► Docker OpenCode (GitHub Actions)
```

Runner GitHub tidak punya alamat publik, jadi workflow membuka
**Cloudflare Tunnel**; alamat `https://….trycloudflare.com` yang dihasilkan
adalah alamat server untuk aplikasi Anda.

### Persiapan (sekali saja)

1. Merge PR setup ini ke branch `main` (workflow `workflow_dispatch`
   hanya jalan dari branch default).
2. Buat Secrets: repo **Settings → Secrets and variables → Actions → New repository secret**
   - `OPENCODE_PASSWORD` — password server pilihan Anda sendiri *(disarankan; kalau
     kosong, password dibuat otomatis dan disimpan di artifact job `opencode-server-info`)*.
   - API key provider model (salah satu cukup), mis. `ANTHROPIC_API_KEY` atau
     `OPENAI_API_KEY`. Tanpa API key pun server tetap menyala dan bisa memakai
     model gratis OpenCode setelah `/connect` — tapi API key membuat pengalaman
     jauh lebih baik. Daftar provider: https://opencode.ai/docs/providers/

### Menyalakan server

1. Buka tab **Actions** → pilih **“OpenCode Server (Docker - untuk aplikasi HP)”**
   → **Run workflow** → isi durasi (default 60 menit, maks 330 menit) → **Run**.
2. Tunggu ±1 menit. Buka **Issue baru berjudul “🟢 OpenCode Server aktif …”**
   yang dibuat otomatis oleh workflow — di sana ada **Alamat server**
   (`https://….trycloudflare.com`). Alamat yang sama juga tampil besar-besar
   di log step *“Buka Cloudflare Tunnel”*.
3. Di aplikasi OpenCode di HP:
   - **Masukkan server secara manual** (seperti screenshot Anda)
   - **Alamat server**: alamat `trycloudflare.com` di atas
   - **Nama pengguna**: `opencode`
   - **Kata sandi**: isi Secret `OPENCODE_PASSWORD` Anda
   - Ketuk **Hubungkan** → mulai ngobrol dengan OpenCode! 🎉
4. **Mematikan**: server mati sendiri setelah durasi habis, atau batalkan
   run-nya dari tab Actions. Issue pengumuman otomatis ditutup.

### Batasan (jujur, bawaan GitHub Actions)

- ⏱️ **Maks ±6 jam per sesi** — itu batas runner GitHub, bukan OpenCode.
  Habis? Tinggal **Run workflow** lagi (alamat tunnel akan berubah tiap run).
- 💾 Sesi & file kerja hanya hidup selama job berjalan; workspace yang
  diubah adalah hasil checkout repo pada run tersebut, dan perubahan
  **tidak otomatis ter-commit** — minta OpenCode membuat branch/PR bila
  hasil kerja perlu disimpan, atau gunakan Cara 2.
- 🔀 Alamat `trycloudflare.com` acak & baru setiap run — wajar untuk
  tunnel gratis tanpa akun.
- Butuh server **permanen 24/7 beralamat tetap**? Itu di luar kemampuan
  GitHub Actions — jalankan image yang sama di VPS/Fly.io/Railway:
  https://opencode.ai/docs/cli/web/#docker

File: [`.github/workflows/opencode-server.yml`](.github/workflows/opencode-server.yml)

---

## 🤖 Cara 2 — Agent otomatis via komentar `/opencode`

File: [`.github/workflows/opencode.yml`](.github/workflows/opencode.yml) —
referensi resmi: https://opencode.ai/docs/github/

1. Install GitHub App: https://github.com/apps/opencode-agent (pilih repo ini).
2. Pastikan Secret `ANTHROPIC_API_KEY` (atau provider pilihan Anda) sudah dibuat,
   dan workflow sudah ter-merge ke `main`.
3. Tulis di komentar Issue/PR, mis:
   ```
   /opencode perbaiki bug ini dan buatkan PR-nya
   ```
   OpenCode berjalan di runner GitHub, mengerjakan tugasnya, lalu membalas /
   membuat branch & Pull Request. Model bisa diganti tanpa edit file lewat
   repository **Variable** `OPENCODE_MODEL` (format `provider/model`).

---

## Konfigurasi

- [`opencode.json`](opencode.json) — konfigurasi OpenCode tingkat project
  (model default, permission, agent/command custom, MCP server).
  Skema: https://opencode.ai/config.json
- Menjalankan Docker yang sama secara lokal (untuk pembanding):
  ```bash
  docker run -it --rm -p 4096:4096 \
    -e OPENCODE_PASSWORD="password-anda" \
    -v "$PWD":/workspace -w /workspace \
    ghcr.io/anomalyco/opencode serve --hostname 0.0.0.0 --port 4096
  ```

## Referensi

- Dokumentasi OpenCode: https://opencode.ai/docs/
- Web server & Docker: https://opencode.ai/docs/cli/web/
- Integrasi GitHub: https://opencode.ai/docs/github/
- Source: https://github.com/anomalyco/opencode
