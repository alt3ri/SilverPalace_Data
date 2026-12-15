local c_UMG_Cynthia_StatusBar = _SP.MakeClass("Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIBase/Controller/c_UMG_Base_StatusBar")
local BarStateTab = {
  Full = 1,
  RecoveryUnderCursorPosPer = 2,
  RecoveryUpCursorPosPer = 3,
  DepletionUnderCursorPosPer = 4,
  DepletionUpCursorPosPer = 5
}

function c_UMG_Cynthia_StatusBar:OnInitialize()
  self.Super.Super:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    EnergyBarKeyTipsVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Key_StrafeSkill = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Key_StrafeSkill_2 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EnergyBarVal = _SP.CommonDefine.WidgetLuaBindingType.float,
    EnergyBarVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    DarkEnergyBarVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:SetVMDefaultValue()
  self.BarRecoveryDynMat = self.WidgetBP.Image_Recovery:GetDynamicMaterial()
  self.BarRecoveryHDynMat = self.WidgetBP.Image_Recovery_Highlight:GetDynamicMaterial()
  self.CurBarPercent = nil
  self.IsNoChangeBar = true
  self.CurBarState = BarStateTab.Full
  self.CursorPosPer = 0.6
end

function c_UMG_Cynthia_StatusBar:SetVMDefaultValue()
  self:SetWidgetLuaBindingValue("EnergyBarVal", 0)
  self:SetWidgetLuaBindingValue("EnergyBarVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("DarkEnergyBarVisi", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Cynthia_StatusBar:OnUnInitialize()
  self.BarRecoveryDynMat = nil
  self.BarRecoveryHDynMat = nil
  self.CurBarState = BarStateTab.Full
  self.Super.Super:OnUnInitialize()
end

function c_UMG_Cynthia_StatusBar:OnShow()
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.RefreshBindKeyState)
  self:RefreshBindKeyState()
  self:SetKeyTipsShow(true)
end

function c_UMG_Cynthia_StatusBar:OnHidden()
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
  end
  local AnimNameTab = {
    "Anim_Energy_RecoveryAll",
    "Anim_Energy_Recovery"
  }
  for _, AnimName in pairs(AnimNameTab) do
    local IsPlaying = self.WidgetBP:IsAnimationPlaying(self.WidgetBP[AnimName])
    if IsPlaying then
      self.WidgetBP:StopAnimation(AnimName)
    end
  end
  self.Super.Super:OnHidden()
end

