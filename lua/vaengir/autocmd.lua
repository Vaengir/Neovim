local autocmd = vim.api.nvim_create_autocmd
local augroup = vim.api.nvim_create_augroup
local usercmd = vim.api.nvim_create_user_command

autocmd("TextYankPost", {
  group = augroup("HighlightYank", {}),
  pattern = "*",
  callback = function()
    vim.hl.hl_op({
      higroup = "IncSearch",
      timeout = 100,
    })
  end,
})

autocmd("BufWritePre", {
  group = augroup("TrailingWhitespace", {}),
  pattern = "*",
  command = "%s/\\s\\+$//e",
})

autocmd("CursorMoved", {
  group = augroup("auto-hlsearch", {}),
  callback = function()
    if vim.v.hlsearch == 1 and vim.fn.searchcount().exact_match == 0 then
      vim.schedule(function() vim.cmd.nohlsearch() end)
    end
  end,
})

-- Disable 'o' adding a comment
autocmd("FileType", {
  group = augroup("format_options", {}),
  pattern = { "*", },
  callback = function()
    vim.opt.formatoptions:remove({ "o", })
  end,
})

autocmd("FileType", {
  group = augroup("quickfix", {}),
  pattern = { "qf", },
  callback = function(ev)
    local winid = vim.fn.bufwinid(ev.buf)
    local height = math.floor(vim.o.lines / 3)
    vim.api.nvim_win_resize(winid, -1, height)
  end,
})

autocmd({ "InsertEnter", "CursorMovedI", }, {
  group = augroup("ghost_text", {}),
  callback = function()
    if vim.api.nvim_get_mode().mode ~= "i" then
      return
    end
    local cmploaded, config = pcall(require, "cmp.config")
    if cmploaded then
      local cursor_column = vim.fn.col(".")
      local current_line_contents = vim.fn.getline(".")
      local character_after_cursor = current_line_contents:sub(cursor_column, cursor_column)
      local should_enable_ghost_text = character_after_cursor == "" or vim.fn.match(character_after_cursor, [[\k]]) == -1
      local current = config.get().experimental.ghost_text
      if current ~= should_enable_ghost_text then
        config.set_global({
          experimental = {
            ghost_text = should_enable_ghost_text,
          },
        })
      end
    end
  end,
})

-- For [tatr](https://github.com/tsoding/tatr)
autocmd("BufEnter", {
  group = augroup("copy_tasks", {}),
  pattern = "*/tasks/*/*.md",
  callback = function(ev)
    vim.keymap.set("n", "<leader>ty", function()
      local huid = vim.fn.expand("%:p:h:t")
      vim.fn.setreg("+", huid)
      vim.notify("Copied " .. huid)
    end, { buffer = ev.buf, desc = "Copy task HUID", })
  end,
})

-- For Outline Plugin
vim.api.nvim_create_autocmd("BufEnter", {
  group = augroup("outline_quit", {}),
  callback = function()
    if vim.bo.filetype ~= "Outline" then return end

    local count = 0
    for _, win in ipairs(vim.api.nvim_list_wins()) do
      if vim.api.nvim_win_get_config(win).relative == "" then
        count = count + 1
      end
    end

    if count == 1 then vim.cmd("q") end
  end,
})

usercmd("SqlMagic", function()
  require("vaengir.functions").format_dat_sql()
end, {})
