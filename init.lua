-- Neovim 0.13 or later. See README.md for what to install first.

local map = vim.keymap.set
local group = vim.api.nvim_create_augroup('config', { clear = true })
local function on(event, pattern, callback)
  vim.api.nvim_create_autocmd(event, { group = group, pattern = pattern, callback = callback })
end

-- Leader keys. Set these first: mappings read them when they are defined.
vim.g.mapleader = ','
vim.g.maplocalleader = '\\' -- used by VimTeX (\ll, \lv) and grug-far


-- ===== Options =====

vim.o.number = true
vim.o.cursorline = true
vim.o.signcolumn = 'yes'              -- keep room for git and error markers
vim.o.scrolloff = 3                   -- lines to keep above and below the cursor
vim.o.title = true
vim.o.wildmode = 'list:longest,full'  -- better filename completion on the command line
vim.opt.shortmess:append('ac')        -- fewer 'hit ENTER' prompts and completion messages

vim.o.expandtab = true
vim.o.shiftwidth = 4
vim.o.tabstop = 4
vim.o.softtabstop = 4

vim.o.ignorecase = true               -- lowercase searches ignore case,
vim.o.smartcase = true                -- searches with capitals don't
vim.o.gdefault = true                 -- %s/p/r replaces every match on a line
vim.o.showmatch = true
vim.o.formatoptions = 'qrtn1'
vim.o.updatetime = 300                -- how soon messages for the current line show

vim.o.foldenable = false              -- don't fold by default
vim.o.foldmethod = 'indent'
vim.o.foldnestmax = 10
vim.o.foldlevel = 1

local fish = '/opt/homebrew/bin/fish'
if vim.fn.executable(fish) == 1 then vim.o.shell = fish end

vim.g.asmsyntax = 'asmx86'            -- better syntax highlighting for ASM

vim.o.background = 'dark'
vim.cmd.colorscheme('catppuccin')     -- ships with Neovim


-- ===== Plugins =====
-- Update with :packupdate, then :w to accept or :q to cancel.
-- Versions are recorded in nvim-pack-lock.json. Commit that file too.

-- Settings that have to exist before the plugins load
vim.g.floaterm_keymap_new = '<F7>'
vim.g.floaterm_keymap_prev = '<F8>'
vim.g.floaterm_keymap_next = '<F9>'
vim.g.floaterm_keymap_toggle = '<F12>'
vim.g.any_jump_disable_default_keybindings = 1
if vim.fn.has('mac') == 1 then vim.g.vimtex_view_method = 'skim' end

-- Keep the syntax parsers in step when nvim-treesitter is updated
on('PackChanged', '*', function(ev)
  if ev.data.spec.name == 'nvim-treesitter' and ev.data.kind == 'update' and ev.data.active then
    vim.cmd('TSUpdate')
  end
end)

vim.pack.add({
  'https://github.com/ibhagwan/fzf-lua',                 -- fuzzy finder
  'https://github.com/nvim-tree/nvim-web-devicons',      -- file icons for fzf-lua and grug-far
  'https://github.com/MagicDuck/grug-far.nvim',          -- project-wide search and replace
  'https://github.com/lewis6991/gitsigns.nvim',          -- changed lines in the margin
  'https://github.com/nvim-treesitter/nvim-treesitter',  -- syntax parsers
  'https://github.com/lervag/vimtex',                    -- LaTeX
  'https://github.com/voldikss/vim-floaterm',            -- floating terminals
  'https://github.com/nvim-mini/mini.align',             -- align text with ga
  'https://github.com/pechorin/any-jump.vim',            -- find definitions and uses, for Ctrl-] and g]
}, { confirm = false })

vim.cmd.packadd('nvim.undotree')      -- ships with Neovim


-- ===== General keys =====

map({ 'n', 'x', 'o' }, ';', ':')      -- saves a key press
map({ 'n', 'x', 'o' }, ',', ';')
map('i', 'jj', '<Esc>')
map('n', '<leader>w', '<cmd>w<CR>')
map('i', '<C-Bslash>', 'λ')

map('n', 'j', 'gj')                   -- move by screen line
map('n', 'k', 'gk')
map('n', '<Right>', '<cmd>bnext<CR>')
map('n', '<Left>', '<cmd>bprevious<CR>')
map('i', '<Right>', '<Esc><cmd>bnext<CR>')
map('i', '<Left>', '<Esc><cmd>bprevious<CR>')

-- Search and replace the word under the cursor
map('n', '<leader>S', [[:%s/\<<C-r><C-w>\>/]])

-- Splits
map('n', '<leader>sv', '<C-w>v<C-w>l')
map('n', '<leader>sh', '<C-w>s<C-w>j')
map('n', '<C-h>', '<C-w>h')
map('n', '<C-j>', '<C-w>j')
map('n', '<C-k>', '<C-w>k')
map('n', '<C-l>', '<C-w>l')

