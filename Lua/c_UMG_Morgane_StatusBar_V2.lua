local c_UMG_Morgane_StatusBar_V2 = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/Controller/c_UMG_Base_StatusBar_V2")

function c_UMG_Morgane_StatusBar_V2:OnInitialize()
  self.Super.Super:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self:ResetData()
  self:FormatSplineData()
  self.DelayHighLightMat = self.WidgetBP.Image_DelayHighLight:GetDynamicMaterial()
  local EnergyAddValue = self.WidgetBP.EnergyAddValue or 30
  self.DelayController = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/Util/lt_StatusBarDelayV2").New(0, 1, 0.2, EnergyAddValue, false)
  self.DelayController:SetCheckEnergyDeltaOffset(1)
  self.AngleRate = self.WidgetBP.AngleRate or 0
end

function c_UMG_Morgane_StatusBar_V2:FormatSplineData()
  self.SplinePointCount = self.WidgetBP.SplineWidget_Energy:GetNumberOfSplinePoints()
  self.LocationAtSplineStart = self.WidgetBP.SplineWidget_Energy:GetLocationAtSplineInputKey(0, UE.EUMGSplineCoordinateSpace.Local)
  self.LocationAtSplineEnd = self.WidgetBP.SplineWidget_Energy:GetLocationAtSplineInputKey((self.SplinePointCount or 1) - 1, UE.EUMGSplineCoordinateSpace.Local)
end

function c_UMG_Morgane_StatusBar_V2:ResetData()
  self.CurBarPercent = nil
  self.CursorPosPer = 0.6
  self.bIsInit = false
  self.bInSkill = false
end

function c_UMG_Morgane_StatusBar_V2:OnUnInitialize()
  self.BarRecoveryDynMat = nil
  self.BarRecoveryHDynMat = nil
  self.Super.Super:OnUnInitialize()
  if self.DelayController then
    self.DelayController:OnDestruct()
  end
end

function c_UMG_Morgane_StatusBar_V2:OnShow()
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.RefreshBindKeyState)
  self:RefreshBindKeyState()
  self:SetKeyTipsShow(true)
  self:ResetData()
  self:BindInputEvent()
end

function c_UMG_Morgane_StatusBar_V2:OnHidden()
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
  end
  self:UnbindInputEvent()
  self:ResetData()
  self.Super.Super:OnHidden()
end

function c_UMG_Morgane_StatusBar_V2:UpdateEnergyInfoByTick(UpdateUIInfoParamTab, TickDeltaTime)
  local BarPercent = 0
  if nil ~= UpdateUIInfoParamTab[1] and nil ~= UpdateUIInfoParamTab[2] and 0 ~= UpdateUIInfoParamTab[2] then
    BarPercent = UpdateUIInfoParamTab[1] / UpdateUIInfoParamTab[2]
  else
    return
  end
  if not self.bIsInit then
    self.DelayController.DelayPercent = BarPercent
    self.DelayController.CurPercent = BarPercent
    self.CurBarPercent = BarPercent
    self:InitEnergy(BarPercent)
    self.bIsInit = true
    return
  end
  local curPer, delayPer = self.DelayController:UpdatePercent(BarPercent, TickDeltaTime)
  if self.DelayHighLightMat then
    if BarPercent > 0 and BarPercent < 1 and curPer ~= delayPer then
      self.WidgetBP.Image_DelayHighLight:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.DelayHighLightMat:SetScalarParameterValue("Percent", curPer)
    else
      self.WidgetBP.Image_DelayHighLight:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  self:UpdateAnim(BarPercent)
  self.WidgetBP.ProgressBar_Normal:SetPercent(delayPer)
  self.WidgetBP.ProgressBar_Normal_Glow:SetPercent(delayPer)
  self.WidgetBP.ProgressBar_Delay:SetPercent(curPer)
  self.WidgetBP.Fx_ProgressBar_Normal:SetPercent(curPer)
  self.CurBarPercent = BarPercent
end

