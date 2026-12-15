local c_UMG_Ashley_StatusBar = _SP.MakeClass("Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIBase/Controller/c_UMG_Base_StatusBar")
local AnimationPlayState = {
  Energy_bar_growth = 0,
  Energy_bar_rewind = 0,
  Energy_bar_overheating = 0,
  Energy_bar_overheatingEnd = 0,
  Energy_visual = 0,
  Energy_Hide = 0
}
local OppositeAnimTable = {
  Energy_bar_growth = "Energy_bar_rewind",
  Energy_bar_rewind = "Energy_bar_growth",
  Energy_bar_overheating = "Energy_bar_overheatingEnd",
  Energy_bar_overheatingEnd = "Energy_bar_overheating",
  Energy_visual = "Energy_Hide",
  Energy_Hide = "Energy_visual"
}

function c_UMG_Ashley_StatusBar:OnInitialize()
  self.Super.Super:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Key_StrafeSkill = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EnergyBarKeyTipsVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EnergyBarAVal = _SP.CommonDefine.WidgetLuaBindingType.float,
    EnergyBarCVal = _SP.CommonDefine.WidgetLuaBindingType.float,
    EnergyBarNormalVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EnergyBarOverheatVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EnergyBarFireVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EnergyBarFireTime = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EnergyBarFireFullVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EnergyBarFireGlowVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:SetVMDefaultValue()
  self.EnergyBarSwitcherVal = 0
  self.FireBarSpeed = 20
  self.CurABarPercent = -1
end

