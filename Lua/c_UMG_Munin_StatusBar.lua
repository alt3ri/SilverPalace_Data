local c_UMG_Munin_StatusBar = _SP.MakeClass("Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIBase/Controller/c_UMG_Base_StatusBar")

function c_UMG_Munin_StatusBar:OnInitialize()
  self.Super.Super:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Key_StrafeSkill = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EnergyBarKeyTipsVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EnergyBarSVal = _SP.CommonDefine.WidgetLuaBindingType.float,
    EnergyBarVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    DarkEnergyBarVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:SetVMDefaultValue()
  self.BarDynMat1 = self.WidgetBP.EnergyN_Bar_LocalLight:GetDynamicMaterial()
  self.BarDynMat1:SetScalarParameterValue("Direction", 0)
  self.BarDynMat1:SetScalarParameterValue("Percent", 0)
  self.BarDynMat1:SetScalarParameterValue("Percent2", 0)
  self.BarBynMat_EnergyBarAVal = self.WidgetBP.EnergyN_Bar:GetDynamicMaterial()
  self.BarBynMat_EnergyBarAVal:SetScalarParameterValue("Direction", 0)
  self.BarBynMat_EnergyBarADVal = self.WidgetBP.EnergyN_Bar_Dark:GetDynamicMaterial()
  self.BarBynMat_EnergyBarADVal:SetScalarParameterValue("Direction", 0)
  self.BarBynMat_EnergyBarBVal = self.WidgetBP.EnergyN_Recovery:GetDynamicMaterial()
  self.BarBynMat_EnergyBarBVal:SetScalarParameterValue("Direction", 0)
  self.CurBarPercent = nil
  self.CurBarPercentPre = nil
  self.CurSpecialBarPercent = nil
  self.CurBarPercentDelay = false
  self.CurIsPlayAnim = false
  self.isShowCrosshair = false
  self.needRecoveryAllAnim = false
end

function c_UMG_Munin_StatusBar:SetVMDefaultValue()
  self:SetWidgetLuaBindingValue("EnergyBarSVal", 0)
  self:SetWidgetLuaBindingValue("EnergyBarVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("DarkEnergyBarVisi", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Munin_StatusBar:OnUnInitialize()
  self.BarDynMat1 = nil
  self.BarBynMat_EnergyBarAVal = nil
  self.BarBynMat_EnergyBarADVal = nil
  self.BarBynMat_EnergyBarBVal = nil
  self.Super.Super:OnUnInitialize()
end

function c_UMG_Munin_StatusBar:OnShow()
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.RefreshBindKeyState)
  self:RefreshBindKeyState()
  self:SetKeyTipsShow(true)
end

function c_UMG_Munin_StatusBar:OnHidden()
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
  end
  self.CurBarPercent = nil
  self.CurBarPercentPre = nil
  self.CurSpecialBarPercent = nil
  self.CurBarPercentDelay = false
  self.CurIsPlayAnim = false
  self.isShowCrosshair = false
end

function c_UMG_Munin_StatusBar:Anim_Energy_consumption_OnAnimationEnd()
  self.CurIsPlayAnim = false
end

function c_UMG_Munin_StatusBar:Anim_Energy_Recovery_OnAnimationEnd()
  self.CurIsPlayAnim = false
end

function c_UMG_Munin_StatusBar:Anim_Energy_RecoveryAll_OnAnimationEnd()
  self.CurIsPlayAnim = false
end

function c_UMG_Munin_StatusBar:UpdateEnergyInfoByTick(UpdateUIInfoParamTab)
  if not self.BarDynMat1 then
    return
  end
  if nil ~= UpdateUIInfoParamTab[1] and nil ~= UpdateUIInfoParamTab[2] and 0 ~= UpdateUIInfoParamTab[2] then
    self:UpdateEnergyDetail(UpdateUIInfoParamTab[1] / UpdateUIInfoParamTab[2])
  end
  if nil ~= UpdateUIInfoParamTab[3] and nil ~= UpdateUIInfoParamTab[4] and 0 ~= UpdateUIInfoParamTab[4] then
    self:UpdateSpeicalEnergyDetail(UpdateUIInfoParamTab[3] / UpdateUIInfoParamTab[4])
  end
end

