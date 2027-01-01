-- SPDX-FileCopyrightText: 2026 Unpxre (GitHub: UnpxreTW)
-- SPDX-License-Identifier: Apache-2.0

-- 測試用的假遊戲環境：受限制值、遊戲語言與螢幕的像素。

---@class DenebTestEnvironment
---@field saved table<string, { value: any }> 裝上前的全域
---@field locale string `GetLocale()` 回傳的語言代碼
---@field physicalHeight integer 螢幕高幾個像素
local Environment = {}
Environment.__index = Environment

local MANAGED_GLOBALS = {
	"GetLocale",
	"PixelUtil",
	"issecretvalue",
}

local secrets = setmetatable({}, { __mode = "k" })

local function forbidden()
	error("對受限制值做了運算")
end

---做出一個受限制值：運算、大小比較、兩個受限制值相比、串接、取長度、取欄位都拋錯。
---
---Note: 判真假、與其他型別或自己做 `==`、當 table 的鍵，在 Lua 5.1 都無法攔截。
---@param hidden any
---@return userdata
function Environment.secret(hidden)
	local value = newproxy(true)
	local metatable = getmetatable(value)
	for _, event in ipairs({ "__add", "__sub", "__mul", "__div", "__mod", "__unm", "__eq", "__lt", "__le" }) do
		metatable[event] = forbidden
	end
	metatable.__concat = forbidden
	metatable.__len = forbidden
	metatable.__index = forbidden
	secrets[value] = { hidden = hidden }
	return value
end

---@param value any
---@return boolean
function Environment.isSecret(value)
	return secrets[value] ~= nil
end

---@return DenebTestEnvironment
function Environment.new()
	return setmetatable({ saved = {}, locale = "zhTW", physicalHeight = 768 }, Environment)
end

function Environment:install()
	for _, name in ipairs(MANAGED_GLOBALS) do
		self.saved[name] = { value = _G[name] }
		_G[name] = nil
	end
	_G.issecretvalue = Environment.isSecret
	_G.GetLocale = function()
		return self.locale
	end
	-- 畫面固定高 768 個單位；長度取到最近的像素，給了 `minimum` 就至少那麼多個像素。
	--
	-- Note: 沒有模擬兩種輸入：負值又給 `minimum`，以及負值剛好落在兩個像素正中間。
	_G.PixelUtil = {
		GetNearestPixelSize = function(size, scale, minimum)
			local unitsPerPixel = 768 / self.physicalHeight
			local pixels = math.floor(size * scale / unitsPerPixel + 0.5)
			return math.max(pixels, minimum or -math.huge) * unitsPerPixel / scale
		end,
	}
end

function Environment:uninstall()
	for _, name in ipairs(MANAGED_GLOBALS) do
		_G[name] = self.saved[name].value
	end
end

return Environment
