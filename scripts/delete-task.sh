#!/bin/bash

FILE="$HOME/.config/eww/data/notes.json"
LOG="$HOME/.config/eww/data/log.txt"
ID="$1"

tmp=$(mktemp)

# получаем удаляемую задачу
task=$(jq --argjson id "$ID" '.[] | select(.id == $id)' "$FILE")

# если задача существует и done == true → логируем
if [ -n "$task" ] && [ "$(echo "$task" | jq -r '.done')" = "true" ]; then
  task_id=$(echo "$task" | jq -r '.id')
  task_text=$(echo "$task" | jq -r '.text')
  timestamp=$(date "+%Y-%m-%d %H:%M:%S")

  echo "$timestamp \"$task_text\"" >>"$LOG"
fi

# удаляем задачу
jq --argjson id "$ID" 'map(select(.id != $id))' "$FILE" >"$tmp" &&
  mv "$tmp" "$FILE"

# обновляем eww
eww update tasks_json="$(jq -c . "$FILE")"
