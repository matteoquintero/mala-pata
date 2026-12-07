-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Git worktree: saltar entre worktrees (git worktree list + vim.ui.select de snacks)
vim.keymap.set("n", "<leader>gw", function()
  local lines = vim.fn.systemlist("git worktree list")
  if vim.v.shell_error ~= 0 then
    return vim.notify("No es un repo git", vim.log.levels.WARN)
  end
  vim.ui.select(lines, { prompt = "Worktree:" }, function(choice)
    if not choice then
      return
    end
    local dir = vim.fn.fnamemodify(choice:match("^(%S+)"), ":p")
    vim.cmd.cd(dir) -- cambiá a vim.cmd.tcd(dir) si querés que sea por-tab en vez de global
    vim.cmd.edit(vim.fn.fnameescape(dir)) -- abre oil en el nuevo root del worktree
    vim.notify("worktree → " .. dir)
  end)
end, { desc = "Git worktree: cambiar" })
