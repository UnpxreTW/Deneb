-- SPDX-FileCopyrightText: 2026 Unpxre (GitHub: UnpxreTW)
-- SPDX-License-Identifier: Apache-2.0

local Environment = dofile("spec/helpers/Environment.lua")

describe("永恆版的面板項目", function()
	local environment, items

	before_each(function()
		environment = Environment.new()
		environment:install()
		local private = {}
		for _, path in ipairs({ "Core/Locale.lua", "Locales/zhTW.lua", "Data/PanelItems.lua" }) do
			assert(loadfile(path))("Deneb", private)
		end
		items = private.PanelItems
	end)

	after_each(function()
		environment:uninstall()
	end)

	it("一個城市一欄，依序是聯盟三個、部落三個與達拉然", function()
		assert.are.same({
			{ teleport = 3561, portal = 10059, label = "暴風" },
			{ teleport = 3562, portal = 11416, label = "鐵爐" },
			{ teleport = 3565, portal = 11419, label = "達納" },
			{ teleport = 3567, portal = 11417, label = "奧格" },
			{ teleport = 3563, portal = 11418, label = "幽暗" },
			{ teleport = 3566, portal = 11420, label = "雷霆" },
			{ teleport = 1297659, label = "達拉" },
		}, items.cities)
	end)

	it("職業傳送是薩滿與德魯伊各一個，傳送器有三個", function()
		assert.are.same({ 556, 18960 }, items.classTeleports)
		assert.are.same({ 18984, 18986, 260823 }, items.transporters)
	end)

	it("營火組由高級排到低級", function()
		assert.are.same({ 279974, 279961, 279981 }, items.campfireKits)
		assert.are.equal(211527, items.sleepingBag)
	end)

	it("次要技能只有急救、生存技能、烹飪與釣魚", function()
		assert.are.same({ [129] = true, [142] = true, [185] = true, [356] = true }, items.secondarySkillLines)
	end)
end)
