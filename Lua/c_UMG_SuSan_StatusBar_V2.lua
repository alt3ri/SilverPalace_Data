local c_UMG_SuSan_StatusBar_V2 = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/Controller/c_UMG_Base_StatusBar_V2")
local SkillID = {Skill1 = 10133002, Skill2 = 10133003}
local LongPressESkillID = 10133001
local LongPressMouseSkillID = 10132001
local CheckLongPressTime = 0.2

function c_UMG_SuSan_StatusBar_V2:OnInitialize()
  self.Super.Super:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
end

function c_UMG_SuSan_StatusBar_V2:OnUnInitialize()
  self.BarRecoveryDynMat = nil
  self.BarRecoveryHDynMat = nil
  self.Super.Super:OnUnInitialize()
end

function c_UMG_SuSan_StatusBar_V2:OnShow()
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.RefreshBindKeyState)
  self:RefreshBindKeyState()
  self:SetKeyTipsShow(true)
  self:BindInputEvent()
  self:ResetData()
end

function c_UMG_SuSan_StatusBar_V2:OnHidden()
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
  end
  self:UnbindInputEvent()
  self:ResetData()
  self.Super.Super:OnHidden()
end

function c_UMG_SuSan_StatusBar_V2:ResetData()
  self.CurEnergy1BarPercent = nil
  self.CurEnergy2BarPercent = nil
  self.CurEnergy3BarPercent = nil
  self.bIsPlayerPressedE = false
  self.bIsCheckHoldEnergy = false
  self.PressedETime = 0
  self.CharacterInfo = nil
  self.bIsPlayerPressedMouse = false
  self.PressedMouseTime = 0
  self.bIsCheckMouseEnergy = false
end

function c_UMG_SuSan_StatusBar_V2:UpdateEnergyInfoByTick(UpdateUIInfoParamTab, TickDeltaTime, CharacterInfo)
  local Energy1BarPercent = 0
  local Energy2BarPercent = 0
  local Energy3BarPercent = 0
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
  if nil ~= UpdateUIInfoParamTab[5] and nil ~= UpdateUIInfoParamTab[6] and 0 ~= UpdateUIInfoParamTab[6] then
    Energy3BarPercent = UpdateUIInfoParamTab[5] / UpdateUIInfoParamTab[6]
  else
    return
  end
  if not (self.CurEnergy1BarPercent and self.CurEnergy2BarPercent) or not self.CurEnergy3BarPercent then
    self.CurEnergy1BarPercent = Energy1BarPercent
    self.CurEnergy2BarPercent = Energy2BarPercent
    self.CurEnergy3BarPercent = Energy3BarPercent
    self.WidgetBP.ProgressBar_A:SetPercent(Energy1BarPercent)
    if Energy2BarPercent >= 0.5 then
      self.WidgetBP.ProgressBar_B_Lift:SetPercent(1)
      if Energy2BarPercent >= 0.99 then
        self.WidgetBP.ProgressBar_B_Right:SetPercent(1)
      else
        self.WidgetBP.ProgressBar_B_Right:SetPercent(0)
      end
    else
      self.WidgetBP.ProgressBar_B_Lift:SetPercent(0)
    end
    if Energy1BarPercent >= 0.99 then
      self:PlayAnimation("Anim_Energy_AFull", self.WidgetBP.Anim_Energy_AFull:GetEndTime() - 0.02)
      self:PlayAnimation("Anim_Energy_AChange", self.WidgetBP.Anim_Energy_AChange:GetEndTime() - 0.02)
    else
      self.WidgetBP:PlayAnimationTimeRange(self.WidgetBP.Anim_Energy_AFull, self.WidgetBP.Anim_Energy_AFull:GetEndTime() - 0.02, 0, 1, UE.EUMGSequencePlayMode.Reverse)
      self.WidgetBP:PlayAnimationTimeRange(self.WidgetBP.Anim_Energy_AChange, self.WidgetBP.Anim_Energy_AChange:GetEndTime() - 0.02, 0, 1, UE.EUMGSequencePlayMode.Reverse)
    end
    if Energy2BarPercent >= 0.5 then
      self:PlayAnimation("Anim_Energy_BChange", self.WidgetBP.Anim_Energy_BChange:GetEndTime() - 0.02)
      self:PlayAnimation("Anim_Energy_BFull_Left", self.WidgetBP.Anim_Energy_BFull_Left:GetEndTime() - 0.02)
    else
      self.WidgetBP:PlayAnimationTimeRange(self.WidgetBP.Anim_Energy_BChange, self.WidgetBP.Anim_Energy_BChange:GetEndTime() - 0.02, 0, 1, UE.EUMGSequencePlayMode.Reverse)
      self.WidgetBP:PlayAnimationTimeRange(self.WidgetBP.Anim_Energy_BFull_Left, self.WidgetBP.Anim_Energy_BFull_Left:GetEndTime() - 0.02, 0, 1, UE.EUMGSequencePlayMode.Reverse)
    end
    if Energy2BarPercent >= 0.99 then
      self:PlayAnimation("Anim_Energy_BFull_Right", self.WidgetBP.Anim_Energy_BFull_Right:GetEndTime() - 0.02)
    else
      self.WidgetBP:PlayAnimationTimeRange(self.WidgetBP.Anim_Energy_BFull_Right, self.WidgetBP.Anim_Energy_BFull_Right:GetEndTime() - 0.02, 0, 1, UE.EUMGSequencePlayMode.Reverse)
    end
    if Energy3BarPercent >= 0.99 then
      self:PlayAnimation("Anim_Energy_CFull", self.WidgetBP.Anim_Energy_CFull:GetEndTime() - 0.02)
    else
      self:PlayAnimation("Anim_Energy_CRelease", self.WidgetBP.Anim_Energy_CRelease:GetEndTime() - 0.02)
    end
    return
  end
  self.WidgetBP.ProgressBar_A:SetPercent(Energy1BarPercent)
  if Energy2BarPercent >= 0.5 then
    self.WidgetBP.ProgressBar_B_Lift:SetPercent(1)
    if Energy2BarPercent >= 0.99 then
      self.WidgetBP.ProgressBar_B_Right:SetPercent(1)
    else
      self.WidgetBP.ProgressBar_B_Right:SetPercent(0)
    end
  else
    self.WidgetBP.ProgressBar_B_Lift:SetPercent(0)
    self.WidgetBP.ProgressBar_B_Right:SetPercent(0)
  end
  self:UpdateAnimation(Energy1BarPercent, Energy2BarPercent, Energy3BarPercent, CharacterInfo)
  if self.bIsPlayerPressedE and not self.bIsCheckHoldEnergy then
    self.bIsDoLongPressESkillInPressE = self.bIsDoLongPressESkillInPressE or CharacterInfo:IsPlayerCastingSkill(LongPressESkillID, false)
    self.PressedETime = self.PressedETime + TickDeltaTime
    if self.PressedETime >= CheckLongPressTime then
      if not self.bIsDoLongPressESkillInPressE and not self.bCanDoLongPressESkill then
        self:PlayAnimation("Anim_Energy_BEmpty")
      end
      self.bIsCheckHoldEnergy = true
    end
  end
  if self.bIsPlayerPressedMouse and not self.bIsCheckMouseEnergy then
    self.PressedMouseTime = self.PressedMouseTime + TickDeltaTime
    if self.PressedMouseTime >= CheckLongPressTime then
      if not Energy3BarPercent or Energy3BarPercent <= 0.99 then
        self:PlayAnimation("Anim_Energy_CEmpty")
      end
      self.bIsCheckMouseEnergy = true
    end
  end
  self.CurEnergy1BarPercent = Energy1BarPercent
  self.CurEnergy2BarPercent = Energy2BarPercent
  self.CurEnergy3BarPercent = Energy3BarPercent
  self.CharacterInfo = CharacterInfo
