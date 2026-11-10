vim.cmd("set expandtab")
vim.cmd("set tabstop=2")
vim.cmd("set softtabstop=2")
vim.cmd("set shiftwidth=2")

-- vim.g.tmux_navigator_no_mappings = 1

-- vim.keymap.set("n", "<C-h>", "<C-w><C-h>", { desc = "Move focus to the left window" })
-- vim.keymap.set("n", "<C-l>", "<C-w><C-l>", { desc = "Move focus to the right window" })
-- vim.keymap.set("n", "<C-j>", "<C-w><C-j>", { desc = "Move focus to the lower window" })
-- vim.keymap.set("n", "<C-k>", "<C-w><C-k>", { desc = "Move focus to the upper window" })

-- vim.opt.timeoutlen = 1000

vim.opt.swapfile = false

vim.wo.number = true
vim.wo.relativenumber = true

vim.opt.spelllang = "en_us"

vim.wo.wrap = false

-- on wrap don't break lines, and enable spellcheck for prose filetypes
vim.api.nvim_create_autocmd("FileType", {
	pattern = { "markdown", "quarto", "rmd", "gitcommit", "text" },
	callback = function()
		vim.opt_local.linebreak = true
		vim.opt_local.spell = true
	end,
})

-- wrap long lines by default in markdown, rmarkdown, and quarto
vim.api.nvim_create_autocmd("FileType", {
	pattern = { "markdown", "quarto", "rmd" },
	callback = function()
		vim.opt_local.wrap = true
	end,
})

vim.filetype.add({
	extension = {
		stan = "stan",
	},
})
