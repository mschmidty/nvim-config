return {
	{
		"linux-cultist/venv-selector.nvim",
		dependencies = {
			"mfussenegger/nvim-dap-python", -- Optional: if you want it to auto-setup the debugger
		},
		event = "VeryLazy", -- Load it lazily to keep startup fast
		config = function()
			require("venv-selector").setup({
				settings = {
					-- Configuration for how the specific venv is cached for this project
					options = {
						notify_user_on_venv_activation = true,
					},
				},
			})
		end,
		keys = {
			{
				"<leader>v",
				"<cmd>VenvSelect<cr>",
				desc = "Select Python VirtualEnv",
			},
		},
	},
	{
		"Vigemus/iron.nvim",
		config = function()
			local iron = require("iron.core")
			iron.setup({
				config = {
					-- Use a vertical split for the REPL
					repl_definition = {
						python = {
							command = { "uv", "run", "ipython", "--no-autoindent" }, -- IPython is crucial (see below)
						},
					},
					repl_open_cmd = require("iron.view").split.vertical.botright("40%"),
				},
				keymaps = {
					toggle_repl = "<leader>rr", -- Open/close REPL
					restart_repl = "<leader>rR", -- Restart REPL
					send_file = "<leader>sf", -- Send entire script
					visual_send = "<leader>sc", -- Send visual selection
					send_line = "<leader>sl", -- Send current line
					interrupt = "<leader>s<space>", -- Ctrl-C
					clear = "<leader>cl", -- Clear REPL
					exit = "<leader>sq", -- Exit REPL
				},
				ignore_blank_lines = true,
			})
			vim.keymap.set("n", "<leader>sr", function()
				vim.cmd("write")
				local file = vim.fn.expand("%:p")
				local iron = require("iron.core")
				iron.send(nil, { "%reset -f" })
				iron.send(nil, { "%clear" })
				iron.send(nil, { "%run " .. vim.fn.shellescape(file) })
			end, { desc = "Reset, clear, and run current file in IPython" })
		end,
	},
}
