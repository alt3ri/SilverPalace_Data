local c_UMG_Team_TeamList_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Team_TeamList_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TeamList_Title = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamList_Num = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.TeamUISystem = self.ParentSubModule.SubSystems.TeamUISystem
  self.TeamUIEntryClickHandle = {}
  self.TeamUIEntryRenameHandle = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_Team_TeamList_V2 : PlayerDetailDataModule is nil")
    return
  end
  self.PlayerDetailSystem = PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
  if not self.PlayerDetailSystem then
    _SP.Logger.LogWarn("c_UMG_Team_TeamList_V2 : PlayerDetailSystem is nil")
    return
  end
end

function c_UMG_Team_TeamList_V2:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_Team_TeamList_V2:RefreshTeamInfo(inTeamID, TeamName)
  local ItemsNum = self.WidgetBP.List_Team:GetListItems()
  for i = 1, ItemsNum do
    local TeamID = self.AllTeamInfo[i].TeamID
    if inTeamID == TeamID then
      local Widget = self.WidgetBP.List_Team:GetEntryWidgetFromItem(i - 1)
      if Widget then
        Widget.Text_Team:SetText(TeamName)
        return
      end
    end
  end
end

function c_UMG_Team_TeamList_V2:OnShow()
  self.RefreshTeamNameHandle = self.TeamUISystem.OnEventRefreshTeamName:Register(self, self.RefreshTeamInfo)
  self.RefreshPanelHandle = self.TeamUISystem.OnEventRefreshPanel:Register(self, self.OnRefreshPanel)
  self.AllTeamInfo = self.TeamUISystem:GetAllTeamInfoList()
  self:SetWidgetLuaBindingLocalizedText("TeamList_Title", 1010800010)
  self:SetWidgetLuaBindingValue("TeamList_Num", self.TeamUISystem.PreviewTeamID .. "/" .. #self.AllTeamInfo)
  self.TeamUIEntryInitHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Team.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.TeamUIEntryReleasedHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Team.BP_OnEntryReleased, self, self.OnEntryReleased)
  self.WidgetBP.List_Team:BP_SetListItems(#self.AllTeamInfo)
  self.WidgetBP.List_Team:BP_ScrollItemIntoView(self.TeamUISystem.PreviewTeamID - 1)
  self.WidgetBP.List_Team:BP_SetSelectedItem(self.TeamUISystem.PreviewTeamID - 1)
end

function c_UMG_Team_TeamList_V2:OnRefreshPanel()
  self.AllTeamInfo = self.TeamUISystem:GetAllTeamInfoList()
  self:OnRefreshTeamInfo()
  self.WidgetBP.List_Team:BP_ScrollItemIntoView(self.TeamUISystem.PreviewTeamID - 1)
  self.WidgetBP.List_Team:BP_SetSelectedItem(self.TeamUISystem.PreviewTeamID - 1)
end

function c_UMG_Team_TeamList_V2:OnRefreshTeamInfo()
  local num = self.WidgetBP.List_Team:GetListItems()
  for i = 1, num do
    local widget = self.WidgetBP.List_Team:GetEntryWidgetFromItem(i - 1)
    if widget then
      self:OnRefreshTeamListItem(widget, self.AllTeamInfo[i], i)
    end
  end
end

function c_UMG_Team_TeamList_V2:OnRefreshTeamName()
  local num = self.WidgetBP.List_Team:GetListItems()
  for i = 1, num do
    local widget = self.WidgetBP.List_Team:GetEntryWidgetFromItem(i - 1)
    if widget then
      widget.Text_Team:SetText(self.AllTeamInfo[i].TeamName)
    end
  end
end

function c_UMG_Team_TeamList_V2:OnEntryInitialized(DelegateID, itemIndex, Item)
  local index = itemIndex + 1
  self.BPItemList = {}
  local TeamID = self.AllTeamInfo[index].TeamID
  local Widget = Item
  if not Widget then
    return
  end
  if self.TeamUIEntryClickHandle[index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TeamUIEntryClickHandle[index])
  end
  if self.TeamUIEntryRenameHandle[index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TeamUIEntryRenameHandle[index])
  end
  self.TeamUIEntryClickHandle[index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Click.OnClicked, self, function()
    self:OnItemClicked(TeamID, itemIndex)
  end)
  self.TeamUIEntryRenameHandle[index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ChangeName.OnClicked, self, function()
    self:OnClickChangeName(TeamID)
  end)
  local AllTeamInfo = self.AllTeamInfo or self.TeamUISystem:GetAllTeamInfoList()
  local TeamData = AllTeamInfo[index]
  self:OnRefreshTeamListItem(Widget, TeamData, index)
end

function c_UMG_Team_TeamList_V2:OnEntryReleased(DelegateID, itemIndex, Item)
  local index = itemIndex + 1
  if self.TeamUIEntryClickHandle[index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TeamUIEntryClickHandle[index])
    self.TeamUIEntryClickHandle[index] = nil
  end
  if self.TeamUIEntryRenameHandle[index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TeamUIEntryRenameHandle[index])
    self.TeamUIEntryRenameHandle[index] = nil
  end
end

function c_UMG_Team_TeamList_V2:OnItemClicked(TeamID, index)
  self.TeamUISystem:ChangePreviewTeam(TeamID)
  local ItemsNum = self.WidgetBP.List_Team:GetListItems()
  for i = 1, ItemsNum do
    local curWidget = self.WidgetBP.List_Team:GetEntryWidgetFromItem(i - 1)
    if curWidget then
      curWidget.Panel_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  local Widget = self.WidgetBP.List_Team:GetEntryWidgetFromItem(index)
  if Widget then
    Widget.Panel_Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self:SetWidgetLuaBindingValue("TeamList_Num", index + 1 .. "/" .. #self.AllTeamInfo)
end

function c_UMG_Team_TeamList_V2:OnHidden()
  if self.TeamUIEntryInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TeamUIEntryInitHandle)
    self.TeamUIEntryInitHandle = nil
  end
  if self.TeamUIEntryReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TeamUIEntryReleasedHandle)
    self.TeamUIEntryReleasedHandle = nil
  end
  for _, v in pairs(self.TeamUIEntryClickHandle) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.TeamUIEntryClickHandle = {}
  for _, v in pairs(self.TeamUIEntryRenameHandle) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.TeamUIEntryRenameHandle = {}
  self.TeamUISystem.OnEventRefreshTeamName:UnRegister(self.RefreshTeamNameHandle)
  self.TeamUISystem.OnEventRefreshPanel:UnRegister(self.RefreshPanelHandle)
