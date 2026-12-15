local c_UMG_CoffeeMake_QTE_3 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CoffeeMake_QTE_3:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_QTE_ImageBg_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Btn_QTE_Text_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_QTE_Img_Remimd_Loop_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_QTE_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_QTE_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.StepUISystem = self:GetSubModuleSystem("StepUI")
  self.GameStatusEnum = {
    Paused = 1,
    Playing = 2,
    Finished = 3
  }
  self.GameStatus = self.GameStatusEnum.Paused
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self.BtnClickToleranceHandle = _SP.UIUtil.BindButtonClickWithTolerance(self.WidgetBP.Btn_QTE.Btn_Click, self, self.BindEvent_Btn_QTE_Btn_Click_OnClicked)
end

function c_UMG_CoffeeMake_QTE_3:OnUnInitialize()
  self:_SetTickEnable(false)
  if self.BtnClickToleranceHandle then
    _SP.UIUtil.UnbindButtonClickWithTolerance(self.BtnClickToleranceHandle)
    self.BtnClickToleranceHandle = nil
  end
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function c_UMG_CoffeeMake_QTE_3:OnShow()
  self:_SetStaticContent()
  self.StepUISystem.IconLoader:LoadIcon(self.StepUISystem.SubModuleConfig.Btn_QTE_3_IconPath, self, self._OnLoadBtnBgIcon)
  self:InitFoam()
  self:_PlayInAnim()
  self:SetWidgetLuaBindingValue("Btn_QTE_Img_Remimd_Loop_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:_SelectRandomZone()
  self.CursorOscillationCenter = self.PerfectZoneCenter
  self.CursorPositionY = 0
  self:_UpdateCursorPosition()
  self:_UpdateProgressBarSize()
  self:_UpdateTargetZonePosition()
  self.GameBeginTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.GameBeginTimer:Bind(self, self.OnStartGame)
  self.GameBeginTimer:Start(false, 0.25)
  self:_SetTickEnable(true)
  self:_UpdateGameStatus(self.GameStatusEnum.Paused, "OnShow")
end

function c_UMG_CoffeeMake_QTE_3:InitFoam()
  local FoamData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MilkSteaming, self.StepUISystem.Params.FoamID)
  if not FoamData then
    _SP.Logger.LogCfgError("C_MilkSteaming", self.StepUISystem.Params.FoamID, nil, "c_UMG_CoffeeMake_QTE_3:InitFoam FoamData is nil, FoamID=%q", self.StepUISystem.Params.FoamID)
    return
  end
  local Div = 100
  self.OscillationFrequency = (FoamData.OscillationFrequency or 250) / Div * 0.2
  self.ZoneChangeInterval = (FoamData.ZoneChangeInterval or 300) / Div
  self.PerfectZoneWidth = (FoamData.PerfectZoneWidth or 10) / Div
  self.GoodZoneWidth = (FoamData.GoodZoneWidth or 20) / Div
  self.PerfectProgressGain = (FoamData.PerfectProgressGain or 15) / Div
  self.GoodProgressGain = (FoamData.GoodProgressGain or 9) / Div
  self.MaxHeight = self.WidgetBP.SizeBox_0.HeightOverride
  self.MinHeight = 0
  self.ZoneEdgeMarginRatio = 0.04
  self.CursorPositionY = 0
  self.LastClickTime = -999
  self.ClickCD = 0.15
  self.Score = 0
  self.ElapsedTime = 0
  self.CursorMaxAmplitude = self.GoodZoneWidth * self.MaxHeight + 50
  self.CursorAmplitudeHardCap = self.CursorMaxAmplitude * 2.5
  self.CursorAmplitude = self.CursorMaxAmplitude
  self.CursorPhase = math.random() * math.pi * 2
  self.CursorDampingRatio = 0.8
  self.CursorAngularVelocity = self.OscillationFrequency * math.pi * 2
  self.PerfectZoneCenter = 0
  self.CursorOscillationCenter = 0
  self.TargetZoneCanvasPanelSlot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.Target)
  self.TargetPerfectCanvasPanelSlot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.Image_Target_1)
  self.TargetGoodCanvasPanelSlot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.Image_Target_2)
  self.CursorCanvasPanelSlot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.QTE_Arrow_Rotate)
  self.ProgressCanvasPanelSlot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.Img_Progress)
  self.ProgressMaterial = self.WidgetBP.Img_Progress:GetDynamicMaterial()
  self.ProgressMaterial:SetScalarParameterValue("Percent", 0)
  self.DisplayScore = 0
  self.ScoreInterpFrom = 0
  self.ScoreInterpTo = 0
  self.ScoreInterpElapsed = 0
  self.ScoreInterpDuration = 0.12
  self.bScoreInterping = false
