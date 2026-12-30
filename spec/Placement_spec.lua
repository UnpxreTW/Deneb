-- SPDX-FileCopyrightText: 2026 Unpxre (GitHub: UnpxreTW)
-- SPDX-License-Identifier: Apache-2.0

local function load(contents)
	local private = {}
	-- 規則和實際的大小分開驗：這裡用自己的內容表，三種大小都有。
	private.Contents = contents
		or {
			{ key = "large", size = 3 },
			{ key = "medium", size = 2 },
			{ key = "small", size = 1 },
			{ key = "tiny", size = 1 },
		}
	assert(loadfile("Core/Placement.lua"))("Deneb", private)
	return private.Placement
end

local function at(area, index)
	return { area = area, index = index }
end

local function available(choices)
	local result = {}
	for _, choice in ipairs(choices) do
		if choice.isAvailable then
			result[#result + 1] = choice.key
		end
	end
	return result
end

describe("Placement 的側邊", function()
	local Placement = load()

	it("空的一側放得下每一種，大的一律從第一格開始", function()
		for index = 1, 3 do
			assert.are.same({ "large", "medium", "small", "tiny" }, available(Placement.choices({}, "left", index)))
			assert.are.same({ large = at("left", 1) }, Placement.choose({}, "left", index, "large"))
		end
	end)

	it("中的從點的那一格往下放，最下面一格往上放", function()
		assert.are.same({ medium = at("right", 1) }, Placement.choose({}, "right", 1, "medium"))
		assert.are.same({ medium = at("right", 2) }, Placement.choose({}, "right", 2, "medium"))
		assert.are.same({ medium = at("right", 2) }, Placement.choose({}, "right", 3, "medium"))
	end)

	it("往下被擋住時往上放", function()
		local placements = { small = at("left", 3) }
		local result = Placement.choose(placements, "left", 2, "medium")
		assert.are.same({ small = at("left", 3), medium = at("left", 1) }, result)
	end)

	it("放不下的不能選，選了回傳 nil", function()
		local placements = { small = at("left", 2) }
		assert.are.same({ "small", "tiny" }, available(Placement.choices(placements, "left", 1)))
		assert.is_nil(Placement.choose(placements, "left", 1, "medium"))
		assert.is_nil(Placement.choose(placements, "left", 3, "large"))
	end)

	it("原本的內容讓出來的格可以用", function()
		local placements = { small = at("left", 1) }
		assert.are.same({ large = at("left", 1) }, Placement.choose(placements, "left", 1, "large"))
		placements = { medium = at("left", 2) }
		assert.are.same({ small = at("left", 2) }, Placement.choose(placements, "left", 2, "small"))
	end)

	it("同一個內容只在一個地方，放到別處就從原處搬走", function()
		local placements = { small = at("left", 1), tiny = at("right", 1) }
		assert.are.same({ small = at("right", 3), tiny = at("right", 1) }, Placement.choose(placements, "right", 3, "small"))
		assert.are.same({ small = at("right", 1) }, Placement.choose(placements, "right", 1, "small"))
	end)

	it("同一側搬動時，自己原本佔的格算空的", function()
		local placements = { medium = at("left", 1) }
		assert.are.same({ medium = at("left", 2) }, Placement.choose(placements, "left", 3, "medium"))
	end)

	it("選原本的內容不變，清空只拿掉那一個", function()
		local placements = { medium = at("left", 2), small = at("left", 1) }
		assert.are.same(placements, Placement.choose(placements, "left", 3, "medium"))
		local alone = { medium = at("left", 1) }
		assert.are.same(alone, Placement.choose(alone, "left", 2, "medium"))
		assert.are.same({ small = at("left", 1) }, Placement.choose(placements, "left", 3, nil))
		assert.are.same({ medium = at("left", 2), small = at("left", 1) }, placements)
		-- 結果是另一份，改它不影響傳進來的。
		assert.are_not.equal(placements.small, Placement.choose(placements, "left", 3, nil).small)
	end)

	it("標出現在放的是哪一個", function()
		local choices = Placement.choices({ medium = at("left", 2) }, "left", 3)
		assert.is_false(choices[1].isSelected)
		assert.is_true(choices[2].isSelected)
	end)
end)

describe("Placement 的底部", function()
	local Placement = load()

	it("小的放左右，各佔一格", function()
		local placements = Placement.choose({}, "bottom", 2, "small")
		assert.are.same({ small = at("bottom", 2) }, placements)
		placements = Placement.choose(placements, "bottom", 1, "tiny")
		assert.are.same({ small = at("bottom", 2), tiny = at("bottom", 1) }, placements)
	end)

	it("中的和大的都佔滿整排", function()
		for _, key in ipairs({ "medium", "large" }) do
			for index = 1, 2 do
				assert.are.same({ [key] = at("bottom", 1) }, Placement.choose({}, "bottom", index, key))
			end
		end
	end)

	it("旁邊有小的時，中的和大的放不下", function()
		local placements = { small = at("bottom", 1) }
		assert.are.same({ "small", "tiny" }, available(Placement.choices(placements, "bottom", 2)))
		assert.are.same({ "large", "medium", "small", "tiny" }, available(Placement.choices(placements, "bottom", 1)))
	end)

	it("放不下的寫明原因，放得下的沒有原因", function()
		local function reasons(placements, area, index)
			local result = {}
			for _, choice in ipairs(Placement.choices(placements, area, index)) do
				result[choice.key] = choice.reason
			end
			return result
		end
		assert.are.same(
			{ large = "bottomOccupied", medium = "bottomOccupied" },
			reasons({ small = at("bottom", 1) }, "bottom", 2)
		)
		assert.are.same({ large = "needsThree", medium = "needsTwo" }, reasons({ small = at("left", 2) }, "left", 1))
		assert.are.same({}, reasons({}, "bottom", 1))
	end)

	it("底部整排都空時，小的放左邊，中的和大的佔整排", function()
		assert.are.same({ small = at("bottom", 1) }, Placement.choose({}, "bottom", 1, "small"))
		assert.are.same({ medium = at("bottom", 1) }, Placement.choose({}, "bottom", 1, "medium"))
		assert.are.same({ large = at("bottom", 1) }, Placement.choose({}, "bottom", 1, "large"))
	end)
end)

describe("Placement 的區塊", function()
	local Placement = load()

	local function describeBlocks(placements)
		local result = {}
		for _, block in ipairs(Placement.blocks(placements)) do
			result[#result + 1] = block.area .. block.index .. "+" .. block.span .. (block.content or "")
		end
		return result
	end

	it("側邊空的一格一塊，底部整排都空時只有一塊", function()
		assert.are.same(
			{ "left1+1", "left2+1", "left3+1", "right1+1", "right2+1", "right3+1", "bottom1+2" },
			describeBlocks({})
		)
		assert.are.equal("bottom1+1small", describeBlocks({ small = at("bottom", 1) })[7])
		assert.are.equal("bottom2+1", describeBlocks({ small = at("bottom", 1) })[8])
	end)

	it("有內容的一塊佔滿它的格", function()
		assert.are.same(
			{ "left1+3large", "right1+1small", "right2+2medium", "bottom1+1", "bottom2+1tiny" },
			describeBlocks({
				large = at("left", 1),
				small = at("right", 1),
				medium = at("right", 2),
				tiny = at("bottom", 2),
			})
		)
		assert.are.equal("bottom1+2medium", describeBlocks({ medium = at("bottom", 1) })[7])
	end)
end)

describe("Placement 的存檔檢查", function()
	local Placement = load()

	it("合格的保留，回傳另一張表", function()
		local saved = { medium = at("left", 2), small = at("left", 1) }
		local result = Placement.normalize(saved)
		assert.are.same(saved, result)
		assert.are_not.equal(saved.medium, result.medium)
	end)

	it("全部清空也是一種選擇，不補預設", function()
		assert.are.same({}, Placement.normalize({}))
	end)

	it("不認得的內容拿掉，位置壞掉的放到第一個放得下的地方", function()
		assert.are.same(
			{ large = at("left", 1), medium = at("right", 1), small = at("right", 3), tiny = at("bottom", 2) },
			Placement.normalize({
				unknown = at("left", 1),
				large = at("top", 1),
				medium = at("left", 3),
				small = at("left", 1.5),
				tiny = at("bottom", 2),
			})
		)
		assert.are.same(
			{ medium = at("left", 1), small = at("left", 3), tiny = at("right", 1) },
			Placement.normalize({ small = at("left", 0), tiny = "left", medium = at("left", "1") })
		)
	end)

	it("重疊時留內容表排在前面的，另一個先試預設位置、再找空位", function()
		local saved = { large = at("left", 1), small = at("left", 3) }
		assert.are.same({ large = at("left", 1), small = at("right", 1) }, Placement.normalize(saved))
		local withDefault = load({
			{ key = "large", size = 3 },
			{ key = "small", size = 1, default = at("right", 2) },
			{ key = "tiny", size = 1, default = at("right", 2) },
		})
		saved.tiny = at("left", 2)
		assert.are.same(
			{ large = at("left", 1), small = at("right", 2), tiny = at("right", 1) },
			withDefault.normalize(saved)
		)
		-- 指定最先放的那一個；它被清掉時一樣不補。
		assert.are.same(
			{ small = at("right", 2), tiny = at("left", 2) },
			withDefault.normalize({ small = at("left", 2), tiny = at("left", 2) }, "tiny")
		)
		assert.are.same({ tiny = at("left", 2) }, withDefault.normalize({ tiny = at("left", 2) }, "small"))
		-- 最先放的位置壞掉時佔它的預設位置，原本在那裡的讓開。
		assert.are.same(
			{ tiny = at("right", 2), small = at("left", 1) },
			withDefault.normalize({ small = at("right", 2), tiny = at("left", 9) }, "tiny")
		)
	end)

	it("哪裡都放不下時不放", function()
		local full = load({
			{ key = "a", size = 3 },
			{ key = "b", size = 3 },
			{ key = "c", size = 3 },
			{ key = "d", size = 1 },
		})
		local saved = { a = at("left", 1), b = at("right", 1), c = at("bottom", 1), d = at("left", 1) }
		assert.is_nil(full.normalize(saved).d)
	end)

	-- 某個客戶端載入實際的內容表。
	local function loadClient(isForever)
		local private = {
			Client = {
				isForever = function()
					return isForever
				end,
			},
		}
		assert(loadfile("Data/Contents.lua"))("Deneb", private)
		assert(loadfile("Core/Placement.lua"))("Deneb", private)
		return private
	end

	it("兩個客戶端各有自己的內容、大小與一行最多幾個", function()
		local function describeContents(isForever)
			local result = {}
			for index, content in ipairs(loadClient(isForever).Contents) do
				assert.are.equal(36, content.iconSize)
				result[index] = content.key .. " " .. content.size .. " " .. content.columns
			end
			return result
		end
		assert.are.same({ "hearthstone 1 8", "expansion 3 8", "camp 1 8", "professions 1 8" }, describeContents(true))
		assert.are.same(
			{ "hearthstone 1 8", "expansion 1 8", "otherTravel 3 16", "season 2 8", "professions 1 8" },
			describeContents(false)
		)
	end)

	it("沒有存檔時用預設，只放這個客戶端有的內容", function()
		local function defaults(isForever)
			local private = loadClient(isForever)
			assert.are.same(private.Placement.normalize(nil), private.Placement.normalize("壞掉"))
			return private.Placement.normalize(nil)
		end
		assert.are.same({
			hearthstone = at("left", 1),
			professions = at("right", 1),
			camp = at("right", 3),
			expansion = at("bottom", 1),
		}, defaults(true))
		assert.are.same({
			hearthstone = at("left", 1),
			professions = at("left", 3),
			season = at("right", 1),
			expansion = at("right", 3),
			otherTravel = at("bottom", 1),
		}, defaults(false))
	end)
end)
