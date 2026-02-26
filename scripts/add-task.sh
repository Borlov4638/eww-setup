#!/bin/bash

NOTES="$HOME/.config/eww/data/notes.json"

# Создаем директорию, если её нет
mkdir -p "$(dirname "$NOTES")"

# Создаем файл с пустым массивом, если не существует
if [ ! -f "$NOTES" ]; then
  echo '[]' >"$NOTES"
fi

case "$1" in
toggle)
  id="$2"
  # Корректное обращение с JSON и кавычками
  echo id="$id"
  jq "map(if .id == $id then .done |= not else . end)" \
    "$NOTES" >/tmp/notes && mv /tmp/notes "$NOTES"
  ;;

add)
  text="$2"

  text="${text#"${text%%[![:space:]]*}"}"
  text="${text%"${text##*[![:space:]]}"}"
  # Экранирование спецсимволов в тексте
  escaped_text=$(echo "$text" | sed 's/"/\\"/g')

  # Получаем новый ID
  new_id=$(jq '[.[].id] | max // 0 | .+1' "$NOTES")

  # Добавляем новую задачу
  jq --argjson id "$new_id" --arg text "$escaped_text" \
    '. += [{"id": $id, "text": $text, "done": false, "isVisible": true}]' \
    "$NOTES" >/tmp/notes && mv /tmp/notes "$NOTES"

  # Очищаем поле ввода
  eww update task_input_value=""
  ;;
esac

# Обновляем eww
eww update tasks_json="$(cat "$NOTES")"
