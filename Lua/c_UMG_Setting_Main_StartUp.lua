local c_UMG_Setting_Main_StartUp = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local BattleOptSetID = 170001
local VoiceOptSetID = 140001
local GraphicOptSetID = 100001
local GraphicOptEnable = {
  [2] = true,
  [3] = true,
  [4] = true
}
local GraphicOptUIIndex2RealIndex = {
  [1] = 2,
  [2] = 3,
  [3] = 4
}
local GraphicOptRealIndex2UIIndex = {
  [1] = 0,
  [2] = 1,
  [3] = 2
}
local GraphicLoadState2TransID = {
  [0] = 1010300347,
  [1] = 1010300348,
  [2] = 1010300349
}
local ShowEquipmentLoad = false

function c_UMG_Setting_Main_StartUp:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Tab_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Tab_Moblie_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Switcher_GamePad_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Setting_GamePad_Switcher_Input_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Reset_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Reset_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Reset_Size_Btn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Reset_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Reset_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Reset_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Blank_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.SettingListAnimController = _SP.MakeClass("Module/CommonSubModule/SubModule_RegionalExplorationTotal/lt_ListAnimationIn").New(self, self.SettingListDelayShow, 0.02)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.EFirstLoginSetStep = self.ParentSubModule.SubModuleConfig.EFirstLoginSetStep
  self:SetWidgetLuaBindingLocalizedText("Btn_Reset_Key_Console_WBPText", 1000001004)
end

function c_UMG_Setting_Main_StartUp:OnUnInitialize()
  if self.SettingListAnimController then
    self.SettingListAnimController:OnDestruct()
    self.SettingListAnimController = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self.EFirstLoginSetStep = nil
end

function c_UMG_Setting_Main_StartUp:OnShow()
  self.GameSettingUISystem = self.ParentSubModule.SubSystems.GameSettingUI
  self.IsFirstLoginSet = self.GameSettingUISystem:GetIsFirstLoginSet()
  self.FirstLoginSetStep = self.GameSettingUISystem:GetFirstLoginSetStep()
  self.firstNavigation = 0
  self.GameSettingUISystem:RefreshSettingTab()
  self.SettingIdToGroupId = {}
  self.CurTabIndex = 0
  self.CurTabType = _SP.DataManager.DataEnumTypeConfig.ETabType.Setting
  self.CurTabShowRule = _SP.DataManager.DataEnumTypeConfig.ESettingShowRule.Common
  self.ChangeKeySettingIndex = 0
  self.JumpBind = {}
  self.ComBoxSelectionBind = {}
  self.ComBoxOpenBind = {}
  self.ComboBoxItemGeneratedBind = {}
  self.ComboBoxItemHoverBind = {}
  self.ComboBoxItemUnHoverBind = {}
  self.ComboBoxItemClickedBind = {}
  self.ComboBoxLastSelectedIndex = {}
  self.ComboBoxOpenedState = {}
  self.AudioBind = {}
  self.SliderBind = {}
  self.TipsBind = {}
  self.ChangeKeyBind = {}
  self.SettingButtonBind = {}
  self.LastSliderValue = {}
  self.UnEnableButtonBind = {}
  self.ComboListItemBind = {}
  self.WidgetBP.bKeyDownActive = false
  self.UnsavedSliderSettings = {}
  self.SettingListAnimController:OnShow()
  self:InitPlatform()
  self:InitTab()
  self:UpdateTitleTrans()
  self.GameSettingUISystem:TrackDataReport_GameSettingUI_SettingMainExposure({})
  if self.IsFirstLoginSet then
    self:SetWidgetLuaBindingLocalizedText("Txt_Hint_Text", 1010000144)
    self.WidgetBinding.Txt_Hint_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    if self.FirstLoginSetStep == self.EFirstLoginSetStep.Step1 then
      self.WidgetBinding.UMG_Common_Top_WBP_Common_Btn_CloseGroup_Visibility = UE.ESlateVisibility.Collapsed
    else
      self.WidgetBinding.UMG_Common_Top_WBP_Common_Btn_CloseGroup_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self.WidgetBinding.UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex = 1
    end
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 10, true, true, true, true)
  else
    self.WidgetBinding.Txt_Hint_Visibility = UE.ESlateVisibility.Collapsed
  end
end

function c_UMG_Setting_Main_StartUp:OnHidden()
  self.SettingListAnimController:OnHidden()
  _SP.GameSettingSystem:SaveSetting()
  UE.UGameUserSettings.GetGameUserSettings():SaveSettings()
  self:ClearData()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
  end
end

function c_UMG_Setting_Main_StartUp:InitPlatform()
  self.List_Tab = self.WidgetBP.UMG_Tab_PC.List_Tab
  self.List_Tab_BP = self.WidgetBP.UMG_Tab_PC
  self.WidgetBinding.UMG_Tab_PC_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.UMG_Tab_Moblie_Visibility = UE.ESlateVisibility.Collapsed
  self.CustomViewGamePadListHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.Setting_GamePad.List_Seting_GamePad.BP_OnEntryInitialized, self, self.OnListSettingEntryInitialized)
  self.CustomViewGamePadSettingReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.Setting_GamePad.List_Seting_GamePad.BP_OnEntryReleased, self, self.OnListSettingEntryReleased)
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self.List_Setting = self.WidgetBP.List_Seting
  self.CustomViewListSettingHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.List_Setting.BP_OnEntryInitialized, self, self.OnListSettingEntryInitialized)
  self.CustomViewListSettingReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.List_Setting.BP_OnEntryReleased, self, self.OnListSettingEntryReleased)
  self.CustomViewListSettingFinishHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.List_Setting.BP_OnListInitFinished, self, self.OnListSettingEntryFinish)
  self.OnLanguageChangedHandle = _SP.MultiLanguageManager:RegisterLanguageChangedDelegate(self, self.OnLanguageChanged)
  self.OnEquipmentLoadChangedHandle = _SP.GraphicsSettingSystem:RegisterEquipmentLoadChangedDelegate(self, self.OnEquipmentLoadChanged)
  self.WidgetBP.Image_Cover:SetVisibility(UE.ESlateVisibility.Collapsed)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice(), true)
end

function c_UMG_Setting_Main_StartUp:OnInputDeviceChanged(DeviceType, bInit)
  if 0 ~= self.ChangeKeySettingIndex then
    self:OnChangeKeyFinished()
  end
  if 2 == DeviceType then
    self:OnEnterGamepadOperation(bInit)
  else
    self:OnRemoveGamepadOperation(bInit)
  end
  if not bInit and self.SettingIDsByGroup then
    local TabID = self.TabIndex2SettingTabID[self.CurTabIndex]
    local _, IDsByGroup = self.GameSettingUISystem:GetVisibleSettingsByGroup(TabID, self.CurTabType)
    if not _SP.SPUtil.TableIsSame(IDsByGroup, self.SettingIDsByGroup) then
      self:UpdateSettingList()
    end
  end
end

function c_UMG_Setting_Main_StartUp:OnEnterGamepadOperation(bInit)
  self:RefreshKeyboardBindEntriesOnInputDeviceChanged(bInit)
  if self.CurTabShowRule == _SP.DataManager.DataEnumTypeConfig.ESettingShowRule.Keyboard then
    self:Disable_Btn_Reset(true)
  end
end

function c_UMG_Setting_Main_StartUp:OnRemoveGamepadOperation(bInit)
  self:RefreshKeyboardBindEntriesOnInputDeviceChanged(bInit)
  if self.CurTabShowRule == _SP.DataManager.DataEnumTypeConfig.ESettingShowRule.Keyboard then
    self:Disable_Btn_Reset(false)
  end
end

