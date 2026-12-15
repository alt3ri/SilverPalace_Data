local c_UMG_Faessy_StatusBar_V2 = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/Controller/c_UMG_Base_StatusBar_V2")
local RIGHT_SKILL_RESET_TIME = 0.1

function c_UMG_Faessy_StatusBar_V2:OnInitialize()
  self.Super.Super:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ProgressBar_B_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_A_Delay_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_A_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_Emoji01_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Emoji02_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NS_UIFX_Particle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:SetVMDefaultValue()
  self.PercentBMat1 = self.WidgetBP.Fx_ProgressBar_B_Mask_Andi:GetDynamicMaterial()
  self.PercentBMat2 = self.WidgetBP.Fx_ProgressBar_B_Mask_Glow:GetDynamicMaterial()
  if self.PercentBMat1 then
    self.PercentBMat1:SetScalarParameterValue("Mask2_Offset_U", 0)
  end
  if self.PercentBMat2 then
    self.PercentBMat2:SetScalarParameterValue("Mask2_Offset_U", 0)
  end
  self.DerviedMat = self.WidgetBP.Fx_Dervied_Mask:GetDynamicMaterial()
  self.DerviedPMat = self.WidgetBP.Fx_Dervied_Mask_Progress:GetDynamicMaterial()
  self.SkillDelayController = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/Util/lt_StatusBarDelayV3").New(0, 101401, 0.2, nil, 1, 0, {0.1, 0}, self.WidgetBP.ChaseTime, self.WidgetBP.EnergyCurve)
  self.CurNormalBarPercent = nil
  self.CurShieldBarPercent = nil
  self.StickerStepValue = self.WidgetBP.StickerStepValue or {0, 0.5}
  self.CurStickerStep = 0
  self.PerRightSkillValue = self.WidgetBP.PerRightSkillValue or 0.5
  self.MarkValue = self.WidgetBP.MarkValue or 0.5
  self:InitMarkSize()
end

function c_UMG_Faessy_StatusBar_V2:SetVMDefaultValue()
  self:SetWidgetLuaBindingValue("ProgressBar_A_Percent", 0)
  self:SetWidgetLuaBindingValue("ProgressBar_A_Delay_Percent", 0)
  self:SetWidgetLuaBindingValue("ProgressBar_B_Percent", 0)
end

function c_UMG_Faessy_StatusBar_V2:OnUnInitialize()
  if self.SkillDelayController then
    self.SkillDelayController:OnDestruct()
  end
  self.CurNormalBarPercent = nil
  self.CurShieldBarPercent = nil
  self.Super.Super:OnUnInitialize()
end

function c_UMG_Faessy_StatusBar_V2:OnShow()
  self:BindInputEvent()
  if 2 == self.CurStickerStep then
    self:PlayAnimation("Anim_Energy_Emoji01_Loop", 0, 0)
  end
  self.bDelayB = false
  self.bPreRightSkill = false
  self.PreRightSkillResetTimer = nil
  self.bCrosshair = nil
end

function c_UMG_Faessy_StatusBar_V2:OnHidden()
  self.CurNormalBarPercent = nil
  self.CurShieldBarPercent = nil
  self:UnbindInputEvent()
end

function c_UMG_Faessy_StatusBar_V2:UpdateEnergyInfoByTick(UpdateUIInfoParamTab, TickDeltaTime)
  if nil ~= UpdateUIInfoParamTab[1] and nil ~= UpdateUIInfoParamTab[2] and 0 ~= UpdateUIInfoParamTab[2] then
    local BarPercent = UpdateUIInfoParamTab[1] / UpdateUIInfoParamTab[2]
    self:UpdateNormalBarState(BarPercent, TickDeltaTime)
  end
  if nil ~= UpdateUIInfoParamTab[3] and nil ~= UpdateUIInfoParamTab[4] and 0 ~= UpdateUIInfoParamTab[4] then
    local BarPercent = UpdateUIInfoParamTab[3] / UpdateUIInfoParamTab[4]
    self:UpdateShieldBarState(BarPercent, TickDeltaTime)
  end
  if self.PreRightSkillResetTimer and TickDeltaTime then
    self.PreRightSkillResetTimer = self.PreRightSkillResetTimer - TickDeltaTime
    if self.PreRightSkillResetTimer <= 0 then
      self.PreRightSkillResetTimer = nil
      self.bPreRightSkill = false
    end
  end
end

