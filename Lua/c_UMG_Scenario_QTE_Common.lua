local c_UMG_Scenario_QTE_Common = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/DynamicControllerBase/c_UMG_Scenario_DynamicControllerBase")

function c_UMG_Scenario_QTE_Common:OnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_QTE_Common:OnInitialize")
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_Prompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Border_Appear_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_CD_Circle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Border_FeedbackResults_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_FeedbackResults_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_InputProgress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_Gamepad_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_Pane_BreakFree_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_Gamepad_Img_BreakFree_Rotation_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_Gamepad_Overlay_IndicatorRotation_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_Img_Normal_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QTE_Panel_QTE_Slide_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QTE_Panel_QTE_Slide_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_TouchEventPanel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_Img_Pressed_Single_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QTE_Img_Pressed_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QTE_Img_Pressed_Glow_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QTE_Gamepad_Img_Normal_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QTE_Gamepad_Img_Normal_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_Img_Pressed_Glow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_Img_Pressed_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_Img_Pressed_Single_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_Img_Normal_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_Gamepad_Img_Pressed_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_Gamepad_Img_Pressed_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QTE_QTE_Slide_Img_Ripple_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_OptionContent_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_OptionContent_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  local InputBindingInfo = {LogicKey = "LK_None"}
  _SP.UIManager:RegisterUIInputBinding(self.ControllerID, InputBindingInfo)
  self.IsOpen = false
  self.bResolved = false
  self.bFinalized = true
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.InputPromptBasePosition = nil
  local InputPromptSlot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.UMG_InputPrompt)
  if InputPromptSlot then
    self.InputPromptBasePosition = InputPromptSlot:GetPosition()
  end
  self.CommonOutOpacityResetHandle = self:RegisterCommonOutAnimationEndDelegate(self, self.OnQTECommonOutAnimationEnd)
  self.InputSystem = self:GetOtherSubModule("InputSystem")
  if not self.InputSystem then
    _SP.Logger.LogWarn("c_UMG_Scenario_QTE_Common:OnInitialize - self.InputSystem is nil!")
  end
  self.SliderCaptureEndBind = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.QTE.QTE_Slide.Slider_QTE.OnMouseCaptureEnd, self, function()
    self:OnSliderCaptureEnd()
  end)
  self.SliderOnValueChangedBind = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.QTE.QTE_Slide.Slider_QTE.OnValueChanged, self, function()
    self:OnSliderValueChanged()
  end)
  _SP.Logger.Log("c_UMG_Scenario_QTE_Common:OnInitialize self.WidgetBP.QTE_Gamepad.InputForce %s", tostring(self.WidgetBP.QTE_Gamepad.InputForce))
  _SP.Logger.Log("c_UMG_Scenario_QTE_Common:OnInitialize self.WidgetBP.QTE_Gamepad.AngleFactor %s", tostring(self.WidgetBP.QTE_Gamepad.AngleFactor))
  self.GamepadInputForce = math.min(1, math.max(0, tonumber(self.WidgetBP.QTE_Gamepad.InputForce) or 0))
  self.GamepadAngleFactor = math.min(1, math.max(0, tonumber(self.WidgetBP.QTE_Gamepad.AngleFactor) or 0))
  self.GamepadAngleValue = 0.5 * self.GamepadAngleFactor
  _SP.Logger.Log("c_UMG_Scenario_QTE_Common:OnInitialize self.GamepadInputForce %s", tostring(self.GamepadInputForce))
  _SP.Logger.Log("c_UMG_Scenario_QTE_Common:OnInitialize self.GamepadAngleFactor %s", tostring(self.GamepadAngleFactor))
  _SP.Logger.Log("c_UMG_Scenario_QTE_Common:OnInitialize self.GamepadAngleValue %s", tostring(self.GamepadAngleValue))
  _SP.Logger.Log("c_UMG_Scenario_QTE_Common:OnInitialize self.WidgetBP.QTE_Gamepad.SliderInputForce %s", tostring(self.WidgetBP.QTE.QTE_Slide.SliderInputForce))
  self.MobileSliderInputForce = 1 - math.min(1, math.max(0, tonumber(self.WidgetBP.QTE.QTE_Slide.SliderInputForce) or 0))
  _SP.Logger.Log("c_UMG_Scenario_QTE_Common:OnInitialize self.MobileSliderInputForce %s", tostring(self.MobileSliderInputForce))
  self.QTEClickTime = os.clock() * 1000
  self.QTEInterval = 180
  self.UMG_ClickFeedbackList = {
    self.WidgetBP.UMG_ClickFeedback,
    self.WidgetBP.UMG_ClickFeedback_1,
    self.WidgetBP.UMG_ClickFeedback_2
  }
  self.InputLogicKeyData = {}
end

function c_UMG_Scenario_QTE_Common:OnUnInitialize()
  self:SetScenarioUILayout(nil)
  _SP.Logger.Log("c_UMG_Scenario_QTE_Common:OnUnInitialize")
  if self.CommonOutOpacityResetHandle then
    self:UnRegisterCommonOutAnimationEndDelegate(self.CommonOutOpacityResetHandle)
    self.CommonOutOpacityResetHandle = nil
  end
  self:UnRegisterReviewOpenStateChangedEvent()
  self:FinalizeQTE(false, "UnInitialize")
  if self.Handle_OnSkipCurScenarioEvent then
    self.ParentSubModule.SubSystems.ScenarioUISys:UnRegisterOnSkipCurScenarioEvent(self.Handle_OnSkipCurScenarioEvent)
    self.Handle_OnSkipCurScenarioEvent = nil
  end
  if self.Handle_OnContinueCurScenarioEvent then
    self.ParentSubModule.SubSystems.ScenarioUISys:UnRegisterOnContinueCurScenarioEvent(self.Handle_OnContinueCurScenarioEvent)
    self.Handle_OnContinueCurScenarioEvent = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.InputSystem then
    self.InputSystem = nil
  end
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SliderCaptureEndBind)
  self.SliderCaptureEndBind = nil
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SliderOnValueChangedBind)
  self.SliderOnValueChangedBind = nil
  self.UMG_ClickFeedbackList = nil
  self.InputLogicKeyData = nil
  self.InputLogicKeyIsTrigger = nil
end

function c_UMG_Scenario_QTE_Common:OnShow()
  _SP.Logger.Log("c_UMG_Scenario_QTE_Common:OnShow")
  self.HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function c_UMG_Scenario_QTE_Common:OnHidden()
  self.bQTEHiding = true
  if not self.ScenarioUILayoutClosing then
    self:SetScenarioUILayout(nil)
  end
  _SP.Logger.Log("c_UMG_Scenario_QTE_Common:OnHidden")
  self.WidgetBinding.Border_Appear_Visibility = UE.ESlateVisibility.Collapsed
  self:StopUserWidgetAnimation(self.WidgetBP.QTE, "QTE_Pressed_Loop")
  self:StopUserWidgetAnimation(self.WidgetBP.QTE, "Qte_BreakFree_Loop")
  self:StopUserWidgetAnimation(self.WidgetBP.QTE.QTE_Slide, "Line_Loop")
  self:StopUserWidgetAnimation(self.WidgetBP.QTE.QTE_Slide, "IndicatorLine")
  self.InputLogicKeyData = {}
  if self.HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.HandleInputDeviceChanged)
    self.HandleInputDeviceChanged = nil
  end
  self:ClearResource()
