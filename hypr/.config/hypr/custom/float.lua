-- Floats a tiled window at a size that suits the monitor, smaller the more
-- windows already float on its workspace, and where it covers them least.
-- Self-check: lua custom/float.lua

local RATIO = 8 / 5
local SIZE = 0.5 -- of the largest window of that ratio that fits, for the first one
local SHRINK, SMALLEST = 0.85, 0.6 -- per window already floating, and the limit
local MARGIN = 10
local STEPS = 12 -- positions tried along each axis

local M = {}

local function overlap(a, b)
	local w = math.min(a.x + a.w, b.x + b.w) - math.max(a.x, b.x)
	local h = math.min(a.y + a.h, b.y + b.h) - math.max(a.y, b.y)
	return math.max(0, w) * math.max(0, h)
end

-- area: the free part of the monitor; others: the boxes floating in it.
function M.place(area, others)
	local scale = math.max(SMALLEST, SHRINK ^ #others)
	local height = math.min(area.h, area.w / RATIO) * SIZE * scale
	local w, h = math.floor(height * RATIO), math.floor(height)
	local best, best_covered, best_distance

	for i = 0, STEPS do
		for j = 0, STEPS do
			local box = {
				x = math.floor(area.x + (area.w - w) * i / STEPS),
				y = math.floor(area.y + (area.h - h) * j / STEPS),
				w = w,
				h = h,
			}
			local covered = 0
			for _, other in ipairs(others) do
				covered = covered + overlap(box, other)
			end
			-- Equally clear places go to the one nearest the middle.
			local distance = (i - STEPS / 2) ^ 2 + (j - STEPS / 2) ^ 2
			if not best or covered < best_covered or (covered == best_covered and distance < best_distance) then
				best, best_covered, best_distance = box, covered, distance
			end
		end
	end

	return best
end

function M.toggle(window)
	window = window or hl.get_active_window()
	if not window then
		return
	end

	local target = "address:" .. window.address
	local monitor, workspace = window.monitor, window.workspace
	if window.floating or not monitor or not workspace then
		hl.dispatch(hl.dsp.window.float({ action = "toggle", window = target }))
		return
	end

	local others = {}
	for _, other in ipairs(hl.get_windows({ floating = true })) do
		if other.workspace and other.workspace.id == workspace.id and not other.hidden then
			table.insert(others, { x = other.at.x, y = other.at.y, w = other.size.x, h = other.size.y })
		end
	end

	local reserved = monitor.reserved
	local box = M.place({
		x = monitor.x + reserved.left + MARGIN,
		y = monitor.y + reserved.top + MARGIN,
		w = monitor.width / monitor.scale - reserved.left - reserved.right - MARGIN * 2,
		h = monitor.height / monitor.scale - reserved.top - reserved.bottom - MARGIN * 2,
	}, others)

	hl.dispatch(hl.dsp.window.float({ action = "on", window = target }))
	hl.dispatch(hl.dsp.window.resize({ x = box.w, y = box.h, window = target }))
	hl.dispatch(hl.dsp.window.move({ x = box.x, y = box.y, window = target }))
end

local DIRECTIONS = { left = { -1, 0 }, right = { 1, 0 }, up = { 0, -1 }, down = { 0, 1 } }
local SAME_SPOT = 20 -- middles this close have no direction between them

local function middle(box)
	return box.x + box.w / 2, box.y + box.h / 2
end

-- The nearest box in a direction, going by their middles. Second, a box on the
-- same spot as this one, such as a lone tile under a centered window.
function M.toward(direction, from, boxes)
	local step = DIRECTIONS[direction]
	local from_x, from_y = middle(from)
	local best, best_distance, same

	for _, box in ipairs(boxes) do
		local x, y = middle(box)
		local dx, dy = x - from_x, y - from_y
		local along = dx * step[1] + dy * step[2]
		local across = math.abs(dx * step[2] + dy * step[1])
		local distance = dx ^ 2 + dy ^ 2
		if math.abs(dx) <= SAME_SPOT and math.abs(dy) <= SAME_SPOT then
			same = same or box
		elseif along > 0 and along >= across and (not best or distance < best_distance) then
			best, best_distance = box, distance
		end
	end

	return best, same
end

-- Hyprland moves focus among tiled windows only, so a floating one is skipped.
-- Where something floats, this moves through both kinds.
function M.focus(direction)
	local active = hl.get_active_window()
	local function native()
		hl.dispatch(hl.dsp.focus({ direction = direction }))
	end
	if not active or not active.workspace or (active.fullscreen or 0) ~= 0 then
		return native()
	end

	local boxes, floats = {}, active.floating
	for _, window in ipairs(hl.get_windows()) do
		if
			window.mapped
			and not window.hidden
			and window.address ~= active.address
			and window.workspace
			and window.workspace.id == active.workspace.id
		then
			floats = floats or window.floating
			table.insert(
				boxes,
				{ x = window.at.x, y = window.at.y, w = window.size.x, h = window.size.y, window = window }
			)
		end
	end
	if not floats then
		return native()
	end

	local function go(box)
		hl.dispatch(hl.dsp.focus({ window = "address:" .. box.window.address }))
		if box.window.floating then
			hl.dispatch(hl.dsp.window.bring_to_top())
		end
	end

	local from = { x = active.at.x, y = active.at.y, w = active.size.x, h = active.size.y }
	local best, same = M.toward(direction, from, boxes)
	if best then
		return go(best)
	elseif same and not active.floating then
		return go(same)
	end

	-- Nothing that way here: on to the next monitor, or else to the other layer.
	native()
	local now = hl.get_active_window()
	if same and now and now.address == active.address then
		go(same)
	end
end

if not hl then
	local area = { x = 10, y = 60, w = 2380, h = 1530 }
	local placed = {}
	for n = 1, 8 do
		local box = M.place(area, placed)
		assert(box.x >= area.x and box.y >= area.y, "starts outside")
		assert(box.x + box.w <= area.x + area.w and box.y + box.h <= area.y + area.h, "ends outside")
		for _, other in ipairs(placed) do
			assert(box.x ~= other.x or box.y ~= other.y, "window " .. n .. " is right on top of another")
		end
		table.insert(placed, box)

		-- Every window can be reached from the tile under them.
		local tile = { x = 5, y = 55, w = 2390, h = 1540 }
		local all, seen, queue = { tile }, { [tile] = true }, { tile }
		for _, float in ipairs(placed) do
			table.insert(all, float)
		end
		while #queue > 0 do
			local at = table.remove(queue)
			local rest = {}
			for _, box_ in ipairs(all) do
				if box_ ~= at then
					table.insert(rest, box_)
				end
			end
			for direction in pairs(DIRECTIONS) do
				local best, same = M.toward(direction, at, rest)
				local reached = best or same
				if reached and not seen[reached] then
					seen[reached] = true
					table.insert(queue, reached)
				end
			end
		end
		for i, box_ in ipairs(all) do
			assert(seen[box_], "window " .. i .. " of " .. #all .. " can't be reached")
		end
	end
	print("ok")
end

return M
