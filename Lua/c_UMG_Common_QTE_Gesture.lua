local c_UMG_Common_QTE_Gesture = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/DynamicControllerBase/c_UMG_Scenario_DynamicControllerBase")
local ScenarioTypeConfig = _SP.DataManager.DataEnumTypeConfig.ScenarioType

function c_UMG_Common_QTE_Gesture:OnInitialize()
  _SP.Logger.Log("c_UMG_Common_QTE_Gesture:OnInitialize")
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slider_Gesture_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TouchEventPanel_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TouchEventPanel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Direction_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Par_Handle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_1_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_1_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  local InputBindingInfo = {LogicKey = "LK_None"}
  _SP.UIManager:RegisterUIInputBinding(self.ControllerID, InputBindingInfo)
  self.IsOpen = false
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.InputPromptBasePosition = nil
  local InputPromptSlot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.UMG_InputPrompt)
  if InputPromptSlot then
    self.InputPromptBasePosition = InputPromptSlot:GetPosition()
  end
  self.WidgetBinding.TouchEventPanel_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.TouchEventPanel_PC_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.TouchEventPanel_PC_Visibility = UE.ESlateVisibility.Visible
  self._TouchEventBindID1 = _SP.DelegateEntry:RegisterCPPDelegate_TouchEvent(self.WidgetBP.TouchEventPanel_PC.OnTouchedStart, self, self.OnTouchStarted_PC)
  self._TouchEventBindID2 = _SP.DelegateEntry:RegisterCPPDelegate_TouchEvent(self.WidgetBP.TouchEventPanel_PC.OnTouchedMove, self, self.OnTouchMoved_PC)
  self._TouchEventBindID3 = _SP.DelegateEntry:RegisterCPPDelegate_TouchEvent(self.WidgetBP.TouchEventPanel_PC.OnTouchedEnd, self, self.OnTouchEnded_PC)
  self.SliderOnValueChangedBind = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Slider_Gesture.OnValueChanged, self, function()
    self:OnSliderValueChanged()
  end)
  self.WidgetBinding.Slider_Gesture_Visibility = UE.ESlateVisibility.HitTestInvisible
  self.SliderInputForce = math.min(1, math.max(0.5, tonumber(self.WidgetBP.SliderInputForce) or 0.5))
  _SP.Logger.Log("c_UMG_Common_QTE_Gesture:OnInitialize self.WidgetBP.SliderInputForce %s", tostring(self.WidgetBP.SliderInputForce))
  _SP.Logger.Log("c_UMG_Common_QTE_Gesture:OnInitialize self.SliderInputForce %s", tostring(self.SliderInputForce))
  self.SliderStartPosX = tonumber(self.WidgetBP.SliderStartPosX) or -105
  _SP.Logger.Log("c_UMG_Common_QTE_Gesture:OnInitialize self.WidgetBP.SliderStartPosX %s", tostring(self.WidgetBP.SliderStartPosX))
  self.SliderEndPosY = tonumber(self.WidgetBP.SliderEndPosY) or 225
  _SP.Logger.Log("c_UMG_Common_QTE_Gesture:OnInitialize self.WidgetBP.SliderEndPosY %s", tostring(self.WidgetBP.SliderEndPosY))
end

function c_UMG_Common_QTE_Gesture:OnUnInitialize()
  self:SetScenarioUILayout(nil)
  _SP.Logger.Log("c_UMG_Common_QTE_Gesture:OnUnInitialize")
  self:UnRegisterReviewOpenStateChangedEvent()
  self:ClearResource()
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
  if self._TouchEventBindID1 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._TouchEventBindID1)
    self._TouchEventBindID1 = nil
  end
  if self._TouchEventBindID2 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._TouchEventBindID2)
    self._TouchEventBindID2 = nil
  end
  if self._TouchEventBindID3 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._TouchEventBindID3)
    self._TouchEventBindID3 = nil
  end
end

function c_UMG_Common_QTE_Gesture:OnShow()
  _SP.Logger.Log("c_UMG_Common_QTE_Gesture:OnShow")
  self.ParentSubModule.SubSystems.ScenarioUISys.QTEController = self
  self.HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function c_UMG_Common_QTE_Gesture:OnHidden()
  if not self.ScenarioUILayoutClosing then
    self:SetScenarioUILayout(nil)
  end
  _SP.Logger.Log("c_UMG_Common_QTE_Gesture:OnHidden")
  if self.ParentSubModule.SubSystems.ScenarioUISys.QTEController == self then
    self.ParentSubModule.SubSystems.ScenarioUISys.QTEController = nil
  end
  if self.HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.HandleInputDeviceChanged)
    self.HandleInputDeviceChanged = nil
  end
  self:ClearResource()
end

function c_UMG_Common_QTE_Gesture:RestoreInputPromptPosition()
  if not (self.WidgetBP and self.WidgetBP.UMG_InputPrompt) or not self.InputPromptBasePosition then
    return
  end
  local InputPromptSlot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.UMG_InputPrompt)
  if InputPromptSlot then
    InputPromptSlot:SetPosition(self.InputPromptBasePosition)
  end
end

function c_UMG_Common_QTE_Gesture:SetTextureAsset(Texture, Widget)
  if not Texture then
    return
  end
  Widget:SetBrushFromTexture(Texture, true)
end

local function normAngle(a)
  a = tonumber(a) or 0
  a = tonumber(string.format("%.1f", a))
  a = a % 360
  while a < 0 do
    a = a + 360
  end
  return a
end

