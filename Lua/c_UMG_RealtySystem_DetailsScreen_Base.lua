local c_UMG_RealtySystem_DetailsScreen_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RealtySystem_DetailsScreen_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Empty_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Empty_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_Landmark_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_Landmark_UMG_RS_Show_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_Landmark_UMG_RS_Show_PrimaryEstate_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_Landmark_UMG_RS_Show_Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_Landmark_UMG_RS_Show_Text_Property_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_Landmark_Notpurchased_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_Landmark_UMG_RS_Item_Attribute_UMG_Common_Label_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_Landmark_UMG_RS_Item_Require_UMG_Common_Label_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_Landmark_UMG_RS_Item_Price_Text_Price_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_Landmark_UMG_RS_Item_Price_Text_Price_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_RS_Details_Landmark_UMG_Tip_Purchase_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_Landmark_Purchased_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_Landmark_UMG_RS_PatrolReward_UMG_Common_Label_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Slot_PrimaryEstate_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_PrimaryEstate_UMG_RS_Show_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_PrimaryEstate_UMG_RS_Show_PrimaryEstate_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_PrimaryEstate_UMG_RS_Show_Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_PrimaryEstate_UMG_RS_Show_Text_Property_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_PrimaryEstate_Notpurchased_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Attribute_UMG_Common_Label_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Earnings_UMG_Common_Label_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Earnings_Text_YieldPerUnit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Require_UMG_Common_Label_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Price_Text_Price_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Price_Text_Price_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_RS_Details_PrimaryEstate_UMG_Tip_Purchase_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_PrimaryEstate_Purchased_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_NearbyEstate_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_NearbyEstate_UMG_RS_Show_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_NearbyEstate_UMG_RS_Show_PrimaryEstate_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_NearbyEstate_UMG_RS_Show_Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_NearbyEstate_UMG_RS_Show_Text_Property_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_NearbyEstate_Notpurchased_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_NearbyEstate_UMG_RS_Item_Attribute_UMG_Common_Label_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_NearbyEstate_UMG_RS_Item_Earnings_UMG_Common_Label_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_NearbyEstate_UMG_RS_Item_Earnings_Text_YieldPerUnit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_NearbyEstate_UMG_RS_Item_Require_UMG_Common_Label_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_NearbyEstate_UMG_RS_Item_Price_Text_Price_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_NearbyEstate_UMG_RS_Item_Price_Text_Price_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_RS_Details_NearbyEstate_UMG_Tip_Purchase_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_NearbyEstate_Purchased_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Previous_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Next_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_Landmark_UMG_RS_Item_Reward_UMG_Common_Label_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_Landmark_UMG_RS_PatrolTeam_UMG_Common_Label_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_PrimaryEstate_UMG_RS_StationedTeam_UMG_Common_Label_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_Landmark_UMG_RS_PatrolReward_UMG_Common_Label_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_IntelEstate_UMG_RS_Item_Earnings_1_Text_YieldPerUnit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_IntelEstate_UMG_RS_Item_Earnings_1_UMG_Common_Label_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_IntelEstate_Purchased_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_IntelEstate_SW_Btn_Notpurchased_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_RS_Details_IntelEstate_SW_Btn_Notpurchased_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_IntelEstate_UMG_Tip_Purchase_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_IntelEstate_UMG_RS_Item_Price_Text_Price_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_RS_Details_IntelEstate_UMG_RS_Item_Price_Text_Price_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_IntelEstate_UMG_RS_Item_Require_UMG_Common_Label_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_IntelEstate_UMG_RS_Item_Earnings_Text_YieldPerUnit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_IntelEstate_UMG_RS_Item_Attribute_UMG_Common_Label_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_IntelEstate_Notpurchased_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_IntelEstate_UMG_RS_Item_GetMethod_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_IntelEstate_UMG_RS_Item_Info_Text_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_IntelEstate_UMG_RS_Item_Info_Text_Progress_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_IntelEstate_UMG_RS_Item_Info_UMG_Common_Label_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_IntelEstate_NotFound_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_IntelEstate_UMG_RS_Show_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_IntelEstate_Root_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_NearbyEstate_UMG_RS_Item_Earnings_1_Text_YieldPerUnit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_NearbyEstate_UMG_RS_Item_Attribute_1_UMG_Common_Label_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_NearbyEstate_UMG_Tip_Purchase_Text_Limit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_PrimaryEstate_UMG_RS_StationedTeam_UMG_Common_Label_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_PrimaryEstate_Btn_LimitedText_Text_Limited_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_PrimaryEstate_Btn_LimitedText_WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_RS_Details_PrimaryEstate_Btn_Upgrade_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_PrimaryEstate_SW_Btn_Purchased_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_RS_Details_PrimaryEstate_SW_Btn_Purchased_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_PrimaryEstate_UMG_RS_Details_Currency_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_PrimaryEstate_UMG_RS_Details_Currency_Text_CurrencyNum_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_RS_Details_PrimaryEstate_UMG_RS_Details_Currency_Text_CurrencyNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Earnings_1_Text_YieldPerUnit_Max_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Earnings_1_Text_YieldPerUnit_Max_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Earnings_1_Text_YieldPerUnit_Next_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Earnings_1_Text_YieldPerUnit_Next_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Earnings_1_Text_YieldPerUnit_Now_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Earnings_1_Text_YieldPerUnit_Now_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Earnings_1_Text_YieldPerUnit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Earnings_1_SW_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Level_Max_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Level_Text_NextLevel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Level_Text_NextLevel_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Level_Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Level_NotMax_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_PrimaryEstate_UMG_RS_Show_Text_Level_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_Landmark_SW_Btn_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_RS_Details_Landmark_UMG_Tip_Patrol_Text_Limit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_Landmark_UMG_Tip_Patrol_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_Landmark_UMG_RS_PatrolTeam_Btn_Click_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_Landmark_UMG_RS_PatrolTeam_Text_Finished_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_Landmark_UMG_RS_PatrolTeam_Ol_Finished_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_Landmark_UMG_RS_PatrolTeam_Text_CD_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_Landmark_UMG_RS_PatrolTeam_ProgressBar_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_RS_Details_Landmark_UMG_RS_PatrolTeam_Ol_NotFinished_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_Landmark_UMG_RS_PatrolTeam_Ol_Content_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slot_IntelEstate_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_Landmark_UMG_RS_PatrolTeam_UMG_Common_Label_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_NearbyEstate_SW_Btn_Notpurchased_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_RS_Details_PrimaryEstate_SW_Btn_Notpurchased_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_RS_Details_Landmark_SW_Btn_Notpurchased_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_RS_Details_IntelEstate_Btn_Manage_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_IntelEstate_UMG_RS_Collect_Txt_Efficiency_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_IntelEstate_UMG_RS_Collect_Txt_Price_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_IntelEstate_UMG_RS_Collect_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_IntelEstate_Txt_Architecture_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_IntelEstate_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_IntelEstate_Txt_Character_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_IntelEstate_Txt_Character_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_IntelEstate_Txt_Character_Describe_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_IntelEstate_Txt_Character_Describe_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_Landmark_UMG_RS_Show_Btn_Location_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_Landmark_Btn_NotPurchasable_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_Landmark_Btn_Purchasable_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_Landmark_UMG_RS_PatrolTeam_UMG_Common_Label_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_Landmark_Btn_Dispatch_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_PrimaryEstate_UMG_RS_Show_Btn_Location_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_PrimaryEstate_Btn_NotPurchasable_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_PrimaryEstate_Btn_Purchasable_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_PrimaryEstate_Btn_Upgrade_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_NearbyEstate_UMG_RS_Show_Btn_Location_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_NearbyEstate_Btn_NotPurchasable_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_IntelEstate_UMG_RS_Show_Btn_Location_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_IntelEstate_Btn_NotPurchasable_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_IntelEstate_UMG_RS_StationedTeam_UMG_Common_Label_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_NearbyEstate_Btn_Purchasable_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_Landmark_UMG_RS_Item_Reward_UMG_Common_Label_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_IntelEstate_UMG_RS_Show_Text_Property_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_IntelEstate_Btn_Manage_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_IntelEstate_Btn_Purchasable_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_IntelEstate_UMG_RS_Show_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_IntelEstate_UMG_RS_Show_IntelEstate_Text_Property_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_IntelEstate_UMG_RS_Show_IntelEstate_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_IntelEstate_UMG_RS_Item_GetMethod_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_InteriorEstate_UMG_RS_Show_Btn_Location_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_InteriorEstate_UMG_RS_Item_Cohabitant_List_Text_CohabitantCountTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_InteriorEstate_UMG_RS_Item_Cohabitant_List_Panel_Purchase_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_InteriorEstate_Btn_GoHome_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_InteriorEstate_Btn_GoHome_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_InteriorEstate_Btn_Purchasable_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_InteriorEstate_Btn_Purchasable_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_InteriorEstate_UMG_Tip_Purchase_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_InteriorEstate_UMG_RS_Item_Price_Text_Price_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_RS_Details_InteriorEstate_UMG_RS_Item_Price_Text_Price_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_InteriorEstate_UMG_RS_Item_Price_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_InteriorEstate_UMG_RS_Item_Requirement_Text_Requirement_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_InteriorEstate_UMG_RS_Item_Requirement_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_InteriorEstate_UMG_RS_Item_Reward_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_InteriorEstate_UMG_RS_Item_Reward_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_InteriorEstate_UMG_RS_Item_Reward_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_InteriorEstate_UMG_RS_Item_StewardSkills_List_Text_SkillNum_Purchase_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_InteriorEstate_UMG_RS_Item_StewardSkills_List_Text_SkillNum_NotPurchase_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_InteriorEstate_UMG_RS_Item_StewardSkills_List_SW_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_RS_Details_InteriorEstate_UMG_RS_Item_StewardSkills_List_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Slot_InteriorEstate_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_IntelEstate_UMG_RS_Item_Price_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_NearbyEstate_UMG_RS_Item_Price_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Price_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_InteriorEstate_UMG_RS_Item_Cohabitant_List_Text_CohabitantCount_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_Landmark_UMG_RS_Item_Price_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_Landmark_UMG_Tip_Purchase_Text_Limit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Level_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Earnings_1_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_NearbyEstate_UMG_RS_Item_Earnings_1_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_IntelEstate_UMG_RS_Item_Earnings_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_InteriorEstate_Notpurchased_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_InteriorEstate_Purchased_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_InteriorEstate_UMG_RS_Show_SW_Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_InteriorEstate_UMG_RS_Show_SW_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_RS_Details_InteriorEstate_UMG_RS_Show_Icon_Realty_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_InteriorEstate_UMG_RS_Show_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_InteriorEstate_UMG_RS_Show_Text_Property_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Earnings_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_NearbyEstate_UMG_RS_Item_Earnings_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_InteriorEstate_UMG_RS_Item_Requirement_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_InteriorEstate_UMG_RS_Item_StewardSkills_List_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_InteriorEstate_UMG_RS_Item_Reward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_Landmark_UMG_RS_Item_Reward_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_IntelEstate_UMG_RS_Desc_Text_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_IntelEstate_UMG_RS_Desc_Text_1_Text_Deso_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_IntelEstate_UMG_RS_Item_Requirement_Text_Requirement_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_IntelEstate_UMG_RS_Item_Requirement_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_IntelEstate_UMG_RS_Desc_Text_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_IntelEstate_UMG_RS_Desc_Text_Text_Deso_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_InteriorEstate_UMG_Tip_Purchase_Text_Limit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_Landmark_UMG_RS_PatrolReward_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_InteriorEstate_UMG_Tip_Purchase_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_InteriorEstate_UMG_Tip_Purchase_1_Text_Limit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_InteriorEstate_UMG_RS_Item_Cohabitant_List_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Details_InteriorEstate_UMG_RS_Item_Cohabitant_List_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Details_Landmark_UMG_RS_PatrolReward_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_RealtySystem_DetailsScreen_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_RealtySystem_DetailsScreen_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen_Base:OnShow Please override this function on Controller")
end

