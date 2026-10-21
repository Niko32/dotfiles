-- Pin root to the dir nvim was opened with.
local arg0 = vim.fn.argv(0)
local launch_dir = (type(arg0) == "string" and arg0 ~= "" and vim.fn.isdirectory(vim.fn.expand(arg0)) == 1)
	and vim.fn.fnamemodify(vim.fn.expand(arg0), ":p")
	or vim.fn.getcwd()
vim.g.fff_root = launch_dir

require("fff").setup({
	base_path = vim.g.fff_root,
	debug = {
		enabled = true,
		show_scores = true,
	},
	layout = {
		width = 0.95,
		preview_size = 0.40,
		height = 0.90,
	},
	preview = {
		wrap_lines = true,
	},
	hl = {
		grep_match = "FFFGrepMatch",
	},
})

vim.api.nvim_set_hl(0, "FFFGrepMatch", { fg = "#ffff00", bold = true })

-- Drop test/mock files from live grep results entirely.
local function is_excluded(path)
	if not path then return false end
	return path:match("_test%.%w+$") ~= nil
		or path:match("%.test%.%w+$") ~= nil
		or path:match("%.spec%.%w+$") ~= nil
		or path:match("_spec%.%w+$") ~= nil
		or path:match("[/_%.]mocks?[/_%.]") ~= nil
		or path:match("^mocks?[/_%.]") ~= nil
end

-- Center the matching line in the preview instead of placing it at the top.
local fff_preview = require("fff.file_picker.preview")
if not fff_preview._centered_scroll then
	fff_preview.scroll_to_line = function(line)
		local S = fff_preview.state
		if not S.winid or not vim.api.nvim_win_is_valid(S.winid) then return end
		if not S.bufnr or not vim.api.nvim_buf_is_valid(S.bufnr) then return end

		local win_height = vim.api.nvim_win_get_height(S.winid)
		local buffer_lines = vim.api.nvim_buf_line_count(S.bufnr)
		local target_line = math.max(1, math.min(line, buffer_lines))

		local half_screen = math.floor(win_height / 2)
		S.scroll_offset = math.max(0, target_line - half_screen)
		pcall(vim.api.nvim_win_call, S.winid, function()
			vim.api.nvim_win_set_cursor(S.winid, { target_line, 0 })
			vim.cmd("normal! zz")
		end)
	end
	fff_preview._centered_scroll = true
end

local grep_renderer = require("fff.picker_ui.grep_renderer")

if not grep_renderer._filtered_search then
	local orig_search = grep_renderer.search
	grep_renderer.search = function(...)
		local result = orig_search(...)
		if type(result) == "table" and type(result.items) == "table" then
			local kept = {}
			for _, item in ipairs(result.items) do
				if not is_excluded(item.relative_path) then table.insert(kept, item) end
			end
			local dropped = #result.items - #kept
			result.items = kept
			if dropped > 0 and type(result.total_matched) == "number" then
				result.total_matched = math.max(0, result.total_matched - dropped)
			end
		end
		return result
	end
	grep_renderer._filtered_search = true
end

vim.keymap.set("n", "<leader>fg", function()
	require("fff").live_grep({ cwd = vim.g.fff_root })
end, { desc = "Live Grep" })

vim.keymap.set("n", "<leader>ff", function()
	require("fff").find_files({ cwd = vim.g.fff_root })
end, { desc = "Find Files" })
