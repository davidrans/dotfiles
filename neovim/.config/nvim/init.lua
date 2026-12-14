--
-- Options
--
vim.o.tabstop = 3       -- number of visual spaces per TAB
vim.o.softtabstop = 3   -- number of spaces in tab when editing
vim.o.shiftwidth = 3    -- >> and << shift 3 spaces
vim.o.expandtab = true  -- tabs are spaces
vim.o.smartindent = true

vim.o.number = true

vim.o.gdefault = true   -- assume :s uses /g
vim.o.ignorecase = true -- ignore case in search patterns
vim.o.smartcase = true  -- searches are case-sensitive if caps used
vim.o.showmatch = true  -- highlight matching [{()}]

vim.o.mouse = ''        -- disable mouse

-- Live dangerously
vim.o.writebackup = false
vim.o.backup = false
vim.o.swapfile = false

--
-- Keymaps
--
-- move vertically by visual line
vim.keymap.set('n', 'j', 'gj')
vim.keymap.set('n', 'k', 'gk')
-- alternatives to escape key
vim.keymap.set('i', 'jk', '<Esc>')
vim.keymap.set('i', 'kj', '<Esc>')
-- yank to the system clipboard
vim.keymap.set({ 'n', 'v' }, 'y', '"+y')

--
-- Theme
--
vim.o.termguicolors = true
vim.o.background = 'dark'
vim.g.gruvbox_material_background = 'medium'      -- 'hard', 'medium' or 'soft'
vim.g.gruvbox_material_foreground = 'mix'         -- 'material', 'mix' or 'original'
vim.g.gruvbox_material_better_performance = 1
vim.cmd.colorscheme('gruvbox-material')

--
-- fzf
--
vim.opt.runtimepath:append('~/.fzf')
vim.keymap.set('n', '<C-a>', ':Files<CR>')
vim.keymap.set('n', '<C-g>', ':Rg<CR>')
-- Like fzf.vim's :Rg, but fuzzy-match only the line contents, not the file name
vim.cmd([[
command! -bang -nargs=* Rg call fzf#vim#grep("rg --column --line-number --no-heading --color=always --smart-case ".shellescape(<q-args>), 1, {'options': '--delimiter : --nth 4..'}, <bang>0)
]])

--
-- LSP
--
local nvim_lsp = require('lspconfig')
nvim_lsp.pyright.setup {}
nvim_lsp.psalm.setup {
  -- Wait 2 seconds before sending didChange
  cmd = { 'psalm', '--language-server', '--on-change-debounce-ms=2000' },
}
nvim_lsp.ts_ls.setup {}
nvim_lsp.eslint.setup {}

-- See `:help vim.diagnostic.*`
vim.keymap.set('n', '<space>e', vim.diagnostic.open_float)
vim.keymap.set('n', '[d', vim.diagnostic.goto_prev)
vim.keymap.set('n', ']d', vim.diagnostic.goto_next)
vim.keymap.set('n', '<space>q', vim.diagnostic.setloclist)

-- Buffer-local mappings once a language server attaches. See `:help vim.lsp.*`
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('UserLspConfig', {}),
  callback = function(ev)
    -- Enable completion triggered by <c-x><c-o>
    vim.bo[ev.buf].omnifunc = 'v:lua.vim.lsp.omnifunc'

    local opts = { buffer = ev.buf }
    vim.keymap.set('n', 'gD', vim.lsp.buf.declaration, opts)
    vim.keymap.set('n', 'gd', vim.lsp.buf.definition, opts)
    vim.keymap.set('n', 'K', vim.lsp.buf.hover, opts)
    vim.keymap.set('n', 'gi', vim.lsp.buf.implementation, opts)
    vim.keymap.set('n', '<C-k>', vim.lsp.buf.signature_help, opts)
    vim.keymap.set('n', '<space>wa', vim.lsp.buf.add_workspace_folder, opts)
    vim.keymap.set('n', '<space>wr', vim.lsp.buf.remove_workspace_folder, opts)
    vim.keymap.set('n', '<space>wl', function()
      print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
    end, opts)
    vim.keymap.set('n', '<space>D', vim.lsp.buf.type_definition, opts)
    vim.keymap.set('n', '<space>rn', vim.lsp.buf.rename, opts)
    vim.keymap.set({ 'n', 'v' }, '<space>ca', vim.lsp.buf.code_action, opts)
    vim.keymap.set('n', 'gr', vim.lsp.buf.references, opts)
    vim.keymap.set('n', '<space>f', function()
      vim.lsp.buf.format { async = true }
    end, opts)
  end,
})

--
-- Linting and formatting
--
require('lint').linters_by_ft = {
  php = { 'phpcs', 'php' },
}
vim.api.nvim_create_autocmd({ 'InsertLeave', 'BufWritePost' }, {
  callback = function()
    require('lint').try_lint()
  end,
})

local null_ls = require('null-ls')
null_ls.setup {
  sources = {
    null_ls.builtins.formatting.phpcbf,
    null_ls.builtins.formatting.biome,
  },
}

--
-- Statusline (only settings that differ from lualine's defaults)
--
require('lualine').setup {
  options = {
    theme = 'gruvbox-material',
    refresh = { statusline = 1000, tabline = 1000, winbar = 1000 },
  },
  sections = {
    lualine_a = { 'mode' },
    lualine_b = { 'diff' },
    lualine_c = {
      {
        'diagnostics',
        sources = { 'nvim_lsp' },
        symbols = { error = 'E', warn = 'W', info = 'I', hint = 'H' },
      },
      { 'filename', path = 1 }, -- relative path
    },
    lualine_x = {},
    lualine_y = {},
    lualine_z = { 'location' },
  },
}

--
-- Treesitter
--
require('nvim-treesitter.configs').setup {
  ensure_installed = { 'python', 'php', 'javascript', 'typescript', 'tsx', 'html', 'css', 'json', 'yaml', 'lua', 'bash', 'dockerfile', 'vim', 'markdown' },
  auto_install = true,
  highlight = {
    enable = true,
  },
}