function c_UMG_Common_QTE_Gesture:OnOpenScenarioWidget(OpenData)
  _SP.Logger.Log("c_UMG_Common_QTE_Gesture:OnOpenScenarioWidget")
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
    self.IsOK = nil
    if OpenData and _SP.SPUtil.CountTableNum(OpenData) > 0 then
      if not OpenData.CountDown or OpenData.CountDown == "" then
        _SP.Logger.LogError("c_UMG_Common_QTE_Gesture:OnOpenScenarioWidget() - CountDown Config is nil")
        return
      end
      local ScenarioTypeConfig = _SP.DataManager.DataEnumTypeConfig.ScenarioType
      local OpenDataScenarioType = OpenData.Player and type(OpenData.Player) == "table" and OpenData.Player.ScenarioType or nil
      local bScenarioTypeValid = self:IsScenarioTypeValid(OpenDataScenarioType)
      local ScenarioType = bScenarioTypeValid and OpenDataScenarioType or self:GetCurrentScenarioType()
      bScenarioTypeValid = self:IsScenarioTypeValid(ScenarioType)
      if not bScenarioTypeValid then
        _SP.Logger.LogError("c_UMG_Common_QTE_Gesture:OnOpenScenarioWidget() - ScenarioType is invalid! " .. "OpenData.Player.ScenarioType = " .. tostring(OpenDataScenarioType) .. ", CurrentScenarioType = " .. tostring(ScenarioType))
        self.ParentSubModule.SubSystems.ScenarioSys.DynamicUIManager:CloseDynamicWidget(self.ControllerID)
        return
      end
      self.ScenarioType = ScenarioType
      self.IsOpen = true
      self.OpenData = OpenData
      self.NeedSendQTEEnd = false
      if self.ScenarioType ~= ScenarioTypeConfig.C then
        self.ParentSubModule.SubSystems.ScenarioUISys:OnQTEStart()
        self.NeedSendQTEEnd = true
      end
      self:InitQTEUIState()
      if OpenData.ShowCountDown and OpenData.ShowCountDown == "false" then
        self.QTEShowCountDown = false
        self.WidgetBinding.Img_Progress_Visibility = UE.ESlateVisibility.Collapsed
        self.WidgetBinding.Par_Handle_Visibility = UE.ESlateVisibility.Collapsed
      else
        self.QTEShowCountDown = true
        self:SetCountDownPercent(1)
        self.WidgetBinding.Img_Progress_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
        self.WidgetBinding.Par_Handle_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      end
      if OpenData.ButtonPosition and "" ~= OpenData.ButtonPosition then
        local PositionParam = OpenData.ButtonPosition
        self:SetPosition(PositionParam)
      else
        self:SetPosition("-500,300")
        _SP.Logger.LogWarn("c_UMG_Common_QTE_Gesture:OnOpenScenarioWidget() - ButtonPosition is invalid! OpenData.ButtonPosition = " .. tostring(OpenData.ButtonPosition))
      end
      if self.OpenData and self.OpenData.CountDown and "" ~= self.OpenData.CountDown then
        self:InitCountDown()
      else
        self:InitCountDown()
        _SP.Logger.LogWarn("c_UMG_Common_QTE_Gesture:OnOpenScenarioWidget() - CountDown is invalid! OpenData.CountDown = " .. tostring(OpenData.CountDown))
      end
      if OpenData.Angle and "" ~= OpenData.Angle then
        _SP.Logger.Log("c_UMG_Common_QTE_Gesture:OnOpenScenarioWidget OpenData.Angle %s", tostring(OpenData.Angle))
        self.Angle = normAngle(OpenData.Angle)
        _SP.Logger.Log("c_UMG_Common_QTE_Gesture:OnOpenScenarioWidget self.Angle %s", tostring(self.Angle))
      else
        self.Angle = 0
        _SP.Logger.Log("c_UMG_Common_QTE_Gesture:OnOpenScenarioWidget OpenData.Angle is nil, self.Angle %s", tostring(self.Angle))
      end
      local UIAngle = normAngle(self.Angle + 45)
      self.WidgetBinding.CanvasPanel_Direction_SetRenderTransformAngle = UIAngle
      self.WidgetBP.Img_Progress:SetRenderTransformAngle(-UIAngle)
      self.WidgetBinding.UMG_InputPrompt_1_Txt_Key_SetRenderTransformAngle = -UIAngle
      if self.WidgetBP.UMG_InputPrompt then
        self.WidgetBP.UMG_InputPrompt:SetRenderTransformAngle(normAngle(45 - UIAngle))
      end
      if OpenData.AngleOffset and "" ~= OpenData.AngleOffset then
        _SP.Logger.Log("c_UMG_Common_QTE_Gesture:OnOpenScenarioWidget OpenData.AngleOffset %s", tostring(OpenData.AngleOffset))
        self.AngleOffset = math.min(180, tonumber(OpenData.AngleOffset) or 45)
        _SP.Logger.Log("c_UMG_Common_QTE_Gesture:OnOpenScenarioWidget OpenData.Angle %s", tostring(OpenData.Angle))
      else
        self.AngleOffset = 45
        _SP.Logger.Log("c_UMG_Common_QTE_Gesture:OnOpenScenarioWidget OpenData.AngleOffset is nil, self.AngleOffset %s", tostring(self.AngleOffset))
      end
      self.QTEYesNodeID = nil
      self.QTENoNodeID = nil
      if OpenData.YesNodeID and "" ~= OpenData.YesNodeID then
        self.QTEYesNodeID = tonumber(OpenData.YesNodeID)
      else
        _SP.Logger.Log("c_UMG_Common_QTE_Gesture:OnOpenScenarioWidget() - YesNodeID is invalid! OpenData.YesNodeID = " .. tostring(OpenData.YesNodeID))
      end
      if OpenData.NoNodeID and "" ~= OpenData.NoNodeID then
        self.QTENoNodeID = tonumber(OpenData.NoNodeID)
      else
        _SP.Logger.Log("c_UMG_Common_QTE_Gesture:OnOpenScenarioWidget() - NoNodeID is invalid! OpenData.NoNodeID = " .. tostring(OpenData.NoNodeID))
      end
      if OpenData.FingerImgPath and "" ~= OpenData.FingerImgPath then
        _SP.Logger.Log("c_UMG_Common_QTE_Gesture:OnOpenScenarioWidget() - OpenData.FingerImgPath = " .. tostring(OpenData.FingerImgPath))
        local FingerImgPath = OpenData.FingerImgPath
        self.IconLoader:LoadIcon(FingerImgPath, self, self.SetTextureAsset, self.WidgetBP.Img_Finger)
      else
        self.IconLoader:LoadIcon(self.ParentSubModule.SubModuleConfig.Defualt_QTE_Gesture_Finger_Img, self, self.SetTextureAsset, self.WidgetBP.Img_Finger)
      end
      self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
      UE.USPUIFunctionLibrary.TriggerInvalidate_UIManager()
    else
      _SP.Logger.LogError("c_UMG_Common_QTE_Gesture:OnOpenScenarioWidget() - OpenData is nil")
    end
  end
