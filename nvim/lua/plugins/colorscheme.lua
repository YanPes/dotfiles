return {
  {
    "Mofiqul/vscode.nvim",
    lazy = true,
    opts = {
      italic_comments = true,
    },
  },
  {
    "webhooked/kanso.nvim",
    lazy = true,
    opts = {
      theme = "zen",
      transparent = false,
      commentStyle = { italic = true },
      keywordStyle = { italic = false },
      functionStyle = { italic = false },
      statementStyle = { italic = false },
      typeStyle = { italic = false },
    },
  },
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "vscode",
    },
  },
}
