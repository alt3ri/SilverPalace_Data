local c_UMG_Common_RedDot = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_RedDot:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_New_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Number_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_CD_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
  self.NumberCount = 0
  self:SetTimedCDText("")
  self:InitTitleText()
  self:UpdateNumberText(0)
end

function c_UMG_Common_RedDot:OnUnInitialize()
end

function c_UMG_Common_RedDot:OnShow()
end

function c_UMG_Common_RedDot:OnHidden()
end

function c_UMG_Common_RedDot:InitTitleText()
  if self.NodeStyleType == _SP.DataManager.DataEnumTypeConfig.RedDotNodeStyle.New then
    local LanguageId = _SP.UIManager.UIRedDotManager:GetTitleTextMultiLanguageId(self.NodeStyleType)
    if LanguageId then
      self:SetWidgetLuaBindingLocalizedText("Txt_New_Text", LanguageId)
    end
  end
end

function c_UMG_Common_RedDot:UpdateNumberText(NumberCount)
  if self.NodeStyleType ~= _SP.DataManager.DataEnumTypeConfig.RedDotNodeStyle.Number then
    return
  end
  if NumberCount > 99 then
    self:SetWidgetLuaBindingValue("WidgetSwitcher_State_ActiveWidgetIndex", 1)
    self:SetWidgetLuaBindingValue("Txt_Number_Text", "")
  else
    self:SetWidgetLuaBindingValue("WidgetSwitcher_State_ActiveWidgetIndex", 0)
    self:SetWidgetLuaBindingValue("Txt_Number_Text", tostring(NumberCount))
  end
end

function c_UMG_Common_RedDot:SetNumberCount(NumberCount)
  if self.NodeStyleType ~= _SP.DataManager.DataEnumTypeConfig.RedDotNodeStyle.Number then
    return
  end
  self.NumberCount = math.max(NumberCount or 0, 0)
  self:UpdateNumberText(NumberCount)
end

function c_UMG_Common_RedDot:NumberCountChange(DeltaNum)
  if type(DeltaNum) ~= "number" then
    return
  end
  self:SetNumberCount(self.NumberCount + DeltaNum)
end

function c_UMG_Common_RedDot:SetTimedCDText(Text)
  if self.NodeStyleType ~= _SP.DataManager.DataEnumTypeConfig.RedDotNodeStyle.TimedItem_HighPriority and self.NodeStyleType ~= _SP.DataManager.DataEnumTypeConfig.RedDotNodeStyle.TimedItem_MediumPriority and self.NodeStyleType ~= _SP.DataManager.DataEnumTypeConfig.RedDotNodeStyle.TimedItem_LowPriority then
    return
  end
  self:SetWidgetLuaBindingValue("Text_CD_Text", Text)
end

return c_UMG_Common_RedDot