end

function c_UMG_Common_QTE_Gesture:CloseScenarioWidget()
  _SP.Logger.Log("c_UMG_Common_QTE_Gesture:CloseScenarioWidget")
  self:UnRegisterReviewOpenStateChangedEvent()
  self:ClearResource()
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
  self.QTEYesNodeID = nil
  self.QTENoNodeID = nil
end

function c_UMG_Common_QTE_Gesture:IsScenarioTypeValid(ScenarioType)
  if ScenarioType == ScenarioTypeConfig.A or ScenarioType == ScenarioTypeConfig.B or ScenarioType == ScenarioTypeConfig.C then
    return true
  end
  return false
end

local function getProgressForUI(x, y, centerAngle, offset)
  local angle = math.deg(math.atan(-y, x))
  local magnitude = math.sqrt(x * x + y * y)
  local relative_angle = angle - centerAngle
  relative_angle = (relative_angle + 180) % 360 - 180
  if offset >= math.abs(relative_angle) then
    local rad = math.rad(relative_angle)
    local local_x = magnitude * math.cos(rad)
    local local_y = -magnitude * math.sin(rad)
    local threshold = math.cos(math.rad(offset))
    local progress = math.max(math.abs(local_x), math.abs(local_y)) / threshold
    return math.abs(math.min(progress, 1.0))
  else
    return 0
  end
end

local function mapToNormalized(deltaX, deltaY, RADIUS)
  local magnitude = math.sqrt(deltaX * deltaX + deltaY * deltaY)
  if RADIUS < magnitude then
    deltaX = deltaX * RADIUS / magnitude
    deltaY = deltaY * RADIUS / magnitude
    magnitude = RADIUS
  end
  local x = deltaX / RADIUS
  local y = deltaY / RADIUS
  return x, y, magnitude / RADIUS, deltaX, deltaY
end

function c_UMG_Common_QTE_Gesture:OnTouchStarted(DelegateID, TouchInfo, TouchPos)
  _SP.Logger.LogFormat("c_UMG_Common_QTE_Gesture:OnTouchStarted self.IsOpen %s", tostring(self.IsOpen))
  if not self.IsOpen then
    return UE.UWidgetBlueprintLibrary.Unhandled()
  end
  local Img_Circle04_Geometry = self.WidgetBP.Img_Circle04:GetTickSpaceGeometry()
  if not UE.USlateBlueprintLibrary.IsUnderLocation(Img_Circle04_Geometry, TouchPos) then
    return UE.UWidgetBlueprintLibrary.Unhandled()
  end
  self._CanDrag = true
  self.IsRollbackSlider = false
  self:PlayAnimation_Input()
  local Img_Circle02_Geometry = self.WidgetBP.Img_Circle02:GetTickSpaceGeometry()
  local LocalSize = UE.USlateBlueprintLibrary.GetLocalSize(Img_Circle02_Geometry)
  local Radius = LocalSize.X / 2
  local CenterLocal = UE.FVector2D(Radius, Radius)
  local CenterAbs = UE.USlateBlueprintLibrary.LocalToAbsolute(Img_Circle02_Geometry, CenterLocal)
  self._CenterAbsX = CenterAbs.X
  self._CenterAbsY = CenterAbs.Y
  self._Radius = Radius
  return UE.UWidgetBlueprintLibrary.CaptureMouse(UE.UWidgetBlueprintLibrary.Handled(), self)
end

function c_UMG_Common_QTE_Gesture:OnTouchMoved(DelegateID, TouchInfo, TouchPos)
  _SP.Logger.LogFormat("c_UMG_Common_QTE_Gesture:OnTouchMoved self.IsOpen %s", tostring(self.IsOpen))
  if not self.IsOpen then
    return UE.UWidgetBlueprintLibrary.Unhandled()
  end
  if not self._CanDrag then
    _SP.Logger.LogFormat("c_UMG_Common_QTE_Gesture:OnTouchMoved not self._CanDrag")
    return UE.UWidgetBlueprintLibrary.Unhandled()
  end
  local centerPosX = TouchInfo.CurrentStayPos.X
  local centerPosY = TouchInfo.CurrentStayPos.Y
  local deltaX = centerPosX - self._CenterAbsX
  local deltaY = self._CenterAbsY - centerPosY
  _SP.Logger.LogFormat("c_UMG_Common_QTE_Gesture:OnTouchMoved self._CenterAbsX %s self._CenterAbsX %s", tostring(self._CenterAbsX), tostring(self._CenterAbsY))
  _SP.Logger.LogFormat("c_UMG_Common_QTE_Gesture:OnTouchMoved centerPosX %s centerPosY %s", tostring(centerPosX), tostring(centerPosY))
  _SP.Logger.LogFormat("c_UMG_Common_QTE_Gesture:OnTouchMoved deltaX %s deltaY %s deltaY %s", tostring(deltaX), tostring(deltaY), tostring(self._Radius))
  local x, y, _, visualX, visualY = mapToNormalized(deltaX, deltaY, self._Radius)
  _SP.Logger.LogFormat("c_UMG_Common_QTE_Gesture:OnTouchMoved x %s y %s", tostring(x), tostring(y))
  local TargetInputValue = getProgressForUI(x, y, self.Angle, self.AngleOffset)
  if 0 ~= TargetInputValue then
    self.TargetSliderValue = TargetInputValue
    _SP.Logger.LogFormat("c_UMG_Common_QTE_Gesture:OnTouchMoved self.TargetSliderValue : %f,", self.TargetSliderValue)
  end
  return UE.UWidgetBlueprintLibrary.Handled()
