local c_UMG_Argos_StatusBar_V2 = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/Controller/c_UMG_Base_StatusBar_V2")
local BarStateTab = {
  Full = 1,
  Recovery = 2,
  DepletionDelay = 3,
  Depletion = 4
}
local DelayPercent = 0.05

function c_UMG_Argos_StatusBar_V2:OnInitialize()
  self.Super.Super:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    EnergyBarBasicOpac = _SP.CommonDefine.WidgetLuaBindingType.float,
    Key_StrafeSkill = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EnergyBarKeyTipsVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EnergyBarVal = _SP.CommonDefine.WidgetLuaBindingType.float,
    DelayEnergyBarVal = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  self:SetVMDefaultValue()
  self.CurBarPercent = nil
  self.IsNoChangeBar = true
  self.CurBarState = BarStateTab.Full
  self.DelayBarPercent = 1
  if self.BarCursorDynMat then
    self.BarCursorDynMat:SetScalarParameterValue("Direction", 0)
  end
end

function c_UMG_Argos_StatusBar_V2:SetVMDefaultValue()
  self:SetWidgetLuaBindingValue("EnergyBarBasicOpac", 0)
  self:SetWidgetLuaBindingValue("EnergyBarVal", 0)
  self:SetWidgetLuaBindingValue("DelayEnergyBarVal", 0)
end

function c_UMG_Argos_StatusBar_V2:OnUnInitialize()
  self.CurBarState = BarStateTab.Full
  self.DelayBarPercent = 1
  self.Super.Super:OnUnInitialize()
end

function c_UMG_Argos_StatusBar_V2:OnShow()
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.RefreshBindKeyState)
  self:RefreshBindKeyState()
  self:SetKeyTipsShow(true)
end

function c_UMG_Argos_StatusBar_V2:OnHidden()
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
  end
  self.CurBarPercent = nil
  self.IsNoChangeBar = true
  self.CurBarState = BarStateTab.Full
  local AnimNameTab = {
    "AN_Skill_Recovery",
    "AN_Skill_Delay",
    "AN_Skill_Full"
  }
  for _, AnimName in pairs(AnimNameTab) do
    local IsPlaying = self.WidgetBP:IsAnimationPlaying(self.WidgetBP[AnimName])
    if IsPlaying then
      self.WidgetBP:StopAnimation(AnimName)
    end
  end
end

function c_UMG_Argos_StatusBar_V2:UpdateEnergyInfoByTick(UpdateUIInfoParamTab)
  local BarPercent = 0
  if nil ~= UpdateUIInfoParamTab[1] and nil ~= UpdateUIInfoParamTab[2] and 0 ~= UpdateUIInfoParamTab[2] then
    BarPercent = UpdateUIInfoParamTab[1] / UpdateUIInfoParamTab[2]
  else
    return
  end
  if self.CurBarPercent == BarPercent then
    if self.DelayBarPercent > self.CurBarPercent then
      self.DelayBarPercent = self.DelayBarPercent - DelayPercent
    end
    if self.BarDelayDynMat then
      self.BarDelayDynMat:SetScalarParameterValue("Percent", self.DelayBarPercent)
    end
    return
  end
  if nil ~= self.CurBarPercent then
    self:UpdateBarState(self.CurBarPercent, BarPercent)
  end
  self.CurBarPercent = BarPercent
  self:SetWidgetLuaBindingValue("EnergyBarVal", BarPercent)
  self:SetWidgetLuaBindingValue("DelayEnergyBarVal", self.DelayBarPercent)
  if 1 == self.CurBarPercent then
    self:SetWidgetLuaBindingValue("EnergyBarBasicOpac", 1)
  else
    self:SetWidgetLuaBindingValue("EnergyBarBasicOpac", 0)
  end
end

function c_UMG_Argos_StatusBar_V2:UpdateBarState(CurBarPercent, SetBarPercent)
  local BarState = self.CurBarState
  if 1 == SetBarPercent then
    BarState = BarStateTab.Full
    self.DelayBarPercent = 1
  elseif CurBarPercent < SetBarPercent then
    BarState = BarStateTab.Recovery
    if SetBarPercent > 0.55 then
    end
    if CurBarPercent < self.DelayBarPercent then
      self.DelayBarPercent = self.DelayBarPercent - DelayPercent
    end
  else
    if SetBarPercent < 0.55 and CurBarPercent > 0.9 then
      BarState = BarStateTab.DepletionDelay
    elseif SetBarPercent < 0.1 and CurBarPercent > 0.5 then
      BarState = BarStateTab.Depletion
    end
    if CurBarPercent < self.DelayBarPercent then
      self.DelayBarPercent = self.DelayBarPercent - DelayPercent
    end
  end
  if self.CurBarState == BarStateTab.Full then
    if BarState == BarStateTab.DepletionDelay then
      self.WidgetBP:StopAnimation(self.WidgetBP.AN_Skill_Full)
      self.WidgetBP:PlayAnimation(self.WidgetBP.AN_Skill_Delay)
    end
    self.CurBarState = BarState
  elseif self.CurBarState == BarStateTab.Recovery then
    if BarState == BarStateTab.Full then
      self.WidgetBP:PlayAnimation(self.WidgetBP.AN_Skill_Full)
    end
    self.CurBarState = BarState
  elseif self.CurBarState == BarStateTab.DepletionDelay then
    if BarState == BarStateTab.Depletion then
    end
    self.CurBarState = BarState
  elseif self.CurBarState == BarStateTab.Depletion then
    if BarState == BarStateTab.Recovery then
      self.WidgetBP:PlayAnimation(self.WidgetBP.AN_Skill_Recovery)
    end
    self.CurBarState = BarState
  end
end

return c_UMG_Argos_StatusBar_V2
