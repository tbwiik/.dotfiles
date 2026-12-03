return {
  {
    "stevearc/conform.nvim",
    event = "BufWritePre", -- uncomment for format on save
    opts = require "configs.conform",
  },

  -- These are some examples, uncomment them if you want to see them work!
  {
    "neovim/nvim-lspconfig",
    config = function()
      require "configs.lspconfig"
    end,
  },

  {
    "tpope/vim-fugitive",
    lazy = false,
  },

  {
    "christoomey/vim-tmux-navigator",
    lazy = false,
  },

  {
    "nvim-treesitter/nvim-treesitter",
    init = function()
      vim.treesitter.language.register("json", "jsonl")
    end,
    config = function(_, opts)
      local ts = require "nvim-treesitter"
      ts.setup(opts)
      -- main branch ignores `ensure_installed`; install() skips already-installed parsers
      ts.install {
        "bash",
        "css",
        "diff",
        "gitcommit",
        "html",
        "javascript",
        "json",
        "luadoc",
        "python",
        "rust",
        "toml",
        "tsx",
        "typescript",
        "yaml",
      }
    end,
  },

  { import = "nvchad.blink.lazyspec" },
  {
    "nvim-neotest/nvim-nio",
    lazy = true,
  },
  {
    "APZelos/blamer.nvim",
    event = "BufReadPost",
    init = function()
      vim.g.blamer_enabled = true
      vim.g.blamer_template = "<committer> - <committer-time> - <commit-short> - <summary>"
    end,
    config = function()
      vim.cmd "autocmd! blamer BufLeave"
    end,
  },
  {
    "mfussenegger/nvim-dap",
    ft = "python",
  },
  {
    "mfussenegger/nvim-dap-python",
    ft = "python",
    config = function()
      require("dap-python").setup "/Users/tb/Documents/01-Work/Equinor/ert/.venv/bin/python"
      table.insert(require("dap").configurations.python, {
        type = "python",
        request = "launch",
        name = "Pytest: current file",
        module = "pytest",
        args = { "${file}", "-s" },
        console = "integratedTerminal",
        subProcess = false,
        env = {
          PYTHONFROZENMODULES = "off",
          QT_LOGGING_RULES = "*.warning=false",
        },
      })
      table.insert(require("dap").configurations.python, {
        type = "python",
        request = "launch",
        name = "ert gui poly_example",
        program = "/Users/tb/Documents/01-Work/Equinor/ert/.venv/bin/ert",
        args = { "gui", "test-data/ert/poly_example/poly.ert" },
        console = "integratedTerminal",
        subProcess = false,
        cwd = "${workspaceFolder}",
        justMyCode = false,
        env = {
          PYTHONFROZENMODULES = "off",
          QT_LOGGING_RULES = "*.warning=false",
          PATH = "/Users/tb/Documents/01-Work/Equinor/ert/.venv/bin:" .. os.getenv "PATH",
        },
      })
    end,
    dependencies = { "mfussenegger/nvim-dap" },
  },
  {
    "rcarriga/nvim-dap-ui",
    ft = "python",
    dependencies = { "mfussenegger/nvim-dap", "nvim-neotest/nvim-nio" },
    config = function()
      local dap, dapui = require "dap", require "dapui"
      dapui.setup()

      -- auto open/close ui with the debug session
      dap.listeners.after.event_initialized["dapui_config"] = function()
        dapui.open()
      end
      dap.listeners.before.event_terminated["dapui_config"] = function()
        dapui.close()
      end
    end,
  },
  {
    "rust-lang/rust.vim",
    ft = "rust",
  },
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = "markdown",
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
    ---@module 'render-markdown'
    ---@type render.md.UserConfig
    opts = {
      completions = { lsp = { enabled = true } },
    },
  },
  {
    "folke/persistence.nvim",
    event = "BufReadPre",
    opts = { dir = vim.fn.expand(vim.fn.stdpath "state") .. "/sessions/" },
    lazy = false,
    keys = {
      {
        "<leader>qs",
        function()
          require("persistence").load()
        end,
        desc = "Restore Session",
      },
      {
        "<leader>qS",
        function()
          require("persistence").select()
        end,
        desc = "Select Session",
      },
      {
        "<leader>ql",
        function()
          require("persistence").load { last = true }
        end,
        desc = "Restore Last Session",
      },
    },
  },
}
