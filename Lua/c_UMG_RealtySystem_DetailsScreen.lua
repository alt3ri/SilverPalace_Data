local c_UMG_RealtySystem_DetailsScreen = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local EstateContextBase = require("Module/CommonSubModule/SubModule_RealtySystem/Details/Handler/EstateContextBase")
local NearbyEstateContext = require("Module/CommonSubModule/SubModule_RealtySystem/Details/Handler/NearbyEstateContext")
local PrimaryEstateContext = require("Module/CommonSubModule/SubModule_RealtySystem/Details/Handler/PrimaryEstateContext")
local LandmarkContext = require("Module/CommonSubModule/SubModule_RealtySystem/Details/Handler/LandmarkContext")
local IntelEstateContext = require("Module/CommonSubModule/SubModule_RealtySystem/Details/Handler/IntelEstateContext")
local InteriorEstateContext = require("Module/CommonSubModule/SubModule_RealtySystem/Details/Handler/InteriorEstateContext")

function c_UMG_RealtySystem_DetailsScreen:OnInitialize()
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
  self.CurZoneID = 0
  self.CurBlockID = 0
  self.CurCentralState = 0
  self.CurSurroundID = 0
  self.RealtySystemModule = self:GetOtherSubModule("RealtySystem")
  self.HouseModule = self:GetOtherSubModule("House")
  self.IntelCenterModule = self:GetOtherSubModule("IntelCenter")
  self.RealtyPatrolSystem = self.RealtySystemModule:GetSubModuleSystem("RealtyPatrol")
  self.RealtyMainUISystem = self.RealtySystemModule:GetSubModuleSystem("RealtyMainUI")
  self.RealtyDetailSystem = self.RealtySystemModule:GetSubModuleSystem("RealtyDetail")
  self.NavModule = self:GetOtherSubModule("NavigationSubModule")
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.TempSurroundTrackState = {}
  if self.PlayerDetailDataModule ~= nil then
    self.ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  end
  self.GlobalTimeSystemCPP = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPGlobalTimeSystemSubFlow.StaticClass())
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.HeadIconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName .. "_Head")
  self._CurExpectedHeadIconPath = ""
  self.CurrencyType = self.HouseModule.SubModuleConfig.DefaultHousePriceMoneyType
  self.CurrencyCountHandle = nil
  self:RegisterCurrencyDelegate()
  self.CustomView_BtnBindList = {}
  self.BottomCentralRequireAttr_BindList = {}
  self.BottomLandmarkRequireAttr_BindList = {}
  self.BottomIntelRequireAttr_BindList = {}
  self.InitCustomView_ListBindID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CustomView.BP_OnEntryInitialized, self, self.RefreshCustomView_List)
  self.ReleaseCustomView_ListBindID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CustomView.BP_OnEntryReleased, self, self.ReleasedCustomView_List)
  self.FinishedCustomView_ListBindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.CustomView.BP_OnListInitFinished, self, self.FinishedCustomView_List)
  self.CenterSlotHandle = nil
  self:InitCenterSlot()
  self.CurTrackID = 0
  self.EstateHandlers = {
    [_SP.CommonEnumType.EnmHouseType.Surround] = NearbyEstateContext.New(self),
    [_SP.CommonEnumType.EnmHouseType.Central] = PrimaryEstateContext.New(self),
    [_SP.CommonEnumType.EnmHouseType.LandMark] = LandmarkContext.New(self),
    [_SP.CommonEnumType.EnmHouseType.Intel] = IntelEstateContext.New(self),
    [_SP.CommonEnumType.EnmHouseType.Interior] = InteriorEstateContext.New(self)
  }
  for _, handler in pairs(self.EstateHandlers) do
    handler:OnInit()
  end
  self.RefreshBottomViewFuncTable = {
    [_SP.CommonEnumType.EnmHouseType.Central] = self.RefreshBottomCentralView,
    [_SP.CommonEnumType.EnmHouseType.LandMark] = self.RefreshBottomLandmarkView,
    [_SP.CommonEnumType.EnmHouseType.Surround] = self.RefreshBottomSuburbView,
    [_SP.CommonEnumType.EnmHouseType.Intel] = self.RefreshBottomIntelView,
    [_SP.CommonEnumType.EnmHouseType.Interior] = self.RefreshBottomInteriorView
  }
  self.LevelUpDelegateID = self.HouseModule:RegisterHouseV2LevelUpDelegate(self, self.OnHouseLevelUp_Primary)
  self:InitTransText()
end

function c_UMG_RealtySystem_DetailsScreen:OnHouseLevelUp_Primary(HouseID)
  local CurTab = self.CustomViewTabList and self.CustomViewTabList[self.CurSelectCustomViewIndex]
  if not CurTab or CurTab.HouseType ~= _SP.CommonEnumType.EnmHouseType.Central or CurTab.HouseID ~= HouseID then
    return
  end
  local handler = self.EstateHandlers and self.EstateHandlers[_SP.CommonEnumType.EnmHouseType.Central]
  if handler then
    handler:UpdatePurchased(HouseID)
  end
  if self.WidgetBP.UMG_RS_Details_PrimaryEstate then
    local args = {
      WidgetBP = self.WidgetBP.UMG_RS_Details_PrimaryEstate,
      AnimationName = "LV_Up",
      AnimationParams = {
        PlayMode = UE.EUMGSequencePlayMode.Forward
      }
    }
    self:PlayUserWidgetAnimation(args)
    self:PlayUserWidgetAnimation({
      WidgetBP = self.WidgetBP.UMG_RS_Details_PrimaryEstate.UMG_RS_Item_Level,
      AnimationName = "Level_up",
      AnimationParams = {
        PlayMode = UE.EUMGSequencePlayMode.Forward
      }
    })
    self:PlayUserWidgetAnimation({
      WidgetBP = self.WidgetBP.UMG_RS_Details_PrimaryEstate.UMG_RS_Item_Earnings_1,
      AnimationName = "Level_up",
      AnimationParams = {
        PlayMode = UE.EUMGSequencePlayMode.Forward
      }
    })
  end
end

function c_UMG_RealtySystem_DetailsScreen:OnUnInitialize()
  if self.IconLoader ~= nil then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if nil ~= self.HeadIconLoader then
    self.HeadIconLoader:UnInitializeIconLoader()
    self.HeadIconLoader = nil
  end
  self.RealtyPatrolSystem = nil
  self.PlayerDetailDataModule = nil
  self.GlobalTimeSystemCPP = nil
  self.RealtyMainUISystem = nil
  self.NavModule = nil
  self:UnRegisterCurrencyDelegate()
  self.CurrencyType = nil
  if self.LevelUpDelegateID and self.HouseModule then
    self.HouseModule:UnRegisterHouseV2LevelUpDelegate(self.LevelUpDelegateID)
    self.LevelUpDelegateID = nil
  end
  if self.InitCustomView_ListBindID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.InitCustomView_ListBindID)
    self.InitCustomView_ListBindID = nil
  end
  if self.ReleaseCustomView_ListBindID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ReleaseCustomView_ListBindID)
    self.ReleaseCustomView_ListBindID = nil
  end
  if self.FinishedCustomView_ListBindID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.FinishedCustomView_ListBindID)
    self.FinishedCustomView_ListBindID = nil
  end
  for _, value in pairs(self.CustomView_BtnBindList) do
    if value then
      _SP.DelegateEntry:UnRegisterCppDelegate(value)
    end
  end
  self.CustomView_BtnBindList = nil
  if self.BottomCentralRequireAttr_BindList then
    for _, bindInfo in pairs(self.BottomCentralRequireAttr_BindList) do
      if bindInfo then
        if bindInfo.InitBindID then
          _SP.DelegateEntry:UnRegisterCppDelegate(bindInfo.InitBindID)
        end
        if bindInfo.ReleaseBindID then
          _SP.DelegateEntry:UnRegisterCppDelegate(bindInfo.ReleaseBindID)
        end
      end
    end
    self.BottomCentralRequireAttr_BindList = nil
  end
  if self.BottomLandmarkRequireAttr_BindList then
    for _, bindInfo in pairs(self.BottomLandmarkRequireAttr_BindList) do
      if bindInfo then
        if bindInfo.InitBindID then
          _SP.DelegateEntry:UnRegisterCppDelegate(bindInfo.InitBindID)
        end
        if bindInfo.ReleaseBindID then
          _SP.DelegateEntry:UnRegisterCppDelegate(bindInfo.ReleaseBindID)
        end
      end
    end
    self.BottomLandmarkRequireAttr_BindList = nil
  end
  if self.BottomIntelRequireAttr_BindList then
    for _, bindInfo in pairs(self.BottomIntelRequireAttr_BindList) do
      if bindInfo then
        if bindInfo.InitBindID then
          _SP.DelegateEntry:UnRegisterCppDelegate(bindInfo.InitBindID)
        end
        if bindInfo.ReleaseBindID then
          _SP.DelegateEntry:UnRegisterCppDelegate(bindInfo.ReleaseBindID)
        end
      end
    end
    self.BottomIntelRequireAttr_BindList = nil
  end
  self.BottomCentralRequireList = nil
  self.BottomLandmarkRequireList = nil
  self.BottomIntelRequireList = nil
  if self.CenterSlotHandle then
    self.CenterSlotHandle:ReleaseAll()
    self.CenterSlotHandle = nil
  end
  self.CurTrackID = 0
  if self.EstateHandlers then
    for _, handler in pairs(self.EstateHandlers) do
      handler:OnUnInit()
    end
    self.EstateHandlers = nil
  end
  self.CurrentHandler = nil
  self.CurZoneID = 0
  self.CurBlockID = 0
  self.CurCentralState = 0
  self.CurSurroundID = 0
  self.RefreshBottomViewFuncTable = nil
end

function c_UMG_RealtySystem_DetailsScreen:OnCoreTick(DeltaTime)
  if self.TimerEvent then
    self.TimerEvent:TickEvent(DeltaTime)
  end
end

function c_UMG_RealtySystem_DetailsScreen:OnShow()
  self.CenterSlotWidgetList = {}
  self:HandleTopContext_OnShow()
  self:HandleBottomContext_OnShow()
  self:RefreshCenterSlot()
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  if self.TimerEvent then
    self.TimerEvent:UnBind()
    self.TimerEvent:Reset()
    self.TimerEvent = nil
  end
  self.TimerEvent = _SP.DeclarationUtil.LuaTimerEvent()
  self.TimerEvent:Bind(self, self.UpdateTime)
  self.HouseStateChangeBindID = self.HouseModule:RegisterHouseV2ChangeStateDelegate(self, self.OnHouseV2StateChange)
  self.HouseFinishChangeBindID = self.HouseModule:RegisterDispatchFinishedDelegate(self, self.OnHouseFinishStateChange)
  self.DispatchChangedID = self.HouseModule:RegisterOnDispatchChanged(self, self.OnDispatchChangedFunc)
  self.UpgradeHandleID = self.HouseModule:RegisterHouseV2LevelUpDelegate(self, self.OnHouseLevelUp)
  self.OnCameraMoveStartDeleID = self.HouseModule:RegisterCameraMoveStartedDelegate(self, self.OnCameraMoveStarted)
  self.OnCameraMoveFinishedDeleID = self.HouseModule:RegisterCameraMoveFinishedDelegate(self, self.OnCameraMoveFinished)
  self.OnIncomeChangeDeleID = self.HouseModule:RegisterHouseV2ClaimIncomeDelegate(self, self.OnHouseIncomeChange)
  local HomesteadButlerModule = self:_GetHomesteadButlerModule()
  if HomesteadButlerModule then
    self.OnHouseButlerInfoDeleID = HomesteadButlerModule:RegisterOnHouseButlerInfoDelegate(self, self.OnHouseButlerInfoChanged)
    self.OnHouseResidentDeleID = HomesteadButlerModule:RegisterOnHouseResidentDelegate(self, self.OnHouseResidentChanged)
  end
  self:InitDeviceHandle()
  if self.EstateHandlers then
    for _, handler in pairs(self.EstateHandlers) do
      handler:OnShow()
    end
  end
  self:ShowOverlay_SlotContext()
  if self.CustomViewTabList and self.CurSelectCustomViewIndex then
    local CurrentHouseData = self.CustomViewTabList[self.CurSelectCustomViewIndex]
    if CurrentHouseData and CurrentHouseData.HouseID then
      local CurrentHouseId = CurrentHouseData.HouseID
      self.HouseModule:MoveCameraFromZoneToHouse(self.CurZoneID, CurrentHouseId)
    else
      _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen:OnShow - CurrentHouseData is nil or invalid, index: %s", self.CurSelectCustomViewIndex)
    end
  else
    _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen:OnShow - CustomViewTabList or CurSelectCustomViewIndex is invalid")
  end
end

function c_UMG_RealtySystem_DetailsScreen:OnHidden()
  self:HandleTopContext_OnHidden()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  if self.TimerEvent then
    self.TimerEvent:UnBind()
    self.TimerEvent:Reset()
    self.TimerEvent = nil
  end
  if self.HouseStateChangeBindID then
    self.HouseModule:UnRegisterHouseV2ChangeStateDelegate(self.HouseStateChangeBindID)
    self.HouseStateChangeBindID = nil
  end
  if self.HouseFinishChangeBindID then
    self.HouseModule:UnRegisterDispatchFinishedDelegate(self.HouseFinishChangeBindID)
    self.HouseFinishChangeBindID = nil
  end
  if self.DispatchChangedID then
    self.HouseModule:UnRegisterOnDispatchChanged(self.DispatchChangedID)
    self.DispatchChangedID = nil
  end
  if self.UpgradeHandleID then
    self.HouseModule:UnRegisterHouseV2LevelUpDelegate(self.UpgradeHandleID)
    self.UpgradeHandleID = nil
  end
  if self.OnCameraMoveStartDeleID then
    self.HouseModule:UnRegisterCameraMoveStartedDelegate(self.OnCameraMoveStartDeleID)
    self.OnCameraMoveStartDeleID = nil
  end
  if self.OnCameraMoveFinishedDeleID then
    self.HouseModule:UnRegisterCameraMoveFinishedDelegate(self.OnCameraMoveFinishedDeleID)
    self.OnCameraMoveFinishedDeleID = nil
  end
  if self.OnIncomeChangeDeleID then
    self.HouseModule:UnRegisterHouseV2ClaimIncomeDelegate(self.OnIncomeChangeDeleID)
    self.OnIncomeChangeDeleID = nil
  end
  if self.OnHouseButlerInfoDeleID then
    local HomesteadButlerModule = self:_GetHomesteadButlerModule()
    if HomesteadButlerModule then
      HomesteadButlerModule:UnRegisterOnHouseButlerInfoDelegate(self.OnHouseButlerInfoDeleID)
      self.OnHouseButlerInfoDeleID = nil
    end
  end
  if self.CustomView_BtnBindList then
    for _, bindID in pairs(self.CustomView_BtnBindList) do
      if bindID then
        _SP.DelegateEntry:UnRegisterCppDelegate(bindID)
      end
    end
    self.CustomView_BtnBindList = {}
  end
  if self.CenterSlotHandle then
    for _, EachControllerID in pairs(self.CenterSlotWidgetList) do
      self.CenterSlotHandle:DestroyWidget(EachControllerID)
    end
  end
  self.CenterSlotWidgetList = nil
  if self.EstateHandlers then
    for _, handler in pairs(self.EstateHandlers) do
      handler:OnHidden()
    end
  end
  self:HandleBottomContext_OnHidden()
  self:UnInitDeviceHandle()
  self.HouseDispatch = nil
end

function c_UMG_RealtySystem_DetailsScreen:OnCameraMoveStarted()
  self.WidgetBP.CP_Legend:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_RealtySystem_DetailsScreen:OnCameraMoveFinished()
  self.WidgetBP.CP_Legend:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  if self.ParentSubModule and self.ParentSubModule._constructTransitionID and self.ParentSubModule.EndConstructTransition then
    self.ParentSubModule:EndConstructTransition("DetailCameraMoveFinished")
  end
end

function c_UMG_RealtySystem_DetailsScreen:OnHouseIncomeChange()
  if not self.WidgetBP then
    return
  end
  self:ShowOverlay_SlotContext()
end

function c_UMG_RealtySystem_DetailsScreen:OnHouseV2StateChange(InHouseId, NewHouseState)
  if not self.WidgetBP then
    return
  end
  self:UpdateAllBottomBtn()
  self:RefreshCenterSlot()
  self:ShowOverlay_SlotContext()
  if NewHouseState == UE.ESPHouseItemState.ToBeOpened or NewHouseState == UE.ESPHouseItemState.Opening then
    self.ParentSubModule:OpenCommonPopup(self.ParentSubModule.SubModuleConfig.ECommonPopupType.PurchaseSuccess, InHouseId)
  end
end

function c_UMG_RealtySystem_DetailsScreen:OnHouseFinishStateChange()
  self:UpdateBottomAndSlotContext()
end

function c_UMG_RealtySystem_DetailsScreen:OnDispatchChangedFunc(HouseInfo)
  self:UpdateBottomAndSlotContext()
end

function c_UMG_RealtySystem_DetailsScreen:OnHouseButlerInfoChanged()
  self:UpdateBottomAndSlotContext()
end

