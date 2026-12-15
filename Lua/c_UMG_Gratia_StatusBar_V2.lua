local c_UMG_Gratia_StatusBar_V2 = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/Controller/c_UMG_Base_StatusBar_V2")
local BarStateTab = {
  Full = 1,
  Recovery = 2,
  Depletion = 3
}

function c_UMG_Gratia_StatusBar_V2:OnInitialize()
  self.Super.Super:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Fx_Img_HighLight_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_Add_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Energy_Bar_Percent = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  self:SetVMDefaultValue()
  self.DelayController = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/Util/lt_StatusBarDelayV2").New(0, 999, 0.2, 10, false)
  self.CurBarPercent = 0
end

function c_UMG_Gratia_StatusBar_V2:SetVMDefaultValue()
  self:SetWidgetLuaBindingValue("Energy_Bar_Percent", 0)
  self:SetWidgetLuaBindingValue("ProgressBar_Add_Percent", 0)
  self:SetWidgetLuaBindingValue("Fx_Img_HighLight_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Gratia_StatusBar_V2:OnUnInitialize()
  if self.DelayController then
    self.DelayController:OnDestruct()
  end
  self.CurBarPercent = 0
  self.Super.Super:OnUnInitialize()
end

function c_UMG_Gratia_StatusBar_V2:OnShow()
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.RefreshBindKeyState)
  self:RefreshBindKeyState()
  self:SetKeyTipsShow(true)
end

function c_UMG_Gratia_StatusBar_V2:OnHidden()
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
  end
end

function c_UMG_Gratia_StatusBar_V2:UpdateEnergyInfoByTick(UpdateUIInfoParamTab, TickDeltaTime)
  local BarPercent = 0
  if nil ~= UpdateUIInfoParamTab[1] and nil ~= UpdateUIInfoParamTab[2] and 0 ~= UpdateUIInfoParamTab[2] then
    BarPercent = UpdateUIInfoParamTab[1] / UpdateUIInfoParamTab[2]
  else
    return
  end
  self:UpdateBarState(BarPercent, TickDeltaTime)
end

function c_UMG_Gratia_StatusBar_V2:UpdateBarState(percent, deltaTime)
  if 1 == self.CurBarPercent and percent < 1 then
    self:StopAnimation("Anim_Energy_Full")
    self:PlayAnimation("Anim_Energy_Release")
  elseif self.CurBarPercent < 1 and 1 == percent then
    self:StopAnimation("Anim_Energy_Release")
    self:PlayAnimation("Anim_Energy_Full")
  end
  local curPer, delayPer = self.DelayController:UpdatePercent(percent, deltaTime)
  self:SetWidgetLuaBindingValue("Energy_Bar_Percent", delayPer)
  self:SetWidgetLuaBindingValue("ProgressBar_Add_Percent", curPer)
  local HLMat = self.WidgetBP.Fx_Img_HighLight:GetDynamicMaterial()
  if HLMat then
    local left, right = 0.01, 0
    local matPer = curPer * (1 - left - right) + left
    HLMat:SetScalarParameterValue("Percent", matPer)
  end
  if percent > 0 and percent < 1 and curPer ~= delayPer then
    self:SetWidgetLuaBindingValue("Fx_Img_HighLight_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Fx_Img_HighLight_Visibility", UE.ESlateVisibility.Collapsed)
  end
  self.CurBarPercent = percent
end

return c_UMG_Gratia_StatusBar_V2
