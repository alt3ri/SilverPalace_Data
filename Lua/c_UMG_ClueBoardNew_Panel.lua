local CASE_BOARD_EMPTY_NAME = "UMG_ClueBoardNew_Dynamic"
local TRUTH_REVIEW_WIDGET_NAME = "UMG_ClueBoardNew_Review"
local ROLLBACK_SHOW_WIDGET_NAME = "UMG_ClueBoardNew_RollBackShow"
local ROLLBACK_SHOW_WIDGET_PATH = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ClueBoardNew/ClueBoardNew_MainPanel/UMG_ClueBoardNew_RollBackShow.UMG_ClueBoardNew_RollBackShow_C"
local lt_UMGPathWidgetLuaFile = "Module/CommonSubModule/SubModule_ClueBoardNew/Controller/c_UMG_Common_UMGPathWidget"
local lt_CSM_CBN_CaseEndingUI = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/lt_CSM_CBN_CaseEndingUI")
local lt_CSM_CBN_CaseWidgetStyleApply = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/lt_CSM_CBN_CaseWidgetStyleApply")
local lt_CSM_CBN_CaseWidgetTable = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/lt_CSM_CBN_CaseWidgetTable")
local UIAnimActions = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/lt_CSM_CBN_UIAnimActions")
local lt_CSM_CBN_TipsMount = require("Module/CommonSubModule/SubModule_ClueBoardNew/Controller/ClueBoardDynamic/lt_CSM_CBN_TipsMount")
local BoardUMGType = _SP.DataManager.DataEnumTypeConfig.BoardUMGType
local Trans_CaseTask = {
  CaseBoard_MainTitle = 1755100033,
  CaseType_Core = 1755100001,
  ClueLib_Title = 1755100013,
  TruthReview_Btn = 1755100011,
  EndingProgress_Prefix = 1755100012,
  Btn_Rollback = 1755100023,
  Btn_TraceBack = 1755100024,
  Btn_SwitchCase = 1755100025,
  Popup_Rollback_Desc = 1755100027,
  Popup_TraceBack_Desc = 1755100028,
  RegionProgress_RewardBtn_StaticText = 1755100040,
  RegionProgress_Prefix = 1755100041,
  RegionProgress_Prompt = 1755100042,
  RegionProgress_RewardNotClaimable = 1755100043,
  RegionProgress_RewardClaimable = 1755100044,
  RegionProgress_RewardClaimed = 1755100045,
  Text_TraceBack = 1755100052
}

local function GetCaseConstNumber(key)
  local t = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseConfig)
  if t and nil ~= t[key] then
    return tonumber(t[key])
  end
  return nil
end

local ZOOM_SCALE_RATE = 0.02
local BTN_BACK_ICON_NORMAL = 0
local BTN_BACK_ICON_LOCK = 1
local TRACE_BACK_VIDEO_TIMEOUT = 60
local TRACE_BACK_INPUT_LOCK_NAME = "ClueBoardTraceBack"
local DEDUCE_BYPASS_MAX_DURATION = 5
local JOYSTICK_DIR_THRESHOLD = 0.5

local function GetTraceBackConst()
  local tbl = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseConfig) or {}
  local performID = tonumber(tbl.TraceBackVideo)
  if not performID or performID <= 0 then
    performID = nil
  end
  local scenarioStr = tostring(tbl.TraceBackScenarioID or "")
  local scenarios = {}
  for piece in scenarioStr:gmatch("[^#]+") do
    local n = tonumber(piece)
    if n and n > 0 then
      scenarios[#scenarios + 1] = n
    end
  end
  return {PerformID = performID, ScenarioIDs = scenarios}
end

local function onTraceBackIntroFinished(self, pickedSid, CaseID)
  self:_UnbindMoviePlayDelegates()
  self:_SetMoviePlayerPanelVisible(false)
  self:_SetContentTopVisible(true)
  if self._bTraceBackVideoPlaying then
    self._bTraceBackVideoPlaying = false
    _SP.UIManager:EnableInput(TRACE_BACK_INPUT_LOCK_NAME)
  end
  self:_RebuildBoardForTraceBack(CaseID)
  if pickedSid then
    local params = self.ScenarioSys:GetPlayerParams()
    params.ScenarioInstanceIDs = {pickedSid}
    params.PlayReason = "CaseTraceBackIntro"
    self.ScenarioSys:ControllerPlay(params)
  end
  self:RefreshDeductionBackBtn(CaseID)
  self:_RestoreFocusAfterCaseBackPerform()
end

local c_UMG_ClueBoardNew_Panel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ClueBoardNew_Panel:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_DeductionBack_Switcher_Icon_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_DeductionBack_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_DeductionBack_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_DeductionBack_Txt_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_DeductionBack_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_DeductionBack_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_ClueBase_Txt_ClueBaseTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_ClueBase_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_ClueBase_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_ClueBase_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Review_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Review_Txt_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Review_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Review_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Review_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_EndingProgress_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_EndingProgress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorizontalBox_Reward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_RewardBtn_Txt_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ZoomBar_Panel_Slider_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Progress_Settings_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Progress_Settings_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_SPSlider_Settings_Value = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomOut_Switcher_Platform_Left_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ZoomBar_Btn_ZoomOut_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomIn_Switcher_Platform_Left_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ZoomBar_Btn_ZoomIn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CaseTitle_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CaseTitle_Txt_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Slot_RollBackShow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MoviePlayerPanel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_StagrClear_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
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
    UMG_Common_Top_UMG_Common_TopInfo_Group_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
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
    UMG_Common_Top_Btn_Home_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_Top_Btn_Home_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Btn_Home_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Top_Btn_Home_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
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
    Img_Frame_Top_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_Frame_Top_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Frame_Top_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Frame_Top_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_Frame_Top_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_Frame_Top_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Panel_StagrClear_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_StagrClear_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Panel_StagrClear_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Title_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Title_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Title_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Title_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Title_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Tips_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Tips_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Tips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Tips_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Tips_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Tips_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_Frame_Bottom_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_Frame_Bottom_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Frame_Bottom_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Frame_Bottom_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_Frame_Bottom_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_Frame_Bottom_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_DeductionBack_Img_BG_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_DeductionBack_Img_BG_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Btn_DeductionBack_Img_BG_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_DeductionBack_Img_BG_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_DeductionBack_Img_BG_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_DeductionBack_Img_BG_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_DeductionBack_Switcher_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_DeductionBack_Switcher_Icon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_DeductionBack_Switcher_Icon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_DeductionBack_Switcher_Icon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_DeductionBack_Txt_Content_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Btn_DeductionBack_Txt_Content_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_DeductionBack_Txt_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_DeductionBack_Txt_Content_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_DeductionBack_Txt_Content_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_DeductionBack_Txt_Content_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_DeductionBack_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_DeductionBack_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_DeductionBack_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_DeductionBack_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_DeductionBack_UMG_Common_RedDot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_DeductionBack_UMG_Common_RedDot_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_DeductionBack_UMG_Common_RedDot_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_DeductionBack_UMG_Common_RedDot_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_DeductionBack_UMG_InputPrompt_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_DeductionBack_UMG_InputPrompt_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_DeductionBack_UMG_InputPrompt_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_DeductionBack_UMG_InputPrompt_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_DeductionBack_UMG_InputPrompt_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_DeductionBack_UMG_InputPrompt_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_DeductionBack_UMG_InputPrompt_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_DeductionBack_UMG_InputPrompt_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    Btn_DeductionBack_UMG_InputPrompt_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_DeductionBack_UMG_InputPrompt_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_DeductionBack_UMG_InputPrompt_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_DeductionBack_UMG_InputPrompt_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_DeductionBack_UMG_InputPrompt_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_DeductionBack_UMG_InputPrompt_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_DeductionBack_UMG_InputPrompt_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_DeductionBack_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_DeductionBack_UMG_InputPrompt_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_DeductionBack_UMG_InputPrompt_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_DeductionBack_UMG_InputPrompt_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_DeductionBack_UMG_InputPrompt_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_DeductionBack_UMG_InputPrompt_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_DeductionBack_UMG_InputPrompt_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_DeductionBack_UMG_InputPrompt_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Btn_DeductionBack_UMG_InputPrompt_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_DeductionBack_UMG_InputPrompt_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_DeductionBack_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_DeductionBack_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_DeductionBack_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_DeductionBack_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_DeductionBack_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_DeductionBack_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_DeductionBack_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_ClueBase_Panel_Root_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_ClueBase_Panel_Root_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_ClueBase_Panel_Root_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ClueBase_Panel_Root_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_ClueBase_Txt_ClueBaseTitle_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Btn_ClueBase_Txt_ClueBaseTitle_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_ClueBase_Txt_ClueBaseTitle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_ClueBase_Txt_ClueBaseTitle_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_ClueBase_Txt_ClueBaseTitle_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ClueBase_Txt_ClueBaseTitle_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_ClueBase_UMG_InputPrompt_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ClueBase_UMG_InputPrompt_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ClueBase_UMG_InputPrompt_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_ClueBase_UMG_InputPrompt_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ClueBase_UMG_InputPrompt_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ClueBase_UMG_InputPrompt_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ClueBase_UMG_InputPrompt_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ClueBase_UMG_InputPrompt_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    Btn_ClueBase_UMG_InputPrompt_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_ClueBase_UMG_InputPrompt_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_ClueBase_UMG_InputPrompt_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ClueBase_UMG_InputPrompt_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_ClueBase_UMG_InputPrompt_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_ClueBase_UMG_InputPrompt_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_ClueBase_UMG_InputPrompt_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ClueBase_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_ClueBase_UMG_InputPrompt_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_ClueBase_UMG_InputPrompt_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_ClueBase_UMG_InputPrompt_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_ClueBase_UMG_InputPrompt_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_ClueBase_UMG_InputPrompt_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ClueBase_UMG_InputPrompt_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_ClueBase_UMG_InputPrompt_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Btn_ClueBase_UMG_InputPrompt_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_ClueBase_UMG_InputPrompt_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_ClueBase_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ClueBase_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_ClueBase_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_ClueBase_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_ClueBase_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_ClueBase_UMG_Common_RedDot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_ClueBase_UMG_Common_RedDot_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_ClueBase_UMG_Common_RedDot_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ClueBase_UMG_Common_RedDot_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_ClueBase_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ClueBase_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ClueBase_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ClueBase_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ClueBase_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_ClueBase_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ClueBase_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Panel_Review_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_Review_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Panel_Review_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Review_Img_BG_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Review_Img_BG_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Btn_Review_Img_BG_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Review_Img_BG_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Review_Img_BG_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Review_Img_BG_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Review_Img_Icon_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Review_Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Btn_Review_Img_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Review_Img_Icon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Review_Img_Icon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Review_Img_Icon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Review_Txt_Content_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Btn_Review_Txt_Content_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Review_Txt_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Review_Txt_Content_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Review_Txt_Content_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Review_Txt_Content_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Review_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Review_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Review_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Review_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Review_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Review_UMG_InputPrompt_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Review_UMG_InputPrompt_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Review_UMG_InputPrompt_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Review_UMG_InputPrompt_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Review_UMG_InputPrompt_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Review_UMG_InputPrompt_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Review_UMG_InputPrompt_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Review_UMG_InputPrompt_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    Btn_Review_UMG_InputPrompt_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Review_UMG_InputPrompt_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Review_UMG_InputPrompt_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Review_UMG_InputPrompt_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Review_UMG_InputPrompt_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Review_UMG_InputPrompt_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Review_UMG_InputPrompt_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Review_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Review_UMG_InputPrompt_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Review_UMG_InputPrompt_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Review_UMG_InputPrompt_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Review_UMG_InputPrompt_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Review_UMG_InputPrompt_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Review_UMG_InputPrompt_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Review_UMG_InputPrompt_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Btn_Review_UMG_InputPrompt_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Review_UMG_InputPrompt_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Review_UMG_Common_RedDot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Review_UMG_Common_RedDot_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Review_UMG_Common_RedDot_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Review_UMG_Common_RedDot_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Review_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Review_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Review_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Review_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Review_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Review_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Review_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_EndingProgress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_EndingProgress_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_EndingProgress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_EndingProgress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_EndingProgress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    HorizontalBox_Reward_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    HorizontalBox_Reward_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    HorizontalBox_Reward_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_RewardBtn_Txt_Content_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_ClueBoardNew_RewardBtn_Txt_Content_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_RewardBtn_Txt_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_RewardBtn_Txt_Content_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_RewardBtn_Txt_Content_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_Txt_Content_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_RewardBtn_UMG_Common_RedDot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_RewardBtn_UMG_Common_RedDot_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_RewardBtn_UMG_Common_RedDot_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_UMG_Common_RedDot_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_RewardBtn_UMG_Common_Hover_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_UMG_Common_Hover_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_UMG_Common_Hover_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_ClueBoardNew_RewardBtn_UMG_Common_Hover_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ClueBoardNew_RewardBtn_UMG_Common_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_RewardBtn_UMG_Common_Hover_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_UMG_Common_Hover_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_UMG_Common_Hover_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_UMG_Common_Hover_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_UMG_Common_Hover_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_ClueBoardNew_RewardBtn_Img_Press_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_ClueBoardNew_RewardBtn_Img_Press_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_ClueBoardNew_RewardBtn_Img_Press_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_RewardBtn_Img_Press_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_RewardBtn_Img_Press_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_Img_Press_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_RewardBtn_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_ClueBoardNew_RewardBtn_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_RewardBtn_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_RewardBtn_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_RewardBtn_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_RewardBtn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_RewardBtn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Txt_Content_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Txt_Content_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Content_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Content_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Txt_Content_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Panel_Slider_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Panel_Slider_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Panel_Slider_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Progress_Settings_FillColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ZoomBar_Progress_Settings_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Progress_Settings_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Progress_Settings_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_SPSlider_Settings_MinValue = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_SPSlider_Settings_MaxValue = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_SPSlider_Settings_SliderBarColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ZoomBar_SPSlider_Settings_SliderHandleColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ZoomBar_SPSlider_Settings_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_SPSlider_Settings_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_SPSlider_Settings_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_SPSlider_Settings_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Btn_ZoomOut_Switcher_Platform_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomOut_Switcher_Platform_Left_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomOut_Switcher_Platform_Left_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomOut_Switcher_Platform_Left_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Btn_ZoomOut_Img_Hover_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ZoomBar_Btn_ZoomOut_Img_Hover_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    ZoomBar_Btn_ZoomOut_Img_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomOut_Img_Hover_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomOut_Img_Hover_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomOut_Img_Hover_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Btn_ZoomOut_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomOut_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ZoomBar_Btn_ZoomOut_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomOut_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomOut_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Btn_ZoomOut_Switcher_ZoomIcon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomOut_Switcher_ZoomIcon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomOut_Switcher_ZoomIcon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomOut_Switcher_ZoomIcon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Btn_ZoomOut_Switcher_ZoomIcon_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    ZoomBar_Btn_ZoomOut_Img_ZoomIn_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ZoomBar_Btn_ZoomOut_Img_ZoomIn_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    ZoomBar_Btn_ZoomOut_Img_ZoomIn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomOut_Img_ZoomIn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomOut_Img_ZoomIn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomOut_Img_ZoomIn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Btn_ZoomOut_Img_ZoomOut_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ZoomBar_Btn_ZoomOut_Img_ZoomOut_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    ZoomBar_Btn_ZoomOut_Img_ZoomOut_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomOut_Img_ZoomOut_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomOut_Img_ZoomOut_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomOut_Img_ZoomOut_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Btn_ZoomOut_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomOut_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomOut_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomOut_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomOut_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomOut_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomOut_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Btn_ZoomIn_Switcher_Platform_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomIn_Switcher_Platform_Left_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomIn_Switcher_Platform_Left_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomIn_Switcher_Platform_Left_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Btn_ZoomIn_Img_Hover_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ZoomBar_Btn_ZoomIn_Img_Hover_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    ZoomBar_Btn_ZoomIn_Img_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomIn_Img_Hover_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomIn_Img_Hover_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomIn_Img_Hover_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Btn_ZoomIn_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomIn_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ZoomBar_Btn_ZoomIn_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomIn_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomIn_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Btn_ZoomIn_Switcher_ZoomIcon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomIn_Switcher_ZoomIcon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomIn_Switcher_ZoomIcon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomIn_Switcher_ZoomIcon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Btn_ZoomIn_Switcher_ZoomIcon_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    ZoomBar_Btn_ZoomIn_Img_ZoomIn_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ZoomBar_Btn_ZoomIn_Img_ZoomIn_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    ZoomBar_Btn_ZoomIn_Img_ZoomIn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomIn_Img_ZoomIn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomIn_Img_ZoomIn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomIn_Img_ZoomIn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Btn_ZoomIn_Img_ZoomOut_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ZoomBar_Btn_ZoomIn_Img_ZoomOut_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    ZoomBar_Btn_ZoomIn_Img_ZoomOut_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomIn_Img_ZoomOut_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomIn_Img_ZoomOut_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomIn_Img_ZoomOut_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Btn_ZoomIn_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomIn_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomIn_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomIn_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomIn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomIn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomIn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CaseTitle_Img_TitleIcon_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    CaseTitle_Img_TitleIcon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    CaseTitle_Img_TitleIcon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CaseTitle_Img_TitleIcon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CaseTitle_Img_TitleIcon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_Img_TitleIcon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CaseTitle_Vertical_Title_Txt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CaseTitle_Vertical_Title_Txt_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CaseTitle_Vertical_Title_Txt_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_Vertical_Title_Txt_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CaseTitle_Txt_Title_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    CaseTitle_Txt_Title_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    CaseTitle_Txt_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CaseTitle_Txt_Title_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CaseTitle_Txt_Title_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_Txt_Title_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_Img_Icon_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_Img_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_Img_Icon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_Img_Icon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_Img_Icon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CaseTitle_Txt_Content_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    CaseTitle_Txt_Content_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    CaseTitle_Txt_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CaseTitle_Txt_Content_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CaseTitle_Txt_Content_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_Txt_Content_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CaseTitle_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CaseTitle_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CaseTitle_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Slot_DetailRight_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_DetailRight_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slot_DetailRight_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Slot_DetailRight_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Slot_Tips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_Tips_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slot_Tips_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Slot_Tips_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Locate_Hover_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_Hover_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_Hover_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Locate_Hover_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Locate_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Locate_Hover_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_Hover_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_Hover_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_Hover_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_Hover_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    Btn_Locate_Panel_Tag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Locate_Panel_Tag_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Locate_Panel_Tag_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_Panel_Tag_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Locate_Text_TagNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Locate_Text_TagNum_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Btn_Locate_Text_TagNum_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Locate_Text_TagNum_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Locate_Text_TagNum_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Locate_Text_TagNum_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_Text_TagNum_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Locate_Btn_Click_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_Btn_Click_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Locate_Btn_Click_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Locate_Btn_Click_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Locate_Btn_Click_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Locate_InputPrompt_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_InputPrompt_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_InputPrompt_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Locate_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Locate_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Locate_InputPrompt_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_InputPrompt_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_InputPrompt_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_InputPrompt_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_InputPrompt_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    Btn_Locate_InputPrompt_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Locate_InputPrompt_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Locate_InputPrompt_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_InputPrompt_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Locate_InputPrompt_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Locate_InputPrompt_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Locate_InputPrompt_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Locate_InputPrompt_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Locate_InputPrompt_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Locate_InputPrompt_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Locate_InputPrompt_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Locate_InputPrompt_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_InputPrompt_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Locate_InputPrompt_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Btn_Locate_InputPrompt_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Locate_InputPrompt_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Locate_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Locate_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Locate_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_CaseBg_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_CaseBg_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_CaseBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_CaseBg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_CaseBg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_CaseBg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_CloseArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_CloseArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_CloseArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_CloseArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_CloseArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Panel_ClueBoard_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_ClueBoard_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_ClueBoard_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Panel_ClueBoard_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Slot_RollBackShow_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slot_RollBackShow_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Slot_RollBackShow_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Panel_StageClearBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_StageClearBg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_StageClearBg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Panel_StageClearBg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_Frame_Left_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_Frame_Left_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Frame_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Frame_Left_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_Frame_Left_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_Frame_Left_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_Frame_Right_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_Frame_Right_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Frame_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Frame_Right_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_Frame_Right_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_Frame_Right_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Slot_TraceBackShow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_TraceBackShow_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slot_TraceBackShow_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Slot_TraceBackShow_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    MoviePlayerPanel_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    MoviePlayerPanel_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    MoviePlayerPanel_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Image_Mask_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Image_Mask_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_Mask_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Image_Mask_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Image_Mask_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  self.CaseModule = self:GetOtherSubModule("CaseModule")
  self.CurrentPerformID = nil
  self.OperationController = nil
  self.BoardController = nil
  self.FSM = nil
  self.bCaselistIsShow = true
  self.bSwitchingBoard = false
  self.PendingStagePerformID = nil
  self._StageClearPendingDisplayList = nil
  self._StageClearPendingDisplayTick = nil
  self._bStageClearShown = false
  self._PendingScenarioPlayList = nil
  self._PendingScenarioPlayListSet = nil
  self._FlushScenarioPlayListTickHandle = nil
  self._ClueStagePendingScenarioSID = nil
  self._ClueScenarioPendingSID = nil
  self._StageScenarioGateList = nil
  self._PendingParallelScenarioServerStage = nil
  self._ZoomLongPressInterval = GetCaseConstNumber("ZoomTimer") or 0.5
  self._LocateClickThreshold = GetCaseConstNumber("BtnLocateClickThreshold") or 1.0
  self._LocateLastClickTime = nil
  self._LocateFocusIndex = nil
  self._ZoomInLongPressTickHandle = nil
  self._ZoomInLongPressAccumTime = 0
  self._ZoomOutLongPressTickHandle = nil
  self._ZoomOutLongPressAccumTime = 0
  self.LastSidebarType = nil
  self.LastSidebarID = nil
  self._PreDramaStateType = nil
  self._ResumeFromSidebar = nil
  self._bDragExitAsFull = nil
  self._PendingDeduceTakeoverAddBtnID = nil
  self.CurrentSidebarWidgetName = nil
  local scenarioModule = self:GetOtherSubModule("ScenarioModule")
  self.ScenarioSys = scenarioModule and scenarioModule:GetSubModuleSystem("ScenarioSys") or nil
  self.bCaseTitleExpanded = true
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self:SetWidgetLuaBindingLocalizedText("Btn_ClueBase_Txt_ClueBaseTitle_Text", Trans_CaseTask.ClueLib_Title)
end

function c_UMG_ClueBoardNew_Panel:BindingRedDot()
  local caseID = self:GetCurrentCaseID()
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if RedDotUIModule then
    self.RedDotBtnClueBindingHandle = RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Case_Region_StageCluesReady, self.WidgetBP.Btn_ClueBase.UMG_Common_RedDot, caseID)
    self.RedDotBtnRewardBindingHandle = RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Case_Region_UnclaimedReward, self.WidgetBP.UMG_ClueBoardNew_RewardBtn.UMG_Common_RedDot, caseID)
  end