function c_UMG_Morgane_StatusBar_V2:InitEnergy(BarPercent)
  self.WidgetBP.ProgressBar_Normal:SetPercent(BarPercent)
  self.WidgetBP.ProgressBar_Delay:SetPercent(BarPercent)
  if self.CursorPosPer and self.CursorPosPer > 0 then
    if BarPercent >= self.CursorPosPer then
      self.WidgetBP:PlayAnimationTimeRange(self.WidgetBP.Anim_Energy_Change, self.WidgetBP.Anim_Energy_Change:GetEndTime() - 0.02, 0, 1, UE.EUMGSequencePlayMode.Reverse)
    else
      self:PlayAnimation("Anim_Energy_Change", self.WidgetBP.Anim_Energy_Change:GetEndTime() - 0.02)
    end
  end
  if BarPercent >= 0.99 then
    self:PlayAnimation("Anim_Energy_RecoveryAll", self.WidgetBP.Anim_Energy_RecoveryAll:GetEndTime() - 0.02)
  end
end

function c_UMG_Morgane_StatusBar_V2:UpdateAnim(BarPercent)
  if not self.CurBarPercent then
    return
  end
  self:SetCostEffectShow(false)
  if BarPercent > self.CurBarPercent then
    if self.CursorPosPer and self.CursorPosPer > 0 then
      if self.CurBarPercent < self.CursorPosPer and BarPercent >= self.CursorPosPer then
        self:PlayAnimation("Anim_Energy_Half")
      end
      if self.CurBarPercent < 0.99 and BarPercent >= 0.99 then
        self:PlayAnimation("Anim_Energy_RecoveryAll")
      end
    end
    if self.bPlayCostAnim then
      self:PlayAnimation("Anim_SubEffectShow_Out")
      self.bPlayCostAnim = false
    end
  elseif BarPercent < self.CurBarPercent then
    if self.bInSkill then
      if not self.bPlayCostAnim then
        self:PlayAnimation("Anim_SubEffectShow")
        self.bPlayCostAnim = true
      end
      self.bPlayChangeAnim = false
      self:SetCostEffectShow(true, BarPercent)
    elseif self.CursorPosPer and self.CursorPosPer > 0 and BarPercent < self.CursorPosPer then
      self:PlayAnimation("Anim_Energy_Change", self.WidgetBP.Anim_Energy_Change:GetEndTime() - 0.02)
    end
  end
  if BarPercent >= self.CurBarPercent and not self.bPlayChangeAnim then
    if self.CursorPosPer and self.CursorPosPer > 0 and BarPercent < self.CursorPosPer then
      self:PlayAnimation("Anim_Energy_Change")
    end
    self.bPlayChangeAnim = true
  end
end

function c_UMG_Morgane_StatusBar_V2:SetCostEffectShow(bShow, BarPercent)
  if not bShow then
    self.WidgetBP.CanvasPanel_Clip:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  self.WidgetBP.CanvasPanel_Clip:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  local TargetLocation = self:GetSplineLocaitonByPercent(BarPercent)
  self.WidgetBP.Panel_SubEffect.Slot:SetPosition(TargetLocation)
  local DirectionAtSpline = self:GetSplineDirectionByPercent(BarPercent)
  local Angle = self:Direction2Anage(DirectionAtSpline) * self.AngleRate
  self.WidgetBP.Panel_SubEffect:SetRenderTransformAngle(Angle)
end

function c_UMG_Morgane_StatusBar_V2:GetSplineLocaitonByPercent(Percent)
  local Location = UE.FVector2D(0, 0)
  if not self.LocationAtSplineStart then
    return Location
  end
  if not self.LocationAtSplineEnd then
    return Location
  end
  if not self.SplinePointCount then
    return Location
  end
  local LocationX = UE.UKismetMathLibrary.Lerp(self.LocationAtSplineStart.X, self.LocationAtSplineEnd.X, Percent)
  local SplineKey = Percent * ((self.SplinePointCount or 1) - 1)
  local LocationAtSpline = self.WidgetBP.SplineWidget_Energy:GetLocationAtSplineInputKey(SplineKey, UE.EUMGSplineCoordinateSpace.Local)
  Location.X = LocationX
  Location.Y = LocationAtSpline.Y
  return Location
