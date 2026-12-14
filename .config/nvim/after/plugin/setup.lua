-- Package startup scripts have run, but the initial buffer hasn't opened yet.
require("completion")
require("replace")
require("format")
require("search")
require("git")
require("lsp")
require("markdown")
require("statusline")
require("editing")
require("tmux-navigation")
-- Tree-sitter Context's defaults must run before our setup.
require("treesitter")
