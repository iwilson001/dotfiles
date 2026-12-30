require("conform").setup({
	formatters_by_ft = {
		-- figure out current file type w/ `:set filetype?`
		lua = { "stylua" },
		c = { "clang-format" },
		cpp = { "clang-format" }, -- Neovim may detect .h files as C++.
		javascript = { "biome", "prettierd", "prettier", stop_after_first = true },
		typescript = { "biome", "prettierd", "prettier", stop_after_first = true },
		typescriptreact = { "biome", "prettierd", "prettier", stop_after_first = true },
		json = { "biome", "prettierd", "prettier", stop_after_first = true },
		jsonc = { "biome", "prettierd", "prettier", stop_after_first = true },
		astro = { "biome" },
	},

	format_on_save = {
		timeout_ms = 3000,
		lsp_format = "never", -- previously "fallback" but this was running jsonls formatter
	},
})

local lint = require("lint")

-- for eslint_d which needs jiti
vim.list_extend(lint.linters.eslint_d.args, {
	"--flag",
	"unstable_native_nodejs_ts_config",
})

lint.linters_by_ft = {
	typescript = { "eslint_d" },
	typescriptreact = { "eslint_d" },
	javascript = { "eslint_d" },
}

-- Create autocommand which carries out the actual linting
-- on the specified events.
-- local lint_augroup = vim.api.nvim_create_augroup("lint", { clear = true })
vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
	-- group = lint_augroup,
	callback = function()
		-- Only run the linter in buffers that you can modify in order to
		-- avoid superfluous noise, notably within the handy LSP pop-ups that
		-- describe the hovered symbol using Markdown.
		if vim.bo.modifiable then
			lint.try_lint()
		end
	end,
})
