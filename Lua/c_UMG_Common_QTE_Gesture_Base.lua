local c_UMG_Common_QTE_Gesture_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_QTE_Gesture_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slider_Gesture_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TouchEventPanel_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TouchEventPanel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Direction_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Par_Handle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_1_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_1_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  _SP.Logger.LogWarn("c_UMG_Common_QTE_Gesture_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Common_QTE_Gesture_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Common_QTE_Gesture_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Common_QTE_Gesture_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Common_QTE_Gesture_Base:OnShow Please override this function on Controller")
end

function c_UMG_Common_QTE_Gesture_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Common_QTE_Gesture_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Common_QTE_Gesture_Base
