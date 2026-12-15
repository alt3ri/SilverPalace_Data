local c_UMG_DetectiveGuide_DailyActive_Main_New = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local ProgressSpeed = 0.5
local MaxCurActivityValue = 100
local ProgressRewardValues = {
  0.2,
  0.4,
  0.6,
  0.8,
  1
}
local BtnRewardBaseName = "DailyActive_Reward_"
local ProgressRedDotType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.DailyActivity_ProgressReward
local ActiveStatus = {
  Unfinished = 1,
  Completed = 2,
  Claimed = 3
}

function c_UMG_DetectiveGuide_DailyActive_Main_New:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Img_Pro_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Pro_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Pro_DailyActive_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Pro_DailyActive_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Time_SPRich_Time_Number_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    DailyActive_Reward_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    DailyActive_Reward_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    DailyActive_Reward_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    DailyActive_Reward_2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    DailyActive_Reward_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    DailyActive_Reward_3_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    DailyActive_Reward_4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    DailyActive_Reward_4_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    DailyActive_Reward_5_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    DailyActive_Reward_5_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CanReceive_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanReceive_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  self.BindHandler = {}
  self.CurveTime = 0
  self.BasePercentValue = 0
  self.DisplayedProgressValue = 0
  self.WidgetBinding.Pro_DailyActive_Percent = 0
  self.WidgetBinding.CanReceive_RenderOpacity = 0
  self.TargetProgressValue = 0
  self.CanReceiveShow = false
  self.IsInitialDisplayReady = false
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.DailyMissionsModule = self:GetOtherSubModule("DailyMissions")
  self.DailyActivitySys = self.ParentSubModule:GetSubModuleSystem("DetectiveGuideDailyActivity")
  self.IsDailyActivitySystemEventBound = false
  self:BindDailyActivitySystemEvent()
  self:BindOnEntryInitialized()
  self.RewardCollectionStatus = {}
  self.ClaimedRewardIndexMap = {}
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:BindDailyActive_Reward_RedPoint()
  if not self.RedDotUIModule then
    _SP.Logger.LogError("BindDailyActive_Reward_RedPoint: RedDotUI submodule not found!")
    return
  end
  local rewardList = self.DailyActivitySys:GetDailyRewardInfoList()
  if not rewardList or 0 == #rewardList then
    return
  end
  self.RedDotWidgetRegisterIDTable = self.RedDotWidgetRegisterIDTable or {}
  for i = 1, #rewardList do
    local widget = self.WidgetBP[BtnRewardBaseName .. i]
    if widget and widget.UMG_RedDot and not self.RedDotWidgetRegisterIDTable[i] then
      local regID = self.RedDotUIModule:RegisterRedDotWidget(ProgressRedDotType, widget.UMG_RedDot, rewardList[i].ID)
      if regID then
        self.RedDotWidgetRegisterIDTable[i] = regID
      end
    end
  end
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:OnUnInitialize()
  self:UnBindDailyActivitySystemEvent()
  self:ClearItemInitialized()
  self:UnAllRegisterRedPointInfo()
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:UnAllRegisterRedPointInfo()
  if self.RedDotUIModule and self.RedDotWidgetRegisterIDTable then
    for _, regID in pairs(self.RedDotWidgetRegisterIDTable) do
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(regID)
    end
    self.RedDotWidgetRegisterIDTable = nil
  end
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:OnShow()
  self:BindDailyActivitySystemEvent()
  self.OldRestTime = 0
  self.FirstOpen = true
  self.NextRewardIndex = 1
  self.ServerRefreshTime = _SP.GameTimeClockSystem:GetDayRefreshTimestamp()
  if self.DailyActivitySys then
    self.DailyActivitySys:UpdateDailyMissionsInfoList()
    if self.DailyActivitySys.SyncDailyRewardInfoList then
      self.DailyActivitySys:SyncDailyRewardInfoList(true)
    end
  end
  self:BindQuickTick()
  self:UpdateOpenShowProgress()
  self:RefreshTaskItemList()
  self:UpdateRewardItemList()
  self:UpdateCountdown()
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:OnHidden()
  self:UnBindQuickTick()
  self.BasePercentValue = self.TargetProgressValue
  self.DisplayedProgressValue = self.TargetProgressValue
  self.WidgetBinding.Pro_DailyActive_Percent = self.TargetProgressValue / MaxCurActivityValue
  self.WidgetBinding.Txt_Title_Text = tostring(self.TargetProgressValue)
  if self.AudioAt2DHendle then
    _SP.AudioUtil.StopPlayAudio(self.AudioAt2DHendle)
    _SP.AudioUtil.PlayAudioAt2DSync(14505)
    self.AudioAt2DHendle = nil
  end
  self.WidgetBP:StopAnimation(self.WidgetBP.Collect_FirstTime)
  self.WidgetBP:StopAnimation(self.WidgetBP.Collect)
  self:FastProgressAnimStart()
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:DisplayActiveTasksClaimEffect(InIndex)
  local Widget = self.WidgetBP.List_Task:GetEntryWidgetFromItem(InIndex or 0)
  if not Widget then
    return
  end
  self.TargetCenter = self:CalculationCenterPoint(self.WidgetBP.FlyStarPoint)
  self.StartCenter = self:CalculationCenterPoint(Widget.Img_DailyActivity_icon)
  self.WidgetBP:StopAnimation(self.WidgetBP.Collect_FirstTime)
  self.WidgetBP:StopAnimation(self.WidgetBP.Collect)
  self:PlayAnimation("Collect")
  self.CurveTime = 0
  self.FlyStarStart = true
  self:SetFlyStarPointUseTime(0)
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:Collect_OnAnimationEnd()
  self.FlyStarStart = false
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:BindQuickTick()
  if not self.QuickTickHandle then
    self.QuickTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnCoreTick_FastTick)
  end
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:UnBindQuickTick()
  if self.QuickTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.QuickTickHandle)
    self.QuickTickHandle = nil
  end
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:OnCoreTick_FastTick(DeltaSeconds)
  self:UpdateCountdown()
  self:UpdateProgress(DeltaSeconds)
  self:SetFlyStarPointUseTime(DeltaSeconds)
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:BindDailyActivitySystemEvent()
  local OldOwner = self.DailyActivitySys and self.DailyActivitySys.DailyActiveRewardEventBindOwner or nil
  self:UnBindDailyActivitySystemEvent()
  self.FirstEndHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.FastProgressAnimStart, self, self.FastProgressAnimStart)
  self.DailyActivitySys.EndProgressAnimEvent:Bind(self, self.EndProgressAnim)
  self.DailyActivitySys.RefreshRewardListEvent:Bind(self, self.RefreshRewardItemList)
  self.DailyActivitySys.RefreshMissionsListEvent:Bind(self, self.RefreshTaskItemList)
  self.DailyActivitySys.RefreshActivePointEvent:Bind(self, self.StartProgressAnim)
  self.DailyActivitySys.DailyActiveRewardEventBindOwner = self
  self.IsDailyActivitySystemEventBound = true
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:UnBindDailyActivitySystemEvent()
  local BindOwner = self.DailyActivitySys and self.DailyActivitySys.DailyActiveRewardEventBindOwner or nil
  if self.FirstEndHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.FirstEndHandle)
    self.FirstEndHandle = nil
  end
  if BindOwner and BindOwner ~= self then
    self.IsDailyActivitySystemEventBound = false
    return
  end
  self.DailyActivitySys.EndProgressAnimEvent:UnBind()
  self.DailyActivitySys.RefreshRewardListEvent:UnBind()
  self.DailyActivitySys.RefreshMissionsListEvent:UnBind()
  self.DailyActivitySys.RefreshActivePointEvent:UnBind()
  self.DailyActivitySys.DailyActiveRewardEventBindOwner = nil
  self.IsDailyActivitySystemEventBound = false
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:BindOnEntryInitialized()
  self:ClearItemInitialized()
  self.BindHandler.List_Task = {}
  self.BindHandler.List_Task.Bind = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Task.BP_OnEntryInitialized, self, self.OnTaskItemInitialized)
  self.BindHandler.List_Task.UnBind = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Task.BP_OnEntryReleased, self, self.OnTaskItemReleased)
  self.BindHandler.List_Task.Item = {}
  self:OnRewardItemInitialized()
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:ClearItemInitialized()
  self.BindHandler = self.BindHandler or {}
  self.BindHandler.List_Reward = self.BindHandler.List_Reward or {}
  for i, v in ipairs(self.BindHandler.List_Reward) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.BindHandler.List_Reward = {}
  self.BindHandler.List_Task = self.BindHandler.List_Task or {}
  for i, v in ipairs(self.BindHandler.List_Task.Item or {}) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.BindHandler.List_Task.Item = {}
  if self.BindHandler.List_Task.Bind then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindHandler.List_Task.Bind)
  end
  if self.BindHandler.List_Task.UnBind then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindHandler.List_Task.UnBind)
  end
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:OnRewardItemInitialized()
  for Index, _ in ipairs(ProgressRewardValues) do
    local Widget = self:GetBtnRewardWidgetUseIndex(Index)
    if not Widget then
      return
    end
    self.BindHandler.List_Reward[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Reward.OnClicked, self, self.OnRewardItemOnClicked, Index)
  end
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:UpdateRewardItemList()
  local DailyRewardInfoList = self.DailyActivitySys:GetDailyRewardInfoList()
  local CurActivityValue = self.DailyActivitySys:GetCurActivityValue()
  self.CanReceiveShow = false
  for i, Value in ipairs(DailyRewardInfoList) do
    local Status = self:DetermineCurrentRewardStatus(i)
    if Status == ActiveStatus.Claimed then
      self.ClaimedRewardIndexMap[i] = true
    elseif self.ClaimedRewardIndexMap and self.ClaimedRewardIndexMap[i] then
      Status = ActiveStatus.Claimed
    end
    self.RewardCollectionStatus[i] = Status
    if Status == ActiveStatus.Completed and not self.CanReceiveShow then
      self.CanReceiveShow = true
    end
    self:RefreshRewardItem(i)
  end
  self.WidgetBinding.CanReceive_Visibility = self.CanReceiveShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:GetBtnRewardWidgetUseIndex(Index)
  if Index then
    return self.WidgetBP[BtnRewardBaseName .. Index]
  end
  return nil
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:RefreshRewardItem(Index)
  local Widget = self:GetBtnRewardWidgetUseIndex(Index)
  if not Widget then
    return
  end
  local DailyRewardInfo = self.DailyActivitySys:GetDailyRewardInfoList()[Index]
  local AnimName = "Normal_Reset"
  if self.RewardCollectionStatus[Index] == ActiveStatus.Completed then
    AnimName = "Available_Reset_Loop"
  elseif self.RewardCollectionStatus[Index] == ActiveStatus.Claimed then
    AnimName = "ClickGet_Reset"
  end
  Widget:StopAnimation(Widget.Normal_Reset)
  Widget:StopAnimation(Widget.Available_Reset_Loop)
  Widget:StopAnimation(Widget.ClickGet_Reset)
  Widget:StopAnimation(Widget.Reward_Available)
  Widget:StopAnimation(Widget.Reward_ClickGet)
  local AnimData = {
    WidgetBP = Widget,
    AnimationName = AnimName,
    AnimationParams = {NumLoopsToPlay = 1, RestoreState = false}
  }
  local bPlaySuccess = self:PlayUserWidgetAnimation(AnimData)
  Widget.Txt_Pro:SetText(tostring(DailyRewardInfo.NeedActivePoint))
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:OnRewardItemOnClicked(DelegateID, Index)
  local CurActivityValue = self.DailyActivitySys:GetCurActivityValue()
  local DailyRewardInfo = self.DailyActivitySys:GetDailyRewardInfoList()[Index]
  if DailyRewardInfo and DailyRewardInfo.IsGetReward then
    self.ClaimedRewardIndexMap[Index] = true
    self.RewardCollectionStatus[Index] = ActiveStatus.Claimed
    self:RefreshRewardItem(Index)
    local Widget = self:GetBtnRewardWidgetUseIndex(Index)
    if not Widget then
      return
    end
    local OtherSubModule = self:GetOtherSubModule("GlobalFloatingPrompt")
    if OtherSubModule then
      OtherSubModule:AddFloatingWindowToTarget(Widget, 10001, nil, DailyRewardInfo.ItemList, true)
    end
  elseif self.RewardCollectionStatus[Index] == ActiveStatus.Completed then
    self.DailyMissionsModule:Req_DailyMissionReward()
  else
    local Widget = self:GetBtnRewardWidgetUseIndex(Index)
    if not Widget then
      return
    end
    local DailyRewardInfo = self.DailyActivitySys:GetDailyRewardInfoList()[Index]
    local OtherSubModule = self:GetOtherSubModule("GlobalFloatingPrompt")
    if OtherSubModule then
      OtherSubModule:AddFloatingWindowToTarget(Widget, 10001, nil, DailyRewardInfo.ItemList, self.RewardCollectionStatus[Index] == ActiveStatus.Claimed)
    end
  end
  self:TrackDailyButtonInfo(Index)
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:TrackDailyButtonInfo(Index)
  local rewardInfo = self.DailyActivitySys:GetDailyRewardInfoList()[Index]
  local status
  if self.RewardCollectionStatus[Index] == ActiveStatus.Completed then
    status = "1"
  elseif self.RewardCollectionStatus[Index] == ActiveStatus.Claimed then
    status = "2"
  else
    status = "3"
  end
  local bHaveRed
  if self.RedDotUIModule then
    bHaveRed = self.RedDotUIModule:IsRedDotActive(ProgressRedDotType, rewardInfo.ID)
  end
  self.ParentSubModule:TrackDailyMission("button", "2", status, {
    reward_tier_id = rewardInfo.ID,
    red_point = bHaveRed and "1" or "0",
    duration = tostring(self.ParentSubModule:GetRemainingRefreshSeconds())
  })
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:RefreshRewardItemList(NeedGetAnimationList)
  self:BindDailyActive_Reward_RedPoint()
  for Key, Value in pairs(NeedGetAnimationList or {}) do
    if Value then
      self:ClaimRewardItem(Key)
    end
  end
  if not self.DailyActivitySys then
    _SP.Logger.LogError("c_UMG_DetectiveGuide_DailyActive_Main_New:RefreshRewardItemList Get DetectiveGuideDailyActivity fail!")
    return
  end
  local DailyRewardInfoList = self.DailyActivitySys:GetDailyRewardInfoList()
  self.CanReceiveShow = false
  for i, RewardInfo in ipairs(DailyRewardInfoList) do
    local Status = self:DetermineCurrentRewardStatus(i)
    if Status == ActiveStatus.Claimed then
      self.ClaimedRewardIndexMap[i] = true
    elseif self.ClaimedRewardIndexMap and self.ClaimedRewardIndexMap[i] then
      Status = ActiveStatus.Claimed
    end
    self.RewardCollectionStatus[i] = Status
    if Status == ActiveStatus.Completed and not self.CanReceiveShow then
      self.CanReceiveShow = true
    end
    if not NeedGetAnimationList or not NeedGetAnimationList[i] then
      self:RefreshRewardItem(i)
    end
  end
  self.WidgetBinding.CanReceive_Visibility = self.CanReceiveShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self.DailyActivitySys:TryRemovePageRedDotIfNeeded()
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:ClaimRewardItem(Index)
  local Widget = self:GetBtnRewardWidgetUseIndex(Index)
  if not Widget then
    return
  end
  Widget:StopAnimation(Widget.Normal_Reset)
  Widget:StopAnimation(Widget.Available_Reset_Loop)
  Widget:StopAnimation(Widget.ClickGet_Reset)
  Widget:StopAnimation(Widget.Reward_Available)
  local AnimData = {
    WidgetBP = Widget,
    AnimationName = "Reward_ClickGet",
    LuaObject = self,
    Callback = self.OnClaimRewardItemAnimEnd,
    CallbackParams = {Index},
    AnimationParams = {NumLoopsToPlay = 1, RestoreState = false}
  }
  self:PlayUserWidgetAnimation(AnimData)
  self.CanReceiveShow = false
  self:StopAnimation("CanReceive_In")
  self:PlayAnimation("CanReceive_Out")
  self.ClaimedRewardIndexMap[Index] = true
  self.RewardCollectionStatus[Index] = ActiveStatus.Claimed
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:OnClaimRewardItemAnimEnd(Index)
  if not Index then
    return
  end
  self.ClaimedRewardIndexMap[Index] = true
  self.RewardCollectionStatus[Index] = ActiveStatus.Claimed
  self:RefreshRewardItem(Index)
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:DetermineCurrentRewardStatus(Index)
  local SumActivePoint = self.DailyActivitySys:GetCurActivityValue()
  local DailyRewardInfo = self.DailyActivitySys:GetDailyRewardInfoList()[Index]
  if DailyRewardInfo.IsGetReward then
    return ActiveStatus.Claimed
  elseif (SumActivePoint or 0) >= DailyRewardInfo.NeedActivePoint then
    return ActiveStatus.Completed
  end
  return ActiveStatus.Unfinished
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:OnTaskItemInitialized(DelegateID, Index, Widget)
  Widget.Txt_Level:SetText(self:GetTextUseID(1011400002))
  Widget.Txt_InPro:SetText(self:GetTextUseID(1011400006))
  Widget.Btn_Finish.Text_Info:SetText(self:GetTextUseID(1011400007))
  Widget.Btn_Enter.Text_Info:SetText(self:GetTextUseID(1011400010))
  Widget.Txt_Claimed:SetText(self:GetTextUseID(1030000208))
  Widget.Btn_Finish.Key_Console:WBPSetText(self:GetTextUseID(1000001001))
  Widget.Btn_Enter.Key_Console:WBPSetText(self:GetTextUseID(1000001001))
  _SP.UIManager:SetNavigationContextId(Widget.Btn_Finish, 1, false)
  _SP.UIManager:SetNavigationContextId(Widget.Btn_Enter, 1, false)
  local StartIndex = Index * 3
  Index = Index + 1
  self.BindHandler.List_Task.Item[StartIndex + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Finish.Btn_ClickArea.OnClicked, self, self.OnTaskItemClaimReleased, Index, Widget)
  self.BindHandler.List_Task.Item[StartIndex + 2] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Enter.Btn_ClickArea.OnClicked, self, self.OnTaskItemJumpReleased, Index)
  self.BindHandler.List_Task.Item[StartIndex + 3] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnTaskItemHandleReleased, Index, Widget)
  self:RefreshTaskItem(Index, Widget)
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:OnTaskItemReleased(DelegateID, Index, Widget)
  local StartIndex = Index * 3
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandler.List_Task.Item[StartIndex + 1])
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandler.List_Task.Item[StartIndex + 2])
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandler.List_Task.Item[StartIndex + 3])
  self.BindHandler.List_Task.Item[StartIndex + 1] = nil
  self.BindHandler.List_Task.Item[StartIndex + 2] = nil
  self.BindHandler.List_Task.Item[StartIndex + 3] = nil
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:RefreshTaskItem(Index, Widget)
  if not Widget then
    Widget = self.WidgetBP.List_Task:GetEntryWidgetFromItem(Index - 1)
    if not Widget then
      return
    end
  end
  local DailyMissionsInfo = self.DailyActivitySys:GetDailyMissionsInfoList()[Index]
  local TaskProgress = table.concat({
    self:GetTextUseID(1011400003),
    " ",
    tostring(DailyMissionsInfo.CurProgress),
    "/",
    tostring(DailyMissionsInfo.MaxProgress)
  })
  local TaskDesc = self:GetTextUseID(DailyMissionsInfo.Desc, DailyMissionsInfo.MaxProgress)
  local TaskReward = "+" .. DailyMissionsInfo.ActivityPoint
  Widget.Txt_Tittle:SetText(TaskProgress)
  Widget.Txt_Content:SetText(TaskDesc)
  Widget.Txt_Num:SetText(TaskReward)
  if DailyMissionsInfo.CurProgress >= DailyMissionsInfo.MaxProgress and not DailyMissionsInfo.IsGetActivePoint then
    Widget.Switcher_Type:SetActiveWidgetIndex(0)
  elseif DailyMissionsInfo.IsGetActivePoint then
    Widget.Switcher_Type:SetActiveWidgetIndex(3)
  else
    Widget.Switcher_Type:SetActiveWidgetIndex(0 ~= DailyMissionsInfo.JumpID and 1 or 2)
  end
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:OnTaskItemClaimReleased(DelegateID, Index, Widget)
  local DailyMissionsInfo = self.DailyActivitySys:GetDailyMissionsInfoList()[Index]
  self.TargetCenter = self:CalculationCenterPoint(self.WidgetBP.FlyStarPoint)
  self.StartCenter = self:CalculationCenterPoint(Widget.Img_DailyActivity_icon)
  self.DailyMissionsModule:Req_DailyMissionActivePoint(DailyMissionsInfo.QuestID)
  local GuideSys = self.ParentSubModule:GetSubModuleSystem("DetectiveGuideSys")
  if GuideSys then
    GuideSys:OnGuideAction("DailyTasksGuide_Step2")
  end
  self.ParentSubModule:TrackDailyMission("button", "1", "1", {
    mission_id = DailyMissionsInfo.QuestID,
    duration = tostring(self.ParentSubModule:GetRemainingRefreshSeconds())
  })
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:OnTaskItemJumpReleased(DelegateID, Index)
  local DailyMissionsInfo = self.DailyActivitySys:GetDailyMissionsInfoList()[Index]
  if not DailyMissionsInfo then
    _SP.Logger.LogWarn("c_UMG_DetectiveGuide_DailyActive_Main_New:OnTaskItemJumpReleased DailyMissionsInfo not found")
    return
  end
  if DailyMissionsInfo.JumpID and 0 ~= DailyMissionsInfo.JumpID then
    _SP.SystemFunctionController:ExecuteSystemJump(DailyMissionsInfo.JumpID, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
  end
  self.ParentSubModule:TrackDailyMission("button", "1", "3", {
    mission_id = DailyMissionsInfo.QuestID,
    duration = tostring(self.ParentSubModule:GetRemainingRefreshSeconds())
  })
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:OnClick_ShowToast(ToastID)
  local Popup = self:GetOtherSubModule("Popup")
  if nil ~= Popup then
    Popup:ShowToastWidgetByID(ToastID)
  end
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:OnTaskItemHandleReleased(DelegateID, Index, Widget)
  local WidgetIndex = Widget.Switcher_Type:GetActiveWidgetIndex()
  if 0 == WidgetIndex then
    self:OnTaskItemJumpReleased(DelegateID, Index)
  elseif 1 == WidgetIndex then
    self:OnTaskItemClaimReleased(DelegateID, Index)
  end
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:RefreshTaskItemList()
  local DailyMissionsInfoListCount = #self.DailyActivitySys:GetDailyMissionsInfoList()
  if self.FirstOpen or self.DailyMissionsInfoListCount ~= DailyMissionsInfoListCount then
    self.FirstOpen = false
    self.DailyMissionsInfoListCount = DailyMissionsInfoListCount
    self.WidgetBP.List_Task:BP_SetListItems(self.DailyMissionsInfoListCount)
    self.WidgetBP.List_Task:PlayAnimationByOrder(0.03)
  end
  for i = 1, self.DailyMissionsInfoListCount do
    local Widget = self.WidgetBP.List_Task:GetEntryWidgetFromItem(i - 1)
    if Widget then
      self:RefreshTaskItem(i, Widget)
    end
  end
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:UpdateOpenShowProgress()
  local NewProgressValue = self.DailyActivitySys:GetCurActivityValue()
  self.NextRewardIndex = 6
  for Key, Value in pairs(ProgressRewardValues) do
    if NewProgressValue < Value * MaxCurActivityValue then
      self.NextRewardIndex = Key
      break
    end
  end
  self.BasePercentValue = NewProgressValue
  self.DisplayedProgressValue = NewProgressValue
  self.TargetProgressValue = NewProgressValue
  self.WidgetBinding.Pro_DailyActive_Percent = math.min(NewProgressValue / MaxCurActivityValue, 1)
  self.WidgetBinding.Txt_Title_Text = tostring(NewProgressValue)
  self:SwitchShowTypeaccordingActivePoint()
  self.IsInitialDisplayReady = true
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:StartProgressAnim(NewProgressValue)
  NewProgressValue = NewProgressValue or 0
  if 0 == NewProgressValue then
    self.ClaimedRewardIndexMap = {}
    self:UpdateOpenShowProgress()
    self:UpdateRewardItemList()
    self.ServerRefreshTime = _SP.GameTimeClockSystem:GetDayRefreshTimestamp()
    return
  end
  if NewProgressValue == self.TargetProgressValue then
    return
  end
  if not self.IsInitialDisplayReady then
    self.BasePercentValue = self.DisplayedProgressValue
    self.TargetProgressValue = NewProgressValue
    self.WidgetBinding.Pro_DailyActive_Percent = math.min(NewProgressValue / MaxCurActivityValue, 1)
    self.WidgetBinding.Txt_Title_Text = tostring(NewProgressValue)
    self:SwitchShowTypeaccordingActivePoint()
    self.IsInitialDisplayReady = true
    return
  end
  self.WidgetBP:StopAnimation(self.WidgetBP.Collect_FirstTime)
  self.WidgetBP:StopAnimation(self.WidgetBP.Collect)
  if 0 == self.WidgetBinding.Pro_DailyActive_Percent then
    self:SwitchShowTypeaccordingActivePoint()
    self:PlayAnimation("Collect_FirstTime")
  else
    self:PlayAnimation("Collect")
  end
  self.TargetProgressValue = NewProgressValue
  self.CurveTime = 0
  self.FlyStarStart = true
  self:SetFlyStarPointUseTime(0)
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:EndProgressAnim()
  if self.DisplayedProgressValue and self.TargetProgressValue and self.DisplayedProgressValue < self.TargetProgressValue then
    self.DisplayedProgressValue = self.TargetProgressValue
    self.BasePercentValue = self.TargetProgressValue
    self.WidgetBinding.Pro_DailyActive_Percent = math.min((self.TargetProgressValue or 0) / MaxCurActivityValue, 1)
    self.WidgetBinding.Txt_Title_Text = tostring(math.floor(self.TargetProgressValue or 0))
  end
  self.PlayProgressAddAnim = false
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:SwitchShowTypeaccordingActivePoint()
  local SumActivePoint = self.DailyActivitySys:GetCurActivityValue()
  if not SumActivePoint or 0 == SumActivePoint then
    self.WidgetBinding.Img_Pro_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Img_Pro_1_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Pro_DailyActive_Visibility = UE.ESlateVisibility.Collapsed
  else
    self.WidgetBinding.Img_Pro_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.Img_Pro_1_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.Pro_DailyActive_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  end
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:FastProgressAnimStart()
  self.PlayProgressAddAnim = true
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:UpdateProgress(DeltaTime)
  if not self.PlayProgressAddAnim then
    return
  end
  self.DisplayedProgressValue = math.min(self.DisplayedProgressValue + DeltaTime * ProgressSpeed * MaxCurActivityValue, self.TargetProgressValue)
  self.BasePercentValue = self.DisplayedProgressValue
  self.WidgetBinding.Pro_DailyActive_Percent = math.min(self.DisplayedProgressValue / MaxCurActivityValue, 1)
  self.WidgetBinding.Txt_Title_Text = tostring(math.floor(self.DisplayedProgressValue))
  if ProgressRewardValues[self.NextRewardIndex] and self.WidgetBinding.Pro_DailyActive_Percent >= ProgressRewardValues[self.NextRewardIndex] then
    self:ActivateNextRewardItem()
  end
  if self.DisplayedProgressValue >= self.TargetProgressValue then
    self:EndProgressAnim()
  end
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:ActivateNextRewardItem()
  if self.NextRewardIndex > #ProgressRewardValues then
    return
  end
  local DailyRewardInfo = self.DailyActivitySys:GetDailyRewardInfoList()[self.NextRewardIndex]
  if self.ClaimedRewardIndexMap and self.ClaimedRewardIndexMap[self.NextRewardIndex] then
    self.RewardCollectionStatus[self.NextRewardIndex] = ActiveStatus.Claimed
    self:RefreshRewardItem(self.NextRewardIndex)
    self.NextRewardIndex = self.NextRewardIndex + 1
    return
  end
  if DailyRewardInfo and DailyRewardInfo.IsGetReward then
    self.RewardCollectionStatus[self.NextRewardIndex] = ActiveStatus.Claimed
    self:RefreshRewardItem(self.NextRewardIndex)
    self.NextRewardIndex = self.NextRewardIndex + 1
    return
  end
  if self.RewardCollectionStatus[self.NextRewardIndex] == ActiveStatus.Claimed then
    self.NextRewardIndex = self.NextRewardIndex + 1
    return
  end
  local Widget = self:GetBtnRewardWidgetUseIndex(self.NextRewardIndex)
  if not Widget then
    return
  end
  Widget:StopAnimation(Widget.Normal_Reset)
  Widget:StopAnimation(Widget.Available_Reset_Loop)
  Widget:StopAnimation(Widget.ClickGet_Reset)
  Widget:StopAnimation(Widget.Reward_Available)
  Widget:StopAnimation(Widget.Reward_ClickGet)
  local AnimData = {
    WidgetBP = Widget,
    AnimationName = "Reward_Available",
    LuaObject = self,
    Callback = self.ActivateRewardEnd,
    CallbackParams = {
      self.NextRewardIndex
    },
    AnimationParams = {NumLoopsToPlay = 1, RestoreState = false}
  }
  self:PlayUserWidgetAnimation(AnimData)
  if not self.CanReceiveShow then
    self.WidgetBinding.CanReceive_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self:StopAnimation("CanReceive_Out")
    self:PlayAnimation("CanReceive_In")
    self.CanReceiveShow = true
  end
  self.RewardCollectionStatus[self.NextRewardIndex] = ActiveStatus.Completed
  self.NextRewardIndex = self.NextRewardIndex + 1
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:ActivateRewardEnd(Index)
  if not Index or self.RewardCollectionStatus[Index] ~= ActiveStatus.Completed then
    return
  end
  self:RefreshRewardItem(Index)
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:CalculationCenterPoint(Widget)
  local TargetRet, TargetStartPos, TargetEndPos = UE.UUWidgetExtensionHelper.GetUserWidgetShowInScreen(Widget)
  if TargetRet then
    return (TargetStartPos + TargetEndPos) * 0.5
  end
  return UE.FVector2D()
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:SetFlyStarPointUseTime(DeltaSeconds)
  if self.WidgetBP.Curve_FX_FlyStar and self.FlyStarStart then
    self.CurveTime = self.CurveTime + DeltaSeconds
    if not self.FlyStarCanvasSlot then
      self.FlyStarCanvasSlot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.Tail)
    end
    if self.StartCenter and self.TargetCenter then
      local NowVar = self.WidgetBP.Curve_FX_FlyStar:GetVectorValue(self.CurveTime)
      local Interpolation = self.StartCenter - self.TargetCenter
      Interpolation.X = Interpolation.X * NowVar.X
      Interpolation.Y = Interpolation.Y * NowVar.Y
      local NowCenter = self.StartCenter - Interpolation
      local TargetRet, TargetStartPos, TargetEndPos = UE.UUWidgetExtensionHelper.GetUserWidgetShowInScreen(self.WidgetBP)
      if TargetRet then
        NowCenter = NowCenter - TargetStartPos
      end
      self.FlyStarCanvasSlot:SetPosition(NowCenter)
    end
  end
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:UpdateCountdown()
  if not _SP.GameTimeClockSystem:IsServerTimeValid() then
    return
  end
  local CurrentServerTime = _SP.GameTimeClockSystem:GetCurrentTimeInSeconds()
  local RestTime = self.ServerRefreshTime - CurrentServerTime
  if RestTime <= 0 then
    RestTime = 0
  end
  if self.OldRestTime == RestTime then
    return
  end
  self.WidgetBinding.UMG_Common_Time_SPRich_Time_Number_Text = self:CountCountdown(RestTime)
  self.OldRestTime = RestTime
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:CountCountdown(RestTime)
  local Hour = math.floor(RestTime / 3600)
  local Minute = math.floor(RestTime % 3600 / 60)
  local Second = RestTime % 60
  local TimeStr = ""
  if Hour > 0 then
    TimeStr = table.concat({
      "<Time h=",
      Hour,
      " m=",
      Minute,
      "></Time>"
    })
  elseif Minute > 0 then
    TimeStr = table.concat({
      "<Time m=",
      Minute,
      " s=",
      Second,
      "></Time>"
    })
  else
    TimeStr = table.concat({
      "<Time s=",
      Second,
      "></Time>"
    })
  end
  TimeStr = _SP.RichTextUtil.TryRichTextConversation(TimeStr)
  return TimeStr
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:GetTextUseID(TextID, ...)
  local Text = _SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(TextID))
  for index, value in ipairs({
    ...
  }) do
    Text = string.gsub(Text, "{" .. index - 1 .. "}", tostring(value or ""))
  end
  return Text
end

function c_UMG_DetectiveGuide_DailyActive_Main_New:GetWidgetByWidgetIndex(Index)
  local Widget = self.WidgetBP.List_Task:GetEntryWidgetFromItem(Index - 1)
  if Widget then
    return Widget.Btn_Finish
  else
    return nil
  end
end

return c_UMG_DetectiveGuide_DailyActive_Main_New
