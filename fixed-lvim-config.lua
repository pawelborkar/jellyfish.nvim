-- Temporary compatibility fix for old nvim-tree.lua on Neovim 0.12+.
-- Remove this after updating nvim-tree.lua.
if vim.diagnostic and vim.diagnostic.is_enabled and not vim.diagnostic.is_disabled then
  vim.diagnostic.is_disabled = function(namespace, bufnr)
    local filter = {}

    if namespace ~= nil then
      filter.ns_id = namespace
    end

    if bufnr ~= nil then
      filter.bufnr = bufnr
    end

    return not vim.diagnostic.is_enabled(filter)
  end
end

-- =====================================================
-- UI and Visual Settings
-- =====================================================

lvim.colorscheme = "jellyfish"
lvim.transparent_window = true

lvim.builtin.telescope.pickers.live_grep = {
  layout_strategy = "horizontal",
  layout_config = {
    width = 0.95,
    preview_width = 0.65,
  },
}
lvim.builtin.telescope.theme = nil

-- =====================================================
-- Editor Behavior
-- =====================================================

vim.opt.relativenumber = true
vim.opt.clipboard = "unnamedplus"

lvim.format_on_save = {
  enabled = true,
  pattern = {
    "*.py",
    "*.js",
    "*.jsx",
    "*.ts",
    "*.tsx",
    "*.go",
    "*.rs",
    "*.svelte",
    "*.toml",
    "*.json",
  },
  timeout = 1000,
}

lvim.builtin.indentlines.active = false

-- =====================================================
-- Keybindings
-- =====================================================

lvim.keys.insert_mode["ij"] = "<Esc>"
lvim.keys.normal_mode["nn"] = "<Esc>"

lvim.keys.normal_mode["<S-Tab>"] = "<CMD>bnext<CR>"
lvim.keys.normal_mode["<leader>a"] = "<CMD>Telescope live_grep<CR>"
lvim.keys.normal_mode["<leader><leader>"] = "<CMD>Telescope live_grep<CR>"
lvim.keys.normal_mode["<leader>n"] = "<CMD>bnext<CR>"
lvim.keys.normal_mode["<leader>y"] = "<CMD>normal! ggVG\"+y<CR>"
lvim.keys.normal_mode["<S-R>"] = "<CMD>FlutterReload<CR>"
lvim.keys.normal_mode["p"] = "\"+p"
lvim.keys.normal_mode["|"] = "<CMD>vsplit<CR>"
lvim.keys.normal_mode["<leader>\\"] = "<CMD>vsplit<CR>"
lvim.keys.normal_mode["-"] = "<CMD>split<CR>"

vim.api.nvim_set_keymap("n", "<M-q>", "<CMD>qa!<CR>", { noremap = true })
vim.api.nvim_set_keymap("i", "<M-q>", "<Esc>:qa!<CR>", { noremap = true })
vim.api.nvim_set_keymap("n", "<C-q>", "<CMD>qa!<CR>", { noremap = true })
vim.api.nvim_set_keymap("i", "<C-q>", "<Esc>:qa!<CR>", { noremap = true })

-- =====================================================
-- Which-key
-- =====================================================

lvim.builtin.which_key.setup.plugins.presets.z = true

lvim.builtin.which_key.mappings["t"] = {
  name = "+Terminal",
  f = { "<cmd>ToggleTerm<cr>", "Floating terminal" },
  v = { "<cmd>2ToggleTerm size=30 direction=vertical<cr>", "Split vertical" },
  h = { "<cmd>2ToggleTerm size=30 direction=horizontal<cr>", "Split horizontal" },
}

-- =====================================================
-- Telescope
-- =====================================================

local telescope = require("telescope")
local actions = require("telescope.actions")
local action_state = require("telescope.actions.state")

telescope.setup({
  defaults = {
    mappings = {
      i = {
        ["<C-i>"] = function(prompt_bufnr)
          local entry = action_state.get_selected_entry()
          actions.close(prompt_bufnr)
          vim.cmd("split | terminal viu " .. entry.path)
        end,
      },
    },
  },
})

