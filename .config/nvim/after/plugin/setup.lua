-- Native package scripts have been sourced; configure plugins before the
-- initial buffer is opened. Tree-sitter Context's defaults run before ours.
require("plugins.autocomplete")
require("plugins.find-and-replace")
require("plugins.format-and-lint")
require("plugins.fzf-lua")
require("plugins.git")

require("lsp")

require("plugins.lsp")
require("plugins.markdown")
require("plugins.status-line")
require("plugins.text-editing")
require("plugins.tmux-navigation")
require("plugins.tree-sitter")
