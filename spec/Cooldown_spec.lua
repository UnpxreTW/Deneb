-- SPDX-FileCopyrightText: 2026 Unpxre (GitHub: UnpxreTW)
-- SPDX-License-Identifier: Apache-2.0

local Environment = dofile("spec/helpers/Environment.lua")

local function load()
	local private = {}
	assert(loadfile("Core/Readability.lua"))("Deneb", private)
	assert(loadfile("Core/Cooldown.lua"))("Deneb", private)
	return private.Cooldown
end

describe("Cooldown", function()
	local Cooldown = load()
	local environment

	before_each(function()
		environment = Environment.new()
		environment:install()
	end)

	after_each(function()
		environment:uninstall()
	end)

	it("算出剩餘秒數", function()
		assert.are.equal(1200, Cooldown.remaining(100, 1800, 700))
	end)

	it("已經結束或沒有冷卻時為 0", function()
		assert.are.equal(0, Cooldown.remaining(100, 1800, 5000))
		assert.are.equal(0, Cooldown.remaining(0, 0, 700))
	end)

	it("公共冷卻不算，比它長的才算", function()
		assert.are.equal(0, Cooldown.remaining(700, 1.5, 700))
		assert.are.equal(2, Cooldown.remaining(700, 2, 700))
	end)

	it("開始時刻在未來時不超過整段長度", function()
		assert.are.equal(60, Cooldown.remaining(900, 60, 700))
	end)

	it("任何一個值受限制或缺少時為 nil", function()
		local secret = Environment.secret(1)
		assert.is_nil(Cooldown.remaining(secret, 60, 700))
		assert.is_nil(Cooldown.remaining(700, secret, 700))
		assert.is_nil(Cooldown.remaining(nil, 60, 700))
		assert.is_nil(Cooldown.remaining(700, nil, 700))
		assert.is_nil(Cooldown.remaining(700, 60, nil))
	end)

	it("受限制的數字外表和一般數字一樣，也要擋下", function()
		for _, restricted in ipairs({ 100, 1800, 700 }) do
			_G.issecretvalue = function(value)
				return value == restricted
			end
			assert.is_nil(Cooldown.remaining(100, 1800, 700))
		end
	end)
end)
