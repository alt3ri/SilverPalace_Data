local c_UMG_UserLogin_login_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_UserLogin_login_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Start = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GameName_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_SeverName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Disclaimer = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_LoginWithConnectBtn = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_LoginWithoutConnectBtn = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Login_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_LoginPrompt = _SP.CommonDefine.WidgetLuaBindingType.FText,
    I_QueueSwitch_Active = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_ShowWaingNumber = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_ShowWaitingCountdown = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_AccountInputPrompt = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_PasswordInputPrompt = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Server_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BoxTapToStart_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    BoxTapToStart_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    BoxTapToStart_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ImageGameLogo_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ImageGameLogo_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    ImageGameLogo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ImageGameLogo_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ImageGameLogo_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ImageGameLogo_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Switcher_Queue_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Switcher_Queue_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Switcher_Queue_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Switcher_Queue_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    TextBlock_Start_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_Start_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_Start_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_Start_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_Start_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    TextBlock_Start_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_Start_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    TextBlock_Start_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Panel_Server_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Server_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_Server_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Panel_Server_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    InputPrompt_Server_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_Server_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_Server_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    InputPrompt_Server_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_Server_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_Server_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_Server_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_Server_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_Server_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_Server_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    InputPrompt_Server_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_Server_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    InputPrompt_Server_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_Server_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    InputPrompt_Server_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_Server_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    InputPrompt_Server_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_Server_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_Server_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    InputPrompt_Server_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    InputPrompt_Server_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    InputPrompt_Server_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_Server_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_Server_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    InputPrompt_Server_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    InputPrompt_Server_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    InputPrompt_Server_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Txt_Server_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Txt_Server_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Server_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Server_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Server_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Txt_Server_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Server_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Server_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Server_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Server_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Server_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RichTxt_Queue_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    RichTxt_Queue_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RichTxt_Queue_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    RichTxt_Queue_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    RichTxt_Queue_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    RichTxt_Queue_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RichTxt_Queue_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RichTxt_Queue_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RichTxt_Wait_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    RichTxt_Wait_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RichTxt_Wait_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    RichTxt_Wait_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    RichTxt_Wait_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    RichTxt_Wait_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RichTxt_Wait_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RichTxt_Wait_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CanvasPanel_Login_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CanvasPanel_Login_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CanvasPanel_Login_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Server_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Server_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Server_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Server_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Server_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    TextBlock_ServerName_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    TextBlock_ServerName_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_ServerName_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_ServerName_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_ServerName_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    TextBlock_ServerName_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Focus_ServerName_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Focus_ServerName_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Focus_ServerName_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Focus_ServerName_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    EditableText_ID_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_ID_IsReadOnly = _SP.CommonDefine.WidgetLuaBindingType.bool,
    EditableText_ID_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EditableText_ID_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    EditableText_ID_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    EditableText_ID_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Focus_ID_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Focus_ID_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Focus_ID_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Focus_ID_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    EditableText_PWD_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_PWD_IsReadOnly = _SP.CommonDefine.WidgetLuaBindingType.bool,
    EditableText_PWD_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EditableText_PWD_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    EditableText_PWD_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    EditableText_PWD_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Focus_PWD_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Focus_PWD_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Focus_PWD_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Focus_PWD_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Image_197_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Image_197_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Image_197_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_197_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Image_197_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Image_197_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Image_7_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Image_7_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Image_7_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_7_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Image_7_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Image_7_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Focus_Check_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Focus_Check_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Focus_Check_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Focus_Check_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Check_Disclaimer_CheckedState = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Check_Disclaimer_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Check_Disclaimer_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Check_Disclaimer_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Check_Disclaimer_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RichTxt_Disclaimer_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    RichTxt_Disclaimer_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RichTxt_Disclaimer_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    RichTxt_Disclaimer_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    RichTxt_Disclaimer_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    RichTxt_Disclaimer_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RichTxt_Disclaimer_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RichTxt_Disclaimer_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Panel_Login_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Login_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_Login_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Panel_Login_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_LoginWithConnect_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_LoginWithConnect_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_LoginWithConnect_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_LoginWithConnect_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_LoginWithConnect_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    TextBlock_LoginWithConnectBtn_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    TextBlock_LoginWithConnectBtn_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_LoginWithConnectBtn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_LoginWithConnectBtn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_LoginWithConnectBtn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    TextBlock_LoginWithConnectBtn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_LoginWithoutConnect_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_LoginWithoutConnect_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_LoginWithoutConnect_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_LoginWithoutConnect_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_LoginWithoutConnect_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    TextBlock_LoginWithoutConnectBtn_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    TextBlock_LoginWithoutConnectBtn_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_LoginWithoutConnectBtn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_LoginWithoutConnectBtn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_LoginWithoutConnectBtn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    TextBlock_LoginWithoutConnectBtn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CanvasPanel_LoginPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_LoginPrompt_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CanvasPanel_LoginPrompt_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CanvasPanel_LoginPrompt_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Txt_Prompt_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Prompt_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Prompt_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Prompt_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Prompt_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    Txt_Prompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Prompt_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Txt_Prompt_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  _SP.Logger.LogWarn("c_UMG_UserLogin_login_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_UserLogin_login_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_UserLogin_login_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_UserLogin_login_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_UserLogin_login_Base:OnShow Please override this function on Controller")
