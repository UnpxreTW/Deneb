-- SPDX-FileCopyrightText: 2026 Unpxre (GitHub: UnpxreTW)
-- SPDX-License-Identifier: Apache-2.0

-- 包住內容、和相鄰的框共用一條線的框，用遊戲內建的對話框框線。
-- 共用的那一邊只由其中一個框畫線，另一個留著兩端的角飾蓋住接點，底色也只鋪到線為止。
--
-- 這個檔不引用插件的其他部分，可以整檔搬走。

---@type string, DenebNamespace
local _, private = ...

---@class DenebOpenEdge 和鄰框共用、自己不畫的一條橫邊；比鄰框凸出去的部分還是自己畫
---@field left? number 左端凸出的線畫到離這個框的左緣多遠，也就是鄰框內角的角飾開始的地方
---@field right? number 右端，從右緣量起
---@field isSection? boolean 鄰框是同一個面板的另一段；兩邊都不畫線

---@alias DenebCorner
---| "none" # 直線經過，不放角飾
---| "inner" # 階梯的內角：線往上或往下，再往外轉

---@class DenebJoins 這個框和鄰框怎麼接；沒寫的邊與角照原樣畫
---@field left? boolean 這一邊由鄰框畫
---@field right? boolean
---@field top? DenebOpenEdge
---@field bottom? DenebOpenEdge 下面的鄰框一律當成同一個面板的另一段，不看 `isSection`
---@field corners? table<string, DenebCorner> 鍵是 `topLeft`、`topRight`、`bottomLeft`、`bottomRight`

---@class DenebJoinedFrame
local JoinedFrame = {}
private.JoinedFrame = JoinedFrame

---內建框線的那條線，從框邊多遠開始、到多遠結束，單位是介面單位；四邊相同。
---由遊戲畫面的截圖量出：線的中心離框邊 7.75。
---
---Note: 接縫對不齊時只改這兩個數字。
---@type number
JoinedFrame.LINE_START = 6
---@type number
JoinedFrame.LINE_END = 9.5
---@type number
JoinedFrame.LINE_CENTER = (JoinedFrame.LINE_START + JoinedFrame.LINE_END) / 2
---相鄰的兩個框重疊這麼多，兩條線就疊在一起。
---@type number
JoinedFrame.OVERLAP = 2 * JoinedFrame.LINE_CENTER
---框邊到內容的距離：線的內緣剛好接到內容。
---@type number
JoinedFrame.PADDING = JoinedFrame.LINE_END

-- 內建樣板的底色離框邊這麼遠。
local BACKGROUND_INSET = 7
local ATLAS = "UI-Frame-DiamondMetal-"

---角飾的邊長。
---@type number
JoinedFrame.CORNER = 32
---一側至少要凸出這麼多才做成階梯；再小的話，內角與外角的角飾伸出去的線會超過對方。
---@type number
JoinedFrame.MINIMUM_STEP = JoinedFrame.CORNER - JoinedFrame.LINE_CENTER

-- 四個角：自己的角飾、做成內角時改用哪一個角的圖、圖的哪一點對到框的哪一點、往哪邊移。
-- 內角的線轉往框外，所以圖是左右相反的那一個角。
local CORNERS = {
	topLeft = { piece = "TopLeftCorner", atlas = "CornerTopRight", point = "TOPRIGHT", to = "TOPLEFT", sign = 1 },
	topRight = { piece = "TopRightCorner", atlas = "CornerTopLeft", point = "TOPLEFT", to = "TOPRIGHT", sign = -1 },
	bottomLeft = {
		piece = "BottomLeftCorner",
		atlas = "CornerBottomRight",
		point = "BOTTOMRIGHT",
		to = "BOTTOMLEFT",
		sign = 1,
	},
	bottomRight = {
		piece = "BottomRightCorner",
		atlas = "CornerBottomLeft",
		point = "BOTTOMLEFT",
		to = "BOTTOMRIGHT",
		sign = -1,
	},
}

---建立一個框，框線用內建的對話框樣板；四邊都畫，接法由 `join` 調整。
---@param parent Frame
---@return Frame
function JoinedFrame.create(parent)
	local frame = _G.CreateFrame("Frame", nil, parent)
	frame:EnableMouse(true)
	frame.border = _G.CreateFrame("Frame", nil, frame, "DialogBorderTemplate")
	frame.border:SetAllPoints()
	return frame
end

local function hide(piece)
	if piece then
		piece:Hide()
	end
end

