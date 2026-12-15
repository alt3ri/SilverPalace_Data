local c_UMG_Cynthia_StatusBar_New = _SP.MakeClass("Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIBase/Controller/c_UMG_Base_StatusBar")
local BarStateTab = {
  Full = 1,
  Recovery = 2,
  Depletion = 3
}

function c_UMG_Cynthia_StatusBar_New:OnInitialize()
  self.Super.Super:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ProgressBar_Cynthia_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    HorizontalBox_AddEffect_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorizontalBox_SubEffect_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Fx_ProgressBar_Cynthia_Half_Percent = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  self:SetVMDefaultValue()
  self:ResetData()
end

function c_UMG_Cynthia_StatusBar_New:SetVMDefaultValue()
  self:SetWidgetLuaBindingValue("EnergyBarVal", 0)
  self:SetWidgetLuaBindingValue("EnergyBarVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("DarkEnergyBarVisi", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Cynthia_StatusBar_New:OnUnInitialize()
  self.BarRecoveryDynMat = nil
  self.BarRecoveryHDynMat = nil
  self.CurBarState = nil
  self.Super.Super:OnUnInitialize()
end

function c_UMG_Cynthia_StatusBar_New:OnShow()
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.RefreshBindKeyState)
  self:RefreshBindKeyState()
  self:SetKeyTipsShow(true)
  self:ResetData()
end

function c_UMG_Cynthia_StatusBar_New:OnHidden()
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
  end
  self:ResetData()
  self.Super.Super:OnHidden()
end

function c_UMG_Cynthia_StatusBar_New:ResetData()
  self.CurBarPercent = nil
  self.LastBarPercent = nil
  self.CurBarState = nil
  self.CursorPosPer = 0.6
  self.TargetBarPercent = 0
  self.DisplayBarPercent = nil
  self.BarTransitionSpeed = 0.5
  self.BarChangeThreshold = 0.2
  self.bIsInUltimateState = false
  self.bIsInButteryflyLoop = false
  self:StopAnimation("Butterfly_Loop")
end

function c_UMG_Cynthia_StatusBar_New:UpdateEnergyInfoByTick(UpdateUIInfoParamTab, bIsInUltimateState)
  local BarPercent = 0
  if nil ~= UpdateUIInfoParamTab[1] and nil ~= UpdateUIInfoParamTab[2] and 0 ~= UpdateUIInfoParamTab[2] then
    BarPercent = UpdateUIInfoParamTab[1] / UpdateUIInfoParamTab[2]
  else
    return
  end
  if nil == self.DisplayBarPercent then
    self.DisplayBarPercent = BarPercent
    self.TargetBarPercent = BarPercent
  end
  local targetChanged = false
  if math.abs(BarPercent - self.TargetBarPercent) > 0.001 then
    self.TargetBarPercent = BarPercent
    targetChanged = true
  end
  local changeDiff = math.abs(self.TargetBarPercent - self.DisplayBarPercent)
  if targetChanged and changeDiff > self.BarChangeThreshold then
    self:_UpdateBarSmoothly()
  elseif changeDiff < 0.001 then
    self.DisplayBarPercent = self.TargetBarPercent
  elseif changeDiff > 0 then
    self:_UpdateBarSmoothly()
  end
  if self.LastBarPercent and self.LastBarPercent < self.CursorPosPer and self.DisplayBarPercent >= self.CursorPosPer then
    self:PlayAnimation("Anim_Energy_Half")
  end
  if self.LastBarPercent and self.LastBarPercent < 0.99 and self.DisplayBarPercent >= 0.99 then
    self:PlayAnimation("Anim_Energy_RecoveryAll")
  elseif self.LastBarPercent and self.LastBarPercent > 0.01 and self.DisplayBarPercent <= 0.01 then
    self:PlayAnimation("Anim_Energy_Empty")
  end
  self:TryPlayEnergyLoopAnim(self.DisplayBarPercent)
  if self.DisplayBarPercent >= self.CursorPosPer and not self.bIsInButteryflyLoop then
    self:PlayAnimation("Butterfly_Loop")
    self.bIsInButteryflyLoop = true
  elseif self.DisplayBarPercent < self.CursorPosPer and self.bIsInButteryflyLoop then
    self:StopAnimation("Butterfly_Loop")
    if self.WidgetBP.Butterfly_Loop then
      self.WidgetBP:PlayAnimationTimeRange(self.WidgetBP.Butterfly_Loop, self.WidgetBP.Butterfly_Loop:GetEndTime() - 0.02, 0, 1, UE.EUMGSequencePlayMode.Reverse)
    end
    self.bIsInButteryflyLoop = false
  end
  if nil ~= self.CurBarPercent then
    self:UpdateBarStateAnim(self.CurBarPercent, self.DisplayBarPercent)
  end
  self:SetWidgetLuaBindingValue("ProgressBar_Cynthia_Percent", self.DisplayBarPercent)
  self:SetSpacerPercent(self.WidgetBP.Spacer_AddEffectLeft, self.WidgetBP.Spacer_AddEffectRight, self.DisplayBarPercent)
  self:SetSpacerPercent(self.WidgetBP.Spacer_SubEffectLeft, self.WidgetBP.Spacer_SubEffectRight, self.DisplayBarPercent)
  if bIsInUltimateState ~= self.bIsInUltimateState then
    if bIsInUltimateState then
      if not self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Anim_Moon_In) then
        self:StopAnimation("Anim_Moon_Out")
        self:PlayAnimation("Anim_Moon_In")
      end
    elseif not self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Anim_Moon_Out) then
      self:StopAnimation("Anim_Moon_In")
      self:PlayAnimation("Anim_Moon_Out")
    end
  end
  self.LastBarPercent = self.CurBarPercent
  self.CurBarPercent = self.DisplayBarPercent
  self.bIsInUltimateState = bIsInUltimateState