-- Tabs
map('n', '<leader>tn', '<cmd>tabnext<CR>')
map('n', '<leader>tp', '<cmd>tabprevious<CR>')
map('n', '<leader>to', '<cmd>tabnew<CR>')
map('n', '<leader>tc', '<cmd>tabclose<CR>')
for i = 1, 4 do map('n', '<leader>t' .. i, '<cmd>tabnext ' .. i .. '<CR>') end

-- Spell checking. Use zg to accept a word.
map('n', '<leader>sp', '<cmd>set invspell<CR>')

-- Edit and reload this file
map('n', '<leader>ev', '<cmd>vsplit $MYVIMRC<CR>')
map('n', '<leader>rv', '<cmd>source $MYVIMRC<CR>')
on('BufWritePost', { vim.env.MYVIMRC, vim.fn.resolve(vim.env.MYVIMRC) }, function()
  vim.cmd('source $MYVIMRC')
end)

-- Multiple cursors (built in): Q adds or removes one, zq* adds one at every
-- match of the word, gQ brings back the last set. ,cj and ,ck add one and move.
map('n', '<leader>cj', '1Qj')
map('n', '<leader>ck', '1Qk')

-- Esc clears search highlighting and extra cursors
map('n', '<Esc>', function()
  vim.cmd.nohlsearch()
  local cursors = vim.api.nvim_create_namespace('nvim.multicursor')
  vim.api.nvim_buf_clear_namespace(0, cursors, 0, -1)
end)

-- Reopen files where you left off
on('BufReadPost', '*', function(ev)
  local line = vim.api.nvim_buf_get_mark(ev.buf, '"')[1]
  if line > 0 and line <= vim.api.nvim_buf_line_count(ev.buf) then vim.cmd('normal! g`"') end
end)


-- ===== Tools =====

-- ,1 lists the symbols in the file (built in, needs a language server)
map('n', '<leader>1', 'gO', { remap = true })

-- ,2 opens the file's folder, and goes back when pressed again (built in, read-only)
map('n', '<leader>2', function()
  return vim.bo.filetype == 'directory' and '<C-^>' or '<Plug>(nvim-dir-up)'
end, { expr = true, remap = true })

map('n', '<F5>', '<cmd>Undotree<CR>')

-- fzf-lua
map('n', '<C-p>', function() require('fzf-lua').files() end)
map('n', '<C-g>', function() require('fzf-lua').live_grep_native() end)
map('n', '<C-e>', function() require('fzf-lua').grep_cword() end)

-- grug-far: \r applies the replacement, \c closes the panel
map('n', '<C-s>n', function() require('grug-far').open() end)
map('n', '<C-s>f', function()
  require('grug-far').open({ prefills = { search = vim.fn.expand('<cword>') } })
end)
map('x', '<C-s>f', function() require('grug-far').with_visual_selection() end)
map('n', '<C-s>p', function()         -- the last / or * search
  local last = vim.fn.getreg('/'):gsub('\\[<>vV]', '')
  require('grug-far').open({ prefills = { search = last } })
end)
map({ 'n', 'i' }, '<C-s>t', function()
  vim.cmd.stopinsert()
  require('grug-far').toggle_instance({ instanceName = 'main' })
end)

-- Ctags-style jumps. Ctrl-] asks the language server or a tags file first, and
-- any-jump (a ripgrep search) if neither knows the name. g] always uses any-jump,
-- which lists uses as well. Ctrl-T goes back from either.
local function any_jump(name)
  local win = vim.api.nvim_get_current_win()
  local from = vim.fn.getpos('.')
  from[1] = vim.api.nvim_get_current_buf()
  vim.cmd('AnyJumpArg ' .. name)
  if vim.bo.filetype ~= 'any-jump' then return end -- nothing found
  vim.api.nvim_create_autocmd('WinClosed', {
    group = group,
    pattern = tostring(vim.api.nvim_get_current_win()),
    once = true,
    callback = vim.schedule_wrap(function()
      if not vim.api.nvim_win_is_valid(win) then return end
      -- Remember where we came from, unless the list was closed without jumping
      local to = vim.fn.getpos('.')
      local stayed = vim.api.nvim_get_current_win() == win
        and vim.api.nvim_get_current_buf() == from[1] and to[2] == from[2]
      if stayed then return end
      vim.fn.settagstack(vim.fn.win_getid(), { items = { { tagname = name, from = from } } }, 't')
    end),
  })
end

local function name_here()
  if vim.fn.mode() == 'n' then return vim.fn.expand('<cword>') end
  local text = vim.fn.getregion(vim.fn.getpos('v'), vim.fn.getpos('.'), { type = vim.fn.mode() })[1]
  vim.cmd.normal({ '\27', bang = true }) -- leave visual mode
  return text
