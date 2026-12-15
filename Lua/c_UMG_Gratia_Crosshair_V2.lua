local c_UMG_Gratia_Crosshair_V2 = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/Controller/c_UMG_Base_Crosshair_V2")

function c_UMG_Gratia_Crosshair_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CrosshairPanelVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:SetVMDefaultValue()
end

function c_UMG_Gratia_Crosshair_V2:SetVMDefaultValue()
  self:SetWidgetLuaBindingValue("CrosshairPanelVisi", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Gratia_Crosshair_V2:OnUnInitialize()
end

function c_UMG_Gratia_Crosshair_V2:OnShow()
end

function c_UMG_Gratia_Crosshair_V2:OnHidden()
end

function c_UMG_Gratia_Crosshair_V2:ShowCrosshair(bHas, bSame)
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

function c_UMG_Gratia_Crosshair_V2:ShowCrosshairShot(CharacterInfo)
end

function c_UMG_Gratia_Crosshair_V2:ShowCrosshairHit(IsShow)
end

function c_UMG_Gratia_Crosshair_V2:ShowCrosshairAimAtEnemy(IsAim)
end

return c_UMG_Gratia_Crosshair_V2
