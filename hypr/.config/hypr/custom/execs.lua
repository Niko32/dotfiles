-- put former exec-once commands inside the func and former exec commands outside
hl.on("hyprland.start", function ()
    -- ActivityWatch
    hl.exec_cmd("aw-qt")
    hl.exec_cmd("aw-awatcher")
end)
