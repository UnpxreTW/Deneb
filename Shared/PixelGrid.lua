-- SPDX-FileCopyrightText: 2026 Unpxre (GitHub: UnpxreTW)
-- SPDX-License-Identifier: Apache-2.0

-- 對齊到實際像素。介面單位換成像素多半不是整數，邊落在像素中間時線會發虛。
--
-- 這個檔不引用插件的其他部分，可以整檔搬走。

---@type string, DenebNamespace
local _, private = ...

---@class DenebPixelGrid
local PixelGrid = {}
private.PixelGrid = PixelGrid

---介面縮放或螢幕解析度改變時遊戲送的事件；收到要重算一次。
---
---Note: 插件自己改框的縮放時，也要重算。
---@type string[]
PixelGrid.EVENTS = { "UI_SCALE_CHANGED", "DISPLAY_SIZE_CHANGED" }

---一個實際像素等於多少介面單位；拿它當線寬，任何縮放下都是一個像素粗。
---@param region Region 要對齊的框；計算時用它的縮放
---@return number
function PixelGrid.pixel(region)
	return _G.PixelUtil.GetNearestPixelSize(0, region:GetEffectiveScale(), 1)
end

---回傳一個函式，把這個框的座標或長度取到最近的像素。
---
---Note: 座標要用從畫面左下角量起的絕對位置；用相對位置的話，每個位置都會各自多出誤差。
---@param region Region 要對齊的框；計算時用它的縮放
---@return fun(value: number): number
function PixelGrid.rounder(region)
	local scale = region:GetEffectiveScale()
	return function(value)
		return _G.PixelUtil.GetNearestPixelSize(value, scale)
	end
end
