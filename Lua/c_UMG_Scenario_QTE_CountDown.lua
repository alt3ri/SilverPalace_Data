local c_UMG_Scenario_QTE_CountDown = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/DynamicControllerBase/c_UMG_Scenario_DynamicControllerBase")

function c_UMG_Scenario_QTE_CountDown:OnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_QTE_CountDown:OnInitialize")
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_Prompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Border_Appear_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_CD_Circle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Border_FeedbackResults_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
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
    QTE_Gamepad_Img_Pressed_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  local InputBindingInfo = {LogicKey = "LK_None"}
  _SP.UIManager:RegisterUIInputBinding(self.ControllerID, InputBindingInfo)
  self.IsOpen = false
  self.DynamicImageTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ScenarioDynamicImageTable)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self.InputSystem = self:GetOtherSubModule("InputSystem")
  if not self.InputSystem then
    _SP.Logger.LogWarn("c_UMG_Scenario_QTE_CountDown:OnInitialize - self.InputSystem is nil!")
  end
  self.WidgetBinding.Panel_InputProgress_Visibility = UE.ESlateVisibility.Collapsed
end

function c_UMG_Scenario_QTE_CountDown:OnShow()
  _SP.Logger.Log("c_UMG_Scenario_QTE_CountDown:OnShow")
end

function c_UMG_Scenario_QTE_CountDown:OnHidden()
  if not self.ScenarioUILayoutClosing then
    self:SetScenarioUILayout(nil)
  end
  _SP.Logger.Log("c_UMG_Scenario_QTE_CountDown:OnHidden")
end

function c_UMG_Scenario_QTE_CountDown:OnUnInitialize()
  self:SetScenarioUILayout(nil)
  _SP.Logger.Log("c_UMG_Scenario_QTE_CountDown:OnUnInitialize")
  if self.OnQTESkipHandle then
    self.ParentSubModule.SubSystems.ScenarioUISys:UnRegisterQTESkipEvent(self.OnQTESkipHandle)
    self.OnQTESkipHandle = nil
  end
  self:StopCountDown()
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
  if self.HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.HandleInputDeviceChanged)
    self.HandleInputDeviceChanged = nil
  end
  if self.InputSystem then
    self.InputSystem = nil
  end
  if self.DynamicImageTable then
    self.DynamicImageTable = nil
  end
end

function c_UMG_Scenario_QTE_CountDown:OnOpenScenarioWidget(OpenData)
  _SP.Logger.Log("c_UMG_Scenario_QTE_CountDown:OnOpenScenarioWidget")
  if not self.Handle_OnSkipCurScenarioEvent then
    self.Handle_OnSkipCurScenarioEvent = self.ParentSubModule.SubSystems.ScenarioUISys:RegisterOnSkipCurScenarioEvent(self, self.OnSkipCurScenario)
  end
  if not self.Handle_OnContinueCurScenarioEvent then
    self.Handle_OnContinueCurScenarioEvent = self.ParentSubModule.SubSystems.ScenarioUISys:RegisterOnContinueCurScenarioEvent(self, self.OnContinueCurScenario)
  end
  if self.WidgetBP and self.WidgetBP:IsValid() then
    self.IsOpen = true
    if not self.OnQTESkipHandle then
      self.OnQTESkipHandle = self.ParentSubModule.SubSystems.ScenarioUISys:RegisterQTESkipEvent(self, self.OnQTESkip)
    end
    if OpenData and _SP.SPUtil.CountTableNum(OpenData) > 0 then
      if not OpenData.CountDown or OpenData.CountDown == "" then
        _SP.Logger.LogError("c_UMG_Scenario_QTE_CountDown:OnOpenScenarioWidget() - CountDown Config is nil")
        return
      end
      self.OpenData = OpenData
      self:SetCountDownPercent(1)
      self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
      self:InitQTEUIState()
      if OpenData.ButtonPosition and "" ~= OpenData.ButtonPosition then
        local PositionParam = OpenData.ButtonPosition
        self:SetPosition(PositionParam)
      end
      if self.OpenData and self.OpenData.CountDown and "" ~= self.OpenData.CountDown then
        self:InitCountDown(self.OpenData)
      end
    end
  end
