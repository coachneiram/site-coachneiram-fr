#!/usr/bin/env bash
# Prépare la copie publiée sur https://coachneiram.fr à partir de la vitrine
# coachneiram/coachneiram.github.io (dossier source = $1, sortie = $2).
#
# Règles :
#  - les adresses https://coachneiram.github.io/... deviennent https://coachneiram.fr/...
#    SAUF l'appli des clients (/coach-neiram-app/), la réservation Feu Vert et la
#    page interne des retours, qui restent sur github.io : leur origine conditionne
#    les données des clients et le contrôle d'origine du serveur (Worker).
#  - feu-vert.html et neiram/admin-retours.html sont remplacées, sur coachneiram.fr,
#    par une redirection vers leur version github.io (paramètres et ancre conservés),
#    tant que le Worker n'accepte pas l'origine https://coachneiram.fr.
#  - les outils, tests et fichiers de configuration du dépôt source ne sont pas publiés.
set -euo pipefail

SRC="${1:?dossier source}"
OUT="${2:?dossier de sortie}"
DOMAINE="https://coachneiram.fr"
ANCIEN="https://coachneiram.github.io"

rm -rf "$OUT"
mkdir -p "$OUT"
tar -C "$SRC" \
  --exclude=.git --exclude=.github --exclude=tools --exclude=tests \
  --exclude=netlify.toml --exclude=build.sh --exclude='*.test.mjs' \
  --exclude=CNAME --exclude='CLAUDE.md' --exclude='AGENTS.md' --exclude='.claude' \
  -cf - . | tar -C "$OUT" -xf -

# Réécriture des adresses absolues dans les fichiers texte.
# Les CGV Feu Vert (versions contractuelles datées) ne sont jamais réécrites.
find "$OUT" -type f ! -name 'cgv-feu-vert*' \( -name '*.html' -o -name '*.xml' -o -name '*.txt' -o -name '*.js' \
  -o -name '*.json' -o -name '*.webmanifest' -o -name '*.css' \) -print0 |
  xargs -0 perl -pi -e '
    s#https://coachneiram\.github\.io/(?!coach-neiram-app|feu-vert\.html|feu-vert/|neiram/admin-retours)#https://coachneiram.fr/#g;
    s#https://coachneiram\.github\.io(?=["\x27\s<)])#https://coachneiram.fr#g;
  '

# Pages qui dépendent du contrôle d'origine du Worker : redirection vers github.io.
rediriger() {
  local chemin="$1"
  mkdir -p "$(dirname "$OUT/$chemin")"
  cat > "$OUT/$chemin" <<HTML
<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="robots" content="noindex">
<title>Coach Neiram</title>
<link rel="canonical" href="$ANCIEN/$chemin">
<script>location.replace("$ANCIEN/$chemin" + location.search + location.hash);</script>
</head>
<body style="background:#000;color:#fff;font-family:system-ui,sans-serif;padding:2rem">
<p><a style="color:#f5c400" href="$ANCIEN/$chemin">Continuer vers la page</a></p>
</body>
</html>
HTML
}
rediriger "feu-vert.html"
[ -f "$SRC/neiram/admin-retours.html" ] && rediriger "neiram/admin-retours.html"

# Sitemap : Google ignore les adresses d'un autre domaine, on retire celles restées sur github.io.
if [ -f "$OUT/sitemap.xml" ]; then
  perl -0pi -e 's#\s*<url>(?:(?!</url>).)*?https://coachneiram\.github\.io(?:(?!</url>).)*?</url>##gs' "$OUT/sitemap.xml"
fi

# Domaine personnalisé (utile si la source de Pages repasse en branche).
printf 'coachneiram.fr\n' > "$OUT/CNAME"

# Contrôles : plus aucune adresse github.io hors des exceptions prévues.
restes=$(grep -rnoE --exclude='cgv-feu-vert*' 'https://coachneiram\.github\.io[^"'"'"' <)]*' "$OUT" \
  | grep -vE 'coachneiram\.github\.io/(coach-neiram-app|feu-vert\.html|feu-vert/|neiram/admin-retours)' || true)
if [ -n "$restes" ]; then
  echo "Adresses github.io non prévues :"; echo "$restes"; exit 1
fi
test -f "$OUT/index.html"
echo "Copie prête : $(find "$OUT" -type f | wc -l) fichiers."
