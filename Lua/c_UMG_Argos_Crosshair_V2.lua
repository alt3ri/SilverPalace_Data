local c_UMG_Argos_Crosshair_V2 = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/Controller/c_UMG_Base_Crosshair_V2")
local ShowHitImgTime = 0.2

function c_UMG_Argos_Crosshair_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CrosshairPanelVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairAimVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairGatherVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairHitVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:SetVMDefaultValue()
end

function c_UMG_Argos_Crosshair_V2:SetVMDefaultValue()
  self:SetWidgetLuaBindingValue("CrosshairPanelVisi", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("CrosshairAimVisi", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("CrosshairGatherVisi", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("CrosshairHitVisi", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_Argos_Crosshair_V2:OnUnInitialize()
end

function c_UMG_Argos_Crosshair_V2:OnShow()
  self:SetWidgetLuaBindingValue("CrosshairPanelVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  local AnimTime = self.WidgetBP.AN_Crosshair_Out:GetEndTime() - 0.01
  self.WidgetBP:PlayAnimation(self.WidgetBP.AN_Crosshair_Out, AnimTime)
end

function c_UMG_Argos_Crosshair_V2:OnHidden()
end

function c_UMG_Argos_Crosshair_V2:ShowCrosshair(bHas, bSame)
  if bSame and bHas then
    if not self.IsShowState then
      self.IsShowState = true
      self:SetWidgetLuaBindingValue("CrosshairGatherVisi", UE.ESlateVisibility.Collapsed)
      self.canPlayHitAnim = true
      self.isSecondStage = false
      self.WidgetBP:StopAllAnimations()
      self.WidgetBP:PlayAnimation(self.WidgetBP.AN_Crosshair_In)
    end
  elseif self.IsShowState then
    self.IsShowState = false
    local IsPlaying = self.WidgetBP:IsAnimationPlaying(self.WidgetBP.AN_Aiming_Shot2Out)
    if not IsPlaying then
      self.WidgetBP:StopAllAnimations()
      self.WidgetBP:PlayAnimation(self.WidgetBP.AN_Crosshair_Out)
    end
  end
end

function c_UMG_Argos_Crosshair_V2:ShowCrosshairShot(CharacterInfo)
  if not CharacterInfo then
    return
  end
  local isShot = CharacterInfo:IsHeroHandingFireHit()
  if not isShot then
    return
  end
  self.WidgetBP:PlayAnimation(self.WidgetBP.AN_Aiming_Shot2Out)
  _SP.Logger.Log(string.format("c_UMG_Argos_Crosshair:ShowCrosshairShot IsShoot"))
  if self.isSecondStage then
    self.WidgetBP:PlayAnimation(self.WidgetBP.AN_Aiming_Powerfulshot)
    self.isSecondStage = false
    _SP.Logger.Log(string.format("c_UMG_Argos_Crosshair:ShowCrosshairShot IsPowerfulShoot"))
  else
  end
end

function c_UMG_Argos_Crosshair_V2:ShowCrosshairHit(IsShow)
  if not IsShow then
    _SP.Logger.Log(string.format("c_UMG_Argos_Crosshair:ShowCrosshairHit IsShow false"))
  else
    if self.canPlayHitAnim then
      self.WidgetBP:PlayAnimation(self.WidgetBP.AN_Aiming_Hit)
      self.canPlayHitAnim = false
    end
    _SP.Logger.Log(string.format("c_UMG_Argos_Crosshair:ShowCrosshairHit IsShow true"))
  end
  return ShowHitImgTime
end

function c_UMG_Argos_Crosshair_V2:ShowCrosshairAimAtEnemy(IsAim)
  if self.IsAim == IsAim then
    return
  end
  self.IsAim = IsAim
  self:SetWidgetLuaBindingValue("CrosshairAimVisi", IsAim and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_Argos_Crosshair_V2:SetCrosshairByStrafeStage(IsSecondStage)
  if IsSecondStage and not self.isSecondStage then
    self:SetWidgetLuaBindingValue("CrosshairGatherVisi", UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP:PlayAnimation(self.WidgetBP.AN_Aiming_PowerfulshotIn)
    self.isSecondStage = true
    _SP.Logger.Log(string.format("c_UMG_Argos_Crosshair:SetCrosshairByStrafeStage IsSecondStage true"))
  end
end

return c_UMG_Argos_Crosshair_V2