function c_UMG_Setting_Main_StartUp:RefreshKeyboardBindEntriesOnInputDeviceChanged(bInit)
  if true == bInit then
    return
  end
  if not self.SettingIDToIndex then
    return
  end
  local SettingIDEnum = _SP.DataManager.DataEnumTypeConfig.ESettingID
  local changeList = {}
  for SettingID = SettingIDEnum.Forward, SettingIDEnum.TOD do
    if self.SettingIDToIndex[SettingID] then
      changeList[#changeList + 1] = SettingID
    end
  end
  if #changeList > 0 then
    self:UpdateSettingListByOptionChange(changeList)
  end
end

function c_UMG_Setting_Main_StartUp:InitTab()
  local settingTabData = self.GameSettingUISystem:GetSettingTab()
  if not settingTabData then
    _SP.Logger.LogFormat("c_UMG_Setting_Main_StartUp:InitTab settingTabData is nil")
    return
  end
  local sortedSettingTabData = {}
  for key, value in pairs(settingTabData) do
    sortedSettingTabData[value.ID] = settingTabData[key]
  end
  self.TabIndex2SettingTabID = {}
  local count = 0
  for key, value in pairs(sortedSettingTabData) do
    local tabId = value.ID
    local bValid = true
    local bFilter = false
    if _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.LoginV1 or _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.VersionUpdate then
      bFilter = true
    elseif value.Belong then
      bFilter = self.GameSettingUISystem:TabBelongFilter(value.Belong)
    else
      _SP.Logger.LogFormat("c_UMG_Setting_Main_StartUp:InitTab without SettingTab BelongID!!!!!")
    end
    if bValid and bFilter and value.Group ~= nil then
      count = count + 1
      self.TabIndex2SettingTabID[#self.TabIndex2SettingTabID + 1] = tabId
    end
  end
  if #self.TabIndex2SettingTabID <= 1 then
    self:SetWidgetLuaBindingValue("UMG_Tab_PC_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_Tab_Moblie_Visibility", UE.ESlateVisibility.Collapsed)
    self.CurTabIndex = 1
    self:UpdateSettingList()
  else
    self:SetWidgetLuaBindingValue("UMG_Tab_PC_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("UMG_Tab_Moblie_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    local IconPathList = {}
    for i = 1, #self.TabIndex2SettingTabID do
      local settingTabId = self.TabIndex2SettingTabID[i]
      local tabInfo = self.GameSettingUISystem:GetSettingTabById(settingTabId)
      if tabInfo then
        local IconPath = table.concat({
          "/Game/UI/Common/Atlas/Icon/Setting/Setting_Tab/icon_setting_",
          tabInfo.IconName,
          ".icon_setting_",
          tabInfo.IconName
        })
        table.insert(IconPathList, IconPath)
      end
    end
    self.TopTabController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.List_Tab_BP)
    if self.TopTabController then
      self.TopTabController:FormatView({
        IconPathList = IconPathList,
        SelectIndex = 1,
        OnTabSelected = function(Index)
          self:OnTabClicked(Index)
        end
      })
    else
      _SP.Logger.LogWarn("c_UMG_Setting_Main_StartUp:InitTab() self.TopTabController or self.tabController.FormatView is nil")
    end
  end
end

function c_UMG_Setting_Main_StartUp:OnTabClicked(TabIndex, IsManual)
  local oldTabIndex = self.CurTabIndex
  self.CurTabIndex = TabIndex
  local tabInfo = self.GameSettingUISystem:GetSettingTabById(self.TabIndex2SettingTabID[self.CurTabIndex])
  if tabInfo then
    self.CurTabType = tabInfo.TabType
    self.CurTabShowRule = tabInfo.ShowRule
  end
  self:UpdateTitleTrans()
  if oldTabIndex ~= TabIndex then
    self:UpdateSettingList()
    local E_BN = self.ParentSubModule.SubModuleConfig.ETrackButtonName_SettingMain
    self.GameSettingUISystem:TrackDataReport_GameSettingUI_SettingMain({
      button_name = E_BN.TabClick,
      tab_id = tostring(TabIndex)
    })
    self.List_Tab:BP_ScrollItemIntoView(self.CurTabIndex - 1)
    if IsManual then
      local ItemsNum = self.List_Tab:GetListItems()
      for i = 1, ItemsNum do
        local EntryWidget = self.List_Tab:GetEntryWidgetFromItem(i - 1)
        if EntryWidget then
          EntryWidget:NativeSetSelect(i == self.CurTabIndex)
        end
      end
    end
  end
end

function c_UMG_Setting_Main_StartUp:UpdateSettingList()
  self:ClearSettingBind()
  self.SettingIdToGroupId = {}
  local currTabId = self.TabIndex2SettingTabID[self.CurTabIndex]
  local groupIds, IDsByGroup = self.GameSettingUISystem:GetVisibleSettingsByGroup(currTabId, self.CurTabType)
  self.SettingIDsByGroup = IDsByGroup
  local entryList = _SP.BaseType.TArray:new()
  self.SettingListIndex2ID = {}
  self.SettingIDToIndex = {}
  self.SettingExtraInfo = {}
  local tempSettingIdList = {}
  local bHasGraphicSetting = false
  if groupIds then
    for i = 1, #groupIds do
      if not self.IsFirstLoginSet then
        entryList:Add(0)
        self.SettingListIndex2ID[#self.SettingListIndex2ID + 1] = groupIds[i]
      end
      local groupInfo = self.GameSettingUISystem:GetSettingGroupById(groupIds[i])
      if not groupInfo then
        return
      end
      local SettingIds = IDsByGroup and IDsByGroup[groupIds[i]] or groupInfo and groupInfo.Setting
      if SettingIds then
        if _SP.SPUtil.TableContains(SettingIds, GraphicOptSetID) then
          bHasGraphicSetting = true
        end
        if self.CurTabType == _SP.DataManager.DataEnumTypeConfig.ETabType.Setting then
          for j = 1, #SettingIds do
            local optionInfo = _SP.GameSettingSystem:GetSettingOption(SettingIds[j])
            if optionInfo then
              tempSettingIdList[#tempSettingIdList + 1] = SettingIds[j]
              local displayState = self.GameSettingUISystem:GetSettingDisplayState(SettingIds[j])
              if displayState ~= self.GameSettingUISystem.SubModuleConfig.EDisplayState.Hidden then
                if self.IsFirstLoginSet then
                  if SettingIds[j] == BattleOptSetID then
                    entryList:Add(2)
                  else
                    entryList:Add(1)
                  end
                  self.SettingListIndex2ID[#self.SettingListIndex2ID + 1] = SettingIds[j]
                  self.SettingIDToIndex[SettingIds[j]] = #self.SettingListIndex2ID
                  self.SettingIdToGroupId[SettingIds[j]] = groupIds[i]
                else
                  local settingInfo = self.GameSettingUISystem:GetSettingById(SettingIds[j], self.CurTabType)
                  if settingInfo and settingInfo.ExtraInfoID then
                    local ExtraInfo = self.GameSettingUISystem:GetExtraInfoById(settingInfo.ExtraInfoID)
                    if ExtraInfo then
                      entryList:Add(3)
                      self.SettingListIndex2ID[#self.SettingListIndex2ID + 1] = SettingIds[j]
                      self.SettingExtraInfo[SettingIds[j]] = ExtraInfo
                    end
                  end
                  entryList:Add(1)
                  self.SettingListIndex2ID[#self.SettingListIndex2ID + 1] = SettingIds[j]
                  self.SettingIDToIndex[SettingIds[j]] = #self.SettingListIndex2ID
                  self.SettingIdToGroupId[SettingIds[j]] = groupIds[i]
                end
              end
            end
          end
        else
          for j = 1, #SettingIds do
            if self.GameSettingUISystem:IsSettingVisibleOnPlatform(SettingIds[j]) then
              entryList:Add(1)
              self.SettingListIndex2ID[#self.SettingListIndex2ID + 1] = SettingIds[j]
              self.SettingIDToIndex[SettingIds[j]] = #self.SettingListIndex2ID
              self.SettingIdToGroupId[SettingIds[j]] = groupIds[i]
            end
          end
        end
      end
    end
  end
  local entryListNum = #entryList
  self.firstNavigation = 0
  for i = 1, entryListNum do
    if 0 == entryList[i] or 3 == entryList[i] then
      self.firstNavigation = self.firstNavigation + 1
    else
      break
    end
  end
  if self.firstNavigation > 2 then
    self.firstNavigation = 2
    _SP.Logger.LogWarn("c_UMG_Setting_Main_StartUp:UpdateSettingList() self.firstNavigation > 2")
  end
  _SP.Logger.LogWarn("c_UMG_Setting_Main_StartUp:UpdateSettingList() self.firstNavigation: %s", tostring(self.firstNavigation))
  local bShowEquipmentLoad = ShowEquipmentLoad and bHasGraphicSetting
  self.WidgetBP.UMG_Setting_EquipmentLoad:SetVisibility(bShowEquipmentLoad and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  local EquipmentLoad, LoadColor = _SP.GraphicsSettingSystem:GetCurrentLoadInfo()
  self.WidgetBP.UMG_Setting_EquipmentLoad.Txt_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010300346))
  self:UpdateEquipmentLoadSlot(self.WidgetBP.UMG_Setting_EquipmentLoad, EquipmentLoad, LoadColor)
  entryList = _SP.TypeConversion.toUETArray(entryList, _SP.TypeConversion.CppBaseType.int)
  if self.CurTabShowRule == _SP.DataManager.DataEnumTypeConfig.ESettingShowRule.Gamepad then
    self:SetWidgetLuaBindingValue("Switcher_GamePad_ActiveWidgetIndex", 1)
    self:SetWidgetLuaBindingValue("Btn_Reset_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:Disable_Btn_Reset(false)
    self.WidgetBP.Setting_GamePad:PlayAnimation(self.WidgetBP.Setting_GamePad.Common_In, 0, 1)
    self.WidgetBP.Setting_GamePad.List_Seting_GamePad:SetEntryList(entryList)
    self.WidgetBP.Setting_GamePad.List_Seting_GamePad:ScrollToTop()
    self.WidgetBP.Setting_GamePad.List_Seting_GamePad:BP_SetSelectedItem(1)
    self.SettingListAnimController:BeginTick(entryListNum)
  else
    if self.CurTabShowRule == _SP.DataManager.DataEnumTypeConfig.ESettingShowRule.Keyboard then
      self:SetWidgetLuaBindingValue("Btn_Reset_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
        self:Disable_Btn_Reset(true)
      else
        self:Disable_Btn_Reset(false)
      end
    else
      self:SetWidgetLuaBindingValue("Btn_Reset_Visibility", UE.ESlateVisibility.Collapsed)
    end
    self:SetWidgetLuaBindingValue("Switcher_GamePad_ActiveWidgetIndex", 0)
    self.List_Setting:SetEntryList(entryList)
    self.List_Setting:ScrollToTop()
    self.List_Setting:BP_SetSelectedItem(self.firstNavigation)
    self.SettingListAnimController:BeginTick(entryListNum)
  end
  if self.IsFirstLoginSet then
    self:SetWidgetLuaBindingValue("Btn_Reset_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self.GameSettingUISystem:CacheSettingInfo(tempSettingIdList)
end

function c_UMG_Setting_Main_StartUp:OnListSettingEntryInitialized(DelegateID, Index, Widget, IsManual)
  if not self.List_Setting then
    return
  end
  local SettingIndex = Index + 1
  local entryClassIndex
  if not IsManual and Widget.UMG_Focus then
    Widget.UMG_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if 5 == self.TabIndex2SettingTabID[self.CurTabIndex] then
    entryClassIndex = self.WidgetBP.Setting_GamePad.List_Seting_GamePad:GetEntryClassIndex(Index)
  else
    entryClassIndex = self.List_Setting:GetEntryClassIndex(Index)
  end
  if 0 == entryClassIndex then
    local groupId = self.SettingListIndex2ID[SettingIndex]
    local groupInfo = self.GameSettingUISystem:GetSettingGroupById(groupId)
    if not groupInfo then
      return
    end
    local groupTitle = _SP.MultiLanguageManager:GetLanguageTransData(groupInfo.TransIndex)
    Widget.Txt_Title:SetText(groupTitle)
  elseif 1 == entryClassIndex then
    local settingId = self.SettingListIndex2ID[SettingIndex]
    local settingInfo = self.GameSettingUISystem:GetSettingById(settingId, self.CurTabType)
    if not settingInfo then
      return
    end
    Widget.Txt_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(settingInfo.Title))
    Widget.UMG_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
    if Widget.WidgetSwitcher_Bg then
      Widget.WidgetSwitcher_Bg:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    if 3 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
      if self.SettingButtonBind[settingId] then
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SettingButtonBind[settingId].OnHovered)
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SettingButtonBind[settingId].OnUnhovered)
      end
      self.SettingButtonBind[settingId] = {}
      self.SettingButtonBind[settingId].OnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Setting.OnHovered, self, function()
        self:OnSettingHovered(settingId, Widget, true)
      end)
      self.SettingButtonBind[settingId].OnUnhovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Setting.OnUnhovered, self, function()
        self:OnSettingHovered(settingId, Widget, false)
      end)
    end
    if settingInfo.Tips then
      Widget.Panel_Question:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      if self.TipsBind[settingId] then
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TipsBind[settingId])
      end
      self.TipsBind[settingId] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_question.Btn_ClickArea.OnClicked, self, function()
        self:OnQuestionClicked(settingInfo.Tips, settingId)
      end)
      if not self.IsFirstLoginSet then
        _SP.UIManager:SetNavigationContextId(Widget, 1, false, true, true, true)
      else
        _SP.UIManager:SetNavigationContextId(Widget, 3, false, true, true, true)
      end
    else
      Widget.Panel_Question:SetVisibility(UE.ESlateVisibility.Collapsed)
      if not self.IsFirstLoginSet then
        _SP.UIManager:SetNavigationContextId(Widget, 0, false, true, true, true)
      else
        _SP.UIManager:SetNavigationContextId(Widget, 2, false, true, true, true)
      end
    end
    if self.CurTabType == _SP.DataManager.DataEnumTypeConfig.ETabType.Setting then
      local optionInfo = _SP.GameSettingSystem:GetSettingOption(settingId)
      if not optionInfo then
        return
      end
      local displayState = self.GameSettingUISystem:GetSettingDisplayState(settingId)
      if displayState == self.GameSettingUISystem.SubModuleConfig.EDisplayState.Editable then
        if Widget.WidgetSwitcher_Bg then
          Widget.WidgetSwitcher_Bg:SetActiveWidgetIndex(0)
        end
        if Widget.Image_Icon_Locked then
          Widget.Image_Icon_Locked:SetVisibility(UE.ESlateVisibility.Collapsed)
        end
        if self.UnEnableButtonBind[settingId] then
          _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UnEnableButtonBind[settingId])
          self.UnEnableButtonBind[settingId] = nil
        end
      else
        if Widget.WidgetSwitcher_Bg then
          Widget.WidgetSwitcher_Bg:SetActiveWidgetIndex(1)
        end
        if Widget.Image_Icon_Locked then
          Widget.Image_Icon_Locked:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        end
        if self.UnEnableButtonBind[settingId] then
          _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UnEnableButtonBind[settingId])
        end
        self.UnEnableButtonBind[settingId] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Setting.OnClicked, self, function()
          self:ShowUnenableToast()
        end)
      end
      if settingInfo.Jump then
        Widget.Switcher_Settings:SetActiveWidgetIndex(2)
        Widget.Panel_Sound:SetVisibility(UE.ESlateVisibility.Collapsed)
        if settingInfo.Type == _SP.DataManager.DataEnumTypeConfig.ESettingType.Discrete then
          local optionId = settingInfo.OptionID[1]
          local optionInfoOfData = self.GameSettingUISystem:GetOptionsById(optionId)
          if not optionInfoOfData then
            _SP.Logger.LogFormat("c_UMG_Setting_Main_StartUp:OnListSettingEntryInitialized optionId : %d, optionInfo is nil.", optionId)
            return
          end
          local options = optionInfoOfData.OptionDisplay
          local value = _SP.GameSettingSystem:GetSettingValue(settingId)
          local selectIndex = 0
          for i = 1, #optionInfo.Option do
            if 1 == optionInfo.Option[i] then
              if i == value then
                break
              end
              selectIndex = selectIndex + 1
            end
          end
          if self.IsFirstLoginSet and settingId == VoiceOptSetID then
            local sizeDesc = self:GetDownloadDesc(_SP.MultiLanguageManager:GetAudioPakDownloadSize(value))
            Widget.Txt_Jump:SetText(_SP.MultiLanguageManager:GetLanguageTransData(options[selectIndex + 1]) .. tostring(sizeDesc))
          else
            Widget.Txt_Jump:SetText(_SP.MultiLanguageManager:GetLanguageTransData(options[selectIndex + 1]))
          end
        else
          Widget.Txt_Jump:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010300176))
        end
        if self.JumpBind[settingId] then
          _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.JumpBind[settingId])
        end
        self.JumpBind[settingId] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Jump.OnClicked, self, function()
          self:OnSettingJumpClicked(settingId)
        end)
        if displayState == self.GameSettingUISystem.SubModuleConfig.EDisplayState.Editable then
          Widget.Btn_Jump:SetVisibility(UE.ESlateVisibility.Visible)
          Widget.Btn_Jump:SetRenderOpacity(1)
          Widget.Txt_Jump:SetRenderOpacity(1)
        else
          Widget.Btn_Jump:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
          Widget.Btn_Jump:SetRenderOpacity(0.4)
          Widget.Txt_Jump:SetRenderOpacity(0.4)
        end
      elseif settingInfo.Type == _SP.DataManager.DataEnumTypeConfig.ESettingType.Discrete then
        local optionId = settingInfo.OptionID[1]
        local optionInfoOfData = self.GameSettingUISystem:GetOptionsById(optionId)
        if not optionInfoOfData then
          _SP.Logger.LogFormat("c_UMG_Setting_Main_StartUp:OnListSettingEntryInitialized optionId : %d, optionInfo is nil.", optionId)
          return
        end
        local options = optionInfoOfData.OptionDisplay
        local value = _SP.GameSettingSystem:GetSettingValue(settingId)
        local selectIndex = 0
        for i = 1, #optionInfo.Option do
          if 1 == optionInfo.Option[i] then
            if i == value then
              break
            end
            selectIndex = selectIndex + 1
          end
        end
        if self.IsFirstLoginSet and settingId == GraphicOptSetID then
          if GraphicOptRealIndex2UIIndex[selectIndex] then
            selectIndex = GraphicOptRealIndex2UIIndex[selectIndex]
          else
            selectIndex = 0
            _SP.Logger.LogWarn("c_UMG_Setting_Main_StartUp:OnListSettingEntryInitialized selectIndex is valid! selectIndex : %s", tostring(selectIndex))
          end
        end
        Widget.Panel_Sound:SetVisibility(UE.ESlateVisibility.Collapsed)
        Widget.Switcher_Settings:SetActiveWidgetIndex(0)
        Widget.ComboBox_Settings:ClearOptions()
        for i = 1, #options do
          if self.IsFirstLoginSet and settingId == GraphicOptSetID then
            if GraphicOptEnable[i] and 1 == optionInfo.Option[i] then
              local optionString = _SP.MultiLanguageManager:GetLanguageTransData(options[i])
              optionString = math.tointeger(optionString) or optionString
              optionString = _SP.RichTextUtil.TryRichTextConversation(optionString)
              Widget.ComboBox_Settings:AddOption(optionString)
            end
          elseif 1 == optionInfo.Option[i] then
            local optionString = _SP.MultiLanguageManager:GetLanguageTransData(options[i])
            optionString = math.tointeger(optionString) or optionString
            optionString = _SP.RichTextUtil.TryRichTextConversation(optionString)
            Widget.ComboBox_Settings:AddOption(optionString)
          end
        end
        if self.ComBoxSelectionBind[settingId] then
          _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ComBoxSelectionBind[settingId])
          self.ComBoxSelectionBind[settingId] = nil
        end
        if self.ComBoxOpenBind[settingId] then
          _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ComBoxOpenBind[settingId])
          self.ComBoxOpenBind[settingId] = nil
        end
        if self.ComboBoxItemGeneratedBind[settingId] then
          _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ComboBoxItemGeneratedBind[settingId])
          self.ComboBoxItemGeneratedBind[settingId] = nil
        end
        if self.ComboBoxItemHoverBind[settingId] then
          _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ComboBoxItemHoverBind[settingId])
          self.ComboBoxItemHoverBind[settingId] = nil
        end
        if self.ComboBoxItemUnHoverBind[settingId] then
          _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ComboBoxItemUnHoverBind[settingId])
          self.ComboBoxItemUnHoverBind[settingId] = nil
        end
        if displayState == self.GameSettingUISystem.SubModuleConfig.EDisplayState.Editable then
          Widget.ComboBox_Settings:SetIsEnabled(true)
          Widget.ComboBox_Settings:SetSelectedIndex(selectIndex)
          local optionString = _SP.MultiLanguageManager:GetLanguageTransData(options[value])
          optionString = math.tointeger(optionString) or optionString
          self:OnComboBoxSelectionChanged(0, optionString, Widget, SettingIndex, true)
          self.ComBoxSelectionBind[settingId] = _SP.DelegateEntry:RegisterCPPDelegate_String(Widget.ComboBox_Settings.OnSelectionChanged, self, self.OnComboBoxSelectionChanged, Widget, SettingIndex)
          self.ComBoxOpenBind[settingId] = _SP.DelegateEntry:RegisterCPPDelegate_BoolParam(Widget.ComboBox_Settings.OnOpened, self, self.OnComboBoxOpened, Widget, settingId)
          self.ComboBoxItemGeneratedBind[settingId] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(Widget.ComboBox_Settings.OnComboBoxWidgetGenerated, self, self.OnComboBoxItemGenerated, Widget, settingId)
          self.ComboBoxItemHoverBind[settingId] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(Widget.ComboBox_Settings.OnComboBoxWidgetOnHover, self, self.OnComboBoxItemHovered, Widget)
          self.ComboBoxItemUnHoverBind[settingId] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(Widget.ComboBox_Settings.OnComboBoxWidgetOnUnHover, self, self.OnComboBoxItemUnHovered, Widget)
        else
          Widget.ComboBox_Settings:SetSelectedIndex(selectIndex)
          Widget.ComboBox_Settings:SetIsEnabled(false)
          local optionString = _SP.MultiLanguageManager:GetLanguageTransData(options[value])
          optionString = math.tointeger(optionString) or optionString
          self:OnComboBoxSelectionChanged(0, optionString, Widget, SettingIndex, true)
        end
      elseif settingInfo.Type == _SP.DataManager.DataEnumTypeConfig.ESettingType.Float then
        Widget.Switcher_Settings:SetActiveWidgetIndex(1)
        local buttonIconType = settingInfo.FloatButtonIcon
        if 1 == buttonIconType then
          Widget.Panel_Sound:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        else
          Widget.Panel_Sound:SetVisibility(UE.ESlateVisibility.Collapsed)
        end
        if self.AudioBind[settingId] then
          _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.AudioBind[settingId])
          self.AudioBind[settingId] = nil
        end
        if self.SliderBind[settingId] then
          _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SliderBind[settingId].OnValueChanged)
          _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SliderBind[settingId].OnMouseCaptureEnd)
          self.SliderBind[settingId] = nil
        end
        self.SliderBind[settingId] = {}
        local maxValue = optionInfo.Option.Max
        local minValue = optionInfo.Option.Min
        local step = tonumber(settingInfo.FloatStep)
        _SP.UIUtil.InitSlider(Widget.Slider_Settings, maxValue, minValue, step)
        local value = _SP.GameSettingSystem:GetSettingValue(settingId)
        Widget.Txt_Key_Left:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001007))
        Widget.Txt_Key_Right:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001008))
        Widget.Slider_Settings:SetValueWithoutNotifyChange(value)
        Widget.Txt_Sound_Num:SetText(math.floor(value))
        local Progress = Widget.Slider_Settings:GetNormalizedValue()
        Widget.Progress_Settings:SetPercent(Progress)
        Widget.Check_Disclaimer:SetIsChecked(0 ~= value)
        if displayState == self.GameSettingUISystem.SubModuleConfig.EDisplayState.Editable then
          Widget.Slider_Settings:SetVisibility(UE.ESlateVisibility.Visible)
          Widget.Check_Disclaimer:SetIsEnabled(true)
          Widget.State_Slider:SetRenderOpacity(1)
          self.AudioBind[settingId] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Check_Disclaimer.OnCheckStateChanged, self, function()
            self:OnAudioStateChanged(SettingIndex)
          end)
          self.SliderBind[settingId].OnValueChanged = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Slider_Settings.OnValueChanged, self, function()
            self:OnSliderValueChanged(SettingIndex)
          end)
          self.SliderBind[settingId].OnMouseCaptureEnd = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Slider_Settings.OnMouseCaptureEnd, self, function()
            self:OnSliderCaptureEnd(SettingIndex)
          end)
        else
          Widget.Slider_Settings:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
          Widget.Check_Disclaimer:SetIsEnabled(false)
          Widget.State_Slider:SetRenderOpacity(0.4)
        end
      elseif settingInfo.Type == _SP.DataManager.DataEnumTypeConfig.ESettingType.InputKey then
        Widget.Switcher_Settings:SetActiveWidgetIndex(3)
        Widget.Panel_Sound:SetVisibility(UE.ESlateVisibility.Collapsed)
        Widget.Switcher_ChangeKey:SetActiveWidgetIndex(0)
        local value = _SP.GameSettingSystem:GetSettingValue(settingId)
        local richTextValue = self.GameSettingUISystem:GetRichTextByFkey(value)
        Widget.Txt_Key:SetText(richTextValue)
        if self.ChangeKeyBind[settingId] then
          _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ChangeKeyBind[settingId])
          self.ChangeKeyBind[settingId] = nil
        end
        self.ChangeKeyBind[settingId] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ChangeKey.OnClicked, self, function()
          self:OnChangeKey(SettingIndex)
        end)
        if displayState == self.GameSettingUISystem.SubModuleConfig.EDisplayState.Editable then
          Widget.Btn_ChangeKey:SetVisibility(UE.ESlateVisibility.Visible)
          Widget.Switcher_ChangeKey:SetRenderOpacity(1)
        else
          Widget.Btn_ChangeKey:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
          Widget.Switcher_ChangeKey:SetRenderOpacity(0.4)
        end
      end
    else
      if Widget.WidgetSwitcher_Bg then
        Widget.WidgetSwitcher_Bg:SetActiveWidgetIndex(0)
      end
      if Widget.Image_Icon_Locked then
        Widget.Image_Icon_Locked:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
      if settingInfo.Jump then
        Widget.Switcher_Settings:SetActiveWidgetIndex(2)
        Widget.Panel_Sound:SetVisibility(UE.ESlateVisibility.Collapsed)
        Widget.Txt_Jump:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010300176))
        if self.JumpBind[settingId] then
          _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.JumpBind[settingId])
        end
        self.JumpBind[settingId] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Jump.OnClicked, self, function()
          self:OnSettingJumpClicked(settingId)
        end)
        Widget.Btn_Jump:SetRenderOpacity(1)
        Widget.Txt_Jump:SetRenderOpacity(1)
      end
    end
  elseif 2 == entryClassIndex then
    local settingId = self.SettingListIndex2ID[SettingIndex]
    local settingInfo = self.GameSettingUISystem:GetSettingById(settingId, self.CurTabType)
    if not settingInfo then
      return
    end
    if self.IsFirstLoginSet and settingId == BattleOptSetID then
      Widget.UMG_OperationMode_Left.Text_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010000136))
      Widget.UMG_OperationMode_Left.Txt_Des:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010000143))
      Widget.UMG_OperationMode_Right.Text_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010000135))
      Widget.UMG_OperationMode_Right.Txt_Des:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010000142))
      local value = _SP.GameSettingSystem:GetSettingValue(settingId)
      if 1 == value then
        Widget.UMG_OperationMode_Left:SetIsSelect(true)
        Widget.UMG_OperationMode_Right:SetIsSelect(false)
        _SP.UIManager:SetCurrentNavigationChild(Widget, Widget.UMG_OperationMode_Left, true)
      else
        Widget.UMG_OperationMode_Left:SetIsSelect(false)
        Widget.UMG_OperationMode_Right:SetIsSelect(true)
        _SP.UIManager:SetCurrentNavigationChild(Widget, Widget.UMG_OperationMode_Right, true)
      end
      if self.LeftBattleClickBind then
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.LeftBattleClickBind)
        self.LeftBattleClickBind = nil
      end
      if self.RightBattleClickBind then
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RightBattleClickBind)
        self.RightBattleClickBind = nil
      end
      self.LeftBattleClickBind = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_OperationMode_Left.Btn_Mode.OnClicked, self, self.OnBattleClickBind, 1)
      self.RightBattleClickBind = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_OperationMode_Right.Btn_Mode.OnClicked, self, self.OnBattleClickBind, 2)
      if self.LeftBattleInfoClickBind then
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.LeftBattleInfoClickBind)
        self.LeftBattleInfoClickBind = nil
      end
      if self.RightBattleInfoClickBind then
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RightBattleInfoClickBind)
        self.RightBattleInfoClickBind = nil
      end
      self.LeftBattleInfoClickBind = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_OperationMode_Left.Btn_question.OnClicked, self, self.OnBattleInfoClickBind, 1)
      self.RightBattleInfoClickBind = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_OperationMode_Right.Btn_question.OnClicked, self, self.OnBattleInfoClickBind, 2)
      local displayState = self.GameSettingUISystem:GetSettingDisplayState(settingId)
      if displayState ~= self.GameSettingUISystem.SubModuleConfig.EDisplayState.Editable then
        _SP.Logger.LogError("c_UMG_Setting_Main_StartUp:OnListSettingEntryInitialized: \233\166\150\231\153\187\232\174\190\231\189\174\230\136\152\230\150\151\232\174\190\231\189\174\228\184\141\229\143\175\231\188\150\232\190\145!")
      end
      if settingInfo.Type ~= _SP.DataManager.DataEnumTypeConfig.ESettingType.Discrete then
        _SP.Logger.LogError("c_UMG_Setting_Main_StartUp:OnListSettingEntryInitialized error, \233\166\150\231\153\187\228\184\148BattleOptSetID\230\151\182\229\155\186\229\174\154\228\184\186Discrete, settingInfo.Type : %s", tostring(settingInfo.Type))
      end
    else
      _SP.Logger.LogError("c_UMG_Setting_Main_StartUp:OnListSettingEntryInitialized error, \230\173\164\230\157\161\231\155\174\229\143\170\228\188\154\229\156\168\233\166\150\231\153\187\228\184\148BattleOptSetID\230\151\182\229\128\153\230\152\190\231\164\186")
    end
  elseif 3 == entryClassIndex then
    local SettingId = self.SettingListIndex2ID[SettingIndex]
    if SettingId then
      local ExtraInfo = self.SettingExtraInfo[SettingId]
      if ExtraInfo then
        local Value = _SP.GameSettingSystem:GetSettingValue(SettingId)
        if ExtraInfo.Img and ExtraInfo.Img[Value] and ExtraInfo.Title and ExtraInfo.Title[Value] and ExtraInfo.Desc and ExtraInfo.Desc[Value] then
          local Image = ExtraInfo.Img[Value]
          local Title = ExtraInfo.Title[Value]
          local Desc = ExtraInfo.Desc[Value]
          Widget.Img_Model_1:SetVisibility(UE.ESlateVisibility.Collapsed)
          self.IconLoader:LoadIcon(Image, self, self.SetTextureAsset, Widget.Img_Model_1)
          Widget.Text_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(Title))
          if 1010000145 == Desc then
            local LanguageTransData = _SP.MultiLanguageManager:GetLanguageTransData(Desc)
            local SimplifiedModeText = "92.0%"
            local SimplifiedMode = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ClientGlobalConfig, "SimplifiedMode"))
            if SimplifiedMode then
              SimplifiedModeText = string.format("%.1f%%", SimplifiedMode * 100)
            else
              _SP.Logger.LogError("c_UMG_Setting_Main_StartUp:OnListSettingEntryInitialized SimplifiedMode is nil")
            end
            Widget.Txt_Des:SetText(UE.USPFunctionLibrary.FormatText_CPP(LanguageTransData, SimplifiedModeText))
          else
            Widget.Txt_Des:SetText(_SP.MultiLanguageManager:GetLanguageTransData(Desc))
          end
        else
          _SP.Logger.LogError("c_UMG_Setting_Main_StartUp:OnListSettingEntryInitialized error, ExtraInfo.Img, ExtraInfo.Title, ExtraInfo.Desc \228\184\186\231\169\186 Value: %s, Type(Value): %s", tostring(Value), type(Value))
        end
      end
    end
  end
  if self.SettingListAnimController:CheckIsFirstIn(SettingIndex) then
    Widget:SetRenderOpacity(0)
  else
    Widget:SetRenderOpacity(1)
  end
