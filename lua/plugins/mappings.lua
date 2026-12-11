local builtin = require "telescope.builtin"
return {
  {
    "AstroNvim/astrocore",
    ---@type AstroCoreOpts
    opts = {
      options = {
        opt = {
          equalalways = false,
          splitright = true,
        },
      },
      mappings = {
        -- first key is the mode
        n = {
          -- second key is the lefthand side of the map
          -- mappings seen under group name "Buffer"
          -- ["<Leader>bn"] = { "<cmd>tabnew<cr>", desc = "New tab" },
          -- ["<Leader>bn"] = { "<cmd>tabnew<cr>", desc = "New tab" },
          ["<Leader>1to"] = { "<Cmd>ToggleTerm 1<CR>", desc = "TerminalToggle1" },
          ["<Leader>2to"] = { "<Cmd>ToggleTerm 2<CR>", desc = "TerminalToggle2" },
          ["<Leader>bc"] = { "<Cmd>BufferClose<CR>", desc = "BufferClose" },
          ["<Leader>sv"] = { "<C-w>v", desc = "vertical" },
          ["<Leader>sh"] = { "<C-w>s", desc = "horizon" },
          ["<Leader>eh"] = { "<C-w>h", desc = "move h" },
          ["<Leader>ej"] = { "<C-w>j", desc = "move j" },
          ["<Leader>ek"] = { "<C-w>k", desc = "move k" },
          ["<Leader>el"] = { "<C-w>l", desc = "move l" },
          ["<Leader>tt"] = { "<Cmd>NvimTreeToggle<CR>", desc = "Toggle Explorer" },
          ["<Leader>tf"] = { "<Cmd>ToggleTerm<CR>", desc = "Toggle Term" },
          -- ["<Leader>tt"] = { "<Cmd>Neotree toggle<CR>", desc = "Toggle Explorer" },
          -- ["<Leader>ft"] = { "<Cmd>ToggleTerm direction=float<CR>", desc = "ToggleTerm float" },
          ["<Leader>fc"] = {
            function() builtin.colorscheme { enable_preview = true, ignore_builtins = true } end,
          },
          ["<Leader>ff"] = {
            function()
              -- Ensure Telescope opens file into editor window, not terminal/tree
              local cur_win = vim.api.nvim_get_current_win()
              local cur_buf = vim.api.nvim_win_get_buf(cur_win)
              local bt = vim.bo[cur_buf].buftype
              local ft = vim.bo[cur_buf].filetype
              if bt == "terminal" or ft == "NvimTree" or ft == "neo-tree" or ft == "toggleterm" then
                for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
                  local b = vim.api.nvim_win_get_buf(w)
                  if vim.bo[b].buftype ~= "terminal" and vim.bo[b].filetype ~= "NvimTree" and vim.bo[b].filetype ~= "neo-tree" and vim.bo[b].filetype ~= "toggleterm" then
                    vim.api.nvim_set_current_win(w)
                    break
                  end
                end
              end
              builtin.find_files()
            end,
          },
          ["<Leader>fg"] = {
            function()
              local cur_win = vim.api.nvim_get_current_win()
              local cur_buf = vim.api.nvim_win_get_buf(cur_win)
              local bt = vim.bo[cur_buf].buftype
              local ft = vim.bo[cur_buf].filetype
              if bt == "terminal" or ft == "NvimTree" or ft == "neo-tree" or ft == "toggleterm" then
                for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
                  local b = vim.api.nvim_win_get_buf(w)
                  if vim.bo[b].buftype ~= "terminal" and vim.bo[b].filetype ~= "NvimTree" and vim.bo[b].filetype ~= "neo-tree" and vim.bo[b].filetype ~= "toggleterm" then
                    vim.api.nvim_set_current_win(w)
                    break
                  end
                end
              end
              builtin.live_grep()
            end,
          },
          -- AstroNvim's own <Leader>gg launches lazygit in the terminal cwd, so outside a
          -- repo it exits instantly and the float window flash-closes like a dead keybinding.
          ["<Leader>gg"] = {
            function()
              local astro = require "astrocore"
              if vim.fn.executable "lazygit" == 0 then
                vim.notify("lazygit not found on PATH", vim.log.levels.Warn)
                return
              end
              local toplevel = vim.fn.systemlist { "git", "rev-parse", "--show-toplevel" }[1]
              local gitdir = vim.fn.systemlist { "git", "rev-parse", "--absolute-git-dir" }[1]
              if vim.v.shell_error ~= 0 or not toplevel or toplevel == "" then
                vim.notify(("%s is not a git repository"):format(vim.fn.getcwd()), vim.log.levels.Warn)
                return
              end
              astro.toggle_term_cmd {
                cmd = ("lazygit --git-dir=%s --work-tree=%s"):format(vim.fn.shellescape(gitdir), vim.fn.shellescape(toplevel)),
                direction = "float",
              }
            end,
            desc = "ToggleTerm lazygit",
          },

          ["<Leader>gm"] = {
            function()
              local Terminal = require("toggleterm.terminal").Terminal

              local total_cols = vim.o.columns
              local tree_win = nil
              local tree_width = 0
              local target_editor = nil

              for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
                local b = vim.api.nvim_win_get_buf(win)
                local ft = vim.bo[b].filetype
                local bt = vim.bo[b].buftype
                if ft == "NvimTree" or ft == "neo-tree" then
                  tree_win = win
                  tree_width = vim.api.nvim_win_get_width(win)
                elseif bt ~= "terminal" and ft ~= "toggleterm" and not target_editor then
                  target_editor = win
                end
              end

              -- If NvimTree is full-width (e.g. nvim . startup), split to create the central editor window
              if not target_editor and tree_win then
                vim.api.nvim_set_current_win(tree_win)
                vim.cmd("rightbelow vsplit")
                local new_buf = vim.api.nvim_create_buf(true, false)
                vim.api.nvim_set_current_buf(new_buf)
                target_editor = vim.api.nvim_get_current_win()
                vim.api.nvim_set_option_value("winfixwidth", true, { win = tree_win })
                vim.api.nvim_win_set_width(tree_win, 30)
                tree_width = 30
              end

              local sidebar_w
              if tree_width > 0 then
                local available = total_cols - tree_width
                local target_editor_w = math.max(75, math.floor(available * 0.58))
                sidebar_w = math.max(40, available - target_editor_w)
                if sidebar_w + target_editor_w > available then
                  sidebar_w = math.max(35, available - 70)
                end
              else
                -- Without tree, keep sidebar to 40-45 cols so opening tree later still preserves 70+ editor cols
                sidebar_w = math.min(48, math.max(40, math.floor(total_cols * 0.30)))
              end

              local target_editor_w = total_cols - tree_width - sidebar_w

              local function apply_sizes(t)
                if tree_win and vim.api.nvim_win_is_valid(tree_win) then
                  vim.api.nvim_win_set_width(tree_win, 30)
                end
                if t.window and vim.api.nvim_win_is_valid(t.window) then
                  vim.api.nvim_set_option_value("winfixwidth", true, { win = t.window })
                  vim.api.nvim_win_set_width(t.window, sidebar_w)
                end
                if target_editor and vim.api.nvim_win_is_valid(target_editor) then
                  vim.api.nvim_win_set_width(target_editor, target_editor_w)
                end
              end

              if not _G.gemini_term then
                _G.gemini_term = Terminal:new({
                  id = 88,
                  cmd = "gemini",
                  direction = "vertical",
                  hidden = true,
                  on_open = function(term)
                    apply_sizes(term)
                    vim.cmd("startinsert!")
                  end,
                  on_close = function()
                    vim.cmd("stopinsert")
                  end,
                })
              else
                _G.gemini_term.on_open = function(term)
                  apply_sizes(term)
                  vim.cmd("startinsert!")
                end
                _G.gemini_term.on_close = function()
                  vim.cmd("stopinsert")
                end
              end

              vim.opt.splitright = true
              _G.gemini_term:toggle(sidebar_w, "vertical")
            end,
            desc = "Toggle Gemini Sidebar (Protected)",
          },
          ["<Leader>gf"] = {
            function()
              local Terminal = require("toggleterm.terminal").Terminal
              if not _G.gemini_float_term then
                _G.gemini_float_term = Terminal:new({
                  id = 89,
                  cmd = "gemini",
                  direction = "float",
                  hidden = true,
                  float_opts = {
                    border = "curved",
                    width = math.floor(vim.o.columns * 0.85),
                    height = math.floor(vim.o.lines * 0.85),
                    winblend = 3,
                  },
                  on_open = function()
                    vim.cmd("startinsert!")
                  end,
                  on_close = function()
                    vim.cmd("stopinsert")
                  end,
                })
              end
              _G.gemini_float_term:toggle()
            end,
            desc = "Toggle Gemini CLI (Float)",
          },
          ["<Leader>bD"] = {
            function()
              require("astroui.status").heirline.buffer_picker(
                function(bufnr) require("astrocore.buffer").close(bufnr) end
              )
            end,
            desc = "Pick to close",
          },
          -- tables with the `name` key will be registered with which-key if it's installed
          -- this is useful for naming menus
          ["<Leader>b"] = { name = "Buffers" },
          -- quick save
          -- ["<C-s>"] = { ":w!<cr>", desc = "Save File" },  -- change description but the same command
        },
        t = {
          -- setting a mapping to false will disable it
          -- 双击 Esc 退出终端输入模式回到 Normal 模式（比自带的 Ctrl-\ Ctrl-n 顺手得多）
          ["<Esc><Esc>"] = { "<C-\\><C-n>", desc = "Exit terminal mode to normal mode" },
          -- 在终端模式下直接一键收起/隐藏 Gemini 侧边栏，无需先退 Normal 模式再按 leader gm
          ["<C-g>"] = {
            function()
              if _G.gemini_term and _G.gemini_term:is_open() then
                _G.gemini_term:toggle()
              end
            end,
            desc = "Toggle Gemini Sidebar directly from terminal",
          },
          ["qt"] = { "<C-\\><C-n>", noremap = true, desc = "quit terminal mode" },
        },
        i = {
          ["<C-j>"] = { "<C-n>", expr = true },
          ["<C-k>"] = { "<C-p>", expr = true },
        },
      },
    },
  },
  {
    "AstroNvim/astrolsp",
    ---@type AstroLSPOpts
    opts = {
      mappings = {
        n = {
          -- this mapping will only be set in buffers with an LSP attached
          K = {
            function() vim.lsp.buf.hover() end,
            desc = "Hover symbol details",
          },
          -- condition for only server with declaration capabilities
          -- gD = {
          --   function() vim.lsp.buf.declaration() end,
          --   desc = "Declaration of current symbol",
          --   cond = "textDocument/declaration",
          -- },
        },
      },
    },
  },
}
