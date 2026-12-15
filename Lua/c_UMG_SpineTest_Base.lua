local c_UMG_SpineTest_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_SpineTest_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SpineWidget_21_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SpineWidget_21_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SpineWidget_21_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SpineWidget_21_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Status_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Status_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Status_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Status_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Status_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Status_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Status_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_TrackState_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_TrackState_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_TrackState_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_TrackState_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_TrackState_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_TrackState_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_TrackState_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Combo_Animation_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Combo_Animation_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Combo_Animation_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Combo_Animation_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Combo_Skin_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Combo_Skin_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Combo_Skin_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Combo_Skin_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CheckBox_Loop_CheckedState = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CheckBox_Loop_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CheckBox_Loop_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CheckBox_Loop_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CheckBox_Loop_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_RunRegression_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_RunRegression_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_RunRegression_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_RunRegression_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_RunRegression_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_CancelRegression_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_CancelRegression_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_CancelRegression_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_CancelRegression_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_CancelRegression_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_SetAnimation_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_SetAnimation_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_SetAnimation_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_SetAnimation_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_SetAnimation_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_AddAnimation_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_AddAnimation_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_AddAnimation_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_AddAnimation_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_AddAnimation_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Pause_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Pause_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Pause_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Pause_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Pause_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Resume_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Resume_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Resume_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Resume_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Resume_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Stop_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Stop_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Stop_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Stop_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Stop_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_SetEmpty_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_SetEmpty_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_SetEmpty_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_SetEmpty_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_SetEmpty_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_AddEmpty_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_AddEmpty_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_AddEmpty_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_AddEmpty_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_AddEmpty_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_ClearTrack_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_ClearTrack_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_ClearTrack_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_ClearTrack_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_ClearTrack_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_ClearTracks_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_ClearTracks_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_ClearTracks_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_ClearTracks_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_ClearTracks_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_SetupPose_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_SetupPose_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_SetupPose_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_SetupPose_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_SetupPose_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Hide_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Hide_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Hide_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Hide_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Hide_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Show_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Show_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Show_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Show_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Show_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Input_TrackIndex_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Input_TrackIndex_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Input_TrackIndex_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Input_TrackIndex_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Input_Delay_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Input_Delay_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Input_Delay_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Input_Delay_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Input_MixDuration_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Input_MixDuration_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Input_MixDuration_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Input_MixDuration_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Input_PlaybackTime_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Input_PlaybackTime_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Input_PlaybackTime_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Input_PlaybackTime_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Input_TimeScale_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Input_TimeScale_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Input_TimeScale_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Input_TimeScale_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Input_PhysicsTimeScale_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Input_PhysicsTimeScale_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Input_PhysicsTimeScale_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Input_PhysicsTimeScale_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_ApplyPlayback_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_ApplyPlayback_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_ApplyPlayback_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_ApplyPlayback_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_ApplyPlayback_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_ApplyTimeScale_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_ApplyTimeScale_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_ApplyTimeScale_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_ApplyTimeScale_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_ApplyTimeScale_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_ApplyPhysicsScale_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_ApplyPhysicsScale_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_ApplyPhysicsScale_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_ApplyPhysicsScale_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_ApplyPhysicsScale_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_DumpData_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_DumpData_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_DumpData_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_DumpData_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_DumpData_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_ClearLog_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_ClearLog_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_ClearLog_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_ClearLog_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_ClearLog_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Input_ScaleX_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Input_ScaleX_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Input_ScaleX_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Input_ScaleX_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Input_ScaleY_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Input_ScaleY_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Input_ScaleY_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Input_ScaleY_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Input_BoneName_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Input_BoneName_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Input_BoneName_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Input_BoneName_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Input_SlotName_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Input_SlotName_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Input_SlotName_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Input_SlotName_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Input_AttachmentName_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Input_AttachmentName_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Input_AttachmentName_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Input_AttachmentName_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_SetScale_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_SetScale_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_SetScale_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_SetScale_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_SetScale_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_SetSkin_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_SetSkin_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_SetSkin_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_SetSkin_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_SetSkin_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_SetAttachment_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_SetAttachment_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_SetAttachment_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_SetAttachment_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_SetAttachment_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_ClearAttachment_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_ClearAttachment_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_ClearAttachment_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_ClearAttachment_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_ClearAttachment_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_BonesPose_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_BonesPose_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_BonesPose_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_BonesPose_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_BonesPose_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_SlotsPose_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_SlotsPose_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_SlotsPose_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_SlotsPose_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_SlotsPose_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_UpdateWorld_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_UpdateWorld_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_UpdateWorld_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_UpdateWorld_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_UpdateWorld_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_QueryBone_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_QueryBone_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_QueryBone_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_QueryBone_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_QueryBone_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Input_ColorR_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Input_ColorR_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Input_ColorR_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Input_ColorR_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Input_ColorG_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Input_ColorG_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Input_ColorG_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Input_ColorG_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Input_ColorB_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Input_ColorB_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Input_ColorB_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Input_ColorB_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Input_ColorA_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Input_ColorA_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Input_ColorA_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Input_ColorA_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_SetSlotColor_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_SetSlotColor_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_SetSlotColor_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_SetSlotColor_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_SetSlotColor_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Input_PhysicsX_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Input_PhysicsX_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Input_PhysicsX_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Input_PhysicsX_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Input_PhysicsY_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Input_PhysicsY_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Input_PhysicsY_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Input_PhysicsY_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Input_PhysicsDegrees_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Input_PhysicsDegrees_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Input_PhysicsDegrees_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Input_PhysicsDegrees_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_PhysicsTranslate_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_PhysicsTranslate_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_PhysicsTranslate_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_PhysicsTranslate_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_PhysicsTranslate_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_PhysicsRotate_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_PhysicsRotate_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_PhysicsRotate_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_PhysicsRotate_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_PhysicsRotate_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_ResetPhysics_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_ResetPhysics_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_ResetPhysics_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_ResetPhysics_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_ResetPhysics_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_EventLog_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_EventLog_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_EventLog_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_EventLog_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_EventLog_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_EventLog_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_EventLog_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_SetSkins_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_SetSkins_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_SetSkins_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_SetSkins_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_SetSkins_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_AutoPlayOff_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_AutoPlayOff_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_AutoPlayOff_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_AutoPlayOff_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_AutoPlayOff_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_AutoPlayOn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_AutoPlayOn_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_AutoPlayOn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_AutoPlayOn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_AutoPlayOn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_ManualTick_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_ManualTick_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_ManualTick_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_ManualTick_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_ManualTick_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_SpineTest_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_SpineTest_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:OnShow Please override this function on Controller")
end

