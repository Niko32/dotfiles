vim.o.completeopt = "menuone,noinsert,noselect"

vim.lsp.enable("lua_ls")
vim.lsp.enable("gopls")

vim.keymap.set("n", "grr", function()
	-- jump directly if there is only one reference
	local params = vim.lsp.util.make_position_params(0, "utf-8")
	params.context = { includeDeclaration = false }
	vim.lsp.buf_request(0, "textDocument/references", params, function(err, result)
		if err or not result or #result == 0 then
			vim.lsp.buf.references({ includeDeclaration = false })
			return
		end
		if #result == 1 then
			vim.lsp.util.show_document(result[1], "utf-8", { reuse_win = true, focus = true })
		else
			vim.fn.setqflist({}, " ", {
				title = "References",
				items = vim.lsp.util.locations_to_items(result, "utf-8"),
			})
			vim.cmd("copen")
		end
	end)
end)

-- Close reference window when pressing enter
vim.api.nvim_create_autocmd("FileType", {
	pattern = "qf",
	callback = function(args)
		vim.keymap.set("n", "<CR>", function()
			local line = vim.fn.line(".")
			vim.cmd("cclose")
			vim.cmd(line .. "cc")
		end, { buffer = args.buf, desc = "Go to reference and close quickfix" })
	end,
})

vim.api.nvim_create_autocmd("LspAttach", {
	callback = function(args)
		local client = vim.lsp.get_client_by_id(args.data.client_id)
		if client and client:supports_method("textDocument/completion") then
			vim.lsp.completion.enable(true, client.id, args.buf, { autotrigger = true })
		end
	end,
})
vim.filetype.add({
	extension = {
		tmpl = "gotmpl",
	},
})

vim.lsp.enable("intelephense")

vim.lsp.enable("vtsls")

vim.lsp.config('rust_analyzer', {
	settings = {
		["rust-analyzer"] = {
			cargo = {
				features = "all", -- from leptos
			},
		},
	}
})
vim.lsp.enable("rust_analyzer")

vim.api.nvim_create_autocmd("BufWritePre", {
	pattern = "*.go",
	callback = function()
		local params = vim.lsp.util.make_range_params(nil, "utf-8")
		params.context = { only = { "source.organizeImports" } }
		local result = vim.lsp.buf_request_sync(0, "textDocument/codeAction", params, 1000)
		for _, res in pairs(result or {}) do
			for _, action in pairs(res.result or {}) do
				if action.edit then
					vim.lsp.util.apply_workspace_edit(action.edit, "utf-8")
				end
			end
		end
	end,
})

vim.api.nvim_create_autocmd("BufWritePre", {
	pattern = { "*.go", "*.lua", "*.php" },
	callback = function()
		vim.lsp.buf.format({ async = false })
	end,
})

local function incoming_call_tree()
	local bufnr = vim.api.nvim_get_current_buf()

	local clients = vim.lsp.get_clients({ bufnr = bufnr })

	local client = nil

	for _, c in ipairs(clients) do
		if c:supports_method("textDocument/prepareCallHierarchy") then
			client = c
			break
		end
	end

	if not client then
		vim.notify("No attached LSP supports call hierarchy", vim.log.levels.ERROR)
		return
	end

	if not client then
		vim.notify("gopls is not attached", vim.log.levels.ERROR)
		return
	end

	local params = vim.lsp.util.make_position_params(0, client.offset_encoding)

	client:request("textDocument/prepareCallHierarchy", params, function(err, items)
		if err or not items or not items[1] then
			vim.notify("No call hierarchy available")
			return
		end

		local lines = {}
		local pending = 0
		local finished = false
		local seen = {}

		local function maybe_render()
			if pending ~= 0 or finished then
				return
			end

			finished = true

			vim.schedule(function()
				vim.cmd("new")

				local out_buf = vim.api.nvim_get_current_buf()
				vim.bo[out_buf].buftype = "nofile"
				vim.bo[out_buf].bufhidden = "wipe"
				vim.bo[out_buf].swapfile = false
				vim.bo[out_buf].modifiable = true

				vim.api.nvim_buf_set_lines(out_buf, 0, -1, false, lines)

				vim.bo[out_buf].modifiable = false
			end)
		end

		local function item_key(item)
			return string.format(
				"%s:%d:%d",
				item.uri,
				item.range.start.line,
				item.range.start.character
			)
		end

		local function walk(item, prefix, branch, depth)
			depth = depth or 0

			local line
			if branch then
				line = prefix .. branch .. item.name
			else
				line = item.name
			end

			table.insert(lines, line)

			if depth >= 10 then
				return
			end

			local key = item_key(item)

			if seen[key] then
				table.insert(lines, prefix .. "    " .. "└── [cycle]")
				return
			end

			seen[key] = true
			pending = pending + 1

			client:request("callHierarchy/incomingCalls", {
				item = item,
			}, function(call_err, calls)
				pending = pending - 1

				if not call_err and calls then
					for i, call in ipairs(calls) do
						local is_last = i == #calls
						local child_branch = is_last and "└── " or "├── "
						local child_prefix = prefix .. (is_last and "    " or "│   ")

						walk(
							call.from,
							child_prefix,
							child_branch,
							depth + 1
						)
					end
				end

				maybe_render()
			end)
		end

		walk(items[1], "", nil, 0)
		maybe_render()
	end)
end
vim.api.nvim_create_user_command("CallTree", incoming_call_tree, {})
vim.keymap.set("n", "<leader>ct", incoming_call_tree, {
	desc = "Incoming call tree",
})
