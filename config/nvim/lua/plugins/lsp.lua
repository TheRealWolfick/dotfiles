return {
  "https://github.com/neovim/nvim-lspconfig",
  events = {"BuffReadPre", "BuffNewFile"},
  dependencies = {"mason-org/mason.nvim"},
  ft = { "lua", "python", "cpp", "go", "gowork", "gotmpl" },
  config = function() 
    vim.lsp.config("pyright", {})
    vim.lsp.enable("pyright")
    vim.lsp.enable("ts_ls")
    vim.lsp.enable("lua_ls")
    vim.lsp.enable("gopls")

    vim.lsp.config("yamlls", {
      settings = {
        yaml = {
          schemas = {
            ["file:///mnt/Obsidian/Wolfick/asset-data-api/config/schemas/datamodel.json"] = {
              "config/default/*yaml",
              "config/base-models/*.yaml",
              "config/base-models/*.yml",
            },
            ["file:///home/wolfick/Git/blockchain-dark-forest-mev/schema/config.schema.json"] = {
              "config.yaml",
            },
          },
          validate = true,
          completion = true,
          hover = true,
        }
      }
    })
    vim.lsp.enable("yamlls")
    -- Disable automatic document highlighting on cursor hover
    --vim.api.nvim_create_autocmd("LspAttach", {
    -- callback = function(args)
    --    local client = vim.lsp.get_client_by_id(args.data.client_id)
    --   if client then
    --      client.server_capabilities.documentHighlightProvider = false
    --   end
    --  end,
    --})
  end
}
