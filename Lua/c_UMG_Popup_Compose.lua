local c_UMG_Popup_Compose = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Popup_Compose:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ComposeName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    PreviewComposeName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ComposeTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ComposeTip = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.OnRefreshFallView_SkillHandle = _SP.DelegateEntry:RegisterContainerRefresh(self.WidgetBP.FallView_Skill.OnSimpleFallViewRefreshItem, self, self.OnRefreshFallView_Skill)
  self.OnRefreshFallView_AttributeHandle = _SP.DelegateEntry:RegisterContainerRefresh(self.WidgetBP.FallView_Attribute.OnSimpleFallViewRefreshItem, self, self.OnRefreshFallView_Attribute)
  self:SetWidgetLuaBindingLocalizedText("ComposeTitle", 1900999003)
  self:SetWidgetLuaBindingLocalizedText("ComposeTip", 1900999014)
end

function c_UMG_Popup_Compose:OnUnInitialize()
  _SP.DelegateEntry:UnRegisterCppDelegate(self.OnRefreshFallView_SkillHandle)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.OnRefreshFallView_AttributeHandle)
end

function c_UMG_Popup_Compose:OnShow()
  if self.WidgetBP.UMG_Common_SuccessMessage and self.WidgetBP.UMG_Common_SuccessMessage.Button_Quit then
    self.WidgetBP.UMG_Common_SuccessMessage.Button_Quit:SetFocus()
  end
end

function c_UMG_Popup_Compose:OnHidden()
end

