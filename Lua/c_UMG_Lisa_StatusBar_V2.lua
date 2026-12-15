local c_UMG_Lisa_StatusBar_V2 = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/Controller/c_UMG_Base_StatusBar_V2")
local ChargeDelayTime = 2

function c_UMG_Lisa_StatusBar_V2:OnInitialize()
  self.Super.Super:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ProgressBar_A01_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_A02_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar1_B01_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar2_B01_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar1_B02_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar2_B02_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar1_B03_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar2_B03_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_HighLight_A_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_HighLight_B_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_HighLight_B_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_HighLight_B_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Highlight_A_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Highlight_B_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Highlight_B_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Highlight_B_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:SetVMDefaultValue()
  self.HLAMat = self.WidgetBP.Img_Highlight_A:GetDynamicMaterial()
  self.HLB1Mat = self.WidgetBP.Img_Highlight_B_1:GetDynamicMaterial()
  self.HLB2Mat = self.WidgetBP.Img_Highlight_B_2:GetDynamicMaterial()
  self.HLB3Mat = self.WidgetBP.Img_Highlight_B_3:GetDynamicMaterial()
  self.SkillDelayController = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/Util/lt_StatusBarDelayV2").New(0, 10091001, 0.2, 10, false)
  self.ChargeDelayController = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/Util/lt_StatusBarDelayV2").New(0, 10091002, 0.2, 10, false)
  self.CurSkillBarPercent = 0
  self.CurChargeBarPercent = 0
  self.ReleaseStep = 0
end

function c_UMG_Lisa_StatusBar_V2:SetVMDefaultValue()
  self:SetWidgetLuaBindingValue("ProgressBar_A01_Percent", 0)
  self:SetWidgetLuaBindingValue("ProgressBar_A02_Percent", 0)
  self:SetWidgetLuaBindingValue("ProgressBar1_B01_Percent", 0)
  self:SetWidgetLuaBindingValue("ProgressBar2_B01_Percent", 0)
  self:SetWidgetLuaBindingValue("ProgressBar1_B02_Percent", 0)
  self:SetWidgetLuaBindingValue("ProgressBar2_B02_Percent", 0)
  self:SetWidgetLuaBindingValue("ProgressBar1_B03_Percent", 0)
  self:SetWidgetLuaBindingValue("ProgressBar2_B03_Percent", 0)
end

function c_UMG_Lisa_StatusBar_V2:OnUnInitialize()
  if self.SkillDelayController then
    self.SkillDelayController:OnDestruct()
  end
  if self.ChargeDelayController then
    self.ChargeDelayController:OnDestruct()
  end
  self.CurSkillBarPercent = 0
  self.CurChargeBarPercent = 0
  self.Super.Super:OnUnInitialize()
end

function c_UMG_Lisa_StatusBar_V2:OnShow()
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.RefreshBindKeyState)
  self:RefreshBindKeyState()
  self:SetKeyTipsShow(true)
  self:ResetAnimationState()
end

function c_UMG_Lisa_StatusBar_V2:ResetAnimationState()
  if self.CurChargeBarPercent < 0.3333333333333333 then
    local AnimTime = self.WidgetBP.Anim_Energy_B_Release_01:GetEndTime() - 0.01
    self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_B_Release_01, AnimTime)
    self.WidgetBP.NS_UIFX_BRelease_01:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if self.CurChargeBarPercent < 0.6666666666666666 then
    local AnimTime = self.WidgetBP.Anim_Energy_B_Release_02:GetEndTime() - 0.01
    self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_B_Release_02, AnimTime)
    self.WidgetBP.NS_UIFX_BRelease_02:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if self.CurChargeBarPercent < 1 then
    local AnimTime = self.WidgetBP.Anim_Energy_B_Release_03:GetEndTime() - 0.01
    self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_B_Release_03, AnimTime)
    self.WidgetBP.NS_UIFX_BRelease_03:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self.bFirstPercent = true
  local AnimTime = self.WidgetBP.Anim_Energy_B_Change_04:GetEndTime() - 0.01
  self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_B_Change_04, AnimTime)
  self.ReleaseStep = 0
end

function c_UMG_Lisa_StatusBar_V2:OnHidden()
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
  end
end

