-- SPDX-FileCopyrightText: 2026 Unpxre (GitHub: UnpxreTW)
-- SPDX-License-Identifier: Apache-2.0

-- 遊戲選單旁可以放的內容、各自的大小與預設位置，兩個客戶端各一套。圖示大小與一行最多幾個也在這裡，要改只改這裡。

---@type string, DenebNamespace
local _, private = ...

---@class DenebContent
---@field key string
---@field size 1|2|3 小、中、大；也是在側邊佔的格數
---@field default DenebSpot 這個客戶端的預設位置
---@field iconSize number
---@field columns integer 一行最多幾個；畫面放不下時會更少

-- 每個客戶端各寫大小、預設放哪一邊、從第幾格開始；沒有寫某個客戶端，就是那個客戶端沒有這個內容。
local ALL = {
	{ key = "hearthstone", columns = 8, retail = { 1, "left", 1 }, forever = { 1, "left", 1 } },
	{ key = "expansion", columns = 8, retail = { 1, "right", 3 }, forever = { 3, "bottom", 1 } },
	{ key = "otherTravel", columns = 16, retail = { 3, "bottom", 1 } },
	{ key = "season", columns = 8, retail = { 2, "right", 1 } },
	{ key = "camp", columns = 8, forever = { 1, "right", 3 } },
	{ key = "professions", columns = 8, retail = { 1, "left", 3 }, forever = { 1, "right", 1 } },
}

local ICON_SIZE = 36

local client = private.Client.isForever() and "forever" or "retail"

---這個客戶端有的內容。順序是列給玩家選的順序，也是存檔有衝突時誰先放。
---@type DenebContent[]
private.Contents = {}
for _, content in ipairs(ALL) do
	local setting = content[client]
	if setting then
		private.Contents[#private.Contents + 1] = {
			key = content.key,
			size = setting[1],
			default = { area = setting[2], index = setting[3] },
			iconSize = ICON_SIZE,
			columns = content.columns,
		}
	end
end