end

function c_UMG_CoffeeMake_QTE_3:_SelectRandomZone()
  local GoodPixelWidth = self.GoodZoneWidth * self.MaxHeight
  local GoodHalfPixel = GoodPixelWidth / 2
  local EdgeMargin = self.MaxHeight * self.ZoneEdgeMarginRatio
  local Min = EdgeMargin + GoodHalfPixel
  local Max = self.MaxHeight - EdgeMargin - GoodHalfPixel
  self.PerfectZoneCenter = -(math.random() * (Max - Min) + Min)
  self.PerfectZoneHalfWidth = self.PerfectZoneWidth * self.MaxHeight / 2
  self.GoodZoneHalfWidth = GoodHalfPixel
  _SP.Logger.LogFormat("c_UMG_CoffeeMake_QTE_3:_SelectRandomZone PerfectCenter=%.2f PerfectHalf=%.2f GoodHalf=%.2f MaxHight=%.2f", self.PerfectZoneCenter, self.PerfectZoneHalfWidth, self.GoodZoneHalfWidth, self.MaxHeight)
end

function c_UMG_CoffeeMake_QTE_3:_PlayInAnim()
  self:PlayAnimation("QTE_In")
  self.WidgetBP.Btn_QTE:PlayAnimation(self.WidgetBP.Btn_QTE.Common_In)
end

function c_UMG_CoffeeMake_QTE_3:OnHidden()
  self:_SetTickEnable(false)
  self.ZoneChangeTimer = nil
  self.GameBeginTimer = nil
end

function c_UMG_CoffeeMake_QTE_3:OnStartGame()
  self.ZoneChangeTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.ZoneChangeTimer:Bind(self, self.OnZoneChange)
  self.ZoneChangeTimer:Start(true, self.ZoneChangeInterval)
  self:_UpdateGameStatus(self.GameStatusEnum.Playing, "OnStartGame")
end

function c_UMG_CoffeeMake_QTE_3:OnZoneChange()
  self:_SelectRandomZone()
  self:_RebaseCursorOscillation()
  self:_UpdateTargetZonePosition()
end

function c_UMG_CoffeeMake_QTE_3:OnCoreTick(DeltaTime)
  if self.GameBeginTimer then
    self.GameBeginTimer:TickEvent(DeltaTime)
  end
  self:_TickScoreInterp(DeltaTime)
  if self.GameStatus ~= self.GameStatusEnum.Playing then
    return
  end
  if self.ZoneChangeTimer then
    self.ZoneChangeTimer:TickEvent(DeltaTime)
  end
  self.ElapsedTime = self.ElapsedTime + DeltaTime
  self:_UpdateCursorAndZone(DeltaTime)
end