function c_UMG_Ashley_StatusBar:SetVMDefaultValue()
  self:SetWidgetLuaBindingValue("EnergyBarAVal", 0)
  self:SetWidgetLuaBindingValue("EnergyBarCVal", 0)
  self:SetWidgetLuaBindingValue("EnergyBarNormalVisi", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("EnergyBarOverheatVisi", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("EnergyBarFireVisi", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("EnergyBarFireTime", 0)
  self:SetWidgetLuaBindingValue("EnergyBarFireFullVisi", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("EnergyBarFireGlowVisi", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Ashley_StatusBar:OnUnInitialize()
  self.Super.Super:OnUnInitialize()
end

function c_UMG_Ashley_StatusBar:OnShow()
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.RefreshBindKeyState)
  self:RefreshBindKeyState()
  self:SetKeyTipsShow(true)
end

function c_UMG_Ashley_StatusBar:OnHidden()
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
  end
  self.CurABarPercent = -1
end

function c_UMG_Ashley_StatusBar:UpdateEnergyInfoByTick(UpdateUIInfoParamTab)
  local BarPercent = 0
  if nil ~= UpdateUIInfoParamTab[3] and nil ~= UpdateUIInfoParamTab[4] and 0 ~= UpdateUIInfoParamTab[4] then
    BarPercent = UpdateUIInfoParamTab[3] / UpdateUIInfoParamTab[4]
  end
  if UpdateUIInfoParamTab[2] then
    if 0 == self.EnergyBarSwitcherVal then
      self.WidgetBP:StopAnimation(self.WidgetBP.Bell_Out)
      self.WidgetBP:PlayAnimation(self.WidgetBP.Bell_In)
      self:SwitchBar(3)
      local ExUIController = self.ViewModel:GetWidgetLuaObject("UMG_SkillExAshley")
      if ExUIController and ExUIController.bIsShow and ExUIController.ActiveExtraEffect then
        ExUIController:ActiveExtraEffect()
      end
    end
    local fireTime = math.ceil(UpdateUIInfoParamTab[3] / 20)
    self.EnergyBarSwitcherVal = 1
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID("EnergyBarBVal", BarPercent)
    self:SetWidgetLuaBindingValue("EnergyBarFireTime", fireTime)
    if 5 == fireTime then
      self.WidgetBP:StopAnimation(self.WidgetBP.Bell_In)
      self.WidgetBP:PlayAnimation(self.WidgetBP.Bell_Overheat_Loop, 0, 0)
    end
    self.WidgetBP.Text_Countdown:SetColorAndOpacity(fireTime > 5 and self.WidgetBP.FireTimeColor[1] or self.WidgetBP.FireTimeColor[2])
  else
    if 1 == self.EnergyBarSwitcherVal then
      self.WidgetBP:StopAnimation(self.WidgetBP.Bell_Overheat_Loop)
      self.WidgetBP:PlayAnimation(self.WidgetBP.Bell_Out)
    end
    self.EnergyBarSwitcherVal = 0
    self:SetWidgetLuaBindingValue("EnergyBarAVal", BarPercent)
    if UpdateUIInfoParamTab[1] then
      if 0 == self.ViewModel.EnergyBarALightOpacity then
        self.ViewModel:SetWidgetLuaBindingValueNoControllerID("EnergyBarALightOpacity", 1)
      end
      self:SwitchBar(2)
    else
      if 1 == self.ViewModel.EnergyBarALightOpacity then
        self.ViewModel:SetWidgetLuaBindingValueNoControllerID("EnergyBarALightOpacity", 0)
      end
      self:SwitchBar(1)
    end
    self.CurABarPercent = BarPercent
  end
  if nil ~= UpdateUIInfoParamTab[5] and nil ~= UpdateUIInfoParamTab[6] and 0 ~= UpdateUIInfoParamTab[6] then
    local flareSkillPercent = UpdateUIInfoParamTab[5] / UpdateUIInfoParamTab[6]
    self:SetWidgetLuaBindingValue("EnergyBarCVal", flareSkillPercent)
    self:SetWidgetLuaBindingValue("EnergyBarFireFullVisi", flareSkillPercent >= 1 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    self:SetFireNiagaraPos(flareSkillPercent)
  end
end

function c_UMG_Ashley_StatusBar:SetFireNiagaraPos(percent)
  local Slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.NS_UIFX_Overheat_Glow)
  local Pos = Slot:GetPosition()
  Pos.X = -14 + 271 * percent
  Slot:SetPosition(Pos)
  if percent > 0.08 and percent < 1 then
    self:SetWidgetLuaBindingValue("EnergyBarFireGlowVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("EnergyBarFireGlowVisi", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Ashley_StatusBar:SwitchBar(Index)
  self:SetWidgetLuaBindingValue("EnergyBarNormalVisi", 1 == Index and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("EnergyBarOverheatVisi", 2 == Index and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("EnergyBarFireVisi", 3 == Index and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_Ashley_StatusBar:PlayAnimationByName(AnimationName)
  if 1 == AnimationPlayState[AnimationName] then
    return
  end
  local OppositeAnimName = OppositeAnimTable[AnimationName]
  if nil ~= OppositeAnimName then
    local IsPlaying = self.WidgetBP:IsAnimationPlaying(self.WidgetBP[OppositeAnimName])
    if IsPlaying then
      self.WidgetBP:StopAnimation(self.WidgetBP[OppositeAnimName])
    end
    AnimationPlayState[OppositeAnimName] = 0
  end
  AnimationPlayState[AnimationName] = 1
  if self.CurABarPercent >= 0 then
    self.WidgetBP:PlayAnimation(self.WidgetBP[AnimationName])
  else
    local AnimTime = self.WidgetBP[AnimationName]:GetEndTime() - 0.01
    self.WidgetBP:PlayAnimation(self.WidgetBP[AnimationName], AnimTime)
  end
end

function c_UMG_Ashley_StatusBar:SetFireBarSpeed(speedValue)
  if self.FireBarSpeed == speedValue then
    return
  end
  self.FireBarSpeed = speedValue
end

function c_UMG_Ashley_StatusBar:SetIsFireFail(isFireFail)
  if isFireFail and self.isFireFail ~= isFireFail and not self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Waring_Switch) then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Waring_Switch)
  end
  self.isFireFail = isFireFail
end

return c_UMG_Ashley_StatusBar
