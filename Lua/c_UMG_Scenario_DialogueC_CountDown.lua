local c_UMG_Scenario_DialogueC_CountDown = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/DynamicControllerBase/c_UMG_Scenario_DynamicControllerBase")
local CountDownAudioEventPath = "/Game/Audio/WwiseAudio/Events/v1/Sys/Sys_UI/Sys_UI_Interact/AKE_Play_Sys_UI_Interact_Screen_Scenario_CountDown_In.AKE_Play_Sys_UI_Interact_Screen_Scenario_CountDown_In"
local OptionWidgetNames = {
  Left = "UMG_CountDown_Left",
  Right = "UMG_CountDown_Right",
  LeftDown = "UMG_CountDown_Left_Down",
  RightDown = "UMG_CountDown_Right_Down"
}
local OptionParamKeys = {
  Left = {
    Index = "LeftNodeIndex",
    TextID = "LeftNodeTextID",
    MartianTextID = "LeftNodeMartianTextID"
  },
  Right = {
    Index = "RightNodeIndex",
    TextID = "RightNodeTextID",
    MartianTextID = "RightNodeMartianTextID"
  },
  LeftDown = {
    Index = "LeftDownNodeIndex",
    TextID = "LeftDownNodeTextID",
    MartianTextID = "LeftDownNodeMartianTextID"
  },
  RightDown = {
    Index = "RightDownNodeIndex",
    TextID = "RightDownNodeTextID",
    MartianTextID = "RightDownNodeMartianTextID"
  }
}
local OptionInputPrompts = {
  Left = {
    Widget = "UMG_InputPrompt_Left",
    GamepadKey = "Gamepad_LeftShoulder"
  },
  Right = {
    Widget = "UMG_InputPrompt_Right",
    GamepadKey = "Gamepad_RightShoulder"
  },
  LeftDown = {
    Widget = "UMG_InputPrompt_Left",
    GamepadKey = "Gamepad_LeftTrigger"
  },
  RightDown = {
    Widget = "UMG_InputPrompt_Right",
    GamepadKey = "Gamepad_RightTrigger"
  }
}

function c_UMG_Scenario_DialogueC_CountDown:OnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:OnInitialize")
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_CountDown_Left_Txt_Hint_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CountDown_Left_Txt_Martian_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CountDown_Right_Txt_Hint_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CountDown_Right_Txt_Martian_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Time_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_CountDown_Right_Down_Txt_Martian_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CountDown_Right_Down_Txt_Hint_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CountDown_Left_Down_Txt_Martian_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CountDown_Left_Down_Txt_Hint_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  local InputBindingInfo = {LogicKey = "LK_None"}
  _SP.UIManager:RegisterUIInputBinding(self.ControllerID, InputBindingInfo)
  self.IsOpen = false
  self.HasSelectedOption = false
  self.bPlayAnimOutStarted = false
  self.bQTEEndCalled = false
  self.ClickOutTime = 0.3
  self.HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_Scenario_DialogueC_CountDown:OnShow()
  _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:OnShow")
  self.ParentSubModule.SubSystems.ScenarioUISys.QTEController = self
  self.ParentSubModule.SubSystems.ScenarioUISys:SetDialogueHypertextVisible(false)
  self.IsOpen = false
  self.HasSelectedOption = false
  self.bPlayAnimOutStarted = false
  self.bQTEEndCalled = false
end

function c_UMG_Scenario_DialogueC_CountDown:OnHidden()
  _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:OnHidden")
  self:StopCountDown()
  self:RestoreClockPointerMaterials()
  self.ParentSubModule.SubSystems.ScenarioUISys:SetDialogueHypertextVisible(true)
  if self.ParentSubModule.SubSystems.ScenarioUISys.QTEController == self then
    self.ParentSubModule.SubSystems.ScenarioUISys.QTEController = nil
  end
  self.IsOpen = false
  self.HasSelectedOption = false
end

function c_UMG_Scenario_DialogueC_CountDown:OnUnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:OnUnInitialize")
  self.ParentSubModule.SubSystems.ScenarioUISys:SetDialogueHypertextVisible(true)
  self:StopCountDown()
  self:RestoreClockPointerMaterials()
  if self.CountDownAudioLoadHandle then
    _SP.LoadManager:ReleaseLoadHandle(self.CountDownAudioLoadHandle)
    self.CountDownAudioLoadHandle = nil
  end
  self.CountDownAudioEvent = nil
  self.IsOpen = false
  self.HasSelectedOption = false
  self.bPlayAnimOutStarted = false
  self.bQTEEndCalled = false
  if self.HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.HandleInputDeviceChanged)
    self.HandleInputDeviceChanged = nil
  end
  if self.OnQTESkipHandle then
    self.ParentSubModule.SubSystems.ScenarioUISys:UnRegisterQTESkipEvent(self.OnQTESkipHandle)
    self.OnQTESkipHandle = nil
  end
  if self.Handle_OnSkipCurScenarioEvent then
    self.ParentSubModule.SubSystems.ScenarioUISys:UnRegisterOnSkipCurScenarioEvent(self.Handle_OnSkipCurScenarioEvent)
    self.Handle_OnSkipCurScenarioEvent = nil
  end
  if self.Handle_OnContinueCurScenarioEvent then
    self.ParentSubModule.SubSystems.ScenarioUISys:UnRegisterOnContinueCurScenarioEvent(self.Handle_OnContinueCurScenarioEvent)
    self.Handle_OnContinueCurScenarioEvent = nil
  end
  self:UnRegisterReviewOpenStateChangedEvent()
end

