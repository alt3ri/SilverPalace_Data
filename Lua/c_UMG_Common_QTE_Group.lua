local c_UMG_Common_QTE_Group = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_QTE_Group:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    QTE_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_Gamepad_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Prompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_InputProgress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_Pane_BreakFree_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Border_Appear_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Border_FeedbackResults_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_FeedbackResults_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Overlay_CD_Circle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Precision_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_Gamepad_Img_BreakFree_Rotation_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_Gamepad_Overlay_IndicatorRotation_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_Panel_QTE_Slide_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_TouchEventPanel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_Gamepad_Img_Normal_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_Img_Pressed_Glow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_Img_Pressed_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_Img_Pressed_Single_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_Img_Normal_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_Gamepad_Img_Pressed_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_Img_Pressed_Glow_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QTE_Img_Pressed_Glow_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    QTE_QTE_Slide_Img_Ripple_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_Panel_QTE_Slide_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  local InputBindingInfo = {LogicKey = "LK_None"}
  _SP.UIManager:RegisterUIInputBinding(self.ControllerID, InputBindingInfo)
  self.InputSystem = self:GetOtherSubModule("InputSystem")
  if not self.InputSystem then
    _SP.Logger.LogError("c_UMG_Common_QTE_Group:OnInitialize self.InputSystem is nil!")
    return
  end
  self.BattleDynamicUISystem = self.ParentSubModule.SubSystems.DynamicUILoader
  if not self.BattleDynamicUISystem then
    _SP.Logger.LogError("c_UMG_Common_QTE_Group:OnInitialize self.BattleDynamicUISystem is nil!")
    return
  end
  self.QTEClickTime = os.clock() * 1000
  self.QTEInterval = 180
  self.UMG_ClickFeedbackList = {
    self.WidgetBP.UMG_ClickFeedback,
    self.WidgetBP.UMG_ClickFeedback_1,
    self.WidgetBP.UMG_ClickFeedback_2
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.InputLogicKeyData = {}
  self.InputLogicKeyIsTrigger = nil
end

function c_UMG_Common_QTE_Group:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self.UMG_ClickFeedbackList = nil
  self.InputLogicKeyData = nil
  self.InputLogicKeyIsTrigger = nil
end

function c_UMG_Common_QTE_Group:OnShow()
  self._QTEFinished = false
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self.QTEEndHandle = self.BattleDynamicUISystem:RegisterOnQTEEndDelegate(self, self.OnQTESuccessOrFailed)
  self.QTEUpdateHandle = self.BattleDynamicUISystem:RegisterOnQTEUpdateDelegate(self, self.OnQTEUpdate)
  self.DeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  for _, Widget in ipairs(self.UMG_ClickFeedbackList) do
    Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self:InitQTEUI(self.DeviceType)
  if self.QTEData and self.QTEData.bShowProgressUI then
    _SP.AudioUtil.PlayAudioAt2DSync(250644)
  end
  if self.FastTickHandle == nil then
    self.FastTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastTick)
  end
end

function c_UMG_Common_QTE_Group:OnHidden()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  if self.QTEEndHandle then
    self.BattleDynamicUISystem:UnRegisterOnQTEEndDelegate(self.QTEEndHandle)
  end
  if self.QTEUpdateHandle then
    self.BattleDynamicUISystem:UnRegisterOnQTEUpdateDelegate(self.QTEUpdateHandle)
    self.QTEUpdateHandle = nil
  end
  self.WidgetBinding.Border_Appear_Visibility = UE.ESlateVisibility.Hidden
  self:StopUserWidgetAnimation(self.WidgetBP.QTE, "QTE_Pressed_Loop")
  self:StopUserWidgetAnimation(self.WidgetBP.QTE, "Qte_BreakFree_Loop")
  if nil ~= self.FastTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastTickHandle)
    self.FastTickHandle = nil
  end
  self.InputLogicKeyData = {}
  self.QTEData = nil
end

function c_UMG_Common_QTE_Group:OnInputDeviceChanged(deviceType)
  self.DeviceType = deviceType
  self:InitQTEUI(self.DeviceType)
end

