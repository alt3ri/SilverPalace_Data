local c_UMG_DetectiveGuide_DailyActive_Main_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local ProgressSpeed = 0.5
local MaxCurActivityValue = 100
local ProgressRewardValues = {
  0.2,
  0.4,
  0.6,
  0.8,
  1
}
local ProgressRedDotType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.DailyActivity_ProgressReward
local ActiveStatus = {
  Unfinished = 1,
  Completed = 2,
  Claimed = 3,
  CanGoTo = 4
}

function c_UMG_DetectiveGuide_DailyActive_Main_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    PB_Active_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    PB_Active_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slider_Active_Value = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_Active_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_DailyNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.BindHandler = {}
  self.BasePercentValue = 0
  self.DisplayedProgressValue = 0
  self.WidgetBinding.PB_Active_Percent = 0
  self.WidgetBinding.Slider_Active_Value = 0
  self.TargetProgressValue = 0
  self.StartLoopPlayingID = nil
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.DailyMissionsModule = self:GetOtherSubModule("DailyMissions")
  self.DailyActivitySys = self.ParentSubModule:GetSubModuleSystem("DetectiveGuideDailyActivity")
  self.IsDailyActivitySystemEventBound = false
  self:BindDailyActivitySystemEvent()
  self:BindOnEntryInitialized()
  self.RewardCollectionStatus = {}
  self.ClaimedRewardIndexMap = {}
  self.TaskRewardStatus = {}
  self.RewardRedDotWidgetRegisterIDTable = {}
  self.RewardList = self.DailyActivitySys:GetDailyRewardInfoList()
end

function c_UMG_DetectiveGuide_DailyActive_Main_V2:OnUnInitialize()
  self:UnBindDailyActivitySystemEvent()
  self:ClearItemInitialized()
  self:UnAllRegisterRedPointInfo()
end

function c_UMG_DetectiveGuide_DailyActive_Main_V2:UnAllRegisterRedPointInfo()
  if self.RedDotUIModule and self.RewardRedDotWidgetRegisterIDTable then
    for _, regID in pairs(self.RewardRedDotWidgetRegisterIDTable) do
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(regID)
    end
    self.RewardRedDotWidgetRegisterIDTable = nil
  end
end

function c_UMG_DetectiveGuide_DailyActive_Main_V2:OnShow()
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

function c_UMG_DetectiveGuide_DailyActive_Main_V2:OnHidden()
  self:UnBindQuickTick()
  self.BasePercentValue = self.TargetProgressValue
  self.DisplayedProgressValue = self.TargetProgressValue
  self.WidgetBinding.PB_Active_Percent = self.TargetProgressValue / MaxCurActivityValue
  self.WidgetBinding.Slider_Active_Value = self.TargetProgressValue / MaxCurActivityValue
  self.WidgetBinding.Text_DailyNum_Text = tostring(self.TargetProgressValue)
  if self.AudioAt2DHendle then
    _SP.AudioUtil.StopPlayAudio(self.AudioAt2DHendle)
    _SP.AudioUtil.PlayAudioAt2DSync(14505)
    self.AudioAt2DHendle = nil
  end
  self:FastProgressAnimStart()
  if self.StartLoopPlayingID then
    _SP.AudioUtil.StopPlayAudio(self.StartLoopPlayingID)
    self.StartLoopPlayingID = nil
  end
end

function c_UMG_DetectiveGuide_DailyActive_Main_V2:BindQuickTick()
  if not self.QuickTickHandle then
    self.QuickTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnCoreTick_FastTick)
  end
end

function c_UMG_DetectiveGuide_DailyActive_Main_V2:UnBindQuickTick()
  if self.QuickTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.QuickTickHandle)
    self.QuickTickHandle = nil
  end
end

function c_UMG_DetectiveGuide_DailyActive_Main_V2:OnCoreTick_FastTick(DeltaSeconds)
  self:UpdateCountdown()
  self:UpdateProgress(DeltaSeconds)
end

