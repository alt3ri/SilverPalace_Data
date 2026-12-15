local c_UMG_Alf_StatusBar = _SP.MakeClass("Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIBase/Controller/c_UMG_Base_StatusBar")

function c_UMG_Alf_StatusBar:OnInitialize()
  self.Super.Super:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    EnergyBarSGVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EnergyBarFTVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EnergyBarValRecovery = _SP.CommonDefine.WidgetLuaBindingType.float,
    EnergyBarKeyTipsVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Key_StrafeSkill = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EnergyBarVal = _SP.CommonDefine.WidgetLuaBindingType.float,
    EnergyBarFTVal = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  self:SetVMDefaultValue()
  self.CurWeaponIndex = -1
  self.CurSGBarPercent = nil
  self.CurSGBarPercentPre = nil
  self.CurSGBarPercentDelay = false
  self.CurSGIsPlayAnim = false
  self.SGNeedRecoveryAllAnim = false
  self.CurFTBarPercent = nil
  self.SGBarDynMatEfficiency = self.WidgetBP.Fx_Img_Bullet_Bar:GetDynamicMaterial()
  self.FTBarDynMatA = self.WidgetBP.Image_Flamethrower:GetDynamicMaterial()
  self.FTBarDynMatB = self.WidgetBP.Image_Flamethrower_Fire:GetDynamicMaterial()
  self.FTBarDynMatC = self.WidgetBP.Image_Flamethrower_Particle:GetDynamicMaterial()
  self.FTBarDynMatAProcess = self.FTBarDynMatA:K2_GetVectorParameterValue("MaskProcess")
  self.FTBarDynMatBProcess = self.FTBarDynMatB:K2_GetVectorParameterValue("MaskProcess")
  self.FTBarDynMatCProcess = self.FTBarDynMatC:K2_GetVectorParameterValue("MaskProcess")
end