end

function c_UMG_UserLogin_login_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_UserLogin_login_Base:OnHidden Please override this function on Controller")
end

function c_UMG_UserLogin_login_Base:BindEvent_Button_Server_OnClicked()
  _SP.Logger.LogWarn("c_UMG_UserLogin_login_Base:BindEvent_Button_Server_OnClicked Please override this function on Controller")
end

function c_UMG_UserLogin_login_Base:BindEvent_Button_LoginWithConnect_OnClicked()
  _SP.Logger.LogWarn("c_UMG_UserLogin_login_Base:BindEvent_Button_LoginWithConnect_OnClicked Please override this function on Controller")
end

function c_UMG_UserLogin_login_Base:BindEvent_Button_LoginWithoutConnect_OnClicked()
  _SP.Logger.LogWarn("c_UMG_UserLogin_login_Base:BindEvent_Button_LoginWithoutConnect_OnClicked Please override this function on Controller")
end

function c_UMG_UserLogin_login_Base:BindEvent_Btn_Server_OnClicked()
  _SP.Logger.LogWarn("c_UMG_UserLogin_login_Base:BindEvent_Btn_Server_OnClicked Please override this function on Controller")
end

function c_UMG_UserLogin_login_Base:BindEvent_TextBlock_Start_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_UserLogin_login_Base:BindEvent_TextBlock_Start_OnHyperLinkClicked Please override this function on Controller")
end

function c_UMG_UserLogin_login_Base:BindEvent_Btn_Server_OnPressed()
  _SP.Logger.LogWarn("c_UMG_UserLogin_login_Base:BindEvent_Btn_Server_OnPressed Please override this function on Controller")
end

function c_UMG_UserLogin_login_Base:BindEvent_Btn_Server_OnReleased()
  _SP.Logger.LogWarn("c_UMG_UserLogin_login_Base:BindEvent_Btn_Server_OnReleased Please override this function on Controller")
end

function c_UMG_UserLogin_login_Base:BindEvent_Btn_Server_OnHovered()
  _SP.Logger.LogWarn("c_UMG_UserLogin_login_Base:BindEvent_Btn_Server_OnHovered Please override this function on Controller")
end

function c_UMG_UserLogin_login_Base:BindEvent_Btn_Server_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_UserLogin_login_Base:BindEvent_Btn_Server_OnUnhovered Please override this function on Controller")
end

function c_UMG_UserLogin_login_Base:BindEvent_RichTxt_Queue_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_UserLogin_login_Base:BindEvent_RichTxt_Queue_OnHyperLinkClicked Please override this function on Controller")
end

function c_UMG_UserLogin_login_Base:BindEvent_RichTxt_Wait_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_UserLogin_login_Base:BindEvent_RichTxt_Wait_OnHyperLinkClicked Please override this function on Controller")
end

function c_UMG_UserLogin_login_Base:BindEvent_Button_Server_OnPressed()
  _SP.Logger.LogWarn("c_UMG_UserLogin_login_Base:BindEvent_Button_Server_OnPressed Please override this function on Controller")
end

function c_UMG_UserLogin_login_Base:BindEvent_Button_Server_OnReleased()
  _SP.Logger.LogWarn("c_UMG_UserLogin_login_Base:BindEvent_Button_Server_OnReleased Please override this function on Controller")
end

