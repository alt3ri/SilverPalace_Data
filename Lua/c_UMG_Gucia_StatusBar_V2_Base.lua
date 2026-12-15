local c_UMG_Gucia_StatusBar_V2_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Gucia_StatusBar_V2_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_Node01_Grey_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Fx_Img_Node01_Completed_flicker_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Node01_Light01_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Node01_Light02_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Node01_Completed_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Node02_Grey_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Node02_Light01_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Node02_Light02_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Node02_Completed_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Fx_Img_Node02_Completed_flicker_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NS_UIFX_Gucia_Half_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NS_UIFX_Gucia_Loop_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Fx_Img_Light_full_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Gucia_StatusBar_V2_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Gucia_StatusBar_V2_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Gucia_StatusBar_V2_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Gucia_StatusBar_V2_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Gucia_StatusBar_V2_Base:OnShow Please override this function on Controller")
end

function c_UMG_Gucia_StatusBar_V2_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Gucia_StatusBar_V2_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Gucia_StatusBar_V2_Base
