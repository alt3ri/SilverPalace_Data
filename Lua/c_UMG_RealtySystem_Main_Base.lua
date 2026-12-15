local c_UMG_RealtySystem_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RealtySystem_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CP_Legend_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_CumulativeEarnings_ProgressBar_CumulativeEarnings_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_RS_CumulativeEarnings_Img_Bar_Full_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_CumulativeEarnings_RedDot_Claim_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_CumulativeEarnings_Text_CumulativeEarnings_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_CumulativeEarnings_Text_State_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_CumulativeEarnings_InputPrompt_Claim_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_CumulativeEarnings_Text_YieldPerUnit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_CumulativeEarnings_Text_YieldPerUnit_Grey_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_ManagementLevel_Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_ManagementLevel_InputPrompt_Upgrade_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_ManagementLevel_UMG_Common_Rule_Cell_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SW_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    InputPrompt_Reward_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_SwitchBtn_InputPrompt_Switch_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_SwitchBtn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_TertiaryTab_List_Btn_Previous_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_TertiaryTab_List_Btn_Next_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_ClaimableTips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Btn_Deploy_WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_RS_Btn_Deploy_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Deploy_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_CumulativeEarnings_ProgressBar_CumulativeEarnings_Revenue_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_RS_NavigateBtn_Text_Tracking_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_SwitchBtn_Text_PurchaseRate_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_SwitchBtn_Text_SwitchArea_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_QuestTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_ManagementLevel_Text_LevelTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Reward_Text_Quest_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Reward_Ani_Text_Quest_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Quest_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_ClaimTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_SwitchBtn_Panel_Stat_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_SwitchBtn_Text_Stat_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_CumulativeEarnings_Text_CumulativeEarnings_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_CumulativeEarnings_ProgressBar_IntelligenceIncome_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_RS_CumulativeEarnings_Text_YieldPerUnit_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_CumulativeEarnings_Ol_Time_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_RS_CumulativeEarnings_Ol_Time_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Btn_Deploy_Overlay_ClaimableTips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Btn_Deploy_Text_ClaimTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Btn_Deploy_Text_Deploy_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_CumulativeEarnings_Sw_Tag_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_RS_CumulativeEarnings_ProgressBar_IntelligenceIncome_Revenue_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_RS_CumulativeEarnings_ProgressBar_CumulativeEarnings_Revenue_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_RealtySystem_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_RealtySystem_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_RealtySystem_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_RealtySystem_Main_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Main_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_RealtySystem_Main_Base:BindEvent_UMG_RS_CumulativeEarnings_Btn_Claim_OnClicked()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Main_Base:BindEvent_UMG_RS_CumulativeEarnings_Btn_Claim_OnClicked Please override this function on Controller")
end

function c_UMG_RealtySystem_Main_Base:BindEvent_UMG_RS_ManagementLevel_Btn_Upgrade_OnClicked()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Main_Base:BindEvent_UMG_RS_ManagementLevel_Btn_Upgrade_OnClicked Please override this function on Controller")
end

function c_UMG_RealtySystem_Main_Base:BindEvent_UMG_RS_ManagementLevel_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Main_Base:BindEvent_UMG_RS_ManagementLevel_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_RealtySystem_Main_Base:BindEvent_UMG_RS_Reward_Btn_Reward_OnClicked()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Main_Base:BindEvent_UMG_RS_Reward_Btn_Reward_OnClicked Please override this function on Controller")
end

function c_UMG_RealtySystem_Main_Base:BindEvent_UMG_RS_SwitchBtn_Btn_Switch_OnClicked()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Main_Base:BindEvent_UMG_RS_SwitchBtn_Btn_Switch_OnClicked Please override this function on Controller")
end

function c_UMG_RealtySystem_Main_Base:BindEvent_UMG_RS_Btn_Deploy_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Main_Base:BindEvent_UMG_RS_Btn_Deploy_Btn_Click_OnClicked Please override this function on Controller")
end

return c_UMG_RealtySystem_Main_Base
