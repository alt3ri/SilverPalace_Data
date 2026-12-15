local c_UMG_MobileOperation_Move_Handle_Mobile_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_MobileOperation_Move_Handle_Mobile_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Direction_Run_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Direction_Run_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_DirectionBg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_DirectionBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_Touch_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_Touch_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Touch_Small_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_MobileOperation_Move_Handle_Mobile_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_MobileOperation_Move_Handle_Mobile_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_MobileOperation_Move_Handle_Mobile_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_MobileOperation_Move_Handle_Mobile_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_MobileOperation_Move_Handle_Mobile_Base:OnShow Please override this function on Controller")
end

function c_UMG_MobileOperation_Move_Handle_Mobile_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_MobileOperation_Move_Handle_Mobile_Base:OnHidden Please override this function on Controller")
end

return c_UMG_MobileOperation_Move_Handle_Mobile_Base
