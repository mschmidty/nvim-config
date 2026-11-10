return {
	{
		"R-nvim/R.nvim",
		config = function()
			-- Create a table with the options to be passed to setup()
			local opts = {
				R_args = { "--quiet", "--no-save" },
				-- Functions whose first argument is a data.frame, so their args complete
				-- column names. Defaults are only select/rename/mutate/filter.
				r_ls = {
					fun_data_1 = {
						"select", "rename", "mutate", "filter", "transmute", "summarise", "summarize",
						"arrange", "group_by", "ungroup", "count", "distinct", "pull", "relocate",
						"slice_max", "slice_min", "drop_na", "pivot_longer", "pivot_wider",
					},
					-- Functions nested inside a data-frame function's arguments, e.g.
					-- mutate(df, x = as.numeric(<columns>)). Keys are the outer functions.
					-- Keeps the defaults (ggplot/aes, with/*).
					fun_data_2 = (function()
						local as_funs = {
							"as.numeric", "as.character", "as.integer", "as.double", "as.factor",
							"as.logical", "as.Date", "as.POSIXct", "as.vector", "as.list",
							"is.na", "is.nan", "is.finite", "is.null", "is.numeric", "is.character",
							"is.factor", "is.logical",
						}
						local fd2 = { ggplot = { "aes" }, with = { "*" } }
						for _, outer in ipairs({
							"mutate", "transmute", "filter", "summarise", "summarize",
							"arrange", "group_by", "count", "distinct",
						}) do
							fd2[outer] = as_funs
						end
						return fd2
					end)(),
				},
				-- Below is for windows work maching only, should figure out how to only apply on windows.
				hook = {
					on_filetype = function()
						-- This function will be called at the FileType event
						-- of files supported by R.nvim. This is an
						-- opportunity to create mappings local to buffers.
						vim.api.nvim_buf_set_keymap(0, "n", "<Enter>", "<Plug>RDSendLine", {})
						vim.api.nvim_buf_set_keymap(0, "v", "<Enter>", "<Plug>RSendSelection", {})
						if vim.bo.filetype == "quarto" or vim.bo.filetype == "rmd" then
							vim.keymap.set("i", "``", "<Plug>RmdInsertChunk", {
								buffer = true,
								remap = true,
								desc = "Insert code chunk",
							})
						end
						-- vim.api.nvim_buf_set_keymap(
						-- 	0,
						-- 	"n",
						-- 	"<LocalLeader>m",
						-- 	"<Cmd>lua require('r.send').cmd('tar_make()')<CR>",
						-- 	{}
						-- )
						-- vim.api.nvim_buf_set_keymap(
						-- 	0,
						-- 	"n",
						-- 	"<LocalLeader>le",
						-- 	"<Cmd>lua require('r.send').cmd('targets::tar_load_everything()')<CR>",
						-- 	{}
						-- )
						-- vim.api.nvim_buf_set_keymap(
						-- 	0,
						-- 	"n",
						-- 	"<LocalLeader>ll",
						-- 	"<Cmd>lua require('r.run').action('tar_load')<CR>",
						-- 	{}
						-- )
						-- vim.api.nvim_buf_set_keymap(
						-- 	0,
						-- 	"n",
						-- 	"<LocalLeader>tm",
						-- 	"<Cmd>lua require('r.run').action('tar_make')<CR>",
						-- 	{}
						-- )
						-- vim.api.nvim_buf_set_keymap(
						-- 	0,
						-- 	"n",
						-- 	"<LocalLeader>tr",
						-- 	"<Cmd>lua require('r.run').action('tar_read')<CR>",
						-- 	{}
						-- )
						vim.api.nvim_buf_set_keymap(
							0,
							"n",
							"<LocalLeader>dd",
							":normal! viw<CR><Plug>RDSendSelection",
							{}
						)
					end,
				},
				view_df = {
					open_app = "terminal:vd",
				},
				min_editor_width = 72,
				rconsole_width = 78,
				-- rmdchunk = "``",
				auto_start = "on startup",
				disable_cmds = {
					"RClearConsole",
					"RCustomStart",
					"RSPlot",
					"RSaveClose",
				},
			}
			-- Check if the environment variable "R_AUTO_START" exists.
			-- If using fish shell, you could put in your config.fish:
			-- alias r "R_AUTO_START=true nvim"
			if vim.env.R_AUTO_START == "true" then
				opts.auto_start = "on startup"
				opts.objbr_auto_start = true
			end
			require("r").setup(opts)
			vim.g.rout_follow_colorscheme = true
			vim.g.r_indent_align_args = 0
		end,
		lazy = false,
	},
}
