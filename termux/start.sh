#!/data/data/com.termux/files/usr/bin/bash
# Demarre Qwen3.6-35B-A3B en local sur l'OPPO K13 Turbo Pro
# Reglages modifiables : THREADS=4 POOL=80 CTX=2048 ./termux/start.sh
set -e
cd "$(dirname "$0")/.."
ROOT="$PWD"

THREADS="${THREADS:-4}"
POOL="${POOL:-80}"
CTX="${CTX:-2048}"
PORT="${PORT:-8090}"

# Detecte les coeurs les plus rapides (freq max) et construit le masque
detect_mask() {
  local n="$1" list="" f cpu freq
  for d in /sys/devices/system/cpu/cpu[0-9]*/cpufreq; do
    cpu=$(basename "$(dirname "$d")" | sed 's/cpu//')
    freq=$(cat "$d/cpuinfo_max_freq" 2>/dev/null || echo 0)
    list="$list$freq $cpu
"
  done
  if [ -z "$(echo "$list" | tr -d ' \n')" ]; then echo ""; return; fi
  local mask=0 count=0
  while read -r freq cpu; do
    [ -z "$cpu" ] && continue
    mask=$((mask | (1 << cpu)))
    count=$((count+1))
    [ "$count" -ge "$n" ] && break
  done <<EOF
$(echo "$list" | sort -rn)
EOF
  printf "0x%X" "$mask"
}

MASK="$(detect_mask "$THREADS")"
echo "Threads: $THREADS  Masque coeurs: ${MASK:-auto}  Pool experts: $POOL  Contexte: $CTX"
echo "Memoire libre :"; grep -E 'MemAvailable' /proc/meminfo
command -v termux-wake-lock >/dev/null 2>&1 && termux-wake-lock || true

# Premier lancement : creation du cache de repack (une seule fois)
if [ ! -d "$ROOT/cache/q36f" ] || [ -z "$(ls -A "$ROOT/cache/q36f" 2>/dev/null)" ]; then
  echo "Premier lancement : creation du cache repack (quelques minutes)..."
  mkdir -p "$ROOT/cache/q36f"
  if [ -n "$MASK" ]; then
    GGML_REPACK_CACHE="$ROOT/cache/q36f" ./bin/llama-bench -m q36-q2-full.gguf -t "$THREADS" -C "$MASK" --cpu-strict 1 -p 0 -n 1 -r 1
  else
    GGML_REPACK_CACHE="$ROOT/cache/q36f" ./bin/llama-bench -m q36-q2-full.gguf -t "$THREADS" -p 0 -n 1 -r 1
  fi
fi

echo
echo "Serveur sur http://127.0.0.1:$PORT  (Ctrl+C pour arreter)"
echo "Garde Termux au premier plan : Android bride les applis en arriere-plan."
echo

export GGML_MOE_PAGER=1
export GGML_REPACK_CACHE="$ROOT/cache/q36f"
export GGML_MOE_POOL="$POOL"
export GGML_MOE_BIAS=0.005
export GGML_MOE_PREFETCH_K=8
export GGML_MOE_PREFETCH_AHEAD=2
export GGML_MOE_READERS=8

if [ -n "$MASK" ]; then
  exec ./bin/llama-server -m q36-q2-full.gguf -c "$CTX" -np 1 \
    --host 127.0.0.1 --port "$PORT" --reasoning off -cram 0 -fa on \
    -ctk q8_0 -ctv q8_0 -ub 4 -b 64 -t "$THREADS" -C "$MASK" --cpu-strict 1 --poll 0
else
  exec ./bin/llama-server -m q36-q2-full.gguf -c "$CTX" -np 1 \
    --host 127.0.0.1 --port "$PORT" --reasoning off -cram 0 -fa on \
    -ctk q8_0 -ctv q8_0 -ub 4 -b 64 -t "$THREADS" --poll 0
fi