end

function c_UMG_Team_TeamList_V2:OnClickChangeName(TeamID)
  self.ViewModel:OpenWidget("UMG_Team_Rename")
  local UMG_Team_Rename = self.ViewModel:GetWidgetLuaObject("UMG_Team_Rename")
  UMG_Team_Rename:SetSelfTeamID(TeamID)
end

function c_UMG_Team_TeamList_V2:OnRefreshTeamListItem(widget, TeamData, teamIndex)
  local text = _SP.MultiLanguageManager:GetLanguageTransData(1010800004)
  widget.Text_Enable:SetText(text)
  widget.Text_Team:SetText(TeamData.TeamName)
  widget.Panel_Enable:SetVisibility(UE.ESlateVisibility.Collapsed)
  if TeamData.TeamID == self.TeamUISystem:GetCurrentTeamID() then
    widget.Panel_Enable:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  for i = 1, 4 do
    self:SetTeamListItemRole(widget["Role_" .. i], TeamData.Characters[i], teamIndex, i)
  end
  local bSelected = TeamData.TeamID == self.TeamUISystem.PreviewTeamID
  widget.Panel_Select:SetVisibility(bSelected and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  if bSelected then
    self:SetWidgetLuaBindingValue("TeamList_Num", teamIndex .. "/" .. #self.AllTeamInfo)
  end
end

function c_UMG_Team_TeamList_V2:SetTeamListItemRole(Widget, characterInstID, teamIndex, teamSlot)
  if nil ~= characterInstID and 0 ~= characterInstID then
    Widget.Slot_Empty:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.ItemContent:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Slot_CornerGroup:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local roleBaseInfo = self.PlayerDetailSystem:GetCharacterBaseInfo(characterInstID)
    local level = roleBaseInfo.level
    local elementType = roleBaseInfo.Element_Type
    local rareType = roleBaseInfo.Rare_Type
    Widget.ItemContent.Txt_Num:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. tostring(level))
    local rareBgPath = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common, tonumber(rareType))
    if rareBgPath then
      self.IconLoader:LoadIcon(rareBgPath, self, self.OnTeamListRoleLoadIcon, self.WidgetBP.List_Team, teamIndex, teamSlot, "Img_Bg_Quality", true)
    end
    Widget.Slot_CornerGroup:SetActiveByTag("CharacterIdentity")
    local SingleTagWidget = Widget.Slot_CornerGroup:GetActiveChildWidget()
    if SingleTagWidget then
      local ElementData = self.TeamUISystem:OnGetElementTypeData(elementType)
      if ElementData and ElementData.ElementIconColor then
        self.IconLoader:LoadIcon(ElementData.ElementIconColor, self, self.OnTeamListRoleLoadTagIcon, self.WidgetBP.List_Team, teamIndex, teamSlot, "Slot_CornerGroup", "Img_Attribute")
      end
      local IdentityData = self.TeamUISystem:OnGetIdentityTypeData(roleBaseInfo.Identity_Type)
      if IdentityData and IdentityData.IconPath then
        self.IconLoader:LoadIcon(IdentityData.IconPath, self, self.OnTeamListRoleLoadTagIcon, self.WidgetBP.List_Team, teamIndex, teamSlot, "Slot_CornerGroup", "Img_CharacterGuideBook")
        SingleTagWidget.Img_CharacterGuideBook:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
    end
    local HeadIconPath = self.PlayerDetailSystem:GetCharacterCardIcon(characterInstID)
    Widget.ItemContent.Img_Item:SetVisibility(HeadIconPath and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    if HeadIconPath then
      self.IconLoader:LoadIcon(HeadIconPath, self, self.OnTeamListRoleLoadIcon, self.WidgetBP.List_Team, teamIndex, teamSlot, "Img_Item", true)
    end
    if Widget.ItemContent.VX_Gold then
      if tonumber(rareType) == _SP.DataManager.DataEnumTypeConfig.ItemRare.Gold then
        Widget.ItemContent.VX_Gold:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      else
        Widget.ItemContent.VX_Gold:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
  else
    Widget.ItemContent:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Slot_CornerGroup:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Slot_Empty:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Slot_Empty:SetActiveByTag("Empty")
  end
end

function c_UMG_Team_TeamList_V2:OnTeamListRoleLoadIcon(Texture, ListWidget, Index, Slot, WidgetName, IsInItemContent)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  local TargetWidget
  if not IsInItemContent then
    TargetWidget = ImgWidget["Role_" .. Slot][WidgetName]
  else
    TargetWidget = ImgWidget["Role_" .. Slot].ItemContent[WidgetName]
  end
  if TargetWidget then
    TargetWidget:SetBrushFromTexture(Texture)
  end
end

function c_UMG_Team_TeamList_V2:OnTeamListRoleLoadTagIcon(Texture, ListWidget, Index, Slot, SlotName, WidgetName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  local RoleWidget = ImgWidget["Role_" .. Slot]
  if not RoleWidget or not RoleWidget[SlotName] then
    return
  end
  local TagWidget = RoleWidget[SlotName]:GetActiveChildWidget()
  if TagWidget and TagWidget[WidgetName] then
    TagWidget[WidgetName]:SetBrushFromTexture(Texture)
  end
end

function c_UMG_Team_TeamList_V2:OnLoadIcon(Texture, ImgWidget)
  if not ImgWidget then
    return
  end
  ImgWidget:SetBrushFromTexture(Texture)
end

function c_UMG_Team_TeamList_V2:OnLoadMaterialIcon(Texture, ImgWidget, MaterialName)
  if not ImgWidget then
    return
  end
  local ImgWidgetM = ImgWidget:GetDynamicMaterial()
  ImgWidgetM:SetTextureParameterValue(MaterialName, Texture)
end

function c_UMG_Team_TeamList_V2:OnListLoadIcon(Texture, ListWidget, Index, WidgetName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  ImgWidget[WidgetName]:SetBrushFromTexture(Texture)
end

function c_UMG_Team_TeamList_V2:OnListLoadMaterialIcon(Texture, ListWidget, Index, WidgetName, MaterialName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  local ImgWidgetM = ImgWidget[WidgetName]:GetDynamicMaterial()
  ImgWidgetM:SetTextureParameterValue(MaterialName, Texture)
end

function c_UMG_Team_TeamList_V2:Btn_Enable_OnButtonClicked()
  self.TeamUISystem:EnableTeam()
  self.TeamUISystem:ChangeTeamLayer(self.ParentSubModule.SubModuleConfig.TeamLayerEnum.TeamShow)
end

function c_UMG_Team_TeamList_V2:Btn_StartFight_OnButtonClicked()
  if self.TeamUISystem.TmpTeamType == _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_DUNGEON then
    local RepeatableDungeonSystemModule = self:GetOtherSubModule("RepeatableDungeonSystem")
    if RepeatableDungeonSystemModule then
      self.TeamUISystem:SetInBattle()
      RepeatableDungeonSystemModule:ReqEnterDungeon(self.TeamUISystem.TmpTeamID)
    end
  elseif self.TeamUISystem.TmpTeamType == _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_WANTED then
    local WantedPosterEnter = self:GetOtherSubModule("WantedPosterEnter")
    if WantedPosterEnter then
      self.TeamUISystem:SetInBattle()
      WantedPosterEnter:RequestEnterWP(self.TeamUISystem.TmpTeamData.WantedPosterID)
    end
  end
end

function c_UMG_Team_TeamList_V2:Btn_FastFormation_OnButtonClicked()
  self.TeamUISystem:SetIsSingle(false)
  self.TeamUISystem:ChangeTeamLayer(self.ParentSubModule.SubModuleConfig.TeamLayerEnum.TeamList_SelectList)
end

return c_UMG_Team_TeamList_V2
