local c_UMG_LevelReward_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_LevelReward_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Experience_Txt_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Experience_Progress_Experience_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Experience_Txt_Experience_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Breakthrough_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Receive_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Breakthrough_Switcher_Breakthrough_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Switcher_Role_Light_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Switcher_Role_Drak_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Breakthrough_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Receive_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Experience_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Breakthrough_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Receive_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Switcher_Tips_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Receive_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Receive_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Txt_NotReached_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Breakthrough_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.bLevelRedDotBindingActive = false
  self._LevelRedDotHandleTbl = {}
  self._RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.LogTag = "[UMG_LevelReward_Main]"
  self._navigationContextId = 0
  self._IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self._PopupModule = self:GetOtherSubModule("Popup")
  self._UISystem = self.ParentSubModule:GetSubModuleSystem("LevelRewardUI")
  if not self._UISystem then
    _SP.Logger.LogError(self.LogTag .. " OnInitialize UISystem is nil")
    return
  end
  self._LevelRewardModule = self:GetOtherSubModule("LevelReward")
  if not self._LevelRewardModule then
    _SP.Logger.LogError(self.LogTag .. " OnInitialize LevelRewardModule is nil")
    return
  end
  self._RewardDataUpdateDelegate = self._LevelRewardModule:RegisterLevelRewardDataUpdateDelegate(self, self._OnLevelRewardDataUpdate)
  self._RewardClaimedDelegate = self._LevelRewardModule:RegisterLevelRewardClaimDelegate(self, self._OnLevelRewardClaimed)
  self._TickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self._OnTick)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", 1012300026)
  self:SetWidgetLuaBindingLocalizedText("UMG_Experience_Txt_Title_Text", 1012300027)
  self:SetWidgetLuaBindingLocalizedText("Txt_Title_Text", 1012300028)
  self:SetWidgetLuaBindingLocalizedText("Txt_NotReached_Text", 1012300030)
  self:SetWidgetLuaBindingLocalizedText("Btn_Breakthrough_Text_Info_Text", 1012300031)
  self:SetWidgetLuaBindingLocalizedText("Btn_Breakthrough_Key_Console_Txt_Key_Text", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("Btn_Receive_Text_Info_Text", 1012300029)
  self:SetWidgetLuaBindingLocalizedText("Btn_Receive_Key_Console_Txt_Key_Text", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_Txt_Key_Text", 1000001013)
end

function c_UMG_LevelReward_Main:OnUnInitialize()
  if self.OnDragEndDeleID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnDragEndDeleID)
    self.OnDragEndDeleID = nil
  end
  if self.OnDraggingDeleID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnDraggingDeleID)
    self.OnDraggingDeleID = nil
  end
  if self.OnDragStartDeleID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnDragStartDeleID)
    self.OnDragStartDeleID = nil
  end
  if self._TickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._TickHandle)
    self._TickHandle = nil
  end
  if nil ~= self._RewardClaimedDelegate then
    self._LevelRewardModule:UnRegisterLevelRewardClaimDelegate(self._RewardClaimedDelegate)
    self._RewardClaimedDelegate = nil
  end
  if nil ~= self._RewardDataUpdateDelegate then
    self._LevelRewardModule:UnRegisterLevelRewardDataUpdateDelegate(self._RewardDataUpdateDelegate)
    self._RewardDataUpdateDelegate = nil
  end
  if nil ~= self._IconLoader then
    self._IconLoader:UnInitializeIconLoader()
    self._IconLoader = nil
  end
  self.bLevelRedDotBindingActive = false
  self:_ClearLevelRedDots()
end

function c_UMG_LevelReward_Main:OnShow()
  self:_ClearLevelRedDots()
  self.bLevelRedDotBindingActive = true
  local device = _SP.GameSettingSystem:GetCurrentInputDevice()
  self._needInit = device == UE.EHardwareDevicePrimaryType.Gamepad and 2 or 0
  self._bPressDown = false
  self._bPressUp = false
  self._bSwitchAnimOut = false
  self._clickedIndex = 0
  self._bKeyPlaying = false
  self._queuedClickedIndex = nil
  self._switchAnimPhase = nil
  self._switchAnimToken = (self._switchAnimToken or 0) + 1
  self._bMousePointerDown = false
  self._bSurfaceDragging = false
  self._bWheelScrolling = false
  self._inputStartSelectedIndex = nil
  self._bSelectingItem = false
  self._selectingIndex = nil
  self._pendingSelectedIndex = nil
  self._previewSelectedIndex = nil
  self._scrollEndFallbackTime = nil
  self._switchInDelayEndTime = nil
  self._bClickSwitchPending = false
  self._clickSwitchInDelayEndTime = nil
  self._levelWidgetsMap = {}
  self._levelWidgetsReverseMap = {}
  self._handleTbl = {}
  self._descTbl = {}
  self._rewardTbl = {}
  self._rewardHandleTbl = {}
  self:InitUI()
  self:InitRewards()
  self:RefreshLevelInfo()
  self._LevelRewardModule:Req_PlayerLevelRewardData()
end

