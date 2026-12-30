-- SPDX-FileCopyrightText: 2026 Unpxre (GitHub: UnpxreTW)
-- SPDX-License-Identifier: Apache-2.0

-- 照 toc 的順序載入全部的檔，確認載入時不出錯、只多出一個全域表，
-- 並檢查版本常數、`IsShown()` 與客戶端判斷。

local function tocFiles()
	local files = {}
	for rawLine in io.lines("Deneb.toc") do
		local line = string.match(rawLine, "^%s*(.-)%s*$")
		if line ~= "" and string.sub(line, 1, 1) ~= "#" then
			files[#files + 1] = line
		end
	end
	return files
end

local function tocVersion()
	for line in io.lines("Deneb.toc") do
		local version = string.match(line, "^## Version: (.*)$")
		if version then
			return version
		end
	end
	return nil
end

describe("整支插件", function()
	local private, added
	local original = _G.GetBuildInfo

	before_each(function()
		_G.GetBuildInfo = function()
			return "", "", "", 120107
		end
		local before = {}
		for name in pairs(_G) do
			before[name] = true
		end
		private = {}
		for _, path in ipairs(tocFiles()) do
			assert(loadfile(path))("Deneb", private)
		end
		added = {}
		for name in pairs(_G) do
			if not before[name] then
				added[#added + 1] = name
			end
		end
	end)

	after_each(function()
		_G.Deneb, _G.GetBuildInfo = nil, original
	end)

	it("只多出全域表 Deneb", function()
		assert.are.same({ "Deneb" }, added)
	end)

	it("版本常數與 toc 寫的相同", function()
		assert.are.equal("0.1.0", _G.Deneb.VERSION)
		assert.are.equal(tocVersion(), _G.Deneb.VERSION)
	end)

	it("照 toc 載入後有客戶端判斷", function()
		assert.are.equal("function", type(private.Client.isForever))
	end)

	it("面板還沒建立時回報沒有顯示", function()
		assert.is_false(_G.Deneb.API.IsShown())
		private.isPanelShown = true
		assert.is_true(_G.Deneb.API.IsShown())
	end)
end)

describe("Client", function()
	local original = _G.GetBuildInfo

	after_each(function()
		_G.GetBuildInfo = original
	end)

	local function isForever(interfaceVersion)
		_G.GetBuildInfo = function()
			return "", "", "", interfaceVersion
		end
		local private = {}
		assert(loadfile("Core/Client.lua"))("Deneb", private)
		return private.Client.isForever()
	end

	it("依介面版號分辨兩個客戶端", function()
		assert.is_true(isForever(16000))
		assert.is_true(isForever(16001))
		assert.is_true(isForever(19999))
		assert.is_false(isForever(15999))
		assert.is_false(isForever(20000))
		assert.is_false(isForever(120107))
		assert.is_false(isForever(nil))
	end)
end)
