-- ======================
-- BASIC SETTINGS
-- ======================
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.smartindent = true
vim.opt.wrap = false
vim.opt.mouse = "a"
vim.opt.clipboard = "unnamedplus"
vim.opt.termguicolors = true
vim.opt.scrolloff = 10
vim.opt.undofile = true

vim.g.mapleader = " "

-- ======================
-- LAZY.NVIM BOOTSTRAP
-- ======================
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
    vim.fn.system({
        "git",
        "clone",
        "--filter=blob:none",
        "https://github.com/folke/lazy.nvim.git",
        "--branch=stable",
        lazypath,
    })
end
vim.opt.rtp:prepend(lazypath)

-- ======================
-- PLUGINS
-- ======================
require("lazy").setup({
    -- THEMES
    { "folke/tokyonight.nvim" },
    { "morhetz/gruvbox" },

    -- TREESITTER
    {
        "nvim-treesitter/nvim-treesitter",
        build = ":TSUpdate",
        ops = {
            auto_install = true,
            ensure_installed = { "go", "lua", "html", "css", "js" },
        }
    },

    -- LSP
    {
        "mason-org/mason-lspconfig.nvim",
        opts = {
            ensure_installed = { "lua_ls", "gopls", "html", "cssls", "ts_ls" },
        },
        dependencies = {
            { "mason-org/mason.nvim", opts = {} },
            "neovim/nvim-lspconfig",
        },
    },

    -- COMPLETION
    { "hrsh7th/nvim-cmp" },
    { "hrsh7th/cmp-nvim-lsp" },
    { "hrsh7th/cmp-buffer" },
    { "hrsh7th/cmp-path" },
    { "L3MON4D3/LuaSnip" },
    { "saadparwaiz1/cmp_luasnip" },

    -- COMMENTS
    { "numToStr/Comment.nvim" },

    -- TELESCOPE
    { "nvim-lua/plenary.nvim" },
    { "nvim-telescope/telescope.nvim" },

    -- UNDOTREE
    { "mbbill/undotree" },

    -- DAP
    { "mfussenegger/nvim-dap" },
    { "jay-babu/mason-nvim-dap.nvim" },
    { "theHamsta/nvim-dap-virtual-text" },
})

-- ======================
-- COLORSCHEME
-- ======================
vim.cmd [[colorscheme gruvbox]]

-- ======================
-- KEYMAPS LSP
-- ======================
local opts = { noremap = true, silent = true }

vim.keymap.set('n', 'gd', vim.lsp.buf.definition, opts)
vim.keymap.set('n', 'K', vim.lsp.buf.hover, opts)
vim.keymap.set('n', 'gr', vim.lsp.buf.references, opts)
vim.keymap.set('n', '<leader>cr', vim.lsp.buf.rename, opts)
vim.keymap.set('n', '<leader>ca', vim.lsp.buf.code_action, opts)
vim.keymap.set('n', '<leader>cf', function()
    vim.lsp.buf.format({ async = true })
end, opts)
vim.keymap.set("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Pokaż diagnostic" })
vim.keymap.set("n", "<leader>cl", vim.diagnostic.setloclist, { desc = "Lista diagnostyk" })

-- ======================
-- TELESCOPE
-- ======================
local telescope = require("telescope")
telescope.setup({
    defaults = {
        file_ignore_patterns = { "node_modules", ".git/" },
    },
})
vim.keymap.set("n", "<leader>ff", "<cmd>Telescope find_files<cr>", { desc = "Szukaj plików" })
vim.keymap.set("n", "<leader>fg", "<cmd>Telescope live_grep<cr>", { desc = "Szukaj w plikach" })
vim.keymap.set("n", "<leader>fb", "<cmd>Telescope buffers<cr>", { desc = "Bufory" })
vim.keymap.set("n", "<leader>fh", "<cmd>Telescope help_tags<cr>", { desc = "Help" })

-- ======================
-- UNDOTREE
-- ======================
vim.keymap.set('n', '<leader>u', vim.cmd.UndotreeToggle)

-- ======================
-- COMMENTS
-- ======================
require("Comment").setup({
    padding = true,
    sticky = true,
})

-- ======================
-- CMP + SNIPPETS
-- ======================
local cmp = require("cmp")
local luasnip = require("luasnip")

cmp.setup({
    snippet = {
        expand = function(args) luasnip.lsp_expand(args.body) end,
    },
    mapping = cmp.mapping.preset.insert({
        ["<C-Space>"] = cmp.mapping.complete(),
        ["<CR>"] = cmp.mapping.confirm({ select = true }),
        ["<Tab>"] = cmp.mapping.select_next_item(),
        ["<S-Tab>"] = cmp.mapping.select_prev_item(),
    }),
    sources = {
        { name = "nvim_lsp" },
        { name = "luasnip" },
        { name = "buffer" },
        { name = "path" },
    },
})

-- ======================
-- DAP SETUP
-- ======================
local dap = require("dap")
require("nvim-dap-virtual-text").setup()

vim.keymap.set("n", "<F5>", function() dap.continue() end)
vim.keymap.set("n", "<F10>", function() dap.step_over() end)
vim.keymap.set("n", "<F11>", function() dap.step_into() end)
vim.keymap.set("n", "<F12>", function() dap.step_out() end)

vim.keymap.set("n", "<Leader>db", function() dap.toggle_breakpoint() end)
vim.keymap.set("n", "<Leader>dB", function()
    dap.set_breakpoint(vim.fn.input("Breakpoint condition: "))
end)

vim.keymap.set("n", "<Leader>dr", function() dap.repl.toggle() end)
vim.keymap.set("n", "<Leader>dl", function() dap.run_last() end)
vim.keymap.set("n", "<Leader>dn", function()
    vim.cmd('DapTerminate')
    vim.cmd('DapNew')
end)

dap.adapters.delve = function(callback, config)
    if config.mode == 'remote' and config.request == 'attach' then
        callback({
            type = 'server',
            host = config.host or '127.0.0.1',
            port = config.port or '38697'
        })
    else
        callback({
            type = 'server',
            port = '${port}',
            executable = {
                command = 'dlv',
                args = { 'dap', '-l', '127.0.0.1:${port}', '--log', '--log-output=dap' },
                detached = vim.fn.has("win32") == 0,
            }
        })
    end
end


-- https://github.com/go-delve/delve/blob/master/Documentation/usage/dlv_dap.md
dap.configurations.go = {
    {
        type = "delve",
        name = "Debug",
        request = "launch",
        program = "./main.go"
    },
}
