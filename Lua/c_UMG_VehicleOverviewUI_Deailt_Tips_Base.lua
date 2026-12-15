local c_UMG_VehicleOverviewUI_Deailt_Tips_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_VehicleOverviewUI_Deailt_Tips_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Desc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_VehicleOverviewUI_Deailt_Tips_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_VehicleOverviewUI_Deailt_Tips_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_VehicleOverviewUI_Deailt_Tips_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_VehicleOverviewUI_Deailt_Tips_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_VehicleOverviewUI_Deailt_Tips_Base:OnShow Please override this function on Controller")
end

function c_UMG_VehicleOverviewUI_Deailt_Tips_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_VehicleOverviewUI_Deailt_Tips_Base:OnHidden Please override this function on Controller")
end

return c_UMG_VehicleOverviewUI_Deailt_Tips_Base
