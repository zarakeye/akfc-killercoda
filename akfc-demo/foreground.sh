#!/bin/bash
clear
echo "Préparation de la démo AKFC : téléchargement, base de données, photos… (3 à 5 minutes)"
while [ ! -f /tmp/akfc-ready ] && [ ! -f /tmp/akfc-failed ]; do
  printf '.'
  sleep 5
done
echo
if [ -f /tmp/akfc-ready ]; then
  echo "✅ La démo est prête : passez à l'étape suivante (bouton « Start » / « Next »)."
else
  echo "❌ Le démarrage a échoué. Détails : tail -30 /tmp/akfc-setup.log"
fi
