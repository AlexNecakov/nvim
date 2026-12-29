vim.pack.add({'https://github.com/folke/tokyonight.nvim'})
vim.pack.add({'https://github.com/tpope/vim-fugitive'})
vim.pack.add({'https://github.com/mbbill/undotree'})
vim.keymap.set('n', '<leader>u', vim.cmd.UndotreeToggle)
vim.pack.add({'https://github.com/nvim-lua/plenary.nvim'})
vim.pack.add({'https://github.com/nvim-telescope/telescope.nvim'})
vim.pack.add({'https://github.com/nvim-treesitter/nvim-treesitter'})
vim.pack.add({'https://github.com/neovim/nvim-lspconfig'})
vim.pack.add({
    {
        src = 'https://github.com/ThePrimeagen/harpoon',
        version = 'harpoon2',
    }
})

local plugin_dir = vim.fn.stdpath("config") .. "/lua/plugins"
for _, file in ipairs(vim.fn.globpath(plugin_dir, "*.lua", false, true)) do
  local name = vim.fn.fnamemodify(file, ":t:r")
  require("plugins." .. name)
end
