-- SPDX-FileCopyrightText: 2026 Unpxre (GitHub: UnpxreTW)
-- SPDX-License-Identifier: Apache-2.0

-- 冷卻的剩餘時間。只看開始時刻與長度，法術、物品與玩具共用。

---@type string, DenebNamespace
local _, private = ...

---@class DenebCooldown
local Cooldown = {}
private.Cooldown = Cooldown

---不超過這個長度的當成公共冷卻，視為沒有在冷卻。
Cooldown.GLOBAL_SECONDS = 1.5

---剩餘秒數；沒有在冷卻時為 0，任何一個值讀不到時為 nil。
---@param startTime number|nil 開始的時刻
---@param durationInSeconds number|nil
---@param now number|nil
---@return number|nil
function Cooldown.remaining(startTime, durationInSeconds, now)
	-- 先查能不能讀：受限制的值不能比較、運算，也不能判真假。
	if not private.Readability.isReadable(startTime, durationInSeconds, now) then
		return nil
	end
	if type(startTime) ~= "number" or type(durationInSeconds) ~= "number" or type(now) ~= "number" then
		return nil
	end
	if durationInSeconds <= Cooldown.GLOBAL_SECONDS then
		return 0
	end
	local remaining = startTime + durationInSeconds - now
	return math.max(0, math.min(durationInSeconds, remaining))
end
