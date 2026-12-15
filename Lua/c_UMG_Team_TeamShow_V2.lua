local c_UMG_Team_TeamShow_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Team_TeamShow_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Team_Rename_UMG_Rename_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Team_Rename_Text_TeamName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Team_Rename_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Team_Jeweled_Button_Jeweled_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Team_Jeweled_TextBlock_JeweledBtn_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Team_Jeweled_Overlay_TeamList_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Left_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Right_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Team_Tab_Key_Console_L_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Team_Tab_Key_Console_R_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Team_Tab_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.TeamUISystem = self.ParentSubModule.SubSystems.TeamUISystem
  self.TeamTabEntryClickHandle = {}
  self.RefreshPanelHandle = self.TeamUISystem.OnEventRefreshPanel:Register(self, self.RefreshTeamInfo)
  self.TeamNameBoardGemEntryInitHandle = {}
  self.TeamNameBoardGemEntryReleasedHandle = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self._GemEntryRedDotHandle = nil
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_Team_TeamShow_V2 : PlayerDetailDataModule is nil")
    return
  end
  self.PlayerDetailSystem = PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
  if not self.PlayerDetailSystem then
    _SP.Logger.LogWarn("c_UMG_Team_TeamShow_V2 : PlayerDetailSystem is nil")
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
  self._NameBoardVisibility = {}
  self._bNameBoardsWaitModel = false
end

function c_UMG_Team_TeamShow_V2:OnUnInitialize()
  self.TeamUISystem.OnEventRefreshPanel:UnRegister(self.RefreshPanelHandle)
  if self.ExitTeamHandle and self.TeamUISystem.OnExitTeamMultiple then
    self.TeamUISystem.OnExitTeamMultiple:UnRegister(self.ExitTeamHandle)
    self.ExitTeamHandle = nil
  end
  if self.PlayExitTeamAimationHandle and self.TeamUISystem.OnPlayExitTeamAimation then
    self.TeamUISystem.OnPlayExitTeamAimation:UnRegister(self.PlayExitTeamAimationHandle)
    self.PlayExitTeamAimationHandle = nil
  end
  for _, handle in pairs(self.TeamNameBoardGemEntryInitHandle) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(handle)
  end
  self.TeamNameBoardGemEntryInitHandle = {}
  for _, handle in pairs(self.TeamNameBoardGemEntryReleasedHandle) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(handle)
  end
  self.TeamNameBoardGemEntryReleasedHandle = {}
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_Team_TeamShow_V2:OnShow()
  self:InitStaticTrans()
  if not self.TeamUISystem:IsTmpTeam() then
    self:InitTeamNumberList()
    self:SetWidgetLuaBindingValue("UMG_Team_Rename_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("UMG_Team_Jeweled_Overlay_TeamList_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("UMG_Team_Tab_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Btn_Left_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Btn_Right_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("UMG_Team_Rename_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_Team_Jeweled_Overlay_TeamList_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_Team_Tab_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Btn_Left_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Btn_Right_Visibility", UE.ESlateVisibility.Collapsed)
  end
  self:_BindModelLoadingState()
  self:ShowAddRoleBtns(not self.TeamUISystem:IsModelLoading())
  self._bNameBoardsWaitModel = self.TeamUISystem:IsWaitingOpenShowModel()
  self:_SetNameBoardsVisible(not self._bNameBoardsWaitModel)
  self:_RegisterGemEntryRedDot()
  self:RefreshTeamInfo()
end

function c_UMG_Team_TeamShow_V2:_RegisterGemEntryRedDot()
  self:_UnRegisterGemEntryRedDot()
  local RedDotWidget = self.WidgetBP.UMG_Team_Jeweled and self.WidgetBP.UMG_Team_Jeweled.RedDot
  if self.RedDotUIModule and RedDotWidget then
    self._GemEntryRedDotHandle = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Team_GemEntry, RedDotWidget)
  end
end

function c_UMG_Team_TeamShow_V2:_UnRegisterGemEntryRedDot()
  if self.RedDotUIModule and self._GemEntryRedDotHandle then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self._GemEntryRedDotHandle)
  end
  self._GemEntryRedDotHandle = nil
