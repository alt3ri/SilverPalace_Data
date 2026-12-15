local lt_CSM_PUI_WP_BlessItem = _SP.MakeClass("Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/lt_CSM_PUI_ControllerBase")
local DefaultQualityBgPath = "/Game/UI/Common/Atlas/Sprites/Common/ItemBg/ItemBgQuality/ItemMedium/T_Common_ItemMedium_01.T_Common_ItemMedium_01"
local WantedPosterQualityTypeToBgPath = {
  [_SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Negative] = "/Game/UI/Common/Atlas/Sprites/Common/ItemBg/ItemBgQuality/ItemMedium/T_Common_ItemMedium_Negative.T_Common_ItemMedium_Negative",
  [_SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Blue] = "/Game/UI/Common/Atlas/Sprites/Common/ItemBg/ItemBgQuality/ItemMedium/T_Common_ItemMedium_03.T_Common_ItemMedium_03",
  [_SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Purple] = "/Game/UI/Common/Atlas/Sprites/Common/ItemBg/ItemBgQuality/ItemMedium/T_Common_ItemMedium_04.T_Common_ItemMedium_04",
  [_SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Gold] = "/Game/UI/Common/Atlas/Sprites/Common/ItemBg/ItemBgQuality/ItemMedium/T_Common_ItemMedium_05.T_Common_ItemMedium_05"
}

function lt_CSM_PUI_WP_BlessItem:OnConstruct_Extend(BlessID)
  self.Delegate_ClickEvent = _SP.DeclarationUtil.LuaDelegate()
  if self.WidgetBP.Btn_Click then
    self.Button_Click_OnButtonClickedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_Click.OnClicked, self, self.OnButtonClicked)
  end
  self:SetBlessID(BlessID)
end

function lt_CSM_PUI_WP_BlessItem:OnDestruct_Extend()
  self.Delegate_ClickEvent:UnBind()
  if self.Button_Click_OnButtonClickedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Button_Click_OnButtonClickedHandle)
    self.Button_Click_OnButtonClickedHandle = nil
  end
end

function lt_CSM_PUI_WP_BlessItem:SetBlessID(BlessID)
  local BlessUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterBlessTable, BlessID)
  if BlessUIConfig then
    local MainIconConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BlessMainIconTable, BlessUIConfig.MainIconId)
    if MainIconConfig then
      self:LoadIcon(MainIconConfig.IconPath, self, self.OnLoadIcon, self.WidgetBP.Img_Icon)
    end
    local SubIconConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BlessSubIconTable, BlessUIConfig.SubIconId)
    if SubIconConfig then
      if self.WidgetBP.Img_SubIcon then
        self.WidgetBP.Img_SubIcon:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
      self:LoadIcon(SubIconConfig.IconPath, self, self.OnLoadIcon, self.WidgetBP.Img_SubIcon)
    end
    local BlessConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterBlessTable, BlessID)
    if BlessConfig then
      local BgIcon = WantedPosterQualityTypeToBgPath[BlessConfig.BlessType] and WantedPosterQualityTypeToBgPath[BlessConfig.BlessType] or DefaultQualityBgPath
      self:LoadIcon(BgIcon, self, self.OnLoadIcon, self.WidgetBP.Img_QualityBg)
    end
  end
end

function lt_CSM_PUI_WP_BlessItem:BindClickEvent(LuaObject, Callback, ...)
  if self.WidgetBP.Btn_Click then
    self.WidgetBP.Btn_Click:SetVisibility(UE.ESlateVisibility.Visible)
  end
  self.Delegate_ClickEvent:Bind(LuaObject, Callback, ...)
end

function lt_CSM_PUI_WP_BlessItem:UnBindClickEvent()
  self.Delegate_ClickEvent:UnBind()
end

function lt_CSM_PUI_WP_BlessItem:OnLoadIcon(Texture, UImage)
  if not Texture or not UImage then
    return
  end
  UImage:SetBrushFromTexture(Texture)
end

function lt_CSM_PUI_WP_BlessItem:OnButtonClicked()
  self.Delegate_ClickEvent:ExecuteIfBind()
end

return lt_CSM_PUI_WP_BlessItem