function c_UMG_LevelReward_Main:OnHidden()
  self.bLevelRedDotBindingActive = false
  self._bSurfaceDragging = false
  self._bMousePointerDown = false
  self._switchInDelayEndTime = nil
  self._bClickSwitchPending = false
  self._clickSwitchInDelayEndTime = nil
  self:_ClearLevelRedDots()
  for Index in pairs(self._handleTbl) do
    self:_UnregisterLevelEntryClick(Index)
  end
  for Index, Handle in pairs(self._rewardHandleTbl) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
    self._rewardHandleTbl[Index] = nil
  end
  if nil ~= self._RewardListController then
    self._RewardListController:Release()
    self._RewardListController = nil
  end
  if nil ~= self._DescListController then
    self._DescListController:Release()
    self._DescListController = nil
  end
  if nil ~= self._LevelListController then
    self._LevelListController:Release()
    self._LevelListController = nil
  end
end

local pre_list_count = 5
local post_list_count = 5
local wheel_scroll_idle_delay = 0.3
local drag_release_fallback_delay = 0.08
local click_switch_in_delay = 0.4
local precise_click_switch_in_delay = 0.4

function c_UMG_LevelReward_Main:_RegisterLevelRedDot(Index)
  local widget = self._levelWidgetsMap[Index]
  local data = self._levelRewards[Index - pre_list_count]
  if nil ~= widget and nil ~= data and nil ~= self._RedDotUIModule then
    self._LevelRedDotHandleTbl[Index] = self._RedDotUIModule:RegisterRedDotWidget(self.ParentSubModule.SubModuleConfig.RedDotConfigType, widget.Common_RedDot, data.Level)
  end
end

function c_UMG_LevelReward_Main:_UnRegisterLevelRedDot(Index)
  local RegisterId = self._LevelRedDotHandleTbl and self._LevelRedDotHandleTbl[Index]
  if nil ~= RegisterId and nil ~= self._RedDotUIModule then
    self._RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegisterId)
    self._LevelRedDotHandleTbl[Index] = nil
  end
end

function c_UMG_LevelReward_Main:_ClearLevelRedDots()
  if self._LevelRedDotHandleTbl then
    for Index in pairs(self._LevelRedDotHandleTbl) do
      self:_UnRegisterLevelRedDot(Index)
    end
  end
end

function c_UMG_LevelReward_Main:InitUI()
  self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Txt_Title_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Switcher_Tips_ActiveWidgetIndex", 1)
  local ScalePlatform = _SP.DynamicScaleSystem:GetScalePlatform()
  self.WidgetBP:SetPlatform(ScalePlatform ~= _SP.CommonEnumType.EDynamicScalePlatform.Mobile)
end

function c_UMG_LevelReward_Main:InitRewards()
  if not self.bLevelRedDotBindingActive then
    return
  end
  local playerInfo = _SP.NetWork:GetPlayerInfo()
  if playerInfo.gender == _SP.MsgEnum.EnmGender.ENM_GENDER_FEMALE then
    self:SetWidgetLuaBindingValue("Switcher_Role_Light_ActiveWidgetIndex", 0)
    self:SetWidgetLuaBindingValue("Switcher_Role_Drak_ActiveWidgetIndex", 1)
  else
    self:SetWidgetLuaBindingValue("Switcher_Role_Light_ActiveWidgetIndex", 1)
    self:SetWidgetLuaBindingValue("Switcher_Role_Drak_ActiveWidgetIndex", 0)
  end
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if nil ~= PlatformUIModule then
    self._LevelListController = PlatformUIModule:GetWidgetController("UniFallView", self.WidgetBP.List_Level)
    local LevelListInData = {
      LuaObject = self,
      BP_OnEntryInitialized = self._OnLevelEntryInitialized,
      BP_OnEntryReleased = self._OnLevelEntryReleased,
      BP_OnListInitFinished = self._OnLevelListInitFinished,
      BP_OnMouseWheel = self._OnLevelListMouseWheel,
      BP_OnFinishedScrolling = self._OnLevelFinishedScrolling,
      BP_OnMouseButtonDownOrUp = self._OnLevelMouseButtonDownOrUp
    }
    self._LevelListController:RegisterUniFallViewBind(LevelListInData)
    self._DescListController = PlatformUIModule:GetWidgetController("UniFallView", self.WidgetBP.List_Desc)
    local DescListInData = {
      LuaObject = self,
      BP_OnEntryInitialized = self._OnDescEntryInitialized,
      BP_OnListInitFinished = self._OnDescListInitFinished
    }
    self._DescListController:RegisterUniFallViewBind(DescListInData)
    self._RewardListController = PlatformUIModule:GetWidgetController("UniFallView", self.WidgetBP.List_Reward)
    self._RewardListController:RegisterUniFallViewBind({
      LuaObject = self,
      BP_OnEntryInitialized = self._OnRewardEntryInitialized,
      BP_OnEntryReleased = self._OnRewardEntryReleased
    })
  else
    _SP.Logger.LogWarn(self.LogTag .. " c_UMG_LevelReward_Main:InitRewards PlatformUIModule is nil")
  end
end

