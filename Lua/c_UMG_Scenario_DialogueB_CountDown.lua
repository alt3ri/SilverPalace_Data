local c_UMG_Scenario_DialogueB_CountDown = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/DynamicControllerBase/c_UMG_Scenario_DynamicControllerBase")

function c_UMG_Scenario_DialogueB_CountDown:OnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:OnInitialize")
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_CountDown_Left_Txt_Hint_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CountDown_Left_Txt_Martian_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CountDown_Right_Txt_Hint_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CountDown_Right_Txt_Martian_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Time_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  local InputBindingInfo = {LogicKey = "LK_None"}
  _SP.UIManager:RegisterUIInputBinding(self.ControllerID, InputBindingInfo)
  self.IsOpen = false
  self.HasSelectedOption = false
  self.bPlayAnimOutStarted = false
  self.bQTEEndCalled = false
  self.bQTEStarted = false
  self.bCountdownEnabled = false
  self.PendingNodeID = nil
  self.CommonInHandle = nil
  self.OptionAnimHandle = nil
  self.CommonOutHandle = nil
  self.ClickOutTime = 0.3
  self.HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_Scenario_DialogueB_CountDown:OnShow()
  _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:OnShow")
  self.ParentSubModule.SubSystems.ScenarioUISys.QTEController = self
  self.IsOpen = false
  self.HasSelectedOption = false
  self.bPlayAnimOutStarted = false
  self.bQTEEndCalled = false
  self.bQTEStarted = false
  self.bCountdownEnabled = false
  self.PendingNodeID = nil
end

function c_UMG_Scenario_DialogueB_CountDown:OnHidden()
  _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:OnHidden")
  self:StopCountDown()
  self:ClearAnimationTimers()
  self:UnRegisterQTESkipEvent()
  if self.ParentSubModule.SubSystems.ScenarioUISys.QTEController == self then
    self.ParentSubModule.SubSystems.ScenarioUISys.QTEController = nil
  end
  self.IsOpen = false
  self.HasSelectedOption = false
end

function c_UMG_Scenario_DialogueB_CountDown:OnUnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:OnUnInitialize")
  self:StopCountDown()
  self:ClearAnimationTimers()
  self.ParentSubModule.SubSystems.ScenarioUISys:ResetQTEStateOnScenarioEnd()
  self.IsOpen = false
  self.HasSelectedOption = false
  self.bPlayAnimOutStarted = false
  self.bQTEEndCalled = false
  self.bQTEStarted = false
  self.bCountdownEnabled = false
  self.PendingNodeID = nil
  if self.HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.HandleInputDeviceChanged)
    self.HandleInputDeviceChanged = nil
  end
  self:UnRegisterQTESkipEvent()
  if self.Handle_OnSkipCurScenarioEvent then
    self.ParentSubModule.SubSystems.ScenarioUISys:UnRegisterOnSkipCurScenarioEvent(self.Handle_OnSkipCurScenarioEvent)
    self.Handle_OnSkipCurScenarioEvent = nil
  end
  if self.Handle_OnContinueCurScenarioEvent then
    self.ParentSubModule.SubSystems.ScenarioUISys:UnRegisterOnContinueCurScenarioEvent(self.Handle_OnContinueCurScenarioEvent)
    self.Handle_OnContinueCurScenarioEvent = nil
  end
end

