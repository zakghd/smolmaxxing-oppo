#!/data/data/com.termux/files/usr/bin/bash
# Qwen4-35B-A3B compact pour OPPO 12 Go (prioritaire)
# Variante: REAP128 (7,33 Go, defaut) ou REAP192 (9,90 Go) : VARIANT=192 ./termux/install-qwen4.sh
set -e
cd "$(dirname "$0")/.."
ROOT="$PWD"
VARIANT="${VARIANT:-128}"
mkdir -p "$ROOT/bin-qwen4"

for b in llama-server llama-bench llama-cli; do
  if [ ! -f "$ROOT/bin-qwen4/$b" ]; then
    echo "MANQUANT: bin-qwen4/$b (artefact GitHub Actions, dossier bin-qwen4)"
    exit 1
  fi
  chmod +x "$ROOT/bin-qwen4/$b"
done
echo "Binaires Qwen4 OK"

MODEL="Qwen4-35B-A3B-MeanEngram-REAP${VARIANT}-IQ2_XS.gguf"
URL="https://huggingface.co/ivanessalingren/Qwen4-35B-A3B-abliterated-MeanEngram-REAP-GGUF/resolve/main/$MODEL"
echo "Modele: $MODEL"
echo "Espace libre :"; df -h "$ROOT" | tail -1
echo "Telechargement reprenable (Wi-Fi + chargeur)..."
curl -L -C - -o "$MODEL" "$URL"
ls -lh "$MODEL"
echo "Termine. Lance : ./termux/start-qwen4.sh"
