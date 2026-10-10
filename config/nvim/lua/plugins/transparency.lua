return {
  'xiyaowong/transparent.nvim',
  opts = {
    -- transparent.nvim options go here if needed
  },
  config = function(_, opts)
    require("transparent").setup(opts)

    -- Apply transparency to neo-tree after colorscheme loads
    vim.api.nvim_create_autocmd("ColorScheme", {
      pattern = "*",
      callback = function()
        local highlights = {
          "NeoTreeNormal",
          "NeoTreeNormalNC", 
          "NeoTreeVertSplit",
          "NeoTreeWinSeparator",
          "NeoTreeSignColumn",
          "NeoTreeEndOfBuffer",
        }
        for _, name in ipairs(highlights) do
          vim.api.nvim_set_hl(0, name, { bg = "none", ctermbg = "none" })
        end
      end,
    })

    -- Apply immediately
    local highlights = {
      "NeoTreeNormal",
      "NeoTreeNormalNC",
      "NeoTreeVertSplit", 
      "NeoTreeWinSeparator",
      "NeoTreeSignColumn",
      "NeoTreeEndOfBuffer",
    }
    for _, name in ipairs(highlights) do
      vim.api.nvim_set_hl(0, name, { bg = "none", ctermbg = "none" })
    end
  end,
}
