-- SPDX-FileCopyrightText: 2026 Unpxre (GitHub: UnpxreTW)
-- SPDX-License-Identifier: Apache-2.0

-- 內容擺在遊戲選單旁的哪裡：哪一格能放什麼、換內容後的結果。純計算，不碰畫面元件。
--
-- 左右兩側各有上中下三格，大佔三格、中佔兩格、小佔一格。
-- 底部可以放兩個小的（左右各一），或一個中的，或一個大的，所以中和大在底部都佔滿兩格。
-- 底部整排都空時當成一整格，放了小的才分成左右兩格。

---@type string, DenebNamespace
local _, private = ...

---@alias DenebArea "left"|"right"|"bottom"

---@class DenebSpot
---@field area DenebArea
---@field index integer 從第幾格開始，側邊由上往下、底部由左往右

---@alias DenebPlacements table<string, DenebSpot> 內容的鍵對到位置；沒有放的內容不在表裡

---@class DenebBlock
---@field area DenebArea
---@field index integer
---@field span integer 佔幾格
---@field content? string 沒有內容的格為 nil

---@class DenebChoice
---@field key string
---@field isSelected boolean 現在就放在這一格
---@field isAvailable boolean 放得下
---@field reason? "bottomOccupied"|"needsTwo"|"needsThree" 放不下的原因

---@class DenebPlacement
local Placement = {}
private.Placement = Placement

---@type table<DenebArea, integer>
Placement.CAPACITY = { left = 3, right = 3, bottom = 2 }

---@type DenebArea[]
Placement.AREAS = { "left", "right", "bottom" }

---@param key string
---@return 1|2|3|nil
function Placement.sizeOf(key)
	for _, content in ipairs(private.Contents) do
		if content.key == key then
			return content.size
		end
	end
	return nil
end

local function spanOf(key, area)
	return math.min(Placement.sizeOf(key), Placement.CAPACITY[area])
end

-- 每一格被哪個內容佔著。
local function occupancy(placements, area)
	local cells = {}
	for key, spot in pairs(placements) do
		if spot.area == area then
			for index = spot.index, spot.index + spanOf(key, area) - 1 do
				cells[index] = key
			end
		end
	end
	return cells
end

---這一格現在是哪個內容；空的為 nil。
---@param placements DenebPlacements
---@param area DenebArea
---@param index integer
---@return string?
function Placement.contentAt(placements, area, index)
	return occupancy(placements, area)[index]
end

local function fits(cells, area, index, span, ignored)
	if index < 1 or index + span - 1 > Placement.CAPACITY[area] then
		return false
	end
	for cell = index, index + span - 1 do
		if cells[cell] and not ignored[cells[cell]] then
			return false
		end
	end
	return true
end

---要把內容放進包含這一格的位置時，從第幾格開始；放不下為 nil。
---
---這一格原本的內容會被換掉，要放的內容會從原本的地方搬走，兩者佔的格都算空的。
---從這一格往後放不下，才往前找。
---@param placements DenebPlacements
---@param area DenebArea
---@param index integer
---@param key string
---@return integer|nil
function Placement.startFor(placements, area, index, key)
	local cells = occupancy(placements, area)
	local ignored = { [key] = true }
	if cells[index] then
		ignored[cells[index]] = true
	end
	local span = spanOf(key, area)
	for start = index, index - span + 1, -1 do
		if fits(cells, area, start, span, ignored) then
			return start
		end
	end
	return nil
end

-- 放不下的原因：底部是另一格有東西，側邊是沒有連續的空格。
local function reasonFor(key, area)
	if area == "bottom" then
		return "bottomOccupied"
	end
	return spanOf(key, area) == 3 and "needsThree" or "needsTwo"
end

---這一格的選單要列的內容。
---@param placements DenebPlacements
---@param area DenebArea
---@param index integer
---@return DenebChoice[]
function Placement.choices(placements, area, index)
	local current = occupancy(placements, area)[index]
	local choices = {}
	for order, content in ipairs(private.Contents) do
		local isAvailable = Placement.startFor(placements, area, index, content.key) ~= nil
		choices[order] = {
			key = content.key,
			isSelected = content.key == current,
			isAvailable = isAvailable,
			reason = not isAvailable and reasonFor(content.key, area) or nil,
		}
	end
	return choices
