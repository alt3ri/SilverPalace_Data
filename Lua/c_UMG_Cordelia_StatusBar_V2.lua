local c_UMG_Cordelia_StatusBar_V2 = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/Controller/c_UMG_Base_StatusBar_V2")

function c_UMG_Cordelia_StatusBar_V2:OnInitialize()
  self.Super.Super:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ProgressBar_Delay_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Normal_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    FX_Highlight_01_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_ElectricSaw_Center_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Mark_A02_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CP_ElectricSaw_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_ElectricSaw01_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_ElectricSaw02_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_ElectricSaw03_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Mark_B02_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Deco02_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Deco03_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Fx_ProgressBar_Normal_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Half_Fire_Particle_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Fire_Down_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Fire_Up_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    CanvasPanel_Clip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_Fire_Particle_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Fire_Glow_01_Percent = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  self:SetVMDefaultValue()
  self.PercentGMat2 = self.WidgetBP.ProgressBar_Fire_Glow_02:GetDynamicMaterial()
  self.NormalHLMat = self.WidgetBP.FX_Highlight_01:GetDynamicMaterial()
  local ChaseMultiplier = self.WidgetBP.ChaseMultiplier or 10
  local MinDelayDeltas = self.WidgetBP.MinDelayDeltas or {0.3, -0.5}
  self.SkillDelayController = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/Util/lt_StatusBarDelayV3").New(0, 100, 0.2, ChaseMultiplier, 3, 2, MinDelayDeltas)
  self.CurBarPercent = 0
  self.EnergyStepValue = self.WidgetBP.EnergyStepValue or {0.3333333333333333, 0.6666666666666666}
  self.PreEnergyStep = 0
  self.CurEnergyStep = 0
  self.RotateAngle = 0
  self.RotatingSpeed = 0
  self.RotateAcceleration = self.WidgetBP.RotateAcceleration or 120
  self.RotateDeceleration = self.WidgetBP.RotateDeceleration or 120
  self.RotateMaxSpeed = self.WidgetBP.RotateMaxSpeed or 360
  self.RotatingAnimStep = 0
end

function c_UMG_Cordelia_StatusBar_V2:SetVMDefaultValue()
  self:SetWidgetLuaBindingValue("ProgressBar_Normal_Percent", 0)
  self:SetWidgetLuaBindingValue("ProgressBar_Delay_Percent", 0)
end

function c_UMG_Cordelia_StatusBar_V2:OnUnInitialize()
  if self.SkillDelayController then
    self.SkillDelayController:OnDestruct()
  end
  self.CurBarPercent = 0
  self.Super.Super:OnUnInitialize()
end

function c_UMG_Cordelia_StatusBar_V2:OnShow()
  self.RotatingSpeed = 0
  self.RotateAngle = 0
  self:SetWidgetLuaBindingValue("CP_ElectricSaw_SetRenderTransformAngle", self.RotateAngle)
end

function c_UMG_Cordelia_StatusBar_V2:OnHidden()
end

function c_UMG_Cordelia_StatusBar_V2:UpdateEnergyInfoByTick(UpdateUIInfoParamTab, TickDeltaTime)
  if nil ~= UpdateUIInfoParamTab[1] and nil ~= UpdateUIInfoParamTab[2] and 0 ~= UpdateUIInfoParamTab[2] then
    local BarPercent = UpdateUIInfoParamTab[1] / UpdateUIInfoParamTab[2]
    self:UpdateBarState(BarPercent, TickDeltaTime)
  end
end