function c_UMG_RealtySystem_DetailsScreen:OnHouseResidentChanged(HouseId, CharacterIdList, ButlerCharacterId)
  self:UpdateGoHomeBtnState(HouseId)
end

function c_UMG_RealtySystem_DetailsScreen:UpdateBottomAndSlotContext()
  if not self.WidgetBP then
    return
  end
  self:BuildCustomViewTabListData()
  self:UpdateAllBottomBtn()
  self:ShowOverlay_SlotContext()
end

function c_UMG_RealtySystem_DetailsScreen:UpdateAllBottomBtn()
  local AllNum = self.WidgetBP.CustomView:GetEntryListNum()
  for i = 1, AllNum do
    local Widget = self.WidgetBP.CustomView:GetEntryWidgetFromItem(i - 1)
    if Widget then
      local TabInfo = self.CustomViewTabList[i]
      self.RefreshBottomViewFuncTable[TabInfo.HouseType](self, TabInfo, Widget)
    end
  end
end

function c_UMG_RealtySystem_DetailsScreen:UpdateGoHomeBtnState(HouseId)
  local TabInfo = self.CustomViewTabList and self.CustomViewTabList[self.CurSelectCustomViewIndex]
  if not (self.WidgetBP and TabInfo) or TabInfo.HouseID ~= HouseId then
    return
  end
  local UMG_RS_Details_InteriorEstate = self.WidgetBP.UMG_RS_Details_InteriorEstate
  local bGoHomeBtnEnabled = self.HouseModule:CanTeleportToHouseInterior(HouseId)
  UMG_RS_Details_InteriorEstate.Btn_GoHome:SetIsEnabled(bGoHomeBtnEnabled)
end

function c_UMG_RealtySystem_DetailsScreen:OnHouseLevelUp()
  self:ShowOverlay_SlotContext()
end

function c_UMG_RealtySystem_DetailsScreen:SetCurrentZoneAndBlockID(ZoneID, BlockID, IsJump)
  self.CurZoneID = ZoneID
  self.CurBlockID = BlockID
  self.IsJump = IsJump
end

function c_UMG_RealtySystem_DetailsScreen:HandleTopContext_OnShow()
  local TopBarBranding = self.RealtySystemModule.SubModuleConfig.TopBarBranding
  self.WidgetBP.UMG_Common_Top.WBP_Common_Title:WBPSetText_Title(_SP.MultiLanguageManager:GetLanguageTransData(TopBarBranding.TitleLocID))
  self.WidgetBP.UMG_Common_Top.WBP_Common_Title:WBPSetTitleVisable(true)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", self.RealtySystemModule.SubModuleConfig.LocID.DetailSubTitle)
  if self.IconLoader and TopBarBranding.IconPath then
    self.IconLoader:LoadIcon(TopBarBranding.IconPath, self, self.OnLoadIcon, self.RealtySystemModule.SubModuleConfig.LoadIconType.SysTitleIcon)
  end
  self.WidgetBP.UMG_Common_Top.WBP_Common_Btn_CloseGroup:WBPSetType_Static(1)
  self:RefreshTopCurrencyCell()
  self.WidgetBP.UMG_Common_Rule_Cell:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1011400005))
end

function c_UMG_RealtySystem_DetailsScreen:HandleTopContext_OnHidden()
end

function c_UMG_RealtySystem_DetailsScreen:OnUpdataCurCoin(CurCoinNum, LastCoinNum, MoneyType)
  local CurCoinText = self.HouseModule:FormatNumber(CurCoinNum)
  self.WidgetBP.UMG_Common_Currency_Cell:WBPSetText(CurCoinText)
  local CurTab = self.CustomViewTabList and self.CustomViewTabList[self.CurSelectCustomViewIndex]
  if CurTab and CurTab.HouseType == _SP.CommonEnumType.EnmHouseType.Central then
    local HouseV2Data = self.HouseModule:GetHouseV2Data(CurTab.HouseID)
    if HouseV2Data and HouseV2Data:IsOpening() then
      local handler = self.EstateHandlers and self.EstateHandlers[_SP.CommonEnumType.EnmHouseType.Central]
      if handler then
        handler:_RefreshCurrencyColor(CurTab.HouseID, HouseV2Data)
      end
    end
  end
end

function c_UMG_RealtySystem_DetailsScreen:BindEvent_UMG_Common_Currency_Cell_ButtonClickedEvent()
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    return
  end
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local ItemListIds = {}
  if self.CurrencyType ~= nil then
    ItemListIds[#ItemListIds + 1] = self:GetOtherSubModule("ItemTableReader"):GetMoneyItemID(self.CurrencyType)
  end
  local args = {ItemListIds = ItemListIds, CurClickIndex = 1}
  PopupSystem:OnShowPropsTips(args)
end

function c_UMG_RealtySystem_DetailsScreen:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  if self.IsJump then
    self.ParentSubModule:ExitBothMainAndDetail()
    return
  end
  if not self.CustomViewTabList or not self.CurSelectCustomViewIndex then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent not self.CustomViewTabList or not self.CurSelectCustomViewIndex")
    return
  end
  local CurrentHouseData = self.CustomViewTabList[self.CurSelectCustomViewIndex]
  if not CurrentHouseData then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent not CurrentHouseData self.CurSelectCustomViewIndex: %s", self.CurSelectCustomViewIndex)
    return
  end
  local CurrentHouseID = CurrentHouseData.HouseID
  self.HouseModule:MoveCameraFromHouseToZone(CurrentHouseID, self.CurZoneID)
  self.ParentSubModule:ExitDetail(self.CurZoneID)
end

function c_UMG_RealtySystem_DetailsScreen:BindEvent_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_ButtonClickedEvent()
  local FeatureKey = "HouseDetailRule"
  local FeatrueInfoModule = self:GetOtherSubModule("FeatureInfo")
  if FeatrueInfoModule then
    FeatrueInfoModule:ShowFeatureInfo(FeatureKey)
  end
end

function c_UMG_RealtySystem_DetailsScreen:HandleBottomContext_OnShow()
  local EntryList, CustomViewIndex = self:BuildCustomViewTabListData()
  self.CurSelectCustomViewIndex = CustomViewIndex
  self.WidgetBP.CustomView:SetEntryList(EntryList)
  self.WidgetBP.CustomView:BP_SetSelectedItem(self.CurSelectCustomViewIndex - 1)
  self.WidgetBP.CustomView:BP_ScrollItemIntoTop(self.CurSelectCustomViewIndex - 1)
  _SP.Logger.Log("c_UMG_RealtySystem_DetailsScreen:HandleBottomContext_OnShow " .. tostring(self.CurSelectCustomViewIndex))
end

function c_UMG_RealtySystem_DetailsScreen:BuildCustomViewTabListData()
  self.CustomViewTabList = {}
  local EntryList = {}
  local ZoneTable = self.HouseModule:GetCurrentZoneBlockListConst(self.CurZoneID)
  local BlockData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseBlock)
  local HouseData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseTable)
  local CustomViewIndex = 1
  local SortedZoneTable = {}
  for Index, BlockID in ipairs(ZoneTable) do
    local BlockInfo = BlockData[BlockID]
    local HouseOrder = BlockInfo and tonumber(BlockInfo.HouseOrder)
    SortedZoneTable[#SortedZoneTable + 1] = {
      BlockID = BlockID,
      HouseOrder = HouseOrder,
      HasValidHouseOrder = nil ~= HouseOrder and HouseOrder >= 0,
      OriginalIndex = Index
    }
  end
  table.sort(SortedZoneTable, function(Left, Right)
    if Left.HasValidHouseOrder ~= Right.HasValidHouseOrder then
      return Left.HasValidHouseOrder
    end
    if Left.HasValidHouseOrder and Left.HouseOrder ~= Right.HouseOrder then
      return Left.HouseOrder < Right.HouseOrder
    end
    if Left.BlockID ~= Right.BlockID then
      return Left.BlockID < Right.BlockID
    end
    return Left.OriginalIndex < Right.OriginalIndex
  end)
  for _, SortedBlockInfo in ipairs(SortedZoneTable) do
    local BlockID = SortedBlockInfo.BlockID
    local BlockInfo = BlockData[BlockID]
    if BlockInfo then
      local HouseList = BlockInfo.HouseGroup
      local bIsGroup = 1 ~= #HouseList
      local HouseID = HouseList[1] or 0
      local HouseInfo = HouseData[HouseID]
      local HouseType = HouseInfo.HouseType
      local NeedShow = true
      local WidgetType = self.RealtySystemModule.SubModuleConfig.HouseTypeToWidgetType[HouseType]
      local HouseState = self.HouseModule:GetHouseV2State(HouseID)
      table.insert(EntryList, WidgetType)
      self.CustomViewTabList[#self.CustomViewTabList + 1] = {
        HouseID = HouseID,
        bIsGroup = bIsGroup,
        BlockID = BlockID,
        WidgetType = WidgetType,
        HouseType = HouseType,
        HouseList = HouseList,
        HouseState = HouseState
      }
      if BlockID == self.CurBlockID then
        CustomViewIndex = #self.CustomViewTabList
      end
    else
      _SP.Logger.LogError("c_UMG_RealtySystem_DetailsScreen:BuildCustomViewTabListData BlockID " .. BlockID .. " has no config in C_HouseBlock")
    end
  end
  return EntryList, CustomViewIndex
end

function c_UMG_RealtySystem_DetailsScreen:HandleBottomContext_OnHidden()
  self.PrevSelectCustomViewIndex = nil
  self.CurSelectCustomViewIndex = nil
  self.CustomViewTabList = nil
end

function c_UMG_RealtySystem_DetailsScreen:RefreshCustomView_List(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  local TabInfo = self.CustomViewTabList[LuaIndex]
  if not TabInfo then
    _SP.Logger.LogError("c_UMG_RealtySystem_DetailsScreen:RefreshCustomView_List TabInfo is nil")
    return
  end
  local HouseType = TabInfo.HouseType
  self.RefreshBottomViewFuncTable[HouseType](self, TabInfo, Widget)
  if self.CustomView_BtnBindList[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CustomView_BtnBindList[LuaIndex])
  end
  self.CustomView_BtnBindList[LuaIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.CustomViewClickedEvent, LuaIndex)
  self:SetWidgetFocusVisibility(LuaIndex, Widget, HouseType)
end

function c_UMG_RealtySystem_DetailsScreen:SetWidgetFocusVisibility(LuaIndex, Widget, HouseType)
  local bSelected = LuaIndex == self.CurSelectCustomViewIndex
  local bUnSelected = LuaIndex == self.PrevSelectCustomViewIndex
  local Visibility = bSelected and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  Widget.Panel_Select:SetVisibility(Visibility)
  local SelectAnim = Widget.Select
  if not SelectAnim then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen:SetWidgetFocusVisibility SelectAnim is nil, HouseType=%s, LuaIndex=%s", tostring(HouseType), tostring(LuaIndex))
  end
  if bSelected then
    if SelectAnim then
      Widget:PlayAnimation(SelectAnim)
    end
  else
    if SelectAnim then
      Widget:StopAnimation(SelectAnim)
    end
    if bUnSelected and SelectAnim then
      Widget:PlayAnimationReverse(SelectAnim)
    end
  end
end

function c_UMG_RealtySystem_DetailsScreen:SetSelectState(LuaIndex)
  local EntryData = self.CustomViewTabList[LuaIndex]
  local State = EntryData.State
  local Widget = self.WidgetBP.CustomView:GetEntryWidgetFromItem(LuaIndex - 1)
  if not Widget then
    return
  end
  self:SetWidgetFocusVisibility(LuaIndex, Widget, EntryData.HouseType)
end

function c_UMG_RealtySystem_DetailsScreen:RefreshBottomCentralView(TabInfo, Widget)
  self:RefreshBottomCentralState(TabInfo, Widget)
  Widget.WidgetSwitcher:SetActiveWidgetIndex(self.CurCentralState)
end

function c_UMG_RealtySystem_DetailsScreen:RefreshBottomCentralState(TabInfo, Widget)
  local HouseID = TabInfo.HouseID
  local HouseState = TabInfo.HouseState
  local HouseName = self:GetHouseInfoName(HouseID)
  local HouseV2Data = self.HouseModule:GetHouseV2Data(TabInfo.HouseID)
  local CentralState
  local SubModuleConfig = self.RealtySystemModule.SubModuleConfig
  local LevelTemplate = _SP.MultiLanguageManager:GetLanguageTransData(SubModuleConfig.TextID_HouseSingleLevel)
  local LevelText = string.gsub(LevelTemplate, "{0}", tostring(HouseV2Data.Level))
  if HouseState == UE.ESPHouseItemState.Lock then
    CentralState = SubModuleConfig.BottomCentralState.NotFound
  elseif HouseState == UE.ESPHouseItemState.ToBePurchased then
    CentralState = SubModuleConfig.BottomCentralState.NotPurchased
    Widget.Text_Name_NP:SetText(HouseName)
    local HouseV2Data = self.HouseModule:GetHouseV2Data(HouseID)
    local RequireList = self.RealtyDetailSystem:FilterZeroAttr(HouseV2Data.NextProperties)
    self.BottomCentralRequireList = RequireList
    if Widget.UniFallView_Attr and Widget.List_NotPurchased then
      local WidgetIndex = self.CurSelectCustomViewIndex
      if not self.BottomCentralRequireAttr_BindList[WidgetIndex] then
        self.BottomCentralRequireAttr_BindList[WidgetIndex] = {}
      else
        local OldBindInfo = self.BottomCentralRequireAttr_BindList[WidgetIndex]
        if OldBindInfo.InitBindID then
          _SP.DelegateEntry:UnRegisterCppDelegate(OldBindInfo.InitBindID)
        end
        if OldBindInfo.ReleaseBindID then
          _SP.DelegateEntry:UnRegisterCppDelegate(OldBindInfo.ReleaseBindID)
        end
      end
      self.BottomCentralRequireAttr_BindList[WidgetIndex].InitBindID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_Attr.BP_OnEntryInitialized, self, self.RefreshBottomCentralRequireAttrList)
      self.BottomCentralRequireAttr_BindList[WidgetIndex].ReleaseBindID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_Attr.BP_OnEntryReleased, self, self.ReleasedBottomCentralRequireAttrList)
      Widget.List_NotPurchased:SetVisibility(0 == #RequireList and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetEntryList(Widget.UniFallView_Attr, #RequireList)
    end
  elseif self.HouseModule:IsDispatchingHouse(HouseID) then
    CentralState = SubModuleConfig.BottomCentralState.Assigned
    Widget.Text_Name_Deploying:SetText(HouseName)
    Widget.Text_Lv_Assigned:SetText(LevelText)
    local DispatchInfo = self.HouseModule:GetDispatchInfoConst(HouseID)
    self:CreateCardIcon(DispatchInfo, Widget)
  else
    CentralState = SubModuleConfig.BottomCentralState.NotAssigned
    Widget.Text_Name_NA:SetText(HouseName)
    Widget.Text_Lv_NA:SetText(LevelText)
  end
  self.CurCentralState = CentralState
end

function c_UMG_RealtySystem_DetailsScreen:OnLoadCharacterIcon(Image, Widget, bIsMaterial)
  if Image and Widget then
    if bIsMaterial then
      local Material = Widget:GetDynamicMaterial()
      if Material then
        Material:SetTextureParameterValue("BaseColorTexture", Image)
      end
    else
      Widget:SetBrushFromTexture(Image)
    end
  end
end

function c_UMG_RealtySystem_DetailsScreen:CreateCardIcon(HouseDispatchInfo, Widget)
  local DispatchedCharacterList = HouseDispatchInfo.DispatchedCharacterList
  if not DispatchedCharacterList then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_PrimaryEstate:CreateCardIcon DispatchedCharacterList is nil! \230\180\190\233\129\163\232\167\146\232\137\178\229\136\151\232\161\168\228\184\186nil")
    return
  end
  local CharacterInstID = DispatchedCharacterList[1]
  if not CharacterInstID then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_PrimaryEstate:CreateCardIcon CharacterInstID is nil! Index:1")
    return
  end
  local CardIconPath = self:GetCardIconPath(CharacterInstID)
  if CardIconPath then
    self.IconLoader:LoadIcon(CardIconPath, self, self.OnLoadCharacterIcon, Widget.Icon_Clerk, true)
  end
end

function c_UMG_RealtySystem_DetailsScreen:GetCardIconPath(CharacterInstID)
  local CardIconPath
  local CharacterDataSource = _SP.DataManager.DataEnumTypeConfig.CharacterDataSource.Server
  if self.PlayerDetailDataModule then
    local CharacterBaseData = self.PlayerDetailDataModule:GetCharacterData(CharacterInstID, CharacterDataSource)
    if not CharacterBaseData then
      _SP.Logger.LogWarn("c_UMG_RealtySystem_PrimaryEstate:GetCardIconPath CharacterBaseData is nil CharacterInstID:%s", CharacterInstID)
    else
      CardIconPath = self.PlayerDetailDataModule:GetCharacterTeamHeadIcon(CharacterInstID)
    end
  end
  return CardIconPath
end

function c_UMG_RealtySystem_DetailsScreen:RefreshBottomLandmarkView(TabInfo, Widget)
  local HouseID = TabInfo.HouseID
  local LandmarkState = self.RealtyDetailSystem:GetCurrentLandMarkState(self, HouseID)
  self:RefreshBottomLandmarkState(LandmarkState, HouseID, Widget)
  Widget.WidgetSwitcher:SetActiveWidgetIndex(LandmarkState)
end

function c_UMG_RealtySystem_DetailsScreen:RefreshBottomLandmarkState(LandmarkState, HouseID, Widget)
  local HouseName = self:GetHouseInfoName(HouseID)
  local SubModuleConfig = self.RealtySystemModule.SubModuleConfig
  local RewardItemList = self.RealtySystemModule:GetRewardItemListByHouseID(HouseID) or {}
  if LandmarkState == SubModuleConfig.BottomLandmarkState.NotPurchased then
    Widget.Text_Name_NP:SetText(HouseName)
    local HouseData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseTable, HouseID)
    local RequireList = self.RealtyDetailSystem:FilterZeroAttr(HouseData.AttrRequired)
    self.BottomLandmarkRequireList = RequireList
    if Widget.UniFallView_Attr and Widget.List_NotPurchased then
      local WidgetIndex = self.CurSelectCustomViewIndex
      if not self.BottomLandmarkRequireAttr_BindList[WidgetIndex] then
        self.BottomLandmarkRequireAttr_BindList[WidgetIndex] = {}
      else
        local OldBindInfo = self.BottomLandmarkRequireAttr_BindList[WidgetIndex]
        if OldBindInfo.InitBindID then
          _SP.DelegateEntry:UnRegisterCppDelegate(OldBindInfo.InitBindID)
        end
        if OldBindInfo.ReleaseBindID then
          _SP.DelegateEntry:UnRegisterCppDelegate(OldBindInfo.ReleaseBindID)
        end
      end
      self.BottomLandmarkRequireAttr_BindList[WidgetIndex].InitBindID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_Attr.BP_OnEntryInitialized, self, self.RefreshBottomLandmarkRequireAttrList)
      self.BottomLandmarkRequireAttr_BindList[WidgetIndex].ReleaseBindID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_Attr.BP_OnEntryReleased, self, self.ReleasedBottomLandmarkRequireAttrList)
      Widget.List_NotPurchased:SetVisibility(0 == #RequireList and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetEntryList(Widget.UniFallView_Attr, #RequireList)
    end
  elseif LandmarkState == SubModuleConfig.BottomLandmarkState.NotDeployed then
    Widget.Text_Name_ND:SetText(HouseName)
  elseif LandmarkState == SubModuleConfig.BottomLandmarkState.Deploying then
    Widget.Text_Name_Deploying:SetText(HouseName)
    if Widget.Text_CD then
      local remain = self:GetHouseCountdownRemain(HouseID)
      if remain > 0 then
        Widget.Text_CD:SetText(self:GetTimeFormat(remain))
      else
        Widget.Text_CD:SetText("")
      end
    end
  elseif LandmarkState == SubModuleConfig.BottomLandmarkState.Deployed then
    Widget.Text_Name_Deployed:SetText(HouseName)
    if Widget.Text_Finished then
      Widget.Text_Finished:SetText(_SP.MultiLanguageManager:GetLanguageTransData(SubModuleConfig.TextID_Completed))
    end
  else
    Widget.Text_Name_Deployed:SetText(HouseName)
  end
  if _SP.SPUtil.CountTableNum(RewardItemList) > 0 then
    local RewardInfo = RewardItemList[1] or {}
    local ItemID = RewardInfo.ItemID or 0
    local ItemUIInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, ItemID) or {}
    local ItemIconPath = ItemUIInfo.HudIcon
    if self.IconLoader and ItemIconPath then
      local ItemIconWidgetList = {
        "Icon_Reward_ND",
        "Icon_Reward_Deploying",
        "Icon_Reward_Deployed"
      }
      for _, WidgetName in pairs(ItemIconWidgetList) do
        self.IconLoader:LoadIcon(ItemIconPath, self, self.OnLoadIcon, nil, Widget, WidgetName)
      end
    end
  end
