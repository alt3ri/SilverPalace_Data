local c_UMG_Gratia_Crosshair = _SP.MakeClass("Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIBase/Controller/c_UMG_Base_Crosshair")

function c_UMG_Gratia_Crosshair:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CrosshairPanelVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:SetVMDefaultValue()
end

function c_UMG_Gratia_Crosshair:SetVMDefaultValue()
  self:SetWidgetLuaBindingValue("CrosshairPanelVisi", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Gratia_Crosshair:OnUnInitialize()
end

function c_UMG_Gratia_Crosshair:OnShow()
end

function c_UMG_Gratia_Crosshair:OnHidden()
end

function c_UMG_Gratia_Crosshair:ShowCrosshair(bHas, bSame)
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

function c_UMG_Gratia_Crosshair:ShowCrosshairShot(CharacterInfo)
end

function c_UMG_Gratia_Crosshair:ShowCrosshairHit(IsShow)
end

function c_UMG_Gratia_Crosshair:ShowCrosshairAimAtEnemy(IsAim)
end

return c_UMG_Gratia_Crosshair