end

map({ 'n', 'x' }, '<C-]>', function()
  local visual = vim.fn.mode() ~= 'n'
  local ok, err = pcall(vim.cmd.normal, { vim.v.count1 .. '\29', bang = true })
  if ok then return end
  -- E426: tag not found, E433: no tags file
  if not (err:find('E426') or err:find('E433')) then
    return vim.notify(err:gsub('^.-(E%d+)', '%1'), vim.log.levels.ERROR)
  end
  if visual and vim.fn.mode() == 'n' then vim.cmd.normal({ 'gv', bang = true }) end
  local name = name_here()
  if name ~= '' then any_jump(name) end
end)
map({ 'n', 'x' }, 'g]', function()
  local name = name_here()
  if name ~= '' then any_jump(name) end
end)

-- Floating terminals: F7 new, F8 previous, F9 next, F12 show or hide
map('n', '<leader>g', '<cmd>FloatermNew --autoclose=always --width=0.9 --height=0.9 lazygit<CR>')

-- mini.align: ga shows the result as you type, gA doesn't
local align = require('mini.align')
align.setup({
  mappings = { start_with_preview = 'ga', start = 'gA' },
  modifiers = {
    -- For code: line up only the first = (or +=, := and so on) of each line,
    -- and skip any in comments and double-quoted strings
    ['='] = function(steps, opts)
      opts.split_pattern = '[-+*/%%&|^@<>!:?.~]*=+[<>~]*'
      opts.justify_side = { 'left', 'right', 'left' }
      opts.merge_delimiter = ' '
      table.insert(steps.pre_split, align.gen_step.ignore_split())
      table.insert(steps.pre_justify, align.gen_step.filter('n == 1'))
      table.insert(steps.pre_justify, align.gen_step.trim())
    end,
  },
})

-- gitsigns
require('gitsigns').setup({
  on_attach = function(buf)
    local gs = require('gitsigns')
    local function jump(key, direction)
      map('n', key, function()
        if vim.wo.diff then vim.cmd.normal({ key, bang = true }) else gs.nav_hunk(direction) end
      end, { buffer = buf })
    end
    jump(']c', 'next')
    jump('[c', 'prev')
    map('n', '<leader>hs', gs.stage_hunk, { buffer = buf })    -- stage or unstage a change
    map('n', '<leader>hr', gs.reset_hunk, { buffer = buf })    -- undo a change
    map('n', '<leader>hp', gs.preview_hunk, { buffer = buf })
    map('n', '<leader>hb', function() gs.blame_line({ full = true }) end, { buffer = buf })
  end,
})


-- ===== Syntax highlighting =====

-- C, Lua, Markdown and Vim parsers ship with Neovim
if vim.fn.executable('tree-sitter') == 1 then
  require('nvim-treesitter').install({
    'bash', 'cpp', 'fish', 'json', 'julia', 'python', 'toml', 'yaml',
  })
end
on('FileType', '*', function(ev)
  -- VimTeX does its own highlighting. Other files without a parser use the older kind.
  if ev.match ~= 'tex' then pcall(vim.treesitter.start, ev.buf) end
end)


-- ===== Language servers =====
-- Each one is only enabled if it is installed. Check with :checkhealth vim.lsp

local servers = {
  clangd = {
    cmd = { 'clangd' },
    filetypes = { 'c', 'cpp', 'objc', 'objcpp', 'cuda' },
    root_markers = { '.clangd', 'compile_commands.json', 'compile_flags.txt', '.git' },
  },
  ty = {
    cmd = { 'ty', 'server' },
    filetypes = { 'python' },
    root_markers = { 'ty.toml', 'pyproject.toml', '.git' },
  },
  ruff = {
    cmd = { 'ruff', 'server' },
    filetypes = { 'python' },
    root_markers = { 'pyproject.toml', 'ruff.toml', '.ruff.toml', '.git' },
  },
}
for name, config in pairs(servers) do
  if vim.fn.executable(config.cmd[1]) == 1 then
    vim.lsp.config(name, config)
    vim.lsp.enable(name)
  end
end

-- Show the message for a problem when the cursor is on its line
vim.diagnostic.config({ virtual_text = { current_line = true } })


-- ===== Completion =====
-- Pops up as you type. Ctrl-N and Ctrl-P move, Ctrl-Y accepts.

vim.o.autocomplete = true
vim.o.complete = 'o,.,w,b'            -- language server first, then words in open files
vim.o.completeopt = 'menuone,noselect,popup,fuzzy'

-- Lets accepted items also add their imports and snippets
on('LspAttach', '*', function(ev)
  local client = vim.lsp.get_client_by_id(ev.data.client_id)
  if client and client:supports_method('textDocument/completion') then
    vim.lsp.completion.enable(true, client.id, ev.buf)
  end
end)