end

function c_UMG_Scenario_QTE_Common:OnQTECommonOutAnimationEnd()
  if self.bIsShow ~= true and self.WidgetBP and self.WidgetBP:IsValid() and self.WidgetBP.Visibility == UE.ESlateVisibility.Collapsed then
    self.WidgetBP:SetRenderOpacity(1)
  end
end

function c_UMG_Scenario_QTE_Common:OnOpenScenarioWidget(OpenData)
  _SP.Logger.Log("c_UMG_Scenario_QTE_Common:OnOpenScenarioWidget self : %s", tostring(self))
  self:ClearResource()
  if not self.Handle_OnSkipCurScenarioEvent then
    self.Handle_OnSkipCurScenarioEvent = self.ParentSubModule.SubSystems.ScenarioUISys:RegisterOnSkipCurScenarioEvent(self, self.OnSkipCurScenario)
  end
  if not self.Handle_OnContinueCurScenarioEvent then
    self.Handle_OnContinueCurScenarioEvent = self.ParentSubModule.SubSystems.ScenarioUISys:RegisterOnContinueCurScenarioEvent(self, self.OnContinueCurScenario)
  end
  if not self.OnQTESkipHandle then
    self.OnQTESkipHandle = self.ParentSubModule.SubSystems.ScenarioUISys:RegisterQTESkipEvent(self, self.OnQTESkip)
  end
  self:RegisterReviewOpenStateChangedEvent()
  if self.WidgetBP then
    self.IsOpen = false
    self.ScenarioType = nil
    if OpenData and _SP.SPUtil.CountTableNum(OpenData) > 0 then
      if not OpenData.CountDown or OpenData.CountDown == "" then
        _SP.Logger.LogError("c_UMG_Scenario_QTE_Common:OnOpenScenarioWidget() - CountDown Config is nil")
        self.ParentSubModule.SubSystems.ScenarioSys.DynamicUIManager:CloseDynamicWidget(self.ControllerID)
        return
      end
      local ScenarioTypeConfig = _SP.DataManager.DataEnumTypeConfig.ScenarioType
      local OpenDataScenarioType = OpenData.Player and type(OpenData.Player) == "table" and OpenData.Player.ScenarioType or nil
      local bScenarioTypeValid = OpenDataScenarioType == ScenarioTypeConfig.A or OpenDataScenarioType == ScenarioTypeConfig.B or OpenDataScenarioType == ScenarioTypeConfig.C
      local ScenarioType = bScenarioTypeValid and OpenDataScenarioType or self:GetCurrentScenarioType()
      bScenarioTypeValid = ScenarioType == ScenarioTypeConfig.A or ScenarioType == ScenarioTypeConfig.B or ScenarioType == ScenarioTypeConfig.C
      if not bScenarioTypeValid then
        _SP.Logger.LogError("c_UMG_Scenario_QTE_Common:OnOpenScenarioWidget() - ScenarioType is invalid! " .. "OpenData.Player.ScenarioType = " .. tostring(OpenDataScenarioType) .. ", CurrentScenarioType = " .. tostring(ScenarioType))
        self.ParentSubModule.SubSystems.ScenarioSys.DynamicUIManager:CloseDynamicWidget(self.ControllerID)
        return
      end
      self.ScenarioType = ScenarioType
      self.IsOpen = true
      self.bQTEHiding = false
      self.QTEGeneration = (self.QTEGeneration or 0) + 1
      self.bResolved = false
      self.bFinalized = false
      self.bNeedPlayCommonOutAnimation = true
      self.WidgetBP:SetRenderOpacity(1)
      self.IsOK = nil
      self.InputLogicKeyData = {}
      self.InputLogicKeyIsTrigger = nil
      self.LastInputVec = nil
      self.IsRollbackSlider = false
      self.OpenData = OpenData
      self.NeedSendQTEEnd = false
      if self.ScenarioType ~= ScenarioTypeConfig.C then
        self.ParentSubModule.SubSystems.ScenarioUISys:OnQTEStart()
        self.NeedSendQTEEnd = true
      end
      self:InitQTEUIState()
      self:SetCountDownPercent(1)
      self:SetProgressPercent(0)
      if OpenData.ButtonPosition and "" ~= OpenData.ButtonPosition then
        local PositionParam = OpenData.ButtonPosition
        self:SetPosition(PositionParam)
      else
        self:SetPosition("-500,300")
        _SP.Logger.LogWarn("c_UMG_Scenario_QTE_Common:OnOpenScenarioWidget() - ButtonPosition is invalid! OpenData.ButtonPosition = " .. tostring(OpenData.ButtonPosition))
      end
      if OpenData.OptionContentPosition and "" ~= OpenData.OptionContentPosition and OpenData.OptionContent and "" ~= OpenData.OptionContent then
        if self.WidgetBP and self.WidgetBP.CanvasPanel_OptionContent and self.WidgetBP.TextBlock_OptionContent then
          self.WidgetBP.CanvasPanel_OptionContent:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
          self.WidgetBP.TextBlock_OptionContent:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
          local PositionParam = OpenData.OptionContentPosition
          self:SetContentPosition(PositionParam)
          local ScenarioLocalizedText = _SP.LocalizeUtil.GetScenarioLocalizeText(tonumber(OpenData.OptionContent))
          ScenarioLocalizedText = UE.USPFunctionLibrary.NamedFormatText_CPP(ScenarioLocalizedText, _SP.LocalizeUtil.GetScenarioArgs())
          self.WidgetBP.TextBlock_OptionContent:SetText(ScenarioLocalizedText)
        end
      else
        if self.WidgetBP and self.WidgetBP.CanvasPanel_OptionContent and self.WidgetBP.TextBlock_OptionContent then
          self.WidgetBP.CanvasPanel_OptionContent:SetVisibility(UE.ESlateVisibility.Collapsed)
          self.WidgetBP.TextBlock_OptionContent:SetVisibility(UE.ESlateVisibility.Collapsed)
        end
        _SP.Logger.LogWarn("c_UMG_Scenario_QTE_Common:OnOpenScenarioWidget() - OptionContentPosition and OptionContent is invalid!")
      end
      if self.OpenData and self.OpenData.CountDown and "" ~= self.OpenData.CountDown then
        self:InitCountDown()
      else
        self:InitCountDown()
        _SP.Logger.LogWarn("c_UMG_Scenario_QTE_Common:OnOpenScenarioWidget() - CountDown is invalid! OpenData.CountDown = " .. tostring(OpenData.CountDown))
      end
      if not self.OpenData.TargetButton then
        self.QTEInfo = self.ParentSubModule.SubModuleConfig.QTEInfo.F
      else
        local QTEInfo = self.ParentSubModule.SubModuleConfig.QTEInfo[self.OpenData.TargetButton]
        if not QTEInfo then
          self.QTEInfo = self.ParentSubModule.SubModuleConfig.QTEInfo.F
          _SP.Logger.LogWarn("c_UMG_Scenario_QTE_Common:OnOpenScenarioWidget() - TargetButton is invalid! OpenData.TargetButton = " .. tostring(OpenData.TargetButton))
        else
          self.QTEInfo = QTEInfo
        end
      end
      self.IsContinuClick = false
      if self.QTEInfo.QTEType == self.ParentSubModule.SubModuleConfig.EQTEType.Normal and self.OpenData and self.OpenData.ContinuClick and "" ~= self.OpenData.ContinuClick then
        self:InitContinuClick()
      end
      if self.IsContinuClick then
        self.WidgetBinding.Panel_InputProgress_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      else
        self.WidgetBinding.Panel_InputProgress_Visibility = UE.ESlateVisibility.Collapsed
      end
      _SP.AudioUtil.PlayAudioAt2DSync(250644)
      self.QTEYesNodeID = nil
      self.QTENoNodeID = nil
      if OpenData.YesNodeID and "" ~= OpenData.YesNodeID then
        self.QTEYesNodeID = tonumber(OpenData.YesNodeID)
      else
        _SP.Logger.Log("c_UMG_Scenario_QTE_Common:OnOpenScenarioWidget() - YesNodeID is invalid! OpenData.YesNodeID = " .. tostring(OpenData.YesNodeID))
      end
      if OpenData.NoNodeID and "" ~= OpenData.NoNodeID then
        self.QTENoNodeID = tonumber(OpenData.NoNodeID)
      else
        _SP.Logger.Log("c_UMG_Scenario_QTE_Common:OnOpenScenarioWidget() - NoNodeID is invalid! OpenData.NoNodeID = " .. tostring(OpenData.NoNodeID))
      end
      self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
      UE.USPUIFunctionLibrary.TriggerInvalidate_UIManager()
    else
      _SP.Logger.LogError("c_UMG_Scenario_QTE_Common:OnOpenScenarioWidget() - OpenData is nil")
      self.ParentSubModule.SubSystems.ScenarioSys.DynamicUIManager:CloseDynamicWidget(self.ControllerID)
    end
  end
