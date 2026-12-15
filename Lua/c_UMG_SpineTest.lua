local c_UMG_SpineTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local LOG_PREFIX = "[SpineWidgetTest]"
local TEST_DELAY = 0.3
local TIME_TOLERANCE = 0.03
local STATUS_REFRESH_DELAY = 0.2
local MAX_ACTION_LOG_LINES = 8
local BUTTON_HANDLERS = {
  Button_RunRegression = "_OnRunRegressionClicked",
  Button_CancelRegression = "_OnCancelRegressionClicked",
  Button_SetAnimation = "_OnSetAnimationClicked",
  Button_AddAnimation = "_OnAddAnimationClicked",
  Button_Pause = "_OnPauseClicked",
  Button_Resume = "_OnResumeClicked",
  Button_Stop = "_OnStopClicked",
  Button_SetEmpty = "_OnSetEmptyClicked",
  Button_AddEmpty = "_OnAddEmptyClicked",
  Button_ClearTrack = "_OnClearTrackClicked",
  Button_ClearTracks = "_OnClearTracksClicked",
  Button_SetupPose = "_OnSetupPoseClicked",
  Button_Hide = "_OnHideClicked",
  Button_Show = "_OnShowClicked",
  Button_ApplyPlayback = "_OnApplyPlaybackClicked",
  Button_ApplyTimeScale = "_OnApplyTimeScaleClicked",
  Button_ApplyPhysicsScale = "_OnApplyPhysicsScaleClicked",
  Button_DumpData = "_OnDumpDataClicked",
  Button_ClearLog = "_OnClearLogClicked",
  Button_SetScale = "_OnSetScaleClicked",
  Button_SetSkin = "_OnSetSkinClicked",
  Button_SetSkins = "_OnSetSkinsClicked",
  Button_SetAttachment = "_OnSetAttachmentClicked",
  Button_ClearAttachment = "_OnClearAttachmentClicked",
  Button_BonesPose = "_OnBonesPoseClicked",
  Button_SlotsPose = "_OnSlotsPoseClicked",
  Button_UpdateWorld = "_OnUpdateWorldClicked",
  Button_QueryBone = "_OnQueryBoneClicked",
  Button_SetSlotColor = "_OnSetSlotColorClicked",
  Button_PhysicsTranslate = "_OnPhysicsTranslateClicked",
  Button_PhysicsRotate = "_OnPhysicsRotateClicked",
  Button_ResetPhysics = "_OnResetPhysicsClicked",
  Button_AutoPlayOff = "_OnAutoPlayOffClicked",
  Button_AutoPlayOn = "_OnAutoPlayOnClicked",
  Button_ManualTick = "_OnManualTickClicked"
}

function c_UMG_SpineTest:OnInitialize()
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
  self._SpineTestRunId = 0
  self._SpineTestTimerHandle = nil
  self._SpineTestRunning = false
  self._StatusTimerHandle = nil
  self._ControlDelegateHandles = {}
  self._ActionLog = {}
  self._SpineTestShown = false
  self._PlaybackState = "STOPPED"
  self._PlaybackStateBeforeHidden = nil
end

function c_UMG_SpineTest:OnUnInitialize()
  self._SpineTestShown = false
  self:_StopStatusRefresh()
  self:_CancelSpineWidgetTest(true)
  self:_UnbindControls()
  self._SpineTestWidget = nil
  _SP.SPUtil.ShowMouseCursor(false, "SpineWidgetTest")
end

function c_UMG_SpineTest:OnShow()
  self._SpineTestShown = true
  self._SpineTestWidget = self.WidgetBP and self.WidgetBP.SpineWidget_21 or nil
  self._ActionLog = {}
  self:_BindControls()
  self:_PopulateSelectors()
  _SP.SPUtil.ShowMouseCursor(true, "SpineWidgetTest")
  if self._SpineTestWidget then
    self._SpineTestWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local AnimationName = self:_GetSelectedAnimation()
    if AnimationName then
      self._SpineTestWidget:SetAnimation(0, AnimationName, true)
      self._PlaybackState = "PLAYING"
    end
    self:_RecordAction("READY", "Interactive Spine API test controls initialized")
  else
    self:_RecordAction("FAIL", "SpineWidget_21 was not found", true)
  end
  self:_RefreshStatus()
  self:_ScheduleStatusRefresh()
end

function c_UMG_SpineTest:OnHidden()
  self._SpineTestShown = false
  self:_StopStatusRefresh()
  self:_CancelSpineWidgetTest(true)
  self:_UnbindControls()
  self._SpineTestWidget = nil
  _SP.SPUtil.ShowMouseCursor(false, "SpineWidgetTest")
end

function c_UMG_SpineTest:_CancelSpineWidgetTest(bStopAnimation)
  self._SpineTestRunId = (self._SpineTestRunId or 0) + 1
  self._SpineTestRunning = false
  if self._SpineTestTimerHandle and self.ViewModel then
    self.ViewModel:ClearTimer(self._SpineTestTimerHandle)
  end
  self._SpineTestTimerHandle = nil
  if bStopAnimation and self._SpineTestWidget then
    self._SpineTestWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self._SpineTestWidget:StopAnimation()
    self._PlaybackState = "STOPPED"
  end
end

