return {
  {
    "mfussenegger/nvim-dap",
    lazy = true,
  },
  {
    "mfussenegger/nvim-dap-python",
    lazy = true,
    ft = "python",
    dependencies = { "mfussenegger/nvim-dap" },
    config = function()
      require("dap-python").setup(vim.fn.expand("~/.virtualenvs/debugpy/bin/python"))
    end,
  },
}
