-- SPDX-FileCopyrightText: 2026 Unpxre (GitHub: UnpxreTW)
-- SPDX-License-Identifier: Apache-2.0

local Environment = dofile("spec/helpers/Environment.lua")

-- 命名空間是空的：引用到插件的其他部分就會出錯。
local function load()
	local private = {}
	assert(loadfile("Shared/PixelGrid.lua"))("Deneb", private)
	return private.PixelGrid
end

local function regionAt(scale)
	return {
		scale = scale,
		GetEffectiveScale = function(self)
			return self.scale
		end,
	}
end

describe("PixelGrid", function()
	local PixelGrid = load()
	local environment

	before_each(function()
		environment = Environment.new()
		environment:install()
	end)

	after_each(function()
		environment:uninstall()
	end)

	it("縮放或解析度改變的事件都列出來", function()
		local events = { unpack(PixelGrid.EVENTS) }
		table.sort(events)
		assert.are.same({ "DISPLAY_SIZE_CHANGED", "UI_SCALE_CHANGED" }, events)
	end)

	it("一個像素的長度隨螢幕高度與框的縮放改變", function()
		-- 螢幕高度、縮放、一個像素是幾個介面單位。
		for _, case in ipairs({
			{ 768, 1, 1 },
			{ 768, 0.5, 2 },
			{ 768, 2, 0.5 },
			{ 1536, 1, 0.5 },
			{ 1536, 0.625, 0.8 },
			{ 384, 1, 2 },
			{ 384, 0.25, 8 },
		}) do
			environment.physicalHeight = case[1]
			assert.is.near(case[3], PixelGrid.pixel(regionAt(case[2])), 1e-9)
		end
	end)

	it("座標與長度取到最近的像素，可能變大也可能變小", function()
		environment.physicalHeight = 1536
		local round = PixelGrid.rounder(regionAt(0.625))
		-- 一個像素是 0.8 個單位。
		for _, case in ipairs({
			{ 0, 0 },
			{ 8, 8 },
			{ 8.3, 8 },
			{ 8.5, 8.8 },
			{ 100.1, 100 },
			{ 100.7, 100.8 },
			{ -8.3, -8 },
			{ -8.5, -8.8 },
		}) do
			assert.is.near(case[2], round(case[1]), 1e-9)
		end
	end)

	it("不到半個像素的長度取成 0，不補成一個像素", function()
		local round = PixelGrid.rounder(regionAt(1))
		assert.are.equal(0, round(0.4))
		assert.are.equal(1, round(0.6))
	end)

	it("每個框用自己的縮放", function()
		local roundLarge, roundSmall = PixelGrid.rounder(regionAt(0.25)), PixelGrid.rounder(regionAt(1))
		assert.are.equal(4, roundLarge(5))
		assert.are.equal(5, roundSmall(5))
	end)

	it("縮放改變後重新取得的函式用新的縮放", function()
		local region = regionAt(1)
		assert.are.equal(5, PixelGrid.rounder(region)(5))
		region.scale = 0.25
		assert.are.equal(4, PixelGrid.rounder(region)(5))
		assert.are.equal(4, PixelGrid.pixel(region))
	end)
end)
