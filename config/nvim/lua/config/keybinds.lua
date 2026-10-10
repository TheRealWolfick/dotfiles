local ts = require('telescope.builtin')
local hp_ui = require('harpoon.ui')
local hp_mk = require('harpoon.mark')

-- Telescope shortcuts
vim.keymap.set('n', '<leader>ff', ts.find_files, { desc = 'Telescope find files' })
vim.keymap.set('n', '<leader>fg', ts.live_grep, { desc = 'Telescope live grep' })
vim.keymap.set('n', '<leader>fb', ts.buffers, { desc = 'Telescope buffers' })
vim.keymap.set('n', '<leader>fh', ts.help_tags, { desc = 'Telescope help tags' })
vim.keymap.set('n', '<leader>fq', '<cmd>Telescope harpoon marks<cr>', { desc = 'Telescope open harpoon buffer' })

-- Harpoon Shortcuts
vim.keymap.set('n', '<leader>ha', hp_mk.add_file, { desc = 'Harpoon add file to buffer' })
vim.keymap.set('n', '<leader>hq', hp_ui.toggle_quick_menu, { desc = 'Harpoon toggle quick menu' })
vim.keymap.set('n', '<leader>hn', hp_ui.nav_next, { desc = 'Harpoon go to next file in buffer' })
vim.keymap.set('n', '<leader>hb', hp_ui.nav_prev, { desc = 'Harpoon go to prev file in buffer' })
-- Quick move
vim.keymap.set('n', '<M-1>', function() hp_ui.nav_file(1) end, { desc = 'Harpoon go to 1st file in buffer' })
vim.keymap.set('n', '<M-2>', function() hp_ui.nav_file(2) end, { desc = 'Harpoon go to 2nd file in buffer' })
vim.keymap.set('n', '<M-3>', function() hp_ui.nav_file(3) end, { desc = 'Harpoon go to 3rd file in buffer' })
vim.keymap.set('n', '<M-4>', function() hp_ui.nav_file(4) end, { desc = 'Harpoon go to 4th file in buffer' })
vim.keymap.set('n', '<M-5>', function() hp_ui.nav_file(5) end, { desc = 'Harpoon go to 5th file in buffer' })
vim.keymap.set('n', '<M-6>', function() hp_ui.nav_file(6) end, { desc = 'Harpoon go to 6th file in buffer' })
vim.keymap.set('n', '<M-7>', function() hp_ui.nav_file(7) end, { desc = 'Harpoon go to 7th file in buffer' })
vim.keymap.set('n', '<M-8>', function() hp_ui.nav_file(8) end, { desc = 'Harpoon go to 8th file in buffer' })
vim.keymap.set('n', '<M-9>', function() hp_ui.nav_file(9) end, { desc = 'Harpoon go to 9th file in buffer' })

-- Neo-tree Shortcuts
vim.keymap.set('n', '<leader>nn', '<cmd>Neotree<cr>', { desc = 'Open / Goto Neotree' })
vim.keymap.set('n', '<leader>nc', '<cmd>Neotree close<cr>', { desc = 'Close Neotree' })

-- Lsp_signature
vim.keymap.set({ 'n', 'i' }, '<C-k>', function() require('lsp_signature').toggle_float_win() end, 
{ silent = true, noremap = true, desc = 'toggle signature' })
vim.keymap.set({ 'n' }, '<Leader>k', function() vim.lsp.buf.signature_help() end, 
{ silent = true, noremap = true, desc = 'toggle signature' })

-- Lspconfig
vim.keymap.set("n", "<leader>lh", function() vim.lsp.buf.document_highlight() end, { desc = "LSP: Highlight symbol under cursor" })
vim.keymap.set("n", "<leader>lH", function() vim.lsp.buf.clear_references() end, { desc = "LSP: Clear symbol highlights" })

-- Claude
vim.keymap.set('n', '<leader>cc', '<cmd>ClaudeCode<CR>', { desc = 'Toggle Claude Code' })

-- Other Shortcuts
vim.keymap.set('n', '<leader>e', vim.diagnostic.open_float, { desc = "Show diagnostic" })

vim.keymap.set("n", "]g", vim.diagnostic.goto_next)
vim.keymap.set("n", "[g", vim.diagnostic.goto_prev)

vim.keymap.set({"i", "n"}, "<F2>", vim.lsp.buf.rename, { desc = "Rename variable" })
