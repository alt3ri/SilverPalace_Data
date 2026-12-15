local c_UMG_Munin_Crosshair_V2 = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUIBase/Controller/c_UMG_Base_Crosshair")
local ShowHitImgTime = 0.2

function c_UMG_Munin_Crosshair_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CrosshairHitVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairPanelVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:SetVMDefaultValue()
  self.CrosshairIconOpacityDefault = self.ViewModel.CrosshairIconOpacity
end

function c_UMG_Munin_Crosshair_V2:SetVMDefaultValue()
  self:SetWidgetLuaBindingValue("CrosshairHitVisi", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("CrosshairPanelVisi", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Munin_Crosshair_V2:OnUnInitialize()
end

function c_UMG_Munin_Crosshair_V2:OnShow()
  self:SetVMDefaultValue()
end

function c_UMG_Munin_Crosshair_V2:OnHidden()
end

function c_UMG_Munin_Crosshair_V2:ShowCrosshair(bHas, bSame)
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

function c_UMG_Munin_Crosshair_V2:SetCrosshairTranslation(TempVal)
  local param1 = (TempVal - 50) * 0.3
  local param2 = -1 * param1
  self.WidgetBP.Left_Aim:SetRenderTranslation(UE.FVector2D(param2, 0))
  self.WidgetBP.Right_Aim:SetRenderTranslation(UE.FVector2D(param1, 0))
end

function c_UMG_Munin_Crosshair_V2:ShowCrosshairShot(CharacterInfo)
end

function c_UMG_Munin_Crosshair_V2:ShowCrosshairHit(IsShow)
  if not IsShow then
    self:SetWidgetLuaBindingValue("CrosshairHitVisi", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("CrosshairHitVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  return ShowHitImgTime
end

function c_UMG_Munin_Crosshair_V2:ShowCrosshairAimAtEnemy(IsAim)
end

return c_UMG_Munin_Crosshair_V2