function c_UMG_Scenario_DialogueC_CountDown:OnOpenScenarioWidget(OpenData)
  _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:OnOpenScenarioWidget")
  self:StopCountDown()
  self.TimeOutNodeIndex = nil
  if not self.OnQTESkipHandle then
    self.OnQTESkipHandle = self.ParentSubModule.SubSystems.ScenarioUISys:RegisterQTESkipEvent(self, self.OnQTESkip)
  end
  self.Handle_OnSkipCurScenarioEvent = self.ParentSubModule.SubSystems.ScenarioUISys:RegisterOnSkipCurScenarioEvent(self, self.OnSkipCurScenario)
  self.Handle_OnContinueCurScenarioEvent = self.ParentSubModule.SubSystems.ScenarioUISys:RegisterOnContinueCurScenarioEvent(self, self.OnContinueCurScenario)
  self:RegisterReviewOpenStateChangedEvent()
  if self.WidgetBP and self.WidgetBP:IsValid() then
    self.IsOpen = true
    self.bSkipPaused = false
    self.IsPaused = true == self.ParentSubModule.SubSystems.ScenarioUISys.bIsReviewOpened
    self.HasSelectedOption = false
    self.bPlayAnimOutStarted = false
    self.bQTEEndCalled = false
    if OpenData and _SP.SPUtil.CountTableNum(OpenData) > 0 then
      self.OpenData = OpenData
      self:SetCountdownPosition()
      if OpenData.TimeOutNodeIndex and OpenData.TimeOutNodeIndex ~= "" then
        self.TimeOutNodeIndex = OpenData.TimeOutNodeIndex
      else
        _SP.Logger.LogError("c_UMG_Scenario_DialogueC_CountDown:OnOpenScenarioWidget - Missing TimeOutNodeIndex in OpenData")
      end
      if not OpenData.CountDown or "" == OpenData.CountDown then
        _SP.Logger.LogError("c_UMG_Scenario_DialogueC_CountDown:OnOpenScenarioWidget - Missing CountDown in OpenData")
      end
      self:InitOptionVisibility()
      self:ResetOptionInteraction()
      self:InitOptionText()
      self:InitOptionInputPrompt()
      self:InitClockPointerMaterials()
      self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      if self.WidgetBP.Common_In then
        self.WidgetBP:PlayAnimation(self.WidgetBP.Common_In)
      end
      local AnimEndTime = 0.3
      if self.WidgetBP.Common_In then
        AnimEndTime = self.WidgetBP.Common_In:GetEndTime()
      end
      self.CommonInTimerHandle = self.ViewModel:StartTimer_Callback(AnimEndTime, self, self.OnCommonInFinished, {})
      self:StartCountDownAudio()
      if self.IsPaused then
        self:PauseCountDownTimer()
      end
    end
  end
end

function c_UMG_Scenario_DialogueC_CountDown:OnCommonInFinished()
  _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:OnCommonInFinished")
  self.CommonInTimerHandle = nil
  if not self.IsOpen or self.HasSelectedOption or self.bPlayAnimOutStarted then
    return
  end
  self:PlayLoopAnim()
  if self.OpenData and self.OpenData.CountDown and self.OpenData.CountDown ~= "" then
    self:InitCountDown(self.OpenData)
  end
end

function c_UMG_Scenario_DialogueC_CountDown:CloseScenarioWidget()
  _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:CloseScenarioWidget")
  self.IsOpen = false
  self.ParentSubModule.SubSystems.ScenarioUISys:SetDialogueHypertextVisible(true)
  if self.OnQTESkipHandle then
    self.ParentSubModule.SubSystems.ScenarioUISys:UnRegisterQTESkipEvent(self.OnQTESkipHandle)
    self.OnQTESkipHandle = nil
  end
  self:StopCountDown()
end

function c_UMG_Scenario_DialogueC_CountDown:PauseCountDownColorAnimation()
  if self.WidgetBP and self.WidgetBP:IsValid() and self.WidgetBP.Progress_Color_Change then
    self.WidgetBP:PauseAnimation(self.WidgetBP.Progress_Color_Change)
  end
end

function c_UMG_Scenario_DialogueC_CountDown:SetCountdownPosition()
  if not (self.WidgetBP and self.WidgetBP:IsValid()) or not self.WidgetBP.Overlay_Countdown then
    _SP.Logger.LogWarn("c_UMG_Scenario_DialogueC_CountDown:SetCountdownPosition - Overlay_Countdown is invalid")
    return
  end
  local Slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.Overlay_Countdown)
  if not Slot then
    _SP.Logger.LogWarn("c_UMG_Scenario_DialogueC_CountDown:SetCountdownPosition - Overlay_Countdown slot is nil")
    return
  end
  local Anchors = Slot:GetAnchors()
  Anchors.Minimum = UE.FVector2D(0.5, 1.0)
  Anchors.Maximum = UE.FVector2D(0.5, 1.0)
  Slot:SetAnchors(Anchors)
  Slot:SetPosition(UE.FVector2D(0, -225))
  _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:SetCountdownPosition - Position: 0,-225")
end

function c_UMG_Scenario_DialogueC_CountDown:StopCountDown()
  if self.CommonInTimerHandle and self.ViewModel then
    self.ViewModel:ClearTimer(self.CommonInTimerHandle)
    self.CommonInTimerHandle = nil
    if self.WidgetBP and self.WidgetBP:IsValid() and self.WidgetBP.Common_In then
      self.WidgetBP:StopAnimation(self.WidgetBP.Common_In)
    end
  end
  self.CommonInPausedTime = nil
  self:StopCountDownAudio()
  self:PauseCountDownColorAnimation()
  if self.CountDownHandle and self.ViewModel then
    self.ViewModel:ClearTimer(self.CountDownHandle)
    self.CountDownHandle = nil
  end
  if self.FastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastCoreTickHandle)
    self.FastCoreTickHandle = nil
  end
  self.IsPaused = false