function c_UMG_SpineTest_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:OnHidden Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_CheckBox_Loop_OnCheckStateChanged()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_CheckBox_Loop_OnCheckStateChanged Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_RunRegression_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_RunRegression_OnClicked Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_RunRegression_OnPressed()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_RunRegression_OnPressed Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_RunRegression_OnReleased()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_RunRegression_OnReleased Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_RunRegression_OnHovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_RunRegression_OnHovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_RunRegression_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_RunRegression_OnUnhovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_CancelRegression_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_CancelRegression_OnClicked Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_CancelRegression_OnPressed()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_CancelRegression_OnPressed Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_CancelRegression_OnReleased()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_CancelRegression_OnReleased Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_CancelRegression_OnHovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_CancelRegression_OnHovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_CancelRegression_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_CancelRegression_OnUnhovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SetAnimation_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SetAnimation_OnClicked Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SetAnimation_OnPressed()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SetAnimation_OnPressed Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SetAnimation_OnReleased()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SetAnimation_OnReleased Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SetAnimation_OnHovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SetAnimation_OnHovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SetAnimation_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SetAnimation_OnUnhovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_AddAnimation_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_AddAnimation_OnClicked Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_AddAnimation_OnPressed()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_AddAnimation_OnPressed Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_AddAnimation_OnReleased()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_AddAnimation_OnReleased Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_AddAnimation_OnHovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_AddAnimation_OnHovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_AddAnimation_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_AddAnimation_OnUnhovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_Pause_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_Pause_OnClicked Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_Pause_OnPressed()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_Pause_OnPressed Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_Pause_OnReleased()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_Pause_OnReleased Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_Pause_OnHovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_Pause_OnHovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_Pause_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_Pause_OnUnhovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_Resume_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_Resume_OnClicked Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_Resume_OnPressed()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_Resume_OnPressed Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_Resume_OnReleased()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_Resume_OnReleased Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_Resume_OnHovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_Resume_OnHovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_Resume_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_Resume_OnUnhovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_Stop_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_Stop_OnClicked Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_Stop_OnPressed()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_Stop_OnPressed Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_Stop_OnReleased()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_Stop_OnReleased Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_Stop_OnHovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_Stop_OnHovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_Stop_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_Stop_OnUnhovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SetEmpty_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SetEmpty_OnClicked Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SetEmpty_OnPressed()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SetEmpty_OnPressed Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SetEmpty_OnReleased()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SetEmpty_OnReleased Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SetEmpty_OnHovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SetEmpty_OnHovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SetEmpty_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SetEmpty_OnUnhovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_AddEmpty_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_AddEmpty_OnClicked Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_AddEmpty_OnPressed()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_AddEmpty_OnPressed Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_AddEmpty_OnReleased()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_AddEmpty_OnReleased Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_AddEmpty_OnHovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_AddEmpty_OnHovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_AddEmpty_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_AddEmpty_OnUnhovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ClearTrack_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ClearTrack_OnClicked Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ClearTrack_OnPressed()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ClearTrack_OnPressed Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ClearTrack_OnReleased()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ClearTrack_OnReleased Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ClearTrack_OnHovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ClearTrack_OnHovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ClearTrack_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ClearTrack_OnUnhovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ClearTracks_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ClearTracks_OnClicked Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ClearTracks_OnPressed()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ClearTracks_OnPressed Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ClearTracks_OnReleased()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ClearTracks_OnReleased Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ClearTracks_OnHovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ClearTracks_OnHovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ClearTracks_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ClearTracks_OnUnhovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SetupPose_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SetupPose_OnClicked Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SetupPose_OnPressed()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SetupPose_OnPressed Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SetupPose_OnReleased()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SetupPose_OnReleased Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SetupPose_OnHovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SetupPose_OnHovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SetupPose_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SetupPose_OnUnhovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_Hide_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_Hide_OnClicked Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_Hide_OnPressed()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_Hide_OnPressed Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_Hide_OnReleased()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_Hide_OnReleased Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_Hide_OnHovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_Hide_OnHovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_Hide_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_Hide_OnUnhovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_Show_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_Show_OnClicked Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_Show_OnPressed()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_Show_OnPressed Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_Show_OnReleased()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_Show_OnReleased Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_Show_OnHovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_Show_OnHovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_Show_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_Show_OnUnhovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Input_TrackIndex_OnTextChanged()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Input_TrackIndex_OnTextChanged Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Input_TrackIndex_OnTextCommitted()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Input_TrackIndex_OnTextCommitted Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Input_Delay_OnTextChanged()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Input_Delay_OnTextChanged Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Input_Delay_OnTextCommitted()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Input_Delay_OnTextCommitted Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Input_MixDuration_OnTextChanged()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Input_MixDuration_OnTextChanged Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Input_MixDuration_OnTextCommitted()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Input_MixDuration_OnTextCommitted Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Input_PlaybackTime_OnTextChanged()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Input_PlaybackTime_OnTextChanged Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Input_PlaybackTime_OnTextCommitted()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Input_PlaybackTime_OnTextCommitted Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Input_TimeScale_OnTextChanged()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Input_TimeScale_OnTextChanged Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Input_TimeScale_OnTextCommitted()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Input_TimeScale_OnTextCommitted Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Input_PhysicsTimeScale_OnTextChanged()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Input_PhysicsTimeScale_OnTextChanged Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Input_PhysicsTimeScale_OnTextCommitted()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Input_PhysicsTimeScale_OnTextCommitted Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ApplyPlayback_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ApplyPlayback_OnClicked Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ApplyPlayback_OnPressed()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ApplyPlayback_OnPressed Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ApplyPlayback_OnReleased()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ApplyPlayback_OnReleased Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ApplyPlayback_OnHovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ApplyPlayback_OnHovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ApplyPlayback_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ApplyPlayback_OnUnhovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ApplyTimeScale_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ApplyTimeScale_OnClicked Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ApplyTimeScale_OnPressed()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ApplyTimeScale_OnPressed Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ApplyTimeScale_OnReleased()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ApplyTimeScale_OnReleased Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ApplyTimeScale_OnHovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ApplyTimeScale_OnHovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ApplyTimeScale_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ApplyTimeScale_OnUnhovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ApplyPhysicsScale_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ApplyPhysicsScale_OnClicked Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ApplyPhysicsScale_OnPressed()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ApplyPhysicsScale_OnPressed Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ApplyPhysicsScale_OnReleased()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ApplyPhysicsScale_OnReleased Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ApplyPhysicsScale_OnHovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ApplyPhysicsScale_OnHovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ApplyPhysicsScale_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ApplyPhysicsScale_OnUnhovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_DumpData_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_DumpData_OnClicked Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_DumpData_OnPressed()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_DumpData_OnPressed Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_DumpData_OnReleased()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_DumpData_OnReleased Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_DumpData_OnHovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_DumpData_OnHovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_DumpData_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_DumpData_OnUnhovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ClearLog_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ClearLog_OnClicked Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ClearLog_OnPressed()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ClearLog_OnPressed Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ClearLog_OnReleased()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ClearLog_OnReleased Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ClearLog_OnHovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ClearLog_OnHovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ClearLog_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ClearLog_OnUnhovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Input_ScaleX_OnTextChanged()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Input_ScaleX_OnTextChanged Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Input_ScaleX_OnTextCommitted()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Input_ScaleX_OnTextCommitted Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Input_ScaleY_OnTextChanged()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Input_ScaleY_OnTextChanged Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Input_ScaleY_OnTextCommitted()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Input_ScaleY_OnTextCommitted Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Input_BoneName_OnTextChanged()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Input_BoneName_OnTextChanged Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Input_BoneName_OnTextCommitted()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Input_BoneName_OnTextCommitted Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Input_SlotName_OnTextChanged()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Input_SlotName_OnTextChanged Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Input_SlotName_OnTextCommitted()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Input_SlotName_OnTextCommitted Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Input_AttachmentName_OnTextChanged()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Input_AttachmentName_OnTextChanged Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Input_AttachmentName_OnTextCommitted()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Input_AttachmentName_OnTextCommitted Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SetScale_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SetScale_OnClicked Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SetScale_OnPressed()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SetScale_OnPressed Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SetScale_OnReleased()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SetScale_OnReleased Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SetScale_OnHovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SetScale_OnHovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SetScale_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SetScale_OnUnhovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SetSkin_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SetSkin_OnClicked Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SetSkin_OnPressed()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SetSkin_OnPressed Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SetSkin_OnReleased()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SetSkin_OnReleased Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SetSkin_OnHovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SetSkin_OnHovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SetSkin_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SetSkin_OnUnhovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SetAttachment_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SetAttachment_OnClicked Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SetAttachment_OnPressed()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SetAttachment_OnPressed Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SetAttachment_OnReleased()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SetAttachment_OnReleased Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SetAttachment_OnHovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SetAttachment_OnHovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SetAttachment_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SetAttachment_OnUnhovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ClearAttachment_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ClearAttachment_OnClicked Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ClearAttachment_OnPressed()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ClearAttachment_OnPressed Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ClearAttachment_OnReleased()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ClearAttachment_OnReleased Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ClearAttachment_OnHovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ClearAttachment_OnHovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ClearAttachment_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ClearAttachment_OnUnhovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_BonesPose_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_BonesPose_OnClicked Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_BonesPose_OnPressed()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_BonesPose_OnPressed Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_BonesPose_OnReleased()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_BonesPose_OnReleased Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_BonesPose_OnHovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_BonesPose_OnHovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_BonesPose_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_BonesPose_OnUnhovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SlotsPose_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SlotsPose_OnClicked Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SlotsPose_OnPressed()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SlotsPose_OnPressed Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SlotsPose_OnReleased()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SlotsPose_OnReleased Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SlotsPose_OnHovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SlotsPose_OnHovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SlotsPose_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SlotsPose_OnUnhovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_UpdateWorld_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_UpdateWorld_OnClicked Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_UpdateWorld_OnPressed()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_UpdateWorld_OnPressed Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_UpdateWorld_OnReleased()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_UpdateWorld_OnReleased Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_UpdateWorld_OnHovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_UpdateWorld_OnHovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_UpdateWorld_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_UpdateWorld_OnUnhovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_QueryBone_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_QueryBone_OnClicked Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_QueryBone_OnPressed()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_QueryBone_OnPressed Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_QueryBone_OnReleased()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_QueryBone_OnReleased Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_QueryBone_OnHovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_QueryBone_OnHovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_QueryBone_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_QueryBone_OnUnhovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Input_ColorR_OnTextChanged()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Input_ColorR_OnTextChanged Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Input_ColorR_OnTextCommitted()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Input_ColorR_OnTextCommitted Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Input_ColorG_OnTextChanged()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Input_ColorG_OnTextChanged Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Input_ColorG_OnTextCommitted()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Input_ColorG_OnTextCommitted Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Input_ColorB_OnTextChanged()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Input_ColorB_OnTextChanged Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Input_ColorB_OnTextCommitted()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Input_ColorB_OnTextCommitted Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Input_ColorA_OnTextChanged()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Input_ColorA_OnTextChanged Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Input_ColorA_OnTextCommitted()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Input_ColorA_OnTextCommitted Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SetSlotColor_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SetSlotColor_OnClicked Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SetSlotColor_OnPressed()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SetSlotColor_OnPressed Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SetSlotColor_OnReleased()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SetSlotColor_OnReleased Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SetSlotColor_OnHovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SetSlotColor_OnHovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SetSlotColor_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SetSlotColor_OnUnhovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Input_PhysicsX_OnTextChanged()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Input_PhysicsX_OnTextChanged Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Input_PhysicsX_OnTextCommitted()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Input_PhysicsX_OnTextCommitted Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Input_PhysicsY_OnTextChanged()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Input_PhysicsY_OnTextChanged Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Input_PhysicsY_OnTextCommitted()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Input_PhysicsY_OnTextCommitted Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Input_PhysicsDegrees_OnTextChanged()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Input_PhysicsDegrees_OnTextChanged Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Input_PhysicsDegrees_OnTextCommitted()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Input_PhysicsDegrees_OnTextCommitted Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_PhysicsTranslate_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_PhysicsTranslate_OnClicked Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_PhysicsTranslate_OnPressed()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_PhysicsTranslate_OnPressed Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_PhysicsTranslate_OnReleased()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_PhysicsTranslate_OnReleased Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_PhysicsTranslate_OnHovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_PhysicsTranslate_OnHovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_PhysicsTranslate_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_PhysicsTranslate_OnUnhovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_PhysicsRotate_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_PhysicsRotate_OnClicked Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_PhysicsRotate_OnPressed()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_PhysicsRotate_OnPressed Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_PhysicsRotate_OnReleased()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_PhysicsRotate_OnReleased Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_PhysicsRotate_OnHovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_PhysicsRotate_OnHovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_PhysicsRotate_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_PhysicsRotate_OnUnhovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ResetPhysics_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ResetPhysics_OnClicked Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ResetPhysics_OnPressed()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ResetPhysics_OnPressed Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ResetPhysics_OnReleased()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ResetPhysics_OnReleased Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ResetPhysics_OnHovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ResetPhysics_OnHovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ResetPhysics_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ResetPhysics_OnUnhovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SetSkins_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SetSkins_OnClicked Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SetSkins_OnPressed()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SetSkins_OnPressed Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SetSkins_OnReleased()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SetSkins_OnReleased Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SetSkins_OnHovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SetSkins_OnHovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_SetSkins_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_SetSkins_OnUnhovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_AutoPlayOff_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_AutoPlayOff_OnClicked Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_AutoPlayOff_OnPressed()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_AutoPlayOff_OnPressed Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_AutoPlayOff_OnReleased()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_AutoPlayOff_OnReleased Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_AutoPlayOff_OnHovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_AutoPlayOff_OnHovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_AutoPlayOff_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_AutoPlayOff_OnUnhovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_AutoPlayOn_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_AutoPlayOn_OnClicked Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_AutoPlayOn_OnPressed()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_AutoPlayOn_OnPressed Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_AutoPlayOn_OnReleased()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_AutoPlayOn_OnReleased Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_AutoPlayOn_OnHovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_AutoPlayOn_OnHovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_AutoPlayOn_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_AutoPlayOn_OnUnhovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ManualTick_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ManualTick_OnClicked Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ManualTick_OnPressed()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ManualTick_OnPressed Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ManualTick_OnReleased()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ManualTick_OnReleased Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ManualTick_OnHovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ManualTick_OnHovered Please override this function on Controller")
end

function c_UMG_SpineTest_Base:BindEvent_Button_ManualTick_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_SpineTest_Base:BindEvent_Button_ManualTick_OnUnhovered Please override this function on Controller")
end

return c_UMG_SpineTest_Base