function c_UMG_Common_QTE_Group:BindEvent_Btn_ClickArea_OnClicked()
  if 3 == self.DeviceType then
    if self.QTEType == _SP.DataManager.DataEnumTypeConfig.QTEType.Click or self.QTEType == _SP.DataManager.DataEnumTypeConfig.QTEType.RepeatClick then
      self.InputSystem:SimulateLogicKeyInput(_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_F, 1.0, 1.0, true)
    end
    table.insert(self.InputLogicKeyData, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_F)
    self.InputLogicKeyIsTrigger = true
  end
end

function c_UMG_Common_QTE_Group:InitializeFromSystem(InDynamicID, SlotIndex, QTEType, PCSlotIcon, GamePadSlotIcon)
  self.DynamicID = InDynamicID
  self.SlotIndex = SlotIndex
  self.QTEType = QTEType
  self.PCSlotIcon = PCSlotIcon
  self.GamePadSlotIcon = GamePadSlotIcon
end

function c_UMG_Common_QTE_Group:InitQTEUI(deviceType)
  _SP.Logger.LogFormat("c_UMG_Common_QTE_Group:InitQTE deviceType %s", tostring(deviceType))
  if not self.BattleDynamicUISystem then
    _SP.Logger.LogError("c_UMG_Common_QTE_Group:InitQTE BattleDynamicUISystem is nil.")
    return
  end
  if not self.DynamicID then
    _SP.Logger.LogError("c_UMG_Common_QTE_Group:InitQTE DynamicID is nil.")
    return
  end
  local QTEData, bExist = self.BattleDynamicUISystem:GetQTEData(self.DynamicID)
  if not bExist then
    _SP.Logger.LogError("c_UMG_Common_QTE_Group:InitQTE QTEData is nil.")
    return
  end
  self.QTEData = QTEData
  if not _SP.SPUtil.TableContains(_SP.DataManager.DataEnumTypeConfig.QTEType, self.QTEType) then
    _SP.Logger.LogError("c_UMG_Common_QTE_Group:InitQTE self.QTETyp invalid! self.QTEType %s", self.QTEType)
    return
  end
  if 1 == deviceType then
    self.WidgetBinding.QTE_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.QTE_Gamepad_Visibility = UE.ESlateVisibility.Collapsed
  elseif 2 == deviceType then
    self.WidgetBinding.QTE_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.QTE_Gamepad_Visibility = UE.ESlateVisibility.Collapsed
  elseif 3 == deviceType then
    self.WidgetBinding.QTE_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.QTE_Gamepad_Visibility = UE.ESlateVisibility.Collapsed
  end
  self.WidgetBinding.Border_Appear_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.Img_Prompt_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.UMG_InputPrompt_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Border_FeedbackResults_Visibility = UE.ESlateVisibility.Collapsed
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
  self:SetWidgetLuaBindingValue("QTE_Img_Pressed_Glow_ColorAndOpacity", _SP.UIUtil.HexToFLinearColor("#FFFFFFFF"))
  self.WidgetBinding.QTE_Img_Pressed_Glow_RenderOpacity = 1
  self.WidgetBP.QTE.Img_Normal:SetRenderOpacity(1)
  self.WidgetBP.QTE.Img_Pressed_Single:SetRenderOpacity(1)
  self.WidgetBP.QTE.Img_Pressed:SetRenderOpacity(1)
  self.WidgetBinding.QTE_Gamepad_Img_Normal_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.QTE_Gamepad_Img_Pressed_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBP.QTE_Gamepad.Img_Normal:SetRenderOpacity(1)
  self.WidgetBP.QTE_Gamepad.Img_Pressed:SetRenderOpacity(1)
  if self.QTEType == _SP.DataManager.DataEnumTypeConfig.QTEType.None then
    _SP.Logger.LogError("c_UMG_Common_QTE_Group:InitQTE self.QTETyp is None! self.QTEType %s", self.QTEType)
    return
  elseif self.QTEType == _SP.DataManager.DataEnumTypeConfig.QTEType.Click then
    if 1 == deviceType then
      if self.PCSlotIcon and "None" ~= self.PCSlotIcon then
        self.WidgetBinding.UMG_InputPrompt_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
        self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_WBPText", tonumber(self.PCSlotIcon))
      end
    elseif 2 == deviceType then
      if self.GamePadSlotIcon and "None" ~= self.GamePadSlotIcon then
        self.WidgetBinding.UMG_InputPrompt_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
        self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_WBPText", tonumber(self.GamePadSlotIcon))
      end
    elseif 3 == deviceType then
      self.WidgetBinding.Btn_ClickArea_Visibility = UE.ESlateVisibility.Visible
    end
    local args = {
      WidgetBP = self.WidgetBP.QTE,
      AnimationName = "QTE_Pressed_Loop",
      AnimationParams = {NumLoopsToPlay = 0}
    }
    self:PlayUserWidgetAnimation(args)
  elseif self.QTEType == _SP.DataManager.DataEnumTypeConfig.QTEType.WASD then
    if 1 == deviceType then
      self.WidgetBinding.Img_Prompt_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self.WidgetBinding.QTE_Pane_BreakFree_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      local args = {
        WidgetBP = self.WidgetBP.QTE,
        AnimationName = "Qte_BreakFree_Loop",
        AnimationParams = {NumLoopsToPlay = 0}
      }
      self:PlayUserWidgetAnimation(args)
      args = {
        WidgetBP = self.WidgetBP.QTE,
        AnimationName = "QTE_Pressed_Loop",
        AnimationParams = {NumLoopsToPlay = 0}
      }
      self:PlayUserWidgetAnimation(args)
    elseif 2 == deviceType then
      self.WidgetBinding.QTE_Gamepad_Img_BreakFree_Rotation_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      if self.GamePadSlotIcon and "None" ~= self.GamePadSlotIcon then
        self.WidgetBinding.UMG_InputPrompt_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
        self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_WBPText", tonumber(self.GamePadSlotIcon))
      end
    elseif 3 == deviceType then
    end
  elseif self.QTEType == _SP.DataManager.DataEnumTypeConfig.QTEType.RepeatClick then
    if 1 == deviceType then
      self.WidgetBinding.QTE_Pane_BreakFree_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self.WidgetBinding.QTE_Img_Pressed_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      if self.PCSlotIcon and "None" ~= self.PCSlotIcon then
        self.WidgetBinding.UMG_InputPrompt_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
        self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_WBPText", tonumber(self.PCSlotIcon))
      end
    elseif 2 == deviceType then
      self.WidgetBinding.QTE_Pane_BreakFree_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self.WidgetBinding.QTE_Img_Pressed_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      if self.GamePadSlotIcon and "None" ~= self.GamePadSlotIcon then
        self.WidgetBinding.UMG_InputPrompt_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
        self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_WBPText", tonumber(self.GamePadSlotIcon))
      end
    elseif 3 == deviceType then
      self.WidgetBinding.QTE_Pane_BreakFree_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self.WidgetBinding.QTE_Img_Pressed_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self.WidgetBinding.Btn_ClickArea_Visibility = UE.ESlateVisibility.Visible
    end
    local args = {
      WidgetBP = self.WidgetBP.QTE,
      AnimationName = "Qte_BreakFree_Loop",
      AnimationParams = {NumLoopsToPlay = 0}
    }
    self:PlayUserWidgetAnimation(args)
    args = {
      WidgetBP = self.WidgetBP.QTE,
      AnimationName = "QTE_Pressed_Loop",
      AnimationParams = {NumLoopsToPlay = 0}
    }
    self:PlayUserWidgetAnimation(args)
  elseif self.QTEType == _SP.DataManager.DataEnumTypeConfig.QTEType.Hold then
  elseif self.QTEType == _SP.DataManager.DataEnumTypeConfig.QTEType.DirectionSlide then
  end
  if QTEData.bShowProgressUI then
    self.WidgetBinding.Panel_InputProgress_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  else
    self.WidgetBinding.Panel_InputProgress_Visibility = UE.ESlateVisibility.Collapsed
  end
  if QTEData.bShowTimeLimitUI then
    self.WidgetBinding.Overlay_CD_Circle_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  else
    self.WidgetBinding.Overlay_CD_Circle_Visibility = UE.ESlateVisibility.Collapsed
  end
  local UMG_Common_QTEMain = self.ViewModel:GetWidgetLuaObject("UMG_Common_QTEMain")
  if UMG_Common_QTEMain and QTEData.bShowTimeLimitUI then
    UMG_Common_QTEMain:StartTimeLimit()
  end
