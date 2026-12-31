-- SPDX-FileCopyrightText: 2026 Unpxre (GitHub: UnpxreTW)
-- SPDX-License-Identifier: Apache-2.0

local Environment = dofile("spec/helpers/Environment.lua")

local function load()
	local private = {
		Locale = {
			text = function(key)
				return key
			end,
		},
	}
	for _, path in ipairs({
		"Core/Readability.lua",
		"Core/Hearthstone.lua",
		"Data/PanelItems.lua",
		"Core/PanelContents.lua",
	}) do
		assert(loadfile(path))("Deneb", private)
	end
	return private.PanelContents
end

local function setOf(...)
	local result = {}
	for _, value in ipairs({ ... }) do
		result[value] = true
	end
	return result
end

-- 什麼都沒有的角色，再換掉要測的部分。物品寫 true 是一個，也可以寫數量。
local function player(changes)
	local spells, items = changes.spells or {}, changes.items or {}
	return {
		hearthstone = changes.hearthstone,
		isResting = changes.isResting == true,
		professions = changes.professions or {},
		isSpellKnown = function(spellID)
			assert(type(spellID) == "number", "法術編號不是數字")
			return spells[spellID] == true
		end,
		countOf = function(itemID)
			local count = items[itemID]
			return count == true and 1 or count or 0
		end,
	}
end

-- 每一段寫成「欄數:列/列」，列裡依欄寫編號，空的欄寫減號。
local function describeSections(sections)
	local result = {}
	for index, section in ipairs(sections) do
		local rows = {}
		for rowIndex, row in ipairs(section.rows) do
			local cells = {}
			for column = 1, section.columns do
				cells[column] = row[column] and tostring(row[column].id) or "-"
			end
			rows[rowIndex] = table.concat(cells, ",")
		end
		result[index] = section.columns .. ":" .. table.concat(rows, "/")
	end
	return result
end

