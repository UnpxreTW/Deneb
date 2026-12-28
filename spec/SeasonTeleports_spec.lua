-- SPDX-FileCopyrightText: 2026 Unpxre (GitHub: UnpxreTW)
-- SPDX-License-Identifier: Apache-2.0

local function load(teleports)
	local private = {}
	assert(loadfile("Data/KeystoneTeleports.lua"))("Deneb", private)
	private.KeystoneTeleports = teleports or private.KeystoneTeleports
	assert(loadfile("Core/SeasonTeleports.lua"))("Deneb", private)
	return private.SeasonTeleports, private.KeystoneTeleports
end

local function returns(value)
	return function()
		return value
	end
end

local function knows(...)
	local known = {}
	for _, spellID in ipairs({ ... }) do
		known[spellID] = true
	end
	return function(spellID)
		return known[spellID] == true
	end
end

describe("SeasonTeleports", function()
	-- 1 一個法術；2 兩個法術；3 和 4 是同一個副本的兩個編號。
	local SeasonTeleports = load({ [1] = { 10 }, [2] = { 21, 20 }, [3] = { 30 }, [4] = { 30 } })

	it("照遊戲清單的順序列出，標明學會沒有", function()
		assert.are.same({
			status = "ready",
			teleports = {
				{ spellID = 30, isKnown = false, mapIDs = { 3 } },
				{ spellID = 10, isKnown = true, mapIDs = { 1 } },
			},
			missing = {},
		}, SeasonTeleports.build(returns({ 3, 1 }), knows(10)))
	end)

	it("有兩個法術時用學會的那一個，都沒學會用第一個", function()
		local function second(...)
			return SeasonTeleports.build(returns({ 2 }), knows(...)).teleports
		end
		assert.are.same({ { spellID = 20, isKnown = true, mapIDs = { 2 } } }, second(20))
		assert.are.same({ { spellID = 21, isKnown = true, mapIDs = { 2 } } }, second(21))
		assert.are.same({ { spellID = 21, isKnown = false, mapIDs = { 2 } } }, second())
	end)

	it("兩個編號共用一個法術時只列一次", function()
		local result = SeasonTeleports.build(returns({ 4, 1, 3 }), knows())
		assert.are.equal(2, #result.teleports)
		assert.are.same({ 4, 3 }, result.teleports[1].mapIDs)
	end)

	it("對照表沒有的另外列出，其他照常", function()
		local result = SeasonTeleports.build(returns({ 99, 1, 98 }), knows())
		assert.are.same({ 99, 98 }, result.missing)
		assert.are.equal(1, #result.teleports)
		assert.are.equal("ready", result.status)
	end)

	it("清單裡重複的編號只算一次", function()
		local result = SeasonTeleports.build(returns({ 1, 99, 1, 99 }), knows())
		assert.are.same({ 1 }, result.teleports[1].mapIDs)
		assert.are.same({ 99 }, result.missing)
	end)

	it("清單是空的時回傳 pending", function()
		local expected = { status = "pending", teleports = {}, missing = {} }
		assert.are.same(expected, SeasonTeleports.build(returns({}), knows()))
		assert.are.same(expected, SeasonTeleports.build(returns(nil), knows()))
	end)

	it("客戶端沒有這個函式時回傳 unavailable", function()
		local expected = { status = "unavailable", teleports = {}, missing = {} }
		assert.are.same(expected, SeasonTeleports.build(nil, knows()))
	end)
end)

describe("鑰石地城的對照表", function()
	local SeasonTeleports, teleports = load()

	it("12.1 第 2 季的八個都查得到，各是一個法術", function()
		local result = SeasonTeleports.build(returns({ 588, 586, 249, 587, 399, 250, 584, 585 }), knows())
		local spellIDs = {}
		for index, teleport in ipairs(result.teleports) do
			spellIDs[index] = teleport.spellID
		end
		assert.are.same({}, result.missing)
		assert.are.same({ 1286812, 1286807, 1286831, 1286809, 393256, 1286828, 1286801, 1286804 }, spellIDs)
	end)

	it("有兩個法術的地城，兩個都收，技能表有的在前", function()
		assert.are.same({ 467555, 467553 }, teleports[247])
		assert.are.same({ 464256, 445418 }, teleports[353])
		assert.are.same({ 159898, 1254557 }, teleports[161])
		assert.are.same({ 445440, 467546 }, teleports[506])
	end)

	it("每一列都是不重複的正整數", function()
		local count = 0
		for mapID, spellIDs in pairs(teleports) do
			count = count + 1
			assert.is_true(mapID > 0 and #spellIDs > 0)
			for _, spellID in ipairs(spellIDs) do
				assert.is_true(spellID > 0 and spellID % 1 == 0)
			end
			assert.are_not.equal(spellIDs[1], spellIDs[2])
		end
		assert.are.equal(81, count)
	end)
end)
