local c_UMG_Team_MainPanel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Team_MainPanel:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TeamMain_FastFormation = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamMain_BtnIsEnable = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamMain_EnableButtonVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TeamMain_LevelTipsVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TeamMain_FightButtonVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TeamMain_BtnIsEnable_Fight = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamMain_LevelTips = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamMain_NotTmpClickVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TeamMain_NotTmpInfoVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TeamMain_PresetTeamDataVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TeamMain_InListBtnVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TeamMain_BtnJeweledVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TeamMain_NotTmpInfoVisi2 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TeamMain_NotTmpInfoVisi1 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Invite_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMGTeamAddRolesBtn_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Invite_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMGTeamAddRolesBtn_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Invite_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMGTeamAddRolesBtn_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Invite_4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMGTeamAddRolesBtn_4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:BindingKey2TargetKey()
  self:SetWidgetLuaBindingValue("TeamMain_InListBtnVis", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("TeamMain_BtnJeweledVisi", UE.ESlateVisibility.Collapsed)
  self.TeamUISystem = self.ParentSubModule.SubSystems.TeamUISystem
  self.ItemClickHandle = {}
  self.ItemHoveredHandle = {}
  self.ItemUnHoveredHandle = {}
  self.RefreshPanelHandle = self.TeamUISystem.OnEventRefreshPanel:Register(self, self.RefreshTeamInfo)
  self.UniFallViewGemHandle = {}
  self.UniFallViewGemReleasedHandle = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_Team_MainPanel : PlayerDetailDataModule is nil")
    return
  end
  self.PlayerDetailSystem = PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
  if not self.PlayerDetailSystem then
    _SP.Logger.LogWarn("c_UMG_Team_MainPanel : PlayerDetailSystem is nil")
    return
  end
  self.AddRolesBtnWidgets = {
    self.WidgetBP.UMGTeamAddRolesBtn_1,
    self.WidgetBP.UMGTeamAddRolesBtn_2,
    self.WidgetBP.UMGTeamAddRolesBtn_3,
    self.WidgetBP.UMGTeamAddRolesBtn_4
  }
  self.InviteBtnWidgets = {
    self.WidgetBP.Btn_Invite_1,
    self.WidgetBP.Btn_Invite_2,
    self.WidgetBP.Btn_Invite_3,
    self.WidgetBP.Btn_Invite_4
  }
end

function c_UMG_Team_MainPanel:BindingKey2TargetKey()
  self.ViewModel:BindWidgetLuaBindingKeyToTargetKey(self.ControllerID, "TeamMain_NotTmpInfoVisi1", "TeamMain_NotTmpInfoVisi")
  self.ViewModel:BindWidgetLuaBindingKeyToTargetKey(self.ControllerID, "TeamMain_NotTmpInfoVisi2", "TeamMain_NotTmpInfoVisi")
end

function c_UMG_Team_MainPanel:OnUnInitialize()
  self.TeamUISystem.OnEventRefreshPanel:UnRegister(self.RefreshPanelHandle)
  for _, handle in pairs(self.UniFallViewGemHandle) do
    _SP.DelegateEntry:UnRegisterCppDelegate(handle)
  end
  self.UniFallViewGemHandle = {}
  for _, handle in pairs(self.UniFallViewGemReleasedHandle) do
    _SP.DelegateEntry:UnRegisterCppDelegate(handle)
  end
  self.UniFallViewGemReleasedHandle = {}
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_Team_MainPanel:OnShow()
  self.InviteItemUnHoveredHandle = {}
  self.InviteItemHoveredHandle = {}
  for i = 1, 4 do
    local InviteWidget = self.WidgetBP["Btn_Invite_" .. i]
    self.InviteItemUnHoveredHandle[i] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(InviteWidget.OnUnHovered, self, function()
      self:InviteButtonUnHovered(i)
    end)
    self.InviteItemHoveredHandle[i] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(InviteWidget.OnHovered, self, function()
      self:InviteButtonHovered(i)
    end)
  end
  if not self.ShowRoleHandle then
    self.ShowRoleHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnTeamCharacterReady, self, self.OnTeamCharacterReady)
  end
  self:SetWidgetLuaBindingLocalizedText("TeamMain_FastFormation", 1010800002)
  self:SetWidgetLuaBindingLocalizedText("TeamMain_BtnIsEnable_Fight", 1010800022)
  if not self.TeamUISystem:IsTmpTeam() then
    self:HideForModelLoading()
    self:InitTeamNumberList()
  else
    self.TeamUISystem:TryReqTmpTeam()
  end
  self:RefreshTeamInfo()
  _SP.UIManager:SwitchFocus(self.WidgetBP.Btn_Invite_1)
