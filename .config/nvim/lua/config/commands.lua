-- config
vim.api.nvim_create_user_command("Config", function()
  vim.cmd("edit ~/.config/nvim/lua")
end, {})

-- go: list all method calls on receiver (or its fields) of enclosing func
vim.api.nvim_create_user_command("GoReceiverCalls", function()
  local bufnr = vim.api.nvim_get_current_buf()
  if vim.bo[bufnr].filetype ~= "go" then
    vim.notify("GoReceiverCalls: not a go buffer", vim.log.levels.WARN)
    return
  end

  local parser = vim.treesitter.get_parser(bufnr, "go")
  local tree = parser:parse()[1]
  local root = tree:root()

  local cursor = vim.api.nvim_win_get_cursor(0)
  local row, col = cursor[1] - 1, cursor[2]
  local node = root:named_descendant_for_range(row, col, row, col)

  -- walk up to enclosing method_declaration
  local func = node
  while func and func:type() ~= "method_declaration" do
    func = func:parent()
  end
  if not func then
    vim.notify("GoReceiverCalls: cursor not inside a method (func (recv *T) ...)", vim.log.levels.WARN)
    return
  end

  local recv_list = func:field("receiver")[1]
  if not recv_list then
    vim.notify("GoReceiverCalls: no receiver found", vim.log.levels.WARN)
    return
  end

  local recv_name
  for child in recv_list:iter_children() do
    if child:type() == "parameter_declaration" then
      local name_node = child:field("name")[1]
      if name_node then
        recv_name = vim.treesitter.get_node_text(name_node, bufnr)
      end
    end
  end
  if not recv_name then
    vim.notify("GoReceiverCalls: could not determine receiver name", vim.log.levels.WARN)
    return
  end

  local body = func:field("body")[1]
  if not body then
    vim.notify("GoReceiverCalls: method has no body", vim.log.levels.WARN)
    return
  end

  -- receiver fields whose calls are noise, not real dependencies
  local excluded_fields = { logger = true }

  -- returns true if `node` (a selector_expression's operand) is `recv` or
  -- an arbitrary field-access chain rooted at `recv` (e.g. recv.Field.Sub)
  local function rooted_at_receiver(n)
    if n:type() == "identifier" then
      return vim.treesitter.get_node_text(n, bufnr) == recv_name
    elseif n:type() == "selector_expression" then
      local operand = n:field("operand")[1]
      return operand and rooted_at_receiver(operand)
    end
    return false
  end

  local query = vim.treesitter.query.parse(
    "go",
    [[
      (call_expression
        function: (selector_expression
          operand: (_) @operand) @sel) @call
    ]]
  )

  local results = {}
  for id, n, _ in query:iter_captures(body, bufnr, 0, -1) do
    local name = query.captures[id]
    if name == "operand" and rooted_at_receiver(n) then
      local sel = n:parent()
      local call = sel:parent()
      local text = vim.treesitter.get_node_text(sel, bufnr)
      -- skip calls routed through an excluded receiver field, e.g. i.logger.Info()
      local skip = false
      for segment in text:gmatch("[^.]+") do
        if excluded_fields[segment] then
          skip = true
          break
        end
      end
      if not skip then
        local start_row, start_col = call:start()
        table.insert(results, {
          lnum = start_row + 1,
          col = start_col + 1,
          text = text .. "()",
        })
      end
    end
  end

  if #results == 0 then
    vim.notify("GoReceiverCalls: no calls found on receiver '" .. recv_name .. "'", vim.log.levels.INFO)
    return
  end

  table.sort(results, function(a, b)
    return a.lnum < b.lnum
  end)

  local fzf = require("fzf-lua")
  local path = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(bufnr), ":.")

  local entries = {}
  for _, r in ipairs(results) do
    -- "file:line:col:text" is the format fzf-lua's file actions parse
    table.insert(entries, string.format("%s:%d:%d:%s", path, r.lnum, r.col, r.text))
  end

  fzf.fzf_exec(entries, {
    prompt = "Calls on " .. recv_name .. "> ",
    previewer = "builtin",
    fzf_opts = { ["--delimiter"] = ":", ["--with-nth"] = "4.." },
    actions = {
      ["default"] = fzf.actions.file_edit,
      ["ctrl-q"] = fzf.actions.file_sel_to_qf,
    },
  })
end, {})