end

function c_UMG_Common_QTE_Group:SetTextureAsset(Texture, WidgetBp)
  if not Texture then
    return
  end
  WidgetBp:SetBrushFromTexture(Texture)
end

function c_UMG_Common_QTE_Group:OnQTERightOrWrong(bRight, bIsTrigger)
  _SP.Logger.LogFormat("c_UMG_Common_QTE_Group:OnQTERightOrWrong bRight %s bIsTrigger %s", tostring(bRight), tostring(bIsTrigger))
  if bIsTrigger and bRight then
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
    _SP.Logger.LogFormat("c_UMG_Common_QTE_Group:OnQTERightOrWrong \230\178\161\230\156\137\231\169\186\233\151\178\231\154\132\229\138\168\230\149\136")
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

function c_UMG_Common_QTE_Group:OnQTESuccessOrFailed(bSuccess)
  self._QTEFinished = true
  self.WidgetBinding.Btn_ClickArea_Visibility = UE.ESlateVisibility.Collapsed
  bSuccess = 1 == bSuccess
  _SP.Logger.LogWithGFrameNumber("c_UMG_Common_QTE_Group: OnQTESuccessOrFailed bSuccess  %s", tostring(bSuccess))
  self:StopAnimation("Qte_Success")
  self:StopAnimation("Qte_Fail")
  self.WidgetBinding.Border_FeedbackResults_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  if bSuccess then
    self.WidgetBinding.Panel_FeedbackResults_ActiveWidgetIndex = 0
    self:PlayAnimation_ReceiveEndByTimer("Qte_Success")
  else
    self.WidgetBinding.Panel_FeedbackResults_ActiveWidgetIndex = 1
    self:PlayAnimation_ReceiveEndByTimer("Qte_Fail")
  end
  if self.QTEType == _SP.DataManager.DataEnumTypeConfig.QTEType.None then
    _SP.Logger.LogError("c_UMG_Common_QTE_Group: self.QTETyp is None! self.QTEType %s", self.QTEType)
    return
  elseif self.QTEType == _SP.DataManager.DataEnumTypeConfig.QTEType.Click then
    local args = {
      WidgetBP = self.WidgetBP.QTE,
      AnimationName = "QTE_Pressed_Single_Out"
    }
    self:PlayUserWidgetAnimation(args)
  elseif self.QTEType == _SP.DataManager.DataEnumTypeConfig.QTEType.WASD then
    if 1 == self.DeviceType then
    elseif 2 == self.DeviceType then
    elseif 3 == self.DeviceType then
    end
  elseif self.QTEType == _SP.DataManager.DataEnumTypeConfig.QTEType.RepeatClick then
    local args = {
      WidgetBP = self.WidgetBP.QTE,
      AnimationName = "QTE_Pressed_Out"
    }
    self:PlayUserWidgetAnimation(args)
  elseif self.QTEType == _SP.DataManager.DataEnumTypeConfig.QTEType.Hold then
  end