function c_UMG_CoffeeMake_QTE_3:_RebaseCursorOscillation()
  local CurPos = self.CursorPositionY
  local NewCenter = self.PerfectZoneCenter
  self.CursorOscillationCenter = NewCenter
  local Offset = CurPos - NewCenter
  local AbsOffset = math.abs(Offset)
  self.CursorAmplitude = math.max(self.CursorAmplitude, AbsOffset)
  self.CursorAmplitude = math.min(self.CursorAmplitude, self.CursorAmplitudeHardCap)
  self.CursorAmplitude = math.min(self.CursorAmplitude, self:_GetMaxAllowedAmplitude())
  if self.CursorAmplitude > 1.0E-4 then
    local SinVal = Offset / self.CursorAmplitude
    SinVal = math.max(-1, math.min(1, SinVal))
    local Phase = math.asin(SinVal)
    if Offset > 0 then
      Phase = math.pi - Phase
    end
    self.CursorPhase = Phase
  else
    self.CursorPhase = 0
  end
end

function c_UMG_CoffeeMake_QTE_3:_UpdateCursorAndZone(DeltaTime)
  self.CursorPhase = self.CursorPhase + self.CursorAngularVelocity * DeltaTime
  self.CursorAmplitude = self.CursorAmplitude * (1 - DeltaTime * self.CursorDampingRatio)
  self.CursorAmplitude = math.min(self.CursorAmplitude, self.CursorAmplitudeHardCap)
  self.CursorAmplitude = math.min(self.CursorAmplitude, self:_GetMaxAllowedAmplitude())
  local Displacement = math.sin(self.CursorPhase) * self.CursorAmplitude
  local NewPos = self.CursorOscillationCenter + Displacement
  self.CursorPositionY = math.max(-self.MaxHeight, math.min(0, NewPos))
  self:_UpdateCursorPosition()
end

function c_UMG_CoffeeMake_QTE_3:_GetMaxAllowedAmplitude()
  local C = self.CursorOscillationCenter
  local DistTop = -C
  local DistBottom = self.MaxHeight + C
  local Allowed = math.min(DistTop, DistBottom)
  if Allowed < 0 then
    Allowed = 0
  end
  return Allowed
end

function c_UMG_CoffeeMake_QTE_3:_UpdateTargetZonePosition()
  self.TargetZoneCanvasPanelSlot:SetPosition(UE.FVector2D(0, self.PerfectZoneCenter))
end

function c_UMG_CoffeeMake_QTE_3:_UpdateCursorPosition()
  self.CursorCanvasPanelSlot:SetPosition(UE.FVector2D(0, self.CursorPositionY))
end

function c_UMG_CoffeeMake_QTE_3:_UpdateProgressBarSize()
  self.TargetPerfectCanvasPanelSlot:SetSize(UE.FVector2D(self.TargetPerfectCanvasPanelSlot:GetSize().X, self.PerfectZoneHalfWidth * 2))
  self.TargetGoodCanvasPanelSlot:SetSize(UE.FVector2D(self.TargetGoodCanvasPanelSlot:GetSize().X, self.GoodZoneHalfWidth * 2))
end

function c_UMG_CoffeeMake_QTE_3:_ScoreCurrentZone()
  local Center = self.PerfectZoneCenter
  local PerfectMin = math.max(-self.MaxHeight, Center - self.PerfectZoneHalfWidth)
  local PerfectMax = math.min(0, Center + self.PerfectZoneHalfWidth)
  local GoodMin = math.max(-self.MaxHeight, Center - self.GoodZoneHalfWidth)
  local GoodMax = math.min(0, Center + self.GoodZoneHalfWidth)
  local Y = self.CursorPositionY
  if PerfectMin <= Y and PerfectMax >= Y then
    self.Score = self.Score + self.PerfectProgressGain
    self:PlayAnimation("Hit_Success")
  elseif GoodMin <= Y and GoodMax >= Y then
    self.Score = self.Score + self.GoodProgressGain
    self:PlayAnimation("Hit_Success")
  else
    self:PlayAnimation("Hit_Fail")
  end
  self.Score = math.min(1, self.Score)
  self:_StartScoreInterp(self.Score)
  if self.Score >= 1 then
    self:_UpdateGameStatus(self.GameStatusEnum.Finished, "ScoreReach")
    self:_FinishGameAndShowResult()
    return
  end
  self.CursorAmplitude = self.CursorAmplitude + self.CursorMaxAmplitude * (math.random() * 0.5 + 0.5)
  self.CursorAmplitude = math.min(self.CursorAmplitude, self.CursorAmplitudeHardCap)
  self.CursorAmplitude = math.min(self.CursorAmplitude, self:_GetMaxAllowedAmplitude())
  _SP.Logger.LogFormat("c_UMG_CoffeeMake_QTE_3:_ScoreCurrentZone Score=%.2f Amplitude=%.2f", self.Score, self.CursorAmplitude)
