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

vim.opt.statuscolumn = "%!v:lua.MyLineNr()"
