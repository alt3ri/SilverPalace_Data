local AnchorMap = {
  [1] = {
    0.0,
    0.0,
    0.0,
    0.0
  },
  [2] = {
    0.5,
    0.0,
    0.5,
    0.0
  },
  [3] = {
    1.0,
    0.0,
    1.0,
    0.0
  },
  [4] = {
    0.0,
    0.5,
    0.0,
    0.5
  },
  [5] = {
    0.5,
    0.5,
    0.5,
    0.5
  },
  [6] = {
    1.0,
    0.5,
    1.0,
    0.5
  },
  [7] = {
    0.0,
    1.0,
    0.0,
    1.0
  },
  [8] = {
    0.5,
    1.0,
    0.5,
    1.0
  },
  [9] = {
    1.0,
    1.0,
    1.0,
    1.0
  }
}
local c_UMG_Scenario_Newspaper = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/DynamicControllerBase/c_UMG_Scenario_DynamicControllerBase")

function c_UMG_Scenario_Newspaper:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Title_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Title_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Signature_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Content_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Title_1_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Title_2_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Title_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Title_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Signature_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Signature_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType
  }
end

function c_UMG_Scenario_Newspaper:OnUnInitialize()
  self.Opened3DUIInstanceID = nil
  self.bOpenedAs3DUI = nil
  c_UMG_Scenario_Newspaper.Super.OnUnInitialize(self)
end

function c_UMG_Scenario_Newspaper:OnShow()
end

function c_UMG_Scenario_Newspaper:OnHidden()
end

function c_UMG_Scenario_Newspaper:OnOpenScenarioWidget(OpenData, UIInstanceID)
  self.bOpenedAs3DUI = OpenData and not not OpenData.bIs3DUI
  self.Opened3DUIInstanceID = self.bOpenedAs3DUI and UIInstanceID or nil
  _SP.Logger.Log("c_UMG_Scenario_Newspaper:OnOpenScenarioWidget")
  if OpenData then
    if OpenData and OpenData.BGVisible ~= nil and (OpenData.BGVisible == "false" or OpenData.BGVisible == "False") and self.WidgetBP and self.WidgetBP.Img_Bg then
      self.WidgetBP.Img_Bg:SetVisibility(UE.ESlateVisibility.Hidden)
    end
    self:_InitText(OpenData)
    self:_SetAnchors(OpenData.Anchors)
  end
end

function c_UMG_Scenario_Newspaper:CloseScenarioWidget()
  _SP.Logger.Log("c_UMG_Scenario_Newspaper:CloseScenarioWidget")
  if self.bOpenedAs3DUI then
    local UIInstanceID = self.Opened3DUIInstanceID
    self.Opened3DUIInstanceID = nil
    self:Destroy3DUI(UIInstanceID)
  end
end

function c_UMG_Scenario_Newspaper:_InitText(InOpenData)
  _SP.Logger:Log("c_UMG_Scenario_Newspaper:_InitText")
  if not self.WidgetBP then
    return
  end
  if (InOpenData.Txt_Title_1 == nil or InOpenData.Txt_Title_1 == "") and (nil == InOpenData.Txt_Title_2 or "" == InOpenData.Txt_Title_2) and (nil == InOpenData.Txt_Content or "" == InOpenData.Txt_Content) and (nil == InOpenData.Txt_Signature or "" == InOpenData.Txt_Signature) then
    self.WidgetBP.Img_Bg:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    self.WidgetBP.Img_Bg:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if InOpenData.ShrinkWrapWidth and "" ~= InOpenData.ShrinkWrapWidth then
    local ShrinkWrapWidth = tonumber(InOpenData.ShrinkWrapWidth)
    if ShrinkWrapWidth then
      self:SetWidgetLuaBindingValue("Txt_Title_1_ShrinkWrapWidth", ShrinkWrapWidth)
      self:SetWidgetLuaBindingValue("Txt_Title_2_ShrinkWrapWidth", ShrinkWrapWidth)
      self:SetWidgetLuaBindingValue("Txt_Content_ShrinkWrapWidth", ShrinkWrapWidth)
    end
  end
  self:_SetLocalizedTextItem("Txt_Title_1", InOpenData.Txt_Title_1)
  self:_SetLocalizedTextItem("Txt_Title_2", InOpenData.Txt_Title_2)
  self:_SetLocalizedTextItem("Txt_Content", InOpenData.Txt_Content)
  self:_SetLocalizedTextItem("Txt_Signature", InOpenData.Txt_Signature)
end

function c_UMG_Scenario_Newspaper:_SetAnchors(InAnchors)
  local Slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.ScaleBox_37)
  local anchor = Slot:GetAnchors()
  local anchorIndex = tonumber(InAnchors)
  if not anchorIndex then
    _SP.Logger:Log("c_UMG_Scenario_Newspaper:Anchor parameter is not vaild,please input = %s", tostring(InAnchors))
    return
  end
  local acm = AnchorMap[anchorIndex]
  if acm then
    anchor.Minimum = UE.FVector2D(acm[1], acm[2])
    anchor.Maximum = UE.FVector2D(acm[3], acm[4])
    Slot:SetAnchors(anchor)
  else
    _SP.Logger.Log("c_UMG_Scenario_Newspaper:please input value 1 ~ 9 ")
  end
end

function c_UMG_Scenario_Newspaper:_SetTextFontSize(WidgetName, FontSizeStr)
  if not FontSizeStr or "" == FontSizeStr then
    return
  end
  local TxtWidget = self.WidgetBP[WidgetName]
  if not TxtWidget then
    _SP.Logger:Log("c_UMG_Scenario_Newspaper:_SetTextFontSize WidgetName is nil")
    return
  end
  local fontSize = tonumber(FontSizeStr)
  if not fontSize then
    _SP.Logger:Log("c_UMG_Scenario_Newspaper:_SetTextFontSize FontSizeStr is nil")
    return
  end
  local FontStyle = TxtWidget.Font
  FontStyle.Size = fontSize
  TxtWidget:SetFont(FontStyle)
end

function c_UMG_Scenario_Newspaper:_SetRichTextFontSize(WidgetName, FontSizeStr)
  if not FontSizeStr or "" == FontSizeStr then
    return
  end
  local TxtWidget = self.WidgetBP[WidgetName]
  if not TxtWidget then
    _SP.Logger:Log("c_UMG_Scenario_Newspaper:_SetRichTextFontSize WidgetName is nil")
    return
  end
  local fontSize = tonumber(FontSizeStr)
  if not fontSize then
    _SP.Logger:Log("c_UMG_Scenario_Newspaper:_SetRichTextFontSize FontSizeStr is nil")
    return
  end
  local DefaultStyle = TxtWidget.DefaultTextStyleOverride
  DefaultStyle.Font.Size = fontSize
  TxtWidget:SetDefaultTextStyle(DefaultStyle)
end

function c_UMG_Scenario_Newspaper:_SetLocalizedTextItem(WidgetName, TextIdStr)
  if TextIdStr and "" ~= TextIdStr then
    local TextId = tonumber(TextIdStr)
    self:SetWidgetLuaBindingValue(string.format("%s_Visibility", WidgetName), UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingScenarioLocalized(string.format("%s_Text", WidgetName), TextId)
    if "Txt_Signature" == WidgetName then
      self.WidgetBP.Panel_Signature:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  else
    self:SetWidgetLuaBindingValue(string.format("%s_Visibility", WidgetName), UE.ESlateVisibility.Collapsed)
    if "Txt_Signature" == WidgetName then
      self.WidgetBP.Panel_Signature:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

return c_UMG_Scenario_Newspaper