function c_UMG_Lisa_StatusBar_V2:UpdateEnergyInfoByTick(UpdateUIInfoParamTab, TickDeltaTime)
  if nil ~= UpdateUIInfoParamTab[1] and nil ~= UpdateUIInfoParamTab[2] and 0 ~= UpdateUIInfoParamTab[2] then
    local BarPercent = UpdateUIInfoParamTab[1] / UpdateUIInfoParamTab[2]
    self:UpdateSkillBarState(BarPercent, TickDeltaTime)
  end
  if nil ~= UpdateUIInfoParamTab[3] and nil ~= UpdateUIInfoParamTab[4] and 0 ~= UpdateUIInfoParamTab[4] then
    local BarPercent = UpdateUIInfoParamTab[3] / UpdateUIInfoParamTab[4]
    self:UpdateChargeBarState(BarPercent, TickDeltaTime)
  end
end

function c_UMG_Lisa_StatusBar_V2:UpdateSkillBarState(percent, deltaTime)
  if 1 == self.CurSkillBarPercent and percent < 1 then
    self:StopAnimation("Anim_Energy_A_Full")
    self:PlayAnimation("Anim_Energy_A_Release")
  elseif self.CurSkillBarPercent < 1 and 1 == percent then
    self:StopAnimation("Anim_Energy_A_Release")
    self:PlayAnimation("Anim_Energy_A_Full")
  end
  local curPer, delayPer = self.SkillDelayController:UpdatePercent(percent, deltaTime)
  self:SetWidgetLuaBindingValue("ProgressBar_A02_Percent", delayPer)
  self:SetWidgetLuaBindingValue("ProgressBar_A01_Percent", curPer)
  if self.HLAMat then
    local left, right = 0.01, 0
    local matPer = curPer * (1 - left - right) + left
    self.HLAMat:SetScalarParameterValue("Percent", matPer)
  end
  if percent > 0 and percent < 1 and curPer ~= delayPer then
    self:SetWidgetLuaBindingValue("Img_Highlight_A_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Img_Highlight_A_Visibility", UE.ESlateVisibility.Collapsed)
  end
  self.CurSkillBarPercent = percent
end

function c_UMG_Lisa_StatusBar_V2:CheckIsTutorialChange(percent)
  if 0 == self.CurChargeBarPercent then
    return false
  end
  if 0 ~= percent then
    return false
  end
  _SP.Logger.LogFormat("c_UMG_Lisa_StatusBar_V2:CheckIsTutorialChange self.ReleaseStep %d", self.ReleaseStep)
  if 0 == self.ReleaseStep then
    return true
  end
  if 1 == self.CurChargeBarPercent then
    return true
  end
  if percent < self.CurChargeBarPercent and 0 ~= (self.CurChargeBarPercent - percent) % 0.3333333333333333 then
    return true
  end
  return false
end

