local c_UMG_Ashley_Crosshair_V2 = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/Controller/c_UMG_Base_Crosshair_V2")
local ShowHitImgTime = 0.2

function c_UMG_Ashley_Crosshair_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CrosshairHitVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairEnergyNormalVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairEnergyOverheatVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairEnergyVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairPanelVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:SetVMDefaultValue()
  self.BarDynMat1 = self.WidgetBP.Energy_ProgressBar:GetDynamicMaterial()
  self.BarDynMat2 = self.WidgetBP.Energy_ProgressBar_Overheat:GetDynamicMaterial()
  self.BarDynMatProcess1 = self.BarDynMat1:K2_GetVectorParameterValue("MaskProcess")
  self.BarDynMatProcess2 = self.BarDynMat2:K2_GetVectorParameterValue("MaskProcess")
end

function c_UMG_Ashley_Crosshair_V2:SetVMDefaultValue()
  self:SetWidgetLuaBindingValue("CrosshairHitVisi", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("CrosshairEnergyNormalVisi", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("CrosshairEnergyOverheatVisi", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("CrosshairEnergyVisi", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("CrosshairPanelVisi", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Ashley_Crosshair_V2:OnUnInitialize()
  self.BarDynMat1 = nil
  self.BarDynMat2 = nil
  self.BarDynMatProcess1 = nil
  self.BarDynMatProcess2 = nil
end

function c_UMG_Ashley_Crosshair_V2:OnShow()
end

function c_UMG_Ashley_Crosshair_V2:OnHidden()
end

function c_UMG_Ashley_Crosshair_V2:ShowCrosshair(bHas, bSame)
  if bSame and bHas then
    if not self.IsShowState then
      self.IsShowState = true
      self:SetWidgetLuaBindingValue("CrosshairPanelVisi", UE.ESlateVisibility.SelfHitTestInvisible)
    end
  elseif self.IsShowState then
    self.IsShowState = false
    self:SetWidgetLuaBindingValue("CrosshairPanelVisi", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Ashley_Crosshair_V2:SetCrosshairTranslation(TempVal)
  local param1 = -0.3 * TempVal + 23
  local param2 = -1 * param1
  self.WidgetBP.Left_Aim:SetRenderTranslation(UE.FVector2D(param1, 0))
  self.WidgetBP.Right_Aim:SetRenderTranslation(UE.FVector2D(param2, 0))
  self.WidgetBP.VerticalLine:SetRenderTranslation(UE.FVector2D(0, param2))
  self.WidgetBP.Left_Aim_1:SetRenderTranslation(UE.FVector2D(param1, 0))
  self.WidgetBP.Right_Aim_1:SetRenderTranslation(UE.FVector2D(param2, 0))
  self.WidgetBP.Hit_VerticalLine:SetRenderTranslation(UE.FVector2D(0, param2))
end

function c_UMG_Ashley_Crosshair_V2:ShowCrosshairShot(CharacterInfo)
end

function c_UMG_Ashley_Crosshair_V2:ShowCrosshairHit(IsShow)
  if not IsShow then
    self:SetWidgetLuaBindingValue("CrosshairHitVisi", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("CrosshairHitVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  return ShowHitImgTime
end

function c_UMG_Ashley_Crosshair_V2:ShowCrosshairAimAtEnemy(IsAim)
end

function c_UMG_Ashley_Crosshair_V2:UpdateEnergyInfoByTick(UpdateUIInfoParamTab)
  if not self.BarDynMat1 or not self.BarDynMat2 then
    return
  end
  local BarPercent = 0
  if nil ~= UpdateUIInfoParamTab[3] and nil ~= UpdateUIInfoParamTab[4] and 0 ~= UpdateUIInfoParamTab[4] then
    BarPercent = UpdateUIInfoParamTab[3] / UpdateUIInfoParamTab[4]
  end
  if UpdateUIInfoParamTab[2] then
    self:SetWidgetLuaBindingValue("CrosshairEnergyVisi", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("CrosshairEnergyVisi", UE.ESlateVisibility.SelfHitTestInvisible)
    if self.BarDynMat1 then
      self.BarDynMatProcess1.R = 0.12 + BarPercent * 0.76
      self.BarDynMat1:SetVectorParameterValue("MaskProcess", self.BarDynMatProcess1)
    end
    if self.BarDynMat2 then
      self.BarDynMatProcess2.R = 0.12 + BarPercent * 0.76
      self.BarDynMat2:SetVectorParameterValue("MaskProcess", self.BarDynMatProcess2)
    end
    if UpdateUIInfoParamTab[1] then
      self:SetWidgetLuaBindingValue("CrosshairEnergyNormalVisi", UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue("CrosshairEnergyOverheatVisi", UE.ESlateVisibility.SelfHitTestInvisible)
    else
      self:SetWidgetLuaBindingValue("CrosshairEnergyNormalVisi", UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingValue("CrosshairEnergyOverheatVisi", UE.ESlateVisibility.Collapsed)
    end
    self.CurABarPercent = BarPercent
  end
end

function c_UMG_Ashley_Crosshair_V2:SetIsFireFail(isFireFail)
  if isFireFail and self.isFireFail ~= isFireFail and not self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Overheat_Switch) then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Overheat_Switch)
  end
  self.isFireFail = isFireFail
end

return c_UMG_Ashley_Crosshair_V2
