local c_UMG_Cynthia_StatusBar_V2 = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/Controller/c_UMG_Base_StatusBar_V2")
local SkillID = {ChargeSkill = 15051101}
local CHARGE_SKILL_HOLD_TIME = 0.3

function c_UMG_Cynthia_StatusBar_V2:OnInitialize()
  self.Super.Super:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    HorizontalBox_AddEffect_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Fx_Highlight_01_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:SetVMDefaultValue()
  self.BottleMat = self.WidgetBP.ProgressBar_Bottle:GetDynamicMaterial()
  self.BottleGMat = self.WidgetBP.ProgressBar_Bottle_Glow:GetDynamicMaterial()
  self.PercentMat = self.WidgetBP.ProgressBar_Cynthia:GetDynamicMaterial()
  self.SkillDelayController = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/Util/lt_StatusBarDelayV3").New(0, 106, 0.2, nil, 1, 0, {0.1, 0}, self.WidgetBP.ChaseTime, self.WidgetBP.EnergyCurve)
  self.CurSkillBarPercent = nil
  self.CurChargeBarPercent = nil
  self.bIsInUltimateState = false
  self.CursorPosPer = 0
  self.PressMouseTime = 0
end

function c_UMG_Cynthia_StatusBar_V2:SetVMDefaultValue()
end

function c_UMG_Cynthia_StatusBar_V2:OnUnInitialize()
  if self.SkillDelayController then
    self.SkillDelayController:OnDestruct()
    self.SkillDelayController = nil
  end
  self.CurSkillBarPercent = nil
  self.CurChargeBarPercent = nil
  self.bIsInUltimateState = false
  self.CursorPosPer = 0
  self.PressMouseTime = 0
  self.Super.Super:OnUnInitialize()
end

function c_UMG_Cynthia_StatusBar_V2:OnShow()
  self:BindInputEvent()
  self:ResetAnimationState()
end

function c_UMG_Cynthia_StatusBar_V2:ResetAnimationState()
  if not self.CurSkillBarPercent or not self.CurChargeBarPercent then
    return
  end
  if self.CurSkillBarPercent >= 0.99 then
    local AnimTime = self.WidgetBP.Anim_Energy_RecoveryAll:GetEndTime() - 0.01
    self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_RecoveryAll, AnimTime)
  else
    local AnimTime = self.WidgetBP.Anim_SubEffectShow:GetEndTime() - 0.01
    self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_SubEffectShow, AnimTime)
  end
  if self.CurChargeBarPercent >= 0.99 then
    local AnimTime = self.WidgetBP.Anim_Energy_Bottle_Full:GetEndTime() - 0.01
    self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Bottle_Full, AnimTime)
  else
    local AnimTime = self.WidgetBP.Anim_Energy_Bottle_Release:GetEndTime() - 0.01
    self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Bottle_Release, AnimTime)
  end
end

function c_UMG_Cynthia_StatusBar_V2:OnHidden()
  self:UnbindInputEvent()
  self.isPressMouseLeft = false
  self.PressMouseTime = 0
  self.IsBottleEnough = false
end

function c_UMG_Cynthia_StatusBar_V2:UpdateEnergyInfoByTick(UpdateUIInfoParamTab, bIsInUltimateState, TickDeltaTime, CharacterInfo)
  if nil ~= UpdateUIInfoParamTab[1] and nil ~= UpdateUIInfoParamTab[2] and 0 ~= UpdateUIInfoParamTab[2] then
    local BarPercent = UpdateUIInfoParamTab[1] / UpdateUIInfoParamTab[2]
    self:UpdateSkillBarState(BarPercent, TickDeltaTime)
  end
  if nil ~= UpdateUIInfoParamTab[3] and nil ~= UpdateUIInfoParamTab[4] and 0 ~= UpdateUIInfoParamTab[4] then
    local BarPercent = UpdateUIInfoParamTab[3] / UpdateUIInfoParamTab[4]
    self:UpdateChargeBarState(BarPercent, TickDeltaTime)
  end
  if bIsInUltimateState ~= self.bIsInUltimateState then
    if bIsInUltimateState then
      if not self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Anim_Moon_In) then
        self:StopAnimation("Anim_Moon_Out")
        self:PlayAnimation("Anim_Moon_In")
      end
    elseif not self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Anim_Moon_Out) then
      self:StopAnimation("Anim_Moon_In")
      self:PlayAnimation("Anim_Moon_Out")
    end
    self.bIsInUltimateState = bIsInUltimateState
  end
  self.bInChargeSkill = CharacterInfo:IsPlayerCastingSkill(SkillID.ChargeSkill, false)
  if self.isPressMouseLeft then
    self.PressMouseTime = self.PressMouseTime + TickDeltaTime
    if self.PressMouseTime > CHARGE_SKILL_HOLD_TIME and not self.bInChargeSkill and not self.IsBottleEnough then
      self:PlayAnimation("Anim_Energy_Bottle_Empty")
      self.isPressMouseLeft = false
      self.PressMouseTime = 0
      self.IsBottleEnough = false
    end
  end
end