end

function c_UMG_RealtySystem_DetailsScreen:RefreshBottomSuburbView(TabInfo, Widget)
  local HouseList = TabInfo.HouseList
  if not HouseList or 0 == #HouseList then
    return
  end
  local FirstHouseID = HouseList[1]
  local HouseName = self:GetHouseInfoName(FirstHouseID)
  Widget.Text_Progress:SetText(HouseName)
  local IconPath = self.HouseModule:GetHouseIconPath(FirstHouseID)
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, -1, Widget, "Icon_Realty")
end

function c_UMG_RealtySystem_DetailsScreen:RefreshBottomSuburbState(TabInfo)
  local HouseList = TabInfo.HouseList
  if not HouseList or 0 == #HouseList then
    return
  end
  local FirstHouseID = HouseList[1]
  local HouseName = self:GetHouseInfoName(FirstHouseID)
  local Widget = self.WidgetBP.CustomView:GetEntryWidgetFromItem(self.CurSelectCustomViewIndex - 1)
  if Widget then
    Widget.Text_Progress:SetText(HouseName)
    local IconPath = self.HouseModule:GetHouseIconPath(FirstHouseID)
    self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, -1, Widget, "Icon_Realty")
  end
end

function c_UMG_RealtySystem_DetailsScreen:ReleasedCustomView_List(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  if self.CustomView_BtnBindList[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.CustomView_BtnBindList[LuaIndex])
    self.CustomView_BtnBindList[LuaIndex] = nil
  end
  if self.BottomCentralRequireAttr_BindList[LuaIndex] then
    if self.BottomCentralRequireAttr_BindList[LuaIndex].InitBindID then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.BottomCentralRequireAttr_BindList[LuaIndex].InitBindID)
    end
    if self.BottomCentralRequireAttr_BindList[LuaIndex].ReleaseBindID then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.BottomCentralRequireAttr_BindList[LuaIndex].ReleaseBindID)
    end
    self.BottomCentralRequireAttr_BindList[LuaIndex] = nil
  end
  if self.BottomLandmarkRequireAttr_BindList[LuaIndex] then
    if self.BottomLandmarkRequireAttr_BindList[LuaIndex].InitBindID then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.BottomLandmarkRequireAttr_BindList[LuaIndex].InitBindID)
    end
    if self.BottomLandmarkRequireAttr_BindList[LuaIndex].ReleaseBindID then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.BottomLandmarkRequireAttr_BindList[LuaIndex].ReleaseBindID)
    end
    self.BottomLandmarkRequireAttr_BindList[LuaIndex] = nil
  end
  if self.BottomIntelRequireAttr_BindList[LuaIndex] then
    if self.BottomIntelRequireAttr_BindList[LuaIndex].InitBindID then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.BottomIntelRequireAttr_BindList[LuaIndex].InitBindID)
    end
    if self.BottomIntelRequireAttr_BindList[LuaIndex].ReleaseBindID then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.BottomIntelRequireAttr_BindList[LuaIndex].ReleaseBindID)
    end
    self.BottomIntelRequireAttr_BindList[LuaIndex] = nil
  end
end

function c_UMG_RealtySystem_DetailsScreen:FinishedCustomView_List()
  _SP.Logger.Log("c_UMG_RealtySystem_DetailsScreen:FinishedCustomView_List " .. tostring(self.CurSelectCustomViewIndex))
  self.WidgetBP.CustomView:BP_SetSelectedItem(self.CurSelectCustomViewIndex - 1)
end

function c_UMG_RealtySystem_DetailsScreen:RefreshBottomCentralRequireAttrList(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  local AttrInfo = self.BottomCentralRequireList and self.BottomCentralRequireList[LuaIndex]
  if not AttrInfo then
    return
  end
  self.RealtyDetailSystem:RefreshRequireAttrList(self, AttrInfo, Widget, LuaIndex)
end

function c_UMG_RealtySystem_DetailsScreen:ReleasedBottomCentralRequireAttrList(DelegateID, Index, Widget)
end

function c_UMG_RealtySystem_DetailsScreen:RefreshBottomLandmarkRequireAttrList(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  local AttrInfo = self.BottomLandmarkRequireList and self.BottomLandmarkRequireList[LuaIndex]
  if not AttrInfo then
    return
  end
  self.RealtyDetailSystem:RefreshRequireAttrList(self, AttrInfo, Widget, LuaIndex)
end

function c_UMG_RealtySystem_DetailsScreen:ReleasedBottomLandmarkRequireAttrList(DelegateID, Index, Widget)
end

function c_UMG_RealtySystem_DetailsScreen:RefreshBottomIntelRequireAttrList(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  local AttrInfo = self.BottomIntelRequireList and self.BottomIntelRequireList[LuaIndex]
  if not AttrInfo then
    return
  end
  self.RealtyDetailSystem:RefreshRequireAttrList(self, AttrInfo, Widget, LuaIndex)
end

function c_UMG_RealtySystem_DetailsScreen:ReleasedBottomIntelRequireAttrList(DelegateID, Index, Widget)
end

function c_UMG_RealtySystem_DetailsScreen:CustomViewClickedEvent(DelegateID, LuaIndex)
  if self.CurSelectCustomViewIndex == LuaIndex then
    return
  end
  local OldIndex = self.CurSelectCustomViewIndex
  self.PrevSelectCustomViewIndex = OldIndex
  self.CurSelectCustomViewIndex = LuaIndex
  self:SetSelectState(OldIndex)
  self:SetSelectState(LuaIndex)
  self.WidgetBP.CustomView:BP_ScrollItemIntoTop(LuaIndex - 1)
  self.WidgetBP.CustomView:BP_SetSelectedItem(LuaIndex - 1)
  _SP.Logger.LogFormat("c_UMG_RealtySystem_DetailsScreen:CustomViewClickedEvent LuaIndex:%s", LuaIndex)
  self:RefreshCenterSlot()
  self:ShowOverlay_SlotContext()
  local OldHouseID = self.CustomViewTabList[OldIndex].HouseID
  local NewHouseID = self.CustomViewTabList[LuaIndex].HouseID
  self.HouseModule:MoveCameraFromHouseToHouse(OldHouseID, NewHouseID, self.CurZoneID)
end

function c_UMG_RealtySystem_DetailsScreen:BindEvent_Btn_Previous_Btn_ClickArea_OnClicked()
  if 1 == self.CurSelectCustomViewIndex then
    return
  end
  local CurSelectCustomViewIndex = math.max(self.CurSelectCustomViewIndex - 1, 1)
  _SP.Logger.LogFormat("c_UMG_RealtySystem_DetailsScreen:BindEvent_Btn_Previous_Btn_ClickArea_OnClicked CurSelectCustomViewIndex:%s", CurSelectCustomViewIndex)
  self:CustomViewClickedEvent(-1, CurSelectCustomViewIndex)
end

function c_UMG_RealtySystem_DetailsScreen:BindEvent_Btn_Next_Btn_ClickArea_OnClicked()
  local len = _SP.SPUtil.CountTableNum(self.CustomViewTabList)
  if self.CurSelectCustomViewIndex == len then
    return
  end
  local CurSelectCustomViewIndex = math.min(self.CurSelectCustomViewIndex + 1, len)
  _SP.Logger.LogFormat("c_UMG_RealtySystem_DetailsScreen:BindEvent_Btn_Next_Btn_ClickArea_OnClicked CurSelectCustomViewIndex:%s", CurSelectCustomViewIndex)
  self:CustomViewClickedEvent(-1, CurSelectCustomViewIndex)
end

function c_UMG_RealtySystem_DetailsScreen:InitTransText()
  local SubModuleConfig = self.ParentSubModule.SubModuleConfig
  self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_Txt_Key_Text", 1000001026)
  self:SetWidgetLuaBindingLocalizedText("Btn_Previous_UMG_InputPrompt_Txt_Key_Text", 1000001005)
  self:SetWidgetLuaBindingLocalizedText("Btn_Next_UMG_InputPrompt_Txt_Key_Text", 1000001006)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_Landmark_UMG_RS_Show_Btn_Location_UMG_InputPrompt_WBPText", 1000001003)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_Landmark_Btn_NotPurchasable_Key_Console_WBPText", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_Landmark_Btn_Purchasable_Key_Console_WBPText", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_Landmark_Btn_Dispatch_Key_Console_WBPText", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_Landmark_UMG_RS_PatrolTeam_UMG_Common_Label_InputPrompt_WBPText", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_PrimaryEstate_UMG_RS_Show_Btn_Location_UMG_InputPrompt_WBPText", 1000001003)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_PrimaryEstate_Btn_NotPurchasable_Key_Console_WBPText", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_PrimaryEstate_Btn_Purchasable_Key_Console_WBPText", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_PrimaryEstate_Btn_Upgrade_Key_Console_WBPText", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_NearbyEstate_UMG_RS_Show_Btn_Location_UMG_InputPrompt_WBPText", 1000001003)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_NearbyEstate_Btn_NotPurchasable_Key_Console_WBPText", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_NearbyEstate_Btn_Purchasable_Key_Console_WBPText", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_IntelEstate_UMG_RS_Show_Btn_Location_UMG_InputPrompt_WBPText", 1000001003)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_IntelEstate_Btn_NotPurchasable_Key_Console_WBPText", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_IntelEstate_Btn_Purchasable_Key_Console_WBPText", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_IntelEstate_Btn_Manage_Key_Console_WBPText", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_InteriorEstate_UMG_RS_Show_Btn_Location_UMG_InputPrompt_WBPText", 1000001003)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_InteriorEstate_UMG_RS_Item_StewardSkills_List_InputPrompt_WBPText", 1000001009)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_InteriorEstate_Btn_GoHome_Key_Console_WBPText", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_InteriorEstate_Btn_Purchasable_Key_Console_WBPText", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_InteriorEstate_UMG_RS_Item_Reward_InputPrompt_WBPText", 1000001025)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_InteriorEstate_UMG_RS_Item_Cohabitant_List_InputPrompt_WBPText", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_Landmark_UMG_RS_PatrolReward_InputPrompt_WBPText", 1000001025)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_InteriorEstate_Btn_GoHome_WBPText", SubModuleConfig.InteriorLocID.GoHome)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_InteriorEstate_Btn_Purchasable_WBPText", SubModuleConfig.InteriorLocID.Purchase)
end

function c_UMG_RealtySystem_DetailsScreen:InitDeviceHandle()
  if not self.InputDeviceChangedHandle then
    self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  end
end

function c_UMG_RealtySystem_DetailsScreen:UnInitDeviceHandle()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function c_UMG_RealtySystem_DetailsScreen:OnInputDeviceChanged(DeviceType)
  if self.CurSelectCustomViewIndex then
    self:SetSelectState(self.CurSelectCustomViewIndex)
  end
  if self.CurrentHandler then
    self.CurrentHandler:OnInputDeviceChanged(DeviceType)
  end
end

function c_UMG_RealtySystem_DetailsScreen:InitCenterSlot()
  local WidgetName = "UMG_RealtySystem_Legend"
  local WidgetList = {
    {
      WidgetName = "UMG_RealtySystem_Legend",
      WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
      WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_RealtySystem/Details/UMG_RealtySystem_Legend.UMG_RealtySystem_Legend_C",
      ZOrder = 0,
      LuaFile = "Module/CommonSubModule/SubModule_RealtySystem/Details/Controller/c_UMG_RealtySystem_Legend"
    }
  }
  local UILoadHandle
  UILoadHandle = _SP.UIManager:RequestUILoadHandle(WidgetList, self.ParentSubModule, WidgetName)
  self.CenterSlotHandle = UILoadHandle
  if nil == UILoadHandle then
    return
  end
  UILoadHandle:BindWidgetCreatedEvent(self, self.OnCenterSlotWidgetCreated)
  UILoadHandle:LoadWidget()
end

