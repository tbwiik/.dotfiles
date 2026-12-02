require("nvchad.configs.lspconfig").defaults()

-- Use the nearest .venv interpreter, searching upward from the root (monorepo subpackages)
vim.lsp.config("pyright", {
  before_init = function(_, config)
    local venv_root = vim.fs.root(config.root_dir or vim.fn.getcwd(), ".venv")
    local py = venv_root and (venv_root .. "/.venv/bin/python")
    if py and vim.uv.fs_stat(py) then
      config.settings = config.settings or {}
      config.settings.python = vim.tbl_deep_extend("force", config.settings.python or {}, { pythonPath = py })
    end
  end,
})

local servers = { "html", "cssls", "tsc", "pyright", "marksman", "yamlls", "rust_analyzer" }
vim.lsp.enable(servers)

-- read :h vim.lsp.config for changing options of lsp servers 
