# Switch from Hyprland to i3

On an existing Arch installation, run the migration from a local TTY after
logging out of Hyprland or Plasma. Use the checkout containing the i3 commit.

```bash
cd ~/dotfiles
./tools/migrate-to-i3.sh
startx
```

The migration installs the X11 desktop and applies the desktop files with
chezmoi. It preserves unrelated files and local edits to shell aliases. If
chezmoi detects changes to a file it needs to update, review the merge prompt
before replacing that file.

Test the terminal, launcher, monitor layout, and lock screen. Then preview
the package removal transaction from i3 and apply it:

```bash
cd ~/dotfiles
./tools/remove-legacy-desktop.sh --dry-run
./tools/remove-legacy-desktop.sh --apply
```

Pacman checks dependencies and shows the final transaction for confirmation.
Legacy desktop configs move into a unique backup directory under
`~/.local/state/i3-migration/`. The cleanup covers the Hyprland and Plasma
sessions and their old utilities. Packages still required by another
installed application are resolved by Pacman's dependency checks. Keep
Hyprland installed until you can log into i3. Before cleanup, you can exit i3
and launch `Hyprland` from the TTY if you need the earlier session.