end

function c_UMG_Common_QTE_Gesture:OnTouchEnded(DelegateID, TouchInfo, TouchPos)
  _SP.Logger.LogFormat("c_UMG_Common_QTE_Gesture:OnTouchEnded")
  self._CanDrag = false
  self:StopAnimation_Input()
  self.IsRollbackSlider = true
  self.TargetSliderValue = 0
  return UE.UWidgetBlueprintLibrary.ReleaseMouseCapture(UE.UWidgetBlueprintLibrary.Handled())
end

function c_UMG_Common_QTE_Gesture:OnTouchStarted_PC(DelegateID, TouchInfo, TouchPos)
  _SP.Logger.LogFormat("c_UMG_Common_QTE_Gesture:OnTouchStarted_PC self.IsOpen %s", tostring(self.IsOpen))
  if not self.IsOpen then
    return UE.UWidgetBlueprintLibrary.Unhandled()
  end
  self._CanDrag = true
  self.IsRollbackSlider = false
  self:PlayAnimation_Input()
  local Img_Circle02_Geometry = self.WidgetBP.Img_Circle02:GetTickSpaceGeometry()
  local LocalSize = UE.USlateBlueprintLibrary.GetLocalSize(Img_Circle02_Geometry)
  local Radius = LocalSize.X / 2
  self._Radius = Radius
  return UE.UWidgetBlueprintLibrary.CaptureMouse(UE.UWidgetBlueprintLibrary.Handled(), self)
end

function c_UMG_Common_QTE_Gesture:OnTouchMoved_PC(DelegateID, TouchInfo, TouchPos)
  _SP.Logger.LogFormat("c_UMG_Common_QTE_Gesture:OnTouchMoved_PC self.IsOpen %s", tostring(self.IsOpen))
  if not self.IsOpen then
    return UE.UWidgetBlueprintLibrary.Unhandled()
  end
  if not self._CanDrag then
    _SP.Logger.LogFormat("c_UMG_Common_QTE_Gesture:OnTouchMoved_PC not self._CanDrag")
    return UE.UWidgetBlueprintLibrary.Unhandled()
  end
  local deltaX = TouchInfo.CurrentStayPos.X - TouchInfo.TouchStartPos.X
  local deltaY = TouchInfo.TouchStartPos.Y - TouchInfo.CurrentStayPos.Y
  _SP.Logger.LogFormat("c_UMG_Common_QTE_Gesture:OnTouchMoved_PC TouchInfo.CurrentStayPos.X %s TouchInfo.CurrentStayPos.Y %s", tostring(TouchInfo.CurrentStayPos.X), tostring(TouchInfo.CurrentStayPos.Y))
  _SP.Logger.LogFormat("c_UMG_Common_QTE_Gesture:OnTouchMoved_PC TouchInfo.TouchStartPos.X %s TouchInfo.TouchStartPos.Y %s", tostring(TouchInfo.TouchStartPos.X), tostring(TouchInfo.TouchStartPos.Y))
  _SP.Logger.LogFormat("c_UMG_Common_QTE_Gesture:OnTouchMoved_PC deltaX %s deltaY %s deltaY %s", tostring(deltaX), tostring(deltaY), tostring(self._Radius))
  local x, y, _, visualX, visualY = mapToNormalized(deltaX, deltaY, self._Radius)
  _SP.Logger.LogFormat("c_UMG_Common_QTE_Gesture:OnTouchMoved_PC x %s y %s", tostring(x), tostring(y))
  local TargetInputValue = getProgressForUI(x, y, self.Angle, self.AngleOffset)
  if 0 ~= TargetInputValue then
    self.TargetSliderValue = TargetInputValue
    _SP.Logger.LogFormat("c_UMG_Common_QTE_Gesture:OnTouchMoved_PC self.TargetSliderValue : %f,", self.TargetSliderValue)
  end
  return UE.UWidgetBlueprintLibrary.Handled()
end

function c_UMG_Common_QTE_Gesture:OnTouchEnded_PC(DelegateID, TouchInfo, TouchPos)
  _SP.Logger.LogFormat("c_UMG_Common_QTE_Gesture:OnTouchEnded_PC")
  self._CanDrag = false
  self:StopAnimation_Input()
  self.IsRollbackSlider = true
  self.TargetSliderValue = 0
  return UE.UWidgetBlueprintLibrary.ReleaseMouseCapture(UE.UWidgetBlueprintLibrary.Handled())
end

function c_UMG_Common_QTE_Gesture:ProcessGamepad(InputVec)
  self.InputInvalidTime = self.ElapsedTime + 0.1
  local TargetInputValue = getProgressForUI(InputVec.X, InputVec.Y, self.Angle, self.AngleOffset)
  if 0 ~= TargetInputValue then
    self.TargetSliderValue = TargetInputValue
    self.IsRollbackSlider = false
  end
  self:PlayAnimation_Input()
end

function c_UMG_Common_QTE_Gesture:OnSkipCurScenario()
  _SP.Logger.Log("c_UMG_Common_QTE_Gesture:OnSkipCurScenario")
  if self.WidgetBP and self.WidgetBP:IsValid() and self.IsOpen then
    if self.CountDownHandle and self.ViewModel then
      self.ViewModel:PauseTimerByHandleID(self.CountDownHandle)
    end
    self.IsPaused = true
  end
