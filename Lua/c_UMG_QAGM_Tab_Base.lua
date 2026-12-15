local c_UMG_QAGM_Tab_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_QAGM_Tab_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_TabName_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_TabName_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_TabName_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_TabName_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_TabName_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_TabName_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_TabName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Image_SelectedSurface_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Image_SelectedSurface_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Image_SelectedSurface_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Image_SelectedSurface_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_SelectedSurface_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Image_SelectedSurface_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_SelectTab_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_SelectTab_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_SelectTab_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_SelectTab_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_SelectTab_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool
  }
  _SP.Logger.LogWarn("c_UMG_QAGM_Tab_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_QAGM_Tab_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_QAGM_Tab_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_QAGM_Tab_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_QAGM_Tab_Base:OnShow Please override this function on Controller")
end

function c_UMG_QAGM_Tab_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_QAGM_Tab_Base:OnHidden Please override this function on Controller")
end

function c_UMG_QAGM_Tab_Base:BindEvent_Button_SelectTab_OnClicked()
  _SP.Logger.LogWarn("c_UMG_QAGM_Tab_Base:BindEvent_Button_SelectTab_OnClicked Please override this function on Controller")
end

function c_UMG_QAGM_Tab_Base:BindEvent_Button_SelectTab_OnPressed()
  _SP.Logger.LogWarn("c_UMG_QAGM_Tab_Base:BindEvent_Button_SelectTab_OnPressed Please override this function on Controller")
end

function c_UMG_QAGM_Tab_Base:BindEvent_Button_SelectTab_OnReleased()
  _SP.Logger.LogWarn("c_UMG_QAGM_Tab_Base:BindEvent_Button_SelectTab_OnReleased Please override this function on Controller")
end

function c_UMG_QAGM_Tab_Base:BindEvent_Button_SelectTab_OnHovered()
  _SP.Logger.LogWarn("c_UMG_QAGM_Tab_Base:BindEvent_Button_SelectTab_OnHovered Please override this function on Controller")
end

function c_UMG_QAGM_Tab_Base:BindEvent_Button_SelectTab_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_QAGM_Tab_Base:BindEvent_Button_SelectTab_OnUnhovered Please override this function on Controller")
end

return c_UMG_QAGM_Tab_Base
