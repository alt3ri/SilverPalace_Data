local lt_CSM_CBN_CaseEndingUI = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/lt_CSM_CBN_CaseEndingUI")
local c_UMG_ClueBoardNew_DetailPanel = _SP.MakeClass("Module/CommonSubModule/SubModule_ClueBoardNew/ControllerBase/c_UMG_ClueBoardNew_DetailPanel_Base")
local e_CBN_DetailContentIndex = {
  Text = 0,
  VideoList = 1,
  Empty = 2
}
local e_CBN_DetailBgIndex = {
  Main = 0,
  Side = 1,
  Deduction = 2,
  Region = 4,
  Card = 3,
  Conclusion = 1
}
local e_CBN_DetailBgWidgetName = {
  [e_CBN_DetailBgIndex.Main] = "Img_Bg_Main",
  [e_CBN_DetailBgIndex.Side] = "Img_Bg_Side",
  [e_CBN_DetailBgIndex.Deduction] = "Panel_Bg_Deduction",
  [e_CBN_DetailBgIndex.Region] = "Panel_Bg_Region"
}
local e_CBN_CaseTypeBgIndex = {
  [_SP.DataManager.DataEnumTypeConfig.CaseType.Main] = e_CBN_DetailBgIndex.Main,
  [_SP.DataManager.DataEnumTypeConfig.CaseType.Side] = e_CBN_DetailBgIndex.Side,
  [_SP.DataManager.DataEnumTypeConfig.CaseType.Deduction] = e_CBN_DetailBgIndex.Deduction,
  [_SP.DataManager.DataEnumTypeConfig.CaseType.Region] = e_CBN_DetailBgIndex.Region
}
local TEMP_STORY_VIDEO_NAME_LANG_ID = 1755100009
local Trans_DetailTag = {
  Clue = 1755100005,
  Conclusion = 1755100006,
  Ending = 1755100007,
  MainStage = 1755100008
}