end

function c_UMG_Common_QTE_Gesture:OnContinueCurScenario()
  _SP.Logger.Log("c_UMG_Common_QTE_Gesture:OnContinueCurScenario")
  if self.WidgetBP and self.WidgetBP:IsValid() and self.IsOpen then
    if self.CountDownHandle and self.ViewModel then
      self.ViewModel:ContinueTimerByHandleID(self.CountDownHandle)
    end
    self.IsPaused = false
  end
end

function c_UMG_Common_QTE_Gesture:OnQTESkip()
  _SP.Logger.Log("c_UMG_Common_QTE_Gesture:OnQTESkip")
  if self.WidgetBP and self.WidgetBP:IsValid() and self.IsOpen then
    self:_CompleteQTE(true)
  end
end

function c_UMG_Common_QTE_Gesture:InitQTEUIState()
  _SP.Logger.Log("c_UMG_Common_QTE_Gesture:InitQTEUIState")
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.IsAdsorbSlider = false
  self.IsRollbackSlider = false
  self.TargetSliderValue = 0
  self.WidgetBP.Slider_Gesture:SetValue(0)
  self:OnSliderValueChanged()
  self.InputInvalidTime = 0
  self.bReviewInterruptedDrag = nil
  self.WidgetBinding.UMG_InputPrompt_1_Visibility = UE.ESlateVisibility.Collapsed
end

function c_UMG_Common_QTE_Gesture:SetCountDownPercent(CurrentPercent)
  if self.WidgetBP and self.WidgetBP:IsValid() and self.IsOpen then
    local Img_Progress_Material = self.WidgetBP.Img_Progress:GetDynamicMaterial()
    if Img_Progress_Material then
      Img_Progress_Material:SetScalarParameterValue("Percent", CurrentPercent)
    end
    local Par_Handle_NiagaraComponent = self.WidgetBP.Par_Handle:GetNiagaraComponent()
    if Par_Handle_NiagaraComponent then
      Par_Handle_NiagaraComponent:SetFloatParameter("percentage", CurrentPercent)
    end
  end
  if CurrentPercent <= 0 and self.CountDownHandle ~= nil and self.IsOpen then
    self:_CompleteQTE(false)
  end
end

function c_UMG_Common_QTE_Gesture:SetPosition(InPositionParam)
  if InPositionParam and "" ~= InPositionParam then
    local PositionArr = _SP.SPUtil.split(InPositionParam, ",")
    if PositionArr and PositionArr[1] and PositionArr[2] then
      local PositionX = tonumber(PositionArr[1])
      local PositionY = tonumber(PositionArr[2])
      if nil == PositionX or nil == PositionY then
        _SP.Logger.LogWarn("c_UMG_Common_QTE_Gesture:SetPosition - ButtonPosition is invalid! ButtonPosition = " .. tostring(InPositionParam))
        return
      end
      local Widget_CP_Coordinates = self.WidgetBP.CP_Coordinates
      if Widget_CP_Coordinates then
        local CP_Coordinates_Slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(Widget_CP_Coordinates)
        if CP_Coordinates_Slot then
          local RawPositionX = PositionX
          local RawPositionY = PositionY
          self:PrepareScenarioUILayoutUpdate()
          CP_Coordinates_Slot:SetPosition(UE.FVector2D(PositionX, PositionY))
          if not self.ScenarioUILayout or self.bScenarioUILayout3DUI then
            self.WidgetBP:ForceLayoutPrepass()
          end
          PositionX, PositionY = self:CalcSafeRectPosition(Widget_CP_Coordinates, PositionX, PositionY, self:GetSafeRectLogTag())
          if PositionX ~= RawPositionX or PositionY ~= RawPositionY then
            CP_Coordinates_Slot:SetPosition(UE.FVector2D(PositionX, PositionY))
          end
        end
      end
    end
  end
end

function c_UMG_Common_QTE_Gesture:InitCountDown()
  _SP.Logger.Log("c_UMG_Common_QTE_Gesture:InitCountDown - Start")
  local DefaultTime = 10
  if self.OpenData and self.OpenData.CountDown and self.OpenData.CountDown ~= "" then
    DefaultTime = tonumber(self.OpenData.CountDown) or 10
  end
  self.TotalTime = DefaultTime - 0.2
  self.ElapsedTime = 0
  self.IsPaused = false
  if self.CountDownHandle and self.ViewModel then
    self.ViewModel:ClearTimer(self.CountDownHandle)
  end
  if self.ScenarioType ~= ScenarioTypeConfig.C then
    self.CountDownHandle = self.ViewModel:StartTimer_Callback(DefaultTime, self, self.TimeOutHandle, {})
  end
  if self.FastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastCoreTickHandle)
    self.FastCoreTickHandle = nil
  end
  self.FastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
end

function c_UMG_Common_QTE_Gesture:TimeOutHandle()
  _SP.Logger.Log("c_UMG_Common_QTE_Gesture:TimeOutHandle - Start")
  self:_CompleteQTE(false)
end

function c_UMG_Common_QTE_Gesture:OnCountDownTimeOut()
  _SP.Logger.Log("c_UMG_Common_QTE_Gesture:OnCountDownTimeOut")
  self.IsOpen = false
  self:CommonQTEEnd()
  self:ClearResource()
  self.IsAdsorbSlider = false
end

