local c_UMG_Match3GameTest_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Match3GameTest_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Label_ResultExit_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Label_ResultExit_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Label_ResultExit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_ResultExit_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_ResultExit_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_ResultExit_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_ResultExit_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_ResultExit_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Label_ResultReview_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Label_ResultReview_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Label_ResultReview_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Label_ResultReview_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Label_ResultReview_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Label_ResultReview_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Label_ResultReview_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_ResultReview_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_ResultReview_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_ResultReview_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_ResultReview_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_ResultReview_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Label_ResultRetry_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Label_ResultRetry_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Label_ResultRetry_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Label_ResultRetry_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Label_ResultRetry_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Label_ResultRetry_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Label_ResultRetry_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_ResultRetry_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_ResultRetry_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_ResultRetry_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_ResultRetry_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_ResultRetry_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_ResultGoal3_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_ResultGoal3_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_ResultGoal3_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_ResultGoal3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_ResultGoal3_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_ResultGoal3_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_ResultGoal3_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_ResultGoal2_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_ResultGoal2_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_ResultGoal2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_ResultGoal2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_ResultGoal2_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_ResultGoal2_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_ResultGoal2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_ResultGoal1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_ResultGoal1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_ResultGoal1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_ResultGoal1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_ResultGoal1_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_ResultGoal1_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_ResultGoal1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_ResultGoalsTitle_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_ResultGoalsTitle_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_ResultGoalsTitle_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_ResultGoalsTitle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_ResultGoalsTitle_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_ResultGoalsTitle_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_ResultGoalsTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_ResultMoves_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_ResultMoves_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_ResultMoves_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_ResultMoves_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_ResultMoves_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_ResultMoves_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_ResultMoves_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_ResultStars_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_ResultStars_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_ResultStars_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_ResultStars_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_ResultStars_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_ResultStars_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_ResultStars_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_ResultScore_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_ResultScore_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_ResultScore_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_ResultScore_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_ResultScore_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_ResultScore_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_ResultScore_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_ResultDescription_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_ResultDescription_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_ResultDescription_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_ResultDescription_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_ResultDescription_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_ResultDescription_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_ResultDescription_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_ResultLevel_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_ResultLevel_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_ResultLevel_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_ResultLevel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_ResultLevel_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_ResultLevel_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_ResultLevel_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_ResultTitle_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_ResultTitle_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_ResultTitle_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_ResultTitle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_ResultTitle_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_ResultTitle_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_ResultTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ResultScroll_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ResultScroll_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ResultScroll_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ResultScroll_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ResultOverlay_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ResultOverlay_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ResultOverlay_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ResultOverlay_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Label_GuideClose_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Label_GuideClose_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Label_GuideClose_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Label_GuideClose_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Label_GuideClose_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Label_GuideClose_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Label_GuideClose_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_GuideClose_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_GuideClose_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_GuideClose_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_GuideClose_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_GuideClose_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Label_GuideNext_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Label_GuideNext_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Label_GuideNext_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Label_GuideNext_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Label_GuideNext_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Label_GuideNext_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Label_GuideNext_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_GuideNext_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_GuideNext_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_GuideNext_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_GuideNext_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_GuideNext_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_GuidePrevious_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_GuidePrevious_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_GuidePrevious_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_GuidePrevious_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_GuidePrevious_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_GuideDescription_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_GuideDescription_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_GuideDescription_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_GuideDescription_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_GuideDescription_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_GuideDescription_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_GuideDescription_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_GuideTitle_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_GuideTitle_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_GuideTitle_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_GuideTitle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_GuideTitle_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_GuideTitle_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_GuideTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_GuideProgress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_GuideProgress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_GuideProgress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_GuideProgress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_GuideProgress_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_GuideProgress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_GuideProgress_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GuideOverlay_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    GuideOverlay_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    GuideOverlay_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    GuideOverlay_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Canvas_ScreenEffects_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Canvas_ScreenEffects_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Canvas_ScreenEffects_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Canvas_ScreenEffects_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Label_SpeedPlayback_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Label_SpeedPlayback_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Label_SpeedPlayback_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Label_SpeedPlayback_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Label_SpeedPlayback_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Label_SpeedPlayback_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Label_SpeedPlayback_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_SpeedPlayback_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_SpeedPlayback_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_SpeedPlayback_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_SpeedPlayback_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_SpeedPlayback_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Label_StepPlayback_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Label_StepPlayback_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Label_StepPlayback_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Label_StepPlayback_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Label_StepPlayback_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Label_StepPlayback_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Label_StepPlayback_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_StepPlayback_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_StepPlayback_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_StepPlayback_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_StepPlayback_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_StepPlayback_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Label_PausePlayback_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Label_PausePlayback_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Label_PausePlayback_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Label_PausePlayback_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Label_PausePlayback_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Label_PausePlayback_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Label_PausePlayback_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_PausePlayback_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_PausePlayback_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_PausePlayback_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_PausePlayback_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_PausePlayback_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    PlaybackControls_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    PlaybackControls_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    PlaybackControls_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    PlaybackControls_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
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
    Confirmation_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Confirmation_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Confirmation_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Confirmation_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Status_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Status_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Status_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Status_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Status_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Status_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Status_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_RocketV_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_RocketV_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_RocketV_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_RocketV_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_RocketV_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_RocketH_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_RocketH_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_RocketH_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_RocketH_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_RocketH_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Wand_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Wand_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Wand_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Wand_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Wand_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_ForceSwap_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_ForceSwap_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_ForceSwap_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_ForceSwap_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_ForceSwap_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Hammer_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Hammer_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Hammer_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Hammer_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Hammer_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Shuffle_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Shuffle_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Shuffle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Shuffle_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Shuffle_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Diagnostics_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Diagnostics_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Diagnostics_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Diagnostics_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Diagnostics_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Diagnostics_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Diagnostics_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BoardScene_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    BoardScene_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    BoardScene_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    BoardScene_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_BuildState_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_BuildState_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_BuildState_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_BuildState_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_BuildState_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_BuildState_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_BuildState_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BoardHost_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    BoardHost_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    BoardHost_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    BoardHost_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Goal3Value_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Goal3Value_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Goal3Value_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Goal3Value_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Goal3Value_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Goal3Value_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Goal3Value_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Goal2Value_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Goal2Value_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Goal2Value_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Goal2Value_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Goal2Value_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Goal2Value_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Goal2Value_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Goal1Value_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Goal1Value_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Goal1Value_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Goal1Value_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Goal1Value_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Goal1Value_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Goal1Value_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_StarsValue_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_StarsValue_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_StarsValue_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StarsValue_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_StarsValue_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_StarsValue_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_StarsValue_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_ScoreValue_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_ScoreValue_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_ScoreValue_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_ScoreValue_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_ScoreValue_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_ScoreValue_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_ScoreValue_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_MovesValue_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_MovesValue_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_MovesValue_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_MovesValue_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_MovesValue_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_MovesValue_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_MovesValue_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_HUD_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_HUD_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_HUD_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_HUD_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_HUD_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_HUD_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_HUD_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Label_ResultSummary_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Label_ResultSummary_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Label_ResultSummary_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Label_ResultSummary_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Label_ResultSummary_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Label_ResultSummary_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Label_ResultSummary_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_ResultSummary_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_ResultSummary_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_ResultSummary_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_ResultSummary_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_ResultSummary_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Exit_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Exit_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Exit_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Exit_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Exit_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Help_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Help_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Help_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Help_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Help_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Replay_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Replay_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Replay_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Replay_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Replay_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Tests_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Tests_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Tests_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Tests_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Tests_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_RunCase_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_RunCase_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_RunCase_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_RunCase_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_RunCase_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Case_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Case_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Case_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Case_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Case_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Mode_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Mode_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Mode_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Mode_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Mode_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Restart_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Restart_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Restart_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Restart_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Restart_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Label_ResultExit_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Label_ResultExit_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Label_ResultExit_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Label_ResultExit_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ResultExit_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ResultExit_OnUnhovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ResultExit_OnHovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ResultExit_OnHovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ResultExit_OnReleased()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ResultExit_OnReleased Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ResultExit_OnPressed()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ResultExit_OnPressed Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ResultExit_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ResultExit_OnClicked Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ResultReview_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ResultReview_OnUnhovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ResultReview_OnHovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ResultReview_OnHovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ResultReview_OnReleased()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ResultReview_OnReleased Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ResultReview_OnPressed()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ResultReview_OnPressed Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ResultReview_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ResultReview_OnClicked Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ResultRetry_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ResultRetry_OnUnhovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ResultRetry_OnHovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ResultRetry_OnHovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ResultRetry_OnReleased()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ResultRetry_OnReleased Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ResultRetry_OnPressed()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ResultRetry_OnPressed Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ResultRetry_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ResultRetry_OnClicked Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_GuideClose_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_GuideClose_OnUnhovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_GuideClose_OnHovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_GuideClose_OnHovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_GuideClose_OnReleased()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_GuideClose_OnReleased Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_GuideClose_OnPressed()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_GuideClose_OnPressed Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_GuideClose_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_GuideClose_OnClicked Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_GuideNext_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_GuideNext_OnUnhovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_GuideNext_OnHovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_GuideNext_OnHovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_GuideNext_OnReleased()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_GuideNext_OnReleased Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_GuideNext_OnPressed()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_GuideNext_OnPressed Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_GuideNext_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_GuideNext_OnClicked Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_GuidePrevious_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_GuidePrevious_OnUnhovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_GuidePrevious_OnHovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_GuidePrevious_OnHovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_GuidePrevious_OnReleased()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_GuidePrevious_OnReleased Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_GuidePrevious_OnPressed()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_GuidePrevious_OnPressed Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_GuidePrevious_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_GuidePrevious_OnClicked Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_SpeedPlayback_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_SpeedPlayback_OnUnhovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_SpeedPlayback_OnHovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_SpeedPlayback_OnHovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_SpeedPlayback_OnReleased()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_SpeedPlayback_OnReleased Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_SpeedPlayback_OnPressed()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_SpeedPlayback_OnPressed Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_SpeedPlayback_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_SpeedPlayback_OnClicked Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_StepPlayback_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_StepPlayback_OnUnhovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_StepPlayback_OnHovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_StepPlayback_OnHovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_StepPlayback_OnReleased()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_StepPlayback_OnReleased Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_StepPlayback_OnPressed()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_StepPlayback_OnPressed Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_StepPlayback_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_StepPlayback_OnClicked Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_PausePlayback_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_PausePlayback_OnUnhovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_PausePlayback_OnHovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_PausePlayback_OnHovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_PausePlayback_OnReleased()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_PausePlayback_OnReleased Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_PausePlayback_OnPressed()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_PausePlayback_OnPressed Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_PausePlayback_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_PausePlayback_OnClicked Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Cancel_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Cancel_OnUnhovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Cancel_OnHovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Cancel_OnHovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Cancel_OnReleased()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Cancel_OnReleased Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Cancel_OnPressed()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Cancel_OnPressed Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Cancel_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Cancel_OnClicked Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Confirm_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Confirm_OnUnhovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Confirm_OnHovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Confirm_OnHovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Confirm_OnReleased()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Confirm_OnReleased Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Confirm_OnPressed()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Confirm_OnPressed Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Confirm_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Confirm_OnClicked Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_RocketV_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_RocketV_OnUnhovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_RocketV_OnHovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_RocketV_OnHovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_RocketV_OnReleased()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_RocketV_OnReleased Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_RocketV_OnPressed()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_RocketV_OnPressed Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_RocketV_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_RocketV_OnClicked Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_RocketH_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_RocketH_OnUnhovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_RocketH_OnHovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_RocketH_OnHovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_RocketH_OnReleased()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_RocketH_OnReleased Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_RocketH_OnPressed()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_RocketH_OnPressed Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_RocketH_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_RocketH_OnClicked Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Wand_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Wand_OnUnhovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Wand_OnHovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Wand_OnHovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Wand_OnReleased()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Wand_OnReleased Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Wand_OnPressed()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Wand_OnPressed Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Wand_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Wand_OnClicked Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ForceSwap_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ForceSwap_OnUnhovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ForceSwap_OnHovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ForceSwap_OnHovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ForceSwap_OnReleased()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ForceSwap_OnReleased Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ForceSwap_OnPressed()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ForceSwap_OnPressed Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ForceSwap_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ForceSwap_OnClicked Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Hammer_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Hammer_OnUnhovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Hammer_OnHovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Hammer_OnHovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Hammer_OnReleased()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Hammer_OnReleased Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Hammer_OnPressed()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Hammer_OnPressed Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Hammer_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Hammer_OnClicked Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Shuffle_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Shuffle_OnUnhovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Shuffle_OnHovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Shuffle_OnHovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Shuffle_OnReleased()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Shuffle_OnReleased Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Shuffle_OnPressed()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Shuffle_OnPressed Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Shuffle_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Shuffle_OnClicked Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ResultSummary_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ResultSummary_OnUnhovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ResultSummary_OnHovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ResultSummary_OnHovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ResultSummary_OnReleased()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ResultSummary_OnReleased Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ResultSummary_OnPressed()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ResultSummary_OnPressed Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ResultSummary_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_ResultSummary_OnClicked Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Exit_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Exit_OnUnhovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Exit_OnHovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Exit_OnHovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Exit_OnReleased()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Exit_OnReleased Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Exit_OnPressed()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Exit_OnPressed Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Exit_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Exit_OnClicked Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Help_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Help_OnUnhovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Help_OnHovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Help_OnHovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Help_OnReleased()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Help_OnReleased Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Help_OnPressed()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Help_OnPressed Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Help_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Help_OnClicked Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Replay_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Replay_OnUnhovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Replay_OnHovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Replay_OnHovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Replay_OnReleased()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Replay_OnReleased Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Replay_OnPressed()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Replay_OnPressed Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Replay_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Replay_OnClicked Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Tests_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Tests_OnUnhovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Tests_OnHovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Tests_OnHovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Tests_OnReleased()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Tests_OnReleased Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Tests_OnPressed()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Tests_OnPressed Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Tests_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Tests_OnClicked Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_RunCase_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_RunCase_OnUnhovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_RunCase_OnHovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_RunCase_OnHovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_RunCase_OnReleased()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_RunCase_OnReleased Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_RunCase_OnPressed()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_RunCase_OnPressed Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_RunCase_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_RunCase_OnClicked Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Case_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Case_OnUnhovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Case_OnHovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Case_OnHovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Case_OnReleased()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Case_OnReleased Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Case_OnPressed()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Case_OnPressed Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Case_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Case_OnClicked Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Mode_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Mode_OnUnhovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Mode_OnHovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Mode_OnHovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Mode_OnReleased()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Mode_OnReleased Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Mode_OnPressed()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Mode_OnPressed Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Mode_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Mode_OnClicked Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Restart_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Restart_OnUnhovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Restart_OnHovered()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Restart_OnHovered Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Restart_OnReleased()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Restart_OnReleased Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Restart_OnPressed()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Restart_OnPressed Please override this function on Controller")
end

function c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Restart_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Match3GameTest_Main_Base:BindEvent_Button_Restart_OnClicked Please override this function on Controller")
end

return c_UMG_Match3GameTest_Main_Base