end

function c_UMG_Scenario_QTE_Common:CloseScenarioWidget()
  _SP.Logger.Log("c_UMG_Scenario_QTE_Common:CloseScenarioWidget self : %s", tostring(self))
  self:UnRegisterReviewOpenStateChangedEvent()
  if self.Handle_OnSkipCurScenarioEvent then
    self.ParentSubModule.SubSystems.ScenarioUISys:UnRegisterOnSkipCurScenarioEvent(self.Handle_OnSkipCurScenarioEvent)
    self.Handle_OnSkipCurScenarioEvent = nil
  end
  if self.Handle_OnContinueCurScenarioEvent then
    self.ParentSubModule.SubSystems.ScenarioUISys:UnRegisterOnContinueCurScenarioEvent(self.Handle_OnContinueCurScenarioEvent)
    self.Handle_OnContinueCurScenarioEvent = nil
  end
  if self.OnQTESkipHandle then
    self.ParentSubModule.SubSystems.ScenarioUISys:UnRegisterQTESkipEvent(self.OnQTESkipHandle)
    self.OnQTESkipHandle = nil
  end
  local Generation = self.QTEGeneration
  self:FinalizeQTE(false, "Close")
  if self.QTEGeneration == Generation then
    self.QTEYesNodeID = nil
    self.QTENoNodeID = nil
  end
end

function c_UMG_Scenario_QTE_Common:OnSkipCurScenario()
  _SP.Logger.Log("c_UMG_Scenario_QTE_Common:OnSkipCurScenario")
  if self.WidgetBP and self.WidgetBP:IsValid() and self:IsQTEActive() then
    if self.CountDownHandle and self.ViewModel then
      self.ViewModel:PauseTimerByHandleID(self.CountDownHandle)
    end
    self.IsPaused = true
    self.InputLogicKeyData = {}
    self.InputLogicKeyIsTrigger = nil
  end
end

function c_UMG_Scenario_QTE_Common:OnContinueCurScenario()
  _SP.Logger.Log("c_UMG_Scenario_QTE_Common:OnContinueCurScenario")
  if self.WidgetBP and self.WidgetBP:IsValid() and self.IsOpen and not self.bResolved and not self.bFinalized then
    if self.CountDownHandle and self.ViewModel then
      self.ViewModel:ContinueTimerByHandleID(self.CountDownHandle)
    end
    self.IsPaused = false
  end
end

function c_UMG_Scenario_QTE_Common:OnQTESkip()
  _SP.Logger.Log("c_UMG_Scenario_QTE_Common:OnQTESkip")
  if self.WidgetBP and self.WidgetBP:IsValid() and self.IsOpen then
    if not self.bResolved then
      self.bResolved = true
      self.IsOK = true
    end
    self:FinalizeQTE(true, "QTESkip")
  end
end

function c_UMG_Scenario_QTE_Common:RegisterReviewOpenStateChangedEvent()
  if self.Handle_OnReviewOpenStateChangedEvent then
    return
  end
  local ScenarioUISys = self.ParentSubModule.SubSystems.ScenarioUISys
  if not ScenarioUISys then
    return
  end
  self.Handle_OnReviewOpenStateChangedEvent = ScenarioUISys:RegisterOnReviewOpenStateChangedEvent(self, self.OnReviewOpenStateChanged)
  if ScenarioUISys.bIsReviewOpened == true then
    self:OnReviewOpenStateChanged()
  end
end

function c_UMG_Scenario_QTE_Common:UnRegisterReviewOpenStateChangedEvent()
  if not self.Handle_OnReviewOpenStateChangedEvent then
    return
  end
  local ScenarioUISys = self.ParentSubModule.SubSystems.ScenarioUISys
  if ScenarioUISys then
    ScenarioUISys:UnRegisterOnReviewOpenStateChangedEvent(self.Handle_OnReviewOpenStateChangedEvent)
  end
  self.Handle_OnReviewOpenStateChangedEvent = nil
end

function c_UMG_Scenario_QTE_Common:OnReviewOpenStateChanged()
  local ScenarioUISys = self.ParentSubModule.SubSystems.ScenarioUISys
  if not ScenarioUISys then
    return
  end
  _SP.Logger.LogFormat("c_UMG_Scenario_QTE_Common:OnReviewOpenStateChanged - bIsReviewOpened = %s", tostring(ScenarioUISys.bIsReviewOpened))
  if ScenarioUISys.bIsReviewOpened == true then
    self:PauseCountDownTimer()
  else
    self:ResumeCountDownTimer()
  end
end

function c_UMG_Scenario_QTE_Common:PauseCountDownTimer()
  if not self.IsOpen or self.bResolved or self.bFinalized then
    return
  end
  if self.CountDownHandle and self.ViewModel then
    self.ViewModel:PauseTimerByHandleID(self.CountDownHandle)
  end
  self.IsPaused = true
  self.InputLogicKeyData = {}
  self.InputLogicKeyIsTrigger = nil
end