end

function c_UMG_ClueBoardNew_Panel:_EnqueueScenarioForPlayList(ScenarioInstanceID, reason)
  local sid = tonumber(ScenarioInstanceID)
  if not sid or sid <= 0 then
    return
  end
  self._PendingScenarioPlayList = self._PendingScenarioPlayList or {}
  self._PendingScenarioPlayListSet = self._PendingScenarioPlayListSet or {}
  if self._PendingScenarioPlayListSet[sid] then
    return
  end
  self._PendingScenarioPlayListSet[sid] = true
  table.insert(self._PendingScenarioPlayList, sid)
  _SP.Logger.LogFormat("[CBN_ClueBoardNew][Plot] EnqueueScenarioForPlayList ScenarioInstanceID=%s reason=%s", tostring(sid), tostring(reason))
  self:_ScheduleFlushScenarioPlayListNextTick()
end

function c_UMG_ClueBoardNew_Panel:_ScheduleFlushScenarioPlayListNextTick()
  if self._FlushScenarioPlayListTickHandle then
    return
  end
  self._FlushScenarioPlayListTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self._OnFlushScenarioPlayListTick)
end

function c_UMG_ClueBoardNew_Panel:_OnFlushScenarioPlayListTick(_delta)
  if self._FlushScenarioPlayListTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._FlushScenarioPlayListTickHandle)
    self._FlushScenarioPlayListTickHandle = nil
  end
  self:_FlushScenarioPlayList()
end

function c_UMG_ClueBoardNew_Panel:_FlushScenarioPlayList()
  local list = self._PendingScenarioPlayList
  self._PendingScenarioPlayList = nil
  self._PendingScenarioPlayListSet = nil
  self._ClueScenarioPendingSID = nil
  if not list or 0 == #list then
    return
  end
  _SP.Logger.LogFormat("[CBN_ClueBoardNew][Plot] PlayList Scenarios=%s", table.concat(list, ","))
  local scenarioSys = self.ScenarioSys
  if scenarioSys and scenarioSys.PlayList then
    scenarioSys:PlayList(list)
    return
  end
  if scenarioSys and scenarioSys.GetPlayerParams and scenarioSys.ControllerPlay then
    local p = scenarioSys:GetPlayerParams()
    p.ScenarioInstanceIDs = list
    p.PlayReason = "ClueBoardNew:FlushScenarioPlayList"
    scenarioSys:ControllerPlay(p)
  end
end

function c_UMG_ClueBoardNew_Panel:FlushPendingScenarioPlayListImmediately()
  if not self._PendingScenarioPlayList or 0 == #self._PendingScenarioPlayList then
    return
  end
  if self._FlushScenarioPlayListTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._FlushScenarioPlayListTickHandle)
    self._FlushScenarioPlayListTickHandle = nil
  end
  self:_FlushScenarioPlayList()
end

function c_UMG_ClueBoardNew_Panel:IsScenarioPlaying()
  return self:_IsScenarioPlaying()
end

function c_UMG_ClueBoardNew_Panel:_IsScenarioPlaying()
  local sys = self.ScenarioSys
  if not sys then
    return false
  end
  if sys.bLightWeightPlaying then
    return true
  end
  if sys.PlayQueue and #sys.PlayQueue > 0 then
    return true
  end
  if sys.OnlyPlayingPlayer ~= nil then
    return true
  end
  if nil ~= sys.OnlyPlayingPlayerF then
    return true
  end
  if nil ~= sys.FloatSwitcherHandle then
    return true
  end
  return false
end

function c_UMG_ClueBoardNew_Panel:HasPendingClueScenario()
  return self._ClueScenarioPendingSID ~= nil or self:_IsScenarioPlaying()
end

function c_UMG_ClueBoardNew_Panel:IsScenarioGatingStageAdvance()
  if self:IsDeduceStageAdvanceBypass() then
    return false
  end
  return self:HasPendingClueScenario()
end

function c_UMG_ClueBoardNew_Panel:SetDeduceStageAdvanceBypass(bOn)
  if bOn then
    self._bDeduceStageAdvanceBypass = true
    self._DeduceBypassStartClock = os.clock()
    _SP.Logger.LogFormat("[CBN_ScenarioGate] \230\142\168\230\188\148\230\142\168\232\191\155\229\188\128\229\144\175 F \229\137\167\230\131\133\230\151\129\232\183\175 CaseID=%s", tostring(self:GetCurrentCaseID()))
  else
    self:ClearDeduceStageAdvanceBypass("SetFalse")
  end
end

function c_UMG_ClueBoardNew_Panel:IsDeduceStageAdvanceBypass()
  if not self._bDeduceStageAdvanceBypass then
    return false
  end
  local startClock = self._DeduceBypassStartClock
  if startClock and os.clock() - startClock > DEDUCE_BYPASS_MAX_DURATION then
    self:ClearDeduceStageAdvanceBypass("Timeout")
    return false
  end
  return true
end

function c_UMG_ClueBoardNew_Panel:ClearDeduceStageAdvanceBypass(reason)
  if not self._bDeduceStageAdvanceBypass then
    return
  end
  self._bDeduceStageAdvanceBypass = nil
  self._DeduceBypassStartClock = nil
  _SP.Logger.LogFormat("[CBN_ScenarioGate] \230\142\168\230\188\148\230\142\168\232\191\155 F \229\137\167\230\131\133\230\151\129\232\183\175\230\184\133\233\153\164 reason=%s", tostring(reason))
end

function c_UMG_ClueBoardNew_Panel:HasPendingScenarioPlayList()
  return self._PendingScenarioPlayList ~= nil and #self._PendingScenarioPlayList > 0
end

function c_UMG_ClueBoardNew_Panel:GetClueScenarioPendingSID()
  return self._ClueScenarioPendingSID
end

function c_UMG_ClueBoardNew_Panel:_StoreStageScenarioPending(StageScenarioID)
  if StageScenarioID and StageScenarioID > 0 then
    self._ClueStagePendingScenarioSID = StageScenarioID
  end
end

function c_UMG_ClueBoardNew_Panel:FlushStageScenarioPendingAfterClue()
  local sid = self._ClueStagePendingScenarioSID
  self._ClueStagePendingScenarioSID = nil
  if not sid or not self.ScenarioSys then
    return
  end
  local PlayerParams = self.ScenarioSys:GetPlayerParams()
  PlayerParams.ScenarioInstanceIDs = {sid}
  PlayerParams.PlayReason = "ClueBoardNew_ClueBase:OnStageAdvance(afterClueScenario)"
  _SP.Logger.LogFormat("[CBN_ClueBoardNew][Plot] RequestPlay ScenarioInstanceID=%s reason=%s (FlushStageScenarioAfterClue)", tostring(sid), tostring(PlayerParams.PlayReason))
  self:_EnqueueScenarioForPlayList(sid, PlayerParams.PlayReason)
end

function c_UMG_ClueBoardNew_Panel:PeekNextStageScenarioGate()
  if not self._StageScenarioGateList or 0 == #self._StageScenarioGateList then
    return nil
  end
  return self._StageScenarioGateList[1]
end

function c_UMG_ClueBoardNew_Panel:ConsumeNextStageScenarioGate()
  if not self._StageScenarioGateList or 0 == #self._StageScenarioGateList then
    return nil
  end
  return table.remove(self._StageScenarioGateList, 1)
end

function c_UMG_ClueBoardNew_Panel:EnqueueStageScenarioGateImmediately(sid)
  if not sid or sid <= 0 or not self.ScenarioSys then
    return
  end
  local PlayerParams = self.ScenarioSys:GetPlayerParams()
  PlayerParams.ScenarioInstanceIDs = {sid}
  PlayerParams.PlayReason = "ClueBoardNew_ClueBase:StageScenarioGate"
  self:_EnqueueScenarioForPlayList(sid, PlayerParams.PlayReason)
end

function c_UMG_ClueBoardNew_Panel:FlushRemainingStageScenarioGates()
  local list = self._StageScenarioGateList
  self._StageScenarioGateList = nil
  if not list or 0 == #list then
    return
  end
  _SP.Logger.LogFormat("[CBN_ScenarioGate] FlushRemainingStageScenarioGates gateN=%d (UIAnim\231\187\147\230\157\159\232\144\189UIOp)", #list)
  for _, gate in ipairs(list) do
    if gate and gate.sid and gate.sid > 0 then
      self:EnqueueStageScenarioGateImmediately(gate.sid)
    end
  end
end

function c_UMG_ClueBoardNew_Panel:ResolveParallelSubStageScenario(parallelSubStageIds)
  local serverStageID = self._PendingParallelScenarioServerStage
  self._PendingParallelScenarioServerStage = nil
  if not serverStageID or serverStageID <= 0 then
    return
  end
  if not parallelSubStageIds or not next(parallelSubStageIds) then
    return
  end
  local CaseID = self:GetCurrentCaseID()
  local routeDataSys = self.ParentSubModule and self.ParentSubModule.GetSubModuleSystem and self.ParentSubModule:GetSubModuleSystem("CaseRouteData")
  if not (CaseID and routeDataSys) or not routeDataSys.GetClientStageIDsByServerStageID then
    return
  end
  local CaseStageTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseStageTable)
  local cands = routeDataSys:GetClientStageIDsByServerStageID(CaseID, serverStageID)
  for _, cid in ipairs(cands) do
    local subCfg = cid and parallelSubStageIds[cid] and CaseStageTable and CaseStageTable[cid]
    if subCfg and (subCfg.StagePerformID or subCfg.ScenarioID) then
      self.PendingStagePerformID = subCfg.StagePerformID or self.PendingStagePerformID
      local scenarioID = subCfg.ScenarioID
      if scenarioID and scenarioID > 0 then
        self._StageScenarioGateList = self._StageScenarioGateList or {}
        table.insert(self._StageScenarioGateList, {
          sid = scenarioID,
          stageID = cid,
          serverStageID = serverStageID
        })
      end
      _SP.Logger.LogFormat("[CBN_ScenarioGate] \229\185\182\229\136\151\229\173\144\230\161\163\229\137\167\230\131\133\232\161\165\229\133\168 serverStageID=%d subStage=%s perform=%s scenario=%s", serverStageID, tostring(cid), tostring(subCfg.StagePerformID or 0), tostring(scenarioID or 0))
      return
    end
  end
end

function c_UMG_ClueBoardNew_Panel:OnUnInitialize()
  self:_AbortRollBackPerform()
  if self._bTraceBackPending then
    self._bTraceBackPending = false
    self._TraceBackPendingCaseID = nil
  end
  self._bTraceBackBoardRebuilt = nil
  self:_CleanupZoomLongPressTicks()
  self._ClueStagePendingScenarioSID = nil
  self._ClueScenarioPendingSID = nil
  self._StageScenarioGateList = nil
  self._PendingParallelScenarioServerStage = nil
  self._bDeduceStageAdvanceBypass = nil
  self._DeduceBypassStartClock = nil
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self:_UnbindMoviePlayDelegates()
  self._CaseWidgetStyleShellCacheCaseID = nil
  self._CaseWidgetStyleShellCacheRow = nil
  self.CaseModule = nil
  self.BoardController = nil
  self.FSM = nil
  self.CurrentPerformID = nil
  self.ScenarioSys = nil
  self.CurrencyController = nil
  self:_UnbindBtnLocateClickEvent()
  self:_UnbindRedDot()
  self:RemoveOperation()
end

function c_UMG_ClueBoardNew_Panel:_CleanupZoomLongPressTicks()
  if self._ZoomInLongPressTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._ZoomInLongPressTickHandle)
    self._ZoomInLongPressTickHandle = nil
  end
  if self._ZoomOutLongPressTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._ZoomOutLongPressTickHandle)
    self._ZoomOutLongPressTickHandle = nil
  end
end

function c_UMG_ClueBoardNew_Panel:_GetPanelClueBoardCanvas()
  local wp = self.WidgetBP
  return wp and wp.Panel_ClueBoard or nil
end

function c_UMG_ClueBoardNew_Panel:_OnCaseBoardEmptyMountFinished()
  local caseID = self:GetCurrentCaseID()
  self.ParentSubModule:SetCurrentCaseID(caseID)
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if RedDotUIModule then
    RedDotUIModule:MarkDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Case_NewCase, {caseID})
  end
  self:CheckFirstOpenCase(caseID)
  self:OnFSMStateEntered(self.FSM and self.FSM.CurrentStateType or self.StateType.UIOp)
  if self.FSM and self.FSM.CurrentStateType == self.StateType.FirstOpen then
    self:_RefreshPanelAfterMount(caseID)
    return
  end
  if self.FSM then
    self.FSM:SetBeginState(self.StateType.Start, caseID)
  end
  self:_RefreshPanelAfterMount(caseID)
  self:_TryCatchUpUnreadStagePerform(caseID)
end

function c_UMG_ClueBoardNew_Panel:_TryCatchUpUnreadStagePerform(CaseID)
  if not CaseID or CaseID <= 0 then
    return
  end
  if self.CurrentPerformID then
    return
  end
  local caseData = self.CaseModule:GetCaseData(CaseID)
  if not (caseData and caseData.RefreshCaseInfo) or not caseData.IsStageFinished then
    return
  end
  local performID = self:_FindLatestFinishedStagePerformID(CaseID)
  if not performID or performID <= 0 then
    return
  end
  if caseData.IsCaseVideoPlayed and caseData:IsCaseVideoPlayed(performID) then
    return
  end
  if not self.FSM then
    return
  end
  _SP.Logger.LogFormat("[CBN_ClueBoardNew_Panel] _TryCatchUpUnreadStagePerform catch-up PerformID=%d CaseID=%d", performID, CaseID)
  self:OnEnterDramaState(performID)
end

