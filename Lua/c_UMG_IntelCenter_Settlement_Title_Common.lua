local c_UMG_IntelCenter_Settlement_Title_Common = _SP.MakeClass("Module/CommonSubModule/SubModule_IntelCenter_SettlementUI/SettlementStep/IntelSettlementStepControllerBase")

function c_UMG_IntelCenter_Settlement_Title_Common:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Icon_Title_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Icon_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    VFX_Icon_Title_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    VFX_Icon_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self._icon_loader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_IntelCenter_Settlement_Title_Common:OnUnInitialize()
  if self._icon_loader ~= nil then
    self._icon_loader:UnInitializeIconLoader()
    self._icon_loader = nil
  end
end

function c_UMG_IntelCenter_Settlement_Title_Common:OnShow()
  local step = self:GetSettlementStep()
  local flow = nil ~= step and step:GetSettlementFlowSystem() or nil
  if nil == flow then
    return
  end
  local row = self:_GetTitleConfig(flow:GetCurrentProxyName(), flow)
  if nil == row then
    return
  end
  local is_complete = step:IsComplete() == true
  local title = is_complete and row.Title_Complete or row.Title_Interrupt
  local icon_path = is_complete and row.IconPath_Complete or row.IconPath_Interrupt
  if nil ~= tonumber(title) and tonumber(title) > 0 then
    self:SetWidgetLuaBindingLocalizedText("Text_Title_Text", tonumber(title))
  else
    self:SetWidgetLuaBindingValue("Text_Title_Text", title or "")
  end
  if type(icon_path) == "string" and "" ~= icon_path and nil ~= self._icon_loader then
    if nil ~= self.WidgetBP.Icon_Title then
      self._icon_loader:LoadIcon(icon_path, self, self._OnTitleIconLoaded, self.WidgetBP.Icon_Title)
    end
    if nil ~= self.WidgetBP.VFX_Icon_Title then
      self._icon_loader:LoadIcon(icon_path, self, self._OnTitleIconLoaded, self.WidgetBP.VFX_Icon_Title, true)
    end
  end
end

function c_UMG_IntelCenter_Settlement_Title_Common:OnHidden()
end

function c_UMG_IntelCenter_Settlement_Title_Common:_GetTitleConfig(proxy_name, flow)
  local result
  local table_type = _SP.DataManager.DBConfig.TableType.C_IntelCenterSettlementTitle
  local table_data = nil ~= table_type and _SP.DataManager:GetTable(table_type) or nil
  for _, row in pairs(table_data or {}) do
    if row.Proxy == proxy_name then
      if nil ~= result then
        flow:ReportConfigurationError(string.format("C_IntelCenterSettlementTitle duplicate Proxy row: %s", tostring(proxy_name)), false)
        return nil
      end
      result = row
    end
  end
  if nil == result then
    flow:ReportConfigurationError(string.format("C_IntelCenterSettlementTitle missing Proxy row: %s", tostring(proxy_name)), false)
  end
  return result
end

function c_UMG_IntelCenter_Settlement_Title_Common:_OnTitleIconLoaded(texture, image, IsMaterial)
  if nil ~= texture and nil ~= image and nil ~= image.SetBrushFromTexture then
    if IsMaterial then
      local material = image:GetDynamicMaterial()
      if nil ~= material then
        material:SetTextureParameterValue("BaseColorTexture", texture)
      end
    else
      image:SetBrushFromTexture(texture)
    end
  end
end

return c_UMG_IntelCenter_Settlement_Title_Common
