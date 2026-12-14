--
-- Plugins, managed by vim.pack. See `:help vim.pack`
--
-- Exact versions are pinned in nvim-pack-lock.json, next to this file.
-- Update with :packupdate, then commit the lockfile.
--
-- Rebuild treesitter parsers whenever nvim-treesitter is updated.
-- Must be defined before vim.pack.add().
vim.api.nvim_create_autocmd('PackChanged', {
  callback = function(ev)
    if ev.data.spec.name == 'nvim-treesitter' and ev.data.kind == 'update' then
      if not ev.data.active then
        vim.cmd.packadd('nvim-treesitter')
      end
      vim.cmd('TSUpdate')
    end
  end,
})

local gh = function(repo) return 'https://github.com/' .. repo end
vim.pack.add({
  gh('sainnhe/gruvbox-material'),
  gh('junegunn/fzf'),       -- fzf's own Vim plugin, needed by fzf.vim
  gh('junegunn/fzf.vim'),
  gh('tpope/vim-fugitive'),
  gh('wsdjeg/vim-fetch'),
  gh('neovim/nvim-lspconfig'),
  gh('nvim-lualine/lualine.nvim'),
  gh('mfussenegger/nvim-lint'),
  gh('nvim-lua/plenary.nvim'),
  gh('nvimtools/none-ls.nvim'),
  { src = gh('nvim-treesitter/nvim-treesitter'), version = 'main' },
})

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
-- Completion. See `:help ins-completion` and `:help lsp-completion`
--
-- The menu only opens when you press <Tab> after some text. It asks the
-- language server if the buffer has one, otherwise uses words from open buffers.
-- The first item is highlighted but not inserted; <Tab>/<S-Tab> move through
-- the menu, <CR> or <C-y> accepts, <C-e> closes.
vim.o.completeopt = 'menuone,noinsert,popup,fuzzy'

vim.keymap.set('i', '<Tab>', function()
  if vim.fn.pumvisible() == 1 then
    return '<C-n>'
  end
  -- Nothing to complete (start of line, after a space): insert a tab
  local col = vim.fn.col('.') - 1
  if col == 0 or not vim.fn.getline('.'):sub(col, col):match('[%w_.]') then
    return '<Tab>'
  end
  if #vim.lsp.get_clients({ bufnr = 0, method = 'textDocument/completion' }) > 0 then
    vim.schedule(vim.lsp.completion.get)
    return ''
  end
  return '<C-n>'
end, { expr = true })
-- While the menu is open, ask the language server again on each letter typed.
-- Neovim's own re-filtering drops matches from incomplete LSP results:
-- https://github.com/neovim/neovim/issues/38310
vim.api.nvim_create_autocmd('InsertCharPre', {
  callback = function()
    if vim.fn.pumvisible() == 1 and vim.v.char:match('[%w_]')
      and #vim.lsp.get_clients({ bufnr = 0, method = 'textDocument/completion' }) > 0 then
      vim.schedule(vim.lsp.completion.get)
    end
  end,
})
vim.keymap.set('i', '<S-Tab>', function()
  return vim.fn.pumvisible() == 1 and '<C-p>' or '<S-Tab>'
end, { expr = true })
-- Accept the highlighted item if there is one, otherwise start a new line
vim.keymap.set('i', '<CR>', function()
  if vim.fn.pumvisible() == 1 and vim.fn.complete_info({ 'selected' }).selected ~= -1 then
    return '<C-y>'
  end
  return '<CR>'
end, { expr = true })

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
vim.keymap.set('n', '<C-a>', ':Files<CR>')
vim.keymap.set('n', '<C-g>', ':Rg<CR>')
-- Like fzf.vim's :Rg, but fuzzy-match only the line contents, not the file name
vim.cmd([[
command! -bang -nargs=* Rg call fzf#vim#grep("rg --column --line-number --no-heading --color=always --smart-case ".shellescape(<q-args>), 1, {'options': '--delimiter : --nth 4..'}, <bang>0)
]])

--
-- LSP
--
-- Server configs come from nvim-lspconfig's lsp/ directory. See `:help lsp-config`
vim.lsp.config('psalm', {
  -- Wait 2 seconds before sending didChange
  cmd = { 'psalm', '--language-server', '--on-change-debounce-ms=2000' },
})
vim.lsp.enable({ 'ty', 'ruff', 'psalm', 'ts_ls', 'eslint' })

-- [d and ]d are Neovim defaults. See `:help vim.diagnostic.*`
vim.keymap.set('n', '<space>e', vim.diagnostic.open_float)
vim.keymap.set('n', '<space>q', vim.diagnostic.setloclist)

-- Buffer-local mappings once a language server attaches. See `:help vim.lsp.*`
-- Neovim already sets K (hover) and <c-x><c-o> completion for LSP buffers.
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('UserLspConfig', {}),
  callback = function(ev)
    -- Lets <Tab> ask the language server for completions. Accepting an item
    -- also applies its extra edits, e.g. adding an import.
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if client and client:supports_method('textDocument/completion') then
      vim.lsp.completion.enable(true, client.id, ev.buf)
    end

    local opts = { buffer = ev.buf }
    vim.keymap.set('n', 'gD', vim.lsp.buf.declaration, opts)
    vim.keymap.set('n', 'gd', vim.lsp.buf.definition, opts)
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
    -- nowait: don't pause for Neovim's default grr/grn/gra/gri mappings
    vim.keymap.set('n', 'gr', vim.lsp.buf.references, { buffer = ev.buf, nowait = true })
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
-- Needs the tree-sitter CLI and a C compiler. Run :TSUpdate after upgrading the plugin.
require('nvim-treesitter').install {
  'python', 'php', 'javascript', 'typescript', 'tsx', 'html', 'css', 'json',
  'yaml', 'lua', 'bash', 'dockerfile', 'vim', 'markdown',
}
-- Highlight with treesitter in any buffer that has a parser installed
vim.api.nvim_create_autocmd('FileType', {
  callback = function(ev)
    pcall(vim.treesitter.start, ev.buf)
  end,
})
