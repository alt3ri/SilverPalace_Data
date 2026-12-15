local SMC_Common_GlobalFloatingPrompt = {}
SMC_Common_GlobalFloatingPrompt.WidgetPanelList = {
  {
    WidgetName = "UMG_GFP_SuspensionPrompt",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GlobalFloatingPrompt/UMG_GFP_SuspensionPrompt.UMG_GFP_SuspensionPrompt_C",
    ZOrder = 100,
    LuaFile = "Module/CommonSubModule/SubModule_GlobalFloatingPrompt/Controller/FloatingWindow/c_UMG_GFP_SuspensionPrompt",
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_B",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Key_Escape",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_GFP_FloatingDescTip",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GlobalFloatingPrompt/UMG_GFP_FloatingDescTip.UMG_GFP_FloatingDescTip_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_GlobalFloatingPrompt/Controller/FloatingDescTip/c_UMG_GFP_FloatingDescTip"
  }
}
SMC_Common_GlobalFloatingPrompt.CommonDescTipItemType = {
  Gem = 0,
  Bless = 1,
  Relic = 2
}
return SMC_Common_GlobalFloatingPrompt