end

function c_UMG_Team_MainPanel:InitTeamNumberList()
  self.WidgetBP.UniFallView:SetScrollbarVisibility(UE.ESlateVisibility.Collapsed)
  self.AllTeamInfo = self.TeamUISystem.AllTeamInfo
  self.ItemInitHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.ItemReleasedHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView.BP_OnEntryReleased, self, self.OnEntryReleased)
  self.ItemSelectHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView.BP_OnItemSelectionChanged, self, self.OnItemSelectionChanged, true, true)
  local len = _SP.SPUtil.CountTableNum(self.AllTeamInfo)
  self.WidgetBP.UniFallView:BP_SetListItems(len)
  self.WidgetBP.UniFallView:BP_SetSelectedItem(self.TeamUISystem.PreviewTeamID - 1)
end

function c_UMG_Team_MainPanel:ResetCharacterSlotPos()
  for index = 1, 4 do
    local bInsideView, UESlotUIPosition = self.TeamUISystem:GetSubModuleOtherSystem("TeamCharacterManager"):GetUIPositionBySlotIndex(index)
    if bInsideView then
      local resetPosWidget = self.WidgetBP["Panel_" .. index]
      if resetPosWidget then
        local Slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(resetPosWidget)
        if Slot then
          local scale = UE.UWidgetLayoutLibrary.GetViewportScale(_SP.GetWorld())
          local scaledUESlotUIPosition = UESlotUIPosition / scale
          Slot:SetPosition(scaledUESlotUIPosition)
          Slot:SetAlignment(UE.FVector2D(0.5, 1))
          local anchor = UE.FAnchors()
          anchor.Minimum = UE.FVector2D(0, 0)
          anchor.Maximum = UE.FVector2D(0, 0)
          Slot:SetAnchors(anchor)
          _SP.Logger.Log(table.concat({
            "c_UMG_Team_MainPanel:SetTeamNameBoard index = ",
            index,
            " UESlotUIPosition X = ",
            UESlotUIPosition.X,
            " Y = ",
            UESlotUIPosition.Y,
            "scale = ",
            scale,
            " scaledUESlotUIPosition X = ",
            scaledUESlotUIPosition.X,
            " Y = ",
            scaledUESlotUIPosition.Y
          }))
        end
      end
    end
  end
end

function c_UMG_Team_MainPanel:OnEntryInitialized(DelegateID, itemIndex, Item)
  local index = itemIndex + 1
  _SP.Logger.Log("c_UMG_Team_MainPanel:OnEntryInitialized")
  self.BPItemList = {}
  local TeamID = self.AllTeamInfo[itemIndex + 1].TeamID
  local Widget = Item
  if not Widget then
    return
  end
  Widget.Text_ID:SetText(tostring(TeamID))
  if self.ItemClickHandle[index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemClickHandle[index])
  end
  if self.ItemHoveredHandle[index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemHoveredHandle[index])
  end
  if self.ItemUnHoveredHandle[index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemUnHoveredHandle[index])
  end
  self.ItemClickHandle[index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Click.OnClicked, self, function()
    self:OnItemClicked(TeamID, itemIndex)
  end)
  self.ItemHoveredHandle[index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Click.OnHovered, self, function()
    self:OnItemHovered(Widget, itemIndex)
  end)
  self.ItemUnHoveredHandle[index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Click.OnUnHovered, self, function()
    self:OnItemUnHovered(Widget, itemIndex)
  end)
  self:OnItemSelectionChanged(nil, false, false)