end

function c_UMG_SuSan_StatusBar_V2:UpdateAnimation(Energy1BarPercent, Energy2BarPercent, Energy3BarPercent, CharacterInfo)
  if Energy1BarPercent > self.CurEnergy1BarPercent then
    if Energy1BarPercent >= 0.99 then
      self:PlayAnimation("Anim_Energy_AFull")
      self:PlayAnimation("Anim_Energy_AChange")
      if self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Anim_Energy_ARelease) then
        self:StopAnimation("Anim_Energy_ARelease")
      end
    end
  elseif Energy1BarPercent < self.CurEnergy1BarPercent and Energy1BarPercent < 0.99 then
    self.WidgetBP:PlayAnimationReverse(self.WidgetBP.Anim_Energy_AChange)
  end
  if Energy2BarPercent > self.CurEnergy2BarPercent then
    if self.CurEnergy2BarPercent < 0.5 and Energy2BarPercent >= 0.5 then
      self.WidgetBP:PlayAnimationReverse(self.WidgetBP.Anim_Energy_BChange)
      self:PlayAnimation("Anim_Energy_BFull_Left")
    elseif self.CurEnergy2BarPercent < 0.99 and Energy2BarPercent >= 0.99 then
      self:PlayAnimation("Anim_Energy_BChange")
      self:PlayAnimation("Anim_Energy_BFull_Right")
    end
  elseif Energy2BarPercent < self.CurEnergy2BarPercent then
    self:PlayAnimation("Anim_Energy_BRelease")
  end
  if Energy3BarPercent > self.CurEnergy3BarPercent then
    self:PlayAnimation("Anim_Energy_CFull")
  elseif Energy3BarPercent < self.CurEnergy3BarPercent then
    self:PlayAnimation("Anim_Energy_CRelease")
  end
  if CharacterInfo then
    local bIsCasting1 = CharacterInfo:IsPlayerCastingSkill(SkillID.Skill1, false)
    local bIsCasting2 = CharacterInfo:IsPlayerCastingSkill(SkillID.Skill2, false)
    local bIsCastingSkill = bIsCasting1 or bIsCasting2
    if bIsCastingSkill and bIsCastingSkill ~= self.bIsCurCastingSkill or Energy1BarPercent < self.CurEnergy1BarPercent then
      if self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Anim_Energy_AFull) then
        self:StopAnimation("Anim_Energy_AFull")
      end
      self:PlayAnimation("Anim_Energy_ARelease")
      local Color = UE.FLinearColor(0, 1, 0, 1)
      UE.UKismetSystemLibrary.PrintString(_SP.GetWorld(), tostring("Anim_Energy_ARelease"), true, false, Color, 1)
    end
    self.bIsCurCastingSkill = bIsCastingSkill
  end
