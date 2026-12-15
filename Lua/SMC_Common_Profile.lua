local SMC_Common_Profile = {}
local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")
SMC_Common_Profile.ChangeNameTips = {
  NameTooLong = 1011200007,
  NameNumberTooLong = 1011220073,
  InvalidWord = 1011200013,
  SensitiveWord = 1011200008,
  NameEmpty = 1011200004,
  RenameCooldownTips = 1010700209,
  UntilCanChange = 1010700210,
  Title = 1010700212,
  CancelBtn = 1010000033,
  ConfirmBtn = 1010000034,
  DialogTitle = 1010700212,
  DialogContent = 1010700211,
  DialogConfirmLabel = 1010000034,
  SameName = 1010700213,
  SameParentName = 1010700214,
  RenameCooldown = 1010700215,
  RenameSuccessToast = 1010700216,
  ParentConfirmButton = 1010701001,
  ParentTitle = 1010701002,
  ParentDialogContent = 1010701003,
  SameSelfName = 1010701004
}
SMC_Common_Profile.EditLocalizationText = {
  HeadIconSuccessToast = 1011220018,
  HeadFrameSuccessToast = 1011220019,
  TitleSuccessToast = 1011220020,
  TitleUnequipToast = 1011220017,
  DecorationSuccessToast = 1011220021,
  UnlockedHeadIconCount = 1011220022,
  UnlockedHeadFrameCount = 1011220023,
  UnlockedTitleCount = 1011220008,
  UnlockedDecorationCount = 1011220024,
  PersonalizedContent = 1011220009
}
SMC_Common_Profile.EditPreviewTitleText = {Title = 1011220025, Decoration = 1011220026}
SMC_Common_Profile.EditConfirmButtonText = {
  Use = 1690000052,
  Unequip = 1011220016,
  Locked = 1011220014,
  Equipped = 1011220015
}
SMC_Common_Profile.PlayerInfoLocalizationText = {
  PersonalProfile = 1011200019,
  Character = 1010100008,
  Motivation = 1010700051,
  DamageLevel = 1010100003,
  AddFriend = 1011200020,
  HasSendApply = 1011200087,
  EstateLevel = 1011220006,
  IntelCenterLevel = 1011220007,
  InputPlayerDecision = 1011220027,
  TempNoDecision = 1011200057,
  CopyUIDSuccessToast = 1011220054,
  OnlineIDFormat = 1011200113
}
SMC_Common_Profile.SignatureLocalizationText = {
  SignatureTooLong = 1011220028,
  SignatureNumberTooLong = 1011220073,
  Unrecognizable = 1011200015,
  SignatureSuccessToast = 1011220030
}
SMC_Common_Profile.ShareLocalizationText = {SaveSuccessToast = 1011220052, AlreadySavedToast = 1011220053}
SMC_Common_Profile.EditTabList = {
  [1] = {
    TabKey = "HeadIcon",
    Title = 1011220010,
    TableType = _SP.DataManager.DBConfig.TableType.P_HeadIconTable,
    ClassIndex = 1,
    SwitcherIndex = 0,
    RedDotType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Socialization_Profile_HeadIconTab,
    ListRedDotType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Socialization_Profile_HeadIconUnlock
  },
  [2] = {
    TabKey = "HeadFrame",
    Title = 1011220011,
    TableType = _SP.DataManager.DBConfig.TableType.P_HeadFrameTable,
    ClassIndex = 0,
    SwitcherIndex = 0,
    RedDotType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Socialization_Profile_HeadFrameTab,
    ListRedDotType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Socialization_Profile_HeadFrameUnlock
  },
  [3] = {
    TabKey = "Title",
    Title = 1011220012,
    TableType = _SP.DataManager.DBConfig.TableType.P_TitleTable,
    ClassIndex = 2,
    SwitcherIndex = 1,
    RedDotType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Socialization_Profile_TitleTab,
    ListRedDotType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Socialization_Profile_TitleUnlock
  },
  [4] = {
    TabKey = "Decoration",
    Title = 1011220013,
    TableType = _SP.DataManager.DBConfig.TableType.P_ProfileDecorationTable,
    ClassIndex = 3,
    SwitcherIndex = 2,
    RedDotType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Socialization_Profile_DecorationTab,
    ListRedDotType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Socialization_Profile_DecorationUnlock
  }
}
SMC_Common_Profile.CustomViewEntryOpacityConfig = {
  HeadIcon = {
    OverlayName = "Overlay_PlayerHead",
    Selected = {
      Normal = 1.0,
      Hover = 1.0,
      Press = 1.0
    },
    Unlocked = {
      Normal = 1.0,
      Hover = 0.75,
      Press = 0.45
    },
    Locked = {
      Normal = 0.25,
      Hover = 0.45,
      Press = 0.2
    }
  },
  HeadFrame = {
    OverlayName = "Overlay_Frame",
    Selected = {
      Normal = 1.0,
      Hover = 1.0,
      Press = 1.0
    },
    Unlocked = {
      Normal = 1.0,
      Hover = 0.75,
      Press = 0.45
    },
    Locked = {
      Normal = 0.25,
      Hover = 0.45,
      Press = 0.2
    }
  },
  Title = {
    OverlayName = "Overlay_PlayerTitle",
    Selected = {
      Normal = 1.0,
      Hover = 1.0,
      Press = 1.0
    },
    Unlocked = {
      Normal = 1.0,
      Hover = 0.75,
      Press = 0.45
    },
    Locked = {
      Normal = 0.25,
      Hover = 0.45,
      Press = 0.2
    }
  },
  Decoration = {
    OverlayName = "Overlay_Personalization",
    Selected = {
      Normal = 1.0,
      Hover = 1.0,
      Press = 1.0
    },
    Unlocked = {
      Normal = 1.0,
      Hover = 0.75,
      Press = 0.45
    },
    Locked = {
      Normal = 0.25,
      Hover = 0.45,
      Press = 0.2
    }
  }
}
SMC_Common_Profile.ProfileEditMenuAction = {
  HeadIcon = 10009,
  HeadFrame = 10014,
  Rename = 10010,
  Title = 10011,
  Introduction = 10012,
  Decoration = 10013,
  ReParentName = 10016
}
SMC_Common_Profile.ProfileMenuOptionList = {
  [ProtoCommMacroEnum.EnmFriendRelationFlag.FRIEND_RELATION_SELF] = {
    {
      Action = "HeadIcon",
      RedDotType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Socialization_Profile_HeadIconTab
    },
    {
      Action = "HeadFrame",
      RedDotType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Socialization_Profile_HeadFrameTab
    },
    {Action = "Rename"},
    {
      Action = "ReParentName"
    },
    {
      Action = "Title",
      RedDotType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Socialization_Profile_TitleTab
    },
    {
      Action = "Introduction",
      WidgetName = "UMG_Profile_PersonalSignature_Popup"
    },
    {
      Action = "Decoration",
      RedDotType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Socialization_Profile_DecorationTab
    },
    {Action = "ViewPSCard"}
  },
  [ProtoCommMacroEnum.EnmFriendRelationFlag.FRIEND_RELATION_FRIEND] = {
    {Action = "Chat"},
    {Action = "EditRemark"},
    {
      Action = "AddBlacklist"
    },
    {Action = "Report"},
    {Action = "ViewPSCard"},
    {
      Action = "RemoveFriend"
    }
  },
  [ProtoCommMacroEnum.EnmFriendRelationFlag.FRIEND_RELATION_NONE] = {
    {
      Action = "AddBlacklist"
    },
    {Action = "Report"},
    {Action = "ViewPSCard"}
  }
}
SMC_Common_Profile.RightBottomButtonList = {
  {
    Action = "EditDecoration",
    Name = "\228\191\174\230\148\185\229\144\141\231\137\135\232\163\133\233\165\176",
    IconPath = "/Game/UI/Common/Atlas/Icon/SocializationUI/T_SocializationUI_Icon_ChangeProfileBg.T_SocializationUI_Icon_ChangeProfileBg",
    RedDotType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Socialization_Profile_DecorationTab
  },
  {
    Action = "HideUI",
    Name = "\233\154\144\232\151\143UI",
    IconPath = "/Game/UI/Common/Atlas/Sprites/Common/Icon/M/T_Common_Icon_M_Hide.T_Common_Icon_M_Hide"
  },
  {
    Action = "Share",
    Name = "\229\136\134\228\186\171",
    IconPath = "/Game/UI/Common/Atlas/Sprites/Common/Icon/S/T_Common_Icon_S_Share.T_Common_Icon_S_Share"
  },
  {
    Action = "SocialSetting",
    Name = "\231\164\190\228\186\164\232\174\190\231\189\174",
    IconPath = "/Game/UI/Common/Atlas/Sprites/Common/Icon/S/T_Common_Icon_S_Setting.T_Common_Icon_S_Setting"
  }
}
SMC_Common_Profile.CharacterSortID = {Level = 1, Quality = 2}
SMC_Common_Profile.CharacterListSortOptionList = {
  {
    ID = SMC_Common_Profile.CharacterSortID.Level,
    Name = 1011220041
  },
  {
    ID = SMC_Common_Profile.CharacterSortID.Quality,
    Name = 1011220042
  }
}
SMC_Common_Profile.CharacterSortOrder = {Asc = 1, Desc = 2}
SMC_Common_Profile.SettingsJumpID = 11604
SMC_Common_Profile.ProfileEditUISystemType = 314
SMC_Common_Profile.WidgetPanelList = {
  {
    WidgetName = "UMG_Profile_ChangeName",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Profile/Popup/UMG_Profile_ChangeName.UMG_Profile_ChangeName_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_Profile/Controller/c_UMG_Profile_ChangeName",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.RenameUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_Profile_PlayerInfo",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Profile/Main/UMG_Profile_PlayerInfo.UMG_Profile_PlayerInfo_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Profile/Controller/c_UMG_Profile_PlayerInfo",
    InputBindingList = {
      {
        LogicKey = "LK_None",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_Profile_PlayerIShare",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Profile/Main/UMG_Profile_PlayerIShare.UMG_Profile_PlayerIShare_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_Profile/Controller/c_UMG_Profile_PlayerIShare",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_Profile_PlayerMain",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Profile/Main/UMG_Profile_PlayerMain.UMG_Profile_PlayerMain_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Profile/Controller/c_UMG_Profile_PlayerMain",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ProfileUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    InputBindingList = {
      {
        LogicKey = "LK_None",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_Profile_EditPreview",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Profile/Main/UMG_Profile_EditPreview.UMG_Profile_EditPreview_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Profile/Controller/c_UMG_Profile_EditPreview",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ProfilePreviewUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_Profile_ChangeDisplay",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Profile/Main/UMG_Profile_ChangeDisplay.UMG_Profile_ChangeDisplay_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_Profile/Controller/c_UMG_Profile_ChangeDisplay",
    InputBindingList = {
      {
        LogicKey = "LK_Key_Escape",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_Profile_Personalized_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Profile/Popup/UMG_Profile_Personalized_Popup.UMG_Profile_Personalized_Popup_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_Profile/Controller/c_UMG_Profile_Personalized_Popup",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ProfileEditUI,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_LT",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_RT",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    },
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_Profile_PersonalSignature_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Profile/Popup/UMG_Profile_PersonalSignature_Popup.UMG_Profile_PersonalSignature_Popup_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_Profile/Controller/c_UMG_Profile_PersonalSignature_Popup",
    InputBindingList = {
      {
        LogicKey = "LK_Key_Escape",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_Friend_NotePopup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Friend/Popup/UMG_Friend_NotePopup.UMG_Friend_NotePopup_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Friend/Controller/c_UMG_Friend_NotePopup",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_Friend_ReportMain",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Friend/Main/UMG_Friend_ReportMain.UMG_Friend_ReportMain_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Friend/Controller/c_UMG_Friend_ReportMain",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_Friend_ReportChat_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Friend/Popup/UMG_Friend_ReportChat_Popup.UMG_Friend_ReportChat_Popup_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Friend/Controller/c_UMG_Friend_ReportChat_Popup"
  }
}
return SMC_Common_Profile
