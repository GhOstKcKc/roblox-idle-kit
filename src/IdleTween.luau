-- IdleTween: endless GUI tweens run only while their object is shown.
-- IdleTween.Play(tween) replaces tween:Play(). The tween pauses when an ancestor is hidden (Visible / ScreenGui.Enabled) and
-- resumes from the same point, so nothing jumps. Tweens that were paused in their DelayTime keep their stagger (lag).
local IdleTween = {}
local watch = {} -- ancestor -> { conn, items = { [item] = true } }

local function isShown(o)
	while o do
		if o:IsA("GuiObject") then
			if not o.Visible then return false end
		elseif o:IsA("LayerCollector") then
			return o.Enabled and o:IsDescendantOf(game)
		end
		o = o.Parent
	end
	return false
end
IdleTween.IsShown = isShown

local function tryPause(item)
	-- Pause() is ignored while a tween is Delayed: the state signal below calls this again when it starts playing
	if not item.shown and not item.paused and item.tween.PlaybackState == Enum.PlaybackState.Playing then
		item.tween:Pause()
		item.paused = true
		item.lag = os.clock() - item.hiddenAt
	end
end

local function resume(item)
	item.token += 1
	if not item.paused then return end
	local function go()
		item.paused = false
		if item.tween.PlaybackState == Enum.PlaybackState.Paused then item.tween:Play() end
	end
	if item.lag < 1 / 20 then go() return end
	local token = item.token
	task.delay(item.lag, function()
		if item.token == token and item.shown and item.paused then go() end
	end)
end

local function update(item)
	local now = isShown(item.obj)
	if now == item.shown then return end
	item.shown = now
	if now then
		item.shownAt = os.clock()
		resume(item)
	else
		item.token += 1
		if item.paused then -- hidden again before the stagger was over
			item.lag = math.max(0, item.lag - (os.clock() - item.shownAt))
		else
			item.hiddenAt = os.clock()
			tryPause(item)
		end
	end
end

local function unwatch(item)
	for _, a in item.chain do
		local w = watch[a]
		if w then
			w.items[item] = nil
			if not next(w.items) then
				w.conn:Disconnect()
				watch[a] = nil
			end
		end
	end
	table.clear(item.chain)
end

local function rewatch(item)
	unwatch(item)
	local o = item.obj
	while o do
		local prop = if o:IsA("GuiObject") then "Visible" elseif o:IsA("LayerCollector") then "Enabled" else nil
		if prop then
			local w = watch[o]
			if not w then
				local items = {}
				w = { items = items }
				w.conn = o:GetPropertyChangedSignal(prop):Connect(function()
					for it in table.clone(items) do update(it) end
				end)
				watch[o] = w
			end
			w.items[item] = true
			table.insert(item.chain, o)
			if prop == "Enabled" then break end
		end
		o = o.Parent
	end
	update(item)
end

function IdleTween.Play(tween)
	local obj = tween.Instance
	local item = { tween = tween, obj = obj, chain = {}, shown = true, paused = false, lag = 0, token = 0, hiddenAt = os.clock(), shownAt = os.clock() }
	local conns = {}
	local function stop()
		for _, c in conns do c:Disconnect() end
		unwatch(item)
	end
	table.insert(conns, obj.AncestryChanged:Connect(function() rewatch(item) end))
	table.insert(conns, obj.Destroying:Connect(stop))
	table.insert(conns, tween:GetPropertyChangedSignal("PlaybackState"):Connect(function()
		local st = tween.PlaybackState
		if st == Enum.PlaybackState.Cancelled or st == Enum.PlaybackState.Completed then stop() else tryPause(item) end
	end))
	tween:Play()
	rewatch(item)
	return tween
end

return IdleTween
