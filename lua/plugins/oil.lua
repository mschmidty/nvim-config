return {
	"stevearc/oil.nvim",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	config = function()
		-- devicons has no Quarto entry; add one (Quarto blue) so .qmd files stand out
		require("nvim-web-devicons").set_icon({
			qmd = { icon = "\u{f082e}", color = "#39729E", cterm_color = "67", name = "Quarto" },
		})
		local oil = require("oil")
		oil.setup({
			view_options = {
				show_hidden = true,
			},
		})
		vim.keymap.set("n", "-", oil.toggle_float, {})
	end,
}
