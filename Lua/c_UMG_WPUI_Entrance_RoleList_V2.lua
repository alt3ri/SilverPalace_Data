local c_UMG_WPUI_Entrance_RoleList_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local MotiveCardControllerPath = "Module/CommonSubModule/SubModule_WantedPosterEntranceUI/WantedPosterTeamPreviewInfo/lt_CSM_WPUI_TeamAdd_Vice"

function c_UMG_WPUI_Entrance_RoleList_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Filter_Menu_Group_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    VerticalBox_Details_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_CharacterDetail_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TeamAdd_Tips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TeamAdd_Tips_Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Confirm_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Cancel_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RoleIcon_1_Text_Hint_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Team_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Details_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Filter_Motive_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    WidgetSwitcher_Btn_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Top_WBP_Common_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Start_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Start_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Details_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Details_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Team_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamAdd_Main_Key_Check_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TabSwitch_Key_L_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TabSwitch_Key_R_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Key_Clear_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.UISystem = self.ParentSubModule.SubSystems.WantedPosterEntranceUISystem
  self.TeamSystem = self.ParentSubModule.SubSystems.WantedPosterEntranceTeamSystem
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_WPUI_Entrance_RoleList_V2 : PlayerDetailDataModule is nil")
    return
  end
  self.CharacterDataSystem = self.PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
  if not self.CharacterDataSystem then
    _SP.Logger.LogWarn("c_UMG_WPUI_Entrance_RoleList_V2 : CharacterDataSystem is nil")
    return
  end
  self:RegisterListDelegate()
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.CurrencyController = self.ViewModel:GetWidgetLuaObject("UMG_Common_TopInfo_Group")
  self.ShowSortType = false
  self.btnSortBinds = {}
  self.btnSortCheckBoxBinds = {}
  self.BtnClickBindIDList = {}
  self.BindRareDelegateMap = {}
  self.BindTagDelegateMap = {}
  self.TeamAddViceHandleList = {}
  self.btnCharacterBinds = {}
  self.CurSubIndex = 0
  self:InitButtonsEvent()
end

function c_UMG_WPUI_Entrance_RoleList_V2:InitButtonsEvent()
  local characterCount = 4
  for i = 1, characterCount do
    self[table.concat({
      "BindEvent_RoleIcon_",
      i,
      "_Btn_ClickArea_OnHovered"
    })] = function()
      _SP.Logger.LogFormat("c_UMG_RegionalExplorationDetail:BindEvent_RoleIcon_%s_Btn_ClickArea_OnHovered!!!", i)
      self:OnHoveredCharacterSlot(i)
    end
    self[table.concat({
      "BindEvent_RoleIcon_",
      i,
      "_Btn_ClickArea_OnUnhovered"
    })] = function()
      _SP.Logger.LogFormat("c_UMG_RegionalExplorationDetail:BindEvent_RoleIcon_%s_Btn_ClickArea_OnUnhovered!!!", i)
      self:OnUnhoveredCharacterSlot(i)
    end
    self[table.concat({
      "BindEvent_RoleIcon_",
      i,
      "_Btn_ClickArea_OnClicked"
    })] = function()
      _SP.Logger.LogFormat("c_UMG_RegionalExplorationDetail:BindEvent_RoleIcon_%s__Btn_ClickArea_OnClicked!!!", i)
      self:OnClickedCharacterSlot(i)
    end
  end
end

function c_UMG_WPUI_Entrance_RoleList_V2:OnUnInitialize()
  self:UnRegisterListDelegate()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.TabInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabInitHandle)
    self.TabInitHandle = nil
  end
  for _, v in pairs(self.BtnClickBindIDList) do
    if v then
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
  end
  for _, v in pairs(self.BindRareDelegateMap) do
    if v then
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
  end
  for _, v in pairs(self.BindTagDelegateMap) do
    if v then
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
  end
  self.BindRareDelegateMap = {}
  self.BindTagDelegateMap = {}
  self.BtnClickBindIDList = {}
end

function c_UMG_WPUI_Entrance_RoleList_V2:RegisterListDelegate()
  self.CharacterListSortHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.Filter_Menu_Group.List_Option.BP_OnEntryInitialized, self, self.OnEntrySortInitialized)
  self.CharacterListSortReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.Filter_Menu_Group.List_Option.BP_OnEntryReleased, self, self.OnEntrySortReleased)
  self.CharacterListHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Role.BP_OnEntryInitialized, self, self.OnEntryCharacterInitialized)
  self.CharacterListReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Role.BP_OnEntryReleased, self, self.OnEntryCharacterReleased)
  self.TagListHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Tag.BP_OnEntryInitialized, self, self.OnEntryTagInitialized)
  self.TagReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Tag.BP_OnEntryReleased, self, self.OnEntryTagReleased)
  self.TeamMainTagListHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.TeamAdd_Details.UniFallView_Tag.BP_OnEntryInitialized, self, self.OnEntryTeamMainTagInitialized)
  self.TeamMainTagReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.TeamAdd_Details.UniFallView_Tag.BP_OnEntryReleased, self, self.OnEntryTeamMainTagReleased)
end

function c_UMG_WPUI_Entrance_RoleList_V2:UnRegisterListDelegate()
  if self.CharacterListHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.CharacterListHandle)
    self.CharacterListHandle = nil
  end
  if self.CharacterListReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.CharacterListReleasedHandle)
    self.CharacterListReleasedHandle = nil
  end
  if self.CharacterListSortHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.CharacterListSortHandle)
    self.CharacterListSortHandle = nil
  end
  if self.CharacterListSortReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.CharacterListSortReleasedHandle)
    self.CharacterListSortReleasedHandle = nil
  end
  if self.TagListHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TagListHandle)
    self.TagListHandle = nil
  end
  if self.TagReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TagReleasedHandle)
    self.TagReleasedHandle = nil
  end
  if self.MainTagListHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.MainTagListHandle)
    self.MainTagListHandle = nil
  end
  if self.MainTagReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.MainTagReleasedHandle)
    self.MainTagReleasedHandle = nil
  end
  if self.TeamMainTagListHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TeamMainTagListHandle)
    self.TeamMainTagListHandle = nil
  end
  if self.TeamMainTagReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TeamMainTagReleasedHandle)
    self.TeamMainTagReleasedHandle = nil
  end
  self:ClearBtnBinds()
end

