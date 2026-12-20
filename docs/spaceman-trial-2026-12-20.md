# Spaceman light trial, 20 December 2026

On the primary MacBook, `dots mise bootstrap plan` selected the unpinned workstation package.
The plan excludes dotfiles, so I also checked the targeted copy with `--dry-run`.
I ran `dots mise bootstrap packages apply brew-cask:anomaly-spaceman` and
`dots mise bootstrap dotfiles apply "$HOME/Library/Application Support/Spaceman/config.toml"`.
Mise installed 0.3.11 (anomaly.spaceman), its Caskroom receipt and CLI link.
The deployed copy matched the source and passed `config-check`. Both declarations select host-mac-primary.
The existing QCAD edit was excluded from the local commit. No sync or push.

I temporarily set AeroSpace start-at-login to false, reloaded, ran `aerospace enable off`,
quit it and restored the source byte for byte. Opening AeroSpace re-enables its login item.
The running build reported 0.21.3-PR2245-Local-IdleTrace. Its app, exception and old Beta receipt are unchanged.
I set Aegis launchAtLogin to false in its private JSON and quit the whole app, including its switcher.
Aegis also reordered two excluded apps when saving. Both login items were verified disabled.
Rift remains disabled. Hammerspoon stays running. Its display helper already requires a live AeroSpace PID.
Rex navigation and Neovim use wm-focus, which selects Spaceman while spaceman-agent runs, even when paused.

Spaceman opened after AeroSpace exited. Access was granted during onboarding.
Onboarding advanced to Try it with automatic tiling, no current error and Spaceman login enabled.
The deployed config still matched. All 66 Python tests passed. Individual shortcuts were not exercised.
Check the mode with
`/Applications/Spaceman.app/Contents/MacOS/spaceman ctl status`.
Meh+9 (btop), Meh+O (Mission Control), Hyper+A/F/Y/W/E/M/Enter (Activity Monitor, Finder,
System Settings, WhatsApp, Mail, Music, Rex), Meh+comma and AeroSpace service mode are paused.
Hyper+Space stays free. Brackets step through Spaceman workspaces. Balance acts on the immediate split.

## Linked settings, 21 December

Captured the live config verbatim, including pointer and swipe settings, the dev channel,
Command-Tab, routing and workspace launches. Changed only Spaceman's host-mac-primary
deployment from copy to symlink. After comparing both files, I applied just that target
with `--force`. The link passed `config-check` and matched the live backup.
A test on a separate link confirmed Spaceman CLI saves update the source.
Future edits appear in Git immediately and need a sync to reach the remote.
Runtime state and login registration stay local.

Backups are under `/tmp/it-manager-backups/spaceman-trial-20261220/symlink-20261221/`.
To return to copy mode while retaining current settings, change only Spaceman's
`mode` to `"copy"` in `config.workstation.toml`, then run from the mise checkout:

```sh
target="$HOME/Library/Application Support/Spaceman/config.toml"
test -L "$target" && mv "$target" "$target.link-$(date +%s)" &&
  dots mise bootstrap dotfiles apply "$target"
```

For the exact pre-link split, after that apply restore `live.toml` from the backup to
the regular target and `tracked.toml` to `dotfiles/Library/Application Support/Spaceman/config.toml`.
Save newer edits first. Leave unrelated workstation declarations alone.

## Switch back

Turn off Spaceman in System Settings → General → Login Items & Extensions → Open at Login. Run in zsh while the agent is running.
If already quit, skip the quit command. Stop if the process check still prints a PID.

```sh
/Applications/Spaceman.app/Contents/MacOS/spaceman ctl quit
pgrep -x spaceman-agent
```

```sh
open /Applications/AeroSpace.app
# Once the menu icon appears
aerospace enable on
aerospace reload-config
aerospace list-workspaces --focused
open /Applications/Aegis.app
```

In Aegis Settings → General turn **Launch at Login** on. Verify both entries show enabled with
`sfltool dumpbtm | grep -B2 -E 'Identifier: 2.(bobko.aerospace|Aegis.Aegis)$'`.
Hammerspoon resumes automatically. No script edit is needed.
Original files, login evidence and the initial Git diff are in
`/tmp/it-manager-backups/spaceman-trial-20261220/` until temporary storage is cleared.
For the exact original Aegis file, quit Aegis after enabling login, then copy
`config.json` from that backup to `~/.config/aegis/config.json` and reopen it if no later edits need preserving.

## Optional removal

After switching back, save any later edits. From a clean mise checkout run

```sh
target="$HOME/Library/Application Support/Spaceman/config.toml"
if test -L "$target"; then
  cp -pL "$target" "$target.saved-$(date +%s)"
fi
git revert --no-edit "$(git log -1 --format=%H --grep='^Link Spaceman settings and capture the live MacBook configuration$')" 6685ebe 0336b87
```

This also reverts wm-focus and removes this note. Keep these commands handy.
Revoke Spaceman access in System Settings if desired. Archive the trial files without deleting them
after confirming the CLI link still points into the anomaly-spaceman Caskroom directory.

```sh
ls -l /opt/homebrew/bin/spaceman
archive=$(mktemp -d "$HOME/Spaceman-trial.XXXXXX")
mv /opt/homebrew/bin/spaceman "$archive/"
mv /opt/homebrew/Caskroom/anomaly-spaceman "$archive/"
mv /Applications/Spaceman.app "$archive/"
mv "$HOME/Library/Application Support/Spaceman" "$archive/"
```

This leaves macOS preferences intact. The mise receipt does not support automated pruning.
