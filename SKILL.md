---
name: monero-miner-setup
description: Set up, run, and maintain a Monero (XMRig) miner on this Muse VM with auto-restart and health checks. Use when asked to mine Monero/XMR, start a miner, or check mining status.
---

# Monero Miner (XMRig) di VM Muse

## Setup (sekali per VM)

Jalankan:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/kepo-source/minix/main/setup-mining-muse.sh)
```

Untuk hashrate maksimal: `CPU_HINT=100 bash <(curl -fsSL ...)` (URL sama).

Script ini mengunduh XMRig static v6.27.0 ke `~/mining/` dan menjalankannya
via tmux (atau nohup) dengan wrapper auto-restart: miner mati -> nyala lagi
dalam 10 detik.

## Verifikasi

- `pgrep xmrig` harus menampilkan PID.
- Lihat log: `tail -n 20 ~/mining/miner.log` (atau `tmux attach -t mining`,
  detach dengan Ctrl+A lalu D). Tanda sehat: baris `accepted` + hashrate `H/s`.

## Maintenance

- VM diganti (proses hilang, file di `~` selamat): jalankan ulang
  `bash ~/mining/run-miner.sh`.
- Stop permanen: `tmux kill-session -t mining` atau `pkill xmrig`.
- Ubah konsumsi CPU: edit flag `--cpu-max-threads-hint` di
  `~/mining/run-miner.sh` (50/80/100 saja; VM ini 2 vCPU).

## Aturan

- Jangan build dari source kalau binary static sudah jalan.
- Jangan pasang auto-start sistem (systemd/crontab VM) — home disk yang
  persistent lebih andal; cron milik agent ini cukup.
- Saldo/payout: cek c3pool.com dengan alamat wallet.
