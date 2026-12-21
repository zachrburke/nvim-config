-- Runs commands in a Rex pane beside Neovim instead of a :terminal buffer.
local M = {}

M.opts = {
    split = "right",
    ratio = 40,
    label = "nvim-term",
}

local block = nil
local last_command = nil

local function rex(args)
    local res = vim.system(vim.list_extend({ "rex" }, args), { text = true }):wait(5000)
    return res
end

local function notify_err(msg, res)
    local detail = res and vim.trim((res.stderr or "") .. (res.stdout or "")) or ""
    vim.notify(msg .. (detail ~= "" and (": " .. detail) or ""), vim.log.levels.ERROR, { title = "rexterm" })
end

local function alive(id)
    return id ~= nil and rex({ "block", "inspect", id }).code == 0
end

--- Returns the tracked pane's ID, creating the pane if it doesn't exist.
---@param focus? boolean focus the pane when it is created
function M.ensure(focus)
    if alive(block) then
        return block
    end
    if not vim.env.REX_BLOCK then
        vim.notify("REX_BLOCK is not set: Neovim isn't running in Rex", vim.log.levels.ERROR, { title = "rexterm" })
        return nil
    end
    local res = rex({
        "split",
        "-b", vim.env.REX_BLOCK,
        "--split=" .. M.opts.split,
        "--ratio", tostring(M.opts.ratio),
        "--label", M.opts.label,
        "--focus=" .. tostring(focus == true),
        "-c", vim.fn.getcwd(),
        "--json",
    })
    if res.code ~= 0 then
        notify_err("rex split failed", res)
        return nil
    end
    local ok, data = pcall(vim.json.decode, res.stdout)
    block = ok and data.block_ids and data.block_ids[1] or nil
    if not block then
        notify_err("couldn't read the new pane's ID", res)
    end
    return block
end

--- Opens the pane, or focuses it if it's already open.
function M.open()
    local existed = alive(block)
    local id = M.ensure(true)
    if id and existed then
        rex({ "block", "focus", id })
    end
end

M.directions = { "right", "left", "above", "below" }

--- Moves the pane to another side of Neovim. New panes open there too.
---@param dir "right"|"left"|"above"|"below"
function M.move(dir)
    if not vim.tbl_contains(M.directions, dir) then
        vim.notify("direction must be one of: " .. table.concat(M.directions, ", "), vim.log.levels.ERROR,
            { title = "rexterm" })
        return
    end
    M.opts.split = dir
    if not alive(block) then
        return
    end
    local res = rex({ "block", "move", block, dir, vim.env.REX_BLOCK, "--ratio", tostring(M.opts.ratio) })
    if res.code ~= 0 then
        notify_err("rex block move failed", res)
    end
end

--- Switches the pane between beside Neovim (right) and under it (below).
function M.toggle_orientation()
    local side = M.opts.split == "left" or M.opts.split == "right"
    M.move(side and "below" or "right")
end

function M.close()
    if alive(block) then
        rex({ "block", "close", block })
    end
    block = nil
end

--- Stops whatever is running in the pane, then runs cmd there.
function M.run(cmd)
    local id = M.ensure(false)
    if not id then
        return
    end
    rex({ "send-key", "-b", id, "ctrl+c" })
    vim.defer_fn(function()
        local res = rex({ "send", "-b", id, cmd })
        if res.code == 0 then
            res = rex({ "send-key", "-b", id, "enter" })
        end
        if res.code ~= 0 then
            notify_err("couldn't send the command to the pane", res)
        end
    end, 100)
end

function M.prompt()
    vim.ui.input({ prompt = "Command: ", default = last_command }, function(cmd)
        if cmd and cmd ~= "" then
            last_command = cmd
            M.run(cmd)
        end
    end)
end

function M.run_last()
    if last_command then
        M.run(last_command)
    else
        M.prompt()
    end
end

--- Executor for rustaceanvim (tools.executor / test_executor / crate_test_executor).
M.executor = {
    execute_command = function(command, args, cwd, opts)
        local shell = require("rustaceanvim.shell")
        local env = ""
        for k, v in pairs((opts and opts.env) or {}) do
            env = env .. k .. "=" .. vim.fn.shellescape(v) .. " "
        end
        local cmds = {}
        if cwd then
            table.insert(cmds, shell.make_cd_command(cwd))
        end
        table.insert(cmds, env .. shell.make_command_from_args(command, args))
        local full = shell.chain_commands(cmds)
        last_command = full
        M.run(full)
    end,
}

return M
