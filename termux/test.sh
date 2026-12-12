#!/data/data/com.termux/files/usr/bin/bash
# Test rapide du serveur local (dans un 2e onglet Termux, serveur deja lance)
PORT="${PORT:-8090}"
echo "Sante du serveur :"
curl -s "http://127.0.0.1:$PORT/health"; echo
echo "Question test :"
time curl -s "http://127.0.0.1:$PORT/v1/chat/completions" \
  -H "Content-Type: application/json" \
  -d '{"model":"qwen36-35b","messages":[{"role":"user","content":"Dis bonjour en une phrase."}],"max_tokens":64,"chat_template_kwargs":{"enable_thinking":false}}'
echo
