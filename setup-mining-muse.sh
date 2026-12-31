#!/usr/bin/env bash
# ============================================================
#  setup-mining-muse.sh — XMRig (Monero) sekali jalan di VM Muse
#
#  Kenapa script ini beda sama yang Termux:
#  - VM Muse = Linux x64 biasa, jadi pakai binary STATIC XMRig.
#    Gak perlu cmake/clang/build — download langsung jalan.
#  - Home disk VM Muse persistent (file di ~ selamat kalau VM
#    diganti), tapi proses background TIDAK selamat. Jadi:
#    semua disimpan di ~/mining + wrapper auto-restart.
#  - CPU gak dikunci 100% — sisain headroom buat agen Muse-nya
#    sendiri biar gak kelamban / proses gak di-throttle.
#
#  CARA PAKAI (di chat Muse, atau VM Terminal):
#    1. Simpan script ini di VM, atau tempel isinya, lalu:
#         bash setup-mining-muse.sh
#    2. Buat cek jalan:
#         tmux attach -t mining        (atau: tail -f ~/mining/miner.log)
#    3. Buat stop:
#         tmux kill-session -t mining  (atau: pkill xmrig)
#
#  Kalau VM diganti (jarang): file di ~ masih ada, tinggal jalanin
#  ulang:  bash ~/mining/run-miner.sh
# ============================================================
set -euo pipefail

WALLET="44UMRALUkj82TSbLRLTPyBQQDGJHYVcnd6iFzCiiWnuFe2VejozYGS3AEXcyLSWhUeRErmnNobLGEQqrwsmM9svqDWpzJ1d"
POOL="mine.c3pool.com:13333"
WORKER="muse-vm"
CPU_HINT="${CPU_HINT:-80}"        # 50=ringan, 80=seimbang, 100=max hashrate. Contoh: CPU_HINT=100 bash setup-mining-muse.sh
XMRIG_VER="6.27.0"
URL="https://github.com/xmrig/xmrig/releases/download/v${XMRIG_VER}/xmrig-${XMRIG_VER}-linux-static-x64.tar.gz"
DIR="$HOME/mining"

mkdir -p "$DIR"

# ---- 1. Download binary static (skip kalau udah ada) ----
if [ ! -x "$DIR/xmrig" ]; then
  echo ">> Download XMRig ${XMRIG_VER} static x64..."
  curl -fsSL "$URL" -o "$DIR/xmrig.tar.gz"
  tar xzf "$DIR/xmrig.tar.gz" -C "$DIR" --strip-components=1 "xmrig-${XMRIG_VER}-linux-static-x64/xmrig"
  rm -f "$DIR/xmrig.tar.gz"
  chmod +x "$DIR/xmrig"
  echo ">> OK: $DIR/xmrig"
else
  echo ">> XMRig udah ada, skip download."
fi

# ---- 2. Wrapper auto-restart (kalau miner mati, nyala lagi) ----
cat > "$DIR/run-miner.sh" <<EOF
#!/usr/bin/env bash
cd "\$(dirname "\$0")"
while true; do
  ./xmrig -o "$POOL" -u "$WALLET" -p "$WORKER" -a rx/0 -k --cpu-max-threads-hint=$CPU_HINT
  echo "[\$(date)] xmrig keluar, restart 10 detik lagi..."
  sleep 10
done
EOF
chmod +x "$DIR/run-miner.sh"

# ---- 3. Jalanin: tmux kalau ada, kalau gak ada nohup ----
if command -v tmux >/dev/null 2>&1; then
  tmux new-session -d -s mining "$DIR/run-miner.sh" 2>/dev/null || true
  echo ">> Jalan di tmux session 'mining'. Lihat: tmux attach -t mining"
else
  nohup "$DIR/run-miner.sh" > "$DIR/miner.log" 2>&1 &
  echo ">> Jalan di background (nohup). Log: $DIR/miner.log"
fi

echo
echo "Selesai. Wallet: ${WALLET:0:12}...${WALLET: -6}  Pool: $POOL  CPU hint: ${CPU_HINT}%"
echo "Cek hashrate/saldo: buka c3pool.com, masukin alamat wallet."
echo "TANDA JALAN: muncul 'accepted' + angka hashrate H/s."
