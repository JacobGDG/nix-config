input=$(cat)
cwd=$(jq -r .cwd <<<"$input")
name=$(jq -r .name <<<"$input")

cd "$cwd"
bark add . "$name" --stay --on-exists=increment --print-path
