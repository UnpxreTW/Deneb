-- SPDX-FileCopyrightText: 2026 Unpxre (GitHub: UnpxreTW)
-- SPDX-License-Identifier: Apache-2.0

-- 把傳送項目依大版本分成目前版本與其他兩組。純計算，不碰畫面元件。

---@type string, DenebNamespace
local _, private = ...

---@class DenebExpansionGroups
local ExpansionGroups = {}
private.ExpansionGroups = ExpansionGroups

---依伺服器目前的大版本把項目分成兩組，各組維持原本的順序。
---
---客戶端沒有 `GetServerExpansionLevel`，或它回傳的不是數字時，全部算目前版本。版本比目前新的項目放在其他那一組。
---@generic T: { expansion: integer }
---@param entries T[]
---@param getExpansionLevel? fun(): integer `GetServerExpansionLevel`；不分版本時傳 nil
---@return T[] current 目前大版本的項目
---@return T[] others 其他大版本的項目
function ExpansionGroups.split(entries, getExpansionLevel)
	local level = type(getExpansionLevel) == "function" and getExpansionLevel()
	local isUngrouped = type(level) ~= "number"
	local current, others = {}, {}
	for _, entry in ipairs(entries) do
		local group = (isUngrouped or entry.expansion == level) and current or others
		group[#group + 1] = entry
	end
	return current, others
end
