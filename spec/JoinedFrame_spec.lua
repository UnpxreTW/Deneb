-- SPDX-FileCopyrightText: 2026 Unpxre (GitHub: UnpxreTW)
-- SPDX-License-Identifier: Apache-2.0

-- 命名空間是空的：引用到插件的其他部分就會出錯。
local function load()
	local private = {}
	assert(loadfile("Shared/JoinedFrame.lua"))("Deneb", private)
	return private.JoinedFrame
end

-- 內建框線樣板的各段。
local EDGES = { "LeftEdge", "RightEdge", "TopEdge", "BottomEdge" }
local CORNERS = { "TopLeftCorner", "TopRightCorner", "BottomLeftCorner", "BottomRightCorner" }

-- 假的框與材質，只有用得到的方法，呼叫別的就出錯。
local Region = {}
Region.__index = Region

local function newRegion(parent)
	return setmetatable({ parent = parent, isShown = true, points = {} }, Region)
end

-- 同一個點再設一次會蓋掉舊的；省略對象時對到父框的同一個點。
function Region:SetPoint(point, relativeTo, relativePoint, x, y)
	if type(relativeTo) == "number" then
		relativeTo, relativePoint, x, y = self.parent, point, relativeTo, relativePoint
	end
	self.points[point] = { to = relativeTo, at = relativePoint, x = x or 0, y = y or 0 }
end

function Region:ClearAllPoints()
	self.points = {}
end

function Region:SetAllPoints()
	self.fillsParent = true
end

function Region:Show()
	self.isShown = true
end

function Region:Hide()
	self.isShown = false
end

function Region:SetShown(isShown)
	assert(type(isShown) == "boolean")
	self.isShown = isShown
end

function Region:EnableMouse(isEnabled)
	self.isMouseEnabled = isEnabled
end

function Region:SetHitRectInsets(left, right, top, bottom)
	self.hitInsets = { left = left, right = right, top = top, bottom = bottom }
end

function Region:SetAtlas(atlas, usesAtlasSize)
	self.atlas, self.usesAtlasSize = atlas, usesAtlasSize
end

function Region:SetHorizTile(isTiled)
	self.isTiled = isTiled
end

function Region:CreateTexture(_, layer)
	self.textureCount = (self.textureCount or 0) + 1
	local texture = newRegion(self)
	texture.layer = layer
	return texture
end

local function createFrame(kind, name, parent, template)
	local frame = newRegion(parent)
	frame.kind, frame.name, frame.template = kind, name, template
	if template == "DialogBorderTemplate" then
		for _, names in ipairs({ EDGES, CORNERS, { "Bg" } }) do
			for _, piece in ipairs(names) do
				frame[piece] = newRegion(frame)
			end
		end
	end
	return frame
end