function c_UMG_WPUI_Entrance_RoleList_V2:ClearBtnBinds()
  for k, v in pairs(self.btnSortBinds) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.btnSortBinds = {}
  for k, v in pairs(self.btnSortCheckBoxBinds) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.btnSortCheckBoxBinds = {}
  for k, v in pairs(self.btnCharacterBinds) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v.OnClicked)
    _SP.DelegateEntry:UnRegisterCppDelegate(v.OnHovered)
    _SP.DelegateEntry:UnRegisterCppDelegate(v.OnUnhovered)
  end
  self.btnCharacterBinds = {}
end

function c_UMG_WPUI_Entrance_RoleList_V2:OnShow()
  self:SetWidgetLuaBindingValue("CanvasPanel_CharacterDetail_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("WidgetSwitcher_Btn_Visibility", UE.ESlateVisibility.Collapsed)
  if self.CurrencyController then
    self.CurrencyController:SetFeatureKey("WantedPoster")
  end
  self.WidgetBP.TabSwitch.List_Tab:SetItemsNum(_SP.SPUtil.CountTableNum(self.ParentSubModule.SubModuleConfig.TeamTabType))
  for k, v in pairs(self.ParentSubModule.SubModuleConfig.TeamTabType) do
    local widget = self.WidgetBP.TabSwitch.List_Tab:GetItemByIndex(v - 1)
    if widget then
      self:OnTabEntryInitialized(v, widget)
    end
  end
  local TabType = self.UISystem:GetCurTeamTabType()
  self:OnClickTabEvent(nil, TabType)
  self:CreateTeamAddViceHandle()
  self:InitElementCell()
  self.bShowing = true
  self.RefreshTeamHandle = self.TeamSystem.OnEventRefreshTeam:Register(self, self.OnRefreshTeam)
  self:InitStaticTrans()
  self:InitSortList()
  self:RefreshCharacterList()
  self:ShowBySwitchShowInfo()
  self:OnRefreshTeam()
  self:AddOperation()
  self.bShowing = false
end

function c_UMG_WPUI_Entrance_RoleList_V2:ClearTeamAddViceHandle()
  for k, v in pairs(self.TeamAddViceHandleList or {}) do
    v:OnDestroy()
  end
  self.TeamAddViceHandleList = {}
end

function c_UMG_WPUI_Entrance_RoleList_V2:CreateTeamAddViceHandle()
  self:ClearTeamAddViceHandle()
  for i = 1, 3 do
    local ViceWidget = self.WidgetBP["TeamAdd_Vice0" .. i]
    if ViceWidget then
      self.TeamAddViceHandleList[i] = _SP.MakeClass(MotiveCardControllerPath).New(self.ParentSubModule, ViceWidget)
    end
  end
end

function c_UMG_WPUI_Entrance_RoleList_V2:InitElementCell()
  if not self.CurrencyController then
    return
  end
  local ElementWidgetBP = self.CurrencyController:SetTag_SPNamedSlot_Custom1("Element_Cell", "/Game/UI/Common/Atlas/Icon/Title/icon_title_ElementAbnormal.icon_title_ElementAbnormal", "", self)
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  self.ElementEntranceController = PlatformUIModule:GetWidgetController("WantedPoster_ElementEntrance", ElementWidgetBP, self.TeamSystem)
  _SP.UIManager:SetNavigationContextId(ElementWidgetBP, 1, false)
end

function c_UMG_WPUI_Entrance_RoleList_V2:ShowBySwitchShowInfo()
  self.UISystem.hasSwitchShowInfo = false
end

function c_UMG_WPUI_Entrance_RoleList_V2:OnHidden()
  self:UnBindDynamicController()
  self.TeamSystem.OnEventRefreshTeam:UnRegister(self.RefreshTeamHandle)
  self.CurSubIndex = 0
  self:RemoveOperation()
end

function c_UMG_WPUI_Entrance_RoleList_V2:OnTabEntryInitialized(Index, Widget)
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_WPUI_Entrance_RoleList_V2:OnTabEntryInitialized Widget is nil!")
    return
  end
  local TranID
  if Index == self.ParentSubModule.SubModuleConfig.TeamTabType.Choose then
    TranID = 1910000324
  elseif Index == self.ParentSubModule.SubModuleConfig.TeamTabType.Preview then
    TranID = 1910000325
  end
  Widget.Txt_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TranID))
  if self.BtnClickBindIDList[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BtnClickBindIDList[Index])
    self.BtnClickBindIDList[Index] = nil
  end
  self.BtnClickBindIDList[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClickTabEvent, Index)
end

