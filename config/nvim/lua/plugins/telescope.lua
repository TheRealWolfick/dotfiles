return {
    'nvim-telescope/telescope.nvim', version = '*',
    dependencies = {
        'nvim-lua/plenary.nvim',
        'ThePrimeagen/harpoon',
    },
    config = function()
        local ts = require('telescope')
        ts.setup({
            defaults = {
                vimgrep_arguments = {
                    "rg",
                    "--color=never",
                    "--no-heading",
                    "--with-filename",
                    "--line-number",
                    "--column",
                    "--smart-case",
                    "--glob",
                    "!./node_modules/*",
                }
            }
        })
        ts.load_extension('harpoon')
    end
}
