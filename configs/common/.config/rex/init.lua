-- Split panes
rex.bind("ctrl+shift+n", "pane.split", { direction = "right" })
rex.bind("ctrl+shift+e", "pane.split", { direction = "down" })
rex.bind("ctrl+tab", "client.tab.next")
rex.bind("ctrl+shift+tab", "client.tab.previous")

-- File browser
rex.action{
    name = "file_browser",
    title = "Open File Browser Right",
    run = function(ctx, args)
        local function open(dir)
            return rex.session.new_split{
                anchor_id = ctx.block_id,
                direction = "horizontal",
                side = "after",
                layout = rex.layout.block{
                    flavor = "com.superlogical.fs.browser",
                    options = dir and { working_dir = dir },
                },
                focus = true,
            }
        end

        -- The pane reports a plain path or a file:// URL with %XX escapes.
        local reply = rex.block(ctx.block_id):pwd()
        local dir = reply and reply.pwd
        if dir and dir:sub(1, 7) == "file://" then
            dir = dir:gsub("^file://[^/]*", ""):gsub("%%(%x%x)", function(hex)
                return string.char(tonumber(hex, 16))
            end)
        end
        if dir == "" then dir = nil end

        local result, err = open(dir)
        -- The directory can be gone, or on another machine (ssh). Use home then.
        if err and dir then result, err = open() end
        if err then error(err, 0) end
    end,
}
rex.bind("alt+e", "file_browser")

-- Navigate panes
rex.bind("alt+w", function(ctx, ev)
    local result, err = rex.session.focus_next_pane{ wrap = true }
    if err then error(err) end
    return true
end)

rex.bind("shift+alt+w", function(ctx, ev)
    local result, err = rex.session.focus_previous_pane{ wrap = true }
    if err then error(err) end
    return true
end)

rex.unbind("ctrl+shift+w")

rex.action{
    name = "start_service",
    title = "Start Service",
    args = { name = "string", cmd = "string" },
    run = function(_, a)
        local function api(method, args)
            return assert(rex.call(method, args))
        end

        local layout = rex.layout.block{
            flavor = "com.superlogical.terminal.shell",
            options = { initial_input = a.cmd .. "\n" },
        }

        local sid
        for _, s in ipairs(api("session.list", {}).sessions or {}) do
            if s.label == a.name then
                assert(not sid, "Duplicate session names")
                sid = s.session_id
            end
        end

        if not sid then
            return api("session.create", {
                label = a.name,
                initial_windows = { { layout = layout } },
            })
        end

        local view = api("session.view", { session_id = sid })
        local pane = view.windows[1].layers[1].blocks[1]

        local function terminal(method, args)
            return api("block.method", {
                session_id = sid, block_id = pane.block_id,
                method = method, args = args,
            })
        end

        local p = terminal("process")
        if p.child and p.foreground
            and p.child.pid == p.foreground.pid
            and ({ sh=true, bash=true, fish=true })[p.child.name] then
            return terminal("input", {
                parts = { { key = "ctrl+u" }, { paste = a.cmd }, { key = "enter" } },
            })
        end

        return api("session.new_split", {
            session_id = sid, anchor_id = pane.block_id,
            direction = "horizontal", side = "after", layout = layout,
        })
    end,
}