end

function c_UMG_Setting_Main_StartUp:UpdateTitleTrans()
  local settingTabId = self.TabIndex2SettingTabID and self.TabIndex2SettingTabID[self.CurTabIndex]
  if not settingTabId then
    return
  end
  local tabInfo = self.GameSettingUISystem:GetSettingTabById(settingTabId)
  if tabInfo then
    self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", _SP.MultiLanguageManager:GetLanguageTransData(1010300343))
  end
  if self.IsFirstLoginSet then
    if self.FirstLoginSetStep == self.EFirstLoginSetStep.Step1 then
      self:SetWidgetLuaBindingLocalizedText("Btn_Reset_Text_Info_Text", 1010000192)
    else
      self:SetWidgetLuaBindingLocalizedText("Btn_Reset_Text_Info_Text", 1010000190)
    end
  else
    self:SetWidgetLuaBindingLocalizedText("Btn_Reset_Text_Info_Text", 1010300037)
  end
  local loadWidget = self.WidgetBP.UMG_Setting_EquipmentLoad
  loadWidget.Txt_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010300346))
  self:UpdateEquipmentLoadSlot(loadWidget, _SP.GraphicsSettingSystem:GetCurrentLoadInfo())
end

function c_UMG_Setting_Main_StartUp:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  return true
end

