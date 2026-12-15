local lt_MUI_Icon_Monster = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconType/lt_MUI_Icon_Base")
local SPUILib = UE.USPUIFunctionLibrary
local AttackWarningNone = UE.ESPAttackWarningType.None
local AttackWarningYellow = UE.ESPAttackWarningType.AttackWarningYellow
local AttackWarningRed = UE.ESPAttackWarningType.AttackWarningRed
local TempWarnColor, WarnR, WarnG, WarnB, WarnA

function lt_MUI_Icon_Monster:InitWidget(bIsTrack, bNeedAnim)
  self.bIsTrack = bIsTrack
  self.MonsterIconColorMap = self.MapViewMgr.MapUISys:TrySetMonsterIconColors(self.Widget.ImageColor)
  self.BattleRadarModule = _SP.ModuleManager.CurrentModule:GetSubModule("BattleRadar")
  self.BattleRadarUIModule = _SP.ModuleManager.CurrentModule:GetSubModule("BattleRadarUI")
  self.BigMonsterIconScale = self.BattleRadarUIModule:GetBigMonsterIconScale()
  self.AttackWarningType = AttackWarningNone
  self.CacheTrackInEllipse = nil
  self.CacheAtkAlertInEllipse = nil
  self.CacheAtkAlertType = nil
  self.CacheAtkAlertAnimName = nil
  self.CacheAtkAlertAnimLoop = nil
  self.bAfterStopAnim = false
  self:HandleScale()
end

function lt_MUI_Icon_Monster:RefreshWidget(bIsTrack)
  if self.bAfterStopAnim then
    self.bAfterStopAnim = false
    self:UpdateColorState()
  end
  local InEllipse = self:HandleTrackIndicator()
  local NewAttackWarningType = self.BattleRadarModule:GetMonsterAttackWarningType(self.TagInfoWrap.TagInfo.TagID)
  if NewAttackWarningType ~= self.AttackWarningType then
    self.AttackWarningType = NewAttackWarningType
  end
  if self.CacheAtkAlertInEllipse ~= InEllipse or self.CacheAtkAlertType ~= self.AttackWarningType then
    self.CacheAtkAlertInEllipse = InEllipse
    self.CacheAtkAlertType = self.AttackWarningType
    self:HandleAttackWarningType()
  end
end

function lt_MUI_Icon_Monster:OnDestroy()
  if self.bIsTrack then
    self.MapViewMgr:SetTrackTagWidget(self.TagType, self.TagID, nil)
  else
    self.MapViewMgr:SetTagWidget(self.TagType, self.TagID, nil)
  end
  self:StopAttackAlertAni()
end

function lt_MUI_Icon_Monster:HandleAttackWarningType()
  if not self.Widget then
    return
  end
  local bHasAttack = self.AttackWarningType == AttackWarningYellow or self.AttackWarningType == AttackWarningRed
  self:ResetWidgetComponents(self.InEllipse)
  if self.InEllipse then
    self:SetImgCircleVisible(bHasAttack)
    if self.AttackWarningType == AttackWarningYellow then
      self:PlayAttackAlertAni("Skill_Yellow_In", false)
      SPUILib.SetCanvasSlotZOrder(self.Widget, 1)
    elseif self.AttackWarningType == AttackWarningRed then
      self:PlayAttackAlertAni("Skill_Red_In", false)
      SPUILib.SetCanvasSlotZOrder(self.Widget, 2)
    else
      SPUILib.SetCanvasSlotZOrder(self.Widget, 0)
      self:StopAttackAlertAni()
      self.bAfterStopAnim = true
      self.CacheAtkAlertAnimName = nil
      self.CacheAtkAlertAnimLoop = nil
    end
  else
    self:SetImgLightVisible(bHasAttack)
    if self.AttackWarningType == AttackWarningYellow then
      self:PlayAttackAlertAni("Skill_Yellow_Loop", true)
      SPUILib.SetCanvasSlotZOrder(self.Widget, 1)
    elseif self.AttackWarningType == AttackWarningRed then
      self:PlayAttackAlertAni("Skill_Red_Loop", true)
      SPUILib.SetCanvasSlotZOrder(self.Widget, 2)
    else
      SPUILib.SetCanvasSlotZOrder(self.Widget, 0)
      self:StopAttackAlertAni()
      self.bAfterStopAnim = true
      self.CacheAtkAlertAnimName = nil
      self.CacheAtkAlertAnimLoop = nil
    end
  end
  if not self.bAfterStopAnim then
    self:UpdateColorState()
  end
end

