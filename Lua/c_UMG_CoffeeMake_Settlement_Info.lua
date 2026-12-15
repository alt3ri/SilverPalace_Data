local c_c_UMG_CoffeeMake_Settlement_Info = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_c_UMG_CoffeeMake_Settlement_Info:_GetSettlementSystem()
  return self.ParentSubModule and self.ParentSubModule:GetSubModuleSystem("SysSettlementUI")
end

function c_c_UMG_CoffeeMake_Settlement_Info:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_CoffeeMake_Settlement_Info_Right_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CoffeeMake_Settlement_Info_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CoffeeMake_Settlement_Info_Left_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CoffeeMake_Settlement_Info_Left_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CoffeeMake_Settlement_Info_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CoffeeMake_Settlement_Info_Right_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
end

function c_c_UMG_CoffeeMake_Settlement_Info:OnUnInitialize()
end

function c_c_UMG_CoffeeMake_Settlement_Info:OnShow()
  self:_Refresh()
end

function c_c_UMG_CoffeeMake_Settlement_Info:OnHidden()
end

function c_c_UMG_CoffeeMake_Settlement_Info:_Refresh()
  local sys = self:_GetSettlementSystem()
  if not sys then
    return
  end
  local active = sys:GetActiveParams()
  if not active then
    return
  end
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  if locIDs.CoffeeMake_Info_Title and locIDs.CoffeeMake_Info_Title > 0 then
    self:SetWidgetLuaBindingLocalizedText("UMG_CoffeeMake_Settlement_Info_Txt_Title_Text", locIDs.CoffeeMake_Info_Title)
  end
  local orderCount = active.OrderCount or 0
  if locIDs.CoffeeMake_Info_LeftTitle and locIDs.CoffeeMake_Info_LeftTitle > 0 then
    self:SetWidgetLuaBindingLocalizedText("UMG_CoffeeMake_Settlement_Info_Left_Txt_Title_Text", locIDs.CoffeeMake_Info_LeftTitle)
  end
  self:SetWidgetLuaBindingValue("UMG_CoffeeMake_Settlement_Info_Left_Txt_Num_Text", tostring(orderCount))
  local costSeconds = active.CostSeconds or 0
  if locIDs.CoffeeMake_Info_RightTitle and locIDs.CoffeeMake_Info_RightTitle > 0 then
    self:SetWidgetLuaBindingLocalizedText("UMG_CoffeeMake_Settlement_Info_Right_Txt_Title_Text", locIDs.CoffeeMake_Info_RightTitle)
  end
  local timeText = self:_FormatSeconds(costSeconds)
  self:SetWidgetLuaBindingValue("UMG_CoffeeMake_Settlement_Info_Right_Txt_Num_Text", timeText)
  local totalScore = active.TotalScore or 0
  self:SetWidgetLuaBindingValue("UMG_CoffeeMake_Settlement_Info_Txt_Num_Text", tostring(totalScore))
end

function c_c_UMG_CoffeeMake_Settlement_Info:_FormatSeconds(seconds)
  if not seconds or seconds <= 0 then
    return "--"
  end
  local m = math.floor(seconds / 60)
  local s = seconds % 60
  return string.format("%d:%02d", m, s)
end

return c_c_UMG_CoffeeMake_Settlement_Info