function c_UMG_ClueBoardNew_Panel:_FindLatestFinishedStagePerformID(CaseID)
  local caseData = self.CaseModule and self.CaseModule:GetCaseData(CaseID)
  if not (caseData and caseData.RefreshCaseInfo) or not caseData.IsStageFinished then
    return nil
  end
  local unlockedStages = caseData:RefreshCaseInfo()
  if not unlockedStages or 0 == #unlockedStages then
    return nil
  end
  local CaseStageTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseStageTable)
  local routeDataSys = self.ParentSubModule and self.ParentSubModule.GetSubModuleSystem and self.ParentSubModule:GetSubModuleSystem("CaseRouteData")
  for i = #unlockedStages, 1, -1 do
    local stageCfg = unlockedStages[i]
    if stageCfg and caseData:IsStageFinished(stageCfg.ID) then
      local performID = stageCfg.StagePerformID
      if (not performID or performID <= 0) and routeDataSys and routeDataSys.GetClientStageIDsByServerStageID and stageCfg.ServerStageID and stageCfg.ServerStageID > 0 then
        local cands = routeDataSys:GetClientStageIDsByServerStageID(CaseID, stageCfg.ServerStageID)
        for _, cid in ipairs(cands or {}) do
          local subCfg = cid and CaseStageTable and CaseStageTable[cid]
          if subCfg and subCfg.StagePerformID and subCfg.StagePerformID > 0 then
            performID = subCfg.StagePerformID
            break
          end
        end
      end
      if performID and performID > 0 then
        return performID
      end
    end
  end
  return nil
end

function c_UMG_ClueBoardNew_Panel:RefreshNewPerformIndicators()
  local caseID = self:GetCurrentCaseID()
  if not caseID or caseID <= 0 then
    return
  end
  if self.BoardController and self.BoardController.RefreshClueBoardPlayTagVisibility then
    self.BoardController:RefreshClueBoardPlayTagVisibility()
  end
  local dynamic = self.BoardController
  if dynamic and dynamic.CollectCasePerformIDs then
    self.ParentSubModule:RefreshCaseNewPerformRedDot(caseID, dynamic:CollectCasePerformIDs(caseID))
  end
end

function c_UMG_ClueBoardNew_Panel:_ReportLatestStagePerform(CaseID)
  local performID = self:_FindLatestFinishedStagePerformID(CaseID)
  if not performID or performID <= 0 then
    return
  end
  self:_ReportCaseVideoPlayed(performID)
end

function c_UMG_ClueBoardNew_Panel:_RefreshPanelAfterMount(caseID)
  self:RefreshSwitchCaseBtnVisibility()
  self:RefreshDeductionEndingAndReviewUI(caseID)
  self:UpdateZoom()
  self:RefreshCaseTitleAndTopBarForCase(caseID)
  self:RefreshDeduceBtnVisibility()
  if self.BoardController and self.BoardController.RefreshClueBoardPlayTagVisibility then
    self.BoardController:RefreshClueBoardPlayTagVisibility()
  end
  if self.BoardController and self.BoardController.RefreshClueBoardCompleteState then
    self.BoardController:RefreshClueBoardCompleteState()
  end
end

function c_UMG_ClueBoardNew_Panel:_MountCaseBoardEmptyToPanelClueBoard()
  local canvas = self:_GetPanelClueBoardCanvas()
  if not canvas then
    _SP.Logger.LogWarn("[CBN_ClueBoardNew_Panel] Panel_ClueBoard \230\156\170\231\187\145\229\174\154\239\188\140\232\183\179\232\191\135\230\161\136\228\187\182\230\157\191\229\181\140\229\133\165")
    return
  end
  local dynamicCtrl = self.ViewModel:GetWidgetLuaObject(CASE_BOARD_EMPTY_NAME)
  if not dynamicCtrl or not dynamicCtrl.WidgetBP then
    _SP.Logger.LogWarn("[CBN_ClueBoardNew_Panel] %s \230\156\170\229\176\177\231\187\170\239\188\136\232\175\183\231\161\174\232\174\164 SMC.WidgetPanelList \229\183\178\233\162\132\232\189\189\239\188\137", CASE_BOARD_EMPTY_NAME)
    return
  end
  canvas:ClearChildren()
  _SP.UIUtil.AddFullChildToCanvas(dynamicCtrl.WidgetBP, canvas)
  self.ViewModel:OpenWidget(CASE_BOARD_EMPTY_NAME)
  self.BoardController = dynamicCtrl
  self:_OnCaseBoardEmptyMountFinished()
end

function c_UMG_ClueBoardNew_Panel:_UnmountCaseBoardEmptyFromPanelClueBoard()
  local canvas = self:_GetPanelClueBoardCanvas()
  if canvas then
    canvas:ClearChildren()
  end
  self.ViewModel:CloseWidget(TRUTH_REVIEW_WIDGET_NAME)
  self.ViewModel:CloseWidget(CASE_BOARD_EMPTY_NAME)
  self.BoardController = nil
end

function c_UMG_ClueBoardNew_Panel:InitFSM()
  local cfg = self.ParentSubModule.SubModuleConfig
  local fsmPath = cfg.FSMClassPath
  self.FSM = _SP.MakeClass(fsmPath).New("ClueBoardNewFSM", self, self.StateType)
  self._bDragClueHideBtnLocate = false
end

function c_UMG_ClueBoardNew_Panel:GetCurrentBoardController()
  return self.BoardController
end

function c_UMG_ClueBoardNew_Panel:OnFSMStateEntered(StateType)
  local BoardController = self:GetCurrentBoardController()
  if not BoardController then
    return
  end
  BoardController:SetBoardPlayerDragEnabled(StateType == self.StateType.UIOp)
end

function c_UMG_ClueBoardNew_Panel:FindClueInBoard(ClueID)
  local boardController = self:GetCurrentBoardController()
  if not boardController then
    return nil
  end
  if nil ~= ClueID and "" ~= ClueID then
    return boardController:FindClueWidgetInBoard(ClueID)
  end
  return boardController:FindFirstEmptyClueWidgetInBoard()
end

function c_UMG_ClueBoardNew_Panel:GetCurrentCaseID()
  return self.ParentSubModule:GetCurrentCaseID()
end

function c_UMG_ClueBoardNew_Panel:GetActiveDragAddBtnID()
  return self._ActiveDragAddBtnID
end

function c_UMG_ClueBoardNew_Panel:SetActiveDragAddBtnID(ID)
  self._ActiveDragAddBtnID = ID
end

function c_UMG_ClueBoardNew_Panel:SetDragExitAsFull(bAsFull)
  self._bDragExitAsFull = bAsFull or nil
end

function c_UMG_ClueBoardNew_Panel:ConsumeDragExitAsFull()
  local bAsFull = self._bDragExitAsFull and true or false
  self._bDragExitAsFull = nil
  return bAsFull
end

function c_UMG_ClueBoardNew_Panel:GetPendingDeduceTakeoverAddBtnID()
  return self._PendingDeduceTakeoverAddBtnID
end

function c_UMG_ClueBoardNew_Panel:SetPendingDeduceTakeoverAddBtnID(AddBtnID)
  self._PendingDeduceTakeoverAddBtnID = AddBtnID or nil
end

function c_UMG_ClueBoardNew_Panel:GetResumeFromSidebar()
  return self._ResumeFromSidebar
end

function c_UMG_ClueBoardNew_Panel:SetResumeFromSidebar(bResume)
  self._ResumeFromSidebar = bResume
end

function c_UMG_ClueBoardNew_Panel:RefreshGamepadInputPromptsVisibility()
  self:_RefreshGamepadInputPromptsVisibility()
end

function c_UMG_ClueBoardNew_Panel:SwitchBoard(CaseID)
  if self.bSwitchingBoard then
    return
  end
  self.bSwitchingBoard = true
  self:ClearDeduceStageAdvanceBypass("SwitchBoard")
  self.ParentSubModule:ClearPendingCaseStageReminder(self:GetCurrentCaseID())
  self:_DiscardPendingStageClearDisplay()
  self:_HideStageClearReminder()
  self:_UnbindRedDot()
  self.ParentSubModule:SetCurrentCaseID(CaseID)
  self:BindingRedDot()
  self.CurrentPerformID = nil
  if self.BoardController then
    self.BoardController:ResetBoardItemCreator()
    self.BoardController:InitCaseUI()
    self.BoardController:InitClueBoardDragPanel()
    self:UpdateZoom()
    local dragSys = self.ParentSubModule:GetSubModuleSystem("ClueDrag")
    if dragSys then
      dragSys:RefreshSystemAddBtnData(CaseID)
    end
    self.BoardController:FocusBoardOnPriorityTarget()
  end
  self.bSwitchingBoard = false
  self:CheckFirstOpenCase(CaseID)
  if self.FSM and self.FSM.CurrentStateType == self.StateType.FirstOpen then
    self:_RefreshPanelAfterSwitchBoard(CaseID)
    self.ParentSubModule:OnCaseUIOpen(CaseID)
    self:_TryCatchUpUnreadStagePerform(CaseID)
    return
  end
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if RedDotUIModule then
    RedDotUIModule:MarkDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Case_NewCase, {CaseID})
  end
  self:_RefreshPanelAfterSwitchBoard(CaseID)
  self.ParentSubModule:OnCaseUIOpen(CaseID)
  self:_TryCatchUpUnreadStagePerform(CaseID)
end

function c_UMG_ClueBoardNew_Panel:_RefreshPanelAfterSwitchBoard(CaseID)
  self:RefreshDeductionEndingAndReviewUI(CaseID)
  self:RefreshCaseTitleAndTopBarForCase(CaseID)
  self:RefreshDeduceBtnVisibility()
  self:RefreshDeductionBackBtn(CaseID)
  self:_RefreshBtnLocateBadge()
  if self.BoardController and self.BoardController.RefreshClueBoardPlayTagVisibility then
    self.BoardController:RefreshClueBoardPlayTagVisibility()
  end
  if self.BoardController and self.BoardController.RefreshClueBoardCompleteState then
    self.BoardController:RefreshClueBoardCompleteState()
  end
end

function c_UMG_ClueBoardNew_Panel:UpdateZoom()
  local bc = self.BoardController
  if not bc then
    return
  end
  local alpha = bc:GetClueBoardZoomAlpha01()
  if nil == alpha then
    return
  end
  self:SetWidgetLuaBindingValue("ZoomBar_Progress_Settings_Percent", alpha)
  self:SetWidgetLuaBindingValue("ZoomBar_SPSlider_Settings_Value", alpha)
end

function c_UMG_ClueBoardNew_Panel:SetZoomBarVisible(bVisible)
  local vis = bVisible and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("ZoomBar_Visibility", vis)
  self:SetWidgetLuaBindingValue("ZoomBar_Btn_ZoomIn_Visibility", vis)
  self:SetWidgetLuaBindingValue("ZoomBar_Btn_ZoomOut_Visibility", vis)
  self:SetWidgetLuaBindingValue("ZoomBar_Panel_Slider_Visibility", vis)
  self:SetWidgetLuaBindingValue("ZoomBar_Progress_Settings_Visibility", vis)
end

function c_UMG_ClueBoardNew_Panel:BindEvent_ZoomBar_Btn_ZoomIn_Btn_ClickArea_OnClicked()
  local bc = self.BoardController
  if not bc or not bc:GetClueBoardDragPanel() then
    return
  end
  local dAlpha = (GetCaseConstNumber("AddAlphaDelta") or 0) * ZOOM_SCALE_RATE
  bc:ApplyClueBoardZoomDeltaAlpha(dAlpha)
end

function c_UMG_ClueBoardNew_Panel:BindEvent_ZoomBar_Btn_ZoomOut_Btn_ClickArea_OnClicked()
  local bc = self.BoardController
  if not bc or not bc:GetClueBoardDragPanel() then
    return
  end
  local dAlpha = -(GetCaseConstNumber("SubAlphaDelta") or 0) * ZOOM_SCALE_RATE
  bc:ApplyClueBoardZoomDeltaAlpha(dAlpha)
end

function c_UMG_ClueBoardNew_Panel:BindEvent_ZoomBar_Btn_ZoomIn_Btn_ClickArea_OnPressed()
  self._ZoomInLongPressAccumTime = 0
  self:BindEvent_ZoomBar_Btn_ZoomIn_Btn_ClickArea_OnClicked()
  if not self._ZoomInLongPressTickHandle then
    self._ZoomInLongPressTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self._OnZoomInLongPressTick)
  end
end

function c_UMG_ClueBoardNew_Panel:BindEvent_ZoomBar_Btn_ZoomIn_Btn_ClickArea_OnReleased()
  if self._ZoomInLongPressTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._ZoomInLongPressTickHandle)
    self._ZoomInLongPressTickHandle = nil
  end
end

function c_UMG_ClueBoardNew_Panel:_OnZoomInLongPressTick(DeltaTime)
  self._ZoomInLongPressAccumTime = self._ZoomInLongPressAccumTime + DeltaTime
  if self._ZoomInLongPressAccumTime >= self._ZoomLongPressInterval then
    self._ZoomInLongPressAccumTime = 0
    self:BindEvent_ZoomBar_Btn_ZoomIn_Btn_ClickArea_OnClicked()
  end
end

function c_UMG_ClueBoardNew_Panel:BindEvent_ZoomBar_Btn_ZoomOut_Btn_ClickArea_OnPressed()
  self._ZoomOutLongPressAccumTime = 0
  self:BindEvent_ZoomBar_Btn_ZoomOut_Btn_ClickArea_OnClicked()
  if not self._ZoomOutLongPressTickHandle then
    self._ZoomOutLongPressTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self._OnZoomOutLongPressTick)
  end
end

function c_UMG_ClueBoardNew_Panel:BindEvent_ZoomBar_Btn_ZoomOut_Btn_ClickArea_OnReleased()
  if self._ZoomOutLongPressTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._ZoomOutLongPressTickHandle)
    self._ZoomOutLongPressTickHandle = nil
  end
end

function c_UMG_ClueBoardNew_Panel:_OnZoomOutLongPressTick(DeltaTime)
  self._ZoomOutLongPressAccumTime = self._ZoomOutLongPressAccumTime + DeltaTime
  if self._ZoomOutLongPressAccumTime >= self._ZoomLongPressInterval then
    self._ZoomOutLongPressAccumTime = 0
    self:BindEvent_ZoomBar_Btn_ZoomOut_Btn_ClickArea_OnClicked()
  end
end

function c_UMG_ClueBoardNew_Panel:BindEvent_ZoomBar_SPSlider_Settings_OnValueChanged(fValue)
  local bc = self.BoardController
  if not bc then
    return
  end
  bc:ApplyClueBoardZoomToAlpha(fValue)
end

function c_UMG_ClueBoardNew_Panel:BindEvent_ZoomBar_SPSlider_Settings_OnMouseCaptureBegin()
end

function c_UMG_ClueBoardNew_Panel:BindEvent_ZoomBar_SPSlider_Settings_OnMouseCaptureEnd()
end

function c_UMG_ClueBoardNew_Panel:RefreshSwitchCaseBtnVisibility()
  local caseSys = self.CaseModule:GetSubModuleSystem("Case")
  if not caseSys or not caseSys.CountUnlockedCasesOfType then
    return
  end
  local curCaseID = self:GetCurrentCaseID()
  local sameTypeCount = caseSys:CountUnlockedCasesOfType(curCaseID)
  local bShow = sameTypeCount > 1
  self:_ApplySwitchCaseSlot(bShow)
end

function c_UMG_ClueBoardNew_Panel:_GetTopInfoGroupController()
  if self.CurrencyController and self.CurrencyController.WidgetBP then
    return self.CurrencyController
  end
  local top = self.WidgetBP and self.WidgetBP.UMG_Common_Top
  if top and top.UMG_Common_TopInfo_Group then
    self.CurrencyController = self.ViewModel:GetWidgetLuaObjectByUserWidget(top.UMG_Common_TopInfo_Group)
  end
  if not self.CurrencyController then
    self.CurrencyController = self.ViewModel:GetWidgetLuaObject("UMG_Common_TopInfo_Group")
  end
  return self.CurrencyController
end

