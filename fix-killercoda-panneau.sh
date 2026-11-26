#!/usr/bin/env bash
# Scénario Killercoda :
#   - transmet au site la fin de la session (une heure après l'ouverture) et l'adresse de Mailpit,
#     pour le panneau de la démo ;
#   - le terminal n'affiche plus le code du script d'attente, seulement ses messages.
# À lancer dans ~/akfc-killercoda ; commit, sans push.
set -euo pipefail
bg=akfc-demo/background.sh
fg=akfc-demo/foreground.sh
[ -f "$bg" ] && [ -f "$fg" ] || { echo "❌ À lancer dans ~/akfc-killercoda"; exit 1; }
if grep -q "AKFC_DEMO_ENDS_AT" "$bg"; then echo "ℹ déjà appliqué"; exit 0; fi
grep -q "cli-plugins/docker-compose" "$bg" || { echo "❌ Appliquez d'abord fix-killercoda-compose.sh"; exit 1; }

python3 - "$bg" <<'PY'
import sys
p = sys.argv[1]
s = open(p).read()

# 1. Le script d'attente, écrit en premier : le terminal le lance sans en montrer le code.
a = 'set -x\n'
assert s.count(a) == 1, "ancre set -x introuvable"
s = s.replace(a, '''# La fin de la session : une heure après l'ouverture du scénario (offre gratuite de Killercoda).
ENDS_AT=$(( $(date +%s) + 3600 ))
cat > /tmp/akfc-wait.sh <<'WAIT'
#!/bin/bash
printf 'Préparation de la démo AKFC : téléchargement, base de données, photos… (2 à 5 minutes)\\n'
while [ ! -f /tmp/akfc-ready ] && [ ! -f /tmp/akfc-failed ]; do printf '.'; sleep 5; done
echo
if [ -f /tmp/akfc-ready ]; then
  echo "✅ La démo est prête : passez à l'étape suivante."
else
  echo "❌ Le démarrage a échoué. Détails : tail -30 /tmp/akfc-setup.log"
fi
WAIT
chmod +x /tmp/akfc-wait.sh
set -x
''', 1)

# 2. Le panneau de la démo : fin de session et adresse de Mailpit vue par le navigateur.
a = 'export AKFC_IMAGES="$IMAGES"\n'
assert s.count(a) == 1, "ancre AKFC_IMAGES introuvable"
s = s.replace(a, a + '''export AKFC_DEMO_ENDS_AT="$ENDS_AT"
export AKFC_MAIL_URL=$(sed 's/PORT/8025/g' /etc/killercoda/host)
''')
open(p, "w").write(s)
PY

# Le terminal : une seule ligne, qui attend le script d'attente puis le lance.
cat > "$fg" <<'EOF'
while [ ! -x /tmp/akfc-wait.sh ]; do sleep 1; done; clear; /tmp/akfc-wait.sh
EOF

bash -n "$bg"
bash -n "$fg"
git add -A
git commit -qm "Scénario : fin de session et Mailpit pour le panneau de la démo ; terminal sans code"
echo "✅ Corrigé et commité. Reste : git push"