end

function c_UMG_Scenario_DialogueC_CountDown:InitClockPointerMaterials()
  self:RestoreClockPointerMaterials()
  self.ClockPointerMaterials = {}
  for _, WidgetName in ipairs({
    "Img_pointer",
    "Img_pointer_1"
  }) do
    local Image = self.WidgetBP:GetWidgetFromName(WidgetName)
    local Material = Image and Image:GetDynamicMaterial()
    if Material then
      local Pointer = {
        Material = Material,
        Speed = Material:K2_GetScalarParameterValue("BaseColor_RotateUVSpeed"),
        Phase = Material:K2_GetScalarParameterValue("BaseColor_RotateUV")
      }
      table.insert(self.ClockPointerMaterials, Pointer)
      Material:SetScalarParameterValue("BaseColor_RotateUVSpeed", 0)
      Material:SetScalarParameterValue("BaseColor_RotateUV", Pointer.Phase)
    else
      _SP.Logger.LogWarn("c_UMG_Scenario_DialogueC_CountDown:InitClockPointerMaterials - Missing pointer material: " .. WidgetName)
    end
  end
end

function c_UMG_Scenario_DialogueC_CountDown:UpdateClockPointerMaterials()
  for _, Pointer in ipairs(self.ClockPointerMaterials or {}) do
    if Pointer.Material:IsValid() then
      Pointer.Material:SetScalarParameterValue("BaseColor_RotateUV", (Pointer.Phase + self.ElapsedTime * Pointer.Speed) % 1)
    end
  end
end

function c_UMG_Scenario_DialogueC_CountDown:RestoreClockPointerMaterials()
  for _, Pointer in ipairs(self.ClockPointerMaterials or {}) do
    if Pointer.Material:IsValid() then
      Pointer.Material:SetScalarParameterValue("BaseColor_RotateUVSpeed", Pointer.Speed)
      Pointer.Material:SetScalarParameterValue("BaseColor_RotateUV", Pointer.Phase)
    end
  end
  self.ClockPointerMaterials = nil
end

function c_UMG_Scenario_DialogueC_CountDown:StartCountDownAudio()
  if not self.CountDownAudioEvent then
    local LoadHandle, AudioEvent = _SP.LoadManager:SyncLoadAsset(CountDownAudioEventPath, "ScenarioCountDownAudio")
    if not AudioEvent then
      if LoadHandle and LoadHandle > 0 then
        _SP.LoadManager:ReleaseLoadHandle(LoadHandle)
      end
      _SP.Logger.LogError("c_UMG_Scenario_DialogueC_CountDown:StartCountDownAudio - Failed to load countdown audio event")
      return
    end
    self.CountDownAudioLoadHandle = LoadHandle
    self.CountDownAudioEvent = AudioEvent
  end
  self.CommonInAudioTimerHandle = self.ViewModel:StartTimer_Callback(0.05, self, self.PlayCountDownAudio, {})
end

function c_UMG_Scenario_DialogueC_CountDown:PlayCountDownAudio()
  self.CommonInAudioTimerHandle = nil
  if not self.IsOpen or self.HasSelectedOption or self.bPlayAnimOutStarted or self.CountDownAudioPlayingID then
    return
  end
  if self.IsPaused or self.bSkipPaused or self.ParentSubModule.SubSystems.ScenarioUISys.bIsReviewOpened == true then
    self.bCountDownAudioPending = true
    return
  end
  self.bCountDownAudioPending = false
  local PlayingID = _SP.AudioUtil.PlayAudioAt2DSync(250311, "ScenarioCountDownAudio")
  if not PlayingID or PlayingID <= 0 then
    _SP.Logger.LogWarn("c_UMG_Scenario_DialogueC_CountDown:PlayCountDownAudio - Failed to post countdown audio")
    return
  end
  self.CountDownAudioPlayingID = PlayingID
  self.bCountDownAudioPaused = false
end

function c_UMG_Scenario_DialogueC_CountDown:SetCountDownAudioPaused(bPaused)
  bPaused = true == bPaused
  if not (self.CountDownAudioPlayingID and self.CountDownAudioEvent) or self.bCountDownAudioPaused == bPaused then
    return
  end
  local Action = bPaused and 1 or 2
  local Result = self.CountDownAudioEvent:ExecuteAction(Action, nil, self.CountDownAudioPlayingID, 0, 4)
  if 1 == Result then
    self.bCountDownAudioPaused = bPaused
  else
    _SP.Logger.LogWarn("c_UMG_Scenario_DialogueC_CountDown:SetCountDownAudioPaused - Audio action failed: " .. tostring(Result))
  end
end

function c_UMG_Scenario_DialogueC_CountDown:StopCountDownAudio()
  self.bCountDownAudioPending = false
  if self.CommonInAudioTimerHandle and self.ViewModel then
    self.ViewModel:ClearTimer(self.CommonInAudioTimerHandle)
    self.CommonInAudioTimerHandle = nil
  end
  if self.CountDownAudioPlayingID then
    _SP.AudioUtil.StopPlayAudio(self.CountDownAudioPlayingID)
    self.CountDownAudioPlayingID = nil
  end
  self.bCountDownAudioPaused = false
end