function c_UMG_Scenario_DialogueB_CountDown:OnOpenScenarioWidget(OpenData)
  _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:OnOpenScenarioWidget")
  self:StopCountDown()
  self:ResetCountDownAnimationProgress()
  self:ClearAnimationTimers()
  self:UnRegisterScenarioEvents()
  self.IsOpen = false
  self.bPlayAnimOutStarted = false
  self.bQTEEndCalled = false
  self.bQTEStarted = false
  self.PendingNodeID = nil
  if not self.OnQTESkipHandle then
    self.OnQTESkipHandle = self.ParentSubModule.SubSystems.ScenarioUISys:RegisterQTESkipEvent(self, self.OnQTESkip)
  end
  if not self.Handle_OnSkipCurScenarioEvent then
    self.Handle_OnSkipCurScenarioEvent = self.ParentSubModule.SubSystems.ScenarioUISys:RegisterOnSkipCurScenarioEvent(self, self.OnSkipCurScenario)
  end
  if not self.Handle_OnContinueCurScenarioEvent then
    self.Handle_OnContinueCurScenarioEvent = self.ParentSubModule.SubSystems.ScenarioUISys:RegisterOnContinueCurScenarioEvent(self, self.OnContinueCurScenario)
  end
  if self.WidgetBP then
    self.HasSelectedOption = false
    self.bPlayAnimOutStarted = false
    self.bQTEEndCalled = false
    self:ResetOptionInteraction()
    if OpenData and _SP.SPUtil.CountTableNum(OpenData) > 0 then
      local bCountdownEnabled = tostring(OpenData.CountdownSwitch) == "1"
      if bCountdownEnabled then
        local RequiredParams = {
          "CountDown",
          "LeftNodeID",
          "RightNodeID",
          "TimeOutNodeID",
          "LeftNodeTextID",
          "RightNodeTextID",
          "LeftNodeMartianTextID",
          "RightNodeMartianTextID"
        }
        local bParamValid = true
        for _, ParamName in ipairs(RequiredParams) do
          if nil == OpenData[ParamName] or tostring(OpenData[ParamName]) == "" then
            _SP.Logger.LogError("c_UMG_Scenario_DialogueB_CountDown:OnOpenScenarioWidget - Missing " .. ParamName .. " in Param")
            bParamValid = false
          end
        end
        for _, NodeParamName in ipairs({
          "LeftNodeID",
          "RightNodeID",
          "TimeOutNodeID"
        }) do
          if not tonumber(OpenData[NodeParamName]) then
            _SP.Logger.LogError("c_UMG_Scenario_DialogueB_CountDown:OnOpenScenarioWidget - Invalid " .. NodeParamName .. ": " .. tostring(OpenData[NodeParamName]))
            bParamValid = false
          end
        end
        for _, TextParamName in ipairs({
          "LeftNodeTextID",
          "RightNodeTextID",
          "LeftNodeMartianTextID",
          "RightNodeMartianTextID"
        }) do
          if not tonumber(OpenData[TextParamName]) then
            _SP.Logger.LogError("c_UMG_Scenario_DialogueB_CountDown:OnOpenScenarioWidget - Invalid " .. TextParamName .. ": " .. tostring(OpenData[TextParamName]))
            bParamValid = false
          end
        end
        local CountDown = tonumber(OpenData.CountDown)
        if not CountDown or CountDown <= 0 then
          _SP.Logger.LogError("c_UMG_Scenario_DialogueB_CountDown:OnOpenScenarioWidget - Invalid CountDown: " .. tostring(OpenData.CountDown))
          bParamValid = false
        end
        if not bParamValid then
          self:UnRegisterScenarioEvents()
          return
        end
      else
        local RequiredParams = {
          "LeftNodeID",
          "RightNodeID",
          "LeftNodeTextID",
          "RightNodeTextID",
          "LeftNodeMartianTextID",
          "RightNodeMartianTextID"
        }
        local bParamValid = true
        for _, ParamName in ipairs(RequiredParams) do
          if nil == OpenData[ParamName] or tostring(OpenData[ParamName]) == "" then
            _SP.Logger.LogError("c_UMG_Scenario_DialogueB_CountDown:OnOpenScenarioWidget - Missing " .. ParamName .. " in Param")
            bParamValid = false
          end
        end
        if not bParamValid then
          self:UnRegisterScenarioEvents()
          return
        end
      end
      self.OpenData = OpenData
      self.bCountdownEnabled = bCountdownEnabled
      self:SetCountdownEnabled(self.bCountdownEnabled)
      self.LeftNodeID = tonumber(OpenData.LeftNodeID)
      self.RightNodeID = tonumber(OpenData.RightNodeID)
      self.TimeOutNodeID = bCountdownEnabled and tonumber(OpenData.TimeOutNodeID) or nil
      self.IsOpen = true
      if bCountdownEnabled and self.TimeOutNodeID then
        self.ParentSubModule.SubSystems.ScenarioUISys.OnQTETimeOutNodeOpenedEvent:Broadcast(self.TimeOutNodeID)
      end
      self.ParentSubModule.SubSystems.ScenarioUISys:OnQTEStart()
      self.bQTEStarted = true
      self:InitOptionText(OpenData)
      self:SetPosition(OpenData.OptionPosition)
      self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      if self.WidgetBP.Common_In then
        self.WidgetBP:PlayAnimation(self.WidgetBP.Common_In)
      end
      local AnimEndTime = 0.25
      if self.WidgetBP.Common_In then
        AnimEndTime = self.WidgetBP.Common_In:GetEndTime()
      end
      self.CommonInHandle = self.ViewModel:StartTimer_Callback(AnimEndTime, self, self.OnCommonInFinished, {})
    else
      self:UnRegisterScenarioEvents()
    end
  end
end

function c_UMG_Scenario_DialogueB_CountDown:ResetCountDownAnimationProgress()
  if self.WidgetBP and self.WidgetBP:IsValid() and self.WidgetBP.Progress_Color_Change then
    local CountDownAnimation = self.WidgetBP.Progress_Color_Change
    self.WidgetBP:PauseAnimation(CountDownAnimation)
    self.WidgetBP:SetAnimationCurrentTime(CountDownAnimation, 0)
    self.WidgetBP:SetPlaybackSpeed(CountDownAnimation, 1)
    _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:ResetCountDownAnimationProgress - Reset Progress_Color_Change")
  end
  self:SetCountdownPercent(1)
end

function c_UMG_Scenario_DialogueB_CountDown:OnCommonInFinished()
  _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:OnCommonInFinished")
  self.CommonInHandle = nil
  if not self.IsOpen or self.bQTEEndCalled or self.IsPaused then
    _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:OnCommonInFinished - Widget is no longer active")
    return
  end
  self:PlayLoopAnim()
  if self.bCountdownEnabled and self.OpenData and self.OpenData.CountDown and self.OpenData.CountDown ~= "" then
    self:InitCountDown(self.OpenData)
  end
end

function c_UMG_Scenario_DialogueB_CountDown:SetCountdownEnabled(bEnabled)
  local Visibility = bEnabled and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("Overlay_Time_Visibility", Visibility)
  if not bEnabled then
    self:StopCountDown()
  end
end

function c_UMG_Scenario_DialogueB_CountDown:CloseScenarioWidget()
  _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:CloseScenarioWidget")
  self:StopCountDown()
  self:ClearAnimationTimers()
  self:UnRegisterScenarioEvents()
  if self.WidgetBP and self.WidgetBP:IsValid() and self.WidgetBP.Common_Out then
    self.WidgetBP:StopAllAnimations()
    local AnimEndTime = self.WidgetBP.Common_Out:GetEndTime()
    self.WidgetBP:PlayAnimation(self.WidgetBP.Common_Out)
    _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:CloseScenarioWidget - Common_Out started")
    if AnimEndTime > 0 then
      self.CommonOutHandle = self.ViewModel:StartTimer_Callback(AnimEndTime, self, self.AnimCommonOutPlayEnd, {})
    else
      self:AnimCommonOutPlayEnd()
    end
  else
    self:AnimCommonOutPlayEnd()
  end
