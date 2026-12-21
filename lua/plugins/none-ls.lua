return {
    "nvimtools/none-ls.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    event = { "BufReadPre", "BufNewFile" },
    config = function()
        local null_ls = require("null-ls")

        null_ls.setup({
            sources = {
                -- HTML formatting (requires prettier installed)
                null_ls.builtins.formatting.prettier.with({
                    filetypes = { "html", "css", "javascript", "typescript", "json", "markdown" },
                    -- Explicitly set the command to avoid path issues
                    command = "prettier",
                }),
            },
            -- Only attach to supported filetypes
            on_attach = function(client, bufnr)
                -- Optional: you can add format on save here if desired
            end,
        })

        -- Format keymap (<leader>f) is defined in lsp-config.lua so it can
        -- filter to prefer biome over prettier when both are attached.
    end,
}
