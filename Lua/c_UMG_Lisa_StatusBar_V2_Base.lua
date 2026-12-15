local c_UMG_Lisa_StatusBar_V2_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Lisa_StatusBar_V2_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ProgressBar_A01_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_A02_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar1_B01_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar2_B01_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar1_B02_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar2_B02_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar1_B03_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar2_B03_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_HighLight_A_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_HighLight_B_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_HighLight_B_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_HighLight_B_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Highlight_A_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Highlight_B_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Highlight_B_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Highlight_B_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Lisa_StatusBar_V2_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Lisa_StatusBar_V2_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Lisa_StatusBar_V2_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Lisa_StatusBar_V2_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Lisa_StatusBar_V2_Base:OnShow Please override this function on Controller")
end

function c_UMG_Lisa_StatusBar_V2_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Lisa_StatusBar_V2_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Lisa_StatusBar_V2_Base