end

function c_UMG_Scenario_DialogueB_CountDown:PauseCountDownColorAnimation()
  if self.WidgetBP and self.WidgetBP:IsValid() and self.WidgetBP.Progress_Color_Change then
    self.WidgetBP:PauseAnimation(self.WidgetBP.Progress_Color_Change)
  end
end

function c_UMG_Scenario_DialogueB_CountDown:UnRegisterQTESkipEvent()
  if self.OnQTESkipHandle then
    self.ParentSubModule.SubSystems.ScenarioUISys:UnRegisterQTESkipEvent(self.OnQTESkipHandle)
    self.OnQTESkipHandle = nil
  end
end

function c_UMG_Scenario_DialogueB_CountDown:UnRegisterScenarioEvents()
  self:UnRegisterQTESkipEvent()
  if self.Handle_OnSkipCurScenarioEvent then
    self.ParentSubModule.SubSystems.ScenarioUISys:UnRegisterOnSkipCurScenarioEvent(self.Handle_OnSkipCurScenarioEvent)
    self.Handle_OnSkipCurScenarioEvent = nil
  end
  if self.Handle_OnContinueCurScenarioEvent then
    self.ParentSubModule.SubSystems.ScenarioUISys:UnRegisterOnContinueCurScenarioEvent(self.Handle_OnContinueCurScenarioEvent)
    self.Handle_OnContinueCurScenarioEvent = nil
  end
end

function c_UMG_Scenario_DialogueB_CountDown:ClearAnimationTimers()
  if self.ViewModel then
    for _, HandleName in ipairs({
      "CommonInHandle",
      "OptionAnimHandle",
      "CommonOutHandle"
    }) do
      local Handle = self[HandleName]
      if Handle then
        self.ViewModel:ClearTimer(Handle)
        self[HandleName] = nil
      end
    end
  end
end

function c_UMG_Scenario_DialogueB_CountDown:SetPosition(InPositionParam)
  local PositionX = 0
  local PositionY = 675
  if InPositionParam and "" ~= InPositionParam then
    local PositionArr = _SP.SPUtil.split(InPositionParam, ",")
    local ConfiguredX = PositionArr and tonumber(PositionArr[1])
    local ConfiguredY = PositionArr and tonumber(PositionArr[2])
    if ConfiguredX and ConfiguredY then
      PositionX = ConfiguredX
      PositionY = ConfiguredY
    else
      _SP.Logger.LogWarn("c_UMG_Scenario_DialogueB_CountDown:SetPosition - OptionPosition is invalid: " .. tostring(InPositionParam))
    end
  end
  if not (self.WidgetBP and self.WidgetBP:IsValid()) or not self.WidgetBP.Overlay_Countdown then
    _SP.Logger.LogWarn("c_UMG_Scenario_DialogueB_CountDown:SetPosition - Overlay_Countdown is invalid")
    return
  end
  local Slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.Overlay_Countdown)
  if not Slot then
    _SP.Logger.LogWarn("c_UMG_Scenario_DialogueB_CountDown:SetPosition - Overlay_Countdown slot is nil")
    return
  end
  local Anchors = Slot:GetAnchors()
  Anchors.Minimum = UE.FVector2D(0.5, 0.5)
  Anchors.Maximum = UE.FVector2D(0.5, 0.5)
  Slot:SetAnchors(Anchors)
  Slot:SetPosition(UE.FVector2D(PositionX, PositionY))
  _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:SetPosition - Position: " .. tostring(PositionX) .. "," .. tostring(PositionY))
end

function c_UMG_Scenario_DialogueB_CountDown:StopCountDown()
  self:PauseCountDownColorAnimation()
  if self.CountDownHandle and self.ViewModel then
    self.ViewModel:ClearTimer(self.CountDownHandle)
    self.CountDownHandle = nil
  end
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  self.IsPaused = false
end

function c_UMG_Scenario_DialogueB_CountDown:TryMarkOptionSelected()
  if self.HasSelectedOption then
    return false
  end
  self.HasSelectedOption = true
  return true
end

function c_UMG_Scenario_DialogueB_CountDown:SetLeftOptionInteractable(bInteractable)
  if self.WidgetBP and self.WidgetBP:IsValid() and self.WidgetBP.UMG_CountDown_Left then
    local Visibility = bInteractable and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.HitTestInvisible
    self.WidgetBP.UMG_CountDown_Left:SetVisibility(Visibility)
  end
end

function c_UMG_Scenario_DialogueB_CountDown:SetRightOptionInteractable(bInteractable)
  if self.WidgetBP and self.WidgetBP:IsValid() and self.WidgetBP.UMG_CountDown_Right then
    local Visibility = bInteractable and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.HitTestInvisible
    self.WidgetBP.UMG_CountDown_Right:SetVisibility(Visibility)
  end
end

function c_UMG_Scenario_DialogueB_CountDown:ResetOptionInteraction()
  self:SetLeftOptionInteractable(true)
  self:SetRightOptionInteractable(true)
end

