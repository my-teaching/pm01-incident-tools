#!/usr/bin/env bash
# Учебный аварийный откат для преподавателя, если студент не может продолжить расследование.
set -euo pipefail
if [[ "${1:-}" != '--restore' || ! -f .env || ! -f compose.yaml ]]; then
  echo 'Использование из корня стенда: bash /ПУТЬ/reset_01.sh --restore' >&2
  exit 2
fi
if [[ "$(git branch --show-current)" != 'sprint-01/incident-01' ]]; then
  echo 'Ошибка: откат разрешён только в ветке sprint-01/incident-01 отдельного Codespace.' >&2
  exit 2
fi
set -a; source .env; set +a
if [[ ! "${UNIT_CODE:-}" =~ ^(TS|LT|SP)-[0-9]{2}$ ]]; then
  echo 'Ошибка UNIT_CODE' >&2; exit 2
fi
file="web/public/variants/${UNIT_CODE}/index.html"
state="${HOME}/.local/state/pm01-incidents/INC-01-${UNIT_CODE}.mode"
if [[ ! -f "$state" || ! -f "$file" ]]; then
  echo 'Нет файла или состояния исходных прав. Ничего не изменено.' >&2; exit 2
fi
mode="$(cat "$state")"
if [[ ! "$mode" =~ ^[0-7]{3,4}$ ]]; then echo 'Ошибка сохранённых прав' >&2; exit 2; fi
chmod "$mode" "$file"
rm -f "$state"
echo "Исходные права для $file восстановлены. Проверьте HTTP и сохранность работы."
