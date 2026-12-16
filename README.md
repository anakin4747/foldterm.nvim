
# foldterm.nvim

Folding between prompts in `:terminal` buffers

## usage

Install it however you like:

```lua
vim.pack.add({ "https://github.com/anakin4747/foldterm.nvim" })
```

Now once the plugin is installed the `'foldexpr'` should be defined for
`:terminal` buffers allowing you to fold content between prompts.

See relevant Vim help pages:

```vim
:help :terminal
:help 'foldmethod'
:help 'foldexpr'
:help fold-expr
:help folding
:help fold-commands
```

## requirements

Neovim with the following patch applied to allow folding in the terminal:

[.cqfd/docker/neovim-patches/0001-feat-terminal-enable-folding-in-the-terminal-emulato.patch](.cqfd/docker/neovim-patches/0001-feat-terminal-enable-folding-in-the-terminal-emulato.patch)

This is currently tracked upstream with:

[feat(terminal): enable folding in terminal buffers](https://github.com/neovim/neovim/pull/38519)

## screenshot

<p align="center">
    <img width="600" alt="foldterm_screenshot" src="doc/foldterm_screenshot.png" />
</p>

## tests

Just run the following to run the tests inside a docker container with Neovim
patched to support folding:

```sh
make
```
