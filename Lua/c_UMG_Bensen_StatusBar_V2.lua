local c_UMG_Bensen_StatusBar_V2 = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/Controller/c_UMG_Base_StatusBar_V2")
local CheckLongPressTime = 0.3
local SkillID = {
  ShortPress1 = 15084001,
  ShortPress2 = 15084005,
  ShortPress3 = 15084006,
  LongPress = 15084004
}
local Energy2AnimPercent = 0.3

function c_UMG_Bensen_StatusBar_V2:OnInitialize()
  self.Super.Super:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.CurEnergy1BarPercent = nil
  self.CursorPosPer = 0.6
  local Energy1AddCount = self.WidgetBP.Energy1AddCount or 30
  local Energy2AddCount = self.WidgetBP.Energy2AddCount or 10
  self.DelayController1 = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/Util/lt_StatusBarDelayV2").New(0, 15081001, 0.2, Energy1AddCount, false)
  self.DelayController2 = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/Util/lt_StatusBarDelayV2").New(0, 15081002, 0.2, Energy2AddCount, false)
  if self.WidgetBP and self.WidgetBP.Fx_Img_BarHighlight then
    self.HighLightMat = self.WidgetBP.Fx_Img_BarHighlight:GetDynamicMaterial()
  end
  self.PrintColor = UE.FLinearColor(0, 1, 0, 1)
end

function c_UMG_Bensen_StatusBar_V2:OnUnInitialize()
  self.BarRecoveryDynMat = nil
  self.BarRecoveryHDynMat = nil
  self.Super.Super:OnUnInitialize()
  if self.DelayController1 then
    self.DelayController1:OnDestruct()
  end
  if self.DelayController2 then
    self.DelayController2:OnDestruct()
  end
end

function c_UMG_Bensen_StatusBar_V2:OnShow()
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.RefreshBindKeyState)
  self:RefreshBindKeyState()
  self:SetKeyTipsShow(true)
  self:PlayAnimation("Anim_Eye_Loop", 0, 0)
  self:PlayAnimation("Anim_Wing_Loop", 0, 0)
  self:BindInputEvent()
  self:ResetData()
end

function c_UMG_Bensen_StatusBar_V2:OnHidden()
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
  end
  self:UnbindInputEvent()
  self:ResetData()
  self.Super.Super:OnHidden()
end

function c_UMG_Bensen_StatusBar_V2:ResetData()
  self.CurEnergy1BarPercent = nil
  self.CurEnergy2BarPercent = nil
  self.CharacterInfo = nil
  self.bIsPlayerPressedE = false
  self.PressedETime = 0
  self.bCanReleaseTap = false
  self.bCanReleaseHold = false
  self.bIsCheckHoldEnergy = false
  self.bIsInLongPressSkill = false
end

