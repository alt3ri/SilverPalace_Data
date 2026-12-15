local c_UMG_Grimm_StatusBar = _SP.MakeClass("Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIBase/Controller/c_UMG_Base_StatusBar")

function c_UMG_Grimm_StatusBar:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_Warining_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Grimm_EnergyBar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Energy_RecoveryBar_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Energy_RecoveryBar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Key_StrafeSkill = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NS_UIFX_Buff_Glow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.Super.Super:OnInitialize()
  self.DelayPercent = 0.01
end

function c_UMG_Grimm_StatusBar:SetVMDefaultValue()
  self.WidgetBinding.Grimm_EnergyBar_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.Img_Warining_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.Energy_RecoveryBar_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.NS_UIFX_Buff_Glow_Visibility = UE.ESlateVisibility.Collapsed
end

function c_UMG_Grimm_StatusBar:OnUnInitialize()
  self.Super.Super:OnUnInitialize()
end

function c_UMG_Grimm_StatusBar:OnShow()
  self:SetVMDefaultValue()
  self.CurBarPercent = nil
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.RefreshBindKeyState)
  self:RefreshBindKeyState()
  self:SetKeyTipsShow(true)
end

function c_UMG_Grimm_StatusBar:OnHidden()
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
  end
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  self.WidgetBP:StopAllAnimations()
  self.Super.Super:OnHidden()
end

function c_UMG_Grimm_StatusBar:OnCoreTick(DeltaTime)
end

function c_UMG_Grimm_StatusBar:UpdateEnergyInfoByTick(UpdateUIInfoParamTab)
  local BarPercent = 0
  if nil ~= UpdateUIInfoParamTab[1] and nil ~= UpdateUIInfoParamTab[2] and 0 ~= UpdateUIInfoParamTab[2] then
    BarPercent = UpdateUIInfoParamTab[1] / UpdateUIInfoParamTab[2]
  else
    return
  end
  if self.CurBarPercent == BarPercent then
    return
  end
  if 1 == BarPercent then
    self.WidgetBinding.Grimm_EnergyBar_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.Img_Warining_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.Energy_RecoveryBar_Visibility = UE.ESlateVisibility.Collapsed
  else
    self.WidgetBinding.Grimm_EnergyBar_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Img_Warining_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Energy_RecoveryBar_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.Energy_RecoveryBar_Percent = BarPercent
  end
  if nil ~= self.CurBarPercent then
    self:UpdateBarState(self.CurBarPercent, BarPercent)
  end
  self.CurBarPercent = BarPercent
end

function c_UMG_Grimm_StatusBar:UpdateBarState(CurBarPercent, SetBarPercent)
  if CurBarPercent < 1 and SetBarPercent >= 1 then
    self:PlayAnimation("Anim_Energy_RecoveryAll")
  end
  if CurBarPercent > 0 and SetBarPercent <= 0 then
    self:PlayAnimation("Anim_Energy_Emptied")
  end
  if SetBarPercent - CurBarPercent > self.DelayPercent then
    self:SetBuffNiagaraPos(CurBarPercent)
    self.WidgetBinding.NS_UIFX_Buff_Glow_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  else
    self.WidgetBinding.NS_UIFX_Buff_Glow_Visibility = UE.ESlateVisibility.Collapsed
  end
end

function c_UMG_Grimm_StatusBar:SetBuffNiagaraPos(percent)
  local Slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.NS_UIFX_Buff_Glow)
  local EnergySlot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.Energy_RecoveryBar)
  if Slot and EnergySlot then
    local Pos = Slot:GetPosition()
    Pos.X = EnergySlot:GetPosition().X + EnergySlot:GetSize().X * percent
    Slot:SetPosition(Pos)
  end
end

return c_UMG_Grimm_StatusBar
