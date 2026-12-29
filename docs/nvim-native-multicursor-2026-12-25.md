# Neovim native multicursor, 25 December 2026

Replaced the `mg979/vim-visual-multi` plugin with Neovim 0.13's built-in multicursor.

## Changes

- Removed `dotfiles/.config/nvim/lua/plugins/multicursor.lua` (vim-visual-multi spec plus the
  commented-out jake-stewart/multicursor.nvim block).
- Added `dotfiles/.config/nvim/lua/config/modules/multicursor.lua`, which sets the keymaps.
- `dotfiles/.config/nvim/lua/config/keymaps.lua` now calls `require("config.modules.multicursor").setup()`
  (keymaps load on VeryLazy).

## Keymaps

- `<C-n>` (normal): first press marks the keyword under the cursor and the next match; later presses
  add the next match without a cursor. `<C-n>` (visual): same for the selected text.
- `<C-j>` / `<C-k>`: buffer-local. While the buffer has extra cursors (`nvim.multicursor` extmarks),
  add a cursor below/above and move there. Otherwise call smart-splits `move_cursor_down`/`move_cursor_up`.
  Buffer-local mappings are used because smart-splits re-applies its global `<C-j>`/`<C-k>` on VeryLazy
  and `User LazyVimKeymaps`.
- `<Esc>` (normal only): clears extra cursors when present, and always does LazyVim's `noh` and snippet stop.
  Insert-mode `<Esc>` is unchanged, so leaving Insert keeps the cursors.
- `<C-l>`: buffer-local. Clears extra cursors while present; otherwise smart-splits move right.
  Note: LazyVim already maps `<C-l>` to window-right and moved the default Ctrl-L (which clears
  multicursors) to `<leader>ur`, so without this the built-in clear was unreachable.
- Built-in `Q`, `zq`, `gQ`, `]C`/`[C`, `q=`, `<C-LeftMouse>` and the default `MCursor`/`MCursorVisual`
  highlights are unchanged.

`lazy-lock.json` is not tracked in git (per-machine encrypted history), so it was not changed.
The unused `vim-visual-multi` plugin directory under `~/.local/share/nvim/lazy` was left in place.

## Rollback

Backups of the previous files are in `/tmp/it-manager-backups/nvim-multicursor-20261225/` on DriehuisNAS.
To roll back, revert the commit, or restore `multicursor.lua` to `lua/plugins/` and `keymaps.lua`,
and delete `lua/config/modules/multicursor.lua`. Then run `dots sync`.
