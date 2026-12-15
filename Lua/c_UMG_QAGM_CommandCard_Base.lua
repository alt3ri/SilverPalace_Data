local c_UMG_QAGM_CommandCard_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_QAGM_CommandCard_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Button_Action3_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Action3_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Action3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Action3_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Action3_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Action2_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Action2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Action2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Action2_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Action2_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Action1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Action1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Action1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Action1_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Action1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    HorizontalBox_ActionSlots_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    HorizontalBox_ActionSlots_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    HorizontalBox_ActionSlots_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    HorizontalBox_ActionSlots_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_EditParameters_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_EditParameters_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_EditParameters_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_EditParameters_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_EditParameters_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CheckBox_Continuous_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CheckBox_Continuous_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CheckBox_Continuous_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CheckBox_Continuous_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CheckBox_Continuous_CheckedState = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_CommandDescription_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_CommandDescription_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_CommandDescription_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_CommandDescription_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_CommandDescription_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_CommandDescription_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_CommandDescription_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_CommandName_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_CommandName_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_CommandName_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_CommandName_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_CommandName_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_CommandName_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_CommandName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    VerticalBox_Content_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    VerticalBox_Content_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    VerticalBox_Content_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    VerticalBox_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_CardExecute_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_CardExecute_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_CardExecute_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_CardExecute_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_CardExecute_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Border_CardSurface_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Border_CardSurface_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Border_CardSurface_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Border_CardSurface_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_QAGM_CommandCard_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_QAGM_CommandCard_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_QAGM_CommandCard_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_QAGM_CommandCard_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_QAGM_CommandCard_Base:OnShow Please override this function on Controller")
end

function c_UMG_QAGM_CommandCard_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_QAGM_CommandCard_Base:OnHidden Please override this function on Controller")
end

function c_UMG_QAGM_CommandCard_Base:BindEvent_Button_Action3_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_QAGM_CommandCard_Base:BindEvent_Button_Action3_OnUnhovered Please override this function on Controller")
end

function c_UMG_QAGM_CommandCard_Base:BindEvent_Button_Action3_OnHovered()
  _SP.Logger.LogWarn("c_UMG_QAGM_CommandCard_Base:BindEvent_Button_Action3_OnHovered Please override this function on Controller")
end

function c_UMG_QAGM_CommandCard_Base:BindEvent_Button_Action3_OnReleased()
  _SP.Logger.LogWarn("c_UMG_QAGM_CommandCard_Base:BindEvent_Button_Action3_OnReleased Please override this function on Controller")
end

function c_UMG_QAGM_CommandCard_Base:BindEvent_Button_Action3_OnPressed()
  _SP.Logger.LogWarn("c_UMG_QAGM_CommandCard_Base:BindEvent_Button_Action3_OnPressed Please override this function on Controller")
end

function c_UMG_QAGM_CommandCard_Base:BindEvent_Button_Action2_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_QAGM_CommandCard_Base:BindEvent_Button_Action2_OnUnhovered Please override this function on Controller")
end

function c_UMG_QAGM_CommandCard_Base:BindEvent_Button_CardExecute_OnClicked()
  _SP.Logger.LogWarn("c_UMG_QAGM_CommandCard_Base:BindEvent_Button_CardExecute_OnClicked Please override this function on Controller")
end

function c_UMG_QAGM_CommandCard_Base:BindEvent_Button_CardExecute_OnPressed()
  _SP.Logger.LogWarn("c_UMG_QAGM_CommandCard_Base:BindEvent_Button_CardExecute_OnPressed Please override this function on Controller")
end

function c_UMG_QAGM_CommandCard_Base:BindEvent_Button_CardExecute_OnReleased()
  _SP.Logger.LogWarn("c_UMG_QAGM_CommandCard_Base:BindEvent_Button_CardExecute_OnReleased Please override this function on Controller")
end

function c_UMG_QAGM_CommandCard_Base:BindEvent_Button_Action2_OnHovered()
  _SP.Logger.LogWarn("c_UMG_QAGM_CommandCard_Base:BindEvent_Button_Action2_OnHovered Please override this function on Controller")
end

function c_UMG_QAGM_CommandCard_Base:BindEvent_Button_Action2_OnReleased()
  _SP.Logger.LogWarn("c_UMG_QAGM_CommandCard_Base:BindEvent_Button_Action2_OnReleased Please override this function on Controller")
