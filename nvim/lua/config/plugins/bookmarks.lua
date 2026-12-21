local M = {}

 function M.unnamed_bookmark()
	vim.cmd("BookmarksMark")
	vim.wait (10)
	vim.api.nvim_input("<CR>")
end

function M.setup()
	local function setup_plugin()
		require("bookmarks").setup({
			picker = {
				picker_backend = "snacks",
			},
		})
	end

	if vim.v.vim_did_enter == 1 then
		setup_plugin()
	else
		vim.api.nvim_create_autocmd("VimEnter", {
			once = true,
			callback = setup_plugin,
		})
	end
end

return M