function c_UMG_Scenario_DialogueC_CountDown:TryMarkOptionSelected()
  if self.HasSelectedOption then
    return false
  end
  self.HasSelectedOption = true
  return true
end

function c_UMG_Scenario_DialogueC_CountDown:IsOptionParamValid(InOpenData, OptionName)
  for _, ParamKey in pairs(OptionParamKeys[OptionName] or {}) do
    local ParamValue = InOpenData and InOpenData[ParamKey]
    if nil == ParamValue or "" == ParamValue then
      return false
    end
  end
  return true
end

function c_UMG_Scenario_DialogueC_CountDown:InitOptionVisibility()
  for OptionName, WidgetName in pairs(OptionWidgetNames) do
    local OptionWidget = self:GetOptionWidget(OptionName)
    if not OptionWidget then
      _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:InitOptionVisibility - Nil Widget : " .. WidgetName)
    elseif not self:IsOptionParamValid(self.OpenData, OptionName) then
      _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:InitOptionVisibility - " .. OptionName .. " \233\133\141\231\189\174\228\184\141\229\133\168\239\188\140\233\154\144\232\151\143\232\175\165\233\128\137\233\161\185")
      OptionWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_Scenario_DialogueC_CountDown:SetAllOptionsInteractable(bInteractable)
  local Visibility = bInteractable and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.HitTestInvisible
  for OptionName in pairs(OptionWidgetNames) do
    if self:IsOptionParamValid(self.OpenData, OptionName) then
      local OptionWidget = self:GetOptionWidget(OptionName)
      if OptionWidget then
        OptionWidget:SetVisibility(Visibility)
      end
    end
  end
end

function c_UMG_Scenario_DialogueC_CountDown:SetOnlyOptionInteractable(TargetOptionName)
  for OptionName in pairs(OptionWidgetNames) do
    if self:IsOptionParamValid(self.OpenData, OptionName) then
      local OptionWidget = self:GetOptionWidget(OptionName)
      if OptionWidget then
        local Visibility = OptionName == TargetOptionName and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.HitTestInvisible
        OptionWidget:SetVisibility(Visibility)
      end
    end
  end
end

function c_UMG_Scenario_DialogueC_CountDown:ResetOptionInteraction()
  self:SetAllOptionsInteractable(true)
end

function c_UMG_Scenario_DialogueC_CountDown:LockOptionInteractionAfterSelected(TargetOptionName)
  _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:LockOptionInteractionAfterSelected - " .. tostring(TargetOptionName))
  self:SetOnlyOptionInteractable(TargetOptionName)
end

function c_UMG_Scenario_DialogueC_CountDown:GetOptionWidget(OptionName)
  if not self.WidgetBP or not self.WidgetBP:IsValid() then
    return nil
  end
  local WidgetName = OptionWidgetNames[OptionName]
  if not WidgetName then
    return nil
  end
  return self.WidgetBP[WidgetName]
end

function c_UMG_Scenario_DialogueC_CountDown:InitCountDown(InOpenData)
  _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:InitCountDown - Start")
  local DefaultTime = tonumber(InOpenData.CountDown)
  self.TotalTime = DefaultTime
  self.ElapsedTime = 0
  self.IsPaused = false
  self.AnimPlaybackSpeed = 1 / DefaultTime
  self.CountDownHandle = self.ViewModel:StartTimer_Callback(DefaultTime, self, self.TimeOutHandle, {})
  self.FastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
  self:SetCountdownPercent(1)
  if self.WidgetBP.Progress_Color_Change then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Progress_Color_Change, 0, 1, 0, self.AnimPlaybackSpeed)
  end
  local ScenarioUISys = self.ParentSubModule.SubSystems.ScenarioUISys
  if ScenarioUISys and ScenarioUISys.bIsReviewOpened == true then
    self:PauseCountDownTimer()
  elseif self.bSkipPaused then
    self:PauseCountDownTimer()
  end
end

function c_UMG_Scenario_DialogueC_CountDown:SetCountdownPercent(CurrentPercent)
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

function c_UMG_Scenario_DialogueC_CountDown:OnFastCoreTick(DeltaTime)
  if self.IsPaused then
    return
  end
  self.ElapsedTime = self.ElapsedTime + DeltaTime
  self:UpdateClockPointerMaterials()
  local Progress = math.max(0, 1 - self.ElapsedTime / self.TotalTime)
  self:SetCountdownPercent(Progress)
end

function c_UMG_Scenario_DialogueC_CountDown:InitOptionText()
  _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:InitOptionText")
  local MartianTextRow = _SP.DataManager:GetTableRowByID(_SP.MultiLanguageManager.Config.LanguageType.c_en, 1010500101)
  local MartianText = MartianTextRow and MartianTextRow.TransInfo or ""
  if "" == MartianText then
    _SP.Logger.LogWarn("c_UMG_Scenario_DialogueC_CountDown:InitOptionText - Missing default Martian text: 1010500101")
  end
  for OptionName, WidgetName in pairs(OptionWidgetNames) do
    if self:IsOptionParamValid(self.OpenData, OptionName) then
      local ParamKeys = OptionParamKeys[OptionName]
      self.ViewModel:SetWidgetLuaBindingScenarioLocalized(self.ControllerID, WidgetName .. "_Txt_Hint_Text", tonumber(self.OpenData[ParamKeys.TextID]))
      self.ViewModel:SetWidgetLuaBindingValue(self.ControllerID, WidgetName .. "_Txt_Martian_Text", MartianText)
    end
  end
end