function c_UMG_ClueBoardNew_Panel:_ApplySwitchCaseSlot(bShow)
  self:SetWidgetLuaBindingValue("UMG_Common_Top_UMG_Common_TopInfo_Group_Visibility", bShow and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
  local topInfo = self:_GetTopInfoGroupController()
  if not topInfo then
    if bShow then
      _SP.Logger.LogWarn("[CBN_ClueBoardNew_Panel] \233\161\182\230\160\143 UMG_Common_TopInfo_Group \230\142\167\229\136\182\229\153\168\230\156\170\229\176\177\231\187\170\239\188\140\229\136\135\230\141\162\230\161\136\228\187\182\230\140\137\233\146\174\230\156\170\230\140\130\232\189\189")
    end
    return
  end
  if bShow then
    topInfo:SetTag_SPNamedSlot_Custom1(self.ParentSubModule.SubModuleConfig.SwitchCaseSlotTag, nil, Trans_CaseTask.Btn_SwitchCase, self, self.OnSwitchCaseBtnClicked)
  else
    topInfo:SetTag_SPNamedSlot_Custom1(nil)
  end
end

function c_UMG_ClueBoardNew_Panel:RefreshClueBtnVisibility(CaseID)
  if not CaseID then
    return
  end
  local CaseObj = self.CaseModule:GetCaseData(CaseID)
  if not CaseObj then
    return
  end
  local vis = CaseObj:IsFinished() and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible
  self:SetWidgetLuaBindingValue("Btn_ClueBase_Visibility", vis)
end

function c_UMG_ClueBoardNew_Panel:RefreshDeductionEndingAndReviewUI(CaseID)
  CaseID = CaseID or self:GetCurrentCaseID()
  if not CaseID or 0 == CaseID then
    return
  end
  local caseSys = self.CaseModule:GetSubModuleSystem("Case")
  if not caseSys then
    return
  end
  local e = _SP.DataManager.DataEnumTypeConfig.CaseType
  if not caseSys:IsCaseMultiEnding(CaseID) then
    self:SetWidgetLuaBindingValue("Btn_Review_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Panel_Review_Visibility", UE.ESlateVisibility.Collapsed)
    if caseSys:GetCaseType(CaseID) == e.Region then
      self:RefreshRegionProgressUI(CaseID)
    else
      self:SetWidgetLuaBindingValue("Text_EndingProgress_Visibility", UE.ESlateVisibility.Collapsed)
    end
    self:RefreshRewardBtnUI(CaseID)
    return
  end
  self:SetWidgetLuaBindingValue("Text_EndingProgress_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Panel_Review_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  local CaseObj = self.CaseModule:GetCaseData(CaseID)
  local total = lt_CSM_CBN_CaseEndingUI.CountTotalEndingsForCase(CaseID)
  local collected = lt_CSM_CBN_CaseEndingUI.CountCollectedEndings(CaseObj, CaseID)
  local prefix = _SP.MultiLanguageManager:GetLanguageTransData(Trans_CaseTask.EndingProgress_Prefix)
  self:SetWidgetLuaBindingValue("Text_EndingProgress_Text", string.format("%s%d/%d", prefix, collected, total))
  local showReview = CaseObj and lt_CSM_CBN_CaseEndingUI.HasPublishedRealEnding(CaseObj, CaseID)
  self:SetWidgetLuaBindingValue("Btn_Review_Visibility", showReview and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingLocalizedText("Btn_Review_Txt_Content_Text", Trans_CaseTask.TruthReview_Btn)
  self:RefreshRewardBtnUI(CaseID)
end

function c_UMG_ClueBoardNew_Panel:RefreshRegionProgressUI(CaseID)
  local caseObj = self.CaseModule:GetCaseData(CaseID)
  if not caseObj then
    return
  end
  local progressText = caseObj:GetOnBoardCaseProgressText()
  local prefix = _SP.MultiLanguageManager:GetLanguageTransData(Trans_CaseTask.RegionProgress_Prefix)
  self:SetWidgetLuaBindingValue("Txt_Content_Text", string.format("%s %s", prefix, progressText))
end

function c_UMG_ClueBoardNew_Panel:RefreshRewardBtnUI(CaseID)
  local caseSys = self.CaseModule:GetSubModuleSystem("Case")
  local caseObj = self.CaseModule:GetCaseData(CaseID)
  local e = _SP.DataManager.DataEnumTypeConfig.CaseType
  local isRegion = caseSys and caseObj and caseSys:GetCaseType(CaseID) == e.Region
  local rewardVis = isRegion and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("HorizontalBox_Reward_Visibility", rewardVis)
end

function c_UMG_ClueBoardNew_Panel:EnterTruthReviewOverlay()
  local rc = self.ViewModel:GetWidgetLuaObject(TRUTH_REVIEW_WIDGET_NAME)
  if not rc then
    _SP.Logger.LogWarn("[CBN_ClueBoardNew_Panel] %s \230\156\170\229\176\177\231\187\170", TRUTH_REVIEW_WIDGET_NAME)
    return
  end
  rc:SetHostPanel(self)
  rc:RefreshTruthReview(self:GetCurrentCaseID())
  self.ViewModel:OpenWidget(TRUTH_REVIEW_WIDGET_NAME)
end

function c_UMG_ClueBoardNew_Panel:ExitTruthReviewOverlay()
  self.ViewModel:CloseWidget(TRUTH_REVIEW_WIDGET_NAME)
end

function c_UMG_ClueBoardNew_Panel:RefreshCaseTitleAndTopBarForCase(CaseID)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", Trans_CaseTask.CaseBoard_MainTitle)
  CaseID = CaseID or self:GetCurrentCaseID()
  if not CaseID or 0 == CaseID then
    return
  end
  local row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CaseUITable, CaseID)
  if not row then
    return
  end
  if row.NameID then
    self:SetWidgetLuaBindingLocalizedText("CaseTitle_Txt_Title_Text", row.NameID)
  end
  if row.DescID then
    self:SetWidgetLuaBindingLocalizedText("CaseTitle_Txt_Content_Text", row.DescID)
  end
  local caseBoardMain = self.ParentSubModule:GetSubModuleSystem("CaseBoardMain")
  local systemTitle = caseBoardMain and caseBoardMain:GetCaseTypeSubtitleText(CaseID) or _SP.MultiLanguageManager:GetLanguageTransData(Trans_CaseTask.CaseType_Core)
  self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", systemTitle)
  self:_ApplyCaseWidgetStyleForShell(CaseID)
  self:_ApplyCaseBgForCase(row)
end

function c_UMG_ClueBoardNew_Panel:_ApplyCaseBgForCase(caseRow)
  if not (caseRow and self.IconLoader) or not self.WidgetBP then
    return
  end
  local bgPath = caseRow.BoardBGImg
  if type(bgPath) ~= "string" or "" == bgPath then
    return
  end
  self.IconLoader:LoadIcon(bgPath, self, self._OnCaseBgLoaded, self.WidgetBP.Img_CaseBg)
end

function c_UMG_ClueBoardNew_Panel:_OnCaseBgLoaded(texture, imgWidget)
  if not imgWidget or not imgWidget:IsValid() then
    return
  end
  if not texture then
    imgWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  imgWidget:SetBrushFromTexture(texture, false)
  imgWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_ClueBoardNew_Panel:_ApplyCaseWidgetStyleForShell(CaseID)
  if not (self.CaseModule and self.WidgetBP) or not self.IconLoader then
    return
  end
  local caseSys = self.CaseModule:GetSubModuleSystem("Case")
  local styleRow = lt_CSM_CBN_CaseWidgetTable.GetStyleRowWithMainCaseOverrides(CaseID, caseSys)
  if not styleRow then
    return
  end
  lt_CSM_CBN_CaseWidgetStyleApply.ApplyForBoardUmgType({
    styleRow = styleRow,
    boardUmgType = BoardUMGType.ClueBoard,
    widgetBP = self.WidgetBP,
    iconLoader = self.IconLoader,
    owner = self
  })
  local caseTitleRoot = self.WidgetBP.CaseTitle
  if caseTitleRoot then
    lt_CSM_CBN_CaseWidgetStyleApply.ApplyForBoardUmgType({
      styleRow = styleRow,
      boardUmgType = BoardUMGType.CaseTitle,
      widgetBP = caseTitleRoot,
      iconLoader = self.IconLoader,
      owner = self
    })
    local iconPath = styleRow.ClueBoardCaseTitleIconImagePath
    if type(iconPath) == "string" and "" ~= iconPath then
      self.IconLoader:LoadIcon(iconPath, self, lt_CSM_CBN_CaseWidgetStyleApply._OnMappingImageLoaded, caseTitleRoot, "Img_TitleIcon", "CaseTitleIcon")
    end
  end
  if self.WidgetBP.Btn_Review then
    lt_CSM_CBN_CaseWidgetStyleApply.ApplyForBoardUmgType({
      styleRow = styleRow,
      boardUmgType = BoardUMGType.ReviewBtn,
      widgetBP = self.WidgetBP.Btn_Review,
      iconLoader = self.IconLoader,
      owner = self
    })
  end
  if self.WidgetBP.Btn_DeductionBack then
    lt_CSM_CBN_CaseWidgetStyleApply.ApplyForBoardUmgType({
      styleRow = styleRow,
      boardUmgType = BoardUMGType.BackBtn,
      widgetBP = self.WidgetBP.Btn_DeductionBack,
      iconLoader = self.IconLoader,
      owner = self
    })
  end
end

function c_UMG_ClueBoardNew_Panel:_RegisterPanelDelegates()
  local sm = self.ParentSubModule
  self.BindID_CaseUnlock = self.CaseModule.Delegate_CaseUnlock:Register(self, self.OnCaseUnlock)
  self.BindID_SwitchBoard = sm.Delegate_SwitchBoard:Register(self, self.SwitchBoard)
  self.BindID_OpenBoardSidebar = sm.Delegate_OpenBoardSidebar:Register(self, self.OpenSidebar)
  self.BindID_ToUIopState = sm.Delegate_ToUIopState:Register(self, self.OnTurnToUIopState)
  self.BindID_AddBtnSelected = sm.Delegate_AddBtnSelected:Register(self, self.OnAddBtnSelected)
  self.BindID_CluePutOnBoard = self.CaseModule.Delegate_CluePutOnBoard:Register(self, self.OnCluePutOnBoard)
  self.BindID_CaseUIUpdate = sm.CaseUIUpdate:Register(self, self.OnCaseUIUpdate)
  self.BindID_CaseUpdate = self.CaseModule.Delegate_CaseUpdate:Register(self, self.OnCaseDataUpdate)
  self.BindID_CaseBackOk = self.CaseModule.Delegate_CaseBackSuccess:Register(self, self.OnCaseBackSuccess)
  self.Bind_Advance = self.CaseModule.Delegate_StageAdvance:Register(self, self.OnUIStageAdvance)
  self.BindID_EnterDramaState = sm.Delegate_EnterDramaState:Register(self, self.OnEnterDramaState)
  self.BindID_ExitDramaState = sm.Delegate_ExitDramaState:Register(self, self.OnExitDramaState)
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  if sm.Delegate_GetClueSideArrived then
    self.BindID_GetClueSideArrived = sm.Delegate_GetClueSideArrived:Register(self, self._OnGetClueSideArrived)
  end
  self.BindID_CaseReminder = self.CaseModule.Delegate_CaseReminder:Register(self, self.OnCaseReminderBroadcast)
  self.BindID_UIAnimExitFlushReminder = sm.Delegate_UIAnimStateExit:Register(self, self._OnUIAnimExitFlushReminder)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_ClueBoardNew_Panel:_UnregisterPanelDelegates()
  local sm = self.ParentSubModule
  self.CaseModule.Delegate_CaseUnlock:UnRegister(self.BindID_CaseUnlock)
  sm.Delegate_SwitchBoard:UnRegister(self.BindID_SwitchBoard)
  sm.Delegate_OpenBoardSidebar:UnRegister(self.BindID_OpenBoardSidebar)
  sm.Delegate_ToUIopState:UnRegister(self.BindID_ToUIopState)
  sm.Delegate_AddBtnSelected:UnRegister(self.BindID_AddBtnSelected)
  self.CaseModule.Delegate_CluePutOnBoard:UnRegister(self.BindID_CluePutOnBoard)
  sm.CaseUIUpdate:UnRegister(self.BindID_CaseUIUpdate)
  self.CaseModule.Delegate_CaseUpdate:UnRegister(self.BindID_CaseUpdate)
  self.CaseModule.Delegate_CaseBackSuccess:UnRegister(self.BindID_CaseBackOk)
  self.CaseModule.Delegate_StageAdvance:UnRegister(self.Bind_Advance)
  if self.BindID_CaseReminder then
    self.CaseModule.Delegate_CaseReminder:UnRegister(self.BindID_CaseReminder)
    self.BindID_CaseReminder = nil
  end
  if self.BindID_UIAnimExitFlushReminder then
    sm.Delegate_UIAnimStateExit:UnRegister(self.BindID_UIAnimExitFlushReminder)
    self.BindID_UIAnimExitFlushReminder = nil
  end
  sm.Delegate_EnterDramaState:UnRegister(self.BindID_EnterDramaState)
  sm.Delegate_ExitDramaState:UnRegister(self.BindID_ExitDramaState)
  self:_ClearCaseBackExitDramaBind()
  if self.BindID_GetClueSideArrived and sm.Delegate_GetClueSideArrived then
    sm.Delegate_GetClueSideArrived:UnRegister(self.BindID_GetClueSideArrived)
    self.BindID_GetClueSideArrived = nil
  end
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function c_UMG_ClueBoardNew_Panel:_OnTipsWidgetCreated(_, WidgetList)
  lt_CSM_CBN_TipsMount.OnTipsWidgetCreated(self, _, WidgetList)
end

function c_UMG_ClueBoardNew_Panel:_OnGetClueSideArrived(InfoList)
  lt_CSM_CBN_TipsMount.OnGetClueSideArrived(self, InfoList)
end

function c_UMG_ClueBoardNew_Panel:OnInputDeviceChanged(DeviceType)
  self:_RefreshGamepadInputPrompts()
  if 2 == DeviceType then
    local detailSys = self:GetSubModuleSystem("DetailPanel")
    if detailSys and detailSys.bVisible and self.FSM and self.FSM.CurrentStateType == self.StateType.UIOp then
      self.FSM:ChangeState(self.StateType.Sidebar)
      return
    end
    local dynamic = self.BoardController
    local nav = dynamic and dynamic.GamepadNavigation
    local st = self.FSM and self.FSM.CurrentStateType
    if nav and st == self.StateType.UIOp then
      nav:RebuildNavigationGraph()
      if not nav:GetCurrentFocusNodeID() then
        _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] OnInputDeviceChanged \229\136\135\229\136\176\230\137\139\230\159\132 -> SetGamepadFocusOnPriorityTarget")
        dynamic:SetGamepadFocusOnPriorityTarget()
      end
    end
  end
end

function c_UMG_ClueBoardNew_Panel:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if not bIsTrigger then
    return false
  end
  _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] c_UMG_ClueBoardNew_Panel:OnKeyHappened_UIManager InputLogicKey=%s", tostring(UIInputEvent.InputLogicKey))
  if UIInputEvent.NavInputKey then
    local dynamic = self.BoardController
    local nav = dynamic and dynamic.GamepadNavigation
    if nav then
      local st = self.FSM and self.FSM.CurrentStateType
      if st == self.StateType.UIOp or st == self.StateType.DragClue then
        local e = UE.EUINavigationInputKey
        if st == self.StateType.DragClue then
          local dir
          if UIInputEvent.NavInputKey == e.LThumbstick_Left or UIInputEvent.NavInputKey == e.DPad_Left then
            dir = "Left"
          elseif UIInputEvent.NavInputKey == e.LThumbstick_Right or UIInputEvent.NavInputKey == e.DPad_Right then
            dir = "Right"
          elseif UIInputEvent.NavInputKey == e.LThumbstick_Top or UIInputEvent.NavInputKey == e.DPad_Top then
            dir = "Up"
          elseif UIInputEvent.NavInputKey == e.LThumbstick_Bottom or UIInputEvent.NavInputKey == e.DPad_Bottom then
            dir = "Down"
          end
          if dir then
            return self:_DispatchDragClueNavDirection(dir, nav)
          end
        end
        if UIInputEvent.NavInputKey == e.LThumbstick_Left or UIInputEvent.NavInputKey == e.DPad_Left then
          nav:OnNavigationInput("Left")
          return true
        elseif UIInputEvent.NavInputKey == e.LThumbstick_Right or UIInputEvent.NavInputKey == e.DPad_Right then
          nav:OnNavigationInput("Right")
          return true
        elseif UIInputEvent.NavInputKey == e.LThumbstick_Top or UIInputEvent.NavInputKey == e.DPad_Top then
          nav:OnNavigationInput("Up")
          return true
        elseif UIInputEvent.NavInputKey == e.LThumbstick_Bottom or UIInputEvent.NavInputKey == e.DPad_Bottom then
          nav:OnNavigationInput("Down")
          return true
        end
      end
    end
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move then
    local st = self.FSM and self.FSM.CurrentStateType
    if st == self.StateType.DragClue then
      local dynamic = self.BoardController
      local nav = dynamic and dynamic.GamepadNavigation
      local axis = UIInputEvent.AxisValue
      if nav and axis then
        local ax = tonumber(axis.X) or 0
        local ay = tonumber(axis.Y) or 0
        local dir
        if math.abs(ax) >= JOYSTICK_DIR_THRESHOLD and math.abs(ax) >= math.abs(ay) then
          dir = ax > 0 and "Right" or "Left"
        elseif math.abs(ay) >= JOYSTICK_DIR_THRESHOLD then
          dir = ay > 0 and "Down" or "Up"
        end
        if dir then
          return self:_DispatchDragClueNavDirection(dir, nav)
        end
      end
    end
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_Menu then
    local st = self.FSM and self.FSM.CurrentStateType
    if st == self.StateType.UIOp then
      local caseID = self:GetCurrentCaseID()
      if caseID and 0 ~= caseID then
        local caseSys = self.CaseModule and self.CaseModule:GetSubModuleSystem("Case")
        if caseSys then
          local e = _SP.DataManager.DataEnumTypeConfig.CaseType
          local caseType = caseSys:GetCaseType(caseID)
          if caseType == e.Region then
            self:OpenRewardPopup()
            return true
          elseif caseSys:IsCaseMultiEnding(caseID) then
            local caseObj = self.CaseModule and self.CaseModule:GetCaseData(caseID)
            if caseObj and lt_CSM_CBN_CaseEndingUI.HasPublishedRealEnding(caseObj, caseID) then
              self:BindEvent_Btn_Review_Btn_ClickArea_OnClicked()
              return true
            end
          end
        end
      end
    end
  end
  return false
end

function c_UMG_ClueBoardNew_Panel:_DispatchDragClueNavDirection(dir, nav)
  local clueBase = self.ViewModel and self.ViewModel:GetWidgetLuaObject("UMG_ClueBoardNew_ClueBase")
  if not clueBase then
    return false
  end
  if nav:GetGamepadFocusOnHandList() then
    if "Left" == dir then
      return clueBase:TryFocusBoardNodeFromHandList() == true
    end
    return false
  end
  if "Right" == dir then
    return true == clueBase:TryFocusHandListFromBoard()
  end
  nav:OnNavigationInput(dir)
  return true
end

function c_UMG_ClueBoardNew_Panel:_RefreshGamepadInputPrompts()
  self:_RefreshGamepadInputPromptsVisibility()
  self:_RefreshGamepadInputPromptsText()
end

function c_UMG_ClueBoardNew_Panel:_RefreshGamepadInputPromptsVisibility()
  local isGamepad = 2 == _SP.GameSettingSystem:GetCurrentInputDevice()
  local isDragClue = self.FSM and self.FSM.CurrentStateType == self.StateType.DragClue
  local isSidebarEnding = self.FSM and self.FSM.CurrentStateType == self.StateType.Sidebar
  local vis, switcherIndex
  if isDragClue or isSidebarEnding then
    vis = UE.ESlateVisibility.Collapsed
  else
    vis = isGamepad and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  end
  if isGamepad and not isSidebarEnding then
    switcherIndex = 1
  else
    switcherIndex = 0
  end
  self:SetWidgetLuaBindingValue("CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_Visibility", vis)
  self:SetWidgetLuaBindingValue("Btn_ClueBase_UMG_InputPrompt_Visibility", vis)
  self:SetWidgetLuaBindingValue("Btn_DeductionBack_UMG_InputPrompt_Visibility", vis)
  self:SetWidgetLuaBindingValue("Btn_Locate_InputPrompt_Visibility", vis)
  self:SetWidgetLuaBindingValue("ZoomBar_Btn_ZoomOut_Switcher_Platform_Left_ActiveWidgetIndex", switcherIndex)
  self:SetWidgetLuaBindingValue("ZoomBar_Btn_ZoomIn_Switcher_Platform_Left_ActiveWidgetIndex", switcherIndex)
  self:SetWidgetLuaBindingValue("UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_Visibility", vis)
  self:SetWidgetLuaBindingValue("UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Visibility", vis)
  self:SetWidgetLuaBindingValue("Btn_Review_UMG_InputPrompt_Visibility", vis)
end