-- =====================================================
-- Treesitter
-- =====================================================

lvim.builtin.treesitter.ensure_installed = {
  "python",
  "javascript",
  "typescript",
  "go",
  "gomod",
  "gowork",
  "gosum",
}

-- =====================================================
-- Diagnostics
-- =====================================================

vim.diagnostic.config({
  virtual_text = {
    spacing = 2,
    prefix = "●",
    format = function(diagnostic)
      local message = diagnostic.message
      if #message > 80 then
        return message:sub(1, 77) .. "..."
      end
      return message
    end,
  },
  float = {
    border = "rounded",
    wrap = true,
    source = "always",
  },
})

-- =====================================================
-- LSP
-- =====================================================

lvim.lsp.installer.setup.ensure_installed = {
  "pyright",
  "gopls",
}

local function get_python_path(workspace)
  local util = require("lspconfig/util")

  if vim.env.VIRTUAL_ENV then
    return util.path.join(vim.env.VIRTUAL_ENV, "bin", "python")
  end

  local venv_names = { ".venv", "venv", "env" }
  for _, name in ipairs(venv_names) do
    local path = util.path.join(workspace, name, "bin", "python")
    if vim.fn.executable(path) == 1 then
      return path
    end
  end

  return vim.fn.exepath("python3") or vim.fn.exepath("python") or "python"
end

lvim.lsp.automatic_configuration.skipped_servers = vim.tbl_filter(function(server)
  return server ~= "pyright"
end, lvim.lsp.automatic_configuration.skipped_servers)

require("lvim.lsp.manager").setup("pyright", {
  on_init = function(client)
    local root = client.config.root_dir
    client.config.settings.python.pythonPath = get_python_path(root)
  end,
  settings = {
    python = {
      analysis = {
        autoSearchPaths = true,
        useLibraryCodeForTypes = true,
        diagnosticMode = "workspace",
      },
    },
  },
})

-- =====================================================
-- Formatters, Linters, and Code Actions
-- =====================================================

local formatters = require("lvim.lsp.null-ls.formatters")
formatters.setup({
  { name = "ruff" },
  { name = "goimports" },
  {
    name = "prettier",
    args = { "--line-width", "80" },
    filetypes = {
      "javascript",
      "jsx",
      "javascriptreact",
      "typescript",
      "tsx",
      "typescriptreact",
      "svelte",
      "json",
      "html",
    },
  },
})

local linters = require("lvim.lsp.null-ls.linters")
linters.setup({
  { name = "ruff" },
})

local code_actions = require("lvim.lsp.null-ls.code_actions")
code_actions.setup({
  { name = "proselint" },
})

-- =====================================================
-- Plugins
-- =====================================================

lvim.plugins = {
  {
    "RRethy/vim-illuminate",
    config = function()
      require("illuminate").configure({
        providers = {
          "lsp",
          "regex",
        },
      })
    end,
  },

  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
  },

  {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = {
      modes = {
        search = {
          enabled = true,
        },
      },
    },
    keys = {
      {
        "s",
        mode = { "n", "x", "o" },
        function()
          require("flash").jump()
        end,
        desc = "Flash Jump",
      },
      {
        "S",
        mode = { "n", "x", "o" },
        function()
          require("flash").treesitter()
        end,
        desc = "Flash Treesitter",
      },
    },
  },

  {
    "pawelborkar/jellyfish.nvim",
    lazy = false,
    priority = 1000,
  },

  { "pocco81/auto-save.nvim" },
  { "mfussenegger/nvim-dap" },

  {
    "lukas-reineke/indent-blankline.nvim",
    main = "ibl",
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      require("ibl").setup({
        indent = {
          char = "│",
          tab_char = "│",
        },
        scope = {
          enabled = true,
          show_start = false,
          show_end = false,
        },
        exclude = {
          filetypes = {
            "help",
            "alpha",
            "dashboard",
            "neo-tree",
            "Trouble",
            "lazy",
            "mason",
            "notify",
            "toggleterm",
            "lazyterm",
          },
        },
      })
    end,
  },
}