function c_UMG_Scenario_DialogueC_CountDown:InitOptionInputPrompt()
  for OptionName in pairs(OptionWidgetNames) do
    if self:IsOptionParamValid(self.OpenData, OptionName) then
      local PromptConfig = OptionInputPrompts[OptionName]
      local OptionWidget = self:GetOptionWidget(OptionName)
      local InputPrompt = PromptConfig and OptionWidget and OptionWidget[PromptConfig.Widget]
      if InputPrompt then
        InputPrompt:WBPSetText("<img id=\"" .. PromptConfig.GamepadKey .. "\"/>")
      end
    end
  end
end

function c_UMG_Scenario_DialogueC_CountDown:TimeOutHandle()
  _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:TimeOutHandle - Start timeout handling")
  self:StopCountDown()
  if self.TimeOutNodeIndex ~= nil and self.TimeOutNodeIndex ~= "" then
    self:SelectDefaultOption()
  else
    _SP.Logger.LogError("c_UMG_Scenario_DialogueC_CountDown:TimeOutHandle - Missing TimeOutNodeIndex, cannot select default option")
  end
end

function c_UMG_Scenario_DialogueC_CountDown:SelectDefaultOption()
  _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:SelectDefaultOption - Start default option selection")
  if self.TimeOutNodeIndex == nil or self.TimeOutNodeIndex == "" then
    _SP.Logger.LogError("c_UMG_Scenario_DialogueC_CountDown:SelectDefaultOption - Missing TimeOutNodeIndex, cannot select default option")
    return
  end
  if not self:TryMarkOptionSelected() then
    _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:SelectDefaultOption - Option already selected, ignore timeout selection")
    return
  end
  local TargetOptionName
  for OptionName in pairs(OptionWidgetNames) do
    if self:IsOptionParamValid(self.OpenData, OptionName) then
      local OptionIndex = self.OpenData[OptionParamKeys[OptionName].Index]
      if tostring(OptionIndex) == tostring(self.TimeOutNodeIndex) then
        TargetOptionName = OptionName
        break
      end
    end
  end
  if TargetOptionName then
    self:LockOptionInteractionAfterSelected(TargetOptionName)
    self:PlayAutoSelectOptionAnim(TargetOptionName)
  else
    _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:SelectDefaultOption - TimeOutNodeIndex does not match visible options, play out directly")
    self:SetAllOptionsInteractable(false)
    self:PlayAnimOut(self.TimeOutNodeIndex)
  end
end

function c_UMG_Scenario_DialogueC_CountDown:PlayAutoSelectOptionAnim(OptionName)
  local OptionWidget = self:GetOptionWidget(OptionName)
  if not OptionWidget or not self:IsOptionParamValid(self.OpenData, OptionName) then
    _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:PlayAutoSelectOptionAnim - " .. tostring(OptionName) .. " invalid, play out directly")
    self:PlayAnimOut(self.TimeOutNodeIndex)
    return
  end
  local OptionIndex = self.OpenData[OptionParamKeys[OptionName].Index]
  if OptionWidget.Panel_Select then
    OptionWidget.Panel_Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if OptionWidget.Press then
    OptionWidget:PlayAnimation(OptionWidget.Press)
  end
  if OptionWidget.Click then
    self.ViewModel:StartTimer_Callback(self.ClickOutTime, self, self.PlayAnimOut, {OptionIndex})
    OptionWidget:PlayAnimation(OptionWidget.Click)
  else
    self:PlayAnimOut(OptionIndex)
  end
end

function c_UMG_Scenario_DialogueC_CountDown:CallQTEEnd(NextNodeIndex)
  _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:CallQTEEnd - NextNodeIndex: " .. tostring(NextNodeIndex))
  if self.OpenData.Player and self.OpenData.OnPlayerChoose then
    self.OpenData.OnPlayerChoose(self.OpenData.Player, tonumber(NextNodeIndex))
  end
end

function c_UMG_Scenario_DialogueC_CountDown:CallQTEEndOnce(NextNodeIndex)
  if self.bQTEEndCalled then
    _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:CallQTEEndOnce - QTE end already called, ignore duplicate")
    return
  end
  self.bQTEEndCalled = true
  self:CallQTEEnd(NextNodeIndex)
end

function c_UMG_Scenario_DialogueC_CountDown:TrySelectOption(OptionName)
  _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:TrySelectOption - " .. OptionName)
  local OptionWidget = self:GetOptionWidget(OptionName)
  if not OptionWidget or not self:IsOptionParamValid(self.OpenData, OptionName) then
    _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:TrySelectOption - " .. tostring(OptionName) .. " invalid")
    return
  end
  if not self:TryMarkOptionSelected() then
    _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:TrySelectOption - Option already selected, ignore " .. OptionName)
    return
  end
  self:LockOptionInteractionAfterSelected(OptionName)
  if OptionWidget.Press then
    local AnimEndTime = OptionWidget.Press:GetEndTime()
    self.ViewModel:StartTimer_Callback(AnimEndTime, self, self.OnOptionPressAnimationPlayEnd, {OptionName})
    OptionWidget:PlayAnimation(OptionWidget.Press)
  else
    _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:TrySelectOption - " .. OptionName .. " press animation missing, continue selection")
    self:OnOptionPressAnimationPlayEnd(OptionName)
  end
end