function c_UMG_ClueBoardNew_Panel:_RefreshGamepadInputPromptsText()
  local isGamepad = 2 == _SP.GameSettingSystem:GetCurrentInputDevice()
  if isGamepad then
    self:SetWidgetLuaBindingValue("ZoomBar_Btn_ZoomOut_Switcher_Platform_Left_ActiveWidgetIndex", 1)
    self:SetWidgetLuaBindingValue("ZoomBar_Btn_ZoomIn_Switcher_Platform_Left_ActiveWidgetIndex", 1)
    self:SetWidgetLuaBindingLocalizedText("ZoomBar_Btn_ZoomOut_UMG_InputPrompt_WBPText", 1000001007)
    self:SetWidgetLuaBindingLocalizedText("ZoomBar_Btn_ZoomIn_UMG_InputPrompt_WBPText", 1000001008)
    self:SetWidgetLuaBindingLocalizedText("CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_WBPText", 1000001009)
    self:SetWidgetLuaBindingLocalizedText("UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_WBPText", 1755100054)
    self:SetWidgetLuaBindingLocalizedText("Btn_Review_UMG_InputPrompt_WBPText", 1000001010)
    self:SetWidgetLuaBindingLocalizedText("Btn_DeductionBack_UMG_InputPrompt_WBPText", 1000001003)
    self:SetWidgetLuaBindingLocalizedText("Btn_ClueBase_UMG_InputPrompt_WBPText", 1000001004)
    self:SetWidgetLuaBindingLocalizedText("Btn_Locate_InputPrompt_WBPText", 1000001006)
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_WBPText", 1000001026)
  else
    self:SetWidgetLuaBindingValue("ZoomBar_Btn_ZoomOut_Switcher_Platform_Left_ActiveWidgetIndex", 0)
    self:SetWidgetLuaBindingValue("ZoomBar_Btn_ZoomIn_Switcher_Platform_Left_ActiveWidgetIndex", 0)
  end
end

function c_UMG_ClueBoardNew_Panel:OnEnterGamepadOperation()
  self:_RefreshGamepadInputPrompts()
end

function c_UMG_ClueBoardNew_Panel:OnRemoveGamepadOperation()
  self:_RefreshGamepadInputPrompts()
end

function c_UMG_ClueBoardNew_Panel:OnTurnToUIopState()
  _SP.Logger.LogFormat("[CBN_DragClose] OnTurnToUIopState \230\148\182\229\136\176\229\185\191\230\146\173 FSM=%s", tostring(self.FSM and self.FSM.CurrentStateType))
  if self.FSM then
    self.FSM:ChangeState(self.StateType.UIOp)
  end
end

function c_UMG_ClueBoardNew_Panel:EnterDragClueStateIfNeeded()
  if self.FSM.CurrentStateType == self.StateType.DragClue then
    return
  end
  self.FSM:ChangeState(self.StateType.DragClue)
end

function c_UMG_ClueBoardNew_Panel:OnAddBtnSelected(AddBtnID)
  local bc = self.BoardController
  local isDragClue = self.FSM.CurrentStateType == self.StateType.DragClue
  local oldID = self._ActiveDragAddBtnID
  _SP.Logger.LogFormat("[CBN_AddBtn_Diff] OnAddBtnSelected \229\138\168\231\148\187\230\146\173\230\148\190AddBtnID=%d, isDragClue=%s, old=%s", AddBtnID, tostring(isDragClue), tostring(oldID))
  if not isDragClue then
    self._ActiveDragAddBtnID = AddBtnID
    self:EnterDragClueStateIfNeeded()
    if bc then
      bc:PlayAddBtnAnimOut(AddBtnID)
    end
  elseif oldID ~= AddBtnID then
    self._ActiveDragAddBtnID = AddBtnID
    if bc then
      if oldID then
        bc:PlayAddBtnNormalOutReverse(oldID)
      end
      bc:PlayAddBtnNormalOut(AddBtnID)
    end
  end
end

function c_UMG_ClueBoardNew_Panel:OnEnterDramaState(PerformID)
  self.CurrentPerformID = PerformID
  if self.BoardController and self.BoardController.RefreshClueBoardPlayTagVisibility then
    self.BoardController:RefreshClueBoardPlayTagVisibility()
  end
  if self.BoardController and self.BoardController.RefreshClueBoardCompleteState then
    self.BoardController:RefreshClueBoardCompleteState()
  end
  self._PreDramaStateType = self.FSM.CurrentStateType
  self.ViewModel:CloseWidget("UMG_ClueBoardNew_SwitchCase")
  self.FSM:ChangeState(self.StateType.Drama, PerformID)
end

function c_UMG_ClueBoardNew_Panel:OnExitDramaState()
  self:_ReportCaseVideoPlayed()
  self:RefreshNewPerformIndicators()
  if self.FSM then
    self.FSM:SetLocked(false)
    local targetState = self._PreDramaStateType or self.StateType.UIOp
    self._PreDramaStateType = nil
    if self.FSM.CurrentStateType ~= targetState then
      self.FSM:ChangeState(targetState)
    end
  end
end

function c_UMG_ClueBoardNew_Panel:_ReportCaseVideoPlayed(PerformID)
  local caseID = self:GetCurrentCaseID()
  if not caseID or caseID <= 0 then
    return
  end
  local playID = PerformID or self.CurrentPerformID
  if not playID or playID <= 0 then
    return
  end
  local caseSys = self.CaseModule and self.CaseModule:GetSubModuleSystem("Case")
  if not caseSys or not caseSys.ReqCaseMarkVideoPlayed then
    return
  end
  local caseData = self.CaseModule:GetCaseData(caseID)
  if caseData and caseData.MarkCaseVideoPlayed then
    caseData:MarkCaseVideoPlayed(playID)
  end
  caseSys:ReqCaseMarkVideoPlayed(caseID, playID)
end

function c_UMG_ClueBoardNew_Panel:OnCluePutOnBoard(CaseID, ClueID)
  local caseSys = self.CaseModule:GetSubModuleSystem("Case")
  if CaseID == self:GetCurrentCaseID() then
    self:RefreshDeductionBackBtn(CaseID)
    self:RefreshDeduceBtnVisibility()
    local e = _SP.DataManager.DataEnumTypeConfig.CaseType
    if caseSys and caseSys:GetCaseType(CaseID) == e.Region then
      self:RefreshRegionProgressUI(CaseID)
    end
  end
  local ClueCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CaseClueUITable, ClueID)
  if not ClueCfg or not ClueCfg.ScenarioID then
    return
  end
  local CaseObj = caseSys and caseSys:GetCaseData(CaseID)
  local ClueObj = CaseObj and CaseObj.Clues[ClueID]
  local onBoardState = caseSys and caseSys.SubModuleConfig and caseSys.SubModuleConfig.ClueState.OnBoard
  if not ClueObj or ClueObj.ClueState ~= onBoardState then
    return
  end
  local PlayerParams = self.ScenarioSys:GetPlayerParams()
  PlayerParams.ScenarioInstanceIDs = {
    ClueCfg.ScenarioID
  }
  PlayerParams.PlayReason = "ClueBoardNew_Panel:OnCluePutOnBoard"
  _SP.Logger.LogFormat("[CBN_ClueBoardNew][Plot] RequestPlay ScenarioInstanceID=%s reason=%s (CluePutOnBoard CaseID=%s ClueID=%s)", tostring(ClueCfg.ScenarioID), tostring(PlayerParams.PlayReason), tostring(CaseID), tostring(ClueID))
  self:_EnqueueScenarioForPlayList(ClueCfg.ScenarioID, PlayerParams.PlayReason)
  self._ClueScenarioPendingSID = ClueCfg.ScenarioID
end

function c_UMG_ClueBoardNew_Panel:OnCaseUnlock(CaseID)
  self:RefreshSwitchCaseBtnVisibility()
end

function c_UMG_ClueBoardNew_Panel:OnCaseUIUpdate(DeltaTime)
  self.FSM:UpdateFSM(DeltaTime)
end

function c_UMG_ClueBoardNew_Panel:OnCaseDataUpdate(CaseID)
  if CaseID == self:GetCurrentCaseID() then
    self:RefreshDeductionEndingAndReviewUI(CaseID)
    self:RefreshDeductionBackBtn(CaseID)
    self:RefreshDeduceBtnVisibility()
    if self.BoardController and self.BoardController.RefreshClueBoardCompleteState then
      self.BoardController:RefreshClueBoardCompleteState()
    end
  end
end

function c_UMG_ClueBoardNew_Panel:OnUIStageAdvance(CaseID, StageID)
  if self:GetCurrentCaseID() ~= CaseID then
    return
  end
  local CaseObj = self.CaseModule:GetCaseData(CaseID)
  if not CaseObj then
    _SP.Logger.LogWarn("[CBN_ClueBoardNew_Panel] OnUIStageAdvance - \230\156\170\230\137\190\229\136\176\230\161\136\228\187\182\230\149\176\230\141\174 CaseID=%d", CaseID)
    return
  end
  CaseObj:LogClueBoardStageDebug("StageAdvance", string.format("DelegateStageID=%d", StageID))
  if self._bDeduceStageAdvanceBypass then
    self._DeduceBypassStartClock = os.clock()
  end
  local CaseStageTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseStageTable)
  local StageConfig = CaseStageTable and CaseStageTable[StageID]
  if not StageConfig then
    local PCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CaseStageTable, StageID)
    if PCfg and PCfg.CaseID == CaseID then
      self._PendingParallelScenarioServerStage = StageID
    end
    if not StageConfig then
      self:_TryShowStageClearReminder(CaseID, StageID)
      _SP.Logger.LogWarn("[CBN_ClueBoardNew_Panel] OnUIStageAdvance - \230\156\170\230\137\190\229\136\176\233\152\182\230\174\181\233\133\141\231\189\174 StageID=%d", StageID)
      return
    end
  end
  local StagePerformID = StageConfig.StagePerformID
  local StageScenarioID = StageConfig.ScenarioID
  if not StagePerformID and not StageScenarioID and StageConfig.ServerStageID and StageConfig.ServerStageID > 0 then
    self._PendingParallelScenarioServerStage = StageConfig.ServerStageID
  end
  self.PendingStagePerformID = StagePerformID or nil
  local stepList = {}
  stepList = self.BoardController and self.BoardController:GetPendingUIAnimStepList() or stepList
  self:_TryShowStageClearReminder(CaseID, StageConfig.ServerStageID or 0, true)
  if StageScenarioID and StageScenarioID > 0 then
    local serverStageID = StageConfig.ServerStageID or StageConfig.ID or 0
    self._StageScenarioGateList = self._StageScenarioGateList or {}
    local bExists = false
    for _, gate in ipairs(self._StageScenarioGateList) do
      if gate and gate.stageID == StageID then
        bExists = true
        break
      end
    end
    if not bExists then
      table.insert(self._StageScenarioGateList, {
        sid = StageScenarioID,
        stageID = StageID,
        serverStageID = serverStageID
      })
    end
    _SP.Logger.LogFormat("[CBN_ScenarioGate] OnUIStageAdvance \230\154\130\229\173\152\233\152\182\230\174\181\229\137\167\230\131\133 CaseID=%d StageID=%d scenario=%s serverStage=%s gateN=%d FSM=%s", CaseID, StageID, tostring(StageScenarioID), tostring(serverStageID), #self._StageScenarioGateList, tostring(self.FSM and self.FSM.CurrentStateType))
  end
  self:_EnterStageAdvanceUIAnim(CaseID, StageID, stepList)
end

function c_UMG_ClueBoardNew_Panel:_EnterStageAdvanceUIAnim(CaseID, StageID, stepList)
  _SP.Logger.LogFormat("[CBN_DragClose] _EnterStageAdvanceUIAnim CaseID=%d StageID=%d FSM=%s", CaseID, StageID, tostring(self.FSM and self.FSM.CurrentStateType))
  if self.FSM and self.FSM.CurrentStateType == self.StateType.DragClue then
    local clueBase = self.ViewModel:GetWidgetLuaObject("UMG_ClueBoardNew_ClueBase")
    _SP.Logger.LogFormat("[CBN_DragClose] _EnterStageAdvanceUIAnim \229\145\189\228\184\173DragClue \232\176\131 CloseSelf(false) clueBase=%s", tostring(nil ~= clueBase))
    if clueBase and clueBase.CloseSelf then
      clueBase:CloseSelf(false)
    end
  end
  if self.FSM and self.FSM.CurrentStateType == self.StateType.UIAnim then
    _SP.Logger.LogFormat("[CBN_ScenarioGate] _EnterStageAdvanceUIAnim \229\183\178\229\156\168UIAnim \229\185\130\231\173\137\232\183\179\232\191\135 ChangeState CaseID=%d StageID=%d", CaseID, StageID)
  else
    self.FSM:ChangeState(self.StateType.UIAnim, stepList)
  end
  self:RefreshDeductionEndingAndReviewUI(CaseID)
  self:RefreshDeductionBackBtn(CaseID)
end

function c_UMG_ClueBoardNew_Panel:OnCaseReminderBroadcast(CaseID, ServerStageID)
  if nil == ServerStageID or ServerStageID <= 0 then
    return
  end
  if self:GetCurrentCaseID() ~= CaseID then
    return
  end
  local sm = self.ParentSubModule
  if sm:IsCaseStageReminderShown(CaseID, ServerStageID) then
    return
  end
  sm:SetPendingCaseStageReminder(CaseID, ServerStageID)
  _SP.Logger.LogFormat("[CBN_REMINDER] OnCaseReminderBroadcast CaseID=%d serverStage=%d pending", CaseID, ServerStageID)
  self:_TryShowStageClearReminderForServerStage(CaseID, ServerStageID)
end

function c_UMG_ClueBoardNew_Panel:_TryShowStageClearReminder(CaseID, ServerStageID, bDeferToAnimEnd)
  if not ServerStageID or ServerStageID <= 0 then
    return
  end
  local sm = self.ParentSubModule
  if not sm:PeekPendingCaseStageReminder(CaseID, ServerStageID) then
    return
  end
  if sm:IsCaseStageReminderShown(CaseID, ServerStageID) then
    return
  end
  sm:TryConsumePendingCaseStageReminder(CaseID, ServerStageID)
  sm:MarkCaseStageReminderShown(CaseID, ServerStageID)
  if bDeferToAnimEnd then
    local PendingList = self._StageClearPendingDisplayList
    if not PendingList then
      PendingList = {}
      self._StageClearPendingDisplayList = PendingList
    end
    PendingList[#PendingList + 1] = {CaseID, ServerStageID}
    _SP.Logger.LogFormat("[CBN_REMINDER] Defer show Panel_StagrClear until UIAnim end CaseID=%d serverStage=%d", CaseID, ServerStageID)
    return
  end
  self:_ShowStageClearReminder(CaseID, ServerStageID)
end

function c_UMG_ClueBoardNew_Panel:_TryShowStageClearReminderForServerStage(CaseID, ServerStageID)
  if not ServerStageID or ServerStageID <= 0 then
    return
  end
  local sm = self.ParentSubModule
  if not sm:PeekPendingCaseStageReminder(CaseID, ServerStageID) then
    return
  end
  if sm:IsCaseStageReminderShown(CaseID, ServerStageID) then
    return
  end
  local CaseObj = self.CaseModule and self.CaseModule:GetCaseData(CaseID)
  if not CaseObj then
    return
  end
  if not CaseObj:IsStageFinished(ServerStageID) then
    return
  end
  sm:TryConsumePendingCaseStageReminder(CaseID, ServerStageID)
  sm:MarkCaseStageReminderShown(CaseID, ServerStageID)
  local PendingList = self._StageClearPendingDisplayList
  if not PendingList then
    PendingList = {}
    self._StageClearPendingDisplayList = PendingList
  end
  PendingList[#PendingList + 1] = {CaseID, ServerStageID}
  _SP.Logger.LogFormat("[CBN_REMINDER] Reminder\230\153\154\229\136\176\232\161\165\231\153\187\232\174\176 Defer show Panel_StagrClear CaseID=%d serverStage=%d", CaseID, ServerStageID)
  local bAnimStillPending = self.FSM and self.FSM.CurrentStateType == self.StateType.UIAnim or self.BoardController and (self.BoardController:GetStageAdvanceUIAnimPending() or self.BoardController:GetDeferFlushStageAdvanceUntilLineAnims())
  if not bAnimStillPending and self._StageClearPendingDisplayTick == nil then
    self._StageClearPendingDisplayTick = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self._OnStageClearFlushTick)
  end
end

function c_UMG_ClueBoardNew_Panel:_ShowStageClearReminder(CaseID, ServerStageID)
  local vis = UE.ESlateVisibility.SelfHitTestInvisible
  self:SetWidgetLuaBindingValue("Panel_StagrClear_Visibility", vis)
  self:SetWidgetLuaBindingValue("Panel_StageClearBg_Visibility", vis)
  self:PlayAnimation("Anim_StagrClear_In")
  self._bStageClearShown = true
  _SP.Logger.LogFormat("[CBN_REMINDER] Show Panel_StagrClear CaseID=%d serverStage=%d", CaseID, ServerStageID)
end

function c_UMG_ClueBoardNew_Panel:_HideStageClearReminder()
  local collapsed = UE.ESlateVisibility.Collapsed
  if not self._bStageClearShown then
    self:SetWidgetLuaBindingValue("Panel_StagrClear_Visibility", collapsed)
    self:SetWidgetLuaBindingValue("Panel_StageClearBg_Visibility", collapsed)
    return
  end
  self._bStageClearShown = false
  self:PlayAnimation("Anim_StagrClear_Out", 0, 1, 0, 1, false, "_OnStageClearOutAnimEnd", true)
end

function c_UMG_ClueBoardNew_Panel:_OnStageClearOutAnimEnd()
  local collapsed = UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("Panel_StagrClear_Visibility", collapsed)
  self:SetWidgetLuaBindingValue("Panel_StageClearBg_Visibility", collapsed)
end

function c_UMG_ClueBoardNew_Panel:_OnUIAnimExitFlushReminder()
  self:ClearDeduceStageAdvanceBypass("UIAnimExit")
  if not self._StageClearPendingDisplayList or 0 == #self._StageClearPendingDisplayList then
    return
  end
  if self._StageClearPendingDisplayTick then
    return
  end
  self._StageClearPendingDisplayTick = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self._OnStageClearFlushTick)
end

function c_UMG_ClueBoardNew_Panel:_OnStageClearFlushTick(DeltaTime)
  if self._StageClearPendingDisplayTick then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._StageClearPendingDisplayTick)
    self._StageClearPendingDisplayTick = nil
  end
  local PendingList = self._StageClearPendingDisplayList
  if not PendingList or 0 == #PendingList then
    return
  end
  if self.FSM and self.FSM.CurrentStateType == self.StateType.UIAnim then
    self._StageClearPendingDisplayTick = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self._OnStageClearFlushTick)
    return
  end
  local BoardController = self.BoardController
  if BoardController and (BoardController:GetStageAdvanceUIAnimPending() or BoardController:GetDeferFlushStageAdvanceUntilLineAnims()) then
    self._StageClearPendingDisplayTick = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self._OnStageClearFlushTick)
    return
  end
  if BoardController and BoardController.GetAutoPutScheduler then
    local sched = BoardController:GetAutoPutScheduler()
    if sched and sched.HasRemainingAutoPut and sched:HasRemainingAutoPut() then
      self._StageClearPendingDisplayTick = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self._OnStageClearFlushTick)
      return
    end
  end
  self._StageClearPendingDisplayList = nil
  for _, Pending in ipairs(PendingList) do
    self:_ShowStageClearReminder(Pending[1], Pending[2])
  end