end

function c_UMG_Team_TeamShow_V2:InitStaticTrans()
  self:SetWidgetLuaBindingLocalizedText("UMG_Team_Jeweled_TextBlock_JeweledBtn_Text", 1700000031)
  self:SetWidgetLuaBindingValue("UMG_Team_Rename_UMG_Rename_Btn_ClickArea_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Btn_Left_Key_Console_WBPText", "")
  self:SetWidgetLuaBindingValue("Btn_Right_Key_Console_WBPText", "")
  self:SetWidgetLuaBindingLocalizedText("UMG_Team_Tab_Key_Console_L_WBPText", 1000001005)
  self:SetWidgetLuaBindingLocalizedText("UMG_Team_Tab_Key_Console_R_WBPText", 1000001006)
end

function c_UMG_Team_TeamShow_V2:InitTeamNumberList()
  self.WidgetBP.UMG_Team_Tab.List_Tab:SetScrollbarVisibility(UE.ESlateVisibility.Collapsed)
  self.AllTeamInfo = self.TeamUISystem:GetAllTeamInfoList()
  self.TeamTabEntryInitHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UMG_Team_Tab.List_Tab.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.TeamTabEntryReleasedHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UMG_Team_Tab.List_Tab.BP_OnEntryReleased, self, self.OnEntryReleased)
  self.TeamTabListInitFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_Team_Tab.List_Tab.BP_OnListInitFinished, self, self.OnTeamTabListInitFinished)
  local len = _SP.SPUtil.CountTableNum(self.AllTeamInfo)
  self.WidgetBP.UMG_Team_Tab.List_Tab:BP_SetListItems(len)
end

function c_UMG_Team_TeamShow_V2:ResetCharacterSlotPos()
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
            "c_UMG_Team_TeamShow_V2:ResetCharacterSlotPos index = ",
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

function c_UMG_Team_TeamShow_V2:OnEntryInitialized(DelegateID, itemIndex, Widget)
  local index = itemIndex + 1
  _SP.Logger.Log("c_UMG_Team_TeamShow_V2:OnEntryInitialized")
  self.BPItemList = {}
  local TeamID = self.AllTeamInfo[index].TeamID
  Widget.Text_ID_1:SetText(TeamID // 10)
  Widget.Text_ID_2:SetText(TeamID % 10)
  local bSingle = TeamID < 10 and true or false
  if TeamID == self.TeamUISystem.PreviewTeamID then
    Widget:SetType(true, bSingle)
    Widget:StopAnimation(Widget.Select_Out)
    Widget:PlayAnimation(Widget.Select_In)
  else
    Widget:SetType(false, bSingle)
    Widget:StopAnimation(Widget.Select_In)
    local AnimTime = Widget.Select_Out:GetEndTime() - 0.01
    Widget:PlayAnimation(Widget.Select_Out, AnimTime)
  end
  if self.TeamTabEntryClickHandle[index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TeamTabEntryClickHandle[index])
  end
  self.TeamTabEntryClickHandle[index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Click.OnClicked, self, self.OnItemClicked, TeamID, itemIndex)
end

function c_UMG_Team_TeamShow_V2:OnEntryReleased(DelegateID, itemIndex, Widget)
  local index = itemIndex + 1
  Widget.Panel_Select:SetRenderOpacity(0)
  if self.TeamTabEntryClickHandle[index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TeamTabEntryClickHandle[index])
    self.TeamTabEntryClickHandle[index] = nil
  end
end

function c_UMG_Team_TeamShow_V2:OnTeamTabListInitFinished()
end

function c_UMG_Team_TeamShow_V2:OnItemClicked(DelegateID, TeamID, index)
  self.TeamUISystem:ChangePreviewTeam(TeamID)
  self:SetSelectedTab(index)
end

function c_UMG_Team_TeamShow_V2:SetSelectedTab(selectedIndex)
  local ListTab = self.WidgetBP.UMG_Team_Tab.List_Tab
  if self.SelectedTabIndex ~= nil and self.SelectedTabIndex ~= selectedIndex then
    local preWidget = ListTab:GetEntryWidgetFromItem(self.SelectedTabIndex)
    if preWidget and self.AllTeamInfo[self.SelectedTabIndex + 1] then
      local TeamID = self.AllTeamInfo[self.SelectedTabIndex + 1].TeamID
      local bSingle = TeamID < 10 and true or false
      preWidget:SetType(false, bSingle)
      preWidget:StopAnimation(preWidget.Select_In)
      preWidget:PlayAnimation(preWidget.Select_Out)
    end
  end
  if nil ~= selectedIndex then
    if self.SelectedTabIndex ~= selectedIndex then
      local curWidget = ListTab:GetEntryWidgetFromItem(selectedIndex)
      if curWidget and self.AllTeamInfo[selectedIndex + 1] then
        local TeamID = self.AllTeamInfo[selectedIndex + 1].TeamID
        local bSingle = TeamID < 10 and true or false
        curWidget:SetType(true, bSingle)
        curWidget:StopAnimation(curWidget.Select_Out)
        curWidget:PlayAnimation(curWidget.Select_In)
      end
    end
    self.SelectedTabIndex = selectedIndex
  else
    self.SelectedTabIndex = nil
  end
end

function c_UMG_Team_TeamShow_V2:OnHidden()
  if self.TeamTabEntryInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TeamTabEntryInitHandle)
    self.TeamTabEntryInitHandle = nil
  end
  if self.TeamTabEntryReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TeamTabEntryReleasedHandle)
    self.TeamTabEntryReleasedHandle = nil
  end
  if self.TeamTabListInitFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TeamTabListInitFinishedHandle)
    self.TeamTabListInitFinishedHandle = nil
  end
  for _, v in pairs(self.TeamTabEntryClickHandle) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.TeamTabEntryClickHandle = {}
  self:_UnbindModelLoadingState()
  self:_UnRegisterGemEntryRedDot()
