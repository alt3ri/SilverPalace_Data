local c_UMG_Ashley_StatusBar_V2_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Ashley_StatusBar_V2_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    HorizontalBox_AddEffect_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorizontalBox_AddEffect_Bullet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Fx_Image_Node_Delay_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Fx_Image_Bar_Delay_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_Bar_Bullet_Loop_Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_Ashley_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Ashley_Exchange_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Ashley_Exchange_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_Ashley_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Ashley_StatusBar_V2_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Ashley_StatusBar_V2_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Ashley_StatusBar_V2_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Ashley_StatusBar_V2_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Ashley_StatusBar_V2_Base:OnShow Please override this function on Controller")
end

function c_UMG_Ashley_StatusBar_V2_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Ashley_StatusBar_V2_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Ashley_StatusBar_V2_Base
