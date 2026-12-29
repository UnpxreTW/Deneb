-- SPDX-FileCopyrightText: 2026 Unpxre (GitHub: UnpxreTW)
-- SPDX-License-Identifier: Apache-2.0

local function load(...)
	local private = {}
	for _, path in ipairs({ ... }) do
		assert(loadfile(path))("Deneb", private)
	end
	return private
end

local function returns(value)
	return function()
		return value
	end
end

local function idsOf(entries)
	local ids = {}
	for index, entry in ipairs(entries) do
		ids[index] = entry.id
	end
	return ids
end

describe("ExpansionGroups", function()
	local private = load("Core/ExpansionGroups.lua", "Data/ItemTeleports.lua")
	local split = private.ExpansionGroups.split
	local entries = {
		{ id = 1, expansion = 11 },
		{ id = 2, expansion = 10 },
		{ id = 3, expansion = 12 },
		{ id = 4, expansion = 11 },
	}

	it("和目前大版本相同的一組，較舊與較新的另一組，順序不變", function()
		local current, others = split(entries, returns(11))
		assert.are.same({ 1, 4 }, idsOf(current))
		assert.are.same({ 2, 3 }, idsOf(others))
	end)

	it("大版本由遊戲決定，換版本時跟著換", function()
		local current, others = split(entries, returns(10))
		assert.are.same({ 2 }, idsOf(current))
		assert.are.same({ 1, 3, 4 }, idsOf(others))
	end)

	it("目前大版本是 0 時照樣分組", function()
		local current, others = split({ { id = 5, expansion = 0 }, { id = 6, expansion = 1 } }, returns(0))
		assert.are.same({ 5 }, idsOf(current))
		assert.are.same({ 6 }, idsOf(others))
	end)

	it("沒有函式或回傳的不是數字時，全部算目前版本", function()
		for _, getExpansionLevel in ipairs({ returns(nil), returns("11"), false }) do
			local current, others = split(entries, getExpansionLevel or nil)
			assert.are.same({ 1, 2, 3, 4 }, idsOf(current))
			assert.are.same({}, others)
		end
	end)

	it("大版本是 11 時，目前版本的道具是這四件", function()
		local current, others = split(private.ItemTeleports, returns(11))
		assert.are.same({ 248485, 266370, 276371, 252607 }, idsOf(current))
		assert.are.equal(#private.ItemTeleports - 4, #others)
	end)
end)

describe("傳送道具", function()
	local itemTeleports = load("Data/ItemTeleports.lua").ItemTeleports

	it("每一件都有大版本與用法，編號不重複", function()
		local KINDS = { toy = true, item = true, equipment = true, consumable = true }
		local seen = {}
		for _, entry in ipairs(itemTeleports) do
			assert.is_nil(seen[entry.id])
			seen[entry.id] = true
			assert.is_true(entry.id > 0 and entry.id % 1 == 0)
			assert.is_true(entry.expansion >= 0 and entry.expansion <= 11 and entry.expansion % 1 == 0)
			assert.is_true(KINDS[entry.kind])
		end
		assert.are.equal(80, #itemTeleports)
	end)

	it("抽查四種用法的道具，大版本與用法都對", function()
		local byID = {}
		for _, entry in ipairs(itemTeleports) do
			byID[entry.id] = entry
		end
		assert.are.same({ id = 64457, expansion = 3, kind = "toy" }, byID[64457])
		assert.are.same({ id = 172924, expansion = 8, kind = "toy" }, byID[172924])
		assert.are.same({ id = 40585, expansion = 2, kind = "equipment" }, byID[40585])
		assert.are.same({ id = 252607, expansion = 11, kind = "consumable" }, byID[252607])
		assert.are.same({ id = 37863, expansion = 2, kind = "item" }, byID[37863])
	end)

	it("不收另外處理的三件", function()
		for _, entry in ipairs(itemTeleports) do
			assert.is_true(entry.id ~= 110560 and entry.id ~= 140192 and entry.id ~= 253629)
		end
	end)
end)