end

function c_UMG_Team_MainPanel:OnEntryReleased(DelegateID, itemIndex, Item)
  local index = itemIndex + 1
  if self.ItemClickHandle[index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemClickHandle[index])
    self.ItemClickHandle[index] = nil
  end
  if self.ItemHoveredHandle[index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemHoveredHandle[index])
    self.ItemHoveredHandle[index] = nil
  end
  if self.ItemUnHoveredHandle[index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemUnHoveredHandle[index])
    self.ItemUnHoveredHandle[index] = nil
  end
end

function c_UMG_Team_MainPanel:OnItemClicked(TeamID, index)
  self.TeamUISystem:ChangePreviewTeam(TeamID)
  self.WidgetBP.UniFallView:BP_SetSelectedItem(index)
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    _SP.UIManager:ResetCurrentNavigationView()
    self:InviteButtonUnHovered(self.HoveredInviteButtonIndex)
    _SP.UIManager:SetNextNavigationTo(self.WidgetBP)
  end
end

function c_UMG_Team_MainPanel:OnItemHovered(Widget, itemIndex)
  local selectedItem = self.WidgetBP.UniFallView:BP_GetSelectedItem()
  if selectedItem == itemIndex then
    return
  end
  Widget:PlayAnimation(Widget.Team_Tab_Highlighted)
end

function c_UMG_Team_MainPanel:OnItemUnHovered(Widget, itemIndex)
  local selectedItem = self.WidgetBP.UniFallView:BP_GetSelectedItem()
  if selectedItem == itemIndex then
    return
  end
  Widget:PlayAnimation(Widget.Team_Tab_Normal)
end

function c_UMG_Team_MainPanel:OnItemSelectionChanged(DelegateID, needPlaySelectAnim, needScroll)
  local ItemsNum = self.WidgetBP.UniFallView:GetListItems()
  for i = 1, ItemsNum do
    local Widget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(i - 1)
    if Widget then
      Widget:StopAnimation(Widget.Team_Tab_Select)
      Widget:PlayAnimation(Widget.Team_Tab_Normal)
    end
  end
  local selectedItem = self.WidgetBP.UniFallView:BP_GetSelectedItem()
  local Widget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(selectedItem)
  if needScroll and 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    self.WidgetBP.UniFallView:BP_ScrollItemIntoView(selectedItem)
  end
  if Widget then
    Widget:StopAnimation(Widget.Team_Tab_Normal)
    Widget:PlayAnimation(Widget.Team_Tab_Select)
  end
end

function c_UMG_Team_MainPanel:OnHidden()
  if self.ItemInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemInitHandle)
    self.ItemInitHandle = nil
  end
  if self.ItemReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemReleasedHandle)
    self.ItemReleasedHandle = nil
  end
  for _, v in pairs(self.ItemClickHandle) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.ItemHoveredHandle) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.ItemUnHoveredHandle) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.InviteItemHoveredHandle) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.InviteItemUnHoveredHandle) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemSelectHandle)
  self.ItemClickHandle = {}
  self.ItemHoveredHandle = {}
  self.ItemUnHoveredHandle = {}
  self.InviteItemHoveredHandle = {}
  self.InviteItemUnHoveredHandle = {}
  if self.ShowRoleHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.ShowRoleHandle)
    self.ShowRoleHandle = nil
  end
end

