require("mason").setup()
require("mason-lspconfig").setup({ automatic_enable = { exclude = { "ts_ls" } } })
require("mason-tool-installer").setup({
	ensure_installed = {
		"lua_ls",
		"cssls",
		"tsc",
		"stylua",
		"svelte",
		"rust_analyzer",
		"yamlls",
		"jsonls",
		"eslint_d",
		"prettier",
		"prettierd",
		"astro",
		"terraform-ls",
		"zls",
	},
})

vim.o.foldcolumn = "0" -- '1' for show fold column or '0' for don't
vim.o.foldlevel = 99 -- Using ufo provider need a large value, feel free to decrease the value
vim.o.foldlevelstart = 99
vim.o.foldenable = true

vim.keymap.set("n", "zR", require("ufo").openAllFolds)
vim.keymap.set("n", "zM", require("ufo").closeAllFolds)

local capabilities = vim.lsp.protocol.make_client_capabilities()
capabilities.textDocument.foldingRange = {
	dynamicRegistration = false,
	lineFoldingOnly = true,
}
local language_servers = vim.lsp.get_clients() -- or list servers manually like {'gopls', 'clangd'}
for _, ls in ipairs(language_servers) do
	require("lspconfig")[ls].setup({ capabilities = capabilities })
end

require("ufo").setup()