function c_UMG_Cordelia_StatusBar_V2:UpdateBarState(percent, deltaTime)
  _SP.Logger.LogFormat("c_UMG_Cordelia_StatusBar_V2:UpdateBarState percent %s", percent)
  if percent > self.CurBarPercent then
    if self.CurBarPercent <= self.EnergyStepValue[1] then
      if 1 == percent then
        self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Energy_Change_A)
        self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Energy_Change_B)
        self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Mark_AMark_Release)
        self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Mark_BMark_Release)
        self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Full)
        self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Change_C)
        self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Mark_AMark_Full)
        self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Mark_BMark_Full)
      elseif percent >= self.EnergyStepValue[2] then
        self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Energy_Change_A)
        self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Energy_Change_B)
        self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Mark_AMark_Release)
        self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Mark_BMark_Release)
        self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Change_C)
        self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Mark_AMark_Full)
        self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Mark_BMark_Full)
      elseif percent >= self.EnergyStepValue[1] then
        self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Energy_Change_B)
        self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Energy_Change_C)
        self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Mark_AMark_Release)
        self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Change_A)
        self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Mark_AMark_Full)
      end
    elseif self.CurBarPercent <= self.EnergyStepValue[2] then
      if 1 == percent then
        self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Energy_Change_A)
        self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Energy_Change_C)
        self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Mark_BMark_Release)
        self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Full)
        self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Change_B)
        self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Mark_BMark_Full)
      elseif percent >= self.EnergyStepValue[2] then
        self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Energy_Change_A)
        self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Energy_Change_C)
        self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Mark_BMark_Release)
        self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Change_B)
        self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Mark_BMark_Full)
      end
    elseif self.CurBarPercent < 1 and 1 == percent then
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Full)
    end
  elseif percent < self.CurBarPercent then
    if self.CurBarPercent >= self.EnergyStepValue[2] then
      if percent < self.EnergyStepValue[1] then
        self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Energy_Change_A)
        self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Energy_Change_B)
        self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Mark_AMark_Full)
        self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Mark_BMark_Full)
        self.WidgetBP:PlayAnimationReverse(self.WidgetBP.Anim_Energy_Change_C)
        self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Mark_AMark_Release)
        self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Mark_BMark_Release)
      elseif percent < self.EnergyStepValue[2] then
        self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Energy_Change_A)
        self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Energy_Change_C)
        self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Mark_BMark_Full)
        self.WidgetBP:PlayAnimationReverse(self.WidgetBP.Anim_Energy_Change_B)
        self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Mark_BMark_Release)
      end
    elseif self.CurBarPercent >= self.EnergyStepValue[1] and percent < self.EnergyStepValue[1] then
      self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Energy_Change_B)
      self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Energy_Change_C)
      self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Mark_AMark_Full)
      self.WidgetBP:PlayAnimationReverse(self.WidgetBP.Anim_Energy_Change_A)
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Mark_AMark_Release)
    end
  end
  local curPer, delayPer = self.SkillDelayController:UpdatePercent(percent, deltaTime)
  self:SetWidgetLuaBindingValue("ProgressBar_Normal_Percent", curPer)
  self:SetWidgetLuaBindingValue("Fx_ProgressBar_Normal_Percent", curPer)
  self:SetWidgetLuaBindingValue("ProgressBar_Half_Fire_Particle_Percent", curPer)
  self:SetWidgetLuaBindingValue("ProgressBar_Fire_Down_Percent", curPer)
  self:SetWidgetLuaBindingValue("ProgressBar_Fire_Up_Percent", curPer)
  self:SetWidgetLuaBindingValue("ProgressBar_Fire_Particle_Percent", curPer)
  self:SetWidgetLuaBindingValue("ProgressBar_Fire_Glow_01_Percent", curPer)
  local matMask2Per = 0.9 + percent * -1.0
  if self.PercentGMat2 then
    self.PercentGMat2:SetScalarParameterValue("Mask2_offset_U", matMask2Per)
  end
  self:SetWidgetLuaBindingValue("ProgressBar_Delay_Percent", delayPer)
  if delayPer > 0 and delayPer < 1 and curPer ~= delayPer then
    if self.NormalHLMat then
      local left, right = 0.002, 0
      local matPer = delayPer * (1 - left - right) + left
      self.NormalHLMat:SetScalarParameterValue("Percent", matPer)
    end
    self:SetWidgetLuaBindingValue("FX_Highlight_01_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("FX_Highlight_01_Visibility", UE.ESlateVisibility.Collapsed)
  end
  self:UpdateEnergyStepState(curPer)
  local bShowClip = self.isRotating and percent < self.CurBarPercent
  self:SetPercentPos(bShowClip, curPer)
  self.CurBarPercent = percent
end

function c_UMG_Cordelia_StatusBar_V2:UpdateEnergyStepState(percent)
  local EnergyStep = 0
  if percent > self.EnergyStepValue[2] then
    EnergyStep = 2
  elseif percent > self.EnergyStepValue[1] then
    EnergyStep = 1
  end
  if self.CurEnergyStep == EnergyStep then
    return
  end
  if 0 == EnergyStep then
    self:SetWidgetLuaBindingValue("Img_Mark_A02_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Img_Mark_B02_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Img_Deco02_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Img_Deco03_Visibility", UE.ESlateVisibility.Collapsed)
  elseif 1 == EnergyStep then
    self:SetWidgetLuaBindingValue("Img_Mark_A02_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Img_Mark_B02_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Img_Deco02_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Img_Deco03_Visibility", UE.ESlateVisibility.Collapsed)
  elseif 2 == EnergyStep then
    self:SetWidgetLuaBindingValue("Img_Mark_A02_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Img_Mark_B02_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Img_Deco02_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Img_Deco03_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self.CurEnergyStep = EnergyStep
end

function c_UMG_Cordelia_StatusBar_V2:UpdateChopperCanUseState(canUse)
  if self.CanUse == canUse then
    return
  end
  if canUse then
    if 1 == self.CurEnergyStep then
      self.WidgetBP:StopAnimation(self.WidgetBP.Anim_ElectricSaw_03_Ex)
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_ElectricSaw_02_Ex)
    elseif 2 == self.CurEnergyStep then
      self.WidgetBP:StopAnimation(self.WidgetBP.Anim_ElectricSaw_02_Ex)
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_ElectricSaw_03_Ex)
    end
  end
  self.CanUse = canUse