function c_UMG_Faessy_StatusBar_V2:UpdateNormalBarState(percent, deltaTime)
  if not self.CurNormalBarPercent then
    self.CurNormalBarPercent = percent
    self.SkillDelayController:UpdatePercent(percent, nil)
    return
  end
  if 1 == self.CurNormalBarPercent and percent < 1 then
    self:StopAnimation("Anim_Energy_RecoveryAll_A")
    self:PlayAnimation("Anim_Energy_RecoveryAll_A_Return")
  elseif self.CurNormalBarPercent < 1 and 1 == percent then
    self:StopAnimation("Anim_Energy_RecoveryAll_A_Return")
    self:PlayAnimation("Anim_Energy_RecoveryAll_A")
  end
  self:UpdateStickerState(percent)
  local curPer, delayPer = self.SkillDelayController:UpdatePercent(percent, deltaTime)
  self:SetWidgetLuaBindingValue("ProgressBar_A_Percent", curPer)
  self:SetWidgetLuaBindingValue("ProgressBar_A_Delay_Percent", delayPer)
  if percent < self.CurNormalBarPercent then
    self:SetSpacerPercent(self.WidgetBP.Spacer_SubEffectLeft, self.WidgetBP.Spacer_SubEffectRight, curPer)
    self:SetWidgetLuaBindingValue("NS_UIFX_Particle_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("NS_UIFX_Particle_Visibility", UE.ESlateVisibility.Collapsed)
  end
  self.CurNormalBarPercent = percent
end

function c_UMG_Faessy_StatusBar_V2:Anim_Energy_Release_B_OnAnimationEnd()
  self.bDelayB = false
end

function c_UMG_Faessy_StatusBar_V2:UpdateShieldBarState(percent, deltaTime)
  if not self.CurShieldBarPercent then
    if 1 == percent then
      self:PlayAnimation("Anim_Energy_RecoveryAll_B", self.WidgetBP.Anim_Energy_RecoveryAll_B:GetEndTime() - 0.01)
    elseif percent < 1 then
      self:PlayAnimation("Anim_Energy_Release_B", self.WidgetBP.Anim_Energy_Release_B:GetEndTime() - 0.01)
    end
    self.CurShieldBarPercent = percent
    return
  elseif self.bDelayB then
    self.CurShieldBarPercent = percent
    return
  end
  if self.LogPercent ~= percent then
    _SP.Logger.LogFormat("c_UMG_Faessy_StatusBar_V2:UpdateShieldBarState percent %s", percent)
    self.LogPercent = percent
  end
  if self.CurShieldBarPercent < 1 and 1 == percent then
    self:PlayAnimation("Anim_Energy_RecoveryAll_B")
  elseif self.CurShieldBarPercent > 0 and 0 == percent then
    self:PlayAnimation("Anim_Energy_Release_B")
    self.bDelayB = true
    percent = 1
  end
  self:SetWidgetLuaBindingValue("ProgressBar_B_Percent", percent)
  if self.PercentBMat1 then
    local left, right = 0, 0
    local matPer = percent * (1 - left - right) + left
    self.PercentBMat1:SetScalarParameterValue("Mask2_Offset_U", matPer)
  end
  if self.PercentBMat2 then
    local left, right = 0, 0
    local matPer = percent * (1 - left - right) + left
    self.PercentBMat2:SetScalarParameterValue("Mask2_Offset_U", matPer)
  end
  self.CurShieldBarPercent = percent
end

function c_UMG_Faessy_StatusBar_V2:SetSpacerPercent(spacerLeft, spacerRight, percent)
  if not spacerLeft then
    return
  end
  if not spacerRight then
    return
  end
  percent = percent or 0
  local SlotLeft = UE.UWidgetLayoutLibrary.SlotAsHorizontalBoxSlot(spacerLeft)
  local SlotRight = UE.UWidgetLayoutLibrary.SlotAsHorizontalBoxSlot(spacerRight)
  if SlotLeft and SlotRight then
    local LeftSize = UE.FSlateChildSize()
    LeftSize.Value = percent
    LeftSize.SizeRule = UE.ESlateSizeRule.Fill
    SlotLeft:SetSize(LeftSize)
    local RightSize = UE.FSlateChildSize()
    RightSize.Value = 1 - percent
    RightSize.SizeRule = UE.ESlateSizeRule.Fill
    SlotRight:SetSize(RightSize)
  end
end

function c_UMG_Faessy_StatusBar_V2:InitMarkSize()
  self:SetSpacerPercent(self.WidgetBP.Spacer_MarkLeft, self.WidgetBP.Spacer_MarkRight, self.MarkValue)
end

function c_UMG_Faessy_StatusBar_V2:UpdateStickerState(percent)
  local StickerStep = 0
  if percent >= self.StickerStepValue[2] then
    StickerStep = 2
  elseif percent >= self.StickerStepValue[1] then
    StickerStep = 1
  end
  if self.CurStickerStep == StickerStep then
    return
  end
  if StickerStep >= 2 then
    self:StopAnimation("Anim_Energy_Emoji01_Loop")
    self:StopAnimation("Anim_Energy_Emoji01_Disappear")
    self:PlayAnimation("Anim_Energy_Emoji01")
  else
    self:StopAnimation("Anim_Energy_Emoji01")
    self:StopAnimation("Anim_Energy_Emoji01_Loop")
    self:PlayAnimation("Anim_Energy_Emoji01_Disappear")
  end
  self.CurStickerStep = StickerStep
end

function c_UMG_Faessy_StatusBar_V2:Anim_Energy_Emoji01_OnAnimationEnd()
  self:PlayAnimation("Anim_Energy_Emoji01_Loop", 0, 0)
end

function c_UMG_Faessy_StatusBar_V2:OnAffectedInCharging(IsAffected)
  if self.IsAffected == IsAffected then
    return
  end
  if IsAffected then
    self:PlayAnimation("Anim_Energy_Release_B")
  end
  self.IsAffected = IsAffected
end

function c_UMG_Faessy_StatusBar_V2:OnCrosshair(bCrosshair)
  if self.bCrosshair == bCrosshair then
    return
  end
  self.bCrosshair = bCrosshair
  if bCrosshair then
    self.PreRightSkillResetTimer = nil
    if not self.bPreRightSkill then
      self.bPreRightSkill = true
    end
  else
    self.PreRightSkillResetTimer = RIGHT_SKILL_RESET_TIME
  end
end

function c_UMG_Faessy_StatusBar_V2:OnRightSkill(bRightSkill)
  if self.bRightSkill == bRightSkill then
    return
  end
  self.bRightSkill = bRightSkill
  if bRightSkill then
    self.PreRightSkillResetTimer = nil
  end
end

function c_UMG_Faessy_StatusBar_V2:CheckRightSkill()
  if not self.bPreRightSkill then
    return
  end
  self.bPreRightSkill = false
  self.PreRightSkillResetTimer = nil
  if self.bRightSkill then
    _SP.Logger.LogFormat("c_UMG_Faessy_StatusBar_V2:CheckRightSkill Success, Percent %s Percent2 %s", self.CurNormalBarPercent + self.PerRightSkillValue, self.CurNormalBarPercent)
    if self.DerviedMat then
      self.DerviedMat:SetScalarParameterValue("Percent", math.min(self.CurNormalBarPercent + self.PerRightSkillValue, 1))
      self.DerviedMat:SetScalarParameterValue("Percent2", self.CurNormalBarPercent)
    end
    if self.DerviedPMat then
      self.DerviedPMat:SetScalarParameterValue("Percent", math.min(self.CurNormalBarPercent + self.PerRightSkillValue, 1))
      self.DerviedPMat:SetScalarParameterValue("Percent2", self.CurNormalBarPercent)
    end
    self:StopAnimation("Anim_Energy_Empty")
    self:PlayAnimation("Anim_DerivedSkills01")
  else
    _SP.Logger.LogFormat("c_UMG_Faessy_StatusBar_V2:CheckRightSkill Fail")
    self:StopAnimation("Anim_DerivedSkills01")
    self:PlayAnimation("Anim_Energy_Empty")
  end
end

function c_UMG_Faessy_StatusBar_V2:BindInputEvent()
  local InputSys = self:GetOtherSubModule("InputSystem")
  if InputSys and not self.LK_Key_Mouse1_Handle then
    self.LK_Key_Mouse1_Handle = InputSys:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.Fighting, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Mouse1, UE.ESPInputTriggerType.Pressed, self, function(Controller)
      Controller:CheckRightSkill()
    end)
  end
end

function c_UMG_Faessy_StatusBar_V2:UnbindInputEvent()
  local InputSys = self:GetOtherSubModule("InputSystem")
  if InputSys and self.LK_Key_Mouse1_Handle then
    InputSys:UnBindLogicKeyEvent(self.LK_Key_Mouse1_Handle)
    self.LK_Key_Mouse1_Handle = nil
  end
end

return c_UMG_Faessy_StatusBar_V2