function c_UMG_DetectiveGuide_DailyActive_Main_V2:BindDailyActivitySystemEvent()
  local OldOwner = self.DailyActivitySys and self.DailyActivitySys.DailyActiveRewardEventBindOwner or nil
  self:UnBindDailyActivitySystemEvent()
  self.DailyActivitySys.EndProgressAnimEvent:Bind(self, self.EndProgressAnim)
  self.DailyActivitySys.RefreshRewardListEvent:Bind(self, self.RefreshRewardItemList)
  self.DailyActivitySys.RefreshMissionsListEvent:Bind(self, self.RefreshTaskItemList)
  self.DailyActivitySys.RefreshActivePointEvent:Bind(self, self.StartProgressAnim)
  self.DailyActivitySys.DailyActiveRewardEventBindOwner = self
  self.IsDailyActivitySystemEventBound = true
end

function c_UMG_DetectiveGuide_DailyActive_Main_V2:UnBindDailyActivitySystemEvent()
  local BindOwner = self.DailyActivitySys and self.DailyActivitySys.DailyActiveRewardEventBindOwner or nil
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

function c_UMG_DetectiveGuide_DailyActive_Main_V2:BindOnEntryInitialized()
  self:ClearItemInitialized()
  self.WidgetBP.UniFallView_DaliyBar:BP_SetListItems(#ProgressRewardValues)
  self.BindHandler.UniFallView_DaliyBar = {}
  self.BindHandler.UniFallView_DaliyBar.Bind = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_DaliyBar.BP_OnEntryInitialized, self, self.OnRewardItemInitialized)
  self.BindHandler.UniFallView_DaliyBar.UnBind = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_DaliyBar.BP_OnEntryReleased, self, self.OnRewardItemReleased)
  self.BindHandler.UniFallView_DaliyBar.Item = {}
  self.BindHandler.UniFallView_Right = {}
  self.BindHandler.UniFallView_Right.Bind = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Right.BP_OnEntryInitialized, self, self.OnTaskItemInitialized)
  self.BindHandler.UniFallView_Right.UnBind = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Right.BP_OnEntryReleased, self, self.OnTaskItemReleased)
  self.BindHandler.UniFallView_Right.Item = {}
end

function c_UMG_DetectiveGuide_DailyActive_Main_V2:ClearItemInitialized()
  self.BindHandler = self.BindHandler or {}
  self.BindHandler.UniFallView_DaliyBar = self.BindHandler.UniFallView_DaliyBar or {}
  for i, v in ipairs(self.BindHandler.UniFallView_DaliyBar.Item or {}) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.BindHandler.UniFallView_DaliyBar.Item = {}
  if self.BindHandler.UniFallView_DaliyBar.Bind then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindHandler.UniFallView_DaliyBar.Bind)
  end
  if self.BindHandler.UniFallView_DaliyBar.UnBind then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindHandler.UniFallView_DaliyBar.UnBind)
  end
  self.BindHandler.UniFallView_Right = self.BindHandler.UniFallView_Right or {}
  for i, v in ipairs(self.BindHandler.UniFallView_Right.Item or {}) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.BindHandler.UniFallView_Right.Item = {}
  if self.BindHandler.UniFallView_Right.Bind then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindHandler.UniFallView_Right.Bind)
  end
  if self.BindHandler.UniFallView_Right.UnBind then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindHandler.UniFallView_Right.UnBind)
  end
end

function c_UMG_DetectiveGuide_DailyActive_Main_V2:UpdateRewardItemList()
  local DailyRewardInfoList = self.DailyActivitySys:GetDailyRewardInfoList()
  local CurActivityValue = self.DailyActivitySys:GetCurActivityValue()
  for i, Value in ipairs(DailyRewardInfoList) do
    local Status = self:DetermineCurrentRewardStatus(i)
    if Status == ActiveStatus.Claimed then
      self.ClaimedRewardIndexMap[i] = true
    elseif self.ClaimedRewardIndexMap and self.ClaimedRewardIndexMap[i] then
      Status = ActiveStatus.Claimed
    end
    self.RewardCollectionStatus[i] = Status
    self:RefreshRewardItem(i)
  end
end