end

function c_UMG_Cordelia_StatusBar_V2:UpdateChopperState(bRotating)
  local bActive = bRotating or self.CurEnergyStep > 0
  if self.isRotating then
    return
  end
  if bActive == self.ChopperActive then
    return
  end
  if not bActive or 0 == self.CurEnergyStep then
  elseif 1 == self.CurEnergyStep then
  else
    if 2 == self.CurEnergyStep then
    else
    end
  end
  self:UpdateChopperStateWithAnim()
  self.canUseChopper = bActive
end

function c_UMG_Cordelia_StatusBar_V2:UpdateChopperStateWithAnim()
  if self.PreEnergyStep == self.CurEnergyStep then
    return
  end
  local AnimName = table.concat({
    "Anim_ElectricSaw_0",
    self.PreEnergyStep + 1,
    "_To_0",
    self.CurEnergyStep + 1,
    "_Change"
  })
  local ReverseAnimName = table.concat({
    "Anim_ElectricSaw_0",
    self.CurEnergyStep + 1,
    "_To_0",
    self.PreEnergyStep + 1,
    "_Change"
  })
  if self.WidgetBP[AnimName] then
    self.WidgetBP:StopAnimation(self.WidgetBP.Anim_ElectricSaw_01_To_02_Change)
    self.WidgetBP:StopAnimation(self.WidgetBP.Anim_ElectricSaw_02_To_03_Change)
    self.WidgetBP:StopAnimation(self.WidgetBP.Anim_ElectricSaw_03_To_01_Change)
    self.WidgetBP:PlayAnimation(self.WidgetBP[AnimName])
  elseif self.WidgetBP[ReverseAnimName] then
    self.WidgetBP:StopAnimation(self.WidgetBP.Anim_ElectricSaw_01_To_02_Change)
    self.WidgetBP:StopAnimation(self.WidgetBP.Anim_ElectricSaw_02_To_03_Change)
    self.WidgetBP:StopAnimation(self.WidgetBP.Anim_ElectricSaw_03_To_01_Change)
    self.WidgetBP:PlayAnimationReverse(self.WidgetBP[ReverseAnimName])
  end
  self.PreEnergyStep = self.CurEnergyStep
end

function c_UMG_Cordelia_StatusBar_V2:UpdateChopperRotate(isRotating, deltaTime)
  deltaTime = deltaTime or 0
  if not isRotating and 0 == self.RotatingSpeed then
    return
  end
  if isRotating then
    self.RotatingSpeed = self.RotatingSpeed + deltaTime * self.RotateAcceleration
    self.RotatingSpeed = math.min(self.RotatingSpeed, self.RotateMaxSpeed)
  else
    self.RotatingSpeed = self.RotatingSpeed - deltaTime * self.RotateDeceleration
    self.RotatingSpeed = math.max(self.RotatingSpeed, 0)
  end
  self.RotateAngle = (self.RotateAngle + deltaTime * self.RotatingSpeed) % 360
  self:SetWidgetLuaBindingValue("CP_ElectricSaw_SetRenderTransformAngle", self.RotateAngle)
  self.isRotating = isRotating
  if isRotating and 0 == self.RotatingAnimStep then
    if 1 == self.CurEnergyStep then
      self.WidgetBP:StopAnimation(self.WidgetBP.Anim_ElectricSaw_02_Release)
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_ElectricSaw_02)
      self.RotatingAnimStep = 1
    elseif 2 == self.CurEnergyStep then
      self.WidgetBP:StopAnimation(self.WidgetBP.Anim_ElectricSaw_03_Release)
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_ElectricSaw_03)
      self.RotatingAnimStep = 2
    end
  elseif not isRotating and 0 ~= self.RotatingAnimStep then
    if 1 == self.RotatingAnimStep then
      self.WidgetBP:StopAnimation(self.WidgetBP.Anim_ElectricSaw_02)
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_ElectricSaw_02_Release)
      self.RotatingAnimStep = 0
    elseif 2 == self.RotatingAnimStep then
      self.WidgetBP:StopAnimation(self.WidgetBP.Anim_ElectricSaw_03)
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_ElectricSaw_03_Release)
      self.RotatingAnimStep = 0
    end
  end
end

function c_UMG_Cordelia_StatusBar_V2:SetPercentPos(bShow, percent)
  if not bShow or percent > 0.96 then
    self:SetWidgetLuaBindingValue("CanvasPanel_Clip_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  self:SetWidgetLuaBindingValue("CanvasPanel_Clip_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  local Slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.CanvasPanel_Clip)
  if Slot then
    local Pos = Slot:GetPosition()
    Pos.X = 55 + 452 * percent
    Slot:SetPosition(Pos)
  end
end

return c_UMG_Cordelia_StatusBar_V2