function c_UMG_Popup_Compose:SetComposeCreature(NewCreatureID, OldCreatureData)
  self.ViewModel:OpenWidget(self.WidgetName)
  local SilverCreatureModule = self:GetOtherSubModule("SilverCreatureSystem")
  local SilverCreatureDataSystem
  if SilverCreatureModule then
    SilverCreatureDataSystem = SilverCreatureModule:GetSubModuleSystem("SCData")
  end
  local CreatureUITable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SilverCreatureUITable)
  if not CreatureUITable or not SilverCreatureDataSystem then
    return
  end
  self.AttributeInfoList = {}
  local NewAttributes = SilverCreatureModule:GetSCShowAttributesByBindID(NewCreatureID)
  local NewStatus = SilverCreatureDataSystem:GetSCDataByBindID(NewCreatureID)
  if not NewStatus then
    _SP.Logger.LogWarn("c_UMG_Popup_Compose:SetComposeCreature can not find CreatureID %d Status", NewCreatureID)
    return
  end
  local NewRaceID = NewStatus.ID
  local OldAttributes = OldCreatureData.SCShowAttributes
  local OldRaceID = OldCreatureData.SCData.ID
  for Index, value in pairs(OldAttributes) do
    local Data = {}
    Data.AttributeID = OldAttributes[Index].ID
    Data.ShowName = OldAttributes[Index].ShowName
    Data.CurValue = OldAttributes[Index].Value
    Data.PreviewValue = 0
    if Index <= #NewAttributes then
      Data.PreviewValue = NewAttributes[Index].Value
    end
    self.AttributeInfoList[#self.AttributeInfoList + 1] = Data
  end
  self:SetWidgetLuaBindingLocalizedText("ComposeName", CreatureUITable[OldRaceID].Name)
  self:SetWidgetLuaBindingLocalizedText("PreviewComposeName", CreatureUITable[NewRaceID].Name)
  self.WidgetBP.FallView_Attribute:SetShowItemCount(#self.AttributeInfoList)
  self:GetFakeSkillPreview(CreatureUITable[OldRaceID])
end

function c_UMG_Popup_Compose:GetFakeSkillPreview(OldCreatureUIInfo)
  self.SkillInfoList = {}
  local UIInfo = OldCreatureUIInfo
  if not UIInfo then
    self.WidgetBP.FallView_Skill:SetShowItemCount(#self.SkillInfoList)
    return
  end
  local SkillPreviewAttrList = UIInfo.SkillPreviewAttr
  local SkillPreviewValueList = UIInfo.SkillPreviewValue
  if not SkillPreviewValueList or not SkillPreviewAttrList then
    self.WidgetBP.FallView_Skill:SetShowItemCount(#self.SkillInfoList)
    return
  end
  for index, DescID in ipairs(SkillPreviewAttrList) do
    local Data = {}
    Data.ShowName = _SP.MultiLanguageManager:GetLanguageTransData(DescID)
    Data.CurValue = SkillPreviewValueList[index]
    Data.PreviewValue = SkillPreviewValueList[index]
    self.SkillInfoList[#self.SkillInfoList + 1] = Data
  end
  self.WidgetBP.FallView_Skill:SetShowItemCount(#self.SkillInfoList)
end

function c_UMG_Popup_Compose:OnRefreshFallView_Attribute()
  local DataList = self.AttributeInfoList
  local FallView = self.WidgetBP.FallView_Attribute
  local EntryWidgetList = FallView:GetAllContainerItem():ToTable()
  local topIndex = FallView.CurrentTopIndex
  for WidgetIndex, EntryWidget in ipairs(EntryWidgetList) do
    local DataIndex = WidgetIndex + topIndex
    if DataIndex <= #DataList then
      local Data = DataList[DataIndex]
      _SP.UIManager.UIIconManager:LoadAttributeIcon(Data.AttributeID, self, self.OnLoadAttributeIconFinished, EntryWidget)
      EntryWidget.TextBlock_AttributeName:SetText(Data.ShowName)
      EntryWidget.TextBlock_Value:SetText(Data.CurValue)
      local PreviewValueText = "   "
      if type(Data.PreviewValue) == "number" then
        if Data.CurValue < Data.PreviewValue then
          PreviewValueText = "<SilverCreatture_PromoteBlue>" .. Data.PreviewValue .. "</>"
          EntryWidget.Image_Change:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        elseif Data.CurValue == Data.PreviewValue then
          PreviewValueText = Data.PreviewValue
          EntryWidget.Image_Change:SetVisibility(UE.ESlateVisibility.Hidden)
        else
          PreviewValueText = "<Red>" .. Data.PreviewValue .. "</>"
          EntryWidget.Image_Change:SetVisibility(UE.ESlateVisibility.Hidden)
        end
      end
      EntryWidget.SPRichTextBlock_PreviewValue:SetText(PreviewValueText)
    end
  end
end

function c_UMG_Popup_Compose:OnRefreshFallView_Skill()
  local DataList = self.SkillInfoList
  local FallView = self.WidgetBP.FallView_Skill
  local EntryWidgetList = FallView:GetAllContainerItem():ToTable()
  local topIndex = FallView.CurrentTopIndex
  for WidgetIndex, EntryWidget in ipairs(EntryWidgetList) do
    local DataIndex = WidgetIndex + topIndex
    if DataIndex <= #DataList then
      local Data = DataList[DataIndex]
      EntryWidget.Image_Change:SetVisibility(UE.ESlateVisibility.Hidden)
      EntryWidget.TextBlock_AttributeName:SetText(Data.ShowName)
      EntryWidget.TextBlock_Value:SetText(Data.CurValue)
      EntryWidget.SPRichTextBlock_PreviewValue:SetText(Data.PreviewValue)
    end
  end
end

function c_UMG_Popup_Compose:OnLoadAttributeIconFinished(Image, EntryWidget)
  EntryWidget.Image_Attribute:SetBrushFromTexture(Image)
end

function c_UMG_Popup_Compose:OnInterfaceClose()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_Popup_Compose:Button_Quit_OnClicked()
  self:OnInterfaceClose()
end

function c_UMG_Popup_Compose:UpdateTips(DeviceType)
  if not DeviceType then
    return
  end
  if self.WidgetBP.UMG_Common_SuccessMessage and self.WidgetBP.UMG_Common_SuccessMessage.TextBlock_tip then
    self:SetWidgetLuaBindingLocalizedText("ComposeTip", 1010700014)
  end
end

return c_UMG_Popup_Compose