end

---換掉這一格的內容；不改傳進來的表。
---@param placements DenebPlacements
---@param area DenebArea
---@param index integer
---@param key string|nil nil 為清空
---@return DenebPlacements|nil result 放不下時為 nil
function Placement.choose(placements, area, index, key)
	local current = occupancy(placements, area)[index]
	local result = {}
	for name, spot in pairs(placements) do
		if name ~= current then
			result[name] = { area = spot.area, index = spot.index }
		end
	end
	if key == nil then
		return result
	end
	if key == current then
		result[key] = { area = area, index = placements[key].index }
		return result
	end
	local start = Placement.startFor(placements, area, index, key)
	if not start then
		return nil
	end
	result[key] = { area = area, index = start }
	return result
end

---畫面上的區塊：有內容的一塊佔滿它的格，空的一格一塊；底部整排都空時只有一塊。
---@param placements DenebPlacements
---@return DenebBlock[]
function Placement.blocks(placements)
	local blocks = {}
	for _, area in ipairs(Placement.AREAS) do
		local cells = occupancy(placements, area)
		local index = 1
		while index <= Placement.CAPACITY[area] do
			local content = cells[index]
			local span = content and spanOf(content, area) or 1
			if area == "bottom" and next(cells) == nil then
				span = Placement.CAPACITY.bottom
			end
			blocks[#blocks + 1] = { area = area, index = index, span = span, content = content }
			index = index + span
		end
	end
	return blocks
end

local function defaults()
	local result = {}
	for _, content in ipairs(private.Contents) do
		result[content.key] = content.default
	end
	return result
end

-- 由左、右、底部依序找第一個放得下的位置。
local function firstFreeSpot(placements, key)
	for _, area in ipairs(Placement.AREAS) do
		local cells, span = occupancy(placements, area), spanOf(key, area)
		for index = 1, Placement.CAPACITY[area] do
			if fits(cells, area, index, span, {}) then
				return { area = area, index = index }
			end
		end
	end
	return nil
end

local function canPlace(placements, key, spot)
	if type(spot) ~= "table" or not Placement.CAPACITY[spot.area] or type(spot.index) ~= "number" then
		return false
	end
	local isWhole = spot.index % 1 == 0
	return isWhole and fits(occupancy(placements, spot.area), spot.area, spot.index, spanOf(key, spot.area), {})
end

local function orderedContents(firstKey)
	local result = {}
	for _, content in ipairs(private.Contents) do
		if content.key == firstKey then
			table.insert(result, 1, content)
		else
			result[#result + 1] = content
		end
	end
	return result
end

---檢查存檔的擺放。不認得的內容拿掉；位置不存在、或和前面的內容重疊的，改回預設位置，
---預設位置也有東西時放到第一個放得下的地方，都放不下就不放。玩家清掉的（不在表裡的）不補。
---@param saved any
---@param firstKey? string 最先放的內容，其他的讓它；不寫就照內容表的順序
---@return DenebPlacements
function Placement.normalize(saved, firstKey)
	local source = type(saved) == "table" and saved or defaults()
	local result, misplaced = {}, {}
	for _, content in ipairs(orderedContents(firstKey)) do
		local spot = source[content.key]
		if content.key == firstKey and spot ~= nil and not canPlace(result, content.key, spot) then
			spot = content.default
		end
		if canPlace(result, content.key, spot) then
			result[content.key] = { area = spot.area, index = spot.index }
		elseif spot ~= nil then
			misplaced[#misplaced + 1] = content
		end
	end
	for _, content in ipairs(misplaced) do
		local spot = content.default
		if not canPlace(result, content.key, spot) then
			spot = firstFreeSpot(result, content.key)
		end
		result[content.key] = spot and { area = spot.area, index = spot.index }
	end
	return result
end