function c_UMG_UserLogin_login_Base:BindEvent_Button_Server_OnHovered()
  _SP.Logger.LogWarn("c_UMG_UserLogin_login_Base:BindEvent_Button_Server_OnHovered Please override this function on Controller")
end

function c_UMG_UserLogin_login_Base:BindEvent_Button_Server_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_UserLogin_login_Base:BindEvent_Button_Server_OnUnhovered Please override this function on Controller")
end

function c_UMG_UserLogin_login_Base:BindEvent_EditableText_ID_OnTextChanged()
  _SP.Logger.LogWarn("c_UMG_UserLogin_login_Base:BindEvent_EditableText_ID_OnTextChanged Please override this function on Controller")
end

function c_UMG_UserLogin_login_Base:BindEvent_EditableText_ID_OnTextCommitted()
  _SP.Logger.LogWarn("c_UMG_UserLogin_login_Base:BindEvent_EditableText_ID_OnTextCommitted Please override this function on Controller")
end

function c_UMG_UserLogin_login_Base:BindEvent_EditableText_PWD_OnTextChanged()
  _SP.Logger.LogWarn("c_UMG_UserLogin_login_Base:BindEvent_EditableText_PWD_OnTextChanged Please override this function on Controller")
end

function c_UMG_UserLogin_login_Base:BindEvent_EditableText_PWD_OnTextCommitted()
  _SP.Logger.LogWarn("c_UMG_UserLogin_login_Base:BindEvent_EditableText_PWD_OnTextCommitted Please override this function on Controller")
end

function c_UMG_UserLogin_login_Base:BindEvent_Check_Disclaimer_OnCheckStateChanged()
  _SP.Logger.LogWarn("c_UMG_UserLogin_login_Base:BindEvent_Check_Disclaimer_OnCheckStateChanged Please override this function on Controller")
end

function c_UMG_UserLogin_login_Base:BindEvent_RichTxt_Disclaimer_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_UserLogin_login_Base:BindEvent_RichTxt_Disclaimer_OnHyperLinkClicked Please override this function on Controller")
end

function c_UMG_UserLogin_login_Base:BindEvent_Button_LoginWithConnect_OnPressed()
  _SP.Logger.LogWarn("c_UMG_UserLogin_login_Base:BindEvent_Button_LoginWithConnect_OnPressed Please override this function on Controller")
end

function c_UMG_UserLogin_login_Base:BindEvent_Button_LoginWithConnect_OnReleased()
  _SP.Logger.LogWarn("c_UMG_UserLogin_login_Base:BindEvent_Button_LoginWithConnect_OnReleased Please override this function on Controller")
end

function c_UMG_UserLogin_login_Base:BindEvent_Button_LoginWithConnect_OnHovered()
  _SP.Logger.LogWarn("c_UMG_UserLogin_login_Base:BindEvent_Button_LoginWithConnect_OnHovered Please override this function on Controller")
end

function c_UMG_UserLogin_login_Base:BindEvent_Button_LoginWithConnect_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_UserLogin_login_Base:BindEvent_Button_LoginWithConnect_OnUnhovered Please override this function on Controller")
end

function c_UMG_UserLogin_login_Base:BindEvent_Button_LoginWithoutConnect_OnPressed()
  _SP.Logger.LogWarn("c_UMG_UserLogin_login_Base:BindEvent_Button_LoginWithoutConnect_OnPressed Please override this function on Controller")
end

function c_UMG_UserLogin_login_Base:BindEvent_Button_LoginWithoutConnect_OnReleased()
  _SP.Logger.LogWarn("c_UMG_UserLogin_login_Base:BindEvent_Button_LoginWithoutConnect_OnReleased Please override this function on Controller")
end

function c_UMG_UserLogin_login_Base:BindEvent_Button_LoginWithoutConnect_OnHovered()
  _SP.Logger.LogWarn("c_UMG_UserLogin_login_Base:BindEvent_Button_LoginWithoutConnect_OnHovered Please override this function on Controller")
end

function c_UMG_UserLogin_login_Base:BindEvent_Button_LoginWithoutConnect_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_UserLogin_login_Base:BindEvent_Button_LoginWithoutConnect_OnUnhovered Please override this function on Controller")
end

function c_UMG_UserLogin_login_Base:BindEvent_Txt_Prompt_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_UserLogin_login_Base:BindEvent_Txt_Prompt_OnHyperLinkClicked Please override this function on Controller")
end

return c_UMG_UserLogin_login_Base
