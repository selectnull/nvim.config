local M = {}

M.init = function(duration)
  local flash = "<Plug>(selectnull-search-flash)"
  local active = {}
  duration = duration or 150

  vim.keymap.set("n", flash, function()
    local win = vim.api.nvim_get_current_win()
    local row, col = unpack(vim.api.nvim_win_get_cursor(win))
    -- Anchor the search pattern at the landing position, not every occurrence.
    -- Group the pattern so the position constraint applies to every alternative.
    local pattern = ([[\%%%dl\%%%dc\%%(%s\m\)]]):format(row, col + 1, vim.fn.getreg "/")
    if active[win] then
      vim.fn.matchdelete(active[win], win)
    end
    local id = vim.fn.matchadd("IncSearch", pattern, 100)
    active[win] = id
    vim.defer_fn(function()
      if active[win] == id then
        active[win] = nil
        if vim.api.nvim_win_is_valid(win) then
          vim.fn.matchdelete(id, win)
        end
      end
    end, duration)
  end, { desc = "Flash search destination" })

  for _, key in ipairs { "*", "#", "n", "N" } do
    vim.keymap.set("n", key, key .. flash, { desc = "Search and flash destination" })
  end

  for _, key in ipairs { "*", "#" } do
    -- Visual * and # are Lua expression mappings supplied by Neovim. Keep
    -- their selection escaping, count handling, and search direction intact.
    local visual_search = vim.fn.maparg(key, "x", false, true).callback
    if visual_search then
      vim.keymap.set("x", key, function()
        return visual_search() .. flash
      end, { expr = true, desc = "Search selection and flash destination" })
    end
  end
end

return M