end

function c_UMG_Team_TeamShow_V2:RefreshTeamInfo()
  if UE.USPUIFunctionLibrary and UE.USPUIFunctionLibrary.TriggerInvalidate_UIManager then
    UE.USPUIFunctionLibrary.TriggerInvalidate_UIManager()
  end
  if not self.TeamUISystem:IsTmpTeam() then
    self.WidgetBP.UMG_Team_Tab.List_Tab:BP_ScrollItemIntoView(self.TeamUISystem.PreviewTeamID - 1)
    self:SetSelectedTab(self.TeamUISystem.PreviewTeamID - 1)
  end
  local TeamData = self.TeamUISystem:GetPreviewTeamInfo()
  if not TeamData then
    self:SetWidgetLuaBindingValue("UMG_Team_Jeweled_Button_Jeweled_Visibility", UE.ESlateVisibility.Collapsed)
  else
    local GemUIUnlock = _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.GemUI)
    if GemUIUnlock then
      self:SetWidgetLuaBindingValue("UMG_Team_Jeweled_Button_Jeweled_Visibility", UE.ESlateVisibility.Visible)
    else
      self:SetWidgetLuaBindingValue("UMG_Team_Jeweled_Button_Jeweled_Visibility", UE.ESlateVisibility.Collapsed)
    end
    self:SetWidgetLuaBindingValue("UMG_Team_Rename_Text_TeamName_Text", TeamData.TeamName)
  end
  for i = 1, 4 do
    local Switcher = self.WidgetBP["Switcher_" .. i]
    local Button = self.WidgetBP["UMG_Team_Add_Roles_Btn_" .. i]
    if not TeamData then
      Switcher:SetActiveWidgetIndex(1)
      Button:PlayAnimation(Button.Common_In)
    elseif TeamData.Characters[i] and 0 ~= TeamData.Characters[i] then
      Switcher:SetActiveWidgetIndex(0)
      self:SetTeamNameBoard(i, TeamData.Characters[i])
    else
      Switcher:SetActiveWidgetIndex(1)
      Button:PlayAnimation(Button.Common_In)
    end
  end
end

