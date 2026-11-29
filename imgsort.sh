#!/bin/bash

# Unmatched globs expand to nothing rather than the literal pattern
shopt -s nullglob

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

# Default values
local_photos_path="Pictures/Photographs"
raw_dir_ext="RAW"

usage() {
  echo "Usage $0 [OPTIONS]"
  echo "Options:"
  echo " -h     Display this message"
}

while getopts "h" flag; do
  case $flag in
    h) # Handle the h flag
      usage
      exit 0
    ;;
    \?) # Handle invalide value
      echo "Invalid format"
      exit 1
    ;;
  esac
done

# Move files from media to internal storage
candidates=(/run/media/"$USER"/*/DCIM/100OLYMP /media/"$USER"/*/DCIM/100OLYMP /run/media/"$USER"/*/DCIM/100CANON)

if [ ${#candidates[@]} -eq 0 ]; then
  echo "No camera card found under /run/media/$USER or /media/$USER" >&2
  exit 1
elif [ ${#candidates[@]} -gt 1 ]; then
  echo "Multiple cards found; refusing to guess:" >&2
  printf '  %s\n' "${candidates[@]}" >&2
  exit 1
fi
img_files_dir="${candidates[0]}"

python3 "$script_dir/imgsort.py" --img_files_dir "$img_files_dir" --local_photos_path\
 "$local_photos_path" --raw_dir_ext "$raw_dir_ext" || exit 1
echo "All files moved successfully"