function c_UMG_Scenario_QTE_Common:ResumeCountDownTimer()
  if not self.IsOpen or self.bResolved or self.bFinalized then
    return
  end
  if self.CountDownHandle and self.ViewModel then
    self.ViewModel:ContinueTimerByHandleID(self.CountDownHandle)
  end
  self.IsPaused = false
end

function c_UMG_Scenario_QTE_Common:SetIconTexture(Texture, WidgetBp)
  if not Texture then
    WidgetBp:SetVisibility(UE.ESlateVisibility.Collapsed)
    _SP.Logger.Log("c_UMG_Scenario_QTE_Common:SetIconTexture - Texture is nil")
    return
  end
  WidgetBp:SetBrushFromTexture(Texture)
end

function c_UMG_Scenario_QTE_Common:InitQTEUIState()
  _SP.Logger.Log("c_UMG_Scenario_QTE_Common:InitQTEUIState")
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBinding.Border_FeedbackResults_Visibility = UE.ESlateVisibility.Collapsed
end

function c_UMG_Scenario_QTE_Common:SetCountDownPercent(CurrentPercent)
  if self.WidgetBP and self.WidgetBP:IsValid() and self.IsOpen then
    local Img_Img_CD_CircProgress_Material = self.WidgetBP.Img_Img_CD_CircProgress:GetDynamicMaterial()
    if Img_Img_CD_CircProgress_Material then
      Img_Img_CD_CircProgress_Material:SetScalarParameterValue("Percent", CurrentPercent)
    end
    local Par_Circle_Handle_NiagaraComponent = self.WidgetBP.Par_Circle_Handle:GetNiagaraComponent()
    if Par_Circle_Handle_NiagaraComponent then
      Par_Circle_Handle_NiagaraComponent:SetFloatParameter("percentage", CurrentPercent)
    end
  end
end

function c_UMG_Scenario_QTE_Common:SetProgressPercent(ProgressPercent)
  local material = self.WidgetBP.Img_InputProgress:GetDynamicMaterial()
  if material then
    material:SetScalarParameterValue("Percent", ProgressPercent * 0.27)
  end
  local NiagaraComponent = self.WidgetBP.Par_Handle:GetNiagaraComponent()
  if NiagaraComponent then
    NiagaraComponent:SetFloatParameter("percentage", ProgressPercent * 0.292)
  end
end

function c_UMG_Scenario_QTE_Common:SetPosition(InPositionParam)
  if InPositionParam and "" ~= InPositionParam then
    local PositionArr = _SP.SPUtil.split(InPositionParam, ",")
    if PositionArr and PositionArr[1] and PositionArr[2] then
      local PositionX = tonumber(PositionArr[1])
      local PositionY = tonumber(PositionArr[2])
      if nil == PositionX or nil == PositionY then
        _SP.Logger.LogWarn("c_UMG_Scenario_QTE_Common:SetPosition - ButtonPosition is invalid! ButtonPosition = " .. tostring(InPositionParam))
        return
      end
      local Widget_CanvasPanel_0 = self.WidgetBP.CanvasPanel_0
      if Widget_CanvasPanel_0 then
        local CanvasPanel_0_Slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(Widget_CanvasPanel_0)
        if CanvasPanel_0_Slot then
          local RawPositionX = PositionX
          local RawPositionY = PositionY
          self:PrepareScenarioUILayoutUpdate()
          CanvasPanel_0_Slot:SetPosition(UE.FVector2D(PositionX, PositionY))
          if not self.ScenarioUILayout or self.bScenarioUILayout3DUI then
            self.WidgetBP:ForceLayoutPrepass()
          end
          PositionX, PositionY = self:CalcSafeRectPosition(Widget_CanvasPanel_0, PositionX, PositionY, self:GetSafeRectLogTag())
          if PositionX ~= RawPositionX or PositionY ~= RawPositionY then
            CanvasPanel_0_Slot:SetPosition(UE.FVector2D(PositionX, PositionY))
          end
        end
      end
      local Widget_Btn_ClickArea = self.WidgetBP.Btn_ClickArea
      if Widget_Btn_ClickArea then
        local Btn_ClickArea_Slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(Widget_Btn_ClickArea)
        if Btn_ClickArea_Slot then
          Btn_ClickArea_Slot:SetPosition(UE.FVector2D(PositionX, PositionY))
        end
      end
    end
  end
end

function c_UMG_Scenario_QTE_Common:SetContentPosition(InPositionParam)
  self:PrepareScenarioUILayoutUpdate()
  self:RequestScenarioUILayout()
  if InPositionParam and "" ~= InPositionParam then
    local PositionArr = _SP.SPUtil.split(InPositionParam, ",")
    if PositionArr and PositionArr[1] and PositionArr[2] then
      local Widget_CanvasPanel_OptionContent = self.WidgetBP.CanvasPanel_OptionContent
      if Widget_CanvasPanel_OptionContent then
        local CanvasPanel_OptionContent_Slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(Widget_CanvasPanel_OptionContent)
        if CanvasPanel_OptionContent_Slot then
          CanvasPanel_OptionContent_Slot:SetPosition(UE.FVector2D(PositionArr[1], PositionArr[2]))
        end
      end
    end
  end
end

function c_UMG_Scenario_QTE_Common:InitCountDown()
  _SP.Logger.Log("c_UMG_Scenario_QTE_Common:InitCountDown - Start")
  local DefaultTime = 10
  if self.OpenData and self.OpenData.CountDown and self.OpenData.CountDown ~= "" then
    DefaultTime = tonumber(self.OpenData.CountDown) or 10
  end
  self.TotalTime = math.max(0, DefaultTime)
  self.ElapsedTime = 0
  self.IsPaused = false
  if self.CountDownHandle and self.ViewModel then
    self.ViewModel:ClearTimer(self.CountDownHandle)
  end
  self.CountDownHandle = self.ViewModel:StartTimer_Callback(self.TotalTime, self, self.TimeOutHandle, {
    self.QTEGeneration
  })
  _SP.Logger.LogFormat("c_UMG_Scenario_QTE_Common:InitCountDown TotalTime:%s", tostring(self.TotalTime))
  if self.FastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastCoreTickHandle)
    self.FastCoreTickHandle = nil
  end
  self.FastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
  local ScenarioUISys = self.ParentSubModule.SubSystems.ScenarioUISys
  if ScenarioUISys and ScenarioUISys.bIsReviewOpened == true then
    self:PauseCountDownTimer()
  end
end

function c_UMG_Scenario_QTE_Common:TimeOutHandle(Generation)
  if nil ~= Generation and Generation ~= self.QTEGeneration then
    return
  end
  _SP.Logger.Log("c_UMG_Scenario_QTE_Common:TimeOutHandle - Start")
  self:ResolveQTEInput(true, "Timer")
end

function c_UMG_Scenario_QTE_Common:OnCountDownTimeOut()
  _SP.Logger.Log("c_UMG_Scenario_QTE_Common:OnCountDownTimeOut")
  self:CommonQTEEnd()
end

function c_UMG_Scenario_QTE_Common:StopCountDown()
  if self.CountDownHandle and self.ViewModel then
    self.ViewModel:ClearTimer(self.CountDownHandle)
    self.CountDownHandle = nil
  end
  if self.FastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastCoreTickHandle)
    self.FastCoreTickHandle = nil
  end
