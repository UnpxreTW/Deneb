-- SPDX-FileCopyrightText: 2026 Unpxre (GitHub: UnpxreTW)
-- SPDX-License-Identifier: Apache-2.0

-- 這個角色用哪一顆爐石：現在有哪些可以選，選的那顆不能用時退回普通爐石；沒選過就用背包裡有的，普通爐石優先。
-- 純計算，數量由呼叫端提供。

---@type string, DenebNamespace
local _, private = ...

---@class DenebHearthstone
local Hearthstone = {}
private.Hearthstone = Hearthstone

---普通爐石的物品編號。
---@type integer
Hearthstone.STANDARD = 6948

---永恆版的血色爐石，由玩具製造出來、放在背包裡的那一顆。
---@type integer
Hearthstone.SCARLET = 284163

---可以選的爐石，照列給玩家選的順序。
---@type integer[]
Hearthstone.CANDIDATES = { Hearthstone.STANDARD, Hearthstone.SCARLET }

---是不是可以選的爐石。
---@param value any
---@return boolean
function Hearthstone.isCandidate(value)
	for _, itemID in ipairs(Hearthstone.CANDIDATES) do
		if itemID == value then
			return true
		end
	end
	return false
end

---背包裡現在有的爐石。
---@param countOf fun(itemID: integer): number|nil 背包裡有幾個；讀不到時為 nil
---@return integer[]
function Hearthstone.available(countOf)
	local result = {}
	for _, itemID in ipairs(Hearthstone.CANDIDATES) do
		local count = countOf(itemID)
		if private.Readability.isReadable(count) and type(count) == "number" and count > 0 then
			result[#result + 1] = itemID
		end
	end
	return result
end

---現在要用哪一顆。
---@param chosen integer|nil 這個角色選的；沒選過為 nil
---@param available integer[] 現在有的，照 `CANDIDATES` 的順序
---@return integer itemID
---@return boolean isFallback 選了別顆、但現在不能用
function Hearthstone.resolve(chosen, available)
	if chosen == nil then
		-- 普通爐石排在最前面，有它就是它；一顆都沒有時仍回傳普通爐石。
		return available[1] or Hearthstone.STANDARD, false
	end
	if chosen == Hearthstone.STANDARD then
		return Hearthstone.STANDARD, false
	end
	for _, itemID in ipairs(available) do
		if itemID == chosen then
			return itemID, false
		end
	end
	return Hearthstone.STANDARD, true
end
