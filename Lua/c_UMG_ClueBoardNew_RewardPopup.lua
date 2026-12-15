local c_UMG_ClueBoardNew_RewardPopup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local Trans_CaseTask = {
  RegionProgress_Prefix = 1755100041,
  RegionProgress_Prompt = 1755100042,
  RegionProgress_RewardNotClaimable = 1755100043,
  RegionProgress_RewardClaimable = 1755100044,
  RegionProgress_RewardClaimed = 1755100045
}

function c_UMG_ClueBoardNew_RewardPopup:OnInitialize()
  self.CaseWidgetTable = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/lt_CSM_CBN_CaseWidgetTable")
  self.CaseWidgetStyleApply = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/lt_CSM_CBN_CaseWidgetStyleApply")
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Close_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Close_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Close_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Close_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_Text_InputPrompt_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_Text_InputPrompt_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_Text_InputPrompt_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_Text_InputPrompt_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_Text_InputPrompt_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_Text_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_Text_InputPrompt_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_Text_InputPrompt_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_ClosePrompt_Text_Close_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_Text_Close_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_Common_ClosePrompt_Text_Close_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_Text_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_Text_Close_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_Text_Close_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_Text_Close_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_ClosePrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Progress_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Progress_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Prompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Prompt_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Prompt_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Prompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Prompt_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Prompt_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Prompt_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    InputPrompt_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    InputPrompt_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    InputPrompt_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    InputPrompt_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    InputPrompt_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    InputPrompt_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    InputPrompt_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    InputPrompt_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    InputPrompt_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    InputPrompt_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    InputPrompt_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Reward_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Reward_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Reward_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Reward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Reward_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Reward_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Reward_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UniFallView_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UniFallView_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UniFallView_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UniFallView_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_ClaimReward_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ClaimReward_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_ClaimReward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_ClaimReward_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_ClaimReward_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_GamePad_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_GamePad_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_GamePad_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_GamePad_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_GamePad_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Board_ScaleRoot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Board_ScaleRoot_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Board_ScaleRoot_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Board_ScaleRoot_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Board_Panel_MainStage_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Board_Panel_MainStage_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Board_Panel_MainStage_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Board_Panel_MainStage_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Board_Img_BoardSelect_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Board_Img_BoardSelect_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Board_Img_BoardSelect_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Board_Img_BoardSelect_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Board_Img_BoardSelect_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Board_Img_BoardSelect_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Board_Img_BoardBg_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Board_Img_BoardBg_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Board_Img_BoardBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Board_Img_BoardBg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Board_Img_BoardBg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Board_Img_BoardBg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Board_Switcher_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Board_Switcher_Content_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Board_Switcher_Content_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Board_Switcher_Content_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Board_Switcher_Content_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Board_Slot_Main_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Board_Slot_Main_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Board_Slot_Main_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Board_Slot_Main_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Board_Img_Side_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Board_Img_Side_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Board_Img_Side_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Board_Img_Side_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Board_Img_Side_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Board_Img_Side_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Board_Img_Deduction_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Board_Img_Deduction_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Board_Img_Deduction_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Board_Img_Deduction_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Board_Img_Deduction_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Board_Img_Deduction_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Board_Img_Region_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Board_Img_Region_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Board_Img_Region_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Board_Img_Region_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Board_Img_Region_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Board_Img_Region_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Board_Switcher_Complete_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Board_Switcher_Complete_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Board_Switcher_Complete_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Board_Switcher_Complete_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Board_Switcher_Complete_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Board_Img_BoardHover_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Board_Img_BoardHover_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Board_Img_BoardHover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Board_Img_BoardHover_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Board_Img_BoardHover_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Board_Img_BoardHover_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Board_PlayTag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Board_PlayTag_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Board_PlayTag_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Board_PlayTag_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Board_Img_PlayTag_Icon_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Board_Img_PlayTag_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Board_Img_PlayTag_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Board_Img_PlayTag_Icon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Board_Img_PlayTag_Icon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Board_Img_PlayTag_Icon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Board_Panel_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Board_Panel_Title_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Board_Panel_Title_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Board_Panel_Title_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Board_Img_Title_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Board_Img_Title_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Board_Img_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Board_Img_Title_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Board_Img_Title_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Board_Img_Title_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Board_Switcher_TitleState_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Board_Switcher_TitleState_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Board_Switcher_TitleState_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Board_Switcher_TitleState_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Board_Switcher_TitleState_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Board_SPTxt_BoardTitleSelect_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Board_SPTxt_BoardTitleSelect_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_Common_Board_SPTxt_BoardTitleSelect_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Board_SPTxt_BoardTitleSelect_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Board_SPTxt_BoardTitleSelect_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Board_SPTxt_BoardTitleSelect_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Board_SPTxt_BoardTitleSelect_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Board_SPTxt_BoardTitleUnselect_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Board_SPTxt_BoardTitleUnselect_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_Common_Board_SPTxt_BoardTitleUnselect_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Board_SPTxt_BoardTitleUnselect_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Board_SPTxt_BoardTitleUnselect_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Board_SPTxt_BoardTitleUnselect_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Board_SPTxt_BoardTitleUnselect_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Board_Slot_TitleDec_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Board_Slot_TitleDec_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Board_Slot_TitleDec_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Board_Slot_TitleDec_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Board_Img_DecoText_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Board_Img_DecoText_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Board_Img_DecoText_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Board_Img_DecoText_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Board_Img_DecoText_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Board_Img_DecoText_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Board_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Board_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Board_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Board_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Board_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Board_Img_PinLeft_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Board_Img_PinLeft_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Board_Img_PinLeft_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Board_Img_PinLeft_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Board_Img_PinLeft_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Board_Img_PinLeft_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Board_Img_PinRight_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Board_Img_PinRight_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Board_Img_PinRight_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Board_Img_PinRight_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Board_Img_PinRight_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Board_Img_PinRight_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Board_UMG_Common_RedDot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Board_UMG_Common_RedDot_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Board_UMG_Common_RedDot_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Board_UMG_Common_RedDot_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Board_Slot_RegionProg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Board_Slot_RegionProg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Board_Slot_RegionProg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Board_Slot_RegionProg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Board_Panel_RegionProg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Board_Panel_RegionProg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Board_Panel_RegionProg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Board_Panel_RegionProg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Board_Text_RegionProg_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Board_Text_RegionProg_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_Common_Board_Text_RegionProg_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Board_Text_RegionProg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Board_Text_RegionProg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Board_Text_RegionProg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Board_Text_RegionProg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Board_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Board_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Board_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Board_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  self.CaseModule = self:GetOtherSubModule("CaseModule")
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.CaseID = nil
  self.RewardPreviewData = {}
  self._EntryInitHandle = nil
  self._EntryReleasedHandle = nil
  self._ClaimRewardHandler = nil
  self.ItemShowDelegateIDs = {}
  self.EntryClickBindIDs = {}
  self._EntryInitHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView.BP_OnEntryInitialized, self, self._OnEntryInitialized)
  self._EntryReleasedHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView.BP_OnEntryReleased, self, self._OnEntryReleased)
