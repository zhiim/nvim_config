local util_opts = vim.g.options.plugins.util

if vim.g.options.mode.chosen == 2 then
  return {
    {
      'AckslD/nvim-neoclip.lua',
      event = 'BufRead',
      enabled = util_opts.components.neoclip or util_opts.enable_all,
      config = function()
        require('neoclip').setup {
          keys = {
            telescope = {
              i = {
                select = '<cr>',
                paste = '<A-p>',
                paste_behind = '<A-k>',
                replay = '<A-q>', -- replay a macro
                delete = '<A-d>', -- delete an entry
                edit = '<A-e>', -- edit an entry
                custom = {},
              },
            },
            fzf = {
              select = 'default',
              paste = 'alt-p',
              paste_behind = 'alt-k',
            },
          },
        }
        if vim.g.options.picker.chosen == 2 then
          vim.keymap.set(
            'n',
            '<leader>sc',
            '<cmd>Telescope neoclip<CR>',
            { desc = 'Telescope search clipboard' }
          )
        else
          vim.keymap.set('n', '<leader>sc', function()
            require 'neoclip.fzf'()
          end, { desc = 'FzfLua search clipboard' })
        end
      end,
    },

    {
      'LudoPinelli/comment-box.nvim',
      enabled = vim.fn.has 'nvim-0.8' and util_opts.components.comment_box
        or util_opts.enable_all,
      keys = {
        {
          '<leader>cbe',
          function()
            local line_start_pos = vim.fn.line '.'
            local line_end_pos = line_start_pos
            require('comment-box').llline(9, line_start_pos, line_end_pos)
          end,
          mode = 'n',
          desc = 'CommentBox Emphisis Box',
        },
        {
          '<leader>cbt',
          function()
            local line_start_pos = vim.fn.line '.'
            local line_end_pos = line_start_pos
            require('comment-box').llline(15, line_start_pos, line_end_pos)
          end,
          mode = 'n',
          desc = 'CommentBox Title Line',
        },
        {
          '<leader>cbb',
          function()
            local line_start_pos, line_end_pos
            if vim.api.nvim_get_mode().mode:match '[vV]' then
              line_start_pos = vim.fn.line 'v'
              line_end_pos = vim.fn.line '.'
              if line_start_pos > line_end_pos then
                line_start_pos, line_end_pos = line_end_pos, line_start_pos
              end
            else
              line_start_pos = vim.fn.line '.'
              line_end_pos = line_start_pos
            end
            require('comment-box').lcbox(10, line_start_pos, line_end_pos)
          end,
          mode = { 'n', 'v' },
          desc = 'CommentBox Content Box',
        },
        {
          '<leader>cbl',
          function()
            require('comment-box').line(15)
          end,
          mode = 'n',
          desc = 'CommentBox Line',
        },
        {
          '<leader>cbd',
          function()
            local line_start_pos, line_end_pos
            if vim.api.nvim_get_mode().mode:match '[vV]' then
              line_start_pos = vim.fn.line 'v'
              line_end_pos = vim.fn.line '.'
              if line_start_pos > line_end_pos then
                line_start_pos, line_end_pos = line_end_pos, line_start_pos
              end
            else
              line_start_pos = vim.fn.line '.'
              line_end_pos = line_start_pos
            end
            require('comment-box').dbox(line_start_pos, line_end_pos)
          end,
          mode = { 'n', 'v' },
          desc = 'CommentBox Delete',
        },
      },
      config = function()
        require('comment-box').setup {}
      end,
    },

    {
      'folke/flash.nvim',
      event = 'BufRead',
      enabled = vim.fn.has 'nvim-0.8' and util_opts.components.flash
        or util_opts.enable_all,
      opts = {
        search = {
          exclude = {
            'notify',
            'cmp_menu',
            'noice',
            'flash_prompt',
            'blink-cmp-menu',
            function(win)
              -- exclude non-focusable windows
              return not vim.api.nvim_win_get_config(win).focusable
            end,
          },
        },
        modes = {
          search = {
            enabled = false, -- enable this will disort the search result process
          },
        },
      },
      keys = {
        {
          '<C-s>',
          mode = { 'c' },
          function()
            require('flash').toggle()
          end,
          desc = 'Flash Toggle',
        },
        {
          ']f',
          mode = { 'n', 'x', 'o' },
          function()
            require('flash').jump()
          end,
          desc = 'Jump with Flash',
        },
        {
          ']F',
          mode = { 'n', 'o', 'x' },
          function()
            require('flash').treesitter_search()
          end,
          desc = 'Jump with Flash treesitter search',
        },
      },
    },

    {
      'MagicDuck/grug-far.nvim',
      enabled = vim.fn.has 'nvim-0.11' and util_opts.components.grug_far
        or util_opts.enable_all,
      cmd = 'GrugFar',
      opts = {
        keymaps = {
          close = { n = 'q' },
        },
      },
      keys = {
        {
          '<leader>gf',
          function()
            local grug = require 'grug-far'
            local ext = vim.bo.buftype == '' and vim.fn.expand '%:e'
            grug.open {
              transient = true,
              prefills = {
                filesFilter = ext and ext ~= '' and '*.' .. ext or nil,
              },
            }
          end,
          mode = { 'n', 'v' },
          desc = 'GrugFar search and replace',
        },
      },
    },

    {
      'echasnovski/mini.surround',
      event = 'BufRead',
      enabled = util_opts.components.mini_surround or util_opts.enable_all,
      version = false,
      config = function()
        require('mini.surround').setup {}
      end,
    },

    {
      'cbochs/grapple.nvim',
      enabled = vim.fn.has 'nvim-0.5' and util_opts.components.grapple
        or util_opts.enable_all,
      cmd = 'Grapple',
      keys = {
        {
          '<leader>gt',
          function()
            require('grapple').tag()
          end,
          desc = 'Grapple toggle tag',
        },
        {
          '<leader>gT',
          function()
            require('grapple').tag { scope = 'global' }
          end,
          desc = 'Grapple toggle global tag',
        },
        {
          '<leader>gw',
          function()
            require('grapple').open_tags()
          end,
          desc = 'Grapple open tags window',
        },
        {
          '<leader>gW',
          function()
            require('grapple').open_tags { scope = 'global' }
          end,
          desc = 'Grapple open global tags window',
        },
      },
      config = function()
        local default_tag_hook = require('grapple').app().settings.tag_hook
        require('grapple').setup {
          scope = 'git', -- default scope when creating a new tag
          win_opts = {
            border = 'rounded',
          },
          tag_hook = function(window)
            default_tag_hook(window)
            window:map('n', '<C-v>', '|', {
              remap = true,
              desc = 'select the tag under the cursor (vsplit)',
            })
          end,
        }
      end,
    },

    {
      'zhiim/mdd.nvim', -- or your GitHub repo
      enabled = util_opts.components.mdd or util_opts.enable_all,
      keys = {
        {
          '<leader>mp',
          '<cmd>MddPreview<cr>',
          mode = 'n',
          desc = 'Mddog preview',
        },
      },
      cmd = {
        'MddPreview',
        'MddClose',
        'MddToggle',
        'MddSyncToggle',
        'MddRedraw',
      },
      opts = {
        -- All options below are defaults
        mdd_bin = 'mdd',
        python_bin = 'python3',
        split_ratio = 0.5, -- Right preview window width fraction
        sync_scroll = true, -- Sync right preview scroll with left source window
        sync_debounce_ms = 40,
        resize_debounce_ms = 120,
        theme = 'nvim', -- "nvim" (match Neovim colorscheme) | "auto" | "dark" | "light"
        cell_width = 0, -- 0 = auto-detect terminal cell pixel width
        cell_height = 0, -- 0 = auto-detect terminal cell pixel height
        tmux_passthrough = 'auto', -- "auto" | true | false
        winbar = true, -- Show status, scroll %, and sync indicator in preview winbar
        toggle_render_markdown = true, -- Toggle render-markdown.nvim in preview tab and restore on exit
      },
    },

    require 'plugins.configs.util.minimap',
    require 'plugins.configs.util.snacks',
    require 'plugins.configs.util.portal',
    require 'plugins.configs.util.obsidian',
  }
else
  return {}
end