function c_UMG_Common_QTE_Gesture:ClearResource()
  if self.CountDownHandle and self.ViewModel then
    self.ViewModel:ClearTimer(self.CountDownHandle)
    self.CountDownHandle = nil
  end
  if self.FastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastCoreTickHandle)
    self.FastCoreTickHandle = nil
  end
  if self.AimSucceedTimerHandle then
    self.ViewModel:ClearTimer(self.AimSucceedTimerHandle)
    self.AimSucceedTimerHandle = nil
  end
  self.IsPaused = false
  self.ReviewPausedAnimationSet = nil
  self.bReviewInterruptedDrag = nil
  if self.NeedSendQTEEnd then
    _SP.Logger.Log("c_UMG_Common_QTE_Gesture:ClearResource self.IsOK " .. tostring(self.IsOK) .. " self.QTEYesNodeID " .. tostring(self.QTEYesNodeID) .. " self.QTENoNodeID " .. tostring(self.QTENoNodeID))
    self.ParentSubModule.SubSystems.ScenarioUISys:OnQTEEnd(self.IsOK and self.QTEYesNodeID or self.QTENoNodeID)
    self.NeedSendQTEEnd = false
  end
  self.IsOK = nil
end

function c_UMG_Common_QTE_Gesture:OnFastCoreTick(DeltaTime)
  if self.IsPaused then
    return
  end
  self.ElapsedTime = self.ElapsedTime + DeltaTime
  local CurrentPercent = math.max(0, 1 - self.ElapsedTime / self.TotalTime)
  if self.QTEShowCountDown then
    self:SetCountDownPercent(CurrentPercent)
  end
  local SliderValue = self.WidgetBP.Slider_Gesture:GetValue()
  if not self.IsRollbackSlider and 2 == self.DeviceType and self.ElapsedTime >= self.InputInvalidTime then
    self.IsRollbackSlider = true
    self.TargetSliderValue = 0
    self:StopAnimation_Input()
  end
  if self.IsAdsorbSlider then
    if SliderValue < 0.99 then
      local TargetSliderAdsorbValue = UE.UKismetMathLibrary.FInterpTo(SliderValue, 0.99, DeltaTime, 10)
      if TargetSliderAdsorbValue >= 0.99 then
        self.IsAdsorbSlider = false
      end
      self.WidgetBP.Slider_Gesture:SetValue(TargetSliderAdsorbValue)
      if self.IsOK == nil then
        self:_CompleteQTE(true)
      end
    end
  elseif self.IsOK == nil and self.IsRollbackSlider then
    if SliderValue <= 0.001 then
      self.IsRollbackSlider = false
    else
      local TargetSliderRollbackValue = UE.UKismetMathLibrary.FInterpTo(SliderValue, 0.001, DeltaTime, 10)
      self.WidgetBP.Slider_Gesture:SetValue(TargetSliderRollbackValue)
    end
  elseif self.TargetSliderValue > 0.001 then
    local TargetSliderValue = UE.UKismetMathLibrary.FInterpTo(SliderValue, self.TargetSliderValue, DeltaTime, 10)
    self.WidgetBP.Slider_Gesture:SetValue(TargetSliderValue)
    if TargetSliderValue >= 1 * self.SliderInputForce then
      self.IsAdsorbSlider = true
    end
  end
end

function c_UMG_Common_QTE_Gesture:CommonQTEEnd()
  self:CallQTEEnd()
  self.ParentSubModule.SubSystems.ScenarioSys.DynamicUIManager:CloseDynamicWidget(self.ControllerID)
  if self.WidgetBP and self.WidgetBP:IsValid() then
    _SP.Logger.Log("c_UMG_Common_QTE_Gesture:CommonQTEEnd")
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Common_QTE_Gesture:CallQTEEnd()
  _SP.Logger.Log("c_UMG_Common_QTE_Gesture:CallQTEEnd")
  if self.ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.A or self.ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.B then
    self.ParentSubModule.SubSystems.ScenarioUISys:OnQTEEnd(self.IsOK and self.QTEYesNodeID or self.QTENoNodeID)
    _SP.Logger.Log("c_UMG_Common_QTE_Gesture:CallQTEEnd self.IsOK " .. tostring(self.IsOK) .. " self.QTEYesNodeID " .. tostring(self.QTEYesNodeID) .. " self.QTENoNodeID " .. tostring(self.QTENoNodeID))
    self.NeedSendQTEEnd = false
  elseif self.ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.C then
    if self.OpenData and self.OpenData.Player and type(self.OpenData.Player) == "table" and self.OpenData.Player.OnPlayerChoose and type(self.OpenData.Player.OnPlayerChoose) == "function" and self.OpenData.Player.GetOptionNodeInfos and "function" == type(self.OpenData.Player.GetOptionNodeInfos) then
      local SearchNodeID
      SearchNodeID = self.IsOK and self.QTEYesNodeID or self.QTENoNodeID
      _SP.Logger.Log("c_UMG_Common_QTE_Gesture:CallQTEEnd SearchNodeID " .. tostring(SearchNodeID))
      _SP.Logger.Log("c_UMG_Common_QTE_Gesture:CallQTEEnd self.OpenData.Player.CurrentNode " .. tostring(self.OpenData.Player.CurrentNode))
      local OptionNodeIDs, OptionNodeTextIDs = self.OpenData.Player:GetOptionNodeInfos(self.OpenData.Player.CurrentNode)
      if OptionNodeIDs and #OptionNodeIDs > 0 then
        local OpentionIDIndex = _SP.FindValueKeyInTbl(OptionNodeIDs, SearchNodeID)
        _SP.Logger.Log("c_UMG_Common_QTE_Gesture:CallQTEEnd OpentionIDIndex " .. tostring(OpentionIDIndex))
        if not OpentionIDIndex then
          _SP.Logger.Log("c_UMG_Common_QTE_Gesture:CallQTEEnd SearchNodeID is valid! SearchNodeID " .. tostring(SearchNodeID))
          self.OpenData.Player:OnPlayerChoose(1)
        else
          self.OpenData.Player:OnPlayerChoose(OpentionIDIndex)
        end
      else
        self.OpenData.Player:OnPlayerChoose(1)
        _SP.Logger.Log("c_UMG_Common_QTE_Gesture:CallQTEEnd self.OpenData.Player.CurrentNode is Valid! self.OpenData.Player.CurrentNode " .. tostring(self.OpenData.Player.CurrentNode))
      end
    else
      _SP.Logger.Log("c_UMG_Common_QTE_Gesture:CallQTEEnd self.OpenData.Player is Valid!")
    end
  else
    _SP.Logger.LogError("c_UMG_Common_QTE_Gesture:CallQTEEnd - ScenarioType is invalid! self.ScenarioType = " .. tostring(self.ScenarioType))
    self.ParentSubModule.SubSystems.ScenarioUISys:OnQTEEnd(self.IsOK and self.QTEYesNodeID or self.QTENoNodeID)
    self.NeedSendQTEEnd = false
    return
  end
