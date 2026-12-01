local laptop = "eDP-1"
local external = "HDMI-A-1"

hl.workspace_rule({
	workspace = "1",
	monitor = laptop,
	default = true,
	persistent = true,
})

for i = 2, 10 do
	hl.workspace_rule({
		workspace = tostring(i),
		monitor = external,
		default = i == 2,
		persistent = i <= 4,
	})
end
