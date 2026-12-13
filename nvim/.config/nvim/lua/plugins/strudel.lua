return {
  "gruvw/strudel.nvim",
  lazy = false, -- register .str/.std filetypes even when opening a file directly
  build = "npm ci",
  config = function()
    local strudel = require("strudel")
    local chromium = vim.fn.exepath("chromium")
    strudel.setup({
      -- Use the system browser when available rather than downloading one.
      browser_exec_path = chromium ~= "" and chromium or nil,
      start_on_launch = false,
      headless = true, -- keep the browser process for audio, but show no window
    })

    -- The plugin runs a Node subprocess. Its Puppeteer dependency is incompatible
    -- with Node 26, so use a dedicated Node 22 for this subprocess only.
    local node_dir = vim.fn.expand("~/.local/share/strudel-node/bin")
    local function launch()
      local node = node_dir .. "/node"
      if vim.fn.executable(node) ~= 1 then
        vim.notify("Strudel needs Node 22 at " .. node, vim.log.levels.ERROR)
        return
      end
      local original_path = vim.env.PATH
      vim.env.PATH = node_dir .. ":" .. original_path
      local ok, err = pcall(strudel.launch)
      vim.env.PATH = original_path
      if not ok then
        vim.notify("Strudel launch failed: " .. err, vim.log.levels.ERROR)
      end
    end
    vim.api.nvim_del_user_command("StrudelLaunch")
    vim.api.nvim_create_user_command("StrudelLaunch", launch, {})

    vim.keymap.set("n", "<leader>sl", launch, { desc = "Strudel launch" })
    vim.keymap.set("n", "<leader>su", strudel.update, { desc = "Strudel play/update" })
    vim.keymap.set("n", "<leader>ss", strudel.stop, { desc = "Strudel stop" })
    vim.keymap.set("n", "<leader>sq", strudel.quit, { desc = "Strudel quit" })
    vim.keymap.set("n", "<leader>sx", strudel.execute, { desc = "Strudel switch buffer and update" })
  end,
}