end

function c_UMG_ClueBoardNew_RewardPopup:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self:_ClearItemBinds()
  if self._EntryInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._EntryInitHandle)
    self._EntryInitHandle = nil
  end
  if self._EntryReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._EntryReleasedHandle)
    self._EntryReleasedHandle = nil
  end
  self.CaseModule = nil
end

function c_UMG_ClueBoardNew_RewardPopup:OnShow()
  self.CaseID = self.ParentSubModule and self.ParentSubModule:GetCurrentCaseID() or 0
  if 0 == self.CaseID then
    return
  end
  self.RewardPreviewData = {}
  local caseSys = self:_GetCaseSystem()
  if caseSys then
    self._ClaimRewardHandler = caseSys.ParentSubModule.Delegate_ClaimReward:Register(self, self._OnClaimRewardSuccess)
  end
  self._InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self:_RefreshContent()
end

function c_UMG_ClueBoardNew_RewardPopup:OnHidden()
  if self._ClaimRewardHandler then
    local caseSys = self:_GetCaseSystem()
    if caseSys then
      caseSys.ParentSubModule.Delegate_ClaimReward:UnRegister(self._ClaimRewardHandler)
    end
    self._ClaimRewardHandler = nil
  end
  if self._InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self._InputDeviceChangedHandle)
    self._InputDeviceChangedHandle = nil
  end
  self.CaseID = nil
