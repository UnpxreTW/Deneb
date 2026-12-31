-- SPDX-FileCopyrightText: 2026 Unpxre (GitHub: UnpxreTW)
-- SPDX-License-Identifier: Apache-2.0

-- 永恆版的每個面板現在有哪些按鈕、排成幾列。只看呼叫端給的狀態，不碰畫面元件；
-- 除了判斷數量能不能讀，不呼叫遊戲函式。
--
-- 沒學會、身上沒有的不列。一個面板分成幾段，同一段的各列上下對齊。

---@type string, DenebNamespace
local _, private = ...

---@class DenebEntry
---@field kind "spell"|"item"|"profession" `profession` 是沒有法術能開視窗的專業，要由插件請遊戲開
---@field id integer 法術、物品或技能的編號，看 `kind` 是哪一種
---@field icon? integer 專業的圖示；其他的照編號向遊戲取
---@field name? string 專業的名稱
---@field skillLine? integer 是哪個專業
---@field label? string 疊在圖示上的字
---@field opensWindow? boolean 會開另一個視窗；遊戲選單開著時那種視窗打不開，所以點了一定要關選單
---@field isDisabled? boolean 身上有，但在目前的地點不能用

---@class DenebSection
---@field columns integer
---@field rows table<integer, DenebEntry>[] 每一列是第幾欄對到哪一顆；中間可以有空的欄，也可以整列是空的

---@class DenebProfession
---@field skillLine integer 技能編號
---@field name string
---@field icon integer
---@field spellID? integer 能開視窗的法術；採集類可能沒有

---@class DenebPlayerState
---@field hearthstone? integer 這個角色選的爐石
---@field isSpellKnown fun(spellID: integer): boolean
---@field countOf fun(itemID: integer): number|nil 背包裡有幾個；讀不到時為 nil
---@field isResting boolean 在不在休息區；休息區不能用睡袋
---@field professions DenebProfession[] 學會的每一個專業

---@class DenebPanelContents
local PanelContents = {}
private.PanelContents = PanelContents

local function has(state, itemID)
	local count = state.countOf(itemID)
	return private.Readability.isReadable(count) and type(count) == "number" and count > 0
end

-- 加一段只有一列的；沒有東西時不加，不留空白列。
local function appendRow(sections, entries)
	if #entries > 0 then
		sections[#sections + 1] = { columns = #entries, rows = { entries } }
	end
end

local builders = {}

-- 先是爐石一段，再來是職業傳送一段；沒有東西的那段不加。
function builders.hearthstone(state, items)
	local sections = {}
	local itemID = private.Hearthstone.resolve(state.hearthstone, private.Hearthstone.available(state.countOf))
	-- 算出來是普通爐石時，身上不一定有它，沒有就不列。
	if has(state, itemID) then
		appendRow(sections, { { kind = "item", id = itemID } })
	end
	local spells = {}
	for _, spellID in ipairs(items.classTeleports) do
		if state.isSpellKnown(spellID) then
			spells[#spells + 1] = { kind = "spell", id = spellID }
		end
	end
	appendRow(sections, spells)
	return sections
end

-- 第一段是法師的城市，傳送一列、傳送門一列，同一欄是同一個城市；第二段是傳送器。
function builders.expansion(state, items)
	local sections = {}
	local teleports, portals, columns = {}, {}, 0
	for _, city in ipairs(items.cities) do
		local knowsTeleport = state.isSpellKnown(city.teleport)
		local knowsPortal = city.portal ~= nil and state.isSpellKnown(city.portal)
		if knowsTeleport or knowsPortal then
			columns = columns + 1
			teleports[columns] = knowsTeleport and { kind = "spell", id = city.teleport, label = city.label } or nil
			portals[columns] = knowsPortal and { kind = "spell", id = city.portal, label = city.label } or nil
		end
	end
	if columns > 0 then
		sections[1] = { columns = columns, rows = { teleports, portals } }
	end
	local transporters = {}
	for _, itemID in ipairs(items.transporters) do
		if has(state, itemID) then
			transporters[#transporters + 1] = { kind = "item", id = itemID }
		end
	end
	appendRow(sections, transporters)
	return sections
end

-- 身上最高級的營火組，再來是睡袋。
function builders.camp(state, items)
	local sections, entries = {}, {}
	for _, itemID in ipairs(items.campfireKits) do
		if has(state, itemID) then
			entries[1] = { kind = "item", id = itemID }
			break
		end
	end
	if has(state, items.sleepingBag) then
		entries[#entries + 1] = { kind = "item", id = items.sleepingBag, isDisabled = state.isResting }
	end
	appendRow(sections, entries)
	return sections
end

-- 先是主要專業一段，再來是次要技能一段；沒有東西的那段不加。
function builders.professions(state, items)
	local sections, primary, secondary = {}, {}, {}
	for _, profession in ipairs(state.professions) do
		local row = items.secondarySkillLines[profession.skillLine] and secondary or primary
		row[#row + 1] = {
			kind = profession.spellID and "spell" or "profession",
			id = profession.spellID or profession.skillLine,
			icon = profession.icon,
			name = profession.name,
			skillLine = profession.skillLine,
			opensWindow = true,
		}
	end
	appendRow(sections, primary)
	appendRow(sections, secondary)
	return sections
end

---一個面板現在要放的按鈕。
---@param key string 內容的鍵；不認得的當成沒有按鈕
---@param state DenebPlayerState
---@return DenebSection[] sections 一顆都沒有時是空的
function PanelContents.build(key, state)
	local build = builders[key]
	return build and build(state, private.PanelItems) or {}
end
