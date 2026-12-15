local c_UMG_Bensen_UltimateCustom_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Bensen_UltimateCustom_V2:OnInitialize()
end

function c_UMG_Bensen_UltimateCustom_V2:OnUnInitialize()
end

function c_UMG_Bensen_UltimateCustom_V2:OnShow()
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.bActive = false
end

function c_UMG_Bensen_UltimateCustom_V2:OnHidden()
end

function c_UMG_Bensen_UltimateCustom_V2:UpdateUltimateCustomState(bActive)
  if bActive == self.bActive then
    return
  end
  self.WidgetBP:SetVisibility(bActive and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self.bActive = bActive
end

return c_UMG_Bensen_UltimateCustom_V2
