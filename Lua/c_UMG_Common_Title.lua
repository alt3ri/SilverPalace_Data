local c_UMG_Common_Title = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_Common_Title:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Size_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_Common_Title:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_Common_Title:OnShow()
end

function c_UMG_Common_Title:SetCommonTitle(imgPath, TextTitleID, TextSystemID)
  if imgPath then
    self.IconLoader:LoadIcon(imgPath, self, self.OnLoadIcon)
  end
  if TextSystemID then
    local bHasTranslated, TransContent = _SP.UIUtil.GetStaticNameMaskText(TextSystemID)
    if not bHasTranslated then
      self:SetWidgetLuaBindingLocalizedText("Txt_System_Text", TextSystemID)
    else
      self:SetWidgetLuaBindingValue("Txt_System_Text", TransContent)
    end
  end
  if TextTitleID then
    self:SetWidgetLuaBindingLocalizedText("Txt_Title_Text", TextTitleID)
    self:SetWidgetLuaBindingValue("Size_Title_Visibility", UE.ESlateVisibility.Visible)
  else
    self:SetWidgetLuaBindingValue("Size_Title_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Common_Title:OnHidden()
end

function c_UMG_Common_Title:OnLoadIcon(imgPath)
  if not self then
    return
  end
  local widgetBP = self.WidgetBP
  if not widgetBP then
    return
  end
  local imgIcon = widgetBP.Img_Icon
  if not imgIcon then
    return
  end
  local DynamicMaterial = imgIcon:GetDynamicMaterial()
  if DynamicMaterial then
    DynamicMaterial:SetTextureParameterValue("MaskTexture", imgPath)
  end
end

return c_UMG_Common_Title
