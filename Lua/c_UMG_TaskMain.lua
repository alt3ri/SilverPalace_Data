local c_UMG_TaskMain = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local RedDotCfgType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType

function c_UMG_TaskMain:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    WidgetSwitcher_Content_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_ClueBoard_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_TaskDetail_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_TaskName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_AreaName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Describe_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Reward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_AwardText_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Switcher_Task_Unlock_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Switcher_Task_Unlock_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Txt_Unlock_NPC_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Unlock_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_StopTrack_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_StopTrack_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Track_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Track_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_SetTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_SetTitle_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    TextBlock_SetName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RichText_SetDesc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Empty_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_ClueBoard_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorizontalBox_Time_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_NewFeature_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_NewFeature_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.WidgetBinding.WidgetSwitcher_TaskDetail_ActiveWidgetIndex = 0
  self.WidgetBinding.WidgetSwitcher_Content_ActiveWidgetIndex = 0
  self.WidgetBinding.TextBlock_Empty_Text = ""
  self.WidgetBinding.TextBlock_SetTitle_Text = ""
  self.WidgetBinding.TextBlock_SetName_Text = ""
  self.WidgetBinding.RichText_SetDesc_Text = ""
  self.WidgetBinding.Btn_ClueBoard_Text_Info_Text = ""
  self.WidgetBinding.Btn_StopTrack_Text_Info_Text = ""
  self.WidgetBinding.Btn_StopTrack_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Btn_Track_Text_Info_Text = ""
  self.WidgetBinding.Btn_Track_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Text_TaskName_Text = ""
  self.WidgetBinding.Text_AreaName_Text = ""
  self.WidgetBinding.Text_Describe_Text = ""
  self.WidgetBinding.TextBlock_AwardText_Text = ""
  self.WidgetBinding.Switcher_Task_Unlock_Visibility = UE.ESlateVisibility.Hidden
  self.WidgetBinding.Switcher_Task_Unlock_ActiveWidgetIndex = 0
  self.WidgetBinding.Txt_Unlock_NPC_Text = ""
  self.WidgetBinding.Txt_Unlock_Level_Text = ""
  self.WidgetBinding.Overlay_Reward_Visibility = UE.ESlateVisibility.Visible
  self:SetWidgetLuaBindingLocalizedText("TextBlock_Empty_Text", 1019900044)
  self:SetWidgetLuaBindingLocalizedText("TextBlock_AwardText_Text", 1019900045)
  self:SetWidgetLuaBindingLocalizedText("Txt_Unlock_NPC_Text", 1000012176)
  self:SetWidgetLuaBindingLocalizedText("Btn_ClueBoard_Text_Info_Text", 1000012173)
  local ClueGamepadInput = _SP.MultiLanguageManager:GetLanguageTransData(1000001009)
  self.WidgetBP.Btn_ClueBoard.UMG_InputPrompt.Txt_Key:SetText(ClueGamepadInput)
  local Popup = self:GetOtherSubModule("Popup")
  if Popup then
    self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  end
  self.TaskTypeColorList = self.WidgetBP.TaskTypeColor:ToTable()
  self.TaskPanelSystem = self.ParentSubModule.SubSystems.TaskPanelSystem
  self.CurSelectItemIndex = 1
  self.CustomViewInfoList = {}
  self.RewardItemClickHandle = {}
  self.RewardDelegateTable = {}
  self.WidgetHandleMap = {}
  self.TaskTargets = {}
  self.Dis_OpenBigMap = self.WidgetBP.Dis_OpenBigMap or 200
  self.bFirstIn = true
  self.ItemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemTable)
  self.ItemUITable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ItemUITable)
  self.OnEntryInitializedHandle_Reward = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Reward.BP_OnEntryInitialized, self, self.OnEntryInitialized_Reward)
  self.OnEntryReleasedHandle_Reward = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Reward.BP_OnEntryReleased, self, self.OnEntryReleased_Reward)
  self.OnEntryInitializedHandle_Action = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Action.BP_OnEntryInitialized, self, self.OnEntryInitialized_Action)
  self.OnEntryInitializedHandle_CustomView = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.CustomView_Task.BP_OnEntryInitialized, self, self.OnEntryInitialized_CustomView)
  self.OnEntryReleasedHandle_CustomView = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.CustomView_Task.BP_OnEntryReleased, self, self.OnEntryReleased_CustomView)
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.InputDeviceChanged)
  if _SP.SystemFunctionController:IsSystemJumpUnlock(12601) then
    self.WidgetBinding.Btn_ClueBoard_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  else
    self.WidgetBinding.Btn_ClueBoard_Visibility = UE.ESlateVisibility.Collapsed
  end
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.RedDotTaskHandler = {}
end

function c_UMG_TaskMain:OnUnInitialize()
  _SP.DelegateEntry:UnRegisterCppDelegate(self.OnEntryInitializedHandle_Action)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.OnEntryInitializedHandle_CustomView)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.OnEntryInitializedHandle_Reward)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.OnEntryReleasedHandle_Reward)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.OnEntryReleasedHandle_CustomView)
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  for k, v in pairs(self.RewardItemClickHandle) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for k, v in pairs(self.RewardDelegateTable) do
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(v)
  end
  self.RewardDelegateTable = {}
  self:ClearBind()
  for _, handler in pairs(self.RedDotTaskHandler) do
    if nil ~= self.RedDotUIModule then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(handler)
    end
  end
  self.RedDotUIModule = nil
  self.RedDotTaskHandler = {}
end

function c_UMG_TaskMain:OnShow()
  self:InputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  local InputSys = self:GetOtherSubModule("InputSystem")
  if nil ~= InputSys then
    InputSys:BindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.CloseTask, true, self, self.OnCloseTaskPress)
  end
end

function c_UMG_TaskMain:OnHidden()
  local InputSys = self:GetOtherSubModule("InputSystem")
  if nil ~= InputSys then
    InputSys:UnBindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.CloseTask, true, self)
  end
end

function c_UMG_TaskMain:RefreshTaskList()
  self:PlayAnimation("TaskList_Refresh")
  self:UpdateCustomView()
end

