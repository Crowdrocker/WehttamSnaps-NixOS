#!/bin/bash

CONFDIR="$HOME/.config/umbriel/config.d"
echo "confdir is $CONFDIR"

app=nano

while true; do
    selected=$(ls -1 "$CONFDIR" | fzf --layout=reverse --preview="bat --color=always $CONFDIR/{}")
    [[ -z "$selected" ]] && break
    nano "$CONFDIR/$selected"
done

