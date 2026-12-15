local SMC_Common_AffinityGiftUI = {}
SMC_Common_AffinityGiftUI.WidgetPanelList = {
  {
    WidgetName = "UMG_AffinityUI_GiftGiving_MainUI",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_AffinityUI/SubModule_AffinityUI_GiftGiving/UMG_AffinityUI_GiftGiving_MainUI.UMG_AffinityUI_GiftGiving_MainUI_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_AffinityGiftUI/Controller/c_UMG_AffinityUI_GiftGiving_MainUI",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.AffinityGiftUI,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_Menu",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_AffinityUI_Dialogue",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_AffinityUI/SubModule_AffinityUI_GiftGiving/UMG_AffinityUI_Dialogue.UMG_AffinityUI_Dialogue_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_AffinityGiftUI/Controller/c_UMG_AffinityUI_Dialogue",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.AffinityGiftUI,
    InputBindingList = {
      {
        LogicKey = "LK_Key_F",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Key_S",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Key_W",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  }
}
SMC_Common_AffinityGiftUI.LocID = {
  TitleText_GiftGiving = 1951000001,
  BtnText_ClearChoose = 1951000023,
  BtnText_GiftGiving = 1951000024,
  ViewText_MaxLevel = 1951000011,
  ViewText_Upperlimit = 1951000012,
  ViewText_UpperlimitHint = 1951000013,
  ViewText_RewardHint = 1951000025,
  ViewText_GiftGivingCountNotEnough = 1951000026,
  ViewText_NeedFinishTaskLimit = 1951000108,
  ViewText_MaxLevelLimit = 1951000109,
  ViewText_MessageTitle = 1951000027,
  ViewText_MessageContent = 1951000028,
  ViewText_NPCGoodMood = 1951000031,
  ViewText_NPCCanReceive = 1951000032,
  ViewText_PlayerCanGiving = 1951000033,
  ViewText_NPCCanExtraReceive = 1951000034,
  ViewText_AffinityLevel = 1951000014,
  InfoText_GiftGiving = 1951000044,
  InfoText_ChangeNPC = 1951000045,
  InfoText_Leave = 1951000046
}
SMC_Common_AffinityGiftUI.AffinityItemTypeList = {23}
SMC_Common_AffinityGiftUI.AffinityStageColor = {
  [1] = _SP.UIUtil.HexToFLinearColor("#245233FF"),
  [2] = _SP.UIUtil.HexToFLinearColor("#692F9AFF"),
  [3] = _SP.UIUtil.HexToFLinearColor("#CA302EFF")
}
SMC_Common_AffinityGiftUI.TextColor = _SP.UIUtil.HexToFLinearColor("#0A0B0CFF")
return SMC_Common_AffinityGiftUI
