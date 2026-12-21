local M = {}

function M.open()
	local harpoon = require("harpoon")

	harpoon.ui:toggle_quick_menu(harpoon:list())

	vim.ui.input({ prompt = "Harpoon Number?" }, function(input)
		local index = tonumber(input)
		if not index then return end
		vim.schedule(function()
			harpoon:list():select(index)
			end
		)
	end)
end

function M.setup()
	local harpoon = require("harpoon")



	harpoon:setup()
	vim.keymap.set("n", "<leader>a", function() harpoon:list():add() end)
	vim.keymap.set("n", "<leader>ss", function() harpoon.ui:toggle_quick_menu(harpoon:list()) end)
	vim.keymap.set("n", "<leader>s", function() M.open() end)
	vim.keymap.set("n", "<leader>1", function() harpoon:list():select(1) end)
	vim.keymap.set("n", "<leader>2", function() harpoon:list():select(2) end)
	vim.keymap.set("n", "<leader>3", function() harpoon:list():select(3) end)
	vim.keymap.set("n", "<leader>4", function() harpoon:list():select(4) end)
end

return M
