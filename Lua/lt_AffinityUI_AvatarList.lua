local lt_AffinityUI_AvatarList = {}

function lt_AffinityUI_AvatarList:OnConstruct(ViewModel, ParentController, WidgetBP)
  self.ViewModel = ViewModel
  self.ParentController = ParentController
  self.AvatarList = WidgetBP
  self.AffinityMainUI = self.ParentController:GetSubModuleSystem("AffinityMainUI")
  self.AvatarListBindEvents = {}
  self.ParentType = self.ParentController.ParentSubModule.SubModuleConfig.AvatarListParentType.PC
  self.RedDotUIModule = self.ParentController.ParentSubModule:GetOtherSubModule("RedDotUI")
  self.AvatarRedDotRegIDs = {}
  self:InitAvatarList()
  self:RegisterCharacterDelegateEvent()
end

function lt_AffinityUI_AvatarList:OnDestruct()
  self:UnRegisterCharacterDelegateEvent()
  self:UnInitAvatarList()
  self:UnBindAvatarEvents()
  self:UnRegisterAllAvatarRedDot()
end

function lt_AffinityUI_AvatarList:InitAvatarList()
  self.AvatarListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.AvatarList.BP_OnEntryInitialized, self, self.OnAvatarListInitialized)
  self.AvatarListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.AvatarList.BP_OnEntryReleased, self, self.OnAvatarListReleased)
  self.AvatarListInitFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.AvatarList.BP_OnListInitFinished, self, self.OnAvatarListInitFinished)
end

function lt_AffinityUI_AvatarList:UnInitAvatarList()
  if self.AvatarListInitHandle ~= nil then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.AvatarListInitHandle)
    self.AvatarListInitHandle = nil
  end
  if nil ~= self.AvatarListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.AvatarListReleaseHandle)
    self.AvatarListReleaseHandle = nil
  end
  if self.AvatarListInitFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.AvatarListInitFinishedHandle)
    self.AvatarListInitFinishedHandle = nil
  end
end

function lt_AffinityUI_AvatarList:RegisterCharacterDelegateEvent()
  if self.AffinityMainUI then
    self.OnSwitchCharacterShowDeleID = self.AffinityMainUI:RegisterOnSwitchCharacterShow(self, self.OnSwitchCharacterShow)
    self.OnCharacterSelectionChangedDeleID = self.AffinityMainUI:RegisterOnCharacterSelectionChanged(self, self.OnCharacterSelectionChanged)
    self.OnCharacterIndexChangedDeleID = self.AffinityMainUI:RegisterOnCharacterIndexChanged(self, self.OnCharacterIndexChanged)
  end
end

function lt_AffinityUI_AvatarList:UnRegisterCharacterDelegateEvent()
  if self.OnSwitchCharacterShowDeleID then
    self.AffinityMainUI:UnRegisterOnSwitchCharacterShow(self.OnSwitchCharacterShowDeleID)
    self.OnSwitchCharacterShowDeleID = nil
  end
  if self.OnCharacterSelectionChangedDeleID then
    self.AffinityMainUI:UnRegisterOnCharacterSelectionChanged(self.OnCharacterSelectionChangedDeleID)
    self.OnCharacterSelectionChangedDeleID = nil
  end
  if self.OnCharacterIndexChangedDeleID then
    self.AffinityMainUI:UnRegisterOnCharacterIndexChanged(self.OnCharacterIndexChangedDeleID)
    self.OnCharacterIndexChangedDeleID = nil
  end
end

function lt_AffinityUI_AvatarList:OnAvatarListInitialized(DelegateID, Index, Widget)
  local AvatarIndex = Index + 1
  self:RefreshAvatar(AvatarIndex)
  self:BindAvatarEvent(AvatarIndex, Widget)
  self:RegisterAvatarRedDot(AvatarIndex, Widget)
  if self.ParentType == self.ParentController.ParentSubModule.SubModuleConfig.AvatarListParentType.PC then
    Widget:PlayAnimation(Widget.List_In_PC)
  elseif self.ParentType == self.ParentController.ParentSubModule.SubModuleConfig.AvatarListParentType.Mobile then
    Widget:PlayAnimation(Widget.List_In_Mobile)
  end
  local CharacterData = self.AffinityMainUI:GetCharacterDataByIndex(AvatarIndex)
  local bSelected = nil ~= CharacterData and CharacterData.UniqueID == self.AffinityMainUI:GetTargetCharacterUID()
  Widget.Selected:SetVisibility(bSelected and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function lt_AffinityUI_AvatarList:OnAvatarListReleased(DelegateID, Index, Widget)
  local AvatarIndex = Index + 1
  self:UnBindAvatarEvent(AvatarIndex)
  self:UnRegisterAvatarRedDot(AvatarIndex)
end

function lt_AffinityUI_AvatarList:RegisterAvatarRedDot(AvatarIndex, Widget)
  self:UnRegisterAvatarRedDot(AvatarIndex)
  if not self.RedDotUIModule then
    return
  end
  local CharacterData = self.AffinityMainUI:GetCharacterDataByIndex(AvatarIndex)
  local RedDotWidget = Widget and Widget.UMG_Common_RedDot
  if CharacterData and CharacterData.UniqueID and RedDotWidget then
    self.AvatarRedDotRegIDs[AvatarIndex] = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Affinity_Character, RedDotWidget, CharacterData.UniqueID)
  end
end

function lt_AffinityUI_AvatarList:UnRegisterAvatarRedDot(AvatarIndex)
  if self.RedDotUIModule and self.AvatarRedDotRegIDs[AvatarIndex] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.AvatarRedDotRegIDs[AvatarIndex])
    self.AvatarRedDotRegIDs[AvatarIndex] = nil
  end
