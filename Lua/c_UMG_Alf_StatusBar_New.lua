local c_UMG_Alf_StatusBar_New = _SP.MakeClass("Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIBase/Controller/c_UMG_Base_StatusBar")

function c_UMG_Alf_StatusBar_New:OnInitialize()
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
end

function c_UMG_Alf_StatusBar_New:SetVMDefaultValue()
  self.WidgetBP.ProgressBar_Alf_Consumption:SetPercent(0)
  self.WidgetBP.ProgressBar_Alf_Recovery:SetPercent(0)
  self.WidgetBP.ProgressBar_Alf:SetPercent(0)
  self.WidgetBP.ProgressBar_Alf_normal:SetPercent(0)
  self.WidgetBP.Flamethrower_1:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_Alf_StatusBar_New:OnUnInitialize()
  self.CurWeaponIndex = -1
  self.CurSGBarPercent = nil
  self.CurSGBarPercentPre = nil
  self.CurSGBarPercentDelay = false
  self.CurSGIsPlayAnim = false
  self.SGNeedRecoveryAllAnim = false
  self.CurFTBarPercent = nil
  self.Super.Super:OnUnInitialize()
end

function c_UMG_Alf_StatusBar_New:OnShow()
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.RefreshBindKeyState)
  self:RefreshBindKeyState()
  self:SetKeyTipsShow(true)
end

function c_UMG_Alf_StatusBar_New:OnHidden()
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

function c_UMG_Alf_StatusBar_New:Anim_Energy_Consumption_OnAnimationEnd()
  self.CurSGIsPlayAnim = false
end

function c_UMG_Alf_StatusBar_New:Anim_Energy_Recovery_OnAnimationEnd()
  self.CurSGIsPlayAnim = false
end

function c_UMG_Alf_StatusBar_New:Anim_Energy_RecoveryAll_OnAnimationEnd()
  self.CurSGIsPlayAnim = false
end

function c_UMG_Alf_StatusBar_New:UpdateEnergyInfoByTick(UpdateUIInfoParamTab)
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
    self.WidgetBP.ProgressBar_Alf_Recovery:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.ProgressBar_Alf:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.ProgressBar_Alf_normal:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Flamethrower_1:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.CanvasPanel_Recovery:SetVisibility(UE.ESlateVisibility.Collapsed)
    self:UpdateSGBarState(BarPercent)
  elseif 1 == UpdateUIInfoParamTab[1] then
    self.WidgetBP.ProgressBar_Alf_Recovery:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.ProgressBar_Alf:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.ProgressBar_Alf_normal:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Flamethrower_1:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.CurFTBarPercent = BarPercent
    if nil ~= self.CurFTBarPercent then
      self.WidgetBP.Flamethrower_Bar_HighLight:SetPercent(BarPercent)
      self.WidgetBP.Flamethrower_Bar:SetPercent(BarPercent)
      self.WidgetBP.Flamethrower_1:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetBP.CanvasPanel_Recovery:SetVisibility(UE.ESlateVisibility.Collapsed)
      self:SetFTBarNiagaraPos(BarPercent)
    end
  else
    self.WidgetBP.ProgressBar_Alf_Recovery:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.ProgressBar_Alf:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.ProgressBar_Alf_normal:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Flamethrower_1:SetVisibility(UE.ESlateVisibility.Collapsed)
    self:UpdateSGBarState(BarPercent)
  end
  self.CurWeaponIndex = UpdateUIInfoParamTab[1]
end

function c_UMG_Alf_StatusBar_New:UpdateSGBarState(BarPercent)
  if self.CurSGBarPercent == BarPercent then
    local isPlayRecoveryAnim = self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Anim_Energy_Recovery)
    if isPlayRecoveryAnim then
      self.WidgetBP:StopAnimation("Anim_Energy_Recovery")
      self.WidgetBP.ProgressBar_Alf_Recovery:SetPercent(BarPercent)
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
    self.WidgetBP.ProgressBar_Alf:SetPercent(self.CurSGBarPercent)
    self.WidgetBP.ProgressBar_Alf_normal:SetPercent(self.CurSGBarPercent)
    self.WidgetBP.ProgressBar_Alf_Recovery:SetPercent(self.CurSGBarPercent)
    return
  end
  if self.CurSGBarPercentPre ~= BarPercent then
    self.CurSGIsPlayAnim = false
  end
  if not self.CurSGBarPercentDelay then
    self.CurSGBarPercentDelay = true
    self.CurSGIsPlayAnim = true
    if BarPercent > self.CurSGBarPercent then
      self.WidgetBP.Fx_Img_Consumption_Highlight:SetPercent(BarPercent)
      self.WidgetBP.Fx_Img_Consumption_Emptylight:SetPercent(BarPercent)
      self.WidgetBP.ProgressBar_Alf:SetPercent(BarPercent)
      if self.CurSGBarPercent < 1 and 1 == BarPercent then
        self:PlayAnimation("Anim_Energy_Recovery")
        self.WidgetBP.CanvasPanel_Recovery:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        self.needRecoveryAllAnim = true
      else
        self:PlayAnimation("Anim_Energy_Recovery")
        self.WidgetBP.CanvasPanel_Recovery:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    elseif BarPercent < self.CurSGBarPercent then
      self.WidgetBP.ProgressBar_Alf:SetPercent(BarPercent)
      self.WidgetBP.CanvasPanel_Recovery:SetVisibility(UE.ESlateVisibility.Collapsed)
      self.WidgetBP.ProgressBar_Alf_Recovery:SetPercent(0)
      self.WidgetBP.CanvasPanel_Recovery:SetVisibility(UE.ESlateVisibility.Collapsed)
      self.WidgetBP.Fx_Img_Consumption_Highlight:SetPercent(0.985 * self.CurSGBarPercent + 0.015)
      self.WidgetBP.Fx_Img_Consumption_Emptylight:SetPercent(0.985 * BarPercent - 0.025)
      self:PlayAnimation("Anim_Energy_Consumption")
    end
    self.CurSGBarPercentPre = BarPercent
  elseif not self.CurSGIsPlayAnim then
    self.CurSGBarPercentDelay = false
    self.WidgetBP.Fx_Img_Consumption_Highlight:SetPercent(0)
    self.WidgetBP.Fx_Img_Consumption_Emptylight:SetPercent(0)
    self.WidgetBP.ProgressBar_Alf:SetPercent(self.CurSGBarPercentPre)
    self.WidgetBP.ProgressBar_Alf_Recovery:SetPercent(self.CurSGBarPercentPre)
    self.CurSGBarPercent = self.CurSGBarPercentPre
    if self.needRecoveryAllAnim then
      self.CurSGIsPlayAnim = true
      self:PlayAnimation("Anim_Energy_RecoveryAll")
      self.needRecoveryAllAnim = false
    end
  end
end

function c_UMG_Alf_StatusBar_New:UpdateFTBarState(CurBarPercent, SetBarPercent)
end

function c_UMG_Alf_StatusBar_New:SetFTBarNiagaraPos(percent)
  local Slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.NS_UIFX_Alf_Flamethrower_Fire)
  local Pos = Slot:GetPosition()
  Pos.X = 22 + 263 * percent
  Slot:SetPosition(Pos)
end

function c_UMG_Alf_StatusBar_New:SetShotGunIsFireFail(isFireFail)
  if isFireFail and self.isFireFail ~= isFireFail and not self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Empty_Switch) then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Empty_Switch)
  end
  self.isFireFail = isFireFail
end

return c_UMG_Alf_StatusBar_New