function c_UMG_Scenario_DialogueB_CountDown:LockOptionInteractionAfterLeftSelected()
  _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:LockOptionInteractionAfterLeftSelected")
  self:SetLeftOptionInteractable(true)
  self:SetRightOptionInteractable(false)
end

function c_UMG_Scenario_DialogueB_CountDown:LockOptionInteractionAfterRightSelected()
  _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:LockOptionInteractionAfterRightSelected")
  self:SetLeftOptionInteractable(false)
  self:SetRightOptionInteractable(true)
end

function c_UMG_Scenario_DialogueB_CountDown:InitCountDown(InOpenData)
  _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:InitCountDown - Start")
  local DefaultTime = tonumber(InOpenData.CountDown)
  if not DefaultTime or DefaultTime <= 0 then
    _SP.Logger.LogWarn("c_UMG_Scenario_DialogueB_CountDown:InitCountDown - Invalid CountDown, skip countdown")
    return
  end
  self:StopCountDown()
  self.TotalTime = DefaultTime
  self.ElapsedTime = 0
  self.IsPaused = false
  self.AnimPlaybackSpeed = 1 / DefaultTime
  self.CountDownHandle = self.ViewModel:StartTimer_Callback(DefaultTime, self, self.TimeOutHandle, {})
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self:SetCountdownPercent(1)
  if self.WidgetBP.Progress_Color_Change then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Progress_Color_Change, 0, 1, 0, self.AnimPlaybackSpeed)
  end
end

function c_UMG_Scenario_DialogueB_CountDown:SetCountdownPercent(CurrentPercent)
  if self.WidgetBP and self.WidgetBP:IsValid() then
    if self.WidgetBP.Pro_Countdown_Left then
      self.WidgetBP.Pro_Countdown_Left:SetPercent(CurrentPercent)
    end
    if self.WidgetBP.Slider_Glow_L then
      self.WidgetBP.Slider_Glow_L:SetValue(CurrentPercent)
    end
    if self.WidgetBP.Slider_Particle_L then
      self.WidgetBP.Slider_Particle_L:SetValue(CurrentPercent)
    end
    if self.WidgetBP.Pro_Countdown_Right then
      self.WidgetBP.Pro_Countdown_Right:SetPercent(CurrentPercent)
    end
    if self.WidgetBP.Slider_Glow_R then
      self.WidgetBP.Slider_Glow_R:SetValue(CurrentPercent)
    end
    if self.WidgetBP.Slider_Particle_R then
      self.WidgetBP.Slider_Particle_R:SetValue(CurrentPercent)
    end
  end
end

function c_UMG_Scenario_DialogueB_CountDown:OnCoreTick(DeltaTime)
  if self.IsPaused then
    return
  end
  self.ElapsedTime = self.ElapsedTime + DeltaTime
  local Progress = math.max(0, 1 - self.ElapsedTime / self.TotalTime)
  self:SetCountdownPercent(Progress)
end

function c_UMG_Scenario_DialogueB_CountDown:InitOptionText(InOpenData)
  _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:InitOptionText")
  if InOpenData.LeftNodeTextID and InOpenData.LeftNodeTextID ~= "" then
    self:SetWidgetLuaBindingLocalizedText("UMG_CountDown_Left_Txt_Hint_Text", tonumber(InOpenData.LeftNodeTextID))
  end
  if InOpenData.LeftNodeMartianTextID and "" ~= InOpenData.LeftNodeMartianTextID then
    local LeftNodeMartianTextID = tonumber(InOpenData.LeftNodeMartianTextID)
    if LeftNodeMartianTextID then
      self.ViewModel:SetWidgetLuaBindingScenarioLocalized(self.ControllerID, "UMG_CountDown_Left_Txt_Martian_Text", LeftNodeMartianTextID)
    else
      _SP.Logger.LogWarn("c_UMG_Scenario_DialogueB_CountDown:InitOptionText - Invalid LeftNodeMartianTextID: " .. tostring(InOpenData.LeftNodeMartianTextID))
    end
  end
  if InOpenData.RightNodeTextID and "" ~= InOpenData.RightNodeTextID then
    self:SetWidgetLuaBindingLocalizedText("UMG_CountDown_Right_Txt_Hint_Text", tonumber(InOpenData.RightNodeTextID))
  end
  if InOpenData.RightNodeMartianTextID and "" ~= InOpenData.RightNodeMartianTextID then
    local RightNodeMartianTextID = tonumber(InOpenData.RightNodeMartianTextID)
    if RightNodeMartianTextID then
      self.ViewModel:SetWidgetLuaBindingScenarioLocalized(self.ControllerID, "UMG_CountDown_Right_Txt_Martian_Text", RightNodeMartianTextID)
    else
      _SP.Logger.LogWarn("c_UMG_Scenario_DialogueB_CountDown:InitOptionText - Invalid RightNodeMartianTextID: " .. tostring(InOpenData.RightNodeMartianTextID))
    end
  end
end

function c_UMG_Scenario_DialogueB_CountDown:TimeOutHandle()
  _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:TimeOutHandle - Start timeout handling")
  if not self.bCountdownEnabled then
    _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:TimeOutHandle - Countdown is disabled")
    return
  end
  if not (not self.bQTEEndCalled and self.bQTEStarted and self.IsOpen) or self.HasSelectedOption then
    _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:TimeOutHandle - QTE is no longer active, ignore timeout")
    return
  end
  self:StopCountDown()
  if self.TimeOutNodeID ~= nil and self.TimeOutNodeID ~= "" then
    self:SelectDefaultOption()
  else
    _SP.Logger.LogError("c_UMG_Scenario_DialogueB_CountDown:TimeOutHandle - Missing TimeOutNodeID, cannot select default option")
  end