end

function c_UMG_ClueBoardNew_RewardPopup:BindEvent_Btn_Close_OnClicked()
  self.ViewModel:CloseWidget("UMG_ClueBoardNew_RewardPopup")
end

function c_UMG_ClueBoardNew_RewardPopup:BindEvent_Btn_ClaimReward_OnClicked()
  self:_TryClaimReward()
end

function c_UMG_ClueBoardNew_RewardPopup:BindEvent_Button_GamePad_OnClicked()
  self:_OnRewardEntryClicked(1)
end

function c_UMG_ClueBoardNew_RewardPopup:_CanClaimReward(caseObj)
  return nil ~= caseObj and not caseObj.RewardClaimed and caseObj:IsFinished()
end

function c_UMG_ClueBoardNew_RewardPopup:_TryClaimReward()
  if not self.CaseID then
    return
  end
  local caseSys = self:_GetCaseSystem()
  local caseObj = caseSys and caseSys:GetCaseData(self.CaseID)
  if not self:_CanClaimReward(caseObj) then
    return
  end
  caseSys:ReqClaimReward(self.CaseID)
end

function c_UMG_ClueBoardNew_RewardPopup:_RefreshContent()
  if not self.CaseID then
    return
  end
  local caseSys = self:_GetCaseSystem()
  local caseObj = caseSys and caseSys:GetCaseData(self.CaseID)
  if not caseObj then
    return
  end
  self._RewardClaimed = caseObj.RewardClaimed == true
  self._CanClaim = true == self:_CanClaimReward(caseObj)
  local caseBoardMain = self.ParentSubModule:GetSubModuleSystem("CaseBoardMain")
  if caseBoardMain then
    caseBoardMain:ApplyCommonBoardCaseNameTitle(self.WidgetBP.UMG_Common_Board, self.ViewModel, self.CaseID)
    caseBoardMain:ApplySwitcherContentFromCaseID(self.WidgetBP.UMG_Common_Board, self.CaseID, self.IconLoader, self)
  end
  self:_ApplyCaseWidgetStyle(caseObj)
  self:_HideBoardPlayTagAndDeco()
  local ml = _SP.MultiLanguageManager
  local progressPrefix = ml:GetLanguageTransData(Trans_CaseTask.RegionProgress_Prefix)
  local caseUICfg = caseObj.CaseUICfg
  if caseUICfg and caseUICfg.NameID then
    local caseName = ml:GetLanguageTransData(caseUICfg.NameID)
    local progressText = caseObj:GetOnBoardCaseProgressText()
    self:SetWidgetLuaBindingValue("Text_Progress_Text", string.format("%s %s %s", caseName, progressPrefix, progressText))
  end
  self:SetWidgetLuaBindingLocalizedText("Text_Prompt_Text", Trans_CaseTask.RegionProgress_Prompt)
  self:_ParseRewardShow(caseObj)
  self:_RefreshRewardStatusUI(caseObj)
  self:_RefreshGamepadClosePrompt()
  self:_RefreshGamepadInputPrompt()
  self:_RefreshRewardList()
end

function c_UMG_ClueBoardNew_RewardPopup:_RefreshGamepadClosePrompt()
  local dev = _SP.GameSettingSystem:GetCurrentInputDevice()
  local mlId = 1755100049
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_Text_Close_Text", mlId)
end

function c_UMG_ClueBoardNew_RewardPopup:_RefreshGamepadInputPrompt()
  local dev = _SP.GameSettingSystem:GetCurrentInputDevice()
  local isGamepad = 2 == dev
  local vis = isGamepad and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  local closeVis = isGamepad and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible
  self:SetWidgetLuaBindingValue("InputPrompt_Visibility", vis)
  self:SetWidgetLuaBindingValue("UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Visibility", vis)
  self:SetWidgetLuaBindingValue("UMG_Common_ClosePrompt_Text_Close_Visibility", closeVis)
  self:SetWidgetLuaBindingValue("UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Visibility", vis)
  if isGamepad then
    local mlId = not (not self._RewardClaimed and self._CanClaim) and 1000001025 or 1000001001
    self:SetWidgetLuaBindingLocalizedText("InputPrompt_WBPText", mlId)
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_WBPText", 1000001002)
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text", 1000002003)
  end
