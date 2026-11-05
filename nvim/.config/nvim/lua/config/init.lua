-- Indentation: render a tab as 4 columns
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4

-- Line Numbers
vim.opt.number = true
vim.opt.relativenumber = true
vim.g.netrw_bufsettings = 'noma nomod nu rnu nobl nowrap ro' -- Line numbers etc. in netrw
function _G.MyLineNr()                                       -- relative line numbers only near the cursor
	-- wrapped/virtual lines: show nothing in the number column
	if vim.v.virtnum ~= 0 then
		return "     "
	end

	local cursor = vim.api.nvim_win_get_cursor(0)[1]
	local lnum = vim.v.lnum
	local rel = math.abs(lnum - cursor)

	if rel == 0 then
		return string.format("%4d ", lnum)
	elseif rel <= 20 then
		return string.format("%4d ", rel)
	else
		return string.format("%4d ", lnum)
	end
end

vim.opt.statuscolumn = "%s%=%{v:lua.MyLineNr()}"

-- Folding: treesitter-based, all folds open on file load
vim.opt.foldmethod = "expr"
vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.opt.foldlevel = 1
vim.opt.foldlevelstart = 1
vim.opt.foldtext = ""                        -- show first line of fold with its normal syntax colors
vim.api.nvim_create_autocmd("ColorScheme", { -- keep fold line colorful: no grey override
	callback = function()
		vim.api.nvim_set_hl(0, "Folded", { bg = "none" })
	end,
})
vim.api.nvim_set_hl(0, "Folded", { bg = "none" })

-- In the fugitive :Git status buffer, open files directly into a diff view
vim.api.nvim_create_autocmd("FileType", {
	pattern = "fugitive",
	callback = function()
		vim.keymap.set("n", "<CR>", "<Plug>fugitive:<CR>:Gvdiffsplit<CR>",
			{ buffer = true, remap = true, silent = true, desc = "Open file in diff view" })
	end,
})

-- Auto-open the fold under the cursor when moving onto a closed one
vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
	callback = function()
		if vim.fn.foldclosed(vim.fn.line(".")) ~= -1 then
			vim.cmd("normal! zv")
		end
	end,
})
