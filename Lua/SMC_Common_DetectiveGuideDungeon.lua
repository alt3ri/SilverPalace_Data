local SMC_Common_DetectiveGuideDungeon = {}
SMC_Common_DetectiveGuideDungeon.WidgetPanelList = {
  {
    WidgetName = "UMG_DetectiveGuideUI_DungeonPanel",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_DetectiveGuideUI/Common/UMG_DetectiveGuideUI_Common_List_V2.UMG_DetectiveGuideUI_Common_List_V2_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_DetectiveGuideDungeon/Controller/c_UMG_DetectiveGuideUI_DungeonPanel_V2",
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_Menu",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_View",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  }
}
SMC_Common_DetectiveGuideDungeon.EntryControllerLuaPath = {
  Material = "Module/CommonSubModule/SubModule_DetectiveGuideDungeon/Controller/EntryController/lt_DGD_EntryController_Dungeon_Material",
  Monster = "Module/CommonSubModule/SubModule_DetectiveGuideDungeon/Controller/EntryController/lt_DGD_EntryController_Dungeon_Monster"
}
SMC_Common_DetectiveGuideDungeon.CharacterGuideBookMaterialGroupText = {
  [_SP.DataManager.DataEnumTypeConfig.CharacterGuideBookMaterialGroup.Common] = 1010900162,
  [_SP.DataManager.DataEnumTypeConfig.CharacterGuideBookMaterialGroup.Level] = 1010900163,
  [_SP.DataManager.DataEnumTypeConfig.CharacterGuideBookMaterialGroup.Talent] = 1010900164
}
return SMC_Common_DetectiveGuideDungeon
