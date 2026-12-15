local c_UMG_GetClueSide_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GetClueSide_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CaseStaticText_Clue = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ClueName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Clue_Vis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Case_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_Text_Text_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Text_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_ClueBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_ClueBg_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Text_CaseName_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Root_Oly_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Root_Oly_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Root_Oly_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_Bg_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_Bg_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Bg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_Bg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_Bg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_Icon_Segment_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_Icon_Segment_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Icon_Segment_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Icon_Segment_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_Icon_Segment_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_Icon_Segment_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Case_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Case_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Case_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Case_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Case_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_Clue_WidgetRoot_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_Clue_WidgetRoot_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_Clue_WidgetRoot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_Clue_WidgetRoot_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_Clue_WidgetRoot_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_Clue_WidgetRoot_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_Clue_Switch_State_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_Clue_Switch_State_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_Clue_Switch_State_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_Clue_Switch_State_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_Clue_Switch_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_ClueBoardNew_Clue_Img_ClueSelect_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_ClueBoardNew_Clue_Img_ClueSelect_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_ClueBoardNew_Clue_Img_ClueSelect_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_Clue_Img_ClueSelect_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_Clue_Img_ClueSelect_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_Clue_Img_ClueSelect_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_Clue_Img_ClueBg_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_ClueBoardNew_Clue_Img_ClueBg_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_ClueBoardNew_Clue_Img_ClueBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_Clue_Img_ClueBg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_Clue_Img_ClueBg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_Clue_Img_ClueBg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_Clue_Img_ClueIcon_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_ClueBoardNew_Clue_Img_ClueIcon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_ClueBoardNew_Clue_Img_ClueIcon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_Clue_Img_ClueIcon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_Clue_Img_ClueIcon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_Clue_Img_ClueIcon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_Clue_Img_ClueHover_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_ClueBoardNew_Clue_Img_ClueHover_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_ClueBoardNew_Clue_Img_ClueHover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_Clue_Img_ClueHover_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_Clue_Img_ClueHover_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_Clue_Img_ClueHover_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_Clue_VX_Light_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_ClueBoardNew_Clue_VX_Light_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_ClueBoardNew_Clue_VX_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_Clue_VX_Light_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_Clue_VX_Light_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_Clue_VX_Light_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_Clue_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_Clue_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_ClueBoardNew_Clue_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_Clue_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_Clue_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_Clue_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_Clue_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_Clue_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_Clue_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_Clue_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_Clue_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_Clue_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_Clue_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_ClueBg_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_ClueBg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_ClueBg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_ClueBg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Image_Cule_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Image_Cule_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Image_Cule_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_Cule_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Image_Cule_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Image_Cule_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_CaseName_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_CaseName_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_CaseName_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_CaseName_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_CaseName_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Deailt_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Deailt_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Deailt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Deailt_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Deailt_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_Deailt_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_Deailt_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Deailt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Deailt_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_Deailt_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_Deailt_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_InputPrompt_Text_Img_Bg_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_InputPrompt_Text_Img_Bg_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_InputPrompt_Text_Img_Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_Text_Img_Bg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_InputPrompt_Text_Img_Bg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_Text_Img_Bg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_InputPrompt_Text_UMG_InputPrompt_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_Text_UMG_InputPrompt_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_Text_UMG_InputPrompt_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_InputPrompt_Text_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Text_UMG_InputPrompt_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_Text_UMG_InputPrompt_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_Text_UMG_InputPrompt_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_Text_UMG_InputPrompt_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_Text_UMG_InputPrompt_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_InputPrompt_Text_UMG_InputPrompt_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_Text_UMG_InputPrompt_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_InputPrompt_Text_UMG_InputPrompt_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_Text_UMG_InputPrompt_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_InputPrompt_Text_UMG_InputPrompt_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_Text_UMG_InputPrompt_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_InputPrompt_Text_UMG_InputPrompt_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_Text_UMG_InputPrompt_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_InputPrompt_Text_UMG_InputPrompt_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_InputPrompt_Text_UMG_InputPrompt_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_InputPrompt_Text_Text_InputPrompt_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_InputPrompt_Text_Text_InputPrompt_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_InputPrompt_Text_Text_InputPrompt_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_InputPrompt_Text_Text_InputPrompt_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_InputPrompt_Text_Text_InputPrompt_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    UMG_InputPrompt_Text_Text_InputPrompt_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_Text_Text_InputPrompt_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_InputPrompt_Text_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_Text_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_Text_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_Text_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_Text_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_Text_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_InputPrompt_Text_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_Text_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  _SP.Logger.LogWarn("c_UMG_GetClueSide_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_GetClueSide_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_GetClueSide_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_GetClueSide_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_GetClueSide_Base:OnShow Please override this function on Controller")
end

