local c_UMG_ActivityWantedPoster_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ActivityWantedPoster_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Reward_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Bar_Fill_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Subtitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SW_Btn_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_Desc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Tex_Progress_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reward_Box_Item_1_SW_RewardBox_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Reward_Box_Item_1_UMG_Common_RedDot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Reward_Box_Item_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Reward_Box_Item_2_SW_RewardBox_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Reward_Box_Item_2_UMG_Common_RedDot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Reward_Box_Item_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Reward_Box_Item_3_SW_RewardBox_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Reward_Box_Item_3_UMG_Common_RedDot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Reward_Box_Item_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Reward_Box_Item_4_SW_RewardBox_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Reward_Box_Item_4_UMG_Common_RedDot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Reward_Box_Item_4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BattlePass_Entrance_Item_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BattlePass_Entrance_Item_Tex_Tips_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BattlePass_Entrance_Item_Tex_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reward_Box_Item_4_Tex_Num_Grey_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reward_Box_Item_4_Tex_Num_NotReceived_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reward_Box_Item_4_Tex_Num_Receive_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reward_Box_Item_3_Tex_Num_Grey_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reward_Box_Item_3_Tex_Num_NotReceived_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reward_Box_Item_3_Tex_Num_Receive_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reward_Box_Item_2_Tex_Num_Grey_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reward_Box_Item_2_Tex_Num_NotReceived_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reward_Box_Item_2_Tex_Num_Receive_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reward_Box_Item_1_Tex_Num_Grey_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reward_Box_Item_1_Tex_Num_NotReceived_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reward_Box_Item_1_Tex_Num_Receive_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Comfirm_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BattlePass_Entrance_Item_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Comfirm_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Activity_Common_Reward_UMG_Common_IntroductionTitle_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Activity_Common_Reward_UMG_Common_IntroductionTitle_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Activity_Common_UnlockTips_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_ActivityWantedPoster_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_ActivityWantedPoster_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_ActivityWantedPoster_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_ActivityWantedPoster_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_ActivityWantedPoster_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_ActivityWantedPoster_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_ActivityWantedPoster_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_ActivityWantedPoster_Main_Base:BindEvent_Btn_Comfirm_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_ActivityWantedPoster_Main_Base:BindEvent_Btn_Comfirm_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_ActivityWantedPoster_Main_Base:BindEvent_Reward_Box_Item_1_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ActivityWantedPoster_Main_Base:BindEvent_Reward_Box_Item_1_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_ActivityWantedPoster_Main_Base:BindEvent_Reward_Box_Item_2_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ActivityWantedPoster_Main_Base:BindEvent_Reward_Box_Item_2_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_ActivityWantedPoster_Main_Base:BindEvent_Reward_Box_Item_3_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ActivityWantedPoster_Main_Base:BindEvent_Reward_Box_Item_3_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_ActivityWantedPoster_Main_Base:BindEvent_Reward_Box_Item_4_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ActivityWantedPoster_Main_Base:BindEvent_Reward_Box_Item_4_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_ActivityWantedPoster_Main_Base:BindEvent_BattlePass_Entrance_Item_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ActivityWantedPoster_Main_Base:BindEvent_BattlePass_Entrance_Item_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_ActivityWantedPoster_Main_Base:BindEvent_Reward_Box_Item_1_Btn_ClickArea_1_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ActivityWantedPoster_Main_Base:BindEvent_Reward_Box_Item_1_Btn_ClickArea_1_OnClicked Please override this function on Controller")
end

function c_UMG_ActivityWantedPoster_Main_Base:BindEvent_Reward_Box_Item_2_Btn_ClickArea_1_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ActivityWantedPoster_Main_Base:BindEvent_Reward_Box_Item_2_Btn_ClickArea_1_OnClicked Please override this function on Controller")
end

function c_UMG_ActivityWantedPoster_Main_Base:BindEvent_Reward_Box_Item_3_Btn_ClickArea_1_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ActivityWantedPoster_Main_Base:BindEvent_Reward_Box_Item_3_Btn_ClickArea_1_OnClicked Please override this function on Controller")
end

function c_UMG_ActivityWantedPoster_Main_Base:BindEvent_Reward_Box_Item_4_Btn_ClickArea_1_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ActivityWantedPoster_Main_Base:BindEvent_Reward_Box_Item_4_Btn_ClickArea_1_OnClicked Please override this function on Controller")
end

function c_UMG_ActivityWantedPoster_Main_Base:BindEvent_Reward_Box_Item_1_Btn_ClickArea_2_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ActivityWantedPoster_Main_Base:BindEvent_Reward_Box_Item_1_Btn_ClickArea_2_OnClicked Please override this function on Controller")
end

function c_UMG_ActivityWantedPoster_Main_Base:BindEvent_Reward_Box_Item_2_Btn_ClickArea_2_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ActivityWantedPoster_Main_Base:BindEvent_Reward_Box_Item_2_Btn_ClickArea_2_OnClicked Please override this function on Controller")
end

function c_UMG_ActivityWantedPoster_Main_Base:BindEvent_Reward_Box_Item_3_Btn_ClickArea_2_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ActivityWantedPoster_Main_Base:BindEvent_Reward_Box_Item_3_Btn_ClickArea_2_OnClicked Please override this function on Controller")
end

function c_UMG_ActivityWantedPoster_Main_Base:BindEvent_Reward_Box_Item_4_Btn_ClickArea_2_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ActivityWantedPoster_Main_Base:BindEvent_Reward_Box_Item_4_Btn_ClickArea_2_OnClicked Please override this function on Controller")
end

return c_UMG_ActivityWantedPoster_Main_Base
