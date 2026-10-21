local dap = require("dap")

vim.opt.signcolumn = "yes"

vim.fn.sign_define("DapBreakpoint", {
	text = "●",
	texthl = "DiagnosticSignError",
})
vim.fn.sign_define("DapBreakpointCondition", {
	text = "◆",
	texthl = "DiagnosticSignWarn",
})
vim.fn.sign_define("DapStopped", {
	text = "▶",
	texthl = "DiagnosticSignInfo",
	linehl = "Visual",
})

dap.adapters.go = {
	type = "server",
	host = "127.0.0.1",
	port = 5557,
}

dap.configurations.go = {
	{
		type = "go",
		name = "Debug combined",
		request = "attach",
		mode = "remote",
		host = "127.0.0.1",
		port = 5557,
	},
}

dap.adapters.php = {
	type = "executable",
	command = "xdebug.sh",
}

-- Swift debugging via lldb-dap (ships with the Swift/LLVM toolchain)
dap.adapters.lldb = {
	type = "executable",
	command = "lldb-dap",
	name = "lldb",
}

dap.configurations.swift = {
	{
		name = "Launch",
		type = "lldb",
		request = "launch",
		program = function()
			-- default to the first debug build product
			local cwd = vim.fn.getcwd()
			local default = cwd .. "/.build/debug/"
			return vim.fn.input("Path to executable: ", default, "file")
		end,
		cwd = "${workspaceFolder}",
		stopOnEntry = false,
		args = {},
	},
}

vim.keymap.set("n", "<F5>", dap.continue)
vim.keymap.set("n", "<F10>", dap.step_over)
vim.keymap.set("n", "<F11>", dap.step_into)
vim.keymap.set("n", "<F12>", dap.step_out)
vim.keymap.set("n", "<leader>b", dap.toggle_breakpoint)
vim.keymap.set("n", "<leader>dr", dap.repl.open)
vim.keymap.set("n", "<leader>dd", dap.disconnect, { desc = "Disconnect debugger" })
vim.keymap.set("n", "<leader>n", function()
	require("dap").set_breakpoint(vim.fn.input("Breakpoint condition: "))
end, { desc = "Conditional breakpoint" })
