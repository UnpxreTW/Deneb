-- SPDX-FileCopyrightText: 2026 Unpxre (GitHub: UnpxreTW)
-- SPDX-License-Identifier: Apache-2.0

-- 對外的全域表 Deneb：只放 API 與版本常數，內部模組掛在命名空間上、不公開。
--
-- Important: 本檔在 toc 中排最後。

---@type string, DenebNamespace
local _, private = ...

---@class Deneb
---@field VERSION string 版本常數
---@field API DenebAPI
Deneb = {}
Deneb.VERSION = private.VERSION

---@class DenebAPI
Deneb.API = {}

---面板現在是否顯示。
---@return boolean
function Deneb.API.IsShown()
	return private.isPanelShown == true
end