end

function c_UMG_Common_QTE_Group:Qte_Success_OnAnimationEnd()
  _SP.Logger.LogFormat("c_UMG_Common_QTE_Group:Qte_Success_OnAnimationEnd")
  self.WidgetBinding.Border_FeedbackResults_Visibility = UE.ESlateVisibility.Collapsed
  self.ViewModel:CloseWidgetByID(self.ControllerID)
  self.BattleDynamicUISystem:OnRealHideUI()
end

function c_UMG_Common_QTE_Group:Qte_Fail_OnAnimationEnd()
  _SP.Logger.LogFormat("c_UMG_Common_QTE_Group:Qte_Fail_OnAnimationEnd")
  self.WidgetBinding.Border_FeedbackResults_Visibility = UE.ESlateVisibility.Collapsed
  self.ViewModel:CloseWidgetByID(self.ControllerID)
  self.BattleDynamicUISystem:OnRealHideUI()
end

function c_UMG_Common_QTE_Group:OnQTEUpdate(ProgerssPercent, TimePercent, deltaTime, TimeValue, TimeLimit)
  local material = self.WidgetBP.Img_InputProgress:GetDynamicMaterial()
  if material then
    material:SetScalarParameterValue("Percent", ProgerssPercent * 0.27)
  end
  local NiagaraComponent = self.WidgetBP.Par_Handle:GetNiagaraComponent()
  if NiagaraComponent then
    NiagaraComponent:SetFloatParameter("percentage", ProgerssPercent * 0.292)
  end
  material = self.WidgetBP.Img_Img_CD_CircProgress:GetDynamicMaterial()
  if material then
    material:SetScalarParameterValue("Percent", 1 - TimePercent)
  end
  NiagaraComponent = self.WidgetBP.Par_Circle_Handle:GetNiagaraComponent()
  if NiagaraComponent then
    NiagaraComponent:SetFloatParameter("percentage", 1 - TimePercent)
  end