function c_UMG_Cynthia_StatusBar_V2:UpdateSkillBarState(percent, deltaTime)
  if not self.CurSkillBarPercent then
    if percent >= 0.99 then
      local AnimTime = self.WidgetBP.Anim_Energy_RecoveryAll:GetEndTime() - 0.01
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_RecoveryAll, AnimTime)
    else
      local AnimTime = self.WidgetBP.Anim_SubEffectShow:GetEndTime() - 0.01
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_SubEffectShow, AnimTime)
    end
    self.SkillDelayController:UpdatePercent(percent, nil)
    self.CurSkillBarPercent = percent
    return
  end
  if self.CurSkillBarPercent > 0.99 and percent < 0.99 then
    self:StopAnimation("Anim_Energy_RecoveryAll")
    self:PlayAnimation("Anim_SubEffectShow")
  elseif self.CurSkillBarPercent < 0.99 and percent > 0.99 then
    self:StopAnimation("Anim_SubEffectShow")
    self:PlayAnimation("Anim_Energy_RecoveryAll")
  end
  local curPer, delayPer = self.SkillDelayController:UpdatePercent(percent, deltaTime)
  if self.PercentMat then
    self.PercentMat:SetScalarParameterValue("Percent", curPer)
  end
  if curPer > 0 and curPer < 1 then
    self:SetSpacerPercent(self.WidgetBP.Spacer_AddEffectLeft, self.WidgetBP.Spacer_AddEffectRight, curPer)
    self:SetWidgetLuaBindingValue("HorizontalBox_AddEffect_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("HorizontalBox_AddEffect_Visibility", UE.ESlateVisibility.Collapsed)
  end
  self.CurSkillBarPercent = curPer
end

function c_UMG_Cynthia_StatusBar_V2:UpdateChargeBarState(percent, deltaTime)
  if not self.CurChargeBarPercent then
    if percent >= 0.99 then
      local AnimTime = self.WidgetBP.Anim_Energy_Bottle_Full:GetEndTime() - 0.01
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Bottle_Full, AnimTime)
    else
      local AnimTime = self.WidgetBP.Anim_Energy_Bottle_Release:GetEndTime() - 0.01
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Bottle_Release, AnimTime)
    end
    self.CurChargeBarPercent = percent
    return
  end
  if self.CurChargeBarPercent > 0.99 and percent < 0.99 then
    self:StopAnimation("Anim_Energy_Bottle_Full")
    self:PlayAnimation("Anim_Energy_Bottle_Release")
  elseif self.CurChargeBarPercent < 0.99 and percent > 0.99 then
    self:StopAnimation("Anim_Energy_Bottle_Release")
    self:PlayAnimation("Anim_Energy_Bottle_Full")
  end
  local matPer = -0.6 + percent * 0.6
  if self.BottleMat then
    self.BottleMat:SetScalarParameterValue("Mask2_offset_V", matPer)
  end
  if self.BottleGMat then
    self.BottleGMat:SetScalarParameterValue("Mask2_offset_V", matPer)
  end
  self.CurChargeBarPercent = percent
end

function c_UMG_Cynthia_StatusBar_V2:SetSpacerPercent(spacerLeft, spacerRight, percent)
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

function c_UMG_Cynthia_StatusBar_V2:CanDoSkill()
  if not self.CurSkillBarPercent or not self.CursorPosPer then
    return true
  end
  return self.CurSkillBarPercent >= self.CursorPosPer
end

function c_UMG_Cynthia_StatusBar_V2:OnPressMouseLeft()
  self.isPressMouseLeft = true
  self.PressMouseTime = 0
  self.IsBottleEnough = self.CurChargeBarPercent > 0.99
end

function c_UMG_Cynthia_StatusBar_V2:OnReleaseMouseLeft()
  if self.isPressMouseLeft then
    if self.PressMouseTime > CHARGE_SKILL_HOLD_TIME and not self.bInChargeSkill and not self.IsBottleEnough then
      self:PlayAnimation("Anim_Energy_Bottle_Empty")
    end
    self.isPressMouseLeft = false
    self.PressMouseTime = 0
    self.IsBottleEnough = false
  end
end

function c_UMG_Cynthia_StatusBar_V2:BindInputEvent()
  local InputSys = self:GetOtherSubModule("InputSystem")
  if InputSys then
    if not self.LK_Key_PressE_Handle then
      self.LK_Key_PressE_Handle = InputSys:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.Fighting, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Mouse0, UE.ESPInputTriggerType.Pressed, self, self.OnPressMouseLeft)
    end
    if not self.LK_Key_ReleaseE_Handle then
      self.LK_Key_ReleaseE_Handle = InputSys:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.Fighting, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Mouse0, UE.ESPInputTriggerType.Released, self, self.OnReleaseMouseLeft)
    end
  end
end

function c_UMG_Cynthia_StatusBar_V2:UnbindInputEvent()
  local InputSys = self:GetOtherSubModule("InputSystem")
  if InputSys then
    if self.LK_Key_PressE_Handle then
      InputSys:UnBindLogicKeyEvent(self.LK_Key_PressE_Handle)
      self.LK_Key_PressE_Handle = nil
    end
    if self.LK_Key_ReleaseE_Handle then
      InputSys:UnBindLogicKeyEvent(self.LK_Key_ReleaseE_Handle)
      self.LK_Key_ReleaseE_Handle = nil
    end
  end
end

return c_UMG_Cynthia_StatusBar_V2
