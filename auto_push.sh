#!/bin/bash

git add .

if [ -z "$1" ]; then
    read -p "Enter the Commit Message: " MESSAGE
else
    MESSAGE="$1"
fi

git commit -m "⚡️ $MESSAGE"
git push