end

function c_UMG_Common_QTE_Group:SwitchPressedSingleStyle(BSwithc, bRight)
  if BSwithc then
    self.WidgetBinding.QTE_Img_Pressed_Single_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.QTE_Img_Normal_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.QTE_Img_Pressed_Glow_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  else
    self.WidgetBinding.QTE_Img_Pressed_Single_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.QTE_Img_Normal_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.QTE_Img_Pressed_Glow_Visibility = UE.ESlateVisibility.Collapsed
  end
  if bRight then
    self.WidgetBinding.QTE_Img_Pressed_Glow_ColorAndOpacity = self.WidgetBP.QTE.ColorSuccess
  else
    self.WidgetBinding.QTE_Img_Pressed_Glow_ColorAndOpacity = self.WidgetBP.QTE.ColorDefeated
  end
  self:StopUserWidgetAnimation(self.WidgetBP.QTE, "QTE_Pressed_Loop")
end

function c_UMG_Common_QTE_Group:SwitchPressedStyle(BSwithc, bRight)
  if BSwithc then
    self.WidgetBinding.QTE_Img_Pressed_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.QTE_Img_Normal_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.QTE_Img_Pressed_Glow_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  else
    self.WidgetBinding.QTE_Img_Pressed_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.QTE_Img_Normal_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.QTE_Img_Pressed_Glow_Visibility = UE.ESlateVisibility.Collapsed
  end
  if bRight then
    self.WidgetBinding.QTE_Img_Pressed_Glow_ColorAndOpacity = self.WidgetBP.QTE.ColorSuccess
  else
    self.WidgetBinding.QTE_Img_Pressed_Glow_ColorAndOpacity = self.WidgetBP.QTE.ColorDefeated
  end
  self:StopUserWidgetAnimation(self.WidgetBP.QTE, "QTE_Pressed_Loop")
end

