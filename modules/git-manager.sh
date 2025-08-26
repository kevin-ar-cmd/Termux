#!/usr/bin/env bash

echo -e "\n📦 Git Remote Manager\n"

select option in "Add" "Update" "Remove" "Exit"; do
  case $REPLY in
    1) read -p "Remote Name: " name && read -p "Remote URL: " url && git remote add "$name" "$url" ;;
    2) read -p "Remote Name: " name && read -p "New URL: " url && git remote set-url "$name" "$url" ;;
    3) read -p "Remote Name: " name && git remote remove "$name" ;;
    4) echo "Exiting..." && break ;;
    *) echo "Invalid option" ;;
  esac
done