function c_UMG_Alf_StatusBar:SetVMDefaultValue()
  self:SetWidgetLuaBindingValue("EnergyBarSGVisi", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("EnergyBarFTVisi", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("EnergyBarValRecovery", 0)
  self:SetWidgetLuaBindingValue("EnergyBarKeyTipsVisi", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("EnergyBarVal", 0)
  self:SetWidgetLuaBindingValue("EnergyBarFTVal", 0)
end

function c_UMG_Alf_StatusBar:OnUnInitialize()
  self.CurWeaponIndex = -1
  self.CurSGBarPercent = nil
  self.CurSGBarPercentPre = nil
  self.CurSGBarPercentDelay = false
  self.CurSGIsPlayAnim = false
  self.SGNeedRecoveryAllAnim = false
  self.CurFTBarPercent = nil
  self.Super.Super:OnUnInitialize()
end

function c_UMG_Alf_StatusBar:OnShow()
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.RefreshBindKeyState)
  self:RefreshBindKeyState()
  self:SetKeyTipsShow(true)
end

function c_UMG_Alf_StatusBar:OnHidden()
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
  end
  self.CurWeaponIndex = -1
  self.CurSGBarPercent = nil
  self.CurSGBarPercentPre = nil
  self.CurSGBarPercentDelay = false
  self.CurSGIsPlayAnim = false
  self.SGNeedRecoveryAllAnim = false
  self.CurFTBarPercent = nil
end

function c_UMG_Alf_StatusBar:Anim_Energy_consumption_OnAnimationEnd()
  self.CurSGIsPlayAnim = false
end

function c_UMG_Alf_StatusBar:Anim_Energy_Recovery_OnAnimationEnd()
  self.CurSGIsPlayAnim = false
end

function c_UMG_Alf_StatusBar:Anim_Energy_RecoveryAll_OnAnimationEnd()
  self.CurSGIsPlayAnim = false
end

function c_UMG_Alf_StatusBar:UpdateEnergyInfoByTick(UpdateUIInfoParamTab)
  local BarPercent, BarPercent2 = 0, 0
  if nil ~= UpdateUIInfoParamTab[2] and nil ~= UpdateUIInfoParamTab[3] and 0 ~= UpdateUIInfoParamTab[3] then
    BarPercent = UpdateUIInfoParamTab[2] / UpdateUIInfoParamTab[3]
  else
    return
  end
  if nil ~= UpdateUIInfoParamTab[4] and nil ~= UpdateUIInfoParamTab[5] and 0 ~= UpdateUIInfoParamTab[5] then
    BarPercent2 = UpdateUIInfoParamTab[4]
  else
    return
  end
  if 0 == UpdateUIInfoParamTab[1] then
    self:SetWidgetLuaBindingValue("EnergyBarSGVisi", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("EnergyBarFTVisi", UE.ESlateVisibility.Collapsed)
    self:UpdateSGBarState(BarPercent)
  elseif 1 == UpdateUIInfoParamTab[1] then
    self:SetWidgetLuaBindingValue("EnergyBarFTVisi", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("EnergyBarSGVisi", UE.ESlateVisibility.Collapsed)
    self.CurFTBarPercent = BarPercent
    if nil ~= self.CurFTBarPercent then
      self.FTBarDynMatAProcess.G = BarPercent
      self.FTBarDynMatBProcess.R = BarPercent
      self.FTBarDynMatCProcess.R = BarPercent
      self.FTBarDynMatA:SetVectorParameterValue("MaskProcess", self.FTBarDynMatAProcess)
      self.FTBarDynMatB:SetVectorParameterValue("MaskProcess", self.FTBarDynMatBProcess)
      self.FTBarDynMatC:SetVectorParameterValue("MaskProcess", self.FTBarDynMatCProcess)
      self:SetWidgetLuaBindingValue("EnergyBarFTVal", BarPercent)
      self:SetFTBarNiagaraPos(BarPercent)
    end
  else
    self:SetWidgetLuaBindingValue("EnergyBarSGVisi", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("EnergyBarFTVisi", UE.ESlateVisibility.Collapsed)
    self:UpdateSGBarState(BarPercent)
  end
  self:UpdateSGBackBarState(BarPercent2)
  self.CurWeaponIndex = UpdateUIInfoParamTab[1]
end

function c_UMG_Alf_StatusBar:UpdateSGBarState(BarPercent)
  if self.CurSGBarPercent == BarPercent then
    local isPlayRecoveryAnim = self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Anim_Energy_Recovery)
    if isPlayRecoveryAnim then
      self.WidgetBP:StopAnimation("Anim_Energy_Recovery")
      self:SetWidgetLuaBindingValue("EnergyBarValRecovery", BarPercent)
      self.CurSGBarPercent = BarPercent
      self.CurSGBarPercentPre = BarPercent
      self.CurSGBarPercentDelay = false
      self.CurSGIsPlayAnim = false
      return
    end
  end
  if self.CurSGBarPercent == nil then
    self.CurSGBarPercent = BarPercent
    self.CurSGBarPercentPre = BarPercent
    self:SetWidgetLuaBindingValue("EnergyBarVal", self.CurSGBarPercent)
    self:SetWidgetLuaBindingValue("EnergyBarValRecovery", self.CurSGBarPercent)
    return
  end
  if self.CurSGBarPercentPre ~= BarPercent then
    self.CurSGIsPlayAnim = false
  end
  if not self.CurSGBarPercentDelay then
    self.CurSGBarPercentDelay = true
    self.CurSGIsPlayAnim = true
    if BarPercent > self.CurSGBarPercent then
      self:SetWidgetLuaBindingValue("EnergyBarValRecovery", BarPercent)
      if self.CurSGBarPercent < 1 and 1 == BarPercent then
        self:PlayAnimation("Anim_Energy_Recovery")
        self.needRecoveryAllAnim = true
      else
        self:PlayAnimation("Anim_Energy_Recovery")
      end
    elseif BarPercent < self.CurSGBarPercent then
      self:SetWidgetLuaBindingValue("EnergyBarVal", BarPercent)
      self:SetWidgetLuaBindingValue("EnergyBarValRecovery", 0)
      self.SGBarDynMatEfficiency:SetScalarParameterValue("Percent", 0.985 * self.CurSGBarPercent + 0.015)
      self.SGBarDynMatEfficiency:SetScalarParameterValue("Percent2", 0.985 * BarPercent - 0.025)
      self:PlayAnimation("Anim_Energy_consumption")
    end
    self.CurSGBarPercentPre = BarPercent
  elseif not self.CurSGIsPlayAnim then
    self.CurSGBarPercentDelay = false
    self.SGBarDynMatEfficiency:SetScalarParameterValue("Percent", 0)
    self.SGBarDynMatEfficiency:SetScalarParameterValue("Percent2", 0)
    self:SetWidgetLuaBindingValue("EnergyBarVal", self.CurSGBarPercentPre)
    self:SetWidgetLuaBindingValue("EnergyBarValRecovery", self.CurSGBarPercentPre)
    self.CurSGBarPercent = self.CurSGBarPercentPre
    if self.needRecoveryAllAnim then
      self.CurSGIsPlayAnim = true
      self:PlayAnimation("Anim_Energy_RecoveryAll")
      self.needRecoveryAllAnim = false
    end
  end
end

function c_UMG_Alf_StatusBar:UpdateSGBackBarState(BarPercent)
  if not self.preBackAmmoCount then
    self.preBackAmmoCount = 0
  end
  if BarPercent > self.preBackAmmoCount then
    for i = self.preBackAmmoCount + 1, BarPercent do
      local widget = self.WidgetBP["Alf_Bullet_" .. i]
      widget:StopAnimation(widget.Anim_Energy_Consumption)
      widget:PlayAnimation(widget.Anim_Energy_Recovery)
    end
    self.preBackAmmoCount = BarPercent
  elseif BarPercent < self.preBackAmmoCount then
    for i = BarPercent + 1, self.preBackAmmoCount do
      local widget = self.WidgetBP["Alf_Bullet_" .. i]
      widget:StopAnimation(widget.Anim_Energy_Recovery)
      widget:PlayAnimation(widget.Anim_Energy_Consumption)
    end
    self.preBackAmmoCount = BarPercent
  end
end

function c_UMG_Alf_StatusBar:UpdateFTBarState(CurBarPercent, SetBarPercent)
end

function c_UMG_Alf_StatusBar:SetFTBarNiagaraPos(percent)
  local Slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.NS_UIFX_Fire)
  local Pos = Slot:GetPosition()
  Pos.X = 22 + 263 * percent
  Slot:SetPosition(Pos)
end

function c_UMG_Alf_StatusBar:SetShotGunIsFireFail(isFireFail)
  if isFireFail and self.isFireFail ~= isFireFail and not self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Empty_Switch) then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Empty_Switch)
  end
  self.isFireFail = isFireFail
end

return c_UMG_Alf_StatusBar
