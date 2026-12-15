local c_UMG_RealtySystem_Character_Select = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RealtySystem_Character_Select:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Invite_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Invite_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_SidePopup_R_Top_1_TextBlock_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.OwnUISystem = self.ParentSubModule:GetSubModuleSystem("InteractFurnitureCharacterSelectUI")
  if not self.OwnUISystem then
    _SP.Logger.Log("c_UMG_RealtySystem_Character_Select:OnInitialize OwnUISystem unavailable\239\188\129")
  end
  self.ItemClickBinds = {}
  self.Stage2RichText = self.ParentSubModule.SubModuleConfig.Stage2RichText or {}
end

function c_UMG_RealtySystem_Character_Select:OnUnInitialize()
end

function c_UMG_RealtySystem_Character_Select:OnShow()
  self:SetWidgetLuaBindingLocalizedText("Btn_Invite_Key_Console_WBPText", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("UMG_SidePopup_R_Top_1_TextBlock_Name_Text", 1925100111)
  self:SetWidgetLuaBindingLocalizedText("Btn_Invite_Text_Info_Text", 1925100112)
  self.CurSelectedCharacterIndex = 1
  local DisplayCharNum = 0
  if self.OwnUISystem then
    DisplayCharNum = self.OwnUISystem:GetDisPlayCharacterListNum() or 0
  end
  self.WidgetBP.List_Character:BP_SetListItems(DisplayCharNum)
  self.WidgetBP.List_Character:BP_SetSelectedItem(0)
end

function c_UMG_RealtySystem_Character_Select:OnHidden()
end

function c_UMG_RealtySystem_Character_Select:BindEvent_List_Character_BP_OnEntryInitialized(Index, Widget, _EntryWidgetControllerID)
  Index = Index + 1
  _SP.UIManager:SetNavigationContextId(Widget, 2, false)
  Widget:NativeSetSelect(self.CurSelectedCharacterIndex == Index)
  if self.ItemClickBinds[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemClickBinds[Index])
    self.ItemClickBinds[Index] = nil
  end
  if not self.OwnUISystem then
    return
  end
  Widget.ItemContent:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  local CharacterInfo = self.OwnUISystem:GetCharacterBaseInfo(Index) or {}
  local ElementType = CharacterInfo.Element_Type or 1
  local Rare_Type = CharacterInfo.Rare_Type or 1
  local AffinityLevel, AffinityStage = self.OwnUISystem:GetAffinityLevelAndStageByCharacterID(Index)
  local ColorText = self.Stage2RichText[math.max(1, AffinityStage or 0)] or ""
  local LevelText = string.format("<img id=\"%s\"/>%s%s", ColorText, _SP.MultiLanguageManager:GetLanguageTransData(1000012134), tostring(AffinityLevel or 0))
  if Widget.ItemContent and Widget.ItemContent.Txt_Num then
    Widget.ItemContent.Txt_Num:SetText(LevelText)
  end
  local RareIconPath = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common, tonumber(Rare_Type))
  if RareIconPath then
    self:LoadIcon(RareIconPath, self, self.OnCharacterListLoadIcon, Index, "Img_Bg_Quality")
  end
  local CardIconPath = CharacterInfo.GetCardIcon and CharacterInfo:GetCardIcon() or nil
  if CardIconPath then
    self:LoadIcon(CardIconPath, self, self.OnCharacterListLoadIcon, Index, "Img_Item")
  end
  if Widget.Slot_CornerGroup then
    if ElementType then
      Widget.Slot_CornerGroup:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Slot_CornerGroup:SetActiveByTag(_SP.UIManager.UIManagerConfig.CommonItemTagGroup.Character)
      local CornerGroup = Widget.Slot_CornerGroup:GetActiveChildWidget()
      if CornerGroup then
        CornerGroup.Img_InFormation:SetVisibility(UE.ESlateVisibility.Collapsed)
        local ElementPath = self.OwnUISystem:GetCharacterElementPath(ElementType)
        self:LoadIcon(ElementPath, self, self.LoadElementIcon, Index)
      end
    else
      Widget.Slot_CornerGroup:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  Widget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Slot_Marked:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Slot_CornerTag:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Slot_State:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.ItemClickBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnCharacterItemClick, Index)
end

function c_UMG_RealtySystem_Character_Select:OnCharacterListLoadIcon(Texture, EntryIndex, WidgetName)
  local ImgWidget = self.WidgetBP.List_Character:GetEntryWidgetFromItem(EntryIndex - 1)
  if not Texture or not ImgWidget then
    return
  end
  if ImgWidget and ImgWidget.ItemContent and ImgWidget.ItemContent[WidgetName] then
    ImgWidget.ItemContent[WidgetName]:SetBrushFromTexture(Texture)
  end
end

function c_UMG_RealtySystem_Character_Select:LoadElementIcon(Texture, Index)
  local ImgWidget = self.WidgetBP.List_Character:GetEntryWidgetFromItem(Index - 1)
  if not Texture or not ImgWidget then
    return
  end
  local FinalWidget = ImgWidget.Slot_CornerGroup and ImgWidget.Slot_CornerGroup:GetActiveChildWidget()
  if FinalWidget and FinalWidget.Img_Attribute then
    FinalWidget.Img_Attribute:SetBrushFromTexture(Texture)
  end
end

function c_UMG_RealtySystem_Character_Select:BindEvent_List_Character_BP_OnEntryReleased(TaskIndex, TaskViewWidget, _EntryWidgetControllerID)
  TaskIndex = TaskIndex + 1
  if self.ItemClickBinds[TaskIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemClickBinds[TaskIndex])
    self.ItemClickBinds[TaskIndex] = nil
  end
end

function c_UMG_RealtySystem_Character_Select:OnCharacterItemClick(_DelegateID, Index)
  if self.CurSelectedCharacterIndex == Index then
    return
  end
  local Widget = self.WidgetBP.List_Character:GetEntryWidgetFromItem(Index - 1)
  if not Widget then
    return
  end
  Widget:NativeSetSelect(true)
  local OldWidget = self.WidgetBP.List_Character:GetEntryWidgetFromItem(self.CurSelectedCharacterIndex - 1)
  if OldWidget then
    OldWidget:NativeSetSelect(false)
  end
  self.CurSelectedCharacterIndex = Index
  self.WidgetBP.List_Character:BP_SetSelectedItem(self.CurSelectedCharacterIndex - 1)
end

function c_UMG_RealtySystem_Character_Select:BindEvent_Btn_Invite_ButtonClickedEvent()
  if self.OwnUISystem ~= nil then
    self.OwnUISystem:ConfirmInviteCharacter(self.CurSelectedCharacterIndex)
  end
end

function c_UMG_RealtySystem_Character_Select:BindEvent_UMG_SidePopup_R_Top_1_Btn_Close_ButtonClickedEvent()
  if self.OwnUISystem ~= nil then
    self.OwnUISystem:TryExitSystem()
  end
end

return c_UMG_RealtySystem_Character_Select
