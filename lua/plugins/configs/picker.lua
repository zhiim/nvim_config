local tab_picker = require('utils.tab_buffers').enabled()
    and require 'utils.tab_buffer_picker'
  or nil

local pickers = { -- Fuzzy Finder (files, lsp, etc)
  telescope = {
    'nvim-telescope/telescope.nvim',
    event = 'VimEnter',
    dependencies = {
      'nvim-lua/plenary.nvim',
      'debugloop/telescope-undo.nvim',
      {
        'nvim-telescope/telescope-fzf-native.nvim',

        -- `build` is used to run some command when the plugin is installed/updated.
        build = 'make',

        cond = function()
          return vim.fn.executable 'make' == 1
        end,
      },
      { 'nvim-telescope/telescope-ui-select.nvim' },
    },
    config = function()
      require('telescope').setup {
        defaults = {
          prompt_prefix = '   ',
          sorting_strategy = 'ascending',
          layout_config = {
            horizontal = {
              prompt_position = 'top',
            },
          },
          mappings = {
            n = { ['q'] = require('telescope.actions').close },
          },
        },
        -- pickers = {}
        extensions = {
          ['ui-select'] = {
            require('telescope.themes').get_dropdown(),
          },
          ['undo'] = {},
        },
      }

      -- Enable Telescope extensions if they are installed
      pcall(require('telescope').load_extension, 'fzf')
      pcall(require('telescope').load_extension, 'ui-select')
      pcall(require('telescope').load_extension, 'undo')

      -- See `:help telescope.builtin`
      local builtin = require 'telescope.builtin'
      vim.keymap.set(
        'n',
        '<leader>sh',
        builtin.help_tags,
        { desc = 'Telescope search help' }
      )
      vim.keymap.set(
        'n',
        '<leader>sk',
        builtin.keymaps,
        { desc = 'Telescope search keymaps' }
      )
      vim.keymap.set(
        'n',
        '<leader>sf',
        builtin.find_files,
        { desc = 'Telescope search files' }
      )
      vim.keymap.set(
        'n',
        '<leader>si',
        builtin.builtin,
        { desc = 'Telescope search telescope builtins items' }
      )
      vim.keymap.set('n', '<leader>s3', function()
        local filename = vim.api.nvim_buf_get_name(0)
        if filename ~= '' then
          builtin.grep_string {
            search = vim.fn.expand '<cword>',
            search_dirs = { filename },
            word_match = '-w',
          }
        end
      end, { desc = 'Telescope search current word in current file' })
      vim.keymap.set(
        'n',
        '<leader>s#',
        builtin.grep_string,
        { desc = 'Telescope search current word in workspace' }
      )
      vim.keymap.set(
        'n',
        '<leader>sg',
        builtin.live_grep,
        { desc = 'Telescope search by grep' }
      )
      vim.keymap.set('n', '<leader>sd', function()
        builtin.diagnostics { bufnr = 0 }
      end, { desc = 'Telescope search workspace diagnostics' })
      vim.keymap.set(
        'n',
        '<leader>sD',
        builtin.diagnostics,
        { desc = 'Telescope search workspace diagnostics' }
      )
      vim.keymap.set(
        'n',
        '<leader>sr',
        builtin.resume,
        { desc = 'Telescope search resume' }
      )
      vim.keymap.set(
        'n',
        '<leader>so',
        builtin.oldfiles,
        { desc = 'Telescope search recent files' }
      )
      vim.keymap.set(
        'n',
        '<leader>sb',
        tab_picker and tab_picker.telescope_buffers
          or '<cmd>Telescope buffers<cr>',
        {
          desc = tab_picker and 'Telescope search current-tab buffers'
            or 'Telescope search existing buffers',
        }
      )
      if tab_picker then
        vim.keymap.set(
          'n',
          '<leader>sB',
          builtin.buffers,
          { desc = 'Telescope search all buffers' }
        )
      end
      vim.keymap.set(
        'n',
        '<leader>su',
        '<cmd>Telescope undo<cr>',
        { desc = 'Telescope search undo history' }
      )
      vim.keymap.set(
        'n',
        '<leader>s\\',
        builtin.highlights,
        { desc = 'Telescope search highlights' }
      )

      vim.keymap.set('n', '<leader>s/', function()
        builtin.current_buffer_fuzzy_find()
      end, { desc = 'Telescope search in current buffer fuzzily' })

      vim.keymap.set(
        'n',
        '<leader>sa',
        tab_picker and tab_picker.telescope_live_grep
          or function()
            builtin.live_grep {
              grep_open_files = true,
              prompt_title = 'Live Grep in Open Files',
            }
          end,
        {
          desc = tab_picker and 'Telescope search in current-tab buffers'
            or 'Telescope search in all buffers fuzzily',
        }
      )

      vim.keymap.set(
        'n',
        '<leader>sm',
        builtin.marks,
        { desc = 'Telescope search marks' }
      )

      vim.keymap.set(
        'n',
        '<leader>s:',
        builtin.commands,
        { desc = 'Telescope search commands' }
      )

      vim.keymap.set(
        'n',
        '<leader>sj',
        builtin.jumplist,
        { desc = 'Telescope search jumps' }
      )

      vim.keymap.set(
        'n',
        '<leader>ss',
        builtin.lsp_document_symbols,
        { desc = 'Telescope search document symbols' }
      )
      vim.keymap.set(
        'n',
        '<leader>sS',
        builtin.lsp_workspace_symbols,
        { desc = 'Telescope search workspace symbols' }
      )

      local language_opts = vim.g.options.plugins.language
      if
        (
          language_opts.components.trouble
          and language_opts.components.basic.enabled
        ) or language_opts.enable_all
      then
        local function open_with_trouble(prompt_bufnr, opts)
          require('trouble.sources.telescope').open(prompt_bufnr, opts)
        end
        local function add_to_trouble(prompt_bufnr, opts)
          require('trouble.sources.telescope').add(prompt_bufnr, opts)
        end

        require('telescope').setup {
          defaults = {
            mappings = {
              i = {
                ['<M-t>'] = open_with_trouble,
                ['<M-a>'] = add_to_trouble,
              },
              n = {
                ['<M-t>'] = open_with_trouble,
                ['<M-a>'] = add_to_trouble,
              },
            },
          },
        }
      end
    end,
  },

  fzf_lua = {
    'ibhagwan/fzf-lua',
    event = 'VimEnter',
    config = function()
      local fzf_lua = require 'fzf-lua'
      local actions = require('fzf-lua').actions

      fzf_lua.setup {
        'default-title',

        fzf_colors = true, -- generate fzf colorscheme from Neovim colorscheme

        winopts = {
          backdrop = 180,
          width = 0.85,
          height = 0.85,
          row = 0.5,
          col = 0.5,
          preview = {
            scrollchars = { '┃', '' },
          },
        },

        keymap = {
          builtin = {
            true, -- inherit defaults
            ['<Esc>'] = 'hide',
            ['<C-f>'] = 'preview-page-down',
            ['<C-b>'] = 'preview-page-up',
          },
        },

        files = {
          actions = {
            ['alt-i'] = { actions.toggle_ignore },
            ['alt-h'] = { actions.toggle_hidden },
          },
        },

        grep = {
          actions = {
            ['alt-i'] = { actions.toggle_ignore },
            ['alt-h'] = { actions.toggle_hidden },
          },
        },
      }

      require('fzf-lua').register_ui_select(function(_, items)
        local min_h, max_h = 0.30, 0.70
        local h = (#items + 4) / vim.o.lines
        if h < min_h then
          h = min_h
        elseif h > max_h then
          h = max_h
        end
        return {
          winopts = { height = h, width = 0.60, row = 0.50 },
        }
      end)

      vim.keymap.set(
        'n',
        '<leader>sh',
        '<cmd>FzfLua help_tags<cr>',
        { desc = 'FzfLua search help' }
      )
      vim.keymap.set(
        'n',
        '<leader>sk',
        '<cmd>FzfLua keymaps<cr>',
        { desc = 'FzfLua search keymaps' }
      )
      vim.keymap.set(
        'n',
        '<leader>sf',
        '<cmd>FzfLua files<cr>',
        { desc = 'FzfLua search files' }
      )
      vim.keymap.set(
        'n',
        '<leader>si',
        '<cmd>FzfLua builtin<cr>',
        { desc = 'FzfLua search fzflua builtin items' }
      )
      vim.keymap.set('n', '<leader>s3', function()
        local filename = vim.api.nvim_buf_get_name(0)
        if filename ~= '' then
          fzf_lua.grep_cword { filename = filename }
        end
      end, { desc = 'FzfLua search current word in current file' })
      vim.keymap.set(
        'n',
        '<leader>s#',
        '<cmd>FzfLua grep_cword<cr>',
        { desc = 'FzfLua search current word in workspace' }
      )
      vim.keymap.set(
        'n',
        '<leader>sg',
        '<cmd>FzfLua live_grep<cr>',
        { desc = 'FzfLua search by grep' }
      )
      vim.keymap.set(
        'n',
        '<leader>sd',
        '<cmd>FzfLua diagnostics_document<cr>',
        { desc = 'FzfLua search document diagnostics' }
      )
      vim.keymap.set(
        'n',
        '<leader>sD',
        '<cmd>FzfLua diagnostics_workspace<cr>',
        { desc = 'FzfLua search workspace diagnostics' }
      )
      vim.keymap.set(
        'n',
        '<leader>sr',
        '<cmd>FzfLua resume<cr>',
        { desc = 'FzfLua search resume' }
      )
      vim.keymap.set(
        'n',
        '<leader>so',
        '<cmd>FzfLua oldfiles<cr>',
        { desc = 'FzfLua search recent files' }
      )
      vim.keymap.set(
        'n',
        '<leader>sb',
        tab_picker and tab_picker.fzf_buffers or '<cmd>FzfLua buffers<cr>',
        {
          desc = tab_picker and 'FzfLua search current-tab buffers'
            or 'FzfLua search existing buffers',
        }
      )
      if tab_picker then
        vim.keymap.set(
          'n',
          '<leader>sB',
          '<cmd>FzfLua buffers<cr>',
          { desc = 'FzfLua search all buffers' }
        )
      end
      vim.keymap.set(
        'n',
        '<leader>s\\',
        '<cmd>FzfLua highlights<cr>',
        { desc = 'FzfLua search highlights' }
      )

      vim.keymap.set(
        'n',
        '<leader>s/',
        '<cmd>FzfLua grep_curbuf<cr>',
        { desc = 'FzfLua search in current buffer fuzzily' }
      )

      vim.keymap.set(
        'n',
        '<leader>sa',
        tab_picker and tab_picker.fzf_lines or '<cmd>FzfLua lines<cr>',
        {
          desc = tab_picker and 'FzfLua search in current-tab buffers'
            or 'FzfLua search in all buffer fuzzily',
        }
      )

      vim.keymap.set(
        'v',
        '<leader>sw',
        '<cmd>FzfLua grep_visual<cr>',
        { desc = 'FzfLua search visual selection' }
      )

      vim.keymap.set(
        'n',
        '<leader>sm',
        '<cmd>FzfLua marks<cr>',
        { desc = 'FzfLua search marks' }
      )

      vim.keymap.set(
        'n',
        '<leader>s:',
        '<cmd>FzfLua commands<cr>',
        { desc = 'FzfLua search commands' }
      )

      vim.keymap.set(
        'n',
        '<leader>sj',
        '<cmd>FzfLua jumps<cr>',
        { desc = 'FzfLua search jumps' }
      )

      vim.keymap.set(
        'n',
        '<leader>ss',
        '<cmd>FzfLua lsp_document_symbols<cr>',
        { desc = 'FzfLua search document symbols' }
      )

      vim.keymap.set(
        'n',
        '<leader>sS',
        '<cmd>FzfLua lsp_workspace_symbols<cr>',
        { desc = 'FzfLua search workspace symbols' }
      )

      vim.keymap.set(
        'n',
        '<leader>sp',
        '<cmd>FzfLua grep_project<cr>',
        { desc = 'FzfLua search project' }
      )

      local language_opts = vim.g.options.plugins.language
      if
        (
          language_opts.components.trouble
          and language_opts.components.basic.enabled
        ) or language_opts.enable_all
      then
        local smart_prefix = vim.fn.has 'win32' == 1
            and 'transform(IF %FZF_SELECT_COUNT% LEQ 0 (echo select-all))'
          or 'transform([ $FZF_SELECT_COUNT -eq 0 ] && echo select-all)'

        local function trouble_action(method)
          return {
            prefix = smart_prefix,
            fn = function(selected, opts)
              return require('trouble.sources.fzf')[method](selected, opts)
            end,
          }
        end
        fzf_lua.config.defaults.actions.files['alt-t'] = trouble_action 'open'
        fzf_lua.config.defaults.actions.files['alt-a'] = trouble_action 'add'
      end
    end,
  },
}

local picker = vim.g.options.picker
return pickers[picker.choices[picker.chosen]]
