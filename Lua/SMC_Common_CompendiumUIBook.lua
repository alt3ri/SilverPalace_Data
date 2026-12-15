local SMC_Common_CompendiumUIBook = {}
SMC_Common_CompendiumUIBook.WidgetPanelList = {
  {
    WidgetName = "UMG_CompendiumUI_Book",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CompendiumUI/UMG_CompendiumUI_Book.UMG_CompendiumUI_Book_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CompendiumUI/SubModule_CompendiumUIBook/Controller/c_UMG_CompendiumUI_Book",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.CompendiumUIBook,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
SMC_Common_CompendiumUIBook.ECompendiumUnlockType = {
  Lock = 1,
  Collecting = 2,
  Unlock = 3
}
SMC_Common_CompendiumUIBook.TextPositionMap = {
  [_SP.DataManager.DataEnumTypeConfig.BookTextPosition.Title] = "Title",
  [_SP.DataManager.DataEnumTypeConfig.BookTextPosition.Author1] = "Author1",
  [_SP.DataManager.DataEnumTypeConfig.BookTextPosition.Author2] = "Author2",
  [_SP.DataManager.DataEnumTypeConfig.BookTextPosition.Content1] = "Content1",
  [_SP.DataManager.DataEnumTypeConfig.BookTextPosition.Content2] = "Content2",
  [_SP.DataManager.DataEnumTypeConfig.BookTextPosition.Content3] = "Content3",
  [_SP.DataManager.DataEnumTypeConfig.BookTextPosition.Content4] = "Content4",
  [_SP.DataManager.DataEnumTypeConfig.BookTextPosition.Content5] = "Content5",
  [_SP.DataManager.DataEnumTypeConfig.BookTextPosition.Content6] = "Content6"
}
SMC_Common_CompendiumUIBook.SystemTypeList = {
  [_SP.DataManager.DataEnumTypeConfig.CompendiumType.Equipment] = _SP.SystemFunctionController.Config.SystemFunctionType.CompendiumUIEquipment,
  [_SP.DataManager.DataEnumTypeConfig.CompendiumType.Book] = _SP.SystemFunctionController.Config.SystemFunctionType.CompendiumUIBook,
  [_SP.DataManager.DataEnumTypeConfig.CompendiumType.Observation] = _SP.SystemFunctionController.Config.SystemFunctionType.CompendiumUIInformation
}
return SMC_Common_CompendiumUIBook
