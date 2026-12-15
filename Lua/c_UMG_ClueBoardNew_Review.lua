local lt_CSM_CBN_CaseWidgetTable = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/lt_CSM_CBN_CaseWidgetTable")
local lt_CSM_CBN_CaseWidgetStyleApply = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/lt_CSM_CBN_CaseWidgetStyleApply")
local c_UMG_ClueBoardNew_Review = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ClueBoardNew_Review:OnInitialize()
  self._BoardUmgLoadHandleTable = {}
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_Text_InputPrompt_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Tittle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_Img_Bg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_Img_Bg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_Img_Bg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_Img_Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_Img_Bg_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_Img_Bg_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Img_Bg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Img_Bg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Img_Bg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Img_Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Img_Bg_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Img_Bg_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Txt_Content_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Txt_Content_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Txt_Content_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Content_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Content_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Img_Title_Line_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_Title_Line_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_Title_Line_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_Title_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Title_Line_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Title_Line_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Txt_Tittle_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Txt_Tittle_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Txt_Tittle_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Tittle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Tittle_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Tittle_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Vertical_Tittle_Txt_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Vertical_Tittle_Txt_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Vertical_Tittle_Txt_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Vertical_Tittle_Txt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Bg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_Bg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_Bg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Bg_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Bg_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_ClueBoardNew_ReviewBoard_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_ReviewBoard_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_ReviewBoard_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_ReviewBoard_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Focus_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Focus_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Focus_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Focus_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Focus_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Focus_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Focus_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Focus_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Focus_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Focus_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Text_RegionProg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Text_RegionProg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Text_RegionProg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Text_RegionProg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Text_RegionProg_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Text_RegionProg_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Text_RegionProg_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Panel_RegionProg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Panel_RegionProg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Panel_RegionProg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Panel_RegionProg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Slot_RegionProg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Slot_RegionProg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Slot_RegionProg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Slot_RegionProg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_UMG_Common_RedDot_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_UMG_Common_RedDot_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_UMG_Common_RedDot_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_UMG_Common_RedDot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_PinRight_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_PinRight_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_PinRight_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_PinRight_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_PinRight_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_PinRight_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_PinLeft_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_PinLeft_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_PinLeft_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_PinLeft_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_PinLeft_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_PinLeft_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_DecoText_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_DecoText_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_DecoText_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_DecoText_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_DecoText_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_DecoText_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Slot_TitleDec_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Slot_TitleDec_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Slot_TitleDec_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Slot_TitleDec_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_SPTxt_BoardTitleSelect_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_SPTxt_BoardTitleSelect_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_SPTxt_BoardTitleSelect_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_SPTxt_BoardTitleSelect_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_SPTxt_BoardTitleSelect_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_SPTxt_BoardTitleSelect_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_SPTxt_BoardTitleSelect_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Switcher_TitleState_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Switcher_TitleState_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Switcher_TitleState_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Switcher_TitleState_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Switcher_TitleState_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_Title_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_Title_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_Title_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_Title_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_Title_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Panel_Title_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Panel_Title_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Panel_Title_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Panel_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_PlayTag_Icon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_PlayTag_Icon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_PlayTag_Icon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_PlayTag_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_PlayTag_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_PlayTag_Icon_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_PlayTag_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_PlayTag_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_PlayTag_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_PlayTag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_BoardHover_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_BoardHover_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_BoardHover_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_BoardHover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_BoardHover_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_BoardHover_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_UMG_CompleteDeduction_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_UMG_CompleteDeduction_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_UMG_CompleteDeduction_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_UMG_CompleteDeduction_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_UMG_CompleteDeduction_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_UMG_CompleteDeduction_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_UMG_CompleteDeduction_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_UMG_CompleteDeduction_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_UMG_CompleteDeduction_SPTxt_Tag_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_UMG_CompleteDeduction_SPTxt_Tag_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_UMG_CompleteDeduction_SPTxt_Tag_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_UMG_CompleteDeduction_SPTxt_Tag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_UMG_CompleteDeduction_SPTxt_Tag_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_UMG_CompleteDeduction_SPTxt_Tag_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_UMG_CompleteDeduction_SPTxt_Tag_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Switcher_Complete_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Switcher_Complete_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Switcher_Complete_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Switcher_Complete_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Switcher_Complete_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_Region_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_Region_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_Region_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_Region_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_Region_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_Region_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_Deduction_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_Deduction_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_Deduction_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_Deduction_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_Deduction_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_Deduction_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_Side_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_Side_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_Side_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_Side_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_Side_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_Side_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Slot_Main_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Slot_Main_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Slot_Main_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Slot_Main_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Switcher_Content_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Switcher_Content_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Switcher_Content_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Switcher_Content_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Switcher_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_BoardBg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_BoardBg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_BoardBg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_BoardBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_BoardBg_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_BoardBg_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_BoardSelect_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_BoardSelect_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_BoardSelect_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_BoardSelect_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_BoardSelect_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Img_BoardSelect_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Panel_MainStage_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Panel_MainStage_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Panel_MainStage_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_Panel_MainStage_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_ScaleRoot_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_ClosePrompt_Text_Close_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_ScaleRoot_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_ScaleRoot_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_Text_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_ReviewBoard_UMG_Common_Board_ScaleRoot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Tips_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_Tips_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_Tips_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_Tips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Tips_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Tips_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_Text_InputPrompt_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_Text_InputPrompt_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_Text_InputPrompt_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_Text_InputPrompt_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_Text_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_Text_InputPrompt_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_Text_InputPrompt_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_ClosePrompt_Img_Bg_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_ClosePrompt_Img_Bg_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_ClosePrompt_Img_Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_Img_Bg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_Img_Bg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_Img_Bg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_ClosePrompt_Text_Close_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_Common_ClosePrompt_Text_Close_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_Text_Close_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_Text_Close_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_Text_Close_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_ClosePrompt_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ClosePrompt_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_ClosePrompt_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Exit_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Exit_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Exit_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Exit_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Exit_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_ClueBoardNew_Review:OnUnInitialize()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  if self._BoardUmgLoadHandleTable then
    for _, h in pairs(self._BoardUmgLoadHandleTable) do
      h:ReleaseAll()
    end
    self._BoardUmgLoadHandleTable = nil
  end
  self._HostPanel = nil