end

function c_UMG_Scenario_QTE_CountDown:CloseScenarioWidget()
  _SP.Logger.Log("c_UMG_Scenario_QTE_CountDown:CloseScenarioWidget")
  if self.OnQTESkipHandle then
    self.ParentSubModule.SubSystems.ScenarioUISys:UnRegisterQTESkipEvent(self.OnQTESkipHandle)
    self.OnQTESkipHandle = nil
  end
  self:StopCountDown()
  if self.Handle_OnSkipCurScenarioEvent then
    self.ParentSubModule.SubSystems.ScenarioUISys:UnRegisterOnSkipCurScenarioEvent(self.Handle_OnSkipCurScenarioEvent)
    self.Handle_OnSkipCurScenarioEvent = nil
  end
  if self.Handle_OnContinueCurScenarioEvent then
    self.ParentSubModule.SubSystems.ScenarioUISys:UnRegisterOnContinueCurScenarioEvent(self.Handle_OnContinueCurScenarioEvent)
    self.Handle_OnContinueCurScenarioEvent = nil
  end
end

function c_UMG_Scenario_QTE_CountDown:InitQTEUIState()
  _SP.Logger.Log("c_UMG_Scenario_QTE_CountDown:InitQTEUIState")
  self:SetWidgetLuaBindingValue("Img_Prompt_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Border_Appear_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Overlay_CD_Circle_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBinding.QTE_TouchEventPanel_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.QTE_Pane_BreakFree_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.QTE_Panel_QTE_Slide_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.QTE_Gamepad_Img_BreakFree_Rotation_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.QTE_Gamepad_Overlay_IndicatorRotation_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.QTE_Img_Normal_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.QTE_Img_Pressed_Single_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.QTE_Img_Pressed_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.QTE_Img_Pressed_Glow_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.QTE_Gamepad_Img_Normal_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.QTE_Gamepad_Img_Pressed_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBP.QTE_Gamepad.Img_Normal:SetRenderOpacity(1)
  self.WidgetBP.QTE_Gamepad.Img_Pressed:SetRenderOpacity(1)
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.Visible)
end

function c_UMG_Scenario_QTE_CountDown:SetPosition(InPositionParam)
  if InPositionParam and "" ~= InPositionParam then
    local PositionArr = _SP.SPUtil.split(InPositionParam, ",")
    if PositionArr and PositionArr[1] and PositionArr[2] then
      local PositionX = tonumber(PositionArr[1])
      local PositionY = tonumber(PositionArr[2])
      if nil == PositionX or nil == PositionY then
        _SP.Logger.LogWarn("c_UMG_Scenario_QTE_CountDown:SetPosition - ButtonPosition is invalid! ButtonPosition = " .. tostring(InPositionParam))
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

function c_UMG_Scenario_QTE_CountDown:InitCountDown(InOpenData)
  _SP.Logger.Log("c_UMG_Scenario_QTE_CountDown:InitCountDown - Start")
  local DefaultTime = 10
  if InOpenData and InOpenData.CountDown and InOpenData.CountDown ~= "" then
    DefaultTime = tonumber(InOpenData.CountDown) or 10
  end
  self.TotalTime = DefaultTime - 0.2
  self.ElapsedTime = 0
  self.IsPaused = false
  self.AnimPlaybackSpeed = 1 / DefaultTime
  self.CountDownHandle = self.ViewModel:StartTimer_Callback(DefaultTime, self, self.TimeOutHandle, {})
  self.FastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
end

function c_UMG_Scenario_QTE_CountDown:OnFastCoreTick(DeltaTime)
  if self.IsPaused then
    return
  end
  self.ElapsedTime = self.ElapsedTime + DeltaTime
  local CurrentPercent = math.max(0, 1 - self.ElapsedTime / self.TotalTime)
  self:SetCountDownPercent(CurrentPercent)