function c_UMG_RealtySystem_DetailsScreen_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen_Base:OnHidden Please override this function on Controller")
end

function c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_Common_Currency_Cell_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_Common_Currency_Cell_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_Landmark_UMG_RS_PatrolTeam_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_Landmark_UMG_RS_PatrolTeam_Btn_Click_OnClicked Please override this function on Controller")
end

function c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_Landmark_Btn_1_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_Landmark_Btn_1_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_Landmark_Btn_2_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_Landmark_Btn_2_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_Landmark_Btn_3_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_Landmark_Btn_3_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_PrimaryEstate_Btn_1_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_PrimaryEstate_Btn_1_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_PrimaryEstate_Btn_2_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_PrimaryEstate_Btn_2_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_NearbyEstate_Btn_1_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_NearbyEstate_Btn_1_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_NearbyEstate_Btn_2_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_NearbyEstate_Btn_2_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_Btn_Previous_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_Btn_Previous_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_Btn_Next_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_Btn_Next_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_Landmark_UMG_RS_Show_Btn_Location_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_Landmark_UMG_RS_Show_Btn_Location_Btn_Click_OnClicked Please override this function on Controller")
end

function c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_Landmark_Btn_NotPurchasable_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_Landmark_Btn_NotPurchasable_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_Landmark_Btn_Purchasable_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_Landmark_Btn_Purchasable_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_Landmark_Btn_Dispatch_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_Landmark_Btn_Dispatch_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_PrimaryEstate_UMG_RS_Show_Btn_Location_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_PrimaryEstate_UMG_RS_Show_Btn_Location_Btn_Click_OnClicked Please override this function on Controller")
end