end

function c_UMG_ClueBoardNew_RewardPopup:OnInputDeviceChanged(DeviceType)
  if 2 == DeviceType then
    self:OnEnterGamepadOperation()
  else
    self:OnRemoveGamepadOperation()
  end
end

function c_UMG_ClueBoardNew_RewardPopup:OnEnterGamepadOperation()
  self:_RefreshGamepadInputPrompt()
end

function c_UMG_ClueBoardNew_RewardPopup:OnRemoveGamepadOperation()
  self:_RefreshGamepadInputPrompt()
end

function c_UMG_ClueBoardNew_RewardPopup:UpdateAwardItemUIData(Widget, State, ItemID, ItemCount)
  if not (Widget and ItemID) or ItemID <= 0 then
    return
  end
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_2K, ItemID, ItemCount or 0, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Comsumables, true)
  if nil ~= State then
    _SP.UIManager.UIItemBPManager:SetItemSpecialState(Widget, State)
  end
end

function c_UMG_ClueBoardNew_RewardPopup:_RefreshRewardStatusUI(caseObj)
  local transId = Trans_CaseTask.RegionProgress_RewardNotClaimable
  local canClaim = false
  if caseObj.RewardClaimed then
    transId = Trans_CaseTask.RegionProgress_RewardClaimed
  elseif caseObj:IsFinished() then
    transId = Trans_CaseTask.RegionProgress_RewardClaimable
    canClaim = true
  end
  self:SetWidgetLuaBindingLocalizedText("Text_Reward_Text", transId)
  self:SetWidgetLuaBindingValue("Btn_ClaimReward_bIsEnabled", canClaim)
  self:SetWidgetLuaBindingValue("Btn_ClaimReward_Visibility", caseObj.RewardClaimed and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  self:_RefreshGamepadInputPrompt()
end

function c_UMG_ClueBoardNew_RewardPopup:_ApplyCaseWidgetStyle(caseObj)
  local commonBoard = self.WidgetBP and self.WidgetBP.UMG_Common_Board
  if not commonBoard or not caseObj then
    return
  end
  local caseSys = self:_GetCaseSystem()
  if not caseSys then
    return
  end
  local caseType = caseSys:GetCaseType(self.CaseID)
  local styleRow = self.CaseWidgetTable.FindWidgetUITableRowByCaseType(caseType)
  if not styleRow then
    return
  end
  local BoardUMGTypeEnum = _SP.DataManager.DataEnumTypeConfig.BoardUMGType
  self.CaseWidgetStyleApply.ApplyForBoardUmgType({
    styleRow = styleRow,
    boardUmgType = BoardUMGTypeEnum.Board,
    widgetBP = commonBoard,
    iconLoader = self.IconLoader,
    owner = self
  })
end

function c_UMG_ClueBoardNew_RewardPopup:_HideBoardPlayTagAndDeco()
  local cb = self.WidgetBP and self.WidgetBP.UMG_Common_Board
  if not cb then
    return
  end
  if cb.PlayTag then
    cb.PlayTag:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if cb.Img_DecoText then
    cb.Img_DecoText:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_ClueBoardNew_RewardPopup:_ParseRewardShow(caseObj)
  local caseUICfg = caseObj.CaseUICfg
  if not caseUICfg or not caseUICfg.RewardShow then
    self.RewardPreviewData = {}
    return
  end
  local rewardStr = caseUICfg.RewardShow
  self.RewardPreviewData = {}
  for _, seg in ipairs(rewardStr) do
    local pair = _SP.SPUtil.split(seg, "=")
    if #pair >= 2 then
      local itemID = tonumber(pair[1])
      local count = tonumber(pair[2])
      if itemID and count then
        table.insert(self.RewardPreviewData, {item_id = itemID, count = count})
      end
    end
  end
end

function c_UMG_ClueBoardNew_RewardPopup:_RefreshRewardList()
  local displayData = self.RewardPreviewData
  if not displayData or 0 == #displayData then
    self.WidgetBP.UniFallView:BP_SetListItems(0)
    return
  end
  self.WidgetBP.UniFallView:BP_SetListItems(#displayData)
end

function c_UMG_ClueBoardNew_RewardPopup:_OnEntryInitialized(DelegateID, Index, Widget)
  local idx = Index + 1
  local displayData = self.RewardPreviewData
  local itemData = displayData[idx]
  if not itemData then
    return
  end
  local SpecialState = _SP.UIManager.UIManagerConfig.CommonItemSpecialState
  local state
  if self._RewardClaimed then
    state = SpecialState.Received
  elseif self._CanClaim then
    state = SpecialState.WaitToReceive
  else
    state = SpecialState.None
  end
  self:UpdateAwardItemUIData(Widget, state, itemData.item_id, itemData.count)
  self:_BindRewardEntryClick(idx, Widget)
end

function c_UMG_ClueBoardNew_RewardPopup:_BindRewardEntryClick(idx, Widget)
  if self.EntryClickBindIDs[idx] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.EntryClickBindIDs[idx])
    self.EntryClickBindIDs[idx] = nil
  end
  local btn = Widget and Widget.Btn_ClickArea
  if not btn or not btn.OnClicked then
    return
  end
  local capturedIdx = idx
  self.EntryClickBindIDs[idx] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(btn.OnClicked, self, function()
    self:_OnRewardEntryClicked(capturedIdx)
  end)
end

function c_UMG_ClueBoardNew_RewardPopup:_OnRewardEntryClicked(entryIdx)
  local itemData = self.RewardPreviewData[entryIdx]
  if not itemData then
    return
  end
  if self._CanClaim then
    self:_TryClaimReward()
  else
    local popup = self:GetOtherSubModule("Popup")
    if popup then
      local itemIds = {}
      local itemCounts = {}
      for _, data in ipairs(self.RewardPreviewData) do
        table.insert(itemIds, data.item_id)
        table.insert(itemCounts, data.count)
      end
      popup:OnShowPropsTips({
        ItemListIds = itemIds,
        CurClickIndex = entryIdx,
        ItemNumList = itemCounts
      }, "RewardPopup")
    end
  end
end

function c_UMG_ClueBoardNew_RewardPopup:_OnEntryReleased(DelegateID, Index, Widget)
  local idx = Index + 1
  if self.EntryClickBindIDs[idx] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.EntryClickBindIDs[idx])
    self.EntryClickBindIDs[idx] = nil
  end