end

function c_UMG_ClueBoardNew_Panel:_DiscardPendingStageClearDisplay()
  self._StageClearPendingDisplayList = nil
  if self._StageClearPendingDisplayTick then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._StageClearPendingDisplayTick)
    self._StageClearPendingDisplayTick = nil
  end
end

function c_UMG_ClueBoardNew_Panel:OpenSidebar(ID, Type)
  self.LastSidebarType = Type
  self.LastSidebarID = ID
  local cfg = self.ParentSubModule.SubModuleConfig
  local dt = cfg.DetailsType
  if self.FSM and self.FSM.CurrentStateType == self.StateType.DragClue and Type == dt.Clue and nil ~= ID then
    local clueBase = self.ViewModel:GetWidgetLuaObject("UMG_ClueBoardNew_ClueBase")
    if clueBase and clueBase.OpenDragClueDetail then
      _SP.Logger.LogFormat("[CBN_DragClose] OpenSidebar \230\139\150\230\139\189\230\128\129\229\145\189\228\184\173 -> \232\189\172\229\143\145 OpenDragClueDetail ClueID=%d", ID)
      clueBase:OpenDragClueDetail(ID)
      return
    end
  end
  local slot = self.WidgetBP.Slot_DetailRight
  slot:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  local detailSys = self:GetSubModuleSystem("DetailPanel")
  local ctx = detailSys.eMountContext.FormalShell
  if Type == dt.Clue and nil ~= ID then
    detailSys:OpenClueDetail(ID, slot, ctx)
  elseif Type == dt.Conclusion and nil ~= ID then
    detailSys:OpenConclusionDetail(ID, slot, ctx)
  elseif Type == dt.Ending and nil ~= ID then
    detailSys:OpenEndingDetail(ID, slot, ctx)
  elseif Type == dt.Story then
    detailSys:OpenStoryDetail(ID, slot, ctx)
    local detailCtrl = detailSys._CachedCtrl
    if detailCtrl and detailCtrl.WidgetBP and detailCtrl.ControllerID then
      _SP.UIManager:NotifyAddChildToPanel(slot, self.WidgetBP, self.ControllerID, detailCtrl.WidgetBP, detailCtrl.ControllerID)
      _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] OpenSidebar Story -> SwitchFocus to detailCtrl")
      _SP.UIManager:SwitchFocus(detailCtrl.WidgetBP)
    end
    local caseID = self:GetCurrentCaseID()
    self:_ReportLatestStagePerform(caseID)
  end
  if self.BoardController and self.BoardController.SetNodeSelectedByDetail then
    self.BoardController:SetNodeSelectedByDetail(ID, Type)
  end
  if self.FSM and self.FSM.CurrentStateType == self.StateType.UIOp and 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    self.FSM:ChangeState(self.StateType.Sidebar)
  end
end

function c_UMG_ClueBoardNew_Panel:ClearSidebarWidget()
end

function c_UMG_ClueBoardNew_Panel:GetCurrentAddBtnClueStatus(AddBtnID)
  local dragSys = self.ParentSubModule:GetSubModuleSystem("ClueDrag")
  if not dragSys or not dragSys.GetAddBtnClueStatusByAddBtnID then
    return 0, 0
  end
  return dragSys:GetAddBtnClueStatusByAddBtnID(AddBtnID)
end

function c_UMG_ClueBoardNew_Panel:OpenClueDragMain()
  local dragSys = self.ParentSubModule:GetSubModuleSystem("ClueDrag")
  if dragSys.bClueBaseVisible then
    self.bClueDragMainIsShow = true
    self:RefreshDeductionBackBtn(self:GetCurrentCaseID())
    return
  end
  self.bClueDragMainIsShow = true
  self.ParentSubModule:OpenClueBoardAttachment()
  self:RefreshDeductionBackBtn(self:GetCurrentCaseID())
end

function c_UMG_ClueBoardNew_Panel:CloseClueDragMain()
  self.bClueDragMainIsShow = false
  self.ParentSubModule:GetSubModuleSystem("ClueDrag"):CloseClueDragUI(nil)
  self:RefreshDeductionBackBtn(self:GetCurrentCaseID())
end

function c_UMG_ClueBoardNew_Panel:CheckFirstOpenCase(CaseID)
  if not CaseID or CaseID <= 0 then
    return
  end
  if self.FSM and self.FSM.CurrentStateType == self.StateType.FirstOpen then
    return
  end
  if not self.ParentSubModule:IsFirstOpenCaseBoard(CaseID) then
    return
  end
  local cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CaseUITable, CaseID)
  if not cfg or (not cfg.ScenarioID or cfg.ScenarioID <= 0) and (not cfg.InitialPerformID or cfg.InitialPerformID <= 0) then
    self.ParentSubModule:MarkCaseBoardOpened(CaseID)
    return
  end
  self.FSM:ChangeState(self.StateType.FirstOpen, CaseID, cfg.ScenarioID, cfg.InitialPerformID)
end

function c_UMG_ClueBoardNew_Panel:OnShow()
  _SP.SPUtil.ShowMouseCursor(true, self.WidgetName)
  self:PlayAnimation("Bg_Anim_In")
  self.ParentSubModule:ClearPendingCaseStageReminder(self:GetCurrentCaseID())
  self:_DiscardPendingStageClearDisplay()
  self:_HideStageClearReminder()
  local cfg = self.ParentSubModule.SubModuleConfig
  self.StateType = cfg.StateType
  self.GamepadZoomState = cfg.GamepadZoomState.None
  self:InitFSM()
  self.IsStartState = true
  self:_RegisterPanelDelegates()
  self:BindingRedDot()
  local dragSys = self.ParentSubModule:GetSubModuleSystem("ClueDrag")
  if dragSys then
    if dragSys:GetCurrentCaseID() ~= self:GetCurrentCaseID() then
      dragSys:SetCurrentCaseID(self:GetCurrentCaseID())
    end
    dragSys:RefreshSystemAddBtnData(self:GetCurrentCaseID())
    dragSys:SetDefaultNodeSelection()
  end
  self:_MountCaseBoardEmptyToPanelClueBoard()
  local detailSys = self:GetSubModuleSystem("DetailPanel")
  local slot = self.WidgetBP.Slot_DetailRight
  slot:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  detailSys:HideForReopen()
  self:SetWidgetLuaBindingLocalizedText("Text_Title_Text", 1755100067)
  self:SetWidgetLuaBindingLocalizedText("Text_Tips_Text", 1755100068)
  self.LastSidebarType = cfg.DetailsType.Story
  self.LastSidebarID = nil
  self:RefreshDeductionBackBtn(self:GetCurrentCaseID())
  self:_BindBtnLocateClickEvent()
  self:_RefreshBtnLocateBadge()
  local caseSys = self.CaseModule:GetSubModuleSystem("Case")
  if caseSys then
    self._ClaimRewardRefreshHandle = caseSys.ParentSubModule.Delegate_ClaimReward:Register(self, self.RefreshRewardBtnUI)
  end
  self.bCaseTitleExpanded = false
  self:SetCaseTitleExpanded(true)
  self:AddOperation()
  self:ShowStaticText()
  self.ParentSubModule:OnCaseUIOpen(self:GetCurrentCaseID())
end

function c_UMG_ClueBoardNew_Panel:_UnbindRedDot()
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if RedDotUIModule then
    if self.RedDotBtnClueBindingHandle then
      RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotBtnClueBindingHandle)
    end
    if self.RedDotBtnRewardBindingHandle then
      RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotBtnRewardBindingHandle)
    end
    self.RedDotBtnClueBindingHandle = nil
    self.RedDotBtnRewardBindingHandle = nil
  end
end

function c_UMG_ClueBoardNew_Panel:OnHidden()
  _SP.SPUtil.ShowMouseCursor(false, self.WidgetName)
  self:_AbortRollBackPerform()
  self._PendingDeduceTakeoverAddBtnID = nil
  self.ParentSubModule:ClearPendingCaseStageReminder(self:GetCurrentCaseID())
  self:_DiscardPendingStageClearDisplay()
  self:_HideStageClearReminder()
  if self._bTraceBackPending then
    self._bTraceBackPending = false
    self._TraceBackPendingCaseID = nil
  end
  self._bTraceBackBoardRebuilt = nil
  self:_UnbindMoviePlayDelegates()
  if self.WidgetBP and self.WidgetBP.MoviePlayerPanel and self.WidgetBP.MoviePlayerPanel.Close then
    self.WidgetBP.MoviePlayerPanel:Close()
  end
  self.FSM:UnInitialize()
  self.FSM = nil
  self:CloseSidebar()
  self:_UnbindRedDot()
  self:_UnregisterPanelDelegates()
  _SP.UIManager:EnableInput("CaseUIAnimState")
  if self._ClaimRewardRefreshHandle then
    local caseSys = self.CaseModule:GetSubModuleSystem("Case")
    if caseSys then
      caseSys.ParentSubModule.Delegate_ClaimReward:UnRegister(self._ClaimRewardRefreshHandle)
    end
    self._ClaimRewardRefreshHandle = nil
  end
  self:_UnmountCaseBoardEmptyFromPanelClueBoard()
  local detailSys = self:GetSubModuleSystem("DetailPanel")
  detailSys:Hide()
  self:RemoveOperation()
end

function c_UMG_ClueBoardNew_Panel:OnRequestExitClueBoard()
  if self.FSM and self.FSM.CurrentStateType == self.StateType.TruthReview then
    self.FSM:ChangeState(self.StateType.UIOp)
    return
  end
  self.ParentSubModule:TryExitClueBoardSystem()
end

function c_UMG_ClueBoardNew_Panel:BindEvent_Btn_CloseArea_OnClicked()
  self:OnRequestExitClueBoard()
end

function c_UMG_ClueBoardNew_Panel:BindEvent_CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_Btn_ClickArea_OnClicked()
  self:SetCaseTitleExpanded(not self.bCaseTitleExpanded)
end

function c_UMG_ClueBoardNew_Panel:SetCaseTitleExpanded(bExpanded)
  if self.bCaseTitleExpanded == bExpanded then
    return
  end
  local caseTitle = self.WidgetBP and self.WidgetBP.CaseTitle
  if not caseTitle then
    return
  end
  local caseTitleBtn = caseTitle.UMG_ClueBoardNew_CaseTitleBtn
  if bExpanded then
    caseTitle:PlayAnimation(caseTitle.OpenUp)
    if caseTitleBtn then
      caseTitleBtn:PlayAnimationReverse(caseTitleBtn.Storage)
    end
  else
    caseTitle:PlayAnimation(caseTitle.Storage)
    if caseTitleBtn then
      caseTitleBtn:PlayAnimation(caseTitleBtn.Storage)
    end
  end
  self.bCaseTitleExpanded = bExpanded
end

function c_UMG_ClueBoardNew_Panel:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self:OnRequestExitClueBoard()
end

function c_UMG_ClueBoardNew_Panel:BindEvent_Btn_ClueBase_Btn_ClickArea_OnClicked()
  if not self._ActiveDragAddBtnID then
    local dragSys = self.ParentSubModule:GetSubModuleSystem("ClueDrag")
    if dragSys then
      local addBtnId = dragSys:GetAddBtnIdForFocusBoard()
      local dataAddBtnId = dragSys:HasAnySelectedAddBtn() and dragSys.ActiveBranchByNodeId[dragSys:GetSelectedNodeId()] or nil
      _SP.Logger.LogFormat("[CBN_AddBtn_Diff] \231\130\185\229\135\187Btn_ClueBase, \229\138\168\231\148\187\230\186\144addBtnId=%s(CurrentAddBtnList[1]), \230\149\176\230\141\174\230\186\144addBtnId=%s, list\230\149\176=%d", tostring(addBtnId), tostring(dataAddBtnId), #(dragSys:GetCurrentAddBtnList() or {}))
      if addBtnId then
        dragSys:SetSelectedAddBtn(addBtnId)
        self:OnAddBtnSelected(addBtnId)
      end
    end
  end
  self:EnterDragClueStateIfNeeded()
end

function c_UMG_ClueBoardNew_Panel:OnSwitchCaseBtnClicked(DelegateID)
  if not self.FSM or self.FSM.CurrentStateType ~= self.StateType.UIOp then
    return
  end
  self.FSM:ChangeState(self.StateType.SwitchCase)
end

function c_UMG_ClueBoardNew_Panel:BindEvent_Btn_Review_Btn_ClickArea_OnClicked()
  if not self.FSM or self.FSM.CurrentStateType ~= self.StateType.UIOp then
    return
  end
  local caseSys = self.CaseModule:GetSubModuleSystem("Case")
  if not caseSys or not caseSys:IsCaseMultiEnding(self:GetCurrentCaseID()) then
    return
  end
  self.FSM:ChangeState(self.StateType.TruthReview)
end

function c_UMG_ClueBoardNew_Panel:BindEvent_UMG_ClueBoardNew_RewardBtn_Btn_ClickArea_OnClicked()
  self:OpenRewardPopup()
end

function c_UMG_ClueBoardNew_Panel:OpenRewardPopup()
  self.ViewModel:OpenWidget("UMG_ClueBoardNew_RewardPopup")
end

function c_UMG_ClueBoardNew_Panel:CloseSidebar()
  local detailSys = self:GetSubModuleSystem("DetailPanel")
  if not detailSys.bVisible then
    return false
  end
  local bFromSidebar = self.FSM and self.FSM.CurrentStateType == self.StateType.Sidebar
  detailSys:Hide()
  if bFromSidebar then
    _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] CloseSidebar \228\187\142Sidebar\229\133\179\233\151\173 -> \231\132\166\231\130\185\230\178\191\231\148\168 UIOpState:OnEnter \230\129\162\229\164\141\231\187\147\230\158\156\239\188\140\232\183\179\232\191\135\233\187\152\232\174\164\228\188\152\229\133\136\231\186\167")
  elseif self.FSM and self.FSM.CurrentStateType == self.StateType.UIOp and 2 == _SP.GameSettingSystem:GetCurrentInputDevice() and self.BoardController then
    _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] CloseSidebar UIOp -> SetGamepadFocusOnPriorityTarget")
    self.BoardController:SetGamepadFocusOnPriorityTarget()
  end
  return true
end

