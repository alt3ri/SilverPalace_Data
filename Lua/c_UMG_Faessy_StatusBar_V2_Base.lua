local c_UMG_Faessy_StatusBar_V2_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Faessy_StatusBar_V2_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ProgressBar_B_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_A_Delay_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_A_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_Emoji01_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Emoji02_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NS_UIFX_Particle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Faessy_StatusBar_V2_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Faessy_StatusBar_V2_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Faessy_StatusBar_V2_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Faessy_StatusBar_V2_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Faessy_StatusBar_V2_Base:OnShow Please override this function on Controller")
end

function c_UMG_Faessy_StatusBar_V2_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Faessy_StatusBar_V2_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Faessy_StatusBar_V2_Base
