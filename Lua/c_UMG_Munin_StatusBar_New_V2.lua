local c_UMG_Munin_StatusBar_New_V2 = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUIBase/Controller/c_UMG_Base_StatusBar")

function c_UMG_Munin_StatusBar_New_V2:OnInitialize()
  self.Super.Super:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    HorizontalBox_Effect_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.CurBulletEnergySet = {}
  self.TweenTool = self:GetOtherSubModule("TweenTool")
end

function c_UMG_Munin_StatusBar_New_V2:OnUnInitialize()
  self.Super.Super:OnUnInitialize()
end

function c_UMG_Munin_StatusBar_New_V2:OnShow()
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.RefreshBindKeyState)
  self:RefreshBindKeyState()
  self:ResetData()
  self:SetWidgetLuaBindingValue("HorizontalBox_Effect_Visibility", UE.ESlateVisibility.Collapsed)
  if self.TweenTool then
    self.TweenToolRegisterID = self.TweenTool:RegisterTweenTool(self)
  end
  self:BindInputEvent()
end

function c_UMG_Munin_StatusBar_New_V2:ResetData()
  self.bNeedPlayBarAnim = false
  self.CurBulletCount = nil
  self.BarAnimDeltaTime = 0
  self.CurSpecialBarPercent = nil
  self.AnimTargetBarPercent = 0
  self.AnimStartBarPecent = 0
  self.BarAnimPlayTime = 1
  self.CurBulletEnergySet = {}
end

function c_UMG_Munin_StatusBar_New_V2:OnHidden()
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
  end
  self:ResetData()
  self.WidgetBP:StopAllAnimations()
  if self.TweenTool then
    self.TweenTool:UnregisterTweenTool(self.TweenToolRegisterID)
  end
  self:UnbindInputEvent()
end

function c_UMG_Munin_StatusBar_New_V2:UpdateEnergyInfoByTick(UpdateUIInfoParamTab, TickDeltaTime)
  if nil ~= UpdateUIInfoParamTab[1] and nil ~= UpdateUIInfoParamTab[2] and 0 ~= UpdateUIInfoParamTab[2] then
    self:UpdateBulletDetail(UpdateUIInfoParamTab[1], UpdateUIInfoParamTab[2])
  end
  if nil ~= UpdateUIInfoParamTab[3] and nil ~= UpdateUIInfoParamTab[4] and 0 ~= UpdateUIInfoParamTab[4] then
    self:UpdateSpeicalEnergyDetail(UpdateUIInfoParamTab[3] / UpdateUIInfoParamTab[4])
  end
end

function c_UMG_Munin_StatusBar_New_V2:UpdateBulletDetail(curBulletCount, totalBulletCount)
  if self.CurBulletCount and self.CurBulletCount == curBulletCount then
    return
  end
  self.CurBulletCount = curBulletCount
  for i = 1, totalBulletCount do
    local StateWidget = self.WidgetBP["UMG_Munin_StatusBar0" .. i]
    local bHasEnergy = i <= curBulletCount
    if StateWidget then
      local bLastHasEnergy = self.CurBulletEnergySet and self.CurBulletEnergySet[i]
      if nil == bLastHasEnergy then
        if curBulletCount < i then
          StateWidget:PlayAnimationTimeRange(StateWidget.Anim_Energy_Revert, StateWidget.Anim_Energy_Revert:GetEndTime() - 0.02, StateWidget.Anim_Energy_Revert:GetEndTime(), 1, UE.EUMGSequencePlayMode.Forward)
        else
          StateWidget:PlayAnimationTimeRange(StateWidget.Anim_Energy_Revert, StateWidget.Anim_Energy_Revert:GetEndTime() - 0.02, 0, 1, UE.EUMGSequencePlayMode.Reverse)
        end
      elseif bLastHasEnergy and curBulletCount < i then
        StateWidget:StopAnimation(StateWidget.Anim_Energy_Recovery)
        StateWidget:PlayAnimation(StateWidget.Anim_Energy_Revert)
      elseif not bLastHasEnergy and i <= curBulletCount then
        StateWidget:StopAnimation(StateWidget.Anim_Energy_Revert)
        StateWidget:PlayAnimation(StateWidget.Anim_Energy_Recovery)
      end
    end
    self.CurBulletEnergySet[i] = bHasEnergy
  end
end

