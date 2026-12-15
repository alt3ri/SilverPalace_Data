local c_UMG_Coffee_Subtitle = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Coffee_Subtitle:_GetSettlementSystem()
  return self.ParentSubModule and self.ParentSubModule:GetSubModuleSystem("SysSettlementUI")
end

function c_UMG_Coffee_Subtitle:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Star_1_Switcher_Collection_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Star_2_Switcher_Collection_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Star_3_Switcher_Collection_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    HorizontalBox_50_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
end

function c_UMG_Coffee_Subtitle:OnUnInitialize()
end

function c_UMG_Coffee_Subtitle:OnShow()
  self:_Refresh()
end

function c_UMG_Coffee_Subtitle:OnHidden()
end

function c_UMG_Coffee_Subtitle:_Refresh()
  local sys = self:_GetSettlementSystem()
  if not sys then
    return
  end
  local active = sys:GetActiveParams()
  if not active then
    return
  end
  if active.bSkipFirstPage then
    self:SetWidgetLuaBindingValue("HorizontalBox_50_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("HorizontalBox_50_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  if locIDs.CoffeeMake_Subtitle_Title and locIDs.CoffeeMake_Subtitle_Title > 0 then
    self:SetWidgetLuaBindingLocalizedText("Txt_Title_Text", locIDs.CoffeeMake_Subtitle_Title)
  end
  local starIndexes = active.StarIndexes
  self:SetWidgetLuaBindingValue("Star_1_Switcher_Collection_ActiveWidgetIndex", starIndexes and self:_IndexContains(starIndexes, 1) and 1 or 0)
  self:SetWidgetLuaBindingValue("Star_2_Switcher_Collection_ActiveWidgetIndex", starIndexes and self:_IndexContains(starIndexes, 2) and 1 or 0)
  self:SetWidgetLuaBindingValue("Star_3_Switcher_Collection_ActiveWidgetIndex", starIndexes and self:_IndexContains(starIndexes, 3) and 1 or 0)
end

function c_UMG_Coffee_Subtitle:_IndexContains(arr, val)
  if not arr then
    return false
  end
  for _, v in ipairs(arr) do
    if v == val then
      return true
    end
  end
  return false
end

return c_UMG_Coffee_Subtitle
