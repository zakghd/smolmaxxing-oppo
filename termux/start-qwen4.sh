#!/data/data/com.termux/files/usr/bin/bash
# Demarre Qwen4-35B-A3B (REAP128 par defaut) sur l'OPPO K13 Turbo Pro
# Reglages: THREADS=4 CTX=4096 VARIANT=192 ./termux/start-qwen4.sh
set -e
cd "$(dirname "$0")/.."
ROOT="$PWD"
THREADS="${THREADS:-4}"
CTX="${CTX:-4096}"
PORT="${PORT:-8091}"
VARIANT="${VARIANT:-128}"
MODEL="Qwen4-35B-A3B-MeanEngram-REAP${VARIANT}-IQ2_XS.gguf"
[ -f "$MODEL" ] || { echo "Modele absent: $MODEL - lance ./termux/install-qwen4.sh"; exit 1; }

detect_mask() {
  local n="$1" list="" d cpu freq mask=0 count=0
  for d in /sys/devices/system/cpu/cpu[0-9]*/cpufreq; do
    cpu=$(basename "$(dirname "$d")" | sed 's/cpu//')
    freq=$(cat "$d/cpuinfo_max_freq" 2>/dev/null || echo 0)
    list="$list$freq $cpu
"
  done
  [ -z "$(echo "$list" | tr -d ' \n')" ] && { echo ""; return; }
  while read -r freq cpu; do
    [ -z "$cpu" ] && continue
    mask=$((mask | (1 << cpu))); count=$((count+1))
    [ "$count" -ge "$n" ] && break
  done <<EOF
$(echo "$list" | sort -rn)
EOF
  printf "0x%X" "$mask"
}
MASK="$(detect_mask "$THREADS")"
echo "Qwen4 REAP$VARIANT | Threads: $THREADS | Masque: ${MASK:-auto} | Contexte: $CTX | Port: $PORT"
grep MemAvailable /proc/meminfo
command -v termux-wake-lock >/dev/null 2>&1 && termux-wake-lock || true
echo "Ouvre http://127.0.0.1:$PORT - garde Termux au premier plan. Ctrl+C pour arreter."

if [ -n "$MASK" ]; then
  exec ./bin-qwen4/llama-server -m "$MODEL" -c "$CTX" -np 1 \
    --host 127.0.0.1 --port "$PORT" --jinja --reasoning off -fa on \
    -ctk q8_0 -ctv q8_0 -t "$THREADS" -C "$MASK" --cpu-strict 1 --poll 0
else
  exec ./bin-qwen4/llama-server -m "$MODEL" -c "$CTX" -np 1 \
    --host 127.0.0.1 --port "$PORT" --jinja --reasoning off -fa on \
    -ctk q8_0 -ctv q8_0 -t "$THREADS" --poll 0
fi