end

function c_UMG_Scenario_QTE_CountDown:TimeOutHandle()
  _SP.Logger.Log("c_UMG_Scenario_QTE_CountDown:TimeOutHandle - Start")
  self:OnCountDownTimeOut()
end

function c_UMG_Scenario_QTE_CountDown:StopCountDown()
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

function c_UMG_Scenario_QTE_CountDown:OnCountDownTimeOut()
  _SP.Logger.Log("c_UMG_Scenario_QTE_CountDown:OnCountDownTimeOut")
  if self.WidgetBP and self.WidgetBP:IsValid() and self.IsOpen then
    self.IsOpen = false
    self:StopCountDown()
    self:AnimCommonOutPlayEnd()
  end
end

function c_UMG_Scenario_QTE_CountDown:OnQTESkip()
  _SP.Logger.Log("[SM_Common_Scenario] c_UMG_Scenario_QTE_CountDown:OnQTESkip - Skip current QTE")
  self:OnCountDownTimeOut()
end

function c_UMG_Scenario_QTE_CountDown:OnSkipCurScenario()
  _SP.Logger.Log("c_UMG_Scenario_QTE_CountDown:OnSkipCurScenario")
  if self.WidgetBP and self.WidgetBP:IsValid() then
    if self.CountDownHandle and self.ViewModel then
      self.ViewModel:PauseTimerByHandleID(self.CountDownHandle)
    end
    self.IsPaused = true
  end
end

function c_UMG_Scenario_QTE_CountDown:OnContinueCurScenario()
  _SP.Logger.Log("c_UMG_Scenario_QTE_CountDown:OnContinueCurScenario")
  if self.WidgetBP and self.WidgetBP:IsValid() then
    if self.CountDownHandle and self.ViewModel then
      self.ViewModel:ContinueTimerByHandleID(self.CountDownHandle)
    end
    self.IsPaused = false
  end
end

function c_UMG_Scenario_QTE_CountDown:BindEvent_Btn_ClickArea_OnClicked()
  if self.InputSystem and (1 == self.DeviceType or 3 == self.DeviceType) then
    self:LK_Key_F_OnKeyPressed()
  end
end

function c_UMG_Scenario_QTE_CountDown:LK_Key_F_OnKeyPressed()
  _SP.Logger.Log("c_UMG_Scenario_QTE_CountDown:LK_Key_F_OnKeyPressed")
  if self.WidgetBP and self.IsOpen then
    self.IsOpen = false
    self:SetCountDownPercent(0)
    self:StopCountDown()
    self:AnimCommonOutPlayEnd()
  end
end

function c_UMG_Scenario_QTE_CountDown:OnKeyHappened_UIManager(IsPressed, UIInputEvent)
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis then
    return false
  end
  if not self.WidgetBP:IsVisible() then
    return false
  end
  if (UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_A or UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_F) and IsPressed then
    self:LK_Key_F_OnKeyPressed()
    return true
  end
  return false
end