function c_UMG_Scenario_DialogueC_CountDown:OnOptionPressAnimationPlayEnd(OptionName)
  _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:OnOptionPressAnimationPlayEnd - " .. OptionName)
  self:StopCountDown()
  local OptionWidget = self:GetOptionWidget(OptionName)
  if OptionWidget and OptionWidget.Click then
    self.ViewModel:StartTimer_Callback(self.ClickOutTime, self, self.OnOptionReleaseAnimationPlayEnd, {OptionName})
    OptionWidget:PlayAnimation(OptionWidget.Click)
  else
    _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:OnOptionPressAnimationPlayEnd - " .. OptionName .. " click animation missing, finish selection")
    self:OnOptionReleaseAnimationPlayEnd(OptionName)
  end
end

function c_UMG_Scenario_DialogueC_CountDown:OnOptionReleaseAnimationPlayEnd(OptionName)
  _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:OnOptionReleaseAnimationPlayEnd - " .. OptionName)
  if not self:IsOptionParamValid(self.OpenData, OptionName) then
    _SP.Logger.LogError("c_UMG_Scenario_DialogueC_CountDown:OnOptionReleaseAnimationPlayEnd - " .. tostring(OptionName) .. " config missing, cannot play out")
    return
  end
  self:PlayAnimOut(self.OpenData[OptionParamKeys[OptionName].Index])
end

function c_UMG_Scenario_DialogueC_CountDown:OnOptionHovered(OptionName)
  if self.HasSelectedOption then
    _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:OnOptionHovered - Option already selected, ignore " .. OptionName .. " hover")
    return
  end
  local OptionWidget = self:GetOptionWidget(OptionName)
  if OptionWidget then
    if OptionWidget.Panel_Select then
      OptionWidget.Panel_Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    if OptionWidget.Hover_In then
      OptionWidget:PlayAnimation(OptionWidget.Hover_In)
    end
  end
end

function c_UMG_Scenario_DialogueC_CountDown:OnOptionUnhovered(OptionName)
  if self.HasSelectedOption then
    _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:OnOptionUnhovered - Option already selected, ignore " .. OptionName .. " unhover")
    return
  end
  local OptionWidget = self:GetOptionWidget(OptionName)
  if OptionWidget and OptionWidget.Hover_Out then
    OptionWidget:PlayAnimation(OptionWidget.Hover_Out)
  end
end

function c_UMG_Scenario_DialogueC_CountDown:BindEvent_UMG_CountDown_Left_Btn_Option_OnPressed()
  _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:BindEvent_UMG_CountDown_Left_Btn_Option_OnPressed")
  self:TrySelectOption("Left")
end

function c_UMG_Scenario_DialogueC_CountDown:BindEvent_UMG_CountDown_Left_Btn_Option_OnReleased()
  _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:BindEvent_UMG_CountDown_Left_Btn_Option_OnReleased")
end

function c_UMG_Scenario_DialogueC_CountDown:BindEvent_UMG_CountDown_Left_Btn_Option_OnClicked()
  _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:BindEvent_UMG_CountDown_Left_Btn_Option_OnClicked")
end

function c_UMG_Scenario_DialogueC_CountDown:BindEvent_UMG_CountDown_Left_Btn_Option_OnHovered()
  self:OnOptionHovered("Left")
end

function c_UMG_Scenario_DialogueC_CountDown:BindEvent_UMG_CountDown_Left_Btn_Option_OnUnhovered()
  self:OnOptionUnhovered("Left")
end

function c_UMG_Scenario_DialogueC_CountDown:BindEvent_UMG_CountDown_Right_Btn_Option_OnPressed()
  _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:BindEvent_UMG_CountDown_Right_Btn_Option_OnPressed")
  self:TrySelectOption("Right")
end

function c_UMG_Scenario_DialogueC_CountDown:BindEvent_UMG_CountDown_Right_Btn_Option_OnReleased()
  _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:BindEvent_UMG_CountDown_Right_Btn_Option_OnReleased")
end

function c_UMG_Scenario_DialogueC_CountDown:BindEvent_UMG_CountDown_Right_Btn_Option_OnClicked()
  _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:BindEvent_UMG_CountDown_Right_Btn_Option_OnClicked")
end

function c_UMG_Scenario_DialogueC_CountDown:BindEvent_UMG_CountDown_Right_Btn_Option_OnHovered()
  self:OnOptionHovered("Right")
end

function c_UMG_Scenario_DialogueC_CountDown:BindEvent_UMG_CountDown_Right_Btn_Option_OnUnhovered()
  self:OnOptionUnhovered("Right")
end

function c_UMG_Scenario_DialogueC_CountDown:BindEvent_UMG_CountDown_Left_Down_Btn_Option_OnPressed()
  _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:BindEvent_UMG_CountDown_Left_Down_Btn_Option_OnPressed")
  self:TrySelectOption("LeftDown")
end

function c_UMG_Scenario_DialogueC_CountDown:BindEvent_UMG_CountDown_Left_Down_Btn_Option_OnReleased()
  _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:BindEvent_UMG_CountDown_Left_Down_Btn_Option_OnReleased")
end

function c_UMG_Scenario_DialogueC_CountDown:BindEvent_UMG_CountDown_Left_Down_Btn_Option_OnClicked()
  _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:BindEvent_UMG_CountDown_Left_Down_Btn_Option_OnClicked")
end

function c_UMG_Scenario_DialogueC_CountDown:BindEvent_UMG_CountDown_Left_Down_Btn_Option_OnHovered()
  self:OnOptionHovered("LeftDown")
end

function c_UMG_Scenario_DialogueC_CountDown:BindEvent_UMG_CountDown_Left_Down_Btn_Option_OnUnhovered()
  self:OnOptionUnhovered("LeftDown")
end