function c_UMG_Cynthia_StatusBar:UpdateEnergyInfoByTick(UpdateUIInfoParamTab)
  local BarPercent = 0
  if nil ~= UpdateUIInfoParamTab[1] and nil ~= UpdateUIInfoParamTab[2] and 0 ~= UpdateUIInfoParamTab[2] then
    BarPercent = UpdateUIInfoParamTab[1] / UpdateUIInfoParamTab[2]
  else
    return
  end
  if self.CurBarPercent == BarPercent then
    return
  end
  if nil ~= self.CurBarPercent then
    self:UpdateBarState(self.CurBarPercent, BarPercent)
  elseif 1 == BarPercent then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Energy_Loop, 0, 0)
    self.WidgetBP.NS_UIFX_Loop:ActivateSystem(true)
  end
  self.CurBarPercent = BarPercent
  self:SetWidgetLuaBindingValue("EnergyBarVal", BarPercent)
  if self.CurBarPercent >= self.CursorPosPer then
    self:SetWidgetLuaBindingValue("EnergyBarVisi", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("DarkEnergyBarVisi", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("EnergyBarVisi", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("DarkEnergyBarVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_Cynthia_StatusBar:UpdateBarState(CurBarPercent, SetBarPercent)
  local BarState = self.CurBarState
  if 1 == SetBarPercent then
    BarState = BarStateTab.Full
  elseif CurBarPercent < SetBarPercent then
    if SetBarPercent >= self.CursorPosPer then
      BarState = BarStateTab.RecoveryUpCursorPosPer
    else
      BarState = BarStateTab.RecoveryUnderCursorPosPer
    end
  elseif SetBarPercent < CurBarPercent then
    if SetBarPercent >= self.CursorPosPer then
      BarState = BarStateTab.DepletionUpCursorPosPer
    else
      BarState = BarStateTab.DepletionUnderCursorPosPer
    end
  end
  if self.CurBarState == BarStateTab.Full then
    if BarState == BarStateTab.DepletionUpCursorPosPer then
      _SP.Logger.LogFormat("c_UMG_Cynthia_StatusBar:UpdateBarStateState Full 2 DepletionUpCursorPosPer")
      self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Energy_RecoveryAll)
      self.WidgetBP:StopAnimation(self.WidgetBP.Energy_Loop)
      self.WidgetBP.NS_UIFX_Loop:DeactivateSystem()
    end
    if BarState == BarStateTab.DepletionUnderCursorPosPer then
      _SP.Logger.LogFormat("c_UMG_Cynthia_StatusBar:UpdateBarStateState Full 2 DepletionUnderCursorPosPer")
      self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Energy_RecoveryAll)
      self.WidgetBP:StopAnimation(self.WidgetBP.Energy_Loop)
      self.WidgetBP.NS_UIFX_Loop:DeactivateSystem()
      self.WidgetBP:PlayAnimation(self.WidgetBP.Reset2)
    end
    self.CurBarState = BarState
  elseif self.CurBarState == BarStateTab.RecoveryUnderCursorPosPer then
    if BarState == BarStateTab.RecoveryUpCursorPosPer then
      _SP.Logger.LogFormat("c_UMG_Cynthia_StatusBar:UpdateBarStateState RecoveryUnderCursorPosPer 2 RecoveryUpCursorPosPer")
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Recovery)
      self.WidgetBP.NS_UIFX_Recovery:ActivateSystem(true)
    end
    if BarState == BarStateTab.DepletionUnderCursorPosPer then
      _SP.Logger.LogFormat("c_UMG_Cynthia_StatusBar:UpdateBarStateState RecoveryUnderCursorPosPer 2 DepletionUnderCursorPosPer")
    end
    if BarState == BarStateTab.Full then
      _SP.Logger.LogFormat("c_UMG_Cynthia_StatusBar:UpdateBarStateState RecoveryUnderCursorPosPer 2 Full")
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Recovery)
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_RecoveryAll)
      self.WidgetBP.NS_UIFX_RecoveryAll:ActivateSystem(true)
      self.WidgetBP:PlayAnimation(self.WidgetBP.Energy_Loop, 0, 0)
      self.WidgetBP.NS_UIFX_Loop:ActivateSystem(true)
    end
    self.CurBarState = BarState
  elseif self.CurBarState == BarStateTab.RecoveryUpCursorPosPer then
    if BarState == BarStateTab.Full then
      _SP.Logger.LogFormat("c_UMG_Cynthia_StatusBar:UpdateBarStateState RecoveryUpCursorPosPer 2 Full")
      self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Energy_Recovery)
      self.WidgetBP.NS_UIFX_Recovery:DeactivateSystem()
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_RecoveryAll)
      self.WidgetBP.NS_UIFX_RecoveryAll:ActivateSystem(true)
      self.WidgetBP:PlayAnimation(self.WidgetBP.Energy_Loop, 0, 0)
      self.WidgetBP.NS_UIFX_Loop:ActivateSystem(true)
    end
    if BarState == BarStateTab.DepletionUpCursorPosPer then
      _SP.Logger.LogFormat("c_UMG_Cynthia_StatusBar:UpdateBarStateState RecoveryUpCursorPosPer 2 DepletionUpCursorPosPer")
      self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Energy_Recovery)
      self.WidgetBP.NS_UIFX_Recovery:DeactivateSystem()
    end
    if BarState == BarStateTab.DepletionUnderCursorPosPer then
      _SP.Logger.LogFormat("c_UMG_Cynthia_StatusBar:UpdateBarStateState RecoveryUpCursorPosPer 2 DepletionUnderCursorPosPer")
      self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Energy_Recovery)
      self.WidgetBP.NS_UIFX_Recovery:DeactivateSystem()
      self.WidgetBP:PlayAnimation(self.WidgetBP.Reset2)
    end
    self.CurBarState = BarState
  elseif self.CurBarState == BarStateTab.DepletionUpCursorPosPer then
    if BarState == BarStateTab.DepletionUnderCursorPosPer then
      _SP.Logger.LogFormat("c_UMG_Cynthia_StatusBar:UpdateBarStateState DepletionUpCursorPosPer 2 DepletionUnderCursorPosPer")
      self.WidgetBP:PlayAnimation(self.WidgetBP.Reset2)
    end
    if BarState == BarStateTab.Full then
      _SP.Logger.LogFormat("c_UMG_Cynthia_StatusBar:UpdateBarStateState DepletionUpCursorPosPer 2 Full")
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_RecoveryAll)
      self.WidgetBP.NS_UIFX_RecoveryAll:ActivateSystem(true)
      self.WidgetBP:PlayAnimation(self.WidgetBP.Energy_Loop, 0, 0)
      self.WidgetBP.NS_UIFX_Loop:ActivateSystem(true)
    end
    self.CurBarState = BarState
  elseif self.CurBarState == BarStateTab.DepletionUnderCursorPosPer then
    if BarState == BarStateTab.RecoveryUnderCursorPosPer then
      _SP.Logger.LogFormat("c_UMG_Cynthia_StatusBar:UpdateBarStateState DepletionUnderCursorPosPer 2 RecoveryUnderCursorPosPer")
      self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Energy_Recovery)
    end
    if BarState == BarStateTab.RecoveryUpCursorPosPer then
      _SP.Logger.LogFormat("c_UMG_Cynthia_StatusBar:UpdateBarStateState DepletionUnderCursorPosPer 2 RecoveryUpCursorPosPer")
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Recovery)
      self.WidgetBP.NS_UIFX_Recovery:ActivateSystem(true)
      self.WidgetBP:PlayAnimation(self.WidgetBP.Energy_Loop, 0, 0)
      self.WidgetBP.NS_UIFX_Loop:ActivateSystem(true)
    end
    if BarState == BarStateTab.Full then
      _SP.Logger.LogFormat("c_UMG_Cynthia_StatusBar:UpdateBarStateState DepletionUnderCursorPosPer 2 Full")
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Recovery)
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_RecoveryAll)
      self.WidgetBP.NS_UIFX_RecoveryAll:ActivateSystem(true)
      self.WidgetBP:PlayAnimation(self.WidgetBP.Energy_Loop, 0, 0)
      self.WidgetBP.NS_UIFX_Loop:ActivateSystem(true)
    end
    self.CurBarState = BarState
  end
