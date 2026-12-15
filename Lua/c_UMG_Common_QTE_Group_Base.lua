local c_UMG_Common_QTE_Group_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_QTE_Group_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    QTE_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_Gamepad_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Prompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_InputProgress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_Pane_BreakFree_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Border_Appear_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Border_FeedbackResults_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_FeedbackResults_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Overlay_CD_Circle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Precision_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_Gamepad_Img_BreakFree_Rotation_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_Gamepad_Overlay_IndicatorRotation_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_Panel_QTE_Slide_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_TouchEventPanel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_Gamepad_Img_Normal_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_Img_Pressed_Glow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_Img_Pressed_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_Img_Pressed_Single_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_Img_Normal_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_Gamepad_Img_Pressed_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_Img_Pressed_Glow_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QTE_Img_Pressed_Glow_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    QTE_QTE_Slide_Img_Ripple_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QTE_Panel_QTE_Slide_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  _SP.Logger.LogWarn("c_UMG_Common_QTE_Group_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Common_QTE_Group_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Common_QTE_Group_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Common_QTE_Group_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Common_QTE_Group_Base:OnShow Please override this function on Controller")
end

function c_UMG_Common_QTE_Group_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Common_QTE_Group_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Common_QTE_Group_Base:BindEvent_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Common_QTE_Group_Base:BindEvent_Btn_ClickArea_OnClicked Please override this function on Controller")
end

return c_UMG_Common_QTE_Group_Base