end

function c_UMG_QAGM_CommandCard_Base:BindEvent_Button_Action2_OnPressed()
  _SP.Logger.LogWarn("c_UMG_QAGM_CommandCard_Base:BindEvent_Button_Action2_OnPressed Please override this function on Controller")
end

function c_UMG_QAGM_CommandCard_Base:BindEvent_Button_Action1_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_QAGM_CommandCard_Base:BindEvent_Button_Action1_OnUnhovered Please override this function on Controller")
end

function c_UMG_QAGM_CommandCard_Base:BindEvent_Button_Action1_OnHovered()
  _SP.Logger.LogWarn("c_UMG_QAGM_CommandCard_Base:BindEvent_Button_Action1_OnHovered Please override this function on Controller")
end

function c_UMG_QAGM_CommandCard_Base:BindEvent_Button_Action1_OnReleased()
  _SP.Logger.LogWarn("c_UMG_QAGM_CommandCard_Base:BindEvent_Button_Action1_OnReleased Please override this function on Controller")
end

function c_UMG_QAGM_CommandCard_Base:BindEvent_Button_Action1_OnPressed()
  _SP.Logger.LogWarn("c_UMG_QAGM_CommandCard_Base:BindEvent_Button_Action1_OnPressed Please override this function on Controller")
end

function c_UMG_QAGM_CommandCard_Base:BindEvent_Button_EditParameters_OnClicked()
  _SP.Logger.LogWarn("c_UMG_QAGM_CommandCard_Base:BindEvent_Button_EditParameters_OnClicked Please override this function on Controller")
end

function c_UMG_QAGM_CommandCard_Base:BindEvent_Button_EditParameters_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_QAGM_CommandCard_Base:BindEvent_Button_EditParameters_OnUnhovered Please override this function on Controller")
end

function c_UMG_QAGM_CommandCard_Base:BindEvent_Button_EditParameters_OnHovered()
  _SP.Logger.LogWarn("c_UMG_QAGM_CommandCard_Base:BindEvent_Button_EditParameters_OnHovered Please override this function on Controller")
end

function c_UMG_QAGM_CommandCard_Base:BindEvent_Button_EditParameters_OnReleased()
  _SP.Logger.LogWarn("c_UMG_QAGM_CommandCard_Base:BindEvent_Button_EditParameters_OnReleased Please override this function on Controller")
end

function c_UMG_QAGM_CommandCard_Base:BindEvent_Button_EditParameters_OnPressed()
  _SP.Logger.LogWarn("c_UMG_QAGM_CommandCard_Base:BindEvent_Button_EditParameters_OnPressed Please override this function on Controller")
end

function c_UMG_QAGM_CommandCard_Base:BindEvent_Button_Action2_OnClicked()
  _SP.Logger.LogWarn("c_UMG_QAGM_CommandCard_Base:BindEvent_Button_Action2_OnClicked Please override this function on Controller")
end

function c_UMG_QAGM_CommandCard_Base:BindEvent_Button_Action1_OnClicked()
  _SP.Logger.LogWarn("c_UMG_QAGM_CommandCard_Base:BindEvent_Button_Action1_OnClicked Please override this function on Controller")
end

function c_UMG_QAGM_CommandCard_Base:BindEvent_Button_Action3_OnClicked()
  _SP.Logger.LogWarn("c_UMG_QAGM_CommandCard_Base:BindEvent_Button_Action3_OnClicked Please override this function on Controller")
end

function c_UMG_QAGM_CommandCard_Base:BindEvent_CheckBox_Continuous_OnCheckStateChanged()
  _SP.Logger.LogWarn("c_UMG_QAGM_CommandCard_Base:BindEvent_CheckBox_Continuous_OnCheckStateChanged Please override this function on Controller")
end

function c_UMG_QAGM_CommandCard_Base:BindEvent_Button_CardExecute_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_QAGM_CommandCard_Base:BindEvent_Button_CardExecute_OnUnhovered Please override this function on Controller")
end

function c_UMG_QAGM_CommandCard_Base:BindEvent_Button_CardExecute_OnHovered()
  _SP.Logger.LogWarn("c_UMG_QAGM_CommandCard_Base:BindEvent_Button_CardExecute_OnHovered Please override this function on Controller")
end

return c_UMG_QAGM_CommandCard_Base
