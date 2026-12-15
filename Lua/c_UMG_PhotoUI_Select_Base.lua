local c_UMG_PhotoUI_Select_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_PhotoUI_Select_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CanvasPanel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CanvasPanel_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CanvasPanel_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    TrackBox_SelectArrow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TrackBox_SelectArrow_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    TrackBox_SelectArrow_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    TrackBox_SelectArrow_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Select_Arrow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Select_Arrow_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Select_Arrow_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Select_Arrow_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Select_Arrow_SizeBox_Root_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Select_Arrow_SizeBox_Root_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Select_Arrow_SizeBox_Root_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Select_Arrow_SizeBox_Root_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Select_Arrow_SizeBox_Root_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Select_Arrow_SizeBox_Root_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  _SP.Logger.LogWarn("c_UMG_PhotoUI_Select_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_PhotoUI_Select_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_PhotoUI_Select_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_PhotoUI_Select_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_PhotoUI_Select_Base:OnShow Please override this function on Controller")
end

function c_UMG_PhotoUI_Select_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_PhotoUI_Select_Base:OnHidden Please override this function on Controller")
end

return c_UMG_PhotoUI_Select_Base
