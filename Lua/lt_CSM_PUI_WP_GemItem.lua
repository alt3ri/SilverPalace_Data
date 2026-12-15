local lt_CSM_PUI_WP_GemItem = _SP.MakeClass("Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/lt_CSM_PUI_ControllerBase")
local GemTypeToBgPath = {
  [1] = "/Game/UI/Common/Atlas/Sprites/Common/ItemBg/ItemBgQuality/ItemMedium/T_Common_ItemMedium_Catalyst.T_Common_ItemMedium_Catalyst",
  [2] = "/Game/UI/Common/Atlas/Sprites/Common/ItemBg/ItemBgQuality/ItemMedium/T_Common_ItemMedium_Evolution.T_Common_ItemMedium_Evolution",
  [3] = "/Game/UI/Common/Atlas/Sprites/Common/ItemBg/ItemBgQuality/ItemMedium/T_Common_ItemMedium_Fusion.T_Common_ItemMedium_Fusion"
}
local DefaultGemTypeToBgPath = GemTypeToBgPath[1]

function lt_CSM_PUI_WP_GemItem:OnConstruct_Extend(GemID)
  self.Delegate_ClickEvent = _SP.DeclarationUtil.LuaDelegate()
  if self.WidgetBP.Btn_Click then
    self.Button_Click_OnButtonClickedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_Click.OnClicked, self, self.OnButtonClicked)
  end
  self:SetGemID(GemID)
end

function lt_CSM_PUI_WP_GemItem:OnDestruct_Extend()
  self.Delegate_ClickEvent:UnBind()
  if self.Button_Click_OnButtonClickedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Button_Click_OnButtonClickedHandle)
    self.Button_Click_OnButtonClickedHandle = nil
  end
end

function lt_CSM_PUI_WP_GemItem:SetGemID(GemID)
  local WPGemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WPGem)
  local CurGemInfo = WPGemTable[tonumber(GemID)]
  if CurGemInfo then
    self:LoadIcon(CurGemInfo.GemIcon, self, self.OnLoadIcon, self.WidgetBP.Img_Icon)
  end
  local GemData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WPGem, GemID)
  if GemData then
    local BgIcon = GemTypeToBgPath[GemData.ModeType] and GemTypeToBgPath[GemData.ModeType] or DefaultGemTypeToBgPath
    self:LoadIcon(BgIcon, self, self.OnLoadIcon, self.WidgetBP.Img_QualityBg)
  end
  if self.WidgetBP.Img_SubIcon then
    self.WidgetBP.Img_SubIcon:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function lt_CSM_PUI_WP_GemItem:BindClickEvent(LuaObject, Callback, ...)
  if self.WidgetBP.Btn_Click then
    self.WidgetBP.Btn_Click:SetVisibility(UE.ESlateVisibility.Visible)
  end
  self.Delegate_ClickEvent:Bind(LuaObject, Callback, ...)
end

function lt_CSM_PUI_WP_GemItem:UnBindClickEvent()
  self.Delegate_ClickEvent:UnBind()
end

function lt_CSM_PUI_WP_GemItem:OnLoadIcon(Texture, UImage)
  if not Texture or not UImage then
    return
  end
  UImage:SetBrushFromTexture(Texture)
end

function lt_CSM_PUI_WP_GemItem:OnButtonClicked()
  self.Delegate_ClickEvent:ExecuteIfBind()
end

return lt_CSM_PUI_WP_GemItem
