local c_UMG_BW_WPUI_Settlement_Item = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)
local GemTypeToBgPath = {
  [1] = "/Game/UI/Common/Atlas/Sprites/Common/ItemBg/ItemBgQuality/ItemMedium/T_Common_ItemMedium_Catalyst.T_Common_ItemMedium_Catalyst",
  [2] = "/Game/UI/Common/Atlas/Sprites/Common/ItemBg/ItemBgQuality/ItemMedium/T_Common_ItemMedium_Evolution.T_Common_ItemMedium_Evolution",
  [3] = "/Game/UI/Common/Atlas/Sprites/Common/ItemBg/ItemBgQuality/ItemMedium/T_Common_ItemMedium_Fusion.T_Common_ItemMedium_Fusion"
}
local DefaultGemTypeToBgPath = GemTypeToBgPath[1]

function c_UMG_BW_WPUI_Settlement_Item:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Click_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool
  }
end

function c_UMG_BW_WPUI_Settlement_Item:OnUnInitialize()
end

function c_UMG_BW_WPUI_Settlement_Item:OnShow()
  self.IconLoader = _SP.UIManager:CreateIconLoader(string.format("c_UMG_BW_WPUI_Settlement_Item_%d", self.ControllerID))
  self.WidgetBinding.Btn_Click_bIsEnabled = false
end

function c_UMG_BW_WPUI_Settlement_Item:OnHidden()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self.BindCallback = nil
  self.BindLuaObject = nil
end

function c_UMG_BW_WPUI_Settlement_Item:SetGemID(GemID)
  self.GemID = GemID
  local WPGemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WPGem)
  local CurGemInfo = WPGemTable[tonumber(GemID)]
  if CurGemInfo and self.IconLoader then
    self.IconLoader:LoadIcon(CurGemInfo.GemIcon, self, self.OnLoadIcon, self.WidgetBP.Img_Icon)
  end
  local GemData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WPGem, GemID)
  if GemData and self.IconLoader then
    local BgIcon = GemTypeToBgPath[GemData.ModeType] and GemTypeToBgPath[GemData.ModeType] or DefaultGemTypeToBgPath
    self.IconLoader:LoadIcon(BgIcon, self, self.OnLoadIcon, self.WidgetBP.Img_QualityBg)
  end
end

function c_UMG_BW_WPUI_Settlement_Item:OnLoadIcon(Texture, UImage)
  if not Texture or not UImage then
    return
  end
  UImage:SetBrushFromTexture(Texture)
end

function c_UMG_BW_WPUI_Settlement_Item:BindButtonClickEvent(luaObject, callback)
  self.BindLuaObject = luaObject
  self.BindCallback = callback
  self.WidgetBinding.Btn_Click_bIsEnabled = true
end

function c_UMG_BW_WPUI_Settlement_Item:BindEvent_Btn_Click_OnClicked()
  if type(self.BindLuaObject) == "table" and type(self.BindCallback) == "function" then
    self.BindCallback(self.BindLuaObject, self.GemID)
  end
end

return c_UMG_BW_WPUI_Settlement_Item
