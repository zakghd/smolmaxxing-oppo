# PRIORITE : Qwen4-35B-A3B sur l'OPPO

Le Qwen4 complet pese 22,79 Gio en deux fichiers (12,06 Gio de poids +
10,73 Gio de table d'embeddings Engram/PLE) : trop lourd pour le telephone.
La variante compacte retenue, en un seul fichier standard llama.cpp :

- **REAP128 IQ2_XS : 6,83 Gio (7,33 Go)** — concue pour telephones Android
  12-16 Go. Table Engram remplacee par ses vecteurs moyens, 128 experts
  sur 256 conserves. Code et appels d'outils annonces forts, faits
  encyclopediques rares affaiblis. Source :
  ivanessalingren/Qwen4-35B-A3B-abliterated-MeanEngram-REAP-GGUF
- REAP192 : 9,22 Gio, meilleure qualite, vise plutot 16 Go de RAM.

Qwen4 exige un llama.cpp recent (architecture qwen4exp) : le workflow
compile donc aussi `bin-qwen4/` depuis llama.cpp actuel, sans le patch
smolmaxxing (qui vise Qwen3.6, plus bas).

```bash
./termux/install-qwen4.sh    # telecharge REAP128 (7,33 Go, reprenable)
./termux/start-qwen4.sh      # serveur http://127.0.0.1:8091, contexte 4096
VARIANT=192 ./termux/install-qwen4.sh   # variante 9,90 Go si tu veux tester
```

---

# smolmaxxing sur OPPO K13 Turbo Pro — Qwen3.6-35B-A3B en local

Kit pour faire tourner **Qwen3.6-35B-A3B** (35 milliards de paramètres, 3B actifs)
directement sur l'OPPO K13 Turbo Pro (12 Go RAM), gratuit et hors ligne,
avec le moteur [smolmaxxing](https://github.com/hyperionaidev/smolmaxxing)
(llama.cpp modifié : les experts du modèle restent sur le stockage,
seuls les plus utilisés sont en RAM).

Référence : sur Galaxy S24 Ultra 12 Go, ce modèle tourne à 12–16 tok/s
avec ~3 Go de RAM. Vitesse réelle sur l'OPPO à mesurer.

## Étape 1 — Compiler les binaires sur GitHub Actions

Le push sur `main` lance automatiquement la compilation et publie une
**Release** avec `smolmaxxing-oppo-binaries.zip` (bin/ + bin-qwen4/).
Tu peux aussi relancer manuellement : onglet **Actions** →
**Build smolmaxxing for OPPO** → **Run workflow**.

## Étape 2 — Installer sur le téléphone (Termux)

```bash
pkg install curl unzip
mkdir -p ~/smolmaxxing && cd ~/smolmaxxing
# copie le kit et l'artefact ici, puis :
unzip smolmaxxing-oppo-binaries.zip   # donne bin/llama-server etc.
chmod +x termux/*.sh
./termux/install.sh    # télécharge le modèle 12,3 Go (reprenable) + vérifie le SHA-256
```

Prévois ~14 Go libres, le Wi-Fi et le chargeur. Ne lance pas ça pendant
l'installation d'iOS 26 : les deux se battent pour la RAM et le stockage.

## Étape 3 — Lancer

```bash
./termux/start.sh
```

- Premier lancement : création du cache repack, quelques minutes.
- Ensuite, ouvre **http://127.0.0.1:8090** dans le navigateur du téléphone.
- Garde Termux au premier plan : Android bride les applis en arrière-plan.
- Ctrl+C pour arrêter.

Réglages (variables d'environnement) :

```bash
THREADS=6 ./termux/start.sh          # plus de threads (défaut 4, cœurs rapides détectés)
POOL=96 ./termux/start.sh            # plus d'experts en RAM (+41 Mo par point, défaut 80)
CTX=4096 ./termux/start.sh           # contexte plus grand (défaut 2048)
```

Teste THREADS=2, 4, 6 : sur certains téléphones, moins de threads = plus vite.

## Étape 4 — Tester et brancher OpenCode

Dans un deuxième onglet Termux, serveur lancé :

```bash
./termux/test.sh
```

Pour OpenCode : copie `opencode.json` dans ton projet (ou fusionne le bloc
`provider` dans ta config existante), serveur lancé, puis choisis le modèle
**local-oppo/qwen36-35b**. Contexte 2048 par défaut : garde les demandes
courtes, le prefill est le point lent (~100 tokens ≈ 15 s sur S24).

## Limites honnêtes

- Modèle quantifié Q2_K pour les experts : bon pour discuter et coder
  simplement, pas au niveau des API frontier gratuites de ton kit agent-gratuit.
- Chauffe et batterie : branche le téléphone, enlève la coque.
- Si Android tue le serveur (mémoire), baisse POOL à 64.
- Binaires compilés depuis smolmaxxing épinglé au commit c600635
  et llama.cpp 8642541 avec le patch officiel du dépôt.
