local c_UMG_QAGM_NavigationButton_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_QAGM_NavigationButton_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_NavigationLabel_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_NavigationLabel_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_NavigationLabel_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_NavigationLabel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_NavigationLabel_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_NavigationLabel_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_NavigationLabel_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Image_SelectedSurface_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Image_SelectedSurface_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Image_SelectedSurface_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Image_SelectedSurface_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_SelectedSurface_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Image_SelectedSurface_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_SelectNavigation_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_SelectNavigation_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_SelectNavigation_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_SelectNavigation_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_SelectNavigation_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool
  }
  _SP.Logger.LogWarn("c_UMG_QAGM_NavigationButton_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_QAGM_NavigationButton_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_QAGM_NavigationButton_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_QAGM_NavigationButton_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_QAGM_NavigationButton_Base:OnShow Please override this function on Controller")
end

function c_UMG_QAGM_NavigationButton_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_QAGM_NavigationButton_Base:OnHidden Please override this function on Controller")
end

function c_UMG_QAGM_NavigationButton_Base:BindEvent_Button_SelectNavigation_OnClicked()
  _SP.Logger.LogWarn("c_UMG_QAGM_NavigationButton_Base:BindEvent_Button_SelectNavigation_OnClicked Please override this function on Controller")
end

function c_UMG_QAGM_NavigationButton_Base:BindEvent_Button_SelectNavigation_OnPressed()
  _SP.Logger.LogWarn("c_UMG_QAGM_NavigationButton_Base:BindEvent_Button_SelectNavigation_OnPressed Please override this function on Controller")
end

function c_UMG_QAGM_NavigationButton_Base:BindEvent_Button_SelectNavigation_OnReleased()
  _SP.Logger.LogWarn("c_UMG_QAGM_NavigationButton_Base:BindEvent_Button_SelectNavigation_OnReleased Please override this function on Controller")
end

function c_UMG_QAGM_NavigationButton_Base:BindEvent_Button_SelectNavigation_OnHovered()
  _SP.Logger.LogWarn("c_UMG_QAGM_NavigationButton_Base:BindEvent_Button_SelectNavigation_OnHovered Please override this function on Controller")
end

function c_UMG_QAGM_NavigationButton_Base:BindEvent_Button_SelectNavigation_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_QAGM_NavigationButton_Base:BindEvent_Button_SelectNavigation_OnUnhovered Please override this function on Controller")
end

return c_UMG_QAGM_NavigationButton_Base
