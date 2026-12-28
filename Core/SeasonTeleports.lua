-- SPDX-FileCopyrightText: 2026 Unpxre (GitHub: UnpxreTW)
-- SPDX-License-Identifier: Apache-2.0

-- 這一季的鑰石地城傳送要列哪些：用遊戲給的地城清單查對照表，並標出學會沒有。純計算，不碰畫面元件。
--
-- 沒學會的照樣列出，要不要顯示由畫面決定。

---@type string, DenebNamespace
local _, private = ...

---@class DenebSeasonTeleport
---@field spellID integer 學會的那一個；都沒學會時為對照表的第一個
---@field isKnown boolean
---@field mapIDs integer[] 用這個法術的鑰石地城；一個副本有兩個鑰石地城編號時可能有兩個

---@class DenebSeasonResult
---@field status "ready"|"pending"|"unavailable" 可用；清單是空的；這個客戶端沒有這個函式
---@field teleports DenebSeasonTeleport[] 依遊戲清單的順序
---@field missing integer[] 對照表裡沒有的鑰石地城

---@class DenebSeasonTeleports
local SeasonTeleports = {}
private.SeasonTeleports = SeasonTeleports

local function chooseSpell(spellIDs, isSpellKnown)
	for _, spellID in ipairs(spellIDs) do
		if isSpellKnown(spellID) then
			return spellID, true
		end
	end
	return spellIDs[1], false
end

---清單是空的時回傳 `pending`，不算錯：遊戲可能還沒收到資料，也可能目前沒有賽季。
---呼叫端先呼叫 `C_MythicPlus.RequestMapInfo`，等 `CHALLENGE_MODE_MAPS_UPDATE` 再試，不要每隔一段時間重試。
---
---Note: 官方文件沒有寫 `GetMapTable` 只回傳這一季的地城；這裡依官方的傳奇鑰石介面把它當成這一季的清單。
---Note: 官方文件沒有把清單和 `C_SpellBook.IsSpellKnown` 的回傳標成受限制，所以沒有先查能不能讀。
---@param getMapTable? fun(): integer[] `C_ChallengeMode.GetMapTable`；客戶端沒有時為 nil
---@param isSpellKnown fun(spellID: integer): boolean
---@return DenebSeasonResult
function SeasonTeleports.build(getMapTable, isSpellKnown)
	local result = { status = "unavailable", teleports = {}, missing = {} }
	if type(getMapTable) ~= "function" then
		return result
	end
	local mapIDs = getMapTable()
	if type(mapIDs) ~= "table" or #mapIDs == 0 then
		result.status = "pending"
		return result
	end
	result.status = "ready"
	local seen, bySpell = {}, {}
	for _, mapID in ipairs(mapIDs) do
		local spellIDs = private.KeystoneTeleports[mapID]
		if seen[mapID] then
			spellIDs = nil
		elseif not spellIDs then
			result.missing[#result.missing + 1] = mapID
		end
		seen[mapID] = true
		if spellIDs then
			local spellID, isKnown = chooseSpell(spellIDs, isSpellKnown)
			local teleport = bySpell[spellID]
			if not teleport then
				teleport = { spellID = spellID, isKnown = isKnown, mapIDs = {} }
				bySpell[spellID] = teleport
				result.teleports[#result.teleports + 1] = teleport
			end
			teleport.mapIDs[#teleport.mapIDs + 1] = mapID
		end
	end
	return result
end
