local c_UMG_AnimationTest_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AnimationTest_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_AnimationTest_ChildA_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_AnimationTest_ChildA_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_AnimationTest_ChildA_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_AnimationTest_ChildA_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_AnimationTest_ChildA_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_AnimationTest_ChildA_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_AnimationTest_ChildA_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_AnimationTest_ChildA_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_AnimationTest_ChildB_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_AnimationTest_ChildB_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_AnimationTest_ChildB_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_AnimationTest_ChildB_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_AnimationTest_ChildB_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_AnimationTest_ChildB_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_AnimationTest_ChildB_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_AnimationTest_ChildB_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_AnimState_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_AnimState_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_AnimState_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_AnimState_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_AnimState_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_AnimState_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_AnimState_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_JoinState_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_JoinState_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_JoinState_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_JoinState_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_JoinState_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_JoinState_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_JoinState_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Counts_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Counts_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Counts_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Counts_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Counts_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Counts_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Counts_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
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
    Text_EventLog_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_PauseFast_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_PauseFast_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_PauseFast_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_PauseFast_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_PauseFast_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_ResumeFast_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_ResumeFast_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_ResumeFast_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_ResumeFast_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_ResumeFast_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_FastAnimationTest_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_FastAnimationTest_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_FastAnimationTest_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_FastAnimationTest_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_FastAnimationTest_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_SlotAnimationTest_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_SlotAnimationTest_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_SlotAnimationTest_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_SlotAnimationTest_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_SlotAnimationTest_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_StopFast_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_StopFast_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_StopFast_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_StopFast_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_StopFast_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_ReplayIn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_ReplayIn_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_ReplayIn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_ReplayIn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_ReplayIn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_ReplayShow_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_ReplayShow_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_ReplayShow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_ReplayShow_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_ReplayShow_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_HidePanel_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_HidePanel_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_HidePanel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_HidePanel_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_HidePanel_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_ClearLog_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_ClearLog_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_ClearLog_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_ClearLog_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_ClearLog_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_FastAnimationTest_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_FastAnimationTest_OnClicked Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_SlotAnimationTest_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_SlotAnimationTest_OnClicked Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_PauseFast_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_PauseFast_OnClicked Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_PauseFast_OnPressed()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_PauseFast_OnPressed Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_PauseFast_OnReleased()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_PauseFast_OnReleased Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_PauseFast_OnHovered()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_PauseFast_OnHovered Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_PauseFast_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_PauseFast_OnUnhovered Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_ResumeFast_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_ResumeFast_OnClicked Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_ResumeFast_OnPressed()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_ResumeFast_OnPressed Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_ResumeFast_OnReleased()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_ResumeFast_OnReleased Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_ResumeFast_OnHovered()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_ResumeFast_OnHovered Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_ResumeFast_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_ResumeFast_OnUnhovered Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_FastAnimationTest_OnPressed()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_FastAnimationTest_OnPressed Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_FastAnimationTest_OnReleased()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_FastAnimationTest_OnReleased Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_FastAnimationTest_OnHovered()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_FastAnimationTest_OnHovered Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_FastAnimationTest_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_FastAnimationTest_OnUnhovered Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_SlotAnimationTest_OnPressed()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_SlotAnimationTest_OnPressed Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_SlotAnimationTest_OnReleased()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_SlotAnimationTest_OnReleased Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_SlotAnimationTest_OnHovered()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_SlotAnimationTest_OnHovered Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_SlotAnimationTest_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_SlotAnimationTest_OnUnhovered Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_StopFast_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_StopFast_OnClicked Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_StopFast_OnPressed()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_StopFast_OnPressed Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_StopFast_OnReleased()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_StopFast_OnReleased Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_StopFast_OnHovered()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_StopFast_OnHovered Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_StopFast_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_StopFast_OnUnhovered Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_ReplayIn_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_ReplayIn_OnClicked Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_ReplayIn_OnPressed()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_ReplayIn_OnPressed Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_ReplayIn_OnReleased()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_ReplayIn_OnReleased Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_ReplayIn_OnHovered()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_ReplayIn_OnHovered Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_ReplayIn_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_ReplayIn_OnUnhovered Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_ReplayShow_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_ReplayShow_OnClicked Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_ReplayShow_OnPressed()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_ReplayShow_OnPressed Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_ReplayShow_OnReleased()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_ReplayShow_OnReleased Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_ReplayShow_OnHovered()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_ReplayShow_OnHovered Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_ReplayShow_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_ReplayShow_OnUnhovered Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_HidePanel_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_HidePanel_OnClicked Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_HidePanel_OnPressed()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_HidePanel_OnPressed Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_HidePanel_OnReleased()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_HidePanel_OnReleased Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_HidePanel_OnHovered()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_HidePanel_OnHovered Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_HidePanel_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_HidePanel_OnUnhovered Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_ClearLog_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_ClearLog_OnClicked Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_ClearLog_OnPressed()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_ClearLog_OnPressed Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_ClearLog_OnReleased()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_ClearLog_OnReleased Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_ClearLog_OnHovered()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_ClearLog_OnHovered Please override this function on Controller")
end

function c_UMG_AnimationTest_Main_Base:BindEvent_Button_ClearLog_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_AnimationTest_Main_Base:BindEvent_Button_ClearLog_OnUnhovered Please override this function on Controller")
end

return c_UMG_AnimationTest_Main_Base