end

function c_UMG_Scenario_QTE_Common:ClearResource()
  self:StopCountDown()
  if self.CompleteQTEAimTimerHandle then
    self.ViewModel:ClearTimer(self.CompleteQTEAimTimerHandle)
    self.CompleteQTEAimTimerHandle = nil
  end
  if self.WidgetBP and self.WidgetBP:IsValid() then
    if self.WidgetBP.Qte_Success then
      self.WidgetBP:StopAnimation(self.WidgetBP.Qte_Success)
    end
    if self.WidgetBP.Qte_Fail then
      self.WidgetBP:StopAnimation(self.WidgetBP.Qte_Fail)
    end
  end
  self.InputLogicKeyData = {}
  self.InputLogicKeyIsTrigger = nil
  self.LastInputVec = nil
  self.IsRollbackSlider = false
  self.IsPaused = false
end

function c_UMG_Scenario_QTE_Common:IsQTEActive()
  return self.IsOpen and not self.bResolved and not self.bFinalized and not self.bQTEHiding and not self.IsPaused
end

function c_UMG_Scenario_QTE_Common:OnFastCoreTick(DeltaTime)
  if not self:IsQTEActive() then
    return
  end
  local Generation = self.QTEGeneration
  self.ElapsedTime = self.ElapsedTime + DeltaTime
  if self.IsContinuClick then
    self.QTEProgress = math.min(1, self.QTECurInputCount / self.QTEInputCount)
    self.QTEDecreaseElapsedTime = self.QTEDecreaseElapsedTime + DeltaTime
    if self.QTEDecreaseElapsedTime >= self.QTEDecreaseIV then
      self.QTEDecreaseElapsedTime = 0
      self.QTEProgress = self.QTEProgress * (1 - self.QTEDecreasePercent)
      self.QTECurInputCount = self.QTEProgress * self.QTEInputCount
    end
    self:SetProgressPercent(self.QTEProgress)
  end
  if self.QTEInfo.QTEType == self.ParentSubModule.SubModuleConfig.EQTEType.DirectSlider then
    if 2 == self.DeviceType then
      if not self.LastInputVec then
        local slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.QTE_Gamepad.QTE_Gamepad_Joystick)
        if slot then
          local pos = slot:GetPosition()
          if 0 ~= pos.X or 0 ~= pos.Y then
            local targetPos = UE.UKismetMathLibrary.Vector2DInterpTo(pos, UE.UKismetMathLibrary.Vector2D_Zero(), DeltaTime, 10)
            slot:SetPosition(targetPos)
          end
        end
      end
      self.LastInputVec = nil
    elseif 3 == self.DeviceType then
      if self.IsRollbackSlider then
        self.WidgetBP.QTE.QTE_Slide.Slider_QTE:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
        local sliderValue = self.WidgetBP.QTE.QTE_Slide.Slider_QTE:GetValue()
        if sliderValue >= 1 then
          self.IsRollbackSlider = false
        else
          local targetSliderValue = UE.UKismetMathLibrary.FInterpTo(sliderValue, 1, DeltaTime, 10)
          self.WidgetBP.QTE.QTE_Slide.Slider_QTE:SetValue(targetSliderValue)
        end
      else
        self.WidgetBP.QTE.QTE_Slide.Slider_QTE:SetVisibility(UE.ESlateVisibility.Visible)
      end
    end
  end
  self:ResolveQTEInput(self.ElapsedTime >= self.TotalTime, "FastTick")
  if self.QTEGeneration == Generation and self:IsQTEActive() then
    self:SetCountDownPercent(math.max(0, 1 - self.ElapsedTime / self.TotalTime))
  end
end

function c_UMG_Scenario_QTE_Common:ResolveQTEInput(bTimeOut, Source)
  if not self:IsQTEActive() then
    return
  end
  local Generation = self.QTEGeneration
  self:OnTickProcessInput()
  if self.QTEGeneration == Generation and self:IsQTEActive() and bTimeOut then
    self:SetCountDownPercent(0)
    self:_CompleteQTE(false, Source)
  end
end