end

function c_UMG_Cynthia_StatusBar:RefreshBindKeyState()
  local GameSettingSubModule = self:GetOtherSubModule("GameSettingSubModule")
  if nil == GameSettingSubModule then
    _SP.Logger.LogWarn("c_UMG_Cynthia_StatusBar:RefreshBindKeyState GameSettingSubModule is nil")
    return
  end
  self:SetWidgetLuaBindingValue("Key_StrafeSkill", self:MatchKeyImg(GameSettingSubModule:GetPlayerMappingCurrentKey("Attack")))
  self:SetWidgetLuaBindingValue("Key_StrafeSkill_2", self:MatchKeyImg(GameSettingSubModule:GetPlayerMappingCurrentKey("StrafeSkill")))
end

function c_UMG_Cynthia_StatusBar:UpdateEnergyCursorPos(CursorPosPer)
  if self.CursorPosPer and self.CursorPosPer == CursorPosPer then
    return
  end
  _SP.Logger.LogFormat("c_UMG_Cynthia_StatusBar:UpdateEnergyCursorPos CursorPosPer:%s", CursorPosPer)
  self.CursorPosPer = CursorPosPer
  local Slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.Overlay_Cursor)
  local Pos = Slot:GetPosition()
  Pos.X = 5 + 265 * CursorPosPer
  Slot:SetPosition(Pos)
end

return c_UMG_Cynthia_StatusBar
