vim.opt.number = true
vim.opt.relativenumber = true

vim.api.nvim_create_autocmd({ "InsertEnter" }, {
	callback = function()
		vim.opt.relativenumber = false
	end,
})

vim.api.nvim_create_autocmd({ "InsertLeave" }, {
	callback = function()
		vim.opt.relativenumber = true
	end,
})

vim.o.mouse = "a"

vim.o.showmode = false

vim.schedule(function()
	vim.o.clipboard = "unnamedplus"
end)

vim.o.undofile = true

vim.o.ignorecase = true
vim.o.smartcase = true

-- git signs column
vim.o.signcolumn = "yes"

-- Decrease update time
vim.o.updatetime = 250
vim.o.timeoutlen = 350

-- Tabs vs spaces
vim.o.tabstop = 4 -- A TAB character looks like 4 spaces
vim.o.expandtab = true -- Pressing the TAB key will insert spaces instead of a TAB character
vim.o.softtabstop = 4 -- Number of spaces inserted instead of a TAB character
vim.o.shiftwidth = 4 -- Number of spaces inserted when indenting

vim.o.splitright = true
vim.o.splitbelow = true

-- TODO: `:help 'list'` && `:help 'listchars'`
vim.o.list = true
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

vim.o.inccommand = "split"

vim.o.cursorline = true

vim.o.scrolloff = 10

vim.o.confirm = true

vim.o.background = "dark"

vim.api.nvim_create_autocmd("TextYankPost", {
	desc = "Highlight when yanking (copying) text",
	group = vim.api.nvim_create_augroup("kickstart-highlight-yank", { clear = true }),
	callback = function()
		vim.hl.hl_op()
	end,
})

local map = vim.keymap.set

local multicursor_ns = vim.api.nvim_create_namespace("nvim.multicursor")
map("n", "<Esc>", function()
	vim.api.nvim_buf_clear_namespace(0, multicursor_ns, 0, -1)
	vim.cmd.nohlsearch()
end, { desc = "Clear multicursors and search highlights" })

vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- very magic search by default
map({ "n", "x", "o" }, "/", "/\\v")
map({ "n", "x", "o" }, "?", "?\\v")

vim.api.nvim_create_autocmd("FileType", {
	-- c – auto-wrap comments using textwidth
	-- r – auto-insert comment leader on pressing Enter
	-- o – auto-insert comment leader when using o or O
	pattern = "*",
	callback = function()
		vim.opt_local.formatoptions:remove({ "c", "r", "o" })
	end,
})

vim.opt.termguicolors = true

-- # spelling
-- `]s` next misspelled word
-- `[s` previous misspelled word
-- `zg` add word to spellfile
-- `zw` mark word as incorrect
-- `z=` suggestions for misspelled word
vim.opt.spell = true
vim.opt.spelllang = { "en_us" }
-- resolves to: ~/.config/nvim/spell/en.utf-8.add
vim.opt.spellfile = vim.fn.stdpath("config") .. "/spell/en.utf-8.add"

vim.api.nvim_create_user_command("CopyFilePath", function()
	local full_path = vim.fn.expand("%:p")
	vim.fn.setreg("+", full_path)
	vim.print("Filepath copied to clipboard!")
end, { bang = false, nargs = 0, force = true, desc = "Copy current file absolute path to clipboard" })

vim.api.nvim_create_user_command("CopyFileName", function()
	local file_name = vim.fn.expand("%:t")
	vim.fn.setreg("+", file_name)
	vim.print("Filename copied to clipboard!")
end, { bang = false, nargs = 0, force = true, desc = "Copy current filename to clipboard" })
