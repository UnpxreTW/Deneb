-- SPDX-FileCopyrightText: 2026 Unpxre (GitHub: UnpxreTW)
-- SPDX-License-Identifier: Apache-2.0

describe("HouseChoice", function()
	local private = {}
	assert(loadfile("Core/HouseChoice.lua"))("Deneb", private)
	local HouseChoice = private.HouseChoice
	local choose = HouseChoice.choose

	local function house(name, neighborhood)
		return { neighborhoodGUID = neighborhood, houseGUID = name, plotID = 7 }
	end

	local first, second, third = house("first", "north"), house("second", "south"), house("third", "south")

	it("用玩家選的那一間，清單順序變了仍是同一間", function()
		for _, houses in ipairs({ { first, second, third }, { third, second, first }, { second, third, first } }) do
			assert.are.same({ status = "ready", house = third, isSelectionMissing = false }, choose(houses, "third", "north"))
		end
	end)

	it("沒選過時用作用中社區的那一間，同社區有兩間時用前面的", function()
		assert.are.same(
			{ status = "ready", house = second, isSelectionMissing = false },
			choose({ first, second, third }, nil, "south")
		)
	end)

	it("沒選過，作用中社區又對不到時，用清單第一間", function()
		assert.are.equal(first, choose({ first, second }, nil, "east").house)
		assert.are.equal(second, choose({ second, first }, nil, nil).house)
	end)

	it("選的那間不在清單時回到預設，並說明選的不見了", function()
		assert.are.same(
			{ status = "ready", house = second, isSelectionMissing = true },
			choose({ first, second }, "gone", "south")
		)
		assert.are.same(
			{ status = "ready", house = first, isSelectionMissing = true },
			choose({ first, second }, "gone", nil)
		)
	end)

	it("缺任一個欄位的房子不能用，選到它時當成不見了", function()
		for _, field in ipairs({ "neighborhoodGUID", "houseGUID", "plotID" }) do
			local broken = house("broken", "south")
			broken[field] = nil
			assert.is_false(HouseChoice.isUsable(broken))
			assert.are.same({ status = "none", isSelectionMissing = false }, choose({ broken }, nil, "south"))
			assert.are.same(
				{ status = "ready", house = first, isSelectionMissing = true },
				choose({ broken, first }, "broken", "south")
			)
		end
	end)

	it("地塊編號是 0 時照樣能用", function()
		local zero = house("zero", "north")
		zero.plotID = 0
		assert.are.equal(zero, choose({ zero }, nil, nil).house)
	end)

	it("沒有房子時不選，還沒收到清單時回傳 pending", function()
		assert.are.same({ status = "none", isSelectionMissing = false }, choose({}, nil, "north"))
		assert.are.same({ status = "none", isSelectionMissing = true }, choose({}, "gone", "north"))
		assert.are.same({ status = "pending", isSelectionMissing = false }, choose(nil, "third", "north"))
	end)

	it("名稱先用房子的，沒有或是空的時用社區的", function()
		assert.are.equal("小屋", HouseChoice.nameOf({ houseName = "小屋", neighborhoodName = "北邊" }))
		assert.are.equal("北邊", HouseChoice.nameOf({ neighborhoodName = "北邊" }))
		assert.are.equal("北邊", HouseChoice.nameOf({ houseName = "", neighborhoodName = "北邊" }))
		assert.is_nil(HouseChoice.nameOf({}))
	end)
end)