function c_UMG_TaskMain:RefreshDetailPanelInfo()
  self:PlayAnimation("TaskDetails_Refresh")
  self:SetWidgetLuaBindingLocalizedText("Btn_StopTrack_Text_Info_Text", 1500100861)
  local CurCustomViewInfo = self.CustomViewInfoList[self.CurSelectItemIndex]
  if nil == CurCustomViewInfo then
    _SP.Logger.LogWarn("c_UMG_TaskMain:RefreshDetailPanelInfo CurCustomViewInfo is nil,self.CurSelectItemIndex = %s", tostring(self.CurSelectItemIndex))
    return
  end
  local WidgetType = CurCustomViewInfo.WidgetType
  local TaskType = CurCustomViewInfo.TaskType
  local SetID = CurCustomViewInfo.SetID
  local TaskID = CurCustomViewInfo.TaskID
  if 1 == WidgetType then
    self:SetWidgetLuaBindingValue("WidgetSwitcher_TaskDetail_ActiveWidgetIndex", 1)
    local TaskSetConfig = self.ParentSubModule.SubSystems.TaskPanelSystem:GetTargetTaskSetConfig(SetID)
    if nil == TaskSetConfig then
      _SP.Logger.LogWarn("c_UMG_TaskMain:RefreshDetailPanelInfo SetID : %s setInfo is nil", SetID)
      return
    end
    self:SetWidgetLuaBindingLocalizedText("TextBlock_SetTitle_Text", TaskSetConfig.task_set_title)
    self:SetWidgetLuaBindingLocalizedText("TextBlock_SetName_Text", TaskSetConfig.task_set_name)
    self:SetWidgetLuaBindingLocalizedText("RichText_SetDesc_Text", TaskSetConfig.task_set_desc)
    local TaskTypeColor = self.TaskTypeColorList[TaskType]
    if TaskTypeColor then
      self:SetWidgetLuaBindingValue("TextBlock_SetTitle_ColorAndOpacity", TaskTypeColor)
    end
  else
    self:UpdateButtonState()
    self:UpdateTimeState()
    self:UpdateUnlockFunc()
    self:SetWidgetLuaBindingValue("WidgetSwitcher_TaskDetail_ActiveWidgetIndex", 0)
    local TaskUIConfig = self.TaskPanelSystem:GetTargetTaskUIConfig(TaskID, TaskType)
    local TaskNameID = TaskUIConfig.task_name
    local TaskDescID = TaskUIConfig.task_desc
    self:SetWidgetLuaBindingLocalizedText("Text_TaskName_Text", TaskNameID)
    self:SetWidgetLuaBindingLocalizedText("Text_Describe_Text", TaskDescID)
    if TaskUIConfig.SubregionID then
      self:SetWidgetLuaBindingValue("Text_AreaName_Text", self.TaskPanelSystem:GetSubregionName(TaskUIConfig.SubregionID))
    elseif TaskUIConfig.TaskAreaName then
      self:SetWidgetLuaBindingLocalizedText("Text_AreaName_Text", TaskUIConfig.TaskAreaName)
    else
      self:SetWidgetLuaBindingValue("Text_AreaName_Text", "")
    end
    self.TaskTargets = self.TaskPanelSystem:GetStepTargetInfoListByTaskID(TaskID, TaskType) or {}
    self.WidgetBP.UniFallView_Action:BP_SetListItems(#self.TaskTargets)
    if not self.TaskPanelSystem:CanSwitchTrackTask() then
      self:SetWidgetLuaBindingValue("Switcher_Task_Unlock_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetBinding.Switcher_Task_Unlock_ActiveWidgetIndex = 1
      self:SetWidgetLuaBindingLocalizedText("Txt_Unlock_Level_Text", 1500101056)
      if self.WidgetBP.Image_5 then
        self.WidgetBP.Image_5:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
      if self.WidgetBP.Button_UnLock_level then
        self.WidgetBP.Button_UnLock_level:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    elseif self.TaskPanelSystem:IsTaskNpcOccupied(TaskType, TaskID) and not self:IsTrackingCurSelectTask() then
      self:SetWidgetLuaBindingValue("Switcher_Task_Unlock_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetBinding.Switcher_Task_Unlock_ActiveWidgetIndex = 0
      self:SetWidgetLuaBindingLocalizedText("Txt_Unlock_NPC_Text", 1000012176)
    else
      self:SetWidgetLuaBindingValue("Switcher_Task_Unlock_Visibility", UE.ESlateVisibility.Hidden)
    end
    for k, v in pairs(self.RewardItemClickHandle) do
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
    self.RewardItemClickHandle = {}
    local TaskReward = _SP.UIManager.UIFunctionLibrary:GetDropRewardShow(TaskUIConfig.ui_reward_id) or {}
    local RewardCount = #TaskReward
    if 0 == RewardCount then
      _SP.Logger.LogFormat("c_UMG_TaskMain: TaskID : %s taskReward is nil", self:GetCurSelectTaskID())
      self:SetWidgetLuaBindingValue("Overlay_Reward_Visibility", UE.ESlateVisibility.Collapsed)
      self.WidgetBP.List_Reward:BP_SetListItems(0)
    else
      self:SetWidgetLuaBindingValue("Overlay_Reward_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      self.RewardList = {}
      for _, RewardInfo in ipairs(TaskReward) do
        local RewardParams = _SP.SPUtil.split(RewardInfo, "=")
        self.RewardList[#self.RewardList + 1] = {
          ItemID = tonumber(RewardParams[1]),
          ItemNum = tonumber(RewardParams[2])
        }
      end
      self.WidgetBP.List_Reward:BP_SetListItems(RewardCount)
    end
  end
end

function c_UMG_TaskMain:OnEntryInitialized_Action(DelegateID, Index, Widget)
  local TargetInfo = self.TaskTargets[Index + 1]
  if not TargetInfo then
    return
  end
  if Widget.TextBlock_ActionName then
    Widget.TextBlock_ActionName:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TargetInfo.TransID))
  end
  if Widget.Overlay_Multiple then
    if TargetInfo.bHideProgress then
      Widget.Overlay_Multiple:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      local bShowProgress = false
      if TargetInfo.MaxProgress > 1 and TargetInfo.DisplayActionID then
        bShowProgress = true
      elseif not TargetInfo.DisplayActionID then
        bShowProgress = true
      end
      if bShowProgress then
        if Widget.Txt_Num then
          Widget.Txt_Num:SetText(TargetInfo.CurProgress)
        end
        if Widget.Txt_Total_Num then
          Widget.Txt_Total_Num:SetText(TargetInfo.MaxProgress)
        end
        Widget.Overlay_Multiple:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      else
        Widget.Overlay_Multiple:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
      Widget.Txt_Split:SetText("/")
    end
  end
end

function c_UMG_TaskMain:UpdateButtonState()
  if self:GetCurSelectTaskType() == _SP.DataManager.DataEnumTypeConfig.GameTaskType.POITask then
    self:SetWidgetLuaBindingValue("Btn_StopTrack_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Btn_Track_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  if self.WidgetBP.Btn_Track then
    self.WidgetBP.Btn_Track:WBPSetDisable(false)
  end
  if self.WidgetBP.Btn_StopTrack then
    self.WidgetBP.Btn_StopTrack:WBPSetDisable(false)
  end
  if self:IsTrackingCurSelectTask() then
    self:SetWidgetLuaBindingLocalizedText("Btn_Track_Text_Info_Text", 1500100860)
    self:SetWidgetLuaBindingValue("Btn_Track_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Btn_StopTrack_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    if not self.TaskPanelSystem:CanSwitchTrackTask() and self.WidgetBP.Btn_StopTrack then
      self.WidgetBP.Btn_StopTrack:WBPSetDisable(true)
    end
  else
    self:SetWidgetLuaBindingLocalizedText("Btn_Track_Text_Info_Text", 1500100859)
    self:SetWidgetLuaBindingValue("Btn_Track_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Btn_StopTrack_Visibility", UE.ESlateVisibility.Collapsed)
    if not self.TaskPanelSystem:CanSwitchTrackTask() and self.WidgetBP.Btn_Track then
      self.WidgetBP.Btn_Track:WBPSetDisable(true)
    end
  end
end

function c_UMG_TaskMain:UpdateTimeState()
  self:SetWidgetLuaBindingValue("HorizontalBox_Time_Visibility", UE.ESlateVisibility.Collapsed)
  local bIsTimeLimit, StartTimeStr, EndTimeStr = self.TaskPanelSystem:IsTimeLimit(self:GetCurSelectTaskID())
  if not bIsTimeLimit then
    return
  end
  self:SetWidgetLuaBindingValue("HorizontalBox_Time_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  if self:IsTrackingCurSelectTask() then
    self:SetWidgetLuaBindingValue("Text_Time_Text", StartTimeStr .. " - " .. EndTimeStr)
    self.WidgetBP.Img_time:SetBrushTintColor(self.WidgetBP.TaskTimeImageColor[1])
  else
    local TipStr = _SP.MultiLanguageManager:GetLanguageTransData(1511002118)
    local LimitStr = table.concat({
      "<_H_Warn30>",
      StartTimeStr,
      " - ",
      EndTimeStr,
      "(",
      TipStr,
      ")</>"
    })
    self:SetWidgetLuaBindingValue("Text_Time_Text", LimitStr)
    self.WidgetBP.Img_time:SetBrushTintColor(self.WidgetBP.TaskTimeImageColor[2])
  end
end

function c_UMG_TaskMain:UpdateUnlockFunc()
  self:SetWidgetLuaBindingValue("Panel_NewFeature_Visibility", UE.ESlateVisibility.Collapsed)
  local TaskID, TaskType = self:GetCurSelectTaskID()
  local UnlockFeatureIDList = self.TaskPanelSystem:GetUnlockFeatureIDList(TaskType, TaskID)
  if not UnlockFeatureIDList or not next(UnlockFeatureIDList) then
    return
  end
  self:SetWidgetLuaBindingValue("Panel_NewFeature_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  local FeatureNameStr = ""
  for k, v in ipairs(UnlockFeatureIDList) do
    local FeatureNameID = self.TaskPanelSystem:GetFeatureNameIDByFeatureID(v)
    FeatureNameStr = FeatureNameStr .. _SP.MultiLanguageManager:GetLanguageTransData(FeatureNameID)
    if k ~= #UnlockFeatureIDList then
      FeatureNameStr = FeatureNameStr .. ","
    end
  end
  local TipStr = _SP.MultiLanguageManager:GetLanguageTransData(1000012219)
  TipStr = TipStr .. "<H_Yellow_30_A>" .. FeatureNameStr .. "</>"
  self:SetWidgetLuaBindingValue("Txt_NewFeature_Text", TipStr)
end

function c_UMG_TaskMain:TryTrackCurTask()
  self.TaskPanelSystem:SetCurTrackTask(self:GetCurSelectTaskType(), self:GetCurSelectTaskID())
end

function c_UMG_TaskMain:OnEntryInitialized_Reward(DelegateID, ItemIndex, Widget)
  local Index = ItemIndex + 1
  if not Widget then
    return
  end
  self.RewardItemClickHandle[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnRewardItemClicked, Index)
  local ID = self.RewardList[Index].ItemID
  local Num = self.RewardList[Index].ItemNum
  local args = {
    bShowMarkers = false,
    bShowItemNum = true,
    bShowSatiety = false,
    Num = Num
  }
  self.RewardDelegateTable[#self.RewardDelegateTable + 1] = _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, ID, Num, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Comsumables, true)
end

function c_UMG_TaskMain:OnEntryReleased_Reward(DelegateID, Index)
  if self.RewardItemClickHandle[Index + 1] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.RewardItemClickHandle[Index + 1])
    self.RewardItemClickHandle[Index + 1] = nil
  end
end

function c_UMG_TaskMain:OnLoadIcon(IconObject, ImgWidget, ImgWidgetIconName)
  if ImgWidget then
    ImgWidget[ImgWidgetIconName]:SetBrushFromTexture(IconObject)
  end
end

function c_UMG_TaskMain:ClearBind()
  for _, HandleList in pairs(self.WidgetHandleMap) do
    for _, Handle in pairs(HandleList) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
    end
  end
  self.WidgetHandleMap = {}
end

function c_UMG_TaskMain:UpdateCustomView()
  self:ClearBind()
  self.CustomViewInfoList = {}
  self.TaskIDToItemIndex = {}
  self.TaskIDToItemIndex_POI = {}
  self.SetStateMap = {}
  local TaskGroup = self.TaskPanelSystem:GetCurShowTaskGroup()
  if not TaskGroup or 0 == _SP.SPUtil.CountTableNum(TaskGroup) then
    self:SetWidgetLuaBindingValue("WidgetSwitcher_Content_ActiveWidgetIndex", 1)
    self:PlayAnimation("EmptyIn")
    return
  else
    self:SetWidgetLuaBindingValue("WidgetSwitcher_Content_ActiveWidgetIndex", 0)
  end
  local TempTaskTypeList = {}
  for TaskType, OneGroup in pairs(TaskGroup) do
    TempTaskTypeList[#TempTaskTypeList + 1] = TaskType
  end
  self.CurSelectItemIndex = 0
  local DisplayOrderConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskPanel_DisplayOrderTable, 1)
  local DisplayOrderList = DisplayOrderConfig.DisplayOrder or {}
  local SelectTaskID, TrackTaskID
  local bIsPOITask = false
  table.sort(TempTaskTypeList, function(a, b)
    local Index_A = 10
    local Index_B = 10
    for index, TaskType in pairs(DisplayOrderList) do
      if TaskType == a then
        Index_A = index
      end
      if TaskType == b then
        Index_B = index
      end
    end
    return Index_A < Index_B
  end)
  local WidgetTypeList = {}
  for _, TaskType in pairs(TempTaskTypeList) do
    local SetMap = TaskGroup[TaskType]
    local TempSetIDList = {}
    self.SetStateMap[TaskType] = {}
    for SetID, TaskList in pairs(SetMap) do
      TempSetIDList[#TempSetIDList + 1] = SetID
    end
    table.sort(TempSetIDList)
    self.CustomViewInfoList[#self.CustomViewInfoList + 1] = {WidgetType = 0, TaskType = TaskType}
    WidgetTypeList[#WidgetTypeList + 1] = 0
    for _, SetID in pairs(TempSetIDList) do
      local TaskList = SetMap[SetID]
      if SetID > 0 then
        self.SetStateMap[TaskType][SetID] = true
        self.CustomViewInfoList[#self.CustomViewInfoList + 1] = {
          WidgetType = 1,
          TaskType = TaskType,
          SetID = SetID
        }
        WidgetTypeList[#WidgetTypeList + 1] = 1
      end
      for _, TaskID in pairs(TaskList) do
        if not SelectTaskID then
          SelectTaskID = TaskID
          bIsPOITask = TaskType == _SP.DataManager.DataEnumTypeConfig.GameTaskType.POITask
        end
        if not TrackTaskID and TaskID == self.TaskPanelSystem:GetCurTrackTaskID(TaskType) then
          TrackTaskID = TaskID
          bIsPOITask = TaskType == _SP.DataManager.DataEnumTypeConfig.GameTaskType.POITask
        end
        self.CustomViewInfoList[#self.CustomViewInfoList + 1] = {
          WidgetType = 2,
          TaskType = TaskType,
          SetID = SetID,
          TaskID = TaskID
        }
        if TaskType == _SP.DataManager.DataEnumTypeConfig.GameTaskType.POITask then
          self.TaskIDToItemIndex_POI[TaskID] = #self.CustomViewInfoList
        else
          self.TaskIDToItemIndex[TaskID] = #self.CustomViewInfoList
        end
        WidgetTypeList[#WidgetTypeList + 1] = 2
      end
    end
  end
  if TrackTaskID then
    SelectTaskID = TrackTaskID
  end
  if self.bFirstIn then
    self.bFirstIn = false
    local JumpTaskInfo = self.TaskPanelSystem:GetJumpTaskInfo()
    if JumpTaskInfo then
      local TaskType = JumpTaskInfo.TaskType
      local TaskIDList = JumpTaskInfo.TaskIDList
      local ToastTransID = JumpTaskInfo.ToastTransID
      local bShouldPopup = true
      if TaskType and TaskGroup[TaskType] then
        local SetMap = TaskGroup[TaskType] or {}
        local TempSetIDList = {}
        for SetID, TaskList in pairs(SetMap) do
          TempSetIDList[#TempSetIDList + 1] = SetID
        end
        table.sort(TempSetIDList)
        if TempSetIDList[1] and SetMap[TempSetIDList[1]][1] then
          SelectTaskID = SetMap[TempSetIDList[1]][1]
          bIsPOITask = TaskType == _SP.DataManager.DataEnumTypeConfig.GameTaskType.POITask
          if 0 == #TaskIDList then
            bShouldPopup = false
          end
        end
      end
      for _, TaskID in ipairs(TaskIDList) do
        if self.TaskIDToItemIndex[TaskID] then
          SelectTaskID = TaskID
          bIsPOITask = false
          bShouldPopup = false
          break
        elseif self.TaskIDToItemIndex_POI[TaskID] then
          SelectTaskID = TaskID
          bIsPOITask = true
          bShouldPopup = false
          break
        end
      end
      if bShouldPopup then
        local PopupModule = self:GetOtherSubModule("Popup")
        if nil ~= PopupModule then
          PopupModule:ShowToastWidgetByID(ToastTransID)
        end
      end
    end
  end
  for k, redPointHandler in pairs(self.RedDotTaskHandler) do
    if nil ~= self.RedDotUIModule then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(redPointHandler)
      self.RedDotTaskHandler[k] = nil
    end
  end
  self:SelectTaskByTaskID(SelectTaskID, bIsPOITask)
  self.WidgetBP.CustomView_Task:SetEntryList(WidgetTypeList)
  if self.CurSelectItemIndex then
    self.WidgetBP.CustomView_Task:BP_SetSelectedItem(self.CurSelectItemIndex - 1)
  end
  self:ScrollSelectItemIntoView()
end

function c_UMG_TaskMain:OnEntryInitialized_CustomView(DelegateID, Index, Widget)
  local CustomViewInfo = self.CustomViewInfoList[Index + 1]
  if not CustomViewInfo then
    return
  end
  if 0 == CustomViewInfo.WidgetType then
    self:InitTopView(Widget, CustomViewInfo.TaskType)
  elseif 1 == CustomViewInfo.WidgetType then
    self:InitSetView(Widget, CustomViewInfo.TaskType, CustomViewInfo.SetID, Index)
  elseif 2 == CustomViewInfo.WidgetType then
    self:InitTaskView(Widget, CustomViewInfo.TaskType, CustomViewInfo.SetID, Index, CustomViewInfo.TaskID)
    if self.RedDotUIModule ~= nil then
      if self.RedDotUIModule:IsRedDotActive(RedDotCfgType.TaskPanel_Item, CustomViewInfo.TaskID) then
        if self.CurSelectItemIndex == Index + 1 then
          self.RedDotUIModule:MarkDynamicRedDotRead(RedDotCfgType.TaskPanel_Item, {
            CustomViewInfo.TaskID
          })
        else
          self.RedDotTaskHandler[Index] = self.RedDotUIModule:RegisterRedDotWidget(RedDotCfgType.TaskPanel_Item, Widget.RedPoint, CustomViewInfo.TaskID)
        end
      end
      local RedPointDynamicInfos = {
        {
          RedDotConfigType = RedDotCfgType.TaskPanel_Tab,
          DynamicId = CustomViewInfo.TaskType
        },
        {
          RedDotConfigType = RedDotCfgType.TaskPanel_Item,
          DynamicId = CustomViewInfo.TaskID
        }
      }
      self.RedDotUIModule:AddMultiLayerDynamicRedDotNode(RedPointDynamicInfos)
    end
  end
end

function c_UMG_TaskMain:OnEntryReleased_CustomView(DelegateID, Index, Widget)
  if Widget and self.WidgetHandleMap[Widget] then
    for _, Handle in pairs(self.WidgetHandleMap[Widget]) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
    end
    self.WidgetHandleMap[Widget] = nil
  end
  local CustomViewInfo = self.CustomViewInfoList[Index + 1]
  if not CustomViewInfo then
    return
  end
  if 2 == CustomViewInfo.WidgetType and nil ~= self.RedDotTaskHandler[Index] and nil ~= self.RedDotUIModule then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotTaskHandler[Index])
    self.RedDotTaskHandler[Index] = nil
  end
end

function c_UMG_TaskMain:ScrollSelectItemIntoView()
  if self.CurSelectItemIndex then
    local TopItemIndex = self.CurSelectItemIndex
    for i = self.CurSelectItemIndex, 1, -1 do
      local CurCustomViewInfo = self.CustomViewInfoList[i]
      if not CurCustomViewInfo then
        break
      end
      if 0 == CurCustomViewInfo.WidgetType or 6 == self.CurSelectItemIndex - i then
        TopItemIndex = i
        break
      elseif 1 == CurCustomViewInfo.WidgetType then
        TopItemIndex = i
      end
    end
    self.WidgetBP.CustomView_Task:BP_ScrollItemIntoTop(TopItemIndex - 1)
  else
    self.WidgetBP.CustomView_Task:BP_ScrollToTop()
  end
end

function c_UMG_TaskMain:InitTopView(Widget, TaskType)
  local TaskTypeConfig = self.TaskPanelSystem:GetTargetTaskTypeConfig(TaskType)
  local TaskTypeName = _SP.MultiLanguageManager:GetLanguageTransData(TaskTypeConfig.task_type_name)
  Widget.TextBlock_TaskType:SetText(TaskTypeName)
  local TaskTypeConfig = self:GetConfig_TaskPanelTaskType(TaskType)
  local BgPath = TaskTypeConfig.TopBgPath
  local IconPath = TaskTypeConfig.TopIconPath
  self.TaskPanelSystem:LoadIcon(BgPath, self, self.OnLoadIcon, Widget, "Img_Top_Type")
  self.TaskPanelSystem:LoadIcon(IconPath, self, self.OnLoadIcon, Widget, "Img_Task_Type")
end

function c_UMG_TaskMain:InitSetView(Widget, TaskType, SetID, Index)
  local TaskSetName = ""
  local TaskSetConfig = self.TaskPanelSystem:GetTargetTaskSetConfig(SetID)
  if nil ~= TaskSetConfig then
    TaskSetName = _SP.MultiLanguageManager:GetLanguageTransData(TaskSetConfig.task_set_name)
  end
  Widget.Text_TaskSetName_W:SetText(TaskSetName)
  Widget.Text_TaskSetName_B:SetText(TaskSetName)
  local bSetExpanded = self.SetStateMap and self.SetStateMap[TaskType] and self.SetStateMap[TaskType][SetID]
  if not bSetExpanded then
    Widget.Arrow_W:SetRenderTransformAngle(0)
    Widget.Arrow_B:SetRenderTransformAngle(0)
  else
    Widget.Arrow_W:SetRenderTransformAngle(180)
    Widget.Arrow_B:SetRenderTransformAngle(180)
  end
  if Index + 1 == self.CurSelectItemIndex then
    self:OnSelectSet(Widget, true)
  else
    self:OnSelectSet(Widget, false)
  end
  local TaskTypeConfig = self:GetConfig_TaskPanelTaskType(TaskType)
  self.TaskPanelSystem:LoadIcon(TaskTypeConfig.LinePath, self, self.OnLoadIcon, Widget, "Img_Type_Line")
  Widget.Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
  if not self.WidgetHandleMap[Widget] then
    self.WidgetHandleMap[Widget] = {}
    self.WidgetHandleMap[Widget][#self.WidgetHandleMap[Widget] + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_PullDown.OnClicked, self, self.OnTaskSetClicked, Widget)
    self.WidgetHandleMap[Widget][#self.WidgetHandleMap[Widget] + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_PullDown.OnHovered, self, self.OnTaskSetHover, Widget)
    self.WidgetHandleMap[Widget][#self.WidgetHandleMap[Widget] + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_PullDown.OnUnhovered, self, self.OnTaskSetUnhover, Widget)
    self.WidgetHandleMap[Widget][#self.WidgetHandleMap[Widget] + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Arrow.OnClicked, self, self.OnTaskSetExpandClicked, Widget)
  end
end

function c_UMG_TaskMain:UpdateTaskTabAreaName(Widget, TaskType, TaskID)
  if not self.TaskPanelSystem then
    return
  end
  local TaskUIConfig = self.TaskPanelSystem:GetTargetTaskUIConfig(TaskID, TaskType)
  if not TaskUIConfig then
    return
  end
  local bShowSetAreaName = true
  if self.TaskPanelSystem:GetCurTrackTaskID(TaskType) == TaskID then
    Widget.Img_Nav_Type:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Img_Tracking_Circle_W:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Img_Tracking_Circle_B:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.Img_Nav_Type:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Img_Tracking_Circle_W:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Img_Tracking_Circle_B:SetVisibility(UE.ESlateVisibility.Collapsed)
    if self.TaskPanelSystem:IsTaskNpcOccupied(TaskType, TaskID) then
      bShowSetAreaName = false
      Widget.Switcher_Icon:SetActiveWidgetIndex(1)
      Widget.TextBlock_AreaName:SetText("<H_Yellow34_F>" .. _SP.MultiLanguageManager:GetLanguageTransData(1000012174) .. "</>")
    end
  end
  if bShowSetAreaName then
    Widget.Switcher_Icon:SetActiveWidgetIndex(0)
    if TaskUIConfig.SubregionID then
      Widget.TextBlock_AreaName:SetText(self.TaskPanelSystem:GetSubregionName(TaskUIConfig.SubregionID))
    elseif TaskUIConfig.TaskAreaName then
      Widget.TextBlock_AreaName:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TaskUIConfig.TaskAreaName))
    else
      Widget.TextBlock_AreaName:SetText("")
    end
  end
end

function c_UMG_TaskMain:InitTaskView(Widget, TaskType, SetID, Index, TaskID)
  local TaskUIConfig = self.TaskPanelSystem:GetTargetTaskUIConfig(TaskID, TaskType)
  if not TaskUIConfig then
    return
  end
  local TaskName = ""
  if TaskUIConfig then
    TaskName = _SP.MultiLanguageManager:GetLanguageTransData(TaskUIConfig.task_name)
    Widget.Text_TaskName:SetText(TaskName)
  end
  Widget.TextBlock_Dis:SetText("")
  local TaskTargets = self.TaskPanelSystem:GetStepTargetInfoListByTaskID(TaskID, TaskType)
  if _SP.SPUtil.CountTableNum(TaskTargets) > 0 then
    local DisActionID = TaskTargets[1].DisplayActionID
    for index, TargetInfo in ipairs(TaskTargets) do
      if not TargetInfo.bIsFinished then
        DisActionID = TargetInfo.DisplayActionID
        break
      end
    end
    local DisString = self.TaskPanelSystem:GetNavDis(DisActionID, TaskType)
    if nil ~= DisString then
      Widget.TextBlock_Dis:SetText(string.format("%dm", DisString))
    end
  end
  local UnlockFeatureIDList = self.TaskPanelSystem:GetUnlockFeatureIDList(TaskType, TaskID)
  if not UnlockFeatureIDList or not next(UnlockFeatureIDList) then
    Widget.Panel_NewFeature:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.RedPoint:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.Panel_NewFeature:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.RedPoint:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Txt_NewFeature:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1000012218))
  end
  if Index + 1 == self.CurSelectItemIndex then
    self:OnSelectTask(Widget, true)
  else
    self:OnSelectTask(Widget, false)
  end
  self:UpdateTaskTabAreaName(Widget, TaskType, TaskID)
  local TaskTypeConfig = self:GetConfig_TaskPanelTaskType(TaskType)
  local TypePath = TaskTypeConfig.LeftDecorationPath
  local IconTypePath = ""
  local TaskTypeUIConfig = self.TaskPanelSystem:GetTargetTaskTypeConfig(TaskType)
  if TaskTypeUIConfig then
    IconTypePath = TaskTypeUIConfig.task_type_icon
  end
  self.TaskPanelSystem:LoadIcon(TypePath, self, self.OnLoadIcon, Widget, "Img_Left_Type")
  self.TaskPanelSystem:LoadIcon(IconTypePath, self, self.OnLoadIcon, Widget, "Img_Nav_Type")
  Widget.Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
  if not self.WidgetHandleMap[Widget] then
    self.WidgetHandleMap[Widget] = {}
    self.WidgetHandleMap[Widget][#self.WidgetHandleMap[Widget] + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Click.OnClicked, self, self.OnTaskClicked, Widget, TaskID)
    self.WidgetHandleMap[Widget][#self.WidgetHandleMap[Widget] + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Click.OnHovered, self, self.OnTaskHover, Widget)
    self.WidgetHandleMap[Widget][#self.WidgetHandleMap[Widget] + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Click.OnUnhovered, self, self.OnTaskUnhover, Widget)
  end
end

function c_UMG_TaskMain:SelectItem(ItemIndex)
  if not ItemIndex then
    return false
  end
  if self.CurSelectItemIndex == ItemIndex then
    return false
  end
  if self.CurSelectItemIndex then
    local PrevCustomViewInfo = self.CustomViewInfoList[self.CurSelectItemIndex]
    if PrevCustomViewInfo then
      local Widget = self.WidgetBP.CustomView_Task:GetEntryWidgetFromItem(self.CurSelectItemIndex - 1)
      if Widget then
        if 1 == PrevCustomViewInfo.WidgetType then
          self:OnSelectSet(Widget, false, true)
        elseif 2 == PrevCustomViewInfo.WidgetType then
          self:OnSelectTask(Widget, false, true)
        end
      end
    end
  end
  self.CurSelectItemIndex = ItemIndex
  local CurCustomViewInfo = self.CustomViewInfoList[self.CurSelectItemIndex]
  local Widget = self.WidgetBP.CustomView_Task:GetEntryWidgetFromItem(self.CurSelectItemIndex - 1)
  if Widget and CurCustomViewInfo then
    if 1 == CurCustomViewInfo.WidgetType then
      self:OnSelectSet(Widget, true, true)
    elseif 2 == CurCustomViewInfo.WidgetType then
      self:OnSelectTask(Widget, true, true)
    end
    self.WidgetBP.CustomView_Task:BP_SetSelectedItem(self.CurSelectItemIndex - 1)
  end
  self:RefreshDetailPanelInfo()
  if self.RedDotUIModule ~= nil and CurCustomViewInfo and nil ~= CurCustomViewInfo.TaskID then
    self.RedDotUIModule:MarkDynamicRedDotRead(RedDotCfgType.TaskPanel_Item, {
      CurCustomViewInfo.TaskID
    })
  end
  return true
end

function c_UMG_TaskMain:SelectTaskByTaskID(TaskID, bIsPOITask)
  local ItemIndex = self.TaskIDToItemIndex[TaskID]
  if bIsPOITask then
    ItemIndex = self.TaskIDToItemIndex_POI[TaskID]
  end
  self:SelectItem(ItemIndex)
end

function c_UMG_TaskMain:OnSelectSet(Widget, bSelect, bPlayAnimation)
  if not Widget or not Widget.WS_NameColor then
    return
  end
  if bSelect then
    Widget.Panel_Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Button_BlockClick:SetVisibility(UE.ESlateVisibility.Visible)
    Widget.WS_NameColor:SetActiveWidgetIndex(1)
    Widget:StopAnimation(Widget.Anim_TaskTab_Unchoose)
    if bPlayAnimation then
      Widget:PlayAnimation(Widget.Anim_TaskTab_Choose)
    else
      Widget:PlayAnimation(Widget.Anim_TaskTab_Choose, Widget.Anim_TaskTab_Choose:GetEndTime() - 0.02)
    end
  else
    Widget.Panel_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Button_BlockClick:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.WS_NameColor:SetActiveWidgetIndex(0)
    Widget:StopAnimation(Widget.Anim_TaskTab_Choose)
    Widget:StopAnimation(Widget.Anim_TaskTab_Unchoose)
    if bPlayAnimation then
      Widget:PlayAnimation(Widget.Anim_TaskTab_Unchoose)
    else
      Widget:PlayAnimation(Widget.Anim_TaskTab_Unchoose, Widget.Anim_TaskTab_Unchoose:GetEndTime() - 0.02)
    end
  end
end

function c_UMG_TaskMain:OnSelectTask(Widget, bSelect, bPlayAnim)
  if not Widget or not Widget.WS_TaskSelect then
    return
  end
  if bSelect then
    Widget.WS_TaskSelect:SetActiveWidgetIndex(1)
    Widget.Img_Arrow:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local LinearColor = UE.FLinearColor(0, 0, 0, 1)
    local SlateColor = UE.FSlateColor()
    SlateColor.SpecifiedColor = LinearColor
    Widget.Text_TaskName:SetColorAndOpacity(SlateColor)
    if bPlayAnim then
      Widget:PlayAnimation(Widget.Select_In)
    else
      Widget:PlayAnimation(Widget.Select_In, Widget.Select_In:GetEndTime() - 0.02)
    end
  else
    Widget.Img_Arrow:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.WS_TaskSelect:SetActiveWidgetIndex(0)
    local LinearColor = UE.FLinearColor(1, 1, 1, 1)
    local SlateColor = UE.FSlateColor()
    SlateColor.SpecifiedColor = LinearColor
    Widget.Text_TaskName:SetColorAndOpacity(SlateColor)
    Widget:PlayAnimationTimeRange(Widget.Select_In, Widget.Select_In:GetEndTime() - 0.02, 0, 1, UE.EUMGSequencePlayMode.Reverse)
  end
  Widget:SetSelectColor(bSelect)
end

function c_UMG_TaskMain:OnTaskClicked(DelegateID, Widget, TaskID)
  local Index = self.WidgetBP.CustomView_Task:GetWidgetIndex(Widget)
  if self:SelectItem(Index + 1) then
  end
end

function c_UMG_TaskMain:OnTaskHover(DelegateID, Widget)
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    return
  else
    Widget.Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_TaskMain:OnTaskUnhover(DelegateID, Widget)
end

function c_UMG_TaskMain:OnTaskSetClicked(DelegateID, Widget)
  local Index = self.WidgetBP.CustomView_Task:GetWidgetIndex(Widget)
  if self:SelectItem(Index + 1) then
  end
end

function c_UMG_TaskMain:OnTaskSetExpandClicked(DelegateID, Widget)
  local Index = self.WidgetBP.CustomView_Task:GetWidgetIndex(Widget)
  local CurCustomViewInfo = self.CustomViewInfoList[Index + 1]
  if not CurCustomViewInfo then
    return
  end
  local SetID = CurCustomViewInfo.SetID
  local TaskType = CurCustomViewInfo.TaskType
  if not self.SetStateMap then
    self.SetStateMap = {}
  end
  if not self.SetStateMap[TaskType] then
    self.SetStateMap[TaskType] = {}
  end
  if Widget then
    self.SetStateMap[TaskType][SetID] = not self.SetStateMap[TaskType][SetID]
    if self.SetStateMap[TaskType][SetID] then
      Widget.Arrow_W:SetRenderTransformAngle(180)
      Widget.Arrow_B:SetRenderTransformAngle(180)
    else
      Widget.Arrow_W:SetRenderTransformAngle(0)
      Widget.Arrow_B:SetRenderTransformAngle(0)
    end
    local ChildTaskIDList = self.TaskPanelSystem:GetTaskListFromSetID(SetID, TaskType)
    for _, TaskID in pairs(ChildTaskIDList) do
      local ItemIndex = self.TaskIDToItemIndex[TaskID]
      if not self.SetStateMap[TaskType][SetID] then
        self.WidgetBP.CustomView_Task:SetItemIsVisible(ItemIndex - 1, false)
      else
        self.WidgetBP.CustomView_Task:SetItemIsVisible(ItemIndex - 1, true)
      end
    end
  end
end

function c_UMG_TaskMain:OnTaskSetHover(DelegateID, Widget)
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    return
  end
  Widget.Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_TaskMain:OnTaskSetUnhover(DelegateID, Widget)
end

function c_UMG_TaskMain:OnRewardItemClicked(DelegateID, DataIndex)
  if not self.PopupSystem then
    return
  end
  local ItemListIds = {}
  for _, ItemInfo in pairs(self.RewardList) do
    ItemListIds[#ItemListIds + 1] = ItemInfo.ItemID
  end
  local args = {ItemListIds = ItemListIds, CurClickIndex = DataIndex}
  self.PopupSystem:OnShowPropsTips(args)
end

function c_UMG_TaskMain:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if not bIsTrigger then
    return
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_X then
    self:Gamepad_XClick()
    return true
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_Y then
    self:Gamepad_YClick()
    return true
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_View then
    if self.WidgetBinding.Btn_ClueBoard_Visibility == UE.ESlateVisibility.SelfHitTestInvisible then
      self:BindEvent_Btn_ClueBoard_ButtonClickedEvent()
      return true
    end
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LS and 0 ~= self.WidgetBP.List_Reward:GetListItems() and self:GetCurSelectTaskID() then
    self:OnRewardItemClicked(0, 1)
    return true
  end
end

function c_UMG_TaskMain:OnCloseTaskPress()
  if _SP.UIManager:GetCurrentNavigationUserWidgetID() == self.ControllerID then
    self.ParentSubModule:TryExitSystem()
  end
end

function c_UMG_TaskMain:Gamepad_XClick()
  if self:GetCurSelectTaskType() == _SP.DataManager.DataEnumTypeConfig.GameTaskType.POITask then
    return
  end
  if self:IsTrackingCurSelectTask() then
    self:BindEvent_Btn_StopTrack_ButtonClickedEvent()
  end
end

function c_UMG_TaskMain:Gamepad_YClick()
  if self:GetCurSelectTaskType() == _SP.DataManager.DataEnumTypeConfig.GameTaskType.POITask then
    return
  end
  local TaskID, TaskType = self:GetCurSelectTaskID()
  if TaskID then
    self:BindEvent_Btn_Track_ButtonClickedEvent()
  end
end

function c_UMG_TaskMain:GetConfig_TaskPanelTaskType(TaskType)
  if 0 == TaskType then
    return nil
  end
  local TaskTypeConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskPanel_TaskTypeTable, TaskType)
  if TaskTypeConfig then
    return TaskTypeConfig
  end
end

function c_UMG_TaskMain:GetCurSelectTaskID()
  local CurCustomViewInfo = self.CustomViewInfoList[self.CurSelectItemIndex]
  if not CurCustomViewInfo or not CurCustomViewInfo.TaskID then
    return nil
  end
  return CurCustomViewInfo.TaskID, CurCustomViewInfo.TaskType
end

function c_UMG_TaskMain:GetCurSelectTaskType()
  local CurCustomViewInfo = self.CustomViewInfoList[self.CurSelectItemIndex]
  if not CurCustomViewInfo then
    return nil
  end
  return CurCustomViewInfo.TaskType
end

function c_UMG_TaskMain:IsTrackingCurSelectTask()
  local CurCustomViewInfo = self.CustomViewInfoList[self.CurSelectItemIndex]
  if not CurCustomViewInfo then
    return false
  end
  if CurCustomViewInfo.TaskID then
    return CurCustomViewInfo.TaskID == self.TaskPanelSystem:GetCurTrackTaskID(CurCustomViewInfo.TaskType)
  end
  return false
end

function c_UMG_TaskMain:BindEvent_Btn_Track_ButtonClickedEvent()
  if self.TaskPanelSystem:CanSwitchTrackTask() then
    local TaskID, TaskType = self:GetCurSelectTaskID()
    if not self:IsTrackingCurSelectTask() and self.TaskPanelSystem:IsTaskNpcOccupied(TaskType, TaskID) then
      self:PopupNpcOccupied()
      return
    end
    self:TryTrackCurTask()
  elseif not self:IsTrackingCurSelectTask() then
    local PopupModule = self:GetOtherSubModule("Popup")
    if PopupModule then
      PopupModule:ShowToastWidgetByID(1500101056)
    end
  end
  if self:IsTrackingCurSelectTask() then
    self.ParentSubModule:TryExitToHUD()
  end
end

function c_UMG_TaskMain:PopupNpcOccupied()
  if not self.PopupSystem then
    return
  end
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1000100014)
  args.content = _SP.MultiLanguageManager:GetLanguageTransData(1000012175)
  args.luaObject = self
  args.confirmCallBack = self.TryTrackCurTask
  args.cancelCallBack = self.DoNothing
  self.PopupSystem:OnOpenDialog(args)
end

function c_UMG_TaskMain:DoNothing()
end

function c_UMG_TaskMain:BindEvent_Btn_StopTrack_ButtonClickedEvent()
  if not self.TaskPanelSystem:CanSwitchTrackTask() then
    local PopupModule = self:GetOtherSubModule("Popup")
    if PopupModule then
      PopupModule:ShowToastWidgetByID(1500101056)
    end
    return
  end
  self.TaskPanelSystem:SetCurTrackTask(self:GetCurSelectTaskType())
end

function c_UMG_TaskMain:TryUpdateNoTrackTaskView(TaskID, PrevTaskID)
  local TaskID, TaskType = self:GetCurSelectTaskID()
  if not TaskID or TaskType == _SP.DataManager.DataEnumTypeConfig.GameTaskType.POITask then
    return
  end
  if PrevTaskID and self.TaskIDToItemIndex and self.TaskIDToItemIndex[PrevTaskID] then
    local ItemIndex = self.TaskIDToItemIndex[PrevTaskID]
    local Widget = self.WidgetBP.CustomView_Task:GetEntryWidgetFromItem(ItemIndex - 1)
    if Widget then
      Widget.Img_Nav_Type:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Img_Tracking_Circle_W:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Img_Tracking_Circle_B:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  if self:IsTrackingCurSelectTask() then
    local Widget = self.WidgetBP.CustomView_Task:GetEntryWidgetFromItem(self.CurSelectItemIndex - 1)
    if Widget then
      self:UpdateTaskTabAreaName(Widget, TaskType, TaskID)
      self:SetWidgetLuaBindingValue("Switcher_Task_Unlock_Visibility", UE.ESlateVisibility.Hidden)
    end
  end
  self:UpdateButtonState()
end

function c_UMG_TaskMain:BindEvent_Btn_ClueBoard_ButtonClickedEvent()
  _SP.SystemFunctionController:ExecuteSystemJump(12601, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
end

function c_UMG_TaskMain:InputDeviceChanged(InputType)
  self.WidgetBP.Btn_ClueBoard.UMG_InputPrompt:SetVisibility(2 == InputType and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self.WidgetBP.Btn_ClueBoard.Image_Icon:SetVisibility(2 == InputType and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
end

return c_UMG_TaskMain
