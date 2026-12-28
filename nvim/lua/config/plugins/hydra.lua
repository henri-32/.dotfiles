local M = {}

function M.setup()
	local Hydra = require("hydra")

	vim.api.nvim_set_hl(0, "HydraHint", { link = "NormalFloat" })
	vim.api.nvim_set_hl(0, "HydraBorder", { link = "FloatBorder" })


	-- ==============================================================
	-- ====================== BOOKMARKS =========================
	-- ==============================================================

	Hydra({
		name = "bookmarks",
		mode = "n",
		body = "<leader>b",
		config = {
			invoke_on_body = true,
			hint = {
				position = "bottom",
				float_opts = {
					border = "rounded",
				},
			},
		},

		hint = [[
  ^ ^  Bookmarks
  ^
  _m_: Mark              _d_: Add Description
  _n_: Go to Next        _p_: Go to Previous
  _l_: Bookmark List     _t_: Bookmark Tree
  _c_: Bookmark Commands _g_: BookmarkGrep
  ^
]],

		heads = {
			{ "m", "<cmd>BookmarksMark<cr>",     { exit = true, silent = true } },
			{ "d", "<cmd>BookmarksDesc<cr>",     { exit = true, silent = true } },
			{ "n", "<cmd>BookmarksGotoNext<cr>", { exit = true, silent = true } },
			{ "p", "<cmd>BookmarksGotoPrev<cr>", { exit = true, silent = true } },
			{ "l", "<cmd>BookmarksLists<cr>",    { exit = true, silent = true } },
			{ "t", "<cmd>BookmarksTree<cr>",     { exit = true, silent = true } },
			{ "c", "<cmd>BookmarksCommands<cr>", { exit = true, silent = true } },
			{ "g", "<cmd>BookmarksGrep<cr>",     { exit = true, silent = true } },
			{ "b", require("config.plugins.bookmarks").unnamed_bookmark, { exit_before = true, silent = true },
			},
		}
	})

	-- ==============================================================
	-- ====================== WINDOW RESIZE =========================
	-- ==============================================================
	--
	local function has_win(direction)
		return vim.fn.winnr(direction) ~= vim.fn.winnr()
	end

	local function smart_resize_width(amount)
		if has_win("l") then
			vim.cmd("vertical resize " .. (amount > 0 and "+" or "-") .. math.abs(amount))
		else
			vim.cmd("vertical resize " .. (amount > 0 and "-" or "+") .. math.abs(amount))
		end
	end

	local function smart_resize_height(amount)
		if has_win("j") then
			-- Wenn unten ein Fenster ist, vergrößert '+' das obere (aktuelle) Fenster
			vim.cmd("resize " .. (amount > 0 and "+" or "-") .. math.abs(amount))
		else
			-- Wenn wir ganz unten sind, vergrößert '-' das untere (aktuelle) Fenster nach oben
			vim.cmd("resize " .. (amount > 0 and "-" or "+") .. math.abs(amount))
		end
	end

	Hydra({
		name = "Window Management",
		mode = "n",
		body = "<leader>-",
		config = {
			invoke_on_body = true,
			hint = {
				position = "bottom",
				float_opts = {
					border = "rounded",
				},
			},
		},
		hint = [[
  ^ ^    Fenster anpassen
  ^
  _h_: Breite verkleinern   _k_: Höhe verkleinern
  _l_: Breite vergrößern   _j_: Höhe vergrößern
  _=_: Layout ausgleichen
  ^
  ^                              _<Esc>_: Beenden
]],
		heads = {
			-- Breite: l vergrößert immer (+2), h verkleinert immer (-2)
			{ "l",     function() smart_resize_width(1) end,   { silent = true } },
			{ "h",     function() smart_resize_width(-1) end,  { silent = true } },

			-- Höhe: k vergrößert immer (+1), j verkleinert immer (-2)
			{ "j",     function() smart_resize_height(1) end,  { silent = true } },
			{ "k",     function() smart_resize_height(-1) end, { silent = true } },

			-- Zusatzfunktionen (Die Splits 's' und 'v' wurden in den Hint aufgenommen)
			{ "=",     "<C-w>=",                               { silent = true } },

			{ "<Esc>", nil,                                    { exit = true, nowait = true } },
		},
	})

	-- ==============================================================
	-- ====================== DAP ===============================
	-- ==============================================================
	local work = function() vim.wait(100) end

	Hydra({
		name = "DAP Management",
		mode = "n",
		body = "<leader>d",
		config = {
			invoke_on_body = true,
			on_key = work,
			hint = {
				position = "bottom",
				float_opts = {
					border = "rounded",
				},
			},
		},
		hint = [[
		^^    DAP
		^
		_t_: dapui toggle            _c_: continue
		_o_: step out                _i_: step into
		_n_: step over               _bb_: toggle breakpoint
		_u_: frame up 				 _d_: frame down
		_q_: terminate               _e_: eval
		_bl_: logpoint               _bc_: conditional breakpoint
		_bh_: hit breakpoint
		
		]],
		heads = {
			{ "t",  require("dapui").toggle,          { silent = true } },
			{ "c",  require("dap").continue,          { silent = true, exit_before = true } },
			{ "o",  require("dap").step_out,          { silent = true } },
			{ "i",  require("dap").step_into,         { silent = true } },
			{ "n",  require("dap").step_over,         { silent = true } },
			{ "bb", require("dap").toggle_breakpoint, { silent = true } },
			{ "u",  require("dap").up,                { silent = true } },
			{ "d",  require("dap").down,              { silent = true } },
			{ "q",  require("dap").terminate,         { silent = true, exit = true } },
			{ "e",  require("dapui").eval,            { silent = true } },
			{ "bl", function()
				vim.ui.input({ prompt = "Log: " }, function(log)
					require("dap").set_breakpoint(
						nil,
						nil,
						log
					)
				end)
			end,
				{ silent = true, exit_before = true } },

			{ "bc", function()
				vim.ui.input({ prompt = "Condition: " }, function(condition)
					require("dap").set_breakpoint(
						condition,
						nil,
						nil
					)
				end)
			end,
				{ silent = true, exit_before = true } },
			{ "bh", function()
				vim.ui.input({ prompt = "On hit: " }, function(hit)
					require("dap").set_breakpoint(
						nil,
						hit,
						nil
					)
				end)
			end,
				{ silent = true, exit_before = true } }

		}
	})



	-- ==============================================================
	-- ====================== HARPOON ===============================
	-- ==============================================================
	local harpoon = require("harpoon")
	local close_harpoon_menu = false

	Hydra({
		name = "harpoon",
		mode = "n",
		body = "<leader>s",
		config = {
			invoke_on_body = true,
			color = "blue",
			silent = true,

			on_enter = (function()
				close_harpoon_menu = true
				harpoon.ui:toggle_quick_menu(harpoon:list())
			end),

			on_exit = (function() if close_harpoon_menu then harpoon.ui:toggle_quick_menu(harpoon:list()) end end),
			hint = {
				position = "bottom",
				float_opts = {
					border = "rounded",
				},
			},
		},

		hint = [[
  ^ ^  Bookmarks
  ^
  _a_: Add harpoonFile     _s_: open Number:
  _e_: Edit List
  ^
]],

		heads = {
			{ "a", function() harpoon:list():add() end, },

			-- makes it possible to edit the list by leaving the hydra whith open harpoon menu
			-- that is nessecary, as hjkl are used for numblock like shortcuts
			{ "e", function() close_harpoon_menu = false end,               { exit = true } },

			-- function which opens the harpoon lists and an ui.input to open the given bufnr in case
			--  we have more than 9 entries in the list
			{ "s", function() require("config.plugins.harpoon").open() end, { exit_before = true } },
			{ "m", function() harpoon:list():select(1) end,                 { exit_before = true } },
			{ ",", function() harpoon:list():select(2) end,                 { exit_before = true } },
			{ ".", function() harpoon:list():select(3) end,                 { exit_before = true } },
			{ "j", function() harpoon:list():select(4) end,                 { exit_before = true } },
			{ "k", function() harpoon:list():select(5) end,                 { exit_before = true } },
			{ "l", function() harpoon:list():select(6) end,                 { exit_before = true } },
			{ "u", function() harpoon:list():select(7) end,                 { exit_before = true } },
			{ "i", function() harpoon:list():select(8) end,                 { exit_before = true } },
			{ "o", function() harpoon:list():select(9) end,                 { exit_before = true } }


		}
	})

	-- ==============================================================
	-- ====================== Vimtex/Markdown ===============================
	-- ==============================================================

	Hydra({
		name = "Vimtex/Markdown",
		mode = "n",
		body = "<leader>v",
		config = {
			invoke_on_body = true,
			hint = {
				position = "bottom",
				float_opts = {
					border = "rounded",
				},
			},
		},

		hint = [[
  ^ ^  Vimtex/Markdown
  ^
  _c_: VimtexCompile     _r_: VimtexClean
  _l_: VimtexLog         _m_: MarkdownPreview
  _o_: VimtexCompileOutput
  ^
]],

		heads = {
			{ "c", "<cmd>VimtexCompile<cr>",       { exit = true, silent = true } },
			{ "r", "<cmd>VimtexClean<cr>",         { exit = true, silent = true } },
			{ "l", "<cmd>VimtexLog<cr>",           { exit = true, silent = true } },
			{ "o", "<cmd>VimtexCompileOutput<cr>", { exit = true, silent = true } },
			{ "m", "<cmd>MarkdownPreview<cr>",     { exit = true, silent = true } },
		}
	})


	Hydra({
		name = "LSP Navigation",

		hint = [[
 _d_  Definition          _i_  Implementation
 _D_  Declaration         _t_  Type definition
 _r_  References          _h_  Hover

 _c_  Incoming calls      _C_  Outgoing calls

 _s_ Signature help       _q_  Exit
]],

		config = {
			color = "red",
			invoke_on_body = true,
			hint = {
				type = "window",
				position = "bottom",
				float_opts = {
					border = "rounded",
				},
			},
		},

		mode = "n",
		body = "<leader>g",

		heads = {
			{ "d",     vim.lsp.buf.definition,      { exit = true } },
			{ "D",     vim.lsp.buf.declaration,     { exit = true } },
			{ "i",     vim.lsp.buf.implementation,  { exit = true } },
			{ "t",     vim.lsp.buf.type_definition, { exit = true } },
			{ "r",     vim.lsp.buf.references,      { exit = true } },
			{ "h",     vim.lsp.buf.hover,           { exit = true } },
			{ "s",     vim.lsp.buf.signature_help,  { exit = true } },

			{ "c",     vim.lsp.buf.incoming_calls,  { exit = true } },
			{ "C",     vim.lsp.buf.outgoing_calls,  { exit = true } },

			{ "q",     nil,                         { exit = true } },
			{ "<Esc>", nil,                         { exit = true, desc = false } },
		},
	})
end

return M
