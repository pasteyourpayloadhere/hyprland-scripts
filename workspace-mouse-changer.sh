#!/bin/bash
# Support for Master MX 3S Mouse - Haven't tested using any other mice
# Enables side buttons to change workspaces, except when focused on a web browser (firefox|chrome|chromium|zen|brave) line.
# Add more support if you want, create a PR.

direction="${1:?need +1 or -1}"

pos=$(hyprctl cursorpos -j)
cx=$(echo "$pos" | jq '.x')
cy=$(echo "$pos" | jq '.y')

# Get the active workspace on the monitor the cursor is on
active_workspace=$(hyprctl monitors -j | jq -r --argjson cx "$cx" --argjson cy "$cy" '
  .[] | select(
    (.x <= $cx) and ($cx < (.x + .width)) and
    (.y <= $cy) and ($cy < (.y + .height))
  ) | .activeWorkspace.name
')

# Only check clients on that workspace
window_class=$(hyprctl clients -j | jq -r --argjson cx "$cx" --argjson cy "$cy" --arg ws "$active_workspace" '
  .[] | select(
    .workspace.name == $ws and
    .hidden == false and
    .mapped == true and
    (.at[0] <= $cx) and ($cx < (.at[0] + .size[0])) and
    (.at[1] <= $cy) and ($cy < (.at[1] + .size[1]))
  ) | .class
' | head -1)

if echo "$window_class" | grep -iqE "firefox|chrome|chromium|zen|brave|thunar"; then
  exit 0
fi

hyprctl dispatch workspace "$direction"
