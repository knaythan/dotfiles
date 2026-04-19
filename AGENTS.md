# Project Instructions

## Single-repo dotfiles

All versioned configs live in **`~/dotfiles`**. Trees under `config/<name>/` are symlinked into `~/.config/<name>/` by `install.sh`. Home-level files (for example tmux) live under `home/` and are linked into `$HOME`.

- **New machine / clone:** clone this repo, then run `bash ~/dotfiles/install.sh`.
- **Edit configs:** paths like `~/.config/hypr` still work; they resolve into `~/dotfiles/config/hypr` via symlink. Commit from `~/dotfiles` only (`git add config/hypr …`, `git commit`).
- **Legacy submodule repos** may still exist under `~/.config-submodule-repos/` from the old layout; they are no longer used once `install.sh` has been run. You can archive or delete those directories after you are satisfied with the migration.

## Post Task-Completion Checks
* Check for errors and ensure there are none before git committing, if there are errors then you shouldn't continue and should focus on fixing those errors.
* If the included changes include UI changes that only the user can confirm, ensure that you check with the user if it is the intended result before continuing.
  * If the user approves of the change, continue with task completion checks.
  * If the user doesn't approve, make sure you understand why they don't, then work on fixing those things if you can, then repeat from the top.
* Commit working changes in **`~/dotfiles`** once checks pass and the user has confirmed when the change is user-visible.
