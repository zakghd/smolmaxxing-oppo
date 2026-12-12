#!/data/data/com.termux/files/usr/bin/bash
# smolmaxxing OPPO kit - installation dans Termux
set -e
cd "$(dirname "$0")/.."
ROOT="$PWD"
mkdir -p "$ROOT/cache" "$ROOT/bin"

echo "== Verification des binaires =="
for b in llama-server llama-bench llama-cli; do
  if [ ! -f "$ROOT/bin/$b" ]; then
    echo "MANQUANT: bin/$b"
    echo "Telecharge l'artefact GitHub Actions 'smolmaxxing-oppo-binaries',"
    echo "dezippe-le ici pour obtenir bin/llama-server, bin/llama-bench, bin/llama-cli"
    exit 1
  fi
  chmod +x "$ROOT/bin/$b"
done
[ -f "$ROOT/tv-watch" ] && chmod +x "$ROOT/tv-watch" || true
echo "Binaires OK"

MODEL="q36-q2-full.gguf"
URL="https://huggingface.co/hyperionaidev/Qwen3.6-35B-A3B-phone-GGUF/resolve/main/q36-q2-full.gguf"
SHA="723c881f8cbb11080fa4e500f4de53ab32d04aaebc8f497f629ff3ae425e5cd8"
EXPECTED=12348766912

echo "== Modele Qwen3.6-35B-A3B (12,3 Go) =="
echo "Espace libre :"; df -h "$ROOT" | tail -1
if [ -f "$MODEL" ]; then
  SIZE=$(stat -c%s "$MODEL" 2>/dev/null || echo 0)
  echo "Fichier present: $SIZE octets (attendu $EXPECTED)"
else
  SIZE=0
fi
if [ "$SIZE" != "$EXPECTED" ]; then
  echo "Telechargement (reprenable, garde le Wi-Fi et le chargeur)..."
  curl -L -C - -o "$MODEL" "$URL"
fi

echo "== Verification SHA-256 (peut prendre quelques minutes) =="
echo "$SHA  $MODEL" | sha256sum -c -

echo
echo "Installation terminee. Lance : ./termux/start.sh"
