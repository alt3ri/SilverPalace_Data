local c_UMG_Alf_StatusBar_V2_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Alf_StatusBar_V2_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ProgressBar_Alf_Consumption_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Alf_Dealy_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Alf_Dealy_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_Alf_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Alf_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Recovery_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Flamethrower_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Flamethrower_Bar_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Flamethrower_Bar_HighLight_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_Item_Star_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NS_UIFX_Alf_StatusBar_Fire_Burst_6_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NS_UIFX_Alf_StatusBar_Fire_Burst_5_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NS_UIFX_Alf_StatusBar_Fire_Burst_4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NS_UIFX_Alf_StatusBar_Fire_Burst_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NS_UIFX_Alf_StatusBar_Fire_Burst_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NS_UIFX_Alf_StatusBar_Fire_Burst_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Alf_StatusBar_V2_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Alf_StatusBar_V2_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Alf_StatusBar_V2_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Alf_StatusBar_V2_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Alf_StatusBar_V2_Base:OnShow Please override this function on Controller")
end

function c_UMG_Alf_StatusBar_V2_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Alf_StatusBar_V2_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Alf_StatusBar_V2_Base
