vim.g.mapleader = " "

vim.keymap.set("n", "<leader>t", function()
	vim.cmd("!tree -L 2")
end, { desc = "Tree (depth 2)" })

-- half-page scroll, keeping cursor centered
vim.keymap.set({ "n", "v" }, "<C-d>", "<C-d>zz", { desc = "Scroll down half page (centered)" })
vim.keymap.set({ "n", "v" }, "<C-u>", "<C-u>zz", { desc = "Scroll up half page (centered)" })

vim.keymap.set("n", "<C-Left>", "<C-o>", { desc = "Jump back" })
vim.keymap.set("n", "<C-Right>", "<C-i>", { desc = "Jump forward" })

-- LSP
vim.keymap.set("n", "gd", vim.lsp.buf.definition, { desc = "Go to definition" })
vim.keymap.set("n", "grr", function()
	require("fzf-lua").lsp_references({ jump1 = true, includeDeclaration = false })
end, { desc = "LSP references (fzf-lua)" })
vim.keymap.set("n", "gri", function()
	require("fzf-lua").lsp_implementations({ jump1 = true })
end, { desc = "LSP implementations (fzf-lua)" })
vim.keymap.set("n", "<leader>k", vim.diagnostic.open_float)

-- copy current buffer path with cursor line
vim.keymap.set("n", "<leader>cp", function()
	local path = vim.fn.expand("%:p") .. ":" .. vim.fn.line(".")
	vim.fn.setreg("+", path)
	print("Copied: " .. path)
end, { desc = "Copy file path with line" })

-- go: calls on enclosing method's receiver
vim.keymap.set("n", "<leader>rc", "<cmd>GoReceiverCalls<CR>", { desc = "Go receiver calls" })

-- Yank to system clipboard
vim.keymap.set({ "n", "v" }, "<leader>y", '"+y', { desc = "Yank to system clipboard" })

-- Clear search highlighting on Esc
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")

-- Window navigation
--vim.keymap.set("n", "<C-h>", "<C-w>h", { desc = "Window left" })
--vim.keymap.set("n", "<C-j>", "<C-w>j", { desc = "Window down" })
--vim.keymap.set("n", "<C-k>", "<C-w>k", { desc = "Window up" })
--vim.keymap.set("n", "<C-l>", "<C-w>l", { desc = "Window right" })

-- go to function references from inside function body, without moving cursor
vim.keymap.set("n", "<leader>fr", function()
	local win = vim.api.nvim_get_current_win()
	local saved_cursor = vim.api.nvim_win_get_cursor(win)

	local node = vim.treesitter.get_node()
	while node do
		local type = node:type()
		if type:match("function") or type:match("method") then
			-- find name node inside function/method node
			for child in node:iter_children() do
				if child:type() == "identifier" or child:type() == "name" or child:type() == "property_identifier" then
					local row, col = child:start()
					vim.api.nvim_win_set_cursor(win, { row + 1, col })
					break
				end
			end
			break
		end
		node = node:parent()
	end

	require("fzf-lua").lsp_references()

	vim.api.nvim_win_set_cursor(win, saved_cursor)
end)
