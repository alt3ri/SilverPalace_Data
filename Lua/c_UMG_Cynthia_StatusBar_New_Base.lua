local c_UMG_Cynthia_StatusBar_New_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Cynthia_StatusBar_New_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CanvasPanel_Moon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Moon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CanvasPanel_Moon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CanvasPanel_Moon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ProgressBar_Cynthia_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Cynthia_FillColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ProgressBar_Cynthia_BorderPadding = _SP.CommonDefine.WidgetLuaBindingType.FVector2D,
    ProgressBar_Cynthia_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_Cynthia_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Cynthia_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ProgressBar_Cynthia_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    HorizontalBox_AddEffect_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorizontalBox_AddEffect_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    HorizontalBox_AddEffect_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    HorizontalBox_AddEffect_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Spacer_AddEffectLeft_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Spacer_AddEffectLeft_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Spacer_AddEffectLeft_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Spacer_AddEffectLeft_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_BarLight_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_BarLight_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_BarLight_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_BarLight_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_BarLight_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_BarLight_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Spacer_AddEffectRight_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Spacer_AddEffectRight_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Spacer_AddEffectRight_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Spacer_AddEffectRight_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Spacer_CursorLeft_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Spacer_CursorLeft_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Spacer_CursorLeft_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Spacer_CursorLeft_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CanvasPanel_Cursor_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Cursor_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CanvasPanel_Cursor_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CanvasPanel_Cursor_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_Cursor01_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_Cursor01_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Cursor01_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Cursor01_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_Cursor01_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_Cursor01_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_Cursor02_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_Cursor02_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Cursor02_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Cursor02_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_Cursor02_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_Cursor02_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_Cursor03_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_Cursor03_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Cursor03_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Cursor03_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_Cursor03_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_Cursor03_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Spacer_CursorRight_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Spacer_CursorRight_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Spacer_CursorRight_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Spacer_CursorRight_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  _SP.Logger.LogWarn("c_UMG_Cynthia_StatusBar_New_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Cynthia_StatusBar_New_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Cynthia_StatusBar_New_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Cynthia_StatusBar_New_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Cynthia_StatusBar_New_Base:OnShow Please override this function on Controller")
end

function c_UMG_Cynthia_StatusBar_New_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Cynthia_StatusBar_New_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Cynthia_StatusBar_New_Base
