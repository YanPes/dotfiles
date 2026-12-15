-- Keymaps are automatically loaded on the VeryLazy event.
-- LazyVim defaults: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Splits use the LazyVim defaults: <leader>- (below) and <leader>| (right).
local map = vim.keymap.set

local function paste_plus_into_terminal()
  local text = vim.fn.getreg("+")
  local chan = vim.b.terminal_job_id
  if text ~= "" and chan and chan > 0 then
    vim.api.nvim_chan_send(chan, text)
  end
end

-- Terminal in a split
map("n", "<leader>tv", "<cmd>vsplit | terminal<cr>", { desc = "Terminal (vertical split)" })
map("n", "<leader>th", "<cmd>split | terminal<cr>", { desc = "Terminal (horizontal split)" })
map("t", "<Esc>", [[<C-\><C-n>]], { desc = "Exit terminal mode" })
map("t", "<C-S-v>", paste_plus_into_terminal, { desc = "Paste system clipboard" })
map("v", "<C-c>", '"+y', { desc = "Copy to system clipboard" })

-- Move between windows
map("n", "sh", "<C-w>h", { desc = "Window left" })
map("n", "sj", "<C-w>j", { desc = "Window below" })
map("n", "sk", "<C-w>k", { desc = "Window above" })
map("n", "sl", "<C-w>l", { desc = "Window right" })

-- Previous buffer
map("n", "gb", "<cmd>bprevious<cr>", { desc = "Previous buffer" })

-- Leave insert mode
map("i", "jj", "<Esc>", { desc = "Exit insert mode" })

-- Keep the cursor centred when scrolling half pages
map("n", "<C-d>", "<C-d>zz", { desc = "Scroll down (centred)" })
map("n", "<C-u>", "<C-u>zz", { desc = "Scroll up (centred)" })