function c_UMG_Setting_Main_StartUp:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  if self.IsFirstLoginSet then
    if self.FirstLoginSetStep > self.EFirstLoginSetStep.Step1 then
      self.GameSettingUISystem:BackFirstLoginSetStep()
    end
  else
    local E_BN = self.ParentSubModule.SubModuleConfig.ETrackButtonName_SettingMain
    self.GameSettingUISystem:TrackDataReport_GameSettingUI_SettingMain({
      button_name = E_BN.Close
    })
    if _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.LoginV1 then
      self.ParentSubModule:CloseWidget("UMG_Setting_Main")
    else
      self.ParentSubModule:TryExitSystem()
    end
    self.WidgetBP.Image_Cover:SetVisibility(UE.ESlateVisibility.Visible)
  end
end

function c_UMG_Setting_Main_StartUp:BindEvent_Btn_Reset_ButtonClickedEvent()
  if self.IsFirstLoginSet then
    self.GameSettingUISystem:NextFirstLoginSetStep()
  else
    self:HiddenComboBox()
    self:RequestResetSetting()
  end
end

function c_UMG_Setting_Main_StartUp:BindEvent_Btn_Blank_OnClicked()
  self:OnChangeKeyFinished()
end

function c_UMG_Setting_Main_StartUp:RequestResetSetting()
  local popUpSubModule = self:GetOtherSubModule("Popup")
  if not popUpSubModule then
    return
  end
  local popSystem = popUpSubModule:GetSubModuleSystem("PopupSystem")
  if not popSystem then
    return
  end
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1019900004)
  args.content = _SP.MultiLanguageManager:GetLanguageTransData(1010300185)
  
  function args.confirmCallBack()
    self:OnRestSetting()
  end
  
  function args.cancelCallBack()
  end
  
  args.luaObject = self
  popSystem:OnOpenDialog(args)
end

