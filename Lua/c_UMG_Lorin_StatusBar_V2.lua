local c_UMG_Lorin_StatusBar_V2 = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/Controller/c_UMG_Base_StatusBar_V2")
local BarStateTab = {
  Full = 1,
  Recovery = 2,
  Depletion = 3
}
local DelayPercent = 0.01

function c_UMG_Lorin_StatusBar_V2:OnInitialize()
  self.Super.Super:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Key_StrafeSkill = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EnergyBarKeyTipsVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EmptyEffectOpac = _SP.CommonDefine.WidgetLuaBindingType.float,
    EnergyBarVal = _SP.CommonDefine.WidgetLuaBindingType.float,
    EnergyBarValCur = _SP.CommonDefine.WidgetLuaBindingType.float,
    EnergyBarBasicOpac = _SP.CommonDefine.WidgetLuaBindingType.float,
    NS_UIFX_Buff_Glow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:SetVMDefaultValue()
  self.CurBarPercent = nil
  self.CurBarPercentDelay = nil
  self.IsNoChangeBar = true
  self.CurBarState = BarStateTab.Full
end

function c_UMG_Lorin_StatusBar_V2:SetVMDefaultValue()
  self:SetWidgetLuaBindingValue("EnergyBarBasicOpac", 1)
  self:SetWidgetLuaBindingValue("EmptyEffectOpac", 0)
  self:SetWidgetLuaBindingValue("EnergyBarVal", 0)
  self:SetWidgetLuaBindingValue("EnergyBarValCur", 0)
  self:SetWidgetLuaBindingValue("NS_UIFX_Buff_Glow_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Lorin_StatusBar_V2:OnUnInitialize()
  self.CurBarState = BarStateTab.Full
  self.Super.Super:OnUnInitialize()
end

function c_UMG_Lorin_StatusBar_V2:OnShow()
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.RefreshBindKeyState)
  self:RefreshBindKeyState()
  self:SetKeyTipsShow(true)
end

function c_UMG_Lorin_StatusBar_V2:OnHidden()
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
  end
  self.CurBarPercent = nil
  self.CurBarPercentDelay = nil
  self.IsNoChangeBar = true
  self.CurBarState = BarStateTab.Full
  local AnimNameTab = {
    "Anim_Energy_RecoveryAll",
    "Anim_Energy_Emptied"
  }
  for _, AnimName in pairs(AnimNameTab) do
    local IsPlaying = self.WidgetBP:IsAnimationPlaying(self.WidgetBP[AnimName])
    if IsPlaying then
      self.WidgetBP:StopAnimation(AnimName)
    end
  end
end

function c_UMG_Lorin_StatusBar_V2:UpdateEnergyInfoByTick(UpdateUIInfoParamTab)
  local BarPercent = 0
  if nil ~= UpdateUIInfoParamTab[1] and nil ~= UpdateUIInfoParamTab[2] and 0 ~= UpdateUIInfoParamTab[2] then
    BarPercent = UpdateUIInfoParamTab[1] / UpdateUIInfoParamTab[2]
  else
    return
  end
  if self.CurBarPercentDelay == BarPercent then
    return
  end
  if nil ~= self.CurBarPercent then
    self.CurBarPercentDelay = BarPercent < 1 and self.CurBarPercentDelay + DelayPercent or BarPercent
    self:UpdateBarState(self.CurBarPercentDelay, BarPercent)
    self.CurBarPercentDelay = BarPercent > self.CurBarPercentDelay and self.CurBarPercentDelay or BarPercent
    self.CurBarPercent = BarPercent
    self:SetWidgetLuaBindingValue("EnergyBarVal", self.CurBarPercent)
    self:SetWidgetLuaBindingValue("EnergyBarValCur", self.CurBarPercentDelay)
  else
    self.CurBarPercentDelay = BarPercent
    self.CurBarPercent = BarPercent
    self:SetWidgetLuaBindingValue("EnergyBarVal", self.CurBarPercent)
    self:SetWidgetLuaBindingValue("EnergyBarValCur", self.CurBarPercentDelay)
  end
  if 1 == self.CurBarPercentDelay then
    self:SetWidgetLuaBindingValue("EnergyBarBasicOpac", 0)
  else
    self:SetWidgetLuaBindingValue("EnergyBarBasicOpac", 1)
  end
end

function c_UMG_Lorin_StatusBar_V2:UpdateBarState(CurBarPercent, SetBarPercent)
  local BarState = self.CurBarState
  if 1 == CurBarPercent then
    BarState = BarStateTab.Full
  elseif CurBarPercent < SetBarPercent + DelayPercent then
    BarState = BarStateTab.Recovery
  elseif SetBarPercent < 0.05 and CurBarPercent > 0.5 then
    BarState = BarStateTab.Depletion
  end
  if SetBarPercent - CurBarPercent > DelayPercent then
    self:SetBuffNiagaraPos(CurBarPercent)
    self:SetWidgetLuaBindingValue("NS_UIFX_Buff_Glow_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("NS_UIFX_Buff_Glow_Visibility", UE.ESlateVisibility.Collapsed)
  end
  if self.CurBarState == BarStateTab.Full then
    if BarState == BarStateTab.Depletion then
      self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Energy_RecoveryAll)
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Emptied)
    end
    self.CurBarState = BarState
  elseif self.CurBarState == BarStateTab.Recovery then
    if BarState == BarStateTab.Full then
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_RecoveryAll)
    end
    self.CurBarState = BarState
  elseif self.CurBarState == BarStateTab.Depletion then
    if BarState == BarStateTab.Recovery then
    end
    self.CurBarState = BarState
  end
end

function c_UMG_Lorin_StatusBar_V2:SetBuffNiagaraPos(percent)
  local Slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.NS_UIFX_Buff_Glow)
  local Pos = Slot:GetPosition()
  Pos.X = -130 + 265 * percent
  Slot:SetPosition(Pos)
end

return c_UMG_Lorin_StatusBar_V2
