local c_UMG_AttributeList_Popup_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AttributeList_Popup_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Bg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Bg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Bg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Popup_CommonPopup_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Popup_CommonPopup_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Popup_CommonPopup_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Popup_CommonPopup_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Popup_Button_Close_WidgetSwitcher_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Popup_Button_Close_WidgetSwitcher_Btn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Popup_Button_Close_WidgetSwitcher_Btn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Popup_Button_Close_WidgetSwitcher_Btn_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Popup_Button_Close_WidgetSwitcher_Btn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Popup_Button_Close_Close_Btn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Popup_Button_Close_Close_Btn_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Popup_Button_Close_Close_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Popup_Button_Close_Close_Btn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Popup_Button_Close_Close_Btn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Popup_Button_Close_Back_btn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Popup_Button_Close_Back_btn_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Popup_Button_Close_Back_btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Popup_Button_Close_Back_btn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Popup_Button_Close_Back_btn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Popup_Button_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Popup_Button_Close_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Popup_Button_Close_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Popup_Button_Close_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Popup_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Popup_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Popup_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Popup_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Title_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Title_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Title_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Title_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScrollBox_List_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScrollBox_List_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScrollBox_List_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScrollBox_List_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RTB_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RTB_Content_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    RTB_Content_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RTB_Content_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    RTB_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RTB_Content_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RTB_Content_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Overlay_ShortcutKey_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_ShortcutKey_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_ShortcutKey_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Overlay_ShortcutKey_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RTB_Scrolling_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RTB_Scrolling_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    RTB_Scrolling_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RTB_Scrolling_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    RTB_Scrolling_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RTB_Scrolling_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RTB_Scrolling_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RTB_Close_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RTB_Close_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    RTB_Close_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RTB_Close_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    RTB_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RTB_Close_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RTB_Close_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  _SP.Logger.LogWarn("c_UMG_AttributeList_Popup_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_AttributeList_Popup_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_AttributeList_Popup_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_AttributeList_Popup_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_AttributeList_Popup_Base:OnShow Please override this function on Controller")
end

function c_UMG_AttributeList_Popup_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_AttributeList_Popup_Base:OnHidden Please override this function on Controller")
end

function c_UMG_AttributeList_Popup_Base:BindEvent_UMG_Common_Popup_Button_Close_Close_Btn_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AttributeList_Popup_Base:BindEvent_UMG_Common_Popup_Button_Close_Close_Btn_OnClicked Please override this function on Controller")
end

function c_UMG_AttributeList_Popup_Base:BindEvent_UMG_Common_Popup_Button_Close_Close_Btn_OnPressed()
  _SP.Logger.LogWarn("c_UMG_AttributeList_Popup_Base:BindEvent_UMG_Common_Popup_Button_Close_Close_Btn_OnPressed Please override this function on Controller")
end

function c_UMG_AttributeList_Popup_Base:BindEvent_UMG_Common_Popup_Button_Close_Close_Btn_OnReleased()
  _SP.Logger.LogWarn("c_UMG_AttributeList_Popup_Base:BindEvent_UMG_Common_Popup_Button_Close_Close_Btn_OnReleased Please override this function on Controller")
end

function c_UMG_AttributeList_Popup_Base:BindEvent_UMG_Common_Popup_Button_Close_Close_Btn_OnHovered()
  _SP.Logger.LogWarn("c_UMG_AttributeList_Popup_Base:BindEvent_UMG_Common_Popup_Button_Close_Close_Btn_OnHovered Please override this function on Controller")
end

function c_UMG_AttributeList_Popup_Base:BindEvent_UMG_Common_Popup_Button_Close_Close_Btn_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_AttributeList_Popup_Base:BindEvent_UMG_Common_Popup_Button_Close_Close_Btn_OnUnhovered Please override this function on Controller")
end

function c_UMG_AttributeList_Popup_Base:BindEvent_UMG_Common_Popup_Button_Close_Back_btn_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AttributeList_Popup_Base:BindEvent_UMG_Common_Popup_Button_Close_Back_btn_OnClicked Please override this function on Controller")
end

function c_UMG_AttributeList_Popup_Base:BindEvent_UMG_Common_Popup_Button_Close_Back_btn_OnPressed()
  _SP.Logger.LogWarn("c_UMG_AttributeList_Popup_Base:BindEvent_UMG_Common_Popup_Button_Close_Back_btn_OnPressed Please override this function on Controller")
end

function c_UMG_AttributeList_Popup_Base:BindEvent_UMG_Common_Popup_Button_Close_Back_btn_OnReleased()
  _SP.Logger.LogWarn("c_UMG_AttributeList_Popup_Base:BindEvent_UMG_Common_Popup_Button_Close_Back_btn_OnReleased Please override this function on Controller")
end

function c_UMG_AttributeList_Popup_Base:BindEvent_UMG_Common_Popup_Button_Close_Back_btn_OnHovered()
  _SP.Logger.LogWarn("c_UMG_AttributeList_Popup_Base:BindEvent_UMG_Common_Popup_Button_Close_Back_btn_OnHovered Please override this function on Controller")
end

function c_UMG_AttributeList_Popup_Base:BindEvent_UMG_Common_Popup_Button_Close_Back_btn_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_AttributeList_Popup_Base:BindEvent_UMG_Common_Popup_Button_Close_Back_btn_OnUnhovered Please override this function on Controller")
end

return c_UMG_AttributeList_Popup_Base