function c_UMG_ClueBoardNew_DetailPanel:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SPTxt_Tag_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Switcher_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    RichTxt_describe_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPTxt_Tups_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_SPTxt_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Switch_Content_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Panel_Tips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_HypoTitle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Undo_SPTxt_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Undo_Btn_Click_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_UMG_Common_Hover_73_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_UMG_Common_Hover_73_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_UMG_Common_Hover_73_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_UMG_Common_Hover_73_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_UMG_Common_Hover_73_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_UMG_Common_Hover_73_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_UMG_Common_Hover_73_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_UMG_Common_Hover_73_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_UMG_Common_Hover_73_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_UMG_Common_Hover_73_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_UMG_Common_RedDot_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_UMG_Common_RedDot_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_UMG_Common_RedDot_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_UMG_Common_RedDot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_SPTxt_Content_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_SPTxt_Content_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_SPTxt_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_SPTxt_Content_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_SPTxt_Content_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_SPTxt_Content_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_SPTxt_Content_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_SPTxt_Content_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Undo_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Undo_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_Btn_Click_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Undo_Btn_Click_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Undo_Btn_Click_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Undo_Btn_Click_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Undo_Hover_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    Btn_Undo_Hover_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_Hover_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_Hover_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_Hover_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Undo_Hover_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Undo_Hover_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Undo_Hover_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_Hover_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_SPTxt_Content_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Undo_SPTxt_Content_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_SPTxt_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Undo_SPTxt_Content_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    Btn_Undo_SPTxt_Content_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Undo_SPTxt_Content_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Undo_SPTxt_Content_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Undo_SPTxt_Content_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Undo_Key_Console_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Undo_Key_Console_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Undo_Key_Console_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Btn_Undo_Key_Console_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Undo_Key_Console_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_Key_Console_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Undo_Key_Console_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Undo_Key_Console_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Undo_Key_Console_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Undo_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Undo_Key_Console_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_Key_Console_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Undo_Key_Console_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Undo_Key_Console_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Undo_Key_Console_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_Key_Console_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Undo_Key_Console_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Undo_Key_Console_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    Btn_Undo_Key_Console_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_Key_Console_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_Key_Console_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_Key_Console_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_Key_Console_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Undo_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Undo_Key_Console_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Undo_Key_Console_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_Key_Console_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Switcher_Btn_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Switcher_Btn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Switcher_Btn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Switcher_Btn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Switcher_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPTxt_Tups_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SPTxt_Tups_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SPTxt_Tups_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPTxt_Tups_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    SPTxt_Tups_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPTxt_Tups_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPTxt_Tups_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPTxt_Tups_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_Tips_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Panel_Tips_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Panel_Tips_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_Button_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Panel_Button_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Panel_Button_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_Button_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_NoItemTips_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    TextBlock_NoItemTips_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    TextBlock_NoItemTips_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_NoItemTips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_NoItemTips_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_NoItemTips_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UniFallView_VideoList_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UniFallView_VideoList_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UniFallView_VideoList_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UniFallView_VideoList_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RichTxt_describe_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RichTxt_describe_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RichTxt_describe_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RichTxt_describe_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    RichTxt_describe_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    RichTxt_describe_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    RichTxt_describe_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RichTxt_describe_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPScrollBox_Text_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SPScrollBox_Text_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SPScrollBox_Text_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPScrollBox_Text_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Switch_Content_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Switch_Content_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Switch_Content_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Switch_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Bg_Region_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Panel_Bg_Region_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Panel_Bg_Region_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_Bg_Region_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Bg_Region_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Panel_Bg_Region_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_DetailIcon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_DetailIcon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_DetailIcon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_DetailIcon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_DetailIcon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_DetailIcon_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_Bg_Deduction_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_Bg_Deduction_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_Bg_Deduction_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_Bg_Deduction_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Bg_Deduction_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Bg_Deduction_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_Bg_DecutionCommon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_Bg_DecutionCommon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_Bg_DecutionCommon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_Bg_DecutionCommon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Bg_DecutionCommon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Bg_DecutionCommon_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Panel_Bg_Deduction_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Panel_Bg_Deduction_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Panel_Bg_Deduction_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_Bg_Deduction_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Bg_Side_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_Bg_Side_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_Bg_Side_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_Bg_Side_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Bg_Side_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Bg_Side_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_Bg_Main_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_Bg_Main_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_Bg_Main_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_Bg_Main_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Bg_Main_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Bg_Main_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Switcher_Bg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Switcher_Bg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Switcher_Bg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Switcher_Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Icon_BG_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_Icon_BG_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_Icon_BG_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_Icon_BG_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Icon_BG_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Icon_BG_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Panel_Icon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Panel_Icon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Panel_Icon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_HypoTitle_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_HypoTitle_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_HypoTitle_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_HypoTitle_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_HypoTitle_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Txt_Title_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Txt_Title_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Txt_Title_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    Txt_Title_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Title_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Title_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Title_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_GamePad_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_GamePad_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_GamePad_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_GamePad_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_GamePad_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SPTxt_Tag_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SPTxt_Tag_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SPTxt_Tag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPTxt_Tag_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    SPTxt_Tag_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPTxt_Tag_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPTxt_Tag_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPTxt_Tag_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  self.CurType = nil
  self.CurID = nil
  self._PublishBtnVisible = false
  self._UndoBtnVisible = false
  self.PerformList = nil
  self.BindID_VideoEntryInitialized = nil
  self.BindID_VideoEntryReleased = nil
  self.VideoEntryBindMap = {}
  self.BindID_CloseGamepad = nil
  self.BindID_UndoClick = nil
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_ClueBoardNew_DetailPanel:OnUnInitialize()
  if self.BindID_VideoEntryInitialized then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindID_VideoEntryInitialized)
    self.BindID_VideoEntryInitialized = nil
  end
  if self.BindID_VideoEntryReleased then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindID_VideoEntryReleased)
    self.BindID_VideoEntryReleased = nil
  end
  if self.BindID_CloseGamepad then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindID_CloseGamepad)
    self.BindID_CloseGamepad = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self:_ClearBind()
