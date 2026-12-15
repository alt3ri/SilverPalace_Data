local c_UMG_Bentham_StatusBar_V2 = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/Controller/c_UMG_Base_StatusBar_V2")

function c_UMG_Bentham_StatusBar_V2:OnInitialize()
  self.Super.Super:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ProgressBar_LifeDelay_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_LifeNormal_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_RightDelay_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_RightNormal_Percent = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  self.TweenTool = self:GetOtherSubModule("TweenTool")
  self.ItemWidgetList = {}
  for i = 1, 9 do
    local ItemWidget = self.WidgetBP["UMG_Bentham_0" .. i]
    if ItemWidget then
      self.ItemWidgetList[i] = ItemWidget
    end
  end
  local DelayTime = self.WidgetBP.DelayTime or 0.2
  local ChaseMultiplier = self.WidgetBP.ChaseMultiplier or 10
  self.DelayController = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/Util/lt_StatusBarDelayV2").New(0, 10084001, DelayTime, ChaseMultiplier, false)
  self.HightLightLeftMat = self.WidgetBP.FX_UIFX_Bentham_ProgressBar_Highlight_01:GetDynamicMaterial()
  self.HightLightRightMat = self.WidgetBP.FX_UIFX_Bentham_ProgressBar_Highlight_02:GetDynamicMaterial()
end

function c_UMG_Bentham_StatusBar_V2:OnUnInitialize()
  self.BarDynMat1 = nil
  self.Super.Super:OnUnInitialize()
  if self.DelayController then
    self.DelayController:OnDestruct()
  end
end

function c_UMG_Bentham_StatusBar_V2:OnShow()
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.RefreshBindKeyState)
  self:RefreshBindKeyState()
  self:SetKeyTipsShow(true)
  self:ResetData()
  if self.TweenTool then
    self.TweenToolRegisterID = self.TweenTool:RegisterTweenTool(self)
  end
end

function c_UMG_Bentham_StatusBar_V2:OnHidden()
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
  end
  for k, v in pairs(self.ItemWidgetList or {}) do
    v:StopAllAnimations()
  end
  self:ResetData()
  if self.TweenTool then
    self.TweenTool:UnregisterTweenTool(self.TweenToolRegisterID)
  end
end

function c_UMG_Bentham_StatusBar_V2:ResetData()
  self.CurPointCount = nil
  self.CurBarPercent = nil
  self.bIsInit = false
  self.TweenValueChangeID = nil
  self.bWidgetActiveList = {}
end

