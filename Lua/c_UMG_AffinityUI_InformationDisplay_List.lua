local c_UMG_AffinityUI_InformationDisplay_List = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AffinityUI_InformationDisplay_List:OnInitialize()
  self.AffinityMainUI = self:GetSubModuleSystem("AffinityMainUI")
  self.InformationDisplayList = self.WidgetBP.List_InformationDisplay
  self.InformationDisplayListBindEvents = {}
  self:InitListHandle()
  self.ItemKeyOrderList = {
    "Impression",
    "Identity",
    "Birthday",
    "BloodType",
    "Preference",
    "Interests",
    "Description"
  }
  self.InfoDisplayLayoutList = {
    0,
    2,
    1,
    1,
    1,
    1,
    2
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.LabelIconPathList = self.ParentSubModule.SubModuleConfig.LabelIconPathList
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.ImpressionRedDotRegIDs = {}
  self.OnSwitchCharacterShowDeleID = self.AffinityMainUI:RegisterOnSwitchCharacterShow(self, self.OnSwitchCharacterShow)
end

function c_UMG_AffinityUI_InformationDisplay_List:OnUnInitialize()
  self:UnInitListHandle()
  self:ClearIconLoader()
  self:UnRegisterAllImpressionRedDot()
  if self.OnSwitchCharacterShowDeleID then
    self.AffinityMainUI:UnRegisterOnSwitchCharacterShow(self.OnSwitchCharacterShowDeleID)
    self.OnSwitchCharacterShowDeleID = nil
  end
end

function c_UMG_AffinityUI_InformationDisplay_List:OnShow()
  self:RefreshList()
  _SP.UIManager:SwitchFocus(self.WidgetBP)
end

function c_UMG_AffinityUI_InformationDisplay_List:OnHidden()
end

function c_UMG_AffinityUI_InformationDisplay_List:OnSwitchCharacterShow()
  self:RefreshList()
  _SP.UIManager:SwitchFocus(self.WidgetBP, false)
end

function c_UMG_AffinityUI_InformationDisplay_List:RefreshList()
  self.CurrDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  self.InformationDisplayList:SetEntryList(self.InfoDisplayLayoutList)
end

function c_UMG_AffinityUI_InformationDisplay_List:InitListHandle()
  self.InformationDisplayListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.InformationDisplayList.BP_OnEntryInitialized, self, self.OnInformationDisplayListInitialized)
  self.InformationDisplayListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.InformationDisplayList.BP_OnEntryReleased, self, self.OnInformationDisplayListReleased)
end

function c_UMG_AffinityUI_InformationDisplay_List:UnInitListHandle()
  if self.InformationDisplayListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.InformationDisplayListInitHandle)
    self.InformationDisplayListInitHandle = nil
  end
  if self.InformationDisplayListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.InformationDisplayListReleaseHandle)
    self.InformationDisplayListReleaseHandle = nil
  end
end

function c_UMG_AffinityUI_InformationDisplay_List:ClearIconLoader()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_AffinityUI_InformationDisplay_List:OnInformationDisplayListInitialized(DelegateID, Index, Widget)
  local DataKey, LayoutType = self.ItemKeyOrderList[Index + 1], self.InfoDisplayLayoutList[Index + 1]
  local DisplayData = self.CurrDetailData and self.CurrDetailData[DataKey] or nil
  if not DisplayData or 0 == DisplayData then
    self.InformationDisplayList:SetItemIsVisible(Index, false)
    return
  end
  self.InformationDisplayList:SetItemIsVisible(Index, true)
  local DisplayType = self.ParentSubModule.SubModuleConfig.DataKeyTransMap[DataKey]
  if DisplayType then
    Widget.SPTextBlock_Type:SetText(_SP.MultiLanguageManager:GetLanguageTransData(DisplayType))
  end
  local DisplayText = _SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(DisplayData))
  if 0 == LayoutType then
    local LabelIconPath = self.LabelIconPathList[self.CurrDetailData.Stage]
    Widget.WidgetSwitcher_Bg:SetActiveWidgetIndex(self.CurrDetailData.Stage - 1)
    Widget.SPTextBlock_Label:SetText(DisplayText)
    self.IconLoader:LoadIcon(LabelIconPath, self, self.OnLoadLabelIcon, Widget.Image_Label)
    Widget:PlayAnimation(Widget.Icon_Loop, 0, 0)
    self:RegisterImpressionRedDot(Index + 1, Widget)
  elseif 1 == LayoutType then
    Widget.SPTextBlock_Info:SetText(DisplayText)
  elseif 2 == LayoutType then
    Widget.SPRichTextBlock_Describe:SetText(DisplayText)
  end
  self:BindInformationDisplayListEvent(Index + 1, Widget)
end

function c_UMG_AffinityUI_InformationDisplay_List:OnInformationDisplayListReleased(DelegateID, Index, Widget)
  self:UnBindInformationDisplayListEvent(Index + 1)
  self:UnRegisterImpressionRedDot(Index + 1)
end

function c_UMG_AffinityUI_InformationDisplay_List:RegisterImpressionRedDot(ItemIndex, Widget)
  self:UnRegisterImpressionRedDot(ItemIndex)
  if not self.RedDotUIModule then
    return
  end
  local RedDotWidget = Widget and Widget.UMG_Common_RedDot
  local CharUID = self.AffinityMainUI:GetCurrentCharacterUID()
  if RedDotWidget and CharUID and CharUID > 0 then
    self.ImpressionRedDotRegIDs[ItemIndex] = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Affinity_ImpressionItem, RedDotWidget, CharUID)
  end
end

function c_UMG_AffinityUI_InformationDisplay_List:UnRegisterImpressionRedDot(ItemIndex)
  if self.RedDotUIModule and self.ImpressionRedDotRegIDs[ItemIndex] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.ImpressionRedDotRegIDs[ItemIndex])
    self.ImpressionRedDotRegIDs[ItemIndex] = nil
  end
end

function c_UMG_AffinityUI_InformationDisplay_List:UnRegisterAllImpressionRedDot()
  if self.RedDotUIModule then
    for _, RegID in pairs(self.ImpressionRedDotRegIDs) do
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegID)
    end
  end
  self.ImpressionRedDotRegIDs = {}
end

function c_UMG_AffinityUI_InformationDisplay_List:OnLoadLabelIcon(Image, Widget)
  if Image and Widget then
    Widget:SetBrushFromMaterial(Image)
  end
end

function c_UMG_AffinityUI_InformationDisplay_List:BindInformationDisplayListEvent(ItemIndex, Widget)
  self:UnBindInformationDisplayListEvent(ItemIndex)
  self.InformationDisplayListBindEvents[ItemIndex] = {}
end

function c_UMG_AffinityUI_InformationDisplay_List:UnBindInformationDisplayListEvent(ItemIndex)
end

return c_UMG_AffinityUI_InformationDisplay_List