function c_UMG_Bensen_StatusBar_V2:UpdateEnergyInfoByTick(UpdateUIInfoParamTab, TickDeltaTime, CharacterInfo)
  if not CharacterInfo then
    return
  end
  local bCanReleaseTap = CharacterInfo:GetBensenCanReleaseTapSkill()
  local bCanReleaseHold = CharacterInfo:GetBensenCanReleaseHoldSkill()
  local bIsInLongPressSkill = CharacterInfo:IsPlayerCastingSkill(SkillID.LongPress, false)
  local Energy1BarPercent = 0
  local Energy2BarPercent = 0
  if nil ~= UpdateUIInfoParamTab[1] and nil ~= UpdateUIInfoParamTab[2] and 0 ~= UpdateUIInfoParamTab[2] then
    Energy1BarPercent = UpdateUIInfoParamTab[1] / UpdateUIInfoParamTab[2]
  else
    return
  end
  if nil ~= UpdateUIInfoParamTab[3] and nil ~= UpdateUIInfoParamTab[4] and 0 ~= UpdateUIInfoParamTab[4] then
    Energy2BarPercent = UpdateUIInfoParamTab[3] / UpdateUIInfoParamTab[4]
  else
    return
  end
  if not self.CurEnergy1BarPercent or not self.CurEnergy2BarPercent then
    self.DelayController1.DelayPercent = Energy1BarPercent
    self.DelayController1.CurPercent = Energy1BarPercent
    self.DelayController2.DelayPercent = Energy2BarPercent
    self.DelayController2.CurPercent = Energy2BarPercent
    self.CurEnergy1BarPercent = Energy1BarPercent
    self.CurEnergy2BarPercent = Energy2BarPercent
    self.WidgetBP.ProgressBar_Normal:SetPercent(Energy1BarPercent)
    self.WidgetBP.ProgressBar_Delay:SetPercent(Energy1BarPercent)
    self.WidgetBP.ProgressBar_PetNormal:SetPercent(Energy2BarPercent)
    self.WidgetBP.ProgressBar_PetDelay:SetPercent(Energy2BarPercent)
    if Energy1BarPercent >= 0.99 then
      self:PlayAnimation("Anim_Energy_AFull", self.WidgetBP.Anim_Energy_AFull:GetEndTime() - 0.02)
    else
      self.WidgetBP:PlayAnimationTimeRange(self.WidgetBP.Anim_Energy_AFull, self.WidgetBP.Anim_Energy_AFull:GetEndTime() - 0.02, 0, 1, UE.EUMGSequencePlayMode.Reverse)
    end
    if Energy1BarPercent >= 0.5 then
      self:PlayAnimation("Anim_ProgressBar_Color", self.WidgetBP.Anim_ProgressBar_Color:GetEndTime() - 0.02)
    else
      self.WidgetBP:PlayAnimationTimeRange(self.WidgetBP.Anim_ProgressBar_Color, self.WidgetBP.Anim_ProgressBar_Color:GetEndTime() - 0.02, 0, 1, UE.EUMGSequencePlayMode.Reverse)
    end
    if Energy2BarPercent >= 0.99 then
      self:PlayAnimation("Anim_Energy_BFull", self.WidgetBP.Anim_Energy_BFull:GetEndTime() - 0.02)
    else
      self.WidgetBP:PlayAnimationTimeRange(self.WidgetBP.Anim_Energy_BFull, self.WidgetBP.Anim_Energy_BFull:GetEndTime() - 0.02, 0, 1, UE.EUMGSequencePlayMode.Reverse)
    end
    if Energy2BarPercent <= 0 then
      self:PlayAnimation("Anim_Eye_Change", self.WidgetBP.Anim_Eye_Change:GetEndTime() - 0.02)
    else
      self.WidgetBP:PlayAnimationTimeRange(self.WidgetBP.Anim_Eye_Change, self.WidgetBP.Anim_Eye_Change:GetEndTime() - 0.02, 0, 1, UE.EUMGSequencePlayMode.Reverse)
    end
    if Energy2BarPercent >= Energy2AnimPercent then
      self:PlayAnimation("Anim_Wing_Color", self.WidgetBP.Anim_Wing_Color:GetEndTime() - 0.02)
    else
      self.WidgetBP:PlayAnimationTimeRange(self.WidgetBP.Anim_Wing_Color, self.WidgetBP.Anim_Wing_Color:GetEndTime() - 0.02, 0, 1, UE.EUMGSequencePlayMode.Reverse)
    end
    return
  end
  self:UpdateAnimation(Energy1BarPercent, Energy2BarPercent, CharacterInfo)
  local curPer, delayPer = self.DelayController1:UpdatePercent(Energy1BarPercent, TickDeltaTime)
  if Energy1BarPercent > 0 and Energy1BarPercent < 1 and curPer ~= delayPer then
    if self.WidgetBP.Fx_Img_BarHighlight then
      self.WidgetBP.Fx_Img_BarHighlight:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    if self.HighLightMat then
      self.HighLightMat:SetScalarParameterValue("Percent", Energy1BarPercent)
    end
  elseif self.WidgetBP.Fx_Img_BarHighlight then
    self.WidgetBP.Fx_Img_BarHighlight:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self.WidgetBP.ProgressBar_Normal:SetPercent(delayPer)
  self.WidgetBP.ProgressBar_Delay:SetPercent(curPer)
  curPer, delayPer = self.DelayController2:UpdatePercent(Energy2BarPercent, TickDeltaTime)
  self.WidgetBP.ProgressBar_PetNormal:SetPercent(delayPer)
  self.WidgetBP.ProgressBar_PetDelay:SetPercent(curPer)
  if self.bIsPlayerPressedE and not self.bIsCheckHoldEnergy then
    self.PressedETime = self.PressedETime + TickDeltaTime
    if self.PressedETime >= CheckLongPressTime then
      if not bCanReleaseHold then
        self:PlayAnimation("Anim_Energy_BEmpty")
      end
      self.bIsCheckHoldEnergy = true
    end
  end
  self.CurEnergy1BarPercent = Energy1BarPercent
  self.CurEnergy2BarPercent = Energy2BarPercent
  self.bCanReleaseTap = bCanReleaseTap
  self.bCanReleaseHold = bCanReleaseHold
  self.bIsInLongPressSkill = bIsInLongPressSkill
  self.CharacterInfo = CharacterInfo
end

