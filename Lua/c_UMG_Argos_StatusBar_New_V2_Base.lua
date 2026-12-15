local c_UMG_Argos_StatusBar_New_V2_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Argos_StatusBar_New_V2_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CanvasPanel_Highlight_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_Accelerate_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    NS_UIFX_Argos_StatusBar_Hightinght_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_Argos_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    NS_UIFX_Argos_StatusBar_ice_loop_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Argos_StatusBar_New_V2_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Argos_StatusBar_New_V2_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Argos_StatusBar_New_V2_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Argos_StatusBar_New_V2_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Argos_StatusBar_New_V2_Base:OnShow Please override this function on Controller")
end

function c_UMG_Argos_StatusBar_New_V2_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Argos_StatusBar_New_V2_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Argos_StatusBar_New_V2_Base
