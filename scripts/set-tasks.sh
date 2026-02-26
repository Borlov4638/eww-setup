!#/bin/bash

tasks_json=$(jq -c . ~/.config/eww/data/notes.json)
eww update tasks_json="$tasks_json"
