return {
  -- gruvbox matches the desktop palette (contrast hard, orange accent in
  -- the nix theme; gruvbox itself keeps its own accents here)
  {
    "ellisonleao/gruvbox.nvim",
    priority = 100,
    config = true,
    opts = { contrast = "hard", terminal_colors = true },
  },
  { "LazyVim/LazyVim", opts = { colorscheme = "gruvbox" } },
}
