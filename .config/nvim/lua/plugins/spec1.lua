return {
	-- { "kylechui/nvim-surround" },
	{
		"https://codeberg.org/andyg/leap.nvim",
		commit = "a5e9dfb",
		lazy = false,
	},
	{ "christoomey/vim-tmux-navigator" },
	{
		'nvim-lualine/lualine.nvim',
		dependencies = { 'nvim-tree/nvim-web-devicons' }
	},
	{
		'nvim-treesitter/nvim-treesitter',
		lazy = false,
		build = ':TSUpdate',
		config = function()
			require('nvim-treesitter').install({ 'proto' })
		end,
	},
	{
		'nvim-treesitter/nvim-treesitter-context',
		dependencies = { 'nvim-treesitter/nvim-treesitter' },
		-- eager: fzf-lua's preview only renders context if this module is
		-- already loaded (previewer/builtin.lua checks package.loaded)
		lazy = false,
		opts = {
			max_lines = 3,
		},
	},
	{
		'nvim-treesitter/nvim-treesitter-textobjects',
		branch = 'main',
		dependencies = { 'nvim-treesitter/nvim-treesitter' },
		event = 'VeryLazy',
		config = function()
			require('nvim-treesitter-textobjects').setup({
				select = {
					lookahead = true,
				},
			})

			local select = require('nvim-treesitter-textobjects.select').select_textobject
			local move = require('nvim-treesitter-textobjects.move')

			vim.keymap.set({ 'x', 'o' }, 'af', function() select('@function.outer', 'textobjects') end)
			vim.keymap.set({ 'x', 'o' }, 'if', function() select('@function.inner', 'textobjects') end)
			vim.keymap.set({ 'x', 'o' }, 'ac', function() select('@class.outer', 'textobjects') end)
			vim.keymap.set({ 'x', 'o' }, 'ic', function() select('@class.inner', 'textobjects') end)

			vim.keymap.set({ 'n', 'x', 'o' }, ']m', function() move.goto_next_start('@function.outer', 'textobjects') end)
			vim.keymap.set({ 'n', 'x', 'o' }, '[m',
				function() move.goto_previous_start('@function.outer', 'textobjects') end)
		end,
	},
	{ "tpope/vim-fugitive" },
	{ "lewis6991/gitsigns.nvim" },
	{ "mason-org/mason.nvim",          opts = {} },
	{ "neovim/nvim-lspconfig" },
	{ "simrat39/rust-tools.nvim" },
	{
		'dmtrKovalenko/fff.nvim',
		build = function()
			-- downloads a prebuilt binary or falls back to cargo build
			require("fff.download").download_or_build_binary()
		end,
		-- for nixos:
		-- build = "nix run .#release",
		lazy = false, -- the plugin lazy-initialises itself
		keys = {
			{
				"fz",
				function()
					require('config.plugins.fff') -- installs test/mock grep filter
					require('fff').live_grep({
						cwd = vim.g.fff_root,
						grep = { modes = { 'fuzzy', 'plain' } },
					})
				end,
				desc = 'Live fffuzy grep',
			},
			{
				"fw",
				function()
					require('config.plugins.fff') -- installs test/mock grep filter
					require('fff').live_grep_under_cursor({
						cwd = vim.g.fff_root,
					})
				end,
				mode = { 'n', 'x' },
				desc = 'Search current word / selection',
			},
		},
	},
	{
		"mfussenegger/nvim-dap",
		config = function() require("dap-view").setup({ auto_toggle = true }) end,
		dependencies = { "igorlfs/nvim-dap-view" },
	},
	{
		"NeogitOrg/neogit",
		lazy = true,
		dependencies = {
			-- Only one of these is needed.
			"sindrets/diffview.nvim", -- optional
			"esmuellert/codediff.nvim", -- optional

			-- For a custom log pager
			"m00qek/baleia.nvim", -- optional

			-- Only one of these is needed.
			"nvim-telescope/telescope.nvim", -- optional
			"ibhagwan/fzf-lua",     -- optional
			"nvim-mini/mini.pick",  -- optional
			"folke/snacks.nvim",    -- optional
		},
		cmd = "Neogit",
		keys = {
			{ "<leader>gg", "<cmd>Neogit<cr>", desc = "Show Neogit UI" }
		}
	},
	{
		"Tronikelis/conflict-marker.nvim",
		lazy = false,
		opts = {
			highlights = true,
			on_attach = function() end,
			markers = {
				start = "^<<<<<<<",
				ending = "^>>>>>>>",
				mid = "^=======$",
				base = "^|||||||",
			},
		}
	},
	{
		"esmuellert/codediff.nvim",
		cmd = "CodeDiff",
	},
	{
		"ibhagwan/fzf-lua",
		lazy = false,
		opts = {
			winopts = {
				width = 0.95,
				height = 0.9,
				preview = { horizontal = "right:55%" },
			},
			-- shorten leading dirs (trim on the left), keep filename intact
			defaults = { path_shorten = 4 },
			previewers = {
				builtin = {
					treesitter = {
						enabled = true,
						-- same sticky header as in-buffer treesitter-context
						context = { max_lines = 3, trim_scope = "outer", multiline_threshold = 1 },
					},
				},
			},
		},
	},

	{
		"L3MON4D3/LuaSnip",
		version = "v2.*",
		build = "make install_jsregexp",
		event = "InsertEnter",
		config = function()
			local luasnip = require("luasnip")
			require("luasnip.loaders.from_vscode").lazy_load({
				paths = { vim.fn.stdpath("config") .. "/snippets" },
			})

			-- <Tab> expands the trigger word / jumps to the next tabstop
			vim.keymap.set({ "i", "s" }, "<Tab>", function()
				if luasnip.expand_or_jumpable() then
					luasnip.expand_or_jump()
				else
					vim.api.nvim_feedkeys(vim.keycode("<Tab>"), "n", false)
				end
			end, { desc = "Snippet expand or jump" })
			vim.keymap.set({ "i", "s" }, "<S-Tab>", function()
				if luasnip.jumpable(-1) then luasnip.jump(-1) end
			end, { desc = "Snippet jump back" })
		end,
	},
	-- {
	-- 	"kndndrj/nvim-dbee",
	-- 	dependencies = {
	-- 		"MunifTanjim/nui.nvim",
	-- 	},
	-- 	build = function()
	-- 		-- Install tries to automatically detect the install method.
	-- 		-- if it fails, try calling it with one of these parameters:
	-- 		--    "curl", "wget", "bitsadmin", "go"
	-- 		require("dbee").install()
	-- 	end,
	-- 	config = function()
	-- 		require("dbee").setup( --[[optional config]])
	-- 	end,
	-- },
	-- {
	-- 	'calvinludwig/mago.nvim',
	-- 	ft = 'php', -- Load only for PHP files
	-- 	opts = {
	-- 		logging = {
	-- 			notify = true,
	-- 			write_to_log = false,
	-- 			min_level = 'INFO',
	-- 			log_file = nil,
	-- 		},
	-- 	},
	-- },
	{
		"kndndrj/nvim-dbee",
		dependencies = {
			"MunifTanjim/nui.nvim",
		},
		build = function()
			-- Install tries to automatically detect the install method.
			-- if it fails, try calling it with one of these parameters:
			--    "curl", "wget", "bitsadmin", "go"
			require("dbee").install()
		end,
		config = function()
			require("dbee").setup( --[[optional config]])
		end,
	},
	{
		"aserowy/tmux.nvim",
		config = function() require("tmux").setup() end
	}
}