function c_UMG_WPUI_Entrance_RoleList_V2:OnClickTabEvent(DeleID, LuaIndex)
  _SP.Logger.LogWarn("OnClickTabEvent LuaIndex:" .. LuaIndex .. "  self.CurSubIndex:" .. self.CurSubIndex)
  if self.CurSubIndex == LuaIndex then
    return
  end
  self:SetWidgetLuaBindingValue("CanvasPanel_CharacterDetail_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("WidgetSwitcher_State_ActiveWidgetIndex", LuaIndex - 1)
  self:SetWidgetLuaBindingValue("Filter_Motive_Visibility", LuaIndex == self.ParentSubModule.SubModuleConfig.TeamTabType.Choose and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self.WidgetBP.ScrollBox_Ver.SPScrollBox:ScrollToStart()
  self.CurSubIndex = LuaIndex
  local TabCount = _SP.SPUtil.CountTableNum(self.ParentSubModule.SubModuleConfig.TeamTabType)
  for i = 1, TabCount do
    local widget = self.WidgetBP.TabSwitch.List_Tab:GetItemByIndex(i - 1)
    if widget then
      widget:WBPSetSelect(i == self.CurSubIndex)
    end
  end
  if self.CurSubIndex == self.ParentSubModule.SubModuleConfig.TeamTabType.Choose then
    self.WidgetBP.UniFallView_Role:PlayAnimationByOrder(0.02)
  else
    self.WidgetBP.TeamAdd_Main:PlayAnimation(self.WidgetBP.TeamAdd_Main.Switch_In)
    for i = 1, 3 do
      local ViceWidget = self.WidgetBP["TeamAdd_Vice0" .. i]
      if ViceWidget then
        ViceWidget:PlayAnimation(ViceWidget.Switch_In)
      end
    end
  end
  self.UISystem:SetCurTeamTabType(LuaIndex)
end

function c_UMG_WPUI_Entrance_RoleList_V2:BindDynamicController()
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  self.ElementEntranceController = PlatformUIModule:GetWidgetController("WantedPoster_ElementEntrance", self.WidgetBP.Element_Cell, self.TeamSystem)
end

function c_UMG_WPUI_Entrance_RoleList_V2:UnBindDynamicController()
  if self.ElementEntranceController then
    self.ElementEntranceController:Release()
    self.ElementEntranceController = nil
  end
end

function c_UMG_WPUI_Entrance_RoleList_V2:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_Btn_Close_Bg_OnClicked()
  return true
end

function c_UMG_WPUI_Entrance_RoleList_V2:InitStaticTrans()
  self:SetWidgetLuaBindingLocalizedText("Title_SPTextBlock_Title_Text", 1880000121)
  self:SetWidgetLuaBindingLocalizedText("Btn_Confirm_Text_Info_Text", 1690000090)
  self:SetWidgetLuaBindingLocalizedText("Btn_Cancel_Text_Info_Text", 1690000091)
  self:SetWidgetLuaBindingLocalizedText("Btn_Team_Text_Info_Text", 1910000281)
  self:SetWidgetLuaBindingLocalizedText("RoleIcon_1_Text_Hint_Text", 1910000311)
  self:SetWidgetLuaBindingLocalizedText("Btn_Start_Text_Info_Text", 1910000136)
  self:SetWidgetLuaBindingLocalizedText("Btn_Details_Text_Info_Text", 1880000184)
  local needAssistCount = self.UISystem:GetCurAreaAssistCount()
  self:SetWidgetLuaBindingLocalizedText("Text_Tips_Text", 1910000216, nil, needAssistCount)
  self:SetWidgetLuaBindingLocalizedText("Btn_Details_Key_Console_Txt_Key_Text", 1000001003)
  self:SetWidgetLuaBindingLocalizedText("Btn_Start_Key_Console_Txt_Key_Text", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("Btn_Team_UMG_InputPrompt_Txt_Key_Text", 1000001010)
  self:SetWidgetLuaBindingLocalizedText("TeamAdd_Main_Key_Check_Txt_Key_Text", 1000001005)
  self:SetWidgetLuaBindingLocalizedText("Key_Clear_Txt_Key_Text", 1000001006)
  self:SetWidgetLuaBindingLocalizedText("TabSwitch_Key_L_Txt_Key_Text", 1000001007)
  self:SetWidgetLuaBindingLocalizedText("TabSwitch_Key_R_Txt_Key_Text", 1000001008)
end

function c_UMG_WPUI_Entrance_RoleList_V2:InitSortList()
  self.SortInfo = {
    {
      sortType = _SP.DataManager.DataEnumTypeConfig.CharacterSortType.Level,
      transID = 1010700061
    },
    {
      sortType = _SP.DataManager.DataEnumTypeConfig.CharacterSortType.Rare,
      transID = 1010700060
    }
  }
  self.WidgetBP.Filter_Menu_Group.List_Option:BP_SetListItems(#self.SortInfo)
  self:RefreshSortState()
  self:ChangeSortTypeListShowState(false)
end

function c_UMG_WPUI_Entrance_RoleList_V2:RefreshCharacterList()
  local hasFilter, allCharacterInfo = self.TeamSystem:GetAllCharacterList()
  self.AllCharacterInfo = allCharacterInfo
  self.WidgetBP.Filter_Motive.WBP_Common_Filter:WBPSetActive(hasFilter)
  self.WidgetBP.UniFallView_Role:BP_SetListItems(#self.AllCharacterInfo)
end

function c_UMG_WPUI_Entrance_RoleList_V2:OnRefreshTeam()
  self:SetCharacterInRoomFlag()
  self:UpdateTeamIconList()
  self:UpdateTeamTips()
  self:UpdatePreviewList()
end

function c_UMG_WPUI_Entrance_RoleList_V2:SetCharacterInRoomFlag()
  local characterID2Slot = self.TeamSystem.OldCharacterID2Slot
  for characterInstID, slotInfo in pairs(characterID2Slot) do
    self:SetCharacterListFlag(characterInstID, false)
  end
  characterID2Slot = self.TeamSystem.CharacterID2Slot
  for characterInstID, slotInfo in pairs(characterID2Slot) do
    self:SetCharacterListFlag(characterInstID, true)
  end
end

function c_UMG_WPUI_Entrance_RoleList_V2:SetCharacterListFlag(characterInstID, bShowDecrease)
  local characterIndex = self.TeamSystem.CharacterID2Index[characterInstID]
  if characterIndex then
    local characterWidget = self.WidgetBP.UniFallView_Role:GetEntryWidgetFromItem(characterIndex - 1)
    if characterWidget then
      characterWidget.Slot_Reduce:SetVisibility(bShowDecrease and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_WPUI_Entrance_RoleList_V2:RefreshSortState()
  for k, v in ipairs(self.SortInfo) do
    if v.sortType == self.TeamSystem.SortData.sortType then
      self.WidgetBP.Filter_Motive.WBP_Common_Sort:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(v.transID))
    end
  end
  if self.TeamSystem.SortData.sortOrder == _SP.DataManager.DataEnumTypeConfig.CharacterSortOrder.Ascending then
    self.WidgetBP.Filter_Motive.WBP_Common_Reverse_Cell:WBPSetState(0)
  elseif self.TeamSystem.SortData.sortOrder == _SP.DataManager.DataEnumTypeConfig.CharacterSortOrder.Descending then
    self.WidgetBP.Filter_Motive.WBP_Common_Reverse_Cell:WBPSetState(1)
  end
end

function c_UMG_WPUI_Entrance_RoleList_V2:OnClickedSortOrderButton()
  self.TeamSystem.SortData.sortOrder = self.TeamSystem.SortData.sortOrder % 2 + 1
  self.TeamSystem:SaveSortInfo()
  self:RefreshCharacterList()
  self:RefreshSortState()
end

function c_UMG_WPUI_Entrance_RoleList_V2:OnEntrySortInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if Widget then
    Widget:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(self.SortInfo[Index].transID))
    Widget:WBPSetState(0)
    Widget.CheckBox_Single:WBPSetActive(self.SortInfo[Index].sortType == self.TeamSystem.SortData.sortType)
    if self.btnSortBinds[Index] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.btnSortBinds[Index])
    end
    self.btnSortBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClickedSortTypeButton, Index, self.SortInfo[Index].sortType)
    if self.btnSortCheckBoxBinds[Index] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.btnSortCheckBoxBinds[Index])
    end
    self.btnSortCheckBoxBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClickedSortTypeButton, Index, self.SortInfo[Index].sortType)
  end
end