end

function c_UMG_ClueBoardNew_DetailPanel:OnShow()
  local list = self.WidgetBP and self.WidgetBP.UniFallView_VideoList or nil
  if list and list.BP_OnEntryInitialized and not self.BindID_VideoEntryInitialized then
    self.BindID_VideoEntryInitialized = _SP.DelegateEntry:RegisterEntryInitializedDelegate(list.BP_OnEntryInitialized, self, self._OnVideoEntryInitialized)
  end
  if list and list.BP_OnEntryReleased and not self.BindID_VideoEntryReleased then
    self.BindID_VideoEntryReleased = _SP.DelegateEntry:RegisterEntryInitializedDelegate(list.BP_OnEntryReleased, self, self._OnVideoEntryReleased)
  end
  if self.WidgetBP.Button_GamePad and not self.BindID_CloseGamepad then
    self.BindID_CloseGamepad = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Button_GamePad.OnClicked, self, self._OnGamepadCloseDetail)
  end
  local undoBtn = self.WidgetBP and self.WidgetBP.Btn_Undo
  if undoBtn and undoBtn.Btn_Click and not self.BindID_UndoClick then
    self.BindID_UndoClick = _SP.DelegateEntry:RegisterMulticastCPPDelegate(undoBtn.Btn_Click.OnClicked, self, self.BindEvent_Btn_Undo_Btn_Click_OnClicked)
  end
  self:SetWidgetLuaBindingLocalizedText("Btn_Undo_SPTxt_Content_Text", 1755100070)
  if not self.InputDeviceChangedHandle then
    self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  end
end

function c_UMG_ClueBoardNew_DetailPanel:OnHidden()
  if self.BindID_VideoEntryInitialized then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindID_VideoEntryInitialized)
    self.BindID_VideoEntryInitialized = nil
  end
  if self.BindID_VideoEntryReleased then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindID_VideoEntryReleased)
    self.BindID_VideoEntryReleased = nil
  end
  if self.BindID_CloseGamepad then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindID_CloseGamepad)
    self.BindID_CloseGamepad = nil
  end
  if self.BindID_UndoClick then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindID_UndoClick)
    self.BindID_UndoClick = nil
  end
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  self:_ClearBind()
end

function c_UMG_ClueBoardNew_DetailPanel:SetDetails(detailsType, id)
  self.CurType = detailsType
  self.CurID = id
  local cfg = self.ParentSubModule and self.ParentSubModule.SubModuleConfig or nil
  local dt = cfg and cfg.DetailsType or nil
  self:_ApplyTag(detailsType, dt)
  self:_ApplyTitle(detailsType, id, dt)
  self:_ApplyDescribe(detailsType, id, dt)
  self:_ApplyBackground(detailsType, id, dt)
  self:_ApplyIcon(detailsType, dt)
  self:_ApplyPublishBtn(detailsType, id, dt)
  self:_ApplyPanelTips(detailsType, id, dt)
  self:_ApplyUndoBtn(detailsType, id, dt)
  self:_ApplySwitcherBtn()
  self:_ApplyVideoList(detailsType, id, dt)
end

function c_UMG_ClueBoardNew_DetailPanel:_ApplyTag(detailsType, dt)
  local id
  if dt then
    if detailsType == dt.Clue then
      id = Trans_DetailTag.Clue
    elseif detailsType == dt.Conclusion then
      id = Trans_DetailTag.Conclusion
    elseif detailsType == dt.Ending then
      id = Trans_DetailTag.Ending
    elseif detailsType == dt.Story then
      id = Trans_DetailTag.MainStage
    end
  end
  if id then
    self:SetWidgetLuaBindingLocalizedText("SPTxt_Tag_Text", id)
  else
    self:SetWidgetLuaBindingValue("SPTxt_Tag_Text", "")
  end
end

