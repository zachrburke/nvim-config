-- Terminal work goes to a Rex pane beside Neovim. The code lives in lua/rexterm.lua.
return {
    "rexterm",
    virtual = true,
    lazy = false,
    config = function()
        local rexterm = require("rexterm")
        vim.keymap.set("n", "<leader>tt", rexterm.open, { desc = "Open or focus the Rex terminal pane" })
        vim.keymap.set("n", "<leader>tq", rexterm.close, { desc = "Close the Rex terminal pane" })
        vim.keymap.set("n", "<leader>to", rexterm.toggle_orientation,
            { desc = "Move the Rex terminal pane between right and below" })
        vim.api.nvim_create_user_command("RexTermMove", function(cmd) rexterm.move(cmd.args) end, {
            nargs = 1,
            complete = function() return rexterm.directions end,
            desc = "Move the Rex terminal pane: right, left, above or below",
        })
        vim.api.nvim_create_user_command("RexTermToggleOrientation", rexterm.toggle_orientation,
            { desc = "Move the Rex terminal pane between right and below" })
        vim.keymap.set("n", "<leader>r",rexterm.run_last, { desc = "Run last command (or prompt for new one)" })
        vim.keymap.set("n", "<leader>R", rexterm.prompt, { desc = "Run new command" })
    end,
}
