return {
    {
        "lewis6991/gitsigns.nvim",
        config = function ()
            vim.keymap.set("n", "<leader>ph", ":Gitsigns preview_hunk<cr>")
        end
    },
    {
        "NeogitOrg/neogit",
        dependencies = {
            "nvim-lua/plenary.nvim",         -- required
            "sindrets/diffview.nvim",        -- optional - Diff integration
            "nvim-telescope/telescope.nvim", -- optional
        },
        config = function ()
            -- Plain `git diff` look in the status buffer: fg color only, no
            -- line backgrounds, no cursor-following bands. Neogit only sets
            -- its groups as defaults and skips any already defined, so these
            -- win. `Added`/`Removed` are olive-crt's fg-only diff colors.
            local function neogit_hl()
                local hl = vim.api.nvim_set_hl
                hl(0, "NeogitDiffAdd",              { link = "Added" })
                hl(0, "NeogitDiffAddHighlight",     { link = "Added" })
                hl(0, "NeogitDiffAddCursor",        { link = "Added" })
                hl(0, "NeogitDiffDelete",           { link = "Removed" })
                hl(0, "NeogitDiffDeleteHighlight",  { link = "Removed" })
                hl(0, "NeogitDiffDeleteCursor",     { link = "Removed" })
                -- Word-level changes keep the line's fg and take the
                -- colorscheme's muted DiffAdd/DiffDelete backgrounds, rather
                -- than Neogit's solid block.
                local add_bg = vim.api.nvim_get_hl(0, { name = "DiffAdd",    link = false }).bg
                local del_bg = vim.api.nvim_get_hl(0, { name = "DiffDelete", link = false }).bg
                hl(0, "NeogitDiffAddInline",        { bg = add_bg })
                hl(0, "NeogitDiffDeleteInline",     { bg = del_bg })
                hl(0, "NeogitDiffContext",          { link = "Normal" })
                hl(0, "NeogitDiffContextHighlight", { link = "Normal" })
                hl(0, "NeogitDiffContextCursor",    { link = "CursorLine" })
                hl(0, "NeogitHunkHeader",           { link = "Comment" })
                hl(0, "NeogitHunkHeaderHighlight",  { link = "Title" })
                hl(0, "NeogitHunkHeaderCursor",     { link = "Title" })
            end
            neogit_hl()
            vim.api.nvim_create_autocmd("ColorScheme", { callback = neogit_hl })

            require("neogit").setup({
                disable_context_highlighting = true,
            })

            vim.keymap.set('n', '<leader>gd', ':Neogit<cr>')
            require("diffview").setup({
              keymaps = {
                  file_panel = {
                        {"n", "<leader>q", ":DiffviewClose<cr>", { desc = "Close the freakin' diffview"}},
                  },
              },
          })
        end
    }
}
