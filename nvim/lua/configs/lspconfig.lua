require("nvchad.configs.lspconfig").defaults()

-- Use the project's .venv interpreter when present
vim.lsp.config("pyright", {
  before_init = function(_, config)
    local py = (config.root_dir or vim.fn.getcwd()) .. "/.venv/bin/python"
    if vim.uv.fs_stat(py) then
      config.settings = config.settings or {}
      config.settings.python = vim.tbl_deep_extend("force", config.settings.python or {}, { pythonPath = py })
    end
  end,
})

local servers = { "html", "cssls", "tsc", "pyright", "marksman", "yamlls"}
vim.lsp.enable(servers)

-- read :h vim.lsp.config for changing options of lsp servers 