function c_UMG_Setting_Main_StartUp:OnRestSetting()
  local list = self:GetCurrentList()
  local num = list:GetListItems()
  local needResetSettingIDArray = _SP.BaseType.TArray:new()
  local needResetSettingIndexList = {}
  local resetEntries = {}
  for i = 1, num do
    local entryClassIndex = list:GetEntryClassIndex(i - 1)
    if 1 == entryClassIndex or 3 == entryClassIndex then
      local settingId = self.SettingListIndex2ID[i]
      if self.GameSettingUISystem:GetSettingDisplayState(settingId) == self.GameSettingUISystem.SubModuleConfig.EDisplayState.Editable then
        needResetSettingIDArray:Add(settingId)
        needResetSettingIndexList[#needResetSettingIndexList + 1] = i
        resetEntries[#resetEntries + 1] = {
          id = settingId,
          oldValue = tostring(_SP.GameSettingSystem:GetSettingValue(settingId))
        }
      end
    end
  end
  if needResetSettingIDArray:Length() > 0 then
    _SP.GameSettingSystem:ResetToDefault(needResetSettingIDArray)
    for _, entry in ipairs(resetEntries) do
      local newValue = tostring(_SP.GameSettingSystem:GetSettingValue(entry.id))
      self:TrackSettingMainClick(entry.id, entry.oldValue, newValue)
    end
    for _, settingIndex in ipairs(needResetSettingIndexList) do
      local widget = list:GetEntryWidgetFromItem(settingIndex - 1)
      if widget then
        self:OnListSettingEntryInitialized(0, settingIndex - 1, widget, true)
      end
    end
  end
end

function c_UMG_Setting_Main_StartUp:SetTextureAsset(Texture, WidgetBp)
  if not Texture then
    return
  end
  WidgetBp:SetBrushFromTexture(Texture, true)
  WidgetBp:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_Setting_Main_StartUp:OnBattleClickBind(DelegateID, value)
  local settingId = BattleOptSetID
  local oldValue = tostring(_SP.GameSettingSystem:GetSettingValue(settingId))
  _SP.GameSettingSystem:SetSettingValue(settingId, value)
  self:TrackSettingMainClick(settingId, oldValue, tostring(value))
end

function c_UMG_Setting_Main_StartUp:OnBattleInfoClickBind(DelegateID, value)
  local args = {}
  if 2 == value then
    args.title = _SP.MultiLanguageManager:GetLanguageTransData(1010300234)
    local LanguageTransData = _SP.MultiLanguageManager:GetLanguageTransData(1010000145)
    local SimplifiedModeText = "92.0%"
    local SimplifiedMode = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ClientGlobalConfig, "SimplifiedMode"))
    if SimplifiedMode then
      SimplifiedModeText = string.format("%.1f%%", SimplifiedMode * 100)
    else
      _SP.Logger.LogError("c_UMG_Setting_Main_StartUp:OnBattleInfoClickBind SimplifiedMode is nil")
    end
    args.content = UE.USPFunctionLibrary.FormatText_CPP(LanguageTransData, SimplifiedModeText)
  else
    args.title = _SP.MultiLanguageManager:GetLanguageTransData(1010300234)
    args.content = _SP.MultiLanguageManager:GetLanguageTransData(1010000146)
  end
  args.ConfirmDescId = 1000002001
  args.luaObject = self
  args.confirmCallBack = self.OnBattleInfoConfirm
  local luaObject = self.ViewModel:GetWidgetLuaObject("UMG_Popup_Decision_StartUp")
  if luaObject then
    luaObject:InitData_Base(args)
    self.ViewModel:OpenWidget("UMG_Popup_Decision_StartUp")
  end
end

function c_UMG_Setting_Main_StartUp:OnBattleInfoConfirm()
end

function c_UMG_Setting_Main_StartUp:OnListSettingEntryFinish()
  if not self.IsFirstLoginSet then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, self.firstNavigation, true, true, true, true)
  end
end

function c_UMG_Setting_Main_StartUp:OnListSettingEntryReleased(DelegateID, Index, Widget)
  if not self.List_Setting then
    return
  end
  local SettingIndex = Index + 1
  local entryClassIndex
  if self.CurTabShowRule == _SP.DataManager.DataEnumTypeConfig.ESettingShowRule.Gamepad then
    entryClassIndex = self.WidgetBP.Setting_GamePad.List_Seting_GamePad:GetEntryClassIndex(Index)
  else
    entryClassIndex = self.List_Setting:GetEntryClassIndex(Index)
  end
  if 1 == entryClassIndex then
    local settingId = self.SettingListIndex2ID[SettingIndex]
    if self.JumpBind[settingId] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.JumpBind[settingId])
      self.JumpBind[settingId] = nil
    end
    if self.ComBoxSelectionBind[settingId] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ComBoxSelectionBind[settingId])
      self.ComBoxSelectionBind[settingId] = nil
    end
    if self.ComBoxOpenBind[settingId] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ComBoxOpenBind[settingId])
      self.ComBoxOpenBind[settingId] = nil
    end
    if self.ComboBoxItemGeneratedBind[settingId] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ComboBoxItemGeneratedBind[settingId])
      self.ComboBoxItemGeneratedBind[settingId] = nil
    end
    if self.ComboBoxItemHoverBind[settingId] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ComboBoxItemHoverBind[settingId])
      self.ComboBoxItemHoverBind[settingId] = nil
    end
    if self.ComboBoxItemUnHoverBind[settingId] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ComboBoxItemUnHoverBind[settingId])
      self.ComboBoxItemUnHoverBind[settingId] = nil
    end
    if self.ComboBoxItemClickedBind[settingId] then
      for _, handle in pairs(self.ComboBoxItemClickedBind[settingId]) do
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(handle)
      end
      self.ComboBoxItemClickedBind[settingId] = nil
    end
    self.ComboBoxLastSelectedIndex[settingId] = nil
    if self.AudioBind[settingId] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.AudioBind[settingId])
      self.AudioBind[settingId] = nil
    end
    if self.SliderBind[settingId] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SliderBind[settingId].OnValueChanged)
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SliderBind[settingId].OnMouseCaptureEnd)
      self.SliderBind[settingId] = nil
    end
    if self.TipsBind[settingId] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TipsBind[settingId])
      self.TipsBind[settingId] = nil
    end
    if self.ChangeKeyBind[settingId] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ChangeKeyBind[settingId])
      self.ChangeKeyBind[settingId] = nil
    end
    if self.SettingButtonBind[settingId] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SettingButtonBind[settingId].OnHovered)
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SettingButtonBind[settingId].OnUnhovered)
      self.SettingButtonBind[settingId] = nil
    end
    if self.UnEnableButtonBind[settingId] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UnEnableButtonBind[settingId])
      self.UnEnableButtonBind[settingId] = nil
    end
  end
end

function c_UMG_Setting_Main_StartUp:OnSettingHovered(settingId, widget, bHovered)
  local CurrentInputDevice = _SP.GameSettingSystem:GetCurrentInputDevice()
  if 1 ~= CurrentInputDevice then
    return
  end
  if bHovered then
    widget.UMG_Hover:WBPSetActive(true)
  elseif 0 == self.ChangeKeySettingIndex then
    widget.UMG_Hover:WBPSetActive(false)
  end
end

function c_UMG_Setting_Main_StartUp:OnSettingJumpClicked(settingId)
  if self.GameSettingUISystem:CheckIsSettingConfigById(settingId) and self.GameSettingUISystem:GetSettingDisplayState(settingId) ~= self.GameSettingUISystem.SubModuleConfig.EDisplayState.Editable then
    self:ShowUnenableToast()
    return
  end
  local settingInfo = self.GameSettingUISystem:GetSettingById(settingId, self.CurTabType)
  if not settingInfo then
    return
  end
  self:TrackSettingMainClick(settingId)
  local jumpTo = settingInfo.Jump
  local jumpParam = settingInfo.JumpParam
  if jumpTo == _SP.DataManager.DataEnumTypeConfig.EJumpSystem.SettingSystem then
    local jumpParam = math.floor(tonumber(jumpParam))
    local jumpWidgetName = self.ParentSubModule.SubModuleConfig.JumpList[jumpParam]
    self.ViewModel:OpenWidget(jumpWidgetName)
  elseif jumpTo == _SP.DataManager.DataEnumTypeConfig.EJumpSystem.URL then
    self:JumpToURL(settingInfo)
  elseif jumpTo == _SP.DataManager.DataEnumTypeConfig.EJumpSystem.SDK_Community then
    self:ShowCommunity()
  elseif jumpTo == _SP.DataManager.DataEnumTypeConfig.EJumpSystem.SDK_DevicePermission then
    UE.USPGameLuaFunctionLibrary.OpenSettingAuthorization()
  end
end

function c_UMG_Setting_Main_StartUp:JumpToURL(settingInfo)
  local jumpParam
  if _SP.CPPUtil.IsCNRegion() then
    jumpParam = settingInfo.JumpParam
  else
    local Type2JumpParam = {
      [_SP.DataManager.DataEnumTypeConfig.LanguageTypeEnum.c_zh] = "CNJumpParam",
      [_SP.DataManager.DataEnumTypeConfig.LanguageTypeEnum.c_zhtw] = "TWJumpParam",
      [_SP.DataManager.DataEnumTypeConfig.LanguageTypeEnum.c_en] = "ENJumpParam",
      [_SP.DataManager.DataEnumTypeConfig.LanguageTypeEnum.c_ja] = "JPJumpParam",
      [_SP.DataManager.DataEnumTypeConfig.LanguageTypeEnum.c_ko] = "KRJumpParam",
      [_SP.DataManager.DataEnumTypeConfig.LanguageTypeEnum.c_fr] = "FRJumpParam",
      [_SP.DataManager.DataEnumTypeConfig.LanguageTypeEnum.c_de] = "DEJumpParam",
      [_SP.DataManager.DataEnumTypeConfig.LanguageTypeEnum.c_ru] = "RUJumpParam",
      [_SP.DataManager.DataEnumTypeConfig.LanguageTypeEnum.c_th] = "THJumpParam",
      [_SP.DataManager.DataEnumTypeConfig.LanguageTypeEnum.c_es] = "ESJumpParam",
      [_SP.DataManager.DataEnumTypeConfig.LanguageTypeEnum.c_pt] = "PTJumpParam",
      [_SP.DataManager.DataEnumTypeConfig.LanguageTypeEnum.c_id] = "IDJumpParam"
    }
    local language = _SP.GameSettingSystem:GetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingID.TextLanguage)
    jumpParam = settingInfo[Type2JumpParam[language]]
  end
  if jumpParam then
    UE.USPUIFunctionLibrary.LaunchURLByHeSDK(jumpParam)
  end
end

function c_UMG_Setting_Main_StartUp:ShowCommunity()
  if _SP.HESDKExt == nil then
    return
  end
  local poorNetworkTips = _SP.MultiLanguageManager:GetLanguageTransData(1010300320) or ""
  local sureTips = _SP.MultiLanguageManager:GetLanguageTransData(1010300321) or ""
  local loadFailedTips = _SP.MultiLanguageManager:GetLanguageTransData(1010300322) or ""
  _SP.HESDKExt:ShowCommunity(poorNetworkTips, sureTips, loadFailedTips)
  _SP.Logger.Log("c_UMG_Setting_Main_StartUp:ShowCommunity !")
