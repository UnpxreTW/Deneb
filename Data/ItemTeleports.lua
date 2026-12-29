-- SPDX-FileCopyrightText: 2026 Unpxre (GitHub: UnpxreTW)
-- SPDX-License-Identifier: Apache-2.0

-- 正式版的傳送道具，每一列標出大版本與用法，不記有沒有拿到。
-- 爐石與爐石玩具、要塞爐石、達拉然爐石、個人的亞肯提納之鑰另外處理，不在這裡。
--
-- 取自遊戲資料表 12.1.7.71586：使用效果把自己送到固定地點的，加上說明寫著傳送、實際由伺服器處理或召喚傳送門的。
-- 不收：任務道具、只能在特定地方用的、說明不是傳送自己的、看不出還能不能用的。
-- 266370 與 276371 也限定地區，但限的是大版本 11 自己的地區，所以收進來。
-- 大版本編號從 0 開始，和 `GetServerExpansionLevel` 同一套。
--
-- Note: 資料表沒標或標 0 時，依物品編號前後的物品推算；52251 推算不準，另外指定。

---@type string, DenebNamespace
local _, private = ...

---@alias DenebItemKind
---| "toy" # 玩具
---| "item" # 放在背包就能用
---| "equipment" # 要先裝備
---| "consumable" # 用一次少一個

---@class DenebItemTeleport
---@field id integer 物品編號
---@field expansion integer 大版本編號
---@field kind DenebItemKind