end

function c_UMG_Common_QTE_Gesture:OnInputDeviceChanged(DeviceType)
  self:RequestScenarioUILayout()
  self.DeviceType = DeviceType
  self:RestoreInputPromptPosition()
  self.IsRollbackSlider = true
  self.TargetSliderValue = 0
  if 1 == DeviceType then
    self.WidgetBinding.UMG_InputPrompt_Visibility = UE.ESlateVisibility.HitTestInvisible
    local PromptText = _SP.MultiLanguageManager:GetLanguageTransData(1000001111)
    self:SetWidgetLuaBindingValue("UMG_InputPrompt_WBPText", PromptText)
    self:SetWidgetLuaBindingValue("UMG_InputPrompt_1_WBPText", PromptText)
  elseif 2 == DeviceType then
    self.WidgetBinding.UMG_InputPrompt_Visibility = UE.ESlateVisibility.HitTestInvisible
    local PromptText = _SP.MultiLanguageManager:GetLanguageTransData(1000001011)
    self:SetWidgetLuaBindingValue("UMG_InputPrompt_WBPText", PromptText)
    self:SetWidgetLuaBindingValue("UMG_InputPrompt_1_WBPText", PromptText)
  elseif 3 == DeviceType then
    self.WidgetBinding.UMG_InputPrompt_Visibility = UE.ESlateVisibility.Collapsed
  end
  self:StopAnimation_Input()
end

function c_UMG_Common_QTE_Gesture:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis or UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Look then
    return false
  end
  if not self.WidgetBP:IsVisible() or self.IsPaused then
    return false
  end
  if not self.IsOpen or self.IsOK ~= nil then
    return false
  end
  if 2 == self.DeviceType and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move then
    self:ProcessGamepad(UIInputEvent.AxisValue, bIsTrigger)
    return true
  end
  return false
end

local function Progess2Coordinates(x, in_min, in_max, out_min, out_max)
  return (x - in_min) / (in_max - in_min) * (out_max - out_min) + out_min
end

function c_UMG_Common_QTE_Gesture:OnSliderValueChanged()
  local SliderValue = self.WidgetBP.Slider_Gesture:GetValue()
  local RealPosX = Progess2Coordinates(SliderValue, 0, 1, self.SliderStartPosX, self.SliderEndPosY)
  local slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.CP_SliderLight)
  if slot then
    slot:SetPosition(UE.FVector2D(RealPosX, 0))
  end
end

function c_UMG_Common_QTE_Gesture:_CompleteQTE(IsOK)
  _SP.Logger.Log("c_UMG_Common_QTE_Gesture:_CompleteQTE - IsOK " .. tostring(IsOK))
  self.IsOK = IsOK
  if self.IsOK then
    if not self:TryPlayAnimation_Succeed() then
      self:OnCountDownTimeOut()
    else
    end
  else
    self:OnCountDownTimeOut()
  end
end

function c_UMG_Common_QTE_Gesture:GetCurrentScenarioType()
  local ScenarioSys = self.ParentSubModule.SubSystems.ScenarioSys
  if not ScenarioSys then
    _SP.Logger.Log("c_UMG_Common_QTE_Gesture:GetCurrentScenarioType - ScenarioSys is nil")
    return nil
  end
  if not ScenarioSys.OnlyPlayingPlayer then
    _SP.Logger.Log("c_UMG_Common_QTE_Gesture:GetCurrentScenarioType - OnlyPlayingPlayer is nil")
    return nil
  end
  self.ScenarioInstanceID = ScenarioSys.OnlyPlayingPlayer.ScenarioInstanceID
  if not self.ScenarioInstanceID then
    _SP.Logger.LogError("c_UMG_Common_QTE_Gesture:GetCurrentScenarioType - ScenarioInstanceID is nil")
    return nil
  end
  local NowScenarioType = ScenarioSys:GetScenarioType(self.ScenarioInstanceID)
  if not NowScenarioType or -1 == NowScenarioType then
    _SP.Logger.LogError("c_UMG_Common_QTE_Gesture:GetCurrentScenarioType - ScenarioType is invalid! ScenarioInstanceID = " .. tostring(self.ScenarioInstanceID))
    return nil
  end
  _SP.Logger.Log("c_UMG_Common_QTE_Gesture:GetCurrentScenarioType - NowScenarioType is " .. tostring(NowScenarioType))
  return NowScenarioType
end

function c_UMG_Common_QTE_Gesture:PlayAnimation_Input()
  _SP.Logger.Log("c_UMG_Common_QTE_Gesture:PlayAnimation_Input")
  if 1 == self.DeviceType or 2 == self.DeviceType then
    self.WidgetBinding.UMG_InputPrompt_1_Visibility = UE.ESlateVisibility.HitTestInvisible
  end
  self:StopAnimation("Common_Loop")
  local bIsPlaying = UE.USPUIFunctionLibrary.IsAnimatinPlaying(self.WidgetBP, "Anim_Import_In")
  if false == bIsPlaying then
    self:PlayAnimation("Anim_Import_In")
  end
end

