local c_UMG_DungeonLevelSelectUI_Main_V2_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_DungeonLevelSelectUI_Main_V2_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Size_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_UMG_BtnChallenge_Key_Console_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    LimitCountTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Shop_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_JeweledBtn_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_TextTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_TextProperty_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_TextDesc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_BoxEntry_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Dungeon_Right_EntryName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_EntryDesc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_BoxEnemy_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Dungeon_Right_TextEnemyTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_BoxReward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Dungeon_Right_TextRewardPreview_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_Panel_FristReward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Dungeon_Right_FirstRewardsTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_Panel_Reward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Dungeon_Right_RewardsTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_Txt_Select_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_UMG_Common_CurrencyCost_Text_Cost_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_UMG_Common_CurrencyCost_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Dungeon_Right_Overlay_level_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Dungeon_Right_TextRecommendLevel_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_UMG_BtnChallenge_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_UMG_BtnChallenge_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_TextDisChallengeDes_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_UMG_InputPrompt_1_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_Panel_Switch_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Dungeon_Right_Panel_Reward_Txt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Dungeon_Right_Panel_Select_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Dungeon_Right_UMG_Common_Quantity_HB_MaxBtn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Dungeon_Right_UMG_Common_Quantity_UMG_InputPromp_Add_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_UMG_Common_Quantity_UMG_InputPromp_Reduce_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_Panel_Quantity_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Dungeon_Right_UMG_Common_Quantity_Txt_Remaining_Attempts_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_UMG_Common_Quantity_Txt_Remaining_Attempts_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Dungeon_Right_Umg_MultipleReward_Text_Limited_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Dungeon_Right_Umg_MultipleReward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Dungeon_Right_BoxCost_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Dungeon_Right_Count_Tip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Dungeon_Right_Count_Tip_Text_Limit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_DungeonLevelSelectUI_Main_V2_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_DungeonLevelSelectUI_Main_V2_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_DungeonLevelSelectUI_Main_V2_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_DungeonLevelSelectUI_Main_V2_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_DungeonLevelSelectUI_Main_V2_Base:OnShow Please override this function on Controller")
end

function c_UMG_DungeonLevelSelectUI_Main_V2_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_DungeonLevelSelectUI_Main_V2_Base:OnHidden Please override this function on Controller")
end

function c_UMG_DungeonLevelSelectUI_Main_V2_Base:BindEvent_Btn_Shop_OnClicked()
  _SP.Logger.LogWarn("c_UMG_DungeonLevelSelectUI_Main_V2_Base:BindEvent_Btn_Shop_OnClicked Please override this function on Controller")
end

function c_UMG_DungeonLevelSelectUI_Main_V2_Base:BindEvent_UMG_Dungeon_Right_Btn_Switch_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_DungeonLevelSelectUI_Main_V2_Base:BindEvent_UMG_Dungeon_Right_Btn_Switch_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_DungeonLevelSelectUI_Main_V2_Base