end

function c_UMG_Scenario_DialogueB_CountDown:SelectDefaultOption()
  _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:SelectDefaultOption - Start default option selection")
  if self.TimeOutNodeID ~= nil and self.TimeOutNodeID ~= "" then
    if not self:TryMarkOptionSelected() then
      _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:SelectDefaultOption - Option already selected, ignore timeout selection")
      return
    end
    if self.OpenData.LeftNodeID and tostring(self.OpenData.LeftNodeID) == tostring(self.TimeOutNodeID) then
      self:LockOptionInteractionAfterLeftSelected()
      self:PlayAutoSelectOptionAnim(self.WidgetBP and self.WidgetBP.UMG_CountDown_Left, self.OpenData.LeftNodeID)
    elseif self.OpenData.RightNodeID and tostring(self.OpenData.RightNodeID) == tostring(self.TimeOutNodeID) then
      self:LockOptionInteractionAfterRightSelected()
      self:PlayAutoSelectOptionAnim(self.WidgetBP and self.WidgetBP.UMG_CountDown_Right, self.OpenData.RightNodeID)
    else
      _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:SelectDefaultOption - TimeOutNodeID does not match visible options, play out directly")
      self:SetLeftOptionInteractable(false)
      self:SetRightOptionInteractable(false)
      self:CommitOptionQTEEnd(self.TimeOutNodeID, "TimeoutPressStart")
      self:PlayAnimOut(self.TimeOutNodeID)
    end
  else
    _SP.Logger.LogError("c_UMG_Scenario_DialogueB_CountDown:SelectDefaultOption - Missing TimeOutNodeID, cannot select default option")
  end
end

function c_UMG_Scenario_DialogueB_CountDown:PlayAutoSelectOptionAnim(OptionWidget, NextNodeIndex)
  if not (self.WidgetBP and self.WidgetBP:IsValid()) or not OptionWidget then
    _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:PlayAutoSelectOptionAnim - Option widget invalid, play out directly")
    self:CommitOptionQTEEnd(NextNodeIndex, "TimeoutPressStart")
    self:PlayAnimOut(NextNodeIndex)
    return
  end
  if OptionWidget.Panel_Select then
    OptionWidget.Panel_Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if OptionWidget.Press then
    OptionWidget:PlayAnimation(OptionWidget.Press)
    self:CommitOptionQTEEnd(NextNodeIndex, "TimeoutPressStart")
  else
    self:CommitOptionQTEEnd(NextNodeIndex, "TimeoutPressStart")
  end
  if OptionWidget.Click then
    local AnimEndTime = self.ClickOutTime
    self.OptionAnimHandle = self.ViewModel:StartTimer_Callback(AnimEndTime, self, self.PlayAnimOut, {NextNodeIndex})
    OptionWidget:PlayAnimation(OptionWidget.Click)
  else
    self:PlayAnimOut(NextNodeIndex)
  end
end

function c_UMG_Scenario_DialogueB_CountDown:CallQTEEnd(NextNodeIndex)
  _SP.Logger.Log("[Linc] c_UMG_Scenario_DialogueB_CountDown:CallQTEEnd - NodeID: " .. tostring(NextNodeIndex))
  self.ParentSubModule.SubSystems.ScenarioUISys:OnQTEEnd(tonumber(NextNodeIndex))
end

function c_UMG_Scenario_DialogueB_CountDown:CallQTEEndOnce(NextNodeIndex, EndReason)
  EndReason = EndReason or "Unknown"
  _SP.Logger.Log("[Linc] c_UMG_Scenario_DialogueB_CountDown:CallQTEEndOnce - Enter, Reason: " .. tostring(EndReason) .. ", NodeID: " .. tostring(NextNodeIndex) .. ", bQTEEndCalled: " .. tostring(self.bQTEEndCalled) .. ", bQTEStarted: " .. tostring(self.bQTEStarted) .. ", IsOpen: " .. tostring(self.IsOpen) .. ", HasSelectedOption: " .. tostring(self.HasSelectedOption) .. ", PendingNodeID: " .. tostring(self.PendingNodeID))
  if self.bQTEEndCalled then
    _SP.Logger.Log("[Linc] c_UMG_Scenario_DialogueB_CountDown:CallQTEEndOnce - Duplicate ignored, Reason: " .. tostring(EndReason))
    return
  end
  self.bQTEEndCalled = true
  self.bQTEStarted = false
  self:UnRegisterScenarioEvents()
  _SP.Logger.Log("[Linc] c_UMG_Scenario_DialogueB_CountDown:CallQTEEndOnce - Notify OnQTEEnd, Reason: " .. tostring(EndReason) .. ", NodeID: " .. tostring(NextNodeIndex))
  self:CallQTEEnd(NextNodeIndex)
end

function c_UMG_Scenario_DialogueB_CountDown:CommitOptionQTEEnd(NextNodeIndex, EndReason)
  if self.bQTEEndCalled or not self.bQTEStarted then
    _SP.Logger.Log("[Linc] c_UMG_Scenario_DialogueB_CountDown:CommitOptionQTEEnd - QTE already ended" .. " or not started, NodeID: " .. tostring(NextNodeIndex))
    return
  end
  self.PendingNodeID = NextNodeIndex
  self:CallQTEEndOnce(NextNodeIndex, EndReason)
end

