local lt_CSM_PUI_WP_RelicItem = _SP.MakeClass("Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/lt_CSM_PUI_ControllerBase")
local DefaultQualityBgPath = "/Game/UI/Common/Atlas/Sprites/Common/ItemBg/ItemBgQuality/ItemMedium/T_Common_ItemMedium_01.T_Common_ItemMedium_01"
local WantedPosterQualityTypeToBgPath = {
  [_SP.DataManager.DataEnumTypeConfig.EWantedPosterRelicQuality.Negative] = "/Game/UI/Common/Atlas/Sprites/Common/ItemBg/ItemBgQuality/ItemMedium/T_Common_ItemMedium_Negative.T_Common_ItemMedium_Negative",
  [_SP.DataManager.DataEnumTypeConfig.EWantedPosterRelicQuality.Blue] = "/Game/UI/Common/Atlas/Sprites/Common/ItemBg/ItemBgQuality/ItemMedium/T_Common_ItemMedium_03.T_Common_ItemMedium_03",
  [_SP.DataManager.DataEnumTypeConfig.EWantedPosterRelicQuality.Purple] = "/Game/UI/Common/Atlas/Sprites/Common/ItemBg/ItemBgQuality/ItemMedium/T_Common_ItemMedium_04.T_Common_ItemMedium_04",
  [_SP.DataManager.DataEnumTypeConfig.EWantedPosterRelicQuality.Gold] = "/Game/UI/Common/Atlas/Sprites/Common/ItemBg/ItemBgQuality/ItemMedium/T_Common_ItemMedium_05.T_Common_ItemMedium_05"
}

function lt_CSM_PUI_WP_RelicItem:OnConstruct_Extend(RelicID)
  self.Delegate_ClickEvent = _SP.DeclarationUtil.LuaDelegate()
  if self.WidgetBP.Btn_Click then
    self.Button_Click_OnButtonClickedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_Click.OnClicked, self, self.OnButtonClicked)
  end
  self:SetRelicID(RelicID)
end

function lt_CSM_PUI_WP_RelicItem:OnDestruct_Extend()
  self.Delegate_ClickEvent:UnBind()
  if self.Button_Click_OnButtonClickedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Button_Click_OnButtonClickedHandle)
    self.Button_Click_OnButtonClickedHandle = nil
  end
end

function lt_CSM_PUI_WP_RelicItem:SetRelicID(RelicID)
  local RelicData_P = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterRelicTable, RelicID)
  if RelicData_P then
    local BgIcon = WantedPosterQualityTypeToBgPath[RelicData_P.Quality] and WantedPosterQualityTypeToBgPath[RelicData_P.Quality] or DefaultQualityBgPath
    self:LoadIcon(BgIcon, self, self.OnLoadIcon, self.WidgetBP.Img_QualityBg)
  end
  local RelicData_C = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterRelic, RelicID)
  if RelicData_C then
    self:LoadIcon(RelicData_C.IconPath, self, self.OnLoadIcon, self.WidgetBP.Img_Icon)
  end
  if self.WidgetBP.Img_SubIcon ~= nil then
    self.WidgetBP.Img_SubIcon:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if self.WidgetBP.Img_SubIcon then
    self.WidgetBP.Img_SubIcon:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function lt_CSM_PUI_WP_RelicItem:BindClickEvent(LuaObject, Callback, ...)
  if self.WidgetBP.Btn_Click then
    self.WidgetBP.Btn_Click:SetVisibility(UE.ESlateVisibility.Visible)
  end
  self.Delegate_ClickEvent:Bind(LuaObject, Callback, ...)
end

function lt_CSM_PUI_WP_RelicItem:UnBindClickEvent()
  self.Delegate_ClickEvent:UnBind()
end

function lt_CSM_PUI_WP_RelicItem:OnLoadIcon(Texture, UImage)
  if not Texture or not UImage then
    return
  end
  UImage:SetBrushFromTexture(Texture)
end

function lt_CSM_PUI_WP_RelicItem:OnButtonClicked()
  self.Delegate_ClickEvent:ExecuteIfBind()
end

return lt_CSM_PUI_WP_RelicItem
