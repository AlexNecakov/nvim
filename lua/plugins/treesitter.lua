        require("nvim-treesitter").setup({
            install_dir = vim.fn.stdpath("data") .. '/site'
        })
        require('nvim-treesitter').install {
                "c",
                "cpp",
                "css",
                "diff",
                "gitignore",
                "html",
                "http",
                "json",
                "lua",
                "markdown",
                "typescript",
                "xml",
            }
            vim.api.nvim_create_autocmd('FileType', {
  pattern = { '<filetype>' },
  callback = function() vim.treesitter.start() end,
})

vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
