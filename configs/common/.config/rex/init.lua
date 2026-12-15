-- Split panes
rex.bind("ctrl+shift+n", "pane.split", { direction = "right" })
rex.bind("ctrl+shift+e", "pane.split", { direction = "down" })

-- Navigate panes
rex.bind("ctrl+shift+w", function(ctx, ev)
    local result, err = rex.session.focus_next_pane{ wrap = true }
    if err then error(err) end
    return true
end)