end

function c_UMG_ClueBoardNew_RewardPopup:_OnClaimRewardSuccess(caseID, rewardItems)
  self._RewardClaimed = true
  self._CanClaim = false
  self:_RefreshContent()
  if rewardItems and #rewardItems > 0 then
    local obtainList = {}
    for _, item in ipairs(rewardItems) do
      obtainList[#obtainList + 1] = {
        id = item.item_id,
        num = item.count
      }
    end
    local SystemFunctionController = self:GetOtherSubModule("SystemFunctionController")
    if nil ~= SystemFunctionController then
      SystemFunctionController:SwitchGroupBySystemLogic("ObtainItemsPopup", obtainList, "ObtainItemsUI")
    end
  end
end

function c_UMG_ClueBoardNew_RewardPopup:_GetCaseSystem()
  if not self.CaseModule then
    return nil
  end
  return self.CaseModule:GetSubModuleSystem("Case")
end

function c_UMG_ClueBoardNew_RewardPopup:_ClearItemBinds()
  for _, bindID in pairs(self.EntryClickBindIDs or {}) do
    _SP.DelegateEntry:UnRegisterCppDelegate(bindID)
  end
  self.EntryClickBindIDs = {}
  self.ItemShowDelegateIDs = {}
end

return c_UMG_ClueBoardNew_RewardPopup
