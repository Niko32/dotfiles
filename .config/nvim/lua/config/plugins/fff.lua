-- Pin root to the dir nvim was opened with.
-- Walk up to git root if available.
local arg0 = vim.fn.argv(0)
local launch_dir = (type(arg0) == "string" and arg0 ~= "" and vim.fn.isdirectory(vim.fn.expand(arg0)) == 1)
	and vim.fn.fnamemodify(vim.fn.expand(arg0), ":p")
	or vim.fn.getcwd()
local git_root = vim.trim(vim.fn.system("git -C " ..
	vim.fn.shellescape(launch_dir) .. " rev-parse --show-toplevel 2>/dev/null"))
vim.g.fff_root = (vim.v.shell_error == 0 and git_root ~= "") and git_root or launch_dir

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
	hl = {
		grep_match = "FFFGrepMatch",
	},
})

vim.api.nvim_set_hl(0, "FFFGrepMatch", { fg = "#ffff00", bold = true })
vim.api.nvim_set_hl(0, "FFFTestFile", { fg = "#7aa2f7", italic = true })
vim.api.nvim_set_hl(0, "FFFMockFile", { fg = "#bb9af7", italic = true })

-- Highlight test/mock files differently in live grep
local path_hl_rules = {
	{
		hl = "FFFTestFile",
		match = function(path)
			return path:match("_test%.%w+$")
				or path:match("%.test%.%w+$")
				or path:match("%.spec%.%w+$")
				or path:match("_spec%.%w+$")
		end,
	},
	{
		hl = "FFFMockFile",
		match = function(path)
			return path:match("[/_%.]mocks?[/_%.]") or path:match("^mocks?[/_%.]")
		end,
	},
}

local function hl_group_for_path(path)
	if not path then return nil end
	for _, rule in ipairs(path_hl_rules) do
		if rule.match(path) then return rule.hl end
	end
	return nil
end

local grep_renderer = require("fff.picker_ui.grep_renderer")
local test_grep_renderer = setmetatable({}, { __index = grep_renderer })

test_grep_renderer.apply_highlights = function(item, ctx, item_idx, buf, ns_id, line_idx, line_content)
	grep_renderer.apply_highlights(item, ctx, item_idx, buf, ns_id, line_idx, line_content)

	local hl_group = hl_group_for_path(item.relative_path)
	if hl_group then
		local row = line_idx - 1
		if item._has_group_header then
			vim.api.nvim_buf_set_extmark(buf, ns_id, row - 1, 0, {
				end_col = 0,
				end_row = row,
				hl_group = hl_group,
				hl_eol = true,
				priority = 50,
			})
		end
		vim.api.nvim_buf_set_extmark(buf, ns_id, row, 0, {
			end_col = 0,
			end_row = row + 1,
			hl_group = hl_group,
			hl_eol = true,
			priority = 50,
		})
	end
end

vim.keymap.set("n", "<leader>fg", function()
	require("fff").live_grep({ cwd = vim.g.fff_root, renderer = test_grep_renderer })
end, { desc = "Live Grep" })

vim.keymap.set("n", "<leader>ff", function()
	require("fff").find_files({ cwd = vim.g.fff_root })
end, { desc = "Find Files" })

return { test_grep_renderer = test_grep_renderer }
