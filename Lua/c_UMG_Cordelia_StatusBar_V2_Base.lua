local c_UMG_Cordelia_StatusBar_V2_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Cordelia_StatusBar_V2_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ProgressBar_Delay_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Normal_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    FX_Highlight_01_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_ElectricSaw_Center_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Mark_A02_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CP_ElectricSaw_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_ElectricSaw01_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_ElectricSaw02_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_ElectricSaw03_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Mark_B02_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Deco02_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Deco03_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Fx_ProgressBar_Normal_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Half_Fire_Particle_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Fire_Down_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Fire_Up_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    CanvasPanel_Clip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_Fire_Particle_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Fire_Glow_01_Percent = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  _SP.Logger.LogWarn("c_UMG_Cordelia_StatusBar_V2_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Cordelia_StatusBar_V2_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Cordelia_StatusBar_V2_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Cordelia_StatusBar_V2_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Cordelia_StatusBar_V2_Base:OnShow Please override this function on Controller")
end

function c_UMG_Cordelia_StatusBar_V2_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Cordelia_StatusBar_V2_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Cordelia_StatusBar_V2_Base