function c_UMG_Scenario_DialogueC_CountDown:BindEvent_UMG_CountDown_Right_Down_Btn_Option_OnPressed()
  _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:BindEvent_UMG_CountDown_Right_Down_Btn_Option_OnPressed")
  self:TrySelectOption("RightDown")
end

function c_UMG_Scenario_DialogueC_CountDown:BindEvent_UMG_CountDown_Right_Down_Btn_Option_OnReleased()
  _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:BindEvent_UMG_CountDown_Right_Down_Btn_Option_OnReleased")
end

function c_UMG_Scenario_DialogueC_CountDown:BindEvent_UMG_CountDown_Right_Down_Btn_Option_OnClicked()
  _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:BindEvent_UMG_CountDown_Right_Down_Btn_Option_OnClicked")
end

function c_UMG_Scenario_DialogueC_CountDown:BindEvent_UMG_CountDown_Right_Down_Btn_Option_OnHovered()
  self:OnOptionHovered("RightDown")
end

function c_UMG_Scenario_DialogueC_CountDown:BindEvent_UMG_CountDown_Right_Down_Btn_Option_OnUnhovered()
  self:OnOptionUnhovered("RightDown")
end

function c_UMG_Scenario_DialogueC_CountDown:PlayLoopAnim()
  _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:PlayLoopAnim")
  if self.WidgetBP and self.WidgetBP:IsValid() and self.WidgetBP.Common_Loop then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Common_Loop, 0, 0)
  end
end

function c_UMG_Scenario_DialogueC_CountDown:PlayAnimOut(NextNodeIndex)
  _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:PlayAnimOut - NextNodeIndex: " .. tostring(NextNodeIndex))
  self:StopCountDown()
  if self.WidgetBP and self.IsOpen then
    self.IsOpen = false
    self.bPlayAnimOutStarted = true
    self.WidgetBP:StopAllAnimations()
    local AnimEndTime = 0
    if self.WidgetBP.Common_Out then
      AnimEndTime = self.WidgetBP.Common_Out:GetEndTime()
    end
    self.ParentSubModule.SubSystems.ScenarioSys.DynamicUIManager:CloseDynamicWidget(self.ControllerID)
    if AnimEndTime > 0 then
      self.ViewModel:StartTimer_Callback(AnimEndTime, self, self.AnimCommonOutPlayEnd, {NextNodeIndex})
    else
      self:AnimCommonOutPlayEnd(NextNodeIndex)
    end
  elseif not self.bPlayAnimOutStarted then
    _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:PlayAnimOut - Widget is not open before play out starts, finish QTE directly")
    self:CallQTEEndOnce(NextNodeIndex)
  else
    _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:PlayAnimOut - Play out already started, wait for existing QTE end")
  end
end

function c_UMG_Scenario_DialogueC_CountDown:AnimCommonOutPlayEnd(NextNodeIndex)
  _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:AnimCommonOutPlayEnd - Enter")
  self:CallQTEEndOnce(NextNodeIndex)
  if self.WidgetBP and self.WidgetBP:IsValid() then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
    _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:AnimCommonOutPlayEnd - Set WidgetBP collapsed")
  end
end

function c_UMG_Scenario_DialogueC_CountDown:OnQTESkip()
  _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:OnQTESkip")
  self:StopCountDown()
  if self.TimeOutNodeIndex ~= nil and self.TimeOutNodeIndex ~= "" then
    if self.WidgetBP and self.WidgetBP:IsValid() then
      self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    self.ParentSubModule.SubSystems.ScenarioSys.DynamicUIManager:CloseDynamicWidget(self.ControllerID)
    self.ParentSubModule.SubSystems.ScenarioUISys:OnQTEEnd()
  else
    _SP.Logger.LogError("c_UMG_Scenario_DialogueC_CountDown:OnQTESkip - Missing TimeOutNodeIndex, keep options available for manual selection")
  end
end

function c_UMG_Scenario_DialogueC_CountDown:RegisterReviewOpenStateChangedEvent()
  if self.Handle_OnReviewOpenStateChangedEvent or not self.ParentSubModule.SubSystems.ScenarioUISys then
    return
  end
  self.Handle_OnReviewOpenStateChangedEvent = self.ParentSubModule.SubSystems.ScenarioUISys:RegisterOnReviewOpenStateChangedEvent(self, self.OnReviewOpenStateChanged)
  if self.ParentSubModule.SubSystems.ScenarioUISys.bIsReviewOpened == true then
    self:OnReviewOpenStateChanged()
  end
end

function c_UMG_Scenario_DialogueC_CountDown:UnRegisterReviewOpenStateChangedEvent()
  if self.Handle_OnReviewOpenStateChangedEvent and self.ParentSubModule.SubSystems.ScenarioUISys then
    self.ParentSubModule.SubSystems.ScenarioUISys:UnRegisterOnReviewOpenStateChangedEvent(self.Handle_OnReviewOpenStateChangedEvent)
    self.Handle_OnReviewOpenStateChangedEvent = nil
  end
end

function c_UMG_Scenario_DialogueC_CountDown:OnReviewOpenStateChanged()
  local ScenarioUISys = self.ParentSubModule.SubSystems.ScenarioUISys
  local bIsReviewOpened = ScenarioUISys and ScenarioUISys.bIsReviewOpened == true
  _SP.Logger.LogFormat("c_UMG_Scenario_DialogueC_CountDown:OnReviewOpenStateChanged - bIsReviewOpened = %s", tostring(bIsReviewOpened))
  if bIsReviewOpened then
    self:PauseCountDownTimer()
  else
    self:ResumeCountDownTimer()
  end
end