function c_UMG_WPUI_Entrance_RoleList_V2:OnEntrySortReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.btnSortBinds[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnSortBinds[Index])
    self.btnSortBinds[Index] = nil
  end
  if self.btnSortCheckBoxBinds[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnSortCheckBoxBinds[Index])
    self.btnSortCheckBoxBinds[Index] = nil
  end
end

function c_UMG_WPUI_Entrance_RoleList_V2:OnClickedSortTypeButton(DelegateID, Index, SortType)
  local SortList = self.WidgetBP.Filter_Menu_Group.List_Option
  local num = SortList:GetListItems()
  for i = 1, num do
    local widget = SortList:GetEntryWidgetFromItem(i - 1)
    if widget then
      widget.CheckBox_Single:WBPSetActive(self.SortInfo[i].sortType == SortType)
    end
  end
  self.TeamSystem.SortData.sortType = SortType
  self.TeamSystem:SaveSortInfo()
  self:RefreshCharacterList()
  self:RefreshSortState()
  self:ChangeSortTypeListShowState(false)
end

function c_UMG_WPUI_Entrance_RoleList_V2:ChangeSortTypeListShowState(isShow)
  self.ShowSortType = isShow
  if self.ShowSortType then
    self:SetWidgetLuaBindingValue("Filter_Menu_Group_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Filter_Motive.WBP_Common_Sort:PlayAnimation(self.WidgetBP.Filter_Motive.WBP_Common_Sort.Change)
    if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
      _SP.UIManager:SwitchFocus(self.WidgetBP.Filter_Menu_Group)
    end
  else
    self:SetWidgetLuaBindingValue("Filter_Menu_Group_Visibility", UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Filter_Motive.WBP_Common_Sort:PlayAnimationReverse(self.WidgetBP.Filter_Motive.WBP_Common_Sort.Change)
    if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() and not self.bShowing then
      _SP.UIManager:SwitchFocus(self.WidgetBP.Filter_Motive)
    end
  end
end

function c_UMG_WPUI_Entrance_RoleList_V2:OnEntryCharacterInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if Widget then
    _SP.UIManager:SetNavigationContextId(Widget, 8, false)
    local CharacterInfo = self.AllCharacterInfo[Index]
    local elementType = CharacterInfo.data.Element_Type
    local charRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable, CharacterInfo.data.character_id)
    local ItemID = charRow and charRow.ItemID or nil
    local LevelText = _SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. tostring(CharacterInfo.data.level)
    _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common, ItemID, LevelText, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Character, true)
    local elementInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, elementType)
    if elementInfo then
      self.IconLoader:LoadIcon(elementInfo.ElementIconColor, self, self.OnCharacterListElementLoadIcon, self.WidgetBP.UniFallView_Role, Index, "Img_Attribute")
    end
    if self.btnCharacterBinds[Index] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.btnCharacterBinds[Index].OnClicked)
      _SP.DelegateEntry:UnRegisterCppDelegate(self.btnCharacterBinds[Index].OnHovered)
      _SP.DelegateEntry:UnRegisterCppDelegate(self.btnCharacterBinds[Index].OnUnhovered)
    end
    if not self.btnCharacterBinds[Index] then
      self.btnCharacterBinds[Index] = {}
    end
    self.btnCharacterBinds[Index].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClickCharacter, Index, CharacterInfo.characterID)
    self.btnCharacterBinds[Index].OnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnHovered, self, self.OnHoveredCharacterIcon, Index, CharacterInfo.characterID)
    self.btnCharacterBinds[Index].OnUnhovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnUnhovered, self, self.OnUnhoveredCharacterIcon, Index, CharacterInfo.characterID)
    local characterID2Slot = self.TeamSystem.CharacterID2Slot[CharacterInfo.characterID]
    local bShowDecrease = characterID2Slot and true or false
    Widget.Slot_Reduce:SetVisibility(bShowDecrease and UE.ESlateVisibility.HitTestInvisible or UE.ESlateVisibility.Collapsed)
    Widget.Slot_Reduce:SetActiveByTag("Reduce")
    local ReduceBtnWidget = Widget.Slot_Reduce:GetActiveChildWidget()
    if ReduceBtnWidget then
      ReduceBtnWidget.UMG_Common_Btn_Reduce.Btn_ClickArea:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
    end
  end
end

function c_UMG_WPUI_Entrance_RoleList_V2:OnClickCharacter(DelegateID, Index, CharacterInstID)
  _SP.Logger.LogFormat("c_UMG_WPUI_Entrance_RoleList_V2:OnClickCharacter Index = %s, CharacterID = %s", Index, CharacterInstID)
  local curCharacterID2Slot = self.TeamSystem.CharacterID2Slot[CharacterInstID]
  if curCharacterID2Slot then
    self.TeamSystem:RemoveCharacterFromWantedTeamInfo(curCharacterID2Slot.Slot, true)
    self.WidgetBP.Overlay_Tag:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Img_ViceBg01_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Img_MainBg08_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
  elseif self.TeamSystem.hasNextSlot then
    self.TeamSystem:InsertCharacterToWantedTeamInfo(self.TeamSystem.NextSlot, CharacterInstID, true)
    self:PlayAnimation("RoleSelect")
    self.WidgetBP.Overlay_Tag:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Img_ViceBg01_Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Img_MainBg08_Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    _SP.Logger.LogFormat("c_UMG_WPUI_Entrance_RoleList_V2:OnClickCharacter Team is full")
  end
  self.WidgetBP.UniFallView_Role:BP_ScrollItemIntoView(Index - 1)
  self:UpdateGamepadOperationTip()
end

function c_UMG_WPUI_Entrance_RoleList_V2:OnEntryCharacterReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.btnCharacterBinds[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnCharacterBinds[Index].OnClicked)
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnCharacterBinds[Index].OnHovered)
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnCharacterBinds[Index].OnUnhovered)
    self.btnCharacterBinds[Index].OnClicked = nil
    self.btnCharacterBinds[Index].OnHovered = nil
    self.btnCharacterBinds[Index].OnUnhovered = nil
  end
end

function c_UMG_WPUI_Entrance_RoleList_V2:OnEntryTagInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if not self.TagIndexList then
    return
  end
  local TagIndex = self.TagIndexList[Index]
  if not TagIndex then
    return
  end
  local TagCfg = self.TeamSystem:GetTagConfig(TagIndex)
  if not TagCfg then
    return
  end
  Widget.Text_Content:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TagCfg.GemTypeName))
  self.IconLoader:LoadIcon(TagCfg.TagBgPath, self, self.OnLoadIcon, Widget.Img_Bg)