function c_UMG_SpineTest:_LogResult(bPassed, Message, ...)
  local FormattedMessage = string.format(Message, ...)
  if bPassed then
    self._SpineTestPassed = self._SpineTestPassed + 1
    self:_RecordAction("PASS", FormattedMessage)
  else
    self._SpineTestFailed = self._SpineTestFailed + 1
    self:_RecordAction("FAIL", FormattedMessage, true)
  end
  return bPassed
end

function c_UMG_SpineTest:_FinishSpineWidgetTest()
  self._SpineTestRunning = false
  self._SpineTestTimerHandle = nil
  if self._SpineTestWidget then
    self._SpineTestWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self._SpineTestWidget:StopAnimation()
    self._PlaybackState = "STOPPED"
  end
  local bPassed = 0 == self._SpineTestFailed
  local Status = bPassed and "PASS" or "FAIL"
  local Message = string.format("%s %s summary: passed=%d failed=%d; widget stopped at Setup Pose", LOG_PREFIX, Status, self._SpineTestPassed, self._SpineTestFailed)
  self:_RecordAction(Status, Message, not bPassed)
  self:_RefreshStatus()
end

function c_UMG_SpineTest:_GetWidget(WidgetName)
  return self.WidgetBP and self.WidgetBP[WidgetName] or nil
end

function c_UMG_SpineTest:_SetText(WidgetName, Value)
  local Widget = self:_GetWidget(WidgetName)
  if Widget then
    Widget:SetText(Value)
  end
end

function c_UMG_SpineTest:_RecordAction(Status, Message, bError)
  local Line = string.format("%-5s  %s", Status, Message)
  table.insert(self._ActionLog, 1, Line)
  while #self._ActionLog > MAX_ACTION_LOG_LINES do
    table.remove(self._ActionLog)
  end
  local LogLine = string.format("%s %s", LOG_PREFIX, Line)
  if bError then
    _SP.Logger.LogError(LogLine)
  else
    _SP.Logger.Log(LogLine)
  end
  self:_SetText("Text_Status", string.format("STATUS  %s  |  %s", Status, Message))
  self:_RefreshActionLog()
end

function c_UMG_SpineTest:_RefreshActionLog()
  if 0 == #self._ActionLog then
    self:_SetText("Text_EventLog", "No actions yet.")
  else
    self:_SetText("Text_EventLog", table.concat(self._ActionLog, "\n"))
  end
end