function c_UMG_Common_QTE_Group:_CheckInputKeyValid(InputLogicKey)
  if 1 == self.DeviceType then
    if self.QTEType == _SP.DataManager.DataEnumTypeConfig.QTEType.Click then
      if InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_F then
        return true, true
      elseif InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move and InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Look and InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis then
        return false, true
      else
        return false, false
      end
    elseif self.QTEType == _SP.DataManager.DataEnumTypeConfig.QTEType.WASD then
      if InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move then
        return true, true
      elseif InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Look and InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis then
        return false, true
      else
        return false, false
      end
    elseif self.QTEType == _SP.DataManager.DataEnumTypeConfig.QTEType.RepeatClick then
      if InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_F then
        return true, true
      elseif InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move and InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Look and InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis then
        return false, true
      else
        return false, false
      end
    elseif self.QTEType == _SP.DataManager.DataEnumTypeConfig.QTEType.Hold then
      if InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_F then
        return true, true
      elseif InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move and InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Look and InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis then
        return false, true
      else
        return false, false
      end
    end
  elseif 2 == self.DeviceType then
    if self.QTEType == _SP.DataManager.DataEnumTypeConfig.QTEType.Click then
      if InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
        return true, true
      elseif InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move and InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Look and InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis then
        return false, true
      else
        return false, false
      end
    elseif self.QTEType == _SP.DataManager.DataEnumTypeConfig.QTEType.WASD then
      if InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move then
        return true, true
      elseif InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Look and InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis then
        return false, true
      else
        return false, false
      end
    elseif self.QTEType == _SP.DataManager.DataEnumTypeConfig.QTEType.RepeatClick then
      if InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
        return true, true
      elseif InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move and InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Look and InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis then
        return false, true
      else
        return false, false
      end
    elseif self.QTEType == _SP.DataManager.DataEnumTypeConfig.QTEType.Hold then
      if InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
        return true, true
      elseif InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move and InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Look and InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis then
        return false, true
      else
        return false, false
      end
    end
  elseif 3 == self.DeviceType then
    if self.QTEType == _SP.DataManager.DataEnumTypeConfig.QTEType.Click then
      if InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_F then
        return true, true
      elseif InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move and InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Look and InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis then
        return false, true
      else
        return false, false
      end
    elseif self.QTEType == _SP.DataManager.DataEnumTypeConfig.QTEType.WASD then
      if InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move then
        return true, true
      elseif InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Look and InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis then
        return false, true
      else
        return false, false
      end
    elseif self.QTEType == _SP.DataManager.DataEnumTypeConfig.QTEType.RepeatClick then
      if InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_F then
        return true, true
      elseif InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move and InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Look and InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis then
        return false, true
      else
        return false, false
      end
    elseif self.QTEType == _SP.DataManager.DataEnumTypeConfig.QTEType.Hold then
      if InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_F then
        return true, true
      elseif InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move and InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Look and InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis then
        return false, true
      else
        return false, false
      end
    end
  end
end