end

function c_UMG_WPUI_Entrance_RoleList_V2:OnEntryTagReleased(DelegateID, Index, Widget)
end

function c_UMG_WPUI_Entrance_RoleList_V2:OnEntryTeamMainTagInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if not self.TagIndexList then
    return
  end
  local TagIndex = self.TagIndexList[Index]
  if not TagIndex then
    return
  end
  local TagCfg = self.TeamSystem:GetTagConfig(TagIndex)
  if not TagCfg then
    return
  end
  Widget.Text_Content:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TagCfg.GemTypeName))
  self.IconLoader:LoadIcon(TagCfg.TagBgPath, self, self.OnLoadIcon, Widget.Img_Bg)
end

function c_UMG_WPUI_Entrance_RoleList_V2:OnEntryTeamMainTagReleased(DelegateID, Index, Widget)
end

function c_UMG_WPUI_Entrance_RoleList_V2:Btn_OpenSortList_OnButtonClicked()
  self:ChangeSortTypeListShowState(not self.ShowSortType)
end

function c_UMG_WPUI_Entrance_RoleList_V2:Btn_Order_OnButtonClicked()
  self:OnClickedSortOrderButton()
end

function c_UMG_WPUI_Entrance_RoleList_V2:CharFilter_CallBack()
  self.TeamSystem:OnCharFilterChange()
  self:RefreshCharacterList()
end

function c_UMG_WPUI_Entrance_RoleList_V2:BindEvent_Filter_Motive_WBP_Common_Filter_ButtonClickedEvent()
  local ParamData = {
    EntryType = _SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Team,
    LuaObject = self,
    Function = self.CharFilter_CallBack
  }
  _SP.SystemFunctionController:SwitchGroupByUserOperation("CharacterFilterUI", ParamData)
end

function c_UMG_WPUI_Entrance_RoleList_V2:CallBack_HiddenCharacterList()
  local MultipleTeamLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_WPUI_Entrance_MultipleTeam")
  if MultipleTeamLuaObject then
    MultipleTeamLuaObject:HiddenCharacterListPanel()
  end
  self.UISystem:SetCurTeamTabType(self.ParentSubModule.SubModuleConfig.TeamTabType.Choose)
end

function c_UMG_WPUI_Entrance_RoleList_V2:BindEvent_Btn_Close_Bg_OnClicked()
  if self.TeamSystem.WaitTeamData then
    return
  end
  self.TeamSystem:SaveTeamData(function()
    self:CallBack_HiddenCharacterList()
  end)
end

function c_UMG_WPUI_Entrance_RoleList_V2:OnLoadIcon(Texture, ImgWidget)
  if not ImgWidget then
    return
  end
  ImgWidget:SetBrushFromTexture(Texture)
end

function c_UMG_WPUI_Entrance_RoleList_V2:OnLoadMaterialIcon(Texture, ImgWidget, MaterialName)
  if not ImgWidget then
    return
  end
  local ImgWidgetM = ImgWidget:GetDynamicMaterial()
  ImgWidgetM:SetTextureParameterValue(MaterialName, Texture)
end

