local c_UMG_HorseRaceUI_SelectRaceTrack_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_HorseRaceUI_SelectRaceTrack_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Overlay_StartPoint_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPTextBlock_StartPointTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CircleTips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPRich_Circle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_Title_Title_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_TrackList_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_HorseRace_BestScore_SPTextBlock_BestScore_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_HorseRace_BestScore_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_HorseRace_Step_Overlay_Root_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_HorseRace_Step_WidgetSwitcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_HorseRace_Step_Image_Bg_Normal_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_HorseRace_Step_Image_Arrow_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_HorseRace_Step_Image_Arrow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_HorseRace_Step_HandleKey_Confirm_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_HorseRace_Step_Image_Border_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_HorseRace_Step_SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_HorseRace_Step_SPTextBlock_Title_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_HorseRace_Step_SPTextBlock_NowProgress_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_HorseRace_Step_SPTextBlock_NowProgress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_HorseRace_Step_SPTextBlock_MaxProgress_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_HorseRace_Step_SPTextBlock_MaxProgress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_HorseRace_Step_Progress_1_WidgetSwitcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_HorseRace_Step_Progress_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_HorseRaceUI_RaceInfo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_HorseRace_Step_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_HorseRace_BestScore_Image_Medal_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_HorseRace_BestScore_Image_Medal_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_HorseRace_BestScore_Image_GLine_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_HorseRace_BestScore_Image_GLight_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_HorseRace_BestScore_SPTextBlock_BestScore_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_HorseRace_Step_Overlay_KeyTips_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Image_BigMap_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Image_RaceTrack_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Image_RaceTrack_VX_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_HorseRace_BestScore_SPTextBlock_BestScoreTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Light_Load_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Map_Overlay_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_TrackList_Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_HorseRace_Step_HandleKey_Confirm_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_HorseRaceUI_SelectRaceTrack_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_HorseRaceUI_SelectRaceTrack_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_HorseRaceUI_SelectRaceTrack_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_HorseRaceUI_SelectRaceTrack_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main_Base:BindEvent_UMG_Common_Top_UMG_Common_Close_Btn_Close_Btn_OnClicked()
  _SP.Logger.LogWarn("c_UMG_HorseRaceUI_SelectRaceTrack_Main_Base:BindEvent_UMG_Common_Top_UMG_Common_Close_Btn_Close_Btn_OnClicked Please override this function on Controller")
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main_Base:BindEvent_UMG_HorseRace_Step_Button_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_HorseRaceUI_SelectRaceTrack_Main_Base:BindEvent_UMG_HorseRace_Step_Button_Click_OnClicked Please override this function on Controller")
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main_Base:BindEvent_UMG_HorseRace_Step_Button_Click_OnPressed()
  _SP.Logger.LogWarn("c_UMG_HorseRaceUI_SelectRaceTrack_Main_Base:BindEvent_UMG_HorseRace_Step_Button_Click_OnPressed Please override this function on Controller")
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main_Base:BindEvent_UMG_HorseRace_Step_Button_Click_OnReleased()
  _SP.Logger.LogWarn("c_UMG_HorseRaceUI_SelectRaceTrack_Main_Base:BindEvent_UMG_HorseRace_Step_Button_Click_OnReleased Please override this function on Controller")
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main_Base:BindEvent_UMG_HorseRace_Step_Button_Click_OnHovered()
  _SP.Logger.LogWarn("c_UMG_HorseRaceUI_SelectRaceTrack_Main_Base:BindEvent_UMG_HorseRace_Step_Button_Click_OnHovered Please override this function on Controller")
end

function c_UMG_HorseRaceUI_SelectRaceTrack_Main_Base:BindEvent_UMG_HorseRace_Step_Button_Click_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_HorseRaceUI_SelectRaceTrack_Main_Base:BindEvent_UMG_HorseRace_Step_Button_Click_OnUnhovered Please override this function on Controller")
end

return c_UMG_HorseRaceUI_SelectRaceTrack_Main_Base
