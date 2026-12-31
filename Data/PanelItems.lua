-- SPDX-FileCopyrightText: 2026 Unpxre (GitHub: UnpxreTW)
-- SPDX-License-Identifier: Apache-2.0

-- 永恆版各面板的項目：法術、物品與技能的編號、排法。
--
-- 編號取自遊戲資料表 1.60.1.71619；行尾註解是台服名稱，只供閱讀；
-- 城市那幾列沒有寫，從 `localize` 的鍵可以看出是哪一個城市。
-- 法師城市的達拉然只有傳送、沒有傳送門。

---@type string, DenebNamespace
local _, private = ...

local localize = private.Locale.text

---@class DenebCity
---@field teleport integer
---@field portal? integer
---@field label string 疊在圖示上的縮寫

---@class DenebPanelItems
private.PanelItems = {
	---@type integer[]
	classTeleports = {
		556, -- 星界傳送（薩滿）
		18960, -- 傳送：月光林地（德魯伊）
	},
	---一個城市一欄，傳送在上、傳送門在下。
	---@type DenebCity[]
	cities = {
		{ teleport = 3561, portal = 10059, label = localize("stormwindShort") },
		{ teleport = 3562, portal = 11416, label = localize("ironforgeShort") },
		{ teleport = 3565, portal = 11419, label = localize("darnassusShort") },
		{ teleport = 3567, portal = 11417, label = localize("orgrimmarShort") },
		{ teleport = 3563, portal = 11418, label = localize("undercityShort") },
		{ teleport = 3566, portal = 11420, label = localize("thunderBluffShort") },
		{ teleport = 1297659, label = localize("dalaranShort") },
	},
	---@type integer[]
	transporters = {
		18984, -- 空間撕裂器 - 永望鎮
		18986, -- 安全傳送器：加基森
		260823, -- 次元傳送器 - 海加爾山
	},
	---由高級排到低級；面板依這個順序，只放身上最高級的那一種。
	---@type integer[]
	campfireKits = {
		279974, -- 高級營火組
		279961, -- 中級營火組
		279981, -- 基礎營火組
	},
	---@type integer
	sleepingBag = 211527, -- 舒適的睡袋
	---次要技能的技能編號，其他的都算主要專業；取自遊戲資料表 SkillLine 的分類。
	---@type table<integer, true>
	secondarySkillLines = {
		[129] = true, -- 急救
		[142] = true, -- 生存技能
		[185] = true, -- 烹飪
		[356] = true, -- 釣魚
	},
}