function c_UMG_Scenario_DialogueB_CountDown:TrySelectLeftOption()
  _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:TrySelectLeftOption")
  if not self:TryMarkOptionSelected() then
    _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:TrySelectLeftOption - Option already selected, ignore left selection")
    return
  end
  self:StopCountDown()
  self:LockOptionInteractionAfterLeftSelected()
  if self.WidgetBP and self.WidgetBP:IsValid() and self.WidgetBP.UMG_CountDown_Left and self.WidgetBP.UMG_CountDown_Left.Press then
    local AnimEndTime = self.WidgetBP.UMG_CountDown_Left.Press:GetEndTime()
    self.OptionAnimHandle = self.ViewModel:StartTimer_Callback(AnimEndTime, self, self.UMG_CountDown_Left_Btn_Option_PressAnimationPlayEnd, {})
    self.WidgetBP.UMG_CountDown_Left:PlayAnimation(self.WidgetBP.UMG_CountDown_Left.Press)
    self:CommitOptionQTEEnd(self.OpenData.LeftNodeID, "LeftPressStart")
  else
    _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:TrySelectLeftOption - Left press animation missing, continue selection")
    self:CommitOptionQTEEnd(self.OpenData.LeftNodeID, "LeftPressStart")
    self:UMG_CountDown_Left_Btn_Option_PressAnimationPlayEnd()
  end
end

function c_UMG_Scenario_DialogueB_CountDown:TrySelectRightOption()
  _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:TrySelectRightOption")
  if not self:TryMarkOptionSelected() then
    _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:TrySelectRightOption - Option already selected, ignore right selection")
    return
  end
  self:StopCountDown()
  self:LockOptionInteractionAfterRightSelected()
  if self.WidgetBP and self.WidgetBP:IsValid() and self.WidgetBP.UMG_CountDown_Right and self.WidgetBP.UMG_CountDown_Right.Press then
    local AnimEndTime = self.WidgetBP.UMG_CountDown_Right.Press:GetEndTime()
    self.OptionAnimHandle = self.ViewModel:StartTimer_Callback(AnimEndTime, self, self.UMG_CountDown_Right_Btn_Option_PressAnimationPlayEnd, {})
    self.WidgetBP.UMG_CountDown_Right:PlayAnimation(self.WidgetBP.UMG_CountDown_Right.Press)
    self:CommitOptionQTEEnd(self.OpenData.RightNodeID, "RightPressStart")
  else
    _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:TrySelectRightOption - Right press animation missing, continue selection")
    self:CommitOptionQTEEnd(self.OpenData.RightNodeID, "RightPressStart")
    self:UMG_CountDown_Right_Btn_Option_PressAnimationPlayEnd()
  end
end

function c_UMG_Scenario_DialogueB_CountDown:UMG_CountDown_Left_Btn_Option_PressAnimationPlayEnd()
  _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:UMG_CountDown_Left_Btn_Option_PressAnimationPlayEnd")
  self.OptionAnimHandle = nil
  self:StopCountDown()
  if self.WidgetBP and self.WidgetBP:IsValid() and self.WidgetBP.UMG_CountDown_Left and self.WidgetBP.UMG_CountDown_Left.Click then
    local AnimEndTime = self.ClickOutTime
    self.OptionAnimHandle = self.ViewModel:StartTimer_Callback(AnimEndTime, self, self.UMG_CountDown_Left_Btn_Option_ReleaseAnimationPlayEnd, {})
    self.WidgetBP.UMG_CountDown_Left:PlayAnimation(self.WidgetBP.UMG_CountDown_Left.Click)
  else
    _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:UMG_CountDown_Left_Btn_Option_PressAnimationPlayEnd - Left click animation missing, finish selection")
    self:UMG_CountDown_Left_Btn_Option_ReleaseAnimationPlayEnd()
  end
end

function c_UMG_Scenario_DialogueB_CountDown:UMG_CountDown_Right_Btn_Option_PressAnimationPlayEnd()
  _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:UMG_CountDown_Right_Btn_Option_PressAnimationPlayEnd")
  self.OptionAnimHandle = nil
  self:StopCountDown()
  if self.WidgetBP and self.WidgetBP:IsValid() and self.WidgetBP.UMG_CountDown_Right and self.WidgetBP.UMG_CountDown_Right.Click then
    local AnimEndTime = self.ClickOutTime
    self.OptionAnimHandle = self.ViewModel:StartTimer_Callback(AnimEndTime, self, self.UMG_CountDown_Right_Btn_Option_ReleaseAnimationPlayEnd, {})
    self.WidgetBP.UMG_CountDown_Right:PlayAnimation(self.WidgetBP.UMG_CountDown_Right.Click)
  else
    _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:UMG_CountDown_Right_Btn_Option_PressAnimationPlayEnd - Right click animation missing, finish selection")
    self:UMG_CountDown_Right_Btn_Option_ReleaseAnimationPlayEnd()
  end
end

function c_UMG_Scenario_DialogueB_CountDown:BindEvent_UMG_CountDown_Left_Btn_Option_OnPressed()
  _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:BindEvent_UMG_CountDown_Left_Btn_Option_OnPressed")
  self:TrySelectLeftOption()
end

function c_UMG_Scenario_DialogueB_CountDown:BindEvent_UMG_CountDown_Left_Btn_Option_OnReleased()
  _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:BindEvent_UMG_CountDown_Left_Btn_Option_OnReleased")
end

