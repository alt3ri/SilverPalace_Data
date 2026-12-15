local c_UMG_Default_StatusBar_V2 = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SM_SkillsUIBase/Controller/c_UMG_Base_StatusBar")

function c_UMG_Default_StatusBar_V2:OnInitialize()
  self.Super.Super:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    EnergyBarVal = _SP.CommonDefine.WidgetLuaBindingType.float,
    EnergyBarRecoveryOpa = _SP.CommonDefine.WidgetLuaBindingType.float,
    EnergyBarBaseOpa = _SP.CommonDefine.WidgetLuaBindingType.float,
    EnergyBarWhiteBevelVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Key_StrafeSkill = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EnergyBarKeyTipsVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.BarDynMat1 = self.WidgetBP.Halo_of_light:GetDynamicMaterial()
  self.CurBarPercent = nil
  if self.BarDynMat1 then
    self.BarDynMat1:SetScalarParameterValue("Direction", 0)
  end
end

function c_UMG_Default_StatusBar_V2:SetVMDefaultValue()
  self:SetWidgetLuaBindingValue("EnergyBarVal", 0)
  self:SetWidgetLuaBindingValue("EnergyBarRecoveryOpa", 0)
  self:SetWidgetLuaBindingValue("EnergyBarBaseOpa", 1)
  self:SetWidgetLuaBindingValue("EnergyBarWhiteBevelVisi", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_Default_StatusBar_V2:OnUnInitialize()
  self.BarDynMat1 = nil
  self.Super.Super:OnUnInitialize()
end

function c_UMG_Default_StatusBar_V2:OnShow()
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.RefreshBindKeyState)
  self:RefreshBindKeyState()
  self:SetKeyTipsShow(true)
  if self.BarDynMat1 then
    local LinearColor = UE.FLinearColor(0, 0, 0, 0)
    self.WidgetBP.Halo_of_light:SetColorAndOpacity(LinearColor)
  end
end

function c_UMG_Default_StatusBar_V2:OnHidden()
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
  end
  self.CurBarPercent = nil
end

function c_UMG_Default_StatusBar_V2:UpdateEnergyInfoByTick(UpdateUIInfoParamTab)
  if not self.BarDynMat1 then
    return
  end
  local BarPercent = 0
  if nil ~= UpdateUIInfoParamTab[1] and nil ~= UpdateUIInfoParamTab[2] and 0 ~= UpdateUIInfoParamTab[2] then
    BarPercent = UpdateUIInfoParamTab[1] / UpdateUIInfoParamTab[2]
  else
    return
  end
  if self.CurBarPercent == BarPercent then
    return
  end
  if self.CurBarPercent then
    if BarPercent < 0.05 and 1 ~= self.ViewModel.EnergyBarRecoveryOpa then
      local IsPlaying = self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Skill_full)
      if IsPlaying then
        local AnimTime = self.WidgetBP.Skill_full:GetEndTime() - 0.01
        self.WidgetBP:PlayAnimation(self.WidgetBP.Skill_full, AnimTime)
      end
      self.WidgetBP:PlayAnimation(self.WidgetBP.Skill_deplete)
      self:SetWidgetLuaBindingValue("EnergyBarBaseOpa", 0)
      self:SetWidgetLuaBindingValue("EnergyBarRecoveryOpa", 1)
    elseif 1 == BarPercent then
      self.WidgetBP:PlayAnimation(self.WidgetBP.Skill_full)
      self:SetWidgetLuaBindingValue("EnergyBarBaseOpa", 1)
      self:SetWidgetLuaBindingValue("EnergyBarRecoveryOpa", 0)
    end
  elseif 1 == BarPercent then
    self:SetWidgetLuaBindingValue("EnergyBarBaseOpa", 1)
    self:SetWidgetLuaBindingValue("EnergyBarRecoveryOpa", 0)
  else
    self:SetWidgetLuaBindingValue("EnergyBarBaseOpa", 0)
    self:SetWidgetLuaBindingValue("EnergyBarRecoveryOpa", 1)
  end
  if 1 == BarPercent then
    self:SetWidgetLuaBindingValue("EnergyBarWhiteBevelVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("EnergyBarWhiteBevelVisi", UE.ESlateVisibility.Collapsed)
  end
  self.CurBarPercent = BarPercent
  self:SetWidgetLuaBindingValue("EnergyBarVal", self.CurBarPercent)
end

return c_UMG_Default_StatusBar_V2
