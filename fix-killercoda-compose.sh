#!/usr/bin/env bash
# Scénario Killercoda : installe le plugin « docker compose », absent de l'image ubuntu de
# Killercoda (docker y est, pas compose). À lancer dans ~/akfc-killercoda ; commit, sans push.
set -euo pipefail
f=akfc-demo/background.sh
[ -f "$f" ] || { echo "❌ À lancer dans ~/akfc-killercoda"; exit 1; }
if grep -q "cli-plugins/docker-compose" "$f"; then echo "ℹ déjà appliqué"; exit 0; fi
python3 - "$f" <<'PY'
import sys
p = sys.argv[1]
s = open(p).read()
a = 'mkdir -p /root/akfc && cd /root/akfc\n'
assert s.count(a) == 1, "ancre introuvable"
s = s.replace(a, '''# L'image ubuntu de Killercoda a docker, mais pas son plugin compose : on l'installe.
if ! docker compose version >/dev/null 2>&1; then
  mkdir -p /usr/local/lib/docker/cli-plugins
  curl -fsSL "https://github.com/docker/compose/releases/latest/download/docker-compose-linux-$(uname -m)" \\
    -o /usr/local/lib/docker/cli-plugins/docker-compose
  chmod +x /usr/local/lib/docker/cli-plugins/docker-compose
fi
docker compose version

''' + a)
open(p, "w").write(s)
PY
bash -n "$f"
git add -A
git commit -qm "Scénario : installe docker compose (absent de l'image ubuntu de Killercoda)"
echo "✅ Corrigé et commité. Reste : git push"