local c_UMG_ClueBoardNew_RewardPopup_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ClueBoardNew_RewardPopup_Base:OnInitialize()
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
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_RewardPopup_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_ClueBoardNew_RewardPopup_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_RewardPopup_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_ClueBoardNew_RewardPopup_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_RewardPopup_Base:OnShow Please override this function on Controller")
end

function c_UMG_ClueBoardNew_RewardPopup_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_RewardPopup_Base:OnHidden Please override this function on Controller")
end

function c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_Btn_Close_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_Btn_Close_OnClicked Please override this function on Controller")
end

function c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_Btn_Close_OnPressed()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_Btn_Close_OnPressed Please override this function on Controller")
end

function c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_Btn_Close_OnReleased()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_Btn_Close_OnReleased Please override this function on Controller")
end

function c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_Btn_Close_OnHovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_Btn_Close_OnHovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_Btn_Close_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_Btn_Close_OnUnhovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_OnHyperLinkClicked Please override this function on Controller")
end

function c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_Text_InputPrompt_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_Text_InputPrompt_OnHyperLinkClicked Please override this function on Controller")
end

function c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_UniFallView_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_UniFallView_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_UniFallView_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_UniFallView_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_Btn_ClaimReward_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_Btn_ClaimReward_OnClicked Please override this function on Controller")
end

function c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_Btn_ClaimReward_OnPressed()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_Btn_ClaimReward_OnPressed Please override this function on Controller")
end

function c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_Btn_ClaimReward_OnReleased()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_Btn_ClaimReward_OnReleased Please override this function on Controller")
end

function c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_Btn_ClaimReward_OnHovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_Btn_ClaimReward_OnHovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_Btn_ClaimReward_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_Btn_ClaimReward_OnUnhovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_Button_GamePad_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_Button_GamePad_OnClicked Please override this function on Controller")
end

function c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_Button_GamePad_OnPressed()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_Button_GamePad_OnPressed Please override this function on Controller")
end

function c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_Button_GamePad_OnReleased()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_Button_GamePad_OnReleased Please override this function on Controller")
end

function c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_Button_GamePad_OnHovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_Button_GamePad_OnHovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_Button_GamePad_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_Button_GamePad_OnUnhovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_UMG_Common_Board_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_UMG_Common_Board_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_UMG_Common_Board_Btn_ClickArea_OnPressed()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_UMG_Common_Board_Btn_ClickArea_OnPressed Please override this function on Controller")
end

function c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_UMG_Common_Board_Btn_ClickArea_OnReleased()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_UMG_Common_Board_Btn_ClickArea_OnReleased Please override this function on Controller")
end

function c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_UMG_Common_Board_Btn_ClickArea_OnHovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_UMG_Common_Board_Btn_ClickArea_OnHovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_UMG_Common_Board_Btn_ClickArea_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_RewardPopup_Base:BindEvent_UMG_Common_Board_Btn_ClickArea_OnUnhovered Please override this function on Controller")
end

return c_UMG_ClueBoardNew_RewardPopup_Base