end

function c_UMG_Setting_Main_StartUp:OnQuestionClicked(tipsTransId, settingId)
  self:HiddenComboBox()
  if tipsTransId then
    local args = {}
    args.title = _SP.MultiLanguageManager:GetLanguageTransData(1019900004)
    if settingId == BattleOptSetID then
      local LanguageTransData = _SP.MultiLanguageManager:GetLanguageTransData(tipsTransId)
      local SimplifiedModeText = "92.0%"
      local SimplifiedMode = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ClientGlobalConfig, "SimplifiedMode"))
      if SimplifiedMode then
        SimplifiedModeText = string.format("%.1f%%", SimplifiedMode * 100)
      else
        _SP.Logger.LogError("c_UMG_Setting_Main_StartUp:OnQuestionClicked SimplifiedMode is nil")
      end
      args.content = _SP.RichTextUtil.TryRichTextConversation(UE.USPFunctionLibrary.FormatText_CPP(LanguageTransData, SimplifiedModeText))
    else
      args.content = _SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(tipsTransId))
    end
    args.isNotShowClose = true
    local popUpSubModule = self:GetOtherSubModule("Popup")
    if not popUpSubModule then
      return
    end
    local popSystem = popUpSubModule:GetSubModuleSystem("PopupSystem")
    if not popSystem then
      return
    end
    popSystem:OnOpenDialog(args)
  end
end

function c_UMG_Setting_Main_StartUp:HiddenComboBox()
  local CurrentInputDevice = _SP.GameSettingSystem:GetCurrentInputDevice()
  if 2 ~= CurrentInputDevice then
    return
  end
  local index = self.SettingIDToIndex[self.ComboBoxSettingID]
  if index then
    local list = self:GetCurrentList()
    local widget = list:GetEntryWidgetFromItem(index - 1)
    if widget then
      widget.ComboBox_Settings:SetIsOpen(false)
    end
  end
end

function c_UMG_Setting_Main_StartUp:OnComboBoxSelectionChanged(DelegateId, SelectedItem, Widget, SettingIndex, IsInitialization)
  local settingId = self.SettingListIndex2ID[SettingIndex]
  local settingInfo = self.GameSettingUISystem:GetSettingById(settingId, self.CurTabType)
  if not settingInfo then
    return
  end
  local selectIndex = Widget.ComboBox_Settings:GetSelectedIndex() + 1
  if 0 == selectIndex then
    return
  end
  if self.IsFirstLoginSet and settingId == GraphicOptSetID then
    if GraphicOptUIIndex2RealIndex[selectIndex] then
      selectIndex = GraphicOptUIIndex2RealIndex[selectIndex]
    else
      selectIndex = 1
      _SP.Logger.LogWarn("c_UMG_Setting_Main_StartUp:OnComboBoxSelectionChanged selectIndex is valid! selectIndex : %s", tostring(selectIndex))
    end
  end
  local optionInfo = _SP.GameSettingSystem:GetSettingOption(settingId)
  if not optionInfo then
    return
  end
  local index = 0
  local value = 1
  for i = 1, #optionInfo.Option do
    if 1 == optionInfo.Option[i] then
      index = index + 1
      if selectIndex == index then
        value = i
        break
      end
    end
  end
  if self.CurTabShowRule == _SP.DataManager.DataEnumTypeConfig.ESettingShowRule.Gamepad then
    self:UpdateGamePadText(selectIndex)
  end
  local Item = Widget.ComboBox_Settings:GetComboButtonWidget()
  SelectedItem = _SP.RichTextUtil.TryRichTextConversation(SelectedItem)
  Item.SPTextBlock_Option:SetText(SelectedItem)
  Item.UMG_CheckBox:SetVisibility(UE.ESlateVisibility.Collapsed)
  if _SP.GameSettingSystem:IsSameAsCurrent(settingId, value) then
    if not IsInitialization then
      self:TrackSettingMainClick(settingId)
      if self.ComboBoxSelectionReported then
        self.ComboBoxSelectionReported[settingId] = true
      end
    end
    return
  end
  local oldValue = tostring(_SP.GameSettingSystem:GetSettingValue(settingId))
  _SP.GameSettingSystem:SetSettingValue(settingId, value)
  if not IsInitialization then
    self:TrackSettingMainClick(settingId, oldValue, tostring(value))
    if self.ComboBoxSelectionReported then
      self.ComboBoxSelectionReported[settingId] = true
    end
  end
end

function c_UMG_Setting_Main_StartUp:OnComboBoxOpened(DelegateId, bOpen, Widget, settingId)
  if settingId then
    self.ComboBoxLastSelectedIndex[settingId] = Widget.ComboBox_Settings:GetSelectedIndex()
    self.ComboBoxOpenedState = self.ComboBoxOpenedState or {}
    self.ComboBoxSelectionReported = self.ComboBoxSelectionReported or {}
    local bWasOpen = self.ComboBoxOpenedState[settingId] == true
    self.ComboBoxOpenedState[settingId] = bOpen
    if bOpen and not bWasOpen then
      self.ComboBoxSelectionReported[settingId] = false
      self:TrackSettingMainClick(settingId, nil, nil, true)
    elseif not bOpen and bWasOpen and not self.ComboBoxSelectionReported[settingId] then
      self:TrackSettingMainClick(settingId)
    end
    self.ComboBoxSettingID = bOpen and settingId or nil
  end
  _SP.Logger.LogFormat("c_UMG_Setting_Main_StartUp:OnComboBoxOpened bIsOpen : %s", tostring(bOpen))
end

function c_UMG_Setting_Main_StartUp:OnComboBoxItemGenerated(DelegateId, index, Item, Widget, settingId)
  Item.Image_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
  local selectIndex = Widget.ComboBox_Settings:GetSelectedIndex()
  Item.Image_Selected:SetVisibility(selectIndex == index and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  Item.UMG_CheckBox:WBPSetActive(selectIndex == index and true or false)
  local option = Widget.ComboBox_Settings:GetOptionAtIndex(index)
  Item.SPTextBlock_Option:SetText(option)
  if settingId and Item.Button_Select then
    self.ComboBoxItemClickedBind[settingId] = self.ComboBoxItemClickedBind[settingId] or {}
    if self.ComboBoxItemClickedBind[settingId][index] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ComboBoxItemClickedBind[settingId][index])
    end
    self.ComboBoxItemClickedBind[settingId][index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Item.Button_Select.OnClicked, self, self.OnComboBoxItemClicked, settingId, index)
  end
end

function c_UMG_Setting_Main_StartUp:OnComboBoxItemClicked(settingId, index)
  local lastIndex = self.ComboBoxLastSelectedIndex[settingId]
  if nil ~= lastIndex and lastIndex == index then
    self:TrackSettingMainClick(settingId)
  end
end

function c_UMG_Setting_Main_StartUp:OnComboBoxItemHovered(DelegateId, index, Item, Widget)
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    Item.UMG_Common_Focus:WBPSetFocusState(true)
  else
    Item.UMG_Common_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  Item.Image_Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_Setting_Main_StartUp:OnComboBoxItemUnHovered(DelegateId, index, Item, Widget)
  Item.Image_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    Item.UMG_Common_Focus:WBPSetFocusState(false)
  else
    Item.UMG_Common_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Setting_Main_StartUp:OnAudioStateChanged(SettingIndex)
  local settingId = self.SettingListIndex2ID[SettingIndex]
  local settingInfo = self.GameSettingUISystem:GetSettingById(settingId, self.CurTabType)
  if not settingInfo then
    return
  end
  local list = self:GetCurrentList()
  local widget = list:GetEntryWidgetFromItem(SettingIndex - 1)
  if not widget then
    return
  end
  widget.Check_Disclaimer:ForceLayoutPrepass()
  local oldValue = tostring(_SP.GameSettingSystem:GetSettingValue(settingId))
  local newValue
  if not widget.Check_Disclaimer:IsChecked() then
    self.LastSliderValue[settingId] = _SP.GameSettingSystem:GetSettingValue(settingId)
    widget.Slider_Settings:SetValueWithoutNotifyChange(0)
    _SP.GameSettingSystem:SetSettingValue(settingId, 0)
    self:OnSliderValueChanged(SettingIndex)
    newValue = "0"
  else
    local value
    if not self.LastSliderValue[settingId] then
      local optionInfo = _SP.GameSettingSystem:GetSettingOption(settingId)
      if not optionInfo then
        return
      end
      value = optionInfo.Default
    else
      value = self.LastSliderValue[settingId]
    end
    widget.Slider_Settings:SetValueWithoutNotifyChange(value)
    _SP.GameSettingSystem:SetSettingValue(settingId, value)
    self:OnSliderValueChanged(SettingIndex)
    newValue = tostring(value)
  end
  self:TrackSettingMainClick(settingId, oldValue, newValue)
end

function c_UMG_Setting_Main_StartUp:OnSliderValueChanged(SettingIndex)
  local settingId = self.SettingListIndex2ID[SettingIndex]
  local settingInfo = self.GameSettingUISystem:GetSettingById(settingId, self.CurTabType)
  if not settingInfo then
    return
  end
  local list = self:GetCurrentList()
  local widget = list:GetEntryWidgetFromItem(SettingIndex - 1)
  if not widget then
    return
  end
  local OldSettingValue = tonumber(widget.Txt_Sound_Num:GetText())
  local Progress = widget.Slider_Settings:GetNormalizedValue()
  widget.Progress_Settings:SetPercent(Progress)
  local step = settingInfo.FloatStep
  local num = 0
  if type(step) == "string" then
    local match = string.match(step, "%.(%d+)")
    num = match and #match or 0
    local stepValue = tonumber(step)
    if 0 ~= num and stepValue and 0 == stepValue * num * 10 % (num * 10) then
      num = 0
    end
  end
  local value = widget.Slider_Settings:GetValue()
  if 0 == num then
    value = math.floor(value)
  else
    value = math.floor(value * num * 10) / (num * 10)
  end
  widget.Txt_Sound_Num:SetText(value)
  if self.CurTabShowRule == _SP.DataManager.DataEnumTypeConfig.ESettingShowRule.Voice then
    if 0 == value and widget.Check_Disclaimer:IsChecked() then
      widget.Check_Disclaimer:SetIsChecked(false)
      widget.Check_Disclaimer:ForceLayoutPrepass()
    elseif 0 ~= value and not widget.Check_Disclaimer:IsChecked() then
      widget.Check_Disclaimer:SetIsChecked(true)
      widget.Check_Disclaimer:ForceLayoutPrepass()
    end
  end
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    self:OnSliderCaptureEnd(SettingIndex)
  end
end

function c_UMG_Setting_Main_StartUp:OnSliderCaptureEnd(SettingIndex)
  local settingId = self.SettingListIndex2ID[SettingIndex]
  local settingInfo = self.GameSettingUISystem:GetSettingById(settingId, self.CurTabType)
  if not settingInfo then
    return
  end
  local list = self:GetCurrentList()
  local widget = list:GetEntryWidgetFromItem(SettingIndex - 1)
  if not widget then
    return
  end
  local value = widget.Slider_Settings:GetValue()
  if _SP.GameSettingSystem:IsSameAsCurrent(settingId, value) then
    self:TrackSettingMainClick(settingId)
    return
  end
  local oldValue = tostring(_SP.GameSettingSystem:GetSettingValue(settingId))
  _SP.GameSettingSystem:SetSettingValue(settingId, value)
  self:TrackSettingMainClick(settingId, oldValue, tostring(value))
