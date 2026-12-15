local c_UMG_CoffeeMake_QTE_2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CoffeeMake_QTE_2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    QTE_Arrow_Rotate_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_QTE_ImageBg_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Btn_QTE_Text_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Cup_Small_Txt_Cup_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Cup_Middle_Txt_Cup_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Cup_Big_Txt_Cup_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_QTE_Img_Remimd_Loop_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_QTE_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_QTE_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.ArrowAngleRange = 40
  self.ArrorBeginAngle = -20
  self.GrindSpeed = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_CoffeeConfig, "GrindSpeed")) or 1
  self.GrindMaxTime = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_CoffeeConfig, "GrindMaxTime")) or 5000
  self.StepUISystem = self:GetSubModuleSystem("StepUI")
  self.CoffeeNum = 0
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

function c_UMG_CoffeeMake_QTE_2:OnUnInitialize()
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

function c_UMG_CoffeeMake_QTE_2:OnShow()
  self:_SetStaticContent()
  self.StepUISystem.IconLoader:LoadIcon(self.StepUISystem.SubModuleConfig.Btn_QTE_2_IconPath, self, self._OnLoadBtnBgIcon)
  self:SetWidgetLuaBindingValue("QTE_Arrow_Rotate_SetRenderTransformAngle", -self.ArrorBeginAngle)
  self:_PlayInAnim()
  self.GameBeginTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.GameBeginTimer:Bind(self, self.OnStartGame)
  self.GameBeginTimer:Start(false, 0.25)
  self:_SetTickEnable(true)
  self:_UpdateGameStatus(self.GameStatusEnum.Paused, "OnShow")
  self:SetWidgetLuaBindingValue("Btn_QTE_Img_Remimd_Loop_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_CoffeeMake_QTE_2:_PlayInAnim()
  self:PlayAnimation("QTE_In")
  self.WidgetBP.Btn_QTE:PlayAnimation(self.WidgetBP.Btn_QTE.Common_In)
end

function c_UMG_CoffeeMake_QTE_2:OnHidden()
end

function c_UMG_CoffeeMake_QTE_2:OnStartGame()
  self.ArrowTime = 0
  self.CoffeeNum = 0
  self.GameBeginTimer = nil
  self:_UpdateGameStatus(self.GameStatusEnum.Playing, "OnStartGame")
end

function c_UMG_CoffeeMake_QTE_2:OnCoreTick(DeltaTime)
  if self.GameBeginTimer then
    self.GameBeginTimer:TickEvent(DeltaTime)
  end
  if self.GameStatus ~= self.GameStatusEnum.Playing then
    return
  end
  self.ArrowTime = self.ArrowTime + DeltaTime
  local MaxTimeSeconds = self.GrindMaxTime / 1000
  if MaxTimeSeconds <= self.ArrowTime then
    self:_SetTickEnable(false)
    self:PlayResultAnimation()
    self:_UpdateGameStatus(self.GameStatusEnum.Finished, "MaxTimeReached")
    return
  end
  local CycleTime = 2 / self.GrindSpeed
  local CurrentPos = math.fmod(self.ArrowTime, CycleTime)
  if CurrentPos < CycleTime / 2 then
    local Progress = CurrentPos / (CycleTime / 2)
    self.ArrowCurrentAngle = self.ArrorBeginAngle + Progress * self.ArrowAngleRange
  else
    local Progress = (CurrentPos - CycleTime / 2) / (CycleTime / 2)
    self.ArrowCurrentAngle = self.ArrorBeginAngle + self.ArrowAngleRange - Progress * self.ArrowAngleRange
  end
  self.CoffeeNum = (self.ArrowCurrentAngle - self.ArrorBeginAngle) / self.ArrowAngleRange * 100
  self:SetWidgetLuaBindingValue("QTE_Arrow_Rotate_SetRenderTransformAngle", -self.ArrowCurrentAngle)
end

function c_UMG_CoffeeMake_QTE_2:PlayResultAnimation()
  _SP.Logger.LogFormat("c_UMG_CoffeeMake_QTE_2:PlayResultAnimation CoffeeNum=%s", self.CoffeeNum)
  if self.CoffeeNum >= 0 and self.CoffeeNum < 33 then
    self:PlayAnimation("Result_1")
  elseif self.CoffeeNum >= 33 and self.CoffeeNum < 66 then
    self:PlayAnimation("Result_2")
  elseif self.CoffeeNum >= 66 and self.CoffeeNum <= 100 then
    self:PlayAnimation("Result_3")
  else
    _SP.Logger.LogWarn("c_UMG_CoffeeMake_QTE_2, CoffeeNum Invalid")
    self.CoffeeNum = 100
    self:PlayAnimation("Result_3")
  end
  self:_NotifyResultToMain()
end

function c_UMG_CoffeeMake_QTE_2:Result_1_OnAnimationEnd()
  self:PlayAnimation_ReceiveEndByTimer("QTE_Out", 0, 1, 0, 1, false, "FinishGame")
end

function c_UMG_CoffeeMake_QTE_2:Result_2_OnAnimationEnd()
  self:PlayAnimation_ReceiveEndByTimer("QTE_Out", 0, 1, 0, 1, false, "FinishGame")
end

function c_UMG_CoffeeMake_QTE_2:Result_3_OnAnimationEnd()
  self:PlayAnimation_ReceiveEndByTimer("QTE_Out", 0, 1, 0, 1, false, "FinishGame")
end

function c_UMG_CoffeeMake_QTE_2:FinishGame()
  _SP.Logger.LogFormat("c_UMG_CoffeeMake_QTE_2:FinishGame CoffeeNum=%s", self.CoffeeNum)
  local Delegate = self.StepUISystem:GetStepDelegate()
  if Delegate then
    Delegate:ExecuteIfBind(self.CoffeeNum)
  end
end

function c_UMG_CoffeeMake_QTE_2:_NotifyResultToMain()
  local MainCtrl = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CoffeeMake_Main")
  if MainCtrl and MainCtrl.PlayAnimThenLateRefreshProList then
    MainCtrl:PlayAnimThenLateRefreshProList(self.StepUISystem.StepType)
  end
end

function c_UMG_CoffeeMake_QTE_2:_SetStaticContent()
  self:SetWidgetLuaBindingValue("Btn_QTE_Text_Title_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingLocalizedText("UMG_Cup_Big_Txt_Cup_Text", 1890210146)
  self:SetWidgetLuaBindingLocalizedText("UMG_Cup_Middle_Txt_Cup_Text", 1890210145)
  self:SetWidgetLuaBindingLocalizedText("UMG_Cup_Small_Txt_Cup_Text", 1890210144)
end

function c_UMG_CoffeeMake_QTE_2:_SetTickEnable(bEnable)
  if bEnable and not self.TickHandle then
    _SP.Logger.Log("c_UMG_CoffeeMake_QTE_2:_SetTickEnable Register LuaCoreTick")
    self.TickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnCoreTick)
  elseif not bEnable and self.TickHandle then
    _SP.Logger.Log("c_UMG_CoffeeMake_QTE_2:_SetTickEnable UnRegister LuaCoreTick")
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.TickHandle)
    self.TickHandle = nil
  end