end

function c_UMG_Morgane_StatusBar_V2:GetSplineDirectionByPercent(Percent)
  local SplineKey = Percent * ((self.SplinePointCount or 1) - 1)
  local DirectionAtSpline = self.WidgetBP.SplineWidget_Energy:GetDirectionAtSplineInputKey(SplineKey, UE.EUMGSplineCoordinateSpace.Local)
  return DirectionAtSpline
end

function c_UMG_Morgane_StatusBar_V2:Direction2Anage(Direction)
  if nil == Direction then
    return 0
  end
  local radians = math.atan(Direction.Y, Direction.X)
  local degrees = radians * 180 / math.pi
  return degrees
end

function c_UMG_Morgane_StatusBar_V2:RefreshBindKeyState()
  local GameSettingSubModule = self:GetOtherSubModule("GameSettingSubModule")
  if nil == GameSettingSubModule then
    _SP.Logger.LogWarn("c_UMG_Cynthia_StatusBar:RefreshBindKeyState GameSettingSubModule is nil")
    return
  end
  self:SetWidgetLuaBindingValue("Key_StrafeSkill", self:MatchKeyImg(GameSettingSubModule:GetPlayerMappingCurrentKey("Attack")))
  self:SetWidgetLuaBindingValue("Key_StrafeSkill_2", self:MatchKeyImg(GameSettingSubModule:GetPlayerMappingCurrentKey("StrafeSkill")))
end

function c_UMG_Morgane_StatusBar_V2:UpdateEnergyCursorPos(CursorPosPer)
  if self.CursorPosPer and self.CursorPosPer == CursorPosPer then
    return
  end
  local SlotLeft = UE.UWidgetLayoutLibrary.SlotAsHorizontalBoxSlot(self.WidgetBP.Spacer_Left)
  local SlotRight = UE.UWidgetLayoutLibrary.SlotAsHorizontalBoxSlot(self.WidgetBP.Spacer_Right)
  if SlotLeft and SlotRight then
    local LeftSize = UE.FSlateChildSize()
    LeftSize.Value = CursorPosPer
    LeftSize.SizeRule = UE.ESlateSizeRule.Fill
    SlotLeft:SetSize(LeftSize)
    local RightSize = UE.FSlateChildSize()
    RightSize.Value = 1 - CursorPosPer
    RightSize.SizeRule = UE.ESlateSizeRule.Fill
    SlotRight:SetSize(RightSize)
  end
  self.CursorPosPer = CursorPosPer
end

function c_UMG_Morgane_StatusBar_V2:BindInputEvent()
  local InputSys = self:GetOtherSubModule("InputSystem")
  if InputSys and not self.LK_Key_Mouse2_Handle then
    self.LK_Key_Mouse2_Handle = InputSys:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.Fighting, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_E, UE.ESPInputTriggerType.Pressed, self, self.OnPlayerInputE)
  end
end

function c_UMG_Morgane_StatusBar_V2:UnbindInputEvent()
  local InputSys = self:GetOtherSubModule("InputSystem")
  if InputSys and self.LK_Key_Mouse2_Handle then
    InputSys:UnBindLogicKeyEvent(self.LK_Key_Mouse2_Handle)
    self.LK_Key_Mouse2_Handle = nil
  end
end

function c_UMG_Morgane_StatusBar_V2:OnPlayerInputE()
  if self:CanDoSkill() then
    return
  end
  self:PlayAnimation("Anim_Energy_Empty")
end

function c_UMG_Morgane_StatusBar_V2:CanDoSkill()
  if not self.CursorPosPer or self.CursorPosPer <= 0 then
    return true
  end
  if not self.CurBarPercent then
    return true
  end
  if self.CurBarPercent >= self.CursorPosPer then
    return true
  end
  if self.bInSkill then
    return true
  end
  return false
end

function c_UMG_Morgane_StatusBar_V2:SetIsInSkill(bInSkill)
  self.bInSkill = bInSkill
end

return c_UMG_Morgane_StatusBar_V2