function c_UMG_WPUI_Entrance_RoleList_V2:OnListLoadIcon(Texture, ListWidget, Index, WidgetName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  ImgWidget[WidgetName]:SetBrushFromTexture(Texture)
end

function c_UMG_WPUI_Entrance_RoleList_V2:OnCharacterListLoadIcon(Texture, ListWidget, Index, WidgetName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  ImgWidget.ItemContent[WidgetName]:SetBrushFromTexture(Texture)
end

function c_UMG_WPUI_Entrance_RoleList_V2:OnCharacterListElementLoadIcon(Texture, ListWidget, Index, WidgetName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  local ElementWidget = ImgWidget.Slot_CornerGroup:GetActiveChildWidget()
  if ElementWidget then
    ElementWidget[WidgetName]:SetBrushFromTexture(Texture)
  end
end

function c_UMG_WPUI_Entrance_RoleList_V2:OnCharacterListLoadMaterialIcon(Texture, ListWidget, Index, WidgetName, MaterialName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  local headImageM = ImgWidget.UMG_Team_List_Slot[WidgetName]:GetDynamicMaterial()
  headImageM:SetTextureParameterValue(MaterialName, Texture)
end

function c_UMG_WPUI_Entrance_RoleList_V2:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.TeamSystem:SaveTeamData(function()
    self:CallBack_HiddenCharacterList()
  end)
end

function c_UMG_WPUI_Entrance_RoleList_V2:UpdateTeamTips()
  local function Number2Roman(num)
    if 1 == num then
      return "I"
    elseif 2 == num then
      return "II"
    elseif 3 == num then
      return "III"
    elseif 4 == num then
      return "IV"
    end
  end
  
  self:SetWidgetLuaBindingValue("TeamAdd_Tips_Visibility", UE.ESlateVisibility.Collapsed)
  if not self.TeamSystem.hasNextSlot then
    return
  end
  if not self.TeamSystem.NextSlot or self.TeamSystem.NextSlot <= 0 then
    return
  end
  self:SetWidgetLuaBindingValue("TeamAdd_Tips_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  if 1 == self.TeamSystem.NextSlot then
    local Tips = _SP.MultiLanguageManager:GetLanguageTransData(1910000322) .. "\194\183" .. Number2Roman(1)
    self:SetWidgetLuaBindingValue("TeamAdd_Tips_Text_Tips_Text", Tips)
    self.WidgetBP.TeamAdd_Tips.WidgetSwitcher_StateBg:SetActiveWidgetIndex(1)
  else
    local Tips = _SP.MultiLanguageManager:GetLanguageTransData(1910000323) .. "\194\183" .. Number2Roman(self.TeamSystem.NextSlot)
    self:SetWidgetLuaBindingValue("TeamAdd_Tips_Text_Tips_Text", Tips)
    self.WidgetBP.TeamAdd_Tips.WidgetSwitcher_StateBg:SetActiveWidgetIndex(0)
  end
end

function c_UMG_WPUI_Entrance_RoleList_V2:UpdateTeamIconList()
  local teamInfos = self.TeamSystem.TeamInfos
  for slot = 1, 4 do
    local roleID = teamInfos[slot]
    local headItem = self.WidgetBP["RoleIcon_" .. slot]
    headItem.Img_Slc:SetVisibility(UE.ESlateVisibility.Collapsed)
    if 1 == slot then
      headItem.Overlay_Main:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      headItem.Overlay_Main:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if roleID and 0 ~= roleID then
      headItem.Wgs_Add:SetActiveWidgetIndex(1)
      local roleBaseInfo = self.CharacterDataSystem:GetCharacterBaseInfo(roleID)
      local HeadIconPath = _SP.UIManager.UIIconManager:GetCharacterHeadIcon(roleBaseInfo.character_id)
      if HeadIconPath then
        self.IconLoader:LoadIcon(HeadIconPath, self, self.OnLoadMaterialIcon, headItem.Img_Avatar, "BaseTexture")
      end
    else
      headItem.Wgs_Add:SetActiveWidgetIndex(0)
    end
  end
  self:UpdateStartBtnState()
  self:UpdateSelectedSlot()
  self.ElementEntranceController:OnTeamDataChanged(teamInfos)
end

function c_UMG_WPUI_Entrance_RoleList_V2:UpdateSelectedSlot()
  if self.TeamSystem.hasNextSlot then
    self.WidgetBP["RoleIcon_" .. self.TeamSystem.NextSlot].Img_Slc:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_WPUI_Entrance_RoleList_V2:UpdateStartBtnState()
  if self.TeamSystem:IsTeamInRule() then
    self.WidgetBP.Btn_Start:WBPSetDisable(false)
  else
    self.WidgetBP.Btn_Start:WBPSetDisable(true)
  end
end

function c_UMG_WPUI_Entrance_RoleList_V2:UpdatePreviewList()
  if not self.TeamSystem.TeamInfos then
    return
  end
  local MainCharacterID = self.TeamSystem.TeamInfos[1]
  if MainCharacterID and MainCharacterID > 0 then
    self.WidgetBP.TeamAdd_Main.WidgetSwitcher_State:SetActiveWidgetIndex(0)
    self.WidgetBP.TeamAdd_Main.Text_Character:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1910000311))
    local roleBaseInfo = self.CharacterDataSystem:GetCharacterBaseInfo(MainCharacterID)
    if roleBaseInfo then
      local IconPath = self.TeamSystem:GetTeamAddCharacterIconPath(roleBaseInfo.character_id)
      self.IconLoader:LoadIcon(IconPath, self, self.OnLoadMaterialIcon, self.WidgetBP.TeamAdd_Main.Img_Item, "BaseColorTexture")
    end
    self:SetTeamAddDetail(self.WidgetBP.TeamAdd_Main.TeamAdd_Details, MainCharacterID, true)
  else
    self.WidgetBP.TeamAdd_Main.WidgetSwitcher_State:SetActiveWidgetIndex(1)
    self.WidgetBP.TeamAdd_Main.Text_Empty:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1910000326))
  end
  for i = 1, 3 do
    local TeamViceController = self.TeamAddViceHandleList[i]
    if TeamViceController then
      local CharacterID = self.TeamSystem.TeamInfos[i + 1]
      TeamViceController:SetCharacterID(CharacterID)
    end
  end
end

function c_UMG_WPUI_Entrance_RoleList_V2:SetTeamAddDetail(TeamAddDetailBP, CharacterID, bShowTag)
  if not TeamAddDetailBP then
    return
  end
  local roleBaseInfo = self.CharacterDataSystem:GetCharacterBaseInfo(CharacterID)
  if not roleBaseInfo then
    return
  end
  local elementInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, roleBaseInfo.Element_Type)
  if elementInfo then
    self.IconLoader:LoadIcon(elementInfo.BigElementIcon, self, self.OnLoadMaterialIcon, TeamAddDetailBP.Icon_Element, "BaseColorTexture")
  end
  local CharacterData = self.PlayerDetailDataModule:GetCharacterData(CharacterID)
  local CharacterName = "UnKnown"
  local CharacterNameID = self.PlayerDetailDataModule:GetCharacterNameTransIDFromTable(CharacterData.character_id)
  local bHasTranslated, TransContent = _SP.UIUtil.GetStaticNameMaskText(TeamAddDetailBP.Text_Name, CharacterNameID)
  if bHasTranslated then
    CharacterName = TransContent
  elseif self.PlayerDetailDataModule then
    CharacterName = self.PlayerDetailDataModule:GetCharacterName(CharacterData.character_id) or "ErrorCharacterID"
  end
  TeamAddDetailBP.Text_Name:SetText(CharacterName)
  TeamAddDetailBP.Text_LevelNum:SetText(roleBaseInfo.level)
  TeamAddDetailBP.Text_Level:SetText("Level")
  if self.BindRareDelegateMap and self.BindRareDelegateMap[TeamAddDetailBP] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindRareDelegateMap[TeamAddDetailBP])
    self.BindRareDelegateMap[TeamAddDetailBP] = nil
  end
  self.BindRareDelegateMap[TeamAddDetailBP] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(TeamAddDetailBP.UniFallView_Star.BP_OnEntryInitialized, self, self.OnEntryMotiveRareInitialized)
  local CharacterRare = roleBaseInfo.Rare_Type or _SP.DataManager.DataEnumTypeConfig.ItemRare.Purple
  TeamAddDetailBP.UniFallView_Star:BP_SetListItems(CharacterRare)
  if self.BindTagDelegateMap and self.BindTagDelegateMap[TeamAddDetailBP] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTagDelegateMap[TeamAddDetailBP])
    self.BindTagDelegateMap[TeamAddDetailBP] = nil
  end
  TeamAddDetailBP.Overlay_Tag:SetVisibility(UE.ESlateVisibility.Collapsed)
  if bShowTag then
    self.BindTagDelegateMap[TeamAddDetailBP] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(TeamAddDetailBP.UniFallView_Tag.BP_OnEntryInitialized, self, self.OnEntryMainTagInitialized)
    local SkillConfig = self.TeamSystem:GetCharacterLiquidCostConfig(roleBaseInfo.character_id)
    self.MasterTagIndexList = {}
    if SkillConfig then
      self.MasterTagIndexList = SkillConfig.MasterTag or {}
    end
    TeamAddDetailBP.UniFallView_Tag:BP_SetListItems(#self.MasterTagIndexList)
    if #self.MasterTagIndexList > 0 then
      TeamAddDetailBP.Overlay_Tag:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
end

function c_UMG_WPUI_Entrance_RoleList_V2:OnEntryMotiveRareInitialized(DeleID, i, Widget)
  if Widget then
    Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_WPUI_Entrance_RoleList_V2:OnEntryMainTagInitialized(DeleID, Index, Widget)
  if not Widget then
    return
  end
  Index = Index + 1
  if not self.MasterTagIndexList then
    return
  end
  local TagIndex = self.MasterTagIndexList[Index]
  if not TagIndex then
    return
  end
  local TagCfg = self.TeamSystem:GetTagConfig(TagIndex)
  if not TagCfg then
    return
  end
  Widget.Text_Content:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TagCfg.GemTypeName))
  self.IconLoader:LoadIcon(TagCfg.TagBgPath, self, self.OnLoadIcon, Widget.Img_Bg)