---@type DenebItemTeleport[]
private.ItemTeleports = {
	{ id = 18984, expansion = 0, kind = "toy" }, -- 空間撕裂器 - 永望鎮
	{ id = 18986, expansion = 0, kind = "toy" }, -- 安全傳送器:加基森
	{ id = 30542, expansion = 1, kind = "toy" }, -- 空間撕裂器 - 52區
	{ id = 30544, expansion = 1, kind = "toy" }, -- 安全傳送器:托斯利基地
	{ id = 151016, expansion = 1, kind = "toy" }, -- 破裂的通靈師頭骨
	{ id = 32757, expansion = 1, kind = "equipment" }, -- 受祝福的卡拉伯爾勳章
	{ id = 48933, expansion = 2, kind = "toy" }, -- 蟲洞產生器：北裂境
	{ id = 37863, expansion = 2, kind = "item" }, -- 恐酒遙控器
	{ id = 52251, expansion = 2, kind = "item" }, -- 珍娜的墜盒
	{ id = 40585, expansion = 2, kind = "equipment" }, -- 祈倫托璽戒
	{ id = 40586, expansion = 2, kind = "equipment" }, -- 祈倫托指環
	{ id = 44934, expansion = 2, kind = "equipment" }, -- 祈倫托戒環
	{ id = 44935, expansion = 2, kind = "equipment" }, -- 祈倫托之戒
	{ id = 45688, expansion = 2, kind = "equipment" }, -- 祈倫托銘刻指環
	{ id = 45689, expansion = 2, kind = "equipment" }, -- 祈倫托銘刻戒環
	{ id = 45690, expansion = 2, kind = "equipment" }, -- 祈倫托銘刻戒指
	{ id = 45691, expansion = 2, kind = "equipment" }, -- 祈倫托銘刻璽戒
	{ id = 46874, expansion = 2, kind = "equipment" }, -- 銀白十字軍的外袍
	{ id = 48954, expansion = 2, kind = "equipment" }, -- 祈倫托蝕刻指環
	{ id = 48955, expansion = 2, kind = "equipment" }, -- 祈倫托蝕刻戒環
	{ id = 48956, expansion = 2, kind = "equipment" }, -- 祈倫托蝕刻戒指
	{ id = 48957, expansion = 2, kind = "equipment" }, -- 祈倫托蝕刻璽戒
	{ id = 50287, expansion = 2, kind = "equipment" }, -- 海灣長靴
	{ id = 51557, expansion = 2, kind = "equipment" }, -- 祈倫托符文璽戒
	{ id = 51558, expansion = 2, kind = "equipment" }, -- 祈倫托符文戒環
	{ id = 51559, expansion = 2, kind = "equipment" }, -- 祈倫托符文戒指
	{ id = 51560, expansion = 2, kind = "equipment" }, -- 祈倫托符文指環
	{ id = 64457, expansion = 3, kind = "toy" }, -- 阿古斯最後的聖物
	{ id = 63206, expansion = 3, kind = "equipment" }, -- 和諧裹布
	{ id = 63207, expansion = 3, kind = "equipment" }, -- 和諧裹布
	{ id = 63352, expansion = 3, kind = "equipment" }, -- 協力罩氅
	{ id = 63353, expansion = 3, kind = "equipment" }, -- 協力罩氅
	{ id = 63378, expansion = 3, kind = "equipment" }, -- 地獄吼先鋒外袍
	{ id = 63379, expansion = 3, kind = "equipment" }, -- 巴拉丁鐵衛外袍
	{ id = 65274, expansion = 3, kind = "equipment" }, -- 協調披風
	{ id = 65360, expansion = 3, kind = "equipment" }, -- 協調披風
	{ id = 58487, expansion = 3, kind = "consumable" }, -- 地深之源藥水
	{ id = 87215, expansion = 4, kind = "toy" }, -- 蟲洞產生器：潘達利亞
	{ id = 95050, expansion = 4, kind = "equipment" }, -- 廉價花俏指虎
	{ id = 95051, expansion = 4, kind = "equipment" }, -- 廉價花俏指虎
	{ id = 103678, expansion = 4, kind = "equipment" }, -- 時光流逝文物
	{ id = 112059, expansion = 5, kind = "toy" }, -- 蟲洞離心裝置
	{ id = 118662, expansion = 5, kind = "item" }, -- 劍刃聖物
	{ id = 118663, expansion = 5, kind = "item" }, -- 卡拉伯爾聖物
	{ id = 128353, expansion = 5, kind = "item" }, -- 上將的指南針
	{ id = 118907, expansion = 5, kind = "equipment" }, -- 格鬥戰士的正拳戒指
	{ id = 118908, expansion = 5, kind = "equipment" }, -- 格鬥戰士的正拳戒指
	{ id = 136849, expansion = 6, kind = "toy" }, -- 自然信標
	{ id = 151652, expansion = 6, kind = "toy" }, -- 蟲洞產生器：阿古斯
	{ id = 139590, expansion = 6, kind = "item" }, -- 傳送卷軸：拉文霍德
	{ id = 139599, expansion = 6, kind = "equipment" }, -- 強化的祈倫托之戒
	{ id = 142469, expansion = 6, kind = "equipment" }, -- 大魔導師的紫羅蘭徽印
	{ id = 144391, expansion = 6, kind = "equipment" }, -- 拳師的強力正拳戒指
	{ id = 144392, expansion = 6, kind = "equipment" }, -- 拳師的強力正拳戒指
	{ id = 138448, expansion = 6, kind = "consumable" }, -- 瑪苟斯紋章
	{ id = 168807, expansion = 7, kind = "toy" }, -- 蟲洞產生器：庫爾提拉斯
	{ id = 168808, expansion = 7, kind = "toy" }, -- 蟲洞產生器：贊達拉
	{ id = 166559, expansion = 7, kind = "equipment" }, -- 指揮官的戰爭璽戒
	{ id = 166560, expansion = 7, kind = "equipment" }, -- 上尉的號令璽戒
	{ id = 167075, expansion = 7, kind = "consumable" }, -- 超安全傳送器：機械岡
	{ id = 181163, expansion = 7, kind = "consumable" }, -- 傳送卷軸：苦痛劇場
	{ id = 172924, expansion = 8, kind = "toy" }, -- 蟲洞產生器：暗影之境
	{ id = 189827, expansion = 8, kind = "equipment" }, -- 希商集團入會證明
	{ id = 184500, expansion = 8, kind = "consumable" }, -- 侍從的隨身傳送門：昇靈堡
	{ id = 184501, expansion = 8, kind = "consumable" }, -- 侍從的隨身傳送門：瑞文崔斯
	{ id = 184502, expansion = 8, kind = "consumable" }, -- 侍從的隨身傳送門：瑪卓薩斯
	{ id = 184503, expansion = 8, kind = "consumable" }, -- 侍從的隨身傳送門：亞登曠野
	{ id = 184504, expansion = 8, kind = "consumable" }, -- 侍從的隨身傳送門：奧睿博司
	{ id = 198156, expansion = 9, kind = "toy" }, -- 龍洞產生器：巨龍群島
	{ id = 211788, expansion = 9, kind = "toy" }, -- 泰絲的寧神花
	{ id = 202046, expansion = 9, kind = "item" }, -- 幸運托爾托符咒
	{ id = 193000, expansion = 9, kind = "equipment" }, -- 戒環束縛沙漏
	{ id = 204802, expansion = 9, kind = "consumable" }, -- 傳送卷軸：澤斯克拉密庫
	{ id = 221966, expansion = 10, kind = "toy" }, -- 蟲洞產生器：卡茲阿爾加
	{ id = 230850, expansion = 10, kind = "toy" }, -- 探究機器人7001型
	{ id = 243056, expansion = 10, kind = "toy" }, -- 探究者的法力束縛以太大門
	{ id = 248485, expansion = 11, kind = "toy" }, -- 蟲洞產生器：奎爾薩拉斯
	{ id = 266370, expansion = 11, kind = "toy" }, -- 敦敦的豐足旅行方式
	{ id = 276371, expansion = 11, kind = "toy" }, -- 光幕召回信標
	{ id = 252607, expansion = 11, kind = "consumable" }, -- 豐足信標
}