function c_UMG_RealtySystem_DetailsScreen:RefreshCenterSlot()
  local TabInfo = self.CustomViewTabList[self.CurSelectCustomViewIndex]
  if not TabInfo then
    return
  end
  local HouseList = TabInfo.HouseList
  if not (TabInfo.HouseType == _SP.CommonEnumType.EnmHouseType.Surround and HouseList) or 0 == #HouseList then
    for _, EachControllerID in pairs(self.CenterSlotWidgetList) do
      local EachWidget = self.ViewModel:GetWidgetBlueprintObjectByID(EachControllerID)
      if EachWidget then
        EachWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
    return
  end
  self.CurSurroundIDList = HouseList
  local bFoundInList = false
  if 0 ~= self.CurSurroundID then
    for _, HouseID in ipairs(HouseList) do
      if HouseID == self.CurSurroundID then
        bFoundInList = true
        break
      end
    end
  end
  if not bFoundInList and #HouseList > 0 then
    self.CurSurroundID = HouseList[1]
  end
  if 1 == #HouseList then
    for _, EachControllerID in pairs(self.CenterSlotWidgetList) do
      local EachWidget = self.ViewModel:GetWidgetBlueprintObjectByID(EachControllerID)
      if EachWidget then
        EachWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
    return
  end
  local CurSurroundID = self.CurSurroundID
  local CurTrackID = self.CurTrackID
  local CurMaxIndex = 0
  for EachIndex, EachHouseID in ipairs(HouseList) do
    local EachWidgetControllerID = self.CenterSlotWidgetList[EachIndex]
    if self.NavModule:IsInNavigation(_SP.DataManager.DataEnumTypeConfig.NavType.House, EachHouseID) then
      self.CurTrackID = EachHouseID
    end
    if EachWidgetControllerID then
      local EachWidget = _SP.UIManager:GetViewModel(self.ParentSubModule.ViewModelID):GetWidgetLuaObjectByID(EachWidgetControllerID)
      local SlotBPWidget = _SP.UIManager:GetViewModel(self.ParentSubModule.ViewModelID):GetWidgetBlueprintObjectByID(EachWidgetControllerID)
      self.WidgetBP.CP_Legend:AddChild(SlotBPWidget)
      SlotBPWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      EachWidget:RefreshHouseInfo(EachHouseID, CurSurroundID, CurTrackID)
    else
      self.CenterSlotHandle:CreateWidget()
    end
    CurMaxIndex = EachIndex
  end
  for EachIndex, EachControllerID in pairs(self.CenterSlotWidgetList) do
    local EachWidget = self.ViewModel:GetWidgetBlueprintObjectByID(EachControllerID)
    if EachIndex > CurMaxIndex and EachWidget then
      EachWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_RealtySystem_DetailsScreen:OnCenterSlotWidgetCreated(ControllerIDList, _)
  local ControllerID = ControllerIDList[1]
  table.insert(self.CenterSlotWidgetList, ControllerID)
  local Widget = _SP.UIManager:GetViewModel(self.ParentSubModule.ViewModelID):GetWidgetLuaObjectByID(ControllerID)
  if not Widget then
    return
  end
  local TabInfo = self.CustomViewTabList[self.CurSelectCustomViewIndex]
  if not TabInfo then
    return
  end
  local HouseList = TabInfo.HouseList
  if not HouseList or 0 == #HouseList then
    return
  end
  local CurrentHouseID = HouseList[#self.CenterSlotWidgetList]
  if not CurrentHouseID then
    return
  end
  local SlotBPWidget = _SP.UIManager:GetViewModel(self.ParentSubModule.ViewModelID):GetWidgetBlueprintObjectByID(ControllerID)
  if not SlotBPWidget then
    return
  end
  self.WidgetBP.CP_Legend:AddChild(SlotBPWidget)
  SlotBPWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  Widget:SetClickEvent(self, self.OnClickCenterSlot)
  Widget:RefreshHouseInfo(CurrentHouseID, self.CurSurroundID, self.CurTrackID)
end

function c_UMG_RealtySystem_DetailsScreen:OnClickCenterSlot(HouseID)
  self.CurSurroundID = HouseID
  self:RefreshCenterSlot()
  self:ShowOverlay_SlotContext()
end

function c_UMG_RealtySystem_DetailsScreen:ShowOverlay_SlotContext()
  local HouseID = self.CustomViewTabList[self.CurSelectCustomViewIndex].HouseID
  self:RefreshTopCurrencyByHouse(self:_GetCurrentDisplayHouseID())
  self.HouseDispatch = self.RealtySystemModule:GetHouseDispatchByHouseID(HouseID) or {}
  self.TimerEvent:Reset()
  local TabInfo = self.CustomViewTabList[self.CurSelectCustomViewIndex]
  local HouseState = TabInfo.HouseState
  local HouseType = TabInfo.HouseType
  local bIsNonCommonHouseType = HouseType == _SP.CommonEnumType.EnmHouseType.Intel or HouseType == _SP.CommonEnumType.EnmHouseType.Interior
  if HouseState == UE.ESPHouseItemState.Lock and not bIsNonCommonHouseType then
    self.CurrentHandler = nil
    self:OpenNotFoundContext()
    return
  end
  local Handler = self.EstateHandlers and self.EstateHandlers[HouseType]
  if Handler then
    self.CurrentHandler = Handler
    local OpenHouseID = HouseType == _SP.CommonEnumType.EnmHouseType.Surround and self.CurSurroundID or TabInfo.HouseID
    _SP.Logger.LogFormat("c_UMG_RealtySystem_DetailsScreen:ShowOverlay_SlotContext HouseType:%s, self.CurSurroundID:%s, TabInfo.HouseID:%s, CurSelectCustomViewIndex:%s, DeviceType:%s", HouseType, self.CurSurroundID, TabInfo.HouseID, self.CurSelectCustomViewIndex, _SP.GameSettingSystem:GetCurrentInputDevice())
    Handler:Open(OpenHouseID)
  end
end

function c_UMG_RealtySystem_DetailsScreen:OpenNotFoundContext()
  self:SetWidgetLuaBindingValue("UMG_Common_Empty_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Slot_Landmark_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Slot_PrimaryEstate_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Slot_NearbyEstate_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Slot_IntelEstate_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Slot_InteriorEstate_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Empty_TextBlock_NoItemTips_Text", 1920100193)
end

function c_UMG_RealtySystem_DetailsScreen:UpdateTime()
  local handler = self.EstateHandlers and self.EstateHandlers[_SP.CommonEnumType.EnmHouseType.LandMark]
  local CurTab = self.CustomViewTabList and self.CustomViewTabList[self.CurSelectCustomViewIndex]
  if handler and CurTab and CurTab.HouseType == _SP.CommonEnumType.EnmHouseType.LandMark then
    handler:UpdateDeploying()
  end
  self:UpdateAllBottomLandmarkCountdown()
end

function c_UMG_RealtySystem_DetailsScreen:GetHouseCountdownRemain(HouseID)
  if not HouseID or not self.HouseModule:IsDispatchingHouse(HouseID) then
    return 0
  end
  local DispatchInfo = self.HouseModule:GetDispatchInfoConst(HouseID)
  if not DispatchInfo then
    return 0
  end
  local endTime = DispatchInfo.EndDispatchTime
  local CurTime = self.GlobalTimeSystemCPP:GetSPServerGameTime()
  local remain = endTime - CurTime
  if remain < 0 then
    remain = 0
  end
  return remain
end

function c_UMG_RealtySystem_DetailsScreen:UpdateAllBottomLandmarkCountdown()
  if not self.WidgetBP or not self.CustomViewTabList then
    return
  end
  local SubModuleConfig = self.RealtySystemModule.SubModuleConfig
  local AllNum = self.WidgetBP.CustomView:GetEntryListNum()
  for i = 1, AllNum do
    local Widget = self.WidgetBP.CustomView:GetEntryWidgetFromItem(i - 1)
    if Widget and Widget.Text_CD then
      local TabInfo = self.CustomViewTabList[i]
      if TabInfo and TabInfo.HouseType == _SP.CommonEnumType.EnmHouseType.LandMark then
        local HouseID = TabInfo.HouseID
        local LandmarkState = self.RealtyDetailSystem:GetCurrentLandMarkState(self, HouseID)
        if LandmarkState == SubModuleConfig.BottomLandmarkState.Deploying then
          local remain = self:GetHouseCountdownRemain(HouseID)
          if remain > 0 then
            Widget.Text_CD:SetText(self:GetTimeFormat(remain))
          else
            Widget.Text_CD:SetText("")
          end
        elseif LandmarkState == SubModuleConfig.BottomLandmarkState.Deployed and self:GetHouseCountdownRemain(HouseID) <= 0 then
          Widget.WidgetSwitcher:SetActiveWidgetIndex(LandmarkState)
          local HouseName = self:GetHouseInfoName(HouseID)
          Widget.Text_Name_Deployed:SetText(HouseName)
          if Widget.Text_Finished then
            Widget.Text_Finished:SetText(_SP.MultiLanguageManager:GetLanguageTransData(SubModuleConfig.TextID_Completed))
          end
        end
      end
    end
  end
end

function c_UMG_RealtySystem_DetailsScreen:BindEvent_UMG_RS_Details_Landmark_UMG_RS_PatrolTeam_Btn_Click_OnClicked()
  local handler = self.EstateHandlers and self.EstateHandlers[_SP.CommonEnumType.EnmHouseType.LandMark]
  if handler then
    handler:OnPatrolTeamClicked()
  end
end

function c_UMG_RealtySystem_DetailsScreen:BindEvent_UMG_RS_Details_Landmark_Btn_Dispatch_ButtonClickedEvent()
  local handler = self.EstateHandlers and self.EstateHandlers[_SP.CommonEnumType.EnmHouseType.LandMark]
  if handler then
    handler:OnBtnDispatchClicked()
  end
end

function c_UMG_RealtySystem_DetailsScreen:BindEvent_UMG_RS_Details_PrimaryEstate_Btn_Upgrade_ButtonClickedEvent()
  local handler = self.EstateHandlers and self.EstateHandlers[_SP.CommonEnumType.EnmHouseType.Central]
  if handler then
    handler:OnBtnUpgradeClicked()
  end
end

function c_UMG_RealtySystem_DetailsScreen:RefreshBottomIntelView(TabInfo, Widget)
  local HouseID = TabInfo.HouseID
  local HouseV2Data = self.HouseModule:GetHouseV2Data(HouseID)
  if not HouseV2Data then
    return
  end
  local DispatchInfo = self.HouseModule:GatAllDispatchInfoConst()[HouseID] or {}
  local IntelState = self.RealtyMainUISystem:GetDynamicHouseIconActiveIndex(_SP.DataManager.DataEnumTypeConfig.HouseType.Intel, DispatchInfo.DispatchState, HouseV2Data.State)
  self:RefreshBottomIntelState(IntelState, HouseID, Widget)
  Widget.WidgetSwitcher:SetActiveWidgetIndex(IntelState)
end

function c_UMG_RealtySystem_DetailsScreen:RefreshBottomIntelState(IntelState, HouseID, Widget)
  local HouseName = self:GetHouseInfoName(HouseID)
  local SubModuleConfig = self.RealtySystemModule.SubModuleConfig
  if IntelState == SubModuleConfig.BottomIntelState.NotFound then
    local Data = self.RealtySystemModule:GetIntelFragmentDisplayDataConst(HouseID)
    if Data.Max > 0 then
      Widget.Text_Progress:SetText(string.format(SubModuleConfig.IntelFragmentProgressFormat, Data.Cur, Data.Max))
      Widget.Text_Progress:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      local FragMeta = self.HouseModule:GetAllFragmentMetaConst()[HouseID]
      if FragMeta then
        local FragRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseFragment, FragMeta.frag_id)
        if FragRow and FragRow.Itemid then
          local ItemUITable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ItemUITable)
          local ItemUIInfo = ItemUITable and ItemUITable[FragRow.Itemid]
          if ItemUIInfo and ItemUIInfo.Icon then
            self.IconLoader:LoadIcon(ItemUIInfo.Icon, self, self.OnLoadIcon, nil, Widget, "Icon_Currency")
          end
        end
      end
    else
      Widget.Text_Progress:SetText("")
      Widget.Text_Progress:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  elseif IntelState == SubModuleConfig.BottomIntelState.NotPurchased then
    Widget.Text_Name_NP:SetText(HouseName)
    local HouseV2Data = self.HouseModule:GetHouseV2Data(HouseID)
    local RequireList = self.RealtyDetailSystem:FilterZeroAttr(HouseV2Data.NextProperties)
    self.BottomIntelRequireList = RequireList
    if Widget.UniFallView_Attr and Widget.List_NotPurchased then
      local WidgetIndex = self.CurSelectCustomViewIndex
      if not self.BottomIntelRequireAttr_BindList[WidgetIndex] then
        self.BottomIntelRequireAttr_BindList[WidgetIndex] = {}
      else
        local OldBindInfo = self.BottomIntelRequireAttr_BindList[WidgetIndex]
        if OldBindInfo.InitBindID then
          _SP.DelegateEntry:UnRegisterCppDelegate(OldBindInfo.InitBindID)
        end
        if OldBindInfo.ReleaseBindID then
          _SP.DelegateEntry:UnRegisterCppDelegate(OldBindInfo.ReleaseBindID)
        end
      end
      self.BottomIntelRequireAttr_BindList[WidgetIndex].InitBindID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_Attr.BP_OnEntryInitialized, self, self.RefreshBottomIntelRequireAttrList)
      self.BottomIntelRequireAttr_BindList[WidgetIndex].ReleaseBindID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_Attr.BP_OnEntryReleased, self, self.ReleasedBottomIntelRequireAttrList)
      Widget.List_NotPurchased:SetVisibility(0 == #RequireList and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetEntryList(Widget.UniFallView_Attr, #RequireList)
    end
  elseif IntelState == SubModuleConfig.BottomIntelState.NotAssigned then
    Widget.Text_Name_Purchased:SetText(HouseName)
  elseif IntelState == SubModuleConfig.BottomIntelState.Assigned then
    Widget.Text_Name_Deploying:SetText(HouseName)
    local DispatchInfo = self.HouseModule:GetDispatchInfoConst(HouseID)
    self:CreateCardIcon(DispatchInfo, Widget)
  end
end

function c_UMG_RealtySystem_DetailsScreen:OnLoadIcon(TargetTexture, IconType, Widget, WidgetName)
  if not TargetTexture then
    return
  end
  if Widget and WidgetName and Widget[WidgetName] then
    Widget[WidgetName]:SetBrushFromTexture(TargetTexture)
  elseif IconType == self.RealtySystemModule.SubModuleConfig.LoadIconType.SysTitleIcon then
    self.WidgetBP.UMG_Common_Top.WBP_Common_Title:WBPSetIcon(TargetTexture)
  elseif IconType == self.RealtySystemModule.SubModuleConfig.LoadIconType.CurrencyIcon then
    self.WidgetBP.UMG_Common_Currency_Cell:WBPSetIcon(TargetTexture)
  end
end

function c_UMG_RealtySystem_DetailsScreen:OnLoadHeadIcon(TargetTexture, IconPath, Widget, WidgetName)
  if not TargetTexture then
    return
  end
  if self._CurExpectedHeadIconPath and IconPath and self._CurExpectedHeadIconPath ~= IconPath then
    return
  end
  if Widget and WidgetName and Widget[WidgetName] then
    Widget[WidgetName]:SetBrushFromTexture(TargetTexture)
  end
end

function c_UMG_RealtySystem_DetailsScreen:RefreshTopCurrencyByHouse(HouseID)
  if not HouseID or HouseID <= 0 then
    return
  end
  local CurrencyType = self.HouseModule:GetHousePriceMoneyType(HouseID)
  if self.CurrencyType ~= CurrencyType then
    self:UnRegisterCurrencyDelegate()
    self.CurrencyType = CurrencyType
    self:RegisterCurrencyDelegate()
  end
  self:RefreshTopCurrencyCell()
end

function c_UMG_RealtySystem_DetailsScreen:RegisterCurrencyDelegate()
  local MoneyDelegate = _SP.NetWork:GetMoneyDelegate(self.CurrencyType)
  if not MoneyDelegate then
    _SP.Logger.LogWarn("[c_UMG_RealtySystem_DetailsScreen:RegisterCurrencyDelegate] MoneyDelegate is nil, CurrencyType: %s", tostring(self.CurrencyType))
    return
  end
  self.CurrencyCountHandle = MoneyDelegate:Register(self, self.OnUpdataCurCoin)
end

function c_UMG_RealtySystem_DetailsScreen:UnRegisterCurrencyDelegate()
  if not self.CurrencyCountHandle then
    return
  end
  local MoneyDelegate = _SP.NetWork:GetMoneyDelegate(self.CurrencyType)
  if MoneyDelegate then
    MoneyDelegate:UnRegister(self.CurrencyCountHandle)
  end
  self.CurrencyCountHandle = nil
end

function c_UMG_RealtySystem_DetailsScreen:RefreshTopCurrencyCell()
  if not self.CurrencyType then
    return
  end
  self:OnUpdataCurCoin(_SP.NetWork:GetMoneyAmount(self.CurrencyType) or 0)
  self.WidgetBP.UMG_Common_Currency_Cell:WBPSetState(0)
  self.IconLoader:LoadIcon(self:GetIconPathByCurrencyType(self.CurrencyType), self, self.OnLoadIcon, self.RealtySystemModule.SubModuleConfig.LoadIconType.CurrencyIcon)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_Common_Currency_Cell, 2)
end

function c_UMG_RealtySystem_DetailsScreen:_GetCurrentDisplayHouseID()
  local TabInfo = self.CustomViewTabList and self.CustomViewTabList[self.CurSelectCustomViewIndex]
  if not TabInfo then
    return nil
  end
  if TabInfo.HouseType == _SP.CommonEnumType.EnmHouseType.Surround then
    return self.CurSurroundID
  end
  return TabInfo.HouseID
end

function c_UMG_RealtySystem_DetailsScreen:GetIconPathByCurrencyType(CurrencyType)
  local Config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MoneyTable, CurrencyType)
  if Config then
    local IconPath = Config.IconPath
    if not IconPath then
      _SP.Logger.LogCfgError("C_MoneyTable", CurrencyType, "IconPath", "It_CSM_PUI_CurrencyListController:OnEntryInitialized iconPath is nil, CurrencyType=%s", tostring(CurrencyType))
    end
    return IconPath
  end
  return ""
end

function c_UMG_RealtySystem_DetailsScreen:SetEntryList(ListWidget, ListNum)
  if ListWidget:GetEntryListNum() ~= ListNum then
    ListWidget:BP_SetListItems(ListNum)
  else
    ListWidget:BP_ResetItems(ListNum)
  end
end

function c_UMG_RealtySystem_DetailsScreen:GetLimitText(AttrNum)
  return AttrNum