function c_UMG_Scenario_DialogueC_CountDown:PauseCountDownTimer()
  if self.CountDownHandle and self.ViewModel then
    self.ViewModel:PauseTimerByHandleID(self.CountDownHandle)
  end
  self.IsPaused = true
  if self.CommonInTimerHandle then
    self.ViewModel:PauseTimerByHandleID(self.CommonInTimerHandle)
    if self.WidgetBP and self.WidgetBP:IsValid() and self.WidgetBP.Common_In and self.CommonInPausedTime == nil then
      self.CommonInPausedTime = self.WidgetBP:PauseAnimation(self.WidgetBP.Common_In)
    end
  end
  if self.CommonInAudioTimerHandle then
    self.ViewModel:PauseTimerByHandleID(self.CommonInAudioTimerHandle)
  end
  self:SetCountDownAudioPaused(true)
  if self.WidgetBP and self.WidgetBP:IsValid() and self.WidgetBP.Progress_Color_Change then
    self.WidgetBP:PauseAnimation(self.WidgetBP.Progress_Color_Change)
  end
end

function c_UMG_Scenario_DialogueC_CountDown:ResumeCountDownTimer()
  if not self.IsOpen or self.bSkipPaused or self.ParentSubModule.SubSystems.ScenarioUISys.bIsReviewOpened == true then
    return
  end
  if self.CountDownHandle and self.ViewModel then
    self.ViewModel:ContinueTimerByHandleID(self.CountDownHandle)
  end
  self.IsPaused = false
  if self.CommonInTimerHandle then
    self.ViewModel:ContinueTimerByHandleID(self.CommonInTimerHandle)
    if self.CommonInPausedTime ~= nil and self.WidgetBP and self.WidgetBP:IsValid() and self.WidgetBP.Common_In then
      self.WidgetBP:PlayAnimation(self.WidgetBP.Common_In, self.CommonInPausedTime)
    end
    self.CommonInPausedTime = nil
  end
  if self.CommonInAudioTimerHandle then
    self.ViewModel:ContinueTimerByHandleID(self.CommonInAudioTimerHandle)
  elseif self.bCountDownAudioPending then
    self:PlayCountDownAudio()
  end
  self:SetCountDownAudioPaused(false)
  if self.CountDownHandle and self.WidgetBP and self.WidgetBP:IsValid() and self.WidgetBP.Progress_Color_Change and self.AnimPlaybackSpeed then
    local CountDownAnimation = self.WidgetBP.Progress_Color_Change
    local CurrentTime = self.WidgetBP:GetAnimationCurrentTime(CountDownAnimation) or 0
    self.WidgetBP:PlayAnimation(CountDownAnimation, CurrentTime, 1, 0, self.AnimPlaybackSpeed)
  end
end

function c_UMG_Scenario_DialogueC_CountDown:OnSkipCurScenario()
  _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:OnSkipCurScenario")
  self.bSkipPaused = true
  self:PauseCountDownTimer()
end

function c_UMG_Scenario_DialogueC_CountDown:OnContinueCurScenario()
  _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:OnContinueCurScenario")
  self.bSkipPaused = false
  self:ResumeCountDownTimer()
end

function c_UMG_Scenario_DialogueC_CountDown:LK_Key_F_OnKeyPressed()
  _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:LK_Key_F_OnKeyPressed")
end

function c_UMG_Scenario_DialogueC_CountDown:OnKeyHappened_UIManager(IsPressed, UIInputEvent)
  local IsSkipPopWindowIsOpened = self.ParentSubModule.SubSystems.ScenarioUISys:GetSkipUIOpenState()
  if IsSkipPopWindowIsOpened then
    _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:OnKeyHappened_UIManager return:IsSkipPopWindowIsOpened is true")
    return
  end
  local IsReviewPanelOpened = self.ParentSubModule.SubSystems.ScenarioUISys:IsReviewOpened()
  if IsReviewPanelOpened then
    _SP.Logger.Log("c_UMG_Scenario_DialogueC_CountDown:OnKeyHappened_UIManager return:IsReviewOpened is true")
    return
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis then
    return false
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_Menu then
    return false
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RS then
    return false
  end
  if not self.WidgetBP:IsVisible() then
    return false
  end
  local IsConfirmKey = UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_A or UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_F
  if IsConfirmKey and IsPressed then
    self:LK_Key_F_OnKeyPressed()
    return true
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LB then
    if IsPressed then
      self:TrySelectOption("Left")
    end
    return true
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RB then
    if IsPressed then
      self:TrySelectOption("Right")
    end
    return true
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LT then
    if IsPressed then
      self:TrySelectOption("LeftDown")
    end
    return true
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RT then
    if IsPressed then
      self:TrySelectOption("RightDown")
    end
    return true
  end
  return true
end

function c_UMG_Scenario_DialogueC_CountDown:OnInputDeviceChanged(DeviceType)
  if 1 == DeviceType then
    self:SetOptionState(false)
  elseif 2 == DeviceType then
    self:SetOptionState(true)
  elseif 3 == DeviceType then
    self:SetOptionState(false)
  end
end

function c_UMG_Scenario_DialogueC_CountDown:SetOptionState(bShowInputPrompt)
  local TargetVisibility = bShowInputPrompt and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  for OptionName, PromptConfig in pairs(OptionInputPrompts) do
    local OptionWidget = self:GetOptionWidget(OptionName)
    local InputPrompt = OptionWidget and OptionWidget[PromptConfig.Widget]
    if InputPrompt then
      InputPrompt:SetVisibility(TargetVisibility)
    end
  end
end

return c_UMG_Scenario_DialogueC_CountDown