describe("JoinedFrame", function()
	local original = _G.CreateFrame
	local JoinedFrame, parent, frame, border

	before_each(function()
		_G.CreateFrame = createFrame
		JoinedFrame = load()
		parent = newRegion()
		frame = JoinedFrame.create(parent)
		border = frame.border
	end)

	after_each(function()
		_G.CreateFrame = original
	end)

	local function hiddenPieces()
		local result = {}
		for _, names in ipairs({ EDGES, CORNERS }) do
			for _, name in ipairs(names) do
				if not border[name].isShown then
					result[#result + 1] = name
				end
			end
		end
		return result
	end

	-- 底色的左、右、上、下各離框邊多遠。
	local function backgroundInsets()
		local first, last = border.Bg.points.TOPLEFT, border.Bg.points.BOTTOMRIGHT
		assert.are.same({ border, "TOPLEFT", border, "BOTTOMRIGHT" }, { first.to, first.at, last.to, last.at })
		return { first.x, -last.x, -first.y, last.y }
	end

	local function hitInsets()
		local insets = frame.hitInsets
		return { insets.left, insets.right, insets.top, insets.bottom }
	end

	it("線的中心離框邊 7.75，重疊它的兩倍讓兩條線疊在一起，內容接著線的內緣", function()
		assert.are.same({ 6, 9.5 }, { JoinedFrame.LINE_START, JoinedFrame.LINE_END })
		assert.are.equal(7.75, JoinedFrame.LINE_CENTER)
		assert.are.equal(15.5, JoinedFrame.OVERLAP)
		assert.are.equal(9.5, JoinedFrame.PADDING)
	end)

	it("一側至少要凸出一個角飾的寬才做階梯，從線的中心量起", function()
		assert.are.equal(32, JoinedFrame.CORNER)
		assert.are.equal(24.25, JoinedFrame.MINIMUM_STEP)
	end)

	it("建出的框會擋滑鼠，框線用內建樣板、鋪滿整個框", function()
		assert.are.same({ "Frame", "Frame" }, { frame.kind, border.kind })
		assert.are.equal(parent, frame.parent)
		assert.is_true(frame.isMouseEnabled)
		assert.are.equal(frame, border.parent)
		assert.are.equal("DialogBorderTemplate", border.template)
		assert.is_true(border.fillsParent)
		assert.is_nil(frame.name or border.name)
	end)

	it("沒有鄰框時四邊與四角都畫，不多建材質", function()
		JoinedFrame.join(frame, {})
		assert.are.same({}, hiddenPieces())
		assert.are.same({ 7, 7, 7, 7 }, backgroundInsets())
		assert.are.same({ 9.5, 9.5, 9.5, 9.5 }, hitInsets())
		assert.is_nil(border.textureCount)
	end)

	it("只藏共用的那一邊，角飾都留著；換了接法就畫回來", function()
		for _, case in ipairs({
			{ { left = true }, { "LeftEdge" } },
			{ { right = true }, { "RightEdge" } },
			{ { top = {} }, { "TopEdge" } },
			{ { bottom = {} }, { "BottomEdge" } },
			{ { left = true, top = {} }, { "LeftEdge", "TopEdge" } },
			{ {}, {} },
		}) do
			JoinedFrame.join(frame, case[1])
			assert.are.same(case[2], hiddenPieces())
		end
	end)

	it("底色在共用的那一邊只鋪到鄰框那條線的外緣", function()
		-- 重疊 15.5，鄰框的線從離它自己的邊 6 開始，所以退 9.5。
		for _, case in ipairs({
			{ { left = true }, { 9.5, 7, 7, 7 } },
			{ { right = true }, { 7, 9.5, 7, 7 } },
			{ { top = {} }, { 7, 7, 9.5, 7 } },
			{ { left = true, right = true, top = {} }, { 9.5, 9.5, 9.5, 7 } },
		}) do
			JoinedFrame.join(frame, case[1])
			assert.are.same(case[2], backgroundInsets())
			assert.are.same({ 9.5, 9.5, 9.5, 9.5 }, hitInsets())
		end
	end)

	it("兩段相接的地方，底色與滑鼠範圍都在重疊的正中間接上", function()
		JoinedFrame.join(frame, { top = { isSection = true } })
		assert.are.same({ 7, 7, 7.75, 7 }, backgroundInsets())
		assert.are.same({ 9.5, 9.5, 7.75, 9.5 }, hitInsets())
		JoinedFrame.join(frame, { bottom = { isSection = true } })
		assert.are.same({ 7, 7, 7, 7.75 }, backgroundInsets())
		assert.are.same({ 9.5, 9.5, 9.5, 7.75 }, hitInsets())
	end)

	it("下面的鄰框一律當成同一個面板的另一段", function()
		JoinedFrame.join(frame, { bottom = {} })
		assert.are.same({ 7, 7, 7, 7.75 }, backgroundInsets())
		assert.are.same({ 9.5, 9.5, 9.5, 7.75 }, hitInsets())
	end)

	it("橫邊凸出鄰框的那一段從角飾畫到指定的位置", function()
		JoinedFrame.join(frame, { top = { left = 51, right = 40 }, bottom = { left = 52, right = 41 } })
		for name, expected in pairs({
			TopLeft = { from = "TOPLEFT", to = "TOPRIGHT", x = 51, atlas = "_UI-Frame-DiamondMetal-EdgeTop" },
			TopRight = { from = "TOPRIGHT", to = "TOPLEFT", x = -40, atlas = "_UI-Frame-DiamondMetal-EdgeTop" },
			BottomLeft = { from = "BOTTOMLEFT", to = "BOTTOMRIGHT", x = 52, atlas = "_UI-Frame-DiamondMetal-EdgeBottom" },
			BottomRight = { from = "BOTTOMRIGHT", to = "BOTTOMLEFT", x = -41, atlas = "_UI-Frame-DiamondMetal-EdgeBottom" },
		}) do
			local piece = border["open" .. name]
			assert.is_true(piece.isShown)
			assert.are.same({ expected.atlas, true, true }, { piece.atlas, piece.usesAtlasSize, piece.isTiled })
			assert.are.equal("BORDER", piece.layer)
			local start, finish = piece.points[expected.from], piece.points[expected.to]
			assert.are.equal(border[name .. "Corner"], start.to)
			assert.are.same({ expected.to, 0, 0 }, { start.at, start.x, start.y })
			assert.are.equal(border, finish.to)
			assert.are.same({ expected.from, expected.x, 0 }, { finish.at, finish.x, finish.y })
		end
	end)

	it("凸出的部分不超過角飾的寬時不另外畫", function()
		JoinedFrame.join(frame, { top = { left = 32, right = 0 }, bottom = { left = 31.5 } })
		assert.is_nil(border.textureCount)
		JoinedFrame.join(frame, { top = { left = 32.5 } })
		assert.is_true(border.openTopLeft.isShown)
		assert.are.equal(1, border.textureCount)
	end)

	it("凸出的那一段不用時收起，再用時是同一個、改成新的長度", function()
		JoinedFrame.join(frame, { top = { left = 51 }, bottom = { right = 41 } })
		local piece = border.openTopLeft
		JoinedFrame.join(frame, { right = true })
		assert.is_false(piece.isShown or border.openBottomRight.isShown)
		JoinedFrame.join(frame, { top = { left = 60 } })
		assert.are.equal(piece, border.openTopLeft)
		assert.is_true(piece.isShown)
		assert.are.equal(60, piece.points.TOPRIGHT.x)
		assert.are.equal(2, border.textureCount)
	end)

	it("內角換成左右相反的角飾，往框內移一個重疊的寬", function()
		for name, expected in pairs({
			topLeft = { "TOPRIGHT", "TOPLEFT", 15.5, "CornerTopRight", "TopLeftCorner" },
			topRight = { "TOPLEFT", "TOPRIGHT", -15.5, "CornerTopLeft", "TopRightCorner" },
			bottomLeft = { "BOTTOMRIGHT", "BOTTOMLEFT", 15.5, "CornerBottomRight", "BottomLeftCorner" },
			bottomRight = { "BOTTOMLEFT", "BOTTOMRIGHT", -15.5, "CornerBottomLeft", "BottomRightCorner" },
		}) do
			JoinedFrame.join(frame, { corners = { [name] = "inner" } })
			assert.are.same({ expected[5] }, hiddenPieces())
			local piece = border[name .. "Inner"]
			local point = piece.points[expected[1]]
			assert.is_true(piece.isShown)
			assert.are.equal(border, point.to)
			assert.are.same({ expected[2], expected[3], 0 }, { point.at, point.x, point.y })
			assert.are.same({ "UI-Frame-DiamondMetal-" .. expected[4], true }, { piece.atlas, piece.usesAtlasSize })
			assert.are.equal("BORDER", piece.layer)
		end
	end)

	it("內角不用時收起，再用時是同一個", function()
		JoinedFrame.join(frame, { corners = { topLeft = "inner" } })
		local piece = border.topLeftInner
		JoinedFrame.join(frame, { corners = { topLeft = "none" } })
		assert.is_false(piece.isShown)
		assert.are.same({ "TopLeftCorner" }, hiddenPieces())
		JoinedFrame.join(frame, {})
		assert.is_false(piece.isShown)
		assert.are.same({}, hiddenPieces())
		JoinedFrame.join(frame, { corners = { topLeft = "inner" } })
		assert.are.equal(piece, border.topLeftInner)
		assert.is_true(piece.isShown)
		assert.are.equal(1, border.textureCount)
	end)

	-- 直邊的上下兩端接到哪裡。
	local function sideEnds(side)
		local anchor = string.upper(side)
		local points = border[side .. "Edge"].points
		return points["TOP" .. anchor], points["BOTTOM" .. anchor]
	end

	it("直邊接到上下兩個角飾，內角也一樣", function()
		for _, corners in ipairs({
			{},
			{ topLeft = "inner", topRight = "inner" },
			{ bottomLeft = "inner", bottomRight = "inner" },
		}) do
			JoinedFrame.join(frame, { corners = corners })
			for _, side in ipairs({ "Left", "Right" }) do
				local anchor = string.upper(side)
				local first, last = sideEnds(side)
				assert.are.equal(border["Top" .. side .. "Corner"], first.to)
				assert.are.same({ "BOTTOM" .. anchor, 0, 0 }, { first.at, first.x, first.y })
				assert.are.equal(border["Bottom" .. side .. "Corner"], last.to)
				assert.are.same({ "TOP" .. anchor, 0, 0 }, { last.at, last.x, last.y })
			end
		end
	end)

	it("不放角飾的那一端，直邊接到兩段相接的線", function()
		JoinedFrame.join(frame, { corners = { topRight = "none", bottomLeft = "none" } })
		assert.are.same({ "TopRightCorner", "BottomLeftCorner" }, hiddenPieces())
		local first, last = sideEnds("Left")
		assert.are.equal(border.TopLeftCorner, first.to)
		assert.are.equal(border, last.to)
		assert.are.same({ "BOTTOMLEFT", 0, 7.75 }, { last.at, last.x, last.y })
		first, last = sideEnds("Right")
		assert.are.equal(border, first.to)
		assert.are.same({ "TOPRIGHT", 0, -7.75 }, { first.at, first.x, first.y })
		assert.are.equal(border.BottomRightCorner, last.to)
	end)
end)