end

function lt_AffinityUI_AvatarList:UnRegisterAllAvatarRedDot()
  if self.RedDotUIModule then
    for _, RegID in pairs(self.AvatarRedDotRegIDs) do
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegID)
    end
  end
  self.AvatarRedDotRegIDs = {}
end

function lt_AffinityUI_AvatarList:OnAvatarListInitFinished()
  self:RefreshAvatarShowState()
end

function lt_AffinityUI_AvatarList:BindAvatarEvent(Index, Widget)
  self:UnBindAvatarEvent(Index)
  self.AvatarListBindEvents[Index] = {
    OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Select.OnClicked, self, self.OnAvatarClicked, Index)
  }
end

function lt_AffinityUI_AvatarList:UnBindAvatarEvent(Index)
  local BindEvent = self.AvatarListBindEvents[Index]
  if _SP.SPUtil.CountTableNum(BindEvent) > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindEvent.OnClicked)
  end
  self.AvatarListBindEvents[Index] = {}
end

function lt_AffinityUI_AvatarList:UnBindAvatarEvents()
  for index, _ in pairs(self.AvatarListBindEvents) do
    self:UnBindAvatarEvent(index)
  end
  self.AvatarListBindEvents = {}
end

function lt_AffinityUI_AvatarList:RefreshAvatar(AvatarIndex)
  local CharacterData = self.AffinityMainUI:GetCharacterDataByIndex(AvatarIndex)
  if CharacterData then
    local AvatarIconPath = self.AffinityMainUI:GetCharacterAvatarIconPath(CharacterData.CharacterID)
    self.ParentController.IconLoader:LoadIcon(AvatarIconPath, self, self.OnLoadAvatarIcon, AvatarIndex, CharacterData.RareType)
  end
end

function lt_AffinityUI_AvatarList:GetWidgetByCharacterUniqueID(CharacterUniqueID)
  if not (CharacterUniqueID and self.AffinityMainUI) or not self.AvatarList then
    return nil
  end
  local CharacterUID2IndexMap = self.AffinityMainUI:GetCharacterUniqueID2IndexMap()
  if not CharacterUID2IndexMap then
    return nil
  end
  local AvatarIndex = CharacterUID2IndexMap[CharacterUniqueID]
  if not AvatarIndex then
    return nil
  end
  return self.AvatarList:GetEntryWidgetFromItem(AvatarIndex - 1)
end

function lt_AffinityUI_AvatarList:OnAvatarClicked(DelegateID, Index)
  local Widget = self.AvatarList:GetEntryWidgetFromItem(Index - 1)
  local CurrentCharacterUID = self.AffinityMainUI:GetTargetCharacterUID()
  if Widget then
    local CharacterData = self.AffinityMainUI:GetCharacterDataByIndex(Index)
    if CharacterData and CharacterData.UniqueID ~= CurrentCharacterUID then
      self.AffinityMainUI:SetCurrentCharacterUID(CharacterData.UniqueID)
    end
  end
end

function lt_AffinityUI_AvatarList:OnLoadAvatarIcon(Image, Index, RareType)
  local Widget = self.AvatarList:GetEntryWidgetFromItem(Index - 1)
  if Image and Widget then
    local ImageMaterial = Widget.Image_HeadIcon:GetDynamicMaterial()
    if ImageMaterial then
      ImageMaterial:SetTextureParameterValue("BaseTexture", Image)
    end
    if RareType == _SP.DataManager.DataEnumTypeConfig.ItemRare.Gold then
      Widget.Img_Quality:SetColorAndOpacity(Widget.SSR)
      Widget.Img_Quality_Circle:SetColorAndOpacity(Widget.SSR)
    elseif RareType == _SP.DataManager.DataEnumTypeConfig.ItemRare.Purple then
      Widget.Img_Quality:SetColorAndOpacity(Widget.SR)
      Widget.Img_Quality_Circle:SetColorAndOpacity(Widget.SR)
    end
  end
end

function lt_AffinityUI_AvatarList:OnSwitchCharacterShow()
  self:RefreshAvatarShowState()
end

function lt_AffinityUI_AvatarList:OnCharacterSelectionChanged()
  self:RefreshAvatarShowState()
  local index = self.AffinityMainUI:GetTargetAvatarIndex()
  local widget = nil ~= index and self.AvatarList:GetEntryWidgetFromItem(index - 1) or nil
  if nil ~= widget then
    widget:PlayAnimation(widget.Tab_Select_In)
  end
end

function lt_AffinityUI_AvatarList:OnCharacterIndexChanged()
  local CharacterListLen = _SP.SPUtil.CountTableNum(self.AffinityMainUI:GetCharacterDataList())
  self:RefreshAvatarList(CharacterListLen)
end

function lt_AffinityUI_AvatarList:RefreshAvatarList(AvatarLen)
  self.AvatarList:BP_ResetItems(AvatarLen)
end

function lt_AffinityUI_AvatarList:SetParentType(Type)
  self.ParentType = Type
end

function lt_AffinityUI_AvatarList:RefreshAvatarShowState()
  local ListLen = self.AvatarList:GetListItems()
  local CurrentAvatarIndex = self.AffinityMainUI:GetTargetAvatarIndex()
  for index = 1, ListLen do
    local Widget = self.AvatarList:GetEntryWidgetFromItem(index - 1)
    if Widget then
      Widget.Selected:SetVisibility(CurrentAvatarIndex == index and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    end
  end
end

return lt_AffinityUI_AvatarList