end

function c_UMG_WPUI_Entrance_RoleList_V2:BindEvent_TeamAdd_Main_Btn_Check_ButtonClickedEvent()
  if not self.CurSubIndex or self.CurSubIndex == self.ParentSubModule.SubModuleConfig.TeamTabType.Choose then
    return
  end
  if not self.TeamSystem.TeamInfos then
    return
  end
  local MainCharacterID = self.TeamSystem.TeamInfos[1]
  local ActiveParams = {
    DisplayEntry = _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterTotal,
    UID = MainCharacterID,
    IsFull = 1,
    RequestDetails = true
  }
  _SP.SystemFunctionController:SwitchGroupByUserOperation("OutsideAttributeDisplayList", ActiveParams, "Character")
end

function c_UMG_WPUI_Entrance_RoleList_V2:BindEvent_Btn_Team_ButtonClickedEvent()
  self.TeamSystem:SaveTeamData(function()
    local CurSelectedLevelID = self.TeamSystem:GetCurSelectLevelId()
    local ActiveParams = {LevelId = CurSelectedLevelID}
    _SP.SystemFunctionController:SwitchMutexGroup("WantedPosterTeamRecommendUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "WantedPosterTeamRecommendUI", ActiveParams, false)
  end)
end

function c_UMG_WPUI_Entrance_RoleList_V2:BindEvent_Btn_Start_ButtonClickedEvent()
  if self.TeamSystem.WaitTeamData then
    return
  end
  if self.TeamSystem:IsTeamInRule() then
    self.TeamSystem:SaveTeamData(function()
      self:CallBack_IntoLevel()
    end)
  end
end

function c_UMG_WPUI_Entrance_RoleList_V2:CallBack_IntoLevel()
  self.UISystem:ReqEnterWantedPoster()
end

function c_UMG_WPUI_Entrance_RoleList_V2:BindEvent_Btn_Clear_ButtonClickedEvent()
  self.TeamSystem:ClearCharacterFromWantedTeamInfo()
end

function c_UMG_WPUI_Entrance_RoleList_V2:OnHoveredCharacterSlot(slotIndex)
  self:PlayAnimation("Switch_In")
  self.WidgetBP.TeamAdd_Details:PlayAnimation(self.WidgetBP.TeamAdd_Details.Switch_In)
  self.WidgetBP.TeamAdd_Support:PlayAnimation(self.WidgetBP.TeamAdd_Support.Switch_In)
  local CharacterID = self.TeamSystem.TeamInfos[slotIndex]
  self:UpdateCharacterDetail(CharacterID)
end

function c_UMG_WPUI_Entrance_RoleList_V2:OnHoveredCharacterIcon(DelegateID, Index, CharacterID)
  self:PlayAnimation("Switch_In")
  self.WidgetBP.TeamAdd_Details:PlayAnimation(self.WidgetBP.TeamAdd_Details.Switch_In)
  self.WidgetBP.TeamAdd_Support:PlayAnimation(self.WidgetBP.TeamAdd_Support.Switch_In)
  self:UpdateCharacterDetail(CharacterID)
end

function c_UMG_WPUI_Entrance_RoleList_V2:OnUnhoveredCharacterSlot(slotIndex)
end

function c_UMG_WPUI_Entrance_RoleList_V2:OnUnhoveredCharacterIcon(DelegateID, Index, CharacterID)
end

function c_UMG_WPUI_Entrance_RoleList_V2:OnClickedCharacterSlot(slotIndex)
  if not self.TeamSystem.TeamInfos then
    return
  end
  local CharacterID = self.TeamSystem.TeamInfos[slotIndex]
  if not CharacterID or CharacterID <= 0 then
    return
  end
  local curCharacterID2Slot = self.TeamSystem.CharacterID2Slot[CharacterID]
  if curCharacterID2Slot then
    self.TeamSystem:RemoveCharacterFromWantedTeamInfo(curCharacterID2Slot.Slot, true)
  end
  self:UpdateGamepadOperationTip()
end

function c_UMG_WPUI_Entrance_RoleList_V2:UpdateCharacterDetail(CharacterID)
  self:SetWidgetLuaBindingValue("CanvasPanel_CharacterDetail_Visibility", UE.ESlateVisibility.Collapsed)
  local SlotIndex = 0
  for k, v in pairs(self.TeamSystem.TeamInfos or {}) do
    if CharacterID and v == CharacterID then
      SlotIndex = k
      break
    end
  end
  if not CharacterID or CharacterID <= 0 then
    return
  end
  self:SetWidgetLuaBindingValue("CanvasPanel_CharacterDetail_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.Overlay_Tag:SetVisibility(UE.ESlateVisibility.Collapsed)
  if SlotIndex and SlotIndex > 0 then
    self.WidgetBP.Overlay_Tag:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Img_ViceBg01_Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Img_MainBg08_Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBP.Img_ViceBg01_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Img_MainBg08_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local bIsMainCharacter = 1 == SlotIndex or self.TeamSystem.hasNextSlot and 1 == self.TeamSystem.NextSlot
  if SlotIndex and SlotIndex > 1 then
    bIsMainCharacter = false
  end
  if bIsMainCharacter then
    self.WidgetBP.WidgetSwitcher_StateItem:SetActiveWidgetIndex(0)
    self:SetWidgetLuaBindingValue("VerticalBox_Details_Visibility", UE.ESlateVisibility.Collapsed)
    self.WidgetBP.CanvasPanel_Decor:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Text_Character:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1910000311))
    self:SetTeamAddDetail(self.WidgetBP.TeamAdd_Details, CharacterID, true)
    local roleBaseInfo = self.CharacterDataSystem:GetCharacterBaseInfo(CharacterID)
    if roleBaseInfo then
      local IconPath = self.TeamSystem:GetTeamAddCharacterIconPath(roleBaseInfo.character_id)
      self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, self.WidgetBP.Img_Item)
    end
  else
    self.WidgetBP.WidgetSwitcher_StateItem:SetActiveWidgetIndex(1)
    self:SetWidgetLuaBindingValue("VerticalBox_Details_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.CanvasPanel_Decor:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Text_Character:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1910000321))
    self:SetTeamAddDetail(self.WidgetBP.TeamAdd_Support, CharacterID)
    local roleBaseInfo = self.CharacterDataSystem:GetCharacterBaseInfo(CharacterID)
    if roleBaseInfo then
      local IconPath = self.TeamSystem:GetTeamAddCharacterIconPath(roleBaseInfo.character_id)
      self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, self.WidgetBP.Img_SupportItem)
    end
  end
  self:UpdateSkillInfo(CharacterID, bIsMainCharacter)
  self.CurSelectCharacterID = CharacterID
  self:UpdateTeamTips()