end

function c_UMG_Setting_Main_StartUp:OnChangeKey(SettingIndex)
  local settingId = self.SettingListIndex2ID[SettingIndex]
  if self.GameSettingUISystem:GetSettingDisplayState(settingId) ~= self.GameSettingUISystem.SubModuleConfig.EDisplayState.Editable then
    self:ShowUnenableToast()
    return
  end
  self:SetKeyDownActive(true)
  local settingInfo = self.GameSettingUISystem:GetSettingById(settingId, self.CurTabType)
  if not settingInfo then
    return
  end
  local list = self:GetCurrentList()
  local widget = list:GetEntryWidgetFromItem(SettingIndex - 1)
  if not widget then
    return
  end
  widget.Switcher_ChangeKey:SetActiveWidgetIndex(1)
  widget.UMG_Hover:WBPSetActive(true)
  self.WidgetBinding.Btn_Blank_Visibility = UE.ESlateVisibility.Visible
  self.ChangeKeySettingIndex = SettingIndex
  self:EnterFocus()
  if self.InputKeyHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.InputKeyHandle)
  end
  self.InputKeyHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.OnInputKeyDown, self, self.OnInputKeyDown)
  local args = {
    WidgetBP = widget,
    AnimationName = "Common_Loop",
    bIsReusable = true,
    LuaObject = self,
    Callback = function()
    end,
    CallbackParams = {},
    AnimationParams = {NumLoopsToPlay = 0}
  }
  self:PlayUserWidgetAnimation(args)
end

function c_UMG_Setting_Main_StartUp:EnterFocus()
  self.WidgetBP:SetFocus()
end

function c_UMG_Setting_Main_StartUp:SetKeyDownActive(bActive)
  self.WidgetBP.bKeyDownActive = bActive
end

function c_UMG_Setting_Main_StartUp:OnInputKeyDown()
  if self.GameSettingUISystem:GetConflictStatus() then
    return
  end
  if self.CurTabShowRule == _SP.DataManager.DataEnumTypeConfig.ESettingShowRule.Keyboard and UE.UKismetInputLibrary.Key_IsGamepadKey(self.WidgetBP.ChangeKey) or self.CurTabShowRule == _SP.DataManager.DataEnumTypeConfig.ESettingShowRule.Gamepad and UE.UKismetInputLibrary.Key_IsKeyboardKey(self.WidgetBP.ChangeKey) then
    return
  end
  local changeKey = self.WidgetBP.ChangeKey.KeyName
  _SP.Logger.LogFormat("c_UMG_Setting_Main_StartUp:OnInputKeyDown cur input key is %s", changeKey)
  if "Escape" == changeKey then
    self:OnChangeKeyFinished()
    return
  end
  local settingId = self.SettingListIndex2ID[self.ChangeKeySettingIndex]
  local optionInfo = _SP.GameSettingSystem:GetSettingOption(settingId)
  if not optionInfo then
    return
  end
  local option = optionInfo.Option
  local blackOption = optionInfo.OptionBlacklist
  local bChangeValid = false
  local bInOption = false
  local bInBlackOption = false
  if option then
    for i = 1, #option do
      if changeKey == option[i] then
        bInOption = true
        break
      end
    end
  else
    bInOption = true
  end
  if blackOption then
    for i = 1, #blackOption do
      if changeKey == blackOption[i] then
        bInBlackOption = true
        break
      end
    end
  else
    bInBlackOption = false
  end
  bChangeValid = bInOption and not bInBlackOption
  if not bChangeValid then
    local popUpSubModule = self:GetOtherSubModule("Popup")
    if not popUpSubModule then
      return
    end
    local popSystem = popUpSubModule:GetSubModuleSystem("PopupSystem")
    if not popSystem then
      return
    end
    popSystem:ShowToastWidgetByID(1010300177)
    return
  end
  local keyQueryModule = self:GetOtherSubModule("GameSettingSubModule")
  if keyQueryModule then
    local conflictSettingId = keyQueryModule:QueryKeyMappingConflict(changeKey, settingId)
    if 0 ~= conflictSettingId and conflictSettingId ~= settingId then
      self:TrackSettingMainClick(settingId)
      self.GameSettingUISystem:SetConflictStatus(true)
      local UMG_Setting_Change_Key = self.ViewModel:GetWidgetLuaObject("UMG_Setting_Change_Key")
      UMG_Setting_Change_Key:SetConflictInfo(settingId, conflictSettingId)
      self:SetKeyDownActive(false)
      self.ViewModel:OpenWidget("UMG_Setting_Change_Key")
      return
    end
  end
  _SP.GameSettingSystem:SetSettingValue(settingId, changeKey)
  self:OnChangeKeySucceed(changeKey)
end

function c_UMG_Setting_Main_StartUp:OnListLoadIcon(Texture, ListWidget, Index, WidgetName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  ImgWidget[WidgetName]:SetBrushFromTexture(Texture)
end

function c_UMG_Setting_Main_StartUp:OnCheckBoxImageLoad(DelegateID, Object, settingId, bChecked)
  local settingIndex = self:GetSettingIndexBySettingId(settingId)
  if not settingIndex then
    return
  end
  local list = self:GetCurrentList()
  local widget = list:GetEntryWidgetFromItem(settingIndex - 1)
  if not widget then
    return
  end
  local style = widget.Check_Disclaimer.WidgetStyle
  if bChecked then
    UE.UWidgetBlueprintLibrary.SetBrushResourceToTexture(style.CheckedImage, Object)
    UE.UWidgetBlueprintLibrary.SetBrushResourceToTexture(style.CheckedHoveredImage, Object)
    UE.UWidgetBlueprintLibrary.SetBrushResourceToTexture(style.CheckedPressedImage, Object)
  else
    UE.UWidgetBlueprintLibrary.SetBrushResourceToTexture(style.UncheckedImage, Object)
    UE.UWidgetBlueprintLibrary.SetBrushResourceToTexture(style.UncheckedHoveredImage, Object)
    UE.UWidgetBlueprintLibrary.SetBrushResourceToTexture(style.UncheckedPressedImage, Object)
  end
  widget.Check_Disclaimer.WidgetStyle = style
end

function c_UMG_Setting_Main_StartUp:UpdateGamePadText(schemeId)
  local schemeInfo = self.GameSettingUISystem:GetSchemeById(schemeId)
  if not schemeInfo then
    return
  end
  self.WidgetBinding.Setting_GamePad_Switcher_Input_ActiveWidgetIndex = 0
  local GamePad = "Xbox"
  local num = 15
  for i = 1, num do
    local key = self.ParentSubModule.SubModuleConfig.GamepadKey[i]
    local posInfo = schemeInfo[key]
    for j = 1, 2 do
      local curkey = "Setting_GamePad_" .. GamePad .. "_Title_" .. i .. "_Txt_Title_" .. j .. "_Text"
      if posInfo[j] then
        self:SetWidgetLuaBindingLocalizedText(curkey, posInfo[j])
      else
        self:SetWidgetLuaBindingValue(curkey, "")
      end
    end
  end
end

function c_UMG_Setting_Main_StartUp:OnChangeKeySucceed(changeKey, conflictSettingId, conflictChangeKey)
  local settingId = self.SettingListIndex2ID[self.ChangeKeySettingIndex]
  local oldValue = tostring(_SP.GameSettingSystem:GetSettingValue(settingId) or "")
  local list = self:GetCurrentList()
  local widget = list:GetEntryWidgetFromItem(self.ChangeKeySettingIndex - 1)
  if not widget then
    return
  end
  local richTextValue = self.GameSettingUISystem:GetRichTextByFkey(changeKey)
  widget.Txt_Key:SetText(richTextValue)
  self:TrackSettingMainClick(settingId, oldValue, tostring(changeKey))
  if conflictSettingId then
    local conflictSettingIndex = self:GetSettingIndexBySettingId(conflictSettingId)
    if conflictSettingIndex then
      local conflictWidget = list:GetEntryWidgetFromItem(conflictSettingIndex - 1)
      if conflictWidget then
        local conflictrichTextValue = self.GameSettingUISystem:GetRichTextByFkey(conflictChangeKey)
        conflictWidget.Txt_Key:SetText(conflictrichTextValue)
      end
    end
  end
  self:OnChangeKeyFinished()
end

function c_UMG_Setting_Main_StartUp:OnChangeKeyFinished()
  if self.InputKeyHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.InputKeyHandle)
    self.InputKeyHandle = nil
  end
  self:SetKeyDownActive(false)
  self.WidgetBinding.Btn_Blank_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  local widget
  if self.CurTabShowRule == _SP.DataManager.DataEnumTypeConfig.ESettingShowRule.Gamepad then
    widget = self.WidgetBP.Setting_GamePad.List_Seting_GamePad:GetEntryWidgetFromItem(self.ChangeKeySettingIndex - 1)
  else
    widget = self.List_Setting:GetEntryWidgetFromItem(self.ChangeKeySettingIndex - 1)
  end
  if not widget then
    return
  end
  widget.Switcher_ChangeKey:SetActiveWidgetIndex(0)
  widget.UMG_Hover:WBPSetActive(false)
  self.ChangeKeySettingIndex = 0
  self:StopUserWidgetAnimation(widget, "Common_Loop")
end

function c_UMG_Setting_Main_StartUp:UpdateSettingListByOptionChange(changeSettingList)
  for i = 1, #changeSettingList do
    for j = 1, #self.SettingListIndex2ID do
      if self.SettingListIndex2ID[j] == changeSettingList[i] then
        local index = j
        local widget
        if self.CurTabShowRule == _SP.DataManager.DataEnumTypeConfig.ESettingShowRule.Gamepad then
          widget = self.WidgetBP.Setting_GamePad.List_Seting_GamePad:GetEntryWidgetFromItem(index - 1)
        else
          widget = self.List_Setting:GetEntryWidgetFromItem(index - 1)
        end
        if widget then
          self:OnListSettingEntryInitialized(0, index - 1, widget, true)
        end
      end
    end
  end
end

function c_UMG_Setting_Main_StartUp:OnLanguageChanged()
  self:UpdateTitleTrans()
  local listUI = self:GetCurrentList()
  for i = 1, #self.SettingListIndex2ID do
    local entryClassIndex = listUI:GetEntryClassIndex(i - 1)
    if 0 == entryClassIndex then
      local groupId = self.SettingListIndex2ID[i]
      local groupInfo = self.GameSettingUISystem:GetSettingGroupById(groupId)
      if groupInfo then
        local groupTitle = _SP.MultiLanguageManager:GetLanguageTransData(groupInfo.TransIndex)
        local widget = listUI:GetEntryWidgetFromItem(i - 1)
        widget.Txt_Title:SetText(groupTitle)
      end
    elseif 1 == entryClassIndex or 2 == entryClassIndex or 3 == entryClassIndex then
      local widget = listUI:GetEntryWidgetFromItem(i - 1)
      if widget then
        self:OnListSettingEntryInitialized(0, i - 1, widget, true)
      end
    end
  end