end

function c_UMG_RealtySystem_DetailsScreen:BindEvent_UMG_RS_Details_Landmark_UMG_RS_Show_Btn_Location_Btn_Click_OnClicked()
  self:HandleTrackEvent()
end

function c_UMG_RealtySystem_DetailsScreen:BindEvent_UMG_RS_Details_PrimaryEstate_UMG_RS_Show_Btn_Location_Btn_Click_OnClicked()
  self:HandleTrackEvent()
end

function c_UMG_RealtySystem_DetailsScreen:BindEvent_UMG_RS_Details_NearbyEstate_UMG_RS_Show_Btn_Location_Btn_Click_OnClicked()
  self:HandleTrackEvent(_SP.CommonEnumType.EnmHouseType.Surround)
end

function c_UMG_RealtySystem_DetailsScreen:BindEvent_UMG_RS_Details_IntelEstate_UMG_RS_Show_Btn_Location_Btn_Click_OnClicked()
  self:HandleTrackEvent()
end

function c_UMG_RealtySystem_DetailsScreen:BindEvent_UMG_RS_Details_InteriorEstate_UMG_RS_Show_Btn_Location_Btn_Click_OnClicked()
  self:HandleTrackEvent()
end

function c_UMG_RealtySystem_DetailsScreen:GetHouseRegionNavSystem()
  local HouseRegionSubModule = self.ParentSubModule:GetOtherSubModule("HouseRegion")
  return HouseRegionSubModule and HouseRegionSubModule.SubSystems and HouseRegionSubModule.SubSystems.HouseRegionNavSystem or nil
end

local SW_BTN_NOTPURCHASABLE_INDEX = 0
local SW_BTN_PURCHASABLE_INDEX = 1

function c_UMG_RealtySystem_DetailsScreen:_RefreshSWBtnNotpurchased(BindingPrefix, HouseID)
  local ErrCode = self.HouseModule:CheckCanBuyHouse(HouseID)
  local SubModuleConfig = self.RealtySystemModule.SubModuleConfig
  local Index = ErrCode == SubModuleConfig.EBuyValidationCode.Ok and SW_BTN_PURCHASABLE_INDEX or SW_BTN_NOTPURCHASABLE_INDEX
  self:SetWidgetLuaBindingValue(BindingPrefix .. "_SW_Btn_Notpurchased_ActiveWidgetIndex", Index)
  local BuyText = _SP.MultiLanguageManager:GetLanguageTransData(SubModuleConfig.TextID_Buy)
  local Root = self.WidgetBP[BindingPrefix]
  if Root then
    if Root.Btn_Purchasable then
      Root.Btn_Purchasable:WBPSetText(BuyText)
    end
    if Root.Btn_NotPurchasable then
      Root.Btn_NotPurchasable:WBPSetText(BuyText)
      Root.Btn_NotPurchasable:WBPSetDisable(ErrCode ~= SubModuleConfig.EBuyValidationCode.Ok)
    end
  end
end

function c_UMG_RealtySystem_DetailsScreen:_OnNotPurchasableClicked(HouseID)
  local ErrCode = self.HouseModule:CheckCanBuyHouse(HouseID)
  local SubModuleConfig = self.RealtySystemModule.SubModuleConfig
  local TID
  if ErrCode == SubModuleConfig.EBuyValidationCode.PriceNotEnough then
    TID = SubModuleConfig.TextID_CurrencyNotEnough
  elseif ErrCode == SubModuleConfig.EBuyValidationCode.InvestConditionNotEnough then
    TID = SubModuleConfig.TextID_InvestConditionNotEnough
  elseif ErrCode == SubModuleConfig.EBuyValidationCode.Both then
    TID = SubModuleConfig.TextID_InvestCurrencyNotEnough
  else
    return
  end
  local Popup = self:GetOtherSubModule("Popup")
  if Popup then
    Popup:ShowToastWidgetByID(TID)
  end
end

function c_UMG_RealtySystem_DetailsScreen:BindEvent_UMG_RS_Details_Landmark_Btn_Purchasable_ButtonClickedEvent()
  self:HandleHousePurchaseSecondConfirm()
end

function c_UMG_RealtySystem_DetailsScreen:BindEvent_UMG_RS_Details_PrimaryEstate_Btn_Purchasable_ButtonClickedEvent()
  self:HandleHousePurchaseSecondConfirm()
end

function c_UMG_RealtySystem_DetailsScreen:BindEvent_UMG_RS_Details_NearbyEstate_Btn_Purchasable_ButtonClickedEvent()
  self:HandleSurroundPurchaseSecondConfirm()
end

function c_UMG_RealtySystem_DetailsScreen:BindEvent_UMG_RS_Details_IntelEstate_Btn_Purchasable_ButtonClickedEvent()
  local handler = self.EstateHandlers and self.EstateHandlers[_SP.CommonEnumType.EnmHouseType.Intel]
  if handler then
    local HouseID = self.CustomViewTabList[self.CurSelectCustomViewIndex].HouseID
    handler:OnBtnPurchasableClicked(HouseID)
  end
end

function c_UMG_RealtySystem_DetailsScreen:BindEvent_UMG_RS_Details_IntelEstate_Btn_Manage_ButtonClickedEvent()
  local HouseID = self.CustomViewTabList[self.CurSelectCustomViewIndex].HouseID
  self:OpenIntelEstateDispatchUI(HouseID)
end

function c_UMG_RealtySystem_DetailsScreen:BindEvent_UMG_RS_Details_InteriorEstate_Btn_Purchasable_ButtonClickedEvent()
  local handler = self.EstateHandlers and self.EstateHandlers[_SP.CommonEnumType.EnmHouseType.Interior]
  if handler then
    local HouseID = self.CustomViewTabList[self.CurSelectCustomViewIndex].HouseID
    handler:OnBtnPurchasableClicked(HouseID)
  end
end

function c_UMG_RealtySystem_DetailsScreen:BindEvent_UMG_RS_Details_InteriorEstate_Btn_GoHome_ButtonClickedEvent()
  local HouseID = self.CustomViewTabList[self.CurSelectCustomViewIndex].HouseID
  if not HouseID then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen:BindEvent_UMG_RS_Details_InteriorEstate_Btn_GoHome_ButtonClickedEvent  HouseID is nil")
    return
  end
  self.HouseModule:TeleportToHouseInterior(HouseID)
end

function c_UMG_RealtySystem_DetailsScreen:OpenIntelEstateDispatchUI(HouseID)
  if not HouseID then
    return
  end
  self.ParentSubModule:MarkNextDetailDeActiveSkipCameraReset()
  _SP.SystemFunctionController:SwitchMutexGroup("IntelligenceCenterDispatchUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "IntelligenceCenterDispatchUI", {HouseID = HouseID, bHideBg = true}, false)
end

function c_UMG_RealtySystem_DetailsScreen:BindEvent_UMG_RS_Details_Landmark_Btn_NotPurchasable_ButtonClickedEvent()
  local HouseID = self.CustomViewTabList[self.CurSelectCustomViewIndex].HouseID
  self:_OnNotPurchasableClicked(HouseID)
end

function c_UMG_RealtySystem_DetailsScreen:BindEvent_UMG_RS_Details_PrimaryEstate_Btn_NotPurchasable_ButtonClickedEvent()
  local HouseID = self.CustomViewTabList[self.CurSelectCustomViewIndex].HouseID
  self:_OnNotPurchasableClicked(HouseID)
end

function c_UMG_RealtySystem_DetailsScreen:BindEvent_UMG_RS_Details_NearbyEstate_Btn_NotPurchasable_ButtonClickedEvent()
  self:_OnNotPurchasableClicked(self.CurSurroundID)
end

function c_UMG_RealtySystem_DetailsScreen:BindEvent_UMG_RS_Details_IntelEstate_Btn_NotPurchasable_ButtonClickedEvent()
  local HouseID = self.CustomViewTabList[self.CurSelectCustomViewIndex].HouseID
  self:_OnNotPurchasableClicked(HouseID)
end

function c_UMG_RealtySystem_DetailsScreen:RemoveTempSurroundTrackTag(HouseID, HouseInfo)
  self.TempSurroundTrackState = self.TempSurroundTrackState or {}
  local NavSystem = self:GetHouseRegionNavSystem()
  if not NavSystem then
    return
  end
  NavSystem:HideTrackedHouseTag(HouseID)
end

function c_UMG_RealtySystem_DetailsScreen:ClearAllTempSurroundTrackTag()
  if not self.TempSurroundTrackState then
    return
  end
  for HouseID, TrackState in pairs(self.TempSurroundTrackState) do
    self:RemoveTempSurroundTrackTag(HouseID, TrackState and TrackState.HouseInfo or nil)
    self.TempSurroundTrackState[HouseID] = nil
  end
end

function c_UMG_RealtySystem_DetailsScreen:_GetRealHouseType(HouseID)
  local HouseV2Data = self.HouseModule and self.HouseModule:GetHouseV2Data(HouseID)
  if HouseV2Data and HouseV2Data.HouseType then
    return HouseV2Data.HouseType
  end
  local HouseTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseTable, HouseID)
  return HouseTableRow and HouseTableRow.HouseType or 0
end

function c_UMG_RealtySystem_DetailsScreen:HandleTrackEvent(ExpectedHouseType)
  local HouseData
  if ExpectedHouseType == _SP.CommonEnumType.EnmHouseType.Surround then
    if not self.CurSurroundID or 0 == self.CurSurroundID then
      _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen:HandleTrackEvent CurSurroundID is invalid")
      return
    end
    HouseData = {
      HouseID = self.CurSurroundID,
      HouseType = _SP.CommonEnumType.EnmHouseType.Surround
    }
  elseif self.CustomViewTabList and self.CurSelectCustomViewIndex then
    HouseData = self.CustomViewTabList[self.CurSelectCustomViewIndex]
  else
    _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen:HandleTrackEvent CustomViewTabList or CurSelectCustomViewIndex is nil")
    return
  end
  if not HouseData then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen:HandleTrackEvent HouseData is nil, index: %s", tostring(self.CurSelectCustomViewIndex))
    return
  end
  local HouseID = HouseData.HouseID
  local TrackHouseType = HouseData.HouseType
  local PresentationAlias = self.HouseModule and self.HouseModule.SubModuleConfig.TempHouseTypePresentationAlias
  TrackHouseType = PresentationAlias and PresentationAlias[TrackHouseType] and self:_GetRealHouseType(HouseID) or TrackHouseType
  local NavSystem = self:GetHouseRegionNavSystem()
  local TrackWorldID, TrackTagType
  if NavSystem then
    TrackWorldID, TrackTagType = NavSystem:GetHouseMapTagInfo(HouseID)
  end
  TrackTagType = TrackTagType or _SP.DataManager.DataEnumTypeConfig.MapTagType.House
  local IsNeedTrackWidget = false
  if HouseData.HouseType == _SP.CommonEnumType.EnmHouseType.Surround then
    IsNeedTrackWidget = true
    HouseID = self.CurSurroundID
    if NavSystem then
      TrackWorldID, TrackTagType = NavSystem:GetHouseMapTagInfo(HouseID)
    end
    TrackTagType = TrackTagType or _SP.DataManager.DataEnumTypeConfig.MapTagType.SurroundHouse
  end
  local SubModuleConfig = self.RealtySystemModule.SubModuleConfig
  local ButtonText = SubModuleConfig.TextID_Track
  local HouseRegionSubModule = self.ParentSubModule:GetOtherSubModule("HouseRegion")
  local HouseInfo = self.RealtyMainUISystem:GetHouseInfoByID(HouseID)
  if not HouseRegionSubModule then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen:HandleTrackEvent HouseRegion SubModule not found")
    return
  end
  if HouseData.HouseType == _SP.CommonEnumType.EnmHouseType.Surround and NavSystem and NavSystem:IsSurroundHouseTracked(HouseID) then
    NavSystem:RemoveSurroundHouseTrackedTag(HouseID)
    if self.TempSurroundTrackState then
      self.TempSurroundTrackState[HouseID] = nil
    end
    ButtonText = _SP.MultiLanguageManager:GetLanguageTransData(SubModuleConfig.TextID_Track)
    self.CurTrackID = 0
    self.ParentSubModule:TrackDataReport_House_UntrackClick(HouseID, TrackHouseType)
  else
    local TargetZoneID
    if HouseInfo then
      TargetZoneID = self.RealtyMainUISystem and self.RealtyMainUISystem:GetZoneIDByMapID(HouseInfo.MapID) or nil
    end
    if TargetZoneID and self.RealtyMainUISystem and not self.RealtyMainUISystem:IsZoneUnlocked(TargetZoneID) then
      if self.PopupModule then
        self.PopupModule:ShowToastWidgetByID(1920100193)
      end
      return
    end
    if HouseData.HouseType == _SP.CommonEnumType.EnmHouseType.Surround then
      self.TempSurroundTrackState = self.TempSurroundTrackState or {}
      self:ClearAllTempSurroundTrackTag()
      if HouseInfo and NavSystem then
        local WorldID, IconTagType = NavSystem:SetSurroundHouseTrackedTag(HouseID)
        self.TempSurroundTrackState[HouseID] = {
          WorldID = WorldID,
          IconTagType = IconTagType,
          HouseInfo = HouseInfo
        }
        if WorldID and IconTagType then
          TrackWorldID = WorldID
          TrackTagType = IconTagType
        end
      else
        _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen:HandleTrackEvent Surround HouseInfo missing, HouseID=%s", tostring(HouseID))
      end
    else
      HouseRegionSubModule:SetNavPoint(HouseID)
      if self.HouseModule and not self.HouseModule:IsUnlockHouse(HouseID) then
        HouseRegionSubModule:RegisterToMap(HouseID)
      end
    end
    self.CurTrackID = HouseID
    ButtonText = _SP.MultiLanguageManager:GetLanguageTransData(SubModuleConfig.TextID_CancelTrack)
    self.ParentSubModule:TrackDataReport_House_TrackClick(HouseID, TrackHouseType)
    if HouseInfo then
      local WorldID = TrackWorldID or HouseInfo.WorldID or self.RealtyMainUISystem:GetHouseWorldID(HouseInfo.MapID)
      if self.HouseModule then
        self.HouseModule:SetNotNeedTransition(true)
      end
      _SP.SystemFunctionController:SwitchMutexGroup("BigMapPanel", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "SystemJump", {
        IntArgs = {
          WorldID,
          TrackTagType,
          HouseID
        }
      }, false)
    else
      _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen:HandleTrackEvent HouseInfo missing, HouseID=%s", tostring(HouseID))
    end
    return
  end
  if IsNeedTrackWidget then
    local HouseList = HouseData.HouseList
    if HouseList and #HouseList > 0 then
      for EachIndex, EachHouseID in ipairs(HouseList) do
        local EachWidgetControllerID = self.CenterSlotWidgetList[EachIndex]
        if EachWidgetControllerID then
          local TrackWidget = _SP.UIManager:GetViewModel(self.ParentSubModule.ViewModelID):GetWidgetLuaObjectByID(EachWidgetControllerID)
          if TrackWidget then
            TrackWidget:RefreshHouseInfo(EachHouseID, self.CurSurroundID, self.CurTrackID)
          end
        end
      end
    end
  end
  local BtnLocation
  if HouseData.HouseType == _SP.CommonEnumType.EnmHouseType.LandMark then
    local EstateWidget = self.WidgetBP.UMG_RS_Details_Landmark
    if EstateWidget and EstateWidget.UMG_RS_Show then
      BtnLocation = EstateWidget.UMG_RS_Show.Btn_Location
    end
  elseif HouseData.HouseType == _SP.CommonEnumType.EnmHouseType.Central then
    local EstateWidget = self.WidgetBP.UMG_RS_Details_PrimaryEstate
    if EstateWidget and EstateWidget.UMG_RS_Show then
      BtnLocation = EstateWidget.UMG_RS_Show.Btn_Location
    end
  elseif HouseData.HouseType == _SP.CommonEnumType.EnmHouseType.Intel then
    local EstateWidget = self.WidgetBP.UMG_RS_Details_IntelEstate
    if EstateWidget and EstateWidget.UMG_RS_Show then
      BtnLocation = EstateWidget.UMG_RS_Show.Btn_Location
    end
  elseif HouseData.HouseType == _SP.CommonEnumType.EnmHouseType.Surround then
    local EstateWidget = self.WidgetBP.UMG_RS_Details_NearbyEstate
    if EstateWidget and EstateWidget.UMG_RS_Show then
      BtnLocation = EstateWidget.UMG_RS_Show.Btn_Location
    end
  end
  if BtnLocation and BtnLocation.WBPSetText then
    BtnLocation:WBPSetText(ButtonText)
  end
end

