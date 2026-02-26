!#/bin/bash

NOTES="$HOME/.config/eww/data/notes.json"

id="$1"
jq "map(if .id == $id then .isVisible |= not else . end)" \
  "$NOTES" >/tmp/notes && mv /tmp/notes "$NOTES"

eww update tasks_json="$(cat "$NOTES")"
