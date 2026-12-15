local c_UMG_VehicleOverviewUI_Attribute_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_VehicleOverviewUI_Attribute_Popup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.AttributeDataList = {}
  self.ShowDescButtonBinds = {}
  self.DataSystem = self:GetSubModuleSystem("DataSystem")
  self.AttributeList = self.WidgetBP and self.WidgetBP.UniFallView_Arr
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_VehicleOverviewUI_Attribute_Popup:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self.AttributeDataList = {}
  for k, v in pairs(self.ShowDescButtonBinds) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.ShowDescButtonBinds = {}
end

function c_UMG_VehicleOverviewUI_Attribute_Popup:OnShow()
  local MainFrameModule = self.ParentSubModule:GetMainFrameModule()
  if nil ~= MainFrameModule then
    MainFrameModule:SetTabShortcutKeyEnable(false)
  end
  self:RefreshAttributeList()
end

function c_UMG_VehicleOverviewUI_Attribute_Popup:OnHidden()
  local MainFrameModule = self.ParentSubModule:GetMainFrameModule()
  if nil ~= MainFrameModule then
    MainFrameModule:SetTabShortcutKeyEnable(true)
  end
end

function c_UMG_VehicleOverviewUI_Attribute_Popup:RefreshAttributeList()
  if not self.DataSystem then
    _SP.Logger.LogWarn("c_UMG_VehicleOverviewUI_Attribute_Popup:RefreshAttributeList DataSystem is nil")
    return
  end
  self.AttributeDataList = self.DataSystem:GetDetailAttributeList() or {}
  if self.AttributeList then
    self.AttributeList:ClearItems()
    self.AttributeList:BP_SetListItems(#self.AttributeDataList)
  end
end

function c_UMG_VehicleOverviewUI_Attribute_Popup:BindEvent_UniFallView_Arr_BP_OnListInitFinished()
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0)
end

function c_UMG_VehicleOverviewUI_Attribute_Popup:BindEvent_UniFallView_Arr_BP_OnEntryInitialized(Index, Widget)
  if not Widget then
    return
  end
  Index = Index + 1
  local Data = self.AttributeDataList[Index]
  if not Data then
    return
  end
  local ShowName = _SP.MultiLanguageManager:GetLanguageTransData(Data.AttributeName) or ""
  Widget.Img_Bg:SetVisibility(1 == Index % 2 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  Widget.Text_Name:SetText(ShowName)
  Widget.Text_BaseValue:SetText(Data.AttributeValue)
  if self.IconLoader and Data.AttributeIcon then
    self.IconLoader:LoadIcon(Data.AttributeIcon, self, self.OnAttributeIconLoaded, Widget.Img_Icon)
  end
  if Data.AttributeDesc then
    local Desc = _SP.MultiLanguageManager:GetLanguageTransData(Data.AttributeDesc) or ""
    Widget.Button_Tips:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self:ClearButtonEvent(Index)
    if self.ShowDescButtonBinds[Index] == nil then
      self.ShowDescButtonBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Tips.Btn_ClickArea.OnClicked, self, self.OnClickedShowAttrDesc, Widget, ShowName, Desc)
    end
    _SP.UIManager:SetNavigationContextId(Widget, 1)
  else
    Widget.Button_Tips:SetVisibility(UE.ESlateVisibility.Collapsed)
    _SP.UIManager:SetNavigationContextId(Widget, 0)
  end
end

function c_UMG_VehicleOverviewUI_Attribute_Popup:BindEvent_UniFallView_Arr_BP_OnEntryReleased(Index, Widget)
  if not Widget then
    return
  end
  Index = Index + 1
  self:ClearButtonEvent(Index)
end

function c_UMG_VehicleOverviewUI_Attribute_Popup:ClearButtonEvent(Index)
  local DelegateID = self.ShowDescButtonBinds[Index]
  if DelegateID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(DelegateID)
    self.ShowDescButtonBinds[Index] = nil
  end
end

function c_UMG_VehicleOverviewUI_Attribute_Popup:OnAttributeIconLoaded(Texture, Widget)
  if Texture and Widget then
    Widget:SetBrushFromTexture(Texture)
  end
end

function c_UMG_VehicleOverviewUI_Attribute_Popup:BindEvent_UMG_Close_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  if self.ViewModel then
    self.ViewModel:CloseWidget(self.WidgetName)
  end
end

function c_UMG_VehicleOverviewUI_Attribute_Popup:OnClickedShowAttrDesc(DelegateID, Widget, ShowName, Desc)
  local OtherSubModule = self:GetOtherSubModule("GlobalFloatingPrompt")
  local OtherConfig = {ShowName = ShowName, Desc = Desc}
  if OtherSubModule and Widget and Widget.Button_Tips then
    OtherSubModule:AddFloatingWindowToTarget(Widget.Button_Tips, 10008, nil, OtherConfig)
  end
end

return c_UMG_VehicleOverviewUI_Attribute_Popup