end

function c_UMG_CoffeeMake_QTE_3:_StartScoreInterp(Target)
  self.ScoreInterpFrom = self.DisplayScore
  self.ScoreInterpTo = Target
  self.ScoreInterpElapsed = 0
  self.bScoreInterping = true
end

function c_UMG_CoffeeMake_QTE_3:_TickScoreInterp(DeltaTime)
  if not self.bScoreInterping then
    return
  end
  self.ScoreInterpElapsed = self.ScoreInterpElapsed + DeltaTime
  local t = self.ScoreInterpElapsed / self.ScoreInterpDuration
  if t >= 1 then
    t = 1
    self.bScoreInterping = false
  end
  local Alpha = 1 - (1 - t) * (1 - t)
  self.DisplayScore = self.ScoreInterpFrom + (self.ScoreInterpTo - self.ScoreInterpFrom) * Alpha
  self.ProgressMaterial:SetScalarParameterValue("Percent", self.DisplayScore)
end

function c_UMG_CoffeeMake_QTE_3:_FinishGameAndShowResult()
  _SP.Logger.LogFormat("c_UMG_CoffeeMake_QTE_3:_FinishGameAndShowResult Score=%.4f", self.Score)
  self.DisplayScore = self.Score
  self.bScoreInterping = false
  self.ProgressMaterial:SetScalarParameterValue("Percent", self.Score)
  self:_UpdateGameStatus(self.GameStatusEnum.Finished, "FinishGame")
  self:PlayResultAnimation()
  self:_NotifyResultToMain()
end

function c_UMG_CoffeeMake_QTE_3:PlayResultAnimation()
  self:PlayAnimation("Result")
end

function c_UMG_CoffeeMake_QTE_3:Result_OnAnimationEnd()
  self:PlayAnimation_ReceiveEndByTimer("QTE_Out", 0, 1, 0, 1, false, "FinishGame")
end

function c_UMG_CoffeeMake_QTE_3:FinishGame()
  _SP.Logger.LogFormat("c_UMG_CoffeeMake_QTE_3:FinishGame Result=%.4f", self.Score)
  local Delegate = self.StepUISystem:GetStepDelegate()
  if Delegate then
    Delegate:ExecuteIfBind(self.Score)
  end
end

function c_UMG_CoffeeMake_QTE_3:_NotifyResultToMain()
  local MainCtrl = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CoffeeMake_Main")
  if MainCtrl and MainCtrl.PlayAnimThenLateRefreshProList then
    MainCtrl:PlayAnimThenLateRefreshProList(self.StepUISystem.StepType, true)
  end
end

function c_UMG_CoffeeMake_QTE_3:_SetStaticContent()
  self:SetWidgetLuaBindingValue("Btn_QTE_Text_Title_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingLocalizedText("CountDown_Text_Countdown_Text", 1890210147)
end

function c_UMG_CoffeeMake_QTE_3:_SetTickEnable(bEnable)
  if bEnable and not self.TickHandle then
    _SP.Logger.Log("c_UMG_CoffeeMake_QTE_3:_SetTickEnable Register LuaCoreTick")
    self.TickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnCoreTick)
  elseif not bEnable and self.TickHandle then
    _SP.Logger.Log("c_UMG_CoffeeMake_QTE_3:_SetTickEnable UnRegister LuaCoreTick")
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.TickHandle)
    self.TickHandle = nil
  end
end

