rex.on("window_closed", function(ctx, ev)
    local id = ev.session_id
    if not id then return end

    local view = rex.session.view{ session_id = id }
    if not view or type(view.windows) ~= "table" then return end
    if #view.windows > 0 then return end

    -- Preserve sessions with detached, potentially running blocks
    local blocks = rex.session.list_blocks{ session_id = id }
    if not blocks or type(blocks.blocks) ~= "table" then return end
    if #blocks.blocks > 0 then return end

    rex.call("session.destroy", { session_id = id })
end)
