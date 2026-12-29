-- SPDX-FileCopyrightText: 2026 Unpxre (GitHub: UnpxreTW)
-- SPDX-License-Identifier: Apache-2.0

-- 住宅傳送要送到哪一間：玩家選的那一間；沒選過或選的不在了，用預設的。純計算，不碰畫面元件。

---@type string, DenebNamespace
local _, private = ...

---@class DenebHouse 官方 `HouseInfo` 裡用得到的欄位；只有 `plotID` 照文件一定有值
---@field neighborhoodGUID? string
---@field houseGUID? string
---@field plotID integer
---@field houseName? string
---@field neighborhoodName? string

---@class DenebHouseChoice
---@field status "ready"|"none"|"pending" 可用；沒有能傳送的房子；還沒收到清單
---@field house? DenebHouse 要傳送的那一間，只有可用時才有
---@field isSelectionMissing boolean 選過，但那一間不在清單裡或缺欄位

---@class DenebHouseChoiceModule
local HouseChoice = {}
private.HouseChoice = HouseChoice

---傳送的函式三個參數都不能是 nil，所以缺一個就不能傳送；`plotID` 也一起檢查。
---@param house DenebHouse
---@return boolean
function HouseChoice.isUsable(house)
	return house.neighborhoodGUID ~= nil and house.houseGUID ~= nil and house.plotID ~= nil
end

---顯示用的名稱；兩個名稱都沒有時為 nil，由畫面決定寫什麼。
---@param house DenebHouse
---@return string?
function HouseChoice.nameOf(house)
	for _, name in ipairs({ house.houseName or "", house.neighborhoodName or "" }) do
		if name ~= "" then
			return name
		end
	end
	return nil
end

---玩家的選擇記房子的編號，不記第幾間，所以清單順序變了仍是同一間。
---預設是目前作用中社區裡的那一間，對不到才用清單第一間；不看人在哪裡，也不看陣營。
---@param houses? DenebHouse[] `PLAYER_HOUSE_LIST_UPDATED` 帶的清單；還沒收到時為 nil
---@param selectedGUID? string 玩家選的 `houseGUID`；沒選過時為 nil
---@param activeNeighborhoodGUID? string `C_NeighborhoodInitiative.GetActiveNeighborhood`
---@return DenebHouseChoice
function HouseChoice.choose(houses, selectedGUID, activeNeighborhoodGUID)
	if not houses then
		return { status = "pending", isSelectionMissing = false }
	end
	local selected, active, first
	for _, house in ipairs(houses) do
		if HouseChoice.isUsable(house) then
			first = first or house
			if house.houseGUID == selectedGUID then
				selected = house
			end
			if not active and house.neighborhoodGUID == activeNeighborhoodGUID then
				active = house
			end
		end
	end
	local house = selected or active or first
	return {
		status = house and "ready" or "none",
		house = house,
		isSelectionMissing = selectedGUID ~= nil and selected == nil,
	}
end
