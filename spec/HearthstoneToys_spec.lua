-- SPDX-FileCopyrightText: 2026 Unpxre (GitHub: UnpxreTW)
-- SPDX-License-Identifier: Apache-2.0

describe("HearthstoneToys", function()
	local private = {}
	assert(loadfile("Data/HearthstoneToys.lua"))("Deneb", private)

	it("依序是要塞爐石、達拉然爐石與個人的亞肯提納之鑰", function()
		assert.are.same({ 110560, 140192, 253629 }, private.HearthstoneToys)
	end)
end)