function c_UMG_Team_MainPanel:RefreshTeamInfo()
  if not self.TeamUISystem:IsTmpTeam() then
    self.WidgetBP.UniFallView:BP_SetSelectedItem(self.TeamUISystem.PreviewTeamID - 1)
    local has, Items = self.WidgetBP.UniFallView:BP_GetSelectedItems()
    self.WidgetBP.UniFallView:BP_ScrollItemIntoView(self.TeamUISystem.PreviewTeamID - 1)
  end
  local TeamData = self.TeamUISystem:GetPreviewTeamInfo()
  if not TeamData then
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID("TeamMain_PresetTeamDataVisi", UE.ESlateVisibility.Collapsed)
  else
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID("TeamMain_PresetTeamDataVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  for i = 1, 4 do
    local Switcher = self.WidgetBP["Switcher_" .. i]
    if not TeamData then
      Switcher:SetActiveWidgetIndex(1)
    elseif TeamData.Characters[i] and 0 ~= TeamData.Characters[i] then
      Switcher:SetActiveWidgetIndex(0)
      self:SetTeamNameBoard(i, TeamData.Characters[i])
    else
      Switcher:SetActiveWidgetIndex(1)
    end
  end
  if TeamData then
    if TeamData.Characters ~= nil then
      self.WidgetBP.Btn_Enable:SetIsEnabled(true)
      self:SetWidgetLuaBindingLocalizedText("TeamMain_BtnIsEnable", 1010800003)
    end
    if TeamData.TeamID == self.TeamUISystem.CurrentTeamID then
      self.WidgetBP.Btn_Enable:SetIsEnabled(false)
      self:SetWidgetLuaBindingLocalizedText("TeamMain_BtnIsEnable", 1010800004)
    end
  end
  self:CheckOpenTmpTeam()
  for i = 1, #self.AddRolesBtnWidgets do
    self.AddRolesBtnWidgets[i]:StopAnimation(self.AddRolesBtnWidgets[i].Btn_Selecte)
    self.AddRolesBtnWidgets[i]:PlayAnimation(self.AddRolesBtnWidgets[i].Btn_Normal)
    if self.HoveredInviteButtonIndex == i then
      self:InviteButtonHovered(i)
    end
  end
end

function c_UMG_Team_MainPanel:CheckOpenTmpTeam()
  if self.TeamUISystem:IsTmpTeam() then
    self:SetWidgetLuaBindingValue("TeamMain_FightButtonVis", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("TeamMain_EnableButtonVis", UE.ESlateVisibility.Collapsed)
    if self.TeamUISystem.TmpTeamData and self.TeamUISystem.TmpTeamData.RecommendLevel and self.TeamUISystem:GetAverageTeamLevel() < self.TeamUISystem.TmpTeamData.RecommendLevel then
      self:SetWidgetLuaBindingLocalizedText("TeamMain_LevelTips", 1010800017)
      self:SetWidgetLuaBindingValue("TeamMain_LevelTipsVis", UE.ESlateVisibility.SelfHitTestInvisible)
    else
      self:SetWidgetLuaBindingValue("TeamMain_LevelTipsVis", UE.ESlateVisibility.Collapsed)
    end
    local TeamData = self.TeamUISystem:GetPreviewTeamInfo()
    local isNull = true
    if TeamData then
      for i = 1, 4 do
        if TeamData.Characters[i] and 0 ~= TeamData.Characters[i] then
          isNull = false
          break
        end
      end
    end
    if isNull then
      self:SetWidgetLuaBindingValue("TeamMain_LevelTipsVis", UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue("TeamMain_FightButtonVis", UE.ESlateVisibility.Collapsed)
    end
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID("TeamMain_NotTmpInfoVisi", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("TeamMain_NotTmpClickVisi", UE.ESlateVisibility.Collapsed)
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, false, false, false, true)
  else
    self:SetWidgetLuaBindingValue("TeamMain_LevelTipsVis", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("TeamMain_FightButtonVis", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("TeamMain_EnableButtonVis", UE.ESlateVisibility.SelfHitTestInvisible)
    local TeamData = self.TeamUISystem:GetPreviewTeamInfo()
    local isNull = true
    if TeamData then
      for i = 1, 4 do
        if TeamData.Characters[i] and 0 ~= TeamData.Characters[i] then
          isNull = false
          break
        end
      end
    end
    if isNull then
      self:SetWidgetLuaBindingValue("TeamMain_EnableButtonVis", UE.ESlateVisibility.Collapsed)
    end
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID("TeamMain_NotTmpInfoVisi", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("TeamMain_NotTmpClickVisi", UE.ESlateVisibility.Visible)
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, false, false, false, true)
  end
end

function c_UMG_Team_MainPanel:OnTeamGemEntryInitialized(DelegateID, Index, Widget, curCharacterIndex)
  Index = Index + 1
  _SP.Logger.Log("c_UMG_Team_MainPanel : OnTeamGemEntryInitialized init " .. curCharacterIndex .. " " .. Index)
  if Widget then
    local teamGemInfo = self.TeamUISystem:GetPreviewTeamGemInfo()
    if not teamGemInfo then
      Widget.Image_JeweledIcon:SetVisibility(UE.ESlateVisibility.Collapsed)
      return
    end
    local characterGemInfo = teamGemInfo[curCharacterIndex]
    local CharacterID = characterGemInfo.CharacterID
    local gemSlotInfo = characterGemInfo.GemSlotInfo[Index]
    local hasCharacter = true
    if 0 == CharacterID then
      hasCharacter = false
    end
    local gemIconM = Widget.Image_JeweledIcon:GetDynamicMaterial()
    Widget.Image_JeweledIcon:SetVisibility(UE.ESlateVisibility.Collapsed)
    if gemSlotInfo.hasGem then
      local gemIconPath = self.TeamUISystem:GetGemIconPath(gemSlotInfo.GemData.ID)
      if gemIconPath then
        self.IconLoader:LoadIcon(gemIconPath.Icon, self, self.OnGemLoadIcon, curCharacterIndex, Index)
      end
    end
    if gemSlotInfo.canUse then
      gemIconM:SetScalarParameterValue("Desaturation", 0)
    else
      gemIconM:SetScalarParameterValue("Desaturation", 1)
    end
    _SP.Logger.Log("c_UMG_Team_MainPanel : OnTeamGemEntryInitialized finish " .. curCharacterIndex .. " " .. Index)
  end
end

function c_UMG_Team_MainPanel:OnTeamGemEntryReleased(DelegateID, Index, Widget, curCharacterIndex)
  Index = Index + 1
end

function c_UMG_Team_MainPanel:OnGemLoadIcon(Texture, CharacterIndex, GemIndex)
  local CharacterWidget = self.WidgetBP["Team_NameBoard_" .. CharacterIndex]
  if not CharacterWidget then
    return
  end
  local GemWidget = CharacterWidget.UniFallView_JeweledList:GetEntryWidgetFromItem(GemIndex - 1)
  if not GemWidget then
    return
  end
  local gemIconM = GemWidget.Image_JeweledIcon:GetDynamicMaterial()
  gemIconM:SetTextureParameterValue("BaseTexture", Texture)
  GemWidget.Image_JeweledIcon:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_Team_MainPanel:OnLoadIcon(Texture, ImgWidget)
  if not ImgWidget then
    return
  end
  ImgWidget:SetBrushFromTexture(Texture)
end

function c_UMG_Team_MainPanel:SetTeamNameBoard(index, CharacterID)
  local name = self.PlayerDetailSystem:GetCharacterName(CharacterID)
  local curCharacterID = self.PlayerDetailSystem:GetCharacterIDByInstID(CharacterID)
  if 1001 == curCharacterID then
    local playerInfo = _SP.NetWork:GetPlayerInfo()
    if playerInfo then
      name = playerInfo.role_name
    end
  end
  local roleBaseInfo = self.PlayerDetailSystem:GetCharacterBaseInfo(CharacterID)
  if not roleBaseInfo then
    return
  end
  local level = roleBaseInfo.level
  local identityType = roleBaseInfo.Identity_Type
  local elementType = roleBaseInfo.Element_Type
  local Widget = self.WidgetBP["Team_NameBoard_" .. index]
  if Widget then
    Widget.Text_Level:SetText(tostring(level))
    Widget.Text_Name:SetText(tostring(name))
    local elementIconPath = self.TeamUISystem:OnGetIconByElementType(elementType)
    if elementIconPath then
      self.IconLoader:LoadIcon(elementIconPath, self, self.OnLoadIcon, Widget.Image_Attribute)
      if self.ViewModel["CharacterElement" .. elementType] then
        Widget.Image_Attribute:SetColorAndOpacity(_SP.TypeConversion.toUELinearColor(self.ViewModel["CharacterElement" .. elementType]))
      end
    end
    local identityIconPath = self.TeamUISystem:OnGetIconByIdentityType(identityType)
    if identityIconPath then
      self.IconLoader:LoadIcon(identityIconPath, self, self.OnLoadIcon, Widget.Image_Type)
    end
    if self.UniFallViewGemHandle[index] then
      self:RefreshGemListInfo(index)
    else
      self.UniFallViewGemHandle[index] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_JeweledList.BP_OnEntryInitialized, self, self.OnTeamGemEntryInitialized, index)
      self.UniFallViewGemReleasedHandle[index] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_JeweledList.BP_OnEntryReleased, self, self.OnTeamGemEntryReleased, index)
      Widget.UniFallView_JeweledList:BP_SetListItems(3)
    end
    Widget:PlayAnimation(Widget.Common_In)
  end
end

function c_UMG_Team_MainPanel:RefreshGemListInfo(index)
  local Widget = self.WidgetBP["Team_NameBoard_" .. index]
  local ItemsNum = Widget.UniFallView_JeweledList:GetListItems()
  for j = 1, ItemsNum do
    local Widget = Widget.UniFallView_JeweledList:GetEntryWidgetFromItem(j - 1)
    if Widget then
      self:OnTeamGemEntryInitialized(nil, j - 1, Widget, index)
    end
  end
end

function c_UMG_Team_MainPanel:Btn_TeamList_OnButtonClicked()
  self.ViewModel:OpenWidget("UMG_Team_List")
  self.TeamUISystem:OnOutMain()
end

function c_UMG_Team_MainPanel:Btn_Left_OnButtonClicked()
  self.TeamUISystem:QuickSwitchTeam(-1)
end

function c_UMG_Team_MainPanel:Btn_Right_OnButtonClicked()
  self.TeamUISystem:QuickSwitchTeam(1)
end

function c_UMG_Team_MainPanel:Btn_FastFormation_OnButtonClicked()
  local SelectPanelLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_Team_SelectPanel")
  if SelectPanelLuaObject and SelectPanelLuaObject.bIsShow then
    return
  end
  self.TeamUISystem:SetIsSingle(false)
  self:OpenSelect()
  self:InviteButtonUnHovered(self.HoveredInviteButtonIndex)
  _SP.UIManager:DisableInput()
end

function c_UMG_Team_MainPanel:InviteButtonClicked(index)
  local SelectPanelLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_Team_SelectPanel")
  if SelectPanelLuaObject and SelectPanelLuaObject.bIsShow then
    return
  end
  self.TeamUISystem:OnClickPosition(index)
  self.TeamUISystem:SetIsSingle(true)
  self:OpenSelect()
  self.AddRolesBtnWidgets[index]:StopAnimation(self.AddRolesBtnWidgets[index].Btn_Foucs)
  self.AddRolesBtnWidgets[index]:PlayAnimation(self.AddRolesBtnWidgets[index].Btn_Selecte)
  self:InviteButtonUnHovered(index)
  _SP.UIManager:DisableInput()
end

function c_UMG_Team_MainPanel:InviteButtonHovered(index)
  if nil == index or 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
    return
  end
  if self.WidgetBP["Team_NameBoard_" .. index] then
    self.WidgetBP["Team_NameBoard_" .. index]:PlayAnimation(self.WidgetBP["Team_NameBoard_" .. index].Focus)
  end
  self.AddRolesBtnWidgets[index]:PlayAnimation(self.AddRolesBtnWidgets[index].Btn_Foucs)
  self.HoveredInviteButtonIndex = index
end

function c_UMG_Team_MainPanel:InviteButtonUnHovered(index)
  if nil == index or nil == self.AddRolesBtnWidgets then
    return
  end
  if nil == self.HoveredInviteButtonIndex and 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
    return
  end
  if self.WidgetBP["Team_NameBoard_" .. index] then
    self.WidgetBP["Team_NameBoard_" .. index]:PlayAnimationReverse(self.WidgetBP["Team_NameBoard_" .. index].Focus)
  end
  self.AddRolesBtnWidgets[index]:PlayAnimationReverse(self.AddRolesBtnWidgets[index].Btn_Foucs)
  if self.HoveredInviteButtonIndex == index then
    self.HoveredInviteButtonIndex = nil
  end
end

function c_UMG_Team_MainPanel:OpenSelect()
  self.ViewModel:OpenWidget("UMG_Team_Select")
  self.ViewModel:CloseWidget("UMG_Team_MainPanel")
  self.ViewModel:CloseWidget("UMG_Team_Main")
end

function c_UMG_Team_MainPanel:Btn_Enable_OnButtonClicked()
  self.TeamUISystem:EnableTeam()
end

function c_UMG_Team_MainPanel:Btn_StartFight_OnButtonClicked()
  if not self.TeamUISystem:CheckTmpTeamCanEnter() then
    return
  end
  if self.TeamUISystem.TmpTeamType == _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_DUNGEON then
    local RepeatableDungeonSystemModule = self:GetOtherSubModule("RepeatableDungeonSystem")
    if RepeatableDungeonSystemModule then
      self.TeamUISystem:SetInBattle()
      RepeatableDungeonSystemModule:ReqEnterDungeon(self.TeamUISystem.TmpTeamData.DungeonID)
    end
  elseif self.TeamUISystem.TmpTeamType == _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_WANTED then
    local WantedPosterEnter = self:GetOtherSubModule("WantedPosterEnter")
    if WantedPosterEnter then
      self.TeamUISystem:SetInBattle()
      WantedPosterEnter:RequestEnterWP(self.TeamUISystem.TmpTeamData.WantedPosterID)
    end
  end
end

function c_UMG_Team_MainPanel:OnBackToMain()
  self:CheckOpenTmpTeam()
end

function c_UMG_Team_MainPanel:OnOutMain()
end

function c_UMG_Team_MainPanel:Btn_Invite_1_OnButtonClicked()
  self:InviteButtonClicked(1)
end

function c_UMG_Team_MainPanel:Btn_Invite_2_OnButtonClicked()
  self:InviteButtonClicked(2)
end

function c_UMG_Team_MainPanel:Btn_Invite_3_OnButtonClicked()
  self:InviteButtonClicked(3)
end

function c_UMG_Team_MainPanel:Btn_Invite_4_OnButtonClicked()
  self:InviteButtonClicked(4)
end

function c_UMG_Team_MainPanel:Button_1_OnButtonClicked()
  self:InviteButtonClicked(1)
end

function c_UMG_Team_MainPanel:Button_2_OnButtonClicked()
  self:InviteButtonClicked(2)
  self.ParentSubModule:OnGuideAction("TeamGuide_Step2")
end

function c_UMG_Team_MainPanel:Button_3_OnButtonClicked()
  self:InviteButtonClicked(3)
end

function c_UMG_Team_MainPanel:Button_4_OnButtonClicked()
  self:InviteButtonClicked(4)
end

function c_UMG_Team_MainPanel:Button_1_OnButtonHovered()
  self.AddRolesBtnWidgets[1]:PlayAnimation(self.AddRolesBtnWidgets[1].Btn_Foucs)
end

function c_UMG_Team_MainPanel:Button_2_OnButtonHovered()
  self.AddRolesBtnWidgets[2]:PlayAnimation(self.AddRolesBtnWidgets[2].Btn_Foucs)
end

function c_UMG_Team_MainPanel:Button_3_OnButtonHovered()
  self.AddRolesBtnWidgets[3]:PlayAnimation(self.AddRolesBtnWidgets[3].Btn_Foucs)
end

function c_UMG_Team_MainPanel:Button_4_OnButtonHovered()
  self.AddRolesBtnWidgets[4]:PlayAnimation(self.AddRolesBtnWidgets[4].Btn_Foucs)
end

function c_UMG_Team_MainPanel:Button_1_OnButtonUnHovered()
  self.AddRolesBtnWidgets[1]:StopAnimation(self.AddRolesBtnWidgets[1].Btn_Foucs)
  self.AddRolesBtnWidgets[1]:PlayAnimation(self.AddRolesBtnWidgets[1].Btn_Normal)
end

function c_UMG_Team_MainPanel:Button_2_OnButtonUnHovered()
  self.AddRolesBtnWidgets[2]:StopAnimation(self.AddRolesBtnWidgets[2].Btn_Foucs)
  self.AddRolesBtnWidgets[2]:PlayAnimation(self.AddRolesBtnWidgets[2].Btn_Normal)
end

function c_UMG_Team_MainPanel:Button_3_OnButtonUnHovered()
  self.AddRolesBtnWidgets[3]:StopAnimation(self.AddRolesBtnWidgets[3].Btn_Foucs)
  self.AddRolesBtnWidgets[3]:PlayAnimation(self.AddRolesBtnWidgets[3].Btn_Normal)
end

function c_UMG_Team_MainPanel:Button_4_OnButtonUnHovered()
  self.AddRolesBtnWidgets[4]:StopAnimation(self.AddRolesBtnWidgets[4].Btn_Foucs)
  self.AddRolesBtnWidgets[4]:PlayAnimation(self.AddRolesBtnWidgets[4].Btn_Normal)
end

function c_UMG_Team_MainPanel:HideForModelLoading()
  self._bModelLoading = true
  local IsShow = self:CheckShowAddRoleBtns()
  for i = 1, 4 do
    local Switcher = self.WidgetBP["Switcher_" .. i]
    if Switcher then
      if not IsShow then
        Switcher:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
      else
        Switcher:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
    end
  end
  return IsShow
end

function c_UMG_Team_MainPanel:CheckShowAddRoleBtns()
  self.show = true
  local TeamData = self.TeamUISystem:GetPreviewTeamInfo()
  if nil == TeamData then
    _SP.Logger.Log("c_UMG_Team_MainPanel:CheckShowAddRoleBtns TeamData is nil, show = true")
    self:ShowAddRoleBtns(self.show)
    return self.show
  end
  for i = 1, 4 do
    if TeamData.Characters[i] and 0 ~= TeamData.Characters[i] then
      self.show = false
      break
    end
  end
  _SP.Logger.Log("c_UMG_Team_MainPanel:CheckShowAddRoleBtns show = ", self.show)
  self:ShowAddRoleBtns(self.show)
  return self.show
end

function c_UMG_Team_MainPanel:ShowAddRoleBtns(IsShow)
  _SP.Logger.Log("c_UMG_Team_MainPanel:ShowAddRoleBtns IsShow = ", IsShow)
  for _, btn in pairs(self.InviteBtnWidgets) do
    if IsShow then
      btn:SetVisibility(UE.ESlateVisibility.Visible)
    else
      btn:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  for _, btn in pairs(self.AddRolesBtnWidgets) do
    if IsShow then
      btn:SetVisibility(UE.ESlateVisibility.Visible)
    else
      btn:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_Team_MainPanel:OnTeamCharacterReady(teamState)
  self._bModelLoading = false
  self:ShowAddRoleBtns(true)
  for i = 1, 4 do
    local Switcher = self.WidgetBP["Switcher_" .. i]
    if Switcher then
      Switcher:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
end

return c_UMG_Team_MainPanel
