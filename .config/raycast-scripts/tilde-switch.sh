#!/bin/bash

# @raycast.schemaVersion 1
# @raycast.title Tilde Switch
# @raycast.mode silent
# @raycast.packageName System
# @raycast.icon 🔁

"$HOME/.tilde-switch" && killall Dock && echo "Tilde swapped, Dock restarted"
