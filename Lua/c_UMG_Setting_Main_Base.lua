local c_UMG_Setting_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Setting_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Blank_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Reset_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Reset_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Reset_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Reset_Size_Btn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Reset_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_GamePad_PS_Title_15_Txt_Title_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_15_Txt_Title_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_14_Txt_Title_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_14_Txt_Title_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_13_Txt_Title_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_13_Txt_Title_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_12_Txt_Title_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_12_Txt_Title_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_11_Txt_Title_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_11_Txt_Title_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_10_Txt_Title_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_10_Txt_Title_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_9_Txt_Title_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_9_Txt_Title_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_8_Txt_Title_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_8_Txt_Title_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_7_Txt_Title_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_7_Txt_Title_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_6_Txt_Title_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_6_Txt_Title_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_5_Txt_Title_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_5_Txt_Title_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_4_Txt_Title_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_4_Txt_Title_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_3_Txt_Title_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_3_Txt_Title_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_2_Txt_Title_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_2_Txt_Title_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_1_Txt_Title_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_1_Txt_Title_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_15_Txt_Title_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_15_Txt_Title_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_14_Txt_Title_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_14_Txt_Title_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_13_Txt_Title_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_13_Txt_Title_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_12_Txt_Title_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_12_Txt_Title_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_11_Txt_Title_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_11_Txt_Title_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_10_Txt_Title_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_10_Txt_Title_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_9_Txt_Title_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_9_Txt_Title_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_8_Txt_Title_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_8_Txt_Title_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_7_Txt_Title_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_7_Txt_Title_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_6_Txt_Title_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_6_Txt_Title_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_5_Txt_Title_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_5_Txt_Title_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_4_Txt_Title_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_4_Txt_Title_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_3_Txt_Title_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_3_Txt_Title_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_2_Txt_Title_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_2_Txt_Title_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_1_Txt_Title_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_1_Txt_Title_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Switcher_Input_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Switcher_GamePad_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Tab_Moblie_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Tab_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Reset_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_CloseList_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_GamePad_Xbox_Title_1_Txt_Key_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_1_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_GamePad_Xbox_Title_2_Txt_Key_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_2_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_GamePad_Xbox_Title_3_Txt_Key_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_3_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_GamePad_Xbox_Title_4_Txt_Key_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_4_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_GamePad_Xbox_Title_5_Txt_Key_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_5_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_GamePad_Xbox_Title_6_Txt_Key_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_6_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_GamePad_Xbox_Title_7_Txt_Key_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_7_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_GamePad_Xbox_Title_8_Txt_Key_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_8_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_GamePad_Xbox_Title_9_Txt_Key_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_9_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_GamePad_Xbox_Title_10_Txt_Key_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_10_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_GamePad_Xbox_Title_11_Txt_Key_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_11_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_GamePad_Xbox_Title_12_Txt_Key_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_12_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_GamePad_Xbox_Title_13_Txt_Key_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_13_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_GamePad_Xbox_Title_14_Txt_Key_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_14_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_GamePad_Xbox_Title_15_Txt_Key_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_Xbox_Title_15_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_GamePad_PS_Title_1_Txt_Key_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_1_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_GamePad_PS_Title_2_Txt_Key_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_2_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_GamePad_PS_Title_3_Txt_Key_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_3_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_GamePad_PS_Title_4_Txt_Key_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_4_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_GamePad_PS_Title_5_Txt_Key_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_5_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_GamePad_PS_Title_6_Txt_Key_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_6_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_GamePad_PS_Title_7_Txt_Key_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_7_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_GamePad_PS_Title_8_Txt_Key_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_8_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_GamePad_PS_Title_9_Txt_Key_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_9_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_GamePad_PS_Title_10_Txt_Key_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_10_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_GamePad_PS_Title_11_Txt_Key_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_11_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_GamePad_PS_Title_12_Txt_Key_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_12_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_GamePad_PS_Title_13_Txt_Key_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_13_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_GamePad_PS_Title_14_Txt_Key_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_14_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_GamePad_PS_Title_15_Txt_Key_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_GamePad_PS_Title_15_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Setting_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Setting_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Setting_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Setting_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Setting_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_Setting_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Setting_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Setting_Main_Base:BindEvent_Btn_Reset_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Setting_Main_Base:BindEvent_Btn_Reset_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Setting_Main_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Setting_Main_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Setting_Main_Base:BindEvent_Btn_Blank_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Setting_Main_Base:BindEvent_Btn_Blank_OnClicked Please override this function on Controller")
end

function c_UMG_Setting_Main_Base:BindEvent_Btn_CloseList_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Setting_Main_Base:BindEvent_Btn_CloseList_OnClicked Please override this function on Controller")
end

return c_UMG_Setting_Main_Base
