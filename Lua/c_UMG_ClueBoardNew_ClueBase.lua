local lt_CSM_CBN_CaseWidgetTable = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/lt_CSM_CBN_CaseWidgetTable")
local lt_CSM_CBN_CaseWidgetStyleApply = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/lt_CSM_CBN_CaseWidgetStyleApply")
local Logger = require("Global.Common.Logger")
local BoardUMGTypeEnum = _SP.DataManager.DataEnumTypeConfig.BoardUMGType

local function GetCaseConstSizeList(key)
  local t = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseConfig)
  local raw = t and t[key]
  local out = {}
  if nil == raw then
    return out
  end
  for seg in tostring(raw):gmatch("[^#]+") do
    local w, h = seg:match("^(%d+)%s*[xX]%s*(%d+)$")
    if w and h then
      out[#out + 1] = tonumber(w)
      out[#out + 1] = tonumber(h)
    end
  end
  return out
end

local c_UMG_ClueBoardNew_ClueBase = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
c_UMG_ClueBoardNew_ClueBase.AddBtnPanelState = {
  Normal = 0,
  Correct = 1,
  Error = 2
}

function c_UMG_ClueBoardNew_ClueBase:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_ClueBoardNew_SidePanel_Txt_SidePanelTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ClueBoardNew_SidePanel_Txt_SidePanelDes_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    AddButtonList_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_Btn_Right_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_Btn_Right_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ClueBoardNew_DragPanel_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ClueBoardNew_DragPanel_Txt_DragHint_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    AddButtonList_Btn_Right_Switcher_Device_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    AddButtonList_Btn_Left_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_Btn_Left_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    AddButtonList_Btn_Left_Switcher_Device_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_ClueBoardNew_DragPanel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Switcher_ListState_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Top_Img_Bg_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Top_Img_Bg_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Top_Img_Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Img_Bg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_Img_Bg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Img_Bg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_Img_Bg_Line_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Top_Img_Bg_Line_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Top_Img_Bg_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Img_Bg_Line_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_Img_Bg_Line_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Img_Bg_Line_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_WBP_Common_Title_Img_Icon_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Top_WBP_Common_Title_Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Top_WBP_Common_Title_Img_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Img_Icon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Title_Img_Icon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Title_Img_Icon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_WBP_Common_Title_Size_Title_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Title_Size_Title_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Title_Size_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Size_Title_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Title_Size_Title_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Title_Size_Title_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Title_Txt_System_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Title_Txt_System_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Title_Txt_System_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_System_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Title_Txt_System_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_WBP_Common_Title_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Title_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Title_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Title_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Title_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Title_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_Slot_TabPC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Slot_TabPC_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_Slot_TabPC_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Slot_TabPC_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Btn_Info_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Btn_Info_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Btn_Info_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Btn_Info_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Btn_Info_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_UMG_Common_TopInfo_Group_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Top_UMG_Common_TopInfo_Group_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Top_Btn_Home_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Btn_Home_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_Btn_Home_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_Btn_Home_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Btn_Home_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_Btn_Home_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Btn_Home_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Img_Return_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Img_Return_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Img_Return_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Img_Return_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Img_Return_Hover_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Img_Return_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Img_Return_Hover_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Img_Return_Hover_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Img_Return_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Img_Return_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Img_Return_Hover_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Img_Return_Hover_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Slot_DetailPanel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_DetailPanel_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slot_DetailPanel_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Slot_DetailPanel_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_SidePanel_Txt_SidePanelTitle_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_ClueBoardNew_SidePanel_Txt_SidePanelTitle_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_SidePanel_Txt_SidePanelTitle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_SidePanel_Txt_SidePanelTitle_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_SidePanel_Txt_SidePanelTitle_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_SidePanel_Txt_SidePanelTitle_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_SidePanel_Txt_SidePanelDes_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_ClueBoardNew_SidePanel_Txt_SidePanelDes_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_SidePanel_Txt_SidePanelDes_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_SidePanel_Txt_SidePanelDes_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_SidePanel_Txt_SidePanelDes_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_SidePanel_Txt_SidePanelDes_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_SidePanel_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_SidePanel_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_SidePanel_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_SidePanel_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_SidePanel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_SidePanel_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_SidePanel_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_SidePanel_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Switcher_ListState_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Switcher_ListState_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Switcher_ListState_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Switcher_ListState_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UniFallView_Item_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UniFallView_Item_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UniFallView_Item_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UniFallView_Item_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    TextBlock_NoItemTips_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    TextBlock_NoItemTips_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_NoItemTips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_NoItemTips_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_NoItemTips_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    TextBlock_NoItemTips_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Slot_DragArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_DragArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slot_DragArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Slot_DragArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_DragPanel_CanvasPanel_Input_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_DragPanel_CanvasPanel_Input_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DragPanel_CanvasPanel_Input_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DragPanel_CanvasPanel_Input_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_DragPanel_Img_HotSpot_Error_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_ClueBoardNew_DragPanel_Img_HotSpot_Error_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_ClueBoardNew_DragPanel_Img_HotSpot_Error_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_DragPanel_Img_HotSpot_Error_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DragPanel_Img_HotSpot_Error_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DragPanel_Img_HotSpot_Error_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_DragPanel_Img_HotSpot_Normal_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_ClueBoardNew_DragPanel_Img_HotSpot_Normal_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_ClueBoardNew_DragPanel_Img_HotSpot_Normal_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_DragPanel_Img_HotSpot_Normal_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DragPanel_Img_HotSpot_Normal_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DragPanel_Img_HotSpot_Normal_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_DragPanel_Hover_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DragPanel_Hover_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DragPanel_Hover_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_ClueBoardNew_DragPanel_Hover_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ClueBoardNew_DragPanel_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_DragPanel_Hover_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DragPanel_Hover_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DragPanel_Hover_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DragPanel_Hover_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DragPanel_Hover_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_ClueBoardNew_DragPanel_Txt_Title_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DragPanel_Txt_Title_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DragPanel_Txt_Title_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DragPanel_Txt_Title_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DragPanel_Txt_Title_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    UMG_ClueBoardNew_DragPanel_Txt_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_DragPanel_Txt_Title_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DragPanel_Txt_Title_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_DragPanel_DragWidget_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_DragPanel_DragWidget_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DragPanel_DragWidget_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DragPanel_DragWidget_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_DragPanel_Switcher_DragAreaBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_DragPanel_Switcher_DragAreaBg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DragPanel_Switcher_DragAreaBg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DragPanel_Switcher_DragAreaBg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_DragPanel_Switcher_DragAreaBg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_ClueBoardNew_DragPanel_Txt_DragHint_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DragPanel_Txt_DragHint_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DragPanel_Txt_DragHint_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DragPanel_Txt_DragHint_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DragPanel_Txt_DragHint_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    UMG_ClueBoardNew_DragPanel_Txt_DragHint_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_DragPanel_Txt_DragHint_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DragPanel_Txt_DragHint_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_DragPanel_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DragPanel_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DragPanel_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DragPanel_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DragPanel_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DragPanel_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DragPanel_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    AddButtonList_Panel_Scale_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_Panel_Scale_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Panel_Scale_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Panel_Scale_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    AddButtonList_Btn_Left_Switcher_Device_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_Btn_Left_Switcher_Device_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Btn_Left_Switcher_Device_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Left_Switcher_Device_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    AddButtonList_Btn_Left_Img_Icon_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    AddButtonList_Btn_Left_Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    AddButtonList_Btn_Left_Img_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_Btn_Left_Img_Icon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Btn_Left_Img_Icon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Left_Img_Icon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    AddButtonList_Btn_Left_Img_Hover_Right_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    AddButtonList_Btn_Left_Img_Hover_Right_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    AddButtonList_Btn_Left_Img_Hover_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_Btn_Left_Img_Hover_Right_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Btn_Left_Img_Hover_Right_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Left_Img_Hover_Right_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    AddButtonList_Btn_Left_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Left_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    AddButtonList_Btn_Left_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_Btn_Left_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Btn_Left_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    AddButtonList_Btn_Left_UMG_InputPrompt_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Left_UMG_InputPrompt_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Left_UMG_InputPrompt_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    AddButtonList_Btn_Left_UMG_InputPrompt_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Left_UMG_InputPrompt_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Left_UMG_InputPrompt_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Left_UMG_InputPrompt_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Left_UMG_InputPrompt_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    AddButtonList_Btn_Left_UMG_InputPrompt_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_Btn_Left_UMG_InputPrompt_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Btn_Left_UMG_InputPrompt_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Left_UMG_InputPrompt_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    AddButtonList_Btn_Left_UMG_InputPrompt_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_Btn_Left_UMG_InputPrompt_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Btn_Left_UMG_InputPrompt_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Left_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    AddButtonList_Btn_Left_UMG_InputPrompt_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Btn_Left_UMG_InputPrompt_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Btn_Left_UMG_InputPrompt_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Btn_Left_UMG_InputPrompt_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_Btn_Left_UMG_InputPrompt_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Left_UMG_InputPrompt_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    AddButtonList_Btn_Left_UMG_InputPrompt_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    AddButtonList_Btn_Left_UMG_InputPrompt_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    AddButtonList_Btn_Left_UMG_InputPrompt_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    AddButtonList_Btn_Left_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Left_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Left_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Left_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_Btn_Left_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Btn_Left_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Left_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    AddButtonList_List_AddBtn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_List_AddBtn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_List_AddBtn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_List_AddBtn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    AddButtonList_Btn_Right_Switcher_Device_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_Btn_Right_Switcher_Device_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Btn_Right_Switcher_Device_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Right_Switcher_Device_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    AddButtonList_Btn_Right_Img_Icon_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    AddButtonList_Btn_Right_Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    AddButtonList_Btn_Right_Img_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_Btn_Right_Img_Icon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Btn_Right_Img_Icon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Right_Img_Icon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    AddButtonList_Btn_Right_Img_Hover_Right_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    AddButtonList_Btn_Right_Img_Hover_Right_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    AddButtonList_Btn_Right_Img_Hover_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_Btn_Right_Img_Hover_Right_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Btn_Right_Img_Hover_Right_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Right_Img_Hover_Right_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    AddButtonList_Btn_Right_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Right_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    AddButtonList_Btn_Right_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_Btn_Right_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Btn_Right_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    AddButtonList_Btn_Right_UMG_InputPrompt_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Right_UMG_InputPrompt_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Right_UMG_InputPrompt_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    AddButtonList_Btn_Right_UMG_InputPrompt_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Right_UMG_InputPrompt_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Right_UMG_InputPrompt_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Right_UMG_InputPrompt_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Right_UMG_InputPrompt_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    AddButtonList_Btn_Right_UMG_InputPrompt_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_Btn_Right_UMG_InputPrompt_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Btn_Right_UMG_InputPrompt_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Right_UMG_InputPrompt_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    AddButtonList_Btn_Right_UMG_InputPrompt_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_Btn_Right_UMG_InputPrompt_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Btn_Right_UMG_InputPrompt_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Right_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    AddButtonList_Btn_Right_UMG_InputPrompt_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Btn_Right_UMG_InputPrompt_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Btn_Right_UMG_InputPrompt_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Btn_Right_UMG_InputPrompt_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_Btn_Right_UMG_InputPrompt_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Right_UMG_InputPrompt_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    AddButtonList_Btn_Right_UMG_InputPrompt_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    AddButtonList_Btn_Right_UMG_InputPrompt_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    AddButtonList_Btn_Right_UMG_InputPrompt_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    AddButtonList_Btn_Right_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Right_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Right_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Right_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_Btn_Right_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Btn_Right_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Right_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    AddButtonList_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_Btn_Home_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Top_Btn_Home_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Btn_Home_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    Panel_DragArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_DragArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_DragArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Panel_DragArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Close_Left_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Close_Left_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Close_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Close_Left_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Close_Left_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Close_Right_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Close_Right_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Close_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Close_Right_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Close_Right_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Close_Top_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Close_Top_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Close_Top_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Close_Top_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Close_Top_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Close_Bottom_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Close_Bottom_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Close_Bottom_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Close_Bottom_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Close_Bottom_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  self.DragSys = self:GetSubModuleSystem("ClueDrag")
  self.CaseModule = self:GetOtherSubModule("CaseModule")
  self.CaseSys = self.CaseModule.SubSystems.Case
  self.ScenarioSys = _SP.ModuleManager.CurrentModule.SubModules.ScenarioModule.SubSystems.ScenarioSys
  self.HandDragBindIDList = {}
  self.HandEntryWidgetMap = {}
  self.AddBtnClickBindMap = {}
  self.AddBtnEntryWidgetMap = {}
  self.SelectedAddBtnEntryWidget = nil
  self.ClueList = {}
  self.RecordedClueID = nil
  self.RecordedType = nil
  self._DetailOpenedForActiveDrag = nil
  self._bClosingForPlace = nil
  self.BindID_SessionUIRefresh = nil
  self.BindID_HandInit = nil
  self.BindID_HandReleased = nil
  self.BindID_HandListFinished = nil
  self.BindID_AddBtnInit = nil
  self.BindID_AddBtnReleased = nil
  self.DragWidgetBindID_Enter = nil
  self.DragWidgetBindID_Leave = nil
  self.DragWidgetBindID_Drop = nil
  self.BindID_CloseLeft = nil
  self.BindID_CloseRight = nil
  self.BindID_CloseTop = nil
  self.BindID_CloseBottom = nil
  self.BindID_TopClose = nil
  self.BindID_BtnLeft = nil
  self.BindID_BtnRight = nil
  self.InputDeviceChangedHandle = nil
  self:_BindDragAndListsAndClose()
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_ClueBoardNew_ClueBase:OnUnInitialize()
  self:_UnbindDragAndListsAndClose()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_ClueBoardNew_ClueBase:OnShow()
  self.SelectedHandClueID = nil
  self._PrevSelectedHandClueID = nil
  self._LastFocusedAddBtnNodeId = nil
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  local handList = self:_GetHandListWidget()
  self.BindID_HandListFinished = _SP.DelegateEntry:RegisterMulticastCPPDelegate(handList.BP_OnListInitFinished, self, self.OnHandListInitFinished)
  self.DragSys:SetCurrentCaseID(self.ParentSubModule:GetCurrentCaseID())
  self.DragSys:OnClueBaseOpened()
  self.DragSys:SetClueBaseVisible(true)
  self:_RefreshTopBar()
  self:_ShowStaticSideTexts()
  self:RefreshHandList()
  self:InitAddBtnList()
  self:RefreshDragPanelVisibility()
  self:_RefreshAddButtonListInputPrompts(_SP.GameSettingSystem:GetCurrentInputDevice())
  self:_RefreshDragPanelTitle(self.DragSys:GetSelectedNodeId())
  self.ViewModel:GetWidgetLuaObject("UMG_ClueBoardNew_Panel"):EnterDragClueStateIfNeeded()
  self:_PlayDragPanelPanelIn()
  local panel = self:_ResolveDragPanelWidget()
  panel.Switcher_DragAreaBg:SetActiveWidgetIndex(self.AddBtnPanelState.Normal)
  self:SetWidgetLuaBindingValue("UMG_ClueBoardNew_DragPanel_DragWidget_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  _SP.Logger.LogFormat("[CBN_DragClose] OnShow \230\137\147\229\188\128\230\139\150\230\139\189\233\157\162\230\157\191 -> DragWidget \233\157\158\229\143\175\229\145\189\228\184\173\230\181\139\232\175\149")
  self:FocusHandClueList()
end

function c_UMG_ClueBoardNew_ClueBase:OnHidden()
  _SP.Logger.LogFormat("[CBN_DragClose] ClueBase OnHidden \232\167\166\229\143\145")
  self._bClosingForPlace = nil
  self.DragSys:OnClueBaseClosed()
  self:ClearSidebarBind()
  local detailSys = self.ParentSubModule:GetSubModuleSystem("DetailPanel")
  detailSys:Hide()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  if self.BindID_HandListFinished then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindID_HandListFinished)
    self.BindID_HandListFinished = nil
  end
end

function c_UMG_ClueBoardNew_ClueBase:OnCloseButtonClicked()
  self:CloseSelf(false)
end

function c_UMG_ClueBoardNew_ClueBase:OnExitKeyExecute()
  self.bExitFromKey = true
  self:OnCloseButtonClicked()
  return true
end

function c_UMG_ClueBoardNew_ClueBase:CloseSelf(bForPlace)
  self._bClosingForPlace = bForPlace or false
  local dragSys = self.ParentSubModule:GetSubModuleSystem("ClueDrag")
  local visible = dragSys and dragSys.bClueBaseVisible or nil
  _SP.Logger.LogFormat("[CBN_DragClose] CloseSelf bForPlace=%s bClueBaseVisible=%s", tostring(self._bClosingForPlace), tostring(visible))
  self:_PlayDragPanelPanelOut()
end

function c_UMG_ClueBoardNew_ClueBase:_PlayDragPanelPanelIn()
  local panel = self:_ResolveDragPanelWidget()
  if panel and panel.Panel_In then
    panel:PlayAnimation(panel.Panel_In)
  end
  local side = self.WidgetBP and self.WidgetBP.UMG_ClueBoardNew_SidePanel
  if side and side.Common_In then
    side:PlayAnimation(side.Common_In)
  end
end

function c_UMG_ClueBoardNew_ClueBase:_PlayDragPanelPanelOut()
  local panel = self:_ResolveDragPanelWidget()
  if not panel then
    _SP.Logger.LogFormat("[CBN_DragClose] _PlayDragPanelPanelOut panel=nil \231\155\180\230\142\165\229\133\179\233\151\173")
    self:_DoCloseWidget()
    return
  end
  local anim = self._bClosingForPlace and panel.Panel_Out or panel.Panel_Out_BackAddBtn
  _SP.Logger.LogFormat("[CBN_DragClose] _PlayDragPanelPanelOut bForPlace=%s anim=%s", tostring(self._bClosingForPlace), tostring(anim and "\230\156\137" or "nil"))
  if anim then
    panel:PlayAnimation(anim)
  end
  local side = self.WidgetBP and self.WidgetBP.UMG_ClueBoardNew_SidePanel
  if side and side.Common_Out then
    side:PlayAnimation(side.Common_Out)
  end
  self:_DoCloseWidget()
end

function c_UMG_ClueBoardNew_ClueBase:_DoCloseWidget()
  _SP.Logger.LogFormat("[CBN_DragClose] _DoCloseWidget \229\185\191\230\146\173 Delegate_ToUIopState")
  self.ParentSubModule.Delegate_ToUIopState:Broadcast()
end

function c_UMG_ClueBoardNew_ClueBase:_RefreshDragPanelTitle(nodeID)
  local placed, total
  if not nodeID then
    local panelCtrl = self.ViewModel and self.ViewModel:GetWidgetLuaObject("UMG_ClueBoardNew_Panel")
    local activeID = panelCtrl and panelCtrl.GetActiveDragAddBtnID and panelCtrl:GetActiveDragAddBtnID() or nil
    if activeID then
      placed, total = self.DragSys:GetAddBtnClueStatusByAddBtnID(activeID)
    end
  end
  if not placed then
    placed, total = self.DragSys:GetAddBtnClueStatus(nodeID)
  end
  self:SetWidgetLuaBindingLocalizedText("UMG_ClueBoardNew_DragPanel_Txt_Title_Text", 1755100018)
  self:_RefreshDragAreaSizeByClueCount(total or 0)
end

function c_UMG_ClueBoardNew_ClueBase:_RefreshDragAreaSizeByClueCount(clueCount)
  clueCount = clueCount and math.floor(clueCount) or 0
  local width, height
  local layoutValues = GetCaseConstSizeList("DragAreaSizeByClueNumber")
  if #layoutValues >= 2 and clueCount > 0 then
    local pairCount = math.floor(#layoutValues / 2)
    local idx = math.max(1, math.min(clueCount, pairCount))
    width = layoutValues[(idx - 1) * 2 + 1]
    height = layoutValues[(idx - 1) * 2 + 2]
  end
  if not (width and height) or width <= 0 or height <= 0 then
    if not self:_InitDragAreaDefaultSize() then
      return
    end
    width, height = self._DragAreaDefaultSize.X, self._DragAreaDefaultSize.Y
    _SP.Logger.LogFormat("[CBN_DragArea] Slot_DragArea \229\176\186\229\175\184\229\155\158\232\144\189\232\174\190\232\174\161\229\176\186\229\175\184 clueCount=%d size=%dx%d", clueCount, width, height)
  else
    _SP.Logger.LogFormat("[CBN_DragArea] Slot_DragArea \230\140\137\230\167\189\228\189\141\230\149\176\233\128\130\233\133\141 clueCount=%d size=%dx%d", clueCount, width, height)
  end
  if not self._DragAreaSlot then
    local root = self.WidgetBP
    local dragArea = root and root.Slot_DragArea
    if not dragArea then
      return
    end
    self._DragAreaSlot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(dragArea)
  end
  if self._DragAreaSlot then
    self._DragAreaSlot:SetSize(UE.FVector2D(width, height))
  end
end

function c_UMG_ClueBoardNew_ClueBase:_InitDragAreaDefaultSize()
  if self._DragAreaDefaultSize then
    return true
  end
  local root = self.WidgetBP
  local dragArea = root and root.Slot_DragArea
  if not dragArea then
    return false
  end
  local slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(dragArea)
  if not slot then
    return false
  end
  local curSize = slot:GetSize()
  local minX, minY = 100, 100
  self._DragAreaDefaultSize = UE.FVector2D(curSize.X > 0 and curSize.X or minX, curSize.Y > 0 and curSize.Y or minY)
  return true
end

function c_UMG_ClueBoardNew_ClueBase:OnSessionUIRefresh()
  self:RefreshHandList()
  self:InitAddBtnList()
  self:RefreshDragPanelVisibility()
  self:_RefreshDragPanelTitle(self.DragSys:GetSelectedNodeId())
end

function c_UMG_ClueBoardNew_ClueBase:_ResolveDragPanelWidget()
  local root = self.WidgetBP
  if not root then
    return nil
  end
  return root.UMG_ClueBoardNew_DragPanel
end

function c_UMG_ClueBoardNew_ClueBase:_GetDragWidget()
  local panel = self:_ResolveDragPanelWidget()
  return panel and panel.DragWidget or nil
end

function c_UMG_ClueBoardNew_ClueBase:_GetHandListWidget()
  local root = self.WidgetBP
  if not root then
    return nil
  end
  if root.UniFallView_Item then
    return root.UniFallView_Item
  end
  local side = root.UMG_ClueBoardNew_SidePanel
  if side and side.UniFallView_Item then
    return side.UniFallView_Item
  end
  local content = root.Slot_Content
  if content then
    local side2 = content.UMG_ClueBoardNew_SidePanel
    if side2 and side2.UniFallView_Item then
      return side2.UniFallView_Item
    end
  end
  return nil
end

function c_UMG_ClueBoardNew_ClueBase:_GetAddBtnListWidget()
  local root = self.WidgetBP
  if not root then
    return nil
  end
  local ab = root.AddButtonList
  if ab and ab.List_AddBtn then
    return ab.List_AddBtn
  end
  return nil
end

function c_UMG_ClueBoardNew_ClueBase:FindClueDragWidgetInListView(ClueID)
  local entryWidget = self:FindAndSelectClueInListView(ClueID)
  return entryWidget and entryWidget.DragWidget_Clue or nil
end

function c_UMG_ClueBoardNew_ClueBase:FindAndSelectClueInListView(ClueID)
  if not ClueID then
    return nil
  end
  local handList = self:_GetHandListWidget()
  local clueList = self.ClueList or {}
  if not handList or not handList.GetEntryWidgetFromItem then
    return nil
  end
  local targetIndex
  for index, clueObj in ipairs(clueList) do
    if clueObj and clueObj.ClueID == ClueID then
      targetIndex = index
      break
    end
  end
  if not targetIndex then
    return nil
  end
  local itemIndex = targetIndex - 1
  local entryWidget = handList:GetEntryWidgetFromItem(itemIndex)
  if not entryWidget and handList.BP_ScrollItemIntoView then
    handList:BP_ScrollItemIntoView(itemIndex)
    entryWidget = handList:GetEntryWidgetFromItem(itemIndex)
  end
  if self.SelectedHandClueID ~= ClueID then
    if handList.BP_SetSelectedItem then
      handList:BP_SetSelectedItem(itemIndex)
    end
    self:_SelectHandClueAndRefreshVisuals(ClueID)
  end
  return entryWidget
end

function c_UMG_ClueBoardNew_ClueBase:_GetTopCloseButton()
  local top = self.WidgetBP and self.WidgetBP.UMG_Common_Top
  if not top then
    return nil
  end
  local grp = top.WBP_Common_Btn_CloseGroup
  return grp and grp.Btn_ClickArea or nil
end

function c_UMG_ClueBoardNew_ClueBase:_GetAddBtnNavLeft()
  local root = self.WidgetBP
  if not root then
    return nil
  end
  if root.AddButtonList_Btn_Left then
    return root.AddButtonList_Btn_Left.Btn_ClickArea
  end
  local ab = root.AddButtonList
  if ab and ab.Btn_Left then
    return ab.Btn_Left.Btn_ClickArea
  end
  return nil
end

function c_UMG_ClueBoardNew_ClueBase:_GetAddBtnNavRight()
  local root = self.WidgetBP
  if not root then
    return nil
  end
  if root.AddButtonList_Btn_Right then
    return root.AddButtonList_Btn_Right.Btn_ClickArea
  end
  local ab = root.AddButtonList
  if ab and ab.Btn_Right then
    return ab.Btn_Right.Btn_ClickArea
  end
  return nil
end

function c_UMG_ClueBoardNew_ClueBase:_BindDragAndListsAndClose()
  local sm = self.ParentSubModule
  self.BindID_SessionUIRefresh = sm.Delegate_ClueBoardNew_SessionUIRefresh:Register(self, self.OnSessionUIRefresh)
  local handList = self:_GetHandListWidget()
  self.BindID_HandInit = _SP.DelegateEntry:RegisterEntryInitializedDelegate(handList.BP_OnEntryInitialized, self, self.OnHandEntryInitialized)
  self.BindID_HandReleased = _SP.DelegateEntry:RegisterEntryInitializedDelegate(handList.BP_OnEntryReleased, self, self.OnHandEntryReleased)
  local addList = self:_GetAddBtnListWidget()
  self.BindID_AddBtnInit = _SP.DelegateEntry:RegisterEntryInitializedDelegate(addList.BP_OnEntryInitialized, self, self.OnAddBtnEntryInitialized)
  self.BindID_AddBtnReleased = _SP.DelegateEntry:RegisterEntryInitializedDelegate(addList.BP_OnEntryReleased, self, self.OnAddBtnEntryReleased)
  local dw = self:_GetDragWidget()
  self.DragWidgetBindID_Enter = _SP.DelegateEntry:RegisterCPPDelegate_DragEvent(dw.OnDragWidgetDragEnter, self, self.OnDragWidgetDragEnter)
  self.DragWidgetBindID_Leave = _SP.DelegateEntry:RegisterCPPDelegate_DragEvent(dw.OnDragWidgetDragLeave, self, self.OnDragWidgetDragLeave)
  self.DragWidgetBindID_Drop = _SP.DelegateEntry:RegisterCPPDelegate_DragEvent(dw.OnDragWidgetDragDrop, self, self.OnDragWidgetDrop)
  self.BindID_CloseLeft = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_Close_Left.OnClicked, self, self.OnCloseButtonClicked)
  self.BindID_CloseRight = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_Close_Right.OnClicked, self, self.OnCloseButtonClicked)
  self.BindID_CloseTop = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_Close_Top.OnClicked, self, self.OnCloseButtonClicked)
  self.BindID_CloseBottom = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_Close_Bottom.OnClicked, self, self.OnCloseButtonClicked)
  local topClose = self:_GetTopCloseButton()
  self.BindID_TopClose = _SP.DelegateEntry:RegisterMulticastCPPDelegate(topClose.OnClicked, self, self.OnCloseButtonClicked)
  local leftBtn = self:_GetAddBtnNavLeft()
  self.BindID_BtnLeft = _SP.DelegateEntry:RegisterMulticastCPPDelegate(leftBtn.OnClicked, self, self.SwitchToPreviousAddBtn)
  local rightBtn = self:_GetAddBtnNavRight()
  self.BindID_BtnRight = _SP.DelegateEntry:RegisterMulticastCPPDelegate(rightBtn.OnClicked, self, self.SwitchToNextAddBtn)
