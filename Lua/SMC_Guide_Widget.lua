local SMC_Guide_Widget = {}
SMC_Guide_Widget.HighlightAreaInfoList = {
  SmallMap = {
    ModuleName = "SmallMapSubModule",
    WidgetName = "UMG_MiniMap",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "Button_MiniMap"
      }
    }
  },
  Battle_SkillCharacter = {
    ModuleName = "UISkillButton",
    WidgetName = "UMG_SkillCharacter",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "Decorative_layer"
      }
    }
  },
  UIController_MainHeadList = {
    ModuleName = "CommonUISubModule",
    WidgetName = "UMG_MainHeadList",
    SubWidgetNameList = {}
  },
  BuffShop_Main_Item13 = {
    ModuleName = "BuffShopUIModule",
    WidgetName = "UMG_Main_BuffShopUI",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "UMG_BuffShopUI_LeftPanel"
      },
      [2] = {
        SubWidgetName = "UniFallView",
        UniFallViewIndex = 12
      }
    }
  },
  BuffShop_Main_Buy = {
    ModuleName = "BuffShopUIModule",
    WidgetName = "UMG_Main_BuffShopUI",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "UMG_SatietyShopUI_Panel"
      },
      [2] = {
        SubWidgetName = "CommonButtonBuy"
      }
    }
  },
  Popup_Dialog_Confirm = {
    ModuleName = "Popup",
    WidgetName = "UMG_Popup_Dialog",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "CommonPopup"
      },
      [2] = {
        SubWidgetName = "Button_Confirm"
      }
    }
  },
  UIController_ReactorWidget = {
    ModuleName = "CommonUISubModule",
    WidgetName = "UMG_ReactorWidget",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "Overlay_Highlight"
      }
    }
  },
  UIController_TaskNavButton = {
    ModuleName = "TaskNavModule",
    WidgetName = "UMG_TaskDisplay_area",
    SubWidgetNameList = {
      [1] = {SubWidgetName = "RTB_NavTip"}
    }
  },
  FindCharacterInAffinitySetupAvatarList = {
    ModuleName = "AffinityMainUI",
    WidgetName = "UMG_AffinityUI_SetUp",
    SubWidgetSearchFunction = {
      FuncName = "FindCharacterInAffinitySetupAvatarList",
      ParamType = "Dynamic"
    }
  },
  FindInteractingObjectInMultiList = {
    ModuleName = "InteractingObjectSubModule",
    WidgetName = "UMG_BigWorld_InteractingObject_MultiList",
    SubWidgetSearchFunction = {
      FuncName = "FindInteractingObjectInMultiList",
      ParamType = "Dynamic"
    }
  },
  FindFloorInAffinitySetupTabList = {
    ModuleName = "AffinityMainUI",
    WidgetName = "UMG_AffinityUI_SetUp",
    SubWidgetSearchFunction = {
      FuncName = "FindFloorInAffinitySetupTabList",
      ParamType = "Dynamic"
    }
  },
  FindCharacterInAffinityMainAvatarList = {
    ModuleName = "AffinityMainUI",
    WidgetName = "UMG_AffinityUI_MainUI",
    SubWidgetSearchFunction = {
      FuncName = "FindCharacterInAffinityMainAvatarList",
      ParamType = "Dynamic"
    }
  },
  FindAffinityAnimationInList = {
    ModuleName = "AffinityInteractionUI",
    WidgetName = "UMG_AffinityUI_Action_Panel",
    SubWidgetSearchFunction = {
      FuncName = "FindAffinityAnimationInList",
      ParamType = "Dynamic"
    }
  },
  FindCaseBoardWidgetInMain = {
    ModuleName = "CaseUIModule",
    WidgetName = "UMG_CaseBoardNew_Main",
    SubWidgetSearchFunction = {
      FuncName = "FindCaseBoardWidgetInMain",
      ParamType = "Dynamic"
    }
  },
  FindClueInBoard = {
    ModuleName = "CaseUIModule",
    WidgetName = "UMG_ClueBoardNew_Panel",
    SubWidgetSearchFunction = {
      FuncName = "FindClueInBoard",
      ParamType = "Dynamic"
    }
  },
  FindClueDragWidgetInListView = {
    ModuleName = "CaseUIModule",
    WidgetName = "UMG_ClueBoardNew_ClueBase",
    SubWidgetSearchFunction = {
      FuncName = "FindClueDragWidgetInListView",
      ParamType = "Dynamic"
    }
  },
  FindAndSelectClueInListView = {
    ModuleName = "CaseUIModule",
    WidgetName = "UMG_ClueBoardNew_ClueBase",
    SubWidgetSearchFunction = {
      FuncName = "FindAndSelectClueInListView",
      ParamType = "Dynamic"
    }
  },
  BuffShop_Main_Item1 = {
    ModuleName = "BuffShopUIModule",
    WidgetName = "UMG_Main_BuffShopUI",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "UMG_BuffShopUI_LeftPanel"
      },
      [2] = {
        SubWidgetName = "UniFallView",
        UniFallViewIndex = 0
      }
    }
  },
  UIController_Operation = {
    ModuleName = "CommonUISubModule",
    WidgetName = "UMG_Common_Operation",
    SubWidgetNameList = {}
  },
  OperationTip_Absorb = {
    ModuleName = "CommonUISubModule",
    WidgetName = "UMG_Common_Operation",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "UMG_CommonActionEntry_Operation2"
      }
    }
  },
  DungeonGuide_Step1 = {
    ModuleName = "CommonUISubModule",
    WidgetName = "UMG_ActivityButtonList",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByJumpID",
      Param = 10103
    }
  },
  DungeonGuide_Step2 = {
    ModuleName = "DetectiveGuideUIModule",
    WidgetName = "UMG_DetectiveGuide",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByType",
      Param = 2
    },
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "PageSwitcherBtn"
      }
    }
  },
  DungeonGuide_Step4 = {
    ModuleName = "DetectiveGuideUIModule",
    WidgetName = "UMG_DetectiveGuideUI_Dungeon",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "DungeonsListLeft"
      }
    }
  },
  DungeonGuide_Step5 = {
    ModuleName = "DetectiveGuideUIModule",
    WidgetName = "UMG_DetectiveGuideUI_Dungeon",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "DungeonsListRight_A",
        UniFallViewIndex = 0
      },
      [2] = {SubWidgetName = "BtnGo"}
    }
  },
  BattleGuide_Step1 = {
    ModuleName = "UISkillButton",
    WidgetName = "UMG_SkillCharacter",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "VerticalBox_Sprint"
      }
    }
  },
  BattleGuide_Step2 = {
    ModuleName = "UISkillButton",
    WidgetName = "UMG_SkillCharacter",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "VerticalBox_Execute"
      }
    }
  },
  BattleGuide_Step3 = {
    ModuleName = "CommonUISubModule",
    WidgetName = "UMG_ReactorWidget",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "Overlay_Highlight"
      }
    }
  },
  BattleGuide_Step4 = {
    ModuleName = "CommonUISubModule",
    WidgetName = "UMG_MainHeadList",
    SubWidgetNameList = {}
  },
  BattleGuide_Step5 = {
    ModuleName = "UISkillButton",
    WidgetName = "UMG_SkillCharacter",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "UMG_Skills_FinishingMove"
      }
    }
  },
  BattleGuide_Step6 = {
    ModuleName = "UISkillButton",
    WidgetName = "UMG_SkillCharacter",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "UMG_Locking"
      }
    }
  },
  BattleGuide_Step7 = {
    ModuleName = "BossHealthBarUI",
    WidgetName = "UMG_Boss_HealthWidget",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "Overlay_Damage"
      }
    }
  },
  BattleGuide_Step8 = {
    ModuleName = "BossHealthBarUI",
    WidgetName = "UMG_Boss_HealthWidget",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "Overlay_HighlightStun"
      }
    }
  },
  BattleGuide_Step9 = {
    ModuleName = "CommonUISubModule",
    WidgetName = "UMG_MainUIController",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "B5_PlayerEnergy"
      }
    }
  },
  BattleGuide_Step10 = {
    ModuleName = "CommonUISubModule",
    WidgetName = "UMG_ReactorWidget",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "CanvasPanel_Bean"
      }
    }
  },
  BattleGuide_Step11 = {
    ModuleName = "UISkillButton",
    WidgetName = "UMG_SkillCharacter",
    SubWidgetNameList = {
      [1] = {SubWidgetName = "Btn_SKill"}
    }
  },
  BattleGuide_Step12 = {
    ModuleName = "UISkillButton",
    WidgetName = "UMG_SkillCharacter",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "Btn_Ultimate"
      }
    }
  },
  BattleGuide_Step13 = {
    ModuleName = "BattleDynamicUI",
    WidgetName = "UMG_ExecutionMark",
    ModuleFunction = {
      FuncName = "GetCurrentCanExecuteExecutionWidget",
      Param = ""
    },
    SubWidgetNameList = {
      [1] = {SubWidgetName = "Execution"}
    }
  },
  BattleGuide_Step14 = {
    ModuleName = "UISkillButton",
    WidgetName = "UMG_SkillCharacter"
  },
  BattleGuide_Step15 = {
    ModuleName = "UISkillButton",
    WidgetName = "UMG_SkillCharacter"
  },
  BattleGuide_Step16 = {
    ModuleName = "UISkillButton",
    WidgetName = "UMG_SkillCharacter"
  },
  BattleGuide_Step17 = {
    ModuleName = "UISkillButton",
    WidgetName = "UMG_SkillCharacter"
  },
  BattleGuide_Step18 = {
    ModuleName = "CommonUISubModule",
    WidgetName = "UMG_MainHeadList"
  },
  GemGuide_Step1 = {
    ModuleName = "CommonUISubModule",
    WidgetName = "UMG_ActivityButtonList",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByJumpID",
      Param = 11501
    }
  },
  GemGuide_Step2 = {
    ModuleName = "TeamModule",
    WidgetName = "UMG_Team_Main",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "Button_Jeweled"
      }
    }
  },
  GemGuide_Step3 = {
    ModuleName = "GemModule",
    WidgetName = "UMG_Gem_Equip_CharacterList_List",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByCharacterID",
      Param = 1001
    },
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "UniFallView_SlotList",
        UniFallViewIndex = 0
      },
      [2] = {
        SubWidgetName = "Button_Click"
      }
    }
  },
  GemGuide_Step4 = {
    ModuleName = "GemModule",
    WidgetName = "UMG_Gem_Equip_SelecteGem",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "UniFallView_JeweledList",
        UniFallViewIndex = 0
      }
    }
  },
  GemGuide_Step5 = {
    ModuleName = "GemModule",
    WidgetName = "UMG_Gem_Equip_GemInfo",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "UMG_Common_Button_Equip"
      }
    }
  },
  TeamGuide_Step1 = {
    ModuleName = "CommonUISubModule",
    WidgetName = "UMG_ActivityButtonList",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByJumpID",
      Param = 11501
    }
  },
  TeamGuide_Step2 = {
    ModuleName = "TeamModule",
    WidgetName = "UMG_Team_MainPanel",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "UMGTeamAddRolesBtn_2"
      }
    }
  },
  TeamGuide_Step3 = {
    ModuleName = "TeamModule",
    WidgetName = "UMG_Team_SelectPanel",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByCharacterID",
      Param = 1006
    },
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "Button_Click"
      }
    }
  },
  TeamGuide_Step4 = {
    ModuleName = "TeamModule",
    WidgetName = "UMG_Team_SelectPanel",
    SubWidgetNameList = {
      [1] = {SubWidgetName = "Btn_Join"}
    }
  },
  CreatureGuide_Step1 = {
    ModuleName = "WantedPosterRandomReward",
    WidgetName = "UMG_WP_WPRR_Creature",
    SubWidgetNameList = {
      [1] = {SubWidgetName = "Card_1"},
      [2] = {
        SubWidgetName = "Button_Click"
      }
    }
  },
  CreatureGuide_Step2 = {
    ModuleName = "WantedPosterRandomReward",
    WidgetName = "UMG_WP_WPRR_Creature",
    SubWidgetNameList = {
      [1] = {SubWidgetName = "Btn_Select"},
      [2] = {SubWidgetName = "Btn"}
    }
  },
  CreatureLevelGuide_Step1 = {
    ModuleName = "WantedPosterRandomReward",
    WidgetName = "UMG_WP_WPRR_Creature",
    SubWidgetNameList = {
      [1] = {SubWidgetName = "Card_1"},
      [2] = {
        SubWidgetName = "Button_Click"
      }
    }
  },
  CreatureLevelGuide_Step2 = {
    ModuleName = "WantedPosterRandomReward",
    WidgetName = "UMG_WP_WPRR_Creature",
    SubWidgetNameList = {
      [1] = {SubWidgetName = "Btn_Select"},
      [2] = {SubWidgetName = "Btn"}
    }
  },
  BlessingGuide_Step1 = {
    ModuleName = "WantedPosterRandomReward",
    WidgetName = "UMG_WP_WPRR_Bless",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "UniFallView_Bless",
        UniFallViewIndex = 0
      },
      [2] = {
        SubWidgetName = "Button_Click"
      }
    }
  },
  BlessingGuide_Step2 = {
    ModuleName = "WantedPosterRandomReward",
    WidgetName = "UMG_WP_WPRR_MainPanel",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "UMG_Confirm"
      },
      [2] = {SubWidgetName = "Btn"}
    }
  },
  BondGuide_Step1 = {
    ModuleName = "WantedPosterRandomReward",
    WidgetName = "UMG_WP_WPRR_Bless",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "UniFallView_Bless",
        UniFallViewIndex = 0
      },
      [2] = {
        SubWidgetName = "Button_Click"
      }
    }
  },
  BondGuide_Step2 = {
    ModuleName = "WantedPosterRandomReward",
    WidgetName = "UMG_WP_WPRR_Bless",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "UMG_BondPanel"
      },
      [2] = {
        SubWidgetName = "Guide_HighLight_Button"
      }
    }
  },
  BondGuide_Step3 = {
    ModuleName = "WantedPosterRandomReward",
    WidgetName = "UMG_WP_WPRR_MainPanel",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "UMG_Confirm"
      },
      [2] = {SubWidgetName = "Btn"}
    }
  },
  RelicGuide_Step1 = {
    ModuleName = "WantedPosterRandomReward",
    WidgetName = "UMG_WP_WPRR_Relic",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "UniFallView_Relic",
        UniFallViewIndex = 0
      },
      [2] = {
        SubWidgetName = "Button_Click"
      }
    }
  },
  RelicGuide_Step2 = {
    ModuleName = "WantedPosterRandomReward",
    WidgetName = "UMG_WP_WPRR_MainPanel",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "UMG_Confirm"
      },
      [2] = {SubWidgetName = "Btn"}
    }
  },
  WantedPosterGuide_Step1 = {
    ModuleName = "CommonUISubModule",
    WidgetName = "UMG_ActivityButtonList",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByJumpID",
      Param = 10103
    }
  },
  WantedPosterGuide_Step2 = {
    ModuleName = "DetectiveGuideUIModule",
    WidgetName = "UMG_DetectiveGuide",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByType",
      Param = 3
    },
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "PageSwitcherBtn"
      }
    }
  },
  WantedPosterGuide_Step3 = {
    ModuleName = "DetectiveGuideUIModule",
    WidgetName = "UMG_DetectiveGuide_WantedPoster",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "UMG_BtnJump"
      },
      [2] = {SubWidgetName = "Btn"}
    }
  },
  WantedPosterGuide_Step4 = {
    ModuleName = "WantedPosterEnterUI",
    WidgetName = "UMG_BW_WPUI_Content",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "List_TabBtn",
        UniFallViewIndex = 0
      },
      [2] = {SubWidgetName = "Btn"}
    }
  },
  WantedPosterGuide_Step5 = {
    ModuleName = "WantedPosterEnterUI",
    WidgetName = "UMG_BW_WPUI_Content",
    SubWidgetNameList = {
      [1] = {SubWidgetName = "Btn_Start"}
    }
  },
  AbyssDungeonGuide_Step1 = {
    ModuleName = "CommonUISubModule",
    WidgetName = "UMG_ActivityButtonList",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByJumpID",
      Param = 10103
    }
  },
  AbyssDungeonGuide_Step2 = {
    ModuleName = "DetectiveGuideUIModule",
    WidgetName = "UMG_DetectiveGuide",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByType",
      Param = 2
    },
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "PageSwitcherBtn"
      }
    }
  },
  AbyssDungeonGuide_Step3 = {
    ModuleName = "DetectiveGuideUIModule",
    WidgetName = "UMG_DetectiveGuideUI_Dungeon",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByDungeonType",
      Param = 3
    }
  },
  AbyssDungeonGuide_Step4 = {
    ModuleName = "DetectiveGuideUIModule",
    WidgetName = "UMG_DetectiveGuideUI_Dungeon",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "DungeonsListRight_A",
        UniFallViewIndex = 0
      },
      [2] = {SubWidgetName = "BtnGo"}
    }
  },
  AbyssDungeonGuide_Step5 = {
    ModuleName = "DungeonUIModule",
    WidgetName = "UMG_DungeonsLevelSelect",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "PanelLeft_PC"
      },
      [2] = {
        SubWidgetName = "UniFallView",
        UniFallViewIndex = 0
      }
    }
  },
  AbyssDungeonGuide_Step6 = {
    ModuleName = "DungeonUIModule",
    WidgetName = "UMG_DungeonsLevelSelect",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "PanelRight_PC"
      },
      [2] = {
        SubWidgetName = "UMG_BtnChallenge"
      }
    }
  },
  AbyssDungeonGuide_Step7 = {
    ModuleName = "DetectiveGuideDailyActivity",
    WidgetName = "UMG_DetectiveGuide_DailyActive_Main",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByWidgetIndex",
      Param = 1
    }
  },
  AbyssDungeonGuide_Step8 = {
    ModuleName = "DetectiveGuideGameStage",
    WidgetName = "UMG_DetectiveGuide_GameStage",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByWidgetIndex",
      Param = 1
    }
  },
  BookGuide_Step1 = {
    ModuleName = "CommonUISubModule",
    WidgetName = "UMG_ActivityButtonList_Left",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByJumpID",
      Param = 11903
    }
  },
  BookGuide_Step2 = {
    ModuleName = "TutorialUI",
    WidgetName = "UMG_Tutorial_Main",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "List_Tutorial",
        UniFallViewIndex = 0
      },
      [2] = {
        SubWidgetName = "Btn_Tutorial"
      }
    }
  },
  CharacterLevelGuide_Step1 = {
    ModuleName = "CommonUISubModule",
    WidgetName = "UMG_ActivityButtonList",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByJumpID",
      Param = 11201
    }
  },
  CharacterLevelGuide_Step2 = {
    ModuleName = "CharacterShow",
    WidgetName = "UMG_Character_HeadList",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByCharacterID",
      Param = 1001
    }
  },
  CharacterLevelGuide_Step3 = {
    ModuleName = "CharacterShow",
    WidgetName = "UMG_Character_Personality",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "UMG_Common_Button_LevelUp"
      }
    }
  },
  CharacterLevelGuide_Step4 = {
    ModuleName = "CharacterShow",
    WidgetName = "UMG_Character_LevelUp",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByMaterialID",
      Param = 11201003
    },
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "UMG_ItemIcon_Mid_2K"
      },
      [2] = {
        SubWidgetName = "Button_OnSele"
      }
    }
  },
  CharacterLevelGuide_Step5 = {
    ModuleName = "CharacterShow",
    WidgetName = "UMG_Character_LevelUp",
    SubWidgetNameList = {
      [1] = {SubWidgetName = "Btn_Item"},
      [2] = {SubWidgetName = "Btn_Normal"}
    }
  },
  RankUpGuide_Step1 = {
    ModuleName = "CommonUISubModule",
    WidgetName = "UMG_ActivityButtonList",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByJumpID",
      Param = 11201
    }
  },
  RankUpGuide_Step2 = {
    ModuleName = "CharacterShow",
    WidgetName = "UMG_Character_HeadList",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByCharacterID",
      Param = 1001
    }
  },
  RankUpGuide_Step3 = {
    ModuleName = "CharacterShow",
    WidgetName = "UMG_Character_Personality",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "UMG_Common_Button_LevelUp"
      }
    }
  },
  RankUpGuide_Step4 = {
    ModuleName = "CharacterShow",
    WidgetName = "UMG_Character_LevelUp",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByMaterialID",
      Param = 11201003
    },
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "UMG_ItemIcon_Mid_2K"
      },
      [2] = {
        SubWidgetName = "Button_OnSele"
      }
    }
  },
  RankUpGuide_Step5 = {
    ModuleName = "CharacterShow",
    WidgetName = "UMG_Character_LevelUp",
    SubWidgetNameList = {
      [1] = {SubWidgetName = "Btn_Item"}
    }
  },
  CharacterSkillGuide_Step1 = {
    ModuleName = "CommonUISubModule",
    WidgetName = "UMG_ActivityButtonList",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByJumpID",
      Param = 11201
    }
  },
  CharacterSkillGuide_Step2 = {
    ModuleName = "CharacterShow",
    WidgetName = "UMG_Character_Main",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "UMG_Character_TabList_213"
      },
      [2] = {
        SubWidgetName = "Tab_Button_Ability"
      }
    }
  },
  CharacterSkillGuide_Step3 = {
    ModuleName = "CharacterShow",
    WidgetName = "UMG_Character_HeadList",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByCharacterID",
      Param = 1001
    }
  },
  CharacterSkillGuide_Step4 = {
    ModuleName = "CharacterShow",
    WidgetName = "UMG_Character_Skill",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "UMG_Common_Button_TalentTree"
      }
    }
  },
  CharacterSkillGuide_Step5 = {
    ModuleName = "CharacterShow",
    WidgetName = "UMG_Character_TalentTree_Skill",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "UMG_Character_TalentlTree_Item_0"
      },
      [2] = {
        SubWidgetName = "Btn_ClickArea"
      }
    }
  },
  CharacterSkillGuide_Step6 = {
    ModuleName = "CharacterShow",
    WidgetName = "UMG_Character_TalentlTree_Bottom",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "UMG_Common_Button_Activate"
      },
      [2] = {
        SubWidgetName = "Guide_HighLight_Button"
      }
    }
  },
  CharacterEquipGuide_Step1 = {
    ModuleName = "CommonUISubModule",
    WidgetName = "UMG_ActivityButtonList",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByJumpID",
      Param = 11201
    }
  },
  CharacterEquipGuide_Step2 = {
    ModuleName = "CharacterTraining",
    WidgetName = "UMG_CharacterShow_Main",
    SubWidgetSearchFunction = {
      FuncName = "GetTabWidgetByModuleName",
      Param = "CharacterMotive"
    }
  },
  CharacterEquipGuide_Step3 = {
    ModuleName = "CharacterTraining",
    WidgetName = "UMG_CharacterShow_Main",
    SubWidgetSearchFunction = {
      FuncName = "GetCharWidgetByCharacterID",
      Param = 1001
    }
  },
  CharacterEquipGuide_Step4 = {
    ModuleName = "CharacterMotive",
    WidgetName = "UMG_CharacterMotive",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "CharMotive_Card"
      },
      [2] = {SubWidgetName = "Btn_Click"}
    }
  },
  CharacterEquipGuide_Step5 = {
    ModuleName = "CharacterMotive",
    WidgetName = "UMG_CharacterMotive_Main",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "UniFallView_Motive",
        UniFallViewIndex = 0
      }
    }
  },
  CharacterEquipGuide_Step6 = {
    ModuleName = "CharacterMotive",
    WidgetName = "UMG_CharacterMotive_Main",
    SubWidgetNameList = {
      [1] = {SubWidgetName = "Btn_Switch"}
    }
  },
  DailyTasksGuide_Step1 = {
    ModuleName = "CommonUISubModule",
    WidgetName = "UMG_ActivityButtonList",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByJumpID",
      Param = 10103
    }
  },
  DailyTasksGuide_Step2 = {
    ModuleName = "DetectiveGuideUIModule",
    WidgetName = "UMG_DetectiveGuide_DailyActivity_Panel",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "UniFallView_Task_Item",
        UniFallViewIndex = 0
      },
      [2] = {
        SubWidgetName = "UMG_Common_Button_Short_Gold"
      }
    }
  },
  HouseGuide_Step1 = {
    ModuleName = "CommonUISubModule",
    WidgetName = "UMG_ActivityButtonList",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByJumpID",
      Param = 11801
    }
  },
  HouseGuide_Step2 = {
    ModuleName = "MainMenuSubModule",
    WidgetName = "UMG_MainMenu",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByJumpID",
      Param = 12001
    }
  },
  HouseGuide_Step3 = {
    ModuleName = "RealEstate",
    WidgetName = "UMG_RealEstate_Main",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "UMG_RealEstate_Core_Landmark"
      },
      [2] = {
        SubWidgetName = "Btn_ClickArea"
      }
    }
  },
  HouseGuide_Step4 = {
    ModuleName = "RealEstate",
    WidgetName = "UMG_RealEstate_Main",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "UMG_Real_Estate_OpeningForBusiness"
      },
      [2] = {
        SubWidgetName = "UMG_Common_Button_Short_Gold"
      }
    }
  },
  HouseGuide_Step5 = {
    ModuleName = "RealEstate",
    WidgetName = "UMG_RealEstate_Main",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "UMG_RealEstate_Upgrade_Panel"
      },
      [2] = {
        SubWidgetName = "UMG_Common_Button_Long_Black_C_0"
      }
    }
  },
  HouseGuide_Step6 = {
    ModuleName = "RealEstate",
    WidgetName = "UMG_RealEstate_Main",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "UMG_Common_Top"
      },
      [2] = {
        SubWidgetName = "UMG_Common_Close_Btn"
      },
      [3] = {SubWidgetName = "Back_btn"}
    }
  },
  HouseGuide_Step7 = {
    ModuleName = "RealEstate",
    WidgetName = "UMG_RealEstate_Main",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "UMG_RealEstate_Landmark"
      },
      [2] = {
        SubWidgetName = "Btn_ClickArea"
      }
    }
  },
  HouseGuide_Step8 = {
    ModuleName = "RealEstate",
    WidgetName = "UMG_RealEstate_Main",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "List_RealEstate_Item",
        UniFallViewIndex = 0
      },
      [2] = {
        SubWidgetName = "UMG_Common_Button_Short_Gold"
      },
      [3] = {
        SubWidgetName = "Guide_HighLight_Button"
      }
    }
  },
  Tod_Step1 = {
    ModuleName = "CommonUISubModule",
    WidgetName = "UMG_ActivityButtonList",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByJumpID",
      Param = 11801
    }
  },
  Tod_Step2 = {
    ModuleName = "MainMenuSubModule",
    WidgetName = "UMG_MainMenu",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByJumpID",
      Param = 12401
    }
  },
  Tod_Step3 = {
    ModuleName = "BigWorldPerformance",
    WidgetName = "UMG_BigWorld_ProactiveTimeManagement",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "WheelView_Time",
        UniFallViewIndex = 0
      }
    }
  },
  Tod_Step4 = {
    ModuleName = "BigWorldPerformance",
    WidgetName = "UMG_BigWorld_ProactiveTimeManagement",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "UMG_Common_Button_Long_Black"
      }
    }
  },
  Clue_Step1 = {
    ModuleName = "CommonUISubModule",
    WidgetName = "UMG_ActivityButtonList",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByJumpID",
      Param = 11801
    }
  },
  Clue_Step2 = {
    ModuleName = "MainMenuSubModule",
    WidgetName = "UMG_MainMenu",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByJumpID",
      Param = 12601
    }
  },
  Clue_Step3 = {
    ModuleName = "CaseUIModule",
    WidgetName = "UMG_CaseMain",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByCaseID",
      Param = 1002
    }
  },
  Clue_Step4 = {
    ModuleName = "CaseUIModule",
    WidgetName = "UMG_ClueBoardMain",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "Btn_ClickArea_1"
      }
    }
  },
  Clue_Step5 = {
    ModuleName = "CaseUIModule",
    WidgetName = "UMG_ClueDragMain",
    SubWidgetNameList = {
      [1] = {SubWidgetName = "List_Clue", UniFallViewIndex = 0},
      [2] = {
        SubWidgetName = "Img_BG_Select"
      }
    }
  },
  Clue_Step6 = {
    ModuleName = "CaseUIModule",
    WidgetName = "UMG_ClueDragMain",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "CanvasPanel_Input"
      }
    }
  },
  GaCha_Step1 = {
    ModuleName = "CommonUISubModule",
    WidgetName = "UMG_ActivityButtonList",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByJumpID",
      Param = 11001
    }
  },
  GaCha_Step2 = {
    ModuleName = "GachaUI",
    WidgetName = "UMG_GachaUI_Main",
    SubWidgetNameList = {
      [1] = {SubWidgetName = "List_Tab", UniFallViewIndex = 2}
    }
  },
  GaCha_Step3 = {
    ModuleName = "GachaUI",
    WidgetName = "UMG_GachaUI_Main",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "Btn_DrawOne_New"
      }
    }
  },
  Gamepad_MainMue_Step1 = {
    ModuleName = "CommonUISubModule",
    WidgetName = "UMG_ActivityButtonList",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByJumpID",
      Param = 11801
    }
  },
  Gamepad_DungeonGuide_Step1 = {
    ModuleName = "MainMenuSubModule",
    WidgetName = "UMG_MainMenu",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByJumpID",
      Param = 10103
    }
  },
  Gamepad_TeamGuide_Step1 = {
    ModuleName = "MainMenuSubModule",
    WidgetName = "UMG_MainMenu",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByJumpID",
      Param = 11501
    }
  },
  Gamepad_AbyssDungeonGuide_Step1 = {
    ModuleName = "MainMenuSubModule",
    WidgetName = "UMG_MainMenu",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByJumpID",
      Param = 10103
    }
  },
  Gamepad_BookGuide_Step1 = {
    ModuleName = "MainMenuSubModule",
    WidgetName = "UMG_MainMenu",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByJumpID",
      Param = 11903
    }
  },
  Gamepad_WantedPosterGuide_Step1 = {
    ModuleName = "MainMenuSubModule",
    WidgetName = "UMG_MainMenu",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByJumpID",
      Param = 10103
    }
  },
  Gamepad_CharacterLevelGuide_Step1 = {
    ModuleName = "MainMenuSubModule",
    WidgetName = "UMG_MainMenu",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByJumpID",
      Param = 11201
    }
  },
  Gamepad_RankUpGuide_Step1 = {
    ModuleName = "MainMenuSubModule",
    WidgetName = "UMG_MainMenu",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByJumpID",
      Param = 11201
    }
  },
  Gamepad_CharacterSkillGuide_Step1 = {
    ModuleName = "MainMenuSubModule",
    WidgetName = "UMG_MainMenu",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByJumpID",
      Param = 11201
    }
  },
  Gamepad_CharacterEquipGuide_Step1 = {
    ModuleName = "MainMenuSubModule",
    WidgetName = "UMG_MainMenu",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByJumpID",
      Param = 11201
    }
  },
  Gamepad_GemGuide_Step1 = {
    ModuleName = "MainMenuSubModule",
    WidgetName = "UMG_MainMenu",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByJumpID",
      Param = 11501
    }
  },
  Gamepad_DailyTasksGuide_Step1 = {
    ModuleName = "MainMenuSubModule",
    WidgetName = "UMG_MainMenu",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByJumpID",
      Param = 10103
    }
  },
  Gamepad_Clue_Step1 = {
    ModuleName = "MainMenuSubModule",
    WidgetName = "UMG_MainMenu",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByJumpID",
      Param = 12601
    }
  },
  Gamepad_DungeonGuide_Step4 = {
    ModuleName = "DetectiveGuideUIModule",
    WidgetName = "UMG_DetectiveGuideUI_Dungeon",
    SubWidgetNameList = {
      [1] = {
        SubWidgetName = "Guide_List_Button"
      }
    }
  },
  FindMainMenuButtonByJumpID = {
    ModuleName = "MainMenuSubModule",
    WidgetName = "UMG_MainMenu",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByJumpID",
      ParamType = "Dynamic"
    }
  },
  FindActivityButtonListByJumpID = {
    ModuleName = "CommonUISubModule",
    WidgetName = "UMG_ActivityButtonList",
    SubWidgetSearchFunction = {
      FuncName = "GetWidgetByJumpID",
      ParamType = "Dynamic"
    }
  },
  FindBalatroDeckCardItemByIndex = {
    ModuleName = "Balatro",
    WidgetName = "UMG_Balatro_Run",
    SubWidgetSearchFunction = {
      FuncName = "FindBalatroDeckCardItemByIndex",
      ParamType = "Dynamic"
    }
  },
  FindBalatroDeckCardItem = {
    ModuleName = "Balatro",
    WidgetName = "UMG_Balatro_Run",
    SubWidgetSearchFunction = {
      FuncName = "FindBalatroDeckCardItem",
      ParamType = "Dynamic"
    }
  },
  FindBalatroTarotCardItem = {
    ModuleName = "Balatro",
    WidgetName = "UMG_Balatro_Run",
    SubWidgetSearchFunction = {
      FuncName = "FindBalatroTarotCardItem",
      ParamType = "Dynamic"
    }
  },
  FindBalatroTarotCardItemUse = {
    ModuleName = "Balatro",
    WidgetName = "UMG_Balatro_Run",
    SubWidgetSearchFunction = {
      FuncName = "FindBalatroTarotCardItemUse",
      ParamType = "Dynamic"
    }
  },
  FindMainHeadBySlotIndex = {
    ModuleName = "CommonUISubModule",
    WidgetName = "UMG_MainHeadList",
    SubWidgetSearchFunction = {
      FuncName = "FindPCHeadBySlotIndex",
      ParamType = "Dynamic"
    }
  },
  FindVehicleTreeNodeWidgetByID = {
    ModuleName = "HorseSkillTreeUI",
    WidgetName = "UMG_VehicleTalTreeUI_InfoPlane",
    SubWidgetSearchFunction = {
      FuncName = "GetGuideWidgetByID",
      ParamType = "Dynamic"
    }
  },
  MonsterHealthWidget = {
    ModuleName = "SceneWidgetManager",
    SystemName = "MonsterHealthWidgetSystem",
    ShowFunction = {
      FuncName = "OnHealthWidgetGuideStart"
    },
    HideFunction = {
      FuncName = "OnHealthWidgetGuideEnd"
    }
  }
}
return SMC_Guide_Widget