end

function c_UMG_CoffeeMake_QTE_2:BindEvent_Btn_QTE_Btn_Click_OnClicked()
  _SP.Logger.Log("c_UMG_CoffeeMake_QTE_2:BindEvent_Btn_QTE_Btn_Click_OnClicked")
  if self.GameStatus ~= self.GameStatusEnum.Playing then
    return
  end
  self:SetWidgetLuaBindingValue("Btn_QTE_Img_Remimd_Loop_Visibility", UE.ESlateVisibility.Collapsed)
  self:_SetTickEnable(false)
  self:PlayResultAnimation()
  self:_UpdateGameStatus(self.GameStatusEnum.Finished, "BindEvent_Btn_QTE_Btn_Click_OnClicked")
end

function c_UMG_CoffeeMake_QTE_2:_OnLoadBtnBgIcon(Texture)
  self:SetWidgetLuaBindingValue("Btn_QTE_ImageBg_SetBrushFromTexture", Texture)
end

function c_UMG_CoffeeMake_QTE_2:_UpdateGameStatus(StatusEnum, Reason)
  _SP.Logger.LogFormat("c_UMG_CoffeeMake_QTE_2:_UpdateGameStatus StatusEnum=%d Reason=%s", StatusEnum, Reason)
  self.GameStatus = StatusEnum
end

function c_UMG_CoffeeMake_QTE_2:SetGamePaused(bPaused)
  _SP.Logger.LogFormat("c_UMG_CoffeeMake_QTE_2:SetGamePaused bPaused=%s", tostring(bPaused))
  if bPaused then
    self:_UpdateGameStatus(self.GameStatusEnum.Paused, "SetGamePaused")
  elseif self.GameStatus == self.GameStatusEnum.Paused then
    self:_UpdateGameStatus(self.GameStatusEnum.Playing, "SetGamePaused_Resume")
  end
end

function c_UMG_CoffeeMake_QTE_2:SetStepWidgetShow(bShow)
  _SP.Logger.LogFormat("c_UMG_CoffeeMake_QTE_2:SetStepWidgetShow bShow=%s", tostring(bShow))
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

function c_UMG_CoffeeMake_QTE_2:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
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

function c_UMG_CoffeeMake_QTE_2:OnInputDeviceChanged(DeviceType)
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

return c_UMG_CoffeeMake_QTE_2
