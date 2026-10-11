return {
	-- {
	-- 	"folke/tokyonight.nvim",
	-- 	lazy = false,
	-- 	priority = 1000,
	-- 	opts = {},
	-- },
	{
		-- 'sainnhe/edge',
		'sainnhe/everforest',
		lazy = false,
		priority = 1000,
		config = function()
			-- Optionally configure and load the colorscheme
			-- directly inside the plugin declaration.
			vim.g.edge_enable_italic = true
			vim.everforest_enable_italic = true
			vim.cmd.colorscheme('everforest')
			vim.g.edge_style = "aura-dim"
		end
	},
	-- { "ellisonleao/gruvbox.nvim", priority = 1000, config = true },
}