function c_UMG_Scenario_DialogueB_CountDown:BindEvent_UMG_CountDown_Left_Btn_Option_OnClicked()
  _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:BindEvent_UMG_CountDown_Left_Btn_Option_OnClicked")
end

function c_UMG_Scenario_DialogueB_CountDown:UMG_CountDown_Left_Btn_Option_ReleaseAnimationPlayEnd()
  _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:UMG_CountDown_Left_Btn_Option_ReleaseAnimationPlayEnd")
  if self.WidgetBP and self.WidgetBP:IsValid() and self.WidgetBP.UMG_CountDown_Left then
    if self.OpenData.LeftNodeID and self.OpenData.LeftNodeID ~= "" then
      self:PlayAnimOut(self.OpenData.LeftNodeID)
    else
      _SP.Logger.LogError("c_UMG_Scenario_DialogueB_CountDown:UMG_CountDown_Left_Btn_Option_ReleaseAnimationPlayEnd - Missing LeftNodeID, cannot play out")
    end
  end
end

function c_UMG_Scenario_DialogueB_CountDown:BindEvent_UMG_CountDown_Left_Btn_Option_OnHovered()
  if self.HasSelectedOption then
    _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:BindEvent_UMG_CountDown_Left_Btn_Option_OnHovered - Option already selected, ignore left hover")
    return
  end
  if self.WidgetBP and self.WidgetBP:IsValid() and self.WidgetBP.UMG_CountDown_Left then
    self.WidgetBP.UMG_CountDown_Left.Panel_Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if self.WidgetBP.UMG_CountDown_Left.Hover_In then
      self.WidgetBP.UMG_CountDown_Left:PlayAnimation(self.WidgetBP.UMG_CountDown_Left.Hover_In)
    end
  end
end

function c_UMG_Scenario_DialogueB_CountDown:BindEvent_UMG_CountDown_Left_Btn_Option_OnUnhovered()
  if self.HasSelectedOption then
    _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:BindEvent_UMG_CountDown_Left_Btn_Option_OnUnhovered - Option already selected, ignore left unhover")
    return
  end
  if self.WidgetBP and self.WidgetBP:IsValid() and self.WidgetBP.UMG_CountDown_Left and self.WidgetBP.UMG_CountDown_Left.Hover_Out then
    self.WidgetBP.UMG_CountDown_Left:PlayAnimation(self.WidgetBP.UMG_CountDown_Left.Hover_Out)
  end
end

function c_UMG_Scenario_DialogueB_CountDown:BindEvent_UMG_CountDown_Right_Btn_Option_OnPressed()
  _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:BindEvent_UMG_CountDown_Right_Btn_Option_OnPressed")
  self:TrySelectRightOption()
end

function c_UMG_Scenario_DialogueB_CountDown:BindEvent_UMG_CountDown_Right_Btn_Option_OnReleased()
  _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:BindEvent_UMG_CountDown_Right_Btn_Option_OnReleased")
end

function c_UMG_Scenario_DialogueB_CountDown:BindEvent_UMG_CountDown_Right_Btn_Option_OnClicked()
  _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:BindEvent_UMG_CountDown_Right_Btn_Option_OnClicked")
end

function c_UMG_Scenario_DialogueB_CountDown:UMG_CountDown_Right_Btn_Option_ReleaseAnimationPlayEnd()
  _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:UMG_CountDown_Right_Btn_Option_ReleaseAnimationPlayEnd")
  if self.WidgetBP and self.WidgetBP:IsValid() and self.WidgetBP.UMG_CountDown_Right then
    if self.OpenData.RightNodeID and self.OpenData.RightNodeID ~= "" then
      self:PlayAnimOut(self.OpenData.RightNodeID)
    else
      _SP.Logger.LogError("c_UMG_Scenario_DialogueB_CountDown:UMG_CountDown_Right_Btn_Option_ReleaseAnimationPlayEnd - Missing RightNodeID, cannot play out")
    end
  end
end

function c_UMG_Scenario_DialogueB_CountDown:BindEvent_UMG_CountDown_Right_Btn_Option_OnHovered()
  if self.HasSelectedOption then
    _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:BindEvent_UMG_CountDown_Right_Btn_Option_OnHovered - Option already selected, ignore right hover")
    return
  end
  if self.WidgetBP and self.WidgetBP:IsValid() and self.WidgetBP.UMG_CountDown_Right then
    self.WidgetBP.UMG_CountDown_Right.Panel_Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if self.WidgetBP.UMG_CountDown_Right.Hover_In then
      self.WidgetBP.UMG_CountDown_Right:PlayAnimation(self.WidgetBP.UMG_CountDown_Right.Hover_In)
    end
  end
end

function c_UMG_Scenario_DialogueB_CountDown:BindEvent_UMG_CountDown_Right_Btn_Option_OnUnhovered()
  if self.HasSelectedOption then
    _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:BindEvent_UMG_CountDown_Right_Btn_Option_OnUnhovered - Option already selected, ignore right unhover")
    return
  end
  if self.WidgetBP and self.WidgetBP:IsValid() and self.WidgetBP.UMG_CountDown_Right and self.WidgetBP.UMG_CountDown_Right.Hover_Out then
    self.WidgetBP.UMG_CountDown_Right:PlayAnimation(self.WidgetBP.UMG_CountDown_Right.Hover_Out)
  end
end

function c_UMG_Scenario_DialogueB_CountDown:PlayLoopAnim()
  _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:PlayLoopAnim")
  if self.WidgetBP and self.WidgetBP:IsValid() and self.WidgetBP.Common_Loop then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Common_Loop, 0, 0)
  end
