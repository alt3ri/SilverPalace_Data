local c_UMG_ReactorWidget_New_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ReactorWidget_New_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CanvasPanel_Bg_Pc_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Activate_Ring_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Activate_Par_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Activate_Glow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Act_BeanGlow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_ProgressBar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Bg_NoWar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Bg_War_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_Mobile_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_ReactorWidget_New_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_ReactorWidget_New_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_ReactorWidget_New_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_ReactorWidget_New_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_ReactorWidget_New_Base:OnShow Please override this function on Controller")
end

function c_UMG_ReactorWidget_New_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_ReactorWidget_New_Base:OnHidden Please override this function on Controller")
end

return c_UMG_ReactorWidget_New_Base
