local c_UMG_Common_ReconnectTips = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_ReconnectTips:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ReConnectingTips = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self:SetWidgetLuaBindingLocalizedText("ReConnectingTips", 1000100005)
end

function c_UMG_Common_ReconnectTips:OnUnInitialize()
end

function c_UMG_Common_ReconnectTips:OnShow()
  local content = _SP.MultiLanguageManager:GetLanguageTransData(1000100005)
  self:SetWidgetLuaBindingValue("ReConnectingTips", content)
  if self.WidgetBP.In ~= nil then
    self.WidgetBP:PlayAnimation(self.WidgetBP.In, 0, 1)
  end
end

function c_UMG_Common_ReconnectTips:OnHidden()
end

return c_UMG_Common_ReconnectTips
