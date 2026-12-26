-- OnScreen: cheap camera test for client effects. Call Begin() once per loop, then Visible(centre, radius).
-- Generous on purpose: wider than the real view (fast camera turns) and SHADOW studs extra, so shadows that fall into view keep moving.
local OnScreen = {}
local EXTRA = math.rad(14) -- added to every edge of the view
local SHADOW = 20
local pos, look, right, up = Vector3.zero, Vector3.zAxis, Vector3.xAxis, Vector3.yAxis
local sx, cx, sy, cy = 1, 0, 1, 0

function OnScreen.Begin()
	local cam = workspace.CurrentCamera
	if not cam then return end
	local cf, vp = cam.CFrame, cam.ViewportSize
	pos, look, right, up = cf.Position, cf.LookVector, cf.RightVector, cf.UpVector
	local v = math.rad(cam.FieldOfView) / 2
	local h = math.atan(math.tan(v) * vp.X / math.max(vp.Y, 1))
	v, h = math.min(v + EXTRA, 1.5), math.min(h + EXTRA, 1.5)
	sx, cx, sy, cy = math.sin(h), math.cos(h), math.sin(v), math.cos(v)
end

function OnScreen.Visible(centre, radius)
	local d = centre - pos
	local r = radius + SHADOW
	if d:Dot(d) < r * r then return true end
	local z = d:Dot(look)
	return z > -r and math.abs(d:Dot(right)) * cx - z * sx < r and math.abs(d:Dot(up)) * cy - z * sy < r
end

return OnScreen