function c_UMG_DetectiveGuide_DailyActive_Main_V2:RefreshRewardItem(Index)
  local Widget = self.WidgetBP.UniFallView_DaliyBar:GetEntryWidgetFromItem(#ProgressRewardValues - Index)
  if not Widget then
    return
  end
  self:RefreshRewardWidget(Widget, Index)
  local DailyRewardInfo = self.DailyActivitySys:GetDailyRewardInfoList()[Index]
  Widget.Text_Num:SetText(tostring(DailyRewardInfo.NeedActivePoint))
end

function c_UMG_DetectiveGuide_DailyActive_Main_V2:OnRewardItemOnClicked(DelegateID, Index)
  Index = Index + 1
  local CurActivityValue = self.DailyActivitySys:GetCurActivityValue()
  local DailyRewardInfo = self.DailyActivitySys:GetDailyRewardInfoList()[Index]
  if DailyRewardInfo and DailyRewardInfo.IsGetReward then
    self.ClaimedRewardIndexMap[Index] = true
    self.RewardCollectionStatus[Index] = ActiveStatus.Claimed
    self:RefreshRewardItem(Index)
    local Widget = self.WidgetBP.UniFallView_DaliyBar:GetEntryWidgetFromItem(#ProgressRewardValues - Index)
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
    local Widget = self.WidgetBP.UniFallView_DaliyBar:GetEntryWidgetFromItem(#ProgressRewardValues - Index)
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

function c_UMG_DetectiveGuide_DailyActive_Main_V2:TrackDailyButtonInfo(Index)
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

function c_UMG_DetectiveGuide_DailyActive_Main_V2:RefreshRewardItemList(NeedGetAnimationList)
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
  for i, RewardInfo in ipairs(DailyRewardInfoList) do
    local Status = self:DetermineCurrentRewardStatus(i)
    if Status == ActiveStatus.Claimed then
      self.ClaimedRewardIndexMap[i] = true
    elseif self.ClaimedRewardIndexMap and self.ClaimedRewardIndexMap[i] then
      Status = ActiveStatus.Claimed
    end
    self.RewardCollectionStatus[i] = Status
    if not NeedGetAnimationList or not NeedGetAnimationList[i] then
      self:RefreshRewardItem(i)
    end
  end
  self.DailyActivitySys:TryRemovePageRedDotIfNeeded()
end

function c_UMG_DetectiveGuide_DailyActive_Main_V2:ClaimRewardItem(Index)
  local Widget = self.WidgetBP.UniFallView_DaliyBar:GetEntryWidgetFromItem(#ProgressRewardValues - Index)
  if not Widget then
    return
  end
  self.ClaimedRewardIndexMap[Index] = true
  self.RewardCollectionStatus[Index] = ActiveStatus.Claimed
  self:RefreshRewardWidget(Widget, Index)
end

function c_UMG_DetectiveGuide_DailyActive_Main_V2:OnClaimRewardItemAnimEnd(Index)
  if not Index then
    return
  end
  self.ClaimedRewardIndexMap[Index] = true
  self.RewardCollectionStatus[Index] = ActiveStatus.Claimed
  self:RefreshRewardItem(Index)
end

function c_UMG_DetectiveGuide_DailyActive_Main_V2:DetermineCurrentRewardStatus(Index)
  local SumActivePoint = self.DailyActivitySys:GetCurActivityValue()
  local DailyRewardInfo = self.DailyActivitySys:GetDailyRewardInfoList()[Index]
  if DailyRewardInfo.IsGetReward then
    return ActiveStatus.Claimed
  elseif (SumActivePoint or 0) >= DailyRewardInfo.NeedActivePoint then
    return ActiveStatus.Completed
  end
  return ActiveStatus.Unfinished
end

function c_UMG_DetectiveGuide_DailyActive_Main_V2:OnRewardItemInitialized(DelegateID, Index, Widget)
  Index = #ProgressRewardValues - 1 - Index
  self.BindHandler.UniFallView_DaliyBar.Item[Index + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Get.OnClicked, self, self.OnRewardItemOnClicked, Index)
  self:RefreshRewardWidget(Widget, Index + 1)
  local DailyRewardInfo = self.DailyActivitySys:GetDailyRewardInfoList()[Index + 1]
  Widget.Text_Num:SetText(tostring(DailyRewardInfo.NeedActivePoint))
  local regID = self.RedDotUIModule:RegisterRedDotWidget(ProgressRedDotType, Widget.UMG_Common_RedDot, self.RewardList[Index + 1].ID)
  if regID then
    self.RewardRedDotWidgetRegisterIDTable[Index + 1] = regID
  end
end

function c_UMG_DetectiveGuide_DailyActive_Main_V2:RefreshRewardWidget(Widget, Index)
  if 5 ~= Index then
    if self.RewardCollectionStatus[Index] == ActiveStatus.Unfinished or self.RewardCollectionStatus[Index] == ActiveStatus.Claimed then
      Widget.Img_BarLock:SetVisibility(UE.ESlateVisibility.Visible)
    else
      Widget.Img_BarLock:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if self.RewardCollectionStatus[Index] == ActiveStatus.Completed then
      Widget.Img_BarGet:SetVisibility(UE.ESlateVisibility.Visible)
    else
      Widget.Img_BarGet:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    Widget.Img_BarLock_Max:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Img_BarGet_Max:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    Widget.Img_BarLock:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Img_BarGet:SetVisibility(UE.ESlateVisibility.Collapsed)
    if self.RewardCollectionStatus[Index] == ActiveStatus.Unfinished or self.RewardCollectionStatus[Index] == ActiveStatus.Claimed then
      Widget.Img_BarLock_Max:SetVisibility(UE.ESlateVisibility.Visible)
    else
      Widget.Img_BarLock_Max:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if self.RewardCollectionStatus[Index] == ActiveStatus.Completed then
      Widget.Img_BarGet_Max:SetVisibility(UE.ESlateVisibility.Visible)
    else
      Widget.Img_BarGet_Max:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  local SlateColor = UE.FSlateColor()
  if self.RewardCollectionStatus[Index] == ActiveStatus.Unfinished then
    Widget.Img_Reward_Lock:SetVisibility(UE.ESlateVisibility.Visible)
    SlateColor.SpecifiedColor = Widget.Text_Num_Color[2]
    Widget.Text_Num:SetColorAndOpacity(SlateColor)
  else
    Widget.Img_Reward_Lock:SetVisibility(UE.ESlateVisibility.Collapsed)
    SlateColor.SpecifiedColor = Widget.Text_Num_Color[1]
    Widget.Text_Num:SetColorAndOpacity(SlateColor)
  end
  if self.RewardCollectionStatus[Index] == ActiveStatus.Completed then
    Widget.Reward_Get:SetVisibility(UE.ESlateVisibility.Visible)
  else
    Widget.Reward_Get:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if self.RewardCollectionStatus[Index] == ActiveStatus.Claimed then
    Widget.Img_Reward_Over:SetVisibility(UE.ESlateVisibility.Visible)
  else
    Widget.Img_Reward_Over:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_DetectiveGuide_DailyActive_Main_V2:OnRewardItemReleased(DelegateID, Index, Widget)
  Index = #ProgressRewardValues - Index
  if self.BindHandler.UniFallView_DaliyBar and self.BindHandler.UniFallView_DaliyBar.Item[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindHandler.UniFallView_DaliyBar.Item[Index])
    self.BindHandler.UniFallView_DaliyBar.Item[Index] = nil
  end
end

function c_UMG_DetectiveGuide_DailyActive_Main_V2:OnTaskItemInitialized(DelegateID, Index, Widget)
  local Index = Index + 1
  self.BindHandler.UniFallView_Right.Item[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnTaskItemHandleReleased, Index, Widget)
  self:RefreshTaskItem(Index, Widget)
end

function c_UMG_DetectiveGuide_DailyActive_Main_V2:OnTaskItemReleased(DelegateID, Index, Widget)
  local StartIndex = Index
  _SP.DelegateEntry:UnRegisterCppDelegate(self.BindHandler.UniFallView_Right.Item[StartIndex + 1])
  self.BindHandler.UniFallView_Right.Item[StartIndex + 1] = nil
end

function c_UMG_DetectiveGuide_DailyActive_Main_V2:RefreshTaskItem(Index, Widget)
  if not Widget then
    Widget = self.WidgetBP.UniFallView_Right:GetEntryWidgetFromItem(Index - 1)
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
  Widget.Text_Target:SetText(TaskProgress)
  Widget.Text_Title:SetText(TaskDesc)
  local SlateColor = UE.FSlateColor()
  SlateColor.SpecifiedColor = Widget.Text_Title_Color[2]
  Widget.Text_Title:SetColorAndOpacity(SlateColor)
  Widget.Text_Num:SetText(TaskReward)
  SlateColor.SpecifiedColor = Widget.Text_Num_Color[2]
  Widget.Text_Num:SetColorAndOpacity(SlateColor)
  SlateColor.SpecifiedColor = Widget.Text_Target_Color[1]
  Widget.Text_Target:SetColorAndOpacity(SlateColor)
  Widget.Img_Normal:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Img_Get:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Img_Over:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Img_Flower_Get:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Img_Flower_Normal:SetVisibility(UE.ESlateVisibility.Collapsed)
  SlateColor.SpecifiedColor = Widget.Text_Btn_Color[2]
  Widget.Text_Btn:SetColorAndOpacity(SlateColor)
  Widget.Panel_Mission:SetRenderOpacity(1)
  _SP.UIManager:SetNavigationContextId(Widget, 1)
  if DailyMissionsInfo.CurProgress >= DailyMissionsInfo.MaxProgress and not DailyMissionsInfo.IsGetActivePoint then
    _SP.UIManager:SetNavigationContextId(Widget, 0)
    Widget.Text_Btn:SetText(self:GetTextUseID(1011400007))
    Widget.Img_Get:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Img_Flower_Get:SetVisibility(UE.ESlateVisibility.Visible)
    SlateColor.SpecifiedColor = Widget.Text_Target_Color[2]
    Widget.Text_Target:SetColorAndOpacity(SlateColor)
    SlateColor.SpecifiedColor = Widget.Text_Title_Color[1]
    Widget.Text_Title:SetColorAndOpacity(SlateColor)
    SlateColor.SpecifiedColor = Widget.Text_Num_Color[1]
    Widget.Text_Num:SetColorAndOpacity(SlateColor)
    SlateColor.SpecifiedColor = Widget.Text_Btn_Color[1]
    Widget.Text_Btn:SetColorAndOpacity(SlateColor)
    self.TaskRewardStatus[Index] = ActiveStatus.Completed
  elseif DailyMissionsInfo.IsGetActivePoint then
    Widget.Text_Btn:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Img_Over:SetVisibility(UE.ESlateVisibility.Visible)
    Widget.Img_Normal:SetVisibility(UE.ESlateVisibility.Visible)
    Widget.Img_Flower_Normal:SetVisibility(UE.ESlateVisibility.Visible)
    Widget.Panel_Mission:SetRenderOpacity(0.4)
    self.TaskRewardStatus[Index] = ActiveStatus.Claimed
  elseif 0 ~= DailyMissionsInfo.JumpID then
    _SP.UIManager:SetNavigationContextId(Widget, 2)
    Widget.Text_Btn:SetText(self:GetTextUseID(1011400010))
    Widget.Img_Normal:SetVisibility(UE.ESlateVisibility.Visible)
    Widget.Img_Flower_Normal:SetVisibility(UE.ESlateVisibility.Visible)
    self.TaskRewardStatus[Index] = ActiveStatus.CanGoTo
  else
    Widget.Text_Btn:SetText(self:GetTextUseID(1011400006))
    Widget.Img_Normal:SetVisibility(UE.ESlateVisibility.Visible)
    Widget.Img_Flower_Normal:SetVisibility(UE.ESlateVisibility.Visible)
    self.TaskRewardStatus[Index] = ActiveStatus.Unfinished
  end
end

function c_UMG_DetectiveGuide_DailyActive_Main_V2:OnTaskItemClaimReleased(DelegateID, Index, Widget)
  local DailyMissionsInfo = self.DailyActivitySys:GetDailyMissionsInfoList()[Index]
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

function c_UMG_DetectiveGuide_DailyActive_Main_V2:OnTaskItemJumpReleased(DelegateID, Index)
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

function c_UMG_DetectiveGuide_DailyActive_Main_V2:OnClick_ShowToast(ToastID)
  local Popup = self:GetOtherSubModule("Popup")
  if nil ~= Popup then
    Popup:ShowToastWidgetByID(ToastID)
  end
end

function c_UMG_DetectiveGuide_DailyActive_Main_V2:OnTaskItemHandleReleased(DelegateID, Index, Widget)
  if self.TaskRewardStatus[Index] == ActiveStatus.CanGoTo then
    self:OnTaskItemJumpReleased(DelegateID, Index)
  elseif self.TaskRewardStatus[Index] == ActiveStatus.Completed then
    self:OnTaskItemClaimReleased(DelegateID, Index)
  end
end

function c_UMG_DetectiveGuide_DailyActive_Main_V2:RefreshTaskItemList()
  local DailyMissionsInfoListCount = #self.DailyActivitySys:GetDailyMissionsInfoList()
  if self.FirstOpen or self.DailyMissionsInfoListCount ~= DailyMissionsInfoListCount then
    self.FirstOpen = false
    self.DailyMissionsInfoListCount = DailyMissionsInfoListCount
    self.WidgetBP.UniFallView_Right:BP_SetListItems(self.DailyMissionsInfoListCount)
    self.WidgetBP.UniFallView_Right:PlayAnimationByOrder(0.03)
  end
  for i = 1, self.DailyMissionsInfoListCount do
    local Widget = self.WidgetBP.UniFallView_Right:GetEntryWidgetFromItem(i - 1)
    if Widget then
      self:RefreshTaskItem(i, Widget)
    end
  end
end

function c_UMG_DetectiveGuide_DailyActive_Main_V2:UpdateOpenShowProgress()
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
  self.WidgetBinding.PB_Active_Percent = math.min(NewProgressValue / MaxCurActivityValue, 1)
  self.WidgetBinding.Slider_Active_Value = math.min(NewProgressValue / MaxCurActivityValue, 1)
  self.WidgetBinding.Text_DailyNum_Text = tostring(NewProgressValue)
  self:SwitchShowTypeaccordingActivePoint()
end

function c_UMG_DetectiveGuide_DailyActive_Main_V2:StartProgressAnim(NewProgressValue)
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
  self:FastProgressAnimStart()
  self.BasePercentValue = self.DisplayedProgressValue
  self.TargetProgressValue = NewProgressValue
  self.WidgetBinding.PB_Active_Percent = math.min(NewProgressValue / MaxCurActivityValue, 1)
  self.WidgetBinding.Slider_Active_Value = math.min(NewProgressValue / MaxCurActivityValue, 1)
  self.WidgetBinding.Text_DailyNum_Text = tostring(NewProgressValue)
  self:SwitchShowTypeaccordingActivePoint()
end

function c_UMG_DetectiveGuide_DailyActive_Main_V2:EndProgressAnim()
  if self.DisplayedProgressValue and self.TargetProgressValue and self.DisplayedProgressValue < self.TargetProgressValue then
    self.DisplayedProgressValue = self.TargetProgressValue
    self.BasePercentValue = self.TargetProgressValue
    self.WidgetBinding.PB_Active_Percent = math.min((self.TargetProgressValue or 0) / MaxCurActivityValue, 1)
    self.WidgetBinding.Slider_Active_Value = math.min((self.TargetProgressValue or 0) / MaxCurActivityValue, 1)
    self.WidgetBinding.Text_DailyNum_Text = tostring(math.floor(self.TargetProgressValue or 0))
  end
  if self.StartLoopPlayingID then
    _SP.AudioUtil.StopPlayAudio(self.StartLoopPlayingID)
    self.StartLoopPlayingID = nil
  end
  _SP.AudioUtil.PlayAudioAt2DSync(14038)
  self.PlayProgressAddAnim = false
end

function c_UMG_DetectiveGuide_DailyActive_Main_V2:SwitchShowTypeaccordingActivePoint()
  local SumActivePoint = self.DailyActivitySys:GetCurActivityValue()
  if not SumActivePoint or 0 == SumActivePoint then
    self.WidgetBinding.PB_Active_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Slider_Active_Visibility = UE.ESlateVisibility.Collapsed
  else
    self.WidgetBinding.PB_Active_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.Slider_Active_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  end
end

function c_UMG_DetectiveGuide_DailyActive_Main_V2:FastProgressAnimStart()
  self.PlayProgressAddAnim = true
  if self.bIsShow then
    self.StartLoopPlayingID = _SP.AudioUtil.PlayAudioAt2DSync(14037)
  end
end

function c_UMG_DetectiveGuide_DailyActive_Main_V2:UpdateProgress(DeltaTime)
  if not self.PlayProgressAddAnim then
    return
  end
  self.DisplayedProgressValue = math.min(self.DisplayedProgressValue + DeltaTime * ProgressSpeed * MaxCurActivityValue, self.TargetProgressValue)
  self.BasePercentValue = self.DisplayedProgressValue
  self.WidgetBinding.PB_Active_Percent = math.min(self.DisplayedProgressValue / MaxCurActivityValue, 1)
  self.WidgetBinding.Slider_Active_Value = math.min(self.DisplayedProgressValue / MaxCurActivityValue, 1)
  self.WidgetBinding.Text_DailyNum_Text = tostring(math.floor(self.DisplayedProgressValue))
  if ProgressRewardValues[self.NextRewardIndex] and self.WidgetBinding.PB_Active_Percent >= ProgressRewardValues[self.NextRewardIndex] then
    self:ActivateNextRewardItem()
  end
  if self.DisplayedProgressValue >= self.TargetProgressValue then
    self:EndProgressAnim()
  end
end

function c_UMG_DetectiveGuide_DailyActive_Main_V2:ActivateNextRewardItem()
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
  local Widget = self.WidgetBP.UniFallView_DaliyBar:GetEntryWidgetFromItem(#ProgressRewardValues - self.NextRewardIndex)
  if not Widget then
    return
  end
  self.RewardCollectionStatus[self.NextRewardIndex] = ActiveStatus.Completed
  if self.RewardPlayingID then
    _SP.AudioUtil.StopPlayAudio(self.RewardPlayingID)
    self.RewardPlayingID = nil
  end
  self.RewardPlayingID = _SP.AudioUtil.PlayAudioAt2DSync(14471)
  self:RefreshRewardWidget(Widget, self.NextRewardIndex)
  self.NextRewardIndex = self.NextRewardIndex + 1
end

function c_UMG_DetectiveGuide_DailyActive_Main_V2:ActivateRewardEnd(Index)
  if not Index or self.RewardCollectionStatus[Index] ~= ActiveStatus.Completed then
    return
  end
  self:RefreshRewardItem(Index)
end

function c_UMG_DetectiveGuide_DailyActive_Main_V2:UpdateCountdown()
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
  self.WidgetBinding.Text_Time_Text = self:CountCountdown(RestTime)
  self.OldRestTime = RestTime
end

function c_UMG_DetectiveGuide_DailyActive_Main_V2:CountCountdown(RestTime)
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

function c_UMG_DetectiveGuide_DailyActive_Main_V2:GetTextUseID(TextID, ...)
  local Text = _SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(TextID))
  Text = _SP.LocalizeUtil.FormatText(Text, ...)
  return Text
end

function c_UMG_DetectiveGuide_DailyActive_Main_V2:GetWidgetByWidgetIndex(Index)
  local Widget = self.WidgetBP.UniFallView_Right:GetEntryWidgetFromItem(Index - 1)
  if Widget then
    return Widget.Btn_Finish
  else
    return nil
  end
end

return c_UMG_DetectiveGuide_DailyActive_Main_V2
