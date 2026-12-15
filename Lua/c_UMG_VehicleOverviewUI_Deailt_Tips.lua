local c_UMG_VehicleOverviewUI_Deailt_Tips = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SuspensionPrompt_ItemBase)

function c_UMG_VehicleOverviewUI_Deailt_Tips:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Desc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
end

function c_UMG_VehicleOverviewUI_Deailt_Tips:OnUnInitialize()
end

function c_UMG_VehicleOverviewUI_Deailt_Tips:OnShow()
end

function c_UMG_VehicleOverviewUI_Deailt_Tips:OnHidden()
end

function c_UMG_VehicleOverviewUI_Deailt_Tips:SetShowData(...)
  local data = (...)
  if type(data) ~= "table" then
    return
  end
  self.WidgetBinding.Text_Title_Text = data.ShowName
  self.WidgetBinding.Text_Desc_Text = data.Desc
end

return c_UMG_VehicleOverviewUI_Deailt_Tips
