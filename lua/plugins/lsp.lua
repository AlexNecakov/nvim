local capabilities = require("cmp_nvim_lsp").default_capabilities()

local is_windows = vim.fn.has("win32") == 1 or vim.fn.has("win64") == 1

require("mason").setup()

local function lsp_attach(client, bufnr)
    local opts = { buffer = bufnr, silent = true }

    local function map(key, action, desc)
        vim.keymap.set("n", key, action, vim.tbl_extend("force", opts, {
            desc = desc,
        }))
    end

    map("gd", vim.lsp.buf.definition, "Go to definition")
    map("gD", vim.lsp.buf.declaration, "Go to declaration")
    map("gi", vim.lsp.buf.implementation, "Go to implementation")
    map("go", vim.lsp.buf.type_definition, "Go to type definition")
    map("gr", vim.lsp.buf.references, "Find references")
    map("gs", vim.lsp.buf.signature_help, "Signature help")
    map("K", vim.lsp.buf.hover, "Hover documentation")

    map("<leader>vws", vim.lsp.buf.workspace_symbol, "Workspace symbols")
    map("<leader>vd", vim.diagnostic.open_float, "Line diagnostics")
    map("<leader>vca", vim.lsp.buf.code_action, "Code action")
    map("gR", vim.lsp.buf.rename, "Rename")

    map("]d", function()
        vim.diagnostic.jump({ count = 1, float = true, wrap = true })
        vim.cmd("normal! zz")
    end, "Next diagnostic")

    map("[d", function()
        vim.diagnostic.jump({ count = -1, float = true, wrap = true })
        vim.cmd("normal! zz")
    end, "Previous diagnostic")
end

vim.lsp.config("*", {
    capabilities = capabilities,
    on_attach = lsp_attach,
})

if is_windows then
    vim.lsp.config("clangd", {
        cmd = {
            "clangd",
            "--query-driver=C:\\Program Files\\Microsoft Visual Studio\\2022\\Community\\VC\\Tools\\MSVC\\*\\bin\\Hostx64\\x64\\cl.exe",
            "--background-index",
            "--clang-tidy",
            "--all-scopes-completion",
            "--completion-style=detailed",
            "--header-insertion=iwyu",
            "--pch-storage=memory",
        },
    })
end

vim.lsp.config("lua_ls", {
    settings = {
        Lua = {
            runtime = {
                version = "LuaJIT",
            },

            diagnostics = {
                globals = {
                    "vim",
                },
            },

            workspace = {
                library = {
                    vim.env.VIMRUNTIME,
                },
                checkThirdParty = false,
            },

            telemetry = {
                enable = false,
            },
        },
    },
})

vim.lsp.config("sourcekit", {
    capabilities = vim.tbl_deep_extend("force", {}, capabilities, {
        workspace = {
            didChangeWatchedFiles = {
                dynamicRegistration = true,
            },
        },
    }),
    filetypes = { "swift" },
})

require("mason-lspconfig").setup({
    ensure_installed = {
        "clangd",
        "lua_ls",
        "html",
    },

    automatic_enable = {
        "clangd",
        "lua_ls",
        "html",
    },
})

vim.lsp.enable("sourcekit")

vim.diagnostic.config({
    virtual_text = true,
    signs = true,
    update_in_insert = false,
    underline = true,
    severity_sort = true,
    float = {
        border = "rounded",
        source = true,
        header = "",
        prefix = "",
    },
})

require("lsp-format").setup({})

vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(args)
        local client = vim.lsp.get_client_by_id(args.data.client_id)

        if client then
            require("lsp-format").on_attach(client, args.buf)
        end
    end,
})

vim.filetype.add({
    extension = {
        hlsl = "hlsl",
        slang = "shaderslang",
    },
})

local cmp = require("cmp")
local luasnip = require("luasnip")

cmp.setup({
    snippet = {
        expand = function(args)
            luasnip.lsp_expand(args.body)
        end,
    },

    mapping = {
        ["<CR>"] = cmp.mapping(function(fallback)
            if cmp.visible() then
                if luasnip.expandable() then
                    luasnip.expand()
                else
                    cmp.confirm({ select = true })
                end
            else
                fallback()
            end
        end),

        ["<Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then
                cmp.select_next_item()
            elseif luasnip.locally_jumpable(1) then
                luasnip.jump(1)
            else
                fallback()
            end
        end, { "i", "s" }),

        ["<S-Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then
                cmp.select_prev_item()
            elseif luasnip.locally_jumpable(-1) then
                luasnip.jump(-1)
            else
                fallback()
            end
        end, { "i", "s" }),
    },

    sources = cmp.config.sources({
        { name = "nvim_lsp" },
        { name = "nvim_lua" },
        { name = "luasnip" },
    }, {
        { name = "buffer" },
        { name = "path" },
    }),
})