function c_UMG_RealtySystem_DetailsScreen:HandleSecondConfirm(TitleID, ContentID, OnConfirmFunction, OnCancelFunction, ...)
  local PopUpSubModule = self:GetOtherSubModule("Popup")
  if not PopUpSubModule then
    _SP.Logger.LogFormat("s_CSM_CAPUI_ConfirmAndPauseUI:TryQuit PopUpSubModule is nil")
    return
  end
  local PopSystem = PopUpSubModule:GetSubModuleSystem("PopupSystem")
  if not PopSystem then
    _SP.Logger.LogFormat("c_UMG_Mail_Main_Panel:Button_Receive_OnClicked PopSystem is nil")
    return
  end
  local SubModuleConfig = self.RealtySystemModule.SubModuleConfig
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(TitleID or SubModuleConfig.TextID_RecallConfirmTitle)
  args.content = _SP.MultiLanguageManager:TryGetLocalizedText(ContentID or SubModuleConfig.TextID_RecallConfirmContent, nil, ...)
  args.confirmCallBack = OnConfirmFunction
  args.cancelCallBack = OnCancelFunction
  args.luaObject = self
  PopSystem:OnOpenDialog(args)
end

function c_UMG_RealtySystem_DetailsScreen:HandleRecallEvent()
  local HouseID = self.CustomViewTabList[self.CurSelectCustomViewIndex].HouseID
  self.HouseModule:CancelDispatch(HouseID)
end

function c_UMG_RealtySystem_DetailsScreen:HandleCancellEvent()
end

function c_UMG_RealtySystem_DetailsScreen:HandlePurchaseConfirmEvent()
  local HouseID = self.CustomViewTabList[self.CurSelectCustomViewIndex].HouseID
  self.HouseModule:Req_HouseV2Buy(HouseID)
end

function c_UMG_RealtySystem_DetailsScreen:HandlePurchaseCancelEvent()
end

function c_UMG_RealtySystem_DetailsScreen:HandleSurroundPurchaseConfirmEvent()
  self.HouseModule:Req_HouseV2Buy(self.CurSurroundID)
end

function c_UMG_RealtySystem_DetailsScreen:HandleHousePurchaseSecondConfirm()
  self:HandlePurchaseConfirmEvent()
end

function c_UMG_RealtySystem_DetailsScreen:HandleSurroundPurchaseSecondConfirm()
  self:HandleSurroundPurchaseConfirmEvent()
end

function c_UMG_RealtySystem_DetailsScreen:GetDispatchIdentityByHouseID(HouseID)
  local DispatchIdentityList = self.HouseDispatch.DispatchIdentity
  local DispatchElementList = self.HouseDispatch.DispatchElement
  local ElementOrIdentityNeedList = {}
  if DispatchIdentityList then
    local CharacterInfo = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_IdentityTable)
    for _, IdentityInfo in pairs(DispatchIdentityList) do
      local IconPath = CharacterInfo[IdentityInfo.Identity].IconPath
      table.insert(ElementOrIdentityNeedList, {
        IconPath,
        IdentityInfo.Count
      })
    end
  end
  if DispatchElementList then
    local ElementInfo = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable)
    for _, Element in pairs(DispatchElementList) do
      local IconPath = ElementInfo[Element.ElementType].ElementIconColor
      table.insert(ElementOrIdentityNeedList, {
        IconPath,
        Element.Count
      })
    end
  end
  return ElementOrIdentityNeedList
end

function c_UMG_RealtySystem_DetailsScreen:GetTimeFormat(seconds)
  if not seconds or seconds < 0 then
    seconds = 0
  end
  seconds = math.floor(seconds)
  local h = math.floor(seconds / 3600)
  local m = math.floor(seconds / 60) - h * 60
  local s = seconds - h * 3600 - m * 60
  local Hstr = h < 10 and "0" .. h or h
  local Mstr = m < 10 and "0" .. m or m
  local Sstr = s < 10 and "0" .. s or s
  return table.concat({
    Hstr,
    Mstr,
    Sstr
  }, ":")
end

function c_UMG_RealtySystem_DetailsScreen:GetDispatchLimit()
  local CurrentGrade = self.HouseModule:GetCurrentGrade()
  local DispatchLimit
  local P_HouseGradeTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseGradeTable, CurrentGrade)
  if P_HouseGradeTableRow then
    if P_HouseGradeTableRow.DispatchLimit then
      DispatchLimit = P_HouseGradeTableRow.DispatchLimit
    else
      _SP.Logger.LogCfgError("P_HouseGradeTable", CurrentGrade, "DispatchLimit", "c_UMG_RealtySystem_ListScreen:GetDispatchLimit: P_HouseGradeTableRow.DispatchLimit is nil! CurrentGrade:%s", CurrentGrade)
    end
  else
    _SP.Logger.LogCfgError("P_HouseGradeTable", CurrentGrade, nil, "c_UMG_RealtySystem_ListScreen:GetDispatchLimit: P_HouseGradeTableRow is nil! CurrentGrade:%s", CurrentGrade)
  end
  return DispatchLimit
end

function c_UMG_RealtySystem_DetailsScreen:GetTextUseID(TextID, ...)
  local Text = _SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(TextID))
  for index, value in ipairs({
    ...
  }) do
    Text = string.gsub(Text, "{" .. index - 1 .. "}", tostring(value or ""))
  end
  return Text
end

function c_UMG_RealtySystem_DetailsScreen:GetHouseInfoName(HouseID)
  if self.RealtyMainUISystem == nil then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen:GetHouseInfoName: RealtyMainUISystem is nil!")
    return ""
  end
  local HouseInfoList = self.RealtyMainUISystem:GetHouseInfoList()
  if not HouseInfoList then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen:GetHouseInfoName: HouseInfoList is nil!")
    return ""
  end
  local HouseInfo = HouseInfoList[HouseID]
  if not HouseInfo then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen:GetHouseInfoName: HouseInfo is nil!, HouseID:" .. HouseID)
    return ""
  end
  return HouseInfo.BusinessName or ""
end

function c_UMG_RealtySystem_DetailsScreen:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  return true
end

function c_UMG_RealtySystem_DetailsScreen:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger then
    local Direction
    if UIInputEvent.NavInputKey == UE.EUINavigationInputKey.LThumbstick_Top or UIInputEvent.NavInputKey == UE.EUINavigationInputKey.DPad_Top then
      Direction = self.ParentSubModule.SubModuleConfig.EnumDirection.Top
    elseif UIInputEvent.NavInputKey == UE.EUINavigationInputKey.LThumbstick_Bottom or UIInputEvent.NavInputKey == UE.EUINavigationInputKey.DPad_Bottom then
      Direction = self.ParentSubModule.SubModuleConfig.EnumDirection.Bottom
    elseif UIInputEvent.NavInputKey == UE.EUINavigationInputKey.LThumbstick_Left or UIInputEvent.NavInputKey == UE.EUINavigationInputKey.DPad_Left then
      Direction = self.ParentSubModule.SubModuleConfig.EnumDirection.Left
    elseif UIInputEvent.NavInputKey == UE.EUINavigationInputKey.LThumbstick_Right or UIInputEvent.NavInputKey == UE.EUINavigationInputKey.DPad_Right then
      Direction = self.ParentSubModule.SubModuleConfig.EnumDirection.Right
    end
    if self.CurrentHandler and self.CurrentHandler.HouseType == _SP.CommonEnumType.EnmHouseType.Surround and Direction then
      local HouseID = self:CalculateNextHouseID(Direction)
      if 0 ~= HouseID then
        self:OnClickCenterSlot(HouseID)
      end
    end
  end
  return false
end

function c_UMG_RealtySystem_DetailsScreen:CalculateNextHouseID(Direction)
  if not _SP.SPUtil.TableContains(self.ParentSubModule.SubModuleConfig.EnumDirection, Direction) then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen:CalculateNextHouseID Direction invalid! Direction: %s", Direction)
    return 0
  end
  local CurrentHouseData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HouseTable, self.CurSurroundID)
  if not CurrentHouseData then
    _SP.Logger.LogCfgError("C_HouseTable", self.CurSurroundID, nil, "c_UMG_RealtySystem_DetailsScreen:CalculateNextHouseID CurrentHouseData is nil! CurSurroundID: %s", self.CurSurroundID)
    return 0
  end
  local CurPos = CurrentHouseData.Surround2DPos
  if not CurPos then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen:CalculateNextHouseID CurPos is nil! CurSurroundID: %s", self.CurSurroundID)
    return 0
  end
  local TargetHouseID = 0
  local TempValue
  if self.CurSurroundID and 0 ~= self.CurSurroundID and self.CurSurroundIDList and #self.CurSurroundIDList > 0 then
    for _, HouseID in ipairs(self.CurSurroundIDList) do
      if HouseID ~= self.CurSurroundID then
        local HouseData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HouseTable, HouseID)
        if not HouseData then
          _SP.Logger.LogCfgError("C_HouseTable", HouseID, nil, "c_UMG_RealtySystem_DetailsScreen:CalculateNextHouseID HouseData is nil! HouseID: %s", HouseID)
        end
        local Pos = HouseData and HouseData.Surround2DPos or nil
        if not Pos then
          _SP.Logger.LogWarn("c_UMG_RealtySystem_DetailsScreen:CalculateNextHouseID Pos is nil! HouseID: %s", HouseID)
        end
        if HouseData and Pos then
          if Direction == self.ParentSubModule.SubModuleConfig.EnumDirection.Top then
            if Pos.y < CurPos.y then
              if not TempValue then
                TargetHouseID = HouseID
                TempValue = Pos.y
              elseif TempValue > Pos.y then
                TargetHouseID = HouseID
                TempValue = Pos.y
              end
            end
          elseif Direction == self.ParentSubModule.SubModuleConfig.EnumDirection.Bottom then
            if Pos.y > CurPos.y then
              if not TempValue then
                TargetHouseID = HouseID
                TempValue = Pos.y
              elseif TempValue > Pos.y then
                TargetHouseID = HouseID
                TempValue = Pos.y
              end
            end
          elseif Direction == self.ParentSubModule.SubModuleConfig.EnumDirection.Left then
            if Pos.x < CurPos.x then
              if not TempValue then
                TargetHouseID = HouseID
                TempValue = Pos.x
              elseif TempValue > Pos.x then
                TargetHouseID = HouseID
                TempValue = Pos.x
              end
            end
          elseif Direction == self.ParentSubModule.SubModuleConfig.EnumDirection.Right and Pos.x > CurPos.x then
            if not TempValue then
              TargetHouseID = HouseID
              TempValue = Pos.x
            elseif TempValue > Pos.x then
              TargetHouseID = HouseID
              TempValue = Pos.x
            end
          end
        end
      end
    end
  end
  return TargetHouseID
end

function c_UMG_RealtySystem_DetailsScreen:RenderDetailsCommonSlotsExclusive(activeSlotName)
  self:SetWidgetLuaBindingValue("UMG_Common_Empty_Visibility", UE.ESlateVisibility.Collapsed)
  for _, slot in ipairs(EstateContextBase.AllSlotNames) do
    local visibility = slot == activeSlotName and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
    self:SetWidgetLuaBindingValue(slot .. "_Visibility", visibility)
  end
end

function c_UMG_RealtySystem_DetailsScreen:RenderDetailsCommonHeadInfo(middleName, name, propertyTextID, propertyNameStr)
  local nameKey = string.format("UMG_RS_Details_%s_UMG_RS_Show_Text_Name_Text", middleName)
  local propertyKey = string.format("UMG_RS_Details_%s_UMG_RS_Show_Text_Property_Text", middleName)
  if "InteriorEstate" == middleName then
    propertyNameStr = UE.USPFunctionLibrary.NamedFormatText_CPP(propertyNameStr or "", _SP.LocalizeUtil.GetScenarioArgs())
  end
  self:SetWidgetLuaBindingValue(nameKey, name)
  self:SetWidgetLuaBindingLocalizedText(propertyKey, propertyTextID, nil, propertyNameStr)
end

function c_UMG_RealtySystem_DetailsScreen:RenderDetailsCommonHeadLevel(middleName, level, levelTextID, hasLevel)
  local primaryEstateKey = string.format("UMG_RS_Details_%s_UMG_RS_Show_PrimaryEstate_Visibility", middleName)
  if hasLevel then
    local levelKey = string.format("UMG_RS_Details_%s_UMG_RS_Show_Text_Level_Text", middleName)
    self:SetWidgetLuaBindingValue(primaryEstateKey, UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingLocalizedText(levelKey, levelTextID, nil, level)
  else
    self:SetWidgetLuaBindingValue(primaryEstateKey, UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_RealtySystem_DetailsScreen:RenderDetailsCommonPurchasedToggle(middleName, isPurchased)
  local purchasedKey = string.format("UMG_RS_Details_%s_Purchased_Visibility", middleName)
  local notPurchasedKey = string.format("UMG_RS_Details_%s_Notpurchased_Visibility", middleName)
  self:SetWidgetLuaBindingValue(purchasedKey, isPurchased and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue(notPurchasedKey, isPurchased and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_RealtySystem_DetailsScreen:RenderDetailsCommonNotPurchasedTitles(middleName, attrTitleID, requireTitleID, priceTitleID)
  local priceKey = string.format("UMG_RS_Details_%s_UMG_RS_Item_Price_Text_Title_Text", middleName)
  self:SetWidgetLuaBindingLocalizedText(priceKey, priceTitleID)
end

function c_UMG_RealtySystem_DetailsScreen:RenderDetailsCommonNotPurchasedConditionalTitles(middleName, itemRewardID, rewardID, earningsID)
  local itemRewardKey = string.format("UMG_RS_Details_%s_UMG_RS_Item_Reward_Text_Title_Text", middleName)
  if self.GeneratedVMBindInfo_ReadOnly[itemRewardKey] then
    self:SetWidgetLuaBindingLocalizedText(itemRewardKey, itemRewardID)
  end
  local rewardKey = string.format("UMG_RS_Details_%s_UMG_RS_PatrolReward_Text_Title_Text", middleName)
  if self.GeneratedVMBindInfo_ReadOnly[rewardKey] then
    self:SetWidgetLuaBindingLocalizedText(rewardKey, rewardID)
  end
  local earningsKey = string.format("UMG_RS_Details_%s_UMG_RS_Item_Earnings_Text_Title_Text", middleName)
  if self.GeneratedVMBindInfo_ReadOnly[earningsKey] then
    self:SetWidgetLuaBindingLocalizedText(earningsKey, earningsID)
  end
end

function c_UMG_RealtySystem_DetailsScreen:RenderDetailsCommonNotPurchasedTipHide(middleName)
  local tipKey = string.format("UMG_RS_Details_%s_UMG_Tip_Purchase_Visibility", middleName)
  self:SetWidgetLuaBindingValue(tipKey, UE.ESlateVisibility.Collapsed)
end

function c_UMG_RealtySystem_DetailsScreen:RenderDetailsCommonNotPurchasedPrice(middleName, priceText, priceColor)
  local priceKey = string.format("UMG_RS_Details_%s_UMG_RS_Item_Price_Text_Price_Text", middleName)
  local priceColorKey = string.format("UMG_RS_Details_%s_UMG_RS_Item_Price_Text_Price_ColorAndOpacity", middleName)
  self:SetWidgetLuaBindingValue(priceKey, priceText)
  self:SetWidgetLuaBindingValue(priceColorKey, priceColor)
end

function c_UMG_RealtySystem_DetailsScreen:RenderDetailsCommonNotPurchasedEarningsValue(middleName, yieldText)
  local key = string.format("UMG_RS_Details_%s_UMG_RS_Item_Earnings_Text_YieldPerUnit_Text", middleName)
  if self.GeneratedVMBindInfo_ReadOnly[key] then
    self:SetWidgetLuaBindingValue(key, yieldText)
  end
end

function c_UMG_RealtySystem_DetailsScreen:RenderDetailsCommonNotPurchasedEarningsState(middleName, swStateIndex)
  local key = string.format("UMG_RS_Details_%s_UMG_RS_Item_Earnings_SW_State_ActiveWidgetIndex", middleName)
  if self.GeneratedVMBindInfo_ReadOnly[key] then
    self:SetWidgetLuaBindingValue(key, swStateIndex)
  end
end

function c_UMG_RealtySystem_DetailsScreen:RenderDetailsCommonBg(middleName, isPurchased)
  local key = string.format("UMG_RS_Details_%s_UMG_RS_Show_SW_Bg_ActiveWidgetIndex", middleName)
  self:SetWidgetLuaBindingValue(key, isPurchased and 1 or 0)
end

function c_UMG_RealtySystem_DetailsScreen:RenderLandmarkPurchaseTipVisibility(visibility)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_Landmark_UMG_Tip_Purchase_Visibility", visibility)
end

function c_UMG_RealtySystem_DetailsScreen:RenderLandmarkPurchasedTitles(patrolTeamTextID, dispatchRewardTextID)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_Landmark_UMG_RS_PatrolTeam_UMG_Common_Label_Text_Title_Text", patrolTeamTextID)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_Landmark_UMG_RS_PatrolReward_Text_Title_Text", dispatchRewardTextID)
end

function c_UMG_RealtySystem_DetailsScreen:RenderLandmarkNotPurchasedTitles(itemRewardTextID, rewardTextID, earningsTextID)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_Landmark_UMG_RS_Item_Reward_UMG_Common_Label_Text_Title_Text", itemRewardTextID)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_Landmark_UMG_RS_Item_Reward_Text_Title_Text", itemRewardTextID)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_Landmark_UMG_RS_PatrolReward_Text_Title_Text", rewardTextID)
end

function c_UMG_RealtySystem_DetailsScreen:RenderLandmarkPatrolTipShow()
  self:SetWidgetLuaBindingValue("UMG_RS_Details_Landmark_UMG_Tip_Patrol_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_RealtySystem_DetailsScreen:RenderLandmarkPatrolLimitText(textID, curCount, limitCount)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_Landmark_UMG_Tip_Patrol_Text_Limit_Text", textID, nil, curCount, limitCount)
end

function c_UMG_RealtySystem_DetailsScreen:RenderLandmarkPatrolNotDeployed(cdText, contentOpacity)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_Landmark_UMG_RS_PatrolTeam_Ol_Content_RenderOpacity", contentOpacity or 1)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_Landmark_UMG_RS_PatrolTeam_Ol_NotFinished_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_Landmark_UMG_RS_PatrolTeam_Ol_Finished_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_Landmark_UMG_RS_PatrolTeam_ProgressBar_Percent", 0)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_Landmark_UMG_RS_PatrolTeam_Text_CD_Text", cdText)
end

function c_UMG_RealtySystem_DetailsScreen:RenderLandmarkPatrolDeployed(textIDCompleted)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_Landmark_UMG_RS_PatrolTeam_Ol_Content_RenderOpacity", 1)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_Landmark_UMG_RS_PatrolTeam_Ol_NotFinished_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_Landmark_UMG_RS_PatrolTeam_Ol_Finished_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_Landmark_UMG_RS_PatrolTeam_Text_Finished_Text", textIDCompleted)
end

