local SMC_Common_Announcement = {}
SMC_Common_Announcement.WidgetPanelList = {
  {
    WidgetName = "UMG_BulletinBoard_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Announcement/UMG_BulletinBoard_Main.UMG_BulletinBoard_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Announcement/Controller/c_UMG_BulletinBoard_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Announcement,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_LB",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_RB",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Look",
        TriggerType = UE.ESPUIInputTriggerType.Continuous
      }
    }
  }
}
SMC_Common_Announcement.SubTabPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Announcement/UMG_BulletinBoard_List.UMG_BulletinBoard_List_C"
SMC_Common_Announcement.ContentWidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Announcement/UMG_BulletinBoard_Content.UMG_BulletinBoard_Content_C"
SMC_Common_Announcement.AnnounceIcon1 = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/Announcement/icon_announcement_tab_2.icon_announcement_tab_2"
SMC_Common_Announcement.AnnounceIcon2 = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/Announcement/icon_announcement_tab_1.icon_announcement_tab_1"
SMC_Common_Announcement.AudioIDs = {14029}
SMC_Common_Announcement.ViewModelVariableTable = {}
SMC_Common_Announcement.ViewModelVariableTable.NoticeType = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
return SMC_Common_Announcement