function c_UMG_Scenario_QTE_Common:OnTickProcessInput()
  if not self:IsQTEActive() then
    return
  end
  if not (self.InputLogicKeyData and #self.InputLogicKeyData > 0) or self.InputLogicKeyIsTrigger == nil then
    return
  end
  local RealInputLogicKey = self.InputLogicKeyData[1]
  local RealIsIsRight = false
  for i = 1, #self.InputLogicKeyData do
    local InputLogicKey = self.InputLogicKeyData[i]
    local IsRight = self.QTEInfo.InputLogicKey == InputLogicKey
    if IsRight then
      RealInputLogicKey = InputLogicKey
      RealIsIsRight = true
      break
    end
  end
  _SP.SPUtil.ResetTable(self.InputLogicKeyData)
  self.InputLogicKeyIsTrigger = nil
  self:StopUserWidgetAnimation(self.WidgetBP.QTE, "QTE_Pressed_Loop")
  self.WidgetBinding.QTE_Img_Pressed_Glow_Visibility = UE.ESlateVisibility.Collapsed
  self:OnQTERightOrWrong(RealIsIsRight)
  if RealIsIsRight then
    self:LK_Key_Target_OnKeyPressed()
  end
end

function c_UMG_Scenario_QTE_Common:CommonQTEEnd()
  self:FinalizeQTE(true, "Complete")
end

function c_UMG_Scenario_QTE_Common:FinalizeQTE(bCloseWidget, Source)
  if self.bFinalized or not self.IsOpen and not self.NeedSendQTEEnd then
    return
  end
  local Generation = self.QTEGeneration
  local bNotifyResult = self.bResolved or self.NeedSendQTEEnd
  self.bFinalized = true
  self.bResolved = true
  self.IsOpen = false
  if self.IsOK == nil then
    self.IsOK = false
  end
  self.NeedSendQTEEnd = false
  self:ClearResource()
  self.WidgetBinding.Border_FeedbackResults_Visibility = UE.ESlateVisibility.Collapsed
  _SP.Logger.LogFormat("c_UMG_Scenario_QTE_Common:FinalizeQTE Source:%s IsOK:%s", tostring(Source), tostring(self.IsOK))
  if bNotifyResult then
    self:CallQTEEnd()
  end
  if bCloseWidget and self.QTEGeneration == Generation then
    self.ParentSubModule.SubSystems.ScenarioSys.DynamicUIManager:CloseDynamicWidget(self.ControllerID)
  end
end

function c_UMG_Scenario_QTE_Common:CallQTEEnd()
  _SP.Logger.Log("c_UMG_Scenario_QTE_Common:CallQTEEnd")
  if self.ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.A or self.ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.B then
    _SP.Logger.Log("c_UMG_Scenario_QTE_Common:CallQTEEnd self.IsOK " .. tostring(self.IsOK) .. " self.QTEYesNodeID " .. tostring(self.QTEYesNodeID) .. " self.QTENoNodeID " .. tostring(self.QTENoNodeID))
    self.NeedSendQTEEnd = false
    self.ParentSubModule.SubSystems.ScenarioUISys:OnQTEEnd(self.IsOK and self.QTEYesNodeID or self.QTENoNodeID)
  elseif self.ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.C then
    if self.OpenData and self.OpenData.Player and type(self.OpenData.Player) == "table" and self.OpenData.Player.OnPlayerChoose and type(self.OpenData.Player.OnPlayerChoose) == "function" and self.OpenData.Player.GetOptionNodeInfos and "function" == type(self.OpenData.Player.GetOptionNodeInfos) then
      local SearchNodeID
      SearchNodeID = self.IsOK and self.QTEYesNodeID or self.QTENoNodeID
      _SP.Logger.Log("c_UMG_Scenario_QTE_Common:CallQTEEnd SearchNodeID " .. tostring(SearchNodeID))
      _SP.Logger.Log("c_UMG_Scenario_QTE_Common:CallQTEEnd self.OpenData.Player.CurrentNode " .. tostring(self.OpenData.Player.CurrentNode))
      local OptionNodeIDs, OptionNodeTextIDs = self.OpenData.Player:GetOptionNodeInfos(self.OpenData.Player.CurrentNode)
      if OptionNodeIDs and #OptionNodeIDs > 0 then
        local OpentionIDIndex = _SP.FindValueKeyInTbl(OptionNodeIDs, SearchNodeID)
        _SP.Logger.Log("c_UMG_Scenario_QTE_Common:CallQTEEnd OpentionIDIndex " .. tostring(OpentionIDIndex))
        if not OpentionIDIndex then
          _SP.Logger.Log("c_UMG_Scenario_QTE_Common:CallQTEEnd SearchNodeID is valid! SearchNodeID " .. tostring(SearchNodeID))
          self.OpenData.Player:OnPlayerChoose(1)
        else
          self.OpenData.Player:OnPlayerChoose(OpentionIDIndex)
        end
      else
        self.OpenData.Player:OnPlayerChoose(1)
        _SP.Logger.Log("c_UMG_Scenario_QTE_Common:CallQTEEnd self.OpenData.Player.CurrentNode is Valid! self.OpenData.Player.CurrentNode " .. tostring(self.OpenData.Player.CurrentNode))
      end
    else
      _SP.Logger.Log("c_UMG_Scenario_QTE_Common:CallQTEEnd self.OpenData.Player is Valid!")
    end
  else
    _SP.Logger.LogError("c_UMG_Scenario_QTE_Common:CallQTEEnd - ScenarioType is invalid! self.ScenarioType = " .. tostring(self.ScenarioType))
    self.NeedSendQTEEnd = false
    self.ParentSubModule.SubSystems.ScenarioUISys:OnQTEEnd(self.IsOK and self.QTEYesNodeID or self.QTENoNodeID)
    return
  end
end

function c_UMG_Scenario_QTE_Common:InitContinuClick()
  _SP.Logger.Log("c_UMG_Scenario_QTE_Common:InitContinuClick - self.OpenData.ContinuClick: %s", tostring(self.OpenData.ContinuClick))
  local ContinuClickAttr = _SP.SPUtil.split(self.OpenData.ContinuClick, ",")
  if ContinuClickAttr and tonumber(ContinuClickAttr[1]) and tonumber(ContinuClickAttr[2]) and tonumber(ContinuClickAttr[3]) then
    self.IsContinuClick = true
    self.QTEInputCount = math.max(1, tonumber(ContinuClickAttr[1]))
    self.QTEDecreasePercent = math.max(0.01, tonumber(ContinuClickAttr[2]))
    self.QTEDecreaseIV = math.max(0.1, tonumber(ContinuClickAttr[3]))
    self.QTECurInputCount = 0
    self.QTEDecreaseElapsedTime = 0
  end
end

function c_UMG_Scenario_QTE_Common:RestoreInputPromptPosition()
  if not (self.WidgetBP and self.WidgetBP.UMG_InputPrompt) or not self.InputPromptBasePosition then
    return
  end
  local InputPromptSlot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.UMG_InputPrompt)
  if InputPromptSlot then
    InputPromptSlot:SetPosition(self.InputPromptBasePosition)
  end
end

function c_UMG_Scenario_QTE_Common:OnInputDeviceChanged(DeviceType)
  self:RequestScenarioUILayout()
  self.DeviceType = DeviceType
  self:RestoreInputPromptPosition()
  self.WidgetBinding.Border_Appear_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.Img_Prompt_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.UMG_InputPrompt_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Overlay_Precision_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.QTE_TouchEventPanel_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Btn_ClickArea_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.QTE_Pane_BreakFree_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.QTE_Panel_QTE_Slide_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.QTE_Gamepad_Img_BreakFree_Rotation_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.QTE_Gamepad_Overlay_IndicatorRotation_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.QTE_Img_Normal_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.QTE_Img_Pressed_Single_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.QTE_Img_Pressed_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.QTE_Img_Pressed_Glow_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.QTE_Img_Pressed_Glow_ColorAndOpacity = _SP.UIUtil.HexToFLinearColor("#FFFFFFFF")
  self.WidgetBinding.QTE_Img_Pressed_Glow_RenderOpacity = 1
  self.WidgetBP.QTE.Img_Normal:SetRenderOpacity(1)
  self.WidgetBP.QTE.Img_Pressed_Single:SetRenderOpacity(1)
  self.WidgetBP.QTE.Img_Pressed:SetRenderOpacity(1)
  self.WidgetBinding.QTE_Gamepad_Img_Normal_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.QTE_Gamepad_Img_Pressed_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBP.QTE_Gamepad.Img_Normal:SetRenderOpacity(1)
  self.WidgetBP.QTE_Gamepad.Img_Pressed:SetRenderOpacity(1)
  self:StopUserWidgetAnimation(self.WidgetBP.QTE.QTE_Slide, "Line_Loop")
  self:StopUserWidgetAnimation(self.WidgetBP.QTE_Gamepad, "IndicatorLine_Loop")
  if 1 == DeviceType then
    if self.QTEInfo.InputKeyIcon_PC then
      self.WidgetBinding.UMG_InputPrompt_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self:SetWidgetLuaBindingValue("UMG_InputPrompt_WBPText", self.QTEInfo.InputKeyIcon_PC)
    end
    self.WidgetBinding.Btn_ClickArea_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.QTE_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.QTE_Gamepad_Visibility = UE.ESlateVisibility.Collapsed
  elseif 2 == DeviceType then
    if self.QTEInfo.InputKeyIcon_Gamepad then
      self.WidgetBinding.UMG_InputPrompt_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_WBPText", self.QTEInfo.InputKeyIcon_Gamepad)
    end
    self.WidgetBinding.Btn_ClickArea_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.QTE_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    if self.QTEInfo.QTEType == self.ParentSubModule.SubModuleConfig.EQTEType.DirectSlider then
      self.WidgetBinding.QTE_Gamepad_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self.WidgetBinding.QTE_Gamepad_Overlay_IndicatorRotation_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self.WidgetBP.QTE_Gamepad.Overlay_IndicatorRotation:SetRenderTransformAngle(self.QTEInfo.QTESliderUIAngle)
      local args = {
        WidgetBP = self.WidgetBP.QTE_Gamepad,
        AnimationName = "IndicatorLine_Loop",
        AnimationParams = {NumLoopsToPlay = 0}
      }
      self:PlayUserWidgetAnimation(args)
    else
      self.WidgetBinding.QTE_Gamepad_Visibility = UE.ESlateVisibility.Collapsed
    end
  elseif 3 == DeviceType then
    self.WidgetBinding.UMG_InputPrompt_Visibility = UE.ESlateVisibility.Collapsed
    if self.QTEInfo.QTEType == self.ParentSubModule.SubModuleConfig.EQTEType.Normal then
      self.WidgetBinding.Btn_ClickArea_Visibility = UE.ESlateVisibility.Visible
    end
    self.WidgetBinding.QTE_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.QTE_Gamepad_Visibility = UE.ESlateVisibility.Collapsed
    if self.QTEInfo.QTEType == self.ParentSubModule.SubModuleConfig.EQTEType.DirectSlider then
      self.WidgetBinding.QTE_Panel_QTE_Slide_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      local args = {
        WidgetBP = self.WidgetBP.QTE.QTE_Slide,
        AnimationName = "Line_Loop",
        AnimationParams = {NumLoopsToPlay = 0}
      }
      self:PlayUserWidgetAnimation(args)
      self.WidgetBinding.QTE_Panel_QTE_Slide_SetRenderTransformAngle = self.QTEInfo.QTESliderUIAngle
      self.WidgetBinding.QTE_QTE_Slide_Img_Ripple_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    end
  end
  local args = {
    WidgetBP = self.WidgetBP.QTE,
    AnimationName = "QTE_Pressed_Loop",
    AnimationParams = {NumLoopsToPlay = 0}
  }
  self:PlayUserWidgetAnimation(args)
  if self.IsContinuClick then
    local args = {
      WidgetBP = self.WidgetBP.QTE,
      AnimationName = "Qte_BreakFree_Loop",
      AnimationParams = {NumLoopsToPlay = 0}
    }
    self:PlayUserWidgetAnimation(args)
    self.WidgetBinding.QTE_Pane_BreakFree_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  end
  self.WidgetBinding.Overlay_CD_Circle_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
