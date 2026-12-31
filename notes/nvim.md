# Neovim Notes

## C development

Mason installs `clangd` for completion, navigation, and diagnostics, and
`clang-format` for format-on-save in C sources and headers. Put a
`.clang-format` file in your project to choose its style.

- `Space ch`: switch between a source file and its matching header.
- For Makefile projects, start Neovim from the project root and run `:make`.
  Use `:copen` to see compiler errors and `:cnext` to jump to the next one.

If clangd can't find headers or reports errors your build doesn't, make sure it
can find your project's `compile_commands.json` for the correct include paths
and compiler flags.

## Debugging
- `print()`
- `:messages`
 - shows output from `print` in neovim
- `vim.inspect` pretty prints tables

## Temporarily bind caps lock to escape on thinkpad laptop keyboard

hyprctl eval 'hl.device({ name = "at-translated-set-2-keyboard", kb_options = "caps:swapescape" })'