function c_UMG_ClueBoardNew_DetailPanel:_ApplyTitle(detailsType, id, dt)
  local titleText = string.format("ID:%s", tostring(id))
  if dt then
    local TableType = _SP.DataManager.DBConfig.TableType
    if detailsType == dt.Clue then
      local row = _SP.DataManager:GetTableRowByID(TableType.C_CaseClueUITable, id)
      if row then
        titleText = _SP.MultiLanguageManager:GetLanguageTransData(row.CardNameID)
      end
    elseif detailsType == dt.Ending then
      local row = _SP.DataManager:GetTableRowByID(TableType.C_CaseConclusionUITable, id)
      if row then
        titleText = _SP.MultiLanguageManager:GetLanguageTransData(row.CardNameID)
      end
    elseif detailsType == dt.Story then
      local row = _SP.DataManager:GetTableRowByID(TableType.C_CaseUITable, id)
      if row then
        titleText = _SP.MultiLanguageManager:GetLanguageTransData(row.NameID)
      end
    end
    if detailsType == dt.Conclusion then
      self:SetWidgetLuaBindingValue("Txt_Title_Visibility", UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue("Img_HypoTitle_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    else
      self:SetWidgetLuaBindingValue("Img_HypoTitle_Visibility", UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue("Txt_Title_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
  self:SetWidgetLuaBindingValue("Txt_Title_Text", titleText)
end

function c_UMG_ClueBoardNew_DetailPanel:_ApplyDescribe(detailsType, id, dt)
  local descText = ""
  if dt then
    local TableType = _SP.DataManager.DBConfig.TableType
    if detailsType == dt.Clue then
      local row = _SP.DataManager:GetTableRowByID(TableType.C_CaseClueUITable, id)
      if row then
        descText = _SP.MultiLanguageManager:GetLanguageTransData(row.DetailDescID)
      else
        _SP.Logger.LogWarn("c_UMG_ClueBoardNew_DetailPanel:_ApplyDescribe - \230\156\170\230\137\190\229\136\176\231\186\191\231\180\162 UI \233\133\141\231\189\174, ClueID=%d", id)
      end
    elseif detailsType == dt.Conclusion or detailsType == dt.Ending then
      local row = _SP.DataManager:GetTableRowByID(TableType.C_CaseConclusionUITable, id)
      if row then
        descText = _SP.MultiLanguageManager:GetLanguageTransData(row.DetailDescID)
      else
        _SP.Logger.LogWarn("c_UMG_ClueBoardNew_DetailPanel:_ApplyDescribe - \230\156\170\230\137\190\229\136\176\231\187\147\232\174\186 UI \233\133\141\231\189\174, ConclusionID=%d", id)
      end
    elseif detailsType == dt.Story then
      local row = _SP.DataManager:GetTableRowByID(TableType.C_CaseUITable, id)
      if row then
        descText = _SP.MultiLanguageManager:GetLanguageTransData(row.DescID)
      end
    end
  end
  self:SetWidgetLuaBindingValue("RichTxt_describe_Text", descText)
end

function c_UMG_ClueBoardNew_DetailPanel:_ApplyBackground(detailsType, id, dt)
  if not dt then
    return
  end
  local bgIndex = 0
  if detailsType == dt.Clue then
    bgIndex = e_CBN_DetailBgIndex.Card
    local row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CaseClueUITable, id)
    local iconPath = row and row.CardImagePath or ""
    if "" ~= iconPath and self.IconLoader then
      self.IconLoader:LoadIcon(iconPath, self, self._OnDetailBgIconLoaded, self.WidgetBP, "Img_DetailIcon", "BigWorld")
    end
  elseif detailsType == dt.Conclusion or detailsType == dt.Ending then
    bgIndex = e_CBN_DetailBgIndex.Conclusion
  elseif detailsType == dt.Story then
    local caseID = math.floor(id)
    local caseBoardMain = self.ParentSubModule and self.ParentSubModule:GetSubModuleSystem("CaseBoardMain")
    if caseBoardMain and caseBoardMain.CaseSys then
      local caseType = caseBoardMain.CaseSys:GetCaseType(caseID)
      bgIndex = e_CBN_CaseTypeBgIndex[caseType] or e_CBN_DetailBgIndex.Main
      local widgetName = e_CBN_DetailBgWidgetName[bgIndex]
      local caseRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CaseUITable, caseID)
      local caseListIcon = caseRow and caseRow.CaseListIcon or ""
      if "" ~= caseListIcon and widgetName and self.IconLoader then
        self.IconLoader:LoadIcon(caseListIcon, self, self._OnDetailBgIconLoaded, self.WidgetBP, widgetName)
      end
    else
      bgIndex = e_CBN_DetailBgIndex.Main
    end
  end
  self:SetWidgetLuaBindingValue("Switcher_Bg_ActiveWidgetIndex", bgIndex)
end

function c_UMG_ClueBoardNew_DetailPanel:_ResolveDetailBgImageWidget(imageName)
  local bp = self.WidgetBP
  if not bp then
    return nil
  end
  if "Panel_Bg_Deduction" == imageName then
    return bp.Img_Bg_Deduction
  end
  return bp[imageName]
end

function c_UMG_ClueBoardNew_DetailPanel:_ApplyIcon(detailsType, dt)
  if not dt then
    return
  end
  local visible = detailsType == dt.Clue or detailsType == dt.Story
  local vis = visible and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("Panel_Icon_Visibility", vis)
end

function c_UMG_ClueBoardNew_DetailPanel:_OnDetailBgIconLoaded(ImageObject, WidgetBP, ImageName)
  local img = self:_ResolveDetailBgImageWidget(ImageName)
  if img and img.SetBrushFromTexture then
    img:SetBrushFromTexture(ImageObject, false)
  end
end

function c_UMG_ClueBoardNew_DetailPanel:_ApplyPublishBtn(detailsType, id, dt)
  if not dt then
    self._PublishBtnVisible = false
    self:_RefreshKeyConsolePrompts()
    return
  end
  local visible = detailsType == dt.Ending
  if visible then
    local sm = self.ParentSubModule
    local caseID = sm and sm.GetCurrentCaseID and sm:GetCurrentCaseID() or nil
    local caseModule = sm and sm.GetOtherSubModule and sm:GetOtherSubModule("CaseModule")
    local caseObj = caseModule and caseID and caseModule.GetCaseData and caseModule:GetCaseData(caseID) or nil
    if caseObj then
      if caseObj.GetBackState then
        local st = caseObj:GetBackState()
        if st.Locked or st.AfterDone then
          visible = false
        end
      end
      if visible and lt_CSM_CBN_CaseEndingUI.HasPublishedAnyEndingForCase(caseObj, caseID) then
        visible = false
      end
    end
  end
  self._PublishBtnVisible = visible
  if visible then
    self:SetWidgetLuaBindingLocalizedText("UMG_ClueBoardNew_DetailPanel_PublishBtn_SPTxt_Content_Text", 1755100029)
  end
  self:_RefreshKeyConsolePrompts()
end

function c_UMG_ClueBoardNew_DetailPanel:_ApplyPanelTips(detailsType, id, dt)
  if not dt then
    return
  end
  local visible = false
  if detailsType == dt.Ending then
    local sm = self.ParentSubModule
    local caseID = sm and sm.GetCurrentCaseID and sm:GetCurrentCaseID() or nil
    local caseModule = sm and sm.GetOtherSubModule and sm:GetOtherSubModule("CaseModule")
    local caseObj = caseModule and caseID and caseModule.GetCaseData and caseModule:GetCaseData(caseID) or nil
    if caseObj and caseID and lt_CSM_CBN_CaseEndingUI.HasPublishedAnyEndingForCase(caseObj, caseID) then
      visible = true
    end
  end
  local vis = visible and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("Panel_Tips_Visibility", vis)
  self:SetWidgetLuaBindingLocalizedText("SPTxt_Tups_Text", 1755100030)
end

function c_UMG_ClueBoardNew_DetailPanel:_ApplyUndoBtn(detailsType, id, dt)
  if not dt then
    self._UndoBtnVisible = false
    self:_RefreshKeyConsolePrompts()
    return
  end
  local visible = false
  if detailsType == dt.Clue then
    local dragSys = self.ParentSubModule and self.ParentSubModule.GetSubModuleSystem and self.ParentSubModule:GetSubModuleSystem("ClueDrag") or nil
    if dragSys and dragSys.IsClueRecallable then
      visible = dragSys:IsClueRecallable(id)
    end
    _SP.Logger.LogFormat("[CBN_ClueUndo] \232\175\166\230\131\133\229\177\149\231\164\186\231\186\191\231\180\162\229\143\175\230\146\164\228\184\139\229\136\164\229\174\154 ClueID=%d -> %s", id, tostring(visible))
  end
  self._UndoBtnVisible = visible
  self:SetWidgetLuaBindingValue("Btn_Undo_Btn_Click_bIsEnabled", visible)
  self:_RefreshKeyConsolePrompts()
end

function c_UMG_ClueBoardNew_DetailPanel:_RefreshKeyConsolePrompts()
  local isGamepad = 2 == _SP.GameSettingSystem:GetCurrentInputDevice()
  local bShowPublishKey = isGamepad and self._PublishBtnVisible == true
  local publishKeyVis = bShowPublishKey and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_Visibility", publishKeyVis)
  if bShowPublishKey then
    self:SetWidgetLuaBindingLocalizedText("UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_Txt_Key_Text", 1000001004)
  end
  local undoBtn = self.WidgetBP and self.WidgetBP.Btn_Undo
  local keyConsole = undoBtn and undoBtn.Key_Console
  if keyConsole and keyConsole.SetVisibility then
    local bShowUndoKey = isGamepad and true == self._UndoBtnVisible
    local undoKeyVis = bShowUndoKey and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
    keyConsole:SetVisibility(undoKeyVis)
    if bShowUndoKey and keyConsole.WBPSetText then
      keyConsole:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001004))
    end
  end