end

function c_UMG_Scenario_DialogueB_CountDown:PlayAnimOut(NextNodeIndex)
  _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:PlayAnimOut - NextNodeIndex: " .. tostring(NextNodeIndex))
  self.PendingNodeID = NextNodeIndex
  self.OptionAnimHandle = nil
  self:StopCountDown()
  if self.WidgetBP and self.IsOpen then
    self.IsOpen = false
    self.bPlayAnimOutStarted = true
    self.ParentSubModule.SubSystems.ScenarioSys.DynamicUIManager:CloseDynamicWidget(self.ControllerID)
  elseif not self.bPlayAnimOutStarted then
    _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:PlayAnimOut - Widget is not open before play out starts")
  else
    _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:PlayAnimOut - Play out already started, wait for existing QTE end")
  end
end

function c_UMG_Scenario_DialogueB_CountDown:AnimCommonOutPlayEnd(NextNodeIndex)
  _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:AnimCommonOutPlayEnd - Enter")
  self.CommonOutHandle = nil
  if self.WidgetBP and self.WidgetBP:IsValid() then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
    _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:AnimCommonOutPlayEnd - Set WidgetBP collapsed")
  end
end

function c_UMG_Scenario_DialogueB_CountDown:OnQTESkip()
  _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:OnQTESkip")
  self:StopCountDown()
  self:UnRegisterQTESkipEvent()
  if self.WidgetBP and self.WidgetBP:IsValid() then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if self.TimeOutNodeID ~= nil and self.TimeOutNodeID ~= "" then
    self.PendingNodeID = self.TimeOutNodeID
  else
    _SP.Logger.LogError("c_UMG_Scenario_DialogueB_CountDown:OnQTESkip - Missing TimeOutNodeID, cannot finish QTE skip")
    return
  end
  self.ParentSubModule.SubSystems.ScenarioSys.DynamicUIManager:CloseDynamicWidget(self.ControllerID)
  if self.bQTEStarted then
    _SP.Logger.Log("[Linc] c_UMG_Scenario_DialogueB_CountDown:CallQTEEndOnce - Request from OnQTESkip, NodeID: " .. tostring(self.TimeOutNodeID))
    self:CallQTEEndOnce(self.TimeOutNodeID, "OnQTESkip")
  end
end

function c_UMG_Scenario_DialogueB_CountDown:OnSkipCurScenario()
  _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:OnSkipCurScenario")
  if self.WidgetBP and self.WidgetBP:IsValid() then
    if self.CountDownHandle and self.ViewModel then
      self.ViewModel:PauseTimerByHandleID(self.CountDownHandle)
    end
    self.IsPaused = true
    if self.WidgetBP.Progress_Color_Change then
      self.WidgetBP:SetPlaybackSpeed(self.WidgetBP.Progress_Color_Change, 0)
    end
  end
end

function c_UMG_Scenario_DialogueB_CountDown:OnContinueCurScenario()
  _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:OnContinueCurScenario")
  if self.WidgetBP and self.WidgetBP:IsValid() then
    if self.CountDownHandle and self.ViewModel then
      self.ViewModel:ContinueTimerByHandleID(self.CountDownHandle)
    end
    self.IsPaused = false
    if self.WidgetBP.Progress_Color_Change and self.AnimPlaybackSpeed then
      self.WidgetBP:SetPlaybackSpeed(self.WidgetBP.Progress_Color_Change, self.AnimPlaybackSpeed)
    end
  end
end

function c_UMG_Scenario_DialogueB_CountDown:LK_Key_F_OnKeyPressed()
  _SP.Logger.Log("c_UMG_Scenario_DialogueB_CountDown:LK_Key_F_OnKeyPressed")
end

function c_UMG_Scenario_DialogueB_CountDown:OnKeyHappened_UIManager(IsPressed, UIInputEvent)
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis then
    return false
  end
  if not self.WidgetBP:IsVisible() then
    return false
  end
  if (UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_A or UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_F) and IsPressed then
    self:LK_Key_F_OnKeyPressed()
    return true
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LB then
    if IsPressed then
      self:TrySelectLeftOption()
    end
    return true
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RB then
    if IsPressed then
      self:TrySelectRightOption()
    end
    return true
  end
  return true
end

function c_UMG_Scenario_DialogueB_CountDown:OnInputDeviceChanged(DeviceType)
  if 1 == DeviceType then
    self:SetOptionState(false)
  elseif 2 == DeviceType then
    self:SetOptionState(true)
  elseif 3 == DeviceType then
    self:SetOptionState(false)
  end
end

function c_UMG_Scenario_DialogueB_CountDown:SetOptionState(bShowInputPrompt)
  if self.WidgetBP then
    if self.WidgetBP.UMG_CountDown_Left and self.WidgetBP.UMG_CountDown_Left.UMG_InputPrompt_Left then
      if bShowInputPrompt then
        self.WidgetBP.UMG_CountDown_Left.UMG_InputPrompt_Left:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      else
        self.WidgetBP.UMG_CountDown_Left.UMG_InputPrompt_Left:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
    if self.WidgetBP.UMG_CountDown_Right and self.WidgetBP.UMG_CountDown_Right.UMG_InputPrompt_Right then
      if bShowInputPrompt then
        self.WidgetBP.UMG_CountDown_Right.UMG_InputPrompt_Right:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      else
        self.WidgetBP.UMG_CountDown_Right.UMG_InputPrompt_Right:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
  end
end

return c_UMG_Scenario_DialogueB_CountDown