end

function c_UMG_ClueBoardNew_Review:SetHostPanel(panel)
  self._HostPanel = panel
end

function c_UMG_ClueBoardNew_Review:RefreshTruthReview(CaseID)
  if not CaseID or 0 == CaseID then
    return
  end
  local row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CaseUITable, CaseID)
  if not row then
    return
  end
  local titleId = row.TruthReviewTitleID or row.TruthTitleID
  local descId = row.TruthReviewDescID or row.TruthDescID
  if titleId then
    self:SetWidgetLuaBindingLocalizedText("Txt_Tittle_Text", titleId)
  end
  if descId then
    self:SetWidgetLuaBindingLocalizedText("Txt_Content_Text", descId)
  end
  self:_InitCommonBoardForReview(CaseID)
end

function c_UMG_ClueBoardNew_Review:_InitCommonBoardForReview(CaseID)
  local commonBoard = self.WidgetBP and self.WidgetBP.UMG_ClueBoardNew_ReviewBoard and self.WidgetBP.UMG_ClueBoardNew_ReviewBoard.UMG_Common_Board
  if not commonBoard then
    return
  end
  self:_ApplyCaseWidgetStyleForBoard(CaseID)
  if commonBoard.Img_PinLeft then
    commonBoard.Img_PinLeft:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if commonBoard.Img_PinRight then
    commonBoard.Img_PinRight:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if commonBoard.PlayTag then
    commonBoard.PlayTag:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if commonBoard.Img_DecoText then
    commonBoard.Img_DecoText:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if commonBoard.Panel_Title then
    commonBoard.Panel_Title:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if commonBoard.Slot_RegionProg then
    commonBoard.Slot_RegionProg:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local hostPanel = self._HostPanel
  local caseBoardMain = hostPanel and hostPanel.ParentSubModule and hostPanel.ParentSubModule:GetSubModuleSystem("CaseBoardMain")
  if caseBoardMain then
    caseBoardMain:ApplySwitcherContentFromCaseID(commonBoard, CaseID, hostPanel.IconLoader, self)
  end
end

function c_UMG_ClueBoardNew_Review:_ApplyCaseWidgetStyleForBoard(CaseID)
  local commonBoard = self.WidgetBP and self.WidgetBP.UMG_ClueBoardNew_ReviewBoard and self.WidgetBP.UMG_ClueBoardNew_ReviewBoard.UMG_Common_Board
  if not commonBoard then
    return
  end
  local hostPanel = self._HostPanel
  local caseSys = hostPanel and hostPanel.CaseModule and hostPanel.CaseModule:GetSubModuleSystem("Case")
  if not caseSys then
    return
  end
  local caseType = caseSys:GetCaseType(CaseID)
  local styleRow = lt_CSM_CBN_CaseWidgetTable.FindWidgetUITableRowByCaseType(caseType)
  if not styleRow then
    return
  end
  local iconLoader = hostPanel and hostPanel.IconLoader
  lt_CSM_CBN_CaseWidgetStyleApply.ApplyForBoardUmgType({
    styleRow = styleRow,
    boardUmgType = _SP.DataManager.DataEnumTypeConfig.BoardUMGType.Board,
    widgetBP = commonBoard,
    iconLoader = iconLoader,
    owner = self,
    onUmgPath = self.OnBoardUmgPathLoaded
  })
  lt_CSM_CBN_CaseWidgetStyleApply.ApplyForBoardUmgType({
    styleRow = styleRow,
    boardUmgType = _SP.DataManager.DataEnumTypeConfig.BoardUMGType.Review,
    widgetBP = self.WidgetBP,
    iconLoader = iconLoader,
    owner = self
  })
