return {
  "nvim-lualine/lualine.nvim",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  config = function()
    require("lualine").setup({
      options = {
        theme = "auto",
      },
      sections = {
        lualine_a = { "mode" },
        lualine_b = { "branch" },
        lualine_c = {
          {
            "filename",
            path = 4, -- parent dir + filename
            symbols = { modified = " ●", readonly = " ", unnamed = "[No Name]" },
            -- turn the filename red + bold while there are unsaved changes
            color = function()
              if vim.bo.modified then
                return { fg = "#ff5f5f", gui = "bold" }
              end
            end,
          },
        },
        lualine_x = { "filetype" },
        lualine_y = { "progress" },
        lualine_z = {
          function()
            return vim.fn.fnamemodify(vim.fn.getcwd(), ":t")
          end,
        },
      },
    })
  end,
}
