-- ######## Custom window -> workspace assignments ########
-- Follow newly opened windows to their assigned workspaces.

hl.window_rule({match = {class = "^(discord)$" },           workspace = "2"})
hl.window_rule({match = {class = "^([Ss]potify)$" },        workspace = "2"})
hl.window_rule({match = {class = "^(firefox)$" },           workspace = "3"})
hl.window_rule({match = {class = "^(steam)$" },             workspace = "4"})
hl.window_rule({match = {class = "^steam_.*$" },           workspace = "5"})
hl.window_rule({match = {class = "pengvin-title" },           workspace = "5"})
hl.window_rule({match = {initial_title = "Godot" },        workspace = "5"})