function c_UMG_Common_QTE_Group:_ProcessInput(bIsTrigger, InputLogicKey)
  if 1 == self.DeviceType then
    if self.QTEType == _SP.DataManager.DataEnumTypeConfig.QTEType.Click then
      if InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_F then
        self:OnQTERightOrWrong(true, bIsTrigger)
        self:SwitchPressedSingleStyle(bIsTrigger, true)
      elseif InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move and InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Look and InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis then
        self:OnQTERightOrWrong(false, bIsTrigger)
        self:SwitchPressedSingleStyle(bIsTrigger, false)
      end
    elseif self.QTEType == _SP.DataManager.DataEnumTypeConfig.QTEType.WASD then
      if InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move then
        self:OnQTERightOrWrong(true, bIsTrigger)
        self:SwitchPressedSingleStyle(bIsTrigger, true)
      elseif InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Look and InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis then
        self:OnQTERightOrWrong(false, bIsTrigger)
        self:SwitchPressedSingleStyle(bIsTrigger, false)
      end
    elseif self.QTEType == _SP.DataManager.DataEnumTypeConfig.QTEType.RepeatClick then
      if InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_F then
        self:OnQTERightOrWrong(true, bIsTrigger)
        self:SwitchPressedStyle(bIsTrigger, true)
      elseif InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move and InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Look and InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis then
        self:OnQTERightOrWrong(false, bIsTrigger)
        self:SwitchPressedStyle(bIsTrigger, false)
      end
    elseif self.QTEType == _SP.DataManager.DataEnumTypeConfig.QTEType.Hold then
    end
  elseif 2 == self.DeviceType then
    if self.QTEType == _SP.DataManager.DataEnumTypeConfig.QTEType.Click then
      if InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
        self:OnQTERightOrWrong(true, bIsTrigger)
        self:SwitchPressedSingleStyle(bIsTrigger, true)
      elseif InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move and InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Look and InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis then
        self:OnQTERightOrWrong(false, bIsTrigger)
        self:SwitchPressedSingleStyle(bIsTrigger, false)
      end
    elseif self.QTEType == _SP.DataManager.DataEnumTypeConfig.QTEType.WASD then
      if InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move then
        self:OnQTERightOrWrong(true, bIsTrigger)
        self:SwitchPressedSingleStyle(bIsTrigger, true)
      elseif InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Look and InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis then
        self:OnQTERightOrWrong(false, bIsTrigger)
        self:SwitchPressedSingleStyle(bIsTrigger, false)
      end
    elseif self.QTEType == _SP.DataManager.DataEnumTypeConfig.QTEType.RepeatClick then
      if InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
        self:OnQTERightOrWrong(true, bIsTrigger)
        self:SwitchPressedStyle(bIsTrigger, true)
      elseif InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move and InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Look and InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis then
        self:OnQTERightOrWrong(false, bIsTrigger)
        self:SwitchPressedStyle(bIsTrigger, false)
      end
    elseif self.QTEType == _SP.DataManager.DataEnumTypeConfig.QTEType.Hold then
    end
  elseif 3 == self.DeviceType then
    if self.QTEType == _SP.DataManager.DataEnumTypeConfig.QTEType.Click then
      if InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_F then
        self:OnQTERightOrWrong(true, bIsTrigger)
        self:SwitchPressedSingleStyle(bIsTrigger, true)
      elseif InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move and InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Look and InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis then
        self:OnQTERightOrWrong(false, bIsTrigger)
        self:SwitchPressedSingleStyle(bIsTrigger, false)
      end
    elseif self.QTEType == _SP.DataManager.DataEnumTypeConfig.QTEType.WASD then
      if InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move then
        self:OnQTERightOrWrong(true, bIsTrigger)
        self:SwitchPressedSingleStyle(bIsTrigger, true)
      elseif InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Look and InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis then
        self:OnQTERightOrWrong(false, bIsTrigger)
        self:SwitchPressedSingleStyle(bIsTrigger, false)
      end
    elseif self.QTEType == _SP.DataManager.DataEnumTypeConfig.QTEType.RepeatClick then
      if InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_F then
        self:OnQTERightOrWrong(true, bIsTrigger)
        self:SwitchPressedStyle(bIsTrigger, true)
      elseif InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move and InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Look and InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis then
        self:OnQTERightOrWrong(false, bIsTrigger)
        self:SwitchPressedStyle(bIsTrigger, false)
      end
    elseif self.QTEType == _SP.DataManager.DataEnumTypeConfig.QTEType.Hold then
    end
  end
end

function c_UMG_Common_QTE_Group:OnFastTick()
  if self._QTEFinished then
    return
  end
  if not (self.InputLogicKeyData and #self.InputLogicKeyData > 0) or self.InputLogicKeyIsTrigger == nil then
    return
  end
  local RealInputLogicKey = self.InputLogicKeyData[1]
  local RealIsIsRight = false
  local RealIsValid = false
  for i = 1, #self.InputLogicKeyData do
    local InputLogicKey = self.InputLogicKeyData[i]
    local IsRight, IsValid = self:_CheckInputKeyValid(InputLogicKey)
    if IsRight then
      RealInputLogicKey = InputLogicKey
      RealIsIsRight = true
    end
    if IsValid then
      RealIsValid = true
      if not RealIsIsRight then
        RealInputLogicKey = InputLogicKey
      end
    end
  end
  if RealIsIsRight then
    self:_ProcessInput(self.InputLogicKeyIsTrigger, RealInputLogicKey)
  elseif RealIsValid then
    self:_ProcessInput(self.InputLogicKeyIsTrigger, RealInputLogicKey)
  end
  _SP.SPUtil.ResetTable(self.InputLogicKeyData)
  self.InputLogicKeyIsTrigger = nil
end

function c_UMG_Common_QTE_Group:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if self._QTEFinished then
    return
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move or UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Look or UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LeftAxis or UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis or UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_MouseWheel then
    return false
  end
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() and (UIInputEvent.InputLogicKey < 69 or UIInputEvent.InputLogicKey > 86) then
    return false
  end
  table.insert(self.InputLogicKeyData, UIInputEvent.InputLogicKey)
  self.InputLogicKeyIsTrigger = bIsTrigger
  return true
end

return c_UMG_Common_QTE_Group
