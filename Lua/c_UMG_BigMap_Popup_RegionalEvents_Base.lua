local c_UMG_BigMap_Popup_RegionalEvents_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigMap_Popup_RegionalEvents_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Image_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Image_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Image_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Image_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Image_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    POI_Text_TargetTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Position_1_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Txt_Position_1_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Position_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Position_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Position_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Txt_Position_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    POI_Text_Target = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Target_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Target_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Target_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Target_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Target_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Target_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  _SP.Logger.LogWarn("c_UMG_BigMap_Popup_RegionalEvents_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BigMap_Popup_RegionalEvents_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BigMap_Popup_RegionalEvents_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BigMap_Popup_RegionalEvents_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BigMap_Popup_RegionalEvents_Base:OnShow Please override this function on Controller")
end

function c_UMG_BigMap_Popup_RegionalEvents_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BigMap_Popup_RegionalEvents_Base:OnHidden Please override this function on Controller")
end

return c_UMG_BigMap_Popup_RegionalEvents_Base
