local c_UMG_Rex_StatusBar_New_Base_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Rex_StatusBar_New_Base_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ProgressBar_Consumption_Lift_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Consumption_Lift_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_Half_Lift_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Half_Lift_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_MoreHalf_Lift_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_MoreHalf_Lift_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_Consumption_Right_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Consumption_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_Half_Right_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Half_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_MoreHalf_Right_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_MoreHalf_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NS_UIFX_Lighting_Loop_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_Half_Right_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_Half_Right_1_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_HighLight_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_HighLight_Left_Percent = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  _SP.Logger.LogWarn("c_UMG_Rex_StatusBar_New_Base_V2:OnInitialize Please override this function on Controller")
end

function c_UMG_Rex_StatusBar_New_Base_V2:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Rex_StatusBar_New_Base_V2:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Rex_StatusBar_New_Base_V2:OnShow()
  _SP.Logger.LogWarn("c_UMG_Rex_StatusBar_New_Base_V2:OnShow Please override this function on Controller")
end

function c_UMG_Rex_StatusBar_New_Base_V2:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Rex_StatusBar_New_Base_V2:OnHidden Please override this function on Controller")
end

return c_UMG_Rex_StatusBar_New_Base_V2
