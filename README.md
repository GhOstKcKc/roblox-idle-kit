# roblox-idle-kit

Two small Luau modules that stop client-side Roblox effects from working while nobody can see them.

| Module | What it does |
|---|---|
| `IdleTween` | Pauses endless GUI tweens while the GUI is hidden and resumes them from the same point |
| `OnScreen` | Cheap check whether a sphere is inside the camera view, for skipping client effects |

Both come from the performance work on a Roblox game. No dependencies.

## Install

- **Rojo:** clone the repo and point your project at `src`.
- **Manually:** create a folder `IdleKit` in `ReplicatedStorage` and add one ModuleScript per file in `src`.

## IdleTween

```lua
local tween = TweenService:Create(label, TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Rotation = 6 })
IdleTween.Play(tween) -- instead of tween:Play()
```

- `IdleTween.Play(tween)` plays the tween and returns it. It pauses while the object, or any GUI ancestor, has `Visible = false`, or while its ScreenGui, BillboardGui or SurfaceGui has `Enabled = false`.
- `IdleTween.IsShown(object)` returns whether the object is currently shown. Useful inside `task.wait` loops.
- Watching stops when the tween is cancelled or completed, or when the object is destroyed.

Limits:

- For tweens on GUI objects only.
- "Shown" means `Visible` and `Enabled`. Transparency, clipping and positions outside the screen are not checked.
- Call `Play` once per tween.

## OnScreen

```lua
RunService.RenderStepped:Connect(function()
	OnScreen.Begin() -- once per frame
	for _, effect in effects do
		if OnScreen.Visible(effect.Position, effect.Radius) then
			effect:Update()
		end
	end
end)
```

- `OnScreen.Begin()` reads the current camera.
- `OnScreen.Visible(centre, radius)` tests a sphere against the view.

The test is generous on purpose: 14 degrees wider at every edge, plus 20 studs for shadows. Change `EXTRA` and `SHADOW` at the top of the file if you need it tighter. It does not check whether something blocks the view.

## Example

See [`examples/Example.client.luau`](examples/Example.client.luau).

## License

MIT
