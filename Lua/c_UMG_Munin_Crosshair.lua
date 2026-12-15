local c_UMG_Munin_Crosshair = _SP.MakeClass("Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIBase/Controller/c_UMG_Base_Crosshair")
local ShowHitImgTime = 0.2

function c_UMG_Munin_Crosshair:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CrosshairHitVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairPanelVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:SetVMDefaultValue()
  self.CrosshairIconOpacityDefault = self.ViewModel.CrosshairIconOpacity
end

function c_UMG_Munin_Crosshair:SetVMDefaultValue()
  self:SetWidgetLuaBindingValue("CrosshairHitVisi", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("CrosshairPanelVisi", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Munin_Crosshair:OnUnInitialize()
end

function c_UMG_Munin_Crosshair:OnShow()
end

function c_UMG_Munin_Crosshair:OnHidden()
end

function c_UMG_Munin_Crosshair:ShowCrosshair(bHas, bSame)
  if bSame and bHas then
    if not self.IsShowState then
      self.IsShowState = true
      self:SetWidgetLuaBindingValue("CrosshairPanelVisi", UE.ESlateVisibility.SelfHitTestInvisible)
      self.ParentSubModule:CheckShowStrengthen(true)
    end
  elseif self.IsShowState then
    self.IsShowState = false
    self:SetWidgetLuaBindingValue("CrosshairPanelVisi", UE.ESlateVisibility.Collapsed)
    self.ParentSubModule:CheckShowStrengthen(false)
  end
end

function c_UMG_Munin_Crosshair:SetCrosshairTranslation(TempVal)
  local param1 = (TempVal - 50) * 0.3
  local param2 = -1 * param1
  self.WidgetBP.Left_Aim:SetRenderTranslation(UE.FVector2D(param2, 0))
  self.WidgetBP.Right_Aim:SetRenderTranslation(UE.FVector2D(param1, 0))
end

function c_UMG_Munin_Crosshair:ShowCrosshairShot(CharacterInfo)
end

function c_UMG_Munin_Crosshair:ShowCrosshairHit(IsShow)
  if not IsShow then
    self:SetWidgetLuaBindingValue("CrosshairHitVisi", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("CrosshairHitVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  return ShowHitImgTime
end

function c_UMG_Munin_Crosshair:ShowCrosshairAimAtEnemy(IsAim)
end

return c_UMG_Munin_Crosshair