end

function c_UMG_Scenario_QTE_Common:BindEvent_Btn_ClickArea_OnClicked()
  _SP.Logger.Log("c_UMG_Scenario_QTE_Common:BindEvent_Btn_ClickArea_OnClicked")
  if self.InputSystem and 3 == self.DeviceType then
    self:SimulateLogicKeyInput()
  end
end

function c_UMG_Scenario_QTE_Common:LK_Key_Target_OnKeyPressed()
  _SP.Logger.Log("c_UMG_Scenario_QTE_Common:LK_Key_Target_OnKeyPressed")
  if self.WidgetBP and self:IsQTEActive() then
    local IsSucceed = false
    if self.IsContinuClick then
      self.QTECurInputCount = self.QTECurInputCount + 1
      if self.QTECurInputCount >= self.QTEInputCount then
        IsSucceed = true
      end
    else
      IsSucceed = true
    end
    if IsSucceed then
      self:_CompleteQTE(true)
    end
  end
end

function c_UMG_Scenario_QTE_Common:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis or UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Look then
    return false
  end
  if not self:IsQTEActive() or not self.WidgetBP:IsVisible() then
    return false
  end
  if self.QTEInfo.QTEType == self.ParentSubModule.SubModuleConfig.EQTEType.DirectSlider and 2 == self.DeviceType and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move then
    self:OnGamepadSimulateShakeOff(UIInputEvent.AxisValue)
    return true
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move then
    return false
  end
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() and (UIInputEvent.InputLogicKey < _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_X or UIInputEvent.InputLogicKey > _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis) then
    return false
  end
  local TargetInputLogicKey
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_A then
    TargetInputLogicKey = _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_F
  else
    TargetInputLogicKey = UIInputEvent.InputLogicKey
  end
  if self.IsContinuClick and bIsTrigger then
    return true
  end
  table.insert(self.InputLogicKeyData, TargetInputLogicKey)
  self.InputLogicKeyIsTrigger = bIsTrigger
  return false
end

function c_UMG_Scenario_QTE_Common:OnGamepadSimulateShakeOff(InputVec)
  if not self:IsQTEActive() then
    return
  end
  local radian = UE.UKismetMathLibrary.Atan2(-InputVec.Y, InputVec.X)
  local size = UE.UKismetMathLibrary.VSize2D(InputVec)
  local posX = UE.UKismetMathLibrary.Cos(radian) * self.WidgetBP.QTE_Gamepad.Radius * size
  local posY = UE.UKismetMathLibrary.Sin(radian) * self.WidgetBP.QTE_Gamepad.Radius * size
  local slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.QTE_Gamepad.QTE_Gamepad_Joystick)
  if slot then
    slot:SetPosition(UE.FVector2D(posX, posY))
  end
  self.LastInputVec = InputVec
  local bRight, bValidInput
  if InputVec.Y > self.GamepadInputForce and InputVec.X >= -self.GamepadAngleValue and InputVec.X <= self.GamepadAngleValue then
    bRight = self.QTEInfo.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_W
    bValidInput = true
  elseif InputVec.Y < -self.GamepadInputForce and InputVec.X >= -self.GamepadAngleValue and InputVec.X <= self.GamepadAngleValue then
    bRight = self.QTEInfo.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_S
    bValidInput = true
  elseif InputVec.X < -self.GamepadInputForce and InputVec.Y >= -self.GamepadAngleValue and InputVec.Y <= self.GamepadAngleValue then
    bRight = self.QTEInfo.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_A
    bValidInput = true
  elseif InputVec.X > self.GamepadInputForce and InputVec.Y >= -self.GamepadAngleValue and InputVec.Y <= self.GamepadAngleValue then
    bRight = self.QTEInfo.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_D
    bValidInput = true
  end
  if bValidInput then
    if bRight then
      self:_CompleteQTE(true)
    end
    self:OnQTERightOrWrong(bRight)
  end
end

function c_UMG_Scenario_QTE_Common:OnSliderCaptureEnd()
  if not self:IsQTEActive() then
    return
  end
  local newValue = tonumber(self.WidgetBP.QTE.QTE_Slide.Slider_QTE:GetValue())
  if newValue >= self.MobileSliderInputForce then
    self.IsRollbackSlider = true
    self:OnQTERightOrWrong(false)
  else
    self:_CompleteQTE(true)
    self:OnQTERightOrWrong(true)
  end
end

function c_UMG_Scenario_QTE_Common:OnSliderValueChanged()
  if not self:IsQTEActive() then
    return
  end
  self:StopUserWidgetAnimation(self.WidgetBP.QTE, "QTE_Pressed_Loop")
  self.WidgetBinding.QTE_Img_Pressed_Glow_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.QTE_QTE_Slide_Img_Ripple_Visibility = UE.ESlateVisibility.Collapsed
end