function c_UMG_LevelReward_Main:RefreshLevelInfo()
  self:SetWidgetLuaBindingValue("Btn_Receive_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Btn_Breakthrough_Visibility", UE.ESlateVisibility.Collapsed)
  local level, exp = _SP.NetWork:GetPlayerTeamLevel()
  local TeamLevelInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_TeamLevelTable, level)
  local expMax = exp
  if TeamLevelInfo then
    expMax = TeamLevelInfo.require_team_exp
  end
  self:SetWidgetLuaBindingValue("UMG_Experience_Txt_Level_Text", string.format("%02d", level))
  local expStr = string.format("<H_Yellow22_B>%d</>/%d", exp, expMax)
  self:SetWidgetLuaBindingValue("UMG_Experience_Txt_Experience_Text", expStr)
  self:SetWidgetLuaBindingValue("UMG_Experience_Progress_Experience_Percent", exp / expMax)
  self._currentLevel = level
  self:_ClearLevelRedDots()
  self._levelRewards = self._UISystem:GetAllLevelRewardData()
  local BreakthroughRewardDataMap = {}
  for _, LevelRewardUIData in ipairs(self._levelRewards) do
    if LevelRewardUIData.bMilestone then
      BreakthroughRewardDataMap[LevelRewardUIData.Level] = LevelRewardUIData.RewardDatas
    end
  end
  if self.WidgetBP.List_Level and self._levelRewards ~= nil and #self._levelRewards > 0 then
    self.WidgetBP.List_Level:BP_CancelScrollIntoView()
    self.WidgetBP.List_Level:SetScrollOffset(0)
    self.WidgetBP.List_Level:BP_ResetItems(#self._levelRewards + pre_list_count + post_list_count)
  end
end

function c_UMG_LevelReward_Main:RefreshSelectedLevel(index, force)
  if nil == index and self._bSelectingItem then
    index = self._selectingIndex
  end
  if nil == index then
    local indexMin = math.floor(self.WidgetBP.List_Level:GetScrollOffset() + 0.25)
    index = indexMin + pre_list_count
    index = math.max(pre_list_count + 1, math.min(index, pre_list_count + #self._levelRewards))
  end
  local data = self:_GetRewardDataByItemIndex(index)
  if nil == data then
    return
  end
  if not force and (self._bPressDown or self._bKeyPlaying) then
    self._pendingSelectedIndex = index
    if self._bPressDown then
      local previewIndex = self._previewSelectedIndex or self._selectedIndex
      local previewWidget = self._levelWidgetsMap[previewIndex]
      local previewData = self:_GetRewardDataByItemIndex(previewIndex)
      if previewIndex ~= index and nil ~= previewWidget and previewWidget.selected then
        self:_SetWidgetState(previewWidget, nil ~= previewData and previewData.bClaimed and 1 or 2, previewData, false)
      end
      local widget = self._levelWidgetsMap[index]
      if nil ~= widget and not widget.selected then
        self:_SetWidgetState(widget, 0, data, false, true)
      end
      self._previewSelectedIndex = index
    end
    return
  end
  local lastWidget = self._levelWidgetsMap[self._selectedIndex]
  local widget = self._levelWidgetsMap[index]
  local lastIndex = self._selectedIndex
  local lastData = self:_GetRewardDataByItemIndex(lastIndex)
  local previewWidget = self._levelWidgetsMap[self._previewSelectedIndex]
  local previewData = self:_GetRewardDataByItemIndex(self._previewSelectedIndex)
  self._selectedIndex = index
  self._pendingSelectedIndex = nil
  self._previewSelectedIndex = nil
  if nil ~= previewWidget and previewWidget ~= lastWidget and previewWidget ~= widget and previewWidget.selected then
    self:_SetWidgetState(previewWidget, nil ~= previewData and previewData.bClaimed and 1 or 2, previewData, false)
  end
  if nil ~= lastWidget and lastWidget ~= widget then
    if nil ~= lastData and lastData.bClaimed then
      self:_SetWidgetState(lastWidget, 1, lastData, false)
    else
      self:_SetWidgetState(lastWidget, 2, lastData, false)
    end
  end
  if nil ~= widget and not widget.selected then
    self:_SetWidgetState(widget, 0, data, false, force)
  end
  if nil ~= data and data.bClaimed then
    self:SetWidgetLuaBindingLocalizedText("Btn_Receive_Text_Info_Text", 1980500014)
  else
    self:SetWidgetLuaBindingLocalizedText("Btn_Receive_Text_Info_Text", 1012300029)
  end
  self._descTbl = {}
  self._rewardTbl = {}
  if nil ~= data then
    self._descTbl = data.Desc
    self._rewardTbl = data.RewardDatas
  end
  if nil ~= data and nil ~= data.BreakthroughSwitcherIndex then
    local Switcher = self.WidgetBP.UMG_Breakthrough and self.WidgetBP.UMG_Breakthrough.Switcher_Breakthrough
    local WidgetCount = Switcher and Switcher:GetNumWidgets() or 0
    local SwitcherIndex = data.BreakthroughSwitcherIndex
    if type(SwitcherIndex) == "number" and SwitcherIndex >= 0 and 0 == SwitcherIndex % 1 and WidgetCount > SwitcherIndex then
      self:SetWidgetLuaBindingValue("UMG_Breakthrough_Switcher_Breakthrough_ActiveWidgetIndex", SwitcherIndex)
      if nil == lastData or SwitcherIndex ~= lastData.BreakthroughSwitcherIndex then
        self.WidgetBP.UMG_Breakthrough:StopAnimation(self.WidgetBP.UMG_Breakthrough.Common_In)
        self.WidgetBP.UMG_Breakthrough:PlayAnimation(self.WidgetBP.UMG_Breakthrough.Common_In)
      end
      self:SetWidgetLuaBindingValue("UMG_Breakthrough_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    else
      _SP.Logger.LogCfgError("P_WorldLevelTable", data.RequiredWorldLevel, "level_reward_switcher_index", "c_UMG_LevelReward_Main:RefreshSelectedLevel invalid breakthrough switcher index:%s, page count:%d, Level:%d", tostring(SwitcherIndex), WidgetCount, data.Level)
      self:SetWidgetLuaBindingValue("UMG_Breakthrough_Visibility", UE.ESlateVisibility.Hidden)
    end
  else
    self:SetWidgetLuaBindingValue("UMG_Breakthrough_Visibility", UE.ESlateVisibility.Hidden)
  end
  self:SetWidgetLuaBindingValue("Btn_Receive_Visibility", nil ~= data and not data.bMilestone and (data.bClaimed or data.bClaimable) and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Btn_Receive_bDisableNotHit", nil ~= data and data.bClaimed)
  self:SetWidgetLuaBindingValue("Switcher_Tips_ActiveWidgetIndex", nil ~= data and data.Level <= self._currentLevel and 0 or 1)
  local canShow = nil ~= data and data.bMilestone and data.Level <= self._currentLevel
  local taskModule = self:GetOtherSubModule("GameTaskSystem")
  self:SetWidgetLuaBindingValue("Btn_Breakthrough_Visibility", UE.ESlateVisibility.Collapsed)
  if nil ~= taskModule and canShow then
    local taskInfoSystem = taskModule:GetSubModuleSystem("TaskInfoSystem")
    if nil ~= taskInfoSystem then
      local taskData = taskInfoSystem:GetTaskDataByType(1, data.BreakthroughTaskID) or taskInfoSystem:GetTaskDataByType(2, data.BreakthroughTaskID) or taskInfoSystem:GetTaskDataByType(3, data.BreakthroughTaskID)
      if nil ~= taskData then
        if 8 ~= taskData.CurrentState then
          self:SetWidgetLuaBindingValue("Btn_Breakthrough_Visibility", UE.ESlateVisibility.Visible)
        end
      elseif data.bCompleted then
        self:SetWidgetLuaBindingValue("Btn_Breakthrough_Visibility", UE.ESlateVisibility.Visible)
      end
    elseif data.bCompleted then
      self:SetWidgetLuaBindingValue("Btn_Breakthrough_Visibility", UE.ESlateVisibility.Visible)
    end
  end
end

function c_UMG_LevelReward_Main:_ScrollSelectedItemToPointer(index)
  if self._needInit <= 0 then
    self._bSelectingItem = true
    self._selectingIndex = index
    self.WidgetBP.List_Level:BP_ScrollItemIntoTop(index - pre_list_count)
  else
    self.WidgetBP.List_Level:SetScrollOffset(index - pre_list_count + 0.22)
  end
  self.WidgetBP.List_Level:BP_SetSelectedItem(index - 1)
  self:RefreshSelectedLevel(index, true)
end

function c_UMG_LevelReward_Main:_GetRewardDataByItemIndex(index)
  if nil == index then
    return nil
  end
  local real_index = index - pre_list_count
  if real_index > 0 and real_index <= #self._levelRewards then
    return self._levelRewards[real_index]
  end
  return nil
end

function c_UMG_LevelReward_Main:_SetWidgetState(widget, state, data, common_in, allowSelectionDuringPress)
  widget:SetState(state)
  if common_in then
    widget:StopAllAnimations()
    widget:PlayAnimation(widget.Common_In)
    widget.selected = false
  elseif 0 == state then
    if not self._bPressDown or allowSelectionDuringPress then
      widget:StopAllAnimations()
      widget:PlayAnimation(widget.SelectAnim)
      widget.selected = true
    end
  elseif widget.selected then
    widget:StopAllAnimations()
    widget:PlayAnimation(widget.UnSelectAnim)
    widget.selected = false
  end
end

function c_UMG_LevelReward_Main:_UnregisterLevelEntryClick(Index)
  local Handle = self._handleTbl and self._handleTbl[Index]
  if nil ~= Handle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
    self._handleTbl[Index] = nil
  end
end

function c_UMG_LevelReward_Main:_OnLevelEntryInitialized(Index, Widget)
  local previousIndex = self._levelWidgetsReverseMap[Widget]
  if self._levelWidgetsMap[previousIndex] == Widget then
    self._levelWidgetsMap[previousIndex] = nil
  end
  self._levelWidgetsMap[Index] = Widget
  self._levelWidgetsReverseMap[Widget] = Index
  self:_UnregisterLevelEntryClick(Index)
  if not self.bLevelRedDotBindingActive or nil == Widget then
    return
  end
  if nil ~= previousIndex and previousIndex ~= Index then
    if self._bPressDown and (previousIndex == self._selectedIndex or previousIndex == self._previewSelectedIndex) and Widget.selected then
      local previousData = self:_GetRewardDataByItemIndex(previousIndex)
      self:_SetWidgetState(Widget, nil ~= previousData and previousData.bClaimed and 1 or 2, previousData, false)
    end
    self:_UnregisterLevelEntryClick(previousIndex)
  end
  local data = self:_GetRewardDataByItemIndex(Index)
  if nil == data then
    if Widget.Txt_LV then
      Widget.Txt_LV:SetText("  ")
    end
    if Widget.Txt_Level then
      Widget.Txt_Level:SetText("  ")
    end
    if Widget.BreakThrough then
      Widget.BreakThrough:SetActiveWidgetIndex(0)
    end
    self:_SetWidgetState(Widget, 2, nil, true)
    _SP.UIManager:SetNavigationContextId(Widget, 1, false)
  else
    if Widget.Txt_LV then
      Widget.Txt_LV:SetText(data.bMilestone and " " or "LV.")
    end
    if Widget.Txt_Level then
      Widget.Txt_Level:SetText(string.format("%02d", data.Level))
    end
    if Widget.BreakThrough then
      Widget.BreakThrough:SetActiveWidgetIndex(data.bMilestone and 1 or 0)
    end
    self:_SetWidgetState(Widget, data.bClaimed and 1 or 2, data, true)
    _SP.UIManager:SetNavigationContextId(Widget, 0, false)
  end
  self._handleTbl[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button.OnClicked, self, self._OnClickLevel, Index)
  self:_UnRegisterLevelRedDot(Index)
  if not data or not data.bMilestone then
    self:_RegisterLevelRedDot(Index)
  end
  self:RefreshSelectedLevel()
end

function c_UMG_LevelReward_Main:_OnLevelEntryReleased(Index, Widget)
  self:_UnregisterLevelEntryClick(Index)
  if not Widget then
    return
  end
  if self._bPressDown and (Index == self._selectedIndex or Index == self._previewSelectedIndex) and Widget.selected then
    local data = self:_GetRewardDataByItemIndex(Index)
    self:_SetWidgetState(Widget, nil ~= data and data.bClaimed and 1 or 2, data, false)
  end
  self:_UnRegisterLevelRedDot(Index)
  if self._levelWidgetsReverseMap[Widget] == Index then
    self._levelWidgetsReverseMap[Widget] = nil
  end
  if self._levelWidgetsMap[Index] == Widget then
    self._levelWidgetsMap[Index] = nil
    if self.bLevelRedDotBindingActive then
      self:RefreshSelectedLevel()
    end
  end
end

function c_UMG_LevelReward_Main:_OnLevelListInitFinished()
  local targetIndex, currentIndex
  for i, data in ipairs(self._levelRewards) do
    if not data.bMilestone and data.bClaimable and (nil == targetIndex or data.Level > self._levelRewards[targetIndex].Level) then
      targetIndex = i
    end
    if data.Level == self._currentLevel and (nil == currentIndex or data.bMilestone) then
      currentIndex = i
    end
  end
  targetIndex = targetIndex or currentIndex
  if nil ~= targetIndex then
    self:_ScrollSelectedItemToPointer(pre_list_count + targetIndex)
    self:_RefreshLevelDetailLists()
  end
end

function c_UMG_LevelReward_Main:_OnLevelListMouseWheel(wheelDelta)
  self._bSelectingItem = false
  self._selectingIndex = nil
  if not self:_PrepareForListInput() then
    return
  end
  if not self._bWheelScrolling then
    self._inputStartSelectedIndex = self._selectedIndex
  end
  if not self._bPressDown then
    self:_startSelectAnim()
  end
  self._bWheelScrolling = true
  self._scrollEndFallbackTime = _SP.socket.gettime()
end

function c_UMG_LevelReward_Main:_OnLevelFinishedScrolling()
  if self._bWheelScrolling then
    return
  end
  if self._bSelectingItem then
    local selectedIndex = self._selectingIndex
    self._bSelectingItem = false
    self._selectingIndex = nil
    self:RefreshSelectedLevel(selectedIndex, true)
    return
  end
  self._scrollEndFallbackTime = nil
  if self._bPressDown and not self._bMousePointerDown then
    self._bPressUp = true
    self:_endSelectAnim()
  elseif not self._bPressDown then
    self:RefreshSelectedLevel()
  end
end

function c_UMG_LevelReward_Main:_OnLevelMouseButtonDownOrUp(down)
  if not self:_PrepareForListInput() then
    return
  end
  if down then
    self._bMousePointerDown = true
    if not self._bClickSwitchPending then
      self._inputStartSelectedIndex = self._selectedIndex
    end
    self._bWheelScrolling = false
    self._bSelectingItem = false
    self._selectingIndex = nil
    self._scrollEndFallbackTime = nil
    if not self._bPressDown then
      self:_startSelectAnim()
    end
  else
    self._bMousePointerDown = false
    if self._bPressDown and not self._bPressUp then
      self._bPressUp = true
      if self._clickedIndex > 0 then
        self:_endSelectAnim()
      else
        self._scrollEndFallbackTime = _SP.socket.gettime()
      end
    end
  end
end

function c_UMG_LevelReward_Main:_OnTick(deltaTime)
  self:_TryPlayPendingSwitchInAnimation()
  if self._clickSwitchInDelayEndTime ~= nil then
    local currentTime = _SP.socket.gettime()
    if currentTime >= self._clickSwitchInDelayEndTime then
      self._clickSwitchInDelayEndTime = nil
      self:_endSelectAnim()
    end
  end
  if nil ~= self._scrollEndFallbackTime then
    local currentTime = _SP.socket.gettime()
    local fallbackDelay = self._bWheelScrolling and wheel_scroll_idle_delay or drag_release_fallback_delay
    if fallbackDelay < currentTime - self._scrollEndFallbackTime then
      self._scrollEndFallbackTime = nil
      if self._bPressDown and not self._bMousePointerDown then
        self._bWheelScrolling = false
        self._bPressUp = true
        self:_endSelectAnim()
      end
    end
  end
end

function c_UMG_LevelReward_Main:_OnDescEntryInitialized(Index, Widget)
  local levelData = self:_GetRewardDataByItemIndex(self._selectedIndex)
  local data = self._descTbl[Index]
  if not (levelData and data) or not Widget then
    return
  end
  local desc = _SP.LocalizeUtil.GetLocalizeText(data)
  Widget.Txt_Desc:SetText(desc)
  Widget.HorizontalBox_Level:SetVisibility(UE.ESlateVisibility.Hidden)
  Widget:SetIsDisabled(levelData.Level > self._currentLevel)
end

function c_UMG_LevelReward_Main:_OnDescListInitFinished()
  _SP.Logger.Log("c_UMG_LevelReward_Main:_OnDescListInitFinished")
end

function c_UMG_LevelReward_Main:_OnRewardEntryInitialized(Index, Widget)
  local levelData = self:_GetRewardDataByItemIndex(self._selectedIndex)
  local data = self._rewardTbl[Index]
  if not (levelData and data) or not Widget then
    return
  end
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, data.ItemID, tostring(data.ItemCount), _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Comsumables, true)
  local ItemSpecialState = _SP.UIManager.UIManagerConfig.CommonItemSpecialState
  _SP.UIManager.UIItemBPManager:SetItemSpecialState(Widget, levelData.Level <= self._currentLevel and (levelData.bClaimed or levelData.bMilestone) and ItemSpecialState.Received or ItemSpecialState.None)
  if levelData.bMilestone then
    local taskModule = self:GetOtherSubModule("GameTaskSystem")
    if nil ~= taskModule then
      local taskInfoSystem = taskModule:GetSubModuleSystem("TaskInfoSystem")
      if nil ~= taskInfoSystem then
        local taskData = taskInfoSystem:GetTaskDataByType(1, levelData.BreakthroughTaskID) or taskInfoSystem:GetTaskDataByType(2, levelData.BreakthroughTaskID) or taskInfoSystem:GetTaskDataByType(3, levelData.BreakthroughTaskID)
        if nil ~= taskData then
          _SP.UIManager.UIItemBPManager:SetItemSpecialState(Widget, taskData.CurrentState >= 8 and ItemSpecialState.Received or ItemSpecialState.None)
        end
      end
    end
  end
  if self._rewardHandleTbl[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._rewardHandleTbl[Index])
    self._rewardHandleTbl[Index] = nil
  end
  self._rewardHandleTbl[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self._OnClickReward, data.ItemID)
end

function c_UMG_LevelReward_Main:_OnRewardEntryReleased(Index, Widget)
  if self._rewardHandleTbl[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._rewardHandleTbl[Index])
    self._rewardHandleTbl[Index] = nil
  end
end

function c_UMG_LevelReward_Main:_OnClickLevel(DelegateID, index)
  if self._needInit > 0 then
    self._needInit = self._needInit - 1
  elseif index < pre_list_count + 1 then
    self:_onClickItem(pre_list_count + 1)
  elseif index > pre_list_count + #self._levelRewards then
    self:_onClickItem(pre_list_count + #self._levelRewards)
  else
    self:_onClickItem(index)
  end
end

function c_UMG_LevelReward_Main:_OnClickReward(DelegateID, itemID)
  if self._PopupModule then
    local popsys = self._PopupModule:GetSubModuleSystem("PopupSystem")
    if popsys then
      local itemList = {}
      local index = 1
      for i, v in ipairs(self._rewardTbl) do
        table.insert(itemList, v.ItemID)
        if itemID == v.ItemID then
          index = i
        end
      end
      popsys:OnShowPropsTips({ItemListIds = itemList, CurClickIndex = index}, "LevelRewardUI")
      _SP.Logger.LogWarn(self.LogTag .. " c_UMG_LevelReward_Main:_OnClickReward item id\239\188\154" .. tostring(itemID))
    else
      _SP.Logger.LogWarn(self.LogTag .. " c_UMG_LevelReward_Main:_OnClickReward PopupSystem nil")
      return
    end
  end
end

function c_UMG_LevelReward_Main:_OnLevelRewardDataUpdate(DelegateID)
  self:RefreshLevelInfo()
end

function c_UMG_LevelReward_Main:_OnLevelRewardClaimed(DelegateID, claimedIndexes)
  self:RefreshLevelInfo()
end

function c_UMG_LevelReward_Main:_startSelectAnim()
  if not self._bPressDown and not self._bSwitchAnimOut and not self._bKeyPlaying then
    self._bPressDown = true
    self._bPressUp = false
    self._bSwitchAnimOut = true
    self._bWheelScrolling = false
    self._pendingSelectedIndex = nil
    self._scrollEndFallbackTime = nil
    self:_StopSwitchAnimations()
    self:_PlaySwitchAnimation("SwitchAnim_Out", function()
      if self._bPressDown then
        self._bSwitchAnimOut = false
        self:_endSelectAnim()
      end
    end)
  end
end

function c_UMG_LevelReward_Main:_StopSwitchAnimations()
  self._switchAnimToken = (self._switchAnimToken or 0) + 1
  self._switchAnimPhase = nil
  self._bSwitchAnimOut = false
  self._switchInDelayEndTime = nil
  self._bClickSwitchPending = false
  self._clickSwitchInDelayEndTime = nil
  self:StopUserWidgetAnimation(self.WidgetBP, "SwitchAnim_Out")
  self:StopUserWidgetAnimation(self.WidgetBP, "SwitchAnim_In")
  self:StopUserWidgetAnimation(self.WidgetBP, "SwitchAnim_In_Top")
end

function c_UMG_LevelReward_Main:_TryPlayPendingSwitchInAnimation()
  local delayEndTime = self._switchInDelayEndTime
  if nil == delayEndTime or self._switchAnimPhase == "out" or delayEndTime > _SP.socket.gettime() then
    return
  end
  local selectedIndex = self._queuedClickedIndex
  if nil == selectedIndex then
    return
  end
  local oldSelectedIndex = self._inputStartSelectedIndex
  self._switchInDelayEndTime = nil
  self._queuedClickedIndex = nil
  self._inputStartSelectedIndex = nil
  local animationName = self:_GetSwitchInAnimationName(oldSelectedIndex, selectedIndex)
  self:_PlaySwitchAnimation(animationName, function()
    self:RefreshSelectedLevel(self._selectedIndex, true)
    self._pendingSelectedIndex = nil
    self:_OnSwitchAnimInFinished()
  end)
end

function c_UMG_LevelReward_Main:_GetSwitchInAnimationName(oldIndex, newIndex)
  if nil ~= oldIndex and nil ~= newIndex and oldIndex < newIndex then
    return "SwitchAnim_In_Top"
  end
  return "SwitchAnim_In"
end

function c_UMG_LevelReward_Main:_PlaySwitchAnimation(animationName, callback)
  self._switchAnimToken = (self._switchAnimToken or 0) + 1
  local token = self._switchAnimToken
  local isSwitchingOut = "SwitchAnim_Out" == animationName
  self._switchAnimPhase = isSwitchingOut and "out" or "in"
  self._bSwitchAnimOut = isSwitchingOut
  if self._needInit <= 0 then
    self:PlayUserWidgetAnimation({
      WidgetBP = self.WidgetBP,
      AnimationName = animationName,
      LuaObject = self,
      Callback = function()
        if self._switchAnimToken ~= token then
          return
        end
        self._switchAnimPhase = nil
        self._bSwitchAnimOut = false
        callback()
      end
    })
  else
    self._switchAnimPhase = nil
    self._bSwitchAnimOut = false
    callback()
  end
end

function c_UMG_LevelReward_Main:_PrepareForListInput()
  if not self._bKeyPlaying then
    return true
  end
  self._queuedClickedIndex = nil
  if self._switchAnimPhase == "out" then
    self._bKeyPlaying = false
    self._bPressDown = true
    self._bPressUp = false
    self._bSwitchAnimOut = true
    self._pendingSelectedIndex = nil
    self._scrollEndFallbackTime = nil
    return true
  end
  if self._switchAnimPhase == "in" then
    self:_StopSwitchAnimations()
    self._bKeyPlaying = false
    self._pendingSelectedIndex = nil
    return true
  end
  return false
end

function c_UMG_LevelReward_Main:_onClickItem(index)
  if self._bKeyPlaying then
    if self._switchAnimPhase == "out" then
      self._queuedClickedIndex = index
      self._switchInDelayEndTime = _SP.socket.gettime() + click_switch_in_delay
    elseif self._switchAnimPhase == "in" then
      self._inputStartSelectedIndex = self._selectedIndex
      self:_StopSwitchAnimations()
      self._bKeyPlaying = false
      self:_ScrollSelectedItemToPointer(index)
      self:_RefreshLevelDetailLists()
      self:_onClickItem(index)
      return
    elseif self._switchInDelayEndTime ~= nil then
      self._queuedClickedIndex = index
      self._switchInDelayEndTime = _SP.socket.gettime() + click_switch_in_delay
    end
    self:_ScrollSelectedItemToPointer(index)
    self:_RefreshLevelDetailLists()
    return
  end
  if self._bPressDown then
    if self._inputStartSelectedIndex == nil then
      self._inputStartSelectedIndex = self._selectedIndex
    end
    self._bClickSwitchPending = true
    self._clickSwitchInDelayEndTime = self._needInit <= 0 and _SP.socket.gettime() + precise_click_switch_in_delay or nil
    self._clickedIndex = index
    self:_ScrollSelectedItemToPointer(index)
    self:_RefreshLevelDetailLists()
    if not self._bPressUp then
      self._bPressUp = true
      self:_endSelectAnim()
    end
    return
  end
  if self._inputStartSelectedIndex == nil then
    self._inputStartSelectedIndex = self._selectedIndex
  end
  self:_StopSwitchAnimations()
  self._queuedClickedIndex = nil
  self._bPressDown = true
  self._bPressUp = true
  self._bClickSwitchPending = true
  self._clickSwitchInDelayEndTime = self._needInit <= 0 and _SP.socket.gettime() + precise_click_switch_in_delay or nil
  self._clickedIndex = index
  self:_PlaySwitchAnimation("SwitchAnim_Out", function()
    self:_endSelectAnim()
  end)
end

function c_UMG_LevelReward_Main:_endSelectAnim()
  if self._bPressDown and self._bPressUp and not self._bSwitchAnimOut then
    if self._bClickSwitchPending and self._clickSwitchInDelayEndTime ~= nil then
      if _SP.socket.gettime() < self._clickSwitchInDelayEndTime then
        return
      end
      self._clickSwitchInDelayEndTime = nil
    end
    local selectedIndex = self._clickedIndex > 0 and self._clickedIndex or self._pendingSelectedIndex or self._selectedIndex
    if nil == selectedIndex then
      self._bPressDown = false
      self._bPressUp = false
      self._inputStartSelectedIndex = nil
      return
    end
    local oldSelectedIndex = self._inputStartSelectedIndex or self._selectedIndex
    self:_ScrollSelectedItemToPointer(selectedIndex)
    self:_StopSwitchAnimations()
    self:_RefreshLevelDetailLists()
    self._bKeyPlaying = true
    local animationName = self:_GetSwitchInAnimationName(oldSelectedIndex, selectedIndex)
    self._inputStartSelectedIndex = nil
    self:_PlaySwitchAnimation(animationName, function()
      self:_OnSwitchAnimInFinished()
    end)
    self._bPressDown = false
    self._bPressUp = false
    self._bMousePointerDown = false
    self._bWheelScrolling = false
    self._scrollEndFallbackTime = nil
    self._clickedIndex = 0
  end
end

function c_UMG_LevelReward_Main:_OnSwitchAnimInFinished()
  self._bKeyPlaying = false
  local queuedIndex = self._queuedClickedIndex
  self._queuedClickedIndex = nil
  if nil ~= queuedIndex then
    self:_onClickItem(queuedIndex)
  end
end

function c_UMG_LevelReward_Main:_RefreshLevelDetailLists()
  if self.WidgetBP.List_Desc then
    self.WidgetBP.List_Desc:BP_CancelScrollIntoView()
    self.WidgetBP.List_Desc:SetScrollOffset(0)
    self.WidgetBP.List_Desc:BP_SetListItems(#self._descTbl)
  end
  if self.WidgetBP.List_Reward then
    self.WidgetBP.List_Reward:BP_CancelScrollIntoView()
    self.WidgetBP.List_Reward:SetScrollOffset(0)
    self.WidgetBP.List_Reward:BP_SetListItems(#self._rewardTbl)
  end
end

local consume_surface_dragging = 0.03
local consume_stair_dragging = 2.2

function c_UMG_LevelReward_Main:_OnDragStart(DelegateID, OffsetX, OffsetY, DragReason)
  if not self:_PrepareForListInput() then
    return
  end
  self._bSurfaceDragging = true
  self._bMousePointerDown = true
  self._inputStartSelectedIndex = self._selectedIndex
  self._bWheelScrolling = false
  self._bSelectingItem = false
  self._selectingIndex = nil
  self._pendingSelectedIndex = nil
  self._scrollEndFallbackTime = nil
  local stairsPanel = self.WidgetBP.StairsPanel
  if nil ~= stairsPanel then
    local translation = stairsPanel.RenderTransform.Translation
    self._stairsPanelInitialTranslation = UE.FVector2D(translation.X, translation.Y)
  end
  local selectedIndexes = {}
  if self._selectedIndex ~= nil then
    table.insert(selectedIndexes, self._selectedIndex)
  end
  if nil ~= self._previewSelectedIndex and self._previewSelectedIndex ~= self._selectedIndex then
    table.insert(selectedIndexes, self._previewSelectedIndex)
  end
  for _, index in ipairs(selectedIndexes) do
    local widget = self._levelWidgetsMap[index]
    if nil ~= widget and widget.selected then
      local data = self:_GetRewardDataByItemIndex(index)
      self:_SetWidgetState(widget, nil ~= data and data.bClaimed and 1 or 2, data, false)
    end
  end
  self._previewSelectedIndex = nil
  if not self._bPressDown then
    self:_startSelectAnim()
  end
end

function c_UMG_LevelReward_Main:_OnDragging(DelegateID, OffsetX, OffsetY, DragReason)
  if not self._bSurfaceDragging or type(OffsetY) ~= "number" then
    return
  end
  local stairsPanel = self.WidgetBP.StairsPanel
  if nil ~= stairsPanel then
    local translation = stairsPanel.RenderTransform.Translation
    stairsPanel:SetRenderTranslation(UE.FVector2D(translation.X, translation.Y + OffsetY * consume_stair_dragging))
  end
  local list = self.WidgetBP.List_Level
  if nil == list then
    return
  end
  local scrollOffset = list:GetScrollOffset()
  list:SetScrollOffset(scrollOffset - OffsetY * consume_surface_dragging)
  self:RefreshSelectedLevel()
end

function c_UMG_LevelReward_Main:_OnDragEnd(DelegateID, OffsetX, OffsetY, DragReason)
  if not self._bSurfaceDragging then
    return
  end
  local stairsPanel = self.WidgetBP.StairsPanel
  if nil ~= stairsPanel and nil ~= self._stairsPanelInitialTranslation then
    stairsPanel:SetRenderTranslation(self._stairsPanelInitialTranslation)
    self._stairsPanelInitialTranslation = nil
  end
  if self._bPressDown then
    self:RefreshSelectedLevel()
    self._bSurfaceDragging = false
    self._bMousePointerDown = false
    self._bPressUp = true
    self:_endSelectAnim()
  else
    self._bSurfaceDragging = false
    self._bMousePointerDown = false
    self:RefreshSelectedLevel()
  end
end

function c_UMG_LevelReward_Main:BindEvent_Btn_Breakthrough_ButtonClickedEvent()
  local data = self:_GetRewardDataByItemIndex(self._selectedIndex)
  if data and data.BreakthroughTaskID and data.BreakthroughTaskID > 0 then
    _SP.SystemFunctionController:SwitchMutexGroup("TaskPanel", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "TaskID", data.BreakthroughTaskID)
  end
end

function c_UMG_LevelReward_Main:BindEvent_Btn_Receive_ButtonClickedEvent()
  self._LevelRewardModule:Req_PlayerLevelRewardClaim()
end

function c_UMG_LevelReward_Main:BindEvent_Button_ViewReward_OnClicked()
  self:_OnClickReward()
end

function c_UMG_LevelReward_Main:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ParentSubModule:TryExitSystem()
end

return c_UMG_LevelReward_Main