function c_UMG_Scenario_QTE_CountDown:OnInputDeviceChanged(DeviceType)
  self:RequestScenarioUILayout()
  self.DeviceType = DeviceType
  if 1 == DeviceType then
    if self.DynamicImageTable and self.DynamicImageTable[2] then
      local InputIconPath = self.DynamicImageTable[2].KeyTransID
      if InputIconPath then
        self:SetWidgetLuaBindingValue("UMG_InputPrompt_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
        self:SetWidgetLuaBindingValue("Btn_ClickArea_Visibility", UE.ESlateVisibility.Visible)
        self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_WBPText", InputIconPath)
      end
    end
  elseif 2 == DeviceType then
    if self.DynamicImageTable and self.DynamicImageTable[3] then
      local InputIconPath = self.DynamicImageTable[3].KeyTransID
      if InputIconPath then
        self:SetWidgetLuaBindingValue("UMG_InputPrompt_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
        self:SetWidgetLuaBindingValue("Btn_ClickArea_Visibility", UE.ESlateVisibility.Collapsed)
        self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_WBPText", InputIconPath)
      end
    end
  elseif 3 == DeviceType then
    self:SetWidgetLuaBindingValue("UMG_InputPrompt_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Btn_ClickArea_Visibility", UE.ESlateVisibility.Visible)
  end
  self.WidgetBinding.QTE_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.QTE_Gamepad_Visibility = UE.ESlateVisibility.Collapsed
  local args = {
    WidgetBP = self.WidgetBP.QTE,
    AnimationName = "QTE_Pressed_Loop",
    AnimationParams = {NumLoopsToPlay = 0}
  }
  self:PlayUserWidgetAnimation(args)
end

function c_UMG_Scenario_QTE_CountDown:SetIconTexture(Texture, WidgetBp)
  if not Texture then
    WidgetBp:SetVisibility(UE.ESlateVisibility.Collapsed)
    _SP.Logger.Log("c_UMG_Scenario_QTE_CountDown:SetIconTexture - Texture is nil")
    return
  end
  WidgetBp:SetBrushFromTexture(Texture)
end

function c_UMG_Scenario_QTE_CountDown:SetCountDownPercent(CurrentPercent)
  local Img_Img_CD_CircProgress_Material = self.WidgetBP.Img_Img_CD_CircProgress:GetDynamicMaterial()
  if Img_Img_CD_CircProgress_Material then
    Img_Img_CD_CircProgress_Material:SetScalarParameterValue("Percent", CurrentPercent)
  end
  local Par_Circle_Handle_NiagaraComponent = self.WidgetBP.Par_Circle_Handle:GetNiagaraComponent()
  if Par_Circle_Handle_NiagaraComponent then
    Par_Circle_Handle_NiagaraComponent:SetFloatParameter("percentage", CurrentPercent)
  end
  if CurrentPercent <= 0 and self.CountDownHandle ~= nil and self.IsOpen then
    self:OnCountDownTimeOut()
  end
end

function c_UMG_Scenario_QTE_CountDown:AnimClickPlayEnd()
  _SP.Logger.Log("c_UMG_Scenario_QTE_CountDown:AnimClickPlayEnd")
  self:PlayAnimOut()
end

function c_UMG_Scenario_QTE_CountDown:PlayLoopAnim()
  _SP.Logger.Log("c_UMG_Scenario_QTE_CountDown:PlayLoopAnim")
  if self.WidgetBP and self.WidgetBP:IsValid() and self.WidgetBP.Common_Loop then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Common_Loop, 0, 0)
  end
end

function c_UMG_Scenario_QTE_CountDown:PlayAnimOut()
  _SP.Logger.Log("c_UMG_Scenario_QTE_CountDown:PlayAnimOut")
  if self.WidgetBP and self.IsOpen and self.WidgetBP.Common_Out then
    self.IsOpen = false
    self.WidgetBP:StopAllAnimations()
    self:AnimCommonOutPlayEnd()
  end
end

function c_UMG_Scenario_QTE_CountDown:AnimCommonOutPlayEnd()
  self:CallQTEEnd()
  self.ParentSubModule.SubSystems.ScenarioSys.DynamicUIManager:CloseDynamicWidget(self.ControllerID)
  if self.WidgetBP and self.WidgetBP:IsValid() then
    _SP.Logger.Log("c_UMG_Scenario_QTE_CountDown:AnimCommonOutPlayEnd")
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Scenario_QTE_CountDown:CallQTEEnd()
  _SP.Logger.Log("c_UMG_Scenario_QTE_CountDown:CallQTEEnd")
  self.ParentSubModule.SubSystems.ScenarioUISys:OnQTEEnd()
end

function c_UMG_Scenario_QTE_CountDown:GetScenarioUILayoutDefinition()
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
  return {
    Role = "Content",
    Widgets = Widgets,
    MeasureWidgets = MeasureWidgets
  }
end

return c_UMG_Scenario_QTE_CountDown