end

function c_UMG_ClueBoardNew_DetailPanel:OnInputDeviceChanged(deviceType)
  self:_RefreshKeyConsolePrompts()
end

function c_UMG_ClueBoardNew_DetailPanel:_ApplySwitcherBtn()
  local index
  if self._PublishBtnVisible then
    index = 1
  elseif self._UndoBtnVisible then
    index = 0
  end
  if nil == index then
    self:SetWidgetLuaBindingValue("Switcher_Btn_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  self:SetWidgetLuaBindingValue("Switcher_Btn_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Switcher_Btn_ActiveWidgetIndex", index)
end

function c_UMG_ClueBoardNew_DetailPanel:BindEvent_Btn_Undo_Btn_Click_OnClicked()
  _SP.Logger.LogFormat("[CBN_ClueUndo] DetailPanel \230\146\164\228\184\139\230\140\137\233\146\174\232\162\171\231\130\185\229\135\187 ClueID=%d", self.CurID)
  local sys = self.ParentSubModule and self.ParentSubModule.GetSubModuleSystem and self.ParentSubModule:GetSubModuleSystem("DetailPanel") or nil
  if sys and sys.RequestUnPutClue then
    sys:RequestUnPutClue(self.CurID)
  else
    _SP.Logger.LogWarn("[CBN_ClueUndo] DetailPanel \230\146\164\228\184\139\230\140\137\233\146\174\232\162\171\231\130\185\229\135\187\228\189\134 DetailPanel System \231\188\186\229\164\177 ClueID=%d", self.CurID)
  end
end

function c_UMG_ClueBoardNew_DetailPanel:_ApplyVideoList(detailsType, id, dt)
  if not dt then
    return
  end
  if detailsType ~= dt.Story then
    self:SetWidgetLuaBindingValue("Switch_Content_ActiveWidgetIndex", e_CBN_DetailContentIndex.Text)
    return
  end
  local bp = self.WidgetBP
  local list = bp and bp.UniFallView_VideoList or nil
  local caseID = id
  local caseModule = self.ParentSubModule:GetOtherSubModule("CaseModule")
  local caseSys = caseModule and caseModule.SubSystems.Case or nil
  local caseData = caseSys and caseSys:GetCaseData(math.floor(caseID)) or nil
  self.PerformList = {}
  if caseData and caseData.GetPerforms then
    self.PerformList = caseData:GetPerforms()
  end
  if #self.PerformList > 1 then
    local reversed = {}
    for i = #self.PerformList, 1, -1 do
      reversed[#reversed + 1] = self.PerformList[i]
    end
    self.PerformList = reversed
  end
  if #self.PerformList > 0 then
    self:SetWidgetLuaBindingValue("Switch_Content_ActiveWidgetIndex", e_CBN_DetailContentIndex.VideoList)
    self:_ClearBind()
    if list and list.BP_SetListItems then
      list:BP_SetListItems(#self.PerformList)
    end
  else
    self:SetWidgetLuaBindingValue("Switch_Content_ActiveWidgetIndex", e_CBN_DetailContentIndex.Text)
  end
end

function c_UMG_ClueBoardNew_DetailPanel:_ClearBind()
  for _, bindID in pairs(self.VideoEntryBindMap or {}) do
    _SP.DelegateEntry:UnRegisterCppDelegate(bindID)
  end
  self.VideoEntryBindMap = {}
end

function c_UMG_ClueBoardNew_DetailPanel:_OnVideoEntryInitialized(DelegateID, Index, Widget)
  local item = self.PerformList and self.PerformList[Index + 1] or nil
  local name = ""
  local prefix = _SP.MultiLanguageManager:GetLanguageTransData(TEMP_STORY_VIDEO_NAME_LANG_ID)
  name = prefix .. Index + 1
  Widget.Txt_Name:SetText(name)
  local performID = item and item.ID or nil
  if performID and Widget.Btn_ClickArea and Widget.Btn_ClickArea.OnClicked then
    local oldBindID = self.VideoEntryBindMap[Index]
    if oldBindID then
      _SP.DelegateEntry:UnRegisterCppDelegate(oldBindID)
    end
    local bindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self._OnVideoEntryClicked, performID)
    self.VideoEntryBindMap[Index] = bindID
  end
end

function c_UMG_ClueBoardNew_DetailPanel:_OnVideoEntryClicked(_DelegateID, PerformID)
  local sm = self.ParentSubModule
  if sm and sm.Delegate_EnterDramaState then
    sm.Delegate_EnterDramaState:Broadcast(PerformID)
  end
end

function c_UMG_ClueBoardNew_DetailPanel:_OnVideoEntryReleased(_DelegateID, Index, Widget)
  local bindID = self.VideoEntryBindMap[Index]
  if bindID then
    _SP.DelegateEntry:UnRegisterCppDelegate(bindID)
    self.VideoEntryBindMap[Index] = nil
  end
end

function c_UMG_ClueBoardNew_DetailPanel:BindEvent_UMG_ClueBoardNew_DetailPanel_PublishBtn_Btn_ClickArea_OnClicked()
  local sm = self.ParentSubModule
  local sys = sm and sm.GetSubModuleSystem and sm:GetSubModuleSystem("DetailPanel") or nil
  if sys then
    sys:OnPublishClicked()
  end
end

function c_UMG_ClueBoardNew_DetailPanel:_OnGamepadCloseDetail()
  local sys = self.ParentSubModule and self.ParentSubModule.GetSubModuleSystem and self.ParentSubModule:GetSubModuleSystem("DetailPanel") or nil
  if sys then
    sys:Hide()
  end
end

return c_UMG_ClueBoardNew_DetailPanel