end

function c_UMG_Setting_Main_StartUp:OnEquipmentLoadChanged(EquipmentLoad, LoadColor)
  if not ShowEquipmentLoad then
    return
  end
  if not self.TabIndex2SettingTabID or 1 ~= self.TabIndex2SettingTabID[self.CurTabIndex] then
    return
  end
  local loadWidget = self.WidgetBP.UMG_Setting_EquipmentLoad
  self:UpdateEquipmentLoadSlot(loadWidget, EquipmentLoad, LoadColor)
end

function c_UMG_Setting_Main_StartUp:UpdateEquipmentLoadSlot(loadWidget, EquipmentLoad, LoadColor)
  if not loadWidget then
    return
  end
  if not ShowEquipmentLoad then
    loadWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  if nil == EquipmentLoad or nil == LoadColor then
    loadWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  if loadWidget.Pro_Load and loadWidget.Pro_Load.SetCurPercent then
    loadWidget.Pro_Load:SetPercent(EquipmentLoad / 100)
  end
  if loadWidget.SetEquipmentLoad then
    loadWidget:SetEquipmentLoad(LoadColor)
  end
  local loadTransID = GraphicLoadState2TransID[LoadColor]
  if loadTransID then
    loadWidget.Txt_Title_Load:SetText(_SP.MultiLanguageManager:GetLanguageTransData(loadTransID))
  end
end

function c_UMG_Setting_Main_StartUp:GetSettingIndexBySettingId(settingId)
  return self.SettingIDToIndex[settingId]
end

function c_UMG_Setting_Main_StartUp:GetCurrentList()
  local list
  if self.CurTabShowRule == _SP.DataManager.DataEnumTypeConfig.ESettingShowRule.Gamepad then
    list = self.WidgetBP.Setting_GamePad.List_Seting_GamePad
  else
    list = self.List_Setting
  end
  return list
end

function c_UMG_Setting_Main_StartUp:ClearData()
  self.SettingIDsByGroup = nil
  self:ClearSettingBind()
  self:ClearListBind()
  if self.SystemIconLoadDelegateId then
    _SP.LoadManager:ReleaseLoadHandle(self.SystemIconLoadDelegateId)
  end
  self.SystemIconLoadDelegateId = nil
  if self.SystemTextIconLoadDelegateId then
    _SP.LoadManager:ReleaseLoadHandle(self.SystemTextIconLoadDelegateId)
  end
  self.SystemTextIconLoadDelegateId = nil
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
  end
  self.OnDeviceChangedHandle = nil
  if self.OnLanguageChangedHandle then
    _SP.MultiLanguageManager:UnRegisterLanguageChangedDelegate(self.OnLanguageChangedHandle)
  end
  self.OnLanguageChangedHandle = nil
  if self.OnEquipmentLoadChangedHandle then
    _SP.GraphicsSettingSystem:UnRegisterEquipmentLoadChangedDelegate(self.OnEquipmentLoadChangedHandle)
  end
  self.OnEquipmentLoadChangedHandle = nil
  if self.LeftBattleClickBind then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.LeftBattleClickBind)
    self.LeftBattleClickBind = nil
  end
  if self.RightBattleClickBind then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RightBattleClickBind)
    self.RightBattleClickBind = nil
  end
  if self.LeftBattleInfoClickBind then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.LeftBattleInfoClickBind)
    self.LeftBattleInfoClickBind = nil
  end
  if self.RightBattleInfoClickBind then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RightBattleInfoClickBind)
    self.RightBattleInfoClickBind = nil
  end
end

function c_UMG_Setting_Main_StartUp:ClearSettingBind()
  for key, value in pairs(self.JumpBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value)
  end
  self.JumpBind = {}
  for key, value in pairs(self.ComBoxSelectionBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value)
  end
  self.ComBoxSelectionBind = {}
  for key, value in pairs(self.ComBoxOpenBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value)
  end
  self.ComBoxOpenBind = {}
  for key, value in pairs(self.ComboBoxItemGeneratedBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value)
  end
  self.ComboBoxItemGeneratedBind = {}
  for key, value in pairs(self.ComboBoxItemHoverBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value)
  end
  self.ComboBoxItemHoverBind = {}
  for key, value in pairs(self.ComboBoxItemUnHoverBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value)
  end
  self.ComboBoxItemUnHoverBind = {}
  for _, perItem in pairs(self.ComboBoxItemClickedBind) do
    for _, handle in pairs(perItem) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(handle)
    end
  end
  self.ComboBoxItemClickedBind = {}
  self.ComboBoxLastSelectedIndex = {}
  for key, value in pairs(self.AudioBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value)
  end
  self.AudioBind = {}
  for key, value in pairs(self.SliderBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value.OnValueChanged)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value.OnMouseCaptureEnd)
  end
  self.SliderBind = {}
  for key, value in pairs(self.TipsBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value)
  end
  self.TipsBind = {}
  for key, value in pairs(self.ChangeKeyBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value)
  end
  self.ChangeKeyBind = {}
  for key, value in pairs(self.SettingButtonBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value.OnHovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value.OnUnhovered)
  end
  self.SettingButtonBind = {}
  if self.InputKeyHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.InputKeyHandle)
  end
  self.InputKeyHandle = nil
  for key, value in pairs(self.UnEnableButtonBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value)
  end
  self.UnEnableButtonBind = {}
end

function c_UMG_Setting_Main_StartUp:ClearListBind()
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CustomViewListSettingHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CustomViewListSettingReleasedHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CustomViewListSettingFinishHandle)
  if self.CustomViewGamePadListHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CustomViewGamePadListHandle)
    self.CustomViewGamePadListHandle = nil
  end
  if self.CustomViewGamePadSettingReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CustomViewGamePadSettingReleasedHandle)
    self.CustomViewGamePadSettingReleasedHandle = nil
  end
end

function c_UMG_Setting_Main_StartUp:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  local bHandled = false
  if bIsTrigger then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LB then
      self:ChangeTab(false)
      bHandled = true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RB then
      self:ChangeTab(true)
      bHandled = true
    end
  end
  return bHandled
end

function c_UMG_Setting_Main_StartUp:ChangeTab(isAdd)
  local newIndex = self.CurTabIndex
  if isAdd then
    newIndex = newIndex + 1
    if newIndex > #self.TabIndex2SettingTabID then
      newIndex = 1
    end
  else
    newIndex = newIndex - 1
    if newIndex < 1 then
      newIndex = #self.TabIndex2SettingTabID
    end
  end
  self:OnTabClicked(newIndex, true)
end

function c_UMG_Setting_Main_StartUp:ShowUnenableToast()
  local popUpSubModule = self:GetOtherSubModule("Popup")
  if not popUpSubModule then
    return
  end
  local popSystem = popUpSubModule:GetSubModuleSystem("PopupSystem")
  if not popSystem then
    return
  end
  local CurrentPanelMode = self.GameSettingUISystem:GetCurrentPanelMode()
  if CurrentPanelMode == _SP.DataManager.DataEnumTypeConfig.ESettingPanelMode.Battle then
    popSystem:ShowToastWidgetByID(1010300308)
  else
    popSystem:ShowToastWidgetByID(1010300262)
  end
end

function c_UMG_Setting_Main_StartUp:SettingListDelayShow(index)
  if self.CurTabShowRule == _SP.DataManager.DataEnumTypeConfig.ESettingShowRule.Gamepad then
    local curWidget = self.WidgetBP.Setting_GamePad.List_Seting_GamePad:GetEntryWidgetFromItem(index - 1)
    if curWidget then
      curWidget:SetRenderOpacity(1)
      curWidget:PlayAnimation(curWidget.List_In)
    end
  else
    local curWidget = self.List_Setting:GetEntryWidgetFromItem(index - 1)
    if curWidget then
      curWidget:SetRenderOpacity(1)
      curWidget:PlayAnimation(curWidget.List_In)
    end
  end
end

function c_UMG_Setting_Main_StartUp:TrackSettingMainClick(settingId, progressBefore, progress, skipType)
  local settingInfo = self.GameSettingUISystem:GetSettingById(settingId, self.CurTabType)
  if not settingInfo then
    return
  end
  local ESettingType = _SP.DataManager.DataEnumTypeConfig.ESettingType
  local SMC = self.ParentSubModule.SubModuleConfig
  local E_FT = SMC.ETrackFunctionType
  local E_BN = SMC.ETrackButtonName_SettingMain
  local E_MT = SMC.ETrackModifiedType
  local function_type
  if settingInfo.Jump then
    function_type = E_FT.JumpButton
  elseif settingInfo.Type == ESettingType.Discrete then
    function_type = E_FT.Dropdown
  elseif settingInfo.Type == ESettingType.Float then
    function_type = 1 == settingInfo.FloatButtonIcon and E_FT.ToggleSlider or E_FT.Slider
  elseif settingInfo.Type == ESettingType.InputKey then
    function_type = E_FT.KeyBinding
  else
    function_type = ""
  end
  local params = {
    button_name = E_BN.FunctionClick,
    function_id = tostring(settingId),
    function_type = function_type,
    subtitle_id = tostring(self.SettingIdToGroupId[settingId] or "")
  }
  if not skipType then
    params.type = E_MT.NotModified
    if nil ~= progressBefore then
      params.progress_before = progressBefore
      params.type = E_MT.Modified
    end
    if nil ~= progress then
      params.progress = progress
    end
  end
  self.GameSettingUISystem:TrackDataReport_GameSettingUI_SettingMain(params)
end

function c_UMG_Setting_Main_StartUp:GetDownloadDesc(bytesTotal)
  if nil == bytesTotal then
    return ""
  end
  local mbDescFmt = "(%sMB)"
  local gbDescFmt = "(%sGB)"
  local totalDesc = string.format(gbDescFmt, self:ByteToGB(bytesTotal))
  if bytesTotal < 1048576000 then
    totalDesc = string.format(mbDescFmt, self:ByteToMB(bytesTotal))
  end
  return totalDesc
end

function c_UMG_Setting_Main_StartUp:ByteToKB(byte)
  return string.format("%.2f", byte / 1000)
end

function c_UMG_Setting_Main_StartUp:ByteToMB(byte)
  return string.format("%.2f", byte / 1000 / 1024)
end

function c_UMG_Setting_Main_StartUp:ByteToGB(byte)
  return string.format("%.2f", byte / 1000 / 1024 / 1024)
end

function c_UMG_Setting_Main_StartUp:Disable_Btn_Reset(BDisable)
  self.WidgetBinding.Btn_Reset_Btn_ClickArea_Visibility = BDisable and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.Visible
  self.WidgetBinding.Btn_Reset_Size_Btn_RenderOpacity = BDisable and 0.4 or 1
  if BDisable then
  end
  self.WidgetBinding.Btn_Reset_Btn_ClickArea_bIsEnabled = true
end

return c_UMG_Setting_Main_StartUp
