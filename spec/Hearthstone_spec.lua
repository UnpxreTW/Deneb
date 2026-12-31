-- SPDX-FileCopyrightText: 2026 Unpxre (GitHub: UnpxreTW)
-- SPDX-License-Identifier: Apache-2.0

local Environment = dofile("spec/helpers/Environment.lua")

local STANDARD, SCARLET = 6948, 284163

local function load()
	local private = {}
	for _, path in ipairs({ "Core/Readability.lua", "Core/Hearthstone.lua" }) do
		assert(loadfile(path))("Deneb", private)
	end
	return private
end

local function counts(values)
	return function(itemID)
		return values[itemID]
	end
end

describe("Hearthstone", function()
	local Hearthstone = load().Hearthstone
	local environment

	before_each(function()
		environment = Environment.new()
		environment:install()
	end)

	after_each(function()
		environment:uninstall()
	end)

	it("只列背包裡有的，普通爐石在前", function()
		assert.are.same({ STANDARD, SCARLET }, Hearthstone.available(counts({ [STANDARD] = 1, [SCARLET] = 1 })))
		assert.are.same({ STANDARD }, Hearthstone.available(counts({ [STANDARD] = 1, [SCARLET] = 0 })))
		assert.are.same({ SCARLET }, Hearthstone.available(counts({ [SCARLET] = 5 })))
		assert.are.same({}, Hearthstone.available(counts({})))
	end)

	it("數量讀不到時不列", function()
		local values = { [STANDARD] = 1, [SCARLET] = Environment.secret(1) }
		assert.are.same({ STANDARD }, Hearthstone.available(counts(values)))
		_G.issecretvalue = function(value)
			return value == 7
		end
		assert.are.same({ SCARLET }, Hearthstone.available(counts({ [STANDARD] = 7, [SCARLET] = 1 })))
	end)

	it("先判斷數量能不能讀，才拿來比較", function()
		local asked = {}
		_G.issecretvalue = function(value)
			asked[#asked + 1] = value
			return false
		end
		assert.are.same({}, Hearthstone.available(counts({ [STANDARD] = 0, [SCARLET] = -1 })))
		assert.are.same({ 0, -1 }, asked)
	end)

	it("可以選的只有普通爐石與血色爐石", function()
		assert.is_true(Hearthstone.isCandidate(STANDARD))
		assert.is_true(Hearthstone.isCandidate(SCARLET))
		for _, value in ipairs({ 284164, "6948", false }) do
			assert.is_false(Hearthstone.isCandidate(value))
		end
		assert.is_false(Hearthstone.isCandidate(nil))
	end)

	it("沒選過時普通爐石優先，沒有它就用第一顆有的，一顆都沒有仍是普通爐石，都不算退回", function()
		assert.are.same({ STANDARD, false }, { Hearthstone.resolve(nil, { STANDARD, SCARLET }) })
		assert.are.same({ SCARLET, false }, { Hearthstone.resolve(nil, { SCARLET }) })
		assert.are.same({ SCARLET, false }, { Hearthstone.resolve(nil, { SCARLET, 1 }) })
		assert.are.same({ STANDARD, false }, { Hearthstone.resolve(nil, {}) })
	end)

	it("選了普通爐石就是它，身上沒有也不換成別顆", function()
		assert.are.same({ STANDARD, false }, { Hearthstone.resolve(STANDARD, { SCARLET }) })
		assert.are.same({ STANDARD, false }, { Hearthstone.resolve(STANDARD, {}) })
	end)

	it("選的能用就用，不能用就退回普通爐石", function()
		assert.are.same({ SCARLET, false }, { Hearthstone.resolve(SCARLET, { STANDARD, SCARLET }) })
		assert.are.same({ STANDARD, true }, { Hearthstone.resolve(SCARLET, { STANDARD }) })
	end)
end)
