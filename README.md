# OpenCode di Cloud (GitHub)

Ya, bisa. OpenCode **tidak perlu diinstall di komputer lokal** — ia bisa berjalan
sepenuhnya di cloud GitHub. Repo ini sudah disiapkan dengan **dua cara resmi**:

| Cara | Berjalan di | Cocok untuk |
| --- | --- | --- |
| **A. GitHub Actions** | Runner GitHub Actions | Otomatis memperbaiki issue / membuat PR dari komentar |
| **B. GitHub Codespaces** | VM Codespaces | Sesi interaktif (TUI / Web UI) dari browser, seperti VS Code online |

> Catatan penting: GitHub **tidak bisa meng-host aplikasi web secara permanen gratis**
> dari sebuah repo (GitHub Pages hanya untuk situs statis). Karena itu pola cloud
> untuk agent seperti OpenCode adalah **Actions** (jalan saat dipicu) dan
> **Codespaces** (jalan saat sesi dibuka) — bukan server 24/7. Untuk server 24/7,
> jalankan Docker image `ghcr.io/anomalyco/opencode` di VPS/Fly.io/Railway/dsb.
> (lihat [Opsi C](#opsi-c-server-247-docker-opsional)).

---

## Cara A — GitHub Actions (rekomendasi, otomatis)

OpenCode berjalan di runner GitHub setiap kali Anda menulis `/opencode` (atau `/oc`)
di komentar Issue/PR. Ia bisa membaca issue, membuat branch, mengubah kode, dan
membuka Pull Request. Referensi: https://opencode.ai/docs/github/

File yang sudah dibuat: [`.github/workflows/opencode.yml`](.github/workflows/opencode.yml)
(plus [`opencode-manual.yml`](.github/workflows/opencode-manual.yml) untuk menjalankan
manual dari tab **Actions** / terjadwal via cron).

### Langkah aktivasi (sekali saja)

1. **Install GitHub App OpenCode** di repo ini:
   https://github.com/apps/opencode-agent → *Install* → pilih repository ini.
   *(Atau dari komputer yang sudah ada OpenCode: jalankan `opencode github install`.)*
2. **Tambahkan API key sebagai Secret:**
   Repo **Settings → Secrets and variables → Actions → New repository secret**
   - Nama: `ANTHROPIC_API_KEY` (sesuai contoh workflow), isi dengan API key Anda.
   - Ganti provider lain? Edit `env:` dan `model:` di workflow, mis.
     `OPENAI_API_KEY` + `model: openai/gpt-5`, dst. Daftar provider: https://opencode.ai/docs/providers/
   - Opsional: buat **Variable** `OPENCODE_MODEL` untuk mengganti model tanpa edit file.
3. **Merge workflow ke branch default (`main`).** Workflow pemicu `issue_comment`
   hanya aktif jika file-nya sudah ada di branch default — jadi langkah ini wajib.
4. **Uji coba:** buat sebuah Issue, lalu tulis komentar:
   ```
   /opencode jelaskan issue ini dan buatkan rencana perbaikannya
   ```
   atau pada PR: `/oc perbaiki error ini`. Hasilnya muncul sebagai komentar,
   branch baru, dan/atau PR.

Keamanan: secara default workflow memakai OIDC (`id-token: write`) yang ditukar
menjadi token GitHub App OpenCode, dan checkout bersifat read-only
(`contents: read`, `persist-credentials: false`) — token tidak disimpan di runner.

---

## Cara B — GitHub Codespaces (interaktif dari browser)

File yang sudah dibuat: [`.devcontainer/devcontainer.json`](.devcontainer/devcontainer.json)
— saat Codespace dibuat, OpenCode otomatis terinstall
(`curl -fsSL https://opencode.ai/v2/install | bash`).

### Langkah pemakaian

1. Di halaman repo GitHub: **Code → Codespaces → Create codespace on main**.
2. Tunggu ±1–2 menit sampai terminal Codespace siap, lalu jalankan salah satu:
   ```bash
   opencode              # TUI interaktif di terminal browser
   ```
   atau mode Web UI:
   ```bash
   ./scripts/start-opencode-web.sh
   ```
   lalu buka tab **Ports** → klik alamat port **4096**. Web UI dilindungi password
   (password tampil di log; atur sendiri lewat Codespaces Secret `OPENCODE_PASSWORD`).
3. Hubungkan provider model: di dalam TUI ketik `/connect`, atau atur API key sebagai
   **Codespaces Secret** (GitHub **Settings → Codespaces → Secrets**) mis.
   `ANTHROPIC_API_KEY`, `OPENAI_API_KEY`.

Catatan: Codespace berhenti otomatis saat tidak dipakai (default ±30 menit) dan
kuotanya mengikuti kuota Codespaces akun Anda — jadi ini "cloud saat sesi aktif",
bukan server permanen.

---

## Opsi C — Server 24/7 (Docker, opsional)

Jika butuh OpenCode yang selalu online dan bisa diakses tim dari mana saja,
jalankan image resmi di VPS / Fly.io / Railway / Render / dsb:

```bash
docker run -d --name opencode -p 4096:4096 \
  -e OPENCODE_PASSWORD="password-panjang-rahasia" \
  -e ANTHROPIC_API_KEY \
  -v opencode-data:/root/.local/share/opencode \
  -v opencode-config:/root/.config/opencode \
  -v "$PWD":/workspace -w /workspace \
  ghcr.io/anomalyco/opencode:<version> serve --hostname 0.0.0.0 --port 4096
```

Lalu connect dari lokal: `opencode --server https://alamat-server-anda:4096`
Detail: https://opencode.ai/docs/cli/web/#docker

---

## Konfigurasi repo

- [`opencode.json`](opencode.json) — konfigurasi OpenCode tingkat project
  (schema: https://opencode.ai/config.json). Atur model default, permission,
  custom agent/command, MCP server, dsb. di file ini.
- Tanpa API key berbayar pun bisa mulai: OpenCode menyediakan model gratis &
  OpenCode Go/Console — lihat https://opencode.ai/docs/console/

## Referensi

- Dokumentasi: https://opencode.ai/docs/
- Integrasi GitHub: https://opencode.ai/docs/github/
- Web/server & Docker: https://opencode.ai/docs/cli/web/
- Source OpenCode: https://github.com/anomalyco/opencode