function c_UMG_CoffeeMake_QTE_3:BindEvent_Btn_QTE_Btn_Click_OnClicked()
  self:SetWidgetLuaBindingValue("Btn_QTE_Img_Remimd_Loop_Visibility", UE.ESlateVisibility.Collapsed)
  if self.GameStatus ~= self.GameStatusEnum.Playing then
    return
  end
  if self.ElapsedTime - self.LastClickTime < self.ClickCD then
    _SP.Logger.Log("c_UMG_CoffeeMake_QTE_3:BindEvent_Btn_QTE_Btn_Click_OnClicked ClickCD, reject")
    return
  end
  self.LastClickTime = self.ElapsedTime
  self:_ScoreCurrentZone()
end

function c_UMG_CoffeeMake_QTE_3:_OnLoadBtnBgIcon(Texture)
  self:SetWidgetLuaBindingValue("Btn_QTE_ImageBg_SetBrushFromTexture", Texture)
end

function c_UMG_CoffeeMake_QTE_3:_UpdateGameStatus(StatusEnum, Reason)
  _SP.Logger.LogFormat("c_UMG_CoffeeMake_QTE_3:_UpdateGameStatus StatusEnum=%d Reason=%s", StatusEnum, Reason)
  self.GameStatus = StatusEnum
end

function c_UMG_CoffeeMake_QTE_3:SetGamePaused(bPaused)
  _SP.Logger.LogFormat("c_UMG_CoffeeMake_QTE_3:SetGamePaused bPaused=%s", tostring(bPaused))
  if bPaused then
    self:_UpdateGameStatus(self.GameStatusEnum.Paused, "SetGamePaused")
  elseif self.GameStatus == self.GameStatusEnum.Paused then
    self:_UpdateGameStatus(self.GameStatusEnum.Playing, "SetGamePaused_Resume")
  end
end

function c_UMG_CoffeeMake_QTE_3:SetStepWidgetShow(bShow)
  _SP.Logger.LogFormat("c_UMG_CoffeeMake_QTE_3:SetStepWidgetShow bShow=%s", tostring(bShow))
  if bShow then
    if self.bIsNotShow then
      self:PlayAnimation("QTE_In")
      self.WidgetBP.Btn_QTE:PlayAnimation(self.WidgetBP.Btn_QTE.Common_In)
      self.bIsNotShow = nil
    end
  else
    if not self.bIsNotShow then
      self:PlayAnimation("QTE_Out")
      self.WidgetBP.Btn_QTE:PlayAnimation(self.WidgetBP.Btn_QTE.Common_Out)
    end
    self.bIsNotShow = true
  end
end

function c_UMG_CoffeeMake_QTE_3:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Space then
    if bIsTrigger then
      if not self.bIsHold then
        self.WidgetBP.Btn_QTE:PlayAnimation(self.WidgetBP.Btn_QTE.Press)
        self.bIsHold = true
      end
    else
      if self.bIsHold then
        self.WidgetBP.Btn_QTE:PlayAnimationReverse(self.WidgetBP.Btn_QTE.Press)
        self.bIsHold = false
      end
      self:BindEvent_Btn_QTE_Btn_Click_OnClicked()
    end
    return true
  end
  return false
end

function c_UMG_CoffeeMake_QTE_3:OnInputDeviceChanged(DeviceType)
  if DeviceType == UE.EHardwareDevicePrimaryType.KeyboardAndMouse then
    self:SetWidgetLuaBindingValue("Btn_QTE_InputPrompt_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Btn_QTE_InputPrompt_Txt_Key_Text", "<img id=\"SpaceBar\"/>")
  elseif DeviceType == UE.EHardwareDevicePrimaryType.Gamepad then
    self:SetWidgetLuaBindingValue("Btn_QTE_InputPrompt_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Btn_QTE_InputPrompt_Txt_Key_Text", "<img id=\"Gamepad_FaceButton_Bottom\"/>")
  else
    self:SetWidgetLuaBindingValue("Btn_QTE_InputPrompt_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

return c_UMG_CoffeeMake_QTE_3
