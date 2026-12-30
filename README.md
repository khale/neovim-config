# Neovim configuration

A single-file config for Neovim 0.13 or later, using its built-in plugin manager. Everything is in `init.lua`.

In this guide `,` is the leader key. Keys such as `\ll` use the local leader, which is `\`. `Ctrl-S f` means press Ctrl-S, then `f`.

- [Setup](#setup)
- [Plugins](#plugins)
- [Built-in features](#built-in-features)
- [General keys](#general-keys)
- [Updating and troubleshooting](#updating-and-troubleshooting)

## Setup

These steps are for a Mac with [Homebrew](https://brew.sh).

1. Install Neovim and the tools the config calls:

   ```sh
   brew install neovim tree-sitter-cli fzf fd ripgrep lazygit uv
   ```

2. Install the language servers for Python:

   ```sh
   uv tool install ty@latest
   uv tool install ruff
   ```

   C and C++ use `clangd`, which comes with Apple's command line tools (`xcode-select --install`).

3. For LaTeX, install [MacTeX](https://www.tug.org/mactex/), which includes `latexmk`, and the Skim PDF viewer:

   ```sh
   brew install --cask skim
   ```

4. Clone this repository, move any existing config aside, and link this one in its place:

   ```sh
   git clone https://github.com/khale/neovim-config
   mv ~/.config/nvim ~/.config/nvim.old
   ln -s "$PWD/neovim-config" ~/.config/nvim
   ```

5. Start `nvim`. The first start installs the plugins and syntax parsers, so give it a minute. Then run `:checkhealth` to see if anything is missing.

File icons need a [Nerd Font](https://www.nerdfonts.com). Ghostty has one built in.

**To try it beside another config**, link it under a different name instead of step 4's last two commands:

```sh
ln -s "$PWD/neovim-config" ~/.config/nvim-new
NVIM_APPNAME=nvim-new nvim
```

## Plugins

### [fzf-lua](https://github.com/ibhagwan/fzf-lua): find files and text

Opens a fuzzy search window. Type to narrow the list and press Enter to open the result.

| Key | What it does |
| --- | --- |
| `Ctrl-P` | Find a file by name |
| `Ctrl-G` | Search the text of every file as you type |
| `Ctrl-E` | Search every file for the word under the cursor |

In the results, `Ctrl-S` opens a split, `Ctrl-V` a vertical split and `Ctrl-T` a tab. Select several with Tab, then press `Alt-Q` to send them to the quickfix list. `:FzfLua` lists everything else it can search.

[nvim-web-devicons](https://github.com/nvim-tree/nvim-web-devicons) supplies the file icons here and in grug-far. It has no keys.

### [grug-far.nvim](https://github.com/MagicDuck/grug-far.nvim): search and replace across a project

Opens a panel with boxes for the search, the replacement and a file filter. Results update as you type, and no file changes until you apply the replacement.

| Key | What it does |
| --- | --- |
| `Ctrl-S n` | Open an empty panel |
| `Ctrl-S f` | Search for the word under the cursor, or the selection |
| `Ctrl-S p` | Search for whatever you last searched for with `/` or `*` |
| `Ctrl-S t` | Show or hide a panel that keeps its contents |
| `\r` | In the panel: replace every match |
| `\q` | In the panel: send the matches to the quickfix list |
| `\c` | In the panel: close it |
| `g?` | In the panel: show all its keys |

To rename something, put the cursor on it, press `Ctrl-S f`, type the new name in the Replace box, check the results, press Esc, then `\r`. Searches are regular expressions.

### [any-jump.vim](https://github.com/pechorin/any-jump.vim): find definitions and uses

Works behind the usual ctags keys. `Ctrl-]` asks the language server first, or a `tags` file if there is one. If neither knows the name, any-jump searches the project with ripgrep and shows a list, so it works in any language.

| Key | What it does |
| --- | --- |
| `Ctrl-]` | Go to the definition of the word under the cursor, or the selection |
| `g]` | List every definition and use, always with any-jump |
| `Ctrl-T` | Go back to where you jumped from |

In the list, Enter opens an entry, `s` and `v` open it in a split, `p` previews it, `r` shows uses and `q` closes the list.

### [gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim): see and stage changes

Marks added, changed and deleted lines in the left margin of files tracked by git.

| Key | What it does |
| --- | --- |
| `]c` and `[c` | Go to the next or previous change |
| `,hp` | Preview the change |
| `,hs` | Stage the change, or unstage it if it is staged |
| `,hr` | Undo the change |
| `,hb` | Show who last changed the line, and the commit |

### [vim-floaterm](https://github.com/voldikss/vim-floaterm): floating terminals

Runs terminals in a window over your code. They keep running while hidden.

| Key | What it does |
| --- | --- |
| `F7` | New terminal |
| `F8` and `F9` | Previous and next terminal |
| `F12` | Show or hide the terminal |
| `,g` | Open lazygit. Press `q` to leave it |

On a Mac laptop, hold `fn` for the F keys unless they are set as standard function keys. `F7`, `F8`, `F9` and `F12` work inside the terminal too. To scroll or copy, press `Ctrl-\ Ctrl-N`, and `i` to go back to typing.

### [VimTeX](https://github.com/lervag/vimtex): LaTeX

Compiles documents and keeps the source and PDF in step. After `\ll`, it recompiles each time you save.

| Key | What it does |
| --- | --- |
| `\ll` | Start or stop compiling |
| `\lv` | Show the current spot in Skim |
| `\le` | Show errors and warnings |
| `\lt` | Open the table of contents |
| `\lc` | Remove the auxiliary files |
| `\lk` | Stop compiling |

It also adds editing commands: `cse` changes the surrounding environment, `dse` deletes it, and `vie` selects its contents.

### [mini.align](https://github.com/nvim-mini/mini.align): line up text

**To line up a block of code on `=`,** put the cursor in it and type `gaip=`, then Enter. Or select the lines with `V`, then type `ga=` and Enter.

```python
# before                    # after gaip= and Enter
x = 1                       x       = 1
longer = f(a=1, b=2)        longer  = f(a=1, b=2)
total += 3                  total  += 3
same = x == 1               same    = x == 1
```

- The text lines up as you type. Enter keeps the result and Esc puts it back.
- Only the first `=` on each line moves, so arguments and comparisons after it stay as they are. `+=`, `:=` and similar count as `=`.
- Any `=` in a comment or a double-quoted string is skipped.
- A line whose first `=` is a comparison, such as `if x == 1:`, is lined up too. Select just the lines you want when one is in the way.
- `.` repeats the same alignment on another block.

`ga` works with any motion or selection. After it, press one of these, then Enter:

| Keys | What they do |
| --- | --- |
| `=` | Line up on the first `=` |
| `,` | Line up every comma-separated column |
| `\|` | Line up a table on every `\|` |
| Space | Line up every word |
| Other punctuation, such as `:` | Line up on every one of that character |
| `jc`, `jr` or `jl` after one of the above | Centre, right-align or left-align the columns |

`gA` does the same without the preview, and finishes as soon as you press the character. `ga` used to show the code of the character under the cursor; `:ascii` still does.

### [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter): syntax parsers

Gives more accurate highlighting by parsing the code. There are no keys to learn. Parsers for Bash, C++, fish, JSON, Julia, Python, TOML and YAML install themselves, and Neovim brings its own for C, Lua, Markdown and Vim.

For another language, run `:TSInstall <language>`, or add it to the list in `init.lua` to have it on every machine.

## Built-in features

These come with Neovim and replace older plugins.

### Language servers and completion

Errors are marked in the margin, and the message shows when the cursor is on the line. Suggestions pop up as you type.

| Key | What it does |
| --- | --- |
| `Ctrl-N` and `Ctrl-P` | Move through the suggestions |
| `Ctrl-Y` | Accept one |
| `K` | Show documentation |
| `Ctrl-]` | Go to the definition. `Ctrl-T` goes back |
| `grr` | List uses |
| `grn` | Rename everywhere |
| `gra` | Show fixes for the problem |
| `]d` and `[d` | Go to the next or previous problem |

### Multiple cursors

| Key | What it does |
| --- | --- |
| `Q` | Add or remove a cursor. With lines selected, adds one on each |
| `zq*` | Add a cursor at every match of the word |
| `,cj` and `,ck` | Add a cursor here and move down or up |
| `gQ` | Bring back the last set |
| `Esc` | Clear them, along with search highlighting |

To change every copy of a word, press `zq*`, then `cw` and the new text.

### Comments, files, symbols and undo

| Key | What it does |
| --- | --- |
| `gcc` | Comment or uncomment the line |
| `gc` | The same for a selection, or a motion such as `gcip` |
| `,2` | Browse the file's folder. Enter opens, `-` goes up, `,2` goes back. Read-only |
| `,1` | List the symbols in the file. Needs a language server |
| `F5` | Show the undo history as a tree |

## General keys

| Key | What it does |
| --- | --- |
| `;` | Start a command, in place of `:` |
| `,` | Repeat the last `f` or `t` search, in place of `;` |
| `jj` | Leave insert mode |
| `,w` | Save |
| `,S` | Replace the word under the cursor throughout the file |
| `Ctrl-H`, `Ctrl-J`, `Ctrl-K`, `Ctrl-L` | Move between splits |
| `,sv` and `,sh` | New split to the side, or below |
| Left and Right | Previous and next open file |
| `,to`, `,tc`, `,tn`, `,tp` | Open, close, next and previous tab |
| `,t1` to `,t4` | Go to that tab |
| `,sp` | Turn spell checking on or off. `zg` accepts a word |
| `,ev` and `,rv` | Edit and reload the config. Saving it also reloads it |
| `Ctrl-\` | Type λ, in insert mode |

A replacement changes every match on a line, without needing `/g`.

## Updating and troubleshooting

- **Update plugins:** run `:packupdate`, look over the changes, then `:w` to accept or `:q` to cancel. Restart Neovim and commit `nvim-pack-lock.json`, which records the exact versions.
- **Add a plugin:** add its address to the `vim.pack.add` list in `init.lua` and restart.
- **Remove a plugin:** delete its line and settings from `init.lua`, restart, then run `:packdel <name>`.
- **Language server not working:** run `:checkhealth vim.lsp`. Servers only start if their program is installed.
- **Plain highlighting in a language you expect to work:** check that `tree-sitter --version` works in your shell, then restart Neovim.
- **Forgotten a key:** run `:FzfLua keymaps`.