function c_UMG_ClueBoardNew_Panel:RefreshDeductionBackBtn(CaseID)
  CaseID = CaseID or self:GetCurrentCaseID()
  local caseSys = self.CaseModule and self.CaseModule:GetSubModuleSystem("Case")
  local caseObj = CaseID and 0 ~= CaseID and caseSys and caseSys:GetCaseData(CaseID) or nil
  if not caseObj or not caseSys:IsCaseMultiEnding(CaseID) then
    self:SetWidgetLuaBindingValue("Btn_DeductionBack_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  local st = caseObj:GetBackState()
  if self.bClueDragMainIsShow then
    self:SetWidgetLuaBindingValue("Btn_DeductionBack_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  if self._bRollBackPerformActive or self._bRollBackPending then
    self:SetWidgetLuaBindingValue("Btn_DeductionBack_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Btn_DeductionBack_Btn_ClickArea_bIsEnabled", false)
    return
  end
  local ml = _SP.MultiLanguageManager
  local btnId = st.AfterDone and Trans_CaseTask.Btn_TraceBack or Trans_CaseTask.Btn_Rollback
  self:SetWidgetLuaBindingValue("Btn_DeductionBack_Txt_Content_Text", ml:GetLanguageTransData(btnId))
  self:SetWidgetLuaBindingValue("Btn_DeductionBack_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Btn_DeductionBack_Btn_ClickArea_bIsEnabled", true)
  local backSwIdx = (not st.Reached or st.Locked) and BTN_BACK_ICON_NORMAL or BTN_BACK_ICON_LOCK
  self:SetWidgetLuaBindingValue("Btn_DeductionBack_Switcher_Icon_ActiveWidgetIndex", backSwIdx)
end

function c_UMG_ClueBoardNew_Panel:BindEvent_Btn_DeductionBack_Btn_ClickArea_OnClicked()
  if self._bRollBackPerformActive or self._bRollBackPending then
    return
  end
  local CaseID = self:GetCurrentCaseID()
  local caseSys = self.CaseModule and self.CaseModule:GetSubModuleSystem("Case")
  local caseObj = CaseID and 0 ~= CaseID and caseSys and caseSys:GetCaseData(CaseID) or nil
  if not caseObj then
    return
  end
  local st = caseObj:GetBackState()
  if not st.Reached or st.Locked then
    self:_ShowBackBtnLockedToast(st)
    return
  end
  local kEnm = _SP.MsgEnum.EnmCaseBackType
  if st.Kind == kEnm.ENM_CASE_BACK_TYPE_ROLLBACK then
    if not caseObj:HasAnyClueOnBoard() then
      return
    end
    self:_OpenCaseBackConfirmDialog(CaseID, false)
  elseif st.Kind == kEnm.ENM_CASE_BACK_TYPE_TRACEBACK then
    self:_OpenCaseBackConfirmDialog(CaseID, true)
  end
end

function c_UMG_ClueBoardNew_Panel:_ShowBackBtnNoActionToast()
  local popup = (not (self.CaseModule and self.CaseModule.GetOtherSubModule) or not self.CaseModule:GetOtherSubModule("Popup")) and self.ParentSubModule and self.ParentSubModule:GetOtherSubModule("Popup")
  if popup and popup.ShowToastWidgetByID then
    popup:ShowToastWidgetByID(1755100038)
  end
end

function c_UMG_ClueBoardNew_Panel:_ShowBackBtnLockedToast(st)
  if not st.Reached or not st.Kind then
    self:_ShowBackBtnNoActionToast()
    return
  end
  if not st.Locked then
    return
  end
  local langId = 1755100039
  local popup = (not (self.CaseModule and self.CaseModule.GetOtherSubModule) or not self.CaseModule:GetOtherSubModule("Popup")) and self.ParentSubModule and self.ParentSubModule:GetOtherSubModule("Popup")
  if popup and popup.ShowToastWidgetByID then
    popup:ShowToastWidgetByID(langId)
  end
end

function c_UMG_ClueBoardNew_Panel:_OpenCaseBackConfirmDialog(CaseID, bTraceBack)
  local ml = _SP.MultiLanguageManager
  local titleId = bTraceBack and Trans_CaseTask.Btn_TraceBack or Trans_CaseTask.Btn_Rollback
  local contentId = bTraceBack and Trans_CaseTask.Popup_TraceBack_Desc or Trans_CaseTask.Popup_Rollback_Desc
  local title = ml:GetLanguageTransData(titleId)
  local content = ml:GetLanguageTransData(contentId)
  local popupModule = (not (self.CaseModule and self.CaseModule.GetOtherSubModule) or not self.CaseModule:GetOtherSubModule("Popup")) and self.ParentSubModule and self.ParentSubModule:GetOtherSubModule("Popup")
  if not popupModule or not popupModule.OnOpenDialog then
    _SP.Logger.LogWarn("[CBN_ClueBoardNew_Panel] SM_Common_Popup not available, skip confirm dialog")
    self:_OnConfirmCaseBack(CaseID, bTraceBack)
    return
  end
  popupModule:OnOpenDialog({
    title = title,
    content = content,
    luaObject = self,
    dates = {CaseID = CaseID, bTraceBack = bTraceBack},
    confirmCallBack = function(luaObject, dates)
      luaObject:_OnConfirmCaseBack(dates.CaseID, dates.bTraceBack)
    end,
    cancelCallBack = function()
    end
  })
end

function c_UMG_ClueBoardNew_Panel:_OnConfirmCaseBack(CaseID, bTraceBack)
  if not bTraceBack then
    self._bRollBackPending = true
    self._RollBackPendingCaseID = CaseID
    self:RefreshDeductionBackBtn(CaseID)
  else
    self._bTraceBackPending = true
    self._TraceBackPendingCaseID = CaseID
  end
  local caseSys = self.CaseModule and self.CaseModule:GetSubModuleSystem("Case")
  if caseSys then
    caseSys:ReqCaseBackByKind(CaseID, bTraceBack)
  elseif not bTraceBack then
    self._bRollBackPending = false
    self._RollBackPendingCaseID = nil
  else
    self._bTraceBackPending = false
    self._TraceBackPendingCaseID = nil
  end
end

function c_UMG_ClueBoardNew_Panel:_PlayTraceBackIntro(CaseID)
  local trace = GetTraceBackConst()
  local performRow = trace.PerformID and _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CasePerform, trace.PerformID) or nil
  local mediaPath = performRow and performRow.Path or nil
  local pickedSid = #trace.ScenarioIDs > 0 and trace.ScenarioIDs[math.random(1, #trace.ScenarioIDs)] or nil
  local mp = mediaPath and "" ~= mediaPath and self.WidgetBP and self.WidgetBP.MoviePlayerPanel or nil
  self._bTraceBackBoardRebuilt = false
  if mp then
    self._bTraceBackVideoPlaying = true
    _SP.UIManager:DisableInput(TRACE_BACK_INPUT_LOCK_NAME)
    self:_SetContentTopVisible(false)
    self:_SetMoviePlayerPanelVisible(true)
    self:_BindMoviePlayDelegatesOnce(function()
      onTraceBackIntroFinished(self, pickedSid, CaseID)
    end, CaseID)
    self:_StartTraceBackPerformAudio(performRow)
    self:_FocusPageForCaseBackPerform()
    mp:OpenSourceByPath(_SP.PathUtil.GetMoviePath(mediaPath), true)
    mp:SetLooping(false)
  else
    onTraceBackIntroFinished(self, pickedSid, CaseID)
  end
end

function c_UMG_ClueBoardNew_Panel:_StartTraceBackPerformAudio(performRow)
  self:_StopTraceBackPerformAudio(false)
  local audioList = performRow and performRow.AudioIdList
  if not audioList then
    return
  end
  self.TraceBackPerformAudioPlayingIDs = {}
  for _, audioID in ipairs(audioList) do
    local id = tonumber(audioID)
    if id and id > 0 then
      self.TraceBackPerformAudioPlayingIDs[#self.TraceBackPerformAudioPlayingIDs + 1] = _SP.AudioUtil.PlayAudioAt2DSync(id, "ClueBoardNew_Panel__StartTraceBackPerformAudio")
    end
  end
end

function c_UMG_ClueBoardNew_Panel:_StopTraceBackPerformAudio(bPlayExitAudio)
  if self.TraceBackPerformAudioPlayingIDs then
    for _, playingID in ipairs(self.TraceBackPerformAudioPlayingIDs) do
      _SP.AudioUtil.StopPlayAudio(playingID, "ClueBoardNew_Panel_Stop")
    end
    self.TraceBackPerformAudioPlayingIDs = nil
  end
  if bPlayExitAudio then
    local cfg = self.ParentSubModule and self.ParentSubModule.SubModuleConfig
    local exitAudioID = cfg and cfg.State_Video_CaseVideoExit or 0
    if exitAudioID > 0 then
      _SP.AudioUtil.PlayAudioAt2DSync(exitAudioID, "ClueBoardNew_Panel__StopTraceBackPerformAudio")
    end
  end
end

function c_UMG_ClueBoardNew_Panel:_OnTraceBackMovieStartPlay(CaseID)
  local cfg = self.ParentSubModule and self.ParentSubModule.SubModuleConfig
  local audioID = cfg and cfg.State_Video_CaseVideo or 0
  if audioID > 0 then
    _SP.AudioUtil.PlayAudioAt2DSync(audioID, "ClueBoardNew_Panel__OnTraceBackMovieStartPlay")
  end
  if CaseID then
    self:_RebuildBoardForTraceBack(CaseID)
  end
end

function c_UMG_ClueBoardNew_Panel:_RebuildBoardForTraceBack(CaseID)
  if self._bTraceBackBoardRebuilt then
    return
  end
  if not self.BoardController or not self.BoardController.RebuildBoardAfterCaseBack then
    return
  end
  self.BoardController:RebuildBoardAfterCaseBack(CaseID, true)
  self:UpdateZoom()
  self._bTraceBackBoardRebuilt = true
  self:_FocusBoardUnderCaseBackCover()
end

function c_UMG_ClueBoardNew_Panel:_SetContentTopVisible(bShow)
  local v = bShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("Panel_Content_Visibility", v)
  self:SetWidgetLuaBindingValue("Panel_Top_Visibility", v)
end

function c_UMG_ClueBoardNew_Panel:_SetMoviePlayerPanelVisible(bShow)
  self:SetWidgetLuaBindingValue("MoviePlayerPanel_Visibility", bShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_ClueBoardNew_Panel:_BindMoviePlayDelegatesOnce(cb, CaseID)
  self._MoviePlayBindIDs = {
    load = nil,
    over = nil,
    error = nil,
    start = nil
  }
  self._MovieFireFnDone = false
  self._MovieFireCb = cb
  local mp = self.WidgetBP and self.WidgetBP.MoviePlayerPanel
  if not mp then
    self:_OnMovieFireFn("no_mp")
    return
  end
  if mp.OnMovieLoadFinish then
    self._MoviePlayBindIDs.load = _SP.DelegateEntry:RegisterMulticastCPPDelegate(mp.OnMovieLoadFinish, self, function(_)
      if mp.Play then
        mp:Play()
      end
    end)
  end
  if mp.OnMovieStartPlay then
    self._MoviePlayBindIDs.start = _SP.DelegateEntry:RegisterMulticastCPPDelegate(mp.OnMovieStartPlay, self, function(_)
      self:_OnTraceBackMovieStartPlay(CaseID)
    end)
  end
  if mp.OnMoviePlayOver then
    self._MoviePlayBindIDs.over = _SP.DelegateEntry:RegisterMulticastCPPDelegate(mp.OnMoviePlayOver, self, function(_)
      self:_OnMovieFireFn("over")
    end)
  end
  if mp.OnMoviePlaybackError then
    self._MoviePlayBindIDs.error = _SP.DelegateEntry:RegisterMulticastCPPDelegate(mp.OnMoviePlaybackError, self, function(_)
      self:_OnMovieFireFn("error")
    end)
  end
  self:_StartMovieTimeout()
end

function c_UMG_ClueBoardNew_Panel:_OnMovieFireFn(reason)
  if self._MovieFireFnDone then
    return
  end
  self._MovieFireFnDone = true
  _SP.Logger.LogFormat("[CBN_ClueBoardNew_Panel] TraceBack video end: %s", tostring(reason))
  if self._MovieFireCb then
    self._MovieFireCb()
  end
end

function c_UMG_ClueBoardNew_Panel:_StartMovieTimeout()
  self._MovieTimeoutElapsed = 0
  self._MovieTimeoutTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self._OnMovieTimeoutTick)
end

function c_UMG_ClueBoardNew_Panel:_OnMovieTimeoutTick(DeltaTime)
  self._MovieTimeoutElapsed = (self._MovieTimeoutElapsed or 0) + (DeltaTime or 0)
  if self._MovieTimeoutElapsed >= TRACE_BACK_VIDEO_TIMEOUT then
    self:_StopMovieTimeout()
    self:_OnMovieFireFn("timeout")
  end
end

function c_UMG_ClueBoardNew_Panel:_StopMovieTimeout()
  if self._MovieTimeoutTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._MovieTimeoutTickHandle)
    self._MovieTimeoutTickHandle = nil
  end
  self._MovieTimeoutElapsed = nil
end

function c_UMG_ClueBoardNew_Panel:_UnbindMoviePlayDelegates()
  local hadTraceBackMedia = self._MoviePlayBindIDs ~= nil or nil ~= self.TraceBackPerformAudioPlayingIDs
  local bindIDs = self._MoviePlayBindIDs
  if bindIDs then
    for key, bid in pairs(bindIDs) do
      if bid then
        _SP.DelegateEntry:UnRegisterCppDelegate(bid)
      end
      bindIDs[key] = nil
    end
  end
  self._MoviePlayBindIDs = nil
  self._MovieFireCb = nil
  self._MovieFireFnDone = nil
  self:_StopMovieTimeout()
  if self._bTraceBackVideoPlaying then
    self._bTraceBackVideoPlaying = false
    _SP.UIManager:EnableInput(TRACE_BACK_INPUT_LOCK_NAME)
  end
  local mp = self.WidgetBP and self.WidgetBP.MoviePlayerPanel
  if mp and mp.Close then
    mp:Close()
  end
  self:_StopTraceBackPerformAudio(hadTraceBackMedia)
  if hadTraceBackMedia then
    self:_RestoreFocusAfterCaseBackPerform()
  end
end

function c_UMG_ClueBoardNew_Panel:_PlayRollBackShowAnim(widgetBP, animName, onFinished)
  if not widgetBP then
    if onFinished then
      onFinished()
    end
    return
  end
  if not animName or not widgetBP[animName] then
    _SP.Logger.LogWarn("[CBN_ClueBoardNew_Panel] RollBackShow missing anim: %s", tostring(animName))
    if onFinished then
      onFinished()
    end
    return
  end
  self:PlayUserWidgetAnimation({
    WidgetBP = widgetBP,
    AnimationName = animName,
    AnimationParams = {
      StartAtTime = 0,
      NumLoopsToPlay = 1,
      PlayMode = 0,
      RestoreState = false
    },
    LuaObject = self,
    Callback = onFinished,
    CallbackParams = {}
  })
end

function c_UMG_ClueBoardNew_Panel:_EnsureRollBackShowMounted(cb)
  local slot = self.WidgetBP and self.WidgetBP.Slot_RollBackShow
  if not slot then
    _SP.Logger.LogWarn("[CBN_ClueBoardNew_Panel] Slot_RollBackShow missing")
    if cb then
      cb(nil)
    end
    return
  end
  if self._RollBackShowWidgetBP then
    if cb then
      cb(self._RollBackShowWidgetBP)
    end
    return
  end
  local existingCtrl = self.ViewModel:GetWidgetLuaObject(ROLLBACK_SHOW_WIDGET_NAME)
  if existingCtrl and existingCtrl.WidgetBP then
    local childCount = slot.GetChildrenCount and slot:GetChildrenCount() or 0
    if 0 == childCount then
      slot:AddChild(existingCtrl.WidgetBP)
    end
    self._RollBackShowWidgetBP = existingCtrl.WidgetBP
    self._RollBackShowMounted = true
    if cb then
      cb(self._RollBackShowWidgetBP)
    end
    return
  end
  if self._RollBackShowMountPendingCb then
    local prev = self._RollBackShowMountPendingCb
    
    function self._RollBackShowMountPendingCb(widgetBP)
      if prev then
        prev(widgetBP)
      end
      if cb then
        cb(widgetBP)
      end
    end
    
    return
  end
  self._RollBackShowMountPendingCb = cb
  local WidgetList = {
    {
      WidgetName = ROLLBACK_SHOW_WIDGET_NAME,
      WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
      WidgetPath = ROLLBACK_SHOW_WIDGET_PATH,
      ZOrder = 0,
      LuaFile = lt_UMGPathWidgetLuaFile
    }
  }
  local UILoadHandle = _SP.UIManager:RequestUILoadHandle(WidgetList, self.ParentSubModule, ROLLBACK_SHOW_WIDGET_NAME)
  UILoadHandle:UnBindWidgetCreatedEvent()
  UILoadHandle:BindWidgetCreatedEvent(self, self._OnRollBackShowWidgetCreated, WidgetList)
  UILoadHandle:LoadWidget()
  UILoadHandle:CreateWidget()
end

function c_UMG_ClueBoardNew_Panel:_OnRollBackShowWidgetCreated(_, WidgetList)
  local WidgetName = WidgetList[1].WidgetName
  local ctrl = self.ViewModel:GetWidgetLuaObject(WidgetName)
  local slot = self.WidgetBP and self.WidgetBP.Slot_RollBackShow
  if ctrl and ctrl.WidgetBP and slot then
    local childCount = slot.GetChildrenCount and slot:GetChildrenCount() or 0
    if 0 == childCount then
      slot:AddChild(ctrl.WidgetBP)
    end
    ctrl.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self._RollBackShowWidgetBP = ctrl.WidgetBP
    self._RollBackShowMounted = true
  end
  local pending = self._RollBackShowMountPendingCb
  self._RollBackShowMountPendingCb = nil
  if pending then
    pending(self._RollBackShowWidgetBP)
  end
end

function c_UMG_ClueBoardNew_Panel:_SetRollBackShowSlotVisible(bShow)
  local vis = bShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("Slot_RollBackShow_Visibility", vis)
  local wbp = self._RollBackShowWidgetBP
  if wbp and wbp.SetVisibility then
    wbp:SetVisibility(vis)
  end
  if bShow then
    if not self._bRollBackInputDisabled then
      _SP.UIManager:DisableInput("ClueBoardRollBackShow")
      self._bRollBackInputDisabled = true
    end
  elseif self._bRollBackInputDisabled then
    _SP.UIManager:EnableInput("ClueBoardRollBackShow")
    self._bRollBackInputDisabled = false
  end
end

function c_UMG_ClueBoardNew_Panel:_ApplyRollBackShowCaseStyle(CaseID, widgetBP)
  if not (CaseID and widgetBP and self.CaseModule) or not self.IconLoader then
    return
  end
  local caseSys = self.CaseModule:GetSubModuleSystem("Case")
  local styleRow = lt_CSM_CBN_CaseWidgetTable.GetStyleRowWithMainCaseOverrides(CaseID, caseSys)
  if not styleRow then
    return
  end
  lt_CSM_CBN_CaseWidgetStyleApply.ApplyForBoardUmgType({
    styleRow = styleRow,
    boardUmgType = BoardUMGType.RollBackShow,
    widgetBP = widgetBP,
    iconLoader = self.IconLoader,
    owner = self
  })
end

function c_UMG_ClueBoardNew_Panel:IsCaseBackPerformActive()
  return self._bRollBackPerformActive == true or true == self._bTraceBackVideoPlaying
end

function c_UMG_ClueBoardNew_Panel:IsCaseBackPendingOrPerforming()
  return self._bRollBackPending == true or self:IsCaseBackPerformActive()
end

function c_UMG_ClueBoardNew_Panel:_FocusPageForCaseBackPerform()
  if 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() or not self.WidgetBP then
    return
  end
  local bc = self.BoardController
  if bc and bc.GamepadNavigation then
    bc.GamepadNavigation:ClearCurrentFocus()
  end
  _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] \229\155\158\230\186\175/\229\155\158\233\128\128\230\188\148\229\135\186 -> SwitchFocus to page")
  _SP.UIManager:SwitchFocus(self.WidgetBP)
end

function c_UMG_ClueBoardNew_Panel:_RestoreFocusAfterCaseBackPerform()
  if self._bRollBackPerformActive or self._bTraceBackVideoPlaying then
    return
  end
  local bc = self.BoardController
  if not (2 == _SP.GameSettingSystem:GetCurrentInputDevice() and bc and bc.GamepadNavigation) or not self.FSM then
    return
  end
  if self.FSM.CurrentStateType ~= self.StateType.UIOp then
    return
  end
  _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] \229\155\158\230\186\175/\229\155\158\233\128\128\230\188\148\229\135\186\231\187\147\230\157\159 -> \233\187\152\232\174\164\232\129\154\231\132\166\230\142\165\231\174\161")
  bc.GamepadNavigation:ClearCurrentFocus()
  bc.GamepadNavigation:RebuildNavigationGraph()
  bc:SetGamepadFocusOnPriorityTarget(true)
end

function c_UMG_ClueBoardNew_Panel:_FocusBoardUnderCaseBackCover()
  local bc = self.BoardController
  if not bc or not bc.FocusBoardOnTarget then
    return
  end
  bc:FocusBoardOnTarget(bc:GetPriorityTarget(true), true)
end

