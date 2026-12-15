local ProtoMsgIDConfig = {}
ProtoMsgIDConfig.MsgType = {
  CS_REQ_GM = {
    cmd = 104,
    message = "msg.CSReqGM"
  },
  SC_NTF_GM_TEXT = {
    cmd = 105,
    message = "msg.CSNotifyGMText"
  },
  SC_NOTIFY_UDP_INFO = {
    cmd = 120,
    message = "msg.SC_UDP_Info_Ntf"
  },
  SC_FORBIDDEN_CMD_RESPONSE = {
    cmd = 121,
    message = "msg.SC_Forbidden_Cmd_Response"
  },
  CS_REQ_ACC_LOGIN = {
    cmd = 10001,
    message = "msg.CS_Account_Login"
  },
  SC_RES_ACC_LOGIN = {
    cmd = 10002,
    message = "msg.SC_Account_Login"
  },
  CS_REQ_CREATE_ROLE = {
    cmd = 10005,
    message = "msg.CS_Create_Role"
  },
  SC_RES_CREATE_ROLE = {
    cmd = 10006,
    message = "msg.SC_Create_Role"
  },
  CS_REQ_ROLE_LOGIN = {
    cmd = 10007,
    message = "msg.CS_Role_Login"
  },
  SC_RES_ROLE_LOGIN = {
    cmd = 10008,
    message = "msg.SC_Role_Login"
  },
  SC_LOGIN_QUEUE_NTF = {
    cmd = 10009,
    message = "msg.SC_Login_Queue_Ntf"
  },
  CS_REQ_ROLE_LOGOUT = {
    cmd = 10011,
    message = "msg.CS_Role_Logout"
  },
  SC_ROLE_LOGOUT = {
    cmd = 10012,
    message = "msg.SC_Role_Logout"
  },
  CS_REQ_ENTER_MAP = {
    cmd = 10013,
    message = "msg.CS_Enter_Map"
  },
  SC_RES_ENTER_MAP = {
    cmd = 10014,
    message = "msg.SC_Enter_Map"
  },
  CS_FINISH_ENTER_MAP = {
    cmd = 10015,
    message = "msg.CS_Fin_Enter_Map"
  },
  SC_FINISH_ENTER_MAP = {
    cmd = 10016,
    message = "msg.SC_Fin_Enter_Map"
  },
  SC_MAP_READY_NTF = {
    cmd = 10017,
    message = "msg.SC_Map_Ready_Ntf"
  },
  CS_INIT_ROLE_GENDER_AND_NAME = {
    cmd = 10020,
    message = "msg.CS_Init_Role_Gender_And_Name"
  },
  SC_INIT_ROLE_GENDER_AND_NAME = {
    cmd = 10021,
    message = "msg.SC_Init_Role_Gender_And_Name"
  },
  CS_CHECK_TEXT = {
    cmd = 10022,
    message = "msg.CS_Check_Text"
  },
  SC_CHECK_TEXT = {
    cmd = 10023,
    message = "msg.SC_Check_Text"
  },
  CS_SCHEMA_INFO_SYNC = {
    cmd = 10024,
    message = "msg.CS_Schema_Info_Sync"
  },
  SC_SCHEMA_INFO_SYNC = {
    cmd = 10025,
    message = "msg.SC_Schema_Info_Sync"
  },
  SC_BAN_USER_NTF = {
    cmd = 10026,
    message = "msg.SC_Ban_User_Ntf"
  },
  CS_RENAME_ROLE = {
    cmd = 10027,
    message = "msg.CS_Rename_Role"
  },
  SC_RENAME_ROLE = {
    cmd = 10028,
    message = "msg.SC_Rename_Role"
  },
  CS_ACCOUNT_INFO_QUERY_REQ = {
    cmd = 10029,
    message = "msg.CS_Account_Info_Query_Req"
  },
  SC_ACCOUNT_INFO_QUERY_RSP = {
    cmd = 10030,
    message = "msg.SC_Account_Info_Query_Rsp"
  },
  CS_PAK_KEY_QUERY = {
    cmd = 10031,
    message = "msg.CS_Pak_Key_Query"
  },
  SC_PAK_KEY_NTF = {
    cmd = 10032,
    message = "msg.SC_Pak_Key_Ntf"
  },
  CS_RENAME_SECOND_ROLE = {
    cmd = 10033,
    message = "msg.CS_Rename_Second_Role"
  },
  SC_RENAME_SECOND_ROLE = {
    cmd = 10034,
    message = "msg.SC_Rename_Second_Role"
  },
  CS_SET_LANGUAGE_REQ = {
    cmd = 10035,
    message = "msg.CS_Set_Language_Req"
  },
  SC_SET_LANGUAGE_RSP = {
    cmd = 10036,
    message = "msg.SC_Set_Language_Rsp"
  },
  CS_REPORT_TIME = {
    cmd = 10051,
    message = "msg.CS_Report_Time"
  },
  SC_REPORT_TIME = {
    cmd = 10052,
    message = "msg.SC_Report_Time"
  },
  CS_QUERY_TIME = {
    cmd = 10053,
    message = "msg.CS_Query_Time"
  },
  SC_QUERY_TIME = {
    cmd = 10054,
    message = "msg.SC_Query_Time"
  },
  CS_REQ_CHARACTER_LIST = {
    cmd = 10101,
    message = "msg.CS_Character_List_Req"
  },
  SC_RES_CHARACTER_LIST = {
    cmd = 10102,
    message = "msg.SC_Character_List_Rsp"
  },
  CS_REQ_CHARACTER_LEVEL_UP = {
    cmd = 10103,
    message = "msg.CS_Character_Level_Up"
  },
  SC_RES_CHARACTER_LEVEL_UP = {
    cmd = 10104,
    message = "msg.SC_Character_Level_Up"
  },
  CS_CHARACTER_LEVEL_BREAK = {
    cmd = 10105,
    message = "msg.CS_Character_Level_Break"
  },
  SC_CHARACTER_LEVEL_BREAK = {
    cmd = 10106,
    message = "msg.SC_Character_Level_Break"
  },
  SC_NTF_CHARACTER_NEWCOMER = {
    cmd = 10107,
    message = "msg.SC_Character_Newcomer_Ntf"
  },
  CS_REQ_CHARACTER_UPDATE_TEAM = {
    cmd = 10108,
    message = "msg.CS_Character_Update_Team"
  },
  SC_NTF_CHARACTER_UPDATE_TEAM = {
    cmd = 10109,
    message = "msg.SC_Character_Update_Team"
  },
  CS_CHARACTER_SWITCH_TEAM = {
    cmd = 10110,
    message = "msg.CS_Character_Switch_Team"
  },
  SC_CHARACTER_SWITCH_TEAM = {
    cmd = 10111,
    message = "msg.SC_Character_Switch_Team"
  },
  CS_CHARACTER_SWITCH_MEMBER = {
    cmd = 10112,
    message = "msg.CS_Character_Switch_Member"
  },
  SC_CHARACTER_SWITCH_MEMBER = {
    cmd = 10113,
    message = "msg.SC_Character_Switch_Member"
  },
  SC_NTF_CHARACTER_UPDATE = {
    cmd = 10114,
    message = "msg.SC_Character_Update_Ntf"
  },
  SC_TEMPORARY_LIQUID_POOL_NTF = {
    cmd = 10115,
    message = "msg.SC_Temporary_Liquid_Pool_Ntf"
  },
  SC_PLAYER_LEVEL_DATA_NTF = {
    cmd = 10117,
    message = "msg.SC_Player_Level_Data_Ntf"
  },
  CS_CHANGE_WORLD_LEVEL = {
    cmd = 10118,
    message = "msg.CS_Change_World_Level"
  },
  SC_CHANGE_WORLD_LEVEL = {
    cmd = 10119,
    message = "msg.SC_Change_World_Level"
  },
  CS_CHARACTER_TEAMS = {
    cmd = 10120,
    message = "msg.CS_Character_Teams"
  },
  SC_CHARACTER_TEAMS = {
    cmd = 10121,
    message = "msg.SC_Character_Teams"
  },
  CS_CHARACTER_UPDATE_TEAM_NAME = {
    cmd = 10122,
    message = "msg.CS_Character_Update_Team_Name"
  },
  CS_CHARACTER_UPDATE_TMP_TEAM = {
    cmd = 10124,
    message = "msg.CS_Character_Update_Tmp_Team"
  },
  SC_CHARACTER_UPDATE_TMP_TEAM = {
    cmd = 10125,
    message = "msg.SC_Character_Update_Tmp_Team"
  },
  CS_CHARACTER_TMP_TEAM_QUERY = {
    cmd = 10126,
    message = "msg.CS_Character_Tmp_Team_Query"
  },
  SC_CHARACTER_TMP_TEAM_QUERY = {
    cmd = 10127,
    message = "msg.SC_Character_Tmp_Team_Query"
  },
  CS_CHARACTER_HEAL_REQ = {
    cmd = 10128,
    message = "msg.CS_Character_Heal_Req"
  },
  SC_CHARACTER_HEAL_RES = {
    cmd = 10129,
    message = "msg.SC_Character_Heal_Res"
  },
  CS_SWITCH_MAIN_CHARACTER = {
    cmd = 10130,
    message = "msg.CS_Switch_Main_Character"
  },
  SC_SWITCH_MAIN_CHARACTER = {
    cmd = 10131,
    message = "msg.SC_Switch_Main_Character"
  },
  CS_SET_TMP_TEAM_REQ = {
    cmd = 10132,
    message = "msg.CS_Set_Tmp_Team_Req"
  },
  SC_SET_TMP_TEAM_RSP = {
    cmd = 10133,
    message = "msg.SC_Set_Tmp_Team_Rsp"
  },
  CS_TMP_TEAM_UPDATE_GEM_REQ = {
    cmd = 10134,
    message = "msg.CS_Tmp_Team_Update_Gem_Req"
  },
  SC_TMP_TEAM_UPDATE_GEM_RSP = {
    cmd = 10135,
    message = "msg.SC_Tmp_Team_Update_Gem_Rsp"
  },
  SC_TMP_TEAM_UPDATE_GEM_NTF = {
    cmd = 10136,
    message = "msg.SC_Tmp_Team_Update_Gem_Ntf"
  },
  CS_CHARACTER_GUIDE_BOOK_REQ = {
    cmd = 10137,
    message = "msg.CS_Character_Guide_Book_Req"
  },
  SC_CHARACTER_GUIDE_BOOK_RSP = {
    cmd = 10138,
    message = "msg.SC_Character_Guide_Book_Rsp"
  },
  CS_CHANGE_GUIDING_CHARACTER_REQ = {
    cmd = 10139,
    message = "msg.CS_Change_Guiding_Character_Req"
  },
  SC_CHANGE_GUIDING_CHARACTER_RSP = {
    cmd = 10140,
    message = "msg.SC_Change_Guiding_Character_Rsp"
  },
  CS_CHANGE_MATERIAL_SWITCH_REQ = {
    cmd = 10141,
    message = "msg.CS_Change_Material_Switch_Req"
  },
  SC_CHANGE_MATERIAL_SWITCH_RSP = {
    cmd = 10142,
    message = "msg.SC_Change_Material_Switch_Rsp"
  },
  CS_CHARACTER_BREAK_REWARD_CLAIM = {
    cmd = 10143,
    message = "msg.CS_Character_Break_Reward_Claim"
  },
  SC_CHARACTER_BREAK_REWARD_CLAIM = {
    cmd = 10144,
    message = "msg.SC_Character_Break_Reward_Claim"
  },
  CS_CHARACTER_OVERRIDE_LIST_REQ = {
    cmd = 10145,
    message = "msg.CS_Character_Override_List_Req"
  },
  SC_CHARACTER_OVERRIDE_LIST_RSP = {
    cmd = 10146,
    message = "msg.SC_Character_Override_List_Rsp"
  },
  SC_CHARACTER_OVERRIDE_ADD_NTF = {
    cmd = 10147,
    message = "msg.SC_Character_Override_Add_Ntf"
  },
  SC_CHARACTER_OVERRIDE_DEL_NTF = {
    cmd = 10148,
    message = "msg.SC_Character_Override_Del_Ntf"
  },
  CS_CHARACTER_CUR_TEAM_REQ = {
    cmd = 10149,
    message = "msg.CS_Character_Cur_Team_Req"
  },
  SC_CHARACTER_CUR_TEAM_RSP = {
    cmd = 10150,
    message = "msg.SC_Character_Cur_Team_Rsp"
  },
  SC_CHARACTER_SKIN_UNLOCK_NTF = {
    cmd = 10151,
    message = "msg.SC_Character_Skin_Unlock_Ntf"
  },
  CS_CHARACTER_CHANGE_SKIN_REQ = {
    cmd = 10152,
    message = "msg.CS_Character_Change_Skin_Req"
  },
  SC_CHARACTER_CHANGE_SKIN_RSP = {
    cmd = 10153,
    message = "msg.SC_Character_Change_Skin_Rsp"
  },
  SC_PLAYER_ATTR_UPDATE_NTF = {
    cmd = 10205,
    message = "msg.SC_PlayerAttr_Update_Ntf"
  },
  SC_PRECIOUS_AWARD_SHOW_NTF = {
    cmd = 10206,
    message = "msg.SC_Precious_Award_Show_Ntf"
  },
  CS_ITEM_BAG_GET_LIST = {
    cmd = 10210,
    message = "msg.CS_Item_Bag_Get_List"
  },
  SC_ITEM_BAG_GET_LIST = {
    cmd = 10211,
    message = "msg.SC_Item_Bag_Get_List"
  },
  SC_ITEM_BAG_CHANGE_NTF = {
    cmd = 10212,
    message = "msg.SC_Item_Bag_Change_Ntf"
  },
  CS_ITEM_USE_COUNT = {
    cmd = 10213,
    message = "msg.CS_Item_Use_Count"
  },
  SC_ITEM_USE_COUNT = {
    cmd = 10214,
    message = "msg.SC_Item_Use_Count"
  },
  SC_ITEM_CD_NTF = {
    cmd = 10215,
    message = "msg.SC_Item_CD_Ntf"
  },
  SC_ITEM_BAG_FULL_NTF = {
    cmd = 10216,
    message = "msg.SC_Item_Add_Error_Ntf"
  },
  SC_AWARD_SHOW_NTF = {
    cmd = 10217,
    message = "msg.SC_Award_Show_Ntf"
  },
  CS_REQ_TASK_LIST = {
    cmd = 10300,
    message = "msg.CS_Task_List"
  },
  SC_RES_TASK_LIST = {
    cmd = 10301,
    message = "msg.SC_Task_List"
  },
  SC_NTF_TASK_PROGRESS_UPDATE = {
    cmd = 10302,
    message = "msg.SC_Task_ProgressUpdate_Ntf"
  },
  CS_TASK_ACTION_UPDATE = {
    cmd = 10303,
    message = "msg.CS_Task_ActionUpdate"
  },
  SC_TASK_ACTION_UPDATE = {
    cmd = 10304,
    message = "msg.SC_Task_ActionUpdate"
  },
  CS_TASK_ACTIVATE_REQ = {
    cmd = 10307,
    message = "msg.CS_Task_Activate_Req"
  },
  SC_TASK_ACTIVATE_RSP = {
    cmd = 10308,
    message = "msg.SC_Task_Activate_Rsp"
  },
  CS_TASK_RESET_REQ = {
    cmd = 10309,
    message = "msg.CS_Task_Reset_Req"
  },
  SC_TASK_RESET_RSP = {
    cmd = 10310,
    message = "msg.SC_Task_Reset_Rsp"
  },
  CS_TASK_ACCEPT_REQ = {
    cmd = 10311,
    message = "msg.CS_Task_Accept_Req"
  },
  SC_TASK_ACCEPT_RSP = {
    cmd = 10312,
    message = "msg.SC_Task_Accept_Rsp"
  },
  CS_TASK_ACCEPT_INFO_REQ = {
    cmd = 10313,
    message = "msg.CS_Task_Accept_Info_Req"
  },
  SC_TASK_ACCEPT_INFO_RSP = {
    cmd = 10314,
    message = "msg.SC_Task_Accept_Info_Rsp"
  },
  SC_TASK_ACCEPT_INFO_NTF = {
    cmd = 10315,
    message = "msg.SC_Task_Accept_Info_Ntf"
  },
  CS_TASK_ACCEPT_COND_UPDATE_REQ = {
    cmd = 10316,
    message = "msg.CS_Task_Accept_Cond_Update_Req"
  },
  SC_TASK_ACCEPT_COND_UPDATE_RSP = {
    cmd = 10317,
    message = "msg.SC_Task_Accept_Cond_Update_Rsp"
  },
  CS_TASK_GET_REQ = {
    cmd = 10318,
    message = "msg.CS_Task_Get_Req"
  },
  SC_TASK_GET_RSP = {
    cmd = 10319,
    message = "msg.SC_Task_Get_Rsp"
  },
  CS_TASK_TRACK_DATA_REQ = {
    cmd = 10320,
    message = "msg.CS_Task_Track_Data_Req"
  },
  SC_TASK_TRACK_DATA_RSP = {
    cmd = 10321,
    message = "msg.SC_Task_Track_Data_Rsp"
  },
  CS_TASK_TRACK_REQ = {
    cmd = 10322,
    message = "msg.CS_Task_Track_Req"
  },
  SC_TASK_TRACK_RSP = {
    cmd = 10323,
    message = "msg.SC_Task_Track_Rsp"
  },
  CS_TASK_CANCEL_TRACK_REQ = {
    cmd = 10324,
    message = "msg.CS_Task_Cancel_Track_Req"
  },
  SC_TASK_CANCEL_TRACK_RSP = {
    cmd = 10325,
    message = "msg.SC_Task_Cancel_Track_Rsp"
  },
  CS_TASK_DEBUG_ROLLBACK_REQ = {
    cmd = 10326,
    message = "msg.CS_Task_Debug_Rollback_Req"
  },
  SC_TASK_DEBUG_ROLLBACK_RSP = {
    cmd = 10327,
    message = "msg.SC_Task_Debug_Rollback_Rsp"
  },
  CS_TASK_LOCAL_VAR_UPDATE_REQ = {
    cmd = 10328,
    message = "msg.CS_Task_LocalVar_Update_Req"
  },
  SC_TASK_LOCAL_VAR_UPDATE_RSP = {
    cmd = 10329,
    message = "msg.SC_Task_LocalVar_Update_Rsp"
  },
  CS_SHOP_GOODS = {
    cmd = 10400,
    message = "msg.CS_Shop_Goods"
  },
  SC_SHOP_GOODS = {
    cmd = 10401,
    message = "msg.SC_Shop_Goods"
  },
  CS_SHOP_BUY = {
    cmd = 10402,
    message = "msg.CS_Shop_Buy"
  },
  SC_SHOP_BUY = {
    cmd = 10403,
    message = "msg.SC_Shop_Buy"
  },
  SC_MONEY_UPDATE = {
    cmd = 10404,
    message = "msg.SC_Money_Update"
  },
  CS_MULTI_SHOP_GOODS = {
    cmd = 10405,
    message = "msg.CS_Multi_Shop_Goods"
  },
  SC_MULTI_SHOP_GOODS = {
    cmd = 10406,
    message = "msg.SC_Multi_Shop_Goods"
  },
  CS_TALENT_QUERY = {
    cmd = 10500,
    message = "msg.CS_Talent_Query"
  },
  SC_TALENT_QUERY = {
    cmd = 10501,
    message = "msg.SC_Talent_Query"
  },
  CS_TALENT_LEVEL_UP = {
    cmd = 10502,
    message = "msg.CS_Talent_Level_Up"
  },
  SC_TALENT_LEVEL_UP = {
    cmd = 10503,
    message = "msg.SC_Talent_Level_Up"
  },
  SC_TALENT_LEVEL_CHANGED_NTF = {
    cmd = 10504,
    message = "msg.SC_Talent_Level_Changed_Ntf"
  },
  CS_BUFF_SYNC = {
    cmd = 10600,
    message = "msg.CS_Buff_Sync"
  },
  SC_BUFF_SYNC = {
    cmd = 10601,
    message = "msg.SC_Buff_Sync"
  },
  SC_BUFF_ADD = {
    cmd = 10602,
    message = "msg.SC_Buff_Add"
  },
  SC_BUFF_DEL = {
    cmd = 10603,
    message = "msg.SC_Buff_Del"
  },
  SC_BUFF_UPDATE = {
    cmd = 10604,
    message = "msg.SC_Buff_Update"
  },
  CS_CASE_DATA = {
    cmd = 10700,
    message = "msg.CS_Case_Data"
  },
  SC_CASE_DATA = {
    cmd = 10701,
    message = "msg.SC_Case_Data"
  },
  CS_CASE_CLUE_PUT = {
    cmd = 10702,
    message = "msg.CS_Case_Clue_Put"
  },
  SC_CASE_CLUE_PUT = {
    cmd = 10703,
    message = "msg.SC_Case_Clue_Put"
  },
  SC_CASE_RECEIVE_NTF = {
    cmd = 10704,
    message = "msg.SC_Case_Receive_Ntf"
  },
  SC_CASE_NEW_CLUE_NTF = {
    cmd = 10705,
    message = "msg.SC_Case_NewClue_Ntf"
  },
  SC_CASE_NEW_EVIDENCE_NTF = {
    cmd = 10706,
    message = "msg.SC_Case_NewEvidence_Ntf"
  },
  CS_CASE_EVIDENCE_DECRYPTED = {
    cmd = 10707,
    message = "msg.CS_Case_Evidence_Decrypted"
  },
  SC_CASE_EVIDENCE_DECRYPTED = {
    cmd = 10708,
    message = "msg.SC_Case_Evidence_Decrypted"
  },
  SC_CASE_UPDATE_NTF = {
    cmd = 10709,
    message = "msg.SC_Case_Update_Ntf"
  },
  CS_CASE_BACK_REQ = {
    cmd = 10710,
    message = "msg.CS_Case_Back_Req"
  },
  SC_CASE_BACK_RSP = {
    cmd = 10711,
    message = "msg.SC_Case_Back_Rsp"
  },
  CS_CASE_PUBLISH_REQ = {
    cmd = 10712,
    message = "msg.CS_Case_Publish_Req"
  },
  SC_CASE_PUBLISH_RSP = {
    cmd = 10713,
    message = "msg.SC_Case_Publish_Rsp"
  },
  CS_CASE_CLAIM_REWARD_REQ = {
    cmd = 10714,
    message = "msg.CS_Case_Claim_Reward_Req"
  },
  SC_CASE_CLAIM_REWARD_RSP = {
    cmd = 10715,
    message = "msg.SC_Case_Claim_Reward_Rsp"
  },
  SC_CASE_HIDE_NTF = {
    cmd = 10716,
    message = "msg.SC_Case_Hide_Ntf"
  },
  CS_CASE_MARK_VIDEO_PLAYED_REQ = {
    cmd = 10717,
    message = "msg.CS_Case_Mark_Video_Played_Req"
  },
  SC_CASE_MARK_VIDEO_PLAYED_RSP = {
    cmd = 10718,
    message = "msg.SC_Case_Mark_Video_Played_Rsp"
  },
  CS_Do_Gacha_Req = {
    cmd = 10720,
    message = "msg.CS_Do_Gacha"
  },
  SC_Gacha_Result = {
    cmd = 10721,
    message = "msg.SC_Do_Gacha_Result"
  },
  CS_Get_Pool_Info_Req = {
    cmd = 10722,
    message = "msg.CS_Get_Pool_Info"
  },
  SC_Get_Pool_Info_Ack = {
    cmd = 10723,
    message = "msg.SC_Get_Pool_Info"
  },
  CS_GACHA_REBATE_CLAIM_REQ = {
    cmd = 10724,
    message = "msg.CS_Gacha_Rebate_Claim_Req"
  },
  SC_GACHA_REBATE_CLAIM_RSP = {
    cmd = 10725,
    message = "msg.SC_Gacha_Rebate_Claim_Rsp"
  },
  CS_GACHA_SELF_SELECT_CLAIM_REQ = {
    cmd = 10726,
    message = "msg.CS_Gacha_Self_Select_Claim_Req"
  },
  SC_GACHA_SELF_SELECT_CLAIM_RSP = {
    cmd = 10727,
    message = "msg.SC_Gacha_Self_Select_Claim_Rsp"
  },
  CS_REQ_REDPOINT_LIST = {
    cmd = 10740,
    message = "msg.CS_RedPoint_List"
  },
  SC_RES_REDPOINT_LIST = {
    cmd = 10741,
    message = "msg.SC_RedPoint_List"
  },
  CS_REQ_REDPOINT_MARKREAD = {
    cmd = 10742,
    message = "msg.CS_RedPoint_MarkRead"
  },
  SC_RES_REDPOINT_MARKREAD = {
    cmd = 10743,
    message = "msg.SC_RedPoint_MarkRead"
  },
  SC_NTF_REDPOINT_UPDATE_NOTIFY = {
    cmd = 10744,
    message = "msg.SC_RedPoint_Update_Notify"
  },
  CS_CASE_CLUE_UNPUT_REQ = {
    cmd = 10770,
    message = "msg.CS_Case_Clue_UnPut_Req"
  },
  SC_CASE_CLUE_UNPUT_RSP = {
    cmd = 10771,
    message = "msg.SC_Case_Clue_UnPut_Rsp"
  },
  CS_CASE_CLUE_DEDUCE_REQ = {
    cmd = 10772,
    message = "msg.CS_Case_Clue_Deduce_Req"
  },
  SC_CASE_CLUE_DEDUCE_RSP = {
    cmd = 10773,
    message = "msg.SC_Case_Clue_Deduce_Rsp"
  },
  CS_URBAN_MEMORY_GET_DATA = {
    cmd = 10810,
    message = "msg.CS_Urban_Memory_Get_Data"
  },
  SC_URBAN_MEMORY_GET_DATA = {
    cmd = 10811,
    message = "msg.SC_Urban_Memory_Get_Data"
  },
  CS_URBAN_MEMORY_OBSERVE_REQUEST = {
    cmd = 10812,
    message = "msg.CS_Urban_Memory_Observe_Request"
  },
  SC_URBAN_MEMORY_OBSERVE_RESPONSE = {
    cmd = 10813,
    message = "msg.SC_Urban_Memory_Observe_Response"
  },
  CS_URBAN_MEMORY_READ_BOOK_REQUEST = {
    cmd = 10814,
    message = "msg.CS_Urban_Memory_Read_Book_Request"
  },
  SC_URBAN_MEMORY_READ_BOOK_RESPONSE = {
    cmd = 10815,
    message = "msg.SC_Urban_Memory_Read_Book_Response"
  },
  CS_URBAN_MEMORY_SUBMIT_REQUEST = {
    cmd = 10816,
    message = "msg.CS_Urban_Memory_Submit_Request"
  },
  SC_URBAN_MEMORY_SUBMIT_RESPONSE = {
    cmd = 10817,
    message = "msg.SC_Urban_Memory_Submit_Response"
  },
  SC_URBAN_MEMORY_LEVEL_UP_NTF = {
    cmd = 10818,
    message = "msg.SC_Urban_Memory_Level_Up_Ntf"
  },
  CS_URBAN_MEMORY_CLAIM_LEVEL_REWARD_REQUEST = {
    cmd = 10819,
    message = "msg.CS_Urban_Memory_Claim_Level_Reward_Request"
  },
  SC_URBAN_MEMORY_CLAIM_LEVEL_REWARD_RESPONSE = {
    cmd = 10820,
    message = "msg.SC_Urban_Memory_Claim_Level_Reward_Response"
  },
  SC_URBAN_MEMORY_OBTAIN_ITEM_NTF = {
    cmd = 10821,
    message = "msg.SC_Urban_Memory_Obtain_Item_Ntf"
  },
  CS_URBAN_MEMORY_SET_TRACK_REQ = {
    cmd = 10822,
    message = "msg.CS_Urban_Memory_Set_Track_Req"
  },
  SC_URBAN_MEMORY_SET_TRACK_RSP = {
    cmd = 10823,
    message = "msg.SC_Urban_Memory_Set_Track_Rsp"
  },
  CS_URBAN_MEMORY_GET_TRACK_REQ = {
    cmd = 10824,
    message = "msg.CS_Urban_Memory_Get_Track_Req"
  },
  SC_URBAN_MEMORY_GET_TRACK_RSP = {
    cmd = 10825,
    message = "msg.SC_Urban_Memory_Get_Track_Rsp"
  },
  CS_NEWBIE_GET_DATA_REQUEST = {
    cmd = 10850,
    message = "msg.CS_Newbie_Get_Data_Request"
  },
  SC_NEWBIE_GET_DATA_RESPONSE = {
    cmd = 10851,
    message = "msg.SC_Newbie_Get_Data_Response"
  },
  SC_NEWBIE_PROGRESS_UPDATE_NTF = {
    cmd = 10852,
    message = "msg.SC_Newbie_Progress_Update_Ntf"
  },
  CS_NEWBIE_CLAIM_STAGE_REWARD_REQUEST = {
    cmd = 10853,
    message = "msg.CS_Newbie_Claim_Stage_Reward_Request"
  },
  SC_NEWBIE_CLAIM_STAGE_REWARD_RESPONSE = {
    cmd = 10854,
    message = "msg.SC_Newbie_Claim_Stage_Reward_Response"
  },
  CS_NEWBIE_CLAIM_NEWBIE_REWARD_REQUEST = {
    cmd = 10855,
    message = "msg.CS_Newbie_Claim_Newbie_Reward_Request"
  },
  SC_NEWBIE_CLAIM_NEWBIE_REWARD_RESPONSE = {
    cmd = 10856,
    message = "msg.SC_Newbie_Claim_Newbie_Reward_Response"
  },
  CS_PROGRESS_EVENT_TRIGGER = {
    cmd = 10900,
    message = "msg.CS_Progress_Event_Trigger"
  },
  SC_PROGRESS_EVENT_TRIGGER = {
    cmd = 10901,
    message = "msg.SC_Progress_Event_Trigger"
  },
  CS_UNLOCK_DATA_GET = {
    cmd = 10910,
    message = "msg.CS_Unlock_Data_Get"
  },
  SC_UNLOCK_DATA_GET = {
    cmd = 10911,
    message = "msg.SC_Unlock_Data_Get"
  },
  SC_UNLOCK_CONDITION_UPDATE_NTF = {
    cmd = 10912,
    message = "msg.SC_Unlock_Condition_Update_Ntf"
  },
  SC_UNLOCK_FEATURE_UPDATE_NTF = {
    cmd = 10913,
    message = "msg.SC_Unlock_Feature_Update_Ntf"
  },
  CS_UNLOCK_FEATURE_PLAY_ANIMATION_REQ = {
    cmd = 10914,
    message = "msg.CS_Unlock_Feature_Play_Animation_Req"
  },
  SC_UNLOCK_FEATURE_PLAY_ANIMATION_RSP = {
    cmd = 10915,
    message = "msg.SC_Unlock_Feature_Play_Animation_Rsp"
  },
  CS_COMPENDIUM_GET_DATA = {
    cmd = 10930,
    message = "msg.CS_Compendium_Get_Data"
  },
  SC_COMPENDIUM_GET_DATA = {
    cmd = 10931,
    message = "msg.SC_Compendium_Get_Data"
  },
  SC_COMPENDIUM_DATA_UPDATE_NOTIFY = {
    cmd = 10932,
    message = "msg.SC_Compendium_Data_Update_Notify"
  },
  CS_COMPENDIUM_AWARD_CLAIM = {
    cmd = 10933,
    message = "msg.CS_Compendium_Award_Claim"
  },
  SC_COMPENDIUM_AWARD_CLAIM = {
    cmd = 10934,
    message = "msg.SC_Compendium_Award_Claim"
  },
  CS_COMPENDIUM_AWARD_CLAIM_ALL = {
    cmd = 10935,
    message = "msg.CS_Compendium_Award_Claim_All"
  },
  SC_COMPENDIUM_AWARD_CLAIM_ALL = {
    cmd = 10936,
    message = "msg.SC_Compendium_Award_Claim_All"
  },
  CS_SAVEPOINT_UNLOCK = {
    cmd = 20000,
    message = "msg.CS_SavePoint_Unlock"
  },
  SC_SAVEPOINT_UNLOCK = {
    cmd = 20001,
    message = "msg.SC_SavePoint_Unlock"
  },
  CS_LOCATION_SYNC = {
    cmd = 20002,
    message = "msg.CS_LocationSync"
  },
  CS_NPC_DIALOGUE = {
    cmd = 20003,
    message = "msg.CS_NpcDialogue"
  },
  CS_ENTITY_OPERATION = {
    cmd = 20004,
    message = "msg.CS_EntityOperation"
  },
  CS_SAVEPOINT_SYNC = {
    cmd = 20005,
    message = "msg.CS_SavePoint_Sync"
  },
  SC_SAVEPOINT_SYNC = {
    cmd = 20006,
    message = "msg.SC_SavePoint_Sync"
  },
  SC_GAMETIME_SLIP_NTF = {
    cmd = 20007,
    message = "msg.SC_GameTime_Slip_Ntf"
  },
  CS_EXPOSE_GET_MONSTER_LIST = {
    cmd = 20008,
    message = "msg.CS_Expose_Get_Monster_List"
  },
  SC_EXPOSE_GET_MONSTER_LIST = {
    cmd = 20009,
    message = "msg.SC_Expose_Get_Monster_List"
  },
  CS_REQ_UNLOCK_TELEPORT = {
    cmd = 20010,
    message = "msg.CS_Req_Unlock_Teleport"
  },
  SC_RES_UNLOCK_TELEPORT = {
    cmd = 20011,
    message = "msg.SC_Res_Unlock_Teleport"
  },
  CS_GAMETIME_SETUP_REQ = {
    cmd = 20012,
    message = "msg.CS_GameTime_Setup_Req"
  },
  SC_GAMETIME_SETUP_RES = {
    cmd = 20013,
    message = "msg.SC_GameTime_Setup_Res"
  },
  CS_GAMETIME_ALIGN_REQ = {
    cmd = 20014,
    message = "msg.CS_GameTime_Align_Req"
  },
  SC_GAMETIME_ALIGN_RSP = {
    cmd = 20015,
    message = "msg.SC_GameTime_Align_Rsp"
  },
  SC_UNLOCK_TELEPORT_NTF = {
    cmd = 20016,
    message = "msg.SC_Unlock_Teleport_Ntf"
  },
  CS_IDLE_STATE_REPORT_REQ = {
    cmd = 20017,
    message = "msg.CS_IdleState_Report_Req"
  },
  SC_IDLE_STATE_REPORT_RSP = {
    cmd = 20018,
    message = "msg.SC_IdleState_Report_Rsp"
  },
  CS_EXPOSE_GET_LINE_DATA = {
    cmd = 20019,
    message = "msg.CS_Expose_Get_Line_Data"
  },
  SC_EXPOSE_GET_LINE_DATA = {
    cmd = 20020,
    message = "msg.SC_Expose_Get_Line_Data"
  },
  SC_EXPOSE_LINE_UPDATE_NTF = {
    cmd = 20021,
    message = "msg.SC_Expose_Line_Update_Ntf"
  },
  SC_EXPOSE_LINE_RESET_NTF = {
    cmd = 20022,
    message = "msg.SC_Expose_Line_Reset_Ntf"
  },
  CS_EXPOSE_GET_REGION_COUNT = {
    cmd = 20023,
    message = "msg.CS_Expose_Get_Region_Count"
  },
  SC_EXPOSE_GET_REGION_COUNT = {
    cmd = 20024,
    message = "msg.SC_Expose_Get_Region_Count"
  },
  SC_EXPOSE_REGION_COUNT_CHANGE = {
    cmd = 20025,
    message = "msg.SC_Expose_Region_Count_Change"
  },
  SC_EXPOSE_REGION_COUNT_RESET = {
    cmd = 20026,
    message = "msg.SC_Expose_Region_Count_Reset"
  },
  CS_REQ_CHECK_TELEPORT = {
    cmd = 20027,
    message = "msg.CS_Req_Check_Teleport"
  },
  SC_RES_CHECK_TELEPORT = {
    cmd = 20028,
    message = "msg.SC_Res_Check_Teleport"
  },
  CS_COLLECTION_GET_LIST = {
    cmd = 20100,
    message = "msg.CS_Collection_Get_List"
  },
  SC_COLLECTION_GET_LIST = {
    cmd = 20101,
    message = "msg.SC_Collection_Get_List"
  },
  CS_COLLECTION_OPERATE = {
    cmd = 20102,
    message = "msg.CS_Collection_Operate"
  },
  SC_COLLECTION_OPERATE = {
    cmd = 20103,
    message = "msg.SC_Collection_Operate"
  },
  SC_COLLECTION_DATA_NTF = {
    cmd = 20104,
    message = "msg.SC_Collection_Data_Ntf"
  },
  CS_MOTIVE_EQUIP = {
    cmd = 20150,
    message = "msg.CS_Motive_Equip"
  },
  SC_MOTIVE_EQUIP = {
    cmd = 20151,
    message = "msg.SC_Motive_Equip"
  },
  CS_MOTIVE_LEVEUP = {
    cmd = 20152,
    message = "msg.CS_Motive_LevelUp"
  },
  SC_MOTIVE_LEVEUP = {
    cmd = 20153,
    message = "msg.SC_Motive_LevelUp"
  },
  CS_MOTIVE_REFINEUP = {
    cmd = 20154,
    message = "msg.CS_Motive_RefineUp"
  },
  SC_MOTIVE_REFINEUP = {
    cmd = 20155,
    message = "msg.SC_Motive_RefineUp"
  },
  CS_MOTIVE_DECOMPOSE = {
    cmd = 20156,
    message = "msg.CS_Motive_Decompose"
  },
  SC_MOTIVE_DECOMPOSE = {
    cmd = 20157,
    message = "msg.SC_Motive_Decompose"
  },
  CS_MOTIVE_LOCK = {
    cmd = 20158,
    message = "msg.CS_Motive_Lock"
  },
  SC_MOTIVE_LOCK = {
    cmd = 20159,
    message = "msg.SC_Motive_Lock"
  },
  CS_MOTIVE_UNEQUIP = {
    cmd = 20160,
    message = "msg.CS_Motive_Unequip"
  },
  SC_MOTIVE_UNEQUIP = {
    cmd = 20161,
    message = "msg.SC_Motive_Unequip"
  },
  CS_MOTIVE_QUERY = {
    cmd = 20162,
    message = "msg.CS_Motive_Query"
  },
  SC_MOTIVE_QUERY = {
    cmd = 20163,
    message = "msg.SC_Motive_Query"
  },
  CS_MOTIVE_BREAK = {
    cmd = 20164,
    message = "msg.CS_Motive_Break"
  },
  SC_MOTIVE_BREAK = {
    cmd = 20165,
    message = "msg.SC_Motive_Break"
  },
  SC_MOTIVE_ADD_NTF = {
    cmd = 20166,
    message = "msg.SC_Motive_Add_Ntf"
  },
  SC_MOTIVE_REMOVE_NTF = {
    cmd = 20167,
    message = "msg.SC_Motive_Remove_Ntf"
  },
  SC_MOTIVE_SKIN_UNLOCK_NTF = {
    cmd = 20168,
    message = "msg.SC_Motive_Skin_Unlock_Ntf"
  },
  CS_MOTIVE_CHANGE_SKIN_REQ = {
    cmd = 20169,
    message = "msg.CS_Motive_Change_Skin_Req"
  },
  SC_MOTIVE_CHANGE_SKIN_RSP = {
    cmd = 20170,
    message = "msg.SC_Motive_Change_Skin_Rsp"
  },
  CS_DUNGEONS_ENTER = {
    cmd = 20202,
    message = "msg.CS_Dungeons_Enter"
  },
  SC_DUNGEONS_ENTER = {
    cmd = 20203,
    message = "msg.SC_Dungeons_Enter"
  },
  CS_DUNGEONS_FINISH = {
    cmd = 20204,
    message = "msg.CS_Dungeons_Finish"
  },
  SC_DUNGEONS_FINISH = {
    cmd = 20205,
    message = "msg.SC_Dungeons_Finish"
  },
  SC_DUNGEONS_DATA_NTF = {
    cmd = 20206,
    message = "msg.SC_Dungeons_Data_Ntf"
  },
  CS_DUNGEONS_ENTER_ALREADY = {
    cmd = 20207,
    message = "msg.CS_Dungeons_Enter_Already"
  },
  CS_DUNGEONS_CURRENT_DATA = {
    cmd = 20208,
    message = "msg.CS_Dungeons_Current_Data"
  },
  SC_DUNGEONS_CURRENT_DATA = {
    cmd = 20209,
    message = "msg.SC_Dungeons_Current_Data"
  },
  SC_DUNGEONS_ENTER_ALREADY = {
    cmd = 20210,
    message = "msg.SC_Dungeons_Enter_Already"
  },
  SC_DUNGEONS_GROUP_ACTIVATE_NTF = {
    cmd = 20211,
    message = "msg.SC_Dungeons_Group_Activate_Ntf"
  },
  CS_DUNGEONS_GROUP_UNLOCK_REQ = {
    cmd = 20212,
    message = "msg.CS_Dungeons_Group_Unlock_Req"
  },
  SC_DUNGEONS_GROUP_UNLOCK_RSP = {
    cmd = 20213,
    message = "msg.SC_Dungeons_Group_Unlock_Rsp"
  },
  CS_DUNGEONS_REPLAY = {
    cmd = 20214,
    message = "msg.CS_Dungeons_Replay"
  },
  SC_DUNGEONS_REPLAY = {
    cmd = 20215,
    message = "msg.SC_Dungeons_Replay"
  },
  CS_DUNGEONS_SELECT_REWARD_REQ = {
    cmd = 20216,
    message = "msg.CS_Dungeons_Select_Reward_Req"
  },
  SC_DUNGEONS_SELECT_REWARD_RSP = {
    cmd = 20217,
    message = "msg.SC_Dungeons_Select_Reward_Rsp"
  },
  CS_DUNGEONS_SWEEP_REQ = {
    cmd = 20218,
    message = "msg.CS_Dungeons_Sweep_Req"
  },
  SC_DUNGEONS_SWEEP_RSP = {
    cmd = 20219,
    message = "msg.SC_Dungeons_Sweep_Rsp"
  },
  CS_CHARGE_GOODS_ORDER = {
    cmd = 20300,
    message = "msg.CS_Charge_Goods_Order"
  },
  SC_CHARGE_GOODS_ORDER = {
    cmd = 20301,
    message = "msg.SC_Charge_Goods_Order"
  },
  SC_CHARGE_FINISH = {
    cmd = 20302,
    message = "msg.SC_Charge_Finish"
  },
  CS_ACCOUNT_LOGIN_SDK = {
    cmd = 20303,
    message = "msg.CS_Account_Login_Sdk"
  },
  SC_ACCOUNT_LOGIN_SDK = {
    cmd = 20304,
    message = "msg.SC_Account_Login_Sdk"
  },
  CS_CHARGE_GOODS_LIST = {
    cmd = 20305,
    message = "msg.CS_Charge_Goods_List"
  },
  SC_CHARGE_GOODS_LIST = {
    cmd = 20306,
    message = "msg.SC_Charge_Goods_List"
  },
  SC_CHARGE_DEBT_STATE_NTF = {
    cmd = 20309,
    message = "msg.SC_Charge_Debt_State_Ntf"
  },
  CS_CHARGE_DEBT_STATE_REQ = {
    cmd = 20310,
    message = "msg.CS_Charge_Debt_State_Req"
  },
  SC_CHARGE_DEBT_STATE_RSP = {
    cmd = 20311,
    message = "msg.SC_Charge_Debt_State_Rsp"
  },
  CS_MAP_GET_ALL_TARGETS = {
    cmd = 20350,
    message = "msg.CS_Map_Get_All_Targets"
  },
  SC_MAP_GET_ALL_TARGETS = {
    cmd = 20351,
    message = "msg.SC_Map_Get_All_Targets"
  },
  CS_MAP_TRACK_TARGET = {
    cmd = 20352,
    message = "msg.CS_Map_Track_Target"
  },
  SC_MAP_TRACK_TARGET = {
    cmd = 20353,
    message = "msg.SC_Map_Track_Target"
  },
  CS_MAP_CANCEL_TRACK_TARGET = {
    cmd = 20354,
    message = "msg.CS_Map_Cancel_Track_Target"
  },
  SC_MAP_CANCEL_TRACK_TARGET = {
    cmd = 20355,
    message = "msg.SC_Map_Cancel_Track_Target"
  },
  CS_SILVER_CREATURE_REQ = {
    cmd = 20400,
    message = "msg.CS_Silver_Creature_Req"
  },
  SC_SILVER_CREATURE_RSP = {
    cmd = 20401,
    message = "msg.SC_Silver_Creature_Rsp"
  },
  SC_SILVER_CREATURE_ADD_NTF = {
    cmd = 20402,
    message = "msg.SC_Silver_Creature_Add_Ntf"
  },
  SC_SILVER_CREATURE_INSTITUTE_CHANGE_NTF = {
    cmd = 20403,
    message = "msg.SC_Silver_Creature_Institute_Change_Ntf"
  },
  CS_REQ_SILVER_CREATURE_IN_BATTLE = {
    cmd = 20408,
    message = "msg.CS_Req_Silver_Creature_In_Battle"
  },
  SC_RES_SILVER_CREATURE_IN_BATTLE_RESULT = {
    cmd = 20409,
    message = "msg.SC_Res_Silver_Creature_In_Battle_Result"
  },
  CS_REQ_SILVER_CREATURE_LEAVE_BATTLE = {
    cmd = 20410,
    message = "msg.CS_Req_Silver_Creature_Leave_Battle"
  },
  SC_RES_SILVER_CREATURE_LEAVE_BATTLE_RESULT = {
    cmd = 20411,
    message = "msg.SC_Res_Silver_Creature_Leave_Battle_Result"
  },
  SC_SILVER_CREATURE_REWARD_REQ = {
    cmd = 20412,
    message = "msg.CS_Silver_Creature_Reward_Req"
  },
  SC_SILVER_CREATURE_REWARD_RSP = {
    cmd = 20413,
    message = "msg.SC_Silver_Creature_Reward_Rsp"
  },
  SC_SILVER_CREATURE_LEVEL_UP_NTF = {
    cmd = 20414,
    message = "msg.SC_Silver_Creature_Level_Up_Ntf"
  },
  CS_ACHIEVEMENT_QUERY = {
    cmd = 20450,
    message = "msg.CS_Achievement_Query"
  },
  SC_ACHIEVEMENT_QUERY = {
    cmd = 20451,
    message = "msg.SC_Achievement_Query"
  },
  CS_ACHIEVEMENT_CLAIM_REWARD = {
    cmd = 20452,
    message = "msg.CS_Achievement_Claim_Reward"
  },
  SC_ACHIEVEMENT_CLAIM_REWARD = {
    cmd = 20453,
    message = "msg.SC_Achievement_Claim_Reward"
  },
  SC_ACHIEVEMENT_COMPLETE_NOTIFY = {
    cmd = 20454,
    message = "msg.SC_Achievement_Complete_Notify"
  },
  CS_REQ_HOUSE_INFO = {
    cmd = 20500,
    message = "msg.CS_House_Info_Req"
  },
  SC_RES_HOUSE_INFO = {
    cmd = 20501,
    message = "msg.SC_House_Info_Rsp"
  },
  CS_REQ_BUY_HOUSE = {
    cmd = 20502,
    message = "msg.CS_Buy_House_Req"
  },
  SC_RES_BUY_HOUSE = {
    cmd = 20503,
    message = "msg.SC_Buy_House_Rsp"
  },
  CS_REQ_UPGRADE_HOUSE = {
    cmd = 20506,
    message = "msg.CS_Upgrade_House_Req"
  },
  SC_RES_UPGRADE_HOUSE = {
    cmd = 20507,
    message = "msg.SC_Upgrade_House_Rsp"
  },
  CS_REQ_CLAIM_HOUSE_INCOME = {
    cmd = 20509,
    message = "msg.CS_Claim_House_Income_Req"
  },
  SC_RES_CLAIM_HOUSE_INCOME = {
    cmd = 20510,
    message = "msg.SC_Claim_House_Income_Rsp"
  },
  CS_DISPATCH_CHARACTER_TO_HOUSE_REQ = {
    cmd = 20511,
    message = "msg.CS_Dispatch_Character_To_House_Req"
  },
  SC_DISPATCH_CHARACTER_TO_HOUSE_RSP = {
    cmd = 20512,
    message = "msg.SC_Dispatch_Character_To_House_Rsp"
  },
  CS_EXIT_CHARACTER_FROM_HOUSE_REQ = {
    cmd = 20513,
    message = "msg.CS_Exit_Character_From_House_Req"
  },
  SC_EXIT_CHARACTER_FROM_HOUSE_RSP = {
    cmd = 20514,
    message = "msg.SC_Exit_Character_From_House_Rsp"
  },
  CS_CLAIM_DISPATCH_REWARD_REQ = {
    cmd = 20515,
    message = "msg.CS_Claim_Dispatch_Reward_Req"
  },
  SC_CLAIM_DISPATCH_REWARD_RSP = {
    cmd = 20516,
    message = "msg.SC_Claim_Dispatch_Reward_Rsp"
  },
  CS_UNLOCK_HOUSE_REQ = {
    cmd = 20517,
    message = "msg.CS_Unlock_House_Req"
  },
  SC_UNLOCK_HOUSE_RSP = {
    cmd = 20518,
    message = "msg.SC_Unlock_House_Rsp"
  },
  SC_HOUSE_SYS_CHANGE_NTF = {
    cmd = 20519,
    message = "msg.SC_House_Sys_Change_Ntf"
  },
  CS_CLAIM_HOUSE_TARGET_GROUP_REWARD_REQ = {
    cmd = 20521,
    message = "msg.CS_Claim_House_Target_Group_Reward_Req"
  },
  SC_CLAIM_HOUSE_TARGET_GROUP_REWARD_RSP = {
    cmd = 20522,
    message = "msg.SC_Claim_House_Target_Group_Reward_Rsp"
  },
  CS_UPGRADE_HOUSE_SYS_REQ = {
    cmd = 20523,
    message = "msg.CS_Upgrade_House_Sys_Req"
  },
  SC_UPGRADE_HOUSE_SYS_RSP = {
    cmd = 20524,
    message = "msg.SC_Upgrade_House_Sys_Rsp"
  },
  CS_HOUSE_SHOP_INFO_REQ = {
    cmd = 20525,
    message = "msg.CS_House_Shop_Info_Req"
  },
  SC_HOUSE_SHOP_INFO_RSP = {
    cmd = 20526,
    message = "msg.SC_House_Shop_Info_Rsp"
  },
  CS_REFRESH_HOUSE_SHOP_GOODS_REQ = {
    cmd = 20527,
    message = "msg.CS_Refresh_House_Shop_Goods_Req"
  },
  SC_REFRESH_HOUSE_SHOP_GOODS_RSP = {
    cmd = 20528,
    message = "msg.SC_Refresh_House_Shop_Goods_Rsp"
  },
  CS_BUY_HOUSE_SHOP_GOODS_REQ = {
    cmd = 20529,
    message = "msg.CS_Buy_House_Shop_Goods_Req"
  },
  SC_BUY_HOUSE_SHOP_GOODS_RSP = {
    cmd = 20530,
    message = "msg.SC_Buy_House_Shop_Goods_Rsp"
  },
  SC_UPDATE_HOUSE_SHOP_INFO_NTF = {
    cmd = 20531,
    message = "msg.SC_Update_House_Shop_Info_Ntf"
  },
  CS_BATCH_DISPATCH_CHARACTER_REQ = {
    cmd = 20532,
    message = "msg.CS_Batch_Dispatch_Character_Req"
  },
  SC_BATCH_DISPATCH_CHARACTER_RSP = {
    cmd = 20533,
    message = "msg.SC_Batch_Dispatch_Character_Rsp"
  },
  CS_BATCH_CLAIM_DISPATCH_REWARD_REQ = {
    cmd = 20534,
    message = "msg.CS_Batch_Claim_Dispatch_Reward_Req"
  },
  SC_BATCH_CLAIM_DISPATCH_REWARD_RSP = {
    cmd = 20535,
    message = "msg.SC_Batch_Claim_Dispatch_Reward_Rsp"
  },
  SC_UPDATE_HOUSE_INFO_NTF = {
    cmd = 20536,
    message = "msg.SC_Update_House_Info_Ntf"
  },
  CS_STATION_INTERIOR_RESIDENT_REQ = {
    cmd = 20537,
    message = "msg.CS_Station_Interior_Resident_Req"
  },
  SC_STATION_INTERIOR_RESIDENT_RSP = {
    cmd = 20538,
    message = "msg.SC_Station_Interior_Resident_Rsp"
  },
  CS_HOUSE_INTERIOR_CHAR_INTERACT_REQ = {
    cmd = 20539,
    message = "msg.CS_House_Interior_Char_Interact_Req"
  },
  SC_HOUSE_INTERIOR_CHAR_INTERACT_RSP = {
    cmd = 20540,
    message = "msg.SC_House_Interior_Char_Interact_Rsp"
  },
  CS_HOUSE_INTERIOR_DATA_REQ = {
    cmd = 20541,
    message = "msg.CS_House_Interior_Data_Req"
  },
  SC_HOUSE_INTERIOR_DATA_RSP = {
    cmd = 20542,
    message = "msg.SC_House_Interior_Data_Rsp"
  },
  CS_MONTH_CARD_QUERY = {
    cmd = 20550,
    message = "msg.CS_Month_Card_Query"
  },
  SC_MONTH_CARD_QUERY = {
    cmd = 20551,
    message = "msg.SC_Month_Card_Query"
  },
  SC_MONTH_CARD_DELIVER_NTF = {
    cmd = 20552,
    message = "msg.SC_Month_Card_Deliver_Ntf"
  },
  SC_MONTH_CARD_DAILY_REWARD_NTF = {
    cmd = 20553,
    message = "msg.SC_Month_Card_Daily_Reward_Ntf"
  },
  SC_MONTH_CARD_DISABLE_NTF = {
    cmd = 20554,
    message = "msg.SC_Month_Card_Disable_Ntf"
  },
  CS_MAIL_GET_LIST = {
    cmd = 20600,
    message = "msg.CS_Mail_Get_List"
  },
  SC_MAIL_GET_LIST = {
    cmd = 20601,
    message = "msg.SC_Mail_Get_List"
  },
  CS_MAIL_READ = {
    cmd = 20602,
    message = "msg.CS_Mail_Read"
  },
  SC_MAIL_READ = {
    cmd = 20603,
    message = "msg.SC_Mail_Read"
  },
  CS_MAIL_RECV_ATTACHMENTS = {
    cmd = 20604,
    message = "msg.CS_Mail_Recv_Attachments"
  },
  SC_MAIL_RECV_ATTACHMENTS = {
    cmd = 20605,
    message = "msg.SC_Mail_Recv_Attachments"
  },
  CS_MAIL_DEL = {
    cmd = 20606,
    message = "msg.CS_Mail_Del"
  },
  SC_MAIL_DEL = {
    cmd = 20607,
    message = "msg.SC_Mail_Del"
  },
  CS_MAIL_DEL_ALL_READED = {
    cmd = 20608,
    message = "msg.CS_Mail_Del_All_Readed"
  },
  SC_MAIL_DEL_ALL_READED = {
    cmd = 20609,
    message = "msg.SC_Mail_Del_All_Readed"
  },
  CS_MAIL_RECV_ALL_ATTACHMENTS = {
    cmd = 20610,
    message = "msg.CS_Mail_Recv_All_Attachments"
  },
  SC_MAIL_RECV_ALL_ATTACHMENTS = {
    cmd = 20611,
    message = "msg.SC_Mail_Recv_All_Attachments"
  },
  SC_MAIL_ADD_DEL_NTF = {
    cmd = 20612,
    message = "msg.SC_Mail_Add_Del_Nft"
  },
  CS_REQ_NOTICE_LIST = {
    cmd = 20650,
    message = "msg.CS_Notice_List"
  },
  SC_RES_NOTICE_LIST = {
    cmd = 20651,
    message = "msg.SC_Notice_List"
  },
  SC_MARQUEE_NTF = {
    cmd = 20652,
    message = "msg.SC_Marquee_Ntf"
  },
  SC_NOTICE_OPEN_NTF = {
    cmd = 20653,
    message = "msg.SC_Notice_Open_Ntf"
  },
  SC_HORDE_DATA_NTF = {
    cmd = 20702,
    message = "msg.SC_Horde_Data_Ntf"
  },
  CS_DUNGEONS_FULL_DATA = {
    cmd = 20703,
    message = "msg.CS_Dungeons_Full_Data"
  },
  SC_DUNGEONS_FULL_DATA = {
    cmd = 20704,
    message = "msg.SC_Dungeons_Full_Data"
  },
  CS_SIGNIN_ACTIVITY_DATA = {
    cmd = 20751,
    message = "msg.CS_SignIn_Activity_Data"
  },
  SC_SIGNIN_ACTIVITY_DATA = {
    cmd = 20752,
    message = "msg.SC_SignIn_Activity_Data"
  },
  CS_SIGNIN_ACTIVITY_REWARD = {
    cmd = 20753,
    message = "msg.CS_SignIn_Activity_Reward"
  },
  SC_SIGNIN_ACTIVITY_REWARD = {
    cmd = 20754,
    message = "msg.SC_SignIn_Activity_Reward"
  },
  SC_SIGNIN_ACTIVITY_POP = {
    cmd = 20755,
    message = "msg.SC_SignIn_Activity_Pop"
  },
  CS_OUTSIDE_ATTRIB_QUERY = {
    cmd = 20800,
    message = "msg.CS_Outside_Attrib_Query"
  },
  SC_OUTSIDE_ATTRIB_QUERY = {
    cmd = 20801,
    message = "msg.SC_Outside_Attrib_Query"
  },
  SC_OUTSIDE_ATTRIB_NTF = {
    cmd = 20802,
    message = "msg.SC_Outside_Attrib_Ntf"
  },
  CS_WANTED_BIONICS_ATTRIB_QUERY = {
    cmd = 20803,
    message = "msg.CS_Wanted_Bionics_Attrib_Query"
  },
  SC_WANTED_BIONICS_ATTRIB_QUERY = {
    cmd = 20804,
    message = "msg.SC_Wanted_Bionics_Attrib_Query"
  },
  SC_WANTED_BIONICS_ATTRIB_NTF = {
    cmd = 20805,
    message = "msg.SC_Wanted_Bionics_Attrib_Ntf"
  },
  CS_OUTSIDE_ATTRIB_DETAILS_QUERY_REQ = {
    cmd = 20806,
    message = "msg.CS_Outside_Attrib_Details_Query_Req"
  },
  SC_OUTSIDE_ATTRIB_DETAILS_QUERY_RSP = {
    cmd = 20807,
    message = "msg.SC_Outside_Attrib_Details_Query_Rsp"
  },
  CS_SIGN_GIFT_LIST_REQ = {
    cmd = 20850,
    message = "msg.CS_Sign_Gift_List_Req"
  },
  SC_SIGN_GIFT_LIST_RSP = {
    cmd = 20851,
    message = "msg.SC_Sign_Gift_List_Rsp"
  },
  CS_SIGN_GIFT_CLAIM_REQ = {
    cmd = 20852,
    message = "msg.CS_Sign_Gift_Claim_Req"
  },
  SC_SIGN_GIFT_CLAIM_RSP = {
    cmd = 20853,
    message = "msg.SC_Sign_Gift_Claim_Rsp"
  },
  SC_SIGN_GIFT_DELIVER_NTF = {
    cmd = 20854,
    message = "msg.SC_Sign_Gift_Deliver_Ntf"
  },
  SC_SIGN_GIFT_REFRESH_NTF = {
    cmd = 20855,
    message = "msg.SC_Sign_Gift_Refresh_Ntf"
  },
  CS_ENTER_BATTLE = {
    cmd = 20900,
    message = "msg.CS_Enter_Battle"
  },
  SC_ENTER_BATTLE = {
    cmd = 20901,
    message = "msg.SC_Enter_Battle"
  },
  CS_LEAVE_BATTLE = {
    cmd = 20902,
    message = "msg.CS_Leave_Battle"
  },
  SC_LEAVE_BATTLE = {
    cmd = 20903,
    message = "msg.SC_Leave_Battle"
  },
  CS_PAUSE_BATTLE = {
    cmd = 20904,
    message = "msg.CS_Pause_Battle"
  },
  SC_PAUSE_BATTLE = {
    cmd = 20905,
    message = "msg.SC_Pause_Battle"
  },
  CS_START_BATTLE = {
    cmd = 20906,
    message = "msg.CS_Start_Battle"
  },
  SC_START_BATTLE = {
    cmd = 20907,
    message = "msg.SC_Start_Battle"
  },
  CS_GET_BATTLE_DATA_REQ = {
    cmd = 20908,
    message = "msg.CS_Get_Battle_Data_Req"
  },
  SC_GET_BATTLE_DATA_RSP = {
    cmd = 20909,
    message = "msg.SC_Get_Battle_Data_Rsp"
  },
  CS_CLEAR_BATTLE_DATA_REQ = {
    cmd = 20910,
    message = "msg.CS_Clear_Battle_Data_Req"
  },
  SC_CLEAR_BATTLE_DATA_RSP = {
    cmd = 20911,
    message = "msg.SC_Clear_Battle_Data_Rsp"
  },
  CS_ALL_BATTLE_DATA_REQ = {
    cmd = 20912,
    message = "msg.CS_All_Battle_Data_Req"
  },
  SC_ALL_BATTLE_DATA_RSP = {
    cmd = 20913,
    message = "msg.SC_All_Battle_Data_Rsp"
  },
  CS_WANTED_OUTSIDE_DATA = {
    cmd = 21000,
    message = "msg.CS_Wanted_Outside_Data"
  },
  SC_WANTED_OUTSIDE_DATA = {
    cmd = 21001,
    message = "msg.SC_Wanted_Outside_Data"
  },
  SC_WANTED_OUTSIDE_DATA_NTF = {
    cmd = 21002,
    message = "msg.SC_Wanted_Outside_Data_Ntf"
  },
  CS_ENTER_WANTED = {
    cmd = 21003,
    message = "msg.CS_Enter_Wanted"
  },
  SC_ENTER_WANTED = {
    cmd = 21004,
    message = "msg.SC_Enter_Wanted"
  },
  CS_WANTED_INSIDE_DATA = {
    cmd = 21005,
    message = "msg.CS_Wanted_Inside_Data"
  },
  SC_WANTED_INSIDE_DATA = {
    cmd = 21006,
    message = "msg.SC_Wanted_Inside_Data"
  },
  SC_WANTED_STEP_NTF = {
    cmd = 21007,
    message = "msg.SC_Wanted_Step_Ntf"
  },
  CS_WANTED_CHOOSE_AWARD = {
    cmd = 21008,
    message = "msg.CS_Wanted_Choose_Award"
  },
  SC_WANTED_CHOOSE_AWARD = {
    cmd = 21009,
    message = "msg.SC_Wanted_Choose_Award"
  },
  CS_WANTED_OVER = {
    cmd = 21010,
    message = "msg.CS_Wanted_Over"
  },
  SC_WANTED_OVER = {
    cmd = 21011,
    message = "msg.SC_Wanted_Over"
  },
  CS_WANTED_STAMINA_EXCHANGE = {
    cmd = 21012,
    message = "msg.CS_Wanted_Stamina_Exchange"
  },
  SC_WANTED_STAMINA_EXCHANGE = {
    cmd = 21013,
    message = "msg.SC_Wanted_Stamina_Exchange"
  },
  CS_WANTED_RESET_POINT = {
    cmd = 21014,
    message = "msg.CS_Wanted_Reset_Point"
  },
  SC_WANTED_RESET_POINT = {
    cmd = 21015,
    message = "msg.SC_Wanted_Reset_Point"
  },
  CS_WANTED_LEAVE = {
    cmd = 21016,
    message = "msg.CS_Wanted_Leave"
  },
  SC_WANTED_LEAVE = {
    cmd = 21017,
    message = "msg.SC_Wanted_Leave"
  },
  CS_WANTED_BLESS_BOND_REQ = {
    cmd = 21018,
    message = "msg.CS_Wanted_Bless_Bond_Req"
  },
  SC_WANTED_BLESS_BOND_RES = {
    cmd = 21019,
    message = "msg.SC_Wanted_Bless_Bond_Res"
  },
  SC_WANTED_BLESS_NTF = {
    cmd = 21020,
    message = "msg.SC_Wanted_Bless_Ntf"
  },
  SC_WANTED_BOND_NTF = {
    cmd = 21021,
    message = "msg.SC_Wanted_Bond_Ntf"
  },
  CS_WANTED_BIONICS_REQ = {
    cmd = 21022,
    message = "msg.CS_Wanted_Bionics_Req"
  },
  SC_WANTED_BIONICS_RES = {
    cmd = 21023,
    message = "msg.SC_Wanted_Bionics_Res"
  },
  SC_WANTED_BIONICS_NTF = {
    cmd = 21024,
    message = "msg.SC_Wanted_Bionics_Ntf"
  },
  SC_WANTED_RELICS_NTF = {
    cmd = 21025,
    message = "msg.SC_Wanted_Relics_Ntf"
  },
  CS_WANTED_RELICS_REQ = {
    cmd = 21026,
    message = "msg.CS_Wanted_Relics_Req"
  },
  SC_WANTED_RELICS_RES = {
    cmd = 21027,
    message = "msg.SC_Wanted_Relics_Res"
  },
  CS_WANTED_ADVENTURE_REQ = {
    cmd = 21028,
    message = "msg.CS_Wanted_Adventure_Req"
  },
  SC_WANTED_ADVENTURE_RES = {
    cmd = 21029,
    message = "msg.SC_Wanted_Adventure_Res"
  },
  CS_WANTED_ADVENTURE_CHANGE_REQ = {
    cmd = 21030,
    message = "msg.CS_Wanted_Adventure_Change_Req"
  },
  SC_WANTED_ADVENTURE_CHANGE_RES = {
    cmd = 21031,
    message = "msg.SC_Wanted_Adventure_Change_Res"
  },
  CS_WANTED_SHOP_REQ = {
    cmd = 21032,
    message = "msg.CS_Wanted_Shop_Req"
  },
  SC_WANTED_SHOP_RES = {
    cmd = 21033,
    message = "msg.SC_Wanted_Shop_Res"
  },
  CS_WANTED_SHOP_BUY_REQ = {
    cmd = 21034,
    message = "msg.CS_Wanted_Shop_Buy_Req"
  },
  SC_WANTED_SHOP_BUY_RES = {
    cmd = 21035,
    message = "msg.SC_Wanted_Shop_Buy_Res"
  },
  CS_WANTED_REVIVE_REQ = {
    cmd = 21036,
    message = "msg.CS_Wanted_Revive_Req"
  },
  SC_WANTED_REVIVE_RES = {
    cmd = 21037,
    message = "msg.SC_Wanted_Revive_Res"
  },
  CS_WANTED_RECOVER_REQ = {
    cmd = 21038,
    message = "msg.CS_Wanted_Recover_Req"
  },
  SC_WANTED_RECOVER_RES = {
    cmd = 21039,
    message = "msg.SC_Wanted_Recover_Res"
  },
  CS_WANTED_BIONIC_GIVEUP_REQ = {
    cmd = 21040,
    message = "msg.CS_Wanted_Bionic_Giveup_Req"
  },
  SC_WANTED_BIONIC_GIVEUP_RSP = {
    cmd = 21041,
    message = "msg.SC_Wanted_Bionic_Giveup_Rsp"
  },
  CS_WANTED_EFFECT_REQ = {
    cmd = 21042,
    message = "msg.CS_Wanted_Effect_Req"
  },
  SC_WANTED_EFFECT_RSP = {
    cmd = 21043,
    message = "msg.SC_Wanted_Effect_Rsp"
  },
  SC_WANTED_EFFECT_NTF = {
    cmd = 21044,
    message = "msg.SC_Wanted_Effect_Ntf"
  },
  SC_WANTED_NPC_NTF = {
    cmd = 21047,
    message = "msg.SC_Wanted_Npc_Ntf"
  },
  CS_WANTED_NPC_INTERACT_REQ = {
    cmd = 21048,
    message = "msg.CS_Wanted_Npc_Interact_Req"
  },
  SC_WANTED_NPC_INTERACT_RSP = {
    cmd = 21049,
    message = "msg.SC_Wanted_Npc_Interact_Rsp"
  },
  SC_WANTED_AWARD_NTF = {
    cmd = 21050,
    message = "msg.SC_Wanted_Award_Ntf"
  },
  CS_WANTED_CREDIT_DATA = {
    cmd = 21051,
    message = "msg.CS_Wanted_Credit_Data"
  },
  SC_WANTED_CREDIT_DATA = {
    cmd = 21052,
    message = "msg.SC_Wanted_Credit_Data"
  },
  CS_WANTED_CREDIT_CLAIM = {
    cmd = 21053,
    message = "msg.CS_Wanted_Credit_Claim"
  },
  SC_WANTED_CREDIT_CLAIM = {
    cmd = 21054,
    message = "msg.SC_Wanted_Credit_Claim"
  },
  SC_WANTED_CREDIT_UPDATE_NTF = {
    cmd = 21055,
    message = "msg.SC_Wanted_Credit_Update_Ntf"
  },
  CS_WANTED_CREDIT_CLAIM_ALL = {
    cmd = 21056,
    message = "msg.CS_Wanted_Credit_Claim_All"
  },
  SC_WANTED_CREDIT_CLAIM_ALL = {
    cmd = 21057,
    message = "msg.SC_Wanted_Credit_Claim_All"
  },
  SC_WANTED_SHOP_NTF = {
    cmd = 21058,
    message = "msg.SC_Wanted_Shop_Ntf"
  },
  CS_WANTED_AWARD_REFRESH_REQ = {
    cmd = 21059,
    message = "msg.CS_Wanted_Award_Refresh_Req"
  },
  SC_WANTED_AWARD_REFRESH_RSP = {
    cmd = 21060,
    message = "msg.SC_Wanted_Award_Refresh_Rsp"
  },
  CS_WANTED_AWARD_DATA_REQ = {
    cmd = 21061,
    message = "msg.CS_Wanted_Award_Data_Req"
  },
  SC_WANTED_AWARD_DATA_RSP = {
    cmd = 21062,
    message = "msg.SC_Wanted_Award_Data_Rsp"
  },
  SC_WANTED_STAMINA_WEEK_FREE_NTF = {
    cmd = 21063,
    message = "msg.SC_Wanted_Stamina_Week_Free_Ntf"
  },
  CS_WANTED_CHOOSE_DROP_SET_REQ = {
    cmd = 21066,
    message = "msg.CS_Wanted_Choose_Drop_Set_Req"
  },
  SC_WANTED_CHOOSE_DROP_SET_RSP = {
    cmd = 21067,
    message = "msg.SC_Wanted_Choose_Drop_Set_Rsp"
  },
  CS_WANTED_CHOOSE_DROP_QUERY_REQ = {
    cmd = 21068,
    message = "msg.CS_Wanted_Choose_Drop_Query_Req"
  },
  SC_WANTED_CHOOSE_DROP_QUERY_RSP = {
    cmd = 21069,
    message = "msg.SC_Wanted_Choose_Drop_Query_Rsp"
  },
  CS_WANTED_WP_SWITCH_SET_REQ = {
    cmd = 21070,
    message = "msg.CS_Wanted_WPSwitch_Set_Req"
  },
  SC_WANTED_WP_SWITCH_SET_RSP = {
    cmd = 21071,
    message = "msg.SC_Wanted_WPSwitch_Set_Rsp"
  },
  CS_WANTED_WP_SWITCH_QUERY_REQ = {
    cmd = 21072,
    message = "msg.CS_Wanted_WPSwitch_Query_Req"
  },
  SC_WANTED_WP_SWITCH_QUERY_RSP = {
    cmd = 21073,
    message = "msg.SC_Wanted_WPSwitch_Query_Rsp"
  },
  CS_BATTLE_PASS_DATA = {
    cmd = 21100,
    message = "msg.CS_Battle_Pass_Data"
  },
  SC_BATTLE_PASS_DATA = {
    cmd = 21101,
    message = "msg.SC_Battle_Pass_Data"
  },
  CS_BATTLE_PASS_AWARD = {
    cmd = 21102,
    message = "msg.CS_Battle_Pass_Award"
  },
  SC_BATTLE_PASS_AWARD = {
    cmd = 21103,
    message = "msg.SC_Battle_Pass_Award"
  },
  SC_BATTLE_PASS_NTF = {
    cmd = 21104,
    message = "msg.SC_Battle_Pass_Ntf"
  },
  CS_DAILY_MISSION_QUERY = {
    cmd = 21150,
    message = "msg.CS_Daily_Mission_Query"
  },
  SC_DAILY_MISSION_QUERY = {
    cmd = 21151,
    message = "msg.SC_Daily_Mission_Query"
  },
  CS_DAILY_MISSION_ACTIVEPOINT_CLAIM = {
    cmd = 21152,
    message = "msg.CS_Daily_Mission_ActivePoint_Claim"
  },
  SC_DAILY_MISSION_ACTIVEPOINT_CLAIM = {
    cmd = 21153,
    message = "msg.SC_Daily_Mission_ActivePoint_Claim"
  },
  CS_DAILY_MISSION_REWARD_CLAIM = {
    cmd = 21154,
    message = "msg.CS_Daily_Mission_Reward_Claim"
  },
  SC_DAILY_MISSION_REWARD_CLAIM = {
    cmd = 21155,
    message = "msg.SC_Daily_Mission_Reward_Claim"
  },
  SC_DAILY_MISSION_NTF = {
    cmd = 21156,
    message = "msg.SC_Daily_Mission_Ntf"
  },
  CS_REQ_REGION_PROGRESS = {
    cmd = 21200,
    message = "msg.CS_Req_Region_Progress"
  },
  SC_RES_REGION_PROGRESS = {
    cmd = 21201,
    message = "msg.SC_Res_Region_Progress"
  },
  CS_REQ_CLAIM_REWARD = {
    cmd = 21202,
    message = "msg.CS_Req_Claim_Reward"
  },
  SC_RES_CLAIM_REWARD = {
    cmd = 21203,
    message = "msg.SC_Res_Claim_Reward"
  },
  SC_UNLOCK_SUB_REGION_NTF = {
    cmd = 21204,
    message = "msg.SC_Unlock_Sub_Region_Ntf"
  },
  SC_SUB_REGION_UPDATE_NTF = {
    cmd = 21205,
    message = "msg.SC_Sub_Region_Update_Ntf"
  },
  CS_REQ_UNLOCKED_WIND_ROADS = {
    cmd = 21206,
    message = "msg.CS_Req_Unlocked_Wind_Roads"
  },
  SC_RES_UNLOCKED_WIND_ROADS = {
    cmd = 21207,
    message = "msg.SC_Res_Unlocked_Wind_Roads"
  },
  SC_UNLOCK_WIND_ROAD_NTF = {
    cmd = 21208,
    message = "msg.SC_Unlock_Wind_Road_Ntf"
  },
  CS_REQ_UNLOCK_WIND_ROAD_BY_COST = {
    cmd = 21209,
    message = "msg.CS_Req_Unlock_Wind_Road_By_Cost"
  },
  SC_RES_UNLOCK_WIND_ROAD_BY_COST = {
    cmd = 21210,
    message = "msg.SC_Res_Unlock_Wind_Road_By_Cost"
  },
  CS_REQ_GUIDE_INFO = {
    cmd = 21300,
    message = "msg.CS_Req_Guide_Info"
  },
  SC_RES_GUIDE_INFO = {
    cmd = 21301,
    message = "msg.SC_Res_Guide_Info"
  },
  CS_REQ_READ_GUIDE = {
    cmd = 21303,
    message = "msg.CS_Req_Read_Guide"
  },
  SC_RES_READ_GUIDE = {
    cmd = 21304,
    message = "msg.SC_Res_Read_Guide"
  },
  CS_LIMIT_GROUP_REQ = {
    cmd = 21400,
    message = "msg.CS_Limit_Group_Req"
  },
  SC_LIMIT_GROUP_RES = {
    cmd = 21401,
    message = "msg.SC_Limit_Group_Res"
  },
  SC_LIMIT_GROUP_NTF = {
    cmd = 21402,
    message = "msg.SC_Limit_Group_Ntf"
  },
  CS_PATROL_MONSTER_REQ = {
    cmd = 21500,
    message = "msg.CS_Patrol_Monster_Req"
  },
  SC_PATROL_MONSTER_RES = {
    cmd = 21501,
    message = "msg.SC_Patrol_Monster_Res"
  },
  SC_PATROL_MONSTER_NTF = {
    cmd = 21502,
    message = "msg.SC_Patrol_Monster_Ntf"
  },
  CS_PATROL_MONSTER_POS_REQ = {
    cmd = 21503,
    message = "msg.CS_Patrol_Monster_Pos_Req"
  },
  SC_PATROL_MONSTER_POS_RES = {
    cmd = 21504,
    message = "msg.SC_Patrol_Monster_Pos_Res"
  },
  CS_REQ_HORSE_TRACK_INFO = {
    cmd = 21600,
    message = "msg.CS_Req_Horse_Track_Info"
  },
  SC_RES_HORSE_TRACK_INFO = {
    cmd = 21601,
    message = "msg.SC_Res_Horse_Track_Info"
  },
  CS_REQ_UNLOCK_HORSE_TRACK = {
    cmd = 21602,
    message = "msg.CS_Req_Unlock_Horse_Track"
  },
  SC_RES_UNLOCK_HORSE_TRACK = {
    cmd = 21603,
    message = "msg.SC_Res_Unlock_Horse_Track"
  },
  CS_REQ_JOIN_HORSE_TRACK = {
    cmd = 21604,
    message = "msg.CS_Req_Join_Horse_Track"
  },
  SC_RES_JOIN_HORSE_TRACK = {
    cmd = 21605,
    message = "msg.SC_Res_Join_Horse_Track"
  },
  CS_REQ_HORSE_TRACK_LOADING_INFO = {
    cmd = 21607,
    message = "msg.CS_Req_Horse_Track_Loading_Info"
  },
  SC_RES_HORSE_TRACK_LOADING_INFO = {
    cmd = 21608,
    message = "msg.SC_Res_Horse_Track_Loading_Info"
  },
  CS_REQ_START_HORSE_RACE = {
    cmd = 21609,
    message = "msg.CS_Req_Start_Horse_Race"
  },
  SC_RES_START_HORSE_RACE = {
    cmd = 21610,
    message = "msg.SC_Res_Start_Horse_Race"
  },
  CS_REQ_SUBMIT_HORSE_RACE_RESULT = {
    cmd = 21611,
    message = "msg.CS_Req_Submit_Horse_Race_Result"
  },
  SC_RES_SUBMIT_HORSE_RACE_RESULT = {
    cmd = 21612,
    message = "msg.SC_Res_Submit_Horse_Race_Result"
  },
  CS_REQ_PAUSE_HORSE_RACE = {
    cmd = 21613,
    message = "msg.CS_Req_Pause_Horse_Race"
  },
  SC_RES_PAUSE_HORSE_RACE = {
    cmd = 21614,
    message = "msg.SC_Res_Pause_Horse_Race"
  },
  CS_REQ_UNPAUSE_HORSE_RACE = {
    cmd = 21615,
    message = "msg.CS_Req_Unpause_Horse_Race"
  },
  SC_RES_UNPAUSE_HORSE_RACE = {
    cmd = 21616,
    message = "msg.SC_Res_Unpause_Horse_Race"
  },
  SC_HORSE_TRACK_INFO_NTF = {
    cmd = 21617,
    message = "msg.SC_Horse_Track_Info_Ntf"
  },
  CS_REQ_REPORT_NPC_FINISH = {
    cmd = 21618,
    message = "msg.CS_Req_Report_Npc_Finish"
  },
  SC_RES_REPORT_NPC_FINISH = {
    cmd = 21619,
    message = "msg.SC_Res_Report_Npc_Finish"
  },
  CS_HORSE_RACE_CLAIM_REPLAY_REWARD_REQ = {
    cmd = 21620,
    message = "msg.CS_Horse_Race_Claim_Replay_Reward_Req"
  },
  SC_HORSE_RACE_CLAIM_REPLAY_REWARD_RSP = {
    cmd = 21621,
    message = "msg.SC_Horse_Race_Claim_Replay_Reward_Rsp"
  },
  CS_ACTIVITY_LIST_REQ = {
    cmd = 21700,
    message = "msg.CS_Activity_List_Req"
  },
  SC_ACTIVITY_LIST_RES = {
    cmd = 21701,
    message = "msg.SC_Activity_List_Res"
  },
  SC_ACTIVITY_LIST_NTF = {
    cmd = 21702,
    message = "msg.SC_Activity_List_Ntf"
  },
  CS_ACTIVITY_UNLOCK_REQ = {
    cmd = 21703,
    message = "msg.CS_Activity_Unlock_Req"
  },
  SC_ACTIVITY_UNLOCK_RES = {
    cmd = 21704,
    message = "msg.SC_Activity_Unlock_Res"
  },
  CS_REQ_SETTING = {
    cmd = 21800,
    message = "msg.CS_Req_Setting"
  },
  SC_RES_SETTING = {
    cmd = 21801,
    message = "msg.SC_Res_Setting"
  },
  CS_REQ_SET_SETTING = {
    cmd = 21802,
    message = "msg.CS_Req_Set_Setting"
  },
  SC_RES_SET_SETTING = {
    cmd = 21803,
    message = "msg.SC_Res_Set_Setting"
  },
  CS_COMPOSE_GET_RECIPES = {
    cmd = 21900,
    message = "msg.CS_Compose_Get_Recipes"
  },
  SC_COMPOSE_GET_RECIPES = {
    cmd = 21901,
    message = "msg.SC_Compose_Get_Recipes"
  },
  CS_COMPOSE_EXECUTE = {
    cmd = 21902,
    message = "msg.CS_Compose_Execute"
  },
  SC_COMPOSE_EXECUTE = {
    cmd = 21903,
    message = "msg.SC_Compose_Execute"
  },
  SC_COMPOSE_RECIPE_UNLOCK_NTF = {
    cmd = 21904,
    message = "msg.SC_Compose_Recipe_Unlock_Ntf"
  },
  CS_EQUIPMENT_DATA = {
    cmd = 22000,
    message = "msg.CS_Equipment_Data"
  },
  SC_EQUIPMENT_DATA = {
    cmd = 22001,
    message = "msg.SC_Equipment_Data"
  },
  CS_EQUIPMENT_WEAR = {
    cmd = 22002,
    message = "msg.CS_Equipment_Wear"
  },
  SC_EQUIPMENT_WEAR = {
    cmd = 22003,
    message = "msg.SC_Equipment_Wear"
  },
  CS_EQUIPMENT_UNWEAR = {
    cmd = 22004,
    message = "msg.CS_Equipment_UnWear"
  },
  SC_EQUIPMENT_UNWEAR = {
    cmd = 22005,
    message = "msg.SC_Equipment_UnWear"
  },
  CS_EQUIPMENT_LOCK = {
    cmd = 22006,
    message = "msg.CS_Equipment_Lock"
  },
  SC_EQUIPMENT_LOCK = {
    cmd = 22007,
    message = "msg.SC_Equipment_Lock"
  },
  SC_EQUIPMENT_ADD_NTF = {
    cmd = 22008,
    message = "msg.SC_Equipment_Add_Ntf"
  },
  SC_EQUIPMENT_REMOVE_NTF = {
    cmd = 22009,
    message = "msg.SC_Equipment_Remove_Ntf"
  },
  CS_EQUIPMENT_DECOMPOSE_REQ = {
    cmd = 22010,
    message = "msg.CS_Equipment_Decompose_Req"
  },
  SC_EQUIPMENT_DECOMPOSE_RSP = {
    cmd = 22011,
    message = "msg.SC_Equipment_Decompose_Rsp"
  },
  CS_EQUIPMENT_REFINE_REQ = {
    cmd = 22012,
    message = "msg.CS_Equipment_Refine_Req"
  },
  SC_EQUIPMENT_REFINE_RSP = {
    cmd = 22013,
    message = "msg.SC_Equipment_Refine_Rsp"
  },
  CS_EQUIPMENT_ENCHANT_REQ = {
    cmd = 22014,
    message = "msg.CS_Equipment_Enchant_Req"
  },
  SC_EQUIPMENT_ENCHANT_RSP = {
    cmd = 22015,
    message = "msg.SC_Equipment_Enchant_Rsp"
  },
  CS_EQUIPMENT_ENCHANT_CONFIRM_REQ = {
    cmd = 22016,
    message = "msg.CS_Equipment_Enchant_Confirm_Req"
  },
  SC_EQUIPMENT_ENCHANT_CONFIRM_RSP = {
    cmd = 22017,
    message = "msg.SC_Equipment_Enchant_Confirm_Rsp"
  },
  CS_REQ_ABYSS_INFO = {
    cmd = 22100,
    message = "msg.CS_Req_Abyss_Info"
  },
  SC_RES_ABYSS_INFO = {
    cmd = 22101,
    message = "msg.SC_Res_Abyss_Info"
  },
  CS_REQ_ABYSS_ENTER = {
    cmd = 22102,
    message = "msg.CS_Req_Abyss_Enter"
  },
  SC_RES_ABYSS_ENTER = {
    cmd = 22103,
    message = "msg.SC_Res_Abyss_Enter"
  },
  CS_REQ_ABYSS_FINISH = {
    cmd = 22104,
    message = "msg.CS_Req_Abyss_Finish"
  },
  SC_RES_ABYSS_FINISH = {
    cmd = 22105,
    message = "msg.SC_Res_Abyss_Finish"
  },
  CS_REQ_ABYSS_PROGRESS_UPDATE = {
    cmd = 22107,
    message = "msg.CS_Req_Abyss_Progress_Update"
  },
  SC_RES_ABYSS_PROGRESS_UPDATE = {
    cmd = 22108,
    message = "msg.SC_Res_Abyss_Progress_Update"
  },
  CS_REQ_ABYSS_STAR_AWARD = {
    cmd = 22109,
    message = "msg.CS_Req_Abyss_Star_Award"
  },
  SC_RES_ABYSS_STAR_AWARD = {
    cmd = 22110,
    message = "msg.SC_Res_Abyss_Star_Award"
  },
  CS_REQ_ABYSS_ENTER_ALREADY = {
    cmd = 22111,
    message = "msg.CS_Req_Abyss_Enter_Already"
  },
  SC_RES_ABYSS_ENTER_ALREADY = {
    cmd = 22112,
    message = "msg.SC_Res_Abyss_Enter_Already"
  },
  CS_DECOMPOSE_MOTIVE = {
    cmd = 22200,
    message = "msg.CS_Decompose_Motive"
  },
  SC_DECOMPOSE_MOTIVE = {
    cmd = 22201,
    message = "msg.SC_Decompose_Motive"
  },
  CS_DECOMPOSE_ITEM = {
    cmd = 22202,
    message = "msg.CS_Decompose_Item"
  },
  SC_DECOMPOSE_ITEM = {
    cmd = 22203,
    message = "msg.SC_Decompose_Item"
  },
  CS_REQ_AFFINITY_INFO = {
    cmd = 22300,
    message = "msg.CS_Req_Affinity_Info"
  },
  SC_RES_AFFINITY_INFO = {
    cmd = 22301,
    message = "msg.SC_Res_Affinity_Info"
  },
  SC_AFFINITY_INFO_UPDATE_NTF = {
    cmd = 22302,
    message = "msg.SC_Affinity_Info_Update_Ntf"
  },
  SC_AFFINITY_UPDATE_NTF = {
    cmd = 22303,
    message = "msg.SC_Affinity_Update_Ntf"
  },
  CS_REQ_AFFINITY_ASSISTANT = {
    cmd = 22304,
    message = "msg.CS_Req_Affinity_Assistant"
  },
  SC_RES_AFFINITY_ASSISTANT = {
    cmd = 22305,
    message = "msg.SC_Res_Affinity_Assistant"
  },
  CS_REQ_AFFINITY_GIFT = {
    cmd = 22306,
    message = "msg.CS_Req_Affinity_Gift"
  },
  SC_RES_AFFINITY_GIFT = {
    cmd = 22307,
    message = "msg.SC_Res_Affinity_Gift"
  },
  CS_REQ_AFFINITY_REWARD = {
    cmd = 22308,
    message = "msg.CS_Req_Affinity_Reward"
  },
  SC_RES_AFFINITY_REWARD = {
    cmd = 22309,
    message = "msg.SC_Res_Affinity_Reward"
  },
  CS_REQ_AFFINITY_EVENT = {
    cmd = 22310,
    message = "msg.CS_Req_Affinity_Event"
  },
  SC_RES_AFFINITY_EVENT = {
    cmd = 22311,
    message = "msg.SC_Res_Affinity_Event"
  },
  CS_REQ_AFFINITY_COUPLE_ACTION = {
    cmd = 22312,
    message = "msg.CS_Req_Affinity_Couple_Action"
  },
  SC_RES_AFFINITY_COUPLE_ACTION = {
    cmd = 22313,
    message = "msg.SC_Res_Affinity_Couple_Action"
  },
  CS_REQ_AFFINITY_ACCEPT_DATE_TASK = {
    cmd = 22314,
    message = "msg.CS_Req_Affinity_Accept_Date_Task"
  },
  SC_RES_AFFINITY_ACCEPT_DATE_TASK = {
    cmd = 22315,
    message = "msg.SC_Res_Affinity_Accept_Date_Task"
  },
  CS_REQ_AFFINITY_READ_STAGE = {
    cmd = 22316,
    message = "msg.CS_Req_Affinity_Read_Stage"
  },
  SC_RES_AFFINITY_READ_STAGE = {
    cmd = 22317,
    message = "msg.SC_Res_Affinity_Read_Stage"
  },
  CS_REQ_AFFINITY_READ_INTEL = {
    cmd = 22318,
    message = "msg.CS_Req_Affinity_Read_Intel"
  },
  SC_RES_AFFINITY_READ_INTEL = {
    cmd = 22319,
    message = "msg.SC_Res_Affinity_Read_Intel"
  },
  CS_REQ_AFFINITY_READ_VOICE = {
    cmd = 22320,
    message = "msg.CS_Req_Affinity_Read_Voice"
  },
  SC_RES_AFFINITY_READ_VOICE = {
    cmd = 22321,
    message = "msg.SC_Res_Affinity_Read_Voice"
  },
  CS_REQ_AFFINITY_READ_MEMOIR_PHOTO = {
    cmd = 22322,
    message = "msg.CS_Req_Affinity_Read_Memoir_Photo"
  },
  SC_RES_AFFINITY_READ_MEMOIR_PHOTO = {
    cmd = 22323,
    message = "msg.SC_Res_Affinity_Read_Memoir_Photo"
  },
  CS_REQ_AFFINITY_SET_COVER_PHOTO = {
    cmd = 22324,
    message = "msg.CS_Req_Affinity_Set_Cover_Photo"
  },
  SC_RES_AFFINITY_SET_COVER_PHOTO = {
    cmd = 22325,
    message = "msg.SC_Res_Affinity_Set_Cover_Photo"
  },
  CS_REQ_AFFINITY_READ_MEMOIR_EVENT = {
    cmd = 22326,
    message = "msg.CS_Req_Affinity_Read_Memoir_Event"
  },
  SC_RES_AFFINITY_READ_MEMOIR_EVENT = {
    cmd = 22327,
    message = "msg.SC_Res_Affinity_Read_Memoir_Event"
  },
  CS_REQ_AFFINITY_MEMOIR_EVENT_LIST = {
    cmd = 22328,
    message = "msg.CS_Req_Affinity_Memoir_Event_List"
  },
  SC_RES_AFFINITY_MEMOIR_EVENT_LIST = {
    cmd = 22329,
    message = "msg.SC_Res_Affinity_Memoir_Event_List"
  },
  SC_AFFINITY_MEMOIR_EVENT_ADD_NTF = {
    cmd = 22330,
    message = "msg.SC_Affinity_Memoir_Event_Add_Ntf"
  },
  CS_REQ_AFFINITY_MEMOIR_FAVORITE = {
    cmd = 22331,
    message = "msg.CS_Req_Affinity_Memoir_Favorite"
  },
  SC_RES_AFFINITY_MEMOIR_FAVORITE = {
    cmd = 22332,
    message = "msg.SC_Res_Affinity_Memoir_Favorite"
  },
  CS_REQ_AFFINITY_INVITE_START = {
    cmd = 22333,
    message = "msg.CS_Req_Affinity_Invite_Start"
  },
  SC_RES_AFFINITY_INVITE_START = {
    cmd = 22334,
    message = "msg.SC_Res_Affinity_Invite_Start"
  },
  CS_REQ_AFFINITY_ROLLBACK_TASK = {
    cmd = 22335,
    message = "msg.CS_Req_Affinity_Rollback_Task"
  },
  SC_RES_AFFINITY_ROLLBACK_TASK = {
    cmd = 22336,
    message = "msg.SC_Res_Affinity_Rollback_Task"
  },
  CS_ROOKIE_GUIDE_STEP_START_REQ = {
    cmd = 22400,
    message = "msg.CS_Rookie_Guide_Step_Start_Req"
  },
  SC_ROOKIE_GUIDE_STEP_START_RES = {
    cmd = 22401,
    message = "msg.SC_Rookie_Guide_Step_Start_Res"
  },
  CS_ROOKIE_GUIDE_STEP_COMPLETE_REQ = {
    cmd = 22402,
    message = "msg.CS_Rookie_Guide_Step_Complete_Req"
  },
  SC_ROOKIE_GUIDE_STEP_COMPLETE_RES = {
    cmd = 22403,
    message = "msg.SC_Rookie_Guide_Step_Complete_Res"
  },
  CS_ROOKIE_GUIDE_INFOS_REQ = {
    cmd = 22404,
    message = "msg.CS_Rookie_Guide_Infos_Req"
  },
  SC_ROOKIE_GUIDE_INFOS_RES = {
    cmd = 22405,
    message = "msg.SC_Rookie_Guide_Infos_Res"
  },
  SC_ROOKIE_GUIDE_INFO_CHANGE_NTF = {
    cmd = 22406,
    message = "msg.SC_Rookie_Guide_Info_Change_Ntf"
  },
  SC_ROOKIE_GUIDE_INFOS_CLEAR_NTF = {
    cmd = 22407,
    message = "msg.SC_Rookie_Guide_Infos_Clear_Ntf"
  },
  CS_ROOKIE_GUIDE_EVENT_MODIFY_REQ = {
    cmd = 22408,
    message = "msg.CS_Rookie_Guide_Event_Modify_Req"
  },
  SC_ROOKIE_GUIDE_EVENT_MODIFY_RES = {
    cmd = 22409,
    message = "msg.SC_Rookie_Guide_Event_Modify_Res"
  },
  CS_MINI_ITEM_EXCHANGE_REQ = {
    cmd = 22500,
    message = "msg.CS_Mini_Item_Exchange_Req"
  },
  SC_MINI_ITEM_EXCHANGE_RSP = {
    cmd = 22501,
    message = "msg.SC_Mini_Item_Exchange_Rsp"
  },
  CS_INTERACTSTATE_ALL_DATA_REQ = {
    cmd = 22502,
    message = "msg.CS_InteractState_All_Data_REQ"
  },
  SC_INTERACTSTATE_ALL_DATA_RSP = {
    cmd = 22503,
    message = "msg.SC_InteractState_All_Data_RSP"
  },
  CS_INTERACTSTATE_UPDATE_REQ = {
    cmd = 22504,
    message = "msg.CS_InteractState_Update_REQ"
  },
  SC_INTERACTSTATE_UPDATE_RSP = {
    cmd = 22505,
    message = "msg.SC_InteractState_Update_RSP"
  },
  CS_INTERACTSTATE_DEL_REQ = {
    cmd = 22506,
    message = "msg.CS_InteractState_Del_REQ"
  },
  SC_INTERACTSTATE_DEL_RSP = {
    cmd = 22507,
    message = "msg.SC_InteractState_Del_RSP"
  },
  CS_MINI_DIAMOND_POWER_EXCHANGE_REQ = {
    cmd = 22508,
    message = "msg.CS_Mini_Diamond_Power_Exchange_Req"
  },
  SC_MINI_DIAMOND_POWER_EXCHANGE_RSP = {
    cmd = 22509,
    message = "msg.SC_Mini_Diamond_Power_Exchange_Rsp"
  },
  CS_MINI_MULTI_ITEM_EXCHANGE_REQ = {
    cmd = 22510,
    message = "msg.CS_Mini_Multi_Item_Exchange_Req"
  },
  SC_MINI_MULTI_ITEM_EXCHANGE_RSP = {
    cmd = 22511,
    message = "msg.SC_Mini_Multi_Item_Exchange_Rsp"
  },
  CS_MONTHLY_CARD_REWARD_STATUS_REQ = {
    cmd = 22512,
    message = "msg.CS_Monthly_Card_Reward_Status_REQ"
  },
  SC_MONTHLY_CARD_REWARD_STATUS_RSP = {
    cmd = 22513,
    message = "msg.SC_Monthly_Card_Reward_Status_RSP"
  },
  CS_MONTHLY_CARD_REWARD_CLAIM_REQ = {
    cmd = 22514,
    message = "msg.CS_Monthly_Card_Reward_Claim_Req"
  },
  SC_MONTHLY_CARD_REWARD_CLAIM_RSP = {
    cmd = 22515,
    message = "msg.SC_Monthly_Card_Reward_Claim_Rsp"
  },
  CS_TEXT_MASK_ADD_REQ = {
    cmd = 22516,
    message = "msg.CS_Text_Mask_Add_Req"
  },
  SC_TEXT_MASK_ADD_RSP = {
    cmd = 22517,
    message = "msg.SC_Text_Mask_Add_Rsp"
  },
  CS_TEXT_MASK_QUERY_REQ = {
    cmd = 22518,
    message = "msg.CS_Text_Mask_Query_Req"
  },
  SC_TEXT_MASK_QUERY_RSP = {
    cmd = 22519,
    message = "msg.SC_Text_Mask_Query_Rsp"
  },
  CS_NEWSPAPER_ALL_REQ = {
    cmd = 22520,
    message = "msg.CS_Newspaper_All_Req"
  },
  SC_NEWSPAPER_ALL_RSP = {
    cmd = 22521,
    message = "msg.SC_Newspaper_All_Rsp"
  },
  SC_NEWSPAPER_MESSAGE_ADD_NTF = {
    cmd = 22522,
    message = "msg.SC_Newspaper_Message_Add_Ntf"
  },
  CS_NEWSPAPER_PUBLISH_REQ = {
    cmd = 22523,
    message = "msg.CS_Newspaper_Publish_Req"
  },
  SC_NEWSPAPER_PUBLISH_RSP = {
    cmd = 22524,
    message = "msg.SC_Newspaper_Publish_Rsp"
  },
  CS_FOLLOW_REWARD_REQ = {
    cmd = 22525,
    message = "msg.CS_Follow_Reward_Req"
  },
  SC_FOLLOW_REWARD_RSP = {
    cmd = 22526,
    message = "msg.SC_Follow_Reward_Rsp"
  },
  CS_FOLLOW_REWARD_CLAIM_REQ = {
    cmd = 22527,
    message = "msg.CS_Follow_Reward_Claim_Req"
  },
  SC_FOLLOW_REWARD_CLAIM_RSP = {
    cmd = 22528,
    message = "msg.SC_Follow_Reward_Claim_Rsp"
  },
  CS_FOLLOW_REPORT_REQ = {
    cmd = 22529,
    message = "msg.CS_Follow_Report_Req"
  },
  SC_FOLLOW_REPORT_RSP = {
    cmd = 22530,
    message = "msg.SC_Follow_Report_Rsp"
  },
  CS_GET_REWARD = {
    cmd = 22600,
    message = "msg.CS_Get_Reward"
  },
  SC_GET_REWARD = {
    cmd = 22601,
    message = "msg.SC_Get_Reward"
  },
  CS_WANTED_TALENT_REQ = {
    cmd = 22700,
    message = "msg.CS_Wanted_Talent_Req"
  },
  SC_WANTED_TALENT_RSP = {
    cmd = 22701,
    message = "msg.SC_Wanted_Talent_Rsp"
  },
  CS_WANTED_TALENT_ACTIVE_REQ = {
    cmd = 22702,
    message = "msg.CS_Wanted_Talent_Active_Req"
  },
  SC_WANTED_TALENT_ACTIVE_RSP = {
    cmd = 22703,
    message = "msg.SC_Wanted_Talent_Active_Rsp"
  },
  SC_WANTED_TALENT_POINT_NTF = {
    cmd = 22704,
    message = "msg.SC_Wanted_Talent_Point_Ntf"
  },
  CS_WANTED_TALENT_RESET_REQ = {
    cmd = 22705,
    message = "msg.CS_Wanted_Talent_Reset_Req"
  },
  SC_WANTED_TALENT_RESET_RSP = {
    cmd = 22706,
    message = "msg.SC_Wanted_Talent_Reset_Rsp"
  },
  CS_CONSTELLATION_QUERY_REQ = {
    cmd = 22800,
    message = "msg.CS_Constellation_Query_Req"
  },
  SC_CONSTELLATION_QUERY_RSP = {
    cmd = 22801,
    message = "msg.SC_Constellation_Query_Rsp"
  },
  CS_CONSTELLATION_ACTIVE_REQ = {
    cmd = 22802,
    message = "msg.CS_Constellation_Active_Req"
  },
  SC_CONSTELLATION_ACTIVE_RSP = {
    cmd = 22803,
    message = "msg.SC_Constellation_Active_Rsp"
  },
  CS_WANTED_GEMS_REQ = {
    cmd = 22900,
    message = "msg.CS_Wanted_Gems_Req"
  },
  SC_WANTED_GEMS_RSP = {
    cmd = 22901,
    message = "msg.SC_Wanted_Gems_Rsp"
  },
  SC_WANTED_GEMS_NTF = {
    cmd = 22902,
    message = "msg.SC_Wanted_Gems_Ntf"
  },
  SC_WANTED_OBTAIN_GEMS_NTF = {
    cmd = 22903,
    message = "msg.SC_Wanted_Obtain_Gems_Ntf"
  },
  SC_WANTED_GEM_EVOLVE_NTF = {
    cmd = 22904,
    message = "msg.SC_Wanted_Gem_Evolve_Ntf"
  },
  CS_WANTED_GEM_EVOLVE_REQ = {
    cmd = 22905,
    message = "msg.CS_Wanted_Gem_Evolve_Req"
  },
  SC_WANTED_GEM_EVOLVE_RSP = {
    cmd = 22906,
    message = "msg.SC_Wanted_Gem_Evolve_Rsp"
  },
  SC_WANTED_GEM_MERGE_NTF = {
    cmd = 22907,
    message = "msg.SC_Wanted_Gem_Merge_Ntf"
  },
  CS_WANTED_GEM_MERGE_REQ = {
    cmd = 22908,
    message = "msg.CS_Wanted_Gem_Merge_Req"
  },
  SC_WANTED_GEM_MERGE_RSP = {
    cmd = 22909,
    message = "msg.SC_Wanted_Gem_Merge_Rsp"
  },
  CS_WANTED_GEM_AUTO_EQUIP_REQ = {
    cmd = 22910,
    message = "msg.CS_Wanted_Gem_Auto_Equip_Req"
  },
  SC_WANTED_GEM_AUTO_EQUIP_RSP = {
    cmd = 22911,
    message = "msg.SC_Wanted_Gem_Auto_Equip_Rsp"
  },
  SC_WANTED_GEM_CHAIN_UPDATE_NTF = {
    cmd = 22912,
    message = "msg.SC_Wanted_Gem_Chain_Update_Ntf"
  },
  CS_WANTED_GEM_CHAIN_REQ = {
    cmd = 22913,
    message = "msg.CS_Wanted_Gem_Chain_Req"
  },
  SC_WANTED_GEM_CHAIN_RSP = {
    cmd = 22914,
    message = "msg.SC_Wanted_Gem_Chain_Rsp"
  },
  CS_LETTER_ALL_REQ = {
    cmd = 23000,
    message = "msg.CS_Letter_All_Req"
  },
  SC_LETTER_ALL_RSP = {
    cmd = 23001,
    message = "msg.SC_Letter_All_Rsp"
  },
  SC_LETTER_RECV_NTF = {
    cmd = 23002,
    message = "msg.SC_Letter_Recv_Ntf"
  },
  CS_LETTER_READ_REQ = {
    cmd = 23003,
    message = "msg.CS_Letter_Read_Req"
  },
  SC_LETTER_READ_RSP = {
    cmd = 23004,
    message = "msg.SC_Letter_Read_Rsp"
  },
  CS_LETTER_REPLY_REQ = {
    cmd = 23005,
    message = "msg.CS_Letter_Reply_Req"
  },
  SC_LETTER_REPLY_RSP = {
    cmd = 23006,
    message = "msg.SC_Letter_Reply_Rsp"
  },
  CS_LETTER_GET_REWARD_REQ = {
    cmd = 23007,
    message = "msg.CS_Letter_Get_Reward_Req"
  },
  SC_LETTER_GET_REWARD_RSP = {
    cmd = 23008,
    message = "msg.SC_Letter_Get_Reward_Rsp"
  },
  CS_LETTER_MARK_PAGE_OPENED_REQ = {
    cmd = 23009,
    message = "msg.CS_Letter_Mark_Page_Opened_Req"
  },
  SC_LETTER_MARK_PAGE_OPENED_RSP = {
    cmd = 23010,
    message = "msg.SC_Letter_Mark_Page_Opened_Rsp"
  },
  CS_HUNT_BOARD_QUERY_REQ = {
    cmd = 23100,
    message = "msg.CS_Hunt_Board_Query_Req"
  },
  SC_HUNT_BOARD_QUERY_RSP = {
    cmd = 23101,
    message = "msg.SC_Hunt_Board_Query_Rsp"
  },
  CS_HUNT_BOOK_QUERY_REQ = {
    cmd = 23102,
    message = "msg.CS_Hunt_Book_Query_Req"
  },
  SC_HUNT_BOOK_QUERY_RSP = {
    cmd = 23103,
    message = "msg.SC_Hunt_Book_Query_Rsp"
  },
  CS_HUNT_ACCEPT_REQ = {
    cmd = 23104,
    message = "msg.CS_Hunt_Accept_Req"
  },
  SC_HUNT_ACCEPT_RSP = {
    cmd = 23105,
    message = "msg.SC_Hunt_Accept_Rsp"
  },
  SC_HUNT_ACCEPT_NTF = {
    cmd = 23106,
    message = "msg.SC_Hunt_Accept_Ntf"
  },
  CS_HUNT_ACTIVATE_REQ = {
    cmd = 23107,
    message = "msg.CS_Hunt_Activate_Req"
  },
  SC_HUNT_ACTIVATE_RSP = {
    cmd = 23108,
    message = "msg.SC_Hunt_Activate_Rsp"
  },
  CS_HUNT_GIVEUP_REQ = {
    cmd = 23109,
    message = "msg.CS_Hunt_GiveUp_Req"
  },
  SC_HUNT_GIVEUP_RSP = {
    cmd = 23110,
    message = "msg.SC_Hunt_GiveUp_Rsp"
  },
  CS_HUNT_BOARD_COLUMN_SPEEDUP_REQ = {
    cmd = 23111,
    message = "msg.CS_Hunt_Board_Column_SpeedUp_Req"
  },
  SC_HUNT_BOARD_COLUMN_SPEEDUP_RSP = {
    cmd = 23112,
    message = "msg.SC_Hunt_Board_Column_SpeedUp_Rsp"
  },
  CS_HUNT_UNLOCK_STAGE_REQ = {
    cmd = 23113,
    message = "msg.CS_Hunt_Unlock_Stage_Req"
  },
  SC_HUNT_UNLOCK_STAGE_RSP = {
    cmd = 23114,
    message = "msg.SC_Hunt_Unlock_Stage_Rsp"
  },
  SC_HUNT_BOARD_COLUMN_UPDATE_NTF = {
    cmd = 23115,
    message = "msg.SC_Hunt_Board_Column_Update_Ntf"
  },
  SC_HUNT_ENTRY_UPDATE_NTF = {
    cmd = 23116,
    message = "msg.SC_Hunt_Entry_Update_Ntf"
  },
  SC_HUNT_NODE_UPDATE_NTF = {
    cmd = 23117,
    message = "msg.SC_Hunt_Node_Update_Ntf"
  },
  CS_TASK_ACTIVITY_DATA_REQ = {
    cmd = 23200,
    message = "msg.CS_Task_Activity_Data_Req"
  },
  SC_TASK_ACTIVITY_DATA_RSP = {
    cmd = 23201,
    message = "msg.SC_Task_Activity_Data_Rsp"
  },
  CS_TASK_ACTIVITY_REWARD_REQ = {
    cmd = 23202,
    message = "msg.CS_Task_Activity_Reward_Req"
  },
  SC_TASK_ACTIVITY_REWARD_RSP = {
    cmd = 23203,
    message = "msg.SC_Task_Activity_Reward_Rsp"
  },
  CS_TASK_ACTIVITY_CLAIM_ALL_REQ = {
    cmd = 23204,
    message = "msg.CS_Task_Activity_Claim_All_Req"
  },
  SC_TASK_ACTIVITY_CLAIM_ALL_RSP = {
    cmd = 23205,
    message = "msg.SC_Task_Activity_Claim_All_Rsp"
  },
  SC_TASK_ACTIVITY_RESET_NTF = {
    cmd = 23206,
    message = "msg.SC_Task_Activity_Reset_Ntf"
  },
  CS_TMP_CHARACTER_LIST_REQ = {
    cmd = 23300,
    message = "msg.CS_TmpCharacter_List_Req"
  },
  SC_TMP_CHARACTER_LIST_RSP = {
    cmd = 23301,
    message = "msg.SC_TmpCharacter_List_Rsp"
  },
  SC_TMP_CHARACTER_ADD_NTF = {
    cmd = 23302,
    message = "msg.SC_TmpCharacter_Add_Ntf"
  },
  SC_TMP_CHARACTER_DEL_NTF = {
    cmd = 23303,
    message = "msg.SC_TmpCharacter_Del_Ntf"
  },
  SC_TMP_CHARACTER_ATTR_CHANGED_NTF = {
    cmd = 23304,
    message = "msg.SC_TmpCharacter_Attr_Changed_Ntf"
  },
  CS_INTEL_RISK_VALUE_REQ = {
    cmd = 23400,
    message = "msg.CS_Intel_Risk_Value_Req"
  },
  SC_INTEL_RISK_VALUE_RSP = {
    cmd = 23401,
    message = "msg.SC_Intel_Risk_Value_Rsp"
  },
  SC_INTEL_RISK_VALUE_NTF = {
    cmd = 23402,
    message = "msg.SC_Intel_Risk_Value_Ntf"
  },
  CS_FAVORITE_GAMEPLAY_FULL_REQ = {
    cmd = 23403,
    message = "msg.CS_Favorite_Gameplay_Full_Req"
  },
  SC_FAVORITE_GAMEPLAY_FULL_RSP = {
    cmd = 23404,
    message = "msg.SC_Favorite_Gameplay_Full_Rsp"
  },
  CS_FAVORITE_GAMEPLAY_CHANGE_REQ = {
    cmd = 23405,
    message = "msg.CS_Favorite_Gameplay_Change_Req"
  },
  SC_FAVORITE_GAMEPLAY_CHANGE_RSP = {
    cmd = 23406,
    message = "msg.SC_Favorite_Gameplay_Change_Rsp"
  },
  CS_INTEL_CENTER_INFO_REQ = {
    cmd = 23407,
    message = "msg.CS_Intel_Center_Info_Req"
  },
  SC_INTEL_CENTER_INFO_RSP = {
    cmd = 23408,
    message = "msg.SC_Intel_Center_Info_Rsp"
  },
  SC_INTEL_UPGRADE_NTF = {
    cmd = 23409,
    message = "msg.SC_Intel_Coin_Earned_Ntf"
  },
  CS_CLAIM_INTEL_INCOME_REQ = {
    cmd = 23410,
    message = "msg.CS_Claim_Intel_Income_Req"
  },
  SC_CLAIM_INTEL_INCOME_RSP = {
    cmd = 23411,
    message = "msg.SC_Claim_Intel_Income_Rsp"
  },
  CS_INTEL_UPGRADE_REQ = {
    cmd = 23412,
    message = "msg.CS_Intel_Upgrade_Req"
  },
  SC_INTEL_UPGRADE_RSP = {
    cmd = 23413,
    message = "msg.SC_Intel_Upgrade_Rsp"
  },
  SC_INTEL_TIMED_ITEM_OUTPUT_NTF = {
    cmd = 23414,
    message = "msg.SC_Intel_Timed_Item_Output_Ntf"
  },
  CS_REQ_COFFEE_STAGE_INFO = {
    cmd = 23500,
    message = "msg.CS_Req_Coffee_Stage_Info"
  },
  SC_RES_COFFEE_STAGE_INFO = {
    cmd = 23501,
    message = "msg.SC_Res_Coffee_Stage_Info"
  },
  CS_REQ_COFFEE_START_STAGE = {
    cmd = 23502,
    message = "msg.CS_Req_Coffee_Start_Stage"
  },
  SC_RES_COFFEE_START_STAGE = {
    cmd = 23503,
    message = "msg.SC_Res_Coffee_Start_Stage"
  },
  CS_REQ_COFFEE_FINISH_STAGE = {
    cmd = 23504,
    message = "msg.CS_Req_Coffee_Finish_Stage"
  },
  SC_RES_COFFEE_FINISH_STAGE = {
    cmd = 23505,
    message = "msg.SC_Res_Coffee_Finish_Stage"
  },
  CS_REQ_COFFEE_CLAIM_REWARD = {
    cmd = 23506,
    message = "msg.CS_Req_Coffee_Claim_Reward"
  },
  SC_RES_COFFEE_CLAIM_REWARD = {
    cmd = 23507,
    message = "msg.SC_Res_Coffee_Claim_Reward"
  },
  CS_REQ_COFFEE_GET_ACTIVE_STAGE = {
    cmd = 23508,
    message = "msg.CS_Req_Coffee_Get_Active_Stage"
  },
  SC_RES_COFFEE_GET_ACTIVE_STAGE = {
    cmd = 23509,
    message = "msg.SC_Res_Coffee_Get_Active_Stage"
  },
  CS_BALATRO_START_REQ = {
    cmd = 23600,
    message = "msg.CS_Balatro_Start_Req"
  },
  SC_BALATRO_START_RSP = {
    cmd = 23601,
    message = "msg.SC_Balatro_Start_Rsp"
  },
  CS_BALATRO_BLIND_START_REQ = {
    cmd = 23602,
    message = "msg.CS_Balatro_BlindStart_Req"
  },
  SC_BALATRO_BLIND_START_RSP = {
    cmd = 23603,
    message = "msg.SC_Balatro_BlindStart_Rsp"
  },
  CS_BALATRO_BLIND_END_REQ = {
    cmd = 23604,
    message = "msg.CS_Balatro_BlindEnd_Req"
  },
  SC_BALATRO_BLIND_END_RSP = {
    cmd = 23605,
    message = "msg.SC_Balatro_BlindEnd_Rsp"
  },
  CS_BALATRO_SHOP_BUY_REQ = {
    cmd = 23606,
    message = "msg.CS_Balatro_ShopBuy_Req"
  },
  SC_BALATRO_SHOP_BUY_RSP = {
    cmd = 23607,
    message = "msg.SC_Balatro_ShopBuy_Rsp"
  },
  CS_BALATRO_SHOP_REFRESH_REQ = {
    cmd = 23608,
    message = "msg.CS_Balatro_ShopRefresh_Req"
  },
  SC_BALATRO_SHOP_REFRESH_RSP = {
    cmd = 23609,
    message = "msg.SC_Balatro_ShopRefresh_Rsp"
  },
  CS_BALATRO_USE_ITEM_REQ = {
    cmd = 23610,
    message = "msg.CS_Balatro_UseItem_Req"
  },
  SC_BALATRO_USE_ITEM_RSP = {
    cmd = 23611,
    message = "msg.SC_Balatro_UseItem_Rsp"
  },
  CS_BALATRO_QUIT_REQ = {
    cmd = 23612,
    message = "msg.CS_Balatro_Quit_Req"
  },
  SC_BALATRO_QUIT_RSP = {
    cmd = 23613,
    message = "msg.SC_Balatro_Quit_Rsp"
  },
  CS_BALATRO_END_REQ = {
    cmd = 23614,
    message = "msg.CS_Balatro_End_Req"
  },
  SC_BALATRO_END_RSP = {
    cmd = 23615,
    message = "msg.SC_Balatro_End_Rsp"
  },
  CS_BALATRO_SELL_ITEM_REQ = {
    cmd = 23616,
    message = "msg.CS_Balatro_SellItem_Req"
  },
  SC_BALATRO_SELL_ITEM_RSP = {
    cmd = 23617,
    message = "msg.SC_Balatro_SellItem_Rsp"
  },
  CS_BALATRO_SYNC_SNAPSHOT_REQ = {
    cmd = 23618,
    message = "msg.CS_Balatro_SyncSnapshot_Req"
  },
  SC_BALATRO_SYNC_SNAPSHOT_RSP = {
    cmd = 23619,
    message = "msg.SC_Balatro_SyncSnapshot_Rsp"
  },
  CS_BALATRO_QUERY_REQ = {
    cmd = 23620,
    message = "msg.CS_Balatro_Query_Req"
  },
  SC_BALATRO_QUERY_RSP = {
    cmd = 23621,
    message = "msg.SC_Balatro_Query_Rsp"
  },
  CS_BALATRO_HELL_CONTINUE_REQ = {
    cmd = 23622,
    message = "msg.CS_Balatro_HellContinue_Req"
  },
  SC_BALATRO_HELL_CONTINUE_RSP = {
    cmd = 23623,
    message = "msg.SC_Balatro_HellContinue_Rsp"
  },
  CS_BALATRO_SHOP_SYNC_INVENTORY_REQ = {
    cmd = 23624,
    message = "msg.CS_Balatro_ShopSyncInventory_Req"
  },
  SC_BALATRO_SHOP_SYNC_INVENTORY_RSP = {
    cmd = 23625,
    message = "msg.SC_Balatro_ShopSyncInventory_Rsp"
  },
  CS_REQ_WJ_COMPLETION_QUERY = {
    cmd = 23700,
    message = "msg.CS_Wj_Completion_Query_Req"
  },
  SC_RES_WJ_COMPLETION_QUERY = {
    cmd = 23701,
    message = "msg.SC_Wj_Completion_Query_Rsp"
  },
  SC_WJ_COMPLETION_NTF = {
    cmd = 23702,
    message = "msg.SC_Wj_Completion_Ntf"
  },
  CS_BATTLE_LOG_REPORT = {
    cmd = 23800,
    message = "msg.CS_Battle_Log_Report"
  },
  SC_BATTLE_LOG_REPORT = {
    cmd = 23801,
    message = "msg.SC_Battle_Log_Report"
  },
  CS_BATTLE_VERIFY_SWITCH_QUERY_REQ = {
    cmd = 23802,
    message = "msg.CS_Battle_Verify_Switch_Query_Req"
  },
  SC_BATTLE_VERIFY_SWITCH_QUERY_RSP = {
    cmd = 23803,
    message = "msg.SC_Battle_Verify_Switch_Query_Rsp"
  },
  SC_BATTLE_VERIFY_SWITCH_NTF = {
    cmd = 23804,
    message = "msg.SC_Battle_Verify_Switch_Ntf"
  },
  CS_PROFILE_FULL_DATA_REQ = {
    cmd = 23900,
    message = "msg.CS_Profile_Full_Data_Req"
  },
  SC_PROFILE_FULL_DATA_RSP = {
    cmd = 23901,
    message = "msg.SC_Profile_Full_Data_Rsp"
  },
  CS_PROFILE_QUERY_REQ = {
    cmd = 23902,
    message = "msg.CS_Profile_Query_Req"
  },
  SC_PROFILE_QUERY_RSP = {
    cmd = 23903,
    message = "msg.SC_Profile_Query_Rsp"
  },
  CS_PROFILE_CHANGE_HEAD_ICON_REQ = {
    cmd = 23904,
    message = "msg.CS_Profile_Change_Head_Icon_Req"
  },
  SC_PROFILE_CHANGE_HEAD_ICON_RSP = {
    cmd = 23905,
    message = "msg.SC_Profile_Change_Head_Icon_Rsp"
  },
  CS_PROFILE_CHANGE_HEAD_FRAME_REQ = {
    cmd = 23906,
    message = "msg.CS_Profile_Change_Head_Frame_Req"
  },
  SC_PROFILE_CHANGE_HEAD_FRAME_RSP = {
    cmd = 23907,
    message = "msg.SC_Profile_Change_Head_Frame_Rsp"
  },
  CS_PROFILE_CHANGE_TITLE_REQ = {
    cmd = 23908,
    message = "msg.CS_Profile_Change_Title_Req"
  },
  SC_PROFILE_CHANGE_TITLE_RSP = {
    cmd = 23909,
    message = "msg.SC_Profile_Change_Title_Rsp"
  },
  CS_PROFILE_CHANGE_DECORATION_REQ = {
    cmd = 23910,
    message = "msg.CS_Profile_Change_Decoration_Req"
  },
  SC_PROFILE_CHANGE_DECORATION_RSP = {
    cmd = 23911,
    message = "msg.SC_Profile_Change_Decoration_Rsp"
  },
  CS_PROFILE_INTRODUCTION_REQ = {
    cmd = 23912,
    message = "msg.CS_Profile_Introduction_Req"
  },
  SC_PROFILE_INTRODUCTION_RSP = {
    cmd = 23913,
    message = "msg.SC_Profile_Introduction_Rsp"
  },
  CS_PROFILE_CHANGE_DISPLAY_CHARACTERS_REQ = {
    cmd = 23914,
    message = "msg.CS_Profile_Change_Display_Characters_Req"
  },
  SC_PROFILE_CHANGE_DISPLAY_CHARACTERS_RSP = {
    cmd = 23915,
    message = "msg.SC_Profile_Change_Display_Characters_Rsp"
  },
  SC_PROFILE_HEAD_ICON_UNLOCK_NTF = {
    cmd = 23916,
    message = "msg.SC_Profile_Head_Icon_Unlock_Ntf"
  },
  SC_PROFILE_HEAD_FRAME_UNLOCK_NTF = {
    cmd = 23917,
    message = "msg.SC_Profile_Head_Frame_Unlock_Ntf"
  },
  SC_PROFILE_TITLE_UNLOCK_NTF = {
    cmd = 23918,
    message = "msg.SC_Profile_Title_Unlock_Ntf"
  },
  SC_PROFILE_DECORATION_UNLOCK_NTF = {
    cmd = 23919,
    message = "msg.SC_Profile_Decoration_Unlock_Ntf"
  },
  CS_PROFILE_QUERY_DISPLAY_CHARACTERS_REQ = {
    cmd = 23920,
    message = "msg.CS_Profile_Query_Display_Characters_Req"
  },
  SC_PROFILE_QUERY_DISPLAY_CHARACTERS_RSP = {
    cmd = 23921,
    message = "msg.SC_Profile_Query_Display_Characters_Rsp"
  },
  CS_PLAYER_LEVEL_REWARD_DATA_REQ = {
    cmd = 23930,
    message = "msg.CS_Player_Level_Reward_Data_Req"
  },
  SC_PLAYER_LEVEL_REWARD_DATA_RSP = {
    cmd = 23931,
    message = "msg.SC_Player_Level_Reward_Data_Rsp"
  },
  CS_PLAYER_LEVEL_REWARD_CLAIM_REQ = {
    cmd = 23932,
    message = "msg.CS_Player_Level_Reward_Claim_Req"
  },
  SC_PLAYER_LEVEL_REWARD_CLAIM_RSP = {
    cmd = 23933,
    message = "msg.SC_Player_Level_Reward_Claim_Rsp"
  },
  CS_CHALLENGE_STAGE_DATA_REQ = {
    cmd = 23950,
    message = "msg.CS_ChallengeStage_Data_Req"
  },
  SC_CHALLENGE_STAGE_DATA_RSP = {
    cmd = 23951,
    message = "msg.SC_ChallengeStage_Data_Rsp"
  },
  CS_CHALLENGE_STAGE_START_LEVEL_REQ = {
    cmd = 23952,
    message = "msg.CS_ChallengeStage_Start_Level_Req"
  },
  SC_CHALLENGE_STAGE_START_LEVEL_RSP = {
    cmd = 23953,
    message = "msg.SC_ChallengeStage_Start_Level_Rsp"
  },
  CS_CHALLENGE_STAGE_FINISH_LEVEL_REQ = {
    cmd = 23954,
    message = "msg.CS_ChallengeStage_Finish_Level_Req"
  },
  SC_CHALLENGE_STAGE_FINISH_LEVEL_RSP = {
    cmd = 23955,
    message = "msg.SC_ChallengeStage_Finish_Level_Rsp"
  },
  CS_CHALLENGE_STAGE_REWARD_REQ = {
    cmd = 23956,
    message = "msg.CS_ChallengeStage_Reward_Req"
  },
  SC_CHALLENGE_STAGE_REWARD_RSP = {
    cmd = 23957,
    message = "msg.SC_ChallengeStage_Reward_Rsp"
  },
  CS_LOCK_PICKING_DATA_REQ = {
    cmd = 23960,
    message = "msg.CS_LockPicking_Data_Req"
  },
  SC_LOCK_PICKING_DATA_RSP = {
    cmd = 23961,
    message = "msg.SC_LockPicking_Data_Rsp"
  },
  CS_LOCK_PICKING_ACTION_REQ = {
    cmd = 23962,
    message = "msg.CS_LockPicking_Action_Req"
  },
  SC_LOCK_PICKING_ACTION_RSP = {
    cmd = 23963,
    message = "msg.SC_LockPicking_Action_Rsp"
  },
  SC_LOCK_PICKING_UPDATE_NTF = {
    cmd = 23964,
    message = "msg.SC_LockPicking_Update_Ntf"
  },
  CS_WORLD_SKILL_TREE_DATA_REQ = {
    cmd = 23970,
    message = "msg.CS_WorldSkillTree_Data_Req"
  },
  SC_WORLD_SKILL_TREE_DATA_RSP = {
    cmd = 23971,
    message = "msg.SC_WorldSkillTree_Data_Rsp"
  },
  CS_WORLD_SKILL_TREE_UPGRADE_NODE_REQ = {
    cmd = 23972,
    message = "msg.CS_WorldSkillTree_Upgrade_Node_Req"
  },
  SC_WORLD_SKILL_TREE_UPGRADE_NODE_RSP = {
    cmd = 23973,
    message = "msg.SC_WorldSkillTree_Upgrade_Node_Rsp"
  },
  CS_CHAT_GET_CONV_LIST = {
    cmd = 23980,
    message = "msg.CS_Chat_Get_Conv_List"
  },
  SC_CHAT_GET_CONV_LIST = {
    cmd = 23981,
    message = "msg.SC_Chat_Get_Conv_List"
  },
  CS_CHAT_CREATE_CONV = {
    cmd = 23982,
    message = "msg.CS_Chat_Create_Conv"
  },
  SC_CHAT_CREATE_CONV = {
    cmd = 23983,
    message = "msg.SC_Chat_Create_Conv"
  },
  CS_CHAT_DEL_CONV = {
    cmd = 23984,
    message = "msg.CS_Chat_Del_Conv"
  },
  SC_CHAT_DEL_CONV = {
    cmd = 23985,
    message = "msg.SC_Chat_Del_Conv"
  },
  SC_CHAT_DEL_CONV_NTF = {
    cmd = 23986,
    message = "msg.SC_Chat_Del_Conv_Ntf"
  },
  CS_CHAT_GET_MSG_LIST = {
    cmd = 23987,
    message = "msg.CS_Chat_Get_Msg_List"
  },
  SC_CHAT_GET_MSG_LIST = {
    cmd = 23988,
    message = "msg.SC_Chat_Get_Msg_List"
  },
  CS_CHAT_SEND_MSG = {
    cmd = 23989,
    message = "msg.CS_Chat_Send_Msg"
  },
  SC_CHAT_SEND_MSG = {
    cmd = 23990,
    message = "msg.SC_Chat_Send_Msg"
  },
  SC_CHAT_MSG_NTF = {
    cmd = 23991,
    message = "msg.SC_Chat_Msg_Ntf"
  },
  CS_CHAT_CLEAR_UNREAD = {
    cmd = 23992,
    message = "msg.CS_Chat_Clear_Unread"
  },
  SC_CHAT_CLEAR_UNREAD = {
    cmd = 23993,
    message = "msg.SC_Chat_Clear_Unread"
  },
  CS_FRIEND_LIST_REQ = {
    cmd = 24000,
    message = "msg.CS_Friend_List_Req"
  },
  SC_FRIEND_LIST_RSP = {
    cmd = 24001,
    message = "msg.SC_Friend_List_Rsp"
  },
  CS_FRIEND_RECEIVED_APPLY_LIST_REQ = {
    cmd = 24002,
    message = "msg.CS_Friend_Received_ApplyList_Req"
  },
  SC_FRIEND_RECEIVED_APPLY_LIST_RSP = {
    cmd = 24003,
    message = "msg.SC_Friend_Received_ApplyList_Rsp"
  },
  CS_FRIEND_SENT_APPLY_LIST_REQ = {
    cmd = 24004,
    message = "msg.CS_Friend_Sent_ApplyList_Req"
  },
  SC_FRIEND_SENT_APPLY_LIST_RSP = {
    cmd = 24005,
    message = "msg.SC_Friend_Sent_ApplyList_Rsp"
  },
  CS_FRIEND_BLACKLIST_REQ = {
    cmd = 24006,
    message = "msg.CS_Friend_Blacklist_Req"
  },
  SC_FRIEND_BLACKLIST_RSP = {
    cmd = 24007,
    message = "msg.SC_Friend_Blacklist_Rsp"
  },
  CS_FRIEND_SEARCH_REQ = {
    cmd = 24008,
    message = "msg.CS_Friend_Search_Req"
  },
  SC_FRIEND_SEARCH_RSP = {
    cmd = 24009,
    message = "msg.SC_Friend_Search_Rsp"
  },
  CS_FRIEND_RECOMMEND_LIST_REQ = {
    cmd = 24010,
    message = "msg.CS_Friend_Recommend_List_Req"
  },
  SC_FRIEND_RECOMMEND_LIST_RSP = {
    cmd = 24011,
    message = "msg.SC_Friend_Recommend_List_Rsp"
  },
  CS_FRIEND_APPLY_REQ = {
    cmd = 24012,
    message = "msg.CS_Friend_Apply_Req"
  },
  SC_FRIEND_APPLY_RSP = {
    cmd = 24013,
    message = "msg.SC_Friend_Apply_Rsp"
  },
  CS_FRIEND_HANDLE_APPLY_REQ = {
    cmd = 24014,
    message = "msg.CS_Friend_Handle_Apply_Req"
  },
  SC_FRIEND_HANDLE_APPLY_RSP = {
    cmd = 24015,
    message = "msg.SC_Friend_Handle_Apply_Rsp"
  },
  CS_FRIEND_REMOVE_REQ = {
    cmd = 24016,
    message = "msg.CS_Friend_Remove_Req"
  },
  SC_FRIEND_REMOVE_RSP = {
    cmd = 24017,
    message = "msg.SC_Friend_Remove_Rsp"
  },
  CS_FRIEND_UPDATE_REMARK_NAME_REQ = {
    cmd = 24018,
    message = "msg.CS_Friend_Update_Remark_Name_Req"
  },
  SC_FRIEND_UPDATE_REMARK_NAME_RSP = {
    cmd = 24019,
    message = "msg.SC_Friend_Update_Remark_Name_Rsp"
  },
  CS_FRIEND_ADD_TO_BLACKLIST_REQ = {
    cmd = 24020,
    message = "msg.CS_Friend_Add_To_Blacklist_Req"
  },
  SC_FRIEND_ADD_TO_BLACKLIST_RSP = {
    cmd = 24021,
    message = "msg.SC_Friend_Add_To_Blacklist_Rsp"
  },
  CS_FRIEND_REMOVE_FROM_BLACKLIST_REQ = {
    cmd = 24022,
    message = "msg.CS_Friend_Remove_From_Blacklist_Req"
  },
  SC_FRIEND_REMOVE_FROM_BLACKLIST_RSP = {
    cmd = 24023,
    message = "msg.SC_Friend_Remove_From_Blacklist_Rsp"
  },
  SC_FRIEND_LIST_CHANGED_NTF = {
    cmd = 24024,
    message = "msg.SC_Friend_List_Changed_Ntf"
  },
  SC_FRIEND_RECEIVED_APPLY_LIST_CHANGED_NTF = {
    cmd = 24025,
    message = "msg.SC_Friend_Received_ApplyList_Changed_Ntf"
  },
  SC_FRIEND_SENT_APPLY_LIST_CHANGED_NTF = {
    cmd = 24026,
    message = "msg.SC_Friend_Sent_ApplyList_Changed_Ntf"
  },
  SC_FRIEND_BLACKLIST_CHANGED_NTF = {
    cmd = 24027,
    message = "msg.SC_Friend_Blacklist_Changed_Ntf"
  },
  CS_FRIEND_RELATION_QUERY_REQ = {
    cmd = 24030,
    message = "msg.CS_Friend_Relation_Query_Req"
  },
  SC_FRIEND_RELATION_QUERY_RSP = {
    cmd = 24031,
    message = "msg.SC_Friend_Relation_Query_Rsp"
  },
  CS_FRIEND_SETTING_LIST_REQ = {
    cmd = 24032,
    message = "msg.CS_Friend_Setting_List_Req"
  },
  SC_FRIEND_SETTING_LIST_RSP = {
    cmd = 24033,
    message = "msg.SC_Friend_Setting_List_Rsp"
  },
  CS_FRIEND_UPDATE_SETTING_REQ = {
    cmd = 24034,
    message = "msg.CS_Friend_Update_Setting_Req"
  },
  SC_FRIEND_UPDATE_SETTING_RSP = {
    cmd = 24035,
    message = "msg.SC_Friend_Update_Setting_Rsp"
  },
  SC_FRIEND_SETTING_CHANGED_NTF = {
    cmd = 24036,
    message = "msg.SC_Friend_Setting_Changed_Ntf"
  },
  CS_FRIEND_SETTING_GET_REQ = {
    cmd = 24037,
    message = "msg.CS_Friend_Setting_Get_Req"
  },
  SC_FRIEND_SETTING_GET_RSP = {
    cmd = 24038,
    message = "msg.SC_Friend_Setting_Get_Rsp"
  },
  CS_PS_FRIEND_LIST_REQ = {
    cmd = 24039,
    message = "msg.CS_PS_Friend_List_Req"
  },
  SC_PS_FRIEND_LIST_RSP = {
    cmd = 24040,
    message = "msg.SC_PS_Friend_List_Rsp"
  },
  CS_PS_FRIEND_BLACKLIST_REQ = {
    cmd = 24041,
    message = "msg.CS_PS_Friend_Blacklist_Req"
  },
  SC_PS_FRIEND_BLACKLIST_RSP = {
    cmd = 24042,
    message = "msg.SC_PS_Friend_Blacklist_Rsp"
  },
  CS_FRIEND_REPORT_SOCIAL_RESTRICT_REQ = {
    cmd = 24043,
    message = "msg.CS_Friend_Report_Social_Restrict_Req"
  },
  SC_FRIEND_REPORT_SOCIAL_RESTRICT_RSP = {
    cmd = 24044,
    message = "msg.SC_Friend_Report_Social_Restrict_Rsp"
  },
  CS_STORE_GOODS_LIST_REQ = {
    cmd = 24050,
    message = "msg.CS_Store_Goods_List_Req"
  },
  SC_STORE_GOODS_LIST_RSP = {
    cmd = 24051,
    message = "msg.SC_Store_Goods_List_Rsp"
  },
  SC_STORE_GOODS_LIST_NTF = {
    cmd = 24052,
    message = "msg.SC_Store_Goods_List_Ntf"
  },
  CS_STORE_GOODS_BUY_REQ = {
    cmd = 24053,
    message = "msg.CS_Store_Goods_Buy_Req"
  },
  SC_STORE_GOODS_BUY_RSP = {
    cmd = 24054,
    message = "msg.SC_Store_Goods_Buy_Rsp"
  },
  SC_STORE_CONF_RELOAD_NTF = {
    cmd = 24055,
    message = "msg.SC_Store_Conf_Reload_Ntf"
  },
  CS_MONEY_CHARGE_GOODS_LIST_REQ = {
    cmd = 24100,
    message = "msg.CS_Money_Charge_Goods_List_Req"
  },
  SC_MONEY_CHARGE_GOODS_LIST_RSP = {
    cmd = 24101,
    message = "msg.SC_Money_Charge_Goods_List_Rsp"
  },
  SC_MONEY_CHARGE_GOODS_LIST_NTF = {
    cmd = 24102,
    message = "msg.SC_Money_Charge_Goods_List_Ntf"
  },
  SC_MONEY_CHARGE_CONF_RELOAD_NTF = {
    cmd = 24103,
    message = "msg.SC_Money_Charge_Conf_Reload_Ntf"
  },
  CS_BIG_MONTH_CARD_DATA_REQ = {
    cmd = 24150,
    message = "msg.CS_Big_Month_Card_Data_Req"
  },
  SC_BIG_MONTH_CARD_DATA_RSP = {
    cmd = 24151,
    message = "msg.SC_Big_Month_Card_Data_Rsp"
  },
  SC_BIG_MONTH_CARD_DATA_NTF = {
    cmd = 24152,
    message = "msg.SC_Big_Month_Card_Data_Ntf"
  },
  CS_BIG_MONTH_CARD_BUY_LEVEL_REQ = {
    cmd = 24153,
    message = "msg.CS_Big_Month_Card_Buy_Level_Req"
  },
  SC_BIG_MONTH_CARD_BUY_LEVEL_RSP = {
    cmd = 24154,
    message = "msg.SC_Big_Month_Card_Buy_Level_Rsp"
  },
  CS_BIG_MONTH_CARD_CLAIM_AWARD_REQ = {
    cmd = 24155,
    message = "msg.CS_Big_Month_Card_Claim_Award_Req"
  },
  SC_BIG_MONTH_CARD_CLAIM_AWARD_RSP = {
    cmd = 24156,
    message = "msg.SC_Big_Month_Card_Claim_Award_Rsp"
  },
  CS_BIG_MONTH_CARD_CLAIM_EVENT_EXP_REQ = {
    cmd = 24157,
    message = "msg.CS_Big_Month_Card_Claim_Event_Exp_Req"
  },
  SC_BIG_MONTH_CARD_CLAIM_EVENT_EXP_RSP = {
    cmd = 24158,
    message = "msg.SC_Big_Month_Card_Claim_Event_Exp_Rsp"
  },
  SC_BIG_MONTH_CARD_RELOAD_NTF = {
    cmd = 24159,
    message = "msg.SC_Big_Month_Card_Reload_Ntf"
  },
  CS_BIG_MONTH_CARD_PERIOD_REQ = {
    cmd = 24161,
    message = "msg.CS_Big_Month_Card_Period_Req"
  },
  SC_BIG_MONTH_CARD_PERIOD_RSP = {
    cmd = 24162,
    message = "msg.SC_Big_Month_Card_Period_Rsp"
  },
  SC_BIG_MONTH_CARD_PERIOD_NTF = {
    cmd = 24163,
    message = "msg.SC_Big_Month_Card_Period_Ntf"
  },
  CS_BLACKBOARD_QUERY_REQ = {
    cmd = 24200,
    message = "msg.CS_Blackboard_Query_Req"
  },
  SC_BLACKBOARD_QUERY_RSP = {
    cmd = 24201,
    message = "msg.SC_Blackboard_Query_Rsp"
  },
  CS_BLACKBOARD_UPDATE_REQ = {
    cmd = 24202,
    message = "msg.CS_Blackboard_Update_Req"
  },
  SC_BLACKBOARD_UPDATE_RSP = {
    cmd = 24203,
    message = "msg.SC_Blackboard_Update_Rsp"
  },
  CS_FURNITURE_SAVE_HOUSE_PLACEMENT_REQ = {
    cmd = 24300,
    message = "msg.CS_Furniture_Save_House_Placement_Req"
  },
  SC_FURNITURE_SAVE_HOUSE_PLACEMENT_RSP = {
    cmd = 24301,
    message = "msg.SC_Furniture_Save_House_Placement_Rsp"
  },
  SC_FURNITURE_INVENTORY_NTF = {
    cmd = 24302,
    message = "msg.SC_Furniture_Inventory_Ntf"
  },
  CS_FURNITURE_GET_INVENTORY_REQ = {
    cmd = 24303,
    message = "msg.CS_Furniture_Get_Inventory_Req"
  },
  SC_FURNITURE_GET_INVENTORY_RSP = {
    cmd = 24304,
    message = "msg.SC_Furniture_Get_Inventory_Rsp"
  },
  CS_VEHICLE_DATA_REQ = {
    cmd = 24320,
    message = "msg.CS_Vehicle_Data_Req"
  },
  SC_VEHICLE_DATA_RSP = {
    cmd = 24321,
    message = "msg.SC_Vehicle_Data_Rsp"
  },
  CS_VEHICLE_CHANGE_REQ = {
    cmd = 24322,
    message = "msg.CS_Vehicle_Change_Req"
  },
  SC_VEHICLE_CHANGE_RSP = {
    cmd = 24323,
    message = "msg.SC_Vehicle_Change_Rsp"
  },
  SC_VEHICLE_ADD_NOTIFY = {
    cmd = 24324,
    message = "msg.SC_Vehicle_Add_Notify"
  },
  SC_VEHICLE_SKIN_ADD_NOTIFY = {
    cmd = 24325,
    message = "msg.SC_Vehicle_Skin_Add_Notify"
  },
  CS_VEHICLE_HORSE_PARAM_REQ = {
    cmd = 24326,
    message = "msg.CS_Vehicle_Horse_Param_Req"
  },
  SC_VEHICLE_HORSE_PARAM_RSP = {
    cmd = 24327,
    message = "msg.SC_Vehicle_Horse_Param_Rsp"
  },
  CS_REDEEM_REQ = {
    cmd = 24350,
    message = "msg.CS_Redeem_Req"
  },
  SC_REDEEM_RSP = {
    cmd = 24351,
    message = "msg.SC_Redeem_Rsp"
  },
  CS_HOUSE_INTERIOR_TASK_INFO_REQ = {
    cmd = 24400,
    message = "msg.CS_House_Interior_Task_Info_Req"
  },
  SC_HOUSE_INTERIOR_TASK_INFO_RSP = {
    cmd = 24401,
    message = "msg.SC_House_Interior_Task_Info_Rsp"
  },
  CS_HOUSE_INTERIOR_TASK_CLAIM_REQ = {
    cmd = 24402,
    message = "msg.CS_House_Interior_Task_Claim_Req"
  },
  SC_HOUSE_INTERIOR_TASK_CLAIM_RSP = {
    cmd = 24403,
    message = "msg.SC_House_Interior_Task_Claim_Rsp"
  },
  CS_HOUSE_INTERIOR_CHAPTER_CLAIM_REQ = {
    cmd = 24404,
    message = "msg.CS_House_Interior_Chapter_Claim_Req"
  },
  SC_HOUSE_INTERIOR_CHAPTER_CLAIM_RSP = {
    cmd = 24405,
    message = "msg.SC_House_Interior_Chapter_Claim_Rsp"
  },
  SC_HOUSE_INTERIOR_TASK_UPDATE_NTF = {
    cmd = 24406,
    message = "msg.SC_House_Interior_Task_Update_Ntf"
  },
  CS_HOUSE_BUTLER_INFO_REQ = {
    cmd = 24420,
    message = "msg.CS_House_Butler_Info_Req"
  },
  SC_HOUSE_BUTLER_INFO_RSP = {
    cmd = 24421,
    message = "msg.SC_House_Butler_Info_Rsp"
  },
  CS_HOUSE_BUTLER_UNLOCK_SKILL_REQ = {
    cmd = 24422,
    message = "msg.CS_House_Butler_Upgrade_Skill_Req"
  },
  SC_HOUSE_BUTLER_UNLOCK_SKILL_RSP = {
    cmd = 24423,
    message = "msg.SC_House_Butler_Upgrade_Skill_Rsp"
  },
  CS_HOUSE_BUTLER_CLAIM_PERIODIC_REQ = {
    cmd = 24426,
    message = "msg.CS_House_Butler_Claim_Periodic_Req"
  },
  SC_HOUSE_BUTLER_CLAIM_PERIODIC_RSP = {
    cmd = 24427,
    message = "msg.SC_House_Butler_Claim_Periodic_Rsp"
  },
  CS_HOUSE_BUTLER_CLAIM_ALL_PERIODIC_REQ = {
    cmd = 24428,
    message = "msg.CS_House_Butler_Claim_All_Periodic_Req"
  },
  SC_HOUSE_BUTLER_CLAIM_ALL_PERIODIC_RSP = {
    cmd = 24429,
    message = "msg.SC_House_Butler_Claim_All_Periodic_Rsp"
  },
  SC_HOUSE_BUTLER_UPDATE_NTF = {
    cmd = 24430,
    message = "msg.SC_House_Butler_Progress_Ntf"
  },
  SC_HOUSE_BUTLER_PENDING_NTF = {
    cmd = 24431,
    message = "msg.SC_House_Butler_Pending_Ntf"
  },
  CS_MULTI_REWARD_ACTIVITY_DATA_REQ = {
    cmd = 24440,
    message = "msg.CS_MultiRewardActivity_Data_Req"
  },
  SC_MULTI_REWARD_ACTIVITY_DATA_RSP = {
    cmd = 24441,
    message = "msg.SC_MultiRewardActivity_Data_Rsp"
  },
  SC_MULTI_REWARD_ACTIVITY_COUNT_NTF = {
    cmd = 24442,
    message = "msg.SC_MultiRewardActivity_Count_Ntf"
  },
  CS_NPC_POS_REQ = {
    cmd = 24460,
    message = "msg.CS_Npc_Pos_Req"
  },
  SC_NPC_POS_RES = {
    cmd = 24461,
    message = "msg.SC_Npc_Pos_Res"
  },
  CS_NPC_POS_BY_ID_REQ = {
    cmd = 24462,
    message = "msg.CS_Npc_Pos_By_Id_Req"
  },
  SC_NPC_POS_BY_ID_RES = {
    cmd = 24463,
    message = "msg.SC_Npc_Pos_By_Id_Res"
  },
  CS_BLINDBOX_ACTIVITY_DATA_REQ = {
    cmd = 24480,
    message = "msg.CS_BlindboxActivity_Data_Req"
  },
  SC_BLINDBOX_ACTIVITY_DATA_RSP = {
    cmd = 24481,
    message = "msg.SC_BlindboxActivity_Data_Rsp"
  },
  CS_BLINDBOX_DRAW_REQ = {
    cmd = 24482,
    message = "msg.CS_Blindbox_Draw_Req"
  },
  SC_BLINDBOX_DRAW_RSP = {
    cmd = 24483,
    message = "msg.SC_Blindbox_Draw_Rsp"
  },
  CS_NPC_INTERACT_RECORD_GET_DATA = {
    cmd = 24500,
    message = "msg.CS_NpcInteractRecord_Get_Data"
  },
  SC_NPC_INTERACT_RECORD_GET_DATA = {
    cmd = 24501,
    message = "msg.SC_NpcInteractRecord_Get_Data"
  },
  CS_NPC_INTERACT_RECORD_TRIGGER = {
    cmd = 24502,
    message = "msg.CS_NpcInteractRecord_Trigger"
  },
  SC_NPC_INTERACT_RECORD_TRIGGER = {
    cmd = 24503,
    message = "msg.SC_NpcInteractRecord_Trigger"
  },
  CS_DISABLE_FUNCTION_LIST = {
    cmd = 24520,
    message = "msg.CS_DisableFunctionList"
  },
  SC_DISABLE_FUNCTION_LIST = {
    cmd = 24521,
    message = "msg.SC_DisableFunctionList"
  },
  SC_DISABLE_FUNCTION_LIST_UPDATE_NTF = {
    cmd = 24522,
    message = "msg.SC_DisableFunctionList_Update_Ntf"
  },
  CS_ROLE_SNAPSHOT_SAVE_REQ = {
    cmd = 24540,
    message = "msg.CS_Role_Snapshot_Save_Req"
  },
  SC_ROLE_SNAPSHOT_SAVE_RSP = {
    cmd = 24541,
    message = "msg.SC_Role_Snapshot_Save_Rsp"
  }
}
ProtoMsgIDConfig.MsgMap = {
  ACC_LOGIN = {cmd = 10001, res = 10002},
  Create_Role = {cmd = 10005, res = 10006},
  Role_Login = {cmd = 10007, res = 10008},
  ROLE_LOGOUT = {cmd = 10011, res = 10012},
  ENTER_MAP = {cmd = 10013, res = 10014},
  FINISH_ENTER_MAP = {cmd = 10015, res = 10016},
  REPORT_TIME = {cmd = 10051, res = 10052},
  QUERY_TIME = {cmd = 10053, res = 10054},
  CHARACTER_LIST = {cmd = 10101, res = 10102},
  CHARACTER_LEVEL_UP = {cmd = 10103, res = 10104},
  CHARACTER_LEVEL_BREAK = {cmd = 10105, res = 10106},
  CHARACTER_UPDATE_TEAM = {cmd = 10108, res = 10109},
  CHARACTER_SWITCH_TEAM = {cmd = 10110, res = 10111},
  CHARACTER_SWITCH_MEMBER = {cmd = 10112, res = 10113},
  CHARACTER_HEAL = {cmd = 10128, res = 10129},
  ITEM_GET_LIST = {cmd = 10200, res = 10201},
  ITEM_USE = {cmd = 10213, res = 10214},
  ASK_LIST = {cmd = 10300, res = 10301},
  TASK_ACTION_UPDATE = {cmd = 10303, res = 10304},
  SHOP_GET_LIMIT = {cmd = 10400, res = 10401},
  SHOP_BUY = {cmd = 10402, res = 10403},
  SAVEPOINT_UNLOCK = {cmd = 20000, res = 20001},
  CS_SAVEPOINT_SYNC = {cmd = 20005, res = 20006},
  COLLECTION_GET_LIST = {cmd = 20100, res = 20101},
  COLLECTION_OPERATE = {cmd = 20102, res = 20103},
  BATTLE_REPORT_BATTLEEND = {cmd = 20200, res = 20201},
  TALENT_DATA = {cmd = 10500, res = 10501},
  TALENT_LEVEL_UP = {cmd = 10502, res = 10503},
  GACHA = {cmd = 10720, res = 10721},
  GACHA_DATA = {cmd = 10722, res = 10723},
  GACHA_REBATE = {cmd = 10724, res = 10725},
  MOTIVE_EQUIP = {cmd = 20150, res = 20151},
  MOTIVE_LEVEL_UP = {cmd = 20152, res = 20153},
  MOTIVE_BREAK_UP = {cmd = 20164, res = 20165},
  MOTIVE_REFINE_UP = {cmd = 20154, res = 20155},
  MOTIVE_DECOMPOSE = {cmd = 20156, res = 20157},
  MOTIVE_LOCK = {cmd = 20158, res = 20159},
  MOTIVE_UNEQUIP = {cmd = 20160, res = 20161},
  OUTSIDE_ATTRIB_QUERY = {cmd = 20800, res = 20801},
  CHARGE_GOODS_ORDER = {cmd = 20300, res = 20301},
  CHARGE_GOODS_LIST = {cmd = 20305, res = 20306},
  WANTED_SHOP_BUY = {cmd = 21034, res = 21035},
  REQ_HOUSE_INFO = {cmd = 20500, res = 20501},
  REQ_BUY_HOUSE = {cmd = 20502, res = 20503},
  REQ_OPEN_HOUSE = {cmd = 20504, res = 20505},
  REQ_UPGRADE_HOUSE = {cmd = 20506, res = 20507},
  REQ_CLAIM_HOUSE_INCOME = {cmd = 20509, res = 20510},
  DISPATCH_CHARACTER_TO_HOUSE = {cmd = 20511, res = 20512},
  EXIT_CHARACTER_FROM_HOUSE = {cmd = 20513, res = 20514},
  CLAIM_DISPATCH_REWARD = {cmd = 20515, res = 20516},
  UNLOCK_HOUSE = {cmd = 20517, res = 20518},
  CLAIM_HOUSE_TARGET_GROUP_REWARD = {cmd = 20521, res = 20522},
  UPGRADE_HOUSE_SYS = {cmd = 20523, res = 20524},
  HOUSE_SHOP_INFO = {cmd = 20525, res = 20526},
  REFRESH_HOUSE_SHOP_GOODS = {cmd = 20527, res = 20528},
  BUY_HOUSE_SHOP_GOODS = {cmd = 20529, res = 20530},
  BATCH_DISPATCH_CHARACTER = {cmd = 20532, res = 20533},
  BATCH_CLAIM_DISPATCH_REWARD = {cmd = 20534, res = 20535},
  REQ_SIGNIN_ACTIVITY_DATA = {cmd = 20751, res = 20752},
  REQ_SIGNIN_ACTIVITY_REWARDS = {cmd = 20753, res = 20754},
  LIMIT_GROUP_FULL_DATA = {cmd = 21400, res = 21401},
  COMPOSE_FULL_DATA = {cmd = 21900, res = 21901},
  COMPOSE_EXECUTE = {cmd = 21902, res = 21903},
  EQUIPMENT_DATA = {cmd = 22000, res = 22001},
  EQUIPMENT_WEAR = {cmd = 22002, res = 22003},
  EQUIPMENT_UNWEAR = {cmd = 22004, res = 22005},
  EQUIPMENT_LOCK = {cmd = 22006, res = 22007},
  EQUIPMENT_REFINE = {cmd = 22012, res = 22013},
  EQUIPMENT_ENCHANT = {cmd = 22014, res = 22015},
  EQUIPMENT_ENCHANT_CONFIRM = {cmd = 22016, res = 22017},
  COMPENDIUM_GET_DATA = {cmd = 10930, res = 10931},
  CONSTELLATION_DATA = {cmd = 22800, res = 22801},
  CONSTELLATION_ACTIVE = {cmd = 22802, res = 22803},
  ROLE_SNAPSHOT_SAVE = {cmd = 24540, res = 24541}
}