function c_UMG_Common_QTE_Gesture:StopAnimation_Input()
  _SP.Logger.Log("c_UMG_Common_QTE_Gesture:StopAnimation_Input self.IsAdsorbSlider %s ", tostring(self.IsAdsorbSlider))
  if self.IsPaused then
    self.bReviewInterruptedDrag = true
    return
  end
  self.WidgetBinding.UMG_InputPrompt_1_Visibility = UE.ESlateVisibility.Collapsed
  if not self.IsAdsorbSlider then
    self:StopAnimation("Anim_Import_In")
    self:PlayAnimation("Common_Loop", 0, 0)
  end
end

function c_UMG_Common_QTE_Gesture:TryPlayAnimation_Succeed()
  _SP.Logger.Log("c_UMG_Common_QTE_Gesture:TryPlayAnimation_Succeed")
  if self.WidgetBP.Anim_Succeed then
    local AnimEndTime = self.WidgetBP.Anim_Succeed:GetEndTime()
    if self.AimSucceedTimerHandle then
      self.ViewModel:ClearTimer(self.AimSucceedTimerHandle)
      self.AimSucceedTimerHandle = nil
    end
    self.AimSucceedTimerHandle = self.ViewModel:StartTimer_Callback(AnimEndTime, self, self.AnimSucceedPlayEnd, {})
    self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Succeed)
    return true
  else
    _SP.Logger.LogWarn("c_UMG_Common_QTE_Gesture:PlayAnimation_Succeed Anim_Succeed not in WidgetBP")
    return false
  end
end

function c_UMG_Common_QTE_Gesture:AnimSucceedPlayEnd()
  _SP.Logger.Log("c_UMG_Common_QTE_Gesture:AnimSucceedPlayEnd")
  self:OnCountDownTimeOut()
end

function c_UMG_Common_QTE_Gesture:RegisterReviewOpenStateChangedEvent()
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

function c_UMG_Common_QTE_Gesture:UnRegisterReviewOpenStateChangedEvent()
  if not self.Handle_OnReviewOpenStateChangedEvent then
    return
  end
  local ScenarioUISys = self.ParentSubModule.SubSystems.ScenarioUISys
  if ScenarioUISys then
    ScenarioUISys:UnRegisterOnReviewOpenStateChangedEvent(self.Handle_OnReviewOpenStateChangedEvent)
  end
  self.Handle_OnReviewOpenStateChangedEvent = nil
end

function c_UMG_Common_QTE_Gesture:OnReviewOpenStateChanged()
  local ScenarioUISys = self.ParentSubModule.SubSystems.ScenarioUISys
  if not ScenarioUISys then
    return
  end
  _SP.Logger.LogFormat("c_UMG_Common_QTE_Gesture:OnReviewOpenStateChanged - bIsReviewOpened = %s", tostring(ScenarioUISys.bIsReviewOpened))
  if ScenarioUISys.bIsReviewOpened == true then
    self:PauseCountDownTimer()
  else
    self:ResumeCountDownTimer()
  end
end

local ReviewPauseAnimationList = {
  "Common_Loop",
  "Anim_Import_In"
}

function c_UMG_Common_QTE_Gesture:InterruptSliderInput()
  if not self._CanDrag then
    return
  end
  self._CanDrag = false
  self.bReviewInterruptedDrag = true
end

function c_UMG_Common_QTE_Gesture:SetReviewAnimationPaused(bPaused)
  if not self.WidgetBP or not self.WidgetBP:IsValid() then
    return
  end
  self.ReviewPausedAnimationSet = self.ReviewPausedAnimationSet or {}
  local AnimationHandleMap = self.CurrentPlayAnimationHandleIDMap and self.CurrentPlayAnimationHandleIDMap[self.WidgetBP]
  for _, AnimationName in ipairs(ReviewPauseAnimationList) do
    local bHasHandle = nil ~= AnimationHandleMap and nil ~= AnimationHandleMap[AnimationName]
    if bPaused then
      if bHasHandle and self.ReviewPausedAnimationSet[AnimationName] ~= true and self:PauseAnimationEvent(AnimationName) then
        self.ReviewPausedAnimationSet[AnimationName] = true
      end
    elseif self.ReviewPausedAnimationSet[AnimationName] == true then
      self.ReviewPausedAnimationSet[AnimationName] = nil
      if bHasHandle then
        self:ResumeAnimationEvent(AnimationName)
      end
    end
  end
end

function c_UMG_Common_QTE_Gesture:PauseCountDownTimer()
  if self.CountDownHandle and self.ViewModel then
    self.ViewModel:PauseTimerByHandleID(self.CountDownHandle)
  end
  self.IsPaused = true
  self:InterruptSliderInput()
  self:SetReviewAnimationPaused(true)
end

function c_UMG_Common_QTE_Gesture:ResumeCountDownTimer()
  if self.CountDownHandle and self.ViewModel then
    self.ViewModel:ContinueTimerByHandleID(self.CountDownHandle)
  end
  self.IsPaused = false
  self:SetReviewAnimationPaused(false)
  if self.bReviewInterruptedDrag then
    self.bReviewInterruptedDrag = nil
    self:StopAnimation_Input()
    UE.USPUIFunctionLibrary.StopUserWidgetAnimation(self.WidgetBP, "Anim_Import_In")
    self.IsRollbackSlider = true
    self.TargetSliderValue = 0
    self.InputInvalidTime = 0
  end
end

function c_UMG_Common_QTE_Gesture:GetScenarioUILayoutDefinition()
  if not self.WidgetBP or not self.WidgetBP.CP_Coordinates then
    return nil
  end
  local Widgets = {
    self.WidgetBP.CP_Coordinates
  }
  local MeasureWidgets = {
    self.WidgetBP.CP_Coordinates
  }
  if self.WidgetBP.CanvasPanel_Direction then
    MeasureWidgets = {
      self.WidgetBP.CanvasPanel_Direction
    }
  end
  return {
    Role = "Content",
    Widgets = Widgets,
    MeasureWidgets = MeasureWidgets
  }
end

return c_UMG_Common_QTE_Gesture
