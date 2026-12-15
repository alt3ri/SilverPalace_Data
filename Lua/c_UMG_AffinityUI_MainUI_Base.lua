local c_UMG_AffinityUI_MainUI_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AffinityUI_MainUI_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_Character_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Character_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_AffinityUI_GiftGiving_Schedule_Item_V2_PB_Affinity_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_AffinityUI_GiftGiving_Schedule_Item2_V2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_NameReveal_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_SidePopup_ItemList_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Filter_Char_WBP_Common_Sort_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Filter_Char_WBP_Common_Sort_Txt_Option_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_SidePopup_CharTop_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_AffinityUI_GiftGiving_Schedule_Item2_V2_PB_Affinity_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_AffinityUI_GiftGiving_Schedule_Item_V2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Date_Panel_Normal_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Date_Panel_Coming_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Memory_Panel_Normal_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Memory_Panel_Coming_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Tab_Switch_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_UnLock_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ok_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_NameReveal_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_NameReveal_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Memory_Text_Soon_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Memory_Text_Coming_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Memory_Text_Normal_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Date_Text_Soon_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Date_Text_Coming_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Date_Text_Normal_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Name_Text_Affinity_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Name_PB_Affinity_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Name_SPTextBlock_Grade_Number_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Name_SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Ok_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RichText_NameReveal_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CharacterShow_Tab_UniFallView_TabL_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HB_Date_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_UMG_InputPrompt_Left_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_UMG_InputPrompt_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_Key_Console_L_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_Key_Console_L_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_UMG_InputPrompt_Right_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_UMG_InputPrompt_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_Key_Console_R_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_Key_Console_R_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Tab_Character_Mobile_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Name_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Character_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Character_Key_Console_Information_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Character_SPInputDevicePanel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_AffinityUI_MainUI_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_AffinityUI_MainUI_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_MainUI_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_AffinityUI_MainUI_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_MainUI_Base:OnShow Please override this function on Controller")
end

function c_UMG_AffinityUI_MainUI_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_MainUI_Base:OnHidden Please override this function on Controller")
end

function c_UMG_AffinityUI_MainUI_Base:BindEvent_UMG_Common_Top_Character_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_MainUI_Base:BindEvent_UMG_Common_Top_Character_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_AffinityUI_MainUI_Base:BindEvent_UMG_CharacterShow_Tab_UniFallView_TabL_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_MainUI_Base:BindEvent_UMG_CharacterShow_Tab_UniFallView_TabL_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_AffinityUI_MainUI_Base:BindEvent_UMG_CharacterShow_Tab_UniFallView_TabL_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_MainUI_Base:BindEvent_UMG_CharacterShow_Tab_UniFallView_TabL_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_AffinityUI_MainUI_Base:BindEvent_Btn_Invite_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_MainUI_Base:BindEvent_Btn_Invite_Btn_Click_OnClicked Please override this function on Controller")
end

function c_UMG_AffinityUI_MainUI_Base:BindEvent_Btn_Date_Btn_Normal_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_MainUI_Base:BindEvent_Btn_Date_Btn_Normal_OnClicked Please override this function on Controller")
end

function c_UMG_AffinityUI_MainUI_Base:BindEvent_Btn_Memory_Btn_Normal_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_MainUI_Base:BindEvent_Btn_Memory_Btn_Normal_OnClicked Please override this function on Controller")
end

function c_UMG_AffinityUI_MainUI_Base:BindEvent_UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Filter_Char_WBP_Common_Filter_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_MainUI_Base:BindEvent_UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Filter_Char_WBP_Common_Filter_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_AffinityUI_MainUI_Base:BindEvent_UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Filter_Char_WBP_Common_Sort_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_MainUI_Base:BindEvent_UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Filter_Char_WBP_Common_Sort_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_AffinityUI_MainUI_Base:BindEvent_UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Filter_Char_WBP_Common_Reverse_Cell_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_MainUI_Base:BindEvent_UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Filter_Char_WBP_Common_Reverse_Cell_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_AffinityUI_MainUI_Base:BindEvent_Btn_Gift_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_MainUI_Base:BindEvent_Btn_Gift_Btn_Click_OnClicked Please override this function on Controller")
end

function c_UMG_AffinityUI_MainUI_Base:BindEvent_Gift_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_MainUI_Base:BindEvent_Gift_Btn_Click_OnClicked Please override this function on Controller")
end

function c_UMG_AffinityUI_MainUI_Base:BindEvent_Come_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_MainUI_Base:BindEvent_Come_Btn_Click_OnClicked Please override this function on Controller")
end

function c_UMG_AffinityUI_MainUI_Base:BindEvent_UMG_Common_Top_Character_Btn_View_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_MainUI_Base:BindEvent_UMG_Common_Top_Character_Btn_View_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_AffinityUI_MainUI_Base:BindEvent_UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Btn_Close_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_MainUI_Base:BindEvent_UMG_SubModule_AffinityUI_ItemSelection_Panel_V2_Btn_Close_OnClicked Please override this function on Controller")
end

function c_UMG_AffinityUI_MainUI_Base:BindEvent_Btn_Ok_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_MainUI_Base:BindEvent_Btn_Ok_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_AffinityUI_MainUI_Base:BindEvent_UMG_Common_Tab_Character_Mobile_UMG_Common_Btn_CircleL_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_MainUI_Base:BindEvent_UMG_Common_Tab_Character_Mobile_UMG_Common_Btn_CircleL_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_AffinityUI_MainUI_Base:BindEvent_UMG_Common_Top_Character_UMG_Common_Btn_Information_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_MainUI_Base:BindEvent_UMG_Common_Top_Character_UMG_Common_Btn_Information_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_AffinityUI_MainUI_Base
