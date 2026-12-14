worktree_path=$(jq -r .worktree_path)

git -C "$worktree_path" worktree remove "$worktree_path"
