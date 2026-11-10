return {
	"saghen/blink.cmp",
	-- optional: provides snippets for the snippet source
	dependencies = {
		{
			"L3MON4D3/LuaSnip",
			version = "v2.*",
			config = function()
				-- Load custom Lua snippets from ~/.config/nvim/lua/snippets/
				require("luasnip.loaders.from_lua").load({
					paths = { vim.fn.stdpath("config") .. "/lua/snippets" },
				})
			end,
		},
	},
	-- use a release tag to download pre-built binaries
	version = "1.*",
	-- AND/OR build from source, requires nightly: https://rust-lang.github.io/rustup/concepts/channels.html#working-with-nightly-rust
	-- build = 'cargo build --release',
	-- If you use nix, you can build from source using latest nightly rust with:
	-- build = 'nix run .#build-plugin',

	opts = {
		-- See :h blink-cmp-config-keymap for defining your own keymap
		enabled = function()
			return vim.g.blink_cmp_enabled ~= false
		end,
		keymap = { preset = "default" },
		snippets = { preset = "luasnip" },

		appearance = {
			-- 'mono' (default) for 'Nerd Font Mono' or 'normal' for 'Nerd Font'
			-- Adjusts spacing to ensure icons are aligned
			nerd_font_variant = "mono",
		},

		-- (Default) Only show the documentation popup when manually triggered
		completion = { documentation = { auto_show = false } },

		-- Default list of enabled providers defined so that you can extend it
		-- elsewhere in your config, without redefining it, due to `opts_extend`
		sources = {
			default = { "lsp", "path", "snippets", "buffer" },
			min_keyword_length = 2,
			per_filetype = {
				r = { inherit_defaults = true, "rpath" },
				rmd = { inherit_defaults = true, "rpath" },
				quarto = { inherit_defaults = true, "rpath" },
			},
			providers = {
				rpath = {
					-- Completes bare relative paths in strings ("data/fi), which blink's
					-- built-in path source skips (it only handles ./ ../ ~/ and /).
					name = "RPath",
					module = "blink.cmp.sources.path",
					min_keyword_length = 0,
					score_offset = 3,
					override = {
						get_trigger_characters = function()
							return { '"', "'", "/" }
						end,
						-- The built-in resolve reads item.data.full_path (for previews), which our items lack
						resolve = function(_, item, callback)
							callback(item)
						end,
						get_completions = function(_, context, callback)
							local empty = { is_incomplete_forward = false, is_incomplete_backward = false, items = {} }
							local before = context.line:sub(1, context.cursor[2])
							-- Text typed since the last unclosed quote
							local typed = before:match("[\"']([^\"']*)$")
							-- Absolute, ./, ../ and ~/ are handled by the built-in path source
							if not typed or typed:match("^[./~]") then
								return callback(empty)
							end

							local subdir = typed:match("^(.*/)") or ""
							local partial = typed:sub(#subdir + 1)
							local dir = vim.fn.getcwd() .. "/" .. subdir
							local show_hidden = partial:sub(1, 1) == "."

							local handle = vim.uv.fs_scandir(dir)
							if not handle then
								return callback(empty)
							end

							local kinds = require("blink.cmp.types").CompletionItemKind
							local items = {}
							while true do
								local name, ftype = vim.uv.fs_scandir_next(handle)
								if not name then
									break
								end
								if show_hidden or name:sub(1, 1) ~= "." then
									if ftype == "link" then
										local stat = vim.uv.fs_stat(dir .. name)
										ftype = stat and stat.type or "file"
									end
									local is_dir = ftype == "directory"
									local label = name .. (is_dir and "/" or "")
									table.insert(items, {
										label = label,
										insertText = label,
										kind = is_dir and kinds.Folder or kinds.File,
									})
								end
							end
							callback({ is_incomplete_forward = false, is_incomplete_backward = false, items = items })
						end,
					},
				},
				path = {
					-- Paths must complete right after `/`, `./` or an opening quote,
					-- when the keyword is still empty (e.g. in R strings).
					min_keyword_length = 0,
					opts = {
						get_cwd = function(_)
							return vim.fn.getcwd()
						end,
					},
				},
			},
		},

		-- (Default) Rust fuzzy matcher for typo resistance and significantly better performance
		-- You may use a lua implementation instead by using `implementation = "lua"` or fallback to the lua implementation,
		-- when the Rust fuzzy matcher is not available, by using `implementation = "prefer_rust"`
		--
		-- See the fuzzy documentation for more information
		fuzzy = { implementation = "prefer_rust_with_warning" },
	},
	opts_extend = { "sources.default" },
	config = function(_, opts)
		-- Initialize blink with your opts
		require("blink.cmp").setup(opts)

		-- Create the toggle keybinding (using <leader>ub as an example)
		vim.keymap.set("n", "<leader>tc", function()
			if vim.g.blink_cmp_enabled == false then
				vim.g.blink_cmp_enabled = true
				print("Blink.cmp: ON")
			else
				vim.g.blink_cmp_enabled = false
				print("Blink.cmp: OFF")
			end
		end, { desc = "Toggle Blink Completion" })
	end,
}
