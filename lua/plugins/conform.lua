return {
	"stevearc/conform.nvim",
	event = { "BufReadPre", "BufNewFile" },
	config = function()
		local conform = require("conform")
		conform.setup({
			formatters_by_ft = {
				javascript = { "prettier" },
				css = { "prettier" },
				html = { "prettier" },
				lua = { "stylua" },
				python = { "ruff_format", "ruff_fix" },
				markdown = { "prettier" },
				quarto = { "injected", "prettier" },
				astro = { "prettier" },
				r = { "air" },
				rmd = { "injected", "prettier" },
				typst = { "typstyle" },
			},
			format_on_save = {
				lsp_format = "fallback",
				async = false,
				timeout_ms = 3000,
			},
			formatters = {
				prettier = {
					prepend_args = function(_, ctx)
						if vim.bo[ctx.buf].filetype == "quarto" then
							return { "--parser", "markdown", "--prose-wrap", "preserve" }
						end
						return {}
					end,
				},
			},
		})
		vim.keymap.set({ "n", "v" }, "<leader>mp", function()
			conform.format({
				lsp_format = "fallback",
				async = false,
				timeout_ms = 2000,
			})
		end, { desc = "Format file or range (in visual mode)" })
	end,
}