function c_UMG_Munin_StatusBar:UpdateEnergyDetail(BarPercent)
  if self.CurBarPercent == BarPercent then
    return
  end
  if self.CurBarPercent == nil then
    self.CurBarPercent = BarPercent
    self.CurBarPercentPre = BarPercent
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID("EnergyBarAVal", self.CurBarPercent)
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID("EnergyBarBVal", self.CurBarPercent)
    self.BarBynMat_EnergyBarAVal:SetScalarParameterValue("Percent", self.CurBarPercent)
    self.BarBynMat_EnergyBarADVal:SetScalarParameterValue("Percent", self.CurBarPercent)
    self.BarBynMat_EnergyBarBVal:SetScalarParameterValue("Percent", self.CurBarPercent)
    if self.CurBarPercent >= 0.42857142857142855 then
      self:SetWidgetLuaBindingValue("EnergyBarVisi", UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingValue("DarkEnergyBarVisi", UE.ESlateVisibility.Collapsed)
    else
      self:SetWidgetLuaBindingValue("EnergyBarVisi", UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue("DarkEnergyBarVisi", UE.ESlateVisibility.SelfHitTestInvisible)
    end
    return
  end
  if self.CurBarPercentPre ~= BarPercent then
    self.CurIsPlayAnim = false
  end
  if not self.CurBarPercentDelay then
    self.CurBarPercentDelay = true
    self.CurIsPlayAnim = true
    if BarPercent > self.CurBarPercent then
      self.ViewModel:SetWidgetLuaBindingValueNoControllerID("EnergyBarBVal", BarPercent)
      self.BarBynMat_EnergyBarBVal:SetScalarParameterValue("Percent", BarPercent)
      if self.CurBarPercent < 1 and 1 == BarPercent then
        self:PlayAnimation("Anim_Energy_Recovery")
        self.needRecoveryAllAnim = true
      else
        self:PlayAnimation("Anim_Energy_Recovery")
      end
    else
      self.ViewModel:SetWidgetLuaBindingValueNoControllerID("EnergyBarAVal", BarPercent)
      self.ViewModel:SetWidgetLuaBindingValueNoControllerID("EnergyBarBVal", 0)
      self.BarBynMat_EnergyBarAVal:SetScalarParameterValue("Percent", BarPercent)
      self.BarBynMat_EnergyBarADVal:SetScalarParameterValue("Percent", BarPercent)
      self.BarBynMat_EnergyBarBVal:SetScalarParameterValue("Percent", 0)
      self.BarDynMat1:SetScalarParameterValue("Percent", self.CurBarPercent + 0.025)
      self.BarDynMat1:SetScalarParameterValue("Percent2", BarPercent - 0.025)
      self:PlayAnimation("Anim_Energy_consumption")
    end
    self.CurBarPercentPre = BarPercent
  elseif not self.CurIsPlayAnim then
    self.CurBarPercentDelay = false
    self.BarDynMat1:SetScalarParameterValue("Percent", 0)
    self.BarDynMat1:SetScalarParameterValue("Percent2", 0)
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID("EnergyBarAVal", self.CurBarPercentPre)
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID("EnergyBarBVal", self.CurBarPercentPre)
    self.BarBynMat_EnergyBarAVal:SetScalarParameterValue("Percent", self.CurBarPercentPre)
    self.BarBynMat_EnergyBarADVal:SetScalarParameterValue("Percent", self.CurBarPercentPre)
    self.BarBynMat_EnergyBarBVal:SetScalarParameterValue("Percent", self.CurBarPercentPre)
    self.CurBarPercent = self.CurBarPercentPre
    if self.needRecoveryAllAnim then
      self.CurIsPlayAnim = true
      self:PlayAnimation("Anim_Energy_RecoveryAll")
      self.needRecoveryAllAnim = false
    end
  end
  if self.CurBarPercent >= 0.42857142857142855 then
    self:SetWidgetLuaBindingValue("EnergyBarVisi", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("DarkEnergyBarVisi", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("EnergyBarVisi", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("DarkEnergyBarVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_Munin_StatusBar:UpdateSpeicalEnergyDetail(BarPercent)
  if not self.CurSpecialBarPercent then
    self.CurSpecialBarPercent = BarPercent
    self:SetWidgetLuaBindingValue("EnergyBarSVal", BarPercent)
    if BarPercent >= 1 then
      local AnimTime = self.WidgetBP.StrengthenEnergy_Max:GetEndTime() - 0.01
      self:PlayAnimation("StrengthenEnergy_Max", AnimTime)
    else
      local AnimTime = self.WidgetBP.StrengthenEnergy_End:GetEndTime() - 0.01
      self:PlayAnimation("StrengthenEnergy_End", AnimTime)
    end
    return
  end
  if self.CurSpecialBarPercent == BarPercent then
    return
  end
  if BarPercent > self.CurSpecialBarPercent and BarPercent >= 1 then
    self:StopAnimation("StrengthenEnergy_End")
    self:PlayAnimation("StrengthenEnergy_Max")
  elseif self.CurSpecialBarPercent >= 1 and BarPercent < self.CurSpecialBarPercent then
    self:StopAnimation("StrengthenEnergy_Start")
    self:PlayAnimation("StrengthenEnergy_End")
  end
  self:SetWidgetLuaBindingValue("EnergyBarSVal", BarPercent)
  self.CurSpecialBarPercent = BarPercent
end

function c_UMG_Munin_StatusBar:CheckShowStrengthen(bShowCrosshair)
  if bShowCrosshair then
    if not self.isShowCrosshair and self.CurSpecialBarPercent >= 1 then
      self:StopAnimation("StrengthenEnergy_Max")
      self:PlayAnimation("StrengthenEnergy_Start")
      self.isShowCrosshair = true
    end
  else
    self.isShowCrosshair = false
  end
end

return c_UMG_Munin_StatusBar
