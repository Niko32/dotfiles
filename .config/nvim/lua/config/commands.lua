-- config
vim.api.nvim_create_user_command("Config", function()
  vim.cmd("edit ~/.config/nvim/lua")
end, {})
