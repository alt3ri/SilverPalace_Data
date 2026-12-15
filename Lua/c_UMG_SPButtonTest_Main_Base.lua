local c_UMG_SPButtonTest_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_SPButtonTest_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Button_SPButtonTarget_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_SPButtonTarget_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_SPButtonTarget_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_SPButtonTarget_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_SPButtonTarget_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_EnableInteraction_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_EnableInteraction_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_EnableInteraction_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_EnableInteraction_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_EnableInteraction_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_DisableInteraction_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_DisableInteraction_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_DisableInteraction_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_DisableInteraction_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_DisableInteraction_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_ClearLog_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_ClearLog_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_ClearLog_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_ClearLog_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_ClearLog_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_InteractionState_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_InteractionState_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_InteractionState_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_InteractionState_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_InteractionState_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_InteractionState_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_InteractionState_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_NativeCounts_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_NativeCounts_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_NativeCounts_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_NativeCounts_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_NativeCounts_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_NativeCounts_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_NativeCounts_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_RightCounts_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_RightCounts_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_RightCounts_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_RightCounts_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_RightCounts_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_RightCounts_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_RightCounts_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_AnimCounts_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_AnimCounts_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_AnimCounts_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_AnimCounts_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_AnimCounts_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_AnimCounts_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_AnimCounts_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_LatestEvent_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_LatestEvent_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_LatestEvent_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_LatestEvent_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_LatestEvent_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_LatestEvent_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_LatestEvent_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_EventLog_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_EventLog_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_EventLog_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_EventLog_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_EventLog_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_EventLog_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_EventLog_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  _SP.Logger.LogWarn("c_UMG_SPButtonTest_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_SPButtonTest_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_SPButtonTest_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_SPButtonTest_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_SPButtonTest_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_SPButtonTest_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_SPButtonTest_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_SPButtonTest_Main_Base:BindEvent_Button_SPButtonTarget_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SPButtonTest_Main_Base:BindEvent_Button_SPButtonTarget_OnClicked Please override this function on Controller")
end

function c_UMG_SPButtonTest_Main_Base:BindEvent_Button_SPButtonTarget_OnPressed()
  _SP.Logger.LogWarn("c_UMG_SPButtonTest_Main_Base:BindEvent_Button_SPButtonTarget_OnPressed Please override this function on Controller")
end

function c_UMG_SPButtonTest_Main_Base:BindEvent_Button_SPButtonTarget_OnReleased()
  _SP.Logger.LogWarn("c_UMG_SPButtonTest_Main_Base:BindEvent_Button_SPButtonTarget_OnReleased Please override this function on Controller")
end

function c_UMG_SPButtonTest_Main_Base:BindEvent_Button_SPButtonTarget_OnHovered()
  _SP.Logger.LogWarn("c_UMG_SPButtonTest_Main_Base:BindEvent_Button_SPButtonTarget_OnHovered Please override this function on Controller")
end

function c_UMG_SPButtonTest_Main_Base:BindEvent_Button_SPButtonTarget_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_SPButtonTest_Main_Base:BindEvent_Button_SPButtonTarget_OnUnhovered Please override this function on Controller")
end

function c_UMG_SPButtonTest_Main_Base:BindEvent_Button_EnableInteraction_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SPButtonTest_Main_Base:BindEvent_Button_EnableInteraction_OnClicked Please override this function on Controller")
end

function c_UMG_SPButtonTest_Main_Base:BindEvent_Button_EnableInteraction_OnPressed()
  _SP.Logger.LogWarn("c_UMG_SPButtonTest_Main_Base:BindEvent_Button_EnableInteraction_OnPressed Please override this function on Controller")
end

function c_UMG_SPButtonTest_Main_Base:BindEvent_Button_EnableInteraction_OnReleased()
  _SP.Logger.LogWarn("c_UMG_SPButtonTest_Main_Base:BindEvent_Button_EnableInteraction_OnReleased Please override this function on Controller")
end

function c_UMG_SPButtonTest_Main_Base:BindEvent_Button_EnableInteraction_OnHovered()
  _SP.Logger.LogWarn("c_UMG_SPButtonTest_Main_Base:BindEvent_Button_EnableInteraction_OnHovered Please override this function on Controller")
end

function c_UMG_SPButtonTest_Main_Base:BindEvent_Button_EnableInteraction_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_SPButtonTest_Main_Base:BindEvent_Button_EnableInteraction_OnUnhovered Please override this function on Controller")
end

function c_UMG_SPButtonTest_Main_Base:BindEvent_Button_DisableInteraction_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SPButtonTest_Main_Base:BindEvent_Button_DisableInteraction_OnClicked Please override this function on Controller")
end

function c_UMG_SPButtonTest_Main_Base:BindEvent_Button_DisableInteraction_OnPressed()
  _SP.Logger.LogWarn("c_UMG_SPButtonTest_Main_Base:BindEvent_Button_DisableInteraction_OnPressed Please override this function on Controller")
end

function c_UMG_SPButtonTest_Main_Base:BindEvent_Button_DisableInteraction_OnReleased()
  _SP.Logger.LogWarn("c_UMG_SPButtonTest_Main_Base:BindEvent_Button_DisableInteraction_OnReleased Please override this function on Controller")
end

function c_UMG_SPButtonTest_Main_Base:BindEvent_Button_DisableInteraction_OnHovered()
  _SP.Logger.LogWarn("c_UMG_SPButtonTest_Main_Base:BindEvent_Button_DisableInteraction_OnHovered Please override this function on Controller")
end

function c_UMG_SPButtonTest_Main_Base:BindEvent_Button_DisableInteraction_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_SPButtonTest_Main_Base:BindEvent_Button_DisableInteraction_OnUnhovered Please override this function on Controller")
end

function c_UMG_SPButtonTest_Main_Base:BindEvent_Button_ClearLog_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SPButtonTest_Main_Base:BindEvent_Button_ClearLog_OnClicked Please override this function on Controller")
end

function c_UMG_SPButtonTest_Main_Base:BindEvent_Button_ClearLog_OnPressed()
  _SP.Logger.LogWarn("c_UMG_SPButtonTest_Main_Base:BindEvent_Button_ClearLog_OnPressed Please override this function on Controller")
end

function c_UMG_SPButtonTest_Main_Base:BindEvent_Button_ClearLog_OnReleased()
  _SP.Logger.LogWarn("c_UMG_SPButtonTest_Main_Base:BindEvent_Button_ClearLog_OnReleased Please override this function on Controller")
end

function c_UMG_SPButtonTest_Main_Base:BindEvent_Button_ClearLog_OnHovered()
  _SP.Logger.LogWarn("c_UMG_SPButtonTest_Main_Base:BindEvent_Button_ClearLog_OnHovered Please override this function on Controller")
end

function c_UMG_SPButtonTest_Main_Base:BindEvent_Button_ClearLog_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_SPButtonTest_Main_Base:BindEvent_Button_ClearLog_OnUnhovered Please override this function on Controller")
end

return c_UMG_SPButtonTest_Main_Base