end

function c_UMG_SuSan_StatusBar_V2:RefreshBindKeyState()
  local GameSettingSubModule = self:GetOtherSubModule("GameSettingSubModule")
  if nil == GameSettingSubModule then
    _SP.Logger.LogWarn("c_UMG_SuSan_StatusBar_V2:RefreshBindKeyState GameSettingSubModule is nil")
    return
  end
  self:SetWidgetLuaBindingValue("Key_StrafeSkill", self:MatchKeyImg(GameSettingSubModule:GetPlayerMappingCurrentKey("Attack")))
  self:SetWidgetLuaBindingValue("Key_StrafeSkill_2", self:MatchKeyImg(GameSettingSubModule:GetPlayerMappingCurrentKey("StrafeSkill")))
end

function c_UMG_SuSan_StatusBar_V2:BindInputEvent()
  local InputSys = self:GetOtherSubModule("InputSystem")
  if InputSys then
    if not self.LK_Key_PressE_Handle then
      self.LK_Key_PressE_Handle = InputSys:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.Fighting, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_E, UE.ESPInputTriggerType.Pressed, self, self.OnPlayerInputE)
    end
    if not self.LK_Key_ReleaseE_Handle then
      self.LK_Key_ReleaseE_Handle = InputSys:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.Fighting, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_E, UE.ESPInputTriggerType.Released, self, self.OnPlayerReleaseE)
    end
    if not self.LK_Key_PressMouse_Handle then
      self.LK_Key_PressMouse_Handle = InputSys:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.Fighting, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Mouse0, UE.ESPInputTriggerType.Pressed, self, self.OnPlayerInputMouse)
    end
    if not self.LK_Key_ReleaseMouse_Handle then
      self.LK_Key_ReleaseMouse_Handle = InputSys:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.Fighting, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Mouse0, UE.ESPInputTriggerType.Released, self, self.OnPlayerReleaseMouse)
    end
  end
end

function c_UMG_SuSan_StatusBar_V2:UnbindInputEvent()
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
    if self.LK_Key_PressMouse_Handle then
      InputSys:UnBindLogicKeyEvent(self.LK_Key_PressMouse_Handle)
      self.LK_Key_PressMouse_Handle = nil
    end
    if self.LK_Key_ReleaseMouse_Handle then
      InputSys:UnBindLogicKeyEvent(self.LK_Key_ReleaseMouse_Handle)
      self.LK_Key_ReleaseMouse_Handle = nil
    end
  end
end

function c_UMG_SuSan_StatusBar_V2:OnPlayerInputE()
  self.bIsPlayerPressedE = true
  self.bIsCheckHoldEnergy = false
  self.PressedETime = 0
  self.bCanDoLongPressESkill = false
  self.bIsDoLongPressESkillInPressE = false
  self.bIsDoingLongPressESkillOnPressE = false
  if self.CharacterInfo then
    self.bCanDoLongPressESkill = self.CharacterInfo:CheckCurrentCharacterCanCastSkill(LongPressESkillID)
    self.bIsDoingLongPressESkillOnPressE = self.CharacterInfo:IsPlayerCastingSkill(LongPressESkillID, false)
    local bCanDoSkillE1 = self.CharacterInfo:CheckCurrentCharacterCanCastSkill(SkillID.Skill1)
    local bCanDoSkillE2 = self.CharacterInfo:CheckCurrentCharacterCanCastSkill(SkillID.Skill2)
    local bCanDoSkillE = bCanDoSkillE1 or bCanDoSkillE2
    if not bCanDoSkillE then
      self:PlayAnimation("Anim_Energy_AEmpty")
    end
  end
end

function c_UMG_SuSan_StatusBar_V2:OnPlayerReleaseE()
  self.PressedETime = 0
  self.bIsPlayerPressedE = false
end

function c_UMG_SuSan_StatusBar_V2:OnPlayerInputMouse()
  self.bIsPlayerPressedMouse = true
  self.PressedMouseTime = 0
  self.bIsCheckMouseEnergy = false
end

function c_UMG_SuSan_StatusBar_V2:OnPlayerReleaseMouse()
  self.bIsPlayerPressedMouse = false
  self.PressedMouseTime = 0
end

function c_UMG_SuSan_StatusBar_V2:CanDoSkill()
  if not self.CharacterInfo then
    return false
  end
  local bCanDoSkillE1 = self.CurEnergy1BarPercent and self.CurEnergy1BarPercent >= 0.99
  local bCanDoSkillE2 = self.CurEnergy2BarPercent and self.CurEnergy2BarPercent >= 0.99
  local bCanDoSkillE = bCanDoSkillE1 or bCanDoSkillE2
  return bCanDoSkillE
end

return c_UMG_SuSan_StatusBar_V2
