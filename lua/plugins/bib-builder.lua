return {
	dir = "~/code/nvim_plugins/bib-builder.nvim",
	dependencies = { "nvim-telescope/telescope.nvim" },
	opts = {
		source_bib = "~/Zotero/library_export/my_library.bib",
		default_dest = "references.bib",
	},
}
