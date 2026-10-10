return {
  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "MunifTanjim/nui.nvim",
      "nvim-tree/nvim-web-devicons",
      "folke/snacks.nvim",
    },
    lazy = false,
    opts = function(_, opts)
      local function on_move(data)
        Snacks.rename.on_rename_file(data.source, data.destination)
      end
      local function on_rename(data)
        Snacks.rename.on_rename_file(data.source, data.destination)
        Snacks.notifier.notify("File renamed:\n" .. data.destination, "info", { style = "compact" })
      end
      local events = require("neo-tree.events")
      opts.event_handlers = opts.event_handlers or {}
      vim.list_extend(opts.event_handlers, {
        { event = events.FILE_MOVED, handler = on_move },
        { event = events.FILE_RENAMED, handler = on_rename },
      })

      -- Disable end of buffer filler characters
      opts.default_component_configs = opts.default_component_configs or {}
      opts.enable_diagnostics = false
      opts.hide_root_node = true
      opts.retain_hidden_root_indent = false

      -- Add git-related mappings (THIS IS THE FIX)
      opts.window = opts.window or {}
      opts.window.mappings = opts.window.mappings or {}
      opts.window.mappings["ga"] = "git_add_file"
      opts.window.mappings["gu"] = "git_unstage_file"
      opts.window.mappings["gr"] = "git_revert_file"
      opts.window.mappings["gc"] = "git_commit"
      opts.window.mappings["gp"] = "git_push"

      return opts
    end,
    config = function(_, opts)
      require("neo-tree").setup(opts)

      -- Hide ~ in neo-tree windows
      vim.api.nvim_create_autocmd({"FileType", "BufEnter", "BufWinEnter"}, {
        pattern = "neo-tree",
        callback = function()
          vim.opt_local.fillchars = { eob = " " }
        end,
      })

      -- Also handle when neo-tree window is opened
      vim.api.nvim_create_autocmd("FileType", {
        pattern = "neo-tree",
        callback = function()
          vim.schedule(function()
            vim.opt_local.fillchars = { eob = " " }
          end)
        end,
      })
    end,
  }
}
