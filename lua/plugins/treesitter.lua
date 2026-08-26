return {
  {
    "nvim-treesitter/nvim-treesitter",
    lazy = false,
    config = function()
      require("nvim-treesitter").setup({})

      vim.api.nvim_create_autocmd("FileType", {
        pattern = {
          "python", "bash", "c", "diff", "html",
          "lua", "luadoc", "markdown", "markdown_inline",
          "query", "vim", "vimdoc", "javascript", "typescript",
          "json", "yaml", "css", "go", "dockerfile",
        },
        callback = function()
          vim.treesitter.start()
        end,
      })
    end,
  },
}
