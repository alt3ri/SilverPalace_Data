local c_UMG_Preview_FeatureInfo = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Preview_FeatureInfo:OnInitialize()
end

function c_UMG_Preview_FeatureInfo:OnUnInitialize()
end

function c_UMG_Preview_FeatureInfo:OnShow()
  self:MLET_OnTextChanged(self.WidgetBP.MLET:GetText())
end

function c_UMG_Preview_FeatureInfo:OnHidden()
end

function c_UMG_Preview_FeatureInfo:json_escape(str)
  str = str:gsub("\\", "\\\\")
  str = str:gsub("\"", "\\\"")
  str = str:gsub("\b", "\\b")
  str = str:gsub("\f", "\\f")
  str = str:gsub("\n", "\\n")
  str = str:gsub("\r", "\\r")
  str = str:gsub("\t", "\\t")
  return str
end

function c_UMG_Preview_FeatureInfo:Button_Copy_Escape_OnButtonClicked()
  local Text = self.WidgetBP.UMG_WidgetParser_Content.RichText:GetText()
  local escaped = self:json_escape(Text)
  UE.USPFunctionLibrary.ClipboardCopy(escaped)
end

function c_UMG_Preview_FeatureInfo:Button_Copy_OnButtonClicked()
  local Text = self.WidgetBP.UMG_WidgetParser_Content.RichText:GetText()
  UE.USPFunctionLibrary.ClipboardCopy(Text)
end

function c_UMG_Preview_FeatureInfo:MLET_OnTextChanged(content)
  self.WidgetBP.UMG_WidgetParser_Content.RichText:SetText(content)
end

function c_UMG_Preview_FeatureInfo:Button_Close_OnButtonClicked()
  self.ViewModel:CloseWidget("UMG_Preview_FeatureInfo")
end

return c_UMG_Preview_FeatureInfo