end

function c_UMG_ClueBoardNew_ClueBase:_UnbindDragAndListsAndClose()
  self:ClearSidebarBind()
  if self.AddBtnClickBindMap then
    for _, bid in pairs(self.AddBtnClickBindMap) do
      if bid then
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(bid)
      end
    end
    self.AddBtnClickBindMap = {}
  end
  local sm = self.ParentSubModule
  if self.BindID_SessionUIRefresh then
    sm.Delegate_ClueBoardNew_SessionUIRefresh:UnRegister(self.BindID_SessionUIRefresh)
    self.BindID_SessionUIRefresh = nil
  end
  if self.BindID_HandInit then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindID_HandInit)
    self.BindID_HandInit = nil
  end
  if self.BindID_HandReleased then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindID_HandReleased)
    self.BindID_HandReleased = nil
  end
  if self.BindID_AddBtnInit then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindID_AddBtnInit)
    self.BindID_AddBtnInit = nil
  end
  if self.BindID_AddBtnReleased then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindID_AddBtnReleased)
    self.BindID_AddBtnReleased = nil
  end
  if self.DragWidgetBindID_Enter then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.DragWidgetBindID_Enter)
    self.DragWidgetBindID_Enter = nil
  end
  if self.DragWidgetBindID_Leave then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.DragWidgetBindID_Leave)
    self.DragWidgetBindID_Leave = nil
  end
  if self.DragWidgetBindID_Drop then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.DragWidgetBindID_Drop)
    self.DragWidgetBindID_Drop = nil
  end
  if self.BindID_CloseLeft then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindID_CloseLeft)
    self.BindID_CloseLeft = nil
  end
  if self.BindID_CloseRight then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindID_CloseRight)
    self.BindID_CloseRight = nil
  end
  if self.BindID_CloseTop then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindID_CloseTop)
    self.BindID_CloseTop = nil
  end
  if self.BindID_CloseBottom then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindID_CloseBottom)
    self.BindID_CloseBottom = nil
  end
  if self.BindID_TopClose then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindID_TopClose)
    self.BindID_TopClose = nil
  end
  if self.BindID_BtnLeft then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindID_BtnLeft)
    self.BindID_BtnLeft = nil
  end
  if self.BindID_BtnRight then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindID_BtnRight)
    self.BindID_BtnRight = nil
  end
