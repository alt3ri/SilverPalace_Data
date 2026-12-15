local c_UMG_FireWorksViewTest_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_FireWorksViewTest_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Button_Back_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Back_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Back_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Back_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Back_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_ZoomPercent_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_ZoomPercent_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_ZoomPercent_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_ZoomPercent_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_ZoomPercent_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_ZoomPercent_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_ZoomPercent_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Slider_Zoom_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Slider_Zoom_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Slider_Zoom_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_Zoom_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slider_Zoom_SliderHandleColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Slider_Zoom_SliderBarColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Slider_Zoom_StepSize = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_Zoom_MaxValue = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_Zoom_MinValue = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_Zoom_Value = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_SpecialRequirements_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_SpecialRequirements_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_SpecialRequirements_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_SpecialRequirements_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_SpecialRequirements_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_SpecialRequirements_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_SpecialRequirements_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_SpecialTitle_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_SpecialTitle_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_SpecialTitle_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_SpecialTitle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_SpecialTitle_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_SpecialTitle_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_SpecialTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_SpecialRequirements_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Panel_SpecialRequirements_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Panel_SpecialRequirements_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_SpecialRequirements_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_EventLog_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_EventLog_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_EventLog_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_EventLog_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_EventLog_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_EventLog_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_EventLog_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Feedback_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Feedback_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Feedback_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Feedback_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Feedback_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Feedback_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Feedback_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Progress_Stars_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Progress_Stars_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Progress_Stars_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Progress_Stars_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Progress_Stars_FillColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Progress_Stars_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_EnergyDetail_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_EnergyDetail_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_EnergyDetail_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_EnergyDetail_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_EnergyDetail_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_EnergyDetail_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_EnergyDetail_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_State_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_State_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_State_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_State_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_State_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_State_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_State_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Recipe_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Recipe_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Recipe_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Recipe_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Recipe_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Recipe_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Recipe_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ScrollBox_LeftInfo_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScrollBox_LeftInfo_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScrollBox_LeftInfo_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScrollBox_LeftInfo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Hint_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Hint_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Hint_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Hint_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Hint_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Hint_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Hint_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Hint_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Hint_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Hint_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Hint_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Hint_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Panel_ModalDimmer_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Panel_ModalDimmer_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_ModalDimmer_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_ModalDimmer_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Panel_ModalDimmer_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_RunChecks_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_RunChecks_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_RunChecks_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_RunChecks_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_RunChecks_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_TestChecklist_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_TestChecklist_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_TestChecklist_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_TestChecklist_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_TestChecklist_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_TestChecklist_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_TestChecklist_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Redo_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Redo_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Redo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Redo_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Redo_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Undo_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Undo_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Undo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Undo_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Undo_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_ToolStatus_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_ToolStatus_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_ToolStatus_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_ToolStatus_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_ToolStatus_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_ToolStatus_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_ToolStatus_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_FocusApply_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_FocusApply_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_FocusApply_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_FocusApply_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_FocusApply_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Fit_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Fit_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Fit_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Fit_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Fit_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_NextCraft_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_NextCraft_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_NextCraft_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_NextCraft_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_NextCraft_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Result_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Result_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Result_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Result_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Result_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Result_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Result_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_Result_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Panel_Result_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Panel_Result_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_Result_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Cancel_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Cancel_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Cancel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Cancel_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Cancel_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Confirm_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Confirm_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Confirm_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Confirm_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Confirm_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Confirm_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Confirm_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Confirm_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Confirm_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Confirm_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Confirm_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Confirm_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_Confirm_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Panel_Confirm_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Panel_Confirm_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_Confirm_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_ZoomOut_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_ZoomOut_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_ZoomOut_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_ZoomOut_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_ZoomOut_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_ZoomIn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_ZoomIn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_ZoomIn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_ZoomIn_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_ZoomIn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Craft_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Craft_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Craft_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Craft_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Craft_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Clear_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Clear_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Clear_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Clear_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Clear_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Repair_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Repair_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Repair_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Repair_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Repair_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_LoadBroken_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_LoadBroken_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_LoadBroken_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_LoadBroken_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_LoadBroken_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    FireWorksView_Test_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    FireWorksView_Test_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    FireWorksView_Test_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    FireWorksView_Test_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_LatestEvent_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_LatestEvent_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_LatestEvent_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_LatestEvent_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_LatestEvent_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_LatestEvent_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_LatestEvent_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Title_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Title_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Title_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Title_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ReadyFeedback_NS_UIFX_Center_Burst_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ReadyFeedback_NS_UIFX_Center_Burst_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ReadyFeedback_NS_UIFX_Center_Burst_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ReadyFeedback_NS_UIFX_Center_Burst_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ReadyFeedback_NS_UIFX_Particle_Loop_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ReadyFeedback_NS_UIFX_Particle_Loop_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ReadyFeedback_NS_UIFX_Particle_Loop_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ReadyFeedback_NS_UIFX_Particle_Loop_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ReadyFeedback_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ReadyFeedback_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ReadyFeedback_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ReadyFeedback_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ReadyFeedback_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ReadyFeedback_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ReadyFeedback_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ReadyFeedback_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Rules_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Rules_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Rules_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Rules_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Rules_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Common_Frame_Popup_Btn_Close_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_Btn_Close_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    RulesPopup_UMG_Common_Frame_Popup_Btn_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_Btn_Close_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Common_Frame_Popup_Btn_Close_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Btn_Info_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Btn_Info_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Btn_Info_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Btn_Info_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Btn_Info_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    RulesPopup_UMG_Common_Frame_Popup_Size_Popup_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Common_Frame_Popup_Size_Popup_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Common_Frame_Popup_Size_Popup_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_Size_Popup_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Common_Frame_Popup_Size_Popup_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_Size_Popup_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Common_Frame_Popup_Slot_ActionBar_Gamepad_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_Slot_ActionBar_Gamepad_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Common_Frame_Popup_Slot_ActionBar_Gamepad_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_Slot_ActionBar_Gamepad_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Common_Frame_Popup_Slot_Top_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_Slot_Top_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Common_Frame_Popup_Slot_Top_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_Slot_Top_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Common_Frame_Popup_Slot_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_Slot_Content_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Common_Frame_Popup_Slot_Content_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_Slot_Content_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Common_Frame_Popup_Slot_Bottom_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_Slot_Bottom_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Common_Frame_Popup_Slot_Bottom_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_Slot_Bottom_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Common_Frame_Popup_Spacer_XL_Bottom_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_Spacer_XL_Bottom_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Common_Frame_Popup_Spacer_XL_Bottom_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_Spacer_XL_Bottom_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Common_Frame_Popup_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Common_Frame_Popup_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Common_Frame_Popup_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Common_Frame_Popup_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_Slot_ActionBar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_Slot_ActionBar_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_Slot_ActionBar_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_Slot_ActionBar_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Popup_Top_Title_Root_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Popup_Top_Title_Root_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Popup_Top_Title_Root_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Popup_Top_Title_Root_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RulesPopup_UMG_Popup_Top_TextBlock_Title_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    RulesPopup_UMG_Popup_Top_TextBlock_Title_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Popup_Top_TextBlock_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Popup_Top_TextBlock_Title_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Popup_Top_TextBlock_Title_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Popup_Top_TextBlock_Title_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Wgs_Function_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Wgs_Function_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Wgs_Function_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Img_Return_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Img_Return_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Img_Return_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Img_Return_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Img_Return_Hover_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Img_Return_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Img_Return_Hover_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Img_Return_Hover_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Wgs_Function_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Img_Return_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Img_Return_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Img_Return_Hover_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Img_Return_Hover_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_UMG_Popup_Top_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Popup_Top_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Popup_Top_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Popup_Top_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Popup_Top_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_UMG_Popup_Top_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_UMG_Popup_Top_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_UMG_Popup_Top_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_ScrollBox_Text_FeatherMaskContainer_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_ScrollBox_Text_FeatherMaskContainer_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_ScrollBox_Text_FeatherMaskContainer_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_ScrollBox_Text_FeatherMaskContainer_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_ScrollBox_Text_SPScrollBox_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_ScrollBox_Text_SPScrollBox_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_ScrollBox_Text_SPScrollBox_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_ScrollBox_Text_SPScrollBox_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_ScrollBox_Text_Slot_ScrollBox_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_ScrollBox_Text_Slot_ScrollBox_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_ScrollBox_Text_Slot_ScrollBox_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_ScrollBox_Text_Slot_ScrollBox_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_ScrollBox_Text_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_ScrollBox_Text_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_ScrollBox_Text_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_ScrollBox_Text_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_ScrollBox_Text_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_ScrollBox_Text_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_ScrollBox_Text_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_ScrollBox_Text_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_TextBlock_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RulesPopup_TextBlock_Content_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_TextBlock_Content_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_TextBlock_Content_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_TextBlock_Content_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_TextBlock_Content_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    RulesPopup_TextBlock_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_TextBlock_Content_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_TextBlock_Content_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RulesPopup_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RulesPopup_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RulesPopup_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RulesPopup_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SizeBox_ScoreProgress_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_ScoreProgress_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_ScoreProgress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_ScoreProgress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_ScoreProgress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SizeBox_ScoreProgress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Panel_ScorePlot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_ScorePlot_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_ScorePlot_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Panel_ScorePlot_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Panel_ScoreMarker_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_ScoreMarker_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_ScoreMarker_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Panel_ScoreMarker_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScoreStar_1_Img_Flower_Dark_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ScoreStar_1_Img_Flower_Dark_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    ScoreStar_1_Img_Flower_Dark_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScoreStar_1_Img_Flower_Dark_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScoreStar_1_Img_Flower_Dark_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_1_Img_Flower_Dark_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScoreStar_1_Img_Flower_Light_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ScoreStar_1_Img_Flower_Light_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    ScoreStar_1_Img_Flower_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScoreStar_1_Img_Flower_Light_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScoreStar_1_Img_Flower_Light_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_1_Img_Flower_Light_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScoreStar_1_VX_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScoreStar_1_VX_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScoreStar_1_VX_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_1_VX_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScoreStar_1_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_1_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_1_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_1_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScoreStar_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScoreStar_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_StarThreshold_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_StarThreshold_1_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_StarThreshold_1_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StarThreshold_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_StarThreshold_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StarThreshold_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_StarThreshold_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScoreTick_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScoreTick_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScoreTick_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreTick_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Panel_ScoreMarker_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_ScoreMarker_2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_ScoreMarker_2_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Panel_ScoreMarker_2_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScoreStar_2_Img_Flower_Dark_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ScoreStar_2_Img_Flower_Dark_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    ScoreStar_2_Img_Flower_Dark_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScoreStar_2_Img_Flower_Dark_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScoreStar_2_Img_Flower_Dark_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_2_Img_Flower_Dark_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScoreStar_2_Img_Flower_Light_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ScoreStar_2_Img_Flower_Light_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    ScoreStar_2_Img_Flower_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScoreStar_2_Img_Flower_Light_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScoreStar_2_Img_Flower_Light_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_2_Img_Flower_Light_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScoreStar_2_VX_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScoreStar_2_VX_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScoreStar_2_VX_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_2_VX_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScoreStar_2_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_2_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_2_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_2_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScoreStar_2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScoreStar_2_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_2_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_StarThreshold_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_StarThreshold_2_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_StarThreshold_2_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StarThreshold_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_StarThreshold_2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StarThreshold_2_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_StarThreshold_2_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScoreTick_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScoreTick_2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScoreTick_2_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreTick_2_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Panel_ScoreMarker_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_ScoreMarker_3_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_ScoreMarker_3_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Panel_ScoreMarker_3_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScoreStar_3_Img_Flower_Dark_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ScoreStar_3_Img_Flower_Dark_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    ScoreStar_3_Img_Flower_Dark_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScoreStar_3_Img_Flower_Dark_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScoreStar_3_Img_Flower_Dark_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_3_Img_Flower_Dark_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScoreStar_3_Img_Flower_Light_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ScoreStar_3_Img_Flower_Light_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    ScoreStar_3_Img_Flower_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScoreStar_3_Img_Flower_Light_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScoreStar_3_Img_Flower_Light_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_3_Img_Flower_Light_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScoreStar_3_VX_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScoreStar_3_VX_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScoreStar_3_VX_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_3_VX_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScoreStar_3_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_3_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_3_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_3_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScoreStar_3_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScoreStar_3_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreStar_3_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_StarThreshold_3_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_StarThreshold_3_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_StarThreshold_3_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StarThreshold_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_StarThreshold_3_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StarThreshold_3_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_StarThreshold_3_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScoreTick_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScoreTick_3_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScoreTick_3_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScoreTick_3_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    WrapBox_StyleRequirements_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    WrapBox_StyleRequirements_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    WrapBox_StyleRequirements_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    WrapBox_StyleRequirements_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SizeBox_StyleRequirement_1_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_1_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_StyleRequirement_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SizeBox_StyleRequirement_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_StyleRequirement_1_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_StyleRequirement_1_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_StyleRequirement_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_StyleRequirement_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_StyleRequirement_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_StyleRequirement_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_StyleCheck_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_StyleCheck_1_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_StyleCheck_1_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StyleCheck_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_StyleCheck_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StyleCheck_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_StyleCheck_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SizeBox_StyleRequirement_2_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_2_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_StyleRequirement_2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_2_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SizeBox_StyleRequirement_2_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_StyleRequirement_2_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_StyleRequirement_2_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_StyleRequirement_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_StyleRequirement_2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_StyleRequirement_2_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_StyleRequirement_2_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_StyleCheck_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_StyleCheck_2_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_StyleCheck_2_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StyleCheck_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_StyleCheck_2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StyleCheck_2_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_StyleCheck_2_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SizeBox_StyleRequirement_3_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_3_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_StyleRequirement_3_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_3_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SizeBox_StyleRequirement_3_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_StyleRequirement_3_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_StyleRequirement_3_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_StyleRequirement_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_StyleRequirement_3_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_StyleRequirement_3_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_StyleRequirement_3_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_StyleCheck_3_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_StyleCheck_3_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_StyleCheck_3_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StyleCheck_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_StyleCheck_3_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StyleCheck_3_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_StyleCheck_3_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SizeBox_StyleRequirement_4_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_4_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_StyleRequirement_4_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_4_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SizeBox_StyleRequirement_4_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_StyleRequirement_4_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_StyleRequirement_4_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_StyleRequirement_4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_StyleRequirement_4_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_StyleRequirement_4_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_StyleRequirement_4_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_StyleCheck_4_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_StyleCheck_4_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_StyleCheck_4_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StyleCheck_4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_StyleCheck_4_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StyleCheck_4_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_StyleCheck_4_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SizeBox_StyleRequirement_5_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_5_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_5_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_StyleRequirement_5_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_5_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SizeBox_StyleRequirement_5_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_StyleRequirement_5_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_StyleRequirement_5_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_StyleRequirement_5_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_StyleRequirement_5_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_StyleRequirement_5_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_StyleRequirement_5_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_StyleCheck_5_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_StyleCheck_5_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_StyleCheck_5_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StyleCheck_5_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_StyleCheck_5_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StyleCheck_5_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_StyleCheck_5_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SizeBox_StyleRequirement_6_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_6_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_6_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_StyleRequirement_6_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_6_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SizeBox_StyleRequirement_6_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_StyleRequirement_6_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_StyleRequirement_6_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_StyleRequirement_6_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_StyleRequirement_6_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_StyleRequirement_6_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_StyleRequirement_6_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_StyleCheck_6_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_StyleCheck_6_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_StyleCheck_6_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StyleCheck_6_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_StyleCheck_6_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StyleCheck_6_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_StyleCheck_6_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SizeBox_StyleRequirement_7_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_7_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_7_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_StyleRequirement_7_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_7_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SizeBox_StyleRequirement_7_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_StyleRequirement_7_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_StyleRequirement_7_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_StyleRequirement_7_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_StyleRequirement_7_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_StyleRequirement_7_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_StyleRequirement_7_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_StyleCheck_7_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_StyleCheck_7_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_StyleCheck_7_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StyleCheck_7_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_StyleCheck_7_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StyleCheck_7_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_StyleCheck_7_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SizeBox_StyleRequirement_8_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_8_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_8_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_StyleRequirement_8_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_8_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SizeBox_StyleRequirement_8_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_StyleRequirement_8_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_StyleRequirement_8_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_StyleRequirement_8_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_StyleRequirement_8_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_StyleRequirement_8_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_StyleRequirement_8_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_StyleCheck_8_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_StyleCheck_8_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_StyleCheck_8_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StyleCheck_8_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_StyleCheck_8_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StyleCheck_8_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_StyleCheck_8_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SizeBox_StyleRequirement_9_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_9_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_9_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_StyleRequirement_9_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_9_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SizeBox_StyleRequirement_9_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_StyleRequirement_9_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_StyleRequirement_9_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_StyleRequirement_9_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_StyleRequirement_9_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_StyleRequirement_9_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_StyleRequirement_9_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_StyleCheck_9_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_StyleCheck_9_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_StyleCheck_9_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StyleCheck_9_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_StyleCheck_9_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StyleCheck_9_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_StyleCheck_9_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SizeBox_StyleRequirement_10_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_10_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_10_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_StyleRequirement_10_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_StyleRequirement_10_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SizeBox_StyleRequirement_10_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_StyleRequirement_10_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_StyleRequirement_10_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_StyleRequirement_10_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_StyleRequirement_10_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_StyleRequirement_10_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_StyleRequirement_10_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_StyleCheck_10_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_StyleCheck_10_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_StyleCheck_10_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StyleCheck_10_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_StyleCheck_10_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StyleCheck_10_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_StyleCheck_10_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_LoadBroken_OnClicked()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_LoadBroken_OnClicked Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Repair_OnClicked()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Repair_OnClicked Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Clear_OnClicked()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Clear_OnClicked Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Craft_OnClicked()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Craft_OnClicked Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_ZoomIn_OnClicked()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_ZoomIn_OnClicked Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Back_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Back_OnUnhovered Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Back_OnHovered()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Back_OnHovered Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Back_OnReleased()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Back_OnReleased Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Back_OnPressed()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Back_OnPressed Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Back_OnClicked()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Back_OnClicked Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_ZoomOut_OnClicked()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_ZoomOut_OnClicked Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Confirm_OnClicked()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Confirm_OnClicked Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Cancel_OnClicked()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Cancel_OnClicked Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_NextCraft_OnClicked()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_NextCraft_OnClicked Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Hint_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Hint_OnUnhovered Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Hint_OnHovered()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Hint_OnHovered Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Hint_OnReleased()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Hint_OnReleased Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Hint_OnPressed()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Hint_OnPressed Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Panel_ModalDimmer_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Panel_ModalDimmer_OnUnhovered Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Panel_ModalDimmer_OnHovered()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Panel_ModalDimmer_OnHovered Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Panel_ModalDimmer_OnReleased()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Panel_ModalDimmer_OnReleased Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Panel_ModalDimmer_OnPressed()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Panel_ModalDimmer_OnPressed Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_RunChecks_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_RunChecks_OnUnhovered Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_RunChecks_OnHovered()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_RunChecks_OnHovered Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_RunChecks_OnReleased()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_RunChecks_OnReleased Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_RunChecks_OnPressed()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_RunChecks_OnPressed Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Redo_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Redo_OnUnhovered Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Redo_OnHovered()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Redo_OnHovered Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Redo_OnReleased()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Redo_OnReleased Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Redo_OnPressed()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Redo_OnPressed Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Undo_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Undo_OnUnhovered Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Undo_OnHovered()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Undo_OnHovered Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Undo_OnReleased()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Undo_OnReleased Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Undo_OnPressed()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Undo_OnPressed Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Fit_OnClicked()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Fit_OnClicked Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_FocusApply_OnClicked()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_FocusApply_OnClicked Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_FocusApply_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_FocusApply_OnUnhovered Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_FocusApply_OnHovered()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_FocusApply_OnHovered Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_FocusApply_OnReleased()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_FocusApply_OnReleased Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_FocusApply_OnPressed()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_FocusApply_OnPressed Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Fit_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Fit_OnUnhovered Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Fit_OnHovered()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Fit_OnHovered Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Fit_OnReleased()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Fit_OnReleased Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Fit_OnPressed()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Fit_OnPressed Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Undo_OnClicked()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Undo_OnClicked Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_NextCraft_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_NextCraft_OnUnhovered Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_NextCraft_OnHovered()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_NextCraft_OnHovered Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_NextCraft_OnReleased()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_NextCraft_OnReleased Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_NextCraft_OnPressed()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_NextCraft_OnPressed Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Redo_OnClicked()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Redo_OnClicked Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Cancel_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Cancel_OnUnhovered Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Cancel_OnHovered()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Cancel_OnHovered Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Cancel_OnReleased()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Cancel_OnReleased Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Cancel_OnPressed()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Cancel_OnPressed Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Confirm_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Confirm_OnUnhovered Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Confirm_OnHovered()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Confirm_OnHovered Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Confirm_OnReleased()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Confirm_OnReleased Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Confirm_OnPressed()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Confirm_OnPressed Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_RunChecks_OnClicked()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_RunChecks_OnClicked Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_ZoomOut_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_ZoomOut_OnUnhovered Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_ZoomOut_OnHovered()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_ZoomOut_OnHovered Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_ZoomOut_OnReleased()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_ZoomOut_OnReleased Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_ZoomOut_OnPressed()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_ZoomOut_OnPressed Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Panel_ModalDimmer_OnClicked()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Panel_ModalDimmer_OnClicked Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_ZoomIn_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_ZoomIn_OnUnhovered Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Hint_OnClicked()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Hint_OnClicked Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_ZoomIn_OnHovered()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_ZoomIn_OnHovered Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_ZoomIn_OnReleased()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_ZoomIn_OnReleased Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_ZoomIn_OnPressed()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_ZoomIn_OnPressed Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Craft_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Craft_OnUnhovered Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Craft_OnHovered()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Craft_OnHovered Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Craft_OnReleased()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Craft_OnReleased Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Craft_OnPressed()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Craft_OnPressed Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Clear_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Clear_OnUnhovered Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Clear_OnHovered()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Clear_OnHovered Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Clear_OnReleased()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Clear_OnReleased Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Clear_OnPressed()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Clear_OnPressed Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Repair_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Repair_OnUnhovered Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Repair_OnHovered()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Repair_OnHovered Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Repair_OnReleased()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Repair_OnReleased Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Repair_OnPressed()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Repair_OnPressed Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_LoadBroken_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_LoadBroken_OnUnhovered Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_LoadBroken_OnHovered()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_LoadBroken_OnHovered Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_LoadBroken_OnReleased()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_LoadBroken_OnReleased Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_LoadBroken_OnPressed()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_LoadBroken_OnPressed Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Slider_Zoom_OnValueChanged()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Slider_Zoom_OnValueChanged Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Slider_Zoom_OnMouseCaptureBegin()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Slider_Zoom_OnMouseCaptureBegin Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Slider_Zoom_OnMouseCaptureEnd()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Slider_Zoom_OnMouseCaptureEnd Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Slider_Zoom_OnControllerCaptureBegin()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Slider_Zoom_OnControllerCaptureBegin Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Slider_Zoom_OnControllerCaptureEnd()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Slider_Zoom_OnControllerCaptureEnd Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Rules_OnClicked()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Rules_OnClicked Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Rules_OnPressed()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Rules_OnPressed Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Rules_OnReleased()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Rules_OnReleased Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Rules_OnHovered()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Rules_OnHovered Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Rules_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_Button_Rules_OnUnhovered Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_RulesPopup_UMG_Common_Frame_Popup_Btn_Close_OnClicked()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_RulesPopup_UMG_Common_Frame_Popup_Btn_Close_OnClicked Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_RulesPopup_UMG_Common_Frame_Popup_Btn_Close_OnPressed()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_RulesPopup_UMG_Common_Frame_Popup_Btn_Close_OnPressed Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_RulesPopup_UMG_Common_Frame_Popup_Btn_Close_OnReleased()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_RulesPopup_UMG_Common_Frame_Popup_Btn_Close_OnReleased Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_RulesPopup_UMG_Common_Frame_Popup_Btn_Close_OnHovered()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_RulesPopup_UMG_Common_Frame_Popup_Btn_Close_OnHovered Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_RulesPopup_UMG_Common_Frame_Popup_Btn_Close_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_RulesPopup_UMG_Common_Frame_Popup_Btn_Close_OnUnhovered Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_RulesPopup_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_RulesPopup_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_RulesPopup_ScrollBox_Text_SPScrollBox_OnUserScrolled()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_RulesPopup_ScrollBox_Text_SPScrollBox_OnUserScrolled Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_RulesPopup_ScrollBox_Text_SPScrollBox_OnScrollBarVisibilityChanged()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_RulesPopup_ScrollBox_Text_SPScrollBox_OnScrollBarVisibilityChanged Please override this function on Controller")
end

function c_UMG_FireWorksViewTest_Main_Base:BindEvent_RulesPopup_TextBlock_Content_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_FireWorksViewTest_Main_Base:BindEvent_RulesPopup_TextBlock_Content_OnHyperLinkClicked Please override this function on Controller")
end

return c_UMG_FireWorksViewTest_Main_Base