function c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_PrimaryEstate_Btn_NotPurchasable_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_PrimaryEstate_Btn_NotPurchasable_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_PrimaryEstate_Btn_Purchasable_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_PrimaryEstate_Btn_Purchasable_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_PrimaryEstate_Btn_Upgrade_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_PrimaryEstate_Btn_Upgrade_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_NearbyEstate_UMG_RS_Show_Btn_Location_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_NearbyEstate_UMG_RS_Show_Btn_Location_Btn_Click_OnClicked Please override this function on Controller")
end

function c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_NearbyEstate_Btn_NotPurchasable_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_NearbyEstate_Btn_NotPurchasable_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_NearbyEstate_Btn_Purchasable_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_NearbyEstate_Btn_Purchasable_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_IntelEstate_UMG_RS_Show_Btn_Location_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_IntelEstate_UMG_RS_Show_Btn_Location_Btn_Click_OnClicked Please override this function on Controller")
end

function c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_IntelEstate_Btn_NotPurchasable_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_IntelEstate_Btn_NotPurchasable_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_IntelEstate_Btn_Purchasable_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_IntelEstate_Btn_Purchasable_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_IntelEstate_Btn_Manage_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_IntelEstate_Btn_Manage_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_InteriorEstate_UMG_RS_Show_Btn_Location_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_InteriorEstate_UMG_RS_Show_Btn_Location_Btn_Click_OnClicked Please override this function on Controller")
end

function c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_InteriorEstate_Btn_GoHome_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_InteriorEstate_Btn_GoHome_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_InteriorEstate_Btn_Purchasable_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen_Base:BindEvent_UMG_RS_Details_InteriorEstate_Btn_Purchasable_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_RealtySystem_DetailsScreen_Base
