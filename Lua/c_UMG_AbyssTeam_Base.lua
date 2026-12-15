local c_UMG_AbyssTeam_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AbyssTeam_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Title_Buff_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Title_Star_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_TeamTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Begin_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Char_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Filter_Menu_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Switcher_List_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Filter_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_1_Txt_Lvl_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Formation_Team_2_Txt_Lvl_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Formation_Team_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_2_Txt_Adjust_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Formation_Team_2_Txt_CapacityNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Formation_Team_2_Team_Hero_4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_2_Team_Hero_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_2_Team_Hero_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_2_Team_Hero_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Formation_Team_2_UMG_Common_Select_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_1_Txt_Adjust_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Formation_Team_1_Txt_CapacityNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Formation_Team_1_Team_Hero_4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_1_Team_Hero_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_1_Team_Hero_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_1_Team_Hero_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Formation_Team_1_UMG_Common_Select_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_1_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Formation_Team_2_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Formation_Team_2_Team_Hero_4_Img_Decrease_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_2_Team_Hero_3_Img_Decrease_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_2_Team_Hero_1_Img_Decrease_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_2_Team_Hero_2_Img_Decrease_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_1_Team_Hero_4_Img_Decrease_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_1_Team_Hero_3_Img_Decrease_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_1_Team_Hero_1_Img_Decrease_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_1_Team_Hero_2_Img_Decrease_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    OverlaySwitchHandle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Team_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Filter_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Delete_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Formation_Team_2_Overlay_handle_RT_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_1_Overlay_handle_RT_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_AbyssTeam_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_AbyssTeam_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_AbyssTeam_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_AbyssTeam_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_AbyssTeam_Base:OnShow Please override this function on Controller")
end

function c_UMG_AbyssTeam_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_AbyssTeam_Base:OnHidden Please override this function on Controller")
end

function c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_1_Btn_Gem_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_1_Btn_Gem_OnClicked Please override this function on Controller")
end

function c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_1_Btn_Details_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_1_Btn_Details_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_2_Btn_Gem_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_2_Btn_Gem_OnClicked Please override this function on Controller")
end

function c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_2_Btn_Details_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_2_Btn_Details_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_AbyssTeam_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_AbyssTeam_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_AbyssTeam_Base:BindEvent_Filter_Group_WBP_Common_Reverse_Cell_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_AbyssTeam_Base:BindEvent_Filter_Group_WBP_Common_Reverse_Cell_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_1_Team_Hero_1_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_1_Team_Hero_1_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_1_Team_Hero_2_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_1_Team_Hero_2_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_1_Team_Hero_3_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_1_Team_Hero_3_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_1_Team_Hero_4_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_1_Team_Hero_4_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_2_Team_Hero_1_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_2_Team_Hero_1_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_2_Team_Hero_2_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_2_Team_Hero_2_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_2_Team_Hero_3_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_2_Team_Hero_3_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_2_Team_Hero_4_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_2_Team_Hero_4_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_1_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_1_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_2_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_2_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_AbyssTeam_Base:BindEvent_Btn_Delete_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_AbyssTeam_Base:BindEvent_Btn_Delete_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_AbyssTeam_Base:BindEvent_Btn_Filter_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_AbyssTeam_Base:BindEvent_Btn_Filter_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_AbyssTeam_Base:BindEvent_Btn_Begin_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_AbyssTeam_Base:BindEvent_Btn_Begin_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_AbyssTeam_Base:BindEvent_Btn_Char_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_AbyssTeam_Base:BindEvent_Btn_Char_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_AbyssTeam_Base:BindEvent_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_AbyssTeam_Base:BindEvent_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_AbyssTeam_Base:BindEvent_Filter_Group_WBP_Common_Filter_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_AbyssTeam_Base:BindEvent_Filter_Group_WBP_Common_Filter_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_AbyssTeam_Base:BindEvent_Filter_Group_WBP_Common_Sort_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_AbyssTeam_Base:BindEvent_Filter_Group_WBP_Common_Sort_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_1_Team_Hero_1_Btn_Reduce_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_1_Team_Hero_1_Btn_Reduce_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_1_Team_Hero_2_Btn_Reduce_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_1_Team_Hero_2_Btn_Reduce_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_1_Team_Hero_3_Btn_Reduce_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_1_Team_Hero_3_Btn_Reduce_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_1_Team_Hero_4_Btn_Reduce_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_1_Team_Hero_4_Btn_Reduce_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_2_Team_Hero_1_Btn_Reduce_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_2_Team_Hero_1_Btn_Reduce_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_2_Team_Hero_2_Btn_Reduce_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_2_Team_Hero_2_Btn_Reduce_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_2_Team_Hero_3_Btn_Reduce_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_2_Team_Hero_3_Btn_Reduce_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_2_Team_Hero_4_Btn_Reduce_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AbyssTeam_Base:BindEvent_Formation_Team_2_Team_Hero_4_Btn_Reduce_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_AbyssTeam_Base:BindEvent_BtnView_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AbyssTeam_Base:BindEvent_BtnView_OnClicked Please override this function on Controller")
end

function c_UMG_AbyssTeam_Base:BindEvent_BtnRT_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AbyssTeam_Base:BindEvent_BtnRT_OnClicked Please override this function on Controller")
end

function c_UMG_AbyssTeam_Base:BindEvent_BtnLT_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AbyssTeam_Base:BindEvent_BtnLT_OnClicked Please override this function on Controller")
end

function c_UMG_AbyssTeam_Base:BindEvent_Btn_Team_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_AbyssTeam_Base:BindEvent_Btn_Team_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_AbyssTeam_Base