function c_UMG_Team_TeamShow_V2:OnTeamGemEntryInitialized(DelegateID, Index, Widget, curCharacterIndex)
  Index = Index + 1
  _SP.Logger.Log("c_UMG_Team_TeamShow_V2 : OnTeamGemEntryInitialized init " .. curCharacterIndex .. " " .. Index)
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
    Widget.Image_JeweledIcon:SetVisibility(gemSlotInfo.hasGem and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    if gemSlotInfo.hasGem then
      local gemIconPath = self.TeamUISystem:GetGemIconPath(gemSlotInfo.GemData.ID)
      if gemIconPath then
        local CharacterWidget = self.WidgetBP["Team_NameBoard_" .. curCharacterIndex]
        if CharacterWidget then
          self.IconLoader:LoadIcon(gemIconPath.Icon, self, self.OnListLoadMaterialIcon, CharacterWidget.UniFallView_JeweledList, Index, "Image_JeweledIcon", "BaseTexture")
        end
      end
    end
    if gemSlotInfo.canUse then
      gemIconM:SetScalarParameterValue("Desaturation", 0)
    else
      gemIconM:SetScalarParameterValue("Desaturation", 1)
    end
    _SP.Logger.Log("c_UMG_Team_TeamShow_V2 : OnTeamGemEntryInitialized finish " .. curCharacterIndex .. " " .. Index)
  end
end

function c_UMG_Team_TeamShow_V2:OnTeamGemEntryReleased(DelegateID, Index, Widget, curCharacterIndex)
  Index = Index + 1
end

function c_UMG_Team_TeamShow_V2:SetTeamNameBoard(index, CharacterID)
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
    local curCharacterID = self.PlayerDetailSystem:GetCharacterIDByInstID(CharacterID)
    local CustomName = self.TeamUISystem:GetPlayerCustomCharacterName(CharacterID)
    if CustomName then
      Widget.Text_Name:SetText(CustomName)
    else
      local CharacterNameTransID = self.PlayerDetailSystem:GetCharacterNameTransIDFromTable(curCharacterID)
      local bHasTranslated, TransContent = _SP.UIUtil.GetStaticNameMaskText(Widget.Text_Name, CharacterNameTransID)
      if not bHasTranslated then
        Widget.Text_Name:SetText(_SP.MultiLanguageManager:GetLanguageTransData(CharacterNameTransID))
      else
        Widget.Text_Name:SetText(tostring(TransContent))
      end
    end
    local ElementData = self.TeamUISystem:OnGetElementTypeData(elementType)
    if ElementData and ElementData.ElementIconColor then
      self.IconLoader:LoadIcon(ElementData.ElementIconColor, self, self.OnLoadIcon, Widget.Image_Attribute)
    end
    local IdentityData = self.TeamUISystem:OnGetIdentityTypeData(identityType)
    if IdentityData and IdentityData.IconPath then
      self.IconLoader:LoadIcon(IdentityData.IconPath, self, self.OnLoadIcon, Widget.Image_Type)
    end
    if self.TeamNameBoardGemEntryInitHandle[index] then
      self:RefreshGemListInfo(index)
    else
      self.TeamNameBoardGemEntryInitHandle[index] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_JeweledList.BP_OnEntryInitialized, self, self.OnTeamGemEntryInitialized, index)
      self.TeamNameBoardGemEntryReleasedHandle[index] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_JeweledList.BP_OnEntryReleased, self, self.OnTeamGemEntryReleased, index)
      Widget.UniFallView_JeweledList:BP_SetListItems(3)
    end
    if not self._bNameBoardsWaitModel then
      Widget:PlayAnimation(Widget.Common_In)
    end
  end
end

function c_UMG_Team_TeamShow_V2:RefreshGemListInfo(index)
  local Widget = self.WidgetBP["Team_NameBoard_" .. index]
  local ItemsNum = Widget.UniFallView_JeweledList:GetListItems()
  for j = 1, ItemsNum do
    local Widget = Widget.UniFallView_JeweledList:GetEntryWidgetFromItem(j - 1)
    if Widget then
      self:OnTeamGemEntryInitialized(nil, j - 1, Widget, index)
    end
  end
end

function c_UMG_Team_TeamShow_V2:BindEvent_UMG_Team_Jeweled_Btn_TeamList_ButtonClickedEvent()
  if self.TeamUISystem:IsTmpTeam() then
    return
  end
  self.TeamUISystem:ChangeTeamLayer(self.ParentSubModule.SubModuleConfig.TeamLayerEnum.TeamList)
