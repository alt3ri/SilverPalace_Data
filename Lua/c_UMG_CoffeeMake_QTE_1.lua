local c_UMG_CoffeeMake_QTE_1 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CoffeeMake_QTE_1:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ProgressBar_QTE_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Tip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Result_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_QTE_Text_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_QTE_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_QTE_ImageBg_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Switcher_Quality_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Overlay_Result_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Switcher_Quality_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_QTE_Img_Remimd_Loop_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_QTE_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_QTE_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.StepUISystem = self:GetSubModuleSystem("StepUI")
  self.bIsHold = false
  self.TouchAndHoldTime = 0
  self.MaxHeight = self.WidgetBP.SizeBox_0.HeightOverride
  self.CursorCanvasPanelSlot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.Bar_QTE)
  self.TargetCanvasPanelSlot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.Bar_Target)
  self.GrindTotalTime = math.floor(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_CoffeeConfig, "GrindTotalTime") or 3000) / 1000
  self.GrindExactTime = math.floor(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_CoffeeConfig, "GrindExactTime")) / 1000
  self.GrindGreatZone = math.floor(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_CoffeeConfig, "GrindGreatZone")) / 1000
  self.GrindGoodZone = math.floor(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_CoffeeConfig, "GrindGoodZone")) / 1000
  self.GameStatusEnum = {
    Paused = 1,
    Playing = 2,
    Finished = 3
  }
  self.GameStatus = self.GameStatusEnum.Paused
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_CoffeeMake_QTE_1:OnUnInitialize()
  self:_SetTickEnable(false)
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function c_UMG_CoffeeMake_QTE_1:OnShow()
  self:_SetStaticContent()
  self.StepUISystem.IconLoader:LoadIcon(self.StepUISystem.SubModuleConfig.Btn_QTE_1_IconPath, self, self._OnLoadBtnBgIcon)
  self:_PlayInAnim()
  self.GameBeginTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.GameBeginTimer:Bind(self, self.OnStartGame)
  self.GameBeginTimer:Start(false, 0.25)
  self:_SetTickEnable(true)
  self:_UpdateGameStatus(self.GameStatusEnum.Paused, "OnShow")
  self:SetWidgetLuaBindingValue("ProgressBar_QTE_Percent", 0)
  self.CursorCanvasPanelSlot:SetPosition(UE.FVector2D(0, 0))
  self.ProgressMaterial = self.WidgetBP.Img_Progress_Glow:GetDynamicMaterial()
  self.ProgressMaterial:SetScalarParameterValue("Percent", 0)
  self:SetWidgetLuaBindingValue("Btn_QTE_Img_Remimd_Loop_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_CoffeeMake_QTE_1:_PlayInAnim()
  self:PlayAnimation("QTE_In")
  self.WidgetBP.Btn_QTE:PlayAnimation(self.WidgetBP.Btn_QTE.Common_In)
end

function c_UMG_CoffeeMake_QTE_1:OnHidden()
end

function c_UMG_CoffeeMake_QTE_1:OnStartGame()
  self.TouchAndHoldTime = 0
  self.GameBeginTimer = nil
  self:_UpdateGameStatus(self.GameStatusEnum.Playing, "OnStartGame")
end

function c_UMG_CoffeeMake_QTE_1:OnCoreTick(DeltaTime)
  if self.GameBeginTimer then
    self.GameBeginTimer:TickEvent(DeltaTime)
  end
  if self.GameStatus ~= self.GameStatusEnum.Playing then
    return
  end
  if self.bIsHold then
    self.TouchAndHoldTime = self.TouchAndHoldTime + DeltaTime * 2
    if self.TouchAndHoldTime >= self.GrindTotalTime then
      self.TouchAndHoldTime = self.GrindTotalTime
      self:_UpdateGameStatus(self.GameStatusEnum.Finished, "HoldTimeReached")
      self:CalculateResult()
      self:PlayResultAnimation()
    end
  elseif self.TouchAndHoldTime > 0 then
    self:_UpdateGameStatus(self.GameStatusEnum.Finished, "HoldReleased")
    self:CalculateResult()
    self:PlayResultAnimation()
  end
  local Percent = self.TouchAndHoldTime / self.GrindTotalTime
  self:SetWidgetLuaBindingValue("ProgressBar_QTE_Percent", Percent)
  self.CursorCanvasPanelSlot:SetPosition(UE.FVector2D(0, -self.MaxHeight * Percent))
  self.ProgressMaterial:SetScalarParameterValue("Percent", Percent)
end

function c_UMG_CoffeeMake_QTE_1:CalculateResult()
  if self.TouchAndHoldTime > self.GrindTotalTime then
    self.TouchAndHoldTime = self.GrindTotalTime
  end
  _SP.Logger.LogFormat("c_UMG_CoffeeMake_QTE_1:CalculateResult TouchAndHoldTime=%s", self.TouchAndHoldTime)
  local PerfectStart = self.GrindExactTime - self.GrindGreatZone
  local PerfectEnd = self.GrindExactTime + self.GrindGreatZone
  local GreatStart = self.GrindExactTime - self.GrindGoodZone
  local GreatEnd = self.GrindExactTime + self.GrindGoodZone
  local GoodStart = 0
  local GoodEnd = self.GrindTotalTime
  self.Result = 0
  self:SetWidgetLuaBindingValue("Overlay_Result_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Switcher_Quality_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  if PerfectStart <= self.TouchAndHoldTime and PerfectEnd >= self.TouchAndHoldTime then
    self.Result = 3
    self:SetWidgetLuaBindingLocalizedText("Text_Result_Text", 1890210160)
    self:SetWidgetLuaBindingValue("Switcher_Quality_ActiveWidgetIndex", 0)
    _SP.Logger.LogFormat("c_UMG_CoffeeMake_QTE_1:CalculateResult Zone=Perfect perfectStart=%s perfectEnd=%s", PerfectStart, PerfectEnd)
  elseif GreatStart <= self.TouchAndHoldTime and GreatEnd > self.TouchAndHoldTime then
    self.Result = 2
    self:SetWidgetLuaBindingLocalizedText("Text_Result_Text", 1890210161)
    self:SetWidgetLuaBindingValue("Switcher_Quality_ActiveWidgetIndex", 1)
    _SP.Logger.LogFormat("c_UMG_CoffeeMake_QTE_1:CalculateResult Zone=Great greatStart=%s greatEnd=%s", GreatStart, GreatEnd)
  else
    self.Result = 1
    self:SetWidgetLuaBindingLocalizedText("Text_Result_Text", 1890210162)
    self:SetWidgetLuaBindingValue("Switcher_Quality_ActiveWidgetIndex", 2)
    _SP.Logger.LogFormat("c_UMG_CoffeeMake_QTE_1:CalculateResult Zone=Good goodStart=%s goodEnd=%s", GoodStart, GoodEnd)
  end
  self:_NotifyResultToMain()
end

function c_UMG_CoffeeMake_QTE_1:PlayResultAnimation()
  local Index = 4 - self.Result
  self:PlayAnimation(string.format("Result_%d", Index))
end

function c_UMG_CoffeeMake_QTE_1:Result_1_OnAnimationEnd()
  self:PlayAnimation_ReceiveEndByTimer("QTE_Out", 0, 1, 0, 1, false, "FinishGame", self.Result)
end

function c_UMG_CoffeeMake_QTE_1:Result_2_OnAnimationEnd()
  self:PlayAnimation_ReceiveEndByTimer("QTE_Out", 0, 1, 0, 1, false, "FinishGame", self.Result)
end

function c_UMG_CoffeeMake_QTE_1:Result_3_OnAnimationEnd()
  self:PlayAnimation_ReceiveEndByTimer("QTE_Out", 0, 1, 0, 1, false, "FinishGame", self.Result)
end

function c_UMG_CoffeeMake_QTE_1:FinishGame(Result)
  _SP.Logger.LogFormat("c_UMG_CoffeeMake_QTE_1:FinishGame Result=%q", Result)
  local Delegate = self.StepUISystem:GetStepDelegate()
  if Delegate then
    Delegate:ExecuteIfBind(Result)
  end
end

function c_UMG_CoffeeMake_QTE_1:_NotifyResultToMain()
  local MainCtrl = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CoffeeMake_Main")
  if MainCtrl and MainCtrl.PlayAnimThenLateRefreshProList then
    MainCtrl:PlayAnimThenLateRefreshProList(self.StepUISystem.StepType)
  end
end

function c_UMG_CoffeeMake_QTE_1:_SetStaticContent()
  self:SetWidgetLuaBindingValue("Btn_QTE_Text_Title_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingLocalizedText("Btn_QTE_Text_Title_Text", 1890210148)
  self:SetWidgetLuaBindingLocalizedText("Text_Tip_Text", 1890210142)
  self:SetWidgetLuaBindingLocalizedText("CountDown_Text_Countdown_Text", 1890210148)
  self:SetWidgetLuaBindingValue("Overlay_Result_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Switcher_Quality_Visibility", UE.ESlateVisibility.Collapsed)
  self.TargetCanvasPanelSlot:SetPosition(UE.FVector2D(0, -self.MaxHeight * self.GrindExactTime / self.GrindTotalTime))
end

function c_UMG_CoffeeMake_QTE_1:_SetTickEnable(bEnable)
  if bEnable and not self.TickHandle then
    _SP.Logger.Log("c_UMG_CoffeeMake_QTE_1:_SetTickEnable Register LuaCoreTick")
    self.TickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnCoreTick)
  elseif not bEnable and self.TickHandle then
    _SP.Logger.Log("c_UMG_CoffeeMake_QTE_1:_SetTickEnable UnRegister LuaCoreTick")
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.TickHandle)
    self.TickHandle = nil
  end
end

function c_UMG_CoffeeMake_QTE_1:BindEvent_Btn_QTE_Btn_Click_OnPressed()
  self:SetWidgetLuaBindingValue("Btn_QTE_Img_Remimd_Loop_Visibility", UE.ESlateVisibility.Collapsed)
  self.bIsHold = true
end

function c_UMG_CoffeeMake_QTE_1:BindEvent_Btn_QTE_Btn_Click_OnReleased()
  self.bIsHold = false
end

function c_UMG_CoffeeMake_QTE_1:_OnLoadBtnBgIcon(Texture)
  self:SetWidgetLuaBindingValue("Btn_QTE_ImageBg_SetBrushFromTexture", Texture)
end

function c_UMG_CoffeeMake_QTE_1:_UpdateGameStatus(StatusEnum, Reason)
  _SP.Logger.LogFormat("c_UMG_CoffeeMake_QTE_1:_UpdateGameStatus StatusEnum=%d Reason=%s", StatusEnum, Reason)
  self.GameStatus = StatusEnum
end

function c_UMG_CoffeeMake_QTE_1:SetGamePaused(bPaused)
  _SP.Logger.LogFormat("c_UMG_CoffeeMake_QTE_1:SetGamePaused bPaused=%s", tostring(bPaused))
  if bPaused then
    self:_UpdateGameStatus(self.GameStatusEnum.Paused, "SetGamePaused")
  elseif self.GameStatus == self.GameStatusEnum.Paused then
    self:_UpdateGameStatus(self.GameStatusEnum.Playing, "SetGamePaused_Resume")
  end
end

function c_UMG_CoffeeMake_QTE_1:SetStepWidgetShow(bShow)
  _SP.Logger.LogFormat("c_UMG_CoffeeMake_QTE_1:SetStepWidgetShow bShow=%s", tostring(bShow))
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

function c_UMG_CoffeeMake_QTE_1:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Space then
    if bIsTrigger then
      if not self.bIsHold then
        self.WidgetBP.Btn_QTE:PlayAnimation(self.WidgetBP.Btn_QTE.Press)
      end
      self:BindEvent_Btn_QTE_Btn_Click_OnPressed()
    else
      if self.bIsHold then
        self.WidgetBP.Btn_QTE:PlayAnimationReverse(self.WidgetBP.Btn_QTE.Press)
      end
      self:BindEvent_Btn_QTE_Btn_Click_OnReleased()
    end
    return true
  end
  return false
end

function c_UMG_CoffeeMake_QTE_1:OnInputDeviceChanged(DeviceType)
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

return c_UMG_CoffeeMake_QTE_1