function c_UMG_RealtySystem_DetailsScreen:RenderLandmarkPatrolButtonState(swBtnIndex, btnClickVisibility)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_Landmark_SW_Btn_ActiveWidgetIndex", swBtnIndex)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_Landmark_UMG_RS_PatrolTeam_Btn_Click_Visibility", btnClickVisibility)
end

function c_UMG_RealtySystem_DetailsScreen:RenderLandmarkDeployingComplete(textIDCompleted)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_Landmark_SW_Btn_ActiveWidgetIndex", 1)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_Landmark_UMG_RS_PatrolTeam_Ol_Content_RenderOpacity", 1)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_Landmark_UMG_RS_PatrolTeam_Ol_NotFinished_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_Landmark_UMG_RS_PatrolTeam_Ol_Finished_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_Landmark_UMG_RS_PatrolTeam_Text_Finished_Text", textIDCompleted)
end

function c_UMG_RealtySystem_DetailsScreen:RenderLandmarkDeployingProgress(progress, remainText)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_Landmark_UMG_RS_PatrolTeam_Ol_Content_RenderOpacity", 1)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_Landmark_UMG_RS_PatrolTeam_Ol_NotFinished_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_Landmark_UMG_RS_PatrolTeam_Ol_Finished_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_Landmark_UMG_RS_PatrolTeam_ProgressBar_Percent", 1 - progress)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_Landmark_UMG_RS_PatrolTeam_Text_CD_Text", remainText)
end

function c_UMG_RealtySystem_DetailsScreen:RenderPrimaryShowLevelVisibility(visibility)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_PrimaryEstate_UMG_RS_Show_Text_Level_Visibility", visibility)
end

function c_UMG_RealtySystem_DetailsScreen:RenderPrimaryPurchasedTitles(stationedTeamTextID, earningsTitleID, levelTitleID)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_PrimaryEstate_UMG_RS_StationedTeam_UMG_Common_Label_Text_Title_Text", stationedTeamTextID)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Earnings_1_Text_Title_Text", earningsTitleID)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Level_Text_Title_Text", levelTitleID)
end

function c_UMG_RealtySystem_DetailsScreen:RenderPrimaryPurchaseTipVisibility(visibility)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_PrimaryEstate_UMG_Tip_Purchase_Visibility", visibility)
end

function c_UMG_RealtySystem_DetailsScreen:RenderPrimaryPurchasedEarningsValue(yieldText, earningsTitleID)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Earnings_1_Text_Title_Text", earningsTitleID)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Earnings_1_Text_YieldPerUnit_Text", yieldText)
end

function c_UMG_RealtySystem_DetailsScreen:RenderPrimaryStationedTextRaw(text)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_PrimaryEstate_UMG_RS_PatrolTeam_Text_PrimaryEstate_Text", text)
end

function c_UMG_RealtySystem_DetailsScreen:RenderPrimaryStationedTextLocalized(textID)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_PrimaryEstate_UMG_RS_PatrolTeam_Text_PrimaryEstate_Text", textID)
end

function c_UMG_RealtySystem_DetailsScreen:RenderPrimaryUpgradeBtnRootShow()
  self:SetWidgetLuaBindingValue("UMG_RS_Details_PrimaryEstate_SW_Btn_Purchased_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_RealtySystem_DetailsScreen:RenderPrimaryUpgradePanelMaxLevel(textIDLimited)
  local SubModuleConfig = self.RealtySystemModule.SubModuleConfig
  self:SetWidgetLuaBindingValue("UMG_RS_Details_PrimaryEstate_SW_Btn_Purchased_ActiveWidgetIndex", SubModuleConfig.ESWBtnPurchased.LimitedText)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_PrimaryEstate_Btn_LimitedText_WidgetSwitcher_ActiveWidgetIndex", SubModuleConfig.EBtnLimitedTextState.MaxLevel)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_PrimaryEstate_Btn_LimitedText_Text_Limited_Text", textIDLimited)
end

function c_UMG_RealtySystem_DetailsScreen:RenderPrimaryUpgradePanelLevelInsufficient(textIDLimited)
  local SubModuleConfig = self.RealtySystemModule.SubModuleConfig
  self:SetWidgetLuaBindingValue("UMG_RS_Details_PrimaryEstate_SW_Btn_Purchased_ActiveWidgetIndex", SubModuleConfig.ESWBtnPurchased.LimitedText)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_PrimaryEstate_Btn_LimitedText_WidgetSwitcher_ActiveWidgetIndex", SubModuleConfig.EBtnLimitedTextState.LevelInsufficient)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_PrimaryEstate_Btn_LimitedText_Text_Limited_Text", textIDLimited)
end

function c_UMG_RealtySystem_DetailsScreen:RenderPrimaryUpgradePanelLevelInsufficientRaw(rawText)
  local SubModuleConfig = self.RealtySystemModule.SubModuleConfig
  self:SetWidgetLuaBindingValue("UMG_RS_Details_PrimaryEstate_SW_Btn_Purchased_ActiveWidgetIndex", SubModuleConfig.ESWBtnPurchased.LimitedText)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_PrimaryEstate_Btn_LimitedText_WidgetSwitcher_ActiveWidgetIndex", SubModuleConfig.EBtnLimitedTextState.LevelInsufficient)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_PrimaryEstate_Btn_LimitedText_Text_Limited_Text", rawText or "")
end

function c_UMG_RealtySystem_DetailsScreen:RenderPrimaryUpgradePanelUpgradable(textIDUpgrade)
  local SubModuleConfig = self.RealtySystemModule.SubModuleConfig
  self:SetWidgetLuaBindingValue("UMG_RS_Details_PrimaryEstate_SW_Btn_Purchased_ActiveWidgetIndex", SubModuleConfig.ESWBtnPurchased.Upgrade)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_PrimaryEstate_Btn_Upgrade_Text_Info_Text", textIDUpgrade)
end

function c_UMG_RealtySystem_DetailsScreen:RenderPrimaryItemLevel(currentLevel, nextLevel, isMaxLevel)
  local LevelTextID = self.RealtySystemModule.SubModuleConfig.TextID_HouseSingleLevel
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Level_Text_Level_Text", LevelTextID, nil, currentLevel)
  if isMaxLevel then
    self:SetWidgetLuaBindingValue("UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Level_Text_NextLevel_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Level_Text_NextLevel_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Level_Text_NextLevel_Text", LevelTextID, nil, nextLevel)
  end
end

function c_UMG_RealtySystem_DetailsScreen:RenderPrimaryItemLevelMaxToggle(isMaxLevel)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Level_NotMax_Visibility", isMaxLevel and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Level_Max_Visibility", isMaxLevel and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_RealtySystem_DetailsScreen:RenderPrimaryItemEarningsState()
  local SubModuleConfig = self.RealtySystemModule.SubModuleConfig
  self:SetWidgetLuaBindingValue("UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Earnings_1_SW_State_ActiveWidgetIndex", SubModuleConfig.EItemEarningsState.Purchased)
end

function c_UMG_RealtySystem_DetailsScreen:RenderPrimaryItemEarningsMaxLevel(currentIncome)
  local MinuteText = _SP.MultiLanguageManager:GetLanguageTransData(self.RealtySystemModule.SubModuleConfig.TextID_PerMinute) or ""
  self:SetWidgetLuaBindingValue("UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Earnings_1_Text_YieldPerUnit_Now_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Earnings_1_Text_YieldPerUnit_Next_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Earnings_1_Text_YieldPerUnit_Max_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Earnings_1_Text_YieldPerUnit_Max_Text", "+" .. tostring(currentIncome) .. MinuteText)
end

function c_UMG_RealtySystem_DetailsScreen:RenderPrimaryItemEarningsNotMax(currentIncome, nextIncome)
  local MinuteText = _SP.MultiLanguageManager:GetLanguageTransData(self.RealtySystemModule.SubModuleConfig.TextID_PerMinute) or ""
  self:SetWidgetLuaBindingValue("UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Earnings_1_Text_YieldPerUnit_Now_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Earnings_1_Text_YieldPerUnit_Now_Text", "+" .. tostring(currentIncome) .. MinuteText)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Earnings_1_Text_YieldPerUnit_Next_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Earnings_1_Text_YieldPerUnit_Next_Text", "+" .. tostring(nextIncome) .. MinuteText)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_PrimaryEstate_UMG_RS_Item_Earnings_1_Text_YieldPerUnit_Max_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_RealtySystem_DetailsScreen:RenderPrimaryCurrencyHide()
  self:SetWidgetLuaBindingValue("UMG_RS_Details_PrimaryEstate_UMG_RS_Details_Currency_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_RealtySystem_DetailsScreen:RenderPrimaryCurrencyShow(currencyText)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_PrimaryEstate_UMG_RS_Details_Currency_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_PrimaryEstate_UMG_RS_Details_Currency_Text_CurrencyNum_Text", currencyText)
end

function c_UMG_RealtySystem_DetailsScreen:RenderPrimaryCurrencyColor(color, bMoneyOk)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_PrimaryEstate_UMG_RS_Details_Currency_Text_CurrencyNum_ColorAndOpacity", color)
  self.WidgetBP.UMG_RS_Details_PrimaryEstate.Btn_Upgrade:WBPSetDisable(true ~= bMoneyOk)
end

function c_UMG_RealtySystem_DetailsScreen:RenderNearbyPurchaseTipVisibility(visibility)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_NearbyEstate_UMG_Tip_Purchase_Visibility", visibility)
end

function c_UMG_RealtySystem_DetailsScreen:RenderNearbyPurchaseTipText(textID)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_NearbyEstate_UMG_Tip_Purchase_Text_Limit_Text", textID)
end

function c_UMG_RealtySystem_DetailsScreen:RenderNearbyPurchasedEarnings(yieldText, earningsTitleID)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_NearbyEstate_UMG_RS_Item_Earnings_1_Text_Title_Text", earningsTitleID)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_NearbyEstate_UMG_RS_Item_Earnings_1_Text_YieldPerUnit_Text", yieldText)
end

function c_UMG_RealtySystem_DetailsScreen:RenderNearbyPurchasedAttrTitle(attrTitleID)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_NearbyEstate_UMG_RS_Item_Attribute_1_UMG_Common_Label_Text_Title_Text", attrTitleID)
end

function c_UMG_RealtySystem_DetailsScreen:RenderIntelRootShow()
  self:SetWidgetLuaBindingValue("UMG_RS_Details_IntelEstate_Root_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_RealtySystem_DetailsScreen:RenderIntelHeadVisibility(isLockedHeader)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_IntelEstate_UMG_RS_Show_Visibility", isLockedHeader and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_IntelEstate_UMG_RS_Show_IntelEstate_Visibility", isLockedHeader and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_RealtySystem_DetailsScreen:RenderIntelLockedHeadInfo(HouseID, propertyTextID)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_IntelEstate_UMG_RS_Show_IntelEstate_Text_Property_Text", propertyTextID)
  local IconPath = self.HouseModule:GetHouseIconPath(HouseID)
  local IntelEstateWidget = self.WidgetBP.UMG_RS_Details_IntelEstate
  if not (IconPath and IntelEstateWidget) or not IntelEstateWidget.UMG_RS_Show_IntelEstate then
    return
  end
  self._CurExpectedHeadIconPath = IconPath
  self.HeadIconLoader:LoadIcon(IconPath, self, self.OnLoadHeadIcon, IconPath, IntelEstateWidget.UMG_RS_Show_IntelEstate, "Icon_Realty")
end

function c_UMG_RealtySystem_DetailsScreen:RenderIntelCommonHeadLocationVisibility(visibility)
  local IntelEstateWidget = self.WidgetBP.UMG_RS_Details_IntelEstate
  if IntelEstateWidget and IntelEstateWidget.UMG_RS_Show and IntelEstateWidget.UMG_RS_Show.Btn_Location then
    IntelEstateWidget.UMG_RS_Show.Btn_Location:SetVisibility(visibility)
  end
end

function c_UMG_RealtySystem_DetailsScreen:RenderIntelTrackButtonText(buttonText)
  local IntelEstateWidget = self.WidgetBP.UMG_RS_Details_IntelEstate
  if IntelEstateWidget and IntelEstateWidget.UMG_RS_Show and IntelEstateWidget.UMG_RS_Show.Btn_Location then
    IntelEstateWidget.UMG_RS_Show.Btn_Location:WBPSetText(buttonText)
  end
end

function c_UMG_RealtySystem_DetailsScreen:RenderIntelRootVisibility(activeState)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_IntelEstate_NotFound_Visibility", "NotFound" == activeState and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_IntelEstate_Notpurchased_Visibility", "Notpurchased" == activeState and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_IntelEstate_Purchased_Visibility", "Purchased" == activeState and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_IntelEstate_SW_Btn_Notpurchased_Visibility", ("NotFound" == activeState or "Notpurchased" == activeState) and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_RealtySystem_DetailsScreen:RenderIntelNotFoundTitles(progressTitleID, getMethodTitleID)
  self:RenderIntelItemInfoTitle(progressTitleID)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_IntelEstate_UMG_RS_Item_GetMethod_Text_Title_Text", getMethodTitleID)
end

function c_UMG_RealtySystem_DetailsScreen:RenderIntelGetMethodTitle(titleID)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_IntelEstate_UMG_RS_Item_GetMethod_Text_Title_Text", titleID)
end

function c_UMG_RealtySystem_DetailsScreen:RenderIntelItemInfoTitle(titleID)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_IntelEstate_UMG_RS_Item_Info_UMG_Common_Label_Text_Title_Text", titleID)
end

function c_UMG_RealtySystem_DetailsScreen:RenderIntelGetMethodVisibility(visibility)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_IntelEstate_UMG_RS_Item_GetMethod_Visibility", visibility)
end

function c_UMG_RealtySystem_DetailsScreen:RenderIntelNotFoundProgress(progressText, hasProgress)
  if hasProgress then
    self:SetWidgetLuaBindingValue("UMG_RS_Details_IntelEstate_UMG_RS_Item_Info_Text_Progress_Text", progressText)
    self:SetWidgetLuaBindingValue("UMG_RS_Details_IntelEstate_UMG_RS_Item_Info_Text_Progress_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("UMG_RS_Details_IntelEstate_UMG_RS_Item_Info_Text_Progress_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_RealtySystem_DetailsScreen:RenderIntelNotFoundButton()
  self:SetWidgetLuaBindingValue("UMG_RS_Details_IntelEstate_SW_Btn_Notpurchased_ActiveWidgetIndex", 1)
end

function c_UMG_RealtySystem_DetailsScreen:RenderIntelPurchasableButtonText(textID)
  local IntelEstateWidget = self.WidgetBP.UMG_RS_Details_IntelEstate
  if IntelEstateWidget and IntelEstateWidget.Btn_Purchasable then
    IntelEstateWidget.Btn_Purchasable:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(textID))
  end
end

function c_UMG_RealtySystem_DetailsScreen:RenderIntelNotPurchasedTitles(attrTitleID, requireTitleID, priceTitleID, earningsTitleID)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_IntelEstate_UMG_RS_Item_Price_Text_Title_Text", priceTitleID)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_IntelEstate_UMG_RS_Item_Earnings_Text_Title_Text", earningsTitleID)
end

function c_UMG_RealtySystem_DetailsScreen:RenderIntelNotPurchasedEarnings(yieldText)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_IntelEstate_UMG_RS_Item_Earnings_Text_YieldPerUnit_Text", yieldText)
end

function c_UMG_RealtySystem_DetailsScreen:RenderIntelNotPurchasedPrice(priceText, priceColor)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_IntelEstate_UMG_RS_Item_Price_Text_Price_Text", priceText)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_IntelEstate_UMG_RS_Item_Price_Text_Price_ColorAndOpacity", priceColor)
end

function c_UMG_RealtySystem_DetailsScreen:RenderIntelPurchaseTipVisibility(visibility)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_IntelEstate_UMG_Tip_Purchase_Visibility", visibility)
end

function c_UMG_RealtySystem_DetailsScreen:RenderIntelPurchasedName(name)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_IntelEstate_UMG_RS_Show_Text_Name_Text", name)
end