end

function c_UMG_Team_TeamShow_V2:BindEvent_Btn_Left_ButtonClickedEvent()
  if self.TeamUISystem:IsTmpTeam() then
    return
  end
  self.TeamUISystem:QuickSwitchTeam(-1)
end

function c_UMG_Team_TeamShow_V2:BindEvent_Btn_Right_ButtonClickedEvent()
  if self.TeamUISystem:IsTmpTeam() then
    return
  end
  self.TeamUISystem:QuickSwitchTeam(1)
end

function c_UMG_Team_TeamShow_V2:Btn_FastFormation_OnButtonClicked()
  self.TeamUISystem:SetIsSingle(false)
  self.TeamUISystem:ChangeTeamLayer(self.ParentSubModule.SubModuleConfig.TeamLayerEnum.SelectList)
  _SP.UIManager:DisableInput()
end

function c_UMG_Team_TeamShow_V2:InviteButtonClicked(index)
  if self.TeamUISystem:IsModelLoading() then
    return
  end
  self.TeamUISystem:OnClickPosition(index)
  self.TeamUISystem:SetIsSingle(true)
  self.TeamUISystem:ChangeTeamLayer(self.ParentSubModule.SubModuleConfig.TeamLayerEnum.SelectList)
  _SP.UIManager:DisableInput()
end

function c_UMG_Team_TeamShow_V2:BindEvent_UMG_Team_Rename_Btn_Rename_OnClicked()
  if self.TeamUISystem:IsTmpTeam() then
    return
  end
  self.ViewModel:OpenWidget("UMG_Team_Rename")
  local UMG_Team_Rename = self.ViewModel:GetWidgetLuaObject("UMG_Team_Rename")
  UMG_Team_Rename:SetSelfTeamID(self.TeamUISystem.PreviewTeamID)
end

function c_UMG_Team_TeamShow_V2:BindEvent_UMG_Team_Jeweled_Button_Jeweled_OnClicked()
  self:OpenGemUI()
end