function c_UMG_Bentham_StatusBar_V2:UpdateEnergyInfoByTick(UpdateUIInfoParamTab, TickDeltaTime, bInSkill1, bInSkill2)
  if not UpdateUIInfoParamTab then
    return
  end
  local CurBarPercent = (UpdateUIInfoParamTab[1] or 0) / (UpdateUIInfoParamTab[2] or 1)
  local CurPointCount = UpdateUIInfoParamTab[3] or 0
  if not self.bIsInit then
    self.DelayController:UpdatePercent(CurBarPercent, TickDeltaTime)
    self:SetEnergyProgressBarPercent(CurBarPercent)
    self:SetEffectEnergyProgressBarPercent(CurBarPercent)
    self:SetPointCount(UpdateUIInfoParamTab[3] or 0)
    self.bIsInit = true
    self.CurBarPercent = CurBarPercent
    self.CurPointCount = CurPointCount
    if CurBarPercent >= 0.5 then
      self:PlayAnimation("Anim_Energy_RecoveryAll_Half_Left", self.WidgetBP.Anim_Energy_RecoveryAll_Half_Left:GetEndTime() - 0.02)
    else
      self:PlayAnimation("Anim_Energy_Emptied_Left", self.WidgetBP.Anim_Energy_Emptied_Left:GetEndTime() - 0.02)
    end
    if CurBarPercent >= 0.99 then
      self:PlayAnimation("Anim_Energy_RecoveryAll_Half_Right", self.WidgetBP.Anim_Energy_RecoveryAll_Half_Right:GetEndTime() - 0.02)
    else
      self:PlayAnimation("Anim_Energy_Emptied_Right", self.WidgetBP.Anim_Energy_Emptied_Right:GetEndTime() - 0.02)
    end
    return
  end
  local curPer, delayPer = self.DelayController:UpdatePercent(CurBarPercent, TickDeltaTime)
  self:SetEffectEnergyProgressBarPercent(delayPer)
  self:SetEnergyProgressBarPercent(curPer)
  if curPer ~= delayPer then
    self.WidgetBP.FX_UIFX_Bentham_ProgressBar_Highlight_01:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.FX_UIFX_Bentham_ProgressBar_Highlight_02:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if self.HightLightLeftMat then
      self.HightLightLeftMat:SetScalarParameterValue("Percent", curPer * 2)
    end
    if self.HightLightRightMat then
      self.HightLightRightMat:SetScalarParameterValue("Percent", math.max((curPer - 0.5) * 2, 0))
    end
  else
    self.WidgetBP.FX_UIFX_Bentham_ProgressBar_Highlight_01:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.FX_UIFX_Bentham_ProgressBar_Highlight_02:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if CurBarPercent < self.CurBarPercent then
    if bInSkill1 or bInSkill2 then
      if self.CurBarPercent >= 0.99 and CurBarPercent <= 0.51 then
        self:PlayAnimation("Anim_Energy_Emptied_Right")
      elseif self.CurBarPercent >= 0.5 and CurBarPercent < 0.5 then
        self:PlayAnimation("Anim_Energy_Emptied_Left")
      end
    else
      if CurBarPercent < 0.5 then
        self:PlayAnimation("Anim_Energy_Emptied_Left", self.WidgetBP.Anim_Energy_Emptied_Left:GetEndTime() - 0.02)
      end
      if CurBarPercent < 0.99 then
        self:PlayAnimation("Anim_Energy_Emptied_Right", self.WidgetBP.Anim_Energy_Emptied_Right:GetEndTime() - 0.02)
      end
    end
    if self.CurBarPercent >= 0.5 and CurBarPercent < 0.5 then
      self:PlayAnimation("Anim_Energy_Switch_Left")
    end
  else
    if self.CurBarPercent < 0.5 and CurBarPercent >= 0.5 then
      if self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Anim_Energy_Emptied_Left) then
        self:StopAnimation("Anim_Energy_Emptied_Left")
      end
      self:PlayAnimation("Anim_Energy_RecoveryAll_Half_Left")
    end
    if self.CurBarPercent < 0.99 and CurBarPercent >= 0.99 then
      if self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Anim_Energy_Emptied_Right) then
        self:StopAnimation("Anim_Energy_Emptied_Right")
      end
      self:PlayAnimation("Anim_Energy_RecoveryAll_Half_Right")
    end
  end
  if self.CurPointCount ~= CurPointCount then
    self:SetPointCount(CurPointCount, true)
  end
  self.CurBarPercent = CurBarPercent
  self.CurPointCount = CurPointCount
end

function c_UMG_Bentham_StatusBar_V2:SetEffectEnergyProgressBarPercent(Percent)
  local LeftPercent = math.min(Percent * 2, 1.0)
  local RightPercent = math.max((Percent - 0.5) * 2, 0)
  self:SetWidgetLuaBindingValue("ProgressBar_LifeNormal_Percent", LeftPercent)
  self:SetWidgetLuaBindingValue("ProgressBar_RightNormal_Percent", RightPercent)
end

function c_UMG_Bentham_StatusBar_V2:SetEnergyProgressBarPercent(Percent)
  local LeftPercent = math.min(Percent * 2, 1.0)
  local RightPercent = math.max((Percent - 0.5) * 2, 0)
  self:SetWidgetLuaBindingValue("ProgressBar_LifeDelay_Percent", LeftPercent)
  self:SetWidgetLuaBindingValue("ProgressBar_RightDelay_Percent", RightPercent)
end

function c_UMG_Bentham_StatusBar_V2:SetPointCount(PointCount, bPlayAnim)
  self.bWidgetActiveList = self.bWidgetActiveList or {}
  for k, v in pairs(self.ItemWidgetList or {}) do
    local bActive = k <= PointCount
    if bPlayAnim then
      if self.bWidgetActiveList and self.bWidgetActiveList[k] ~= bActive then
        if bActive then
          v:PlayAnimation(v.Anim_Recovery)
        else
          v:PlayAnimation(v.Anim_Emptied)
        end
      end
    elseif bActive then
      v:PlayAnimation(v.Anim_Recovery, v.Anim_Recovery:GetEndTime() - 0.02)
    else
      v:PlayAnimation(v.Anim_Emptied, v.Anim_Emptied:GetEndTime() - 0.02)
    end
  end
  for k, v in pairs(self.ItemWidgetList or {}) do
    self.bWidgetActiveList[k] = k <= PointCount
  end
end

return c_UMG_Bentham_StatusBar_V2
