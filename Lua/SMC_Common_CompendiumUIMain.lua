local SMC_Common_CompendiumUIMain = {}
SMC_Common_CompendiumUIMain.WidgetPanelList = {
  {
    WidgetName = "UMG_CompendiumUI_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CompendiumUI/UMG_CompendiumUI_Main.UMG_CompendiumUI_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CompendiumUI/SubModule_CompendiumUIMain/Controller/c_UMG_CompendiumUI_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.CompendiumUIMain,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
SMC_Common_CompendiumUIMain.EntranceWidgetList = {
  WidgetList = {
    "Entrance_Equipment",
    "Entrance_Information",
    "Entrance_Book"
  },
  TxtNum = "Txt_Num",
  TxtTitle = "Txt_Title",
  ImgEntrance = "Img_Entrance"
}
SMC_Common_CompendiumUIMain.SystemTypeList = {
  [_SP.DataManager.DataEnumTypeConfig.CompendiumType.Equipment] = _SP.SystemFunctionController.Config.SystemFunctionType.CompendiumUIEquipment,
  [_SP.DataManager.DataEnumTypeConfig.CompendiumType.Book] = _SP.SystemFunctionController.Config.SystemFunctionType.CompendiumUIBook,
  [_SP.DataManager.DataEnumTypeConfig.CompendiumType.Observation] = _SP.SystemFunctionController.Config.SystemFunctionType.CompendiumUIInformation,
  [_SP.DataManager.DataEnumTypeConfig.CompendiumType.Gossip] = _SP.SystemFunctionController.Config.SystemFunctionType.CompendiumUIGossip
}
SMC_Common_CompendiumUIMain.CompendiumState = {Lock = 1, UnLock = 2}
SMC_Common_CompendiumUIMain[_SP.DataManager.DBConfig.TableType.P_CompendiumTypeTable] = {
  {
    ID = 101,
    CompendiumType = _SP.DataManager.DataEnumTypeConfig.CompendiumType.Equipment,
    Name = "\232\163\133\229\164\135\229\155\190\233\137\180",
    Icon = "/Game/UI/Common/Atlas/Icon/CompendiumUI/T_CompendiumUI_Equipment.T_CompendiumUI_Equipment",
    Order = 1
  },
  {
    ID = 102,
    CompendiumType = _SP.DataManager.DataEnumTypeConfig.CompendiumType.Book,
    Name = "\228\185\166\231\177\141\229\155\190\233\137\180",
    Icon = "/Game/UI/Common/Atlas/Icon/CompendiumUI/T_CompendiumUI_Book.T_CompendiumUI_Book",
    Order = 2
  },
  {
    ID = 103,
    CompendiumType = _SP.DataManager.DataEnumTypeConfig.CompendiumType.Observation,
    Name = "\228\191\161\230\129\175\229\155\190\233\137\180",
    Icon = "/Game/UI/Common/Atlas/Icon/CompendiumUI/T_CompendiumUI_Information.T_CompendiumUI_Information",
    Order = 3
  }
}
SMC_Common_CompendiumUIMain[_SP.DataManager.DBConfig.TableType.P_CompendiumContentTable] = {
  {
    ID = 10101,
    CompendiumTypeId = 101,
    Order = 1,
    ContentType = _SP.DataManager.DataEnumTypeConfig.CompendiumType.Equipment,
    ContentParam = {
      1501,
      1502,
      1503
    }
  },
  {
    ID = 10102,
    CompendiumTypeId = 101,
    Order = 2,
    ContentType = _SP.DataManager.DataEnumTypeConfig.CompendiumType.Equipment,
    ContentParam = {
      1601,
      1602,
      1603
    }
  },
  {
    ID = 10103,
    CompendiumTypeId = 101,
    Order = 3,
    ContentType = _SP.DataManager.DataEnumTypeConfig.CompendiumType.Equipment,
    ContentParam = {
      1701,
      1602,
      1603
    }
  },
  {
    ID = 20101,
    CompendiumTypeId = 102,
    Order = 1,
    ContentType = _SP.DataManager.DataEnumTypeConfig.CompendiumType.Book,
    ContentParam = {
      1801,
      1802,
      1803
    }
  },
  {
    ID = 20102,
    CompendiumTypeId = 102,
    Order = 1,
    ContentType = _SP.DataManager.DataEnumTypeConfig.CompendiumType.Book,
    ContentParam = {
      1901,
      1902,
      1903
    }
  },
  {
    ID = 20103,
    CompendiumTypeId = 102,
    Order = 1,
    ContentType = _SP.DataManager.DataEnumTypeConfig.CompendiumType.Book,
    ContentParam = {
      2001,
      2002,
      2003
    }
  },
  {
    ID = 30101,
    CompendiumTypeId = 103,
    Order = 1,
    ContentType = _SP.DataManager.DataEnumTypeConfig.CompendiumType.Observation,
    ContentParam = {
      2101,
      2102,
      2103
    }
  },
  {
    ID = 30102,
    CompendiumTypeId = 103,
    Order = 1,
    ContentType = _SP.DataManager.DataEnumTypeConfig.CompendiumType.Observation,
    ContentParam = {
      2201,
      2202,
      2203
    }
  },
  {
    ID = 30103,
    CompendiumTypeId = 103,
    Order = 1,
    ContentType = _SP.DataManager.DataEnumTypeConfig.CompendiumType.Observation,
    ContentParam = {
      2301,
      2302,
      2303
    }
  },
  {
    ID = 30104,
    CompendiumTypeId = 103,
    Order = 1,
    ContentType = _SP.DataManager.DataEnumTypeConfig.CompendiumType.Observation,
    ContentParam = {
      2401,
      2402,
      2403
    }
  },
  {
    ID = 30105,
    CompendiumTypeId = 103,
    Order = 1,
    ContentType = _SP.DataManager.DataEnumTypeConfig.CompendiumType.Observation,
    ContentParam = {
      2501,
      2502,
      2503
    }
  }
}
SMC_Common_CompendiumUIMain.DebugFlag = false
return SMC_Common_CompendiumUIMain