end

function c_UMG_Cynthia_StatusBar_New:TryPlayEnergyLoopAnim(BarPercent)
  if BarPercent >= self.CursorPosPer then
    if not self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Energy_Loop) then
      self:StopAnimation("Base_Loop")
      self:PlayAnimation("Energy_Loop", 0, 0)
    end
  elseif not self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Base_Loop) then
    self:StopAnimation("Energy_Loop")
    self:PlayAnimation("Base_Loop", 0, 0)
  end
end

function c_UMG_Cynthia_StatusBar_New:_UpdateBarSmoothly()
  if self.DisplayBarPercent == nil then
    return
  end
  local currentPercent = self.DisplayBarPercent
  local targetPercent = self.TargetBarPercent
  local diff = targetPercent - currentPercent
  if math.abs(diff) < 0.001 then
    self.DisplayBarPercent = targetPercent
    return
  end
  local step = math.abs(diff) * self.BarTransitionSpeed
  if diff > 0 then
    self.DisplayBarPercent = math.min(currentPercent + step, targetPercent)
  else
    self.DisplayBarPercent = math.max(currentPercent - step, targetPercent)
  end
end

function c_UMG_Cynthia_StatusBar_New:UpdateBarStateAnim(CurBarPercent, SetBarPercent)
  local BarState = self.CurBarState
  if SetBarPercent >= 0.99 then
    BarState = BarStateTab.Full
  elseif CurBarPercent < SetBarPercent then
    BarState = BarStateTab.Recovery
  elseif SetBarPercent < CurBarPercent then
    BarState = BarStateTab.Depletion
  end
  if self.CurBarState and self.CurBarState == BarState then
    return
  end
  self:SetWidgetLuaBindingValue("HorizontalBox_AddEffect_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("HorizontalBox_SubEffect_Visibility", UE.ESlateVisibility.Collapsed)
  if BarState == BarStateTab.Recovery then
    self:SetWidgetLuaBindingValue("HorizontalBox_AddEffect_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  elseif BarState == BarStateTab.Depletion then
    self:SetWidgetLuaBindingValue("HorizontalBox_SubEffect_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self.CurBarState = BarState
end

function c_UMG_Cynthia_StatusBar_New:RefreshBindKeyState()
  local GameSettingSubModule = self:GetOtherSubModule("GameSettingSubModule")
  if nil == GameSettingSubModule then
    _SP.Logger.LogWarn("c_UMG_Cynthia_StatusBar_New:RefreshBindKeyState GameSettingSubModule is nil")
    return
  end
  self:SetWidgetLuaBindingValue("Key_StrafeSkill", self:MatchKeyImg(GameSettingSubModule:GetPlayerMappingCurrentKey("Attack")))
  self:SetWidgetLuaBindingValue("Key_StrafeSkill_2", self:MatchKeyImg(GameSettingSubModule:GetPlayerMappingCurrentKey("StrafeSkill")))
end

function c_UMG_Cynthia_StatusBar_New:UpdateEnergyCursorPos(CursorPosPer)
  if self.CursorPosPer and self.CursorPosPer == CursorPosPer then
    return
  end
  self:SetWidgetLuaBindingValue("Fx_ProgressBar_Cynthia_Half_Percent", CursorPosPer)
  self:SetSpacerPercent(self.WidgetBP.Spacer_CursorLeft, self.WidgetBP.Spacer_CursorRight, CursorPosPer)
  self.CursorPosPer = CursorPosPer
end

function c_UMG_Cynthia_StatusBar_New:SetSpacerPercent(spacerLeft, spacerRight, percent)
  if not spacerLeft then
    return
  end
  if not spacerRight then
    return
  end
  percent = percent or 0
  local SlotLeft = UE.UWidgetLayoutLibrary.SlotAsHorizontalBoxSlot(spacerLeft)
  local SlotRight = UE.UWidgetLayoutLibrary.SlotAsHorizontalBoxSlot(spacerRight)
  if SlotLeft and SlotRight then
    local LeftSize = UE.FSlateChildSize()
    LeftSize.Value = percent
    LeftSize.SizeRule = UE.ESlateSizeRule.Fill
    SlotLeft:SetSize(LeftSize)
    local RightSize = UE.FSlateChildSize()
    RightSize.Value = 1 - percent
    RightSize.SizeRule = UE.ESlateSizeRule.Fill
    SlotRight:SetSize(RightSize)
  end
end

return c_UMG_Cynthia_StatusBar_New
