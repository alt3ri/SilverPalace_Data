local c_UMG_BW_WPUI_Settlement_BlessRelic = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)
local DefaultQualityBgPath = "/Game/UI/Common/Atlas/Sprites/Common/ItemBg/ItemBgQuality/ItemMedium/T_Common_ItemMedium_01.T_Common_ItemMedium_01"
local WantedPosterQualityTypeToBgPath = {
  [_SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Negative] = "/Game/UI/Common/Atlas/Sprites/Common/ItemBg/ItemBgQuality/ItemMedium/T_Common_ItemMedium_Negative.T_Common_ItemMedium_Negative",
  [_SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Blue] = "/Game/UI/Common/Atlas/Sprites/Common/ItemBg/ItemBgQuality/ItemMedium/T_Common_ItemMedium_03.T_Common_ItemMedium_03",
  [_SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Purple] = "/Game/UI/Common/Atlas/Sprites/Common/ItemBg/ItemBgQuality/ItemMedium/T_Common_ItemMedium_04.T_Common_ItemMedium_04",
  [_SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Gold] = "/Game/UI/Common/Atlas/Sprites/Common/ItemBg/ItemBgQuality/ItemMedium/T_Common_ItemMedium_05.T_Common_ItemMedium_05"
}

function c_UMG_BW_WPUI_Settlement_BlessRelic:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Click_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool
  }
end

function c_UMG_BW_WPUI_Settlement_BlessRelic:OnUnInitialize()
end

function c_UMG_BW_WPUI_Settlement_BlessRelic:OnShow()
  self.IconLoader = _SP.UIManager:CreateIconLoader(string.format("c_UMG_BW_WPUI_Settlement_BlessRelic_%d", self.ControllerID))
  self.WidgetBinding.Btn_Click_bIsEnabled = false
end

function c_UMG_BW_WPUI_Settlement_BlessRelic:OnHidden()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self.BindCallback = nil
  self.BindLuaObject = nil
end

function c_UMG_BW_WPUI_Settlement_BlessRelic:SetBlessID(BlessID)
  self.ItemID = BlessID
  local BlessUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterBlessTable, BlessID)
  if BlessUIConfig and self.IconLoader then
    local MainIconConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BlessMainIconTable, BlessUIConfig.MainIconId)
    if MainIconConfig then
      self.IconLoader:LoadIcon(MainIconConfig.IconPath, self, self.OnLoadIcon, self.WidgetBP.Img_Icon)
    end
    local SubIconConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BlessSubIconTable, BlessUIConfig.SubIconId)
    if SubIconConfig then
      self.WidgetBP.Img_SubIcon:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.IconLoader:LoadIcon(SubIconConfig.IconPath, self, self.OnLoadIcon, self.WidgetBP.Img_SubIcon)
    end
    local BlessConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterBlessTable, BlessID)
    if BlessConfig then
      local BgIcon = WantedPosterQualityTypeToBgPath[BlessConfig.BlessType] and WantedPosterQualityTypeToBgPath[BlessConfig.BlessType] or DefaultQualityBgPath
      self.IconLoader:LoadIcon(BgIcon, self, self.OnLoadIcon, self.WidgetBP.Img_QualityBg)
    end
  end
end

function c_UMG_BW_WPUI_Settlement_BlessRelic:SetRelicID(RelicID)
  self.ItemID = RelicID
  local RelicUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterRelic, RelicID)
  if RelicUIConfig and self.IconLoader then
    self.IconLoader:LoadIcon(RelicUIConfig.IconPath, self, self.OnLoadIcon, self.WidgetBP.Img_Icon)
    self.WidgetBP.Img_SubIcon:SetVisibility(UE.ESlateVisibility.Collapsed)
    local RelicData_P = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterRelicTable, RelicID)
    if RelicData_P then
      local BgIcon = WantedPosterQualityTypeToBgPath[RelicData_P.Quality] and WantedPosterQualityTypeToBgPath[RelicData_P.Quality] or DefaultQualityBgPath
      self.IconLoader:LoadIcon(BgIcon, self, self.OnLoadIcon, self.WidgetBP.Img_QualityBg)
    end
  end
end

function c_UMG_BW_WPUI_Settlement_BlessRelic:OnLoadIcon(Texture, UImage)
  if not Texture or not UImage then
    return
  end
  UImage:SetBrushFromTexture(Texture)
end

function c_UMG_BW_WPUI_Settlement_BlessRelic:BindButtonClickEvent(luaObject, callback)
  self.BindLuaObject = luaObject
  self.BindCallback = callback
  self.WidgetBinding.Btn_Click_bIsEnabled = true
end

function c_UMG_BW_WPUI_Settlement_BlessRelic:BindEvent_Btn_Click_OnClicked()
  if type(self.BindLuaObject) == "table" and type(self.BindCallback) == "function" then
    self.BindCallback(self.BindLuaObject, self.ItemID)
  end
end

return c_UMG_BW_WPUI_Settlement_BlessRelic
