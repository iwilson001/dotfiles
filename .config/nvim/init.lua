require("vim-options")
require("buffer-management")
require("console-log")

-- Replace the old :TSUpdate build step. Register before vim.pack can install
-- anything from the lockfile, but wait for the command on first startup.
vim.api.nvim_create_autocmd("PackChanged", {
	callback = function(ev)
		local data = ev.data
		if data.spec.name ~= "nvim-treesitter" or data.kind == "delete" then
			return
		end
		local function update_parsers()
			if vim.fn.exists(":TSUpdate") == 2 then
				vim.cmd.TSUpdate()
			end
		end
		if vim.v.vim_did_enter == 1 then
			update_parsers()
		else
			vim.api.nvim_create_autocmd("VimEnter", { once = true, callback = update_parsers })
		end
	end,
})

-- Native package management (Neovim 0.13+; see :help vim.pack).
-- Install: add a spec with a full commit SHA below, then :restart and confirm.
-- Update: change the SHA, :restart, then :packupdate <name>. Review the
-- changes, :write to apply (or :quit to discard), and restart again.
-- Remove: drop the spec and its setup, :restart, then :packdel <name>.
-- Keep the generated nvim-pack-lock.json in Git; don't edit it by hand.
local function github(repo, commit)
	return { src = "https://github.com/" .. repo .. ".git", version = commit }
end

vim.pack.add({
	github("ellisonleao/gruvbox.nvim", "48262cda6a8a921b159c8ec3e21b48ccd870b7b2"),
	github("saghen/blink.cmp", "78336bc89ee5365633bcf754d93df01678b5c08f"), -- v1.10.2
	github("folke/ts-comments.nvim", "a59d6092213447450191122c9346f309161504cb"),
	github("nvim-mini/mini.icons", "eab3e692d796d78ea6ffc978d8a380ff26fcf4e3"),
	github("antosha417/nvim-lsp-file-operations", "a7ac3f9c828c12ec022551a757217759c0d7f97c"),
	github("stevearc/oil.nvim", "d3733d933833a0e59b813ecec99341527adf0c28"),
	github("MagicDuck/grug-far.nvim", "91b7e58b6ffc6ddad5acb7a7c1df21257724449e"),
	github("stevearc/conform.nvim", "016802de402556da54c36bd7359b441266b01cdd"),
	github("mfussenegger/nvim-lint", "52107ce2076a27a285af781248e2c59bad817cd0"),
	github("ibhagwan/fzf-lua", "22f0bbd3140a8a3b34fec75e5a640513ca6d4ce3"),
	github("lewis6991/gitsigns.nvim", "ef707fb93301a9b856f36eae4c8f56f5b988a794"),
	github("mason-org/mason.nvim", "2a6940af80375532e5e9e7c1f2fc6319a1b7a69d"),
	github("neovim/nvim-lspconfig", "993d048db0d83d8e8ba3f9cb376456321acdcce3"),
	github("mason-org/mason-lspconfig.nvim", "55eceab8975036ac43a4176cbfe0d4bf1ddae93f"),
	github("WhoIsSethDaniel/mason-tool-installer.nvim", "443f1ef8b5e6bf47045cb2217b6f748a223cf7dc"),
	github("kevinhwang91/promise-async", "119e8961014c9bfaf1487bf3c2a393d254f337e2"),
	github("kevinhwang91/nvim-ufo", "ab3eb124062422d276fae49e0dd63b3ad1062cfc"),
	github("selimacerbas/kitehost.nvim", "4cb5c94a84cc653e0b32e0c9aed95465a36fc94d"),
	github("selimacerbas/mdkite.nvim", "dded03dc6cce87364b48260b2ffbace575a6add7"),
	github("nvim-tree/nvim-web-devicons", "0dc0cfb0c6858041174a53c7aa4adaf65e994b3c"),
	github("nvim-lualine/lualine.nvim", "221ce6b2d999187044529f49da6554a92f740a96"),
	github("nvim-mini/mini.pairs", "4a014143fcb4e9df26198ccb3ecff3b9e77a048c"),
	github("nvim-mini/mini.surround", "580e4cb98c5900d9fe743865fb5a5b2178b4ab18"),
	github("alexghergh/nvim-tmux-navigation", "4898c98702954439233fdaf764c39636681e2861"),
	github("nvim-treesitter/nvim-treesitter", "19bdfc04f40ed2ccb3340591d125f759b0406875"),
	github("nvim-treesitter/nvim-treesitter-context", "8decd73460d26ef0a0befb745d022dd1fc2c38b8"),
})

-- Set the theme before other plugins and let Oil replace netrw at startup.
require("plugins.colorscheme")
require("plugins.file-system-navigation")
-- The remaining setup runs from after/plugin/setup.lua, after plugin scripts.
