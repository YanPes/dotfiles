-- Options are automatically loaded before lazy.nvim startup.
-- LazyVim defaults: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Picker (Snacks), explorer (Snacks), completion (Blink) and the TypeScript server (vtsls)
-- intentionally follow the LazyVim defaults.

vim.opt.conceallevel = 0
vim.opt.wrap = true

-- WSL with broken interop: Windows clipboard providers (clip.exe/win32yank.exe) fail.
-- Fall back to OSC 52 so yanks still reach the host terminal clipboard.
if vim.fn.has("wsl") == 1 and not vim.uv.fs_stat("/proc/sys/fs/binfmt_misc/WSLInterop") then
  vim.g.clipboard = "osc52"
end