function c_UMG_Scenario_QTE_Common:SimulateLogicKeyInput()
  if not self:IsQTEActive() then
    return
  end
  _SP.Logger.LogFormat("c_UMG_Scenario_QTE_Common:SimulateLogicKeyInput self.QTEInfo.InputLogicKey: %s self.IsContinuClick: %s", tostring(self.QTEInfo.InputLogicKey), tostring(self.IsContinuClick))
  table.insert(self.InputLogicKeyData, self.QTEInfo.InputLogicKey)
  if self.IsContinuClick then
    self.InputLogicKeyIsTrigger = false
  else
    self.InputLogicKeyIsTrigger = true
  end
end

function c_UMG_Scenario_QTE_Common:_CompleteQTE(IsOK, Source)
  if not self:IsQTEActive() then
    return
  end
  self.bResolved = true
  self.IsOK = IsOK
  self:StopCountDown()
  self.InputLogicKeyData = {}
  self.InputLogicKeyIsTrigger = nil
  _SP.Logger.LogFormat("c_UMG_Scenario_QTE_Common:_CompleteQTE Source:%s IsOK:%s Elapsed:%s Total:%s", tostring(Source or "Input"), tostring(IsOK), tostring(self.ElapsedTime), tostring(self.TotalTime))
  if not self:TryProcessCompleteQTEAim() then
    self:OnCountDownTimeOut()
  end
end

function c_UMG_Scenario_QTE_Common:OnQTERightOrWrong(bRight)
  if bRight then
    _SP.AudioUtil.PlayAudioAt2DSync(14718)
  end
  local TempQTEClickTime = os.clock() * 1000
  local TempQTEInterval = TempQTEClickTime - self.QTEClickTime
  if TempQTEInterval < self.QTEInterval then
    return
  end
  self.QTEClickTime = TempQTEClickTime
  local FreeWidget
  for Index, Widget in ipairs(self.UMG_ClickFeedbackList) do
    if not UE.USPUIFunctionLibrary.IsAnimatinPlaying(Widget, "Feedback_Click") then
      FreeWidget = Widget
      break
    end
  end
  if not FreeWidget then
    _SP.Logger.LogFormat("c_UMG_Scenario_QTE_Common:OnQTERightOrWrong \230\178\161\230\156\137\231\169\186\233\151\178\231\154\132\229\138\168\230\149\136")
    return
  end
  FreeWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  FreeWidget.Border_ClickFeedback:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  local args = {
    WidgetBP = FreeWidget,
    AnimationName = "Feedback_Click"
  }
  if bRight then
    FreeWidget.Border_ClickFeedback:SetContentColorAndOpacity(FreeWidget.ColorSuccess)
  else
    FreeWidget.Border_ClickFeedback:SetContentColorAndOpacity(FreeWidget.ColorDefeated)
  end
  self:PlayUserWidgetAnimation(args)
end

function c_UMG_Scenario_QTE_Common:GetCurrentScenarioType()
  local ScenarioSys = self.ParentSubModule.SubSystems.ScenarioSys
  if not ScenarioSys then
    _SP.Logger.Log("c_UMG_Scenario_QTE_Common:GetCurrentScenarioType - ScenarioSys is nil")
    return nil
  end
  if not ScenarioSys.OnlyPlayingPlayer then
    _SP.Logger.Log("c_UMG_Scenario_QTE_Common:GetCurrentScenarioType - OnlyPlayingPlayer is nil")
    return nil
  end
  self.ScenarioInstanceID = ScenarioSys.OnlyPlayingPlayer.ScenarioInstanceID
  if not self.ScenarioInstanceID then
    _SP.Logger.LogError("c_UMG_Scenario_QTE_Common:GetCurrentScenarioType - ScenarioInstanceID is nil")
    return nil
  end
  local NowScenarioType = ScenarioSys:GetScenarioType(self.ScenarioInstanceID)
  if not NowScenarioType or -1 == NowScenarioType then
    _SP.Logger.LogError("c_UMG_Scenario_QTE_Common:GetCurrentScenarioType - ScenarioType is invalid! ScenarioInstanceID = " .. tostring(self.ScenarioInstanceID))
    return nil
  end
  _SP.Logger.Log("c_UMG_Scenario_QTE_Common:GetCurrentScenarioType - NowScenarioType is " .. tostring(NowScenarioType))
  return NowScenarioType
end

function c_UMG_Scenario_QTE_Common:TryProcessCompleteQTEAim()
  _SP.Logger.Log("c_UMG_Scenario_QTE_Common:TryProcessCompleteQTEAim")
  local CompleteQTEAim
  if self.IsOK then
    CompleteQTEAim = "Qte_Success"
    self.WidgetBinding.Panel_FeedbackResults_ActiveWidgetIndex = 0
  else
    CompleteQTEAim = "Qte_Fail"
    self.WidgetBinding.Panel_FeedbackResults_ActiveWidgetIndex = 1
  end
  if self.WidgetBP[CompleteQTEAim] then
    self.WidgetBinding.Border_FeedbackResults_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    local AnimEndTime = self.WidgetBP[CompleteQTEAim]:GetEndTime()
    if self.CompleteQTEAimTimerHandle then
      self.ViewModel:ClearTimer(self.CompleteQTEAimTimerHandle)
      self.CompleteQTEAimTimerHandle = nil
    end
    self.CompleteQTEAimTimerHandle = self.ViewModel:StartTimer_Callback(AnimEndTime, self, self.CompleteQTEAimPlayEnd, {
      self.QTEGeneration
    })
    self.WidgetBP:PlayAnimation(self.WidgetBP[CompleteQTEAim])
    return true
  else
    _SP.Logger.LogWarn("c_UMG_Scenario_QTE_Common:TryProcessCompleteQTEAim CompleteQTEAim not in WidgetBP " .. CompleteQTEAim)
    return false
  end
end

function c_UMG_Scenario_QTE_Common:CompleteQTEAimPlayEnd(Generation)
  if nil ~= Generation and Generation ~= self.QTEGeneration then
    return
  end
  if not self.bResolved or self.bFinalized then
    return
  end
  _SP.Logger.Log("c_UMG_Scenario_QTE_Common:CompleteQTEAimPlayEnd")
  self.bNeedPlayCommonOutAnimation = false
  self.WidgetBP:SetRenderOpacity(0)
  self:OnCountDownTimeOut()
end

function c_UMG_Scenario_QTE_Common:GetScenarioUILayoutDefinition()
  if not self.WidgetBP or not self.WidgetBP.CanvasPanel_0 then
    return nil
  end
  local Widgets = {
    self.WidgetBP.CanvasPanel_0
  }
  local MeasureWidgets = {
    self.WidgetBP.CanvasPanel_0
  }
  if self.WidgetBP.Btn_ClickArea then
    Widgets[#Widgets + 1] = self.WidgetBP.Btn_ClickArea
  end
  if self.WidgetBP.CanvasPanel_OptionContent and self.WidgetBP.TextBlock_OptionContent then
    MeasureWidgets[#MeasureWidgets + 1] = self.WidgetBP.TextBlock_OptionContent
  end
  return {
    Role = "Content",
    Widgets = Widgets,
    MeasureWidgets = MeasureWidgets
  }
end

return c_UMG_Scenario_QTE_Common
