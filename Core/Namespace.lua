-- SPDX-FileCopyrightText: 2026 Unpxre (GitHub: UnpxreTW)
-- SPDX-License-Identifier: Apache-2.0

-- 插件命名空間：插件名與版本常數。

---@class DenebNamespace
---@field addonName string 插件名
---@field VERSION string 版本常數
---@field Client DenebClient
---@field Readability DenebReadability
---@field Cooldown DenebCooldown
---@field Locale DenebLocale
---@field PixelGrid DenebPixelGrid
---@field JoinedFrame DenebJoinedFrame
---@field KeystoneTeleports table<integer, integer[]>
---@field SeasonTeleports DenebSeasonTeleports
---@field ItemTeleports DenebItemTeleport[]
---@field ExpansionGroups DenebExpansionGroups
---@field HearthstoneToys integer[]
---@field HouseChoice DenebHouseChoiceModule
---@field Contents DenebContent[]
---@field PanelItems DenebPanelItems
---@field Placement DenebPlacement
---@field Hearthstone DenebHearthstone
---@field PanelContents DenebPanelContents
---@field isPanelShown? boolean 面板現在是否顯示；還沒建立時為 nil

---@type string, DenebNamespace
local addonName, private = ...

private.addonName = addonName
private.VERSION = "0.1.0"
