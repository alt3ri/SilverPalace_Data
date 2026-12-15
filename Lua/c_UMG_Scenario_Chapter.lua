local c_UMG_Scenario_Chapter = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/DynamicControllerBase/c_UMG_Scenario_DynamicControllerBase")

function c_UMG_Scenario_Chapter:OnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_Chapter:OnInitialize")
  self.GeneratedVMBindInfo_ReadOnly = {
    ChapterTitleNum = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChapterTitleName = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.DisplayTimerHandle = nil
  self.OutTimerHandle = nil
  self.CurrentAnimationPlaybackID = nil
  self.bIsChapterPaused = false
end

function c_UMG_Scenario_Chapter:OnUnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_Chapter:OnUnInitialize")
  self:UnRegisterReviewOpenStateChangedEvent()
  self:ClearChapterTimers()
end

function c_UMG_Scenario_Chapter:OnShow()
  _SP.Logger.Log("c_UMG_Scenario_Chapter:OnShow")
end

function c_UMG_Scenario_Chapter:OnOpenScenarioWidget(OpenData)
  _SP.Logger.Log("c_UMG_Scenario_Chapter:OnOpenScenarioWidget")
  self.OpenData = OpenData
  if OpenData and _SP.SPUtil.CountTableNum(OpenData) > 0 and OpenData.Content1 and OpenData.Content2 then
    self:ClearChapterTimers()
    self:RegisterReviewOpenStateChangedEvent()
    self.ViewModel:SetWidgetLuaBindingScenarioLocalized(self.ControllerID, "ChapterTitleNum", tonumber(OpenData.Content1))
    self.ViewModel:SetWidgetLuaBindingScenarioLocalized(self.ControllerID, "ChapterTitleName", tonumber(OpenData.Content2))
    if self.WidgetBP.Common_Out and self.OpenData.Duration ~= nil and self.OpenData.Duration ~= "" and -1 ~= tonumber(self.OpenData.Duration) then
      local DurationTime = tonumber(self.OpenData.Duration)
      local AnimEndTime = self.WidgetBP.Common_In:GetEndTime() + DurationTime
      self.DisplayTimerHandle = self.ViewModel:StartTimer_Callback(AnimEndTime, self, self.AnimCommonInPlayEnd, {})
    end
    _SP.Logger.Log("Linc --- c_UMG_Scenario_Chapter --- PlayAnimation Common_In ---")
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.CurrentAnimationPlaybackID = self.WidgetBP:PlayAnimation(self.WidgetBP.Common_In)
    self:OnReviewOpenStateChanged()
  end
end

function c_UMG_Scenario_Chapter:AnimCommonInPlayEnd()
  _SP.Logger.Log("Linc --- c_UMG_Scenario_Chapter:AnimCommonInPlayEnd ---")
  self.DisplayTimerHandle = nil
  if self.WidgetBP and self.WidgetBP:IsValid() and self.WidgetBP.Common_Out then
    self.WidgetBP:StopAllAnimations()
    local AnimEndTime = self.WidgetBP.Common_Out:GetEndTime()
    self.OutTimerHandle = self.ViewModel:StartTimer_Callback(AnimEndTime, self, self.AnimCommonOutPlayEnd, {})
    self.CurrentAnimationPlaybackID = self.WidgetBP:PlayAnimation(self.WidgetBP.Common_Out)
    self:OnReviewOpenStateChanged()
  end
end

function c_UMG_Scenario_Chapter:CloseScenarioWidget()
  _SP.Logger.Log("c_UMG_Scenario_Chapter:CloseScenarioWidget")
  if self.WidgetBP and self.WidgetBP:IsValid() and self.WidgetBP.Common_Out and self.OpenData and (self.OpenData.Duration == nil or self.OpenData.Duration == "" or -1 == tonumber(self.OpenData.Duration)) then
    self:ClearChapterTimers()
    self.WidgetBP:StopAllAnimations()
    local AnimEndTime = self.WidgetBP.Common_Out:GetEndTime()
    self.OutTimerHandle = self.ViewModel:StartTimer_Callback(AnimEndTime, self, self.AnimCommonOutPlayEnd, {})
    self.CurrentAnimationPlaybackID = self.WidgetBP:PlayAnimation(self.WidgetBP.Common_Out)
    self:OnReviewOpenStateChanged()
  end
end

function c_UMG_Scenario_Chapter:AnimCommonOutPlayEnd()
  _SP.Logger.Log("c_UMG_Scenario_Chapter:AnimCommonOutPlayEnd")
  self.OutTimerHandle = nil
  self.CurrentAnimationPlaybackID = nil
  self.bIsChapterPaused = false
  if self.WidgetBP and self.WidgetBP:IsValid() then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Scenario_Chapter:OnHidden()
  _SP.Logger.Log("c_UMG_Scenario_Chapter:OnHidden")
end

function c_UMG_Scenario_Chapter:RegisterReviewOpenStateChangedEvent()
  local ScenarioUISys = self.ParentSubModule.SubSystems.ScenarioUISys
  if self.Handle_OnReviewOpenStateChangedEvent or not ScenarioUISys then
    return
  end
  self.Handle_OnReviewOpenStateChangedEvent = ScenarioUISys:RegisterOnReviewOpenStateChangedEvent(self, self.OnReviewOpenStateChanged)
  self:OnReviewOpenStateChanged()
end

function c_UMG_Scenario_Chapter:UnRegisterReviewOpenStateChangedEvent()
  if not self.Handle_OnReviewOpenStateChangedEvent then
    return
  end
  local ScenarioUISys = self.ParentSubModule.SubSystems.ScenarioUISys
  if ScenarioUISys then
    ScenarioUISys:UnRegisterOnReviewOpenStateChangedEvent(self.Handle_OnReviewOpenStateChangedEvent)
  end
  self.Handle_OnReviewOpenStateChangedEvent = nil
end

function c_UMG_Scenario_Chapter:OnReviewOpenStateChanged()
  local ScenarioUISys = self.ParentSubModule.SubSystems.ScenarioUISys
  if not ScenarioUISys then
    return
  end
  local bPause = ScenarioUISys.bIsReviewOpened == true
  if not bPause and not self.bIsChapterPaused then
    return
  end
  self.bIsChapterPaused = bPause
  _SP.Logger.LogFormat("c_UMG_Scenario_Chapter:OnReviewOpenStateChanged - bIsReviewOpened = %s", tostring(bPause))
  for _, Handle in pairs({
    self.DisplayTimerHandle,
    self.OutTimerHandle
  }) do
    if bPause then
      self.ViewModel:PauseTimerByHandleID(Handle)
    else
      self.ViewModel:ContinueTimerByHandleID(Handle)
    end
  end
  if self.WidgetBP and self.WidgetBP:IsValid() and self.CurrentAnimationPlaybackID and self.CurrentAnimationPlaybackID >= 0 then
    local AnimationPlayer = _SP.UIManager.WidgetAnimationPlayer
    if bPause then
      AnimationPlayer:PauseUserWidgetAnimation(self.WidgetBP:GetWorld(), self.CurrentAnimationPlaybackID)
    else
      AnimationPlayer:ResumeUserWidgetAnimation(self.WidgetBP:GetWorld(), self.CurrentAnimationPlaybackID)
    end
  end
end

function c_UMG_Scenario_Chapter:ClearChapterTimers()
  if self.DisplayTimerHandle then
    self.ViewModel:ClearTimer(self.DisplayTimerHandle)
  end
  if self.OutTimerHandle then
    self.ViewModel:ClearTimer(self.OutTimerHandle)
  end
  self.DisplayTimerHandle = nil
  self.OutTimerHandle = nil
  self.CurrentAnimationPlaybackID = nil
  self.bIsChapterPaused = false
end

return c_UMG_Scenario_Chapter