function c_UMG_SpineTest:_BindControls()
  if #self._ControlDelegateHandles > 0 then
    return
  end
  for WidgetName, HandlerName in pairs(BUTTON_HANDLERS) do
    local Button = self:_GetWidget(WidgetName)
    local Handler = self[HandlerName]
    if Button and type(Handler) == "function" then
      local Handle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Button.OnClicked, self, Handler)
      if Handle then
        self._ControlDelegateHandles[#self._ControlDelegateHandles + 1] = Handle
      end
    end
  end
end

function c_UMG_SpineTest:_UnbindControls()
  for _, Handle in ipairs(self._ControlDelegateHandles) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
  end
  self._ControlDelegateHandles = {}
end

function c_UMG_SpineTest:_PopulateCombo(WidgetName, Values)
  local Combo = self:_GetWidget(WidgetName)
  if not Combo then
    return nil
  end
  local Previous = tostring(Combo:GetSelectedOption() or "")
  Combo:ClearOptions()
  local First
  local bPreviousExists = false
  for Index = 1, Values:Length() do
    local Value = tostring(Values:Get(Index) or "")
    if "" ~= Value then
      First = First or Value
      bPreviousExists = bPreviousExists or Value == Previous
      Combo:AddOption(Value)
    end
  end
  local Selected = bPreviousExists and Previous or First
  if Selected then
    Combo:SetSelectedOption(Selected)
  end
  return Selected
end

function c_UMG_SpineTest:_PopulateSelectors()
  if not self._SpineTestWidget then
    return
  end
  local Animations = UE.TArray("")
  self._SpineTestWidget:GetAnimations(Animations)
  self._SpineTestAnimationName = self:_PopulateCombo("Combo_Animation", Animations)
  local Skins = UE.TArray("")
  self._SpineTestWidget:GetSkins(Skins)
  self:_PopulateCombo("Combo_Skin", Skins)
end

function c_UMG_SpineTest:_GetSelectedAnimation()
  local Combo = self:_GetWidget("Combo_Animation")
  local Value = Combo and tostring(Combo:GetSelectedOption() or "") or ""
  if "" == Value then
    Value = self._SpineTestAnimationName or ""
  end
  return "" ~= Value and Value or nil
end

function c_UMG_SpineTest:_GetSelectedSkin()
  local Combo = self:_GetWidget("Combo_Skin")
  local Value = Combo and tostring(Combo:GetSelectedOption() or "") or ""
  return "" ~= Value and Value or nil
end

function c_UMG_SpineTest:_GetInputText(WidgetName)
  local Widget = self:_GetWidget(WidgetName)
  return Widget and tostring(Widget:GetText() or "") or ""
end

function c_UMG_SpineTest:_GetNumber(WidgetName, DefaultValue)
  local Value = tonumber(self:_GetInputText(WidgetName))
  return nil ~= Value and Value or DefaultValue
end

function c_UMG_SpineTest:_GetTrackIndex()
  return math.max(0, math.floor(self:_GetNumber("Input_TrackIndex", 0)))
end

function c_UMG_SpineTest:_GetLoop()
  local CheckBox = self:_GetWidget("CheckBox_Loop")
  return nil == CheckBox or CheckBox:IsChecked()
end

function c_UMG_SpineTest:_StopStatusRefresh()
  if self._StatusTimerHandle and self.ViewModel then
    self.ViewModel:ClearTimer(self._StatusTimerHandle)
  end
  self._StatusTimerHandle = nil
end

function c_UMG_SpineTest:_ScheduleStatusRefresh()
  if self._SpineTestShown and self.ViewModel and not self._StatusTimerHandle then
    self._StatusTimerHandle = self.ViewModel:StartTimer_Callback(STATUS_REFRESH_DELAY, self, self._OnStatusRefresh, {})
  end
end

function c_UMG_SpineTest:_OnStatusRefresh()
  self._StatusTimerHandle = nil
  if not self._SpineTestShown then
    return
  end
  self:_RefreshStatus()
  self:_ScheduleStatusRefresh()
end

function c_UMG_SpineTest:_RefreshStatus()
  local Spine = self._SpineTestWidget
  if not Spine then
    self:_SetText("Text_TrackState", "TRACK  SpineWidget_21 unavailable")
    return
  end
  local TrackIndex = self:_GetTrackIndex()
  local TrackDescription = "No active animation"
  if self._PlaybackState ~= "STOPPED" then
    local Entry = Spine:GetCurrent(TrackIndex)
    if Entry and Entry:isValidAnimation() then
      TrackDescription = string.format("%s  |  time %.3f  |  duration %.3f", tostring(Entry:getAnimationName()), Entry:GetTrackTime(), Entry:getAnimationDuration())
    end
  end
  self:_SetText("Text_TrackState", string.format([[
TRACK %d  %s
STATE %s  |  speed %.2f  |  physics %.2f  |  scale (%.2f, %.2f)]], TrackIndex, TrackDescription, self._PlaybackState, Spine:GetTimeScale(), Spine:GetPhysicsTimeScale(), Spine:GetScaleX(), Spine:GetScaleY()))
end

function c_UMG_SpineTest:_PreviewArray(Values, MaxItems)
  local Result = {}
  for Index = 1, math.min(Values:Length(), MaxItems or 6) do
    Result[#Result + 1] = tostring(Values:Get(Index))
  end
  if Values:Length() > #Result then
    Result[#Result + 1] = string.format("...(+%d)", Values:Length() - #Result)
  end
  return table.concat(Result, ", ")
end

function c_UMG_SpineTest:_ScheduleSpineWidgetTest(Callback, ...)
  if not self._SpineTestRunning or not self.ViewModel then
    return
  end
  local Params = {
    self._SpineTestRunId,
    ...
  }
  self._SpineTestTimerHandle = self.ViewModel:StartTimer_Callback(TEST_DELAY, self, Callback, Params)
end

function c_UMG_SpineTest:_BeginTimerCallback(RunId)
  self._SpineTestTimerHandle = nil
  return self._SpineTestRunning and self._SpineTestRunId == RunId
end

function c_UMG_SpineTest:_GetTrackTime()
  if not self._SpineTestWidget then
    return nil
  end
  local Entry = self._SpineTestWidget:GetCurrent(0)
  if not Entry or not Entry:isValidAnimation() then
    return nil
  end
  return Entry:GetTrackTime()
end

function c_UMG_SpineTest:_RequireTrackTime(StageName)
  local TrackTime = self:_GetTrackTime()
  if nil ~= TrackTime then
    return TrackTime
  end
  self:_LogResult(false, "%s: Track 0 has no valid animation", StageName)
  self:_FinishSpineWidgetTest()
  return nil
end

function c_UMG_SpineTest:_StartSpineWidgetTest()
  self:_CancelSpineWidgetTest(false)
  self._SpineTestPassed = 0
  self._SpineTestFailed = 0
  self._SpineTestRunning = true
  self._SpineTestAnimationName = nil
  self._SpineTestWidget = self.WidgetBP and self.WidgetBP.SpineWidget_21 or nil
  if not self._SpineTestWidget then
    self:_LogResult(false, "SpineWidget_21 was not found")
    self:_FinishSpineWidgetTest()
    return
  end
  local Animations = UE.TArray("")
  self._SpineTestWidget:GetAnimations(Animations)
  for Index = 1, Animations:Length() do
    local AnimationName = Animations:Get(Index)
    if AnimationName and "" ~= AnimationName then
      self._SpineTestAnimationName = AnimationName
      break
    end
  end
  if not self._SpineTestAnimationName then
    self:_LogResult(false, "GetAnimations returned no valid animation")
    self:_FinishSpineWidgetTest()
    return
  end
  self:_LogResult(true, "selected animation '%s'", self._SpineTestAnimationName)
  self._SpineTestWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self._SpineTestWidget:SetTimeScale(1.0)
  self._SpineTestWidget:StopAnimation()
  local Entry = self._SpineTestWidget:SetAnimation(0, self._SpineTestAnimationName, true)
  self._PlaybackState = "PLAYING"
  if not self:_LogResult(Entry and Entry:isValidAnimation(), "SetAnimation created Track 0") then
    self:_FinishSpineWidgetTest()
    return
  end
  local StartTime = self:_RequireTrackTime("auto advance start")
  if nil ~= StartTime then
    self:_ScheduleSpineWidgetTest(self._AfterAutoAdvance, StartTime)
  end
end

function c_UMG_SpineTest:_AfterAutoAdvance(RunId, StartTime)
  if not self:_BeginTimerCallback(RunId) then
    return
  end
  local CurrentTime = self:_RequireTrackTime("auto advance")
  if nil == CurrentTime then
    return
  end
  self:_LogResult(CurrentTime > StartTime + TIME_TOLERANCE, "Slate Tick advanced TrackTime %.3f -> %.3f without manual Tick", StartTime, CurrentTime)
  self._SpineTestWidget:PauseAnimation()
  self._PlaybackState = "PAUSED"
  local PauseTime = self:_RequireTrackTime("pause start")
  if nil ~= PauseTime then
    self:_ScheduleSpineWidgetTest(self._AfterPause, PauseTime)
  end
end

function c_UMG_SpineTest:_AfterPause(RunId, PauseTime)
  if not self:_BeginTimerCallback(RunId) then
    return
  end
  local CurrentTime = self:_RequireTrackTime("pause")
  if nil == CurrentTime then
    return
  end
  self:_LogResult(math.abs(CurrentTime - PauseTime) <= TIME_TOLERANCE, "PauseAnimation held TrackTime %.3f -> %.3f", PauseTime, CurrentTime)
  local Entry = self._SpineTestWidget:SetAnimation(0, self._SpineTestAnimationName, true)
  if not self:_LogResult(Entry and Entry:isValidAnimation(), "SetAnimation replaced Track 0 while paused without resuming") then
    self:_FinishSpineWidgetTest()
    return
  end
  local SetWhilePausedTime = self:_RequireTrackTime("SetAnimation while paused start")
  if nil ~= SetWhilePausedTime then
    self:_ScheduleSpineWidgetTest(self._AfterSetWhilePaused, SetWhilePausedTime)
  end
end

function c_UMG_SpineTest:_AfterSetWhilePaused(RunId, StartTime)
  if not self:_BeginTimerCallback(RunId) then
    return
  end
  local CurrentTime = self:_RequireTrackTime("SetAnimation while paused")
  if nil == CurrentTime then
    return
  end
  self:_LogResult(math.abs(CurrentTime - StartTime) <= TIME_TOLERANCE, "SetAnimation preserved paused state %.3f -> %.3f", StartTime, CurrentTime)
  local Entry = self._SpineTestWidget:AddAnimation(0, self._SpineTestAnimationName, true, 0.0)
  if not self:_LogResult(Entry and Entry:isValidAnimation(), "AddAnimation queued while paused without resuming") then
    self:_FinishSpineWidgetTest()
    return
  end
  local AddWhilePausedTime = self:_RequireTrackTime("AddAnimation while paused start")
  if nil ~= AddWhilePausedTime then
    self:_ScheduleSpineWidgetTest(self._AfterAddWhilePaused, AddWhilePausedTime)
  end
end

function c_UMG_SpineTest:_AfterAddWhilePaused(RunId, StartTime)
  if not self:_BeginTimerCallback(RunId) then
    return
  end
  local CurrentTime = self:_RequireTrackTime("AddAnimation while paused")
  if nil == CurrentTime then
    return
  end
  self:_LogResult(math.abs(CurrentTime - StartTime) <= TIME_TOLERANCE, "AddAnimation preserved paused state %.3f -> %.3f", StartTime, CurrentTime)
  self._SpineTestWidget:ResumeAnimation()
  self._PlaybackState = "PLAYING"
  local ResumeTime = self:_RequireTrackTime("resume start")
  if nil ~= ResumeTime then
    self:_ScheduleSpineWidgetTest(self._AfterResume, ResumeTime)
  end
end

function c_UMG_SpineTest:_AfterResume(RunId, ResumeTime)
  if not self:_BeginTimerCallback(RunId) then
    return
  end
  local CurrentTime = self:_RequireTrackTime("resume")
  if nil == CurrentTime then
    return
  end
  self:_LogResult(CurrentTime > ResumeTime + TIME_TOLERANCE, "ResumeAnimation continued TrackTime %.3f -> %.3f", ResumeTime, CurrentTime)
  self._SpineTestWidget:StopAnimation()
  self._PlaybackState = "STOPPED"
  local StoppedEntry = self._SpineTestWidget:GetCurrent(0)
  self:_LogResult(not StoppedEntry or not StoppedEntry:isValidAnimation(), "StopAnimation cleared Track 0 and restored Setup Pose")
  local Entry = self._SpineTestWidget:SetAnimation(0, self._SpineTestAnimationName, true)
  self._PlaybackState = "PLAYING"
  if not self:_LogResult(Entry and Entry:isValidAnimation(), "SetAnimation created Track 0 after Stop") then
    self:_FinishSpineWidgetTest()
    return
  end
  local RestartTime = self:_RequireTrackTime("SetAnimation after Stop start")
  if nil ~= RestartTime then
    self:_ScheduleSpineWidgetTest(self._AfterSetAnimationRestart, RestartTime)
  end
end

function c_UMG_SpineTest:_AfterSetAnimationRestart(RunId, StartTime)
  if not self:_BeginTimerCallback(RunId) then
    return
  end
  local CurrentTime = self:_RequireTrackTime("SetAnimation after Stop")
  if nil == CurrentTime then
    return
  end
  self:_LogResult(CurrentTime > StartTime + TIME_TOLERANCE, "SetAnimation after Stop auto-resumed %.3f -> %.3f", StartTime, CurrentTime)
  self._SpineTestWidget:StopAnimation()
  self._PlaybackState = "STOPPED"
  local Entry = self._SpineTestWidget:AddAnimation(0, self._SpineTestAnimationName, true, 0.0)
  self._PlaybackState = "PLAYING"
  if not self:_LogResult(Entry and Entry:isValidAnimation(), "AddAnimation created Track 0 after Stop") then
    self:_FinishSpineWidgetTest()
    return
  end
  local AddStartTime = self:_RequireTrackTime("AddAnimation after Stop start")
  if nil ~= AddStartTime then
    self:_ScheduleSpineWidgetTest(self._AfterAddAnimationRestart, AddStartTime)
  end
end

function c_UMG_SpineTest:_AfterAddAnimationRestart(RunId, StartTime)
  if not self:_BeginTimerCallback(RunId) then
    return
  end
  local CurrentTime = self:_RequireTrackTime("AddAnimation after Stop")
  if nil == CurrentTime then
    return
  end
  self:_LogResult(CurrentTime > StartTime + TIME_TOLERANCE, "AddAnimation after Stop auto-resumed %.3f -> %.3f", StartTime, CurrentTime)
  local HiddenStartTime = CurrentTime
  self._SpineTestWidget:SetVisibility(UE.ESlateVisibility.Hidden)
  self._PlaybackState = "HIDDEN"
  self:_ScheduleSpineWidgetTest(self._AfterHidden, HiddenStartTime)
end

function c_UMG_SpineTest:_AfterHidden(RunId, HiddenStartTime)
  if not self:_BeginTimerCallback(RunId) then
    return
  end
  local CurrentTime = self:_RequireTrackTime("Hidden")
  if nil == CurrentTime then
    return
  end
  self:_LogResult(math.abs(CurrentTime - HiddenStartTime) <= TIME_TOLERANCE, "Hidden held TrackTime %.3f -> %.3f", HiddenStartTime, CurrentTime)
  self._SpineTestWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self._PlaybackState = "PLAYING"
  local VisibleStartTime = self:_RequireTrackTime("visible resume start")
  if nil ~= VisibleStartTime then
    self:_ScheduleSpineWidgetTest(self._AfterVisible, VisibleStartTime)
  end
end

function c_UMG_SpineTest:_AfterVisible(RunId, VisibleStartTime)
  if not self:_BeginTimerCallback(RunId) then
    return
  end
  local CurrentTime = self:_RequireTrackTime("visible resume")
  if nil == CurrentTime then
    return
  end
  self:_LogResult(CurrentTime > VisibleStartTime + TIME_TOLERANCE, "visibility restore continued TrackTime %.3f -> %.3f", VisibleStartTime, CurrentTime)
  self._SpineTestWidget:SetAutoPlay(false)
  self._PlaybackState = "AUTO OFF"
  local AutoPlayOffTime = self:_RequireTrackTime("SetAutoPlay(false) start")
  if nil ~= AutoPlayOffTime then
    self:_ScheduleSpineWidgetTest(self._AfterAutoPlayOff, AutoPlayOffTime)
  end
end

function c_UMG_SpineTest:_AfterAutoPlayOff(RunId, StartTime)
  if not self:_BeginTimerCallback(RunId) then
    return
  end
  local CurrentTime = self:_RequireTrackTime("SetAutoPlay(false)")
  if nil == CurrentTime then
    return
  end
  self:_LogResult(math.abs(CurrentTime - StartTime) <= TIME_TOLERANCE, "SetAutoPlay(false) held TrackTime %.3f -> %.3f", StartTime, CurrentTime)
  self._SpineTestWidget:SetAutoPlay(true)
  self._PlaybackState = "PLAYING"
  local AutoPlayOnTime = self:_RequireTrackTime("SetAutoPlay(true) start")
  if nil ~= AutoPlayOnTime then
    self:_ScheduleSpineWidgetTest(self._AfterAutoPlayOn, AutoPlayOnTime)
  end
end

function c_UMG_SpineTest:_AfterAutoPlayOn(RunId, StartTime)
  if not self:_BeginTimerCallback(RunId) then
    return
  end
  local CurrentTime = self:_RequireTrackTime("SetAutoPlay(true)")
  if nil == CurrentTime then
    return
  end
  self:_LogResult(CurrentTime > StartTime + TIME_TOLERANCE, "SetAutoPlay(true) resumed TrackTime %.3f -> %.3f", StartTime, CurrentTime)
  self:_FinishSpineWidgetTest()
end

function c_UMG_SpineTest:_OnRunRegressionClicked(_DelegateId)
  self._ActionLog = {}
  self:_RefreshActionLog()
  self:_StartSpineWidgetTest()
end

function c_UMG_SpineTest:_OnCancelRegressionClicked(_DelegateId)
  self:_CancelSpineWidgetTest(true)
  self:_RecordAction("CANCEL", "Automated regression cancelled; widget stopped at Setup Pose")
  self:_RefreshStatus()
end

function c_UMG_SpineTest:_OnSetAnimationClicked(_DelegateId)
  local AnimationName = self:_GetSelectedAnimation()
  if not self._SpineTestWidget or not AnimationName then
    self:_RecordAction("FAIL", "SetAnimation requires a valid animation", true)
    return
  end
  local TrackIndex = self:_GetTrackIndex()
  local Entry = self._SpineTestWidget:SetAnimation(TrackIndex, AnimationName, self:_GetLoop())
  local bValid = Entry and Entry:isValidAnimation()
  if bValid and self._PlaybackState == "STOPPED" then
    self._PlaybackState = "PLAYING"
  end
  self:_RecordAction(bValid and "OK" or "FAIL", string.format("SetAnimation track=%d animation=%s loop=%s", TrackIndex, AnimationName, tostring(self:_GetLoop())), not bValid)
  self:_RefreshStatus()
end

function c_UMG_SpineTest:_OnAddAnimationClicked(_DelegateId)
  local AnimationName = self:_GetSelectedAnimation()
  if not self._SpineTestWidget or not AnimationName then
    self:_RecordAction("FAIL", "AddAnimation requires a valid animation", true)
    return
  end
  local TrackIndex = self:_GetTrackIndex()
  local Delay = self:_GetNumber("Input_Delay", 0)
  local Entry = self._SpineTestWidget:AddAnimation(TrackIndex, AnimationName, self:_GetLoop(), Delay)
  local bValid = Entry and Entry:isValidAnimation()
  if bValid and self._PlaybackState == "STOPPED" then
    self._PlaybackState = "PLAYING"
  end
  self:_RecordAction(bValid and "OK" or "FAIL", string.format("AddAnimation track=%d animation=%s delay=%.2f", TrackIndex, AnimationName, Delay), not bValid)
  self:_RefreshStatus()
end

function c_UMG_SpineTest:_OnPauseClicked(_DelegateId)
  if self._SpineTestWidget then
    self._SpineTestWidget:PauseAnimation()
    self._PlaybackState = "PAUSED"
    self:_RecordAction("OK", "PauseAnimation")
    self:_RefreshStatus()
  end
end

function c_UMG_SpineTest:_OnResumeClicked(_DelegateId)
  if self._SpineTestWidget then
    self._SpineTestWidget:ResumeAnimation()
    self._PlaybackState = "PLAYING"
    self:_RecordAction("OK", "ResumeAnimation")
    self:_RefreshStatus()
  end
end

function c_UMG_SpineTest:_OnStopClicked(_DelegateId)
  if self._SpineTestWidget then
    self._SpineTestWidget:StopAnimation()
    self._PlaybackState = "STOPPED"
    self:_RecordAction("OK", "StopAnimation cleared tracks and restored Setup Pose")
    self:_RefreshStatus()
  end
end

function c_UMG_SpineTest:_OnSetEmptyClicked(_DelegateId)
  if not self._SpineTestWidget then
    return
  end
  local TrackIndex = self:_GetTrackIndex()
  local MixDuration = self:_GetNumber("Input_MixDuration", 0)
  local Entry = self._SpineTestWidget:SetEmptyAnimation(TrackIndex, MixDuration)
  local bValid = Entry and Entry:isValidAnimation()
  self:_RecordAction(bValid and "OK" or "FAIL", string.format("SetEmptyAnimation track=%d mix=%.2f", TrackIndex, MixDuration), not bValid)
end

function c_UMG_SpineTest:_OnAddEmptyClicked(_DelegateId)
  if not self._SpineTestWidget then
    return
  end
  local TrackIndex = self:_GetTrackIndex()
  local MixDuration = self:_GetNumber("Input_MixDuration", 0)
  local Delay = self:_GetNumber("Input_Delay", 0)
  local Entry = self._SpineTestWidget:AddEmptyAnimation(TrackIndex, MixDuration, Delay)
  local bValid = Entry and Entry:isValidAnimation()
  self:_RecordAction(bValid and "OK" or "FAIL", string.format("AddEmptyAnimation track=%d mix=%.2f delay=%.2f", TrackIndex, MixDuration, Delay), not bValid)
end

function c_UMG_SpineTest:_OnClearTrackClicked(_DelegateId)
  if self._SpineTestWidget then
    local TrackIndex = self:_GetTrackIndex()
    self._SpineTestWidget:ClearTrack(TrackIndex)
    self._PlaybackState = "STOPPED"
    self:_RecordAction("OK", string.format("ClearTrack %d", TrackIndex))
    self:_RefreshStatus()
  end
end

function c_UMG_SpineTest:_OnClearTracksClicked(_DelegateId)
  if self._SpineTestWidget then
    self._SpineTestWidget:ClearTracks()
    self._PlaybackState = "STOPPED"
    self:_RecordAction("OK", "ClearTracks")
    self:_RefreshStatus()
  end
end

function c_UMG_SpineTest:_OnSetupPoseClicked(_DelegateId)
  if self._SpineTestWidget then
    self._SpineTestWidget:StopAnimation()
    self._SpineTestWidget:SetToSetupPose()
    self._SpineTestWidget:UpdateWorldTransform()
    self._PlaybackState = "STOPPED"
    self:_RecordAction("OK", "SetToSetupPose + UpdateWorldTransform")
    self:_RefreshStatus()
  end
end

function c_UMG_SpineTest:_OnHideClicked(_DelegateId)
  if self._SpineTestWidget then
    self._PlaybackStateBeforeHidden = self._PlaybackState
    self._SpineTestWidget:SetVisibility(UE.ESlateVisibility.Hidden)
    self._PlaybackState = "HIDDEN"
    self:_RecordAction("OK", "SpineWidget visibility set to Hidden")
    self:_RefreshStatus()
  end
end

function c_UMG_SpineTest:_OnShowClicked(_DelegateId)
  if self._SpineTestWidget then
    self._SpineTestWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self._PlaybackState = self._PlaybackStateBeforeHidden or "PLAYING"
    self._PlaybackStateBeforeHidden = nil
    self:_RecordAction("OK", "SpineWidget visibility restored")
    self:_RefreshStatus()
  end
end

function c_UMG_SpineTest:_OnApplyPlaybackClicked(_DelegateId)
  if self._SpineTestWidget then
    local PlaybackTime = math.max(0, self:_GetNumber("Input_PlaybackTime", 0))
    self._SpineTestWidget:SetPlaybackTime(PlaybackTime, true)
    self:_RecordAction("OK", string.format("SetPlaybackTime %.3f", PlaybackTime))
    self:_RefreshStatus()
  end
end

function c_UMG_SpineTest:_OnApplyTimeScaleClicked(_DelegateId)
  if self._SpineTestWidget then
    local TimeScale = self:_GetNumber("Input_TimeScale", 1)
    self._SpineTestWidget:SetTimeScale(TimeScale)
    self:_RecordAction("OK", string.format("SetTimeScale %.3f", TimeScale))
    self:_RefreshStatus()
  end
end

function c_UMG_SpineTest:_OnApplyPhysicsScaleClicked(_DelegateId)
  if self._SpineTestWidget then
    local TimeScale = self:_GetNumber("Input_PhysicsTimeScale", 1)
    self._SpineTestWidget:SetPhysicsTimeScale(TimeScale)
    self:_RecordAction("OK", string.format("SetPhysicsTimeScale %.3f", TimeScale))
    self:_RefreshStatus()
  end
end

function c_UMG_SpineTest:_OnSetScaleClicked(_DelegateId)
  if self._SpineTestWidget then
    local ScaleX = self:_GetNumber("Input_ScaleX", 1)
    local ScaleY = self:_GetNumber("Input_ScaleY", 1)
    self._SpineTestWidget:SetScaleX(ScaleX)
    self._SpineTestWidget:SetScaleY(ScaleY)
    self:_RecordAction("OK", string.format("SetScaleX/Y %.3f, %.3f", ScaleX, ScaleY))
    self:_RefreshStatus()
  end
end

function c_UMG_SpineTest:_OnSetSkinClicked(_DelegateId)
  local SkinName = self:_GetSelectedSkin()
  if not self._SpineTestWidget or not SkinName then
    self:_RecordAction("FAIL", "SetSkin requires a selected skin", true)
    return
  end
  local bSuccess = self._SpineTestWidget:SetSkin(SkinName)
  self:_RecordAction(bSuccess and "OK" or "FAIL", string.format("SetSkin %s (HasSkin=%s)", SkinName, tostring(self._SpineTestWidget:HasSkin(SkinName))), not bSuccess)
end

function c_UMG_SpineTest:_OnSetSkinsClicked(_DelegateId)
  local SkinName = self:_GetSelectedSkin()
  if not self._SpineTestWidget or not SkinName then
    self:_RecordAction("FAIL", "SetSkins requires a selected skin", true)
    return
  end
  local SkinNames = UE.TArray("")
  SkinNames:Add(SkinName)
  local bSuccess = self._SpineTestWidget:SetSkins(SkinNames)
  self:_RecordAction(bSuccess and "OK" or "FAIL", string.format("SetSkins [%s]", SkinName), not bSuccess)
end

function c_UMG_SpineTest:_OnSetAttachmentClicked(_DelegateId)
  if not self._SpineTestWidget then
    return
  end
  local SlotName = self:_GetInputText("Input_SlotName")
  local AttachmentName = self:_GetInputText("Input_AttachmentName")
  local bSuccess = "" ~= SlotName and self._SpineTestWidget:SetAttachment(SlotName, AttachmentName)
  self:_RecordAction(bSuccess and "OK" or "FAIL", string.format("SetAttachment slot=%s attachment=%s", SlotName, AttachmentName), not bSuccess)
end

function c_UMG_SpineTest:_OnClearAttachmentClicked(_DelegateId)
  if not self._SpineTestWidget then
    return
  end
  local SlotName = self:_GetInputText("Input_SlotName")
  local bSuccess = "" ~= SlotName and self._SpineTestWidget:SetAttachment(SlotName, "")
  self:_RecordAction(bSuccess and "OK" or "FAIL", string.format("Clear attachment for slot=%s", SlotName), not bSuccess)
end

function c_UMG_SpineTest:_OnBonesPoseClicked(_DelegateId)
  if self._SpineTestWidget then
    self._SpineTestWidget:PauseAnimation()
    self._SpineTestWidget:SetBonesToSetupPose()
    self._SpineTestWidget:UpdateWorldTransform()
    self._PlaybackState = "PAUSED"
    self:_RecordAction("OK", "SetBonesToSetupPose + UpdateWorldTransform")
  end
end

function c_UMG_SpineTest:_OnSlotsPoseClicked(_DelegateId)
  if self._SpineTestWidget then
    self._SpineTestWidget:PauseAnimation()
    self._SpineTestWidget:SetSlotsToSetupPose()
    self._SpineTestWidget:UpdateWorldTransform()
    self._PlaybackState = "PAUSED"
    self:_RecordAction("OK", "SetSlotsToSetupPose + UpdateWorldTransform")
  end
end

function c_UMG_SpineTest:_OnUpdateWorldClicked(_DelegateId)
  if self._SpineTestWidget then
    self._SpineTestWidget:UpdateWorldTransform()
    self:_RecordAction("OK", "UpdateWorldTransform")
  end
end

function c_UMG_SpineTest:_OnQueryBoneClicked(_DelegateId)
  if not self._SpineTestWidget then
    return
  end
  local BoneName = self:_GetInputText("Input_BoneName")
  local bExists = "" ~= BoneName and self._SpineTestWidget:HasBone(BoneName)
  local Detail = bExists and tostring(self._SpineTestWidget:GetBoneTransform(BoneName)) or "not found"
  self:_RecordAction(bExists and "OK" or "FAIL", string.format("GetBoneTransform %s: %s", BoneName, Detail), not bExists)
end

function c_UMG_SpineTest:_OnSetSlotColorClicked(_DelegateId)
  if not self._SpineTestWidget then
    return
  end
  local SlotName = self:_GetInputText("Input_SlotName")
  local bExists = "" ~= SlotName and self._SpineTestWidget:HasSlot(SlotName)
  if bExists then
    local function ByteValue(InputName)
      return math.max(0, math.min(255, math.floor(self:_GetNumber(InputName, 255))))
    end
    
    local R = ByteValue("Input_ColorR")
    local G = ByteValue("Input_ColorG")
    local B = ByteValue("Input_ColorB")
    local A = ByteValue("Input_ColorA")
    self._SpineTestWidget:SetSlotColor(SlotName, UE.FColor(R, G, B, A))
    self:_RecordAction("OK", string.format("SetSlotColor %s = (%d,%d,%d,%d)", SlotName, R, G, B, A))
  else
    self:_RecordAction("FAIL", string.format("HasSlot(%s) is false", SlotName), true)
  end
end

function c_UMG_SpineTest:_OnPhysicsTranslateClicked(_DelegateId)
  if self._SpineTestWidget then
    local X = self:_GetNumber("Input_PhysicsX", 0)
    local Y = self:_GetNumber("Input_PhysicsY", 0)
    self._SpineTestWidget:PhysicsTranslate(X, Y)
    self:_RecordAction("OK", string.format("PhysicsTranslate %.2f, %.2f", X, Y))
  end
end

function c_UMG_SpineTest:_OnPhysicsRotateClicked(_DelegateId)
  if self._SpineTestWidget then
    local X = self:_GetNumber("Input_PhysicsX", 0)
    local Y = self:_GetNumber("Input_PhysicsY", 0)
    local Degrees = self:_GetNumber("Input_PhysicsDegrees", 0)
    self._SpineTestWidget:PhysicsRotate(X, Y, Degrees)
    self:_RecordAction("OK", string.format("PhysicsRotate %.2f, %.2f, %.2f deg", X, Y, Degrees))
  end
end

function c_UMG_SpineTest:_OnResetPhysicsClicked(_DelegateId)
  if self._SpineTestWidget then
    self._SpineTestWidget:ResetPhysicsConstraints()
    self:_RecordAction("OK", "ResetPhysicsConstraints")
  end
end

function c_UMG_SpineTest:_OnAutoPlayOffClicked(_DelegateId)
  if self._SpineTestWidget then
    self._SpineTestWidget:SetAutoPlay(false)
    self._PlaybackState = "AUTO OFF"
    self:_RecordAction("OK", "SetAutoPlay(false)")
  end
end

function c_UMG_SpineTest:_OnAutoPlayOnClicked(_DelegateId)
  if self._SpineTestWidget then
    self._SpineTestWidget:SetAutoPlay(true)
    self._PlaybackState = "PLAYING"
    self:_RecordAction("OK", "SetAutoPlay(true)")
  end
end

function c_UMG_SpineTest:_OnManualTickClicked(_DelegateId)
  if self._SpineTestWidget then
    self._SpineTestWidget:Tick(0.016666666666666666, true)
    self:_RecordAction("OK", "Compatibility Tick advanced exactly 1/60 second")
    self:_RefreshStatus()
  end
end

function c_UMG_SpineTest:_OnDumpDataClicked(_DelegateId)
  if not self._SpineTestWidget then
    return
  end
  local Animations = UE.TArray("")
  local Skins = UE.TArray("")
  local Bones = UE.TArray("")
  local Slots = UE.TArray("")
  self._SpineTestWidget:GetAnimations(Animations)
  self._SpineTestWidget:GetSkins(Skins)
  self._SpineTestWidget:GetBones(Bones)
  self._SpineTestWidget:GetSlots(Slots)
  local AnimationName = self:_GetSelectedAnimation()
  if AnimationName then
    self:_RecordAction("QUERY", string.format("HasAnimation(%s)=%s duration=%.3f", AnimationName, tostring(self._SpineTestWidget:HasAnimation(AnimationName)), self._SpineTestWidget:GetAnimationDuration(AnimationName)))
  end
  self:_RecordAction("QUERY", string.format("Animations[%d] %s", Animations:Length(), self:_PreviewArray(Animations)))
  self:_RecordAction("QUERY", string.format("Skins[%d] %s", Skins:Length(), self:_PreviewArray(Skins)))
  self:_RecordAction("QUERY", string.format("Bones[%d] %s", Bones:Length(), self:_PreviewArray(Bones)))
  self:_RecordAction("QUERY", string.format("Slots[%d] %s", Slots:Length(), self:_PreviewArray(Slots)))
end

function c_UMG_SpineTest:_OnClearLogClicked(_DelegateId)
  self._ActionLog = {}
  self:_RefreshActionLog()
  self:_SetText("Text_Status", "STATUS  Ready")
  _SP.Logger.Log(LOG_PREFIX .. " ACTION LOG CLEARED")
end

return c_UMG_SpineTest