end

local lt_UMGPathWidgetLuaFile = "Module/CommonSubModule/SubModule_ClueBoardNew/Controller/c_UMG_Common_UMGPathWidget"

function c_UMG_ClueBoardNew_Review:OnBoardUmgPathLoaded(_mapping, slot, umgPath)
  local WidgetName = string.format("Brd_%s", tostring(_mapping and _mapping.BoardUMGType or ""))
  local WidgetList = {
    {
      WidgetName = WidgetName,
      WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
      WidgetPath = umgPath,
      ZOrder = 0,
      LuaFile = lt_UMGPathWidgetLuaFile
    }
  }
  local umgType = _mapping and _mapping.BoardUMGType
  if nil == umgType then
    return
  end
  local oldHandle = self._BoardUmgLoadHandleTable[umgType]
  if oldHandle then
    oldHandle:ReleaseAll()
  end
  local UILoadHandle = _SP.UIManager:RequestUILoadHandle(WidgetList, self.ParentSubModule, WidgetName)
  self._BoardUmgLoadHandleTable[umgType] = UILoadHandle
  UILoadHandle:UnBindWidgetCreatedEvent()
  UILoadHandle:BindWidgetCreatedEvent(self, self.OnBoardUmgPathWidgetCreated, WidgetList, slot)
  UILoadHandle:LoadWidget()
  UILoadHandle:CreateWidget()
end

function c_UMG_ClueBoardNew_Review:OnBoardUmgPathWidgetCreated(_, WidgetList, slot)
  local WidgetName = WidgetList[1].WidgetName
  local Controller = self.ViewModel:GetWidgetLuaObject(WidgetName)
  if not Controller or not slot then
    return
  end
  slot:ClearChildren()
  slot:AddChild(Controller.WidgetBP)
  Controller.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_ClueBoardNew_Review:BindEvent_Btn_Exit_OnClicked()
  local panel = self._HostPanel
  if panel and panel.FSM and panel.StateType then
    panel.FSM:ChangeState(panel.StateType.UIOp)
  end
end

function c_UMG_ClueBoardNew_Review:OnExitKeyExecute()
  local panel = self._HostPanel
  if panel and panel.FSM and panel.StateType then
    self.bExitFromKey = true
    panel.FSM:ChangeState(panel.StateType.UIOp)
    return true
  end
  return c_UMG_ClueBoardNew_Review.Super.OnExitKeyExecute(self)
end

function c_UMG_ClueBoardNew_Review:OnShow()
  self:_RefreshGamepadClosePrompt()
end

function c_UMG_ClueBoardNew_Review:_RefreshGamepadClosePrompt()
  local dev = _SP.GameSettingSystem:GetCurrentInputDevice()
  local isGamepad = 2 == dev
  local vis = isGamepad and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  local closeVis = isGamepad and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible
  self:SetWidgetLuaBindingValue("UMG_Common_ClosePrompt_Text_Close_Visibility", closeVis)
  self:SetWidgetLuaBindingValue("UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Visibility", vis)
  self:SetWidgetLuaBindingValue("UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_Visibility", vis)
  self:SetWidgetLuaBindingValue("UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Visibility", vis)
  self:SetWidgetLuaBindingValue("UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Visibility", vis)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_Text_Close_Text", 1755100049)
  if isGamepad then
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_WBPText", 1000001020)
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_WBPText", 1000001002)
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text", 1000002009)
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_Text_InputPrompt_Text", 1000002003)
  end
end

function c_UMG_ClueBoardNew_Review:OnInputDeviceChanged(DeviceType)
  if 2 == DeviceType then
    self:OnEnterGamepadOperation()
  else
    self:OnRemoveGamepadOperation()
  end
end

function c_UMG_ClueBoardNew_Review:OnEnterGamepadOperation()
  self:_RefreshGamepadClosePrompt()
end

function c_UMG_ClueBoardNew_Review:OnRemoveGamepadOperation()
  self:_RefreshGamepadClosePrompt()
end

function c_UMG_ClueBoardNew_Review:OnHidden()
end

return c_UMG_ClueBoardNew_Review