describe("PanelContents", function()
	local PanelContents = load()
	local environment

	before_each(function()
		environment = Environment.new()
		environment:install()
	end)

	after_each(function()
		environment:uninstall()
	end)

	local function build(key, changes)
		return describeSections(PanelContents.build(key, player(changes)))
	end

	it("一顆都沒有的面板是空的，不認得的內容也是空的", function()
		for _, key in ipairs({ "hearthstone", "expansion", "camp", "professions", "season" }) do
			assert.are.same({}, PanelContents.build(key, player({})))
		end
	end)

	it("爐石第一排是選的那顆，職業傳送在第二排", function()
		local both = setOf(6948, 284163)
		assert.are.same({ "1:6948" }, build("hearthstone", { items = both }))
		assert.are.same({ "1:284163" }, build("hearthstone", { items = both, hearthstone = 284163 }))
		assert.are.same({ "1:6948", "1:556" }, build("hearthstone", { items = both, spells = setOf(556) }))
		assert.are.same({ "1:6948", "1:18960" }, build("hearthstone", { items = both, spells = setOf(18960) }))
	end)

	it("選的爐石不在身上時用普通爐石，普通的也沒有就不列", function()
		assert.are.same({ "1:6948" }, build("hearthstone", { items = setOf(6948), hearthstone = 284163 }))
		assert.are.same({ "1:556" }, build("hearthstone", { hearthstone = 284163, spells = setOf(556) }))
	end)

	it("身上只有血色爐石時，沒選過就用它，選了普通爐石就不列", function()
		assert.are.same({ "1:284163" }, build("hearthstone", { items = setOf(284163) }))
		assert.are.same({}, build("hearthstone", { items = setOf(284163), hearthstone = 6948 }))
	end)

	it("法師的傳送與傳送門上下對齊同一個城市，都沒學的城市不佔欄", function()
		local spells = setOf(3561, 10059, 3567, 1297659, 11420)
		assert.are.same({ "4:3561,3567,-,1297659/10059,-,11420,-" }, build("expansion", { spells = spells }))
	end)

	it("七個城市都會時一列七個；只會傳送或只會傳送門時只有那一列有東西", function()
		local teleports = { 3561, 3562, 3565, 3567, 3563, 3566, 1297659 }
		local portals = { 10059, 11416, 11419, 11417, 11418, 11420 }
		local result = build("expansion", { spells = setOf(unpack(teleports)) })
		assert.are.same({ "7:3561,3562,3565,3567,3563,3566,1297659/-,-,-,-,-,-,-" }, result)
		result = build("expansion", { spells = setOf(unpack(portals)) })
		assert.are.same({ "6:-,-,-,-,-,-/10059,11416,11419,11417,11418,11420" }, result)
		local everything = setOf(unpack(teleports))
		for _, portal in ipairs(portals) do
			everything[portal] = true
		end
		assert.are.same(
			{ "7:3561,3562,3565,3567,3563,3566,1297659/10059,11416,11419,11417,11418,11420,-" },
			build("expansion", { spells = everything })
		)
	end)

	it("疊上城市的縮寫，傳送與傳送門用同一個", function()
		local rows = PanelContents.build("expansion", player({ spells = setOf(3562, 11416) }))[1].rows
		assert.are.same({ kind = "spell", id = 3562, label = "ironforgeShort" }, rows[1][1])
		assert.are.same({ kind = "spell", id = 11416, label = "ironforgeShort" }, rows[2][1])
	end)

	it("三個傳送器另外一排，身上有的才列", function()
		local items = setOf(18984, 260823)
		assert.are.same({ "2:18984,260823" }, build("expansion", { items = items }))
		assert.are.same({ "1:3561/-", "2:18984,260823" }, build("expansion", { items = items, spells = setOf(3561) }))
	end)

	it("營火只放身上最高級的，睡袋排在後面", function()
		assert.are.same({ "1:279961" }, build("camp", { items = setOf(279981, 279961) }))
		assert.are.same({ "2:279974,211527" }, build("camp", { items = setOf(279974, 279961, 279981, 211527) }))
		assert.are.same({ "1:211527" }, build("camp", { items = setOf(211527) }))
		assert.are.same({ "1:279981" }, build("camp", { items = { [279981] = 5 } }))
	end)

	it("在休息區時只有睡袋標成不能用", function()
		local items = setOf(279981, 211527)
		local row = PanelContents.build("camp", player({ items = items, isResting = true }))[1].rows[1]
		assert.is_nil(row[1].isDisabled)
		assert.is_true(row[2].isDisabled)
		row = PanelContents.build("camp", player({ items = items }))[1].rows[1]
		assert.is_false(row[2].isDisabled)
	end)

	it("主要專業一排、次要技能一排，看技能編號不看順序；只有一種時不留空排", function()
		local function learn(...)
			local professions = {}
			for index, skillLine in ipairs({ ... }) do
				professions[index] = { spellID = skillLine * 10, skillLine = skillLine, name = "", icon = 1 }
			end
			return build("professions", { professions = professions })
		end
		assert.are.same({ "2:1710,1970", "4:1850,1290,3560,1420" }, learn(185, 171, 129, 197, 356, 142))
		assert.are.same({ "1:3330" }, learn(333))
		assert.are.same({ "1:1850" }, learn(185))
		for _, skillLine in ipairs({ 164, 165, 171, 182, 186, 197, 202, 333, 393 }) do
			assert.are.same({ "1:" .. skillLine * 10, "1:1290" }, learn(129, skillLine))
		end
	end)

	it("專業標明會開視窗，沒有法術能開的也列；其他的不標", function()
		local professions = {
			{ spellID = 5, skillLine = 164, name = "鍛造", icon = 1 },
			{ skillLine = 182, name = "草藥學", icon = 2 },
		}
		local row = PanelContents.build("professions", player({ professions = professions }))[1].rows[1]
		assert.are.same({
			{ kind = "spell", id = 5, opensWindow = true, skillLine = 164, name = "鍛造", icon = 1 },
			{ kind = "profession", id = 182, opensWindow = true, skillLine = 182, name = "草藥學", icon = 2 },
		}, row)
		row = PanelContents.build("hearthstone", player({ items = setOf(6948) }))[1].rows[1]
		assert.are.same({ { kind = "item", id = 6948 } }, row)
	end)

	it("數量讀不到時當成沒有", function()
		local state = player({})
		state.countOf = function()
			return nil
		end
		assert.are.same({}, PanelContents.build("camp", state))
		_G.issecretvalue = function(value)
			return value == 7
		end
		state.countOf = function(itemID)
			return itemID == 211527 and 1 or 7
		end
		assert.are.same({ "1:211527" }, describeSections(PanelContents.build("camp", state)))
	end)

	it("先判斷數量能不能讀，才拿來比較", function()
		local asked = {}
		_G.issecretvalue = function(value)
			asked[#asked + 1] = value
			return false
		end
		assert.are.same({}, build("camp", {}))
		assert.are.same({ 0, 0, 0, 0 }, asked)
	end)
end)
