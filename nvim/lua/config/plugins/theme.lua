local M = {}

function M.setup()
	vim.opt.termguicolors = true
	vim.opt.background = "dark"
	vim.g.zenbones_compat = 1

	vim.api.nvim_create_autocmd("VimEnter", {
		once = true,
		callback = function()
			vim.cmd.colorscheme("zenbones")
			vim.api.nvim_set_hl(0, "Function", {
				fg = "#d7b575",
				bold = true,
			})

			for _, group in ipairs({
				"@function",
				"@function.call",
				"@function.method",
				"@function.method.call",
				"@lsp.type.function",
				"@lsp.type.method",
			}) do
				vim.api.nvim_set_hl(0, group, { link = "Function" })
			end
		end,
	})
end

return M