function c_UMG_RealtySystem_DetailsScreen:RenderIntelPurchasedEarnings(yieldText, earningsTitleID)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_IntelEstate_UMG_RS_Item_Earnings_1_UMG_Common_Label_Text_Title_Text", earningsTitleID)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_IntelEstate_UMG_RS_Item_Earnings_1_Text_YieldPerUnit_Text", yieldText)
end

function c_UMG_RealtySystem_DetailsScreen:RenderIntelPurchasedCollectVisibility(visibility)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_IntelEstate_UMG_RS_Collect_Visibility", visibility)
end

function c_UMG_RealtySystem_DetailsScreen:RenderIntelPurchasedCollectEfficiencyTitle(textID)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_IntelEstate_UMG_RS_Collect_Txt_Efficiency_Text", textID)
end

function c_UMG_RealtySystem_DetailsScreen:RenderIntelPurchasedCollectPrice(text)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_IntelEstate_UMG_RS_Collect_Txt_Price_Text", text or "")
end

function c_UMG_RealtySystem_DetailsScreen:RenderIntelPurchasedArchitectureTitle(textID)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_IntelEstate_Txt_Architecture_Text", textID)
end

function c_UMG_RealtySystem_DetailsScreen:RenderIntelPurchasedCharacterCount(text)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_IntelEstate_Txt_Num_Text", text or "")
end

function c_UMG_RealtySystem_DetailsScreen:RenderIntelPurchasedCharacterList(count)
  local Widget = self.WidgetBP.UMG_RS_Details_IntelEstate
  if Widget and Widget.List_Character then
    Widget.List_Character:BP_ResetItems(count or 0)
  end
end

function c_UMG_RealtySystem_DetailsScreen:RenderIntelPurchasedManageBtnText(textID)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_IntelEstate_Btn_Manage_Text_Info_Text", textID)
end

function c_UMG_RealtySystem_DetailsScreen:RenderIntelPurchasedCharacterSkill(title, desc)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_IntelEstate_Txt_Character_Title_Text", title or "")
  self:SetWidgetLuaBindingValue("UMG_RS_Details_IntelEstate_Txt_Character_Describe_Text", desc or "")
  self:SetWidgetLuaBindingValue("UMG_RS_Details_IntelEstate_Txt_Character_Title_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_IntelEstate_Txt_Character_Describe_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_RealtySystem_DetailsScreen:RenderIntelPurchasedCharacterEmpty(descTextID)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_IntelEstate_Txt_Character_Title_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_IntelEstate_Txt_Character_Describe_Text", "")
  self:SetWidgetLuaBindingValue("UMG_RS_Details_IntelEstate_Txt_Character_Describe_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_RealtySystem_DetailsScreen:RenderInteriorEstateCohabitantList(CohabitantConfig)
  local MaxResidentCount = 5
  local EState = {
    NotFound = 1,
    NotPurchased = 2,
    Purchased = 3
  }
  if CohabitantConfig then
    if CohabitantConfig.State ~= EState.Purchased then
      self:SetWidgetLuaBindingValue("UMG_RS_Details_InteriorEstate_UMG_RS_Item_Cohabitant_List_Panel_Purchase_Visibility", UE.ESlateVisibility.Collapsed)
    else
      self:SetWidgetLuaBindingValue("UMG_RS_Details_InteriorEstate_UMG_RS_Item_Cohabitant_List_Panel_Purchase_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetBP.UMG_RS_Details_InteriorEstate.UMG_RS_Item_Cohabitant_List.UniFallView_Avatar:BP_ResetItems(MaxResidentCount)
    end
    self:SetWidgetLuaBindingValue("UMG_RS_Details_InteriorEstate_UMG_RS_Item_Cohabitant_List_Text_CohabitantCount_Text", CohabitantConfig.ShownResidentCount)
  end
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_InteriorEstate_UMG_RS_Item_Cohabitant_List_Text_CohabitantCountTitle_Text", 1925100005)
end

function c_UMG_RealtySystem_DetailsScreen:RenderInteriorEstateRewardList(ListLen)
  local InteriorEstate = self.WidgetBP.UMG_RS_Details_InteriorEstate
  local SubModuleConfig = self.RealtySystemModule.SubModuleConfig
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_InteriorEstate_UMG_RS_Item_Reward_Text_Title_Text", SubModuleConfig.InteriorLocID.PurchaseReward)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_InteriorEstate_UMG_RS_Item_Reward_Visibility", ListLen > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  InteriorEstate.UMG_RS_Item_Reward.UniFallView_Require:BP_ResetItems(ListLen)
end

function c_UMG_RealtySystem_DetailsScreen:RenderInteriorEstateStewardSkillList(IsPurchased, ActivatedCount, TotalCount, ListLen)
  local SubModuleConfig = self.RealtySystemModule.SubModuleConfig
  local InteriorEstate = self.WidgetBP.UMG_RS_Details_InteriorEstate
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_InteriorEstate_UMG_RS_Item_StewardSkills_List_Text_Title_Text", 1925100006)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_InteriorEstate_UMG_RS_Item_StewardSkills_List_SW_State_ActiveWidgetIndex", IsPurchased and 1 or 0)
  if IsPurchased then
    self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_InteriorEstate_UMG_RS_Item_StewardSkills_List_Text_SkillNum_Purchase_Text", SubModuleConfig.InteriorLocID.LearnedCount2, nil, ActivatedCount, TotalCount)
  else
    self:SetWidgetLuaBindingValue("UMG_RS_Details_InteriorEstate_UMG_RS_Item_StewardSkills_List_Text_SkillNum_NotPurchase_Text", tostring(TotalCount))
  end
  InteriorEstate.UMG_RS_Item_StewardSkills_List.UniFallView_Skill:BP_ResetItems(ListLen)
end

function c_UMG_RealtySystem_DetailsScreen:RenderInteriorEstatePurchaseRequirement(HouseID)
  local SubModuleConfig = self.RealtySystemModule.SubModuleConfig
  local GlobalEventModule = self.RealtyDetailSystem:_GetGlobalEventModule()
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_InteriorEstate_UMG_RS_Item_Requirement_Text_Title_Text", SubModuleConfig.InteriorLocID.PurchaseCondition)
  local RequirementWidget = self.WidgetBP.UMG_RS_Details_InteriorEstate.UMG_RS_Item_Requirement
  local P_HouseData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseTable, HouseID) or {}
  local UnlockCondition, bReached = P_HouseData.UnlockCondition, false
  local bHasUnlockCondition = false
  if type(UnlockCondition) == "number" then
    bReached = GlobalEventModule and GlobalEventModule:IsUnlockConditionReached(UnlockCondition)
    bHasUnlockCondition = true
  end
  local UnFinishDesc, Params
  if nil ~= GlobalEventModule and type(UnlockCondition) == "number" then
    UnFinishDesc, Params = GlobalEventModule:GetUnlockConditionUnFinishDesc(UnlockCondition)
  end
  if type(UnFinishDesc) == "number" and UnFinishDesc > 0 then
    self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_InteriorEstate_UMG_RS_Item_Requirement_Text_Requirement_Text", UnFinishDesc, nil, table.unpack(Params or {}))
  end
  if bReached then
    if RequirementWidget and RequirementWidget.TextColor and RequirementWidget.TextColor[1] then
      local EnoughColor = UE.FSlateColor()
      EnoughColor.SpecifiedColor = RequirementWidget.TextColor[1]
      RequirementWidget.Text_Requirement:SetDefaultColorAndOpacity(EnoughColor)
    end
  elseif RequirementWidget and RequirementWidget.TextColor and RequirementWidget.TextColor[2] then
    local NotEnoughColor = UE.FSlateColor()
    NotEnoughColor.SpecifiedColor = RequirementWidget.TextColor[2]
    RequirementWidget.Text_Requirement:SetDefaultColorAndOpacity(NotEnoughColor)
  end
  self:SetWidgetLuaBindingValue("UMG_RS_Details_InteriorEstate_UMG_RS_Item_Requirement_Visibility", bHasUnlockCondition and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_RealtySystem_DetailsScreen:RenderInteriorEstatePrice(HouseID)
  local SubModuleConfig = self.RealtySystemModule.SubModuleConfig
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_InteriorEstate_UMG_RS_Item_Price_Text_Title_Text", SubModuleConfig.TextID_Price)
  local PriceWidget = self.WidgetBP.UMG_RS_Details_InteriorEstate.UMG_RS_Item_Price
  if not PriceWidget then
    return
  end
  local HouseData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseTable, HouseID)
  local Price = HouseData and tonumber(HouseData.Price) or 0
  local PriceMoneyType = self.HouseModule:GetHousePriceMoneyType(HouseID)
  local CoinCount = self.HouseModule:GetHousePriceMoneyAmount(HouseID)
  local Color = Price > CoinCount and PriceWidget.TextColor[2] or PriceWidget.TextColor[1]
  self:RenderDetailsCommonNotPurchasedPrice("InteriorEstate", self.HouseModule:FormatNumber(Price), Color)
  local CurrencyIconPath = self:GetIconPathByCurrencyType(PriceMoneyType)
  self.IconLoader:LoadIcon(CurrencyIconPath, self, self.OnLoadIcon, nil, PriceWidget, "Icon_Currency")
  self:RefreshTopCurrencyByHouse(HouseID)
end

function c_UMG_RealtySystem_DetailsScreen:RenderInteriorEstatePurchaseValidation(HouseID)
  local SubModuleConfig = self.RealtySystemModule.SubModuleConfig
  local bIsOwnedHouse = self.HouseModule:IsOwnedHouse(HouseID)
  local ErrCode = self.HouseModule:CheckCanBuyHouse(HouseID)
  local TipWidget = self.WidgetBP.UMG_RS_Details_InteriorEstate.UMG_Tip_Purchase
  local Btn_Purchasable = self.WidgetBP.UMG_RS_Details_InteriorEstate.Btn_Purchasable
  local bCanBuy = ErrCode == SubModuleConfig.EBuyValidationCode.Ok
  local TipsVis, TipsState = UE.ESlateVisibility.Collapsed, 1
  local HomesteadButlerModule = self:_GetHomesteadButlerModule()
  local TID
  if bIsOwnedHouse then
    if HomesteadButlerModule then
      local HouseButlerCharacterID = HomesteadButlerModule:GetHouseButlerCharacterIDByHouseID(HouseID) or 0
      local bIsTeleportSkillUnlocked = HomesteadButlerModule:IsTeleportToHouseButlerSkillUnlocked(HouseID)
      if HouseButlerCharacterID <= 0 then
        TID = SubModuleConfig.InteriorLocID.InviteButlerActivateSkill
      elseif not bIsTeleportSkillUnlocked then
        TID = SubModuleConfig.InteriorLocID.NeedQuickNav
      end
      if not bIsTeleportSkillUnlocked then
        TipsState = 0
        TipsVis = UE.ESlateVisibility.SelfHitTestInvisible
      end
    end
  else
    if ErrCode == SubModuleConfig.EBuyValidationCode.PriceNotEnough then
      TID = _SP.MultiLanguageManager:TryGetLocalizedText(1910000223, nil, _SP.MultiLanguageManager:GetLanguageTransData(1890000061))
    elseif ErrCode == SubModuleConfig.EBuyValidationCode.InvestConditionNotEnough then
      TID = SubModuleConfig.TextID_InvestConditionNotEnough
    elseif ErrCode == SubModuleConfig.EBuyValidationCode.Both then
      local IntelCoinNotEnoughText = _SP.MultiLanguageManager:TryGetLocalizedText(1910000223, nil, _SP.MultiLanguageManager:GetLanguageTransData(1890000061))
      local InvestConditionNotEnoughText = _SP.MultiLanguageManager:GetLanguageTransData(1890100015)
      TID = _SP.MultiLanguageManager:TryGetLocalizedText(1030000320, nil, InvestConditionNotEnoughText, IntelCoinNotEnoughText)
    end
    if not bCanBuy and TID then
      TipsVis = UE.ESlateVisibility.SelfHitTestInvisible
    end
  end
  self:SetWidgetLuaBindingValue("UMG_RS_Details_InteriorEstate_UMG_Tip_Purchase_Visibility", TipsVis)
  self:SetWidgetLuaBindingValue("UMG_RS_Details_InteriorEstate_UMG_Tip_Purchase_1_Visibility", TipsVis)
  if type(TID) == "number" then
    self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_InteriorEstate_UMG_Tip_Purchase_Text_Limit_Text", TID)
    self:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_InteriorEstate_UMG_Tip_Purchase_1_Text_Limit_Text", TID)
  elseif type(TID) == "string" then
    self:SetWidgetLuaBindingValue("UMG_RS_Details_InteriorEstate_UMG_Tip_Purchase_Text_Limit_Text", TID)
    self:SetWidgetLuaBindingValue("UMG_RS_Details_InteriorEstate_UMG_Tip_Purchase_1_Text_Limit_Text", TID)
  end
  if TipWidget then
    TipWidget:WBPSetState(TipsState)
  end
  if Btn_Purchasable then
    Btn_Purchasable:WBPSetDisable(not bCanBuy)
  end
end

function c_UMG_RealtySystem_DetailsScreen:RenderInteriorEstateInteriorPicture(HouseID)
  local InteriorEstate = self.WidgetBP.UMG_RS_Details_InteriorEstate
  local PictureWidget = InteriorEstate.UMG_RS_Item_InteriorPicture
  if not PictureWidget then
    return
  end
  local HouseInteriorInfo = self.RealtyDetailSystem:GetHouseInteriorTableInfo(HouseID) or {}
  local InteriorSizeTypeTexts = self.RealtySystemModule.SubModuleConfig.InteriorSizeTypeTexts or {}
  local InteriorSizeTypeText = InteriorSizeTypeTexts[HouseInteriorInfo.SizeType]
  if PictureWidget.UMG_CornerTag_Size and PictureWidget.UMG_CornerTag_Size.Text_Size and InteriorSizeTypeText then
    PictureWidget.UMG_CornerTag_Size.Text_Size:SetText(tostring(InteriorSizeTypeText))
  end
  local DetailImagePath = self:_GetInteriorDetailImagePath(HouseID)
  if self.IconLoader and DetailImagePath then
    self.IconLoader:LoadIcon(DetailImagePath, self, self.OnLoadIcon, nil, PictureWidget, "Img_Picture")
  end
end

function c_UMG_RealtySystem_DetailsScreen:RefreshBottomInteriorView(TabInfo, Widget)
  local HouseID = TabInfo.HouseID
  local HouseName = self:GetHouseInfoName(HouseID)
  local SubModuleConfig = self.RealtySystemModule.SubModuleConfig
  local HomesteadButlerModule = self:_GetHomesteadButlerModule()
  local InteriorState = SubModuleConfig.BottomInteriorState.NotPurchased
  local ActivatedCount, TotalCount = 0, 0
  if self.HouseModule and self.HouseModule:IsOwnedHouse(HouseID) then
    InteriorState = SubModuleConfig.BottomInteriorState.PurchasedNoButler
    if HomesteadButlerModule then
      local bHasButler = HomesteadButlerModule:GetHouseButlerCharacterUIDByHouseID(HouseID) ~= nil
      if bHasButler then
        InteriorState = SubModuleConfig.BottomInteriorState.PurchasedButler
      end
      ActivatedCount, TotalCount = HomesteadButlerModule:GetActivatedSkillCount(HouseID)
    end
  end
  local SkillCountText = string.format("<Highlight>%s</>/%s", ActivatedCount, TotalCount)
  Widget.WidgetSwitcher:SetActiveWidgetIndex(InteriorState)
  Widget.Text_Name_Purchased_1:SetText(HouseName)
  Widget.Text_Name_NP:SetText(HouseName)
  Widget.Text_Name_Purchased:SetText(HouseName)
  Widget.Text_Activate:SetText(_SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.InteriorLocID.LearnedCount3))
  Widget.Text_Activate_1:SetText(_SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.InteriorLocID.LearnedCount3))
  Widget.Text_SkillNum_Purchase:SetText(SkillCountText)
  Widget.Text_SkillNum_Purchase_1:SetText(SkillCountText)
end

function c_UMG_RealtySystem_DetailsScreen:_HandleInteriorPurchaseConfirmEvent()
  local HouseID = self.CustomViewTabList[self.CurSelectCustomViewIndex].HouseID
  self.HouseModule:Req_HouseV2Buy(HouseID)
end

function c_UMG_RealtySystem_DetailsScreen:_HandleInteriorPurchaseCancelEvent()
end

function c_UMG_RealtySystem_DetailsScreen:_GetHomesteadButlerModule()
  if not self.HomesteadButlerModule then
    self.HomesteadButlerModule = self:GetOtherSubModule("HomesteadButler")
  end
  return self.HomesteadButlerModule
end

function c_UMG_RealtySystem_DetailsScreen:_GetInteriorDetailImagePath(HouseID)
  if self.RealtyMainUISystem then
    local HouseInfo = self.RealtyMainUISystem:GetHouseInfoByID(HouseID) or {}
    return HouseInfo.DetailImagePath
  end
  local HouseRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HouseTable, HouseID) or {}
  return HouseRow.DetailImagePath
end

return c_UMG_RealtySystem_DetailsScreen
