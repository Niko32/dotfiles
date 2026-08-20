local dir = vim.fs.joinpath(vim.fn.stdpath("config"), "lua", "config", "plugins")

for name, type in vim.fs.dir(dir) do
  if type == "file" and name:match("%.lua$") and name ~= "init.lua" then
    require("config.plugins." .. name:gsub("%.lua$", ""))
  end
end
