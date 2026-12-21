local M = {}

function M.setup()
	vim.api.nvim_create_autocmd("FileType", {
		pattern = { "markdown", "text" },
		callback = function()
			vim.opt_local.textwidth = 80
			vim.opt_local.formatoptions:append("twan")
			vim.opt_local.colorcolumn = "75"
		end,
	})

	vim.api.nvim_create_autocmd("FileType", {
		pattern = {"tex"},
		callback = function()
			vim.opt_local.textwidth = 120
			vim.opt_local.colorcolumn = "115"
		end,
	})

	vim.api.nvim_create_autocmd("FileType", {
		pattern = "python",
		callback = function()
			vim.opt_local.tabstop = 4
			vim.opt_local.shiftwidth = 4
			vim.opt_local.softtabstop = 4
			vim.opt_local.expandtab = true
			vim.opt_local.colorcolumn = "79"
		end,
	})

	vim.api.nvim_create_autocmd("FileType", {
		pattern = "cpp",
		callback = function()
			vim.opt_local.tabstop = 2
			vim.opt_local.shiftwidth = 2
			vim.opt_local.softtabstop = 2
			vim.opt_local.expandtab = true
		end,
	})


	vim.api.nvim_create_autocmd({ "BufEnter", "WinEnter", "FileType" }, {
		callback = function()
			-- Keep paste mode disabled so Insert-mode completion and mappings work.
			vim.opt_local.paste = false
		end,
	})
end

return M