end

function c_UMG_WPUI_Entrance_RoleList_V2:UpdateSkillInfo(CharacterID, bIsMainCharacter)
  local roleBaseInfo = self.CharacterDataSystem:GetCharacterBaseInfo(CharacterID)
  if not roleBaseInfo then
    return
  end
  local SkillConfig = self.TeamSystem:GetCharacterLiquidCostConfig(roleBaseInfo.character_id)
  if not SkillConfig then
    return
  end
  self:SetWidgetLuaBindingValue("Text_Level_Text", _SP.MultiLanguageManager:GetLanguageTransData(SkillConfig.Name))
  self.TagIndexList = bIsMainCharacter and (SkillConfig.MasterTag or {}) or SkillConfig.Tag or {}
  if bIsMainCharacter then
    self.WidgetBP.TeamAdd_Details.Overlay_Tag:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.TeamAdd_Details.UniFallView_Tag:BP_SetListItems(#self.TagIndexList)
  else
    self.WidgetBP.UniFallView_Tag:BP_SetListItems(#self.TagIndexList)
  end
  self.IconLoader:LoadIcon(SkillConfig.IconPath, self, self.OnLoadIcon, self.WidgetBP.Img_Icon)
  local CostStr = _SP.MultiLanguageManager:GetLanguageTransData(1910000340)
  CostStr = string.gsub(CostStr, "{0}", "<Highlight>" .. SkillConfig.Cost .. "</>")
  self.WidgetBP.SkillsTag.Text_Tag:SetText(CostStr)
  if SkillConfig.Intro then
    self:SetWidgetLuaBindingLocalizedText("Text_Details_Text", SkillConfig.Intro, nil, table.unpack(SkillConfig.IntroValues or {}))
  else
    self:SetWidgetLuaBindingValue("Text_Details_Text", "")
  end
end

function c_UMG_WPUI_Entrance_RoleList_V2:BindEvent_Btn_Details_ButtonClickedEvent()
  self.TeamSystem:SaveTeamData(function()
    self:CallBack_CharacterDetail()
  end)
end

function c_UMG_WPUI_Entrance_RoleList_V2:CallBack_CharacterDetail()
  _SP.Logger.LogFormat("c_UMG_WPUI_Entrance_MultipleTeam:CallBack_CharacterDetail excute!!!")
  self.UISystem:JumpToCharacterShow()
end

function c_UMG_WPUI_Entrance_RoleList_V2:BindEvent_Btn_GamepadB_OnClicked()
  local bRemoveCharacter = false
  for i = 4, 1, -1 do
    local CharacterID = self.TeamSystem.TeamInfos[i]
    if CharacterID and CharacterID > 0 then
      local curCharacterID2Slot = self.TeamSystem.CharacterID2Slot[CharacterID]
      if curCharacterID2Slot then
        self.TeamSystem:RemoveCharacterFromWantedTeamInfo(curCharacterID2Slot.Slot, true)
        bRemoveCharacter = true
        if 1 == curCharacterID2Slot.Slot and self.CurSelectCharacterID and self.CurSelectCharacterID > 0 then
          self:UpdateCharacterDetail(self.CurSelectCharacterID)
        end
        self:UpdateGamepadOperationTip()
        break
      end
    end
  end
  if bRemoveCharacter then
    return
  end
  self:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
end

function c_UMG_WPUI_Entrance_RoleList_V2:BindEvent_Btn_GamepadTrigger_OnClicked()
  if self.CurSubIndex == self.ParentSubModule.SubModuleConfig.TeamTabType.Choose then
    self:OnClickTabEvent(nil, self.ParentSubModule.SubModuleConfig.TeamTabType.Preview)
  elseif self.CurSubIndex == self.ParentSubModule.SubModuleConfig.TeamTabType.Preview then
    self:OnClickTabEvent(nil, self.ParentSubModule.SubModuleConfig.TeamTabType.Choose)
  end
end

function c_UMG_WPUI_Entrance_RoleList_V2:AddOperation()
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    PlatformUIModule:RequestOperationUIController("FullScreenDefault", self, self.OnOperationLoaded)
  end
end

function c_UMG_WPUI_Entrance_RoleList_V2:OnOperationLoaded(Controller)
  self.OperationController = Controller
  local OverlaySlot = self.WidgetBP.Overlay_Operation:AddChild(Controller.WidgetBP)
  OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  self:UpdateGamepadOperationTip()
end

function c_UMG_WPUI_Entrance_RoleList_V2:UpdateGamepadOperationTip()
  if not self.OperationController then
    return
  end
  local OperationList_Gamepad = {}
  local bShowRemoveCharacter = false
  for i = 4, 1, -1 do
    local CharacterID = self.TeamSystem.TeamInfos[i]
    if CharacterID and CharacterID > 0 then
      local curCharacterID2Slot = self.TeamSystem.CharacterID2Slot[CharacterID]
      if curCharacterID2Slot then
        bShowRemoveCharacter = true
      end
    end
  end
  if bShowRemoveCharacter then
    local prefixReset = _SP.MultiLanguageManager:GetLanguageTransData(1000001002)
    local ResetContext = prefixReset .. _SP.MultiLanguageManager:GetLanguageTransData(1010800009)
    OperationList_Gamepad[#OperationList_Gamepad + 1] = {DescStr = ResetContext}
  else
    OperationList_Gamepad[#OperationList_Gamepad + 1] = {DescID = 1000012122}
  end
  self.OperationController:SetOperationOnGamepad(OperationList_Gamepad)
end

function c_UMG_WPUI_Entrance_RoleList_V2:RemoveOperation()
  if self.OperationController then
    self.OperationController:Release()
    self.OperationController = nil
  end
end

return c_UMG_WPUI_Entrance_RoleList_V2