function c_UMG_Munin_StatusBar_New_V2:UpdateSpeicalEnergyDetail(BarPercent)
  if self.CurSpecialBarPercent and self.CurSpecialBarPercent == BarPercent then
    return
  end
  self:UpdateProgressPercentEffect(BarPercent)
  local bIsEnergyEmpty = false
  self.WidgetBP.Panel_Max:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.Img_Skill_BgHighlight:SetVisibility(UE.ESlateVisibility.Collapsed)
  if BarPercent >= 1 then
    self.WidgetBP.Panel_Max:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Img_Skill_BgHighlight:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_RecoveryAll)
  elseif BarPercent <= 0 then
    bIsEnergyEmpty = true
  end
  if not bIsEnergyEmpty then
    if not self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Feathers_Loop) then
      self.WidgetBP:StopAnimation(self.WidgetBP.Empty_Loop)
      self.WidgetBP:PlayAnimation(self.WidgetBP.Feathers_Loop, 0, 0)
    end
  elseif not self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Empty_Loop) then
    self.WidgetBP:StopAnimation(self.WidgetBP.Feathers_Loop)
    self.WidgetBP:PlayAnimation(self.WidgetBP.Empty_Loop, 0, 0)
  end
  if not self.CurSpecialBarPercent then
    self.CurSpecialBarPercent = BarPercent
    self.WidgetBP.ProgressBar_Munin:SetPercent(BarPercent)
    return
  end
  self.BarAnimDeltaTime = 0
  self.CurSpecialBarPercent = BarPercent
  self.AnimTargetBarPercent = BarPercent
  self.AnimStartBarPecent = self.WidgetBP.ProgressBar_Munin.Percent
  self.bShowAddEffect = self.AnimTargetBarPercent > self.AnimStartBarPecent
  if self.bShowAddEffect then
    self.BarAnimPlayTime = self.WidgetBP.BarPercentAddPlayTime or 0.1
  else
    self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Pressed)
    self.BarAnimPlayTime = self.WidgetBP.BarPercentReducePlayTime or 0
  end
  if self.TweenToolRegisterID and self.TweenTool then
    self.TweenTool:StopTweenProgressBarAnim(self.TweenToolRegisterID, self.WidgetBP.ProgressBar_Munin)
    if self.TweenValueChangeID then
      self.TweenTool:StopTweenNumberValueChange(self.TweenToolRegisterID, self.TweenValueChangeID)
      self.TweenValueChangeID = nil
    end
    self.TweenTool:TweenProgressBarPercent(self.TweenToolRegisterID, self.WidgetBP.ProgressBar_Munin, BarPercent, self.BarAnimPlayTime, 0, self.OnProgressBarPercentAnimFinish, self.WidgetBP.EnergyCurve)
    self.TweenValueChangeID = self.TweenTool:TweenNumberValueChange(self.TweenToolRegisterID, self.AnimStartBarPecent, BarPercent, self.BarAnimPlayTime, 0, self.UpdateProgressPercentEffect, self.OnProgressPercentEffectFinish, self.WidgetBP.EnergyCurve)
  end
end

function c_UMG_Munin_StatusBar_New_V2:OnProgressBarPercentAnimFinish()
  print("c_UMG_Munin_StatusBar_New_V2:OnProgressBarPercentAnimFinish")
end

function c_UMG_Munin_StatusBar_New_V2:UpdateProgressPercentEffect(CurPercent)
  if not CurPercent or CurPercent <= 0.01 or CurPercent >= 0.99 then
    self:SetWidgetLuaBindingValue("HorizontalBox_Effect_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  self:SetWidgetLuaBindingValue("HorizontalBox_Effect_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  local SlotLeft = UE.UWidgetLayoutLibrary.SlotAsHorizontalBoxSlot(self.WidgetBP.Spacer_Left)
  local SlotRight = UE.UWidgetLayoutLibrary.SlotAsHorizontalBoxSlot(self.WidgetBP.Spacer_Right)
  if SlotLeft and SlotRight then
    local LeftSize = UE.FSlateChildSize()
    LeftSize.Value = CurPercent
    LeftSize.SizeRule = UE.ESlateSizeRule.Fill
    SlotLeft:SetSize(LeftSize)
    local RightSize = UE.FSlateChildSize()
    RightSize.Value = 1 - CurPercent
    RightSize.SizeRule = UE.ESlateSizeRule.Fill
    SlotRight:SetSize(RightSize)
  end
end

function c_UMG_Munin_StatusBar_New_V2:OnProgressPercentEffectFinish(CurPercent)
  print("c_UMG_Munin_StatusBar_New_V2:OnProgressPercentEffectFinish " .. tostring(CurPercent))
end

function c_UMG_Munin_StatusBar_New_V2:CheckShowStrengthen(bShowCrosshair)
  if bShowCrosshair then
    if not self.isShowCrosshair and self.CurSpecialBarPercent >= 1 then
      self:StopAnimation("StrengthenEnergy_Max")
      self:PlayAnimation("StrengthenEnergy_Start")
      self.isShowCrosshair = true
    end
  else
    self.isShowCrosshair = false
  end
end

function c_UMG_Munin_StatusBar_New_V2:BindInputEvent()
  local InputSys = self:GetOtherSubModule("InputSystem")
  if InputSys and not self.LK_Key_Mouse2_Handle then
    self.LK_Key_Mouse2_Handle = InputSys:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.Fighting, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_E, UE.ESPInputTriggerType.Pressed, self, self.OnPlayerInputE)
  end
end

function c_UMG_Munin_StatusBar_New_V2:UnbindInputEvent()
  local InputSys = self:GetOtherSubModule("InputSystem")
  if InputSys and self.LK_Key_Mouse2_Handle then
    InputSys:UnBindLogicKeyEvent(self.LK_Key_Mouse2_Handle)
    self.LK_Key_Mouse2_Handle = nil
  end
end

function c_UMG_Munin_StatusBar_New_V2:OnPlayerInputE()
  if self:CanDoSkill() then
    return
  end
  for i = 1, 10 do
    local StateWidget = self.WidgetBP["UMG_Munin_StatusBar0" .. i]
    if StateWidget then
      StateWidget:PlayAnimation(StateWidget.Anim_Energy_Empty)
    end
  end
end

function c_UMG_Munin_StatusBar_New_V2:CanDoSkill()
  if not self.CurBulletEnergySet then
    return true
  end
  if self.CurBulletEnergySet[1] then
    return true
  end
  return false
end

return c_UMG_Munin_StatusBar_New_V2