function c_UMG_GetClueSide_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_GetClueSide_Base:OnHidden Please override this function on Controller")
end

function c_UMG_GetClueSide_Base:BindEvent_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_GetClueSide_Base:BindEvent_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_GetClueSide_Base:BindEvent_UMG_ClueBoardNew_Clue_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_GetClueSide_Base:BindEvent_UMG_ClueBoardNew_Clue_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_GetClueSide_Base:BindEvent_UMG_ClueBoardNew_Clue_Btn_ClickArea_OnPressed()
  _SP.Logger.LogWarn("c_UMG_GetClueSide_Base:BindEvent_UMG_ClueBoardNew_Clue_Btn_ClickArea_OnPressed Please override this function on Controller")
end

function c_UMG_GetClueSide_Base:BindEvent_UMG_ClueBoardNew_Clue_Btn_ClickArea_OnReleased()
  _SP.Logger.LogWarn("c_UMG_GetClueSide_Base:BindEvent_UMG_ClueBoardNew_Clue_Btn_ClickArea_OnReleased Please override this function on Controller")
end

function c_UMG_GetClueSide_Base:BindEvent_UMG_ClueBoardNew_Clue_Btn_ClickArea_OnHovered()
  _SP.Logger.LogWarn("c_UMG_GetClueSide_Base:BindEvent_UMG_ClueBoardNew_Clue_Btn_ClickArea_OnHovered Please override this function on Controller")
end

function c_UMG_GetClueSide_Base:BindEvent_UMG_ClueBoardNew_Clue_Btn_ClickArea_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_GetClueSide_Base:BindEvent_UMG_ClueBoardNew_Clue_Btn_ClickArea_OnUnhovered Please override this function on Controller")
end

function c_UMG_GetClueSide_Base:BindEvent_Btn_Deailt_OnClicked()
  _SP.Logger.LogWarn("c_UMG_GetClueSide_Base:BindEvent_Btn_Deailt_OnClicked Please override this function on Controller")
end

function c_UMG_GetClueSide_Base:BindEvent_Btn_Deailt_OnPressed()
  _SP.Logger.LogWarn("c_UMG_GetClueSide_Base:BindEvent_Btn_Deailt_OnPressed Please override this function on Controller")
end

function c_UMG_GetClueSide_Base:BindEvent_Btn_Deailt_OnReleased()
  _SP.Logger.LogWarn("c_UMG_GetClueSide_Base:BindEvent_Btn_Deailt_OnReleased Please override this function on Controller")
end

function c_UMG_GetClueSide_Base:BindEvent_Btn_Deailt_OnHovered()
  _SP.Logger.LogWarn("c_UMG_GetClueSide_Base:BindEvent_Btn_Deailt_OnHovered Please override this function on Controller")
end

function c_UMG_GetClueSide_Base:BindEvent_Btn_Deailt_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_GetClueSide_Base:BindEvent_Btn_Deailt_OnUnhovered Please override this function on Controller")
end

function c_UMG_GetClueSide_Base:BindEvent_UMG_InputPrompt_Text_Text_InputPrompt_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_GetClueSide_Base:BindEvent_UMG_InputPrompt_Text_Text_InputPrompt_OnHyperLinkClicked Please override this function on Controller")
end

function c_UMG_GetClueSide_Base:BindEvent_Btn_ClickArea_OnPressed()
  _SP.Logger.LogWarn("c_UMG_GetClueSide_Base:BindEvent_Btn_ClickArea_OnPressed Please override this function on Controller")
end

function c_UMG_GetClueSide_Base:BindEvent_Btn_ClickArea_OnReleased()
  _SP.Logger.LogWarn("c_UMG_GetClueSide_Base:BindEvent_Btn_ClickArea_OnReleased Please override this function on Controller")
end

function c_UMG_GetClueSide_Base:BindEvent_Btn_ClickArea_OnHovered()
  _SP.Logger.LogWarn("c_UMG_GetClueSide_Base:BindEvent_Btn_ClickArea_OnHovered Please override this function on Controller")
end

function c_UMG_GetClueSide_Base:BindEvent_Btn_ClickArea_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_GetClueSide_Base:BindEvent_Btn_ClickArea_OnUnhovered Please override this function on Controller")
end

return c_UMG_GetClueSide_Base