-- 橫邊凸出鄰框的那一段。角飾本身就有一截線，凸出得不夠長時不用另外畫。
local function drawOpenEdge(border, key, atlas, length, corner, point, cornerPoint, sign)
	if not length or length <= JoinedFrame.CORNER then
		hide(border[key])
		return
	end
	local piece = border[key]
	if not piece then
		piece = border:CreateTexture(nil, "BORDER")
		piece:SetAtlas("_" .. ATLAS .. atlas, true)
		piece:SetHorizTile(true)
		border[key] = piece
	end
	piece:ClearAllPoints()
	piece:SetPoint(point, corner, cornerPoint)
	piece:SetPoint(cornerPoint, border, point, sign * length, 0)
	piece:Show()
end

local function drawCorner(border, name, kind)
	local corner = CORNERS[name]
	border[corner.piece]:SetShown(kind == nil)
	local key = name .. "Inner"
	if kind ~= "inner" then
		hide(border[key])
		return
	end
	local piece = border[key]
	if not piece then
		piece = border:CreateTexture(nil, "BORDER")
		piece:SetAtlas(ATLAS .. corner.atlas, true)
		piece:SetPoint(corner.point, border, corner.to, corner.sign * JoinedFrame.OVERLAP, 0)
		border[key] = piece
	end
	piece:Show()
end

-- 直邊由上面的角接到下面的角；那個角不放角飾時，自己接到兩段相接的線。
local function drawSide(border, piece, side, corners)
	local top, bottom = "top" .. side, "bottom" .. side
	local anchor = string.upper(side)
	piece:ClearAllPoints()
	if corners[top] == "none" then
		piece:SetPoint("TOP" .. anchor, border, "TOP" .. anchor, 0, -JoinedFrame.LINE_CENTER)
	else
		piece:SetPoint("TOP" .. anchor, border[CORNERS[top].piece], "BOTTOM" .. anchor)
	end
	if corners[bottom] == "none" then
		piece:SetPoint("BOTTOM" .. anchor, border, "BOTTOM" .. anchor, 0, JoinedFrame.LINE_CENTER)
	else
		piece:SetPoint("BOTTOM" .. anchor, border[CORNERS[bottom].piece], "TOP" .. anchor)
	end
end

---照和鄰框的接法調整線、角飾、底色與滑鼠範圍。
---@param frame Frame `create` 建的框
---@param joins DenebJoins
function JoinedFrame.join(frame, joins)
	local border = frame.border
	local corners, top, bottom = joins.corners or {}, joins.top, joins.bottom
	border.LeftEdge:SetShown(not joins.left)
	border.RightEdge:SetShown(not joins.right)
	border.TopEdge:SetShown(not top)
	border.BottomEdge:SetShown(not bottom)
	drawSide(border, border.LeftEdge, "Left", corners)
	drawSide(border, border.RightEdge, "Right", corners)
	for name in pairs(CORNERS) do
		drawCorner(border, name, corners[name])
	end
	local none = {}
	local topLeft, topRight, bottomLeft, bottomRight =
		border.TopLeftCorner, border.TopRightCorner, border.BottomLeftCorner, border.BottomRightCorner
	drawOpenEdge(border, "openTopLeft", "EdgeTop", (top or none).left, topLeft, "TOPLEFT", "TOPRIGHT", 1)
	drawOpenEdge(border, "openTopRight", "EdgeTop", (top or none).right, topRight, "TOPRIGHT", "TOPLEFT", -1)
	drawOpenEdge(border, "openBottomLeft", "EdgeBottom", (bottom or none).left, bottomLeft, "BOTTOMLEFT", "BOTTOMRIGHT", 1)
	drawOpenEdge(
		border,
		"openBottomRight",
		"EdgeBottom",
		(bottom or none).right,
		bottomRight,
		"BOTTOMRIGHT",
		"BOTTOMLEFT",
		-1
	)
	-- 由鄰框畫線的那一邊，底色只鋪到線的外緣：不和鄰框的底色疊兩層，也不蓋到它的線。
	-- 兩段相接的地方沒有線，兩邊的底色在正中間接上。
	local function insetOf(isJoined)
		return isJoined and JoinedFrame.OVERLAP - JoinedFrame.LINE_START or BACKGROUND_INSET
	end
	local topInset = top and top.isSection and JoinedFrame.LINE_CENTER or insetOf(top)
	local bottomInset = bottom and JoinedFrame.LINE_CENTER or BACKGROUND_INSET
	border.Bg:ClearAllPoints()
	border.Bg:SetPoint("TOPLEFT", insetOf(joins.left), -topInset)
	border.Bg:SetPoint("BOTTOMRIGHT", -insetOf(joins.right), bottomInset)
	-- 滑鼠範圍只到線的內緣，鄰框在重疊處的按鈕才點得到；兩段相接的地方在正中間接上。
	local side = JoinedFrame.LINE_END
	local topHit = top and top.isSection and JoinedFrame.LINE_CENTER or side
	frame:SetHitRectInsets(side, side, topHit, bottom and JoinedFrame.LINE_CENTER or side)
end