function ProtoMsgIDConfig:GetMsgInfoById(CmdId)
  for k, v in pairs(ProtoMsgIDConfig.MsgType) do
    if v.cmd == CmdId then
      return v
    end
  end
end

function ProtoMsgIDConfig:GetMsgResById(CmdId)
  for k, v in pairs(ProtoMsgIDConfig.MsgMap) do
    if v.cmd == CmdId then
      return v.res
    end
  end
  return nil
end

function ProtoMsgIDConfig:GetMsgReqIDByResId(CmdId)
  for k, v in pairs(ProtoMsgIDConfig.MsgMap) do
    if v.res == CmdId then
      return v.cmd
    end
  end
  return nil
end

ProtoMsgIDConfig.MsgS2C = {
  [10002] = 10001,
  [10006] = 10005,
  [10008] = 10007,
  [10012] = 10011,
  [10014] = 10013,
  [10016] = 10015,
  [10021] = 10020,
  [10023] = 10022,
  [10025] = 10024,
  [10028] = 10027,
  [10030] = 10029,
  [10034] = 10033,
  [10052] = 10051,
  [10054] = 10053,
  [10102] = 10101,
  [10104] = 10103,
  [10106] = 10105,
  [10109] = 10108,
  [10111] = 10110,
  [10113] = 10112,
  [10119] = 10118,
  [10121] = 10120,
  [10125] = 10124,
  [10127] = 10126,
  [10129] = 10128,
  [10131] = 10130,
  [10133] = 10132,
  [10135] = 10134,
  [10138] = 10137,
  [10140] = 10139,
  [10142] = 10141,
  [10144] = 10143,
  [10146] = 10145,
  [10150] = 10149,
  [10153] = 10152,
  [10211] = 10210,
  [10214] = 10213,
  [10301] = 10300,
  [10304] = 10303,
  [10308] = 10307,
  [10310] = 10309,
  [10312] = 10311,
  [10314] = 10313,
  [10317] = 10316,
  [10319] = 10318,
  [10321] = 10320,
  [10323] = 10322,
  [10325] = 10324,
  [10327] = 10326,
  [10329] = 10328,
  [10401] = 10400,
  [10403] = 10402,
  [10406] = 10405,
  [10501] = 10500,
  [10503] = 10502,
  [10601] = 10600,
  [10701] = 10700,
  [10703] = 10702,
  [10708] = 10707,
  [10711] = 10710,
  [10713] = 10712,
  [10715] = 10714,
  [10718] = 10717,
  [10723] = 10722,
  [10725] = 10724,
  [10727] = 10726,
  [10741] = 10740,
  [10743] = 10742,
  [10771] = 10770,
  [10773] = 10772,
  [10811] = 10810,
  [10813] = 10812,
  [10815] = 10814,
  [10817] = 10816,
  [10820] = 10819,
  [10823] = 10822,
  [10825] = 10824,
  [10851] = 10850,
  [10854] = 10853,
  [10856] = 10855,
  [10901] = 10900,
  [10911] = 10910,
  [10915] = 10914,
  [10931] = 10930,
  [10934] = 10933,
  [10936] = 10935,
  [20001] = 20000,
  [20006] = 20005,
  [20009] = 20008,
  [20011] = 20010,
  [20013] = 20012,
  [20015] = 20014,
  [20018] = 20017,
  [20020] = 20019,
  [20024] = 20023,
  [20028] = 20027,
  [20101] = 20100,
  [20103] = 20102,
  [20151] = 20150,
  [20153] = 20152,
  [20155] = 20154,
  [20157] = 20156,
  [20159] = 20158,
  [20161] = 20160,
  [20163] = 20162,
  [20165] = 20164,
  [20170] = 20169,
  [20203] = 20202,
  [20205] = 20204,
  [20209] = 20208,
  [20210] = 20207,
  [20213] = 20212,
  [20215] = 20214,
  [20217] = 20216,
  [20219] = 20218,
  [20301] = 20300,
  [20304] = 20303,
  [20306] = 20305,
  [20311] = 20310,
  [20351] = 20350,
  [20353] = 20352,
  [20355] = 20354,
  [20401] = 20400,
  [20413] = 20412,
  [20451] = 20450,
  [20453] = 20452,
  [20501] = 20500,
  [20503] = 20502,
  [20507] = 20506,
  [20510] = 20509,
  [20512] = 20511,
  [20514] = 20513,
  [20516] = 20515,
  [20518] = 20517,
  [20522] = 20521,
  [20524] = 20523,
  [20526] = 20525,
  [20528] = 20527,
  [20530] = 20529,
  [20533] = 20532,
  [20535] = 20534,
  [20538] = 20537,
  [20540] = 20539,
  [20542] = 20541,
  [20551] = 20550,
  [20601] = 20600,
  [20603] = 20602,
  [20605] = 20604,
  [20607] = 20606,
  [20609] = 20608,
  [20611] = 20610,
  [20651] = 20650,
  [20704] = 20703,
  [20752] = 20751,
  [20754] = 20753,
  [20801] = 20800,
  [20804] = 20803,
  [20807] = 20806,
  [20851] = 20850,
  [20853] = 20852,
  [20901] = 20900,
  [20903] = 20902,
  [20905] = 20904,
  [20907] = 20906,
  [20909] = 20908,
  [20911] = 20910,
  [20913] = 20912,
  [21001] = 21000,
  [21004] = 21003,
  [21006] = 21005,
  [21009] = 21008,
  [21011] = 21010,
  [21013] = 21012,
  [21015] = 21014,
  [21017] = 21016,
  [21019] = 21018,
  [21023] = 21022,
  [21027] = 21026,
  [21029] = 21028,
  [21031] = 21030,
  [21033] = 21032,
  [21035] = 21034,
  [21037] = 21036,
  [21039] = 21038,
  [21041] = 21040,
  [21043] = 21042,
  [21049] = 21048,
  [21052] = 21051,
  [21054] = 21053,
  [21057] = 21056,
  [21060] = 21059,
  [21062] = 21061,
  [21067] = 21066,
  [21069] = 21068,
  [21071] = 21070,
  [21073] = 21072,
  [21101] = 21100,
  [21103] = 21102,
  [21151] = 21150,
  [21153] = 21152,
  [21155] = 21154,
  [21201] = 21200,
  [21203] = 21202,
  [21207] = 21206,
  [21210] = 21209,
  [21301] = 21300,
  [21304] = 21303,
  [21401] = 21400,
  [21501] = 21500,
  [21504] = 21503,
  [21601] = 21600,
  [21603] = 21602,
  [21605] = 21604,
  [21608] = 21607,
  [21610] = 21609,
  [21612] = 21611,
  [21614] = 21613,
  [21616] = 21615,
  [21619] = 21618,
  [21621] = 21620,
  [21701] = 21700,
  [21704] = 21703,
  [21801] = 21800,
  [21803] = 21802,
  [21901] = 21900,
  [21903] = 21902,
  [22001] = 22000,
  [22003] = 22002,
  [22005] = 22004,
  [22007] = 22006,
  [22011] = 22010,
  [22013] = 22012,
  [22015] = 22014,
  [22017] = 22016,
  [22101] = 22100,
  [22103] = 22102,
  [22105] = 22104,
  [22108] = 22107,
  [22110] = 22109,
  [22112] = 22111,
  [22201] = 22200,
  [22203] = 22202,
  [22301] = 22300,
  [22305] = 22304,
  [22307] = 22306,
  [22309] = 22308,
  [22311] = 22310,
  [22313] = 22312,
  [22315] = 22314,
  [22317] = 22316,
  [22319] = 22318,
  [22321] = 22320,
  [22323] = 22322,
  [22325] = 22324,
  [22327] = 22326,
  [22329] = 22328,
  [22332] = 22331,
  [22334] = 22333,
  [22336] = 22335,
  [22401] = 22400,
  [22403] = 22402,
  [22405] = 22404,
  [22409] = 22408,
  [22501] = 22500,
  [22503] = 22502,
  [22505] = 22504,
  [22507] = 22506,
  [22509] = 22508,
  [22511] = 22510,
  [22513] = 22512,
  [22515] = 22514,
  [22517] = 22516,
  [22519] = 22518,
  [22521] = 22520,
  [22524] = 22523,
  [22526] = 22525,
  [22528] = 22527,
  [22530] = 22529,
  [22601] = 22600,
  [22701] = 22700,
  [22703] = 22702,
  [22706] = 22705,
  [22801] = 22800,
  [22803] = 22802,
  [22901] = 22900,
  [22906] = 22905,
  [22909] = 22908,
  [22911] = 22910,
  [22914] = 22913,
  [23001] = 23000,
  [23004] = 23003,
  [23006] = 23005,
  [23008] = 23007,
  [23010] = 23009,
  [23101] = 23100,
  [23103] = 23102,
  [23105] = 23104,
  [23108] = 23107,
  [23110] = 23109,
  [23112] = 23111,
  [23114] = 23113,
  [23201] = 23200,
  [23203] = 23202,
  [23205] = 23204,
  [23301] = 23300,
  [23401] = 23400,
  [23404] = 23403,
  [23406] = 23405,
  [23408] = 23407,
  [23411] = 23410,
  [23413] = 23412,
  [23501] = 23500,
  [23503] = 23502,
  [23505] = 23504,
  [23507] = 23506,
  [23509] = 23508,
  [23601] = 23600,
  [23603] = 23602,
  [23605] = 23604,
  [23607] = 23606,
  [23609] = 23608,
  [23611] = 23610,
  [23613] = 23612,
  [23615] = 23614,
  [23617] = 23616,
  [23619] = 23618,
  [23621] = 23620,
  [23623] = 23622,
  [23625] = 23624,
  [23701] = 23700,
  [23801] = 23800,
  [23803] = 23802,
  [23901] = 23900,
  [23903] = 23902,
  [23905] = 23904,
  [23907] = 23906,
  [23909] = 23908,
  [23911] = 23910,
  [23913] = 23912,
  [23915] = 23914,
  [23921] = 23920,
  [23931] = 23930,
  [23933] = 23932,
  [23951] = 23950,
  [23953] = 23952,
  [23955] = 23954,
  [23957] = 23956,
  [23961] = 23960,
  [23963] = 23962,
  [23971] = 23970,
  [23973] = 23972,
  [23981] = 23980,
  [23983] = 23982,
  [23985] = 23984,
  [23988] = 23987,
  [23990] = 23989,
  [23993] = 23992,
  [24001] = 24000,
  [24003] = 24002,
  [24005] = 24004,
  [24007] = 24006,
  [24009] = 24008,
  [24011] = 24010,
  [24013] = 24012,
  [24015] = 24014,
  [24017] = 24016,
  [24019] = 24018,
  [24021] = 24020,
  [24023] = 24022,
  [24031] = 24030,
  [24033] = 24032,
  [24035] = 24034,
  [24038] = 24037,
  [24040] = 24039,
  [24042] = 24041,
  [24044] = 24043,
  [24051] = 24050,
  [24054] = 24053,
  [24101] = 24100,
  [24151] = 24150,
  [24154] = 24153,
  [24156] = 24155,
  [24158] = 24157,
  [24162] = 24161,
  [24201] = 24200,
  [24203] = 24202,
  [24301] = 24300,
  [24304] = 24303,
  [24321] = 24320,
  [24323] = 24322,
  [24327] = 24326,
  [24351] = 24350,
  [24401] = 24400,
  [24403] = 24402,
  [24405] = 24404,
  [24421] = 24420,
  [24423] = 24422,
  [24427] = 24426,
  [24429] = 24428,
  [24441] = 24440,
  [24461] = 24460,
  [24463] = 24462,
  [24481] = 24480,
  [24483] = 24482,
  [24501] = 24500,
  [24503] = 24502,
  [24521] = 24520,
  [24541] = 24540
}
ProtoMsgIDConfig.MsgC2S = {
  [10001] = 10002,
  [10005] = 10006,
  [10007] = 10008,
  [10011] = 10012,
  [10013] = 10014,
  [10015] = 10016,
  [10020] = 10021,
  [10022] = 10023,
  [10024] = 10025,
  [10027] = 10028,
  [10029] = 10030,
  [10033] = 10034,
  [10051] = 10052,
  [10053] = 10054,
  [10101] = 10102,
  [10103] = 10104,
  [10105] = 10106,
  [10108] = 10109,
  [10110] = 10111,
  [10112] = 10113,
  [10118] = 10119,
  [10120] = 10121,
  [10124] = 10125,
  [10126] = 10127,
  [10128] = 10129,
  [10130] = 10131,
  [10132] = 10133,
  [10134] = 10135,
  [10137] = 10138,
  [10139] = 10140,
  [10141] = 10142,
  [10143] = 10144,
  [10145] = 10146,
  [10149] = 10150,
  [10152] = 10153,
  [10210] = 10211,
  [10213] = 10214,
  [10300] = 10301,
  [10303] = 10304,
  [10307] = 10308,
  [10309] = 10310,
  [10311] = 10312,
  [10313] = 10314,
  [10316] = 10317,
  [10318] = 10319,
  [10320] = 10321,
  [10322] = 10323,
  [10324] = 10325,
  [10326] = 10327,
  [10328] = 10329,
  [10400] = 10401,
  [10402] = 10403,
  [10405] = 10406,
  [10500] = 10501,
  [10502] = 10503,
  [10600] = 10601,
  [10700] = 10701,
  [10702] = 10703,
  [10707] = 10708,
  [10710] = 10711,
  [10712] = 10713,
  [10714] = 10715,
  [10717] = 10718,
  [10722] = 10723,
  [10724] = 10725,
  [10726] = 10727,
  [10740] = 10741,
  [10742] = 10743,
  [10770] = 10771,
  [10772] = 10773,
  [10810] = 10811,
  [10812] = 10813,
  [10814] = 10815,
  [10816] = 10817,
  [10819] = 10820,
  [10822] = 10823,
  [10824] = 10825,
  [10850] = 10851,
  [10853] = 10854,
  [10855] = 10856,
  [10900] = 10901,
  [10910] = 10911,
  [10914] = 10915,
  [10930] = 10931,
  [10933] = 10934,
  [10935] = 10936,
  [20000] = 20001,
  [20005] = 20006,
  [20008] = 20009,
  [20010] = 20011,
  [20012] = 20013,
  [20014] = 20015,
  [20017] = 20018,
  [20019] = 20020,
  [20023] = 20024,
  [20027] = 20028,
  [20100] = 20101,
  [20102] = 20103,
  [20150] = 20151,
  [20152] = 20153,
  [20154] = 20155,
  [20156] = 20157,
  [20158] = 20159,
  [20160] = 20161,
  [20162] = 20163,
  [20164] = 20165,
  [20169] = 20170,
  [20202] = 20203,
  [20204] = 20205,
  [20207] = 20210,
  [20208] = 20209,
  [20212] = 20213,
  [20214] = 20215,
  [20216] = 20217,
  [20218] = 20219,
  [20300] = 20301,
  [20303] = 20304,
  [20305] = 20306,
  [20310] = 20311,
  [20350] = 20351,
  [20352] = 20353,
  [20354] = 20355,
  [20400] = 20401,
  [20412] = 20413,
  [20450] = 20451,
  [20452] = 20453,
  [20500] = 20501,
  [20502] = 20503,
  [20506] = 20507,
  [20509] = 20510,
  [20511] = 20512,
  [20513] = 20514,
  [20515] = 20516,
  [20517] = 20518,
  [20521] = 20522,
  [20523] = 20524,
  [20525] = 20526,
  [20527] = 20528,
  [20529] = 20530,
  [20532] = 20533,
  [20534] = 20535,
  [20537] = 20538,
  [20539] = 20540,
  [20541] = 20542,
  [20550] = 20551,
  [20600] = 20601,
  [20602] = 20603,
  [20604] = 20605,
  [20606] = 20607,
  [20608] = 20609,
  [20610] = 20611,
  [20650] = 20651,
  [20703] = 20704,
  [20751] = 20752,
  [20753] = 20754,
  [20800] = 20801,
  [20803] = 20804,
  [20806] = 20807,
  [20850] = 20851,
  [20852] = 20853,
  [20900] = 20901,
  [20902] = 20903,
  [20904] = 20905,
  [20906] = 20907,
  [20908] = 20909,
  [20910] = 20911,
  [20912] = 20913,
  [21000] = 21001,
  [21003] = 21004,
  [21005] = 21006,
  [21008] = 21009,
  [21010] = 21011,
  [21012] = 21013,
  [21014] = 21015,
  [21016] = 21017,
  [21018] = 21019,
  [21022] = 21023,
  [21026] = 21027,
  [21028] = 21029,
  [21030] = 21031,
  [21032] = 21033,
  [21034] = 21035,
  [21036] = 21037,
  [21038] = 21039,
  [21040] = 21041,
  [21042] = 21043,
  [21048] = 21049,
  [21051] = 21052,
  [21053] = 21054,
  [21056] = 21057,
  [21059] = 21060,
  [21061] = 21062,
  [21066] = 21067,
  [21068] = 21069,
  [21070] = 21071,
  [21072] = 21073,
  [21100] = 21101,
  [21102] = 21103,
  [21150] = 21151,
  [21152] = 21153,
  [21154] = 21155,
  [21200] = 21201,
  [21202] = 21203,
  [21206] = 21207,
  [21209] = 21210,
  [21300] = 21301,
  [21303] = 21304,
  [21400] = 21401,
  [21500] = 21501,
  [21503] = 21504,
  [21600] = 21601,
  [21602] = 21603,
  [21604] = 21605,
  [21607] = 21608,
  [21609] = 21610,
  [21611] = 21612,
  [21613] = 21614,
  [21615] = 21616,
  [21618] = 21619,
  [21620] = 21621,
  [21700] = 21701,
  [21703] = 21704,
  [21800] = 21801,
  [21802] = 21803,
  [21900] = 21901,
  [21902] = 21903,
  [22000] = 22001,
  [22002] = 22003,
  [22004] = 22005,
  [22006] = 22007,
  [22010] = 22011,
  [22012] = 22013,
  [22014] = 22015,
  [22016] = 22017,
  [22100] = 22101,
  [22102] = 22103,
  [22104] = 22105,
  [22107] = 22108,
  [22109] = 22110,
  [22111] = 22112,
  [22200] = 22201,
  [22202] = 22203,
  [22300] = 22301,
  [22304] = 22305,
  [22306] = 22307,
  [22308] = 22309,
  [22310] = 22311,
  [22312] = 22313,
  [22314] = 22315,
  [22316] = 22317,
  [22318] = 22319,
  [22320] = 22321,
  [22322] = 22323,
  [22324] = 22325,
  [22326] = 22327,
  [22328] = 22329,
  [22331] = 22332,
  [22333] = 22334,
  [22335] = 22336,
  [22400] = 22401,
  [22402] = 22403,
  [22404] = 22405,
  [22408] = 22409,
  [22500] = 22501,
  [22502] = 22503,
  [22504] = 22505,
  [22506] = 22507,
  [22508] = 22509,
  [22510] = 22511,
  [22512] = 22513,
  [22514] = 22515,
  [22516] = 22517,
  [22518] = 22519,
  [22520] = 22521,
  [22523] = 22524,
  [22525] = 22526,
  [22527] = 22528,
  [22529] = 22530,
  [22600] = 22601,
  [22700] = 22701,
  [22702] = 22703,
  [22705] = 22706,
  [22800] = 22801,
  [22802] = 22803,
  [22900] = 22901,
  [22905] = 22906,
  [22908] = 22909,
  [22910] = 22911,
  [22913] = 22914,
  [23000] = 23001,
  [23003] = 23004,
  [23005] = 23006,
  [23007] = 23008,
  [23009] = 23010,
  [23100] = 23101,
  [23102] = 23103,
  [23104] = 23105,
  [23107] = 23108,
  [23109] = 23110,
  [23111] = 23112,
  [23113] = 23114,
  [23200] = 23201,
  [23202] = 23203,
  [23204] = 23205,
  [23300] = 23301,
  [23400] = 23401,
  [23403] = 23404,
  [23405] = 23406,
  [23407] = 23408,
  [23410] = 23411,
  [23412] = 23413,
  [23500] = 23501,
  [23502] = 23503,
  [23504] = 23505,
  [23506] = 23507,
  [23508] = 23509,
  [23600] = 23601,
  [23602] = 23603,
  [23604] = 23605,
  [23606] = 23607,
  [23608] = 23609,
  [23610] = 23611,
  [23612] = 23613,
  [23614] = 23615,
  [23616] = 23617,
  [23618] = 23619,
  [23620] = 23621,
  [23622] = 23623,
  [23624] = 23625,
  [23700] = 23701,
  [23800] = 23801,
  [23802] = 23803,
  [23900] = 23901,
  [23902] = 23903,
  [23904] = 23905,
  [23906] = 23907,
  [23908] = 23909,
  [23910] = 23911,
  [23912] = 23913,
  [23914] = 23915,
  [23920] = 23921,
  [23930] = 23931,
  [23932] = 23933,
  [23950] = 23951,
  [23952] = 23953,
  [23954] = 23955,
  [23956] = 23957,
  [23960] = 23961,
  [23962] = 23963,
  [23970] = 23971,
  [23972] = 23973,
  [23980] = 23981,
  [23982] = 23983,
  [23984] = 23985,
  [23987] = 23988,
  [23989] = 23990,
  [23992] = 23993,
  [24000] = 24001,
  [24002] = 24003,
  [24004] = 24005,
  [24006] = 24007,
  [24008] = 24009,
  [24010] = 24011,
  [24012] = 24013,
  [24014] = 24015,
  [24016] = 24017,
  [24018] = 24019,
  [24020] = 24021,
  [24022] = 24023,
  [24030] = 24031,
  [24032] = 24033,
  [24034] = 24035,
  [24037] = 24038,
  [24039] = 24040,
  [24041] = 24042,
  [24043] = 24044,
  [24050] = 24051,
  [24053] = 24054,
  [24100] = 24101,
  [24150] = 24151,
  [24153] = 24154,
  [24155] = 24156,
  [24157] = 24158,
  [24161] = 24162,
  [24200] = 24201,
  [24202] = 24203,
  [24300] = 24301,
  [24303] = 24304,
  [24320] = 24321,
  [24322] = 24323,
  [24326] = 24327,
  [24350] = 24351,
  [24400] = 24401,
  [24402] = 24403,
  [24404] = 24405,
  [24420] = 24421,
  [24422] = 24423,
  [24426] = 24427,
  [24428] = 24429,
  [24440] = 24441,
  [24460] = 24461,
  [24462] = 24463,
  [24480] = 24481,
  [24482] = 24483,
  [24500] = 24501,
  [24502] = 24503,
  [24520] = 24521,
  [24540] = 24541
}
return ProtoMsgIDConfig