function c_UMG_Team_TeamShow_V2:OpenGemUI()
  local SwitchParamTable = {
    TmpTeamType = self.TeamUISystem.TmpTeamType,
    TmpTeamID = {
      self.TeamUISystem.TmpTeamID
    },
    PreviewTeamID = self.TeamUISystem.PreviewTeamID,
    Orginal = self:_GetGemEnterOrginal()
  }
  _SP.SystemFunctionController:SwitchMutexGroup("GemUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "TmpTeamShow", SwitchParamTable, false)
end

function c_UMG_Team_TeamShow_V2:_GetGemEnterOrginal()
  local E = _SP.MsgEnum.EnmTmpTeamType
  local TT = self.TeamUISystem.TmpTeamType
  if TT == E.ENM_TMP_TEAM_TYPE_TASK then
    return "1"
  end
  if TT == E.ENM_TMP_TEAM_TYPE_DUNGEON then
    return "2"
  end
  if TT == E.ENM_TMP_TEAM_TYPE_WANTED then
    return "3"
  end
  return "0"
end

function c_UMG_Team_TeamShow_V2:BindEvent_Btn_Invite_1_OnClicked()
  self:InviteButtonClicked(1)
end

function c_UMG_Team_TeamShow_V2:BindEvent_Btn_Invite_2_OnClicked()
  self:InviteButtonClicked(2)
end

function c_UMG_Team_TeamShow_V2:BindEvent_Btn_Invite_3_OnClicked()
  self:InviteButtonClicked(3)
end

function c_UMG_Team_TeamShow_V2:BindEvent_Btn_Invite_4_OnClicked()
  self:InviteButtonClicked(4)
end

function c_UMG_Team_TeamShow_V2:BindEvent_UMG_Team_Add_Roles_Btn_1_Button_1_OnClicked()
  self:InviteButtonClicked(1)
end

function c_UMG_Team_TeamShow_V2:BindEvent_UMG_Team_Add_Roles_Btn_2_Button_1_OnClicked()
  self:InviteButtonClicked(2)
end

function c_UMG_Team_TeamShow_V2:BindEvent_UMG_Team_Add_Roles_Btn_3_Button_1_OnClicked()
  self:InviteButtonClicked(3)
end

function c_UMG_Team_TeamShow_V2:BindEvent_UMG_Team_Add_Roles_Btn_4_Button_1_OnClicked()
  self:InviteButtonClicked(4)
end

function c_UMG_Team_TeamShow_V2:_BindModelLoadingState()
  self:_UnbindModelLoadingState()
  self.ModelLoadingStateHandle = self.TeamUISystem.OnEventModelLoadingStateChange:Register(self, self.OnModelLoadingStateChange)
end

function c_UMG_Team_TeamShow_V2:_UnbindModelLoadingState()
  if self.ModelLoadingStateHandle then
    self.TeamUISystem.OnEventModelLoadingStateChange:UnRegister(self.ModelLoadingStateHandle)
    self.ModelLoadingStateHandle = nil
  end
end

function c_UMG_Team_TeamShow_V2:OnModelLoadingStateChange(bLoading)
  self:ShowAddRoleBtns(not bLoading)
  if not bLoading and self._bNameBoardsWaitModel then
    self._bNameBoardsWaitModel = false
    self:_SetNameBoardsVisible(true)
    self:_PlayPendingNameBoardsIn()
  end
end

function c_UMG_Team_TeamShow_V2:_SetNameBoardsVisible(bVisible)
  for i = 1, 4 do
    local NameBoard = self.WidgetBP["Team_NameBoard_" .. i]
    if NameBoard then
      if bVisible then
        local OriginVisibility = self._NameBoardVisibility[i]
        if nil ~= OriginVisibility then
          NameBoard:SetVisibility(OriginVisibility)
          self._NameBoardVisibility[i] = nil
        end
      elseif self._NameBoardVisibility[i] == nil then
        self._NameBoardVisibility[i] = NameBoard:GetVisibility()
        NameBoard:SetVisibility(UE.ESlateVisibility.Hidden)
      end
    end
  end
end

function c_UMG_Team_TeamShow_V2:_PlayPendingNameBoardsIn()
  local TeamData = self.TeamUISystem:GetPreviewTeamInfo()
  local Characters = TeamData and TeamData.Characters
  if not Characters then
    return
  end
  for i = 1, 4 do
    local InstID = Characters[i] or 0
    local NameBoard = self.WidgetBP["Team_NameBoard_" .. i]
    if NameBoard and 0 ~= InstID then
      NameBoard:PlayAnimation(NameBoard.Common_In)
    end
  end
end

function c_UMG_Team_TeamShow_V2:ShowAddRoleBtns(IsShow)
  _SP.Logger.Log("c_UMG_Team_TeamShow_V2:ShowAddRoleBtns IsShow = ", IsShow)
  for _, btn in pairs(self.InviteBtnWidgets) do
    if IsShow then
      btn:SetVisibility(UE.ESlateVisibility.Visible)
    else
      btn:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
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

function c_UMG_Team_TeamShow_V2:OnLoadIcon(Texture, ImgWidget)
  if not ImgWidget then
    return
  end
  ImgWidget:SetBrushFromTexture(Texture)
end

function c_UMG_Team_TeamShow_V2:OnLoadMaterialIcon(Texture, ImgWidget, MaterialName)
  if not ImgWidget then
    return
  end
  local ImgWidgetM = ImgWidget:GetDynamicMaterial()
  ImgWidgetM:SetTextureParameterValue(MaterialName, Texture)
end

function c_UMG_Team_TeamShow_V2:OnListLoadIcon(Texture, ListWidget, Index, WidgetName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  ImgWidget[WidgetName]:SetBrushFromTexture(Texture)
end

function c_UMG_Team_TeamShow_V2:OnListLoadMaterialIcon(Texture, ListWidget, Index, WidgetName, MaterialName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  local ImgWidgetM = ImgWidget[WidgetName]:GetDynamicMaterial()
  ImgWidgetM:SetTextureParameterValue(MaterialName, Texture)
end

return c_UMG_Team_TeamShow_V2