function c_UMG_Bensen_StatusBar_V2:UpdateAnimation(Energy1BarPercent, Energy2BarPercent, CharacterInfo)
  if not self.CurEnergy1BarPercent then
    return
  end
  if not self.CurEnergy2BarPercent then
    return
  end
  if not CharacterInfo then
    return
  end
  if Energy1BarPercent > self.CurEnergy1BarPercent then
    if self.CurEnergy1BarPercent < 0.5 and Energy1BarPercent >= 0.5 then
      self:PlayAnimation("Anim_Energy_Half")
      self:PlayAnimation("Anim_ProgressBar_Color")
    end
    if self.CurEnergy1BarPercent < 0.99 and Energy1BarPercent >= 0.99 then
      self:PlayAnimation("Anim_Energy_AFull")
    end
  elseif Energy1BarPercent < self.CurEnergy1BarPercent then
    if CharacterInfo:IsPlayerCastingSkill(SkillID.ShortPress1, false) or CharacterInfo:IsPlayerCastingSkill(SkillID.ShortPress2, false) or CharacterInfo:IsPlayerCastingSkill(SkillID.ShortPress3, false) then
      if Energy1BarPercent >= 0.5 then
        self:PlayAnimation("Anim_Energy_ARelease_01")
      else
        self:PlayAnimation("Anim_Energy_ARelease_02")
        self.WidgetBP:PlayAnimationReverse(self.WidgetBP.Anim_ProgressBar_Color)
      end
    elseif self.CurEnergy2BarPercent >= 0.5 then
      self.WidgetBP:PlayAnimationTimeRange(self.WidgetBP.Anim_Energy_AFull, self.WidgetBP.Anim_Energy_AFull:GetEndTime() - 0.02, 0, 1, UE.EUMGSequencePlayMode.Reverse)
    end
  end
  if Energy2BarPercent > self.CurEnergy2BarPercent then
    if self.CurEnergy2BarPercent < 0.99 and Energy2BarPercent >= 0.99 then
      self:PlayAnimation("Anim_Energy_BFull")
    end
    if self.CurEnergy2BarPercent < Energy2AnimPercent and Energy2BarPercent >= Energy2AnimPercent then
      self:PlayAnimation("Anim_Wing_Color")
    end
  elseif Energy2BarPercent < self.CurEnergy2BarPercent then
    if CharacterInfo:IsPlayerCastingSkill(SkillID.LongPress, false) then
      self:PlayAnimation("Anim_Energy_BRelease")
    else
      self:PlayAnimation("Anim_Energy_BRelease", self.WidgetBP.Anim_Energy_BRelease:GetEndTime() - 0.02)
    end
  end
  if Energy2BarPercent ~= self.CurEnergy2BarPercent then
    if self.CurEnergy2BarPercent > 0 and Energy2BarPercent <= 0 then
      self:PlayAnimation("Anim_Eye_Change")
    elseif self.CurEnergy2BarPercent <= 0 and Energy2BarPercent > 0 then
      self.WidgetBP:PlayAnimationReverse(self.WidgetBP.Anim_Eye_Change)
    end
  end
end

function c_UMG_Bensen_StatusBar_V2:UpdateCanReleaseAnim(bCanReleaseTap, bCanReleaseHold)
end

function c_UMG_Bensen_StatusBar_V2:RefreshBindKeyState()
  local GameSettingSubModule = self:GetOtherSubModule("GameSettingSubModule")
  if nil == GameSettingSubModule then
    _SP.Logger.LogWarn("c_UMG_Bensen_StatusBar_V2:RefreshBindKeyState GameSettingSubModule is nil")
    return
  end
  self:SetWidgetLuaBindingValue("Key_StrafeSkill", self:MatchKeyImg(GameSettingSubModule:GetPlayerMappingCurrentKey("Attack")))
  self:SetWidgetLuaBindingValue("Key_StrafeSkill_2", self:MatchKeyImg(GameSettingSubModule:GetPlayerMappingCurrentKey("StrafeSkill")))
end

function c_UMG_Bensen_StatusBar_V2:BindInputEvent()
  local InputSys = self:GetOtherSubModule("InputSystem")
  if InputSys then
    if not self.LK_Key_PressE_Handle then
      self.LK_Key_PressE_Handle = InputSys:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.Fighting, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_E, UE.ESPInputTriggerType.Pressed, self, self.OnPlayerInputE)
    end
    if not self.LK_Key_ReleaseE_Handle then
      self.LK_Key_ReleaseE_Handle = InputSys:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.Fighting, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_E, UE.ESPInputTriggerType.Released, self, self.OnPlayerReleaseE)
    end
  end
end

function c_UMG_Bensen_StatusBar_V2:UnbindInputEvent()
  local InputSys = self:GetOtherSubModule("InputSystem")
  if InputSys then
    if self.LK_Key_PressE_Handle then
      InputSys:UnBindLogicKeyEvent(self.LK_Key_PressE_Handle)
      self.LK_Key_PressE_Handle = nil
    end
    if self.LK_Key_ReleaseE_Handle then
      InputSys:UnBindLogicKeyEvent(self.LK_Key_ReleaseE_Handle)
      self.LK_Key_ReleaseE_Handle = nil
    end
  end
end

function c_UMG_Bensen_StatusBar_V2:OnPlayerInputE()
  self.bIsPlayerPressedE = true
  self.bIsCheckHoldEnergy = false
  self.PressedETime = 0
  if not self.bCanReleaseTap then
    self:PlayAnimation("Anim_Energy_AEmpty")
  end
end

function c_UMG_Bensen_StatusBar_V2:OnPlayerReleaseE()
  self.PressedETime = 0
  self.bIsPlayerPressedE = false
end

function c_UMG_Bensen_StatusBar_V2:CanDoSkill()
  if self.bCanReleaseTap then
    return true
  end
  if self.bCanReleaseHold then
    return true
  end
  return false
end

return c_UMG_Bensen_StatusBar_V2
