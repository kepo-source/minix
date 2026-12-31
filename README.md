# muse-mining-setup

Setup miner Monero (XMRig) sekali jalan di **Muse Secure VM** — VM Linux dedicated yang dipakai agen AI Meta ([muse.ai](https://muse.ai)).

## Kenapa bisa jalan stabil di VM Muse

- **Binary static** — XMRig v6.27.0 di-download langsung, tanpa build (cmake/clang itu titik gagal di VM managed).
- **Semua disimpan di `~/mining`** — home disk VM Muse persistent, jadi file selamat walau VM-nya di-recycle.
- **Auto-restart** — miner dibungkus loop `while true`: mati → nyala lagi dalam 10 detik.
- **CPU dikasih headroom** — default 80%, biar agen Muse-nya sendiri gak kelaparan CPU.

## Cara pakai

**Cara 1 — dari chat Muse (paling gampang):**
kirim file `setup-mining-muse.sh` ke Muse, terus suruh jalankan:

> "Jalankan script ini di VM kamu: `bash setup-mining-muse.sh`"

**Cara 2 — satu baris (habis repo ini di-push ke GitHub):**

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/kepo-source/minix/main/setup-mining-muse.sh)
```

**Cara 3 — prompt siap tempel di chat Muse:** buka `PROMPT.txt` — isinya pesan
copy-paste (setup + verifikasi, cron self-heal tiap jam, opsi jadiin skill
permanen, opsi ganti wallet). Muse eksekusi prompt ini langsung lewat terminal VM-nya.

## Jadi custom skill di Muse (opsional)

VM Muse nerima custom skill di `~/workspace/custom-skills/<nama>/SKILL.md`
(format: YAML frontmatter `name` + `description`, lalu instruksi Markdown).
File `SKILL.md` di repo ini udah format itu — tempel isinya ke chat Muse atau
suruh Muse nyimpen di folder itu, biar chat Muse mana pun langsung tahu cara
setup & maintain miner tanpa dijelaskan ulang.

## File di repo ini

| File | Fungsi |
|------|--------|
| `setup-mining-muse.sh` | installer one-shot (download binary + auto-restart + tmux/nohup) |
| `README.md` | dokumentasi ini |
| `SKILL.md` | custom skill buat Muse (format `~/workspace/custom-skills/`) |
| `PROMPT.txt` | prompt copy-paste buat chat Muse (setup, cron, wallet) |

## Setting CPU

VM Muse community-measured ≈ **2 vCPU / 8 GB RAM**. Pilihan `CPU_HINT`:

| CPU_HINT | Efek | Kapan pakai |
|----------|------|-------------|
| `50`  | ~1 thread — ringan, agen Muse tetep enteng | kalau VM juga dipake buat kerjaan lain |
| `80`  | seimbang (default) — miner dapat sebagian besar CPU | daily driver |
| `100` | semua thread penuh — hashrate maksimal | murni mining speed; stabil karena auto-restart |

Override tanpa edit file: `CPU_HINT=100 bash setup-mining-muse.sh`

> Catatan XMRig: `--cpu-max-threads-hint` cuma hint buat autoconfig. Setelah
> jalan pertama, profil CPU kesimpan dan hint gak kepake lagi — kalau mau ganti
> jumlah thread secara paksa, hapus profil di `~/mining/config.json` atau pakai
> flag eksplisit `-t`.

## Perintah harian

| Aksi | Perintah |
|------|----------|
| Lihat miner | `tmux attach -t mining` (detach: `Ctrl+A` lalu `D`) |
| Lihat log (tanpa tmux) | `tail -f ~/mining/miner.log` |
| Stop | `tmux kill-session -t mining` atau `pkill xmrig` |
| Habis VM diganti | `bash ~/mining/run-miner.sh` (file selamat, tinggal nyalain lagi) |

## Customization

Edit bagian atas `setup-mining-muse.sh`:

- `WALLET` — alamat Monero lu (default: wallet eksperimen paket mining)
- `POOL` — default C3Pool `mine.c3pool.com:13333`; alternatif: `gulf.moneroocean.stream:10128` (MoneroOcean), `pool.supportxmr.com:3333` (SupportXMR)
- `WORKER` — nama worker (default: `muse-vm`)
- `CPU_HINT` — lihat tabel di atas

Cek saldo/payout: buka [c3pool.com](https://c3pool.com), masukin alamat wallet.

## Ekspektasi hashrate

Kasar di VM Muse 2 vCPU: ~200–300 H/s (RandomX). Laporan komunitas: ~400–460 H/s di VM 4 vCPU. Tanda jalan: muncul `accepted` + angka hashrate `H/s` di log.