end

function c_UMG_ClueBoardNew_ClueBase:_RefreshTopBar()
  local caseId = self.DragSys:GetCurrentCaseID()
  local row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CaseUITable, caseId)
  if row and row.NameID then
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", row.NameID)
  end
end

function c_UMG_ClueBoardNew_ClueBase:_ShowStaticSideTexts()
  self:SetWidgetLuaBindingLocalizedText("UMG_ClueBoardNew_SidePanel_Txt_SidePanelTitle_Text", 1755100014)
  self:SetWidgetLuaBindingLocalizedText("UMG_ClueBoardNew_SidePanel_Txt_SidePanelDes_Text", 1755100017)
  self:SetWidgetLuaBindingLocalizedText("UMG_ClueBoardNew_DragPanel_Txt_DragHint_Text", 1755100018)
end

function c_UMG_ClueBoardNew_ClueBase:RefreshDragPanelVisibility()
  local n = #(self.DragSys:GetCurrentAddBtnNodeIdList() or {})
  if n <= 0 then
    self:SetWidgetLuaBindingValue("Slot_DragArea_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("Slot_DragArea_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_ClueBoardNew_ClueBase:RefreshHandList()
  local ClueList = self.DragSys:GetOnHandClueList()
  table.sort(ClueList, function(a, b)
    if a.GainTime ~= b.GainTime then
      return (a.GainTime or 0) > (b.GainTime or 0)
    end
    return a.ClueID > b.ClueID
  end)
  self.ClueList = ClueList
  self:_PruneSelectedHandClueIfNotInList()
  self:ClearSidebarBind()
  local handList = self:_GetHandListWidget()
  handList:BP_SetListItems(#ClueList)
  if #ClueList > 0 then
    handList:PlayAnimationByOrder(0.1)
    self:SetWidgetLuaBindingValue("Switcher_ListState_ActiveWidgetIndex", 0)
  else
    self:SetWidgetLuaBindingValue("Switcher_ListState_ActiveWidgetIndex", 1)
    self:SetWidgetLuaBindingLocalizedText("TextBlock_NoItemTips_Text", 1755100015)
  end
end

function c_UMG_ClueBoardNew_ClueBase:InitAddBtnList()
  self.DragSys:RefreshSystemAddBtnData(self.DragSys:GetCurrentCaseID())
  self.AddBtnEntryWidgetMap = {}
  self.SelectedAddBtnEntryWidget = nil
  local nodeList = self.DragSys:GetCurrentAddBtnNodeIdList()
  local addList = self:_GetAddBtnListWidget()
  _SP.Logger.LogFormat("[CBN_AddBtn_Diff] InitAddBtnList nodeList=%s count=%d widget=%s", #nodeList > 0 and table.concat(nodeList, ",") or "(\231\169\186)", #nodeList, tostring(nil ~= addList))
  if #nodeList <= 1 then
    self:SetWidgetLuaBindingValue("AddButtonList_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  self:SetWidgetLuaBindingValue("AddButtonList_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  addList:BP_SetListItems(#nodeList)
  self:RefreshAddBtnListSelectionVisuals()
  local scrollN = self.DragSys:GetMinSelectedPresentationNodeId() or nodeList[1]
  if scrollN then
    self:ScrollToAddBtnNode(scrollN)
  end
end

function c_UMG_ClueBoardNew_ClueBase:ScrollToAddBtnNode(nodeId)
  local addList = self:_GetAddBtnListWidget()
  local nids = self.DragSys:GetCurrentAddBtnNodeIdList() or {}
  for index, n in ipairs(nids) do
    if n == nodeId then
      addList:BP_ScrollItemIntoView(index - 1)
      return
    end
  end
end

function c_UMG_ClueBoardNew_ClueBase:RefreshAddBtnListSelectionVisuals(prevSelectedNodeIds)
  local nids = self.DragSys:GetCurrentAddBtnNodeIdList() or {}
  for _, n in ipairs(nids) do
    local w = self.AddBtnEntryWidgetMap[n]
    if w then
      local on = self.DragSys:IsNodeIdSelected(n)
      if w.Select then
        if on then
          w:PlayAnimation(w.Select)
        elseif prevSelectedNodeIds and prevSelectedNodeIds[n] then
          w:PlayAnimationReverse(w.Select)
        end
      end
      if w.Txt_Content then
        w.Txt_Content:SetRenderOpacity(on and 1 or 0.7)
      end
    end
  end
end

function c_UMG_ClueBoardNew_ClueBase:SwitchToNextAddBtn()
  local nids = self.DragSys:GetCurrentAddBtnNodeIdList() or {}
  if #nids <= 1 then
    return
  end
  local curN = self.DragSys:GetMinSelectedPresentationNodeId() or nids[1]
  local idx = 1
  for i, n in ipairs(nids) do
    if n == curN then
      idx = i
      break
    end
  end
  local nextIdx = idx + 1
  if nextIdx > #nids then
    nextIdx = 1
  end
  self:OnAddBtnTabClicked(nids[nextIdx])
end

function c_UMG_ClueBoardNew_ClueBase:SwitchToPreviousAddBtn()
  local nids = self.DragSys:GetCurrentAddBtnNodeIdList() or {}
  if #nids <= 1 then
    return
  end
  local curN = self.DragSys:GetMinSelectedPresentationNodeId() or nids[1]
  local idx = 1
  for i, n in ipairs(nids) do
    if n == curN then
      idx = i
      break
    end
  end
  local prevIdx = idx - 1
  if prevIdx < 1 then
    prevIdx = #nids
  end
  self:OnAddBtnTabClicked(nids[prevIdx])
end

function c_UMG_ClueBoardNew_ClueBase:_IsAddBtnNodeFocusable(nodeId)
  local panelCtrl = self.ViewModel and self.ViewModel:GetWidgetLuaObject("UMG_ClueBoardNew_Panel")
  local bc = panelCtrl and panelCtrl.BoardController
  if not bc or not bc.GetWidgetObj then
    return true
  end
  local nodeState = bc:GetWidgetObj("Node_" .. tostring(nodeId))
  if not nodeState or not nodeState.WidgetType then
    return true
  end
  local bIsAddBtn = nodeState.WidgetType == _SP.DataManager.DataEnumTypeConfig.BoardNodeType.AddButton
  if not bIsAddBtn then
    _SP.Logger.LogFormat("[CBN_AddBtn_Diff] OnAddBtnTabClicked \230\167\189\228\189\141\229\183\178\232\162\171\233\157\158AddBtn\229\141\160\231\148\168 NodeID=%d WidgetType=%s -> \230\139\146\231\187\157\229\136\135\230\141\162", nodeId, tostring(nodeState.WidgetType))
  end
  return bIsAddBtn
end

function c_UMG_ClueBoardNew_ClueBase:OnAddBtnTabClicked(nodeId)
  if nodeId == self._LastFocusedAddBtnNodeId then
    return
  end
  if not self:_IsAddBtnNodeFocusable(nodeId) then
    return
  end
  self._LastFocusedAddBtnNodeId = nodeId
  local prevSelectedNodeIds = {}
  local nids = self.DragSys:GetCurrentAddBtnNodeIdList() or {}
  for _, n in ipairs(nids) do
    if self.DragSys:IsNodeIdSelected(n) then
      prevSelectedNodeIds[n] = true
    end
  end
  self.DragSys:ClearSelectedAddBtn()
  self.DragSys:ToggleNodeIdSelection(nodeId)
  self:RefreshAddBtnListSelectionVisuals(prevSelectedNodeIds)
  self:_RefreshDragPanelTitle(nodeId)
  self:ScrollToAddBtnNode(nodeId)
  local addBtnId = self.DragSys:GetAddBtnIdForFocusBoard()
  if addBtnId then
    local panelCtrl = self.ViewModel:GetWidgetLuaObject("UMG_ClueBoardNew_Panel")
    if panelCtrl and panelCtrl.BoardController then
      local bc = panelCtrl.BoardController
      local oldID = panelCtrl:GetActiveDragAddBtnID()
      panelCtrl:SetActiveDragAddBtnID(addBtnId)
      if oldID and oldID ~= addBtnId then
        bc:PlayAddBtnNormalOutReverse(oldID)
      end
      bc:PlayAddBtnNormalOut(addBtnId)
      if bc:IsInDragClue() then
        if bc.FocusOnClueColumn then
          bc:FocusOnClueColumn(addBtnId)
        end
      else
        bc:FocusOnAddBtn(addBtnId)
      end
    end
  end
  self:_SyncDragNavOnAddBtnSwitch()
  self:_RefreshAllHandEntryTips()
end

function c_UMG_ClueBoardNew_ClueBase:_SyncDragNavOnAddBtnSwitch()
  if 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
    return
  end
  local panelCtrl = self.ViewModel and self.ViewModel:GetWidgetLuaObject("UMG_ClueBoardNew_Panel")
  local bc = panelCtrl and panelCtrl.BoardController
  if not (bc and bc.GamepadNavigation) or not bc:IsInDragClue() then
    return
  end
  _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] _SyncDragNavOnAddBtnSwitch AddBtn\229\136\135\230\141\162 -> \233\135\141\229\187\186\230\148\182\231\170\132\229\175\188\232\136\170\229\155\190")
  bc.GamepadNavigation:RebuildNavigationGraph()
  if bc.GamepadNavigation:HasGraphNodes() then
    bc.GamepadNavigation:FocusFirstNavigable()
  else
    _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] _SyncDragNavOnAddBtnSwitch \230\148\182\231\170\132\229\155\190\231\169\186 -> \231\132\166\231\130\185\229\155\158\230\137\139\231\137\140\229\136\151\232\161\168")
    self:FocusHandClueList()
  end
end

function c_UMG_ClueBoardNew_ClueBase:ClearSidebarBind()
  for _, bindIds in pairs(self.HandDragBindIDList) do
    for _, bindId in ipairs(bindIds) do
      _SP.DelegateEntry:UnRegisterCppDelegate(bindId)
    end
  end
  self.HandDragBindIDList = {}
  self.HandEntryWidgetMap = {}
end

function c_UMG_ClueBoardNew_ClueBase:_PruneSelectedHandClueIfNotInList()
  local sel = self.SelectedHandClueID
  if not sel then
    return
  end
  for _, co in ipairs(self.ClueList or {}) do
    if co.ClueID == sel then
      return
    end
  end
  self.SelectedHandClueID = nil
end

function c_UMG_ClueBoardNew_ClueBase:_SetHandEntryFocusHoverVisual(EntryWidget, clueID)
  local anim = EntryWidget and EntryWidget.Select
  if not anim then
    return
  end
  local wasPreviouslySelected = clueID == self._PrevSelectedHandClueID
  local isNowSelected = clueID == self.SelectedHandClueID
  if wasPreviouslySelected and not isNowSelected then
    EntryWidget:PlayAnimationReverse(anim)
  elseif isNowSelected then
    EntryWidget:PlayAnimation(anim)
  end
  if EntryWidget.UMG_Common_Hover then
    EntryWidget.UMG_Common_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_ClueBoardNew_ClueBase:_ApplyHandEntrySelectionOnAllVisibleEntries()
  local uf = self:_GetHandListWidget()
  local list = self.ClueList or {}
  if not (uf and uf.GetEntryWidgetFromItem) or 0 == #list then
    return
  end
  for entryId = 0, #list - 1 do
    local w = uf:GetEntryWidgetFromItem(entryId)
    local clueObj = list[entryId + 1]
    local cid = clueObj and clueObj.ClueID or 0
    if w then
      self:_SetHandEntryFocusHoverVisual(w, cid)
    end
  end
end

function c_UMG_ClueBoardNew_ClueBase:_SelectHandClueAndRefreshVisuals(clueID)
  self._PrevSelectedHandClueID = self.SelectedHandClueID
  self.SelectedHandClueID = clueID
  self:_ApplyHandEntrySelectionOnAllVisibleEntries()
end

function c_UMG_ClueBoardNew_ClueBase:OnHandClueHovered(DelegateID, MouseEvent, EntryWidget, ClueID)
  if ClueID == self.SelectedHandClueID then
    return
  end
  local h = EntryWidget and EntryWidget.UMG_Common_Hover
  if h and h.SetVisibility then
    h:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_ClueBoardNew_ClueBase:OnHandClueUnhovered(DelegateID, MouseEvent, EntryWidget, ClueID)
  local h = EntryWidget and EntryWidget.UMG_Common_Hover
  if h and h.SetVisibility then
    h:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_ClueBoardNew_ClueBase:OnHandEntryInitialized(DelegateID, EntryID, EntryWidget)
  local index = EntryID + 1
  local ClueObj = self.ClueList[index]
  if not ClueObj then
    return
  end
  local ClueID = ClueObj.ClueID
  local cfg = self.DragSys.ClueCfgMap[ClueID]
  if EntryWidget.Switcher_Clue then
    EntryWidget.Switcher_Clue:SetActiveWidgetIndex(0)
  end
  self:_SetHandEntryFocusHoverVisual(EntryWidget, ClueID)
  if ClueID ~= self.SelectedHandClueID and EntryWidget.Select_Reset then
    EntryWidget:PlayAnimation(EntryWidget.Select_Reset)
  end
  local iconPath = self.DragSys:GetClueCardImagePath(ClueID)
  local imgWidget
  if EntryWidget.UMG_ClueBoardNew_Clue and EntryWidget.UMG_ClueBoardNew_Clue.Img_ClueIcon then
    imgWidget = EntryWidget.UMG_ClueBoardNew_Clue.Img_ClueIcon
  end
  if imgWidget and self.IconLoader and "" ~= iconPath then
    self.IconLoader:LoadIcon(iconPath, self, self.OnLoadClueIcon, EntryWidget, "Img_ClueIcon", "BigWorld")
  end
  if cfg and cfg.CardNameID and EntryWidget.Txt_ClueName then
    EntryWidget.Txt_ClueName:SetText(_SP.MultiLanguageManager:GetLanguageTransData(cfg.CardNameID))
  end
  local caseID = self.DragSys:GetCurrentCaseID()
  local caseType = caseID > 0 and self.CaseSys:GetCaseType(caseID) or nil
  local styleRow = caseType and lt_CSM_CBN_CaseWidgetTable.FindWidgetUITableRowByCaseType(caseType) or nil
  if styleRow and EntryWidget.UMG_ClueBoardNew_Clue then
    lt_CSM_CBN_CaseWidgetStyleApply.ApplyForBoardUmgType({
      styleRow = styleRow,
      boardUmgType = BoardUMGTypeEnum.Clue,
      widgetBP = EntryWidget.UMG_ClueBoardNew_Clue,
      iconLoader = self.IconLoader,
      owner = self
    })
  end
  local bindIds = {}
  if EntryWidget.DragWidget_Clue then
    bindIds[#bindIds + 1] = _SP.DelegateEntry:RegisterCPPDelegate_DragEvent(EntryWidget.DragWidget_Clue.OnDragWidgetMouseButtonDown, self, self.OnDragWidgetMouseDown, EntryWidget, ClueID)
    bindIds[#bindIds + 1] = _SP.DelegateEntry:RegisterCPPDelegate_DragEvent(EntryWidget.DragWidget_Clue.OnDragWidgetMouseButtonUp, self, self.OnDragWidgetMouseUp, EntryWidget, ClueID)
    bindIds[#bindIds + 1] = _SP.DelegateEntry:RegisterCPPDelegate_DragEvent(EntryWidget.DragWidget_Clue.OnDragWidgetDragDetected, self, self.OnDragWidgetDragDetected, EntryWidget, ClueID)
    bindIds[#bindIds + 1] = _SP.DelegateEntry:RegisterCPPDelegate_DragEvent(EntryWidget.DragWidget_Clue.OnDragWidgetDragDrop, self, self.OnDragWidgetDragCancelled)
    bindIds[#bindIds + 1] = _SP.DelegateEntry:RegisterCPPDelegate_DragEvent(EntryWidget.DragWidget_Clue.OnDragWidgetDragCancelled, self, self.OnDragWidgetDragCancelled)
    bindIds[#bindIds + 1] = _SP.DelegateEntry:RegisterCPPDelegate_DragEvent(EntryWidget.DragWidget_Clue.OnDragWidgetMouseButtonEnter, self, self.OnHandClueHovered, EntryWidget, ClueID)
    bindIds[#bindIds + 1] = _SP.DelegateEntry:RegisterCPPDelegate_DragEvent(EntryWidget.DragWidget_Clue.OnDragWidgetMouseButtonLeave, self, self.OnHandClueUnhovered, EntryWidget, ClueID)
  end
  self.HandEntryWidgetMap[EntryID] = {Widget = EntryWidget, ClueID = ClueID}
  self:_RefreshHandEntryTips(EntryWidget, ClueID)
  if EntryWidget.Button_GamePad then
    bindIds[#bindIds + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(EntryWidget.Button_GamePad.OnClicked, self, self._OnGamepadOpenDetail, EntryWidget, ClueID)
  end
  if EntryWidget.Button_GamePadDrag then
    bindIds[#bindIds + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(EntryWidget.Button_GamePadDrag.OnClicked, self, self._OnGamepadPutClue, EntryWidget, ClueID)
  end
  self.HandDragBindIDList[EntryID] = bindIds
end

function c_UMG_ClueBoardNew_ClueBase:OnLoadClueIcon(ImageObject, WidgetBP, ImageName)
  local direct = WidgetBP[ImageName]
  if direct and direct.SetBrushFromTexture then
    direct:SetBrushFromTexture(ImageObject, false)
    return
  end
  local clue = WidgetBP.UMG_ClueBoardNew_Clue
  if clue and clue[ImageName] and clue[ImageName].SetBrushFromTexture then
    clue[ImageName]:SetBrushFromTexture(ImageObject, false)
  end
end

function c_UMG_ClueBoardNew_ClueBase:_CanClueBePlacedIntoSelectedAddBtn(InClueID)
  if not self.DragSys or not self.DragSys.GetSelectedNodeId then
    return false
  end
  local nodeID = self.DragSys:GetSelectedNodeId()
  if not nodeID or self.DragSys:GetAddBtnCountForNode(nodeID) < 2 then
    return false
  end
  local placedcount = self.DragSys:GetAddBtnAllClueStatus()
  if not placedcount or 0 == placedcount then
    return false
  end
  return self.DragSys:IsClueRequired(InClueID) == true
end

function c_UMG_ClueBoardNew_ClueBase:_RefreshHandEntryTips(EntryWidget, ClueID)
  if not EntryWidget.Img_BG_Tips then
    return
  end
  if self:_CanClueBePlacedIntoSelectedAddBtn(ClueID) then
    EntryWidget.Img_BG_Tips:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    EntryWidget.Img_BG_Tips:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_ClueBoardNew_ClueBase:_RefreshAllHandEntryTips()
  for _, entry in pairs(self.HandEntryWidgetMap or {}) do
    local clueID = entry.ClueID
    if clueID then
      self:_RefreshHandEntryTips(entry.Widget, clueID)
    end
  end
end

function c_UMG_ClueBoardNew_ClueBase:OnHandEntryReleased(DelegateID, EntryID, EntryWidget)
  local bindIds = self.HandDragBindIDList[EntryID]
  if bindIds then
    for _, bid in ipairs(bindIds) do
      _SP.DelegateEntry:UnRegisterCppDelegate(bid)
    end
    self.HandDragBindIDList[EntryID] = nil
  end
  self.HandEntryWidgetMap[EntryID] = nil
  if EntryWidget.Img_BG_Tips then
    EntryWidget.Img_BG_Tips:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_ClueBoardNew_ClueBase:OnHandListInitFinished()
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_ClueBoardNew_ClueBase:OnInputDeviceChanged(deviceType)
  if 2 == deviceType then
    self:_AutoSelectFirstHandClueInGamepadMode()
    local panelCtrl = self.ViewModel and self.ViewModel:GetWidgetLuaObject("UMG_ClueBoardNew_Panel")
    local bc = panelCtrl and panelCtrl.BoardController
    if bc and bc:IsInDragClue() then
      local nav = bc.GamepadNavigation
      if nav and nav.SetGamepadFocusOnHandList then
        _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] OnInputDeviceChanged \229\136\135\230\137\139\230\159\132+\230\139\150\230\139\189\230\128\129 -> \229\136\151\232\161\168\230\138\162\231\132\166\231\130\185, \229\144\140\230\173\165\231\132\166\231\130\185\229\159\159\230\160\135\232\174\176\229\136\176\229\136\151\232\161\168 (deviceType=%d)", deviceType)
        nav:SetGamepadFocusOnHandList(true)
      end
    end
  end
  self:_RefreshAddButtonListInputPrompts(deviceType)
end

function c_UMG_ClueBoardNew_ClueBase:_RefreshAddButtonListInputPrompts(deviceType)
  local isGamepad = 2 == deviceType
  local switcherIndex = isGamepad and 1 or 0
  local vis = isGamepad and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("AddButtonList_Btn_Left_Switcher_Device_ActiveWidgetIndex", switcherIndex)
  self:SetWidgetLuaBindingValue("AddButtonList_Btn_Right_Switcher_Device_ActiveWidgetIndex", switcherIndex)
  self:SetWidgetLuaBindingValue("AddButtonList_Btn_Left_UMG_InputPrompt_Visibility", vis)
  self:SetWidgetLuaBindingValue("AddButtonList_Btn_Right_UMG_InputPrompt_Visibility", vis)
  if isGamepad then
    self:SetWidgetLuaBindingLocalizedText("AddButtonList_Btn_Left_UMG_InputPrompt_WBPText", 1000001005)
    self:SetWidgetLuaBindingLocalizedText("AddButtonList_Btn_Right_UMG_InputPrompt_WBPText", 1000001006)
  end
end

function c_UMG_ClueBoardNew_ClueBase:OnAddBtnEntryInitialized(DelegateID, EntryID, EntryWidget)
  local index = EntryID + 1
  local nids = self.DragSys:GetCurrentAddBtnNodeIdList()
  local nodeId = nids[index]
  if not nodeId then
    return
  end
  local rep = self.DragSys:GetRepresentativeAddBtnIdForNode(nodeId)
  local AddButtonTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseConclusionAddButton)
  local AddBtnData = rep and AddButtonTable and AddButtonTable[rep]
  if not AddBtnData then
    return
  end
  self.AddBtnEntryWidgetMap[nodeId] = EntryWidget
  if EntryWidget.Btn_ClickArea and EntryWidget.Btn_ClickArea.OnClicked then
    local bid = _SP.DelegateEntry:RegisterMulticastCPPDelegate(EntryWidget.Btn_ClickArea.OnClicked, self, self._OnAddBtnEntryClicked, nodeId)
    self.AddBtnClickBindMap[EntryID] = bid
  end
  if self.DragSys:IsNodeIdSelected(nodeId) then
    self.SelectedAddBtnEntryWidget = EntryWidget
    if EntryWidget.Select then
      EntryWidget:PlayAnimation(EntryWidget.Select)
    end
    if EntryWidget.Txt_Content then
      EntryWidget.Txt_Content:SetRenderOpacity(1)
    end
  else
    if EntryWidget.Select then
      EntryWidget:PlayAnimationReverse(EntryWidget.Select)
    end
    if EntryWidget.Txt_Content then
      EntryWidget.Txt_Content:SetRenderOpacity(0.7)
    end
  end
end

function c_UMG_ClueBoardNew_ClueBase:_OnAddBtnEntryClicked(DelegateID, nodeId)
  self:OnAddBtnTabClicked(nodeId)
end

function c_UMG_ClueBoardNew_ClueBase:OnAddBtnEntryReleased(DelegateID, EntryID, EntryWidget)
  local bid = self.AddBtnClickBindMap[EntryID]
  if bid then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(bid)
    self.AddBtnClickBindMap[EntryID] = nil
  end
  if EntryWidget.Select then
    EntryWidget:PlayAnimationReverse(EntryWidget.Select)
  end
end

function c_UMG_ClueBoardNew_ClueBase:OnDragWidgetMouseDown(DelegateID, MouseEvent, EntryWidget, ClueID)
  local DetailsType = self.ParentSubModule.SubModuleConfig.DetailsType.Clue
  self.RecordedClueID = ClueID
  self.RecordedType = DetailsType
  self.DragSys:BeginPressDragTimer(ClueID, EntryWidget)
end

function c_UMG_ClueBoardNew_ClueBase:OnDragWidgetMouseUp(DelegateID, MouseEvent, EntryWidget, ClueID)
  self.DragSys:CancelPressDragTimer()
  if self.RecordedClueID and self.RecordedType and not self._DetailOpenedForActiveDrag then
    self:_OpenClueDetailDragMount(self.RecordedClueID)
  end
  self._DetailOpenedForActiveDrag = nil
  self.RecordedClueID = nil
  self.RecordedType = nil
end

function c_UMG_ClueBoardNew_ClueBase:_OpenClueDetailDragMount(ClueID)
  local host = self.WidgetBP.Slot_DetailPanel
  local detailSys = self.ParentSubModule:GetSubModuleSystem("DetailPanel")
  detailSys:OpenDetail(self.ParentSubModule.SubModuleConfig.DetailsType.Clue, ClueID, host, detailSys.eMountContext.DragUI)
  self:_SelectHandClueAndRefreshVisuals(ClueID)
end

function c_UMG_ClueBoardNew_ClueBase:OpenDragClueDetail(ClueID)
  _SP.Logger.LogFormat("[CBN_DragClose] OpenDragClueDetail \230\139\150\230\139\189\230\128\129\230\137\147\229\188\128\230\157\191\228\184\138\231\186\191\231\180\162\232\175\166\230\131\133 ClueID=%d (\230\140\130\232\189\189 Slot_DetailPanel)", ClueID)
  local host = self.WidgetBP.Slot_DetailPanel
  local detailSys = self.ParentSubModule:GetSubModuleSystem("DetailPanel")
  detailSys:OpenDetail(self.ParentSubModule.SubModuleConfig.DetailsType.Clue, ClueID, host, detailSys.eMountContext.DragUI)
end

function c_UMG_ClueBoardNew_ClueBase:OpenDragClueDetailOnFocus(ClueID)
  local host = self.WidgetBP.Slot_DetailPanel
  local detailSys = self.ParentSubModule:GetSubModuleSystem("DetailPanel")
  detailSys:OpenDetail(self.ParentSubModule.SubModuleConfig.DetailsType.Clue, ClueID, host, detailSys.eMountContext.DragUI)
end

function c_UMG_ClueBoardNew_ClueBase:OnClueCardClicked(ClueID)
  self:_OpenClueDetailDragMount(ClueID)
end

function c_UMG_ClueBoardNew_ClueBase:_OnGamepadOpenDetail(DelegateID, EntryWidget, ClueID)
  self:_OpenClueDetailDragMount(ClueID)
end

function c_UMG_ClueBoardNew_ClueBase:_OnGamepadPutClue(DelegateID, EntryWidget, ClueID)
  self:_HandlePutClueResult(ClueID, nil)
end

function c_UMG_ClueBoardNew_ClueBase:OnDragWidgetDragDetected(DelegateID, MouseEvent, EntryWidget, ClueID)
  self.DragSys:CancelPressDragTimer()
  local Delta = UE.UKismetInputLibrary.PointerEvent_GetCursorDelta(MouseEvent)
  local CanDrag = Delta.X < 0 and (0 == Delta.Y or math.abs(Delta.X / Delta.Y) >= 1)
  if not CanDrag then
    self.RecordedClueID = nil
    self.RecordedType = nil
    return
  end
  self:StartDrag(EntryWidget, ClueID)
end

function c_UMG_ClueBoardNew_ClueBase:OnDragWidgetDragCancelled(DelegateID, MouseEvent)
  self.DragSys:CancelPressDragTimer()
  self._DetailOpenedForActiveDrag = nil
  self:SetWidgetLuaBindingValue("UMG_ClueBoardNew_DragPanel_DragWidget_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  _SP.Logger.LogFormat("[CBN_DragClose] OnDragWidgetDragCancelled \230\139\150\230\139\189\229\143\150\230\182\136 -> DragWidget \233\157\158\229\143\175\229\145\189\228\184\173\230\181\139\232\175\149")
  local DragData = self.DragSys:GetCurClueDragData()
  if DragData then
    self.DragSys:SetCurClueDragData(nil)
    self:SwitchClueDragState(DragData.EntryWidget, false)
  end
end

function c_UMG_ClueBoardNew_ClueBase:StartDrag(EntryWidget, ClueID)
  if not EntryWidget.DragWidget_Clue then
    return
  end
  self:SetWidgetLuaBindingValue("UMG_ClueBoardNew_DragPanel_DragWidget_Visibility", UE.ESlateVisibility.Visible)
  _SP.Logger.LogFormat("[CBN_DragClose] StartDrag \231\156\159\230\173\163\229\188\128\229\167\139\230\139\150\230\139\189 ClueID=%d -> DragWidget \229\143\175\232\167\129", ClueID)
  self:_OpenClueDetailDragMount(ClueID)
  self._DetailOpenedForActiveDrag = true
  local DropBP = EntryWidget.DragWidget_Clue:CreateDragOperation()
  local DragData = {
    ClueID = ClueID,
    DropBP = DropBP,
    EntryWidget = EntryWidget
  }
  local iconPath = self.DragSys:GetClueCardImagePath(ClueID)
  if self.IconLoader and DropBP and "" ~= iconPath then
    self.IconLoader:LoadIcon(iconPath, self, self.OnLoadClueIcon, DropBP, "Img_Clue", "BigWorld")
  end
  local caseID = self.DragSys:GetCurrentCaseID()
  local caseType = caseID > 0 and self.CaseSys:GetCaseType(caseID) or nil
  local styleRow = caseType and lt_CSM_CBN_CaseWidgetTable.FindWidgetUITableRowByCaseType(caseType) or nil
  if styleRow and DropBP then
    lt_CSM_CBN_CaseWidgetStyleApply.ApplyForBoardUmgType({
      styleRow = styleRow,
      boardUmgType = BoardUMGTypeEnum.Clue,
      widgetBP = DropBP,
      iconLoader = self.IconLoader,
      owner = self
    })
  end
  self.DragSys:SetCurClueDragData(DragData)
  if DropBP and DropBP.Panel_In then
    DropBP:PlayAnimation(DropBP.Panel_In)
  end
  if DropBP and DropBP.Correct_Loop then
    DropBP:PlayAnimation(DropBP.Correct_Loop, 0, 0, 0, 1, false)
  end
  self:SwitchClueDragState(EntryWidget, true)
end

function c_UMG_ClueBoardNew_ClueBase:SwitchClueDragState(EntryWidget, bIsDrag)
  if not EntryWidget or not EntryWidget.Switcher_Clue then
    return
  end
  if bIsDrag then
    EntryWidget.Switcher_Clue:SetActiveWidgetIndex(1)
  else
    EntryWidget.Switcher_Clue:SetActiveWidgetIndex(0)
  end
end

function c_UMG_ClueBoardNew_ClueBase:OnDragWidgetDragEnter(DelegateID, MouseEvent)
end

function c_UMG_ClueBoardNew_ClueBase:OnDragWidgetDragLeave(DelegateID, MouseEvent)
end

function c_UMG_ClueBoardNew_ClueBase:OnDragWidgetDrop(DelegateID, MouseEvent)
  local DragData = self.DragSys:GetCurClueDragData()
  if not DragData then
    return
  end
  local ClueID = DragData.ClueID
  self:_HandlePutClueResult(ClueID, DragData)
end

function c_UMG_ClueBoardNew_ClueBase:_ResetClueDragEntryState(DragData)
  if DragData and DragData.EntryWidget and DragData.EntryWidget.Switcher_Clue then
    DragData.EntryWidget.Switcher_Clue:SetActiveWidgetIndex(0)
  end
end

function c_UMG_ClueBoardNew_ClueBase:_PlayErrorFlashAndReturn(panel, DragData)
  self:_ResetClueDragEntryState(DragData)
  self:PlayUserWidgetAnimation({
    WidgetBP = panel,
    AnimationName = "Error_Flash",
    bForcePlay = true,
    AnimationParams = {NumLoopsToPlay = 1, PlayMode = 0}
  })
end

function c_UMG_ClueBoardNew_ClueBase:_HandlePutClueResult(ClueID, DragData)
  local bRequired, ErrorScenarioID, ConflictClues = self.DragSys:IsClueRequired(ClueID)
  local panel = self:_ResolveDragPanelWidget()
  self:SetWidgetLuaBindingValue("UMG_ClueBoardNew_DragPanel_DragWidget_Visibility", UE.ESlateVisibility.Collapsed)
  _SP.Logger.LogFormat("[CBN_DragClose] _HandlePutClueResult ClueID=%d bRequired=%s SelectedNodeId=%s", ClueID, tostring(bRequired), tostring(self.DragSys:GetSelectedNodeId()))
  _SP.Logger.LogFormat("[CBN_DragClose] _HandlePutClueResult \230\148\190\231\189\174\230\148\182\229\176\190 -> DragWidget \230\138\152\229\143\160")
  if not bRequired then
    panel.Switcher_DragAreaBg:SetActiveWidgetIndex(self.AddBtnPanelState.Error)
    if ErrorScenarioID and 0 ~= ErrorScenarioID and self.ScenarioSys then
      local PlayerParams = self.ScenarioSys:GetPlayerParams()
      PlayerParams.ScenarioInstanceIDs = {ErrorScenarioID}
      PlayerParams.PlayReason = "ClueBoardNew_ClueBase:_HandlePutClueResult_IsClueRequiredError"
      self.ScenarioSys:ControllerPlay(PlayerParams)
    end
    self.DragSys:TrackDataReport_ClueBoardNew_CaseClueFillFail({
      case_id = self.DragSys:GetCurrentCaseID(),
      button_id = self.DragSys:GetSelectedAddBtn(),
      case_clue_id = ClueID,
      case_clash_id = table.concat(ConflictClues, ",")
    })
    self:_PlayErrorFlashAndReturn(panel, DragData)
    return
  end
  self.DragSys:SwitchActiveBranchForClueOnNode(ClueID, self.DragSys:GetSelectedNodeId())
  local placed, total = self.DragSys:GetAddBtnClueStatus()
  local selectedNodeId = self.DragSys:GetSelectedNodeId()
  local fullAid = selectedNodeId and self.DragSys:GetFullBranchAfterPutOnNode(selectedNodeId, ClueID) or nil
  _SP.Logger.LogFormat("[CBN_DragClose] _HandlePutClueResult \230\148\190\231\189\174\230\149\176\230\163\128\230\159\165 placed=%d total=%d \230\152\175\229\144\166\230\156\128\229\144\142\228\184\128\230\158\154=%s Node\230\148\190\230\187\161\229\136\134\230\148\175=%s", placed, total, tostring(total <= placed + 1 and total > 0), tostring(fullAid or "nil"))
  if fullAid or total <= placed + 1 and total > 0 then
    local panelCtrl = self.ViewModel and self.ViewModel:GetWidgetLuaObject("UMG_ClueBoardNew_Panel")
    if panelCtrl and panelCtrl.SetDragExitAsFull then
      panelCtrl:SetDragExitAsFull(true)
    end
    if panelCtrl and panelCtrl.SetPendingDeduceTakeoverAddBtnID and panelCtrl.IsDeduceMechanismActive and panelCtrl:IsDeduceMechanismActive() then
      panelCtrl:SetPendingDeduceTakeoverAddBtnID(fullAid or self.DragSys:GetAddBtnIdForClueOnNode(ClueID, selectedNodeId) or self.DragSys:GetVisibleAddBtnIdForClue(ClueID) or panelCtrl:GetActiveDragAddBtnID())
    end
    if panelCtrl and panelCtrl.SetActiveDragAddBtnID then
      local targetAid = fullAid or self.DragSys:GetAddBtnIdForClueOnNode(ClueID, selectedNodeId) or self.DragSys:GetVisibleAddBtnIdForClue(ClueID) or panelCtrl:GetActiveDragAddBtnID()
      if targetAid then
        _SP.Logger.LogFormat("[CBN_DragClose] _HandlePutClueResult \230\148\190\230\187\161\229\144\140\230\173\165active AddBtnID=%s ClueID=%d (fullAid=%s)", tostring(targetAid), ClueID, tostring(fullAid or "nil"))
        panelCtrl:SetActiveDragAddBtnID(targetAid)
      end
    end
    self:CloseSelf(true)
    self.CaseSys:ReqPutClueOnBoard(ClueID, 0)
    local detailSys = self.ParentSubModule:GetSubModuleSystem("DetailPanel")
    detailSys:Hide()
    self._DetailOpenedForActiveDrag = nil
    self.RecordedClueID = nil
    self.RecordedType = nil
    return
  end
  self:_ResetClueDragEntryState(DragData)
  self.CaseSys:ReqPutClueOnBoard(ClueID, 0)
  local detailSys = self.ParentSubModule:GetSubModuleSystem("DetailPanel")
  detailSys:Hide()
  self._DetailOpenedForActiveDrag = nil
  self.RecordedClueID = nil
  self.RecordedType = nil
end

function c_UMG_ClueBoardNew_ClueBase:_AutoSelectFirstHandClueInGamepadMode()
  local list = self.ClueList or {}
  if 0 == #list then
    return
  end
  local handList = self:_GetHandListWidget()
  if not handList then
    return
  end
  local handListSelectedIdx = handList:BP_GetSelectedItem()
  if self.SelectedHandClueID then
    for idx, clueObj in ipairs(list) do
      if clueObj.ClueID == self.SelectedHandClueID then
        if handListSelectedIdx ~= idx and handList and handList.BP_SetSelectedItem then
          handList:BP_SetSelectedItem(idx - 1)
        end
        return
      end
    end
  end
  handList:BP_SetSelectedItem(0)
end

function c_UMG_ClueBoardNew_ClueBase:FocusHandClueList()
  if 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
    return
  end
  local handList = self:_GetHandListWidget()
  if not handList then
    return
  end
  if self.ClueList and #self.ClueList > 0 then
    handList:BP_SetSelectedItem(0)
  end
  _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] FocusHandClueList -> \230\137\139\230\159\132\231\132\166\231\130\185\229\155\158\230\137\139\231\137\140\229\136\151\232\161\168 (\230\137\139\231\137\140\230\149\176=%d)", self.ClueList and #self.ClueList or 0)
  _SP.UIManager:SwitchFocus(handList)
  local panelCtrl = self.ViewModel and self.ViewModel:GetWidgetLuaObject("UMG_ClueBoardNew_Panel")
  local nav = panelCtrl and panelCtrl.BoardController and panelCtrl.BoardController.GamepadNavigation
  if nav and nav.SetGamepadFocusOnHandList then
    nav:SetGamepadFocusOnHandList(true)
  end
end

function c_UMG_ClueBoardNew_ClueBase:TryFocusHandListFromBoard()
  if not self.ClueList or 0 == #self.ClueList then
    _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] TryFocusHandListFromBoard \230\137\139\231\137\140\229\136\151\232\161\168\228\184\186\231\169\186, \231\149\153\229\156\168\230\157\191\233\157\162")
    return false
  end
  self:FocusHandClueList()
  return true
end

function c_UMG_ClueBoardNew_ClueBase:TryFocusBoardNodeFromHandList()
  local clueID = self.SelectedHandClueID
  local panelCtrl = self.ViewModel and self.ViewModel:GetWidgetLuaObject("UMG_ClueBoardNew_Panel")
  local bc = panelCtrl and panelCtrl.BoardController
  if not bc then
    return false
  end
  local nav = bc.GamepadNavigation
  if not nav then
    return false
  end
  local nodeID = clueID and bc:GetNodeByClueID(clueID)
  if nodeID and nav:HasNode(nodeID) then
    _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] TryFocusBoardNodeFromHandList ClueID=%d -> \232\129\154\231\132\166\230\157\191\233\157\162 NodeID=%d", clueID, nodeID)
    nav:SetFocusToNode(nodeID)
    return true
  end
  if nav:HasGraphNodes() then
    _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] TryFocusBoardNodeFromHandList ClueID=%s NodeID=%s \228\184\141\229\156\168\230\148\182\231\170\132\229\155\190, \229\155\158\233\128\128\232\129\154\231\132\166\230\157\191\233\157\162\233\166\150\228\184\170\229\143\175\232\129\154\231\132\166\232\138\130\231\130\185", tostring(clueID), tostring(nodeID))
    nav:FocusFirstNavigable()
    return true
  end
  _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] TryFocusBoardNodeFromHandList \230\157\191\233\157\162\230\148\182\231\170\132\229\155\190\228\184\186\231\169\186, \231\149\153\229\156\168\229\136\151\232\161\168")
  return false
end

function c_UMG_ClueBoardNew_ClueBase:_SwitchSelectedClueByOffset(offset)
  local list = self.ClueList or {}
  if 0 == #list then
    return
  end
  local currentIdx = 1
  if self.SelectedHandClueID then
    for i, clueObj in ipairs(list) do
      if clueObj.ClueID == self.SelectedHandClueID then
        currentIdx = i
        break
      end
    end
  end
  local newIdx = currentIdx + offset
  if newIdx < 1 or newIdx > #list then
    return
  end
  if newIdx ~= currentIdx then
    self:_OpenClueDetailDragMount(list[newIdx].ClueID)
  end
end

function c_UMG_ClueBoardNew_ClueBase:UMG_ClueBoardNew_DragPanel_Error_Flash_OnAnimationEnd()
  local panel = self:_ResolveDragPanelWidget()
  panel.Switcher_DragAreaBg:SetActiveWidgetIndex(self.AddBtnPanelState.Normal)
end

return c_UMG_ClueBoardNew_ClueBase