function c_UMG_ClueBoardNew_Panel:_PlayRollBackPerform(CaseID)
  self._RollBackPerformCaseID = CaseID
  self:RefreshDeductionBackBtn(CaseID)
  self:_EnsureRollBackShowMounted(function(widgetBP)
    if not self._bRollBackPerformActive then
      return
    end
    if not widgetBP then
      self:_AbortRollBackPerform()
      return
    end
    self:_ApplyRollBackShowCaseStyle(CaseID, widgetBP)
    self:_SetRollBackShowSlotVisible(true)
    self:_FocusPageForCaseBackPerform()
    self:_PlayRollBackShowAnim(widgetBP, "Common_In", function()
      if self.BoardController and self.BoardController.RebuildBoardAfterCaseBack then
        self.BoardController:RebuildBoardAfterCaseBack(CaseID, true)
        self:UpdateZoom()
        self:_FocusBoardUnderCaseBackCover()
      end
      self:_PlayRollBackCommonOutAndFinish()
    end)
  end)
end

function c_UMG_ClueBoardNew_Panel:_FinishRollBackPerform()
  self._bRollBackPerformActive = false
  self._RollBackPerformCaseID = nil
  self:_SetRollBackShowSlotVisible(false)
  local CaseID = self:GetCurrentCaseID()
  self:RefreshDeductionBackBtn(CaseID)
  self:_RestoreFocusAfterCaseBackPerform()
end

function c_UMG_ClueBoardNew_Panel:_PlayRollBackCommonOutAndFinish()
  local widgetBP = self._RollBackShowWidgetBP
  self:_PlayRollBackShowAnim(widgetBP, "Common_Out", function()
    self:_FinishRollBackPerform()
  end)
end

function c_UMG_ClueBoardNew_Panel:_AbortRollBackPerform()
  if self._bRollBackPending then
    self._bRollBackPending = false
    self._RollBackPendingCaseID = nil
  end
  if not self._bRollBackPerformActive then
    self._RollBackShowMountPendingCb = nil
    return
  end
  local wbp = self._RollBackShowWidgetBP
  if wbp and wbp.StopAllAnimations then
    wbp:StopAllAnimations()
  end
  self:_FinishRollBackPerform()
end

function c_UMG_ClueBoardNew_Panel:OnCaseBackSuccess(CaseID)
  if self:GetCurrentCaseID() ~= CaseID then
    if self._bRollBackPending and self._RollBackPendingCaseID == CaseID then
      self._bRollBackPending = false
      self._RollBackPendingCaseID = nil
    end
    if self._bTraceBackPending and self._TraceBackPendingCaseID == CaseID then
      self._bTraceBackPending = false
      self._TraceBackPendingCaseID = nil
    end
    return
  end
  local fsm = self.FSM
  local stCur = fsm and fsm.CurrentStateType
  if stCur and stCur == self.StateType.Drama then
    self:_ClearCaseBackExitDramaBind()
    self._CaseBackExitDramaBindID = self.ParentSubModule.Delegate_ExitDramaState:Register(self, self._OnCaseBackExitDramaState)
  elseif stCur and stCur ~= self.StateType.UIOp then
    fsm:ChangeState(self.StateType.UIOp)
  end
  self:CloseSidebar()
  if self.bClueDragMainIsShow then
    self:CloseClueDragMain()
  end
  self:RefreshDeductionEndingAndReviewUI(CaseID)
  self:RefreshCaseTitleAndTopBarForCase(CaseID)
  if self.BoardController and self.BoardController.RefreshClueBoardPlayTagVisibility then
    self.BoardController:RefreshClueBoardPlayTagVisibility()
  end
  if self.BoardController and self.BoardController.RefreshClueBoardCompleteState then
    self.BoardController:RefreshClueBoardCompleteState()
  end
  if self._bRollBackPending then
    self._bRollBackPending = false
    self._RollBackPendingCaseID = nil
    self._bRollBackPerformActive = true
    self._RollBackPerformCaseID = CaseID
    self:RefreshDeductionBackBtn(CaseID)
    self:_PlayRollBackPerform(CaseID)
    return
  end
  if self._bTraceBackPending then
    self._bTraceBackPending = false
    self._TraceBackPendingCaseID = nil
    self:_PlayTraceBackIntro(CaseID)
    return
  end
  if self._bRollBackPerformActive then
    if self.BoardController and self.BoardController.RebuildBoardAfterCaseBack then
      self.BoardController:RebuildBoardAfterCaseBack(CaseID, true)
      self:UpdateZoom()
      self:_FocusBoardUnderCaseBackCover()
    end
    self:_PlayRollBackCommonOutAndFinish()
    return
  end
  self:RefreshDeductionBackBtn(CaseID)
end

function c_UMG_ClueBoardNew_Panel:_OnCaseBackExitDramaState()
  self:_ClearCaseBackExitDramaBind()
  if self.FSM and self.FSM.CurrentStateType ~= self.StateType.UIOp then
    self.FSM:ChangeState(self.StateType.UIOp)
  end
end

function c_UMG_ClueBoardNew_Panel:_ClearCaseBackExitDramaBind()
  if self._CaseBackExitDramaBindID then
    self.ParentSubModule.Delegate_ExitDramaState:UnRegister(self._CaseBackExitDramaBindID)
    self._CaseBackExitDramaBindID = nil
  end
end

function c_UMG_ClueBoardNew_Panel:AddOperation()
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    PlatformUIModule:RequestOperationUIController("FullScreenDefault", self, self.OnOperationLoaded)
  end
end

function c_UMG_ClueBoardNew_Panel:OnOperationLoaded(Controller)
  self.OperationController = Controller
  if self.WidgetBP.Overlay_Operation then
    local OverlaySlot = self.WidgetBP.Overlay_Operation:AddChild(Controller.WidgetBP)
    OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
    OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  end
  self:InitGamepadTip()
end

function c_UMG_ClueBoardNew_Panel:InitGamepadTip()
  if not self.OperationController then
    return
  end
  local OperationListGamepad = {
    {DescID = 1755100053},
    {DescID = 1000002001},
    {DescID = 1000002003}
  }
  self.OperationController:SetOperationOnGamepad(OperationListGamepad)
end

function c_UMG_ClueBoardNew_Panel:ShowStaticText()
  self:SetWidgetLuaBindingLocalizedText("UMG_ClueBoardNew_RewardBtn_Txt_Content_Text", Trans_CaseTask.RegionProgress_RewardBtn_StaticText)
end

function c_UMG_ClueBoardNew_Panel:RemoveOperation()
  if self.OperationController then
    self.OperationController:Release()
    self.OperationController = nil
  end
end

function c_UMG_ClueBoardNew_Panel:_IsDeduceMechanismActive(CaseID)
  CaseID = CaseID or self:GetCurrentCaseID()
  local caseSys = self.CaseModule and self.CaseModule:GetSubModuleSystem("Case")
  local caseObj = CaseID and 0 ~= CaseID and caseSys and caseSys:GetCaseData(CaseID) or nil
  if not (caseObj and caseSys) or not caseSys:IsCaseMultiEnding(CaseID) then
    return false
  end
  local st = caseObj:GetBackState()
  return st and st.Reached and not st.Locked
end

function c_UMG_ClueBoardNew_Panel:IsDeduceMechanismActive()
  return self:_IsDeduceMechanismActive()
end

function c_UMG_ClueBoardNew_Panel:IsRecallEnterDrag()
  return self._bRecallEnterDrag == true
end

function c_UMG_ClueBoardNew_Panel:SetRecallEnterDrag(bRecall)
  self._bRecallEnterDrag = bRecall and true or nil
end

function c_UMG_ClueBoardNew_Panel:_BindBtnLocateClickEvent()
  if self._BtnLocateClickBindID then
    return
  end
  local btnLocate = self.WidgetBP and self.WidgetBP.Btn_Locate
  if not btnLocate or not btnLocate.Btn_Click then
    _SP.Logger.LogWarn("[CBN_ClueBoardDynamic] _BindBtnLocateClickEvent - Btn_Locate \230\156\170\230\137\190\229\136\176")
    return
  end
  self._BtnLocateClickBindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(btnLocate.Btn_Click.OnClicked, self, self.OnLocateBtnClicked)
end

function c_UMG_ClueBoardNew_Panel:_UnbindBtnLocateClickEvent()
  if self._BtnLocateClickBindID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._BtnLocateClickBindID)
    self._BtnLocateClickBindID = nil
  end
end

function c_UMG_ClueBoardNew_Panel:OnLocateBtnClicked(DelegateID)
  local bc = self.BoardController
  if not bc or not bc.DeduceBtnMap then
    return
  end
  local deduceBtnIds = {}
  for addBtnID, widget in pairs(bc.DeduceBtnMap) do
    if widget then
      deduceBtnIds[#deduceBtnIds + 1] = addBtnID
    end
  end
  if 0 == #deduceBtnIds then
    return
  end
  table.sort(deduceBtnIds)
  local now = os.clock()
  local bQuickTap = false
  if self._LocateLastClickTime and now - self._LocateLastClickTime <= self._LocateClickThreshold then
    bQuickTap = true
  end
  self._LocateLastClickTime = now
  local Index = 1
  if bQuickTap and self._LocateFocusIndex then
    Index = self._LocateFocusIndex + 1
    if Index > #deduceBtnIds then
      Index = 1
    end
  end
  self._LocateFocusIndex = Index
  local AddBtnID = deduceBtnIds[Index]
  _SP.Logger.LogFormat("[CBN_ClueBoardDynamic] OnLocateBtnClicked - \232\129\154\231\132\166\230\142\168\230\188\148\230\140\137\233\146\174 AddBtnID=%d, Index=%d/%d, \229\191\171\233\128\159\232\191\158\231\130\185=%s", AddBtnID, Index, #deduceBtnIds, tostring(bQuickTap))
  bc:FocusOnDeduceBtn(AddBtnID)
end

function c_UMG_ClueBoardNew_Panel:_RefreshBtnLocateBadge()
  local btnLocate = self.WidgetBP and self.WidgetBP.Btn_Locate
  if not btnLocate then
    return
  end
  if self._bDragClueHideBtnLocate then
    btnLocate:SetVisibility(UE.ESlateVisibility.Collapsed)
    _SP.Logger.LogFormat("[CBN_Locate] _RefreshBtnLocateBadge \230\139\150\230\139\189\230\128\129 -> Btn_Locate \233\154\144\232\151\143")
    return
  end
  local bc = self.BoardController
  local count = 0
  if bc and bc.DeduceBtnMap then
    for _, widget in pairs(bc.DeduceBtnMap) do
      if widget then
        count = count + 1
      end
    end
  end
  local txtNum = btnLocate.Text_TagNum
  if 0 == count then
    btnLocate:SetVisibility(UE.ESlateVisibility.Collapsed)
    _SP.Logger.LogFormat("[CBN_Locate] _RefreshBtnLocateBadge \230\142\168\230\188\148\230\140\137\233\146\174\230\149\176=0 -> Btn_Locate \233\154\144\232\151\143")
    return
  end
  btnLocate:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  local tagPanel = btnLocate.Panel_Tag
  if count > 1 then
    if tagPanel then
      tagPanel:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    if txtNum then
      txtNum:SetText(tostring(count))
    end
    _SP.Logger.LogFormat("[CBN_Locate] _RefreshBtnLocateBadge \230\142\168\230\188\148\230\140\137\233\146\174\230\149\176=%d -> \232\167\146\230\160\135\230\152\190\230\149\176\229\173\151", count)
  else
    if tagPanel then
      tagPanel:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    _SP.Logger.LogFormat("[CBN_Locate] _RefreshBtnLocateBadge \230\142\168\230\188\148\230\140\137\233\146\174\230\149\176=1 -> \233\154\144\230\149\176\229\173\151\228\187\133\230\152\190\230\140\137\233\146\174")
  end
end

function c_UMG_ClueBoardNew_Panel:RefreshBtnLocateBadge()
  self:_RefreshBtnLocateBadge()
end

function c_UMG_ClueBoardNew_Panel:SetDragClueHideBtnLocate(bHide)
  self._bDragClueHideBtnLocate = bHide and true or false
  self:_RefreshBtnLocateBadge()
end

function c_UMG_ClueBoardNew_Panel:RefreshDeduceBtnVisibility()
  if not self.BoardController or not self.BoardController.InitDeduceBtns then
    return
  end
  local CaseID = self:GetCurrentCaseID()
  if not self:_IsDeduceMechanismActive(CaseID) then
    _SP.Logger.LogFormat("[CBN_Deduce] RefreshDeduceBtnVisibility CaseID=%d \228\189\156\231\148\168\229\159\159\230\156\170\229\145\189\228\184\173(\233\157\158\229\164\154\231\187\147\229\177\128/\230\156\170\229\136\176\229\173\152\230\161\163\231\130\185) -> \229\133\179\233\151\173\229\133\168\233\131\168\230\142\168\230\188\148\230\140\137\233\146\174", tostring(CaseID))
    self.BoardController:InitDeduceBtns({}, true)
    self:_RefreshBtnLocateBadge()
    return
  end
  local dragSys = self.ParentSubModule:GetSubModuleSystem("ClueDrag")
  local CaseObj = dragSys and dragSys.CaseSys and dragSys.CaseSys:GetCaseData(CaseID)
  if not CaseObj then
    return
  end
  local onBoardState = dragSys.CaseSys.SubModuleConfig.ClueState.OnBoard
  local stageClueSet = {}
  for _, ClueID in ipairs(CaseObj:GetStageClueNodes()) do
    stageClueSet[ClueID] = true
  end
  local stageAddBtnSet = dragSys.GetInProgressStageAddBtnSet and dragSys:GetInProgressStageAddBtnSet(CaseObj) or nil
  local AddButtonTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseConclusionAddButton) or {}
  local deduceBtnNodeMap = {}
  local nodePickAid = {}
  for addBtnId, row in pairs(AddButtonTable) do
    if row then
      local nodeId = tonumber(row.NodeID) or 0
      if nodeId > 0 and (nil == stageAddBtnSet or stageAddBtnSet[addBtnId]) then
        local list = row.ClueIDList
        if type(list) ~= "table" then
          list = {list}
        end
        local bStageRelevant = false
        local bAllOnBoard = true
        local bAllDeduced = #list > 0
        local clueStateDetail = {}
        for _, cid in ipairs(list) do
          cid = tonumber(cid)
          if cid and stageClueSet[cid] then
            bStageRelevant = true
          end
          local co = cid and CaseObj.Clues[cid]
          clueStateDetail[#clueStateDetail + 1] = string.format("%d:%s", cid or 0, co and co.ClueState == onBoardState and "on" or "off")
          if not co or co.ClueState ~= onBoardState then
            bAllOnBoard = false
          end
          if co and not co.Deduced then
            bAllDeduced = false
          end
        end
        _SP.Logger.LogFormat("[CBN_Deduce] RefreshDeduceBtnVisibility AddBtnID=%d bStageRelevant=%s bAllOnBoard=%s bAllDeduced=%s ClueIDs=[%s]", addBtnId, tostring(bStageRelevant), tostring(bAllOnBoard), tostring(bAllDeduced), table.concat(clueStateDetail, ","))
        if bStageRelevant and bAllOnBoard and not bAllDeduced then
          local picked = nodePickAid[nodeId]
          if not picked or addBtnId < picked then
            nodePickAid[nodeId] = addBtnId
          end
        end
      end
    end
  end
  for _, aid in pairs(nodePickAid) do
    deduceBtnNodeMap[aid] = true
  end
  local deduceBtns = {}
  for btn in pairs(deduceBtnNodeMap) do
    deduceBtns[#deduceBtns + 1] = btn
  end
  table.sort(deduceBtns)
  _SP.Logger.LogFormat("[CBN_Deduce] RefreshDeduceBtnVisibility CaseID=%d \230\148\190\230\187\161\230\156\170\230\142\168\230\188\148 AddBtn \229\135\186\230\142\168\230\188\148\230\140\137\233\146\174=[%s]", tostring(CaseID), #deduceBtns > 0 and table.concat(deduceBtns, ",") or "(\230\151\160)")
  self.BoardController:InitDeduceBtns(deduceBtnNodeMap, true)
  self:_RefreshBtnLocateBadge()
  if self.BoardController.DeduceBtnMap then
    local dedIds = {}
    for k, _ in pairs(self.BoardController.DeduceBtnMap) do
      dedIds[#dedIds + 1] = k
    end
    _SP.Logger.LogFormat("[CBN_Deduce] RefreshDeduceBtnVisibility \232\176\131\231\148\168\229\144\142 DeduceBtnMap \233\148\174=[%s]", #dedIds > 0 and table.concat(dedIds, ",") or "(\231\169\186)")
  end
end

function c_UMG_ClueBoardNew_Panel:OnDeduceBtnClicked(DeduceBtnID)
  local AddButtonTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseConclusionAddButton) or {}
  local row = AddButtonTable[DeduceBtnID]
  if not row then
    _SP.Logger.LogWarn("[CBN_ClueBoardDynamic] OnDeduceBtnClicked - \230\156\170\230\137\190\229\136\176 AddBtn \233\133\141\231\189\174: %d", DeduceBtnID)
    return
  end
  local list = row.ClueIDList
  if type(list) ~= "table" then
    list = {list}
  end
  local ClueIDList = {}
  for _, cid in ipairs(list) do
    cid = tonumber(cid)
    if cid then
      ClueIDList[#ClueIDList + 1] = cid
    end
  end
  if 0 == #ClueIDList then
    return
  end
  _SP.Logger.LogFormat("[CBN_ClueBoardDynamic] OnDeduceBtnClicked - \230\142\168\230\188\148: AddBtnID=%d, ClueIDs=%s", DeduceBtnID, table.concat(ClueIDList, ","))
  if self:_IsDeduceMechanismActive() then
    self:SetDeduceStageAdvanceBypass(true)
  end
  local caseSys = self.CaseModule and self.CaseModule:GetSubModuleSystem("Case")
  if caseSys and caseSys.ReqCaseClueDeduce then
    caseSys:ReqCaseClueDeduce(ClueIDList)
  end
end

function c_UMG_ClueBoardNew_Panel:OnGuideQuery()
  local caseID = self:GetCurrentCaseID()
  local caseSys = self.CaseModule:GetSubModuleSystem("Case")
  local curCaseType = caseID and caseSys:GetCaseType(caseID) or nil
  if curCaseType == _SP.DataManager.DataEnumTypeConfig.CaseType.Side and caseSys:IsCaseMultiEnding(caseID) then
    return _SP.DataManager.DataEnumTypeConfig.EUIQueryResult.Trigger
  end
  return _SP.DataManager.DataEnumTypeConfig.EUIQueryResult.Discard
end

function c_UMG_ClueBoardNew_Panel:OnExitKeyExecute()
  if self:CloseSidebar() then
    return true
  end
  self:OnRequestExitClueBoard()
  return true
end

return c_UMG_ClueBoardNew_Panel