function lt_MUI_Icon_Monster:UpdateColorState()
  TempWarnColor = self.MonsterIconColorMap[self.AttackWarningType]
  if TempWarnColor then
    WarnR, WarnG, WarnB, WarnA = TempWarnColor[1], TempWarnColor[2], TempWarnColor[3], TempWarnColor[4]
    SPUILib.SetImageColorAndOpacity(self.Widget.Img_Circle, WarnR, WarnG, WarnB, WarnA)
    SPUILib.SetImageColorAndOpacity(self.Widget.Img_Point, WarnR, WarnG, WarnB, WarnA)
    SPUILib.SetImageColorAndOpacity(self.Widget.Img_Light, WarnR, WarnG, WarnB, WarnA)
    SPUILib.SetImageColorAndOpacity(self.Widget.Img_Line, WarnR, WarnG, WarnB, WarnA)
  end
  self:ResetWidgetComponents(self.InEllipse)
end

function lt_MUI_Icon_Monster:ResetWidgetComponents(InEllipse)
  if not self.Widget then
    return
  end
  SPUILib.SetRenderOpacity(self.Widget.Img_Line, InEllipse and 0 or 1)
  SPUILib.SetRenderOpacity(self.Widget.Img_Point, InEllipse and 1 or 0)
  SPUILib.SetRenderOpacity(self.Widget.Img_Light, 0)
  SPUILib.SetRenderOpacity(self.Widget.Img_Circle, 0)
end

function lt_MUI_Icon_Monster:HandleTrackIndicator()
  local PosX, PosY
  local TagInfo = self.TagInfoWrap.TagInfo
  self.InEllipse, self.TargetAngle, PosX, PosY = self.MapViewMgr.MapView:CalcEllipseIndicator(TagInfo.LocationX, TagInfo.LocationY)
  if self.CacheTrackInEllipse == nil or self.CacheTrackInEllipse ~= self.InEllipse then
    self.CacheTrackInEllipse = self.InEllipse
    self:SwitchShowState(self.InEllipse)
  end
  if self.InEllipse then
    SPUILib.SetCanvasSlotPosition(self.Widget, self.TagInfoWrap.MapPosX, self.TagInfoWrap.MapPosY)
  else
    self.TargetAngle = self.TargetAngle or 0
    SPUILib.SetCanvasSlotPosition(self.Widget, PosX, PosY)
    SPUILib.SetRenderTransformAngle(self.Widget.Panel_Light, self.TargetAngle + 90)
  end
  return self.InEllipse
end

function lt_MUI_Icon_Monster:SwitchShowState(InEllipse)
  if InEllipse then
    SPUILib.SetRenderOpacity(self.Widget.Panel_Light, 0)
    SPUILib.SetRenderOpacity(self.Widget.Panel_Point, 1)
  else
    SPUILib.SetRenderOpacity(self.Widget.Panel_Light, 1)
    SPUILib.SetRenderOpacity(self.Widget.Panel_Point, 0)
  end
end

function lt_MUI_Icon_Monster:HandleScale()
  if self.BattleRadarModule:GetMonsterType(self.TagInfoWrap.TagInfo.TagID) ~= UE.ESP_MonsterType.Normal then
    SPUILib.SetRenderScale(self.Widget.Panel_Point, self.BigMonsterIconScale, self.BigMonsterIconScale)
    SPUILib.SetRenderScale(self.Widget.Panel_Light, self.BigMonsterIconScale, self.BigMonsterIconScale)
  else
    SPUILib.SetRenderScale(self.Widget.Panel_Point, 1, 1)
    SPUILib.SetRenderScale(self.Widget.Panel_Light, 1, 1)
  end
end

function lt_MUI_Icon_Monster:SetImgLightVisible(bVisible)
  if not self.Widget then
    return
  end
  SPUILib.SetRenderOpacity(self.Widget.Img_Light, bVisible and 1 or 0)
end

function lt_MUI_Icon_Monster:SetImgCircleVisible(bVisible)
  if not self.Widget then
    return
  end
  SPUILib.SetRenderOpacity(self.Widget.Img_Circle, bVisible and 1 or 0)
end

function lt_MUI_Icon_Monster:PlayAttackAlertAni(AnimName, bLoop)
  if not self.Widget then
    return
  end
  if self.CacheAtkAlertAnimName == AnimName and self.CacheAtkAlertAnimLoop == bLoop then
    return
  end
  self.CacheAtkAlertAnimName = AnimName
  self.CacheAtkAlertAnimLoop = bLoop
  local Anim = self.Widget[AnimName]
  if not Anim then
    return
  end
  if bLoop then
    self.Widget:PlayAnimation(Anim, 0, 0)
  else
    self.Widget:PlayAnimation(Anim)
  end
end

function lt_MUI_Icon_Monster:StopAttackAlertAni()
  if not self.Widget then
    return
  end
  self.Widget:StopAllAnimations()
end

return lt_MUI_Icon_Monster
