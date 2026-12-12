# Update Workflow

Check if the Agentic Product Engineering workflow has updates and install them.

## Flow

1. Read the repo location from `~/.local/share/agentic-workflow/REPO`. If the file is missing, the
   workflow was never installed: tell the user to clone the repo and run its `install.sh` once, then stop.
2. In that repo, run `git pull --ff-only`. If it fails (local changes, diverged branch), show the
   error and stop — don't resolve it yourself.
3. Run `<repo>/install.sh` and show the output to the user.
4. If "Already up to date" — done.
5. If updated — list what commands, templates and project files were installed.