function c_UMG_Lisa_StatusBar_V2:UpdateChargeBarState(percent, deltaTime)
  if self.bFirstPercent then
    self.bFirstPercent = false
    self.CurChargeBarPercent = percent
    return
  end
  if self:CheckIsTutorialChange(percent) then
    if percent < 0.3333333333333333 then
      local AnimTime = self.WidgetBP.Anim_Energy_B_Release_01:GetEndTime() - 0.01
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_B_Release_01, AnimTime)
      self.WidgetBP.NS_UIFX_BRelease_01:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if percent < 0.6666666666666666 then
      local AnimTime = self.WidgetBP.Anim_Energy_B_Release_02:GetEndTime() - 0.01
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_B_Release_02, AnimTime)
      self.WidgetBP.NS_UIFX_BRelease_02:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if percent < 1 then
      local AnimTime = self.WidgetBP.Anim_Energy_B_Release_03:GetEndTime() - 0.01
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_B_Release_03, AnimTime)
      self.WidgetBP.NS_UIFX_BRelease_03:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  else
    if self.CurChargeBarPercent >= 0.3333333333333333 and percent < 0.3333333333333333 then
      self:StopAnimation("Anim_Energy_B_Full_01")
      self:PlayAnimation("Anim_Energy_B_Release_01")
      self.WidgetBP.NS_UIFX_BRelease_01:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    elseif self.CurChargeBarPercent < 0.3333333333333333 and percent >= 0.3333333333333333 then
      self:StopAnimation("Anim_Energy_B_Release_01")
      self:PlayAnimation("Anim_Energy_B_Full_01")
    end
    if self.CurChargeBarPercent >= 0.6666666666666666 and percent < 0.6666666666666666 then
      self:StopAnimation("Anim_Energy_B_Full_02")
      self:PlayAnimation("Anim_Energy_B_Release_02")
      self.WidgetBP.NS_UIFX_BRelease_02:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    elseif self.CurChargeBarPercent < 0.6666666666666666 and percent >= 0.6666666666666666 then
      self:StopAnimation("Anim_Energy_B_Release_02")
      self:PlayAnimation("Anim_Energy_B_Full_02")
    end
    if self.CurChargeBarPercent >= 1 and percent < 1 then
      self:StopAnimation("Anim_Energy_B_Full_03")
      self:PlayAnimation("Anim_Energy_B_Release_03")
      self.WidgetBP.NS_UIFX_BRelease_03:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    elseif self.CurChargeBarPercent < 1 and percent >= 1 then
      self:StopAnimation("Anim_Energy_B_Release_03")
      self:PlayAnimation("Anim_Energy_B_Full_03")
    end
  end
  local curPer, delayPer = self.ChargeDelayController:UpdatePercent(percent, deltaTime)
  local curPer1, curPer2, curPer3 = self:GetAllocatedPercent(curPer)
  local delayPer1, delayPer2, delayPer3 = self:GetAllocatedPercent(delayPer)
  self:SetWidgetLuaBindingValue("ProgressBar2_B01_Percent", delayPer1)
  self:SetWidgetLuaBindingValue("ProgressBar1_B01_Percent", curPer1)
  self:SetWidgetLuaBindingValue("ProgressBar2_B02_Percent", delayPer2)
  self:SetWidgetLuaBindingValue("ProgressBar1_B02_Percent", curPer2)
  self:SetWidgetLuaBindingValue("ProgressBar2_B03_Percent", delayPer3)
  self:SetWidgetLuaBindingValue("ProgressBar1_B03_Percent", curPer3)
  if percent > 0 and percent < 0.3333333333333333 and curPer ~= delayPer then
    if self.HLB1Mat then
      local left, right = 0.03, 0
      local matPer = curPer1 * (1 - left - right) + left
      self.HLB1Mat:SetScalarParameterValue("Percent", matPer)
    end
    self:SetWidgetLuaBindingValue("Img_Highlight_B_1_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Img_Highlight_B_1_Visibility", UE.ESlateVisibility.Collapsed)
  end
  if percent > 0.3333333333333333 and percent < 0.6666666666666666 and curPer ~= delayPer then
    if self.HLB2Mat then
      local left, right = 0.03, 0
      local matPer = curPer2 * (1 - left - right) + left
      self.HLB2Mat:SetScalarParameterValue("Percent", matPer)
    end
    self:SetWidgetLuaBindingValue("Img_Highlight_B_2_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Img_Highlight_B_2_Visibility", UE.ESlateVisibility.Collapsed)
  end
  if percent > 0.6666666666666666 and percent < 1 and curPer ~= delayPer then
    if self.HLB3Mat then
      local left, right = 0.03, 0
      local matPer = curPer3 * (1 - left - right) + left
      self.HLB3Mat:SetScalarParameterValue("Percent", matPer)
    end
    self:SetWidgetLuaBindingValue("Img_Highlight_B_3_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Img_Highlight_B_3_Visibility", UE.ESlateVisibility.Collapsed)
  end
  self.CurChargeBarPercent = percent
end

function c_UMG_Lisa_StatusBar_V2:UpdateChargeStep(Step)
  if self.ReleaseStep == Step then
    return
  end
  _SP.Logger.LogFormat("c_UMG_Lisa_StatusBar_V2:UpdateChargeStep Step %d", Step)
  self.ReleaseStep = Step
  self:StopAnimation("Anim_Energy_B_Change_01")
  self:StopAnimation("Anim_Energy_B_Change_02")
  self:StopAnimation("Anim_Energy_B_Change_03")
  self:StopAnimation("Anim_Energy_B_Change_04")
  if Step >= 1 and Step <= 3 then
    self:PlayAnimation("Anim_Energy_B_Change_0" .. Step)
  else
    self:PlayAnimation("Anim_Energy_B_Change_04")
  end
end

function c_UMG_Lisa_StatusBar_V2:GetAllocatedPercent(totalPer)
  if totalPer < 0.3333333333333333 then
    return totalPer * 3, 0, 0
  elseif totalPer < 0.6666666666666666 then
    return 1, totalPer * 3 - 1, 0
  else
    return 1, 1, totalPer * 3 - 2
  end
end

return c_UMG_Lisa_StatusBar_V2
