local c_UMG_WP_ReactorWidget_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_ReactorWidget_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CanvasPanel_Bg_Pc_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Activate_Ring_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Activate_Par_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Activate_Glow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Bg_NoWar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Bg_War_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    WidgetSwitcher_NumberSate_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    WidgetSwitcher_NumberSate_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Img_Flower_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_WP_ReactorWidget_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_WP_ReactorWidget_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_WP_ReactorWidget_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_WP_ReactorWidget_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_WP_ReactorWidget_Base:OnShow Please override this function on Controller")
end

function c_UMG_WP_ReactorWidget_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_WP_ReactorWidget_Base:OnHidden Please override this function on Controller")
end

return c_UMG_WP_ReactorWidget_Base
