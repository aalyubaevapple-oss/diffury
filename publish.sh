#!/bin/bash
# Выложить тренажёр: igra.html → index.html (с новой версией для автообновления) → GitHub Pages.
set -e; cd "$(dirname "$0")"; F=/home/vibe/Work/Claudie/.src/du_zashchita/igra.html
python3 -c "s=open('$F').read(); open('/tmp/claude-1000/syn.js','w').write(s.split('<script>\\n',1)[1].rsplit('</script>',1)[0])" && node --check /tmp/claude-1000/syn.js || { echo "ОШИБКА СИНТАКСИСА — не выкладываю"; exit 1; }
V=$(date +%Y-%m-%d-%H%M%S)
{ printf '<!doctype html>\n<html lang="ru">\n<head>\n<meta charset="utf-8">\n<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">\n<link rel="apple-touch-icon" href="icon-180.png">\n<link rel="icon" type="image/png" href="icon-180.png">\n<meta name="apple-mobile-web-app-title" content="Сессия">\n<meta name="theme-color" content="#2b8a4a">\n'; sed -n '1,/^<\/style>/p' $F; printf '</head>\n<body>\n'; sed -n '/^<\/style>/,$p' $F | tail -n +2; printf '</body>\n</html>\n'; } | sed "s/const APP_VERSION = '[^']*'/const APP_VERSION = '$V'/" > index.html
git add index.html publish.sh icon-180.png icon-512.png icons sw.js && git -c user.name="aalyubaevapple-oss" -c user.email="aalyubaevapple-oss@users.noreply.github.com" commit -qm "${1:-Обновление}"
gh auth switch -u aalyubaevapple-oss >/dev/null; git push -q || true; gh auth switch -u Lumba228 >/dev/null
for i in $(seq 1 20); do curl -s "https://aalyubaevapple-oss.github.io/diffury/?x=$RANDOM" | grep -q "$V" && { echo "live $V"; exit 0; }; sleep 10; done; echo "не дождалась"
