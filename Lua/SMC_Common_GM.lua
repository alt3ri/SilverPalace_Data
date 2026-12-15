local SMC_Common_GM = {}
SMC_Common_GM.WidgetPanelList = {
  {
    WidgetName = "UMG_Common_GMUI",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDebug,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GM/UMG_Common_GMUI.UMG_Common_GMUI_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_GM/Controller/c_UMG_Common_GMUI",
    bAsyncLoad = false
  },
  {
    WidgetName = "UMG_Common_GMEntrance",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDebug,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GM/UMG_Common_GMEntrance.UMG_Common_GMEntrance_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_GM/Controller/c_UMG_Common_GMEntrance",
    bAsyncLoad = false
  },
  {
    WidgetName = "UMG_Common_GMTestHighUI",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDebug,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GM/UMG_Common_GMTestHighUI.UMG_Common_GMTestHighUI_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_GM/Controller/c_UMG_Common_GMTestHighUI",
    bAsyncLoad = false
  },
  {
    WidgetName = "UMG_Common_DebugPanel",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDebug,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GM/UMG_Common_DebugPanel.UMG_Common_DebugPanel_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_GM/Controller/c_UMG_Common_DebugPanel",
    bAsyncLoad = false
  },
  {
    WidgetName = "UMG_Common_DebugText",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDebug,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GM/UMG_Common_DebugText.UMG_Common_DebugText_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_GM/Controller/c_UMG_Common_DebugText",
    bAsyncLoad = false
  },
  {
    WidgetName = "UMG_Common_GMMultiLanguage",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDebug,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GM/Preview/UMG_Common_GMMultiLanguage.UMG_Common_GMMultiLanguage_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_GM/Preview/Controller/c_UMG_Common_GMMultiLanguage"
  },
  {
    WidgetName = "UMG_Common_GMErrorCode",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GM/Preview/UMG_Common_GMErrorCode.UMG_Common_GMErrorCode_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_GM/Preview/Controller/c_UMG_Common_GMErrorCode"
  }
}
if _SP.IsEditor == true then
  SMC_Common_GM.WidgetPanelList[#SMC_Common_GM.WidgetPanelList + 1] = {
    WidgetName = "UMG_Preview",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDebug,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GM/Preview/UMG_Preview.UMG_Preview_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_GM/Preview/Controller/c_UMG_Preview"
  }
  SMC_Common_GM.WidgetPanelList[#SMC_Common_GM.WidgetPanelList + 1] = {
    WidgetName = "UMG_Preview_FeatureInfo",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDebug,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GM/Preview/UMG_Preview_FeatureInfo.UMG_Preview_FeatureInfo_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_GM/Preview/Controller/c_UMG_Preview_FeatureInfo"
  }
end
SMC_Common_GM.bAsyncLoadViewModel = true
SMC_Common_GM.GMType = {ExecuteFunc = 1, Command = 2}
SMC_Common_GM.GMTable = {
  {
    Text = "UI\230\181\139\232\175\149",
    SubMenuList = {
      {
        Text = "Debug\229\188\128\229\133\179",
        MenuEntryList = {
          {
            Text = "UI\231\179\187\231\187\159\230\151\165\229\191\151\229\188\128\229\133\179",
            ExecuteFunc = "UIManager_SetEnableDebug",
            IsCheckBox = true,
            AutoClose = false,
            SaveConfig = true
          },
          {
            Text = "3DUIDebug\229\188\128\229\133\179",
            ExecuteFunc = "UIManager_SetEnableDebugSceneWidget",
            IsCheckBox = true,
            AutoClose = false,
            SaveConfig = true
          },
          {
            Text = "3DUI\230\151\165\229\191\151\229\188\128\229\133\179",
            ExecuteFunc = "UIManager_SetEnableSceneWidgetLog",
            IsCheckBox = true,
            AutoClose = false,
            SaveConfig = true,
            InitValue = true
          },
          {
            Text = "ViewModel\230\151\165\229\191\151\229\188\128\229\133\179",
            ExecuteFunc = "UIManager_SetViewModelEnableLog",
            IsCheckBox = true,
            AutoClose = false,
            SaveConfig = true
          },
          {
            Text = "\230\140\137\233\146\174\231\130\185\229\135\187\232\183\175\229\190\132\230\151\165\229\191\151",
            ExecuteFunc = "UIManager_SetButtonClickPathDebug",
            IsCheckBox = true,
            AutoClose = false,
            SaveConfig = true
          },
          {
            Text = "\231\166\129\231\148\168\229\175\140\230\150\135\230\156\172\230\146\173\230\148\190\232\161\140",
            ExecuteFunc = "UIManager_SetDisableRichTextPlayLine",
            IsCheckBox = true,
            AutoClose = false,
            SaveConfig = true
          }
        }
      },
      {
        Text = "UI\230\181\139\232\175\149",
        MenuEntryList = {
          {
            Text = "\229\175\188\232\136\170\230\181\139\232\175\149\230\156\172\229\156\176\228\191\174\230\148\185\233\135\145\233\146\177",
            ExecuteFunc = "UINavigationTest_ModifyMoney",
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = true
          },
          {
            Text = "\229\175\188\232\136\170\230\181\139\232\175\149\230\156\172\229\156\176\229\138\160\233\129\147\229\133\183",
            ExecuteFunc = "UINavigationTest_AddItem",
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\229\164\167\228\184\150\231\149\140\229\149\134\233\147\186",
            ExecuteFunc = "UINavigationTest_OpenShopUI",
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = true
          },
          {
            Text = "\229\175\188\232\136\170\230\181\139\232\175\149\230\156\172\229\156\176\229\138\160\228\187\187\229\138\161",
            ExecuteFunc = "UINavigationTest_AddTask",
            IsCheckBox = false,
            SaveConfig = true,
            AutoClose = false
          },
          {
            Text = "\233\128\154\231\148\168\230\173\187\228\186\161",
            ExecuteFunc = "UINavigationTest_ShowDieWidget",
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = true
          },
          {
            Text = "Hover\233\128\154\231\148\168\229\188\185\231\170\151",
            ExecuteFunc = "TestShowCommonDialogWidget_Hover",
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = true
          },
          {
            Text = "\229\175\188\232\136\170\230\181\139\232\175\149\229\137\175\230\156\172\231\187\147\231\174\151",
            ExecuteFunc = "UINavigationTest_ShowDungeonSettlementWidget",
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = true
          },
          {
            Text = "\230\137\147\229\188\128\229\149\134\229\159\142\231\149\140\233\157\162",
            ExecuteFunc = "OpenStoreByID",
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = true
          },
          {
            Text = "\230\137\147\229\188\128\230\142\162\231\180\162\232\131\189\229\138\155\231\149\140\233\157\162",
            ExecuteFunc = "GM_UIAction_OpenExplorationAbilityUI",
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = true
          },
          {
            Text = "\230\137\147\229\188\128\232\189\189\229\133\183\231\149\140\233\157\162",
            ExecuteFunc = "OpenVehicleByID",
            ParaNum = 2,
            ParaNames = {
              "Tab\233\161\181\231\173\190",
              "VehicleType"
            },
            DefaultParams = {3},
            SaveConfig = false,
            AutoClose = true
          },
          {
            Text = "\230\137\147\229\188\128\229\144\141\231\137\135\233\162\132\232\167\136",
            ExecuteFunc = "UINavigationTest_OpenProfilePreview",
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = true
          },
          {
            Text = "\228\190\166\230\142\162\230\137\139\229\134\140(\229\137\175\230\156\172/\230\175\143\230\151\165/\233\128\154\231\188\137\228\187\164)",
            ExecuteFunc = "UINavigationTest_OpenDetectiveGuide",
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = true
          },
          {
            Text = "\233\128\154\231\188\137\228\187\164\229\164\141\230\180\187",
            ExecuteFunc = "UINavigationTest_WantedPosterRevivePopup",
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = true
          },
          {
            Text = "\233\128\154\231\188\137\228\187\164\229\149\134\233\147\186",
            ExecuteFunc = "UINavigationTest_WantedPosterShop",
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = true
          },
          {
            Text = "\229\175\188\232\136\170\230\181\139\232\175\149\233\128\154\231\188\137\228\187\164\231\187\147\231\174\151",
            ExecuteFunc = "UINavigationTest_WantedPosterSettlement",
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = true
          },
          {
            Text = "\233\128\154\231\188\137\228\187\164\228\187\191\231\148\159\229\147\129\232\142\183\229\190\151",
            ExecuteFunc = "UINavigationTest_WantedPosterCreatureObtain",
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = true
          },
          {
            Text = "\233\128\154\231\188\137\228\187\164\228\187\191\231\148\159\229\147\129\228\184\137\233\128\137\228\184\128",
            ExecuteFunc = "UINavigationTest_WantedPosterCreatureChoose",
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = true
          },
          {
            Text = "\230\137\147\229\188\128\232\142\183\229\143\150\230\150\176\232\167\146\232\137\178\231\149\140\233\157\162",
            ExecuteFunc = "UINavigationTest_OpenNewRoleUI",
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = true
          },
          {
            Text = "\228\184\150\231\149\140\231\173\137\231\186\167\229\188\185\231\170\151\230\181\139\232\175\149",
            ExecuteFunc = "UINavigationTest_WorldLevelTest",
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = true
          },
          {
            Text = "\228\191\174\230\148\185\229\155\190\233\137\180\231\154\132\231\138\182\230\128\129",
            ExecuteFunc = "UINavigationTest_SetCompendiumState",
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = true
          },
          {
            Text = "\229\133\179\233\151\173\230\155\191\230\141\162\233\187\152\232\174\164\230\150\135\230\156\172Debug",
            ExecuteFunc = "GM_UIDebug_DisableReplaceDefaultText",
            IsCheckBox = false
          },
          {
            Text = "\229\188\128\229\144\175\230\155\191\230\141\162\233\187\152\232\174\164\230\150\135\230\156\172Debug",
            ExecuteFunc = "GM_UIDebug_EnableReplaceDefaultText",
            IsCheckBox = false
          },
          {
            Text = "\230\155\191\230\141\162\231\161\172\231\188\150\231\160\129\230\150\135\230\156\172Debug",
            ExecuteFunc = "GM_UIDebug_EnableReplaceCodeText",
            IsCheckBox = true
          },
          {
            Text = "DebugUIScreenInfo",
            ExecuteFunc = "SetUIManagerDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\229\133\179\233\151\173Lua\230\138\165\233\148\153\229\188\185\231\170\151",
            ExecuteFunc = "CloseLuaErrorPanel",
            IsCheckBox = true,
            SaveConfig = true,
            ExecOnStart = true
          },
          {
            Text = "\230\137\128\230\156\137\229\164\154\232\175\173\232\168\128\230\150\135\230\156\172\230\152\190\231\164\186\230\136\144ID",
            ExecuteFunc = "GM_UIDebug_ShowTransToID"
          },
          {
            Text = "\233\154\144\232\151\143\230\137\128\230\156\137NPC\229\164\180\233\161\182Icon",
            ExecuteFunc = "GM_UIAction_HideAllNPCIconWidget"
          },
          {
            Text = "\233\154\144\232\151\143\230\137\128\230\156\137\229\164\180\233\161\182\232\161\128\230\157\161",
            ExecuteFunc = "GM_UIAction_HideHealthBarSceneWidget"
          },
          {
            Text = "\230\160\185\230\141\174WidgetType\233\154\144\232\151\1433DUI",
            ExecuteFunc = "GM_UIAction_HideSceneWidgetByType"
          },
          {
            Text = "\230\160\185\230\141\174WidgetType\229\136\155\229\187\186\231\169\186\230\181\139\232\175\1493DUI",
            ExecuteFunc = "GM_UIAction_CreateEmptyActorSceneWidgetByType"
          },
          {
            Text = "\229\133\145\230\141\162\231\160\129\229\133\145\230\141\162(\232\190\147\229\133\165code)",
            ExecuteFunc = "GM_CDKeyExchange",
            ParaNum = 1,
            ParaNames = {"\229\133\145\230\141\162\231\160\129"},
            DefaultParams = {"TESTCODE"},
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\230\137\147\229\188\128\230\136\152\229\134\181\228\191\161\230\129\175\231\149\140\233\157\162",
            ExecuteFunc = "GM_UIAction_OpenCombatTutorialUI",
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = true
          }
        }
      },
      {
        Text = "\228\187\187\229\138\161-\228\187\133\229\175\188\232\136\170",
        MenuEntryList = {
          {
            Text = "\230\156\172\229\156\176\229\138\160\228\187\187\229\138\161(Id,Step)",
            ExecuteFunc = "UINavigationTest_AddTask",
            IsCheckBox = false,
            SaveConfig = true,
            AutoClose = false
          },
          {
            Text = "\230\142\168\232\191\155\228\187\187\229\138\161Step\232\135\179<\231\155\174\230\160\135StepID>",
            ExecuteFunc = "UINavigationTest_PushTaskStepTo",
            IsCheckBox = false,
            SaveConfig = true,
            AutoClose = false
          },
          {
            Text = "\229\141\149\230\173\165\230\142\168\232\191\155\228\187\187\229\138\161",
            ExecuteFunc = "UINavigationTest_PushTaskStepOne",
            IsCheckBox = false,
            SaveConfig = true,
            AutoClose = false
          },
          {
            Text = "\229\188\128\229\144\175\230\136\144\229\176\177\230\163\128\230\159\165",
            ExecuteFunc = "UINavigationTest_StartAchievementCheck",
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = false
          }
        }
      },
      {
        Text = "\232\191\189\232\184\170_\230\142\167\228\187\182\230\181\139\232\175\149",
        MenuEntryList = {
          {
            Text = "\230\183\187\229\138\160\232\191\189\232\184\170\231\155\174\230\160\135\231\130\185",
            ExecuteFunc = "TrackComponentTest_SetTrackTo"
          }
        }
      },
      {
        Text = "UI \229\175\188\232\136\170",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\141\176 UI \229\175\188\232\136\170\232\176\131\232\175\149 Log",
            ExecuteFunc = "SetEnableUINavigation",
            IsCheckBox = true,
            SaveConfig = false,
            AutoClose = true,
            InitValue = false
          }
        }
      },
      {
        Text = "HUD\230\181\139\232\175\149",
        MenuEntryList = {
          {
            Text = "\229\188\128\229\133\179HUD\232\176\131\232\175\149",
            ExecuteFunc = "ToggleHUDDebug"
          },
          {
            Text = "\233\135\141\232\189\189HUD\233\133\141\231\189\174",
            ExecuteFunc = "DebugReloadHUDConfig"
          }
        }
      },
      {
        Text = "UI\229\136\134\232\190\168\231\142\135\231\155\184\229\133\179",
        MenuEntryList = {
          {
            Text = "\229\133\168\229\177\143\230\168\161\229\188\143",
            ExecuteFunc = "SetFullScreenMode",
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\231\170\151\229\143\163\230\168\161\229\188\143",
            ExecuteFunc = "SetWindowMode",
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\232\174\190\231\189\174\229\136\134\232\190\168\231\142\135(\229\143\130\230\149\1761:\229\174\189,\229\143\130\230\149\1762:\233\171\152)",
            ExecuteFunc = "SetResolution",
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\229\136\134\232\190\168\231\142\1352K",
            ExecuteFunc = "SetResolution2K",
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\229\136\134\232\190\168\231\142\1351080P",
            ExecuteFunc = "SetResolution1080P",
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\229\136\134\232\190\168\231\142\135720P",
            ExecuteFunc = "SetResolution720P",
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\229\136\134\232\190\168\231\142\1351366X768",
            ExecuteFunc = "SetResolution1366X768",
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\229\136\134\232\190\168\231\142\1351024X768",
            ExecuteFunc = "SetResolution1024X768",
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\229\136\134\232\190\168\231\142\135860X640",
            ExecuteFunc = "SetResolution860X640",
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\232\182\133\229\174\189\229\177\14321:9",
            ExecuteFunc = "SetResolution219",
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = false
          }
        }
      },
      {
        Text = "UI \232\135\170\229\138\168\229\140\150\230\181\139\232\175\149",
        MenuEntryList = {
          {
            Text = "ExecuteFlow",
            ExecuteFunc = "ExecuteUITestsFlow",
            SaveConfig = false,
            AutoClose = true,
            InitValue = false
          },
          {
            Text = "\229\188\128\229\167\139\229\189\149\229\136\182UIAutoTest",
            ExecuteFunc = "UIAutoTest_StartRecord",
            ParaNum = 2,
            ParaNames = {
              "\231\179\187\231\187\159\229\144\141(\229\166\130Bag)",
              "JumpId(\229\166\13011801)"
            },
            DefaultParams = {"Bag", "11801"},
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\229\129\156\230\173\162\229\185\182\229\175\188\229\135\186UIAutoTest",
            ExecuteFunc = "UIAutoTest_StopRecordExport",
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\229\143\150\230\182\136\229\189\149\229\136\182UIAutoTest",
            ExecuteFunc = "UIAutoTest_CancelRecord",
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = false
          }
        }
      },
      {
        Text = "\233\148\153\232\175\175\231\160\129\232\176\131\232\175\149",
        MenuEntryList = {
          {
            Text = "\233\148\153\232\175\175\231\160\129Dialog(\229\143\130\230\149\1761:\233\148\153\232\175\175\231\160\129Id)",
            ExecuteFunc = "DebugErrorCodeDialog",
            AutoClose = true
          },
          {
            Text = "\229\149\134\233\147\186SDK\229\188\185\231\170\151(\229\143\130\230\149\1761:\233\148\153\232\175\175\231\160\129Id)",
            ExecuteFunc = "DebugStoreSDKErrorCodeDialog",
            AutoClose = true
          },
          {
            Text = "VersionUpdate\229\188\185\231\170\151(\229\143\130\230\149\1761:\233\148\153\232\175\175\231\160\129Id)",
            ExecuteFunc = "DebugVersionUpdateErrorCodeDialog",
            AutoClose = true
          },
          {
            Text = "\230\137\147\229\188\128\233\148\153\232\175\175\231\160\129Dialog\230\181\139\232\175\149\231\170\151\229\143\163",
            ExecuteFunc = "OpenErrorCodeDialogTest",
            AutoClose = true
          },
          {
            Text = "\229\133\179\233\151\173\233\148\153\232\175\175\231\160\129Dialog\230\181\139\232\175\149\231\170\151\229\143\163",
            ExecuteFunc = "CloseErrorCodeDialogTest",
            AutoClose = true
          }
        }
      },
      {
        Text = "\230\172\160\230\172\190",
        MenuEntryList = {
          {
            Text = "\229\188\128\229\144\175\230\172\160\230\172\190\229\185\182\229\185\191\230\146\173",
            ExecuteFunc = "DebtTest_TurnOn",
            ParaNum = 2,
            ParaNames = {
              "\230\172\160\230\172\190\233\135\145\233\162\157",
              "\229\137\169\228\189\153\230\151\182\233\151\180(\231\167\146)"
            },
            DefaultParams = {"6480", "86400"}
          },
          {
            Text = "\229\133\179\233\151\173\230\172\160\230\172\190\229\185\182\229\185\191\230\146\173",
            ExecuteFunc = "DebtTest_TurnOff"
          },
          {
            Text = "\230\137\147\229\141\176\229\189\147\229\137\141\230\172\160\230\172\190\231\138\182\230\128\129",
            ExecuteFunc = "DebtTest_Dump"
          },
          {
            Text = "CheckDebt(\229\188\185\232\161\165\230\172\190\230\143\144\233\134\146)",
            ExecuteFunc = "DebtTest_CheckDebt"
          }
        }
      },
      {
        Text = "\231\154\174\232\130\164\231\155\178\231\155\146",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\141\176\230\180\187\229\138\168\230\149\176\230\141\174(\228\184\141\229\161\171\229\143\150\231\172\172\228\184\128\228\184\170\230\180\187\229\138\168)",
            ExecuteFunc = "DebugSkinBlindBoxDump",
            ParaNum = 1,
            ParaNames = {
              "activity_id"
            }
          },
          {
            Text = "\230\137\147\229\141\176\229\165\150\229\147\129\229\177\149\231\164\186\233\133\141\231\189\174",
            ExecuteFunc = "DebugSkinBlindBoxDumpShow",
            ParaNum = 1,
            ParaNames = {
              "activity_id"
            }
          },
          {
            Text = "\230\137\147\229\141\176\229\141\149\228\184\170\229\165\150\229\147\129(\228\184\141\229\161\171BlindBoxDropID\229\143\150\230\156\128\232\191\145\228\184\128\230\138\189)",
            ExecuteFunc = "DebugSkinBlindBoxDropInfo",
            ParaNum = 2,
            ParaNames = {
              "activity_id",
              "drop_id"
            }
          },
          {
            Text = "\230\137\147\229\141\176\231\155\178\231\155\146\229\184\129/\229\133\145\230\141\162\230\150\185\230\161\136",
            ExecuteFunc = "DebugSkinBlindBoxCheckCoin",
            ParaNum = 1,
            ParaNames = {
              "activity_id"
            }
          },
          {
            Text = "\232\175\183\230\177\130\230\149\176\230\141\174",
            ExecuteFunc = "DebugSkinBlindBoxRequestData",
            ParaNum = 1,
            ParaNames = {
              "activity_id"
            }
          },
          {
            Text = "\230\138\189\229\143\150\228\184\128\230\172\161(\230\182\136\232\128\151\231\155\178\231\155\146\229\184\129)",
            ExecuteFunc = "DebugSkinBlindBoxRequestDraw",
            ParaNum = 1,
            ParaNames = {
              "activity_id"
            }
          },
          {
            Text = "\229\133\145\230\141\162\232\161\165\232\182\179\230\156\172\230\138\189\231\155\178\231\155\146\229\184\129(\230\182\136\232\128\151\228\184\128\231\186\167\232\180\167\229\184\129)",
            ExecuteFunc = "DebugSkinBlindBoxRequestCoinExchange",
            ParaNum = 1,
            ParaNames = {
              "activity_id"
            }
          },
          {
            Text = "\230\137\147\229\188\128\231\155\178\231\155\146\229\184\129\229\133\145\230\141\162\229\188\185\231\170\151(\228\184\141\232\182\179\230\151\182)",
            ExecuteFunc = "DebugSkinBlindBoxShowCoinExchangePopup",
            ParaNum = 1,
            ParaNames = {
              "activity_id"
            }
          },
          {
            Text = "\230\137\147\229\188\128\229\188\128\229\165\150\229\177\149\231\164\186\231\149\140\233\157\162(\228\184\141\229\161\171BlindBoxDropID\229\143\150\230\156\128\232\191\145\228\184\128\230\138\189)",
            ExecuteFunc = "DebugSkinBlindBoxShowUI",
            ParaNum = 3,
            ParaNames = {
              "activity_id",
              "drop_id",
              "skip"
            }
          },
          {
            Text = "\231\155\145\229\144\172\229\167\148\230\137\152\230\151\165\229\191\151(1\229\188\128/0\229\133\179)",
            ExecuteFunc = "DebugSkinBlindBoxListenDelegates",
            ParaNum = 1,
            ParaNames = {"listen"}
          },
          {
            Text = "\232\183\179\232\191\135\229\188\128\229\165\150\229\138\168\231\148\187(1\232\183\179\232\191\135/0\228\184\141\232\183\179\232\191\135)",
            ExecuteFunc = "DebugSkinBlindBoxSetSkipAnimation",
            ParaNum = 1,
            ParaNames = {"skip"}
          },
          {
            Text = "\230\137\147\229\141\176\229\145\189\228\187\164\229\184\174\229\138\169",
            ExecuteFunc = "DebugSkinBlindBoxHelp"
          }
        }
      }
    }
  },
  {
    Text = "\230\137\139\229\134\140\230\181\139\232\175\149",
    SubMenuList = {
      {
        Text = "\230\151\165\229\184\184\230\180\187\232\183\131",
        MenuEntryList = {
          {
            Text = "\230\152\190\231\164\186\232\142\183\229\143\150\230\180\187\232\183\131\229\186\166\229\138\168\231\148\187",
            ExecuteFunc = "DisplayActiveTasksClaimEffect",
            ParaNum = 1,
            ParaNames = {"TaskIndex"},
            AutoClose = true
          }
        }
      }
    }
  },
  {
    Text = "\230\157\144\230\150\153\229\144\136\230\136\144\230\181\139\232\175\149",
    SubMenuList = {
      {
        Text = "\231\149\140\233\157\162\231\155\184\229\133\179",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\188\128\230\157\144\230\150\153\229\144\136\230\136\144\231\149\140\233\157\162",
            ExecuteFunc = "OpenItemComposeUI",
            ParaNum = 2,
            ParaNames = {"TaskIndex"},
            AutoClose = true
          }
        }
      }
    }
  },
  {
    Text = "\231\189\145\231\187\156\229\140\133",
    SubMenuList = {
      {
        Text = "\233\128\154\231\148\168",
        MenuEntryList = {
          {
            Text = "\231\167\187\233\153\164\233\171\152\233\162\145\229\140\133",
            ExecuteFunc = "SetHighPackLog",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\229\188\128\229\133\179\230\148\182\229\140\133log",
            ExecuteFunc = "ShowPackageLog",
            IsCheckBox = true,
            SaveConfig = true,
            ExecOnStart = true
          },
          {
            Text = "\229\188\177\231\189\145\230\181\139\232\175\149\239\188\1402s G",
            ExecuteFunc = "NetBad",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\229\188\128\229\133\179\230\148\182\229\140\133Body\232\175\166\230\131\133log",
            ExecuteFunc = "ShowPackageBodyLog",
            IsCheckBox = true,
            SaveConfig = true,
            ExecOnStart = true
          },
          {
            Text = "\230\137\147\229\141\176Net\230\143\146\228\187\182\230\151\165\229\191\151",
            ExecuteFunc = "SetNetLogState",
            IsCheckBox = true,
            SaveConfig = true,
            ExecOnStart = true
          },
          {
            Text = "\231\166\129\231\148\168\231\153\187\229\189\149\228\188\160ProtoMD5",
            ExecuteFunc = "SetDisableLoginProtoMD5",
            IsCheckBox = true,
            SaveConfig = true,
            ExecOnStart = true
          },
          {
            Text = "\232\132\177\231\166\187\229\141\161\230\173\187-\230\181\139\232\175\149\230\137\147\230\150\173",
            ExecuteFunc = "OnStuckEscape"
          },
          {
            Text = "\232\132\177\231\166\187\229\141\161\230\173\187-\232\183\179\229\155\190",
            ExecuteFunc = "OnStuckEscape_TravalMap"
          }
        }
      },
      {
        Text = "SDK",
        MenuEntryList = {
          {Text = "SDK\231\153\187\229\189\149", ExecuteFunc = "DebugLogin"},
          {
            Text = "SDK\231\153\187\229\135\186",
            ExecuteFunc = "DebugLogout"
          },
          {
            Text = "\229\136\135\230\141\162\230\136\144\230\137\139\230\156\186\231\153\187\229\189\149",
            ExecuteFunc = "DebugSwitchToMobile"
          },
          {
            Text = "\229\136\135\230\141\162\230\136\144\233\130\174\231\174\177\231\153\187\229\189\149",
            ExecuteFunc = "DebugSwitchToEmail"
          },
          {
            Text = "\229\133\172\229\145\138\230\181\139\232\175\149",
            ExecuteFunc = "DebugNotice"
          },
          {
            Text = "\228\185\176\228\185\176\228\185\176",
            ExecuteFunc = "DebugPayCall"
          },
          {
            Text = "\230\152\175\229\144\166\229\183\178\231\187\143\229\144\140\230\132\143\231\148\168\230\136\183\229\141\143\232\174\174",
            ExecuteFunc = "DebugAgree"
          },
          {
            Text = "\233\128\128\229\135\186\230\184\184\230\136\143",
            ExecuteFunc = "ExitGame"
          }
        }
      }
    }
  },
  {
    Text = "\229\184\184\231\148\168",
    SubMenuList = {
      {
        Text = "\230\156\128\229\184\184\231\148\168",
        MenuEntryList = {
          {
            Text = "\232\183\179\232\191\135\229\143\150\229\144\141",
            ExecuteFunc = "IgnoreGenderAndRoleName",
            AutoClose = true
          },
          {
            Text = "\230\184\184\230\136\14320\229\128\141\233\128\159",
            ExecuteFunc = "Slomo20",
            AutoClose = true
          },
          {
            Text = "\230\184\184\230\136\1431\229\128\141\233\128\159",
            ExecuteFunc = "Slomo1",
            AutoClose = true
          },
          {
            Text = "\228\188\160\233\128\129",
            ExecuteFunc = "CharacterTeleportNew",
            ParaNum = 3,
            ParaNames = {
              "X",
              "Y",
              "Z"
            },
            AutoClose = true
          },
          {
            Text = "\230\173\163\229\188\143\228\188\160\233\128\129",
            ExecuteFunc = "GMTransmitByTransform",
            ParaNum = 3,
            ParaNames = {
              "X",
              "Y",
              "Z"
            },
            AutoClose = true
          },
          {
            Text = "\228\184\128\229\136\1289999999",
            ExecuteFunc = "Attribute_Debug_ChangeCharacterAttackToMAX"
          },
          {
            Text = "DEF Max",
            ExecuteFunc = "Attribute_Debug_ChangeCharacterDEFToMAX"
          },
          {
            Text = "\230\137\147\229\141\176\230\137\128\230\156\137\228\187\187\229\138\161\229\136\176\230\151\165\229\191\151",
            ExecuteFunc = "GMLogAllTask"
          },
          {
            Text = "\228\187\165\231\142\169\229\174\182\228\184\186\229\156\134\229\191\131\231\187\152\229\136\182Debug\231\144\131(\232\183\159\233\154\143)",
            ExecuteFunc = "DrawDebugSphereFromPlayer_Keep",
            ParaNum = 1,
            ParaNames = {"Radius"}
          },
          {
            Text = "\228\187\165\231\142\169\229\174\182\228\184\186\229\156\134\229\191\131\231\187\152\229\136\182Debug\231\144\131",
            ExecuteFunc = "DrawDebugSphereFromPlayer",
            ParaNum = 2,
            ParaNames = {"Radius", "LeftTime"}
          },
          {
            Text = "\228\187\142\231\155\184\230\156\186Trace\228\184\128\229\136\135",
            ExecuteFunc = "TraceEverythingFromCamera",
            IsCheckBox = true
          }
        }
      },
      {
        Text = "\229\174\154\231\130\185\228\188\160\233\128\129",
        MenuEntryList = {
          {
            Text = "\229\133\129\232\174\184\229\156\176\229\155\190Ctrl+\231\130\185\229\135\187\228\188\160\233\128\129",
            ExecuteFunc = "ToggleMapCtrlClick",
            ParaNum = 0,
            ParaNames = {},
            AutoClose = true
          },
          {
            Text = "\229\188\128\229\144\175\228\188\160\233\128\129HLOD\230\181\139\232\175\149",
            ExecuteFunc = "ToggleHLODTest",
            ParaNum = 0,
            ParaNames = {},
            AutoClose = true
          },
          {
            Text = "\228\188\160\233\128\129",
            ExecuteFunc = "CharacterTeleportNew",
            ParaNum = 3,
            ParaNames = {
              "X",
              "Y",
              "Z"
            },
            AutoClose = true
          },
          {
            Text = "\230\173\163\229\188\143\228\188\160\233\128\129",
            ExecuteFunc = "GMTransmitByTransform",
            ParaNum = 3,
            ParaNames = {
              "X",
              "Y",
              "Z"
            },
            AutoClose = true
          },
          {
            Text = "\228\188\160\233\128\129\229\184\130\228\184\173\229\191\131",
            ExecuteFunc = "CharacterTeleportCenter",
            AutoClose = true
          },
          {
            Text = "\228\188\160\233\128\129\230\156\128\232\191\145\233\135\135\233\155\134\231\137\169",
            ExecuteFunc = "TeleportNearestCollectObj",
            AutoClose = true
          },
          {
            Text = "\228\188\160\233\128\129\230\140\135\229\174\154\233\135\135\233\155\134\231\137\169",
            ExecuteFunc = "TeleportCollectObj",
            AutoClose = true
          },
          {
            Text = "\228\188\160\233\128\129Rush\229\137\175\230\156\172NPC",
            ExecuteFunc = "CharacterTeleportRushNPC",
            AutoClose = true
          },
          {
            Text = "\228\188\160\233\128\129\230\128\157\231\187\180\231\169\186\233\151\180NPC",
            ExecuteFunc = "CharacterTeleportThinkSpaceNPC",
            AutoClose = true
          },
          {
            Text = "\228\188\160\233\128\129\229\136\176\231\137\185\230\174\138\229\149\134\229\186\151",
            ParaNum = 1,
            ParaNames = {"ShopID"},
            ExecuteFunc = "MainShop_Debug_CallTeleportToShop"
          },
          {
            Text = "\228\188\160\233\128\129\232\135\179\229\138\159\232\131\189NPC",
            ParaNum = 1,
            ParaNames = {"NPCID"},
            ExecuteFunc = "TeleportToFunctionalNPC"
          },
          {
            Text = "\228\188\160\233\128\129\232\135\179\228\188\160\233\128\129\231\130\185",
            ParaNum = 1,
            ParaNames = {"NPCID"},
            ExecuteFunc = "TeleportToTeleportPoint"
          }
        }
      },
      {
        Text = "\232\191\156\231\168\139\232\176\131\232\175\149",
        MenuEntryList = {
          {
            Text = "\228\184\128\233\148\174\230\156\172\229\156\176\232\176\131\232\175\149",
            ParaNum = 0,
            ExecuteFunc = "GM_Lua_LocalDebug"
          },
          {
            Text = "\232\191\156\231\168\139\232\176\131\232\175\149",
            ParaNum = 2,
            ParaNames = {"DebugHost", "DebugPort"},
            ExecuteFunc = "GM_Lua_RemoteDebug"
          },
          {
            Text = "\229\129\156\230\173\162\232\176\131\232\175\149",
            ParaNum = 0,
            ExecuteFunc = "GM_Lua_StopDebug"
          }
        }
      }
    }
  },
  {
    Text = "\229\140\186\229\159\159\232\191\155\229\186\166\231\174\161\231\144\134",
    SubMenuList = {
      {
        Text = "\229\140\186\229\159\159\232\191\155\229\186\166\231\174\161\231\144\134",
        MenuEntryList = {
          {
            Text = "\233\162\134\229\143\150\229\165\150\229\138\177",
            ExecuteFunc = "GetRegionReward",
            IsCheckBox = false,
            SaveConfig = false
          },
          {
            Text = "\232\167\166\229\143\145POI\228\187\187\229\138\161",
            ExecuteFunc = "TriggerPOITask",
            IsCheckBox = false,
            SaveConfig = false
          },
          {
            Text = "\229\143\150\230\182\136\232\167\166\229\143\145POI\228\187\187\229\138\161",
            ExecuteFunc = "UnTriggerPOITask",
            IsCheckBox = false,
            SaveConfig = false
          },
          {
            Text = "\230\137\147\229\141\176Region\229\146\140Subregion\230\149\176\230\141\174",
            ExecuteFunc = "PrintRegionData",
            IsCheckBox = false,
            SaveConfig = false
          },
          {
            Text = "\230\179\168\229\134\140POI\228\187\187\229\138\161\229\136\176\229\156\176\229\155\190",
            ExecuteFunc = "RegisterPOITaskToMap",
            IsCheckBox = false,
            SaveConfig = false
          },
          {
            Text = "\230\183\187\229\138\160POI\228\187\187\229\138\161\229\175\188\232\136\170",
            ExecuteFunc = "AddPOITaskNavgationPoint",
            IsCheckBox = false,
            SaveConfig = false
          },
          {
            Text = "\229\143\150\230\182\136POI\228\187\187\229\138\161\229\175\188\232\136\170",
            ExecuteFunc = "RemovePOITaskNavgationPoint",
            IsCheckBox = false,
            SaveConfig = false
          },
          {
            Text = "\228\188\160\233\128\129\229\136\176\230\140\135\229\174\154POI\228\189\141\231\189\174",
            ParaNum = 1,
            ParaNames = {"POIID"},
            ExecuteFunc = "TeleportToPOIFlag",
            IsCheckBox = false,
            SaveConfig = false
          }
        }
      },
      {
        Text = "\229\136\135\230\141\162\230\181\139\232\175\149",
        MenuEntryList = {
          {
            Text = "\229\136\135\230\141\162\229\164\167\228\184\150\231\149\140POI",
            ExecuteFunc = "SelectBigWorldPOI",
            IsCheckBox = false,
            SaveConfig = false
          },
          {
            Text = "\229\136\135\230\141\162\232\138\177\232\189\166\229\137\175\230\156\172POI",
            ExecuteFunc = "SelectDungeonPOI",
            IsCheckBox = false,
            SaveConfig = false
          }
        }
      }
    }
  },
  {
    Text = "\230\138\128\232\131\189\230\128\167\232\131\189\230\181\139\232\175\149",
    SubMenuList = {
      {
        Text = "\230\128\167\232\131\189\230\149\176\230\141\174",
        MenuEntryList = {
          {
            Text = "stat\229\188\128\229\133\179",
            ExecuteFunc = "EnableStat",
            IsCheckBox = true,
            SaveConfig = true,
            InitValue = false
          },
          {
            Text = "overdraw\229\188\128\229\133\179",
            ExecuteFunc = "EnableOverdraw",
            IsCheckBox = true,
            SaveConfig = true,
            InitValue = false
          },
          {
            Text = "Particle\229\188\128\229\133\179",
            ExecuteFunc = "EnableParticle",
            IsCheckBox = true,
            SaveConfig = true,
            InitValue = false
          },
          {
            Text = "\230\128\167\232\131\189\229\189\149\229\136\182\229\188\128\229\133\179",
            ExecuteFunc = "ProfilerCollector",
            IsCheckBox = true,
            SaveConfig = true,
            InitValue = false
          },
          {
            Text = "\230\183\187\229\138\160\228\184\128\232\161\140\229\136\176Log",
            ExecuteFunc = "AddNewLineInLog",
            AutoClose = true
          },
          {
            Text = "debugview\229\188\128\229\133\179",
            ExecuteFunc = "EnableDebugView",
            IsCheckBox = true,
            InitValue = false
          },
          {
            Text = "\233\135\141\231\189\174\229\185\182\233\135\138\230\148\190\232\167\146\232\137\178\230\138\128\232\131\189",
            ExecuteFunc = "DebugResetAndReleasePlayerSkill",
            ParaNum = 1,
            ParaNames = {"SkillID"},
            AutoClose = true
          },
          {
            Text = "\233\135\141\231\189\174\229\185\182\233\135\138\230\148\190\230\128\170\231\137\169\230\138\128\232\131\189",
            ExecuteFunc = "DebugResetAndReleaseMonsterSkill",
            ParaNum = 1,
            ParaNames = {"SkillID"},
            AutoClose = true
          },
          {
            Text = "\229\136\135\230\141\162\232\167\146\232\137\178",
            ParaNum = 1,
            ParaNames = {
              "CharacterID"
            },
            ExecuteFunc = "DebugChangePlayerByIdx",
            AutoClose = true
          },
          {
            Text = "\229\136\135\230\141\162\230\128\170\231\137\169",
            ParaNum = 1,
            ParaNames = {"MonsterID"},
            ExecuteFunc = "DebugChangeMonsterByID",
            AutoClose = true
          }
        }
      },
      {
        Text = "PC\230\128\167\232\131\189\231\155\184\229\133\179",
        MenuEntryList = {
          {
            Text = "\230\136\170\229\155\190",
            ExecuteFunc = "Tracescreenshot",
            AutoClose = true
          },
          {
            Text = "\230\152\190\231\164\186\229\157\144\230\160\135",
            ExecuteFunc = "ShowDebugCAMERA",
            AutoClose = true
          },
          {
            Text = "\233\135\141\231\189\174\231\155\184\230\156\186\230\151\139\232\189\172",
            ExecuteFunc = "ResetCameraRotation"
          },
          {
            Text = "\232\174\190\231\189\174\231\155\184\230\156\186\231\155\184\229\175\185\230\151\139\232\189\172",
            ExecuteFunc = "DebugSetRelativeRotation",
            ParaNum = 2,
            ParaNames = {"Pitch", "Yaw"}
          },
          {
            Text = "\230\140\135\229\174\154\232\167\146\232\137\178\228\189\141\231\189\174",
            ExecuteFunc = "DebugSetPlayerPosition",
            ParaNum = 2,
            ParaNames = {"X", "Y"},
            AutoClose = true
          },
          {
            Text = "\233\135\138\230\148\190\232\167\146\232\137\178\230\138\128\232\131\189",
            ExecuteFunc = "DebugReleasePlayerSkill",
            ParaNum = 1,
            ParaNames = {"SkillID"},
            AutoClose = true
          },
          {
            Text = "\232\190\147\229\135\186\230\138\128\232\131\189\228\191\161\230\129\175",
            ExecuteFunc = "DebugOutputSkillInfo",
            ParaNum = 1,
            ParaNames = {"bEnabled"},
            AutoClose = true
          }
        }
      }
    }
  },
  {
    Text = "PSO\230\181\139\232\175\149",
    SubMenuList = {
      {
        Text = "PSO",
        MenuEntryList = {
          {
            Text = "\232\183\179\232\189\172\230\157\144\232\180\168\229\156\186\230\153\175",
            ExecuteFunc = "OpenMaterialTestLevel",
            AutoClose = true
          },
          {
            Text = "\232\183\179\232\189\172\231\137\185\230\149\136\229\156\186\230\153\175",
            ExecuteFunc = "OpenVFXTestLevel",
            AutoClose = true
          },
          {
            Text = "\228\191\157\229\173\152PSO\231\188\147\229\173\152\230\149\176\230\141\174",
            ExecuteFunc = "SavePSOCache",
            AutoClose = true
          }
        }
      }
    }
  },
  {
    Text = "Command",
    SubMenuList = {
      {
        Text = "\230\147\141\228\189\156",
        MenuEntryList = {
          {
            Text = "\230\184\133\233\153\164\229\142\134\229\143\178\232\174\176\229\189\149",
            ExecuteFunc = "ClearHistory"
          },
          {
            Text = "\233\154\144\232\151\143\230\137\128\230\156\137UI",
            ExecuteFunc = "HideAllUI",
            IsCheckBox = true,
            AutoClose = false
          },
          {
            Text = "\229\136\135\230\141\162\228\189\156\229\188\138\231\167\187\229\138\168",
            ExecuteFunc = "ConsoleCommand_SPSwitchCheatMove",
            AutoClose = false
          },
          {
            Text = "\232\174\190\231\189\174\228\189\156\229\188\138\231\167\187\229\138\168\233\128\159\229\186\166",
            ExecuteFunc = "ChangeCheatMoveSpeed",
            AutoClose = false
          },
          {
            Text = "\233\154\144\232\151\143GM\229\133\165\229\143\163",
            ExecuteFunc = "HideGMButton",
            AutoClose = true
          },
          {
            Text = "\230\152\190\231\164\186GM\229\133\165\229\143\163",
            ExecuteFunc = "ShowGMButton"
          },
          {
            Text = "\233\154\144\232\151\143\229\183\166\228\184\139\232\167\146Debug\228\191\161\230\129\175",
            ExecuteFunc = "HideDebugText",
            AutoClose = true
          },
          {
            Text = "\230\152\190\231\164\186\229\183\166\228\184\139\232\167\146Debug\228\191\161\230\129\175",
            ExecuteFunc = "ShowDebugText"
          },
          {
            Text = "\229\188\128\229\144\175\230\151\165\229\191\151\232\144\189\229\156\176",
            ExecuteFunc = "OpenLogFile",
            AutoClose = true
          },
          {
            Text = "\229\133\179\233\151\173\230\151\165\229\191\151\232\144\189\229\156\176",
            ExecuteFunc = "CloseLogFile"
          },
          {Text = "Lua.Do", ExecuteFunc = "DoLua"},
          {
            Text = "GM Debug\233\188\160\230\160\135\230\152\190\231\164\186\231\138\182\230\128\129",
            ExecuteFunc = "DebugShowMouseCursorState",
            IsCheckBox = true,
            AutoClose = false,
            SaveConfig = true
          },
          {
            Text = "GM Debug\231\142\169\230\179\149\231\129\181\230\149\143\229\186\166",
            ExecuteFunc = "DebugShowGameplaySensitivity",
            IsCheckBox = true,
            AutoClose = false,
            SaveConfig = true
          },
          {
            Text = "\228\189\191\231\148\168\230\137\139\230\159\132\230\168\161\230\139\159Touch",
            ExecuteFunc = "EnableGamepadSimulateTouch",
            IsCheckBox = true,
            AutoClose = true,
            SaveConfig = false
          },
          {
            Text = "DebugEnhancedInput",
            ExecuteFunc = "DebugEnhancedInput",
            IsCheckBox = true,
            AutoClose = true,
            SaveConfig = false
          },
          {
            Text = "\229\167\191\230\128\129\230\137\147\231\130\185\233\159\179\233\162\145Debug",
            ExecuteFunc = "DebugPostureMonitorAudioAction",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\233\154\144\232\151\143 UID",
            ExecuteFunc = "HideBottomPlayerInfo",
            AutoClose = true
          },
          {
            Text = "\230\152\190\231\164\186 UID",
            ExecuteFunc = "ShowBottomPlayerInfo",
            AutoClose = true
          }
        }
      },
      {
        Text = "\233\152\178\229\145\134\231\179\187\231\187\159",
        MenuEntryList = {
          {
            Text = "\229\144\175\231\148\168\233\152\178\229\145\134\231\179\187\231\187\159",
            ExecuteFunc = "ConsoleCommand_AdaptiveDifficultyToggleSystem",
            IsCheckBox = true,
            SaveConfig = false,
            InitValue = false,
            AutoClose = false
          },
          {
            Text = "\231\174\128\229\140\150\230\168\161\229\188\143",
            ExecuteFunc = "ConsoleCommand_AdaptiveDifficultyChange",
            IsCheckBox = true,
            SaveConfig = false,
            InitValue = false,
            AutoClose = false
          },
          {
            Text = "\232\190\133\229\138\169\229\140\150\232\167\163",
            ExecuteFunc = "ConsoleCommand_AdaptiveDifficultyDefenseAssist",
            IsCheckBox = true,
            SaveConfig = false,
            InitValue = false,
            AutoClose = false
          },
          {
            Text = "\232\191\155\230\148\187\232\190\133\229\138\169",
            ExecuteFunc = "ConsoleCommand_AdaptiveDifficultyOffensiveAssist",
            IsCheckBox = true,
            SaveConfig = false,
            InitValue = false,
            AutoClose = false
          },
          {
            Text = "\232\135\170\229\138\168\233\135\138\230\148\190\229\164\132\229\134\179",
            ExecuteFunc = "ConsoleCommand_AdaptiveDifficultyExecute",
            IsCheckBox = true,
            SaveConfig = false,
            InitValue = false,
            AutoClose = false
          },
          {
            Text = "\232\135\170\229\138\168\233\135\138\230\148\190\229\164\167\230\139\155",
            ExecuteFunc = "ConsoleCommand_AdaptiveDifficultyUltimate",
            IsCheckBox = true,
            SaveConfig = false,
            InitValue = false,
            AutoClose = false
          },
          {
            Text = "\232\135\170\229\138\168\233\135\138\230\148\190\229\136\135\228\186\186",
            ExecuteFunc = "ConsoleCommand_AdaptiveDifficultySwitchCharacter",
            IsCheckBox = true,
            SaveConfig = false,
            InitValue = false,
            AutoClose = false
          },
          {
            Text = "\228\188\170\233\128\160\229\141\135\233\154\190\230\149\176\230\141\174",
            ExecuteFunc = "ConsoleCommand_AdaptiveDifficultyFakeUpgradeData",
            ParaNum = 3,
            ParaNames = {
              "BattleNum",
              "WindowNum",
              "AvgReactTime"
            },
            AutoClose = false
          },
          {
            Text = "\229\187\186\232\174\174\229\188\185\231\170\151(1\233\157\153\233\187\1520\230\129\162\229\164\141)",
            ExecuteFunc = "ConsoleCommand_AdaptiveDifficultySilenceSuggest",
            ParaNum = 1,
            ParaNames = {
              "1\233\157\153\233\187\152/0\230\129\162\229\164\141"
            },
            AutoClose = false
          }
        }
      },
      {
        Text = "\229\138\160\233\128\159",
        MenuEntryList = {
          {
            Text = "\230\184\184\230\136\1430.1\229\128\141\233\128\159",
            ExecuteFunc = "Slomo10Percent",
            RegisterKeyGroup = "Fighting",
            RegisterKey = "LK_Key_G",
            AutoClose = true
          },
          {
            Text = "\230\184\184\230\136\1430.5\229\128\141\233\128\159",
            ExecuteFunc = "Slomo50Percent"
          },
          {
            Text = "\230\184\184\230\136\1430.8\229\128\141\233\128\159",
            ExecuteFunc = "Slomo80Percent"
          },
          {
            Text = "\232\135\170\229\174\154\228\185\137\229\128\141\233\128\159",
            ExecuteFunc = "Slomo"
          }
        }
      },
      {
        Text = "\230\151\182\233\151\180\232\134\168\232\131\128",
        MenuEntryList = {
          {
            Text = "\229\133\179\233\151\173\230\151\182\233\151\180\232\134\168\232\131\128",
            ExecuteFunc = "DilationEnable",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\229\133\179\233\151\173\233\161\191\229\184\167\229\146\140\230\140\135\229\174\154\229\175\185\232\177\161\232\134\168\232\131\128",
            ExecuteFunc = "DilationPauseFrameEnable",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\229\133\179\233\151\173\229\133\168\229\177\128\230\151\182\233\151\180\232\134\168\232\131\128",
            ExecuteFunc = "DilationGlobalEnable",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\229\188\128\229\144\175\230\151\182\233\151\180\232\134\168\232\131\128Log",
            ExecuteFunc = "DilationEnableLog",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\230\150\189\229\138\160\229\133\168\229\177\128\231\188\147\233\128\159",
            ExecuteFunc = "SetTimeDilation",
            ParaNum = 3,
            ParaNames = {
              "Type",
              "Duration",
              "Value"
            },
            IsCheckBox = false,
            SaveConfig = true
          },
          {
            Text = "\230\150\189\229\138\160\229\133\168\229\177\128\230\151\182\231\188\147Rate0.1",
            ExecuteFunc = "Debug_ActiveFrozenFrameAllUnit"
          },
          {
            Text = "\230\150\189\229\138\160\233\153\164\231\142\169\229\174\182\229\133\168\230\151\182\231\188\147Rate0.1",
            ExecuteFunc = "Debug_ActiveFrozenFrameAllExceptPlayer"
          },
          {
            Text = "\230\150\189\229\138\160\229\133\168\229\177\128\230\151\182\231\188\147Rate0.5",
            ExecuteFunc = "Debug_ActiveFrozenFrameAllUnit1"
          },
          {
            Text = "\230\150\189\229\138\160\233\153\164\231\142\169\229\174\182\229\133\168\230\151\182\231\188\147Rate0.5",
            ExecuteFunc = "Debug_ActiveFrozenFrameAllExceptPlayer1"
          },
          {
            Text = "\230\154\130\229\129\156\230\181\139\232\175\149-\229\144\175\229\138\168",
            ExecuteFunc = "Debug_RequestPauseGame"
          },
          {
            Text = "\230\154\130\229\129\156\230\181\139\232\175\149-\229\129\156\230\173\162",
            ExecuteFunc = "Debug_CancelPauseGame"
          },
          {
            Text = "\230\154\130\229\129\156\230\181\139\232\175\149-PauseGame",
            ExecuteFunc = "Debug_PauseGame"
          },
          {
            Text = "\229\136\135\229\144\142\229\143\176\230\154\130\229\129\156\230\184\184\230\136\143",
            ExecuteFunc = "SetPauseGameWhenAppDeactive",
            IsCheckBox = true,
            SaveConfig = false,
            InitValue = true,
            AutoClose = false
          }
        }
      },
      {
        Text = "\229\133\131\231\180\160\229\143\141\229\186\148",
        MenuEntryList = {
          {
            Text = "\231\166\129\231\148\168\229\133\131\231\180\160\229\143\141\229\186\148",
            ExecuteFunc = "Element_Disable",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\233\154\144\232\151\143\229\133\131\231\180\160\229\143\141\229\186\148\233\153\132\231\157\128\230\149\136\230\158\156",
            ExecuteFunc = "Element_HideReactionAttachmentEffects",
            IsCheckBox = true,
            SaveConfig = true,
            ExecOnStart = true
          },
          {
            Text = "\229\156\168\232\167\146\232\137\178\229\137\141\230\150\1851\231\177\179\229\164\132\231\148\159\230\136\144\232\189\187\230\182\178\230\187\180\n\229\143\130\230\149\1761\239\188\154\230\182\178\230\187\180\230\149\176\233\135\143\n\229\143\130\230\149\1762\239\188\154\229\133\131\231\180\160\231\177\187\229\158\139",
            ExecuteFunc = "Element_GenerateElementLight"
          },
          {
            Text = "\230\152\190\231\164\186\229\133\131\231\180\160\228\184\142\229\143\141\229\186\148\233\135\156\228\191\161\230\129\175",
            ExecuteFunc = "Element_ShowElementsInfo",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\231\187\152\229\136\182\229\133\131\231\180\160\232\176\131\232\175\149",
            ExecuteFunc = "Element_ShowElements",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\230\152\190\231\164\186\229\133\131\231\180\160\231\138\182\230\128\129\228\191\161\230\129\175",
            ExecuteFunc = "Element_PrintElementState",
            IsCheckBox = true,
            SaveConfig = true
          }
        }
      },
      {
        Text = "\232\191\144\229\138\168\229\173\166",
        MenuEntryList = {
          {
            Text = "\230\152\190\231\164\186\232\191\144\229\138\168\229\173\166\228\191\161\230\129\175\n(PageUp/Down\n\229\136\135\230\141\162\232\167\146\232\137\178)",
            ExecuteFunc = "CommonMove_PrintMovementInfo",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\230\152\190\231\164\186\232\191\144\229\138\168\229\173\166\229\138\159\232\131\189",
            ExecuteFunc = "CommonMove_PrintMoveFuncInfo",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\230\152\190\231\164\186Aim\230\150\185\229\144\145)",
            ExecuteFunc = "CommonMove_ShowAimDirection",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\230\152\190\231\164\186\232\167\146\232\137\178\230\173\163\230\150\185\229\144\145)",
            ExecuteFunc = "CommonMove_ShowCharacterDirection",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\230\152\190\231\164\186\232\167\146\232\137\178\233\128\159\229\186\166)",
            ExecuteFunc = "CommonMove_ShowCharacterVelocity",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\233\163\158\233\169\172\230\151\160\233\153\144\232\131\189\233\135\143",
            ExecuteFunc = "ConsoleCommand_HorseFlyingCheated",
            IsCheckBox = true,
            SaveConfig = false
          },
          {
            Text = "\233\163\158\233\169\172\229\190\170\231\142\175\233\171\152\229\186\166",
            ExecuteFunc = "ConsoleCommand_HorseFlyingCruise",
            IsCheckBox = false,
            SaveConfig = false
          },
          {
            Text = "\228\184\180\230\151\182\229\188\128\229\144\175\233\169\172\230\156\175\229\185\182\232\174\190\233\163\158\232\161\140\233\128\159\229\186\1661200",
            ExecuteFunc = "GM_HorseSkill_Temporary98",
            IsCheckBox = true,
            SaveConfig = false
          },
          {
            Text = "\228\184\180\230\151\182\229\188\128\229\144\175\233\169\172\230\156\175\229\185\182\232\174\190\233\163\158\232\161\140\233\128\159\229\186\1661400",
            ExecuteFunc = "GM_HorseSkill_Temporary99",
            IsCheckBox = true,
            SaveConfig = false
          },
          {
            Text = "\228\184\180\230\151\182\229\188\128\229\144\175\233\169\172\230\156\175\229\185\182\232\174\190\233\163\158\232\161\140\233\128\159\229\186\1661600",
            ExecuteFunc = "GM_HorseSkill_Temporary100",
            IsCheckBox = true,
            SaveConfig = false
          },
          {
            Text = "\229\156\176\233\157\162\233\169\172\229\140\185\233\187\152\232\174\164\232\190\147\229\133\165",
            ExecuteFunc = "ConsoleCommand_HorseDefaultForward",
            IsCheckBox = true,
            SaveConfig = false
          },
          {
            Text = "\229\136\135\230\141\162\232\176\131\232\175\149\228\184\139\228\184\128\232\167\146\232\137\178",
            ExecuteFunc = "SPDebugger_NextDebugTarget"
          },
          {
            Text = "\229\136\135\230\141\162\232\176\131\232\175\149\228\184\138\228\184\128\232\167\146\232\137\178",
            ExecuteFunc = "SPDebugger_PreviousDebugTarget"
          },
          {
            Text = "\232\190\147\229\135\186\230\137\128\230\156\137\232\167\146\232\137\178\231\138\182\230\128\129\229\136\176\230\151\165\229\191\151",
            ExecuteFunc = "SPDebugger_PrintAllCharactersInfo"
          },
          {
            Text = "\230\152\190\231\164\186\233\162\157\229\164\150\231\162\176\230\146\158",
            ExecuteFunc = "ExtraCollision_DebugEnable",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\232\176\131\232\175\149\232\144\189\229\156\176\233\162\132\230\181\139",
            ExecuteFunc = "Posture_LandPrediction",
            IsCheckBox = true,
            SaveConfig = false
          },
          {
            Text = "TickCheck",
            ExecuteFunc = "Character_TickCheck",
            IsCheckBox = true,
            SaveConfig = true
          }
        }
      },
      {
        Text = "\231\137\185\230\174\138\231\167\187\229\138\168",
        MenuEntryList = {
          {
            Text = "\230\152\190\231\164\186\230\137\128\230\156\137\233\146\169\231\180\162\229\184\131\231\130\185",
            ExecuteFunc = "SpecialMove_ShowHookPoint",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\230\152\190\231\164\186\230\137\128\230\156\137\233\163\158\232\161\140\232\189\168\233\129\147\229\184\131\231\130\185",
            ExecuteFunc = "SpecialMove_ShowSpecialMoveTrackFlyPath",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\230\152\190\231\164\186\230\137\128\230\156\137\233\157\160\229\162\153\232\181\176\232\189\168\233\129\147\229\184\131\231\130\185",
            ExecuteFunc = "SpecialMove_ShowSpecialMoveNarrowPath",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\230\152\190\231\164\186\230\137\128\230\156\137\232\185\178\232\161\140\230\163\128\230\181\139\231\155\146\229\184\131\231\130\185",
            ExecuteFunc = "SpecialMove_ShowCrouchBox",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\230\152\190\231\164\186\230\137\128\230\156\137\233\128\159\229\141\135\230\163\128\230\181\139\231\155\146\229\184\131\231\130\185",
            ExecuteFunc = "SpecialMove_ShowRapidAscent",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\230\152\190\231\164\186\230\137\128\230\156\137\233\128\159\233\153\141\230\163\128\230\181\139\231\155\146\229\184\131\231\130\185",
            ExecuteFunc = "SpecialMove_ShowRapidDescent",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\231\187\152\229\136\182\231\191\187\232\182\138\230\163\128\230\181\139\231\155\146",
            ExecuteFunc = "SpecialMove_DebugVaulting",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\231\187\152\229\136\182\231\191\187\228\184\138\230\163\128\230\181\139\231\155\146",
            ExecuteFunc = "SpecialMove_DebugMantle",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\231\187\152\229\136\182\232\190\185\231\188\152\232\183\140\232\144\189\230\163\128\230\181\139\231\155\146",
            ExecuteFunc = "SpecialMove_DebugEnterFall",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\231\187\152\229\136\182\229\175\185\229\186\148\229\184\131\231\130\185\229\140\133\229\155\180\231\155\146",
            ExecuteFunc = "SpecialMove_ShowSetupBounds",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\229\138\160\232\189\189\230\181\129\233\128\129\230\149\176\230\141\174\239\188\136\229\143\130\230\149\1761\239\188\154MapID\239\188\137",
            ExecuteFunc = "SpecialMove_StartLoadStreamingData",
            SaveConfig = false,
            AutoClose = true
          }
        }
      },
      {
        Text = "\231\137\185\230\174\138\229\167\191\230\128\129",
        MenuEntryList = {
          {
            Text = "\229\138\160\232\189\189\230\143\144\231\129\175\232\181\132\230\186\144",
            ExecuteFunc = "GmLoadLantern"
          },
          {
            Text = "\232\191\155\229\133\165\230\143\144\231\129\175\231\138\182\230\128\129",
            ExecuteFunc = "GmEnterLantern"
          },
          {
            Text = "\231\166\187\229\188\128\230\143\144\231\129\175\231\138\182\230\128\129",
            ExecuteFunc = "GmExitLantern"
          },
          {
            Text = "\229\138\160\232\189\189\231\137\181\230\137\139\232\181\132\230\186\144",
            ExecuteFunc = "GmLoadHandHold"
          },
          {
            Text = "\232\191\155\229\133\165\231\137\181\230\137\139\231\138\182\230\128\129",
            ExecuteFunc = "GmEnterHandHold"
          },
          {
            Text = "\231\166\187\229\188\128\231\137\181\230\137\139\231\138\182\230\128\129",
            ExecuteFunc = "GmExitHandHold"
          },
          {
            Text = "\229\138\160\232\189\189\230\144\128\230\137\182\232\181\132\230\186\144",
            ExecuteFunc = "GmLoadCoupleWalk"
          },
          {
            Text = "\232\191\155\229\133\165\230\144\128\230\137\182\231\138\182\230\128\129",
            ExecuteFunc = "GmEnterCoupleWalk"
          },
          {
            Text = "\231\166\187\229\188\128\230\144\128\230\137\182\231\138\182\230\128\129",
            ExecuteFunc = "GmExitCoupleWalk"
          },
          {
            Text = "\229\138\160\232\189\189\230\142\169\228\189\147\228\186\164\228\186\146\232\181\132\230\186\144",
            ExecuteFunc = "GmLoadInteractCover"
          },
          {
            Text = "\230\181\139\232\175\149\232\189\166\232\190\134\232\189\189\229\133\183",
            ExecuteFunc = "TryEnterTestVehicle",
            AutoClose = true
          },
          {
            Text = "\233\128\128\229\135\186\232\189\166\232\190\134\230\181\139\232\175\149",
            ExecuteFunc = "TryExitTestVehicle",
            AutoClose = true
          }
        }
      },
      {
        Text = "\229\143\172\229\148\164\231\137\169",
        MenuEntryList = {
          {
            Text = "\229\156\168\232\167\146\232\137\178\228\189\141\231\189\174\231\148\159\230\136\144\229\143\172\229\148\164\231\137\169\n\239\188\136\229\143\130\230\149\1761\239\188\154\229\143\172\229\148\164\231\137\169ID\239\188\137",
            ExecuteFunc = "DebugSpawnSummoned"
          },
          {
            Text = "\230\152\190\231\164\186\229\143\172\229\148\164\231\137\169\228\191\161\230\129\175",
            ExecuteFunc = "Summoned_ShowSummoned",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "Debug\229\143\172\229\148\164\231\137\169\230\177\160",
            ExecuteFunc = "Summoned_ShowSummonedPool",
            IsCheckBox = true,
            SaveConfig = false
          },
          {
            Text = "\230\152\190\231\164\186\229\143\172\229\148\164\231\137\169\230\148\187\229\135\187\232\140\131\229\155\180",
            ExecuteFunc = "Summoned_ShowAttackShape",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\230\152\190\231\164\186\229\143\172\229\148\164\231\137\169\230\146\158\229\135\187\232\140\131\229\155\180",
            ExecuteFunc = "Summoned_ShowImpactShape",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\230\152\190\231\164\186\229\143\172\229\148\164\231\137\169Buff\232\140\131\229\155\180",
            ExecuteFunc = "Summoned_ShowBuffShape",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\233\154\144\232\151\143\232\175\141\231\188\128\233\135\141\229\138\155\229\156\186\233\153\183\233\152\177",
            ExecuteFunc = "Summoned_HideGravityAffixTraps",
            IsCheckBox = true,
            SaveConfig = true,
            ExecOnStart = true
          },
          {
            Text = "\231\131\173\233\135\141\232\189\189",
            ExecuteFunc = "Summoned_ReloadSummon"
          },
          {
            Text = "\230\140\137\230\149\176\233\135\143\229\156\168\232\167\146\232\137\178\228\189\141\231\189\174\231\148\159\230\136\144\229\143\172\229\148\164\231\137\169\n\239\188\136\229\143\130\230\149\1761\239\188\154\229\143\172\229\148\164\231\137\169\233\133\141\231\189\174\231\180\162\229\188\149\239\188\140\229\143\130\230\149\1762\239\188\154\230\149\176\233\135\143\239\188\137",
            ExecuteFunc = "DebugSpawnSummonedByCount"
          },
          {
            Text = "\232\174\190\231\189\174\229\191\189\231\149\165\229\143\172\229\148\164\231\137\169\230\149\176\233\135\143\233\153\144\229\136\182",
            ExecuteFunc = "DebugSetIgnoreSummonedLimit",
            IsCheckBox = true,
            SaveConfig = false
          }
        }
      },
      {
        Text = "\229\156\186\230\153\175\231\174\161\231\144\134",
        MenuEntryList = {
          {
            Text = "\231\179\187\231\187\159\232\191\135\230\187\164\239\188\136\229\143\130\230\149\1761\239\188\154\231\179\187\231\187\159\229\144\141\239\188\137",
            ExecuteFunc = "GM_InstanceMananger_SystemFilter"
          },
          {
            Text = "\232\174\190\231\189\174\228\184\186\231\137\185\230\174\138\230\151\182\233\151\180\239\188\136\229\143\130\230\149\1761\239\188\154ID\239\188\137",
            ExecuteFunc = "GM_InstanceMananger_SetSpecialTime"
          },
          {
            Text = "TestLoadMobileJson",
            ExecuteFunc = "GM_InstanceMananger_TestLoadMobileJson"
          }
        }
      },
      {
        Text = "Niagara\230\152\190\229\189\177",
        MenuEntryList = {
          {
            Text = "\233\154\144\232\151\143\230\137\128\230\156\137",
            ExecuteFunc = "DebugNiagara_HiddenAllNiagara"
          },
          {
            Text = "\229\143\150\230\182\136\233\154\144\232\151\143\230\137\128\230\156\137",
            ExecuteFunc = "DebugNiagara_UnHiddenAllNiagara"
          },
          {
            Text = "\231\166\129\230\173\162\231\148\159\230\136\144",
            ExecuteFunc = "DebugNiagara_UnEnableSpawnNiagara"
          },
          {
            Text = "\229\143\150\230\182\136\231\166\129\230\173\162\231\148\159\230\136\144",
            ExecuteFunc = "DebugNiagara_EnableSpawnNiagara"
          },
          {
            Text = "\233\154\144\232\151\143UnKnown",
            ExecuteFunc = "DebugNiagara_HiddenNiagara_UnKnown"
          },
          {
            Text = "\229\143\150\230\182\136\233\154\144\232\151\143UnKnown",
            ExecuteFunc = "DebugNiagara_UnHiddenNiagara_UnKnown"
          },
          {
            Text = "\233\154\144\232\151\143Hero",
            ExecuteFunc = "DebugNiagara_HiddenNiagara_Hero"
          },
          {
            Text = "\229\143\150\230\182\136\233\154\144\232\151\143Hero",
            ExecuteFunc = "DebugNiagara_UnHiddenNiagara_Hero"
          },
          {
            Text = "\233\154\144\232\151\143Boss",
            ExecuteFunc = "DebugNiagara_HiddenNiagara_Boss"
          },
          {
            Text = "\229\143\150\230\182\136\233\154\144\232\151\143Boss",
            ExecuteFunc = "DebugNiagara_UnHiddenNiagara_Boss"
          },
          {
            Text = "\233\154\144\232\151\143Monster",
            ExecuteFunc = "DebugNiagara_HiddenNiagara_Monster"
          },
          {
            Text = "\229\143\150\230\182\136\233\154\144\232\151\143Monster",
            ExecuteFunc = "DebugNiagara_UnHiddenNiagara_Monster"
          },
          {
            Text = "\233\154\144\232\151\143Other",
            ExecuteFunc = "DebugNiagara_HiddenNiagara_Other"
          },
          {
            Text = "\229\143\150\230\182\136\233\154\144\232\151\143Other",
            ExecuteFunc = "DebugNiagara_UnHiddenNiagara_Other"
          },
          {
            Text = "\233\154\144\232\151\143\228\188\164\229\174\179\232\183\179\229\173\151",
            ExecuteFunc = "NumberPop_DisableNumberPop",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\228\188\164\229\174\179\232\183\179\229\173\151\230\148\185\232\181\176UI",
            ExecuteFunc = "NumberPop_UseUIDisplay",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\230\152\190\231\164\186Niagara\232\176\131\232\175\149\228\191\161\230\129\175",
            ExecuteFunc = "DebugNiagara_DrawNiagaraInfo",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\230\140\137\229\144\141\231\167\176\232\191\135\230\187\164Niagara\232\176\131\232\175\149\228\191\161\230\129\175",
            ExecuteFunc = "DebugNiagara_DrawNiagaraInfoFilter"
          },
          {
            Text = "\230\140\137\230\140\129\230\156\137\232\128\133\232\191\135\230\187\164Niagara\232\176\131\232\175\149\228\191\161\230\129\175",
            ExecuteFunc = "DebugNiagara_DrawNiagaraInfoOwnerFilter"
          },
          {
            Text = "\232\174\190\231\189\174PoolPrimeSize",
            ExecuteFunc = "DebugNiagara_SetPoolPrimeSize",
            ParaNum = 2,
            ParaNames = {
              "Size",
              "NiagaraPath"
            }
          }
        }
      },
      {
        Text = "Chaos\229\188\128\229\133\179",
        MenuEntryList = {
          {
            Text = "\229\143\175\231\160\180\229\157\143\231\137\169\231\179\187\231\187\159\229\144\175\231\148\168Chaos",
            ExecuteFunc = "Chaos_DOSetChaosEnable",
            IsCheckBox = true
          },
          {
            Text = "Chaos\231\179\187\231\187\159\229\144\175\231\148\168Chaos",
            ExecuteFunc = "Chaos_COSetChaosEnable",
            IsCheckBox = true
          },
          {
            Text = "\229\188\130\230\173\165Trace\231\179\187\231\187\159\229\144\175\231\148\168Chaos",
            ExecuteFunc = "Chaos_ATSetChaosEnable",
            IsCheckBox = true
          },
          {
            Text = "Chaos\229\188\186\229\136\182\229\133\165\230\136\152",
            ExecuteFunc = "Chaos_ForceEnterBattle"
          },
          {
            Text = "Chaos\229\188\186\229\136\182\229\135\186\230\136\152",
            ExecuteFunc = "Chaos_ForceQuitBattle"
          }
        }
      },
      {
        Text = "\229\138\159\232\131\189NPC\229\188\128\229\133\179",
        MenuEntryList = {
          {
            Text = "\229\156\168\232\167\146\232\137\178\228\189\141\231\189\174\233\153\132\232\191\145\229\136\155\229\187\186NPC\n\239\188\136\229\143\130\230\149\1761\239\188\154\229\138\159\232\131\189NPC ID\239\188\137",
            ExecuteFunc = "SpawnFunctionalNPC"
          },
          {
            Text = "\232\174\190\231\189\174NPCState",
            ExecuteFunc = "SetNPCState",
            ParaNum = 2,
            ParaNames = {
              "NPCInstanceID",
              "TargetState"
            }
          },
          {
            Text = "\230\152\190\231\164\186\229\133\172\229\145\138\230\157\191\231\138\182\230\128\129",
            ExecuteFunc = "BillboardEnableDebug",
            IsCheckBox = true,
            SaveConfig = false
          },
          {
            Text = "\230\152\190\231\164\186NPC\229\138\159\232\131\189\232\167\166\229\143\145\229\140\186\229\159\159\232\140\131\229\155\180",
            ExecuteFunc = "ShowRegionEffectDebug"
          },
          {
            Text = "\230\137\147\229\188\128\228\187\142\230\156\141\229\138\161\229\153\168\232\142\183\229\143\150NPC\228\189\141\231\189\174\230\151\139\232\189\172",
            ExecuteFunc = "GetNPCDataByServer",
            IsCheckBox = true,
            SaveConfig = true,
            ExecOnStart = true
          }
        }
      },
      {
        Text = "\229\183\161\233\128\187\230\128\170\229\188\128\229\133\179",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\188\128\228\187\142\230\156\141\229\138\161\229\153\168\232\142\183\229\143\150NPC\228\189\141\231\189\174\230\151\139\232\189\172",
            ExecuteFunc = "GetNPCMonsterDataByServer",
            IsCheckBox = true,
            SaveConfig = true,
            ExecOnStart = true
          },
          {
            Text = "\232\167\166\229\143\145\229\183\161\233\128\187\230\128\170\228\184\139\228\184\128\228\184\170PathPoint",
            ExecuteFunc = "TriggerNPCMonsterNextPathPoint",
            ParaNum = 2,
            ParaNames = {"ClusterID", "InstanceID"},
            DefaultParams = {"0", "0"},
            AutoClose = true
          }
        }
      },
      {
        Text = "\230\138\128\232\131\189Task\229\177\130\231\186\167",
        MenuEntryList = {
          {
            Text = "\229\188\128\229\144\175TaskLayerID",
            ExecuteFunc = "EnableTaskLayerID",
            SaveConfig = true,
            ParaNames = {
              "TaskLayerID",
              "CharacterIndex"
            },
            AutoClose = true
          },
          {
            Text = "\229\133\179\233\151\173TaskLayerID",
            ExecuteFunc = "DisableTaskLayerID",
            SaveConfig = true,
            ParaNames = {
              "TaskLayerID",
              "CharacterIndex"
            },
            AutoClose = true
          }
        }
      },
      {
        Text = "\228\188\160\233\128\129\231\179\187\231\187\159",
        MenuEntryList = {
          {
            Text = "\228\188\160\233\128\129\229\136\176ID\n\239\188\136\229\143\130\230\149\1761\239\188\154\229\138\159\232\131\189NPC ID\239\188\137",
            ExecuteFunc = "DebugTransmitToID"
          },
          {
            Text = "\228\188\160\233\128\129\231\174\177\229\186\173\229\173\144\229\133\179\229\141\161\n\239\188\136\229\143\130\230\149\1761\239\188\154Map ID\239\188\137",
            ExecuteFunc = "DebugTransmitToMapID"
          },
          {
            Text = "\230\181\139\232\175\149GE",
            ExecuteFunc = "DebugPlayGameEffect"
          }
        }
      },
      {
        Text = "\229\174\182\232\163\133",
        MenuEntryList = {
          {
            Text = "\232\191\155\229\133\165\229\174\182\232\163\133\230\136\191\229\134\133\230\153\175\n\239\188\136\229\143\130\230\149\1761\239\188\154ID\239\188\137",
            ExecuteFunc = "EnterHomeDecoration",
            ParaNum = 1,
            ParaNames = {"ConfigID"},
            DefaultParams = {2},
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\233\128\128\229\135\186\229\174\182\232\163\133\230\136\191\229\134\133\230\153\175\n\239\188\136\232\191\148\229\155\158\229\156\176\229\155\190\231\148\177\228\187\163\231\160\129\232\175\187\229\143\150\239\188\137",
            ExecuteFunc = "ExitHomeDecoration",
            ParaNum = 0,
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\232\191\155\229\133\165\232\191\144\232\161\140\230\151\182\231\188\150\232\190\145\231\138\182\230\128\129",
            ExecuteFunc = "EnterHomeDecorationRuntimeEditState",
            ParaNum = 0,
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\233\128\128\229\135\186\232\191\144\232\161\140\230\151\182\231\188\150\232\190\145\231\138\182\230\128\129",
            ExecuteFunc = "ExitHomeDecorationRuntimeEditState",
            ParaNum = 0,
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\232\191\144\232\161\140\229\174\182\232\163\133\233\151\168\233\157\162\229\175\185\229\164\150\230\142\165\229\143\163\230\181\139\232\175\149\n\239\188\136\233\156\128\229\133\136\232\191\155\229\133\165\233\133\141\231\189\174ID=1\239\188\137",
            ExecuteFunc = "RunHomeDecorationAttachmentSlotTest",
            ParaNum = 0,
            SaveConfig = false,
            AutoClose = false
          }
        }
      },
      {
        Text = "\233\163\142\233\129\147",
        MenuEntryList = {
          {
            Text = "GM\232\167\163\233\148\129\233\163\142\233\129\147",
            ExecuteFunc = "DebugUnlockDuct",
            IsCheckBox = true,
            SaveConfig = true
          }
        }
      },
      {
        Text = "\231\169\186\230\176\148\229\162\153",
        MenuEntryList = {
          {
            Text = "GM\229\138\160\229\141\184\232\189\189\231\169\186\230\176\148\229\162\153",
            ExecuteFunc = "DebugUpdateAirWall"
          }
        }
      }
    }
  },
  {
    Text = "Debug",
    SubMenuList = {
      {
        Text = "System",
        MenuEntryList = {
          {
            Text = "\229\142\187\233\153\164\230\137\128\230\156\137Debug\229\139\190\233\128\137",
            ExecuteFunc = "ClearAllDebug"
          },
          {
            Text = "USPHorseRaceGamePlaySystem",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "USPCameraGameSystem",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "USPStableGridSystem",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "UExecuteSystem",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "USPAffixSystem",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "USPRoleManagerSystem",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "USPGameBattleAreaSystem",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "USPBuffSystem",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "USPShieldManageSystem",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "USPLEInstanceManager",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "USPBlockDefenseManageSystem",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "UBigWorldNPCManagerSystem",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "UNPCFlowManager",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "UNPCMonsterManager",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "UNumberPopSystem",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "USPSkillManageSystem",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "UGameEffectSystem",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "USPSequenceManager",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "USPPawnDataAssembler",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "USPAudioSystem",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "USPAsyncTraceManager",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "USPStableGridSystem",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "USPTeamResourcesManager",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "UScenarioPlayerManager",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "USPDuctMananger",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "USPChaosObjectManager",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "USPInputHubSystem",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "USPLEVisibilityManager",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "USPAirWallMananger",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "USPTargetSelectorSystem",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "USPBattleFieldSystem",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "USPBattleMonsterSystem",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "USPPlayerTutorialSystem",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "USPSystemFunctionController",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "USPTransmitSystem",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "USPQTESystem",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "UTramSystem",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "UCableCarSystem",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "UNPCCrowdManager",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "USPGameUIManager",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          }
        }
      },
      {
        Text = "Component",
        MenuEntryList = {
          {
            Text = "FSPSCommandPoolComponent",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "SPTargetManagerComponent",
            ExecuteFunc = "SetTargetManagerDebugEnable",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "FSPSReactor",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "FSPSAttributeComponentBase",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "UHorseRidingGameplayComp",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "FSPSWeaponComponent",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "FSPSSpecialStateComponent",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "FSPSDodgeComponent",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "USPCustomizedProcess_Cynthia",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "USPCustomizedProcess_Rosy",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "USPCustomizedProcess_Rex",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "USPCustomizedProcess_Bentham",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "USPCustomizedProcess_Faessy",
            ExecuteFunc = "SetEnableDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\228\184\180\230\151\182\230\152\190\231\164\186\230\128\170\231\137\169\231\137\185\230\174\138\231\187\132\228\187\182log",
            ExecuteFunc = "Debug_EnableSpecialStateLog_Temp"
          },
          {
            Text = "\230\158\132\229\187\186Debug\233\157\162\230\157\191",
            ExecuteFunc = "OpenDebugPanel"
          },
          {
            Text = "DebugDraw\229\156\176\229\189\162\229\156\186\228\191\161\230\129\175",
            ExecuteFunc = "DebugDrawHeightFieldComp",
            IsCheckBox = true,
            SaveConfig = true
          }
        }
      },
      {
        Text = "LuaModule",
        MenuEntryList = {
          {
            Text = "PuzzleModule",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "CollectionObjectSystem",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "3DAudioSystem",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "DungeonModule",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "CaseInspectModule",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "SystemFunctionController",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "GameplaySystemDispatcher",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "LockpickingGameplay",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "ScenarioModule",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "ResetPoint",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "DestructableObjectModule",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "InteractingObjectSubModule",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "Duct",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "FunctionalNPCModule",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "Activity",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "SignInActivity",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "ActivityTask",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "Decompose",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "Affinity",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "AffinityAssistant",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "PhotoModule",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "PassiveObjectModule",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "Balatro",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "GoTrack",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "WorldRegionModule",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "RealtySystem",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "FieldEffectCollector",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "SubLevelStreaming",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "IndoorModule",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "InstanceConflict",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "AsyncTraceModule",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "ChaosObject",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "Duct",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "DestructableObjectModule",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "InstanceSystemModule",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "POITaskModule",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "PortalModule",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "SafeModule",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "NPCMonster",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "Guide",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "AreaControl",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "SafeModule",
            ExecuteFunc = "SetEnableDebug_LuaModule",
            IsCheckBox = true,
            SaveConfig = true
          }
        }
      },
      {
        Text = "\228\184\138\230\138\165",
        MenuEntryList = {
          {
            Text = "\230\139\183\232\180\157\229\159\186\230\156\172\228\191\161\230\129\175\229\143\138\230\151\165\229\191\151\229\136\176\229\137\170\232\180\180\230\157\191",
            ExecuteFunc = "UploadBaseDebugInfo"
          },
          {
            Text = "\228\184\128\233\148\174\229\188\128\229\141\149",
            ExecuteFunc = "OneKeyOPenIssue",
            ParaNum = 5,
            ParaNames = {
              "Handler",
              "Severity",
              "Owner",
              "Appear",
              "Module"
            },
            AutoClose = true
          }
        }
      },
      {
        Text = "Automation",
        MenuEntryList = {
          {
            Text = "Automation \233\128\154\231\148\168\230\137\167\232\161\140",
            ExecuteFunc = "Automation_RunCommand",
            ParaNum = 1,
            ParaNames = {"Command"},
            AutoClose = true
          },
          {
            Text = "Automation \233\128\154\231\148\168\229\129\156\230\173\162",
            ExecuteFunc = "Automation_Stop",
            AutoClose = true
          },
          {
            Text = "Automation \230\154\130\229\129\156",
            ExecuteFunc = "Automation_Pause",
            AutoClose = true
          },
          {
            Text = "Automation \230\129\162\229\164\141",
            ExecuteFunc = "Automation_Resume",
            AutoClose = true
          },
          {
            Text = "Automation \231\138\182\230\128\129",
            ExecuteFunc = "Automation_GetState",
            AutoClose = false
          },
          {
            Text = "\230\129\162\229\164\141\232\190\147\229\133\165",
            ExecuteFunc = "Automation_EnablePlayerInput",
            AutoClose = true
          },
          {
            Text = "\231\166\129\230\173\162\232\190\147\229\133\165",
            ExecuteFunc = "Automation_DisablePlayerInput",
            AutoClose = true
          },
          {
            Text = "\229\189\149\229\136\182\231\167\187\229\138\168\231\148\168\228\190\139",
            ExecuteFunc = "Automation_RecordRoute",
            ParaNum = 2,
            ParaNames = {
              "\230\151\182\233\151\180\233\151\180\233\154\148\239\188\136\231\167\146\239\188\137",
              "\229\189\149\229\136\182\232\175\175\229\183\174"
            },
            DefaultParams = {3, 30},
            AutoClose = false,
            SaveConfig = false
          },
          {
            Text = "\229\129\156\230\173\162\229\185\182\229\175\188\229\135\186\231\167\187\229\138\168\231\148\168\228\190\139",
            ExecuteFunc = "Automation_StopRecordRoute",
            AutoClose = false,
            SaveConfig = false
          }
        }
      },
      {
        Text = "AI",
        MenuEntryList = {
          {
            Text = "HUD Debug",
            ExecuteFunc = "GM_AI_ShowHUDDebug",
            IsCheckBox = true,
            SaveConfig = false
          },
          {
            Text = "\233\187\152\232\174\164\229\188\128\229\144\175AI",
            ExecuteFunc = "GM_AIDebug_StartAI",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\230\152\190\231\164\186\229\164\167\228\184\150\231\149\140\231\168\179\229\174\154\231\189\145\230\160\188",
            ExecuteFunc = "GM_AIDebug_ShowWorldGrid",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\230\152\190\231\164\186\230\128\170\231\137\169ID",
            ExecuteFunc = "GM_AIDebug_ShowMonsterID",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\231\190\164\228\189\147AI",
            ExecuteFunc = "GM_AIDebug_ShowGroupAIInfo",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\230\150\176_Token",
            ExecuteFunc = "GM_AIDebug_ShowGroupAIInfo_New",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\231\171\153\228\189\141\229\136\134\229\143\145",
            ExecuteFunc = "GM_AIDebug_ShowPosition_New",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\232\191\145\232\191\156\229\156\136",
            ExecuteFunc = "GM_AIDebug_ShowShowRingSector",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\230\152\190\231\164\186\232\191\145\230\136\152\230\150\176\230\156\136\232\140\131\229\155\180",
            ExecuteFunc = "GM_AIDebug_ShowCrescentAreaMelee",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\230\152\190\231\164\186\228\184\173\232\183\157\230\150\176\230\156\136\232\140\131\229\155\180",
            ExecuteFunc = "GM_AIDebug_ShowCrescentAreaRanger",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\230\152\190\231\164\186\232\191\156\231\168\139\230\150\176\230\156\136\232\140\131\229\155\180",
            ExecuteFunc = "GM_AIDebug_ShowCrescentAreaShooter",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\230\152\190\231\164\186\228\184\173\232\189\172\230\150\176\230\156\136\232\140\131\229\155\180",
            ExecuteFunc = "GM_AIDebug_ShowTransferArea",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\229\175\187\232\183\175\232\183\175\229\190\132",
            ExecuteFunc = "GM_AIDebug_ShowPath",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\230\152\190\231\164\186ObstacleCheck",
            ExecuteFunc = "GM_AIDebug_ShowObstacleCheck",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "Target Direction",
            ExecuteFunc = "GM_AIDebug_ShowTargetDirection",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "FocusTarget Direction",
            ExecuteFunc = "GM_AIDebug_ShowFocusTargetDirection",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "Move Direction",
            ExecuteFunc = "GM_AIDebug_ShowMoveDirection",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\230\138\128\232\131\189\233\157\162\230\157\191",
            ExecuteFunc = "GM_AIDebug_ShowSkill",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\229\133\179\233\151\173\230\128\170\231\137\169Actor\230\177\160",
            ExecuteFunc = "GM_AIDebug_DisableActorPool",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\229\133\179\233\151\173\229\136\134\229\184\167\229\136\183\230\128\170",
            ExecuteFunc = "GM_AIDebug_DisableSpawnInTick",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\230\179\162\230\172\161\228\191\161\230\129\175",
            ExecuteFunc = "GM_AIDebug_ShowWave",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\230\173\187\228\186\161\232\176\131\232\175\149PageUp\229\136\135\229\136\176\230\128\170",
            ExecuteFunc = "GM_AIDebug_ShowDeathInfo",
            IsCheckBox = true
          },
          {
            Text = "AI\232\138\130\231\130\185Debug",
            ExecuteFunc = "GM_AIDebug_PrintAINodeLog",
            IsCheckBox = true
          },
          {
            Text = "\229\177\143\229\185\149\232\190\147\229\135\186AI\232\138\130\231\130\185",
            ExecuteFunc = "GM_AIDebug_ScreenPrintAISkillLog",
            IsCheckBox = true
          },
          {
            Text = "\229\141\149\230\172\161\232\190\147\229\135\186\232\138\130\231\130\185Log",
            ExecuteFunc = "GM_AIDebug_PrintAISkillLog"
          },
          {
            Text = "\233\171\152\233\162\145\232\190\147\229\135\186AI\232\138\130\231\130\185Log",
            ExecuteFunc = "GM_AIDebug_AILogFastPrint",
            IsCheckBox = true
          },
          {
            Text = "\230\137\147\229\141\176AI\232\174\161\230\151\182\229\153\168",
            ExecuteFunc = "GM_AIDebug_AITimerLogPrint",
            IsCheckBox = true
          },
          {
            Text = "\230\137\147\229\141\176AI\232\174\161\230\149\176\229\153\168",
            ExecuteFunc = "GM_AIDebug_AICounterLogPrint",
            IsCheckBox = true
          },
          {
            Text = "\230\137\147\229\141\176AI RandSelector",
            ExecuteFunc = "GM_AIDebug_AIRandomSelectorLogPrint",
            IsCheckBox = true
          },
          {
            Text = "\230\137\147\229\188\128AITreeAsset",
            ExecuteFunc = "GM_AIDebug_OpenAITreeAsset"
          },
          {
            Text = "\230\137\147\229\141\176\230\128\170\231\137\169\232\189\172\229\144\145\233\128\159\229\186\166",
            ExecuteFunc = "GM_AIDebug_PrintMonsterTurnSpeed",
            IsCheckBox = true
          },
          {
            Text = "\230\152\190\231\164\186SummonCheckAera",
            ExecuteFunc = "GM_AIDebug_ShowSummonCheckArea",
            IsCheckBox = true
          },
          {
            Text = "\230\152\190\231\164\186\231\158\132\229\135\134\230\173\187\229\140\186",
            ExecuteFunc = "GM_AIDebug_ShowAimDeadzone",
            IsCheckBox = true
          }
        }
      },
      {
        Text = "\231\129\176\229\167\145\229\168\152Boss\230\136\152",
        MenuEntryList = {
          {
            Text = "\229\184\184\232\167\132\228\191\161\230\129\175",
            ExecuteFunc = "GM_AIDebug_AshleyBossWar_General",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\231\187\152\229\136\182\229\156\186\229\156\176\232\140\131\229\155\180",
            ExecuteFunc = "GM_AIDebug_AshleyBossWar_DrawBattleScene",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\233\169\187\229\156\186\229\136\135\231\187\149\229\156\186\233\128\137\231\130\185",
            ExecuteFunc = "GM_AIDebug_AshleyBossWar_DrawPathMovingToGoAround",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\231\187\152\229\136\182\231\187\149\229\156\186\232\183\175\229\190\132",
            ExecuteFunc = "GM_AIDebug_AshleyBossWar_DrawPathGoAround",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\230\138\128\232\131\189\231\173\155\233\128\137\232\167\146\229\186\166",
            ExecuteFunc = "GM_AIDebug_AshleyBossWar_SkillAngle",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\233\169\172\232\189\166\230\138\128\232\131\189Debug",
            ExecuteFunc = "GM_AIDebug_AshleyBossWar_CarriageSkillDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\229\141\151\231\147\156\230\138\128\232\131\189Debug",
            ExecuteFunc = "GM_AIDebug_AshleyBossWar_PumpkinSkillDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\233\169\172\232\189\166\228\184\138\231\129\176\229\167\145\229\168\152\230\138\128\232\131\189Debug",
            ExecuteFunc = "GM_AIDebug_AshleyBossWar_AshleyOnSkillDebug",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\231\129\176\229\167\145\229\168\152\229\155\158\228\184\173\229\164\150\231\142\175\231\187\152\229\136\182",
            ExecuteFunc = "GM_AIDebug_AshleyBossWar_DrawAshleyOutside",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\231\187\152\229\136\182\233\146\162\230\176\180\232\140\131\229\155\180",
            ExecuteFunc = "GM_AIDebug_AshleyBossWar_DrawMoltenSteelRange",
            IsCheckBox = true,
            SaveConfig = false
          }
        }
      },
      {
        Text = "UI",
        MenuEntryList = {}
      },
      {
        Text = "\232\190\147\229\133\165\232\176\131\232\175\149",
        MenuEntryList = {
          {
            Text = "\230\152\190\231\164\186\230\128\170\231\137\169\231\155\174\230\160\135\231\158\132\229\135\134\231\130\185",
            ExecuteFunc = "DebugDrawTargetAimAssistPoints",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "DebugCameraViewInputAssist",
            ExecuteFunc = "DebugCameraViewInputAssist",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "Debug\229\164\167\228\184\150\231\149\140\232\190\133\229\138\169\231\158\132\229\135\134",
            ExecuteFunc = "DebugAimAssistOutFight",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "Debug\230\136\152\230\150\151\232\190\133\229\138\169\231\158\132\229\135\134",
            ExecuteFunc = "DebugAimAssistInFight",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "DebugAimLag",
            ExecuteFunc = "DebugAimLag",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "DebugBulletMagnetism",
            ExecuteFunc = "DebugBulletMagnetism",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "EnableSPMouseSmooth",
            ExecuteFunc = "EnableSPMouseSmooth",
            IsCheckBox = true,
            SaveConfig = false
          },
          {
            Text = "ShowDebug SPInput",
            ExecuteFunc = "DebugSPInputDisplay",
            IsCheckBox = true,
            SaveConfig = true
          }
        }
      },
      {
        Text = "\229\159\139\231\130\185\231\179\187\231\187\159",
        MenuEntryList = {
          {
            Text = "\229\159\139\231\130\185\230\151\165\229\191\151\229\188\128\229\133\179",
            ExecuteFunc = "TrackSystem_Debug_EnableTrackDebug",
            IsCheckBox = true,
            SaveConfig = true,
            InitValue = false
          }
        }
      },
      {
        Text = "AttackSystem",
        MenuEntryList = {
          {
            Text = "\230\148\187\233\152\178\230\151\165\229\191\151\229\188\128\229\133\179",
            ExecuteFunc = "BattleSystem_Debug_EnableBattleLog",
            IsCheckBox = true,
            SaveConfig = true,
            InitValue = false
          },
          {
            Text = "FieldAttackTrace\229\188\128\229\133\179",
            ExecuteFunc = "BattleSystem_Debug_EnableTrace",
            IsCheckBox = true,
            SaveConfig = true,
            InitValue = false
          },
          {
            Text = "PreSimulationTrace\229\188\128\229\133\179",
            ExecuteFunc = "BattleSystem_Debug_EnablePreSimulation",
            IsCheckBox = true,
            SaveConfig = true,
            InitValue = false
          },
          {
            Text = "AttackEffect\229\188\128\229\133\179",
            ExecuteFunc = "BattleSystem_Debug_EnableAttackEffect",
            IsCheckBox = true,
            SaveConfig = true,
            InitValue = false
          },
          {
            Text = "Replay\230\136\152\230\150\151\231\187\147\230\157\159\229\134\153\231\155\152\229\188\128\229\133\179",
            ExecuteFunc = "BattleSystem_Debug_EnableReplayWrite",
            IsCheckBox = true,
            SaveConfig = false,
            InitValue = false
          },
          {
            Text = "\230\149\176\229\128\188\230\160\161\233\170\140\228\184\138\230\138\165Debug",
            ExecuteFunc = "BattleSystem_Debug_EnableVerifyReportDebug",
            IsCheckBox = true,
            SaveConfig = false,
            InitValue = false,
            AutoClose = false
          },
          {
            Text = "\228\188\164\229\174\179\229\189\149\229\136\182",
            ExecuteFunc = "BattleSystem_Debug_ToggleDamageRecording",
            IsCheckBox = true,
            SaveConfig = false,
            InitValue = false,
            AutoClose = false
          },
          {
            Text = "\230\137\147\229\188\128\228\188\164\229\174\179\230\151\165\229\191\151\231\155\174\229\189\149",
            ExecuteFunc = "BattleSystem_Debug_OpenDamageLogDirectory",
            AutoClose = false
          }
        }
      }
    }
  },
  {
    Text = "NPC",
    SubMenuList = {
      {
        Text = "Flow",
        MenuEntryList = {
          {
            Text = "ShowInfo",
            ExecuteFunc = "NPC_ShowNPCFlowInfo"
          },
          {
            Text = "RandomANPCToDodge",
            ExecuteFunc = "RandomANPCToDodge"
          },
          {
            Text = "RandomANPCToCrush",
            ExecuteFunc = "RandomANPCToCrush"
          },
          {
            Text = "HideAllNPCFlow",
            ExecuteFunc = "HideAllNPCFlow"
          },
          {
            Text = "ShowAllNPCFlow",
            ExecuteFunc = "ShowAllNPCFlow"
          },
          {
            Text = "AddWatchSpline",
            ExecuteFunc = "AddWatchSpline"
          },
          {
            Text = "RemoveWatchSpline",
            ExecuteFunc = "RemoveWatchSpline"
          },
          {
            Text = "\230\140\137\230\153\174\233\128\154Spline\229\174\158\228\190\139ID\230\191\128\230\180\187\229\185\182\228\188\160\233\128\129",
            ExecuteFunc = "GM_ActivateNPCFlowBySplineInstanceID",
            AutoClose = true,
            ParaNum = 1,
            ParaNames = {
              "SplineInstanceID"
            }
          },
          {
            Text = "RefreshNPCFlow",
            ExecuteFunc = "RefreshNPCFlow"
          },
          {
            Text = "SetAllNPCMarkVisibility",
            ExecuteFunc = "SetAllNPCMarkVisibility"
          },
          {
            Text = "SetDrawDebugScale",
            ExecuteFunc = "SetDrawDebugScale"
          },
          {
            Text = "\229\188\128\229\144\175\229\133\168\229\145\152\231\139\188\228\186\186",
            ExecuteFunc = "BeginDebugForceWolf"
          },
          {
            Text = "\229\133\179\233\151\173\229\133\168\229\145\152\231\139\188\228\186\186",
            ExecuteFunc = "EndDebugForceWolf"
          },
          {
            Text = "\231\148\159\230\136\144\231\139\188\228\186\186",
            ExecuteFunc = "SpawnWolfAtTargetPos",
            ParaNum = 3,
            ParaNames = {
              "X",
              "Y",
              "Z"
            },
            AutoClose = true
          },
          {
            Text = "\229\188\186\229\136\182LOD",
            ExecuteFunc = "ForceNPCFlowLOD",
            ParaNum = 1,
            ParaNames = {"LOD"},
            AutoClose = true
          }
        }
      },
      {
        Text = "POIFlag",
        MenuEntryList = {
          {
            Text = "HideAllPOIFlag",
            ExecuteFunc = "HideAllPOIFlag"
          },
          {
            Text = "ShowAllPOIFlag",
            ExecuteFunc = "ShowAllPOIFlag"
          },
          {
            Text = "\229\191\189\231\149\165\233\163\158\232\161\140\230\157\161\228\187\182",
            ExecuteFunc = "SetPOIFlagIgnoreRidingFlyCondition",
            IsCheckBox = true,
            AutoClose = false
          }
        }
      },
      {
        Text = "Monster",
        MenuEntryList = {
          {
            Text = "\229\136\183\230\150\176Monster",
            ExecuteFunc = "NPC_ReSpawnMonsters"
          }
        }
      },
      {
        Text = "FunctionalNPC",
        MenuEntryList = {
          {
            Text = "\230\152\190\231\164\186\230\140\135\232\183\175NPC\228\187\187\229\138\161\232\167\166\229\143\145\232\140\131\229\155\180",
            ExecuteFunc = "DebugShowGuideNPCTaskScope"
          },
          {
            Text = "\233\154\144\232\151\143\229\138\159\232\131\189NPC\229\164\180\233\161\182\228\191\161\230\129\175",
            ExecuteFunc = "ToggleFunctionalNPCInfo",
            IsCheckBox = true,
            SaveConfig = false
          },
          {
            Text = "\233\154\144\232\151\143\230\137\128\230\156\137\229\164\180\233\161\182\230\176\148\230\179\161",
            ExecuteFunc = "ToggleFunctionalNPCDialogueBubble",
            IsCheckBox = true,
            SaveConfig = false
          },
          {
            Text = "\233\135\141\231\189\174\230\137\128\230\156\137\230\140\135\232\183\175NPC",
            ExecuteFunc = "ResetAllGuideNPC"
          },
          {
            Text = "\232\191\189\232\184\170\230\140\135\232\183\175NPC\228\187\187\229\138\161",
            ExecuteFunc = "DebugStartTrackingTask"
          },
          {
            Text = "\229\143\150\230\182\136\232\191\189\232\184\170\230\140\135\232\183\175NPC\228\187\187\229\138\161",
            ExecuteFunc = "DebugStopTrackingTask"
          },
          {
            Text = "\229\136\155\229\187\186\228\188\180\232\161\140NPC",
            ExecuteFunc = "SpawnCompanionNPC"
          },
          {
            Text = "\233\148\128\230\175\129\228\188\180\232\161\140NPC",
            ExecuteFunc = "DestroyCompanionNPC"
          },
          {
            Text = "\228\188\180\232\161\140NPC \229\188\128\229\167\139\229\184\166\232\183\175/\232\183\159\233\154\143",
            ExecuteFunc = "CompanionNPCStart"
          },
          {
            Text = "\228\188\180\232\161\140NPC \231\187\147\230\157\159\229\184\166\232\183\175/\232\183\159\233\154\143",
            ExecuteFunc = "CompanionNPCEnd"
          },
          {
            Text = "\229\184\166\232\183\175/\232\183\159\233\154\143NPC Debug",
            ExecuteFunc = "EnableCompanionNPCDebug",
            IsCheckBox = true,
            SaveConfig = false
          },
          {
            Text = "\232\167\166\229\143\145NPC\231\138\182\230\128\129\232\183\179\232\189\172\228\186\139\228\187\182",
            ExecuteFunc = "Debug_NPCStateChangeEvent"
          }
        }
      },
      {
        Text = "\232\135\170\229\174\154\228\185\137\232\176\131\232\175\149",
        MenuEntryList = {
          {
            Text = "\229\136\155\229\187\186\230\153\174\233\128\154\229\175\185\232\175\157NPC",
            ExecuteFunc = "GM_FunctionalNPC_CreateNPC"
          },
          {
            Text = "\229\141\184\232\189\189\230\153\174\233\128\154\229\175\185\232\175\157NPC",
            ExecuteFunc = "GM_FunctionalNPC_UnloadNPC"
          },
          {
            Text = "\229\136\155\229\187\186\228\186\164\228\186\146\231\137\169",
            ExecuteFunc = "GM_FunctionalNPC_CreateObject",
            ParaNum = 1,
            ParaNames = {"TemplateID"}
          },
          {
            Text = "\229\141\184\232\189\189\228\186\164\228\186\146\231\137\169",
            ExecuteFunc = "GM_FunctionalNPC_UnloadObject",
            ParaNum = 1,
            ParaNames = {
              "InteractingObjectInstanceID"
            }
          },
          {
            Text = "\232\135\170\229\174\154\228\185\137\229\138\159\232\131\189",
            ExecuteFunc = "GM_InteractableObject_TestFunc"
          }
        }
      },
      {
        Text = "\228\187\187\229\138\161\230\142\165\229\143\150NPC",
        MenuEntryList = {
          {
            Text = "\229\136\135\230\141\162NPC\232\183\157\231\166\187\230\152\190\231\164\186",
            ExecuteFunc = "Debug_TaskNPC_SwitchShowDistance"
          },
          {
            Text = "\229\136\135\230\141\162\230\140\135\229\174\154\231\130\185\232\183\157\231\166\187\230\152\190\231\164\186",
            ExecuteFunc = "Debug_TaskNPC_ShowDistanceToPoint"
          },
          {
            Text = "\230\137\147\229\141\176\230\137\128\230\156\137\228\187\187\229\138\161NPC\228\191\161\230\129\175",
            ExecuteFunc = "Debug_Print_AllTaskNPCInfo"
          }
        }
      },
      {
        Text = "\232\183\159\233\154\143\229\138\169\230\137\139",
        MenuEntryList = {
          {
            Text = "\229\136\155\229\187\186\232\183\159\233\154\143\229\138\169\230\137\139",
            ExecuteFunc = "SpawnFollowAssistant"
          },
          {
            Text = "\233\148\128\230\175\129\232\183\159\233\154\143\229\138\169\230\137\139",
            ExecuteFunc = "DestroyFollowAssistant"
          },
          {
            Text = "\233\128\128\229\135\186\231\137\181\230\137\139",
            ExecuteFunc = "ExitHandHold"
          },
          {
            Text = "\230\146\173\230\148\190\229\138\169\230\137\139Sequence",
            ExecuteFunc = "PlayFollowAssistantSequence"
          }
        }
      }
    }
  },
  {
    Text = "\233\129\147\229\133\183&\232\131\140\229\140\133&\229\149\134\233\147\186",
    SubMenuList = {
      {
        Text = "\231\155\180\232\180\173\230\181\129\231\168\139",
        MenuEntryList = {
          {
            Text = "\230\159\165\232\175\162\229\149\134\229\147\129\228\191\161\230\129\175",
            ExecuteFunc = "PayTest_QueryProduct",
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\232\180\173\228\185\176-\232\190\147\229\133\165GoodsId(\232\190\147\229\133\165\230\161\134\229\161\171ID)",
            ExecuteFunc = "PayTest_Buy",
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\229\191\171\230\141\183\232\180\173\228\185\176 100001(\194\1656)",
            ExecuteFunc = "PayTest_Buy100001",
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\229\191\171\230\141\183\232\180\173\228\185\176 100002(\194\16530)",
            ExecuteFunc = "PayTest_Buy100002",
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\229\191\171\230\141\183\232\180\173\228\185\176 100003(\194\16598)",
            ExecuteFunc = "PayTest_Buy100003",
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\230\137\147\229\141\176\229\189\147\229\137\141\229\149\134\229\147\129\232\161\168",
            ExecuteFunc = "PayTest_DumpPayTable",
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\230\137\147\229\141\176\232\174\162\229\141\149\231\138\182\230\128\129",
            ExecuteFunc = "PayTest_DumpOrders",
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = false
          }
        }
      },
      {
        Text = "\233\129\147\229\133\183",
        MenuEntryList = {
          {
            Text = "\229\136\135\230\141\162\232\131\140\229\140\133\233\161\181\231\173\190",
            ExecuteFunc = "SwitchBagTab"
          },
          {
            Text = "\230\181\139\232\175\149\233\129\147\229\133\183\232\142\183\229\143\150\229\188\185\231\170\151",
            ExecuteFunc = "ItemGetPopup_Test"
          },
          {
            Text = "\232\163\133\229\164\135\231\173\155\233\128\137",
            ExecuteFunc = "GMBagFilter_Equip"
          },
          {
            Text = "\230\137\147\229\188\128\232\163\133\229\164\135\231\173\155\233\128\137\229\143\179\228\190\167\230\160\143",
            ExecuteFunc = "OpenEquipmentFilterWidget",
            AutoClose = true,
            ParaNum = 0,
            ParaNames = {},
            DefaultParams = {}
          },
          {
            Text = "\230\137\147\229\188\128\230\160\184\229\191\131\232\163\133\229\164\135\231\173\155\233\128\137\229\188\185\231\170\151",
            ExecuteFunc = "OpenCoreEquipmentFilterWidget",
            AutoClose = true,
            ParaNum = 0,
            ParaNames = {},
            DefaultParams = {}
          },
          {
            Text = "\230\137\147\229\188\128\233\129\147\229\133\183\232\175\166\230\131\133\229\188\185\231\170\151",
            ExecuteFunc = "OpenItemDetailWidget",
            AutoClose = true,
            ParaNum = 2,
            ParaNames = {
              "\233\129\147\229\133\1831ID|\233\129\147\229\133\1832ID|\233\129\147\229\133\1833ID...",
              "\233\129\147\229\133\1831\230\149\176\233\135\143|\233\129\147\229\133\1832\230\149\176\233\135\143|\233\129\147\229\133\1833\230\149\176\233\135\143..."
            },
            DefaultParams = {}
          },
          {
            Text = "\230\181\139\232\175\149\232\131\140\229\140\133\230\152\175\229\144\166\230\148\190\229\190\151\228\184\139(itemID/\230\149\176\233\135\143\230\136\144\229\175\185)",
            ExecuteFunc = "GM_CheckBagFull",
            AutoClose = false,
            ParaNum = 4,
            ParaNames = {
              "\233\129\147\229\133\1831ID",
              "\233\129\147\229\133\1831\230\149\176\233\135\143",
              "\233\129\147\229\133\1832ID",
              "\233\129\147\229\133\1832\230\149\176\233\135\143"
            },
            DefaultParams = {
              1001,
              10,
              2001,
              1
            },
            SaveConfig = false
          }
        }
      },
      {
        Text = "\228\184\147\230\173\166",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\141\176\230\137\128\230\156\137\228\184\147\230\173\166",
            ExecuteFunc = "PrintAllMotiveData"
          },
          {
            Text = "\230\137\147\229\141\176\232\167\146\232\137\178\228\184\147\230\173\166",
            ExecuteFunc = "PrintAllCharacterMotiveData"
          },
          {
            Text = "\231\187\153X\232\167\146\232\137\178\232\163\133\229\164\135\228\184\147\230\173\166",
            ParaNum = 2,
            ParaNames = {
              "CharacterID",
              "bind_id"
            },
            ExecuteFunc = "EquipMotive"
          },
          {
            Text = "\232\132\177\230\142\137X\232\167\146\232\137\178\231\154\132\228\184\147\230\173\166",
            ExecuteFunc = "UnEquipMotive"
          },
          {
            Text = "\229\141\135\231\186\167",
            ParaNum = 1,
            ParaNames = {"unique_id"},
            ExecuteFunc = "MotiveLevelUp"
          },
          {
            Text = "\231\170\129\231\160\180",
            ParaNum = 1,
            ParaNames = {"unique_id"},
            ExecuteFunc = "MotiveBreakUp"
          },
          {
            Text = "\232\191\155\233\152\182",
            ParaNum = 5,
            ParaNames = {
              "unique_id",
              "cost_unique_id_1",
              "cost_unique_id_2",
              "cost_unique_id_3",
              "cost_unique_id_4"
            },
            ExecuteFunc = "MotiveRefineUp"
          },
          {
            Text = "\233\148\129\229\174\154",
            ParaNum = 2,
            ParaNames = {"unique_id", "lock_state"},
            ExecuteFunc = "MotiveLock"
          },
          {
            Text = "\230\141\162\232\130\164",
            ParaNum = 2,
            ParaNames = {"unique_id", "skin_id"},
            ExecuteFunc = "MotiveChangeSkin"
          },
          {
            Text = "\230\137\147\229\188\128\228\184\147\230\173\166\233\162\132\232\167\136\231\149\140\233\157\162",
            ParaNum = 1,
            ExecuteFunc = "OpenMotivePreviewFrame"
          }
        }
      },
      {
        Text = "\232\163\133\229\164\135",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\141\176\232\167\146\232\137\178\229\136\151\232\161\168",
            ExecuteFunc = "PrintCharacterList"
          },
          {
            Text = "\230\137\147\229\141\176\232\163\133\229\164\135\229\136\151\232\161\168",
            ExecuteFunc = "PrintAllEquipmentData"
          },
          {
            Text = "\230\137\147\229\141\176\232\167\146\232\137\178\232\163\133\229\164\135",
            ParaNum = 1,
            ParaNames = {
              "character_uid"
            },
            ExecuteFunc = "PrintCharacterEquipmentData"
          },
          {
            Text = "\230\137\147\229\141\176\232\163\133\229\164\135",
            ParaNum = 1,
            ParaNames = {
              "equipment_uid"
            },
            ExecuteFunc = "PrintEquipmentData"
          },
          {
            Text = "\231\169\191\230\136\180\232\163\133\229\164\135",
            ParaNum = 1,
            ParaNames = {
              "equipment_uid",
              "character_uid"
            },
            ExecuteFunc = "WearEquipment"
          },
          {
            Text = "\232\132\177\228\184\139\232\163\133\229\164\135",
            ParaNum = 1,
            ParaNames = {
              "equipment_uid"
            },
            ExecuteFunc = "UnWearEquipment"
          },
          {
            Text = "\232\135\170\229\138\168\231\169\191\230\136\180\232\163\133\229\164\135",
            ParaNum = 1,
            ParaNames = {
              "character_uid"
            },
            ExecuteFunc = "AutoWearEquipment"
          },
          {
            Text = "\232\132\177\228\184\139\230\137\128\230\156\137\232\163\133\229\164\135",
            ParaNum = 1,
            ParaNames = {
              "character_uid"
            },
            ExecuteFunc = "UnWearAllEquipment"
          },
          {
            Text = "\233\148\129\229\174\154\232\163\133\229\164\135",
            ParaNum = 1,
            ParaNames = {
              "equipment_uid"
            },
            ExecuteFunc = "LockEquipment"
          },
          {
            Text = "\232\167\163\233\148\129\232\163\133\229\164\135",
            ParaNum = 1,
            ParaNames = {
              "equipment_uid"
            },
            ExecuteFunc = "UnLockEquipment"
          },
          {
            Text = "\231\178\190\231\130\188\232\163\133\229\164\135",
            ParaNum = 1,
            ParaNames = {
              "equipment_uid"
            },
            ExecuteFunc = "RefineEquipment"
          },
          {
            Text = "\233\153\132\233\173\148\228\184\187\232\163\133\229\164\135",
            ParaNum = 1,
            ParaNames = {
              "equipment_uid"
            },
            ExecuteFunc = "EnchantEquipment"
          },
          {
            Text = "\233\153\132\233\173\148\231\161\174\232\174\164",
            ParaNum = 1,
            ParaNames = {
              "equipment_uid",
              "enchant_slot"
            },
            ExecuteFunc = "ConfirmEnchant"
          }
        }
      },
      {
        Text = "\229\149\134\233\147\186-\228\184\187\232\166\129\229\138\159\232\131\189\230\181\139\232\175\149",
        MenuEntryList = {
          {
            Text = "OpenShop",
            ParaNum = 1,
            ParaNames = {"ShopID"},
            ExecuteFunc = "MainShop_Debug_CallOpenShop"
          },
          {
            Text = "Buy [ShopID] Param2[goodid1,...] Param3[num1,...]",
            ExecuteFunc = "MainShop_Debug_CallShopping"
          },
          {
            Text = "\228\188\160\233\128\129\229\136\176\231\137\185\230\174\138\229\149\134\229\186\151",
            ParaNum = 1,
            ParaNames = {"ShopID"},
            ExecuteFunc = "MainShop_Debug_CallTeleportToShop"
          },
          {
            Text = "OpenStore",
            ParaNum = 1,
            ParaNames = {"StoreID"},
            ExecuteFunc = "MainStore_Debug_CallOpenStore"
          },
          {
            Text = "\232\175\183\230\177\130\232\180\173\228\185\176\229\149\134\229\147\129",
            ParaNum = 1,
            ParaNames = {"Gooods_id"},
            ExecuteFunc = "MainShop_Debug_RequestBuyShopItem"
          },
          {
            Text = "\232\175\183\230\177\130\230\137\147\229\188\128\230\156\136\229\141\161\231\149\140\233\157\162",
            ExecuteFunc = "MainShop_Debug_RequestOpenMonthCardUI"
          },
          {
            Text = "\232\175\183\230\177\130\229\133\179\233\151\173\230\156\136\229\141\161\231\149\140\233\157\162",
            ExecuteFunc = "MainShop_Debug_RequestCloseMonthCardUI"
          }
        }
      },
      {
        Text = "\233\129\147\229\133\183\229\133\145\230\141\162",
        MenuEntryList = {
          {
            Text = "\230\152\175\229\144\166\229\143\175\228\187\165\229\133\145\230\141\162",
            ParaNum = 3,
            ParaNames = {
              "TargetItemID",
              "TargetItemCount",
              "SourceItemID"
            },
            ExecuteFunc = "GM_CanExchangeItem"
          },
          {
            Text = "\232\175\183\230\177\130\229\133\145\230\141\162\233\129\147\229\133\183",
            ParaNum = 3,
            ParaNames = {
              "TargetItemID",
              "TargetItemCount",
              "SourceItemID"
            },
            ExecuteFunc = "GM_TryExchangeItem"
          }
        }
      },
      {
        Text = "\229\149\134\229\159\142",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\188\128\229\149\134\229\159\142\229\173\144\229\149\134\229\186\151[\229\149\134\229\186\151ID, \229\173\144\229\149\134\229\186\151ID]",
            ExecuteFunc = "OpenStoreByID"
          },
          {
            Text = "\232\180\173\228\185\176\229\149\134\229\147\129[\229\173\144\229\149\134\229\186\151ID, \229\149\134\229\147\129ID]",
            ExecuteFunc = "BuyItemFromStore"
          }
        }
      },
      {
        Text = "\229\149\134\229\159\1423.0-\230\149\176\230\141\174\229\177\130\232\129\148\232\176\131",
        MenuEntryList = {
          {
            Text = "\229\188\128\229\133\133\229\128\188\229\186\151(\229\143\145\230\161\163\228\189\141\229\136\151\232\161\168\232\175\183\230\177\130)",
            ExecuteFunc = "StoreV2_OpenChargeStore"
          },
          {
            Text = "\229\188\128\231\164\188\229\140\133\229\186\151",
            ExecuteFunc = "StoreV2_OpenGiftStore"
          },
          {
            Text = "\229\188\128\233\129\147\229\133\183\229\186\151",
            ExecuteFunc = "StoreV2_OpenItemStore"
          },
          {
            Text = "\229\188\128\229\186\151[storeType 2\229\133\133\229\128\188/3\231\164\188\229\140\133/4\233\129\147\229\133\183]",
            ParaNum = 1,
            ParaNames = {"storeType"},
            DefaultParams = {2},
            ExecuteFunc = "StoreV2_OpenStore"
          },
          {
            Text = "\229\133\179\229\186\151(\229\143\141\230\191\128\230\180\187\229\189\147\229\137\141\229\186\151)",
            ExecuteFunc = "StoreV2_CloseStore"
          },
          {
            Text = "\230\137\147\229\141\176\229\133\133\229\128\188\230\161\163\228\189\141\229\136\151\232\161\168",
            ExecuteFunc = "StoreV2_PrintChargeGoodsList"
          },
          {
            Text = "\232\180\173\228\185\176\229\133\133\229\128\188\230\161\163\228\189\141[\230\161\163\228\189\141ID]",
            ParaNum = 1,
            ParaNames = {"goodsID"},
            ExecuteFunc = "StoreV2_BuyChargeGoods"
          },
          {
            Text = "\230\137\147\229\141\176\228\186\167\229\147\129\229\186\151\229\149\134\229\147\129[chargeType 3\231\164\188\229\140\133/4\233\129\147\229\133\183]",
            ParaNum = 1,
            ParaNames = {"chargeType"},
            DefaultParams = {3},
            ExecuteFunc = "StoreV2_PrintStoreGoodsList"
          },
          {
            Text = "\230\184\184\230\136\143\229\184\129\232\180\173\228\185\176[chargeType,\229\149\134\229\147\129ID,\230\149\176\233\135\143]",
            ParaNum = 3,
            ParaNames = {
              "chargeType",
              "goodsID",
              "num"
            },
            DefaultParams = {
              3,
              0,
              1
            },
            ExecuteFunc = "StoreV2_BuyItemGoods"
          },
          {
            Text = "\230\140\137id\230\159\165\229\141\149\230\157\161\229\149\134\229\147\129[chargeType,\229\149\134\229\147\129ID]",
            ParaNum = 2,
            ParaNames = {"chargeType", "goodsID"},
            DefaultParams = {3, 0},
            ExecuteFunc = "StoreV2_PrintGoodsByID"
          },
          {
            Text = "\230\137\147\229\141\176\230\140\137\233\161\181\231\173\190\229\136\134\231\187\132\230\128\187\229\146\140[chargeType 2\229\133\133\229\128\188/3\231\164\188\229\140\133/4\233\129\147\229\133\183]",
            ParaNum = 1,
            ParaNames = {"chargeType"},
            DefaultParams = {3},
            ExecuteFunc = "StoreV2_PrintGoodsGroupedByTab"
          },
          {
            Text = "\230\137\147\229\141\176\230\159\144\228\186\140\231\186\167\233\161\181\231\173\190\229\149\134\229\147\129[chargeType,subStoreID]",
            ParaNum = 2,
            ParaNames = {"chargeType", "subStoreID"},
            DefaultParams = {3, 0},
            ExecuteFunc = "StoreV2_PrintGoodsBySubTab"
          },
          {
            Text = "\230\168\161\230\139\159\229\155\158\229\140\133-\231\164\188\229\140\133\229\186\151(\231\166\187\231\186\191)",
            ExecuteFunc = "StoreV2_MockGiftGoodsList"
          },
          {
            Text = "\230\168\161\230\139\159\229\155\158\229\140\133-\233\129\147\229\133\183\229\186\151(\231\166\187\231\186\191)",
            ExecuteFunc = "StoreV2_MockItemGoodsList"
          },
          {
            Text = "\230\168\161\230\139\159\229\155\158\229\140\133-\233\129\147\229\133\183\229\186\151\233\148\153\232\175\175\229\136\134\230\148\175(30001\230\156\170\230\187\161\232\182\179/30002\229\148\174\231\189\132/30003\232\180\167\229\184\129\228\184\141\232\182\179)",
            ExecuteFunc = "StoreV2_MockItemErrorGoodsList"
          },
          {
            Text = "\230\168\161\230\139\159\229\155\158\229\140\133-\229\133\133\229\128\188\229\186\151(\231\166\187\231\186\191)",
            ExecuteFunc = "StoreV2_MockChargeGoodsList"
          },
          {
            Text = "\230\168\161\230\139\159\229\155\158\229\140\133-\228\184\137\229\186\151\228\184\128\233\148\174(\231\166\187\231\186\191)",
            ExecuteFunc = "StoreV2_MockAllGoodsList"
          },
          {
            Text = "\231\180\175\231\173\190\231\164\188\229\140\133-\229\188\128\229\186\151",
            ExecuteFunc = "StoreV2_CumulativeSignGift_Open"
          },
          {
            Text = "\231\180\175\231\173\190\231\164\188\229\140\133-\232\175\183\230\177\130\230\156\141\229\138\161\229\153\168\229\136\151\232\161\168",
            ExecuteFunc = "StoreV2_CumulativeSignGift_RequestList"
          },
          {
            Text = "\231\180\175\231\173\190\231\164\188\229\140\133-\230\137\147\229\141\176[giftID\229\143\175\231\169\186]",
            ParaNum = 1,
            ParaNames = {"giftID"},
            DefaultParams = {0},
            ExecuteFunc = "StoreV2_CumulativeSignGift_Print"
          },
          {
            Text = "\231\180\175\231\173\190\231\164\188\229\140\133-\230\179\149\229\184\129\232\180\173\228\185\176[giftID\229\143\175\231\169\186]",
            ParaNum = 1,
            ParaNames = {"giftID"},
            DefaultParams = {0},
            ExecuteFunc = "StoreV2_CumulativeSignGift_Buy"
          },
          {
            Text = "\231\180\175\231\173\190\231\164\188\229\140\133-\228\184\128\233\148\174\233\162\134\229\143\150[giftID\229\143\175\231\169\186]",
            ParaNum = 1,
            ParaNames = {"giftID"},
            DefaultParams = {0},
            ExecuteFunc = "StoreV2_CumulativeSignGift_Claim"
          },
          {
            Text = "\230\156\136\229\141\161\231\187\132\229\144\136\229\165\150-\232\175\183\230\177\130\233\162\134\229\165\150\231\138\182\230\128\129",
            ExecuteFunc = "StoreV2_MonthCardReward_RequestState"
          },
          {
            Text = "\230\156\136\229\141\161\231\187\132\229\144\136\229\165\150-\230\137\147\229\141\176\231\138\182\230\128\129/\231\137\169\229\147\129/\230\151\182\233\151\180",
            ExecuteFunc = "StoreV2_MonthCardReward_Print"
          },
          {
            Text = "\230\156\136\229\141\161\231\187\132\229\144\136\229\165\150-\233\162\134\229\143\150",
            ExecuteFunc = "StoreV2_MonthCardReward_Claim"
          }
        }
      },
      {
        Text = "\230\175\143\230\151\165\230\180\187\232\183\131\229\146\140\229\165\135\233\129\135",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\188\128\229\138\159\232\131\189\232\175\166\230\131\133",
            ExecuteFunc = "ShowFeatureInfo"
          },
          {
            Text = "\230\175\143\230\151\165\230\180\187\232\183\131\228\187\187\229\138\161\229\174\140\230\136\144",
            ExecuteFunc = "ReqDailyMissionActivityPoint"
          },
          {
            Text = "\230\175\143\230\151\165\230\180\187\232\183\131\228\187\187\229\138\161\229\165\150\229\138\177",
            ExecuteFunc = "ReqDailyMissionReward"
          },
          {
            Text = "\229\165\135\233\129\135\229\175\185\232\175\157",
            ParaNum = 1,
            ParaNames = {
              "\229\175\185\232\175\157\231\187\132ID"
            },
            ExecuteFunc = "ReqWantedPosterAdventure"
          },
          {
            Text = "\229\165\135\233\129\135\229\175\185\232\175\157Content",
            ExecuteFunc = "ReqWantedPosterAdventureContent"
          },
          {
            Text = "\229\165\135\233\129\135\229\175\185\232\175\157NextContent",
            ParaNum = 1,
            ParaNames = {"\229\134\133\229\174\185ID"},
            ExecuteFunc = "ReqWantedPosterAdventureNextContent"
          }
        }
      },
      {
        Text = "\229\136\134\232\167\163\231\179\187\231\187\159",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\188\128\229\136\134\232\167\163\231\179\187\231\187\159",
            ExecuteFunc = "OpenDecomposeUI"
          },
          {
            Text = "\229\133\179\233\151\173\229\136\134\232\167\163\231\179\187\231\187\159",
            ExecuteFunc = "CloseDecomposeUI"
          },
          {
            Text = "\232\174\161\231\174\151\230\137\128\230\156\137\233\129\147\229\133\183\229\136\134\232\167\163\231\187\147\230\158\156",
            ExecuteFunc = "CalculateAllDecomposeResult"
          },
          {
            Text = "\232\175\183\230\177\130\229\136\134\232\167\163\230\137\128\230\156\137\233\128\137\228\184\173\233\129\147\229\133\183",
            ExecuteFunc = "ReqDecomposeAllSelectedItems"
          },
          {
            Text = "\232\174\161\231\174\151\230\140\135\229\174\154\233\129\147\229\133\183\229\136\134\232\167\163\231\187\147\230\158\156",
            ExecuteFunc = "CalculateDecomposeSpecialItemResult"
          },
          {
            Text = "\232\175\183\230\177\130\229\136\134\232\167\163\230\140\135\229\174\154\233\129\147\229\133\183",
            ExecuteFunc = "ReqDecomposeSpecialItem"
          }
        }
      },
      {
        Text = "\232\142\183\229\190\151/\231\187\147\231\174\151\229\188\185\230\161\134\230\181\139\232\175\149",
        MenuEntryList = {
          {
            Text = "\233\128\154\231\148\168\232\142\183\229\190\151\229\188\185\230\161\134",
            ExecuteFunc = "GMOpenCommonObtainWidget",
            ParaNum = 2,
            ParaNames = {"\230\149\176\233\135\143", "\229\159\186\231\161\128id"},
            DefaultParams = {},
            SaveConfig = false
          },
          {
            Text = "\232\167\146\232\137\178\230\136\150\229\138\168\230\156\186\232\142\183\229\190\151",
            ExecuteFunc = "GMOpenCommonObtainRareItem",
            AutoClose = true,
            ParaNum = 5,
            ParaNames = {
              "ItemID",
              "Source",
              "IsNew",
              "ExtraItemID",
              "ExtraCount"
            },
            DefaultParams = {
              11041004,
              18,
              1,
              770003,
              100
            },
            SaveConfig = false
          },
          {
            Text = "\230\148\182\233\155\134\229\147\129\230\143\144\228\186\164\229\141\135\231\186\167\232\142\183\229\190\151\229\188\185\230\161\134",
            ExecuteFunc = "GMOpenUrbamMemoryObtainItemsUI",
            ParaNum = 2,
            ParaNames = {"\230\149\176\233\135\143", "\229\159\186\231\161\128id"},
            DefaultParams = {},
            SaveConfig = false
          },
          {
            Text = "\229\176\184\230\189\174\231\187\147\231\174\151\231\149\140\233\157\162",
            ExecuteFunc = "GMOpenUMGSettlementUI",
            ParaNum = 2,
            ParaNames = {},
            DefaultParams = {},
            SaveConfig = false
          },
          {
            Text = "\232\142\183\229\190\151\232\189\189\229\133\183\229\133\168\229\177\143\229\188\185\231\170\151",
            ExecuteFunc = "GMOpenUMGVchivleUUI",
            ParaNum = 1,
            ParaNames = {"\232\189\189\229\133\183id"},
            DefaultParams = {},
            SaveConfig = false
          }
        }
      }
    }
  },
  {
    Text = "\230\138\189\229\141\161",
    SubMenuList = {
      {
        Text = "\230\138\189\229\141\161",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\188\128\230\138\189\229\141\161\231\149\140\233\157\162",
            ExecuteFunc = "OpenGachaUI"
          },
          {
            Text = "\229\133\179\233\151\173\230\138\189\229\141\161\231\149\140\233\157\162",
            ExecuteFunc = "CloseGachaUI"
          },
          {
            Text = "\232\175\183\230\177\130\229\141\161\230\177\160\229\136\151\232\161\168",
            ExecuteFunc = "ReqGetGachaPoolList"
          },
          {
            Text = "Mock\229\141\149\230\177\160\232\167\163\233\148\129",
            ParaNum = 1,
            ParaNames = {"PoolID"},
            DefaultParams = {},
            ExecuteFunc = "MockGachaUnlockedPool",
            SaveConfig = false,
            AutoClose = true
          },
          {
            Text = "\232\175\183\230\177\130\230\138\189\229\141\161",
            ExecuteFunc = "ReqDoGacha"
          },
          {
            Text = "\232\175\183\230\177\130\233\162\134\229\143\150\231\180\175\230\138\189\229\165\150\229\138\177",
            ParaNum = 2,
            ParaNames = {
              "PoolID",
              "CountTrigger"
            },
            DefaultParams = {},
            ExecuteFunc = "ReqGachaRebateClaim"
          },
          {
            Text = "\232\175\183\230\177\130\233\162\134\229\143\150\232\135\170\233\128\137\233\129\147\229\133\183",
            ParaNum = 2,
            ParaNames = {"PoolID", "ItemID"},
            DefaultParams = {},
            ExecuteFunc = "ReqGachaSelfSelectClaim"
          },
          {
            Text = "\230\137\147\229\188\128\232\135\170\233\128\137\233\162\132\232\167\136\231\149\140\233\157\162",
            ParaNum = 1,
            ParaNames = {"PoolID"},
            DefaultParams = {},
            ExecuteFunc = "OpenGachaSelfSelectPreview",
            SaveConfig = false,
            AutoClose = true
          },
          {
            Text = "\230\137\147\229\141\176\232\191\148\229\136\169\231\186\162\231\130\185\230\149\176\230\141\174",
            ParaNum = 1,
            ParaNames = {"PoolID"},
            DefaultParams = {},
            ExecuteFunc = "PrintGachaRebateRedDotData",
            SaveConfig = false
          },
          {
            Text = "\230\138\189\229\141\161URL",
            ParaNum = 1,
            ParaNames = {"PoolID"},
            DefaultParams = {},
            ExecuteFunc = "GetGachaRecordURL"
          },
          {
            Text = "\230\150\176\231\137\136\230\138\189\229\141\161URL",
            ExecuteFunc = "ToggleGachaRecordURLMode",
            IsCheckBox = true,
            SaveConfig = false,
            InitValue = true,
            AutoClose = false
          },
          {
            Text = "\232\174\190\231\189\174\230\138\189\229\141\161URL",
            ExecuteFunc = "SetGachaRecordURL",
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\230\138\189\229\141\161Ticket",
            ExecuteFunc = "ToggleGachaRecordTicket",
            IsCheckBox = true,
            SaveConfig = false,
            InitValue = false,
            AutoClose = false
          },
          {
            Text = "\232\191\158\231\187\173\229\136\135\230\141\162\229\141\161\230\177\160(\231\165\168\230\141\174\231\171\158\230\128\129)",
            ExecuteFunc = "GMTestGachaTicketSwitch",
            ParaNum = 2,
            ParaNames = {"\230\172\161\230\149\176", "\233\151\180\233\154\148\229\184\167"},
            DefaultParams = {"6", "2"},
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\229\143\150\229\133\141\231\153\187Ticket",
            ExecuteFunc = "GMFetchProfileAuthorizeTicket",
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\229\185\182\229\143\145\229\143\150\229\133\141\231\153\187Ticket",
            ParaNum = 1,
            ParaNames = {"\230\172\161\230\149\176"},
            DefaultParams = {},
            ExecuteFunc = "GMFetchProfileAuthorizeTicketConcurrent",
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "SpecialTopSkipUI Show",
            ExecuteFunc = "GMShowSkipUI"
          },
          {
            Text = "SpecialTopSkipUI Hide",
            ExecuteFunc = "GMHideSkipUI"
          },
          {
            Text = "\230\138\189\229\141\161\232\167\134\233\162\145\228\187\170\229\188\143",
            ExecuteFunc = "SetGachaVideoCeremony",
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\230\138\189\229\141\161\229\137\167\230\131\133\228\187\170\229\188\143",
            ExecuteFunc = "SetGachaScenarioCeremony",
            SaveConfig = false,
            AutoClose = false
          }
        }
      },
      {
        Text = "UserRegion",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\141\176UserRawRegion",
            ExecuteFunc = "PrintGachaRecordUserRawRegion"
          },
          {
            Text = "\232\174\190\231\189\174UserRawRegion",
            ParaNum = 1,
            ParaNames = {"Region"},
            DefaultParams = {},
            ExecuteFunc = "SetGachaRecordUserRawRegion"
          }
        }
      }
    }
  },
  {
    Text = "\230\180\187\229\138\168",
    SubMenuList = {
      {
        Text = "\230\180\187\229\138\168\228\184\173\229\191\131",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\188\128\230\180\187\229\138\168UI",
            ExecuteFunc = "OpenActivityMainUI"
          },
          {
            Text = "\230\168\161\230\139\159\232\183\179\232\189\172\230\180\187\229\138\168\228\184\173\229\191\131",
            ParaNum = 1,
            ParaNames = {"ActivityID"},
            DefaultParams = {},
            ExecuteFunc = "GM_SimulateActivityMainJump"
          },
          {
            Text = "\230\180\187\229\138\168\233\161\181\231\173\190\230\152\190\231\164\186\230\180\187\229\138\168ID",
            ExecuteFunc = "SetShowActivityIDInActivityTab",
            IsCheckBox = true,
            SaveConfig = false,
            InitValue = false,
            AutoClose = false
          },
          {
            Text = "\232\175\183\230\177\130\230\180\187\229\138\168\229\136\151\232\161\168",
            ExecuteFunc = "ReqActivityList"
          },
          {
            Text = "\232\175\183\230\177\130\232\167\163\233\148\129\230\180\187\229\138\168",
            ExecuteFunc = "ReqUnlockActivity"
          }
        }
      },
      {
        Text = "\231\173\190\229\136\176\230\180\187\229\138\168",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\188\128\231\173\190\229\136\176UI",
            ExecuteFunc = "OpenActivityMainUI"
          },
          {
            Text = "\232\175\183\230\177\130\231\173\190\229\136\176\228\191\161\230\129\175",
            ExecuteFunc = "ReqSignInActivityData"
          },
          {
            Text = "\233\162\134\229\143\150\231\173\190\229\136\176\229\165\150\229\138\177",
            ExecuteFunc = "ReqClaimSignInReward"
          },
          {
            Text = "\231\173\190\229\136\176\229\188\185\231\170\151",
            ExecuteFunc = "SignInActivityPop"
          }
        }
      },
      {
        Text = "\228\187\187\229\138\161\230\180\187\229\138\168",
        MenuEntryList = {
          {
            Text = "\232\175\183\230\177\130\228\187\187\229\138\161\230\180\187\229\138\168\230\149\176\230\141\174",
            ExecuteFunc = "ReqActivityTaskData"
          },
          {
            Text = "\233\162\134\229\143\150\228\187\187\229\138\161\230\180\187\229\138\168\229\165\150\229\138\177",
            ExecuteFunc = "ReqClaimActivityTaskReward"
          },
          {
            Text = "\228\184\128\233\148\174\233\162\134\229\143\150\228\187\187\229\138\161\230\180\187\229\138\168\230\137\128\230\156\137\229\165\150\229\138\177",
            ExecuteFunc = "ReqClaimActivityTaskAllReward"
          },
          {
            Text = "\230\137\147\229\141\176\229\133\168\233\131\168\228\187\187\229\138\161\230\180\187\229\138\168\230\149\176\230\141\174",
            ExecuteFunc = "PrintAllActivityTaskData"
          },
          {
            Text = "\230\137\147\229\141\176\229\189\147\229\137\141\228\187\187\229\138\161\230\180\187\229\138\168\230\149\176\230\141\174",
            ExecuteFunc = "PrintCurrentActivityTaskData"
          },
          {
            Text = "\232\142\183\229\143\150\230\180\187\229\138\168\233\162\132\232\167\136\233\129\147\229\133\183ID",
            ExecuteFunc = "GetPreviewItemIDByActivityID"
          }
        }
      },
      {
        Text = "\230\155\157\229\133\137\230\180\187\229\138\168",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\141\176\230\155\157\229\133\137\230\180\187\229\138\168\230\149\176\230\141\174",
            ParaNum = 1,
            ParaNames = {"ActivityID"},
            DefaultParams = {},
            ExecuteFunc = "GM_PrintActivityExposureData"
          }
        }
      },
      {
        Text = "\229\129\135\230\131\179\229\174\158\233\170\140",
        MenuEntryList = {
          {
            Text = "\232\175\183\230\177\130\231\156\159\229\174\158\230\183\177\230\184\138\230\149\176\230\141\174",
            ParaNum = 0,
            ExecuteFunc = "GM_ActivityAbyssGlimpse_RequestData",
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\230\137\147\229\141\176\232\191\155\229\186\166\228\184\142\229\165\150\229\138\177",
            ParaNum = 0,
            ExecuteFunc = "GM_ActivityAbyssGlimpse_PrintData",
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\229\136\183\230\150\176\229\185\182\230\137\147\229\141\176\232\189\174\230\155\191\231\186\162\231\130\185",
            ParaNum = 0,
            ExecuteFunc = "GM_ActivityAbyssGlimpse_RefreshRedDots",
            SaveConfig = false,
            AutoClose = false
          }
        }
      },
      {
        Text = "\229\164\154\229\128\141\229\137\175\230\156\172\230\180\187\229\138\168",
        MenuEntryList = {
          {
            Text = "\230\140\137\231\142\169\230\179\149\229\146\140\229\137\175\230\156\172ID\230\159\165\232\175\162\230\172\161\230\149\176",
            ParaNum = 2,
            ParaNames = {
              "\231\142\169\230\179\149\231\177\187\229\158\139(1\229\137\175\230\156\172/2\232\130\137\233\184\189)",
              "\229\137\175\230\156\172ID"
            },
            DefaultParams = {"1", "11"},
            ExecuteFunc = "GM_MultiRewardActivity_RequestData",
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\230\140\137\230\180\187\229\138\168ID\229\188\186\229\136\182\232\175\183\230\177\130\230\172\161\230\149\176",
            ParaNum = 1,
            ParaNames = {"ActivityID"},
            DefaultParams = {"1016"},
            ExecuteFunc = "GM_MultiRewardActivity_ForceRefreshCount",
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\230\137\147\229\141\176\233\133\141\231\189\174\229\146\140\230\156\141\229\138\161\231\171\175\231\138\182\230\128\129",
            ExecuteFunc = "GM_MultiRewardActivity_PrintStatus",
            SaveConfig = false,
            AutoClose = false
          }
        }
      }
    }
  },
  {
    Text = "\231\173\137\231\186\167\229\165\150\229\138\177",
    SubMenuList = {
      {
        Text = "\230\149\176\230\141\174\230\137\147\229\141\176",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\141\176\231\173\137\231\186\167\229\165\150\229\138\177\230\145\152\232\166\129",
            ExecuteFunc = "GM_LevelReward_PrintSummary"
          },
          {
            Text = "\230\137\147\229\141\176\229\133\168\233\131\168\231\173\137\231\186\167\229\165\150\229\138\177\230\149\176\230\141\174",
            ExecuteFunc = "GM_LevelReward_PrintAllData"
          },
          {
            Text = "\230\140\137\231\173\137\231\186\167\230\137\147\229\141\176\229\165\150\229\138\177\230\149\176\230\141\174",
            ExecuteFunc = "GM_LevelReward_PrintDataByLevel",
            ParaNum = 1,
            ParaNames = {
              "\231\142\169\229\174\182\231\173\137\231\186\167"
            },
            DefaultParams = {1},
            SaveConfig = false
          },
          {
            Text = "\230\137\147\229\141\176\229\133\168\233\131\168\231\173\137\231\186\167\229\165\150\229\138\177UI\230\149\176\230\141\174",
            ExecuteFunc = "GM_LevelReward_PrintAllUIData"
          }
        }
      },
      {
        Text = "\229\141\143\232\174\174\230\181\139\232\175\149",
        MenuEntryList = {
          {
            Text = "\232\175\183\230\177\130\230\156\128\230\150\176\231\173\137\231\186\167\229\165\150\229\138\177\230\149\176\230\141\174",
            ExecuteFunc = "GM_LevelReward_RequestData"
          },
          {
            Text = "\228\184\128\233\148\174\233\162\134\229\143\150\231\173\137\231\186\167\229\165\150\229\138\177",
            ExecuteFunc = "GM_LevelReward_ClaimAll"
          }
        }
      }
    }
  },
  {
    Text = "\229\165\189\230\132\159\229\186\166",
    SubMenuList = {
      {
        Text = "\229\165\189\230\132\159\229\186\166\231\179\187\231\187\159",
        MenuEntryList = {
          {
            Text = "\232\175\183\230\177\130\232\167\146\232\137\178\229\165\189\230\132\159\229\186\166",
            ExecuteFunc = "ReqAffinityInfo"
          },
          {
            Text = "\230\137\147\229\141\176\232\167\146\232\137\178\229\165\189\230\132\159\229\186\166",
            ExecuteFunc = "LogAffinityInfo"
          },
          {
            Text = "\232\175\183\230\177\130\230\140\135\230\180\190\229\138\169\230\137\139NPC",
            ExecuteFunc = "ReqAssignAssistant"
          },
          {
            Text = "\230\137\147\229\188\128\229\165\189\230\132\159\229\186\166\228\184\187\231\149\140\233\157\162",
            ExecuteFunc = "OpenAffinityMainUI"
          },
          {
            Text = "\229\133\179\233\151\173\229\165\189\230\132\159\229\186\166\228\184\187\231\149\140\233\157\162",
            ExecuteFunc = "CloseAffinityMainUI"
          },
          {
            Text = "\232\174\190\231\189\174\229\189\147\229\137\141\229\165\189\230\132\159\229\186\166\232\167\146\232\137\178UID",
            ExecuteFunc = "SetAffinityCharacterUID"
          },
          {
            Text = "\230\137\147\229\188\128\229\165\189\230\132\159\229\186\166\233\128\129\231\164\188\231\149\140\233\157\162",
            ExecuteFunc = "OpenAffinityGiftUI"
          },
          {
            Text = "\229\133\179\233\151\173\229\165\189\230\132\159\229\186\166\233\128\129\231\164\188\231\149\140\233\157\162",
            ExecuteFunc = "CloseAffinityGiftUI"
          },
          {
            Text = "\233\162\132\232\167\136\233\128\129\231\164\188\231\187\147\230\158\156",
            ExecuteFunc = "PreviewSendGift"
          },
          {
            Text = "\231\187\153\230\140\135\229\174\154\232\167\146\232\137\178\233\128\129\231\164\188",
            ExecuteFunc = "ReqSendGift"
          },
          {
            Text = "\232\175\183\230\177\130\233\162\134\229\143\150\229\165\189\230\132\159\229\186\166\229\165\150\229\138\177",
            ExecuteFunc = "ReqClaimAffinityReward"
          },
          {
            Text = "\232\174\190\231\189\174\229\165\189\230\132\159\229\186\166\229\155\158\229\191\134\229\189\149\229\176\129\233\157\162",
            ExecuteFunc = "GM_Affinity_SetCoverPhoto"
          },
          {
            Text = "\228\188\160\233\128\129\229\136\176\230\140\135\229\174\154\229\138\169\230\137\139NPC\228\189\141\231\189\174",
            ExecuteFunc = "TryTransmitToPosition"
          },
          {
            Text = "\232\174\190\231\189\174\233\187\152\232\174\164\233\149\156\229\164\180\228\189\141\231\189\174",
            ExecuteFunc = "GMSetDefaultCameraPos"
          },
          {
            Text = "\232\174\190\231\189\174\233\187\152\232\174\164\233\149\156\229\164\180\230\151\139\232\189\172",
            ExecuteFunc = "GMSetDefaultCameraRot"
          },
          {
            Text = "\232\174\190\231\189\174\232\161\168\230\188\148\233\149\156\229\164\180\228\189\141\231\189\174",
            ExecuteFunc = "GMSetPerformCameraPos"
          },
          {
            Text = "\232\174\190\231\189\174\232\161\168\230\188\148\233\149\156\229\164\180\230\151\139\232\189\172",
            ExecuteFunc = "GMSetPerformCameraRot"
          },
          {
            Text = "\229\188\128\229\167\139\232\161\168\230\188\148",
            ExecuteFunc = "GMStartPerform"
          }
        }
      },
      {
        Text = "\229\165\189\230\132\159\229\186\166\228\186\164\228\186\146",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\141\176\229\138\168\228\189\156\229\136\151\232\161\168",
            ExecuteFunc = "Affinity_PrintAnimationList"
          },
          {
            Text = "\230\137\147\229\141\176\231\186\166\228\188\154\229\136\151\232\161\168",
            ExecuteFunc = "Affinity_PrintAppointmentList"
          },
          {
            Text = "\230\137\147\229\141\176\229\155\158\229\191\134\229\189\149\229\136\151\232\161\168",
            ExecuteFunc = "Affinity_PrintMemoirList"
          },
          {
            Text = "\232\175\183\230\177\130\230\146\173\230\148\190\229\138\168\228\189\156",
            ExecuteFunc = "Affinity_PlayAnimation"
          },
          {
            Text = "\228\184\173\230\173\162\229\138\168\228\189\156",
            ExecuteFunc = "Affinity_StopAnimation"
          },
          {
            Text = "\230\168\161\230\139\159\229\174\140\230\136\144\229\143\140\228\186\186\229\138\168\228\189\156",
            ExecuteFunc = "Affinity_SimulateCoupleAction"
          },
          {
            Text = "\230\181\139\232\175\149NPC\230\139\155\229\145\188\229\134\183\229\141\180",
            ExecuteFunc = "Affinity_TestGreetCooldown"
          },
          {
            Text = "\233\135\141\231\189\174NPC\230\139\155\229\145\188\229\134\183\229\141\180",
            ExecuteFunc = "Affinity_ResetGreetCooldown"
          },
          {
            Text = "\232\191\155\229\133\165\231\186\166\228\188\154\228\187\187\229\138\161",
            ExecuteFunc = "Affinity_EnterAppointment"
          },
          {
            Text = "\229\176\157\232\175\149\232\191\155\229\133\165\231\186\166\228\188\154\231\142\169\230\179\149",
            ExecuteFunc = "Affinity_EnterRomanticDate"
          },
          {
            Text = "\233\128\154\232\191\135\228\186\164\228\186\146id\232\191\155\229\133\165\231\186\166\228\188\154\231\142\169\230\179\149",
            ExecuteFunc = "Affinity_EnterRomanticDateByInteractID"
          },
          {
            Text = "\233\128\154\232\191\135\228\186\164\228\186\146id\232\191\155\229\133\165\228\190\157\233\157\160",
            ExecuteFunc = "Affinity_EnterRelyOn"
          },
          {
            Text = "\229\176\157\232\175\149\233\128\128\229\135\186\231\186\166\228\188\154\231\142\169\230\179\149",
            ExecuteFunc = "Affinity_ExitRomanticDate"
          },
          {
            Text = "\230\137\147\229\188\128\229\138\168\228\189\156\229\136\151\232\161\168UI",
            ExecuteFunc = "Affinity_OpenAnimationListUI"
          },
          {
            Text = "\229\133\179\233\151\173\229\138\168\228\189\156\229\136\151\232\161\168UI",
            ExecuteFunc = "Affinity_CloseAnimationListUI"
          }
        }
      },
      {
        Text = "\231\186\166\228\188\154\230\161\134\230\158\182",
        MenuEntryList = {
          {
            Text = "\232\191\155\229\133\165\231\186\166\228\188\154\231\142\169\230\179\149",
            ExecuteFunc = "GMEnterRomanticDate"
          },
          {
            Text = "\233\128\128\229\135\186\231\186\166\228\188\154\231\142\169\230\179\149",
            ExecuteFunc = "GMExitRomanticDate"
          },
          {
            Text = "\229\141\149\230\156\186\231\142\169\230\179\149\229\136\135\230\141\162\229\165\179/\231\148\183\228\184\187",
            ExecuteFunc = "GMSetMainRoleGender",
            ParaNum = 1,
            ParaNames = {"\229\161\1711\229\165\179\228\184\187"}
          },
          {
            Text = "\231\186\166\228\188\154\232\183\159\233\154\143",
            ExecuteFunc = "GMRomanticDateStartFollow"
          },
          {
            Text = "\229\129\156\230\173\162\232\183\159\233\154\143",
            ExecuteFunc = "GMRomanticDateStopFollow"
          },
          {
            Text = "\231\186\166\228\188\154\231\137\181\230\137\139",
            ExecuteFunc = "GMRomanticDateStartHoldHand"
          },
          {
            Text = "\233\128\128\229\135\186\231\137\181\230\137\139",
            ExecuteFunc = "GMRomanticDateStopHoldHand"
          },
          {
            Text = "\230\146\173\230\148\190\229\165\189\230\132\159\229\186\166\229\138\168\228\189\156",
            ExecuteFunc = "GMRomanticDateStartAction",
            ParaNum = 1,
            ParaNames = {"ActionID"}
          },
          {
            Text = "\230\181\139\232\175\149\230\152\175\229\144\166\229\143\175\230\146\173\230\148\190G\231\177\187",
            ExecuteFunc = "GMRomanticDateCheckPlay",
            ParaNum = 5,
            ParaNames = {
              "Radius",
              "Height",
              "Tolerance",
              "OffsetDistance",
              "OffsetYaw"
            }
          },
          {
            Text = "\232\190\147\229\135\186\229\129\143\231\167\187\229\128\188",
            ExecuteFunc = "GMRomanticDateLogOffset"
          },
          {
            Text = "\229\143\175\232\167\134\229\140\150\230\163\128\230\181\139\231\187\147\230\158\156",
            ExecuteFunc = "GMRomanticDate_ToggleDrawCheckDebug",
            IsCheckBox = true,
            AutoClose = false
          },
          {
            Text = "\230\163\128\230\181\139\232\183\159\233\154\143\229\138\169\230\137\139\231\148\159\230\136\144\228\189\141\231\189\174",
            ExecuteFunc = "GMCheckCanSpawnAssistant"
          }
        }
      },
      {
        Text = "\229\165\189\230\132\159\229\186\166\229\155\158\229\191\134\229\189\149\228\186\139\228\187\182",
        MenuEntryList = {
          {
            Text = "\232\175\183\230\177\130\229\155\158\229\191\134\229\189\149\228\186\139\228\187\182\229\136\151\232\161\168",
            ExecuteFunc = "Affinity_RequestMemoirEventList"
          },
          {
            Text = "\232\175\183\230\177\130\233\152\133\232\175\187\229\155\158\229\191\134\229\189\149\228\186\139\228\187\182",
            ParaNum = 2,
            ParaNames = {
              "\232\167\146\232\137\178UID",
              "\228\186\139\228\187\182\230\181\129\230\176\180ID"
            },
            ExecuteFunc = "Affinity_ReadMemoirEvent"
          },
          {
            Text = "\232\175\183\230\177\130\230\148\182\232\151\143/\229\143\150\230\182\136\230\148\182\232\151\143",
            ParaNum = 3,
            ParaNames = {
              "\232\167\146\232\137\178UID",
              "\228\186\139\228\187\182\230\181\129\230\176\180ID",
              "\230\148\182\232\151\1431/\229\143\150\230\182\1360"
            },
            ExecuteFunc = "Affinity_SetMemoirFavorite"
          },
          {
            Text = "\230\137\147\229\141\176\229\141\149\228\184\170\232\167\146\232\137\178\229\155\158\229\191\134\229\189\149\228\186\139\228\187\182",
            ParaNum = 1,
            ParaNames = {
              "CharacterUID"
            },
            ExecuteFunc = "Affinity_PrintMemoirEvents"
          },
          {
            Text = "\230\137\147\229\141\176\229\133\168\233\131\168\232\167\146\232\137\178\229\155\158\229\191\134\229\189\149\228\186\139\228\187\182",
            ExecuteFunc = "Affinity_PrintAllMemoirEvents"
          }
        }
      },
      {
        Text = "\229\165\189\230\132\159\229\186\166\231\186\162\231\130\185",
        MenuEntryList = {
          {
            Text = "\230\160\135\232\174\176\233\152\182\230\174\181\229\183\178\232\175\187",
            ParaNum = 2,
            ParaNames = {"\232\167\146\232\137\178UID", "\233\152\182\230\174\181"},
            ExecuteFunc = "Affinity_ReadStage"
          },
          {
            Text = "\230\160\135\232\174\176\230\131\133\230\138\165\229\183\178\232\175\187",
            ParaNum = 4,
            ParaNames = {
              "\232\167\146\232\137\178UID",
              "\230\131\133\230\138\165ID1",
              "\230\131\133\230\138\165ID2",
              "\230\131\133\230\138\165ID3"
            },
            ExecuteFunc = "Affinity_ReadIntel"
          },
          {
            Text = "\230\160\135\232\174\176\232\175\173\233\159\179\229\183\178\232\175\187",
            ParaNum = 4,
            ParaNames = {
              "\232\167\146\232\137\178UID",
              "\232\175\173\233\159\179ID1",
              "\232\175\173\233\159\179ID2",
              "\232\175\173\233\159\179ID3"
            },
            ExecuteFunc = "Affinity_ReadVoice"
          },
          {
            Text = "\230\160\135\232\174\176\229\155\158\229\191\134\229\189\149\231\133\167\231\137\135\229\183\178\232\175\187",
            ParaNum = 4,
            ParaNames = {
              "\232\167\146\232\137\178UID",
              "\231\133\167\231\137\135ID1",
              "\231\133\167\231\137\135ID2",
              "\231\133\167\231\137\135ID3"
            },
            ExecuteFunc = "Affinity_ReadMemoirPhoto"
          },
          {
            Text = "\230\137\147\229\141\176\231\186\162\231\130\185\229\183\178\232\175\187\231\138\182\230\128\129",
            ParaNum = 1,
            ParaNames = {"\232\167\146\232\137\178UID"},
            ExecuteFunc = "Affinity_PrintRedPointInfo"
          },
          {
            Text = "\230\184\133\231\169\186\230\137\128\230\156\137\233\130\128\231\186\166\229\156\176\231\130\185\229\183\178\232\175\187",
            ExecuteFunc = "AffinityInvite_ClearAllLocationRead"
          },
          {
            Text = "\230\184\133\231\169\186\230\137\128\230\156\137\231\186\166\228\188\154\229\183\178\232\175\187",
            ExecuteFunc = "Affinity_ClearAppointmentRead"
          },
          {
            Text = "\231\186\162\231\130\185\232\176\131\232\175\149\230\151\165\229\191\151\229\188\128\229\133\179",
            ExecuteFunc = "Affinity_ToggleRedDotDebugLog",
            IsCheckBox = true,
            AutoClose = false
          }
        }
      },
      {
        Text = "\229\165\189\230\132\159\229\186\166\233\130\128\231\186\166",
        MenuEntryList = {
          {
            Text = "\230\163\128\230\159\165\233\130\128\231\186\166\232\181\132\230\160\188",
            ParaNum = 2,
            ParaNames = {"\232\167\146\232\137\178UID", "\229\156\176\231\130\185ID"},
            ExecuteFunc = "AffinityInvite_Check"
          },
          {
            Text = "\229\188\128\229\167\139\233\130\128\231\186\166",
            ParaNum = 2,
            ParaNames = {"\232\167\146\232\137\178UID", "\229\156\176\231\130\185ID"},
            ExecuteFunc = "AffinityInvite_Start"
          },
          {
            Text = "\229\143\145\233\128\129\233\130\128\231\186\166\230\182\136\230\129\175",
            ParaNum = 3,
            ParaNames = {
              "\232\167\146\232\137\178UID",
              "\229\156\176\231\130\185ID",
              "\229\137\167\230\131\133ID"
            },
            ExecuteFunc = "AffinityInvite_StartWithScenario"
          },
          {
            Text = "\231\155\180\230\142\165\229\188\128\229\167\139\233\130\128\231\186\166\231\142\169\230\179\149",
            ParaNum = 3,
            ParaNames = {
              "\232\167\146\232\137\178UID",
              "\229\156\176\231\130\185ID",
              "\229\137\167\230\131\133ID"
            },
            ExecuteFunc = "AffinityInvite_StartTransmission"
          },
          {
            Text = "\230\137\147\229\141\176\233\130\128\231\186\166\231\138\182\230\128\129",
            ExecuteFunc = "AffinityInvite_PrintState"
          },
          {
            Text = "\231\187\147\230\157\159\229\189\147\229\137\141\233\130\128\231\186\166",
            ExecuteFunc = "AffinityInvite_Exit"
          },
          {
            Text = "\230\181\139\232\175\149\233\128\129\231\164\188\232\183\179\232\191\135\229\136\134\230\148\175",
            ExecuteFunc = "AffinityInvite_TestSkipGiftBranch"
          },
          {
            Text = "\230\181\139\232\175\149\230\148\182\231\164\188\229\136\134\230\148\175",
            ExecuteFunc = "AffinityInvite_TestNormalGiftBranch"
          },
          {
            Text = "\230\181\139\232\175\149\229\155\158\231\164\188\229\136\134\230\148\175",
            ExecuteFunc = "AffinityInvite_TestReturnGiftBranch"
          },
          {
            Text = "\233\130\128\231\186\166\233\128\129\231\164\188",
            ParaNum = 4,
            ParaNames = {
              "\231\164\188\231\137\169ID1",
              "\230\149\176\233\135\1431",
              "\231\164\188\231\137\169ID2(\229\143\175\231\169\186)",
              "\230\149\176\233\135\1432(\229\143\175\231\169\186)"
            },
            ExecuteFunc = "AffinityInvite_SendGift"
          }
        }
      }
    }
  },
  {
    Text = "\231\142\169\229\174\182",
    SubMenuList = {
      {
        Text = "\232\174\190\231\189\174",
        MenuEntryList = {
          {
            Text = "\232\142\183\229\143\150\232\174\190\231\189\174",
            ParaNum = 1,
            ParaNames = {"SettingID"},
            ExecuteFunc = "GM_Setting_GetValue"
          },
          {
            Text = "\230\155\180\230\148\185\232\174\190\231\189\174",
            ParaNum = 2,
            ParaNames = {"SettingID", "Value"},
            ExecuteFunc = "GM_Setting_SetValue"
          },
          {
            Text = "\228\191\157\229\173\152\232\174\190\231\189\174",
            ExecuteFunc = "GM_Setting_SaveValue"
          },
          {
            Text = "\232\191\152\229\142\159\228\191\174\230\148\185",
            ParaNum = 1,
            ParaNames = {"SettingID"},
            ExecuteFunc = "GM_Setting_RevertChange"
          },
          {
            Text = "\232\191\152\229\142\159\229\133\168\233\131\168\228\191\174\230\148\185",
            ExecuteFunc = "GM_Setting_RevertAllChanges"
          },
          {
            Text = "\232\191\152\229\142\159\233\187\152\232\174\164",
            ParaNum = 1,
            ParaNames = {"SettingID"},
            ExecuteFunc = "GM_Setting_ResetToDefault"
          },
          {
            Text = "\229\133\168\233\131\168\232\191\152\229\142\159\233\187\152\232\174\164",
            ParaNum = 1,
            ParaNames = {"SettingID"},
            ExecuteFunc = "GM_Setting_ResetAllToDefault"
          },
          {
            Text = "\230\137\147\229\141\176\229\133\168\233\131\168\229\183\178\228\191\174\230\148\185\232\174\190\231\189\174",
            ExecuteFunc = "GM_Setting_PrintAllModifiedSettings"
          },
          {
            Text = "\230\137\147\229\141\176\229\133\168\233\131\168\232\174\190\231\189\174",
            ExecuteFunc = "GM_Setting_PrintAllSettings"
          },
          {
            Text = "\230\137\147\229\141\176\229\133\168\233\131\168\233\128\137\233\161\185",
            ExecuteFunc = "GM_Setting_PrintAllOptions"
          },
          {
            Text = "\232\142\183\229\143\150\232\135\170\229\174\154\228\185\137\232\174\190\231\189\174",
            ParaNum = 1,
            ParaNames = {"SettingID"},
            ExecuteFunc = "GM_Setting_GetCustomValue"
          },
          {
            Text = "\230\155\180\230\148\185\232\135\170\229\174\154\228\185\137\232\174\190\231\189\174",
            ParaNum = 3,
            ParaNames = {
              "SettingID",
              "Type",
              "Value"
            },
            ExecuteFunc = "GM_Setting_SetCustomValue"
          },
          {
            Text = "\230\137\147\229\141\176\229\133\168\233\131\168\232\135\170\229\174\154\228\185\137\232\174\190\231\189\174",
            ExecuteFunc = "GM_Setting_PrintAllCustomValue"
          },
          {
            Text = "\232\142\183\229\143\150\232\135\170\229\174\154\228\185\137\231\188\147\229\173\152\232\174\190\231\189\174",
            ParaNum = 1,
            ParaNames = {"SettingID"},
            ExecuteFunc = "GM_Setting_GetCustomValueCacheOnly"
          },
          {
            Text = "\230\155\180\230\148\185\232\135\170\229\174\154\228\185\137\231\188\147\229\173\152\232\174\190\231\189\174",
            ParaNum = 2,
            ParaNames = {"SettingID", "Value"},
            ExecuteFunc = "GM_Setting_SetCustomValueCacheOnly"
          },
          {
            Text = "\230\137\147\229\141\176\229\133\168\233\131\168\232\135\170\229\174\154\228\185\137\231\188\147\229\173\152\232\174\190\231\189\174",
            ExecuteFunc = "GM_Setting_PrintAllCustomValueCacheOnly"
          },
          {
            Text = "\229\133\179\233\151\173\231\148\187\232\180\168\232\174\190\231\189\174",
            ExecuteFunc = "DisableGraphicsSetting",
            IsCheckBox = true,
            SaveConfig = true,
            ExecOnStart = true
          },
          {
            Text = "\232\135\170\229\174\154\228\185\137\232\174\190\231\189\174\231\148\187\232\180\168\231\173\137\231\186\167",
            ParaNum = 1,
            ExecuteFunc = "SetGraphicsQualityLevel"
          },
          {
            Text = "\230\137\147\229\141\176\229\189\147\229\137\141\231\148\187\232\180\168\232\174\190\231\189\174\229\128\188",
            ExecuteFunc = "GraphicsSettingShowOnPanel"
          },
          {
            Text = "\232\176\131\230\149\180\229\138\168\230\128\129\229\136\134\231\186\167",
            ParaNum = 1,
            ParaNames = {"ScaleLevel"},
            ExecuteFunc = "GM_DynamicScale_SetLevel"
          },
          {
            Text = "\229\164\154\232\175\173\232\168\128\232\174\190\231\189\174\228\184\186ID",
            ExecuteFunc = "SetLanguageTypeToID"
          },
          {
            Text = "\232\174\190\231\189\174\232\129\154\231\132\166\231\129\181\230\149\143\229\186\166",
            ExecuteFunc = "SetOperationSensitivity"
          }
        }
      },
      {
        Text = "\230\142\167\229\136\182",
        MenuEntryList = {
          {
            Text = "\232\167\146\232\137\178\229\134\178\229\136\186\239\188\154\231\130\185\230\140\137\229\136\135\230\141\162",
            ExecuteFunc = "GM_PlayerControl_SetCharacterSprintToggle"
          },
          {
            Text = "\232\167\146\232\137\178\229\134\178\229\136\186\239\188\154\230\140\137\228\189\143",
            ExecuteFunc = "GM_PlayerControl_SetCharacterSprintHold"
          },
          {
            Text = "\232\167\146\232\137\178\229\134\178\229\136\186\239\188\154\230\140\137\228\189\143\229\144\142\228\191\157\230\140\129",
            ExecuteFunc = "GM_PlayerControl_SetCharacterSprintHoldLatch"
          },
          {
            Text = "\229\156\176\233\169\172\229\134\178\229\136\186\239\188\154\231\130\185\230\140\137\229\136\135\230\141\162",
            ExecuteFunc = "GM_PlayerControl_SetGroundVehicleSprintToggle"
          },
          {
            Text = "\229\156\176\233\169\172\229\134\178\229\136\186\239\188\154\230\140\137\228\189\143",
            ExecuteFunc = "GM_PlayerControl_SetGroundVehicleSprintHold"
          },
          {
            Text = "\233\163\158\233\169\172\229\134\178\229\136\186\239\188\154\231\130\185\230\140\137\229\136\135\230\141\162",
            ExecuteFunc = "GM_PlayerControl_SetFlyingVehicleSprintToggle"
          },
          {
            Text = "\233\163\158\233\169\172\229\134\178\229\136\186\239\188\154\230\140\137\228\189\143",
            ExecuteFunc = "GM_PlayerControl_SetFlyingVehicleSprintHold"
          }
        }
      },
      {
        Text = "\229\135\186\229\133\165\230\136\152",
        MenuEntryList = {
          {
            Text = "\229\188\186\229\136\182\229\164\167\229\133\165\230\136\152",
            ExecuteFunc = "ForceSpecialEnterBattle"
          },
          {
            Text = "\229\188\186\229\136\182\229\176\143\229\133\165\230\136\152",
            ExecuteFunc = "ForceNormalEnterBattle"
          },
          {
            Text = "\229\144\175\231\148\168\230\150\176\231\137\136\229\164\167\229\133\165\230\136\152",
            ExecuteFunc = "GM_EnableNewSpecialEnterBattle",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\233\128\137\231\130\185\229\143\175\232\167\134\229\140\150\229\188\128\229\133\179",
            ExecuteFunc = "ToggleExposePositionDebugViz",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\229\188\186\229\136\182\232\174\190\231\189\174\232\161\140\228\186\186BattleConfigID(\232\174\1900\230\184\133\233\153\164)",
            ExecuteFunc = "ForceSetEnterBattleConfigID",
            ParaNum = 1,
            ParaNames = {
              "ConfigID(C_NPCEnterBattleConfigTable)"
            }
          },
          {
            Text = "\229\188\186\229\136\182\231\187\147\230\157\159\230\136\152\230\150\151",
            ExecuteFunc = "GM_ForceExitBattle"
          },
          {
            Text = "\229\177\143\232\148\189\233\129\173\233\129\135\230\136\152",
            ExecuteFunc = "GM_SetBlockRandomEncounter",
            IsCheckBox = true,
            SaveConfig = true
          }
        }
      },
      {
        Text = "\230\136\152\230\150\151\230\150\176\230\137\139\229\188\149\229\175\188",
        MenuEntryList = {
          {
            Text = "\229\188\128\229\167\139\230\136\152\230\150\151\230\150\176\230\137\139\229\188\149\229\175\188",
            ParaNum = 1,
            ParaNames = {"GuideID"},
            ExecuteFunc = "GM_StartFightGuide"
          },
          {
            Text = "\229\129\156\230\173\162\230\136\152\230\150\151\230\150\176\230\137\139\229\188\149\229\175\188",
            ExecuteFunc = "GM_StopFightGuideWithUIGuide"
          },
          {
            Text = "\229\129\156\230\173\162\230\136\152\230\150\151\230\150\176\230\137\139\229\188\149\229\175\188(\228\187\133\230\136\152\230\150\151)",
            ExecuteFunc = "GM_StopFightGuide"
          },
          {
            Text = "\231\186\162\233\187\132\232\147\157\229\133\137\229\188\149\229\175\188",
            ExecuteFunc = "GM_ToggleEnemyWarningGuide",
            IsCheckBox = true,
            SaveConfig = true
          }
        }
      }
    }
  },
  {
    Text = "\232\167\146\232\137\178",
    SubMenuList = {
      {
        Text = "\229\159\186\231\161\128\228\191\161\230\129\175",
        MenuEntryList = {
          {
            Text = "UseSever",
            ExecuteFunc = "SetEnableCharacterServer",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\230\137\147\229\141\176\232\167\146\232\137\178\229\136\151\232\161\168",
            ExecuteFunc = "PrintCharacterList"
          },
          {
            Text = "\230\137\147\229\141\176\232\167\146\232\137\178Info",
            ExecuteFunc = "PrintCharacterInfo"
          },
          {
            Text = "\230\137\147\229\141\176\232\167\146\232\137\178\229\141\135\231\186\167\228\191\161\230\129\175",
            ExecuteFunc = "PrintCharacterLevelUpInfo"
          },
          {
            Text = "\232\175\183\230\177\130\232\167\146\232\137\178\229\141\135\231\186\167",
            ExecuteFunc = "CharacterLevelUp"
          },
          {
            Text = "\230\137\147\229\141\176\232\167\146\232\137\178\231\170\129\231\160\180\228\191\161\230\129\175",
            ExecuteFunc = "PrintCharacterBreakUpInfo"
          },
          {
            Text = "\232\175\183\230\177\130\232\167\146\232\137\178\231\170\129\231\160\180",
            ExecuteFunc = "CharacterBreakUp"
          },
          {
            Text = "\230\137\147\229\141\176\230\136\152\232\180\165\229\133\187\230\136\144\229\187\186\232\174\174",
            ExecuteFunc = "PrintBattleSuggest"
          }
        }
      },
      {
        Text = "\231\187\132\228\187\182\232\176\131\232\175\149",
        MenuEntryList = {
          {
            Text = "Animator",
            ExecuteFunc = "SetCompDebug_Animator"
          },
          {
            Text = "FootPlacement",
            ExecuteFunc = "SetCompDebug_FootPlacement"
          },
          {
            Text = "FootstepResponse",
            ExecuteFunc = "SetCompDebug_FootstepResponse"
          },
          {
            Text = "PostureMonitor",
            ExecuteFunc = "SetCompDebug_PostureMonitor",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "PostureCtrl",
            ExecuteFunc = "SetCompDebug_PostureCtrl"
          }
        }
      },
      {
        Text = "IK\232\176\131\232\175\149",
        MenuEntryList = {
          {
            Text = "FootIk\229\188\128\229\133\179",
            ExecuteFunc = "SetDebugEnableFootIk"
          },
          {
            Text = "HandIk\229\188\128\229\133\179",
            ExecuteFunc = "SetDebugEnableHandIk"
          },
          {
            Text = "FootIk\231\187\152\229\136\182\229\188\128\229\133\179",
            ExecuteFunc = "SetDebugEnableFootIkDraw"
          },
          {
            Text = "HandIk\231\187\152\229\136\182\229\188\128\229\133\179",
            ExecuteFunc = "SetDebugEnableHandIkDraw"
          }
        }
      },
      {
        Text = "\229\190\133\230\156\186\229\138\168\231\148\187\232\176\131\232\175\149",
        MenuEntryList = {
          {
            Text = "\229\188\186\229\136\182\232\167\166\229\143\145\231\172\172N\228\184\170\229\190\133\230\156\186SpecialAction",
            ParaNum = 2,
            ParaNames = {
              "\232\167\146\232\137\178\229\144\141",
              "SpecialAction\231\180\162\229\188\149(0-based,-1\230\184\133\233\153\164)"
            },
            ExecuteFunc = "SetDebugIdleSpecialAction"
          },
          {
            Text = "\229\129\156\230\173\162\229\190\133\230\156\186\229\138\168\231\148\187\232\176\131\232\175\149",
            ParaNum = 1,
            ParaNames = {"\232\167\146\232\137\178\229\144\141"},
            ExecuteFunc = "StopDebugIdleSpecialAction"
          }
        }
      },
      {
        Text = "\230\138\128\232\131\189\229\141\135\231\186\167",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\141\176[\232\167\146\232\137\178ID]\231\154\132\229\133\168\233\131\168\230\138\128\232\131\189\228\191\161\230\129\175",
            ParaNum = 1,
            ParaNames = {
              "CharacterID"
            },
            ExecuteFunc = "PrintSkillGrowthInfoWithCharacterID"
          },
          {
            Text = "\232\142\183\229\143\150\231\187\153[\232\167\146\232\137\178ID]\231\154\132[X]\229\143\183\230\138\128\232\131\189\229\141\135\231\186\167\230\137\128\233\156\128\230\157\144\230\150\153",
            ParaNum = 2,
            ParaNames = {
              "CharacterID",
              "SkillSlot"
            },
            ExecuteFunc = "GetMaterialForLevelUpSkill"
          }
        }
      },
      {
        Text = "\232\167\146\232\137\178\230\147\141\228\189\156",
        MenuEntryList = {
          {
            Text = "\231\158\172\231\167\187",
            ExecuteFunc = "CharacterTeleport"
          },
          {
            Text = "\232\135\170\230\157\128\239\188\136\231\171\153\231\171\139\239\188\137",
            ExecuteFunc = "SuicideNormal"
          },
          {
            Text = "\232\135\170\230\157\128\239\188\136\229\156\176\233\157\162\229\143\151\229\135\187\239\188\137",
            ExecuteFunc = "SuicideBeHit"
          },
          {
            Text = "\232\135\170\230\157\128\239\188\136\230\176\180\229\185\179\229\135\187\233\163\158\239\188\137",
            ExecuteFunc = "SuicideKnockup"
          },
          {
            Text = "\229\162\158\229\138\160\229\155\162\233\152\159\229\164\141\230\180\187\230\172\161\230\149\176",
            ExecuteFunc = "AddTeamRebirthCount",
            ParaNum = 1,
            ParaNames = {
              "RebirthPercent"
            }
          },
          {
            Text = "\229\162\158\229\138\160\231\172\172\228\184\128\228\184\170\230\173\187\228\186\161\229\164\141\230\180\187\230\172\161\230\149\176",
            ExecuteFunc = "AddFirstCharacterRebirthCount",
            ParaNum = 1,
            ParaNames = {
              "RebirthPercent"
            }
          },
          {
            Text = "\229\162\158\229\138\160\230\140\135\229\174\154\232\167\146\232\137\178\229\164\141\230\180\187\230\172\161\230\149\176",
            ExecuteFunc = "AddSingleCharacterRebirthCount",
            ParaNum = 2,
            ParaNames = {
              "CharacterID",
              "RebirthPercent"
            }
          },
          {
            Text = "\233\135\141\231\189\174\232\167\146\232\137\178",
            ExecuteFunc = "CharacterReset"
          },
          {
            Text = "\232\174\190\231\189\174\232\167\146\232\137\178\230\138\164\231\155\190\230\152\190\231\164\186\229\128\141\231\142\135",
            ExecuteFunc = "SetCharacterShieldShowRate",
            ParaNum = 1,
            ParaNames = {"Rate"}
          },
          {
            Text = "\229\189\147\229\137\141\230\142\167\229\136\182\232\167\146\232\137\178\230\152\175\229\144\166\233\154\144\232\151\143",
            ExecuteFunc = "ShowHideCurrentCharacter",
            IsCheckBox = true,
            SaveConfig = true,
            InitValue = false
          }
        }
      },
      {
        Text = "\232\175\141\231\188\128",
        MenuEntryList = {
          {
            Text = "\230\183\187\229\138\160\232\175\141\231\188\128(\229\133\165\230\136\152\231\148\159\230\149\136)",
            ParaNum = 2,
            ParaNames = {
              "CharacterID",
              "AffixID"
            },
            ExecuteFunc = "Debug_AddGMAffix"
          },
          {
            Text = "\229\188\186\229\136\182\230\183\187\229\138\160\232\175\141\231\188\128\229\136\176\229\189\147\229\137\141\232\167\146\232\137\178",
            ParaNum = 1,
            ParaNames = {"AffixID"},
            ExecuteFunc = "Debug_AddGMAffix_Immediate"
          },
          {
            Text = "\231\167\187\233\153\164GM\232\175\141\231\188\128",
            ParaNum = 1,
            ParaNames = {
              "CharacterID"
            },
            ExecuteFunc = "Debug_ClearGMAffix"
          },
          {
            Text = "\232\175\141\231\188\128\229\143\175\232\167\134",
            ExecuteFunc = "Debug_SetAffixVisible",
            IsCheckBox = true,
            SaveConfig = true
          }
        }
      },
      {
        Text = "\229\177\158\230\128\167",
        MenuEntryList = {
          {
            Text = "\229\177\158\230\128\167\228\191\174\230\148\185[CharID,Att,add,multi]",
            ExecuteFunc = "Attribute_ChangeCharacterBattleAttribute"
          },
          {
            Text = "MonsterStunToLimit",
            ExecuteFunc = "Attribute_MonsterStunToLimit"
          },
          {
            Text = "\230\152\190\231\164\186\230\137\128\230\156\137\231\142\169\229\174\182\229\177\158\230\128\167\229\136\157\229\167\139",
            ExecuteFunc = "Attribute_Debug_Role_ShowAttributeInitValue"
          },
          {
            Text = "\230\152\190\231\164\186\230\137\128\230\156\137\231\142\169\229\174\182\229\177\158\230\128\167",
            ExecuteFunc = "Attribute_Debug_Role_ShowAttributeCurrentValue"
          },
          {
            Text = "\230\152\190\231\164\186\230\137\128\230\156\137\230\128\170\231\137\169\229\177\158\230\128\167\229\136\157\229\167\139",
            ExecuteFunc = "Attribute_Debug_Monster_ShowAttributeInitValue"
          },
          {
            Text = "\230\152\190\231\164\186\230\137\128\230\156\137\230\128\170\231\137\169\229\177\158\230\128\167",
            ExecuteFunc = "Attribute_Debug_Monster_ShowAttributeCurrentValue"
          },
          {
            Text = "\230\152\190\231\164\186\230\137\128\230\156\137\230\182\178\233\147\182\229\177\158\230\128\167\229\136\157\229\167\139",
            ExecuteFunc = "Attribute_Debug_SCS_ShowAttributeInitValue"
          },
          {
            Text = "\230\152\190\231\164\186\230\137\128\230\156\137\230\182\178\233\147\182\229\177\158\230\128\167",
            ExecuteFunc = "Attribute_Debug_SCS_ShowAttributeCurrentValue"
          }
        }
      },
      {
        Text = "Buff",
        MenuEntryList = {
          {
            Text = "\230\137\128\230\156\137\230\128\170\231\137\169\230\183\187\229\138\160Buff[ID,Lev,Time]",
            ExecuteFunc = "Buff_PlayerApplyBuffToAllEnemy"
          },
          {
            Text = "\229\175\185\232\135\170\232\186\171\230\183\187\229\138\160Buff[ID,Lev,Time]",
            ExecuteFunc = "Buff_PlayerApplyBuffToSelf"
          },
          {
            Text = "\230\137\128\230\156\137\231\142\169\229\174\182\230\183\187\229\138\160Buff[ID,Lev,Time]",
            ExecuteFunc = "Buff_PlayerApplyBuffToAll"
          },
          {
            Text = "\231\142\169\229\174\182\231\167\187\233\153\164\232\135\170\232\186\171Buff[ID]",
            ExecuteFunc = "Buff_PlayerRemoveBuff"
          },
          {
            Text = "\230\148\187\229\135\187\233\187\152\232\174\164\231\187\153\229\175\185\230\150\185BuffApplyID[BuffApplyID]",
            ExecuteFunc = "Buff_EnableAllTargetApplyBuffID"
          },
          {
            Text = "\230\148\187\229\135\187\233\187\152\232\174\164\231\187\153\229\175\185\230\150\185BuffApplyID[1]",
            ExecuteFunc = "Buff_EnableAllTargetApplyBuffID1"
          },
          {
            Text = "\230\148\187\229\135\187\233\187\152\232\174\164\231\187\153\232\135\170\229\183\177BuffApplyID[BuffApplyID]",
            ExecuteFunc = "Buff_EnableAllCauserApplyBuffID"
          },
          {
            Text = "\230\148\187\229\135\187\233\187\152\232\174\164\231\187\153\232\135\170\229\183\177BuffApplyID[2]",
            ExecuteFunc = "Buff_EnableAllCauserApplyBuffID2"
          }
        }
      },
      {
        Text = "\231\154\174\232\130\164",
        MenuEntryList = {
          {
            Text = "\228\184\180\230\151\182\232\174\190\231\189\174\232\163\133\233\133\141\231\154\174\232\130\164",
            ParaNum = 2,
            ParaNames = {
              "PawnID",
              "AssembleSkinID"
            },
            ExecuteFunc = "CharacterSkin_SetAssembleSkinID"
          },
          {
            Text = "Runtime\229\136\135\230\141\162\231\154\174\232\130\164",
            ParaNum = 2,
            ParaNames = {"PawnID", "SkinID"},
            ExecuteFunc = "CharacterSkin_ApplyRuntimeSkin"
          }
        }
      },
      {
        Text = "\231\188\150\233\152\159",
        MenuEntryList = {
          {
            Text = "\232\174\190\231\189\174\228\184\187\232\167\146",
            ExecuteFunc = "CharacterTeam_SetMainRoleToTeam"
          },
          {
            Text = "\230\137\147\229\188\128\231\188\150\233\152\159\231\149\140\233\157\162",
            ExecuteFunc = "CharacterTeam_JumpToTeamSubModule",
            AutoClose = true
          },
          {
            Text = "\230\151\165\229\191\151\230\137\147\229\141\176\229\189\147\229\137\141\233\152\159\228\188\141",
            ExecuteFunc = "CharacterTeam_PrintCurrentTeam"
          },
          {
            Text = "\230\151\165\229\191\151\230\137\147\229\141\176\230\137\128\230\156\137\233\152\159\228\188\141",
            ExecuteFunc = "CharacterTeam_PrintAllTeam"
          },
          {
            Text = "\229\188\186\229\136\182\229\136\135\229\136\176[X]\229\143\183\228\189\141\232\167\146\232\137\178",
            ExecuteFunc = "CharacterTeam_ForceChangeToIdx"
          },
          {
            Text = "\229\136\135\230\141\162\233\152\159\228\188\141[teamIndex]",
            ExecuteFunc = "CharacterTeam_SwitchTeam"
          },
          {
            Text = "\232\174\190\231\189\174\231\188\150\233\152\159",
            ParaNum = 2,
            ParaNames = {"TeamID", "1,2,3,..."},
            ExecuteFunc = "CharacterTeam_SetTeam"
          },
          {
            Text = "\230\155\180\230\148\185[index]\229\143\183\233\152\159\228\188\141\229\144\141\229\173\151[newName]",
            ParaNum = 2,
            ParaNames = {"TeamID", "newName"},
            ExecuteFunc = "CharacterTeam_ChangeTeamName"
          },
          {
            Text = "\232\174\190\231\189\174\229\189\147\229\137\141\233\152\159\228\188\1411\229\143\183\228\189\141\232\167\146\232\137\178",
            ParaNum = 1,
            ParaNames = {
              "CharacterID"
            },
            ExecuteFunc = "CharacterTeam_ChangeToIdx1"
          },
          {
            Text = "\232\174\190\231\189\174\229\189\147\229\137\141\233\152\159\228\188\1412\229\143\183\228\189\141\232\167\146\232\137\178",
            ParaNum = 1,
            ParaNames = {
              "CharacterID"
            },
            ExecuteFunc = "CharacterTeam_ChangeToIdx2"
          },
          {
            Text = "\232\174\190\231\189\174\229\189\147\229\137\141\233\152\159\228\188\1413\229\143\183\228\189\141\232\167\146\232\137\178",
            ParaNum = 1,
            ParaNames = {
              "CharacterID"
            },
            ExecuteFunc = "CharacterTeam_ChangeToIdx3"
          },
          {
            Text = "\232\174\190\231\189\174\229\189\147\229\137\141\233\152\159\228\188\1414\229\143\183\228\189\141\232\167\146\232\137\178",
            ParaNum = 1,
            ParaNames = {
              "CharacterID"
            },
            ExecuteFunc = "CharacterTeam_ChangeToIdx4"
          },
          {
            Text = "\231\188\150\233\152\159\230\181\139\232\175\149 2+2",
            ExecuteFunc = "CoaxialTest_Enable2Plus2",
            IsCheckBox = true,
            SaveConfig = true,
            AutoClose = false
          },
          {
            Text = "\231\188\150\233\152\159\230\181\139\232\175\149 n+m",
            ExecuteFunc = "CoaxialTest_EnableNM",
            IsCheckBox = true,
            SaveConfig = true,
            AutoClose = false
          },
          {
            Text = "n+m 1\229\143\183\228\189\141\229\144\142\229\143\176\230\148\175\230\143\180",
            ExecuteFunc = "CoaxialTest_SetNMBackstage1",
            IsCheckBox = true,
            SaveConfig = true,
            AutoClose = false
          },
          {
            Text = "n+m 2\229\143\183\228\189\141\229\144\142\229\143\176\230\148\175\230\143\180",
            ExecuteFunc = "CoaxialTest_SetNMBackstage2",
            IsCheckBox = true,
            SaveConfig = true,
            AutoClose = false
          },
          {
            Text = "n+m 3\229\143\183\228\189\141\229\144\142\229\143\176\230\148\175\230\143\180",
            ExecuteFunc = "CoaxialTest_SetNMBackstage3",
            IsCheckBox = true,
            SaveConfig = true,
            AutoClose = false
          },
          {
            Text = "n+m 4\229\143\183\228\189\141\229\144\142\229\143\176\230\148\175\230\143\180",
            ExecuteFunc = "CoaxialTest_SetNMBackstage4",
            IsCheckBox = true,
            SaveConfig = true,
            AutoClose = false
          }
        }
      },
      {
        Text = "\228\184\180\230\151\182\231\188\150\233\152\159\230\181\139\232\175\149",
        MenuEntryList = {
          {
            Text = "\232\142\183\229\143\150\229\137\175\230\156\172\228\184\180\230\151\182\231\188\150\233\152\159",
            ExecuteFunc = "CharacterTeam_GetLittleGameTeam",
            ParaNum = 1,
            ParaNames = {
              "\229\137\175\230\156\172\231\177\187\229\158\139"
            }
          },
          {
            Text = "\232\174\190\231\189\174\229\137\175\230\156\172\228\184\180\230\151\182\231\188\150\233\152\159",
            ExecuteFunc = "CharacterTeam_SetLittleGameTeam",
            ParaNum = 2,
            ParaNames = {
              "\229\137\175\230\156\172\231\177\187\229\158\139",
              "\231\188\150\233\152\159Index"
            }
          },
          {
            Text = "\232\174\190\231\189\174\229\137\175\230\156\172\228\184\180\230\151\182\231\188\150\233\152\159\229\174\157\231\159\179",
            ExecuteFunc = "CharacterTeam_SetLittleGameTeam_Gem",
            ParaNum = 4,
            ParaNames = {
              "\229\137\175\230\156\172\231\177\187\229\158\139",
              "\232\167\146\232\137\178Index",
              "\229\174\157\231\159\179Slot",
              "\229\174\157\231\159\179ID"
            }
          },
          {
            Text = "\232\142\183\229\143\150\233\128\154\231\188\137\228\187\164\228\184\180\230\151\182\231\188\150\233\152\159",
            ExecuteFunc = "CharacterTeam_GetWantedPosterTeam",
            ParaNum = 1,
            ParaNames = {
              "\233\128\154\231\188\137\228\187\164ID"
            }
          },
          {
            Text = "\232\174\190\231\189\174\233\128\154\231\188\137\228\187\164\228\184\180\230\151\182\231\188\150\233\152\159",
            ExecuteFunc = "CharacterTeam_SetWantedPosterTeam",
            ParaNum = 2,
            ParaNames = {
              "\233\128\154\231\188\137\228\187\164ID",
              "\231\188\150\233\152\159Index"
            }
          },
          {
            Text = "\232\174\190\231\189\174\233\128\154\231\188\137\228\187\164\228\184\180\230\151\182\231\188\150\233\152\159\229\174\157\231\159\179",
            ExecuteFunc = "CharacterTeam_SetWantedPosterTeam_Gem",
            ParaNum = 4,
            ParaNames = {
              "\233\128\154\231\188\137\228\187\164ID",
              "\232\167\146\232\137\178Index",
              "\229\174\157\231\159\179Slot",
              "\229\174\157\231\159\179ID"
            }
          },
          {
            Text = "\232\142\183\229\143\150\230\183\177\230\184\138\229\137\175\230\156\172\228\184\180\230\151\182\231\188\150\233\152\159",
            ExecuteFunc = "CharacterTeam_GetDeepGameTeam",
            ParaNum = 1,
            ParaNames = {
              "\230\136\191\233\151\180\229\143\183list"
            }
          },
          {
            Text = "\232\174\190\231\189\174\230\183\177\230\184\138\229\137\175\230\156\172\228\184\180\230\151\182\231\188\150\233\152\159",
            ExecuteFunc = "CharacterTeam_SetDeepGameTeam",
            ParaNum = 2,
            ParaNames = {
              "\230\136\191\233\151\180\229\143\183",
              "\231\188\150\233\152\159Index"
            }
          },
          {
            Text = "\232\174\190\231\189\174\230\183\177\230\184\138\229\137\175\230\156\172\228\184\180\230\151\182\231\188\150\233\152\159\229\174\157\231\159\179",
            ExecuteFunc = "CharacterTeam_SetDeepGameTeam_Gem",
            ParaNum = 4,
            ParaNames = {
              "\230\136\191\233\151\180\229\143\183",
              "\232\167\146\232\137\178Index",
              "\229\174\157\231\159\179Slot",
              "\229\174\157\231\159\179ID"
            }
          },
          {
            Text = "\232\174\190\231\189\174\229\143\153\228\186\139\229\137\175\230\156\172\228\187\187\229\138\161\231\188\150\233\152\159",
            ExecuteFunc = "CharacterTeam_SetMapTeam",
            ParaNum = 1,
            ParaNames = {"\231\188\150\233\152\159id"}
          },
          {
            Text = "\232\174\190\231\189\174\229\164\167\228\184\150\231\149\140\228\187\187\229\138\161\228\184\180\230\151\182\231\188\150\233\152\159",
            ExecuteFunc = "CharacterTeam_SetWorldTeam",
            ParaNum = 1,
            ParaNames = {"\231\188\150\233\152\159id"}
          },
          {
            Text = "\229\136\135\230\141\162\229\155\158\231\142\169\229\174\182\231\188\150\233\152\159",
            ExecuteFunc = "CharacterTeam_ChangeToNormalTeam"
          }
        }
      },
      {
        Text = "\229\174\157\231\159\179",
        MenuEntryList = {
          {
            Text = "\232\163\133\233\133\141\229\174\157\231\159\179",
            ParaNum = 4,
            ParaNames = {
              "TeamIndex",
              "CharacterIndex",
              "GemSlot",
              "GemID"
            },
            ExecuteFunc = "Gem_SetGem"
          },
          {
            Text = "\230\137\147\229\141\176\229\174\157\231\159\179\232\163\133\233\133\141\228\191\161\230\129\175",
            ParaNum = 1,
            ParaNames = {"TeamIndex"},
            ExecuteFunc = "Gem_PrintGemInfo"
          },
          {
            Text = "\228\184\128\233\148\174\232\163\133\233\133\141",
            ParaNum = 1,
            ParaNames = {"TeamIndex"},
            ExecuteFunc = "Gem_ApplyRecommendGem"
          },
          {
            Text = "\233\162\132\232\167\136\231\188\150\233\152\159\229\174\157\231\159\179\239\188\136\229\141\149\228\186\186\239\188\137",
            ParaNum = 3,
            ParaNames = {
              "TeamIndex",
              "CharacterIndex",
              "CharacterID"
            },
            ExecuteFunc = "Gem_GetTempTeamGemInfoBySingle"
          },
          {
            Text = "\233\162\132\232\167\136\231\188\150\233\152\159\229\174\157\231\159\179\239\188\136\229\191\171\230\141\183\231\188\150\233\152\159\239\188\137[TeamIndex, ID1|ID2|...]",
            ParaNum = 2,
            ParaNames = {
              "TeamIndex",
              "CharacterIDs"
            },
            ExecuteFunc = "Gem_GetTempTeamGemInfoByList"
          },
          {
            Text = "\230\137\147\229\141\176\232\163\133\233\133\141\231\138\182\230\128\129",
            ParaNum = 4,
            ParaNames = {
              "TeamIndex",
              "CharacterIndex",
              "GemSlot",
              "GemID"
            },
            ExecuteFunc = "Gem_PrintGemApplyingState"
          },
          {
            Text = "\230\137\147\229\141\176\229\174\157\231\159\179\230\142\168\232\141\144\229\128\188",
            ParaNum = 2,
            ParaNames = {
              "CharacterID",
              "GemID"
            },
            ExecuteFunc = "Gem_PrintGemTagValue"
          },
          {
            Text = "\230\137\147\229\141\176\230\137\128\230\156\137\229\174\157\231\159\179\230\142\168\232\141\144\229\128\188",
            ParaNum = 1,
            ParaNames = {
              "CharacterID"
            },
            ExecuteFunc = "Gem_PrintAllGemTagValue"
          },
          {
            Text = "\232\142\183\229\143\150\230\137\128\230\156\137\229\174\157\231\159\179",
            ExecuteFunc = "Gem_GetAllGems"
          }
        }
      },
      {
        Text = "\229\143\151\229\135\187",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\141\176\229\143\151\229\135\187\228\191\161\230\129\175",
            ExecuteFunc = "Defense_PrintLogBeHitInfo",
            IsCheckBox = true,
            SaveConfig = true
          }
        }
      },
      {
        Text = "GameEffect",
        MenuEntryList = {
          {
            Text = "\229\133\179\233\151\173\230\138\128\232\131\189CutScene",
            ExecuteFunc = "GE_Close_Debug_EnableSequencePlay"
          },
          {
            Text = "\229\188\128\229\144\175\230\138\128\232\131\189CutScene",
            ExecuteFunc = "GE_Open_Debug_EnableSequencePlay"
          },
          {
            Text = "\229\133\179\233\151\173\230\138\128\232\131\189CameraMove",
            ExecuteFunc = "GE_Close_Debug_EnableCameraMove"
          },
          {
            Text = "\229\188\128\229\144\175\230\138\128\232\131\189CameraMove",
            ExecuteFunc = "GE_Open_Debug_EnableCameraMove"
          },
          {
            Text = "\228\189\191\231\148\168ID\233\135\141\232\189\189GE",
            ExecuteFunc = "GE_RequestHotReload_ByMetaDataKey"
          },
          {
            Text = "\228\189\191\231\148\168\232\183\175\229\190\132\233\135\141\232\189\189GE",
            ExecuteFunc = "GE_RequestHotReload_ByAssetPath"
          },
          {
            Text = "\230\146\173\230\148\190GE",
            ParaNum = 1,
            ParaNames = {"EffectID"},
            ExecuteFunc = "GE_PlayGameEffect"
          },
          {
            Text = "\229\190\170\231\142\175\230\146\173\230\148\190GE",
            ParaNum = 1,
            ParaNames = {"EffectID"},
            ExecuteFunc = "GE_PlayGameEffectLooping"
          },
          {
            Text = "\229\129\156\230\173\162GE",
            ParaNum = 1,
            ParaNames = {"Handle"},
            ExecuteFunc = "GE_StopGameEffect"
          }
        }
      },
      {
        Text = "\230\182\178\233\147\182\228\187\191\231\148\159\229\147\129",
        MenuEntryList = {
          {
            Text = "\230\183\187\229\138\160\230\182\178\233\147\182\228\187\191\231\148\159\229\147\129",
            ExecuteFunc = "SilverCreature_AddSCS"
          },
          {
            Text = "\230\183\187\230\187\161\230\182\178\233\147\182\228\187\191\231\148\159\229\147\129",
            ExecuteFunc = "SilverCreature_FullFillSCS"
          },
          {
            Text = "\231\167\187\233\153\164\230\182\178\233\147\182\228\187\191\231\148\159\229\147\129",
            ExecuteFunc = "SilverCreature_RemoveSCS"
          },
          {
            Text = "\230\184\133\231\169\186\230\182\178\233\147\182\228\187\191\231\148\159\229\147\129",
            ExecuteFunc = "SilverCreature_RemoveAllSCS"
          }
        }
      },
      {
        Text = "\230\138\128\232\131\189",
        MenuEntryList = {
          {
            Text = "\230\138\128\232\131\189\231\187\132\231\173\137\231\186\167[InstID,SkillGroupID,Level]",
            ParaNum = 3,
            ParaNames = {
              "InstID",
              "SkillGroupID",
              "Level"
            },
            ExecuteFunc = "SkillGrowth_Debug_UpdateSkillGroupLevel"
          }
        }
      },
      {
        Text = "\231\169\182\230\158\129\230\137\139",
        MenuEntryList = {
          {
            Text = "\231\187\152\229\136\182\231\169\182\230\158\129\230\137\139\232\140\131\229\155\180",
            ExecuteFunc = "Absorb_DrawTraceRange",
            IsCheckBox = true,
            SaveConfig = true
          }
        }
      },
      {
        Text = "\229\164\169\232\181\139",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\141\176\232\167\146\232\137\178\229\136\151\232\161\168",
            ExecuteFunc = "PrintCharacterList"
          },
          {
            Text = "\230\137\147\229\141\176\232\138\130\231\130\185\228\191\161\230\129\175[\232\167\146\232\137\178ID,\232\138\130\231\130\185ID(opt)]",
            ParaNum = 2,
            ParaNames = {"char_id", "node_id"},
            ExecuteFunc = "PrintTalentNodeInfo"
          },
          {
            Text = "\232\175\183\230\177\130\229\141\135\231\186\167\232\138\130\231\130\185[\232\167\146\232\137\178ID,\232\138\130\231\130\185ID]",
            ParaNum = 2,
            ParaNames = {"char_id", "node_id"},
            ExecuteFunc = "RequestTalentNodeLevelUp"
          }
        }
      },
      {
        Text = "\229\145\189\229\186\167",
        MenuEntryList = {
          {
            Text = "\230\159\165\232\175\162\229\145\189\229\186\167",
            ExecuteFunc = "GMQueryConstellation"
          },
          {
            Text = "\230\191\128\230\180\187\229\145\189\229\186\167[\232\167\146\232\137\178ID,\229\145\189\229\186\167\231\130\185]",
            ExecuteFunc = "GMActiveConstellation"
          }
        }
      },
      {
        Text = "\228\184\180\230\151\182\232\167\146\232\137\178",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\141\176\232\167\146\232\137\178\229\136\151\232\161\168",
            ExecuteFunc = "PrintTempCharacterList"
          },
          {
            Text = "\230\137\147\229\141\176\229\177\158\230\128\167[\232\167\146\232\137\178TID,\229\177\158\230\128\167\230\158\154\228\184\190(opt)]",
            ExecuteFunc = "TempCharacterOutsideAttribute_PrintAttribute"
          },
          {
            Text = "\230\137\147\229\141\176\232\175\166\231\187\134\229\177\158\230\128\167[\232\167\146\232\137\178TID,\229\177\158\230\128\167\230\158\154\228\184\190(opt)]",
            ExecuteFunc = "TempCharacterOutsideAttribute_PrintAttribute_Verbose"
          },
          {
            Text = "\229\188\128\229\144\175\229\136\151\232\161\168\229\188\185\231\170\151[\232\167\146\232\137\178TID,\229\177\149\231\164\186\229\133\165\229\143\163(opt),\229\174\140\230\149\180\229\136\151\232\161\168(opt)]",
            ExecuteFunc = "TempCharacterOutsideAttribute_DisplayList"
          }
        }
      }
    }
  },
  {
    Text = "\229\177\128\229\164\150\229\177\158\230\128\167",
    SubMenuList = {
      {
        Text = "\232\167\146\232\137\178",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\141\176\232\167\146\232\137\178\229\136\151\232\161\168",
            ExecuteFunc = "CharacterOutsideAttribute_PrintCharacter"
          },
          {
            Text = "\230\137\147\229\141\176\229\177\158\230\128\167[\232\167\146\232\137\178TID,\229\177\158\230\128\167\230\158\154\228\184\190(opt)]",
            ExecuteFunc = "CharacterOutsideAttribute_PrintAttribute"
          },
          {
            Text = "\230\137\147\229\141\176\232\175\166\231\187\134\229\177\158\230\128\167[\232\167\146\232\137\178TID,\229\177\158\230\128\167\230\158\154\228\184\190(opt)]",
            ExecuteFunc = "CharacterOutsideAttribute_PrintAttribute_Verbose"
          },
          {
            Text = "\229\188\128\229\144\175\229\136\151\232\161\168\229\188\185\231\170\151[\232\167\146\232\137\178TID,\229\177\149\231\164\186\229\133\165\229\143\163(opt),\229\174\140\230\149\180\229\136\151\232\161\168(opt)]",
            ExecuteFunc = "CharacterOutsideAttribute_DisplayList"
          }
        }
      },
      {
        Text = "\233\162\132\232\167\136\232\167\146\232\137\178",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\141\176\232\167\146\232\137\178\229\136\151\232\161\168",
            ExecuteFunc = "PreviewCharacterOutsideAttribute_PrintCharacter"
          },
          {
            Text = "\230\137\147\229\141\176\229\177\158\230\128\167[\232\167\146\232\137\178TID,\229\177\158\230\128\167\230\158\154\228\184\190(opt)]",
            ExecuteFunc = "PreviewCharacterOutsideAttribute_PrintAttribute"
          },
          {
            Text = "\230\137\147\229\141\176\232\175\166\231\187\134\229\177\158\230\128\167[\232\167\146\232\137\178TID,\229\177\158\230\128\167\230\158\154\228\184\190(opt)]",
            ExecuteFunc = "PreviewCharacterOutsideAttribute_PrintAttribute_Verbose"
          },
          {
            Text = "\229\188\128\229\144\175\229\136\151\232\161\168\229\188\185\231\170\151[\232\167\146\232\137\178TID,\229\177\149\231\164\186\229\133\165\229\143\163(opt),\229\174\140\230\149\180\229\136\151\232\161\168(opt)]",
            ExecuteFunc = "PreviewCharacterOutsideAttribute_DisplayList"
          }
        }
      },
      {
        Text = "\228\184\180\230\151\182\232\167\146\232\137\178",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\141\176\232\167\146\232\137\178\229\136\151\232\161\168",
            ExecuteFunc = "TempCharacterOutsideAttribute_PrintCharacter"
          },
          {
            Text = "\230\137\147\229\141\176\229\177\158\230\128\167[\232\167\146\232\137\178TID,\229\177\158\230\128\167\230\158\154\228\184\190(opt)]",
            ExecuteFunc = "TempCharacterOutsideAttribute_PrintAttribute"
          },
          {
            Text = "\230\137\147\229\141\176\232\175\166\231\187\134\229\177\158\230\128\167[\232\167\146\232\137\178TID,\229\177\158\230\128\167\230\158\154\228\184\190(opt)]",
            ExecuteFunc = "TempCharacterOutsideAttribute_PrintAttribute_Verbose"
          },
          {
            Text = "\229\188\128\229\144\175\229\136\151\232\161\168\229\188\185\231\170\151[\232\167\146\232\137\178TID,\229\177\149\231\164\186\229\133\165\229\143\163(opt),\229\174\140\230\149\180\229\136\151\232\161\168(opt)]",
            ExecuteFunc = "TempCharacterOutsideAttribute_DisplayList"
          }
        }
      },
      {
        Text = "\230\182\178\233\147\182\231\148\159\231\137\169",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\141\176\230\182\178\233\147\182\231\148\159\231\137\169\229\136\151\232\161\168",
            ExecuteFunc = "SilverCreatureOutsideAttribute_PrintSilverCreature"
          },
          {
            Text = "\230\137\147\229\141\176\229\177\158\230\128\167[UID,\229\177\158\230\128\167\230\158\154\228\184\190(opt)]",
            ExecuteFunc = "SilverCreatureOutsideAttribute_PrintAttribute"
          },
          {
            Text = "\230\137\147\229\141\176\232\175\166\231\187\134\229\177\158\230\128\167[UID,\229\177\158\230\128\167\230\158\154\228\184\190(opt)]",
            ExecuteFunc = "SilverCreatureOutsideAttribute_PrintAttribute_Verbose"
          },
          {
            Text = "\229\188\128\229\144\175\229\136\151\232\161\168\229\188\185\231\170\151[UID,\229\177\149\231\164\186\229\133\165\229\143\163(opt),\229\174\140\230\149\180\229\136\151\232\161\168(opt)]",
            ExecuteFunc = "SilverCreatureOutsideAttribute_DisplayList"
          }
        }
      },
      {
        Text = "\233\128\154\231\188\137\228\187\164\230\182\178\233\147\182\231\148\159\231\137\169",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\141\176\230\182\178\233\147\182\231\148\159\231\137\169\229\136\151\232\161\168",
            ExecuteFunc = "WantedSilverCreatureOutsideAttribute_PrintSilverCreature"
          },
          {
            Text = "\230\137\147\229\141\176\229\177\158\230\128\167[UID,\229\177\158\230\128\167\230\158\154\228\184\190(opt)]",
            ExecuteFunc = "WantedSilverCreatureOutsideAttribute_PrintAttribute"
          },
          {
            Text = "\230\137\147\229\141\176\232\175\166\231\187\134\229\177\158\230\128\167[UID,\229\177\158\230\128\167\230\158\154\228\184\190(opt)]",
            ExecuteFunc = "WantedSilverCreatureOutsideAttribute_PrintAttribute_Verbose"
          },
          {
            Text = "\229\188\128\229\144\175\229\136\151\232\161\168\229\188\185\231\170\151[UID,\229\177\149\231\164\186\229\133\165\229\143\163(opt),\229\174\140\230\149\180\229\136\151\232\161\168(opt)]",
            ExecuteFunc = "WantedSilverCreatureOutsideAttribute_DisplayList"
          }
        }
      }
    }
  },
  {
    Text = "\229\137\167\230\131\133",
    SubMenuList = {
      {
        Text = "\229\159\186\231\161\128",
        MenuEntryList = {
          {
            Text = "\230\139\137\232\181\183\229\137\167\230\131\133\n(\233\157\158D\231\177\187)",
            ExecuteFunc = "ControllerPlayScenario",
            AutoClose = true,
            ParaNum = 1,
            ParaNames = {
              "ScenarioInstanceID"
            }
          },
          {
            Text = "\230\139\137\232\181\183\229\137\167\230\131\133\233\147\190\n(\233\157\158D\231\177\187)",
            ExecuteFunc = "ControllerPlayScenarioList",
            AutoClose = true,
            ParaNum = 1,
            ParaNames = {
              "ScenarioInstanceIDs"
            }
          },
          {
            Text = "\230\154\130\229\129\156/\230\129\162\229\164\141\229\137\167\230\131\133",
            ExecuteFunc = "PauseOrResumeScenario",
            AutoClose = true,
            ParaNum = 1,
            ParaNames = {
              "ScenarioInstanceIDs"
            }
          },
          {
            Text = "\229\129\156\230\173\162\229\137\167\230\131\133",
            ExecuteFunc = "StopScenario",
            AutoClose = true,
            ParaNum = 1,
            ParaNames = {
              "ScenarioInstanceIDs"
            }
          },
          {
            Text = "\229\136\135\230\141\162\229\137\167\230\131\133\229\136\134\231\186\167",
            ExecuteFunc = "SwitchScenarioScaleLevel",
            AutoClose = true,
            ParaNum = 1,
            ParaNames = {"Level"}
          },
          {
            Text = "\230\138\138D\231\177\187\231\167\187\229\136\176\229\142\159\231\130\185",
            ExecuteFunc = "ShowDScenarioBubble",
            AutoClose = true
          },
          {
            Text = "\228\188\160\233\128\129\229\136\176\229\137\167\230\131\133\228\189\141\231\189\174",
            ExecuteFunc = "JumpToScenario",
            AutoClose = true
          },
          {
            Text = "\229\137\167\230\131\133\228\189\141\231\189\174\231\148\159\230\136\144\229\156\176\230\157\191",
            ExecuteFunc = "MakeScenarioFloor",
            AutoClose = true
          },
          {
            Text = "RawPlay",
            ExecuteFunc = "PlayScenario",
            AutoClose = true,
            ParaNum = 1,
            ParaNames = {
              "ScenarioInstanceID"
            }
          },
          {
            Text = "RawPlayList\n(\233\157\158D\231\177\187)",
            ExecuteFunc = "PlayScenarioList",
            AutoClose = true,
            ParaNum = 1,
            ParaNames = {
              "ScenarioInstanceIDs"
            }
          },
          {
            Text = "LightWeightPlay",
            ExecuteFunc = "LightWeightPlay",
            AutoClose = true,
            ParaNum = 1,
            ParaNames = {
              "ScenarioInstanceID"
            }
          },
          {
            Text = "\233\162\132\229\138\160\232\189\189\229\137\167\230\131\133",
            ExecuteFunc = "PrepareAssets",
            AutoClose = true,
            ParaNum = 1,
            ParaNames = {
              "ScenarioInstanceID"
            }
          },
          {
            Text = "\230\140\135\229\174\154\228\189\141\231\189\174\230\139\137\232\181\183\229\137\167\230\131\133\n(\233\157\158D\231\177\187)",
            ExecuteFunc = "ControllerPlayScenarioWithPos",
            AutoClose = true,
            ParaNum = 4,
            ParaNames = {
              "ScenarioInstanceID",
              "X",
              "Y",
              "Z"
            }
          },
          {
            Text = "\229\135\134\229\164\135\229\144\142\230\139\137\232\181\183\229\137\167\230\131\133\n(\233\157\158D\231\177\187)",
            ExecuteFunc = "PrepareAndPlayScenario",
            AutoClose = true,
            ParaNum = 3,
            ParaNames = {
              "ScenarioInstanceID",
              "TaskType",
              "TaskIdInTaskType"
            }
          }
        }
      },
      {
        Text = "\229\138\159\232\131\189\230\181\139\232\175\149",
        MenuEntryList = {
          {
            Text = "\230\181\139\232\175\149D\231\177\187\233\128\131\232\183\145",
            ExecuteFunc = "TestScenarioEscape",
            AutoClose = true,
            ParaNum = 1,
            ParaNames = {
              "ScenarioInstanceIDs"
            }
          },
          {
            Text = "\229\136\135\230\141\162\230\152\175\229\144\166\231\130\185\229\135\187\230\151\182\233\135\141\231\189\174\231\137\169\231\144\134",
            ExecuteFunc = "ToggleResetPhysicsOnPreClick",
            AutoClose = true
          },
          {
            Text = "\229\136\135\230\141\162\229\164\154\232\175\173\232\168\128\230\152\175\229\144\166\233\156\128\232\166\129\232\161\165\229\134\133\229\174\185\230\151\182\233\149\191",
            ExecuteFunc = "TogglebChangeContentTime",
            AutoClose = true
          },
          {
            Text = "\229\136\135\230\141\162PlayAudio\230\137\147\229\141\176AudioTransStatus",
            ExecuteFunc = "TogglePrintAudioTransStatus",
            AutoClose = true
          },
          {
            Text = "\230\181\139\232\175\149\229\135\134\229\164\135LUA\232\181\132\228\186\167",
            ExecuteFunc = "TestPrepareAssets",
            AutoClose = true,
            ParaNum = 1,
            ParaNames = {
              "ScenarioInstanceIDs"
            }
          },
          {
            Text = "\230\181\139\232\175\149\229\135\134\229\164\135\229\133\168\233\135\143\232\181\132\228\186\167",
            ExecuteFunc = "TestPrepareFullAssets",
            AutoClose = true,
            ParaNum = 1,
            ParaNames = {
              "ScenarioInstanceIDs"
            }
          },
          {
            Text = "\230\181\139\232\175\149\230\137\167\232\161\140\228\184\139\228\184\170Node",
            ExecuteFunc = "TestResumeNextNode",
            AutoClose = true
          },
          {
            Text = "\230\154\130\229\129\156/\230\129\162\229\164\141\232\167\134\233\162\145",
            ExecuteFunc = "PauseOrResumeVideo",
            AutoClose = true
          },
          {
            Text = "\229\177\143\232\148\189\230\146\173\230\148\190\233\157\158F\231\177\187\229\137\167\230\131\133",
            ExecuteFunc = "BlockControllerPlayNonFScenario",
            IsCheckBox = true,
            SaveConfig = false,
            InitValue = false
          },
          {
            Text = "\232\167\134\233\162\145\232\183\179\232\189\172\229\136\176\230\159\144\228\184\128\230\151\182\233\151\180",
            ExecuteFunc = "JumpToVideoTime",
            AutoClose = true,
            ParaNum = 1,
            ParaNames = {"Time"}
          },
          {
            Text = "\232\174\190\231\189\174\230\183\187\229\138\160\230\181\129\233\128\129\228\189\141\231\189\174\230\152\175\229\144\166\231\148\159\230\149\136",
            ExecuteFunc = "EnableAddViewLocation",
            AutoClose = true,
            ParaNum = 1,
            ParaNames = {"Enable"}
          },
          {
            Text = "\232\174\190\231\189\174\230\152\175\229\144\166\229\188\128\229\144\175D\231\177\187\229\136\134\229\184\167",
            ExecuteFunc = "EnableDPlayerSplitFrame",
            AutoClose = true,
            ParaNum = 1,
            ParaNames = {"Enable"}
          },
          {
            Text = "\232\174\190\231\189\174\230\152\175\229\144\166\229\188\128\229\144\175D\231\177\187\229\143\175\232\167\134\229\140\150\232\176\131\232\175\149",
            ExecuteFunc = "EnableDPlayerVisualDebug",
            AutoClose = true,
            ParaNum = 1,
            ParaNames = {"Enable"}
          },
          {
            Text = "\230\181\139\232\175\149\233\187\145\229\186\149\231\153\189\229\173\151\232\189\174\230\146\173",
            ExecuteFunc = "GMOpenMultiTextStoryByGameplaySystem",
            AutoClose = true,
            ParaNum = 3,
            ParaNames = {
              "TextIDList",
              "TextTimeList",
              "FadeType"
            }
          },
          {
            Text = "LookAtMulti",
            ExecuteFunc = "LookAtMulti",
            AutoClose = true,
            ParaNum = 0,
            ParaNames = {}
          }
        }
      },
      {
        Text = "\229\137\167\230\131\133\228\184\187\232\167\146\230\128\167\229\136\171",
        MenuEntryList = {
          {
            Text = "\229\165\179\228\184\187",
            ExecuteFunc = "SetPreviewScenarioGenderWithFemale",
            AutoClose = false
          },
          {
            Text = "\231\148\183\228\184\187",
            ExecuteFunc = "SetPreviewScenarioGenderWithMale",
            AutoClose = false
          },
          {
            Text = "\228\189\191\231\148\168\230\184\184\230\136\143\228\184\173\231\142\169\229\174\182\230\128\167\229\136\171",
            ExecuteFunc = "SetPreviewScenarioGenderWithPlayerInfoGender",
            AutoClose = false
          }
        }
      }
    }
  },
  {
    Text = "\228\187\187\229\138\161\231\179\187\231\187\159",
    SubMenuList = {
      {
        Text = "\231\179\187\231\187\159",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\188\128\228\187\187\229\138\161debug\232\190\147\229\135\186",
            ExecuteFunc = "OpenTaskDebug",
            AutoClose = false,
            SaveConfig = true,
            IsCheckBox = true,
            ExecOnStart = true
          },
          {
            Text = "\230\137\147\229\188\128\228\187\187\229\138\161\232\191\189\232\184\170\230\151\165\229\191\151\232\190\147\229\135\186",
            ExecuteFunc = "OpenTaskNavDebug",
            AutoClose = false,
            SaveConfig = true,
            IsCheckBox = true
          },
          {
            Text = "\230\137\147\229\141\176\230\137\128\230\156\137\228\187\187\229\138\161\229\136\176\230\151\165\229\191\151",
            ExecuteFunc = "GMLogAllTask"
          },
          {
            Text = "\230\137\147\229\141\176\228\187\187\229\138\161\230\149\176\233\135\143",
            ExecuteFunc = "GMLogTaskCount"
          }
        }
      },
      {
        Text = "Task",
        MenuEntryList = {
          {
            Text = "\229\174\140\230\136\144\229\189\147\229\137\141\232\191\189\232\184\170Task(NAV)",
            ExecuteFunc = "FinishCurrentNavTask",
            AutoClose = false
          },
          {
            Text = "\229\174\140\230\136\144\229\189\147\229\137\141\232\191\189\232\184\170Step(NAV)",
            ExecuteFunc = "FinishCurrentNavStep",
            AutoClose = false,
            ParaNum = 1,
            ParaNames = {
              "ScenarioInstanceID"
            }
          },
          {
            Text = "\229\174\140\230\136\144\231\155\174\230\160\135Task",
            ExecuteFunc = "FinishTargetTask",
            AutoClose = false,
            ParaNum = 1,
            ParaNames = {"TaskID"}
          },
          {
            Text = "\229\188\128\229\144\175\230\159\144\228\184\170\228\187\187\229\138\161",
            ExecuteFunc = "StartTargetTask",
            AutoClose = false,
            ParaNum = 1,
            ParaNames = {"TaskID"}
          },
          {
            Text = "\229\174\140\230\136\144\231\155\174\230\160\135Step",
            ExecuteFunc = "FinishTargetStep",
            AutoClose = false,
            ParaNum = 1,
            ParaNames = {"StepID"}
          },
          {
            Text = "\229\188\128\229\167\139\228\187\187\229\138\161\229\185\182\230\142\168\232\191\155\229\136\176\230\159\144\228\184\170step",
            ExecuteFunc = "StartTargetStep",
            AutoClose = false,
            ParaNum = 1,
            ParaNames = {"StepID"}
          },
          {
            Text = "\230\191\128\230\180\187\230\159\144\228\184\170\228\187\187\229\138\161",
            ExecuteFunc = "TaskActive"
          },
          {
            Text = "\233\135\141\231\189\174\230\159\144\228\184\170\228\187\187\229\138\161",
            ExecuteFunc = "TaskReset"
          },
          {
            Text = "\230\140\137POIRegion\229\174\158\228\190\139ID\228\188\160\233\128\129",
            ExecuteFunc = "GM_ActivatePOITaskRegionByInstanceID",
            AutoClose = true,
            ParaNum = 1,
            ParaNames = {
              "POIRegionInstanceID"
            }
          },
          {
            Text = "\230\140\137InstanceFilter\230\168\161\230\157\191\232\167\166\229\143\145/\229\143\150\230\182\136\230\142\146\233\153\164",
            ExecuteFunc = "GM_TriggerInstanceFilterByTemplateID",
            AutoClose = true,
            ParaNum = 2,
            ParaNames = {
              "TemplateID",
              "Enable(1/0,\231\169\186=\229\136\135\230\141\162)"
            }
          },
          {
            Text = "\230\140\137\228\187\187\229\138\161\231\156\159\229\174\158\232\183\175\229\190\132\229\136\155\229\187\186\230\140\129\228\185\133\229\140\150\229\175\185\232\177\161",
            ExecuteFunc = "GM_TriggerTaskPersistentByID",
            AutoClose = true,
            ParaNum = 4,
            ParaNames = {
              "TaskType",
              "TaskID",
              "PersistentTableID(\231\169\186=\233\135\141\230\148\190\229\189\147\229\137\141Step)",
              "StepID(\228\187\187\229\138\161\228\184\141\229\173\152\229\156\168\230\151\182\229\187\186\228\187\187\229\138\161)"
            }
          },
          {
            Text = "\230\154\130\229\129\156\228\187\187\229\138\161\231\179\187\231\187\159",
            ExecuteFunc = "StopTaskInfoSystem"
          },
          {
            Text = "\233\135\141\229\144\175\228\187\187\229\138\161\231\179\187\231\187\159",
            ExecuteFunc = "RestartTaskInfoSystem"
          },
          {
            Text = "\229\155\158\233\128\128\229\136\176\233\135\141\231\153\187\229\173\152\230\161\163\231\130\185(\230\156\141\229\138\161\229\153\168)",
            ExecuteFunc = "GM_DebugRollbackTaskToSavePoint",
            ParaNum = 2,
            ParaNames = {
              "TaskType(\228\184\187\231\186\191\229\161\1711)",
              "TaskID"
            },
            AutoClose = false
          },
          {
            Text = "\230\168\161\230\139\159\228\184\139\229\143\14531107004(\228\187\133\229\174\162\230\136\183\231\171\175)",
            ExecuteFunc = "GM_DebugSimulateTaskStep31107004",
            AutoClose = false
          },
          {
            Text = "\232\142\183\229\143\150\233\135\141\231\189\174\231\130\185ID",
            ExecuteFunc = "GetPersistentResetID"
          },
          {
            Text = "\232\174\190\231\189\174\228\187\187\229\138\161\229\143\152\233\135\143",
            ExecuteFunc = "SetTaskLocalVariable"
          }
        }
      },
      {
        Text = "TaskAction\230\181\139\232\175\149",
        MenuEntryList = {
          {
            Text = "\232\191\144\232\161\140TaskAction",
            ExecuteFunc = "GM_TaskAction_Run",
            AutoClose = false,
            ParaNum = 4,
            ParaNames = {
              "ActionTypeID",
              "client_param1",
              "client_param2",
              "client_param3"
            }
          },
          {
            Text = "\229\129\156\230\173\162TaskAction",
            ExecuteFunc = "GM_TaskAction_Stop",
            AutoClose = false,
            ParaNum = 1,
            ParaNames = {"RunnerID"}
          },
          {
            Text = "\229\129\156\230\173\162\229\133\168\233\131\168TaskAction",
            ExecuteFunc = "GM_TaskAction_StopAll",
            AutoClose = false
          }
        }
      },
      {
        Text = "POITaskRegion",
        MenuEntryList = {
          {
            Text = "\230\152\190\231\164\186\229\189\147\229\137\141\228\187\187\229\138\161\230\191\128\230\180\187\229\140\186\229\159\159",
            ExecuteFunc = "ShowPOITaskRegion"
          },
          {
            Text = "\231\155\180\230\142\165\230\191\128\230\180\187POI\229\140\186\229\159\159(InstanceID)",
            ExecuteFunc = "GM_ActivePOITaskRegionByInstanceID",
            AutoClose = true,
            ParaNum = 1,
            ParaNames = {"InstanceID"}
          },
          {
            Text = "\229\188\128\229\144\175POI\229\140\186\229\159\159\228\186\139\228\187\182\229\177\143\232\148\189",
            ExecuteFunc = "AcquirePOITaskRegionEventSuppression",
            AutoClose = false
          },
          {
            Text = "\229\133\179\233\151\173POI\229\140\186\229\159\159\228\186\139\228\187\182\229\177\143\232\148\189",
            ExecuteFunc = "ReleasePOITaskRegionEventSuppression",
            AutoClose = false
          },
          {
            Text = "\229\177\143\232\148\189POT\229\140\186\229\159\159\229\138\159\232\131\189",
            ExecuteFunc = "DisablePOTTaslRegion"
          }
        }
      },
      {
        Text = "UI",
        MenuEntryList = {
          {
            Text = "\233\128\154\232\191\135\228\187\187\229\138\161ID\230\137\147\229\188\128\228\187\187\229\138\161\233\157\162\230\157\191",
            ExecuteFunc = "Debug_OpenTaskPanelByTaskID"
          },
          {
            Text = "\230\137\147\229\188\128\228\187\187\229\138\161\229\138\168\231\148\187\229\188\185\231\170\151",
            ExecuteFunc = "Debug_TaskPopupAnimation",
            AutoClose = true,
            ParaNum = 2,
            ParaNames = {
              "TaskID",
              "0~2\232\161\168\231\164\186\229\188\128\229\167\139,\229\174\140\230\136\144,\229\164\177\232\180\165"
            }
          },
          {
            Text = "\230\137\147\229\188\128POI\228\187\187\229\138\161\229\188\185\231\170\151",
            ExecuteFunc = "Debug_POITaskPopupAnimation",
            AutoClose = true,
            ParaNum = 1,
            ParaNames = {"TaskID"}
          },
          {
            Text = "\230\137\147\229\188\128\228\187\187\229\138\161\229\188\185\231\170\151(LevelAction)",
            ExecuteFunc = "Debug_PlayTaskPopupByLevelAction",
            AutoClose = true,
            ParaNum = 3,
            ParaNames = {
              "\228\187\187\229\138\161\231\177\187\229\158\139(GameTaskType)",
              "TaskID",
              "TaskPopupID(C_TaskPopupTable)"
            }
          }
        }
      },
      {
        Text = "\228\187\187\229\138\161\229\175\188\232\136\170\231\186\191",
        MenuEntryList = {
          {
            Text = "\230\152\190\231\164\186\229\175\188\232\136\170\231\186\191",
            ExecuteFunc = "TryShowTaskGuideLine"
          },
          {
            Text = "\233\154\144\232\151\143\229\175\188\232\136\170\231\186\191",
            ExecuteFunc = "TryHideTaskGuideLine"
          }
        }
      },
      {
        Text = "\228\187\187\229\138\161\231\155\184\230\156\186\229\174\158\228\190\139\233\133\141\231\189\174\230\181\139\232\175\149",
        MenuEntryList = {
          {
            Text = "\228\187\187\229\138\161\231\155\184\230\156\186\229\174\158\228\190\139\233\133\141\231\189\174\230\139\137\232\181\183",
            ExecuteFunc = "GM_TaskCameraActionInstance_ConfigTest"
          }
        }
      }
    }
  },
  {
    Text = "\228\186\164\228\186\146\231\137\169\231\155\184\229\133\179",
    SubMenuList = {
      {
        Text = "\228\186\164\228\186\146\231\137\169\229\159\186\231\177\187",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\188\128\230\137\128\230\156\137\228\186\164\228\186\146\231\137\169\231\154\132debug\229\138\159\232\131\189",
            ExecuteFunc = "OpenAllInterActingDebug",
            AutoClose = false,
            SaveConfig = true,
            IsCheckBox = true
          },
          {
            Text = "\229\136\135\230\141\162\230\140\135\229\174\154\231\177\187\229\158\139\228\186\164\228\186\146\231\137\169Debug\229\188\128\229\133\179",
            ExecuteFunc = "OpenTargetTypeInteractingObjectDebug",
            AutoClose = false
          },
          {
            Text = "\229\136\135\230\141\162\230\140\135\229\174\154\231\177\187\229\158\139\228\186\164\228\186\146\230\150\185\229\188\143\231\154\132Debug\229\188\128\229\133\179",
            ExecuteFunc = "OpenTargetTypeInteractingConditionDebug",
            AutoClose = false
          },
          {
            Text = "\229\188\186\229\136\182\230\155\191\230\141\162\230\142\137\230\137\128\230\156\137\228\186\164\228\186\146\231\137\169Actor",
            ExecuteFunc = "ReplaceAllInteractingActor",
            AutoClose = false,
            SaveConfig = true,
            IsCheckBox = true
          },
          {
            Text = "\229\133\179\233\151\173\230\138\147\229\143\150\230\151\182\231\160\180\229\157\143\229\143\175\231\160\180\229\157\143\231\137\169",
            ExecuteFunc = "CloseAsyncTraceDuringHolding",
            AutoClose = false,
            SaveConfig = true,
            IsCheckBox = true
          }
        }
      },
      {
        Text = "\231\137\169\231\144\134\230\181\139\232\175\149",
        MenuEntryList = {
          {
            Text = "\229\136\155\229\187\186\228\184\180\230\151\182\230\181\139\232\175\149\228\186\164\228\186\146\231\137\169",
            ExecuteFunc = "CreateTemplateItem",
            AutoClose = false
          },
          {
            Text = "\229\136\155\229\187\186\229\159\186\231\161\128\231\137\169\231\144\134\228\186\164\228\186\146\231\137\169",
            ExecuteFunc = "CreatePhysicsBaseItem",
            AutoClose = false
          },
          {
            Text = "\229\136\155\229\187\186\230\156\186\229\133\179\231\137\169\231\144\134\228\186\164\228\186\146\231\137\169",
            ExecuteFunc = "CreatePhysicsPuzzleItem",
            AutoClose = false
          },
          {
            Text = "\229\136\155\229\187\186\230\156\186\229\133\179\233\157\158\231\137\169\231\144\134\228\186\164\228\186\146\231\137\169",
            ExecuteFunc = "CreateUnPhysicsPuzzleItem",
            AutoClose = false
          },
          {
            Text = "\230\184\133\231\144\134",
            ExecuteFunc = "ClearPhysicsItem",
            AutoClose = false
          },
          {
            Text = "\232\167\163\233\153\164\231\137\169\231\144\134\230\149\176\233\135\143\233\153\144\229\136\182",
            ExecuteFunc = "RemovePhysicsLimit",
            AutoClose = false
          },
          {
            Text = "\230\152\190\231\164\186\231\137\169\231\144\134\229\141\160\231\148\168",
            ExecuteFunc = "DebugPhysicsOccupy",
            AutoClose = false
          }
        }
      },
      {
        Text = "\228\186\164\228\186\146\231\137\169\230\128\167\232\131\189\230\181\139\232\175\149",
        MenuEntryList = {
          {
            Text = "\229\136\155\229\187\186\230\181\139\232\175\149\230\138\155\229\176\132\231\137\169",
            ExecuteFunc = "CreateTestProjectile",
            AutoClose = false
          },
          {
            Text = "\230\138\155\229\176\132\231\137\169\228\189\191\231\148\168\230\168\161\230\139\159",
            ExecuteFunc = "ChangeProjectileBySimulate",
            AutoClose = false
          },
          {
            Text = "\230\138\155\229\176\132\231\137\169\228\189\191\231\148\168\231\137\169\231\144\134",
            ExecuteFunc = "ChangeProjectileByPhysics",
            AutoClose = false
          },
          {
            Text = "\230\138\155\229\176\132\231\137\169\233\154\143\230\156\186\230\150\189\229\138\155",
            ExecuteFunc = "ProjectileTestApplyForce",
            AutoClose = false
          },
          {
            Text = "\230\138\155\229\176\132\231\137\169\231\137\169\231\144\134\229\133\168\229\188\128",
            ExecuteFunc = "ProjectileTestOpenPhysics",
            AutoClose = false
          },
          {
            Text = "\230\138\155\229\176\132\231\137\169\231\137\169\231\144\134\229\133\168\229\133\179",
            ExecuteFunc = "ProjectileTestClosePhysics",
            AutoClose = false
          },
          {
            Text = "\230\138\155\229\176\132\231\137\169\229\188\128\229\144\175CCD",
            ExecuteFunc = "ProjectileTestOpenCCD",
            AutoClose = false
          },
          {
            Text = "\230\138\155\229\176\132\231\137\169\229\133\179\233\151\173CCD",
            ExecuteFunc = "ProjectileTestCloseCCD",
            AutoClose = false
          },
          {
            Text = "\230\138\155\229\176\132\231\137\169\232\174\190\231\189\174\230\168\161\230\139\159\229\136\157\233\128\159\229\186\166",
            ExecuteFunc = "ProjectileSetSpeed",
            AutoClose = false
          },
          {
            Text = "\230\138\155\229\176\132\231\137\169\232\174\190\231\189\174\231\137\169\231\144\134\229\134\178\233\135\143",
            ExecuteFunc = "ProjectileSetImpulse",
            AutoClose = false
          },
          {
            Text = "\229\136\155\229\187\186\230\138\155\229\176\132\231\137\169\229\164\141\230\157\130\230\181\139\232\175\149\229\156\186\230\153\175",
            ExecuteFunc = "CreateProjectileComplexTestScene",
            AutoClose = false
          },
          {
            Text = "\230\137\167\232\161\140\229\141\149\228\184\170\231\137\169\231\144\134",
            ExecuteFunc = "ProjectileComplexTest_SinglePhysics",
            AutoClose = false
          },
          {
            Text = "\230\137\167\232\161\140\229\164\154\228\184\170\231\137\169\231\144\134",
            ExecuteFunc = "ProjectileComplexTest_MultiplePhysics",
            AutoClose = false
          },
          {
            Text = "\230\137\167\232\161\140\229\141\149\228\184\170\232\191\144\229\138\168\229\173\166",
            ExecuteFunc = "ProjectileComplexTest_SingleKinematics",
            AutoClose = false
          },
          {
            Text = "\231\148\159\230\136\144\229\133\168\233\135\143\228\186\164\228\186\146\231\137\169",
            ExecuteFunc = "CreateAllInteractingObjectTest",
            AutoClose = false
          },
          {
            Text = "\230\184\133\231\144\134",
            ExecuteFunc = "ProjectileComplexTest_Clear",
            AutoClose = false
          }
        }
      },
      {
        Text = "\228\186\164\228\186\146\231\137\169\231\138\182\230\128\129\229\173\152\229\130\168",
        MenuEntryList = {
          {
            Text = "\229\173\152\229\130\168\228\186\164\228\186\146\231\137\169\231\138\182\230\128\129",
            ExecuteFunc = "GM_SetInteracviveData"
          }
        }
      },
      {
        Text = "\230\188\148\229\145\152\231\177\187\228\186\164\228\186\146\231\137\169",
        MenuEntryList = {
          {
            Text = "\229\136\155\229\187\186\230\188\148\229\145\152\231\177\187\228\186\164\228\186\146\231\137\169",
            ExecuteFunc = "GM_CreateInteractingPlotActor"
          },
          {
            Text = "\230\146\173\230\148\190\229\137\167\230\131\133",
            ExecuteFunc = "GM_InteractingPlotActor_PlayScenario"
          },
          {
            Text = "\233\148\128\230\175\129\230\188\148\229\145\152\231\177\187\228\186\164\228\186\146\231\137\169",
            ExecuteFunc = "GM_DestroyPlotActor"
          }
        }
      },
      {
        Text = "\232\167\130\229\175\159\231\142\169\230\179\149",
        MenuEntryList = {
          {
            Text = "\229\138\160\232\189\189\232\167\130\229\175\159\229\174\158\228\190\139",
            ExecuteFunc = "GM_CI_LoadCaseInspectInstance"
          },
          {
            Text = "\229\188\128\229\167\139\232\167\130\229\175\159\229\174\158\228\190\139",
            ExecuteFunc = "GM_CI_StartCaseInspectInstance"
          },
          {
            Text = "\229\141\184\232\189\189\232\167\130\229\175\159\229\174\158\228\190\139",
            ExecuteFunc = "GM_CI_UnloadCaseInspectInstance"
          },
          {
            Text = "\230\137\147\229\188\128\230\152\190\229\189\177\231\129\175debug",
            ExecuteFunc = "GM_CI_EnableALSDebug"
          },
          {
            Text = "\229\133\179\233\151\173\230\152\190\229\189\177\231\129\175debug",
            ExecuteFunc = "GM_CI_DisableALSDebug"
          },
          {
            Text = "\230\137\147\229\188\128\230\152\190\229\189\177\231\129\175",
            ExecuteFunc = "GM_CI_EnableALS"
          },
          {
            Text = "\229\133\179\233\151\173\230\152\190\229\189\177\231\129\175",
            ExecuteFunc = "GM_CI_DisableALS"
          },
          {
            Text = "\229\136\135\230\141\162\230\152\190\229\189\177\231\129\175",
            ExecuteFunc = "GM_CI_SwitchALS"
          }
        }
      },
      {
        Text = "\228\186\164\228\186\146\228\188\164\229\174\179",
        MenuEntryList = {
          {
            Text = "\230\179\168\229\134\140GM\231\155\145\229\144\172\228\186\164\228\186\146\228\188\164\229\174\179\228\186\139\228\187\182",
            ExecuteFunc = "GM_RegisterOnInteractiveDamaged",
            ParaNum = 0,
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\231\142\169\229\174\182\228\189\141\231\189\174\228\186\167\231\148\159\231\144\131\229\189\162\228\186\164\228\186\146\228\188\164\229\174\179",
            ExecuteFunc = "GM_GenerateSphereInteractiveDamage",
            ParaNum = 5,
            ParaNames = {
              "Roll,Pitch,Yaw",
              "\228\188\164\229\174\179\230\186\144\231\177\187\229\158\139",
              "\228\188\164\229\174\179\229\128\188\231\177\187\229\158\139",
              "\228\188\164\229\174\179\229\128\188",
              "\231\144\131\229\189\162\229\141\138\229\190\132"
            },
            DefaultParams = {
              "0,0,0",
              "1",
              "0",
              "1",
              "200"
            },
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\231\142\169\229\174\182\228\189\141\231\189\174\228\186\167\231\148\159\229\156\134\230\159\177\229\189\162\228\186\164\228\186\146\228\188\164\229\174\179",
            ExecuteFunc = "GM_GenerateCylinderInteractiveDamage",
            ParaNum = 6,
            ParaNames = {
              "Roll,Pitch,Yaw",
              "\228\188\164\229\174\179\230\186\144\231\177\187\229\158\139",
              "\228\188\164\229\174\179\229\128\188\231\177\187\229\158\139",
              "\228\188\164\229\174\179\229\128\188",
              "\229\156\134\230\159\177\229\141\138\229\190\132",
              "\229\156\134\230\159\177\229\141\138\233\171\152"
            },
            DefaultParams = {
              "0,0,0",
              "1",
              "0",
              "1",
              "200",
              "100"
            },
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\231\142\169\229\174\182\228\189\141\231\189\174\228\186\167\231\148\159\230\150\185\229\189\162\228\186\164\228\186\146\228\188\164\229\174\179",
            ExecuteFunc = "GM_GenerateBoxInteractiveDamage",
            ParaNum = 5,
            ParaNames = {
              "Roll,Pitch,Yaw",
              "\228\188\164\229\174\179\230\186\144\231\177\187\229\158\139",
              "\228\188\164\229\174\179\229\128\188\231\177\187\229\158\139",
              "\228\188\164\229\174\179\229\128\188",
              "HalfX,HalfY,HalfZ"
            },
            DefaultParams = {
              "0,0,0",
              "1",
              "0",
              "1",
              "200,200,200"
            },
            SaveConfig = false,
            AutoClose = false
          }
        }
      }
    }
  },
  {
    Text = "\232\161\140\228\186\186\230\139\188\232\163\157",
    SubMenuList = {
      {
        Text = "\232\161\140\228\186\186\230\139\188\232\163\157",
        MenuEntryList = {
          {
            Text = "\229\188\186\229\136\182PC\229\185\179\229\143\176",
            ExecuteFunc = "SetVATForcePC",
            AutoClose = true
          },
          {
            Text = "\229\188\186\229\136\182Mobile\229\185\179\229\143\176",
            ExecuteFunc = "SetVATForceMobile",
            AutoClose = true
          },
          {
            Text = "\231\148\159\230\136\144\232\161\140\228\186\186",
            ExecuteFunc = "SpawnPedestrianActor",
            AutoClose = true
          },
          {
            Text = "\231\148\159\230\136\144\232\161\140\228\186\186(\231\161\174\229\174\154\230\128\167)",
            ExecuteFunc = "SpawnPedestrianActorDeterministic",
            AutoClose = true
          },
          {
            Text = "\231\148\159\230\136\144\232\161\140\228\186\186(\231\161\174\229\174\154\230\128\167+LOD)",
            ExecuteFunc = "SpawnPedestrianActorDeterministicWithForcedLOD",
            ParaNum = 2,
            ParaNames = {"GroupID", "ForcedLOD"},
            AutoClose = true
          },
          {
            Text = "\233\154\168\230\169\159\230\144\173\233\133\141",
            ExecuteFunc = "PedestrianActorChange",
            AutoClose = true
          },
          {
            Text = "\229\164\150\232\167\130\230\140\135\229\174\154(ForPG)",
            ExecuteFunc = "PedestrianAvatarChangeAppearance",
            AutoClose = true
          },
          {
            Text = "\230\156\141\232\163\133\230\141\162\232\137\178",
            ExecuteFunc = "PedestrianAvatarChangeClothColor",
            AutoClose = true
          },
          {
            Text = "\231\154\174\232\130\164\230\141\162\232\137\178",
            ExecuteFunc = "PedestrianAvatarChangeSkinColor",
            AutoClose = true
          },
          {
            Text = "\229\176\157\232\175\149\230\152\190\231\164\186\228\184\128\228\184\170Socket\231\154\132\228\189\141\231\189\174",
            ExecuteFunc = "UnitTestActorSetShowSocketName"
          },
          {
            Text = "\231\148\159\230\136\144\230\137\128\230\156\137\231\187\132\229\144\136",
            ExecuteFunc = "SpawnAllAppearanceCombinations",
            ParaNum = 1,
            ParaNames = {"GroupID"},
            AutoClose = true
          },
          {
            Text = "\230\184\133\231\144\134\230\137\128\230\156\137\231\187\132\229\144\136",
            ExecuteFunc = "ClearAppearanceCombinations",
            AutoClose = true
          }
        }
      },
      {
        Text = "\229\138\168\231\148\187\230\142\167\229\136\182",
        MenuEntryList = {
          {
            Text = "\229\136\135\230\141\162\228\184\139\228\184\128\228\184\170\229\138\168\231\148\187",
            ExecuteFunc = "UnitTestActorRandomAnimation"
          },
          {
            Text = "\230\140\137\233\152\159\229\136\151\228\190\157\230\172\161\230\146\173\230\148\190\228\184\139\228\184\128\228\184\170\229\138\168\231\148\187",
            ExecuteFunc = "UnitTestActorPlayQueueAnimation"
          }
        }
      },
      {
        Text = "\230\137\185\233\135\143\230\181\139\232\175\149",
        MenuEntryList = {
          {
            Text = "Preorder",
            ExecuteFunc = "VAT_MultiTest_Preord"
          },
          {
            Text = "\231\148\159\230\136\144\232\161\140\228\186\186\231\159\169\233\152\181",
            ExecuteFunc = "VAT_MultiTest_SpawnMatrix"
          },
          {
            Text = "\231\148\159\230\136\144\229\183\174\229\188\130\232\161\140\228\186\186\231\159\169\233\152\181",
            ExecuteFunc = "VAT_MultiTest_SpawnMatrixDiff"
          },
          {
            Text = "\231\148\159\230\136\144\229\133\168\233\135\143\229\183\174\229\188\130\232\161\140\228\186\186\231\159\169\233\152\181",
            ExecuteFunc = "VAT_MultiTest_SpawnMatrixDiffAll"
          }
        }
      }
    }
  },
  {
    Text = "\230\128\167\232\131\189\229\136\134\230\158\144",
    SubMenuList = {
      {
        Text = "\228\184\138\230\138\165",
        MenuEntryList = {
          {
            Text = "FreeModeAfterLogin",
            ExecuteFunc = "RenderAfterLoginMemReport"
          },
          {
            Text = "FreeModeAfterEnterMap",
            ExecuteFunc = "RenderAfterEnterMapMemReport"
          },
          {
            Text = "FreeModeAfterPlay",
            ExecuteFunc = "RenderAfterPlayMemReport"
          },
          {
            Text = "BattleAfterLogin",
            ExecuteFunc = "BattleAfterLoginMemReport"
          },
          {
            Text = "BattleAfterEnterMap",
            ExecuteFunc = "BattleAfterEnterMapMemReport"
          },
          {
            Text = "BattleAfterPlay",
            ExecuteFunc = "BattleAfterPlayMemReport"
          },
          {Text = "Mem\228\184\138\230\138\165", ExecuteFunc = "MemReport"}
        }
      },
      {
        Text = "\230\148\182\233\155\134",
        MenuEntryList = {
          {
            Text = "\229\184\167\231\142\135\229\188\128\229\133\179",
            ExecuteFunc = "ShowFPS",
            IsCheckBox = true,
            InitValue = false
          },
          {
            Text = "\232\167\163\233\153\164\233\153\144\229\184\167",
            ExecuteFunc = "LimitFrame",
            IsCheckBox = true,
            InitValue = false
          },
          {
            Text = "MemReport",
            ExecuteFunc = "ExecuteMemReport"
          },
          {
            Text = "\230\160\135\232\174\176\231\139\188\228\186\186",
            ExecuteFunc = "ShowWolf"
          },
          {
            Text = "\228\188\160\233\128\129\229\136\176\232\173\166\229\177\128",
            ExecuteFunc = "JumpToPoliceOffice"
          },
          {
            Text = "\228\188\160\233\128\129\229\136\176\229\146\150\229\149\161\233\166\134",
            ExecuteFunc = "JumpToCafe"
          },
          {
            Text = "\229\188\128\229\167\139\230\148\182\233\155\134UTrace",
            ExecuteFunc = "StartTrace"
          },
          {
            Text = "\231\187\147\230\157\159\230\148\182\233\155\134UTrace",
            ExecuteFunc = "StopTrace"
          },
          {
            Text = "\229\188\128\229\167\139\230\148\182\233\155\134LuaProfiler",
            ExecuteFunc = "StartProfiler"
          },
          {
            Text = "\231\187\147\230\157\159\230\148\182\233\155\134LuaProfiler",
            ExecuteFunc = "StopProfiler"
          },
          {
            Text = "\229\188\128\229\167\139\232\174\176\229\189\149\229\134\133\229\173\152\230\151\182\233\151\180\230\136\179",
            ExecuteFunc = "RecordLLMTimeStampStart"
          },
          {
            Text = "\231\187\147\230\157\159\232\174\176\229\189\149\229\134\133\229\173\152\230\151\182\233\151\180\230\136\179",
            ExecuteFunc = "RecordLLMTimeStampEnd"
          },
          {
            Text = "\229\188\128\229\167\139\230\148\182\233\155\134GCTrace",
            ExecuteFunc = "StartGCTrace"
          },
          {
            Text = "\231\187\147\230\157\159\230\148\182\233\155\134GCTrace",
            ExecuteFunc = "StopGCTrace"
          }
        }
      },
      {
        Text = "\230\128\167\232\131\189\232\183\145\229\155\190",
        MenuEntryList = {
          {
            Text = "\228\184\128\233\148\174\229\134\133\229\173\152\232\183\145\229\155\190",
            ExecuteFunc = "Performance_PathFinding_All_Mem"
          },
          {
            Text = "\229\134\133\229\173\152\228\186\186\230\181\129\232\183\145\229\155\190",
            ExecuteFunc = "Performance_PathFinding_Swarm_Mem"
          },
          {
            Text = "\229\134\133\229\173\152\229\146\150\229\149\161\233\166\134\232\183\145\229\155\190",
            ExecuteFunc = "Performance_PathFinding_Coffee_Shop_Mem"
          },
          {
            Text = "\229\134\133\229\173\152\232\173\166\229\175\159\229\177\128\232\183\145\229\155\190",
            ExecuteFunc = "Performance_PathFinding_PoliceStation_Mem"
          },
          {
            Text = "\229\134\133\229\173\152\233\163\158\233\169\172\232\183\145\229\155\190",
            ExecuteFunc = "Performance_Run_Horse_Flying_Mem"
          },
          {
            Text = "\228\184\128\233\148\174\230\128\167\232\131\189\232\183\145\229\155\190",
            ExecuteFunc = "Performance_PathFinding_All_Trace"
          },
          {
            Text = "\230\128\167\232\131\189\228\186\186\230\181\129\232\183\145\229\155\190",
            ExecuteFunc = "Performance_PathFinding_Swarm_Trace"
          },
          {
            Text = "\230\128\167\232\131\189\229\146\150\229\149\161\233\166\134\232\183\145\229\155\190",
            ExecuteFunc = "Performance_PathFinding_Coffee_Shop_Trace"
          },
          {
            Text = "\230\128\167\232\131\189\232\173\166\229\175\159\229\177\128\232\183\145\229\155\190",
            ExecuteFunc = "Performance_PathFinding_PoliceStation_Trace"
          },
          {
            Text = "\230\128\167\232\131\189\233\163\158\233\169\172\232\183\145\229\155\190",
            ExecuteFunc = "Performance_Run_Horse_Flying_Trace"
          },
          {
            Text = "\229\129\156\230\173\162\233\163\158\233\169\172\232\183\145\229\155\190",
            ExecuteFunc = "Performance_Stop_Horse_Flying"
          },
          {
            Text = "\232\135\170\229\174\154\228\185\137\232\183\145\229\155\190",
            ExecuteFunc = "Performance_PathFinding_Custom",
            ParaNum = 1,
            ParaNames = {
              "PointsListFile"
            }
          }
        }
      },
      {
        Text = "Shipping\229\140\133",
        MenuEntryList = {
          {
            Text = "\232\142\183\229\143\150\230\128\187\229\134\133\229\173\152\230\182\136\232\128\151",
            ExecuteFunc = "WriteTotalMemToFile"
          }
        }
      },
      {
        Text = "\232\174\190\229\164\135\228\191\161\230\129\175",
        MenuEntryList = {
          {
            Text = "\229\144\140\230\132\143\233\154\144\231\167\129\230\142\136\230\157\131",
            ExecuteFunc = "PrivacyAuthorization"
          },
          {
            Text = "\232\142\183\229\143\150\232\174\190\229\164\135\228\191\161\230\129\175(\229\133\136\229\144\140\230\132\143\233\154\144\231\167\129\230\142\136\230\157\131)",
            ExecuteFunc = "GetCommonInfo"
          },
          {
            Text = "\232\142\183\229\143\150\232\174\190\229\164\135UDID",
            ExecuteFunc = "GetDeviceUdid"
          },
          {
            Text = "\232\142\183\229\143\150\232\174\190\229\164\135GPU",
            ExecuteFunc = "GetGPUInfo"
          }
        }
      },
      {
        Text = "\229\138\160\232\189\189\230\142\167\229\136\182",
        MenuEntryList = {
          {
            Text = "\229\187\182\233\149\191\229\138\160\232\189\189\230\151\182\233\151\180 Param1 \229\161\171\229\184\167\229\138\160\232\189\189\233\162\132\231\174\151",
            ExecuteFunc = "SetCustomAsyncLoadingTimeLimit"
          },
          {
            Text = "\230\129\162\229\164\141\233\187\152\232\174\164\229\138\160\232\189\189\230\151\182\233\151\180",
            ExecuteFunc = "ResetAsyncLoadingTimeLimit"
          }
        }
      },
      {
        Text = "Lua GC",
        MenuEntryList = {
          {
            Text = "\229\133\179\233\151\173 Lua \232\135\170\229\138\168 GC",
            ExecuteFunc = "DisableLuaGCAutomation"
          },
          {
            Text = "\229\188\128\229\144\175 Lua \232\135\170\229\138\168 GC",
            ExecuteFunc = "EnableLuaGCAutomation"
          },
          {
            Text = "\232\174\190\231\189\174\228\184\186 Lua \229\162\158\233\135\143 GC",
            ExecuteFunc = "SetLuaGCModeToIncremental",
            ParaNum = 3,
            ParaNames = {
              "default 200",
              "default 100",
              "default 200"
            }
          },
          {
            Text = "\232\174\190\231\189\174\228\184\186 Lua \229\136\134\228\187\163 GC",
            ExecuteFunc = "SetLuaGCModeToGenerational"
          },
          {
            Text = "\231\171\139\229\141\179\230\137\167\232\161\140 Lua GC",
            ExecuteFunc = "RunLuaGCNow"
          },
          {
            Text = "\229\188\128\229\167\139\230\137\167\232\161\140 \229\162\158\233\135\143 Lua GC",
            ExecuteFunc = "StartLuaGCStep",
            ParaNum = 3,
            ParaNames = {
              "default 200",
              "default 100",
              "default 200"
            }
          },
          {
            Text = "\229\129\156\230\173\162\230\137\167\232\161\140 \229\162\158\233\135\143 Lua GC",
            ExecuteFunc = "StopLuaGCStep"
          },
          {
            Text = "\232\174\190\231\189\174\229\188\186\229\136\182GC\230\173\165\233\149\191",
            ExecuteFunc = "SetForceGCThreshold",
            IsCheckBox = false,
            SaveConfig = false
          }
        }
      }
    }
  },
  {
    Text = "\228\189\156\229\188\138\229\145\189\228\187\164",
    SubMenuList = {
      {
        Text = "Power",
        MenuEntryList = {
          {
            Text = "\228\184\128\229\136\1289999999",
            ExecuteFunc = "Attribute_Debug_ChangeCharacterAttackToMAX"
          },
          {
            Text = "\231\187\147\230\157\159\228\184\128\229\136\1289999999",
            ExecuteFunc = "Attribute_Debug_RevertCharacterAttackToMAX"
          },
          {
            Text = "\230\143\144\233\171\152\230\148\187\229\135\187\229\138\155",
            ParaNum = 1,
            ParaNames = {
              "default 500"
            },
            ExecuteFunc = "Attribute_Debug_RaiseCharacterAttack"
          },
          {
            Text = "\229\135\143\229\176\145\230\148\187\229\135\187\229\138\155",
            ParaNum = 1,
            ParaNames = {
              "default 500"
            },
            ExecuteFunc = "Attribute_Debug_ReduceCharacterAttack"
          },
          {
            Text = "\229\162\158\229\138\160\230\156\128\229\164\167\232\161\128\233\135\143",
            ParaNum = 1,
            ParaNames = {
              "default 2000"
            },
            ExecuteFunc = "Attribute_Debug_RaiseCharacterMAXHP"
          },
          {
            Text = "\229\162\158\229\138\160\229\189\147\229\137\141\232\161\128\233\135\143",
            ParaNum = 1,
            ParaNames = {
              "default 2000"
            },
            ExecuteFunc = "Attribute_Debug_RaiseCharacterHP"
          },
          {
            Text = "\229\135\143\229\176\145\232\161\128\233\135\143",
            ParaNum = 1,
            ParaNames = {
              "default 2000"
            },
            ExecuteFunc = "Attribute_Debug_ReduceCharacterHP"
          },
          {
            Text = "DEF Max",
            ExecuteFunc = "Attribute_Debug_ChangeCharacterDEFToMAX"
          },
          {
            Text = "\229\164\167\230\139\155\229\133\133\232\131\189Max",
            ExecuteFunc = "Attribute_Debug_ChargeUltimate"
          },
          {
            Text = "\230\148\187\229\135\187\230\128\170\231\137\169\229\164\167\230\139\155\229\133\133\232\131\189\229\128\141\231\142\135",
            ParaNum = 1,
            ParaNames = {"default 1"},
            ExecuteFunc = "Attribute_Debug_SetUltimateEnergyRecoverMultiplier"
          },
          {
            Text = "\230\151\160\233\153\144\229\164\167\230\139\155",
            ExecuteFunc = "Attribute_Debug_UnlimitedUltimate"
          },
          {
            Text = "\230\143\144\233\171\152\230\153\149\231\156\169\229\138\160\230\136\144",
            ParaNum = 1,
            ParaNames = {
              "default 900000000"
            },
            ExecuteFunc = "Attribute_Debug_RaiseCharacterStunAdd"
          },
          {
            Text = "\229\135\143\229\176\145\230\153\149\231\156\169\229\138\160\230\136\144",
            ParaNum = 1,
            ParaNames = {
              "default 900000000"
            },
            ExecuteFunc = "Attribute_Debug_ReduceCharacterStunAdd"
          }
        }
      },
      {
        Text = "\229\174\154\229\136\182",
        MenuEntryList = {
          {
            Text = "\228\184\128\233\148\174\229\133\168\233\152\159\230\191\146\230\173\187",
            ExecuteFunc = "Debug_AllCharacterNearDeath"
          }
        }
      },
      {
        Text = "\230\136\152\229\156\186\231\138\182\230\128\129",
        MenuEntryList = {
          {
            Text = "\231\187\147\230\157\159\230\136\152\230\150\151",
            ExecuteFunc = "GM_BattleField_QuickEndBattle",
            AutoClose = true
          }
        }
      }
    }
  },
  {
    Text = "\229\175\188\232\161\168",
    SubMenuList = {
      {
        Text = "\230\147\141\228\189\156\230\149\176\230\141\174\232\161\168",
        MenuEntryList = {
          {
            Text = "\231\131\173\233\135\141\232\189\189\232\161\168\230\160\188\239\188\140\229\143\130\230\149\1761\228\187\163\232\161\168\232\161\168\230\160\188\229\144\141\231\167\176",
            ExecuteFunc = "HotReloadData"
          },
          {
            Text = "\232\142\183\229\143\150\229\173\144\232\183\175\229\190\132",
            ExecuteFunc = "GetSubDirs"
          }
        }
      }
    }
  },
  {
    Text = "NPC\232\176\131\232\175\149\229\156\186",
    SubMenuList = {
      {
        Text = "\230\140\135\228\187\164",
        MenuEntryList = {
          {
            Text = "\231\148\159\230\136\144\229\142\159\229\158\139\230\128\170",
            ExecuteFunc = "SpawnMonster",
            RegisterKeyGroup = "BigWorld",
            AutoClose = true
          },
          {
            Text = "\231\148\159\230\136\144\229\174\158\228\190\139\230\128\170",
            ExecuteFunc = "SpawnMonsterInstance",
            RegisterKeyGroup = "BigWorld",
            AutoClose = true
          },
          {
            Text = "\229\188\128\229\144\175\231\190\164\228\189\147AI",
            ExecuteFunc = "StartGroupAI",
            RegisterKeyGroup = "BigWorld",
            RegisterKey = "LK_Key_G",
            AutoClose = true
          },
          {
            Text = "\229\133\179\233\151\173\231\190\164\228\189\147AI",
            ExecuteFunc = "StopGroupAI",
            RegisterKeyGroup = "BigWorld",
            RegisterKey = "LK_Key_H",
            AutoClose = true
          },
          {
            Text = "StrafeMove",
            ExecuteFunc = "StrafeMove",
            RegisterKeyGroup = "BigWorld",
            RegisterKey = "LK_Key_V",
            AutoClose = true
          },
          {
            Text = "TPSMove",
            ExecuteFunc = "TPSMove",
            RegisterKeyGroup = "BigWorld",
            RegisterKey = "LK_Key_T",
            AutoClose = true
          },
          {
            Text = "StopMove",
            ExecuteFunc = "StopMove",
            RegisterKeyGroup = "BigWorld",
            RegisterKey = "LK_Key_K",
            AutoClose = true
          },
          {
            Text = "\233\135\141\231\189\174\228\189\141\231\189\174",
            ExecuteFunc = "ResetMonsterPosition",
            RegisterKeyGroup = "BigWorld",
            RegisterKey = "LK_Key_8",
            AutoClose = true
          },
          {
            Text = "\233\148\128\230\175\129NPC",
            ExecuteFunc = "RecycleMonster",
            RegisterKeyGroup = "BigWorld",
            RegisterKey = "LK_Key_9",
            AutoClose = true
          },
          {
            Text = "\231\137\185\230\174\138\233\133\141\231\189\174\230\173\187\228\186\161",
            ExecuteFunc = "DestroyMonster",
            RegisterKeyGroup = "BigWorld",
            RegisterKey = "LK_Key_0",
            AutoClose = true
          },
          {
            Text = "\233\135\138\230\148\190\230\140\135\229\174\154\230\138\128\232\131\189",
            ExecuteFunc = "ReleaseMonsterSkill",
            AutoClose = true
          },
          {
            Text = "\231\148\159\230\136\144\229\176\143\233\152\159NPC",
            ExecuteFunc = "SpawnMonsterTeam",
            AutoClose = true
          },
          {
            Text = "\233\135\138\230\148\190\230\140\135\229\174\154\230\138\128\232\131\189(\232\191\155\232\161\140\232\167\132\229\136\153\233\135\138\230\148\190\230\163\128\230\181\139)",
            ExecuteFunc = "ReleaseMonsterSkillByCheckRule",
            AutoClose = true
          },
          {
            Text = "\229\129\156\230\173\162\230\140\135\229\174\154\230\138\128\232\131\189\229\190\170\231\142\175\233\135\138\230\148\190",
            ExecuteFunc = "StopReleaseMonsterSkill",
            AutoClose = true
          },
          {
            Text = "\230\156\170\233\133\141\231\189\174AttackInfo\228\189\191\231\148\168\233\187\152\232\174\164\228\188\164\229\174\179",
            ExecuteFunc = "GMCVar_ToggleDefaultAttackInfoDamage",
            IsCheckBox = true,
            SaveConfig = false,
            IgnoreSavedConfig = true,
            InitValue = false,
            ExecOnStart = false,
            AutoClose = false
          },
          {
            Text = "\229\188\128\229\144\175\230\137\128\230\156\137\233\131\168\228\189\141",
            ExecuteFunc = "Debug_CallActiveAllMonsterBodyPart",
            AutoClose = true
          },
          {
            Text = "\229\133\179\233\151\173\230\137\128\230\156\137\233\131\168\228\189\141",
            ExecuteFunc = "Debug_CallDeactiveAllMonsterBodyPart",
            AutoClose = true
          },
          {
            Text = "\233\135\141\231\148\159\231\148\159\230\136\144\230\137\128\230\156\137\233\131\168\228\189\141",
            ExecuteFunc = "Debug_CallRegenerateAllMonsterBodyPart",
            AutoClose = true
          },
          {
            Text = "\230\137\128\230\156\137\232\167\146\232\137\178\233\154\144\232\186\171",
            ExecuteFunc = "ForceAllCharacterStealth",
            AutoClose = true
          },
          {
            Text = "\230\137\128\230\156\137\232\167\146\232\137\178\230\152\190\231\164\186",
            ExecuteFunc = "ForceAllCharacterUnStealth",
            AutoClose = true
          }
        }
      },
      {
        Text = "\232\183\157\231\166\187",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\188\128\232\183\157\231\166\187\230\152\190\231\164\186",
            ExecuteFunc = "ShowDistance"
          },
          {
            Text = "\229\133\179\233\151\173\232\183\157\231\166\187\230\152\190\231\164\186",
            ExecuteFunc = "HideDistance"
          },
          {Text = "\228\184\138\228\184\128\228\184\170", ExecuteFunc = "PageUp"},
          {Text = "\228\184\139\228\184\128\228\184\170", ExecuteFunc = "PageDown"}
        }
      },
      {
        Text = "\229\136\186\230\157\128\229\183\161\233\128\187\229\174\136\229\141\171\239\188\136\232\176\131\232\175\149\239\188\137",
        MenuEntryList = {
          {
            Text = "\230\152\190\231\164\186\229\143\175\229\136\186\230\157\128NPC\229\143\175\232\167\134\229\140\150",
            ExecuteFunc = "Debug_ToggleAssassinateDraw",
            IsCheckBox = true,
            SaveConfig = true,
            InitValue = false
          },
          {
            Text = "\230\152\190\231\164\186\229\136\186\230\157\128\231\158\172\233\151\180\228\189\141\231\189\174\239\188\136\229\137\141/\229\144\142\239\188\137",
            ExecuteFunc = "Debug_ToggleAssassinateSnapshot",
            IsCheckBox = true,
            SaveConfig = true,
            InitValue = false
          },
          {
            Text = "\230\152\190\231\164\186\229\136\186\230\157\128\229\176\132\231\186\191\230\163\128\230\181\139",
            ExecuteFunc = "Debug_ToggleAssassinateTrace",
            IsCheckBox = true,
            SaveConfig = true,
            InitValue = false
          },
          {
            Text = "\229\136\186\230\157\128\229\128\153\233\128\137\229\136\151\232\161\168\231\172\172\228\184\128\228\184\170",
            ExecuteFunc = "Debug_AssassinateFirstCandidate",
            AutoClose = true
          },
          {
            Text = "\230\140\137NPCID\229\136\186\230\157\128",
            ExecuteFunc = "Debug_AssassinateByID",
            ParaNum = 1,
            ParaNames = {"NPCID"},
            AutoClose = true
          }
        }
      }
    }
  },
  {
    Text = "Boss\230\181\139\232\175\149\229\156\186",
    SubMenuList = {
      {
        Text = "\230\140\135\228\187\164",
        MenuEntryList = {
          {
            Text = "StartBossFXTestAI",
            ExecuteFunc = "StartBossAI",
            IsCheckBox = true,
            AutoClose = true,
            SaveConfig = true
          },
          {
            Text = "\233\135\138\230\148\190\230\138\128\232\131\189",
            ExecuteFunc = "ReleaseBossSkill",
            AutoClose = true
          },
          {
            Text = "\229\136\135\230\141\162\228\186\186\229\189\162\230\128\129",
            ExecuteFunc = "SwitchToHuman",
            AutoClose = true
          },
          {
            Text = "\229\136\135\230\141\162\232\189\166\229\189\162\230\128\129\233\169\187\229\156\186",
            ExecuteFunc = "SwitchToCarriageResident",
            AutoClose = true
          },
          {
            Text = "\229\136\135\230\141\162\232\189\166\229\189\162\230\128\129\231\187\149\229\156\186",
            ExecuteFunc = "SwitchToCarriageGoAround",
            AutoClose = true
          }
        }
      },
      {
        Text = "\232\189\166\229\189\162\230\128\129",
        MenuEntryList = {
          {
            Text = "\229\143\150\230\182\136\232\191\158\231\187\173\233\135\138\230\148\190\230\138\128\232\131\189",
            ExecuteFunc = "ReleaseBossSkillInfiniteCancel",
            AutoClose = true
          },
          {
            Text = "\232\174\190\231\189\174\233\135\138\230\148\190\230\138\128\232\131\189\233\151\180\233\154\148(<=0\233\187\152\232\174\164\229\143\170\230\148\190\228\184\128\230\172\161)",
            ExecuteFunc = "ReleaseBossSkillInfiniteInterval",
            AutoClose = true
          },
          {
            Text = "9001101_\229\141\151\231\147\156\230\180\190\229\175\185Lv1",
            ExecuteFunc = "ReleaseBossSkill_9001101",
            AutoClose = true
          },
          {
            Text = "9001102_\229\141\151\231\147\156\230\180\190\229\175\185Lv2",
            ExecuteFunc = "ReleaseBossSkill_9001102",
            AutoClose = true
          },
          {
            Text = "9001103_\229\141\151\231\147\156\230\180\190\229\175\185Lv3",
            ExecuteFunc = "ReleaseBossSkill_9001103",
            AutoClose = true
          },
          {
            Text = "9001401_\230\136\152\228\186\137\232\183\181\232\184\143Lv1",
            ExecuteFunc = "ReleaseBossSkill_9001401",
            AutoClose = true
          },
          {
            Text = "9001402_\230\136\152\228\186\137\232\183\181\232\184\143Lv2",
            ExecuteFunc = "ReleaseBossSkill_9001402",
            AutoClose = true
          },
          {
            Text = "9001104_\233\169\172\232\189\166\232\189\176\231\130\184Lv1",
            ExecuteFunc = "ReleaseBossSkill_9001104",
            AutoClose = true
          },
          {
            Text = "9001105_\233\169\172\232\189\166\232\189\176\231\130\184Lv2",
            ExecuteFunc = "ReleaseBossSkill_9001105",
            AutoClose = true
          },
          {
            Text = "9001106_\233\169\172\232\189\166\232\189\176\231\130\184Lv3",
            ExecuteFunc = "ReleaseBossSkill_9001106",
            AutoClose = true
          },
          {
            Text = "9001107_\233\169\172\232\189\166\229\164\167\229\155\158\231\142\175-\229\183\166\231\148\169",
            ExecuteFunc = "ReleaseBossSkill_9001107",
            AutoClose = true
          },
          {
            Text = "9001108_\233\169\172\232\189\166\229\164\167\229\155\158\231\142\175-\229\143\179\231\148\169",
            ExecuteFunc = "ReleaseBossSkill_9001108",
            AutoClose = true
          },
          {
            Text = "9001109_\233\169\172\232\189\166\231\187\149\229\156\186\229\135\187\233\128\128\230\138\128\232\131\189",
            ExecuteFunc = "ReleaseBossSkill_9001109",
            AutoClose = true
          },
          {
            Text = "9001110_\233\169\172\232\189\166\229\134\178\230\146\158Lv1",
            ExecuteFunc = "ReleaseBossSkill_9001110",
            AutoClose = true
          },
          {
            Text = "9001111_\233\169\172\232\189\166\229\134\178\230\146\158Lv2",
            ExecuteFunc = "ReleaseBossSkill_9001111",
            AutoClose = true
          },
          {
            Text = "9001112_\233\169\172\232\189\166\229\134\178\230\146\158Lv3",
            ExecuteFunc = "ReleaseBossSkill_9001112",
            AutoClose = true
          },
          {
            Text = "9001113_\231\137\185\230\174\138\229\134\178\230\146\158Lv1",
            ExecuteFunc = "ReleaseBossSkill_9001113",
            AutoClose = true
          },
          {
            Text = "9001114_\231\137\185\230\174\138\229\134\178\230\146\158Lv2",
            ExecuteFunc = "ReleaseBossSkill_9001114",
            AutoClose = true
          },
          {
            Text = "9001115_\231\137\185\230\174\138\229\134\178\230\146\158Lv3",
            ExecuteFunc = "ReleaseBossSkill_9001115",
            AutoClose = true
          },
          {
            Text = "9001601_\233\169\172\232\189\166\232\183\179\229\138\136",
            ExecuteFunc = "ReleaseBossSkill_9001601",
            AutoClose = true
          },
          {
            Text = "9001117_\233\169\187\229\156\186\229\134\178\230\146\158Lv1",
            ExecuteFunc = "ReleaseBossSkill_9001117",
            AutoClose = true
          },
          {
            Text = "9001118_\233\169\187\229\156\186\229\134\178\230\146\158Lv2",
            ExecuteFunc = "ReleaseBossSkill_9001118",
            AutoClose = true
          },
          {
            Text = "9001119_\233\169\187\229\156\186\229\141\151\231\147\156\230\180\190\229\175\185Lv1",
            ExecuteFunc = "ReleaseBossSkill_9001119",
            AutoClose = true
          },
          {
            Text = "9001120_\233\169\187\229\156\186\229\141\151\231\147\156\230\180\190\229\175\185Lv2",
            ExecuteFunc = "ReleaseBossSkill_9001120",
            AutoClose = true
          },
          {
            Text = "9001121_\233\169\187\229\156\186\229\141\151\231\147\156\232\189\166\229\144\145\231\155\174\230\160\135\232\183\145",
            ExecuteFunc = "ReleaseBossSkill_9001121",
            AutoClose = true
          },
          {
            Text = "9001122_\233\169\187\229\156\186\229\141\151\231\147\156\232\189\166\230\138\128\232\131\189\233\151\180\233\154\153\231\167\187\229\138\168",
            ExecuteFunc = "ReleaseBossSkill_9001122",
            AutoClose = true
          },
          {
            Text = "9001123_\233\169\187\229\156\186\229\141\151\231\147\156\232\189\166\232\191\156\231\166\187\231\142\169\229\174\182",
            ExecuteFunc = "ReleaseBossSkill_9001123",
            AutoClose = true
          },
          {
            Text = "9001124_\233\169\187\229\156\186\229\141\151\231\147\156\232\189\166combo2\229\164\167\229\155\158\231\142\175\229\143\179",
            ExecuteFunc = "ReleaseBossSkill_9001124",
            AutoClose = true
          },
          {
            Text = "9001125_\233\169\187\229\156\186\229\141\151\231\147\156\232\189\166combo3\232\161\148\230\142\165\232\183\179\229\138\136",
            ExecuteFunc = "ReleaseBossSkill_9001125",
            AutoClose = true
          },
          {
            Text = "9001124_\233\169\187\229\156\186\229\141\151\231\147\156\232\189\166\229\164\167\229\155\158\231\142\175\232\191\158\230\139\155-\229\143\179\229\188\128\229\167\139",
            ExecuteFunc = "ReleaseBossSkill_9001127",
            AutoClose = true
          },
          {
            Text = "9001124_\233\169\187\229\156\186\229\141\151\231\147\156\232\189\166\229\164\167\229\155\158\231\142\175\232\191\158\230\139\155-\229\183\166\229\188\128\229\167\139",
            ExecuteFunc = "ReleaseBossSkill_9001128",
            AutoClose = true
          },
          {
            Text = "9001124_\233\169\187\229\156\186\229\141\151\231\147\156\232\189\166\229\164\167\229\155\158\231\142\175\232\191\158\230\139\155-\229\183\166\231\187\147\230\157\159",
            ExecuteFunc = "ReleaseBossSkill_9001129",
            AutoClose = true
          },
          {
            Text = "9001124_\233\169\187\229\156\186\229\141\151\231\147\156\232\189\166\229\164\167\229\155\158\231\142\175\232\191\158\230\139\155-\229\143\179\231\187\147\230\157\159",
            ExecuteFunc = "ReleaseBossSkill_9001130",
            AutoClose = true
          }
        }
      },
      {
        Text = "\228\186\186\229\189\162\230\128\129",
        MenuEntryList = {
          {
            Text = "\229\143\150\230\182\136\232\191\158\231\187\173\233\135\138\230\148\190\230\138\128\232\131\189",
            ExecuteFunc = "ReleaseBossSkillInfiniteCancel",
            AutoClose = true
          },
          {
            Text = "\232\174\190\231\189\174\233\135\138\230\148\190\230\138\128\232\131\189\233\151\180\233\154\148(<=0\233\187\152\232\174\164\229\143\170\230\148\190\228\184\128\230\172\161)",
            ExecuteFunc = "ReleaseBossSkillInfiniteInterval",
            AutoClose = true
          },
          {
            Text = "9002102_Skill1_Combo2",
            ExecuteFunc = "ReleaseBossSkill_9002102",
            AutoClose = true
          },
          {
            Text = "9002105_Attack5",
            ExecuteFunc = "ReleaseBossSkill_9002105",
            AutoClose = true
          },
          {
            Text = "9002106_Attack3",
            ExecuteFunc = "ReleaseBossSkill_9002106",
            AutoClose = true
          },
          {
            Text = "9002104_Attack4",
            ExecuteFunc = "ReleaseBossSkill_9002104",
            AutoClose = true
          },
          {
            Text = "9002101_Skill1_Combo1",
            ExecuteFunc = "ReleaseBossSkill_9002101",
            AutoClose = true
          },
          {
            Text = "9002401_AshleyExecutePre",
            ExecuteFunc = "ReleaseBossSkill_9002401",
            AutoClose = true
          },
          {
            Text = "9002403_AshleyStrafe",
            ExecuteFunc = "ReleaseBossSkill_9002403",
            AutoClose = true
          },
          {
            Text = "9002501_KnightKick",
            ExecuteFunc = "ReleaseBossSkill_9002501",
            AutoClose = true
          },
          {
            Text = "9002107_Ashley\228\184\128\230\173\165\230\174\181\232\191\145\229\136\135\232\191\1361",
            ExecuteFunc = "ReleaseBossSkill_9002107",
            AutoClose = true
          },
          {
            Text = "9002201_\229\144\142\230\146\164",
            ExecuteFunc = "ReleaseBossSkill_9002201",
            AutoClose = true
          },
          {
            Text = "9002202_\230\137\171\229\176\132\229\183\166",
            ExecuteFunc = "ReleaseBossSkill_9002202",
            AutoClose = true
          },
          {
            Text = "9002203_\230\137\171\229\176\132\229\143\179",
            ExecuteFunc = "ReleaseBossSkill_9002203",
            AutoClose = true
          },
          {
            Text = "9002204_\229\144\145\231\155\174\230\160\135\232\183\145",
            ExecuteFunc = "ReleaseBossSkill_9002204",
            AutoClose = true
          },
          {
            Text = "9002205_\231\129\176\229\167\145\229\168\152\232\191\155\229\133\165\229\189\162\230\128\129\230\160\188\230\140\161",
            ExecuteFunc = "ReleaseBossSkill_9002205",
            AutoClose = true
          },
          {
            Text = "9002207_\229\144\145\231\155\174\230\160\135\232\183\145\230\148\187\229\135\187",
            ExecuteFunc = "ReleaseBossSkill_9002207",
            AutoClose = true
          },
          {
            Text = "9002103_Attack3",
            ExecuteFunc = "ReleaseBossSkill_9002103",
            AutoClose = true
          },
          {
            Text = "9002402_Executing",
            ExecuteFunc = "ReleaseBossSkill_9002402",
            AutoClose = true
          }
        }
      }
    }
  },
  {
    Text = "Sequence\229\141\149\229\133\131\230\181\139\232\175\149",
    SubMenuList = {
      {
        Text = "\230\140\135\228\187\164",
        MenuEntryList = {
          {
            Text = "PlaySequence",
            ExecuteFunc = "GMPlaySPSequence",
            AutoClose = true
          },
          {
            Text = "JumpToEvent",
            ExecuteFunc = "GMJumpToEvent",
            AutoClose = true
          },
          {
            Text = "\230\152\190\231\164\186SubLevel",
            ExecuteFunc = "GMSPSequenceShowAllSubLevels",
            AutoClose = true
          },
          {
            Text = "\229\133\179\233\151\173\230\152\190\231\164\186SubLevel",
            ExecuteFunc = "GMSPSequenceHideAllSubLevels",
            AutoClose = true
          },
          {
            Text = "SetNextAnchor",
            ExecuteFunc = "GMSetNextSequenceAnchor",
            AutoClose = false
          },
          {
            Text = "StopAndUnloadSequence",
            ExecuteFunc = "StopAndUnloadSequence",
            AutoClose = true
          },
          {
            Text = "Auto Memory Analyze",
            ExecuteFunc = "SPSequence_AMA",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "Dump Memory Usage",
            ExecuteFunc = "DumpCurrentMemoryUsage",
            AutoClose = true
          },
          {
            Text = "Contrast Memory Usage",
            ExecuteFunc = "ContrastMemoryUsage",
            AutoClose = true
          },
          {
            Text = "Validate Configs",
            ExecuteFunc = "ValidateSequenceConfigs",
            AutoClose = false
          },
          {
            Text = "Validate Asset on Load",
            ExecuteFunc = "ToggleValidateAssetOnLoad",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\230\154\130\229\129\156",
            ExecuteFunc = "GMPauseSPSequence",
            AutoClose = false
          },
          {
            Text = "\230\129\162\229\164\141",
            ExecuteFunc = "GMResumeSPSequence",
            AutoClose = false
          },
          {
            Text = "\232\174\190\231\189\174\230\146\173\230\148\190\233\128\159\229\186\166",
            ExecuteFunc = "GMSetSequencePlayRate",
            AutoClose = false
          },
          {
            Text = "\232\174\190\231\189\174SceneCapture\231\155\184\229\175\185\228\189\141\231\189\174",
            ExecuteFunc = "GMSetSceneCaptureRelativeLocation",
            ParaNum = 3,
            ParaNames = {
              "X",
              "Y",
              "Z"
            },
            DefaultParams = {
              0,
              0,
              0
            },
            AutoClose = false
          }
        }
      },
      {
        Text = "\230\128\167\232\131\189",
        MenuEntryList = {
          {
            Text = "GMTestLoadSPSequence",
            ExecuteFunc = "GMTestLoadSPSequence",
            AutoClose = true
          },
          {
            Text = "GMTestPreWorldSPSequence",
            ExecuteFunc = "GMTestPreWorldSPSequence",
            AutoClose = true
          },
          {
            Text = "GMTestUnPreWorldSPSequence",
            ExecuteFunc = "GMTestUnPreWorldSPSequence",
            AutoClose = true
          },
          {
            Text = "GMTestPlaySPSequence",
            ExecuteFunc = "GMTestPlaySPSequence",
            AutoClose = true
          },
          {
            Text = "GMTestStopAndUnloadSPSequence",
            ExecuteFunc = "StopAndUnloadSequence",
            AutoClose = true
          }
        }
      },
      {
        Text = "B\231\177\187",
        MenuEntryList = {
          {
            Text = "PlaySequence",
            ExecuteFunc = "GMPlaySPSequence",
            AutoClose = false
          },
          {
            Text = "StartQTE",
            ExecuteFunc = "GMStartSPSequenceQTE",
            AutoClose = false
          },
          {
            Text = "FinishQTE",
            ExecuteFunc = "GMFinishSPSequenceQTE",
            AutoClose = false
          },
          {
            Text = "BindTestActor",
            ExecuteFunc = "GMBindTestSeqActor",
            AutoClose = false
          },
          {
            Text = "UnbindTestActor",
            ExecuteFunc = "GMUnbindTestSeqActor",
            AutoClose = false
          }
        }
      },
      {
        Text = "\231\188\150\233\152\159",
        MenuEntryList = {
          {
            Text = "\230\146\173\230\148\190",
            ExecuteFunc = "GMPlaySPSequence",
            AutoClose = false
          },
          {
            Text = "\230\146\173\230\148\190Intro",
            ExecuteFunc = "GMTeamBuilder_PlayIntro",
            AutoClose = false
          },
          {
            Text = "\229\136\135\230\141\162\231\188\150\233\152\159",
            ExecuteFunc = "GMTeamBuilder_PlaySwitch",
            AutoClose = false
          },
          {
            Text = "\232\191\155\229\133\165\231\137\185\229\134\153",
            ExecuteFunc = "GMTeamBuilder_MainToSingle",
            AutoClose = false
          },
          {
            Text = "\229\136\135\230\141\162\231\137\185\229\134\153\233\171\152\229\186\166",
            ExecuteFunc = "GMTeamBuilder_ChangeHeight",
            AutoClose = false
          },
          {
            Text = "\232\191\148\229\155\158\228\184\187\231\149\140\233\157\162",
            ExecuteFunc = "GMTeamBuilder_SingleToMain",
            AutoClose = false
          },
          {
            Text = "\232\174\190\231\189\174\232\167\146\232\137\178",
            ExecuteFunc = "GMTeamBuilder_ChangeCharacter",
            AutoClose = false
          },
          {
            Text = "\231\167\187\233\153\164\232\167\146\232\137\178",
            ExecuteFunc = "GMTeamBuilder_RemoveCharacter",
            AutoClose = false
          },
          {
            Text = "\232\142\183\229\143\150\233\148\154\231\130\185\229\157\144\230\160\135",
            ExecuteFunc = "GMTeamBuilder_GetAnchorLocation",
            AutoClose = false
          }
        }
      },
      {
        Text = "\232\181\155\233\169\172",
        MenuEntryList = {
          {
            Text = "\230\146\173\230\148\190",
            ExecuteFunc = "GMPlaySPSequence"
          },
          {
            Text = "\228\184\187\231\149\140\233\157\162",
            ExecuteFunc = "GMHorseTeam_ObserveToMain"
          },
          {
            Text = "\232\167\130\229\175\159",
            ExecuteFunc = "GMHorseTeam_MainToObserve"
          },
          {
            Text = "\230\181\139\232\175\149\231\142\169\229\174\182\233\148\154\231\130\185",
            ExecuteFunc = "GMHorseTeam_SetPlayer"
          },
          {
            Text = "\230\181\139\232\175\149\233\169\172\229\140\185\233\148\154\231\130\185",
            ExecuteFunc = "GMHorseTeam_SetHorse"
          }
        }
      },
      {
        Text = "\230\136\191\228\186\167",
        MenuEntryList = {
          {
            Text = "\230\146\173\230\148\190\230\136\191\228\186\167Sequence",
            ExecuteFunc = "GMPlayEstatesSequence",
            AutoClose = true
          }
        }
      },
      {
        Text = "\229\143\153\228\186\139\229\137\167\230\131\133",
        MenuEntryList = {
          {
            Text = "\230\146\173\230\148\190\229\143\153\228\186\139\229\137\167\230\131\133Sequence",
            ExecuteFunc = "GMPlaySPSequence",
            AutoClose = false
          },
          {
            Text = "\232\174\190\231\189\174\232\167\146\232\137\178\228\189\141\231\189\174\228\184\186\233\148\154\231\130\185",
            ExecuteFunc = "GMSetNextSequenceAnchor",
            AutoClose = false
          },
          {
            Text = "\229\141\184\232\189\189Sequence",
            ExecuteFunc = "GMUnloadSPSequence",
            AutoClose = false
          },
          {
            Text = "\233\154\144\232\151\143Sequence",
            ExecuteFunc = "GMHideSPSequence",
            AutoClose = false
          }
        }
      },
      {
        Text = "\229\145\189\229\186\167",
        MenuEntryList = {
          {
            Text = "PlaySequence",
            ExecuteFunc = "GMPlaySPSequence",
            AutoClose = false
          },
          {
            Text = "\229\145\189\229\186\167\232\183\179\232\189\172",
            ExecuteFunc = "GMConstellation_JumpTo",
            AutoClose = false
          }
        }
      },
      {
        Text = "\229\134\133\229\173\152\229\136\134\230\158\144",
        MenuEntryList = {
          {
            Text = "\229\188\128\229\144\175\229\134\133\229\173\152\229\136\134\230\158\144",
            ExecuteFunc = "SPSequence_AMA",
            IsCheckBox = true,
            SaveConfig = true,
            AutoClose = false
          },
          {
            Text = "\230\146\173\230\148\190",
            ExecuteFunc = "GMPlaySPSequence",
            AutoClose = false
          },
          {
            Text = "\229\129\156\230\173\162\229\185\182\229\141\184\232\189\189",
            ExecuteFunc = "StopAndUnloadSequence",
            AutoClose = false
          }
        }
      }
    }
  },
  {
    Text = "\233\135\135\233\155\134\231\137\169\231\179\187\231\187\159",
    SubMenuList = {
      {
        Text = "Debug",
        MenuEntryList = {
          {
            Text = "\228\188\160\233\128\129\230\156\128\232\191\145\233\135\135\233\155\134\231\137\169",
            ExecuteFunc = "TeleportNearestCollectObj",
            AutoClose = true
          },
          {
            Text = "\228\188\160\233\128\129\230\140\135\229\174\154\233\135\135\233\155\134\231\137\169",
            ExecuteFunc = "TeleportCollectObj",
            AutoClose = true
          },
          {
            Text = "\233\148\129\229\174\154\233\135\135\233\155\134\231\137\169",
            ExecuteFunc = "LockAllCollectObj",
            AutoClose = true
          },
          {
            Text = "\232\167\163\233\148\129\233\135\135\233\155\134\231\137\169",
            ExecuteFunc = "UnlockAllCollectObj",
            AutoClose = true
          },
          {
            Text = "ShowCollectionObjectID",
            ExecuteFunc = "SetShowCollectionObjectID",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\230\151\160\230\157\161\228\187\182\230\181\129\233\128\129\233\135\135\233\155\134\231\137\169",
            ExecuteFunc = "SetForceStreamCollectionObj",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\231\148\159\230\136\144\233\135\135\233\155\134\231\137\169\230\142\137\232\144\189\229\174\157\231\174\177",
            ExecuteFunc = "SpawnCollectObjDropChest",
            ParaNum = 1,
            ParaNames = {
              "ChestTemplateID"
            },
            AutoClose = true
          }
        }
      }
    }
  },
  {
    Text = "\229\164\167\228\184\150\231\149\140\232\161\151\229\140\186",
    SubMenuList = {
      {
        Text = "\230\140\135\228\187\164",
        MenuEntryList = {
          {
            Text = "\232\167\163\233\148\129\229\173\152\230\161\163\231\130\185",
            ExecuteFunc = "WorldRegion_Debug_UnlockSavePoint"
          },
          {
            Text = "\230\137\147\229\141\176\229\183\178\232\167\163\233\148\129\229\173\152\230\161\163\231\130\185",
            ExecuteFunc = "WorldRegion_Debug_PrintUnlockSavePoints"
          },
          {
            Text = "\230\146\173\230\148\190\232\181\183\232\186\171\229\138\168\231\148\187",
            ExecuteFunc = "WorldRegion_Debug_PlaySavePointStandUpGE"
          },
          {
            Text = "\232\183\179\232\191\135\229\164\167\228\184\150\231\149\140\229\138\160\232\189\189",
            ExecuteFunc = "WorldRegion_Debug_SetSkipLoadBigworld",
            AutoClose = false,
            SaveConfig = false,
            IsCheckBox = true
          },
          {
            Text = "\229\133\179\233\151\173/\230\137\147\229\188\128\230\151\160\231\188\157\232\183\179\229\155\190",
            ExecuteFunc = "WorldRegion_Debug_SetSeamlessTravel",
            AutoClose = false,
            SaveConfig = true,
            IsCheckBox = true
          },
          {
            Text = "\232\183\179\229\155\190",
            ExecuteFunc = "WorldRegion_Debug_TravelToMap"
          },
          {
            Text = "\232\183\179\229\155\190\230\173\163\229\188\143",
            ExecuteFunc = "WorldRegion_Debug_TravelToMapFormal"
          },
          {
            Text = "\229\188\186\229\136\182\230\184\133\231\144\134\232\183\179\229\155\190\230\157\161\228\187\182\231\173\137\229\190\133",
            ExecuteFunc = "WorldRegion_Debug_ForceClearTravelCondition"
          },
          {
            Text = "\229\189\147\229\137\141\230\152\175\229\144\166\229\156\168ID",
            ExecuteFunc = "WorldRegion_Debug_CheckPlayerInID"
          },
          {
            Text = "\232\166\134\231\155\150\229\138\159\232\131\189NPC\229\164\180\233\161\182\229\155\190\230\160\135",
            ExecuteFunc = "WorldRegion_Debug_OverrideNPCIcon"
          },
          {
            Text = "\232\142\183\229\143\150\229\138\159\232\131\189NPC\229\164\180\233\161\182\229\155\190\230\160\135\228\184\150\231\149\140\229\157\144\230\160\135",
            ExecuteFunc = "WorldRegion_Debug_GetNPCIconWorldPos"
          },
          {
            Text = "\232\183\179\232\189\172\229\136\176\230\128\157\231\187\180\231\169\186\233\151\180",
            ExecuteFunc = "WorldRegion_Debug_TravelToMindPalace"
          },
          {
            Text = "\233\128\128\229\135\186\230\128\157\231\187\180\231\169\186\233\151\180",
            ExecuteFunc = "WorldRegion_Debug_ExitMindPalace"
          }
        }
      },
      {
        Text = "WP\229\156\186\230\153\175\231\174\161\231\144\134\230\181\139\232\175\149",
        MenuEntryList = {
          {
            Text = "\230\181\139\232\175\149\229\138\160\232\189\189",
            ExecuteFunc = "WorldRegion_Debug_LoadLI"
          },
          {
            Text = "\230\181\139\232\175\149\229\141\184\232\189\189",
            ExecuteFunc = "WorldRegion_Debug_UnLoadLI"
          }
        }
      }
    }
  },
  {
    Text = "\229\137\175\230\156\172&\230\183\177\230\184\138",
    SubMenuList = {
      {
        Text = "\229\137\175\230\156\172",
        MenuEntryList = {
          {
            Text = "\232\191\155\229\133\165\229\164\141\229\136\183\229\137\175\230\156\172",
            ExecuteFunc = "Dungeon_Debug_EnterRepeatableDungeon"
          },
          {
            Text = "\228\184\187\229\138\168\231\166\187\229\188\128\229\137\175\230\156\172",
            ExecuteFunc = "Dungeon_Debug_LeaveDungeon"
          },
          {
            Text = "\233\135\141\230\150\176\230\140\145\230\136\152\229\137\175\230\156\172",
            ExecuteFunc = "Debug_RDS_Rechallenge"
          },
          {
            Text = "\230\154\130\229\129\156/\230\129\162\229\164\141\229\137\175\230\156\172",
            ExecuteFunc = "Dungeon_Debug_PauseResumeDungeon"
          },
          {
            Text = "\233\128\128\229\135\186\228\184\150\231\149\140Boss\230\136\152\230\150\151",
            ExecuteFunc = "Dungeon_Debug_ExitWorldBoss"
          },
          {
            Text = "\233\128\128\229\135\186\229\176\184\230\189\174\230\136\152\230\150\151",
            ExecuteFunc = "Dungeon_Debug_ExitZombieBoss"
          },
          {
            Text = "\230\137\147\229\141\176\229\141\149\228\184\170\229\137\175\230\156\172\228\191\161\230\129\175",
            ExecuteFunc = "Dungeon_Debug_PrintDungeonInfoByDungeonID"
          },
          {
            Text = "\230\137\147\229\141\176\230\137\128\230\156\137\229\137\175\230\156\172\228\191\161\230\129\175",
            ExecuteFunc = "Dungeon_Debug_PrintDungeonInfo"
          },
          {
            Text = "\230\137\147\229\141\176\229\164\167\228\184\150\231\149\140\229\137\175\230\156\172\231\138\182\230\128\129",
            ExecuteFunc = "Dungeon_Debug_PrintWorldDungeonStatus"
          },
          {
            Text = "\228\188\160\233\128\129\229\136\176\230\140\135\229\174\154\229\164\167\228\184\150\231\149\140\229\137\175\230\156\172NPC",
            ParaNum = 1,
            ParaNames = {
              "DungeonID/DungeonGroupID"
            },
            ExecuteFunc = "Dungeon_Debug_TeleportToWorldDungeonNPC",
            AutoClose = true
          },
          {
            Text = "\230\137\147\229\141\176\232\167\146\232\137\178\230\149\153\229\173\166\229\137\175\230\156\172\230\149\176\230\141\174",
            ExecuteFunc = "DGCT_Debug_PrintDungeonList"
          },
          {
            Text = "\232\191\155\229\133\165\232\167\146\232\137\178\230\149\153\229\173\166\229\137\175\230\156\172(\232\167\146\232\137\178ID)",
            ParaNum = 1,
            ParaNames = {
              "CharacterID"
            },
            ExecuteFunc = "DGCT_Debug_EnterByCharacterID"
          }
        }
      },
      {
        Text = "\230\183\177\230\184\138",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\188\128\230\183\177\230\184\138\228\184\187\231\149\140\233\157\162",
            ParaNum = 1,
            ParaNames = {"AbyssID"},
            ExecuteFunc = "Abyss_Debug_OpenMainUI"
          },
          {
            Text = "\230\137\147\229\188\128\230\183\177\230\184\138\231\188\150\233\152\159\231\149\140\233\157\162",
            ParaNum = 2,
            ParaNames = {"AbyssID", "LayerIndex"},
            ExecuteFunc = "Abyss_Debug_OpenTeamUI"
          },
          {
            Text = "\232\135\170\229\138\168\233\162\132\232\174\190\230\183\177\230\184\138\231\188\150\233\152\159(\231\130\185\228\184\164\230\172\161)",
            ParaNum = 2,
            ParaNames = {"AbyssID", "LayerIndex"},
            ExecuteFunc = "Abyss_Debug_AutoTeamBuild"
          },
          {
            Text = "\232\175\183\230\177\130\232\191\155\229\133\165\230\183\177\230\184\138",
            ParaNum = 2,
            ParaNames = {"AbyssID", "LayerIndex"},
            ExecuteFunc = "Abyss_Debug_TryEnter"
          },
          {
            Text = "\230\183\177\230\184\138\233\162\134\229\165\150",
            ParaNum = 1,
            ParaNames = {"AbyssID"},
            ExecuteFunc = "Abyss_Debug_ReqStarReward"
          },
          {
            Text = "\230\137\147\229\141\176\229\177\128\229\164\150\230\183\177\230\184\138\228\191\161\230\129\175",
            ExecuteFunc = "Abyss_Debug_PrintAbyssInfo"
          },
          {
            Text = "\230\137\147\229\188\128\230\183\177\230\184\138\231\187\147\231\174\151\231\149\140\233\157\162",
            ParaNum = 1,
            ExecuteFunc = "Abyss_Debug_SettlementUI"
          }
        }
      },
      {
        Text = "\232\167\146\232\137\178\229\137\175\230\156\172",
        MenuEntryList = {
          {
            Text = "\229\188\128\229\167\139\230\138\128\232\131\189\230\149\153\229\173\166",
            ExecuteFunc = "CharacterTrial_Debug_StartCharacterTraining"
          },
          {
            Text = "\229\174\140\230\136\144\230\138\128\232\131\189\230\149\153\229\173\166",
            ExecuteFunc = "PlayerTutorial_Debug_FinishTutorial"
          },
          {
            Text = "\229\188\128\229\167\139\229\174\158\230\136\152\232\174\173\231\187\131",
            ExecuteFunc = "CharacterTrial_Debug_StartRealBattle"
          },
          {
            Text = "\231\166\187\229\188\128\232\167\146\232\137\178\229\137\175\230\156\172",
            ExecuteFunc = "CharacterTrial_Debug_ExitDungeon"
          },
          {
            Text = "\233\135\141\232\189\189\230\149\153\229\173\166\233\133\141\231\189\174",
            ExecuteFunc = "PlayerTutorial_Debug_ReloadConfig"
          },
          {
            Text = "\229\136\135\230\141\162\230\140\135\229\174\154\230\149\153\229\173\166\231\187\132",
            ExecuteFunc = "PlayerTutorial_Debug_GotoTutorialGroup",
            ParaNum = 1,
            ParaNames = {
              "TutorialGroupID"
            }
          }
        }
      },
      {
        Text = "\230\136\152\230\150\151\229\137\175\230\156\172",
        MenuEntryList = {
          {
            Text = "\229\188\128\229\167\139\230\136\152\230\150\151\230\149\153\229\173\166",
            ExecuteFunc = "CombatTutorial_Debug_StartTutorial",
            ParaNum = 1,
            ParaNames = {
              "DungeonID(\231\149\153\231\169\186=\229\156\168\229\189\147\229\137\141\229\137\175\230\156\172\229\134\133\233\135\141\229\188\128, \229\166\130320001)"
            }
          },
          {
            Text = "\229\174\140\230\136\144\230\136\152\230\150\151\230\149\153\229\173\166",
            ExecuteFunc = "CombatTutorial_Debug_FinishTutorial"
          },
          {
            Text = "\231\166\187\229\188\128\230\149\153\229\173\166\229\137\175\230\156\172",
            ExecuteFunc = "CombatTutorial_Debug_ExitDungeon"
          },
          {
            Text = "\233\135\141\232\189\189\230\149\153\229\173\166\233\133\141\231\189\174",
            ExecuteFunc = "CombatTutorial_Debug_ReloadConfig"
          },
          {
            Text = "\229\136\135\230\141\162\230\140\135\229\174\154\230\149\153\229\173\166\231\187\132",
            ExecuteFunc = "CombatTutorial_Debug_GotoTutorialGroup",
            ParaNum = 1,
            ParaNames = {
              "TutorialGroupID(\233\156\128\229\183\178\229\156\168\229\137\175\230\156\172\229\134\133)"
            }
          }
        }
      },
      {
        Text = "\230\149\176\229\128\188\230\181\139\232\175\149\229\137\175\230\156\172",
        MenuEntryList = {
          {
            Text = "\230\139\137\232\181\183\230\149\176\229\128\188\229\137\175\230\156\172",
            ExecuteFunc = "DungeonTest_Debug_StartDungeon"
          },
          {
            Text = "\229\188\128\229\167\139\230\136\152\230\150\151",
            ExecuteFunc = "DungeonTest_Debug_StartBattle"
          }
        }
      }
    }
  },
  {
    Text = "TOD",
    SubMenuList = {
      {
        Text = "\230\140\135\228\187\164",
        MenuEntryList = {
          {
            Text = "\232\174\190\231\189\174TOD",
            ParaNum = 2,
            ParaNames = {"TimePeriod", "Weather"},
            ExecuteFunc = "TOD_Debug_SetTOD"
          },
          {
            Text = "\232\174\190\231\189\174\233\162\132\232\174\190TOD",
            ParaNum = 1,
            ParaNames = {"PresetID"},
            ExecuteFunc = "TOD_Debug_SetTODByPreset"
          },
          {
            Text = "\231\167\187\233\153\164\230\137\128\230\156\137\233\162\132\232\174\190TOD",
            ExecuteFunc = "TOD_Debug_RemoveAnyPreset"
          },
          {
            Text = "\232\174\190\231\189\174\230\136\152\229\156\186TOD",
            ParaNum = 2,
            ParaNames = {
              "EnterBattle(0/1)",
              "LerpTime"
            },
            ExecuteFunc = "TOD_Debug_SetBattleTOD"
          },
          {
            Text = "\229\136\135\230\141\162\229\136\176Mobile\233\133\141\231\189\174",
            ExecuteFunc = "TOD_Debug_SetTODPlatform_Mobile"
          },
          {
            Text = "\229\136\135\230\141\162\229\136\176PC\233\133\141\231\189\174",
            ExecuteFunc = "TOD_Debug_SetTODPlatform_PC"
          }
        }
      }
    }
  },
  {
    Text = "\229\164\167\228\184\150\231\149\140\232\161\168\231\142\176",
    SubMenuList = {
      {
        Text = "\230\140\135\228\187\164",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\141\176\229\189\147\229\137\141\230\151\182\233\151\180\229\146\140\229\164\169\230\176\148",
            ExecuteFunc = "BWP_Debug_PrintTODTime"
          },
          {
            Text = "\232\174\190\231\189\174\230\151\182\233\151\180\229\146\140\229\164\169\230\176\148",
            ParaNum = 2,
            ParaNames = {"Time", "Weather"},
            ExecuteFunc = "BWP_Debug_SetTime"
          },
          {
            Text = "\232\174\190\231\189\174\229\164\169\230\176\148\229\191\171\233\128\159\229\136\135\230\141\162-(\233\151\180\233\154\148\231\167\146)",
            ParaNum = 1,
            ParaNames = {
              "IntervalSeconds"
            },
            ExecuteFunc = "BWP_Debug_SetTimePeriodSwitchInterval"
          },
          {
            Text = "NPC\230\151\182\233\151\180\230\143\144\231\164\186",
            ParaNum = 1,
            ParaNames = {"TargetTime"},
            ExecuteFunc = "BWP_Debug_NpcTimeCheck"
          },
          {
            Text = "\233\148\129\229\174\154\230\151\182\233\151\180/\229\164\169\230\176\148",
            ParaNum = 5,
            ParaNames = {
              "TargetBeginTime",
              "TargetWeather",
              "PerformanceStyle",
              "bLockTOD",
              "LockReason"
            },
            ExecuteFunc = "BWP_Debug_LockTOD"
          }
        }
      }
    }
  },
  {
    Text = "\232\167\163\232\176\156\230\156\186\229\133\179",
    SubMenuList = {
      {
        Text = "\230\140\135\228\187\164",
        MenuEntryList = {
          {
            Text = "\232\167\163\232\176\156\230\156\186\229\133\179\229\136\155\229\187\186",
            ExecuteFunc = "Puzzle_Debug_PreparePuzzle"
          },
          {
            Text = "\232\167\163\232\176\156\230\156\186\229\133\179\229\188\128\229\144\175",
            ExecuteFunc = "Puzzle_Debug_StartPuzzle"
          },
          {
            Text = "\232\167\163\232\176\156\230\156\186\229\133\179\233\135\141\231\189\174",
            ExecuteFunc = "Puzzle_Debug_ResetCurrentPuzzle"
          },
          {
            Text = "\232\167\163\232\176\156\230\156\186\229\133\179\229\136\160\233\153\164",
            ExecuteFunc = "Puzzle_Debug_DestroyPuzzle"
          },
          {
            Text = "\232\167\163\232\176\156\230\156\186\229\133\179Debug\231\187\152\229\136\182",
            ExecuteFunc = "Puzzle_Debug_Draw"
          },
          {
            Text = "\229\188\128\229\144\175/\229\133\179\233\151\173\228\187\133\230\181\129\233\128\129\229\136\155\229\187\186",
            ExecuteFunc = "PuzzleForceSpawn",
            IsCheckBox = true,
            SaveConfig = false
          },
          {
            Text = "\230\156\186\229\133\179\231\138\182\230\128\129\232\183\179\232\189\172",
            ExecuteFunc = "Puzzle_Debug_StateChange"
          }
        }
      },
      {
        Text = "\229\146\150\229\149\161\229\184\136\231\142\169\230\179\149",
        MenuEntryList = {
          {
            Text = "\229\146\150\229\149\161\229\184\136-\232\191\155\229\133\165",
            ExecuteFunc = "Barista_Enter"
          },
          {
            Text = "\229\146\150\229\149\161\229\184\136-\231\166\187\229\188\128",
            ExecuteFunc = "Barista_Leave"
          },
          {
            Text = "\229\146\150\229\149\161\229\184\136-\229\190\133\230\156\186\230\140\135\228\187\164",
            ExecuteFunc = "Barista_StageIdle"
          },
          {
            Text = "\229\146\150\229\149\161\229\184\136-\229\184\131\231\178\137\230\140\135\228\187\164",
            ExecuteFunc = "Barista_StageDistribute"
          },
          {
            Text = "\229\146\150\229\149\161\229\184\136-\232\144\131\229\143\150\230\140\135\228\187\164",
            ExecuteFunc = "Barista_StageExtract"
          },
          {
            Text = "\229\146\150\229\149\161\229\184\136-\230\137\147\229\165\182\230\179\161\230\140\135\228\187\164",
            ExecuteFunc = "Barista_StageFrothMilk"
          },
          {
            Text = "\229\146\150\229\149\161\229\184\136-\233\128\137\232\177\134\230\140\135\228\187\164",
            ExecuteFunc = "Barista_StageSelectBean"
          }
        }
      },
      {
        Text = "\232\141\183\229\174\152\231\142\169\230\179\149",
        MenuEntryList = {
          {
            Text = "\232\141\183\229\174\152-\232\191\155\229\133\165",
            ExecuteFunc = "Dealer_Debug_Enter"
          },
          {
            Text = "\232\141\183\229\174\152-\231\166\187\229\188\128",
            ExecuteFunc = "Dealer_Debug_Leave"
          },
          {
            Text = "\232\141\183\229\174\152-\232\191\155\229\133\165\232\167\130\229\175\159",
            ExecuteFunc = "Dealer_Debug_EnterInspect"
          },
          {
            Text = "\232\141\183\229\174\152-\233\128\128\229\135\186\232\167\130\229\175\159",
            ExecuteFunc = "Dealer_Debug_LeaveInspect"
          },
          {
            Text = "\232\141\183\229\174\152-\232\167\130\229\175\159\230\148\190\229\164\167",
            ExecuteFunc = "Dealer_Debug_InspectZoomPress"
          },
          {
            Text = "\232\141\183\229\174\152-\232\167\130\229\175\159\230\129\162\229\164\141",
            ExecuteFunc = "Dealer_Debug_InspectZoomRelease"
          },
          {
            Text = "\232\141\183\229\174\152-\232\167\130\229\175\159\231\167\187\229\138\168 W\239\188\136\228\184\138\239\188\137",
            ExecuteFunc = "Dealer_Debug_InspectMoveW"
          },
          {
            Text = "\232\141\183\229\174\152-\232\167\130\229\175\159\231\167\187\229\138\168 A\239\188\136\229\183\166\239\188\137",
            ExecuteFunc = "Dealer_Debug_InspectMoveA"
          },
          {
            Text = "\232\141\183\229\174\152-\232\167\130\229\175\159\231\167\187\229\138\168 S\239\188\136\228\184\139\239\188\137",
            ExecuteFunc = "Dealer_Debug_InspectMoveS"
          },
          {
            Text = "\232\141\183\229\174\152-\232\167\130\229\175\159\231\167\187\229\138\168 D\239\188\136\229\143\179\239\188\137",
            ExecuteFunc = "Dealer_Debug_InspectMoveD"
          },
          {
            Text = "\232\141\183\229\174\152-\232\167\130\229\175\159\229\129\156\230\173\162\231\167\187\229\138\168",
            ExecuteFunc = "Dealer_Debug_InspectMoveStop"
          },
          {
            Text = "\232\141\183\229\174\152-\230\140\129\231\137\140\230\140\135\228\187\164",
            ExecuteFunc = "Dealer_Debug_StageHoldCard"
          },
          {
            Text = "\232\141\183\229\174\152-\229\135\186\231\137\140\230\140\135\228\187\164",
            ExecuteFunc = "Dealer_Debug_StageDealCard"
          }
        }
      },
      {
        Text = "\232\176\131\230\159\165\231\142\169\230\179\149",
        MenuEntryList = {
          {
            Text = "\232\176\131\230\159\165\231\142\169\230\179\149\229\188\128\229\144\175\230\154\151\232\167\146",
            ExecuteFunc = "CaseInspect_Debug_SetVignette"
          },
          {
            Text = "\232\176\131\230\159\165\231\142\169\230\179\149\229\133\179\233\151\173\230\154\151\232\167\146",
            ExecuteFunc = "CaseInspect_Debug_HideVignette"
          },
          {
            Text = "\232\176\131\230\159\165\231\142\169\230\179\149\229\188\128\229\144\175\230\153\175\230\183\177",
            ExecuteFunc = "CaseInspect_Debug_OpenDOFSetting"
          },
          {
            Text = "\232\176\131\230\159\165\231\142\169\230\179\149\229\133\179\233\151\173\230\153\175\230\183\177",
            ExecuteFunc = "CaseInspect_Debug_CloseDOFSetting"
          }
        }
      },
      {
        {
          Text = "\229\141\160\229\186\167\230\140\135\228\187\164",
          MenuEntryList = {
            {
              Text = "\229\141\160\229\186\167Debug\231\187\152\229\136\182",
              ExecuteFunc = "Claim_Debug_Draw"
            }
          }
        }
      }
    }
  },
  {
    Text = "\230\182\178\233\147\182\228\187\191\231\148\159\229\147\129",
    SubMenuList = {
      {
        Text = "\230\140\135\228\187\164",
        MenuEntryList = {
          {
            Text = "\230\183\187\229\138\160\230\182\178\233\147\182\228\187\191\231\148\159\229\147\129",
            ExecuteFunc = "SilverCreature_UnitTest_AddSCS",
            AutoClose = true
          },
          {
            Text = "\231\167\187\233\153\164\230\182\178\233\147\182\228\187\191\231\148\159\229\147\129",
            ExecuteFunc = "SilverCreature_UnitTest_RemoveSCS",
            AutoClose = true
          },
          {
            Text = "\231\187\152\229\136\182Spline\232\191\144\229\138\168\232\183\175\229\190\132",
            ExecuteFunc = "GM_SilverCreature_DebugDrawSplineMovePath",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\230\152\190\231\164\186\230\182\178\233\147\182\228\187\191\231\148\159\229\147\129\228\191\161\230\129\175",
            ExecuteFunc = "GM_SilverCreature_UnitTest_DebugSCSInfo",
            IsCheckBox = true,
            SaveConfig = false
          },
          {
            Text = "\229\133\179\233\151\173\230\182\178\233\147\182\228\187\191\231\148\159\229\147\129\232\175\141\231\188\128",
            ExecuteFunc = "GM_SilverCreature_UnitTest_DebugDisableAffix",
            IsCheckBox = true,
            SaveConfig = false
          },
          {
            Text = "\231\187\152\229\136\182\230\182\178\233\147\182\228\187\191\231\148\159\229\147\129\229\135\186\231\148\159\231\130\185",
            ExecuteFunc = "GM_SilverCreature_UnitTest_DebugBirthLocations",
            IsCheckBox = true,
            SaveConfig = false
          },
          {
            Text = "\230\182\178\233\147\182\228\187\191\231\148\159\229\147\129\228\184\138\233\152\181",
            ExecuteFunc = "SilverCreature_EnterBattle"
          },
          {
            Text = "\230\182\178\233\147\182\228\187\191\231\148\159\229\147\129\229\141\184\228\184\139",
            ExecuteFunc = "SilverCreature_LeaveBattle"
          },
          {
            Text = "\230\182\178\233\147\182\228\187\191\231\148\159\229\147\129\229\177\158\230\128\167\230\143\143\232\191\176",
            ParaNum = 2,
            ParaNames = {"TransID", "BindID"},
            ExecuteFunc = "SilverCreature_GetSCAttributeDesc"
          },
          {
            Text = "\230\140\135\229\174\154\230\182\178\233\147\182\228\187\191\231\148\159\229\147\129\233\187\152\232\174\164\230\138\128\232\131\189",
            ExecuteFunc = "SilverCreature_SetSCSDefaultAttackSkillID",
            AutoClose = true
          }
        }
      },
      {
        Text = "\229\191\171\230\141\183\230\140\135\228\187\164",
        MenuEntryList = {
          {
            Text = "\230\183\187\230\187\161\230\182\178\233\147\182\228\187\191\231\148\159\229\147\129",
            ExecuteFunc = "SilverCreature_UnitTest_FullFillSCS",
            AutoClose = false
          },
          {
            Text = "\230\184\133\231\169\186\230\182\178\233\147\182\228\187\191\231\148\159\229\147\129",
            ExecuteFunc = "SilverCreature_UnitTest_RemoveAllSCS",
            AutoClose = false
          }
        }
      },
      {
        Text = "\229\133\187\230\136\144",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\141\176\230\139\165\230\156\137\231\154\132\230\137\128\230\156\137\230\182\178\233\147\182\228\187\191\231\148\159\229\147\129",
            ExecuteFunc = "SilverCreature_PrintAll"
          },
          {
            Text = "\230\148\190\231\148\159[x]\229\143\183\228\189\141\231\154\132\230\182\178\233\147\182\228\187\191\231\148\159\229\147\129",
            ParaNum = 1,
            ParaNames = {"SlotID"},
            ExecuteFunc = "SilverCreature_ReleaseSCS"
          },
          {
            Text = "\229\144\136\230\136\144[x]\229\146\140[y]\229\143\183\228\189\141\231\154\132\230\182\178\233\147\182\228\187\191\231\148\159\229\147\129",
            ParaNum = 2,
            ParaNames = {
              "SlotID1, SlotID2"
            },
            ExecuteFunc = "SilverCreature_CombineSCS"
          },
          {
            Text = "\230\148\190\231\148\159\230\137\128\230\156\137\230\182\178\233\147\182\228\187\191\231\148\159\229\147\129",
            ExecuteFunc = "SilverCreature_ReleaseAllSCS"
          }
        }
      },
      {
        Text = "\231\160\148\231\169\182\230\137\128",
        MenuEntryList = {
          {
            Text = "\230\143\144\229\141\135\231\160\148\231\169\182\230\137\128\231\173\137\231\186\167(\229\129\135\231\154\132)",
            ExecuteFunc = "SilverCreature_Insititute_LevelUp_Fake"
          },
          {
            Text = "\230\137\147\229\188\128\230\182\178\233\147\182\231\148\159\231\137\169\229\155\190\233\137\180",
            ExecuteFunc = "SilverCreature_OpenCompendiumUI"
          }
        }
      }
    }
  },
  {
    Text = "\231\149\140\233\157\162UI",
    SubMenuList = {
      {
        Text = "MainUI",
        MenuEntryList = {
          {
            Text = "\229\133\179\233\151\173\230\137\128\230\156\137UI",
            ExecuteFunc = "GM_UIAction_HideAllWidget"
          },
          {
            Text = "\230\137\147\229\188\128\229\183\166\232\190\185\229\133\179\233\151\173\231\154\132UI",
            ExecuteFunc = "GM_UIAction_ShowAllWidget"
          },
          {
            Text = "\230\137\147\229\188\128\230\181\139\232\175\149\231\148\168\233\187\145\229\177\143\231\154\132UI",
            ExecuteFunc = "GM_UIAction_ShowHighTestWidget"
          },
          {
            Text = "\230\137\147\229\188\128\230\150\176\230\137\139\229\188\149\229\175\188UI",
            ExecuteFunc = "GM_UIAction_ShowGuideWidget"
          },
          {
            Text = "\230\137\147\229\188\128\228\184\150\231\149\140\231\173\137\231\186\167\229\188\185\231\170\151",
            ExecuteFunc = "GM_UIAction_ShowWorldLevelUpPopWidget",
            ParaNum = 2,
            ParaNames = {"\229\137\141\231\173\137\231\186\167", "\229\144\142\231\173\137\231\186\167"}
          },
          {
            Text = "\230\137\147\229\188\128\229\134\146\233\153\169\231\173\137\231\186\167\229\188\185\231\170\151",
            ExecuteFunc = "GM_UIAction_ShowAdventureLevelPopWidget",
            ParaNum = 4,
            ParaNames = {
              "\229\137\141\231\173\137\231\186\167",
              "\229\144\142\231\173\137\231\186\167",
              "\229\137\141\231\187\143\233\170\140",
              "\229\144\142\231\187\143\233\170\140"
            }
          },
          {
            Text = "\230\137\147\229\188\128\228\187\187\229\138\161\229\188\128\229\167\139/\229\174\140\230\136\144\229\188\185\231\170\151",
            ExecuteFunc = "GM_UIAction_ShowTaskActivePopWidget",
            ParaNum = 2,
            ParaNames = {
              "\228\187\187\229\138\161ID(c_tasktaskuitable_poi)",
              "0/1"
            }
          },
          {
            Text = "\230\137\147\229\188\128\231\179\187\231\187\159\232\167\163\233\148\129\229\188\185\231\170\151UI",
            ExecuteFunc = "GM_UIAction_SystemUnlockWidget",
            AutoClose = true,
            ParaNum = 1,
            ParaNames = {
              "\231\179\187\231\187\159\232\167\163\233\148\129id(P_UnlockFeatureTable.ID)"
            },
            DefaultParams = {1},
            SaveConfig = false
          },
          {
            Text = "\230\137\147\229\188\128\232\167\163\233\148\129\229\140\186\229\159\159\229\188\185\231\170\151",
            ExecuteFunc = "GM_UIAction_ShowUnlockRegionPopWidget",
            ParaNum = 2,
            ParaNames = {
              "\229\140\186\229\159\159ID(c_subregiondata)/\230\160\135\233\162\152ID",
              "nil/\230\143\143\232\191\176ID(P_UnlockConditionTable)"
            }
          },
          {
            Text = "\230\137\147\229\188\128\228\187\187\229\138\161\228\184\173\233\151\180\229\188\185\231\170\151",
            ExecuteFunc = "GM_UIAction_ShowTaskMiddlePopWidget",
            ParaNum = 2,
            ParaNames = {
              "\228\187\187\229\138\161ID(c_tasktaskuitable)",
              "1/nil"
            }
          },
          {
            Text = "\230\152\190\231\164\186\228\189\147\229\138\155\232\181\132\230\186\144\230\157\161",
            ExecuteFunc = "GM_UIAction_ShowStaminaWidget"
          },
          {
            Text = "\230\152\190\231\164\186\232\167\146\232\137\178\229\177\149\231\164\186UI",
            ExecuteFunc = "GM_UIAction_ShowRoleMainWidget"
          },
          {
            Text = "\233\154\144\232\151\143\232\167\146\232\137\178\229\177\149\231\164\186UI",
            ExecuteFunc = "GM_UIAction_HideRoleMainWidget"
          },
          {
            Text = "\229\136\135\230\141\162\229\176\143\229\156\176\229\155\190\230\168\161\229\188\143",
            ExecuteFunc = "GM_UIAction_SwitchMiniMapMode",
            ParaNum = 1,
            ParaNames = {"\230\168\161\229\188\143"}
          },
          {
            Text = "\230\137\147\229\188\128\230\151\165\229\184\184\228\187\187\229\138\161\233\162\134\229\143\150\229\188\185\231\170\151",
            ExecuteFunc = "GM_UIAction_ShowTaskPopWidget"
          },
          {
            Text = "\230\137\147\229\188\128\228\184\150\231\149\140\231\173\137\231\186\167\231\170\129\231\160\180\229\137\175\230\156\172\231\187\147\231\174\151UI",
            ExecuteFunc = "GM_UIAction_OpenWorldLevelSettlementUI"
          },
          {
            Text = "\230\137\147\229\188\128\228\191\161\233\184\189\231\179\187\231\187\159UI",
            ExecuteFunc = "GM_UIAction_OpenLetterUI"
          },
          {
            Text = "\230\137\147\229\188\128\229\155\190\233\137\180\231\179\187\231\187\159",
            ExecuteFunc = "GM_UIAction_OpenCompendium"
          },
          {
            Text = "\230\137\147\229\188\128\233\129\147\229\133\183\228\189\147\229\138\155\229\133\145\230\141\162\231\149\140\233\157\162",
            ExecuteFunc = "Debug_RequestOpenRedeemRewardUI",
            ParaNum = 1,
            ParaNames = {
              "\228\189\147\229\138\155\231\177\187\229\158\139(1\231\178\190\229\138\155/2\231\169\186\233\151\178\232\161\140\231\168\139)"
            },
            DefaultParams = {1}
          },
          {
            Text = "\230\137\147\229\188\128\232\161\151\230\153\175\230\181\174\231\170\151\231\149\140\233\157\162",
            ExecuteFunc = "Debug_RequestOpenStreetRestorationPopupUI",
            ParaNum = 1,
            ParaNames = {"\231\133\167\231\137\135ID"}
          },
          {
            Text = "\229\133\179\233\151\173\232\161\151\230\153\175\230\181\174\231\170\151\231\149\140\233\157\162",
            ExecuteFunc = "Debug_RequestCloseStreetRestorationPopupUI"
          },
          {
            Text = "\230\137\147\229\188\128\230\136\152\228\187\164\239\188\136\229\164\167\230\156\136\229\141\161\239\188\137\231\149\140\233\157\162",
            ExecuteFunc = "GM_UIAction_OpenBattlePassUI"
          },
          {
            Text = "\230\181\139\232\175\149\230\136\152\228\187\164\239\188\136\229\164\167\230\156\136\229\141\161\239\188\137\230\142\168\232\141\144\232\180\173\228\185\176\231\149\140\233\157\162",
            ExecuteFunc = "GM_UIAction_OpenBigMonthCardOpenChargeUI"
          },
          {
            Text = "\230\181\139\232\175\149\230\136\152\228\187\164\239\188\136\229\164\167\230\156\136\229\141\161\239\188\137\230\161\163\228\189\141\232\167\163\233\148\129\231\149\140\233\157\162",
            ExecuteFunc = "GM_UIAction_OpenBigMonthCardGradeUnlockUI"
          }
        }
      }
    }
  },
  {
    Text = "\229\143\175\231\160\180\229\157\143\231\137\169",
    SubMenuList = {
      {
        Text = "\232\140\131\229\155\180\231\160\180\229\157\143",
        MenuEntryList = {
          {
            Text = "\232\140\131\229\155\180\231\160\180\229\157\143",
            ExecuteFunc = "TriggerOverlapBySphereRange"
          },
          {
            Text = "\230\129\162\229\164\141\230\137\128\230\156\137",
            ExecuteFunc = "RecoverAllDestructableObject"
          },
          {
            Text = "\233\154\144\232\151\143\230\137\128\230\156\137",
            ExecuteFunc = "HideAllDestructableObject"
          },
          {
            Text = "\232\174\190\231\189\174\229\141\149\229\184\167\229\138\160\232\189\189\230\156\128\229\164\167\230\149\176\233\135\143",
            ExecuteFunc = "SetCurrentFrameCreateNum"
          },
          {
            Text = "\232\174\190\231\189\174\229\141\149\229\184\167\233\148\128\230\175\129\230\156\128\229\164\167\230\149\176\233\135\143",
            ExecuteFunc = "SetCurrentFrameDestroyNum"
          },
          {
            Text = "GM\230\157\131\233\153\144",
            ExecuteFunc = "DebugGMPermission",
            IsCheckBox = true,
            SaveConfig = true
          }
        }
      }
    }
  },
  {
    Text = "\229\156\176\229\155\190\231\179\187\231\187\159",
    SubMenuList = {
      {
        Text = "\229\156\176\229\155\190\231\155\184\229\133\179",
        MenuEntryList = {
          {
            Text = "\229\188\128\229\133\179\229\156\176\229\155\190\232\176\131\232\175\149",
            ExecuteFunc = "MapToggleDebug"
          },
          {
            Text = "\229\188\128\229\133\179\229\164\167\229\156\176\229\155\190\232\191\183\233\155\190",
            ExecuteFunc = "MapToggleFog"
          },
          {
            Text = "\229\188\128\229\133\179\229\164\167\229\156\176\229\155\190\232\176\131\232\175\149\228\191\161\230\129\175",
            ExecuteFunc = "MapToggleBigMapDebugInfo"
          },
          {
            Text = "\232\174\190\231\189\174\229\143\140\230\140\135\231\188\169\230\148\190\229\128\188",
            ExecuteFunc = "MapSetPinchZoomDelta"
          },
          {
            Text = "\233\135\141\232\189\189\229\156\176\230\160\135\233\133\141\231\189\174",
            ExecuteFunc = "MapReloadLandmarkConfig"
          },
          {
            Text = "\232\174\190\231\189\174\233\163\142\233\129\147\232\167\163\233\148\129\233\162\156\232\137\178",
            ExecuteFunc = "MapSetDuctUnlockColor"
          },
          {
            Text = "\232\174\190\231\189\174\233\163\142\233\129\147\230\156\170\232\167\163\233\148\129\233\162\156\232\137\178",
            ExecuteFunc = "MapSetDuctLockColor"
          },
          {
            Text = "\232\174\190\231\189\174\229\176\143\229\156\176\229\155\190\230\142\167\228\187\182\230\152\190\233\154\144",
            ExecuteFunc = "GMSetMiniMapWidgetVis"
          }
        }
      }
    }
  },
  {
    Text = "\229\140\186\229\159\159\233\153\144\229\136\182",
    SubMenuList = {
      {
        Text = "Debug\231\155\184\229\133\179",
        MenuEntryList = {
          {
            Text = "\229\188\128\229\133\179\229\140\186\229\159\159\232\176\131\232\175\149",
            ExecuteFunc = "ToggleDebug_AreaCheck"
          },
          {
            Text = "BlockAreaInstance",
            ExecuteFunc = "GM_AreaControl_BlockInstance",
            ParaNum = 1,
            ParaNames = {"InstanceID"},
            DefaultParams = {"0"},
            AutoClose = false
          },
          {
            Text = "UnblockAreaInstance",
            ExecuteFunc = "GM_AreaControl_UnblockInstance",
            ParaNum = 1,
            ParaNames = {"InstanceID"},
            DefaultParams = {"0"},
            AutoClose = false
          }
        }
      }
    }
  },
  {
    Text = "\231\155\184\230\156\186",
    SubMenuList = {
      {
        Text = "\231\155\184\230\156\186\231\187\152\229\136\182",
        MenuEntryList = {
          {
            Text = "\231\187\152\229\136\182\229\188\128\229\144\175\231\155\184\230\156\186\231\188\147\229\138\168\228\191\161\230\129\175",
            ExecuteFunc = "EnableArmDrawDebugLagMarkers",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\231\187\152\229\136\182\231\155\184\230\156\186Target/Socket Offset\228\189\141\231\189\174",
            ExecuteFunc = "EnableArmDrawDebugOffsetInfo",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\231\187\152\229\136\182\231\155\184\230\156\186\230\145\135\232\135\130",
            ExecuteFunc = "EnableArmDrawDebugArmInfo",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\231\187\152\229\136\182\231\155\184\230\156\186\231\167\187\229\138\168\232\189\168\232\191\185",
            ExecuteFunc = "EnableArmDrawCameraTrack",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\231\187\152\229\136\182\231\155\184\230\156\186\228\189\141\231\189\174",
            ExecuteFunc = "EnableDrawDebugCamera",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\231\187\152\229\136\182\231\155\184\230\156\186\231\162\176\230\146\158\230\142\168\230\140\164",
            ExecuteFunc = "EnableDrawArmCollision",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\231\187\152\229\136\182\231\155\184\230\156\186\232\167\134\233\148\165\228\189\147",
            ExecuteFunc = "EnableDrawCameraFrustum",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\231\187\152\229\136\182\231\155\184\230\156\186YawPitch\233\153\144\229\136\182",
            ExecuteFunc = "EnableDrawYawLimit",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\231\187\152\229\136\182\231\155\184\230\156\186\230\181\129\230\160\145",
            ExecuteFunc = "EnableDrawCameraStreamTree",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\232\191\155\229\133\165\230\145\135\232\135\130\232\167\130\229\175\159\230\168\161\229\188\143",
            ExecuteFunc = "EnableCameraOffset",
            IsCheckBox = true,
            SaveConfig = true
          }
        }
      },
      {
        Text = "\231\155\184\230\156\186\232\176\131\232\175\149",
        MenuEntryList = {
          {
            Text = "\233\135\141\231\189\174\231\155\184\230\156\186\230\151\139\232\189\172",
            ExecuteFunc = "ResetCameraRotation"
          },
          {
            Text = "\232\174\190\231\189\174\231\155\184\230\156\186\231\155\184\229\175\185\230\151\139\232\189\172",
            ExecuteFunc = "DebugSetRelativeRotation",
            ParaNum = 2,
            ParaNames = {"Pitch", "Yaw"}
          },
          {
            Text = "\229\188\128/\229\133\179\229\174\164\229\134\133\231\155\184\230\156\186\232\138\130\231\130\185",
            ExecuteFunc = "ToggleIndoorCamera"
          },
          {
            Text = "\230\137\147\229\141\176\231\155\184\230\156\186\231\155\184\229\175\185\231\142\169\229\174\182MeshRoot\231\154\132\228\189\141\231\189\174",
            ExecuteFunc = "PrintArmRelativeTransform"
          },
          {
            Text = "\232\166\134\229\134\153\230\145\135\232\135\130\230\151\139\232\189\172Lag\233\128\159\229\186\166",
            ExecuteFunc = "DebugOverrideArmRotLagSpeed",
            ParaNum = 1,
            ParaNames = {"Speed"},
            AutoClose = true
          },
          {
            Text = "\230\184\133\233\153\164BoneInfo\229\188\186\229\136\182\232\166\134\229\134\153",
            ExecuteFunc = "DebugClearArmRotLagSpeed",
            AutoClose = true
          },
          {
            Text = "PIE\231\131\173\233\135\141\232\189\189\231\155\184\230\156\186\231\179\187\231\187\159\233\133\141\231\189\174",
            ExecuteFunc = "CameraPIEHotReload",
            AutoClose = true
          }
        }
      },
      {
        Text = "\231\155\184\230\156\186\232\138\130\231\130\185",
        MenuEntryList = _SP.GMSystem.BuildCameraEPDebugMenu()
      },
      {
        Text = "\231\155\184\230\156\186\232\138\130\231\130\185\229\188\186\229\136\182\229\191\189\231\149\165",
        MenuEntryList = _SP.GMSystem.BuildCameraEPIgnoreDebugMenu()
      }
    }
  },
  {
    Text = "\229\175\188\232\136\170\231\179\187\231\187\159",
    SubMenuList = {
      {
        Text = "\229\175\188\232\136\170\231\155\184\229\133\179",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\188\128\229\175\188\232\136\170\231\130\185\232\176\131\232\175\149",
            ExecuteFunc = "ToggleNavDebug"
          },
          {
            Text = "\232\174\190\231\189\174\230\160\183\228\190\139\229\175\188\232\136\170\231\130\185",
            ExecuteFunc = "SetSampleNavPoint"
          },
          {
            Text = "\231\167\187\233\153\164\230\160\183\228\190\139\229\175\188\232\136\170\231\130\185",
            ExecuteFunc = "RemoveSampleNavPoint"
          },
          {
            Text = "\232\174\190\231\189\174\229\133\179\232\129\148NPC\230\160\183\228\190\139\229\175\188\232\136\170\231\130\185",
            ExecuteFunc = "SetSampleNavPointWithNPC"
          },
          {
            Text = "\232\174\190\231\189\174\229\175\188\232\136\170\232\140\131\229\155\180\230\160\183\228\190\139\229\175\188\232\136\170\231\130\185",
            ExecuteFunc = "SetSampleNavPointWithRange"
          },
          {
            Text = "\232\174\190\231\189\174\230\160\183\228\190\139\229\175\188\232\136\170\231\130\185\228\184\142\229\156\176\229\155\190\229\175\188\232\136\170",
            ExecuteFunc = "SetSampleNavPointWithMap"
          },
          {
            Text = "\232\174\190\231\189\174\229\164\154\228\184\170\230\160\183\228\190\139\229\175\188\232\136\170\231\130\185",
            ExecuteFunc = "SetSampleNavPointMulti"
          }
        }
      }
    }
  },
  {
    Text = "\230\161\136\228\187\182\231\179\187\231\187\159",
    SubMenuList = {
      {
        Text = "\231\149\140\233\157\162\231\155\184\229\133\179",
        MenuEntryList = {
          {
            Text = "\229\188\128\229\133\179\230\161\136\228\187\182\231\149\140\233\157\162",
            ExecuteFunc = "OpenCaseUI"
          },
          {
            Text = "\230\137\147\229\188\128\231\156\159\231\155\184\229\155\158\233\161\190\231\149\140\233\157\162",
            ExecuteFunc = "Case_OpenTruthReview",
            ParaNum = 1,
            ParaNames = {
              "\230\161\136\228\187\182ID(\231\169\186=\229\189\147\229\137\141)"
            }
          },
          {
            Text = "\228\188\170\233\128\160\228\184\128\228\184\170\230\161\136\228\187\182, \229\185\182\230\137\147\229\188\128\231\149\140\233\157\162",
            ExecuteFunc = "OpenCaseUIToFakeCase"
          },
          {
            Text = "\228\188\170\233\128\160\228\184\128\228\184\170\230\161\136\228\187\182",
            ExecuteFunc = "FakeCaseData"
          },
          {
            Text = "\229\188\128\229\144\175\230\156\172\229\156\176\230\168\161\229\188\143",
            ExecuteFunc = "StartCaseLocalMode"
          },
          {
            Text = "\229\133\179\233\151\173\230\156\172\229\156\176\230\168\161\229\188\143",
            ExecuteFunc = "StopCaseLocalMode"
          }
        }
      },
      {
        Text = "\230\161\136\228\187\182\231\155\184\229\133\179",
        MenuEntryList = {
          {
            Text = "\232\190\147\229\135\186\230\161\136\228\187\182\228\191\161\230\129\175",
            ExecuteFunc = "CasePrintStatus"
          },
          {
            Text = "\232\175\183\230\177\130\232\174\190\231\189\174\231\186\191\231\180\162",
            ExecuteFunc = "CaseSetClue"
          },
          {
            Text = "\230\161\136\228\187\182\230\142\168\232\191\155\228\184\128\228\184\170\233\152\182\230\174\181",
            ExecuteFunc = "CaseAdvance"
          },
          {
            Text = "\230\161\136\228\187\182\230\142\168\232\191\155\229\136\176\230\140\135\229\174\154\229\136\134\230\148\175",
            ExecuteFunc = "CaseAdvanceToBranch",
            ParaNum = 2,
            ParaNames = {
              "\230\161\136\228\187\182ID",
              "\231\155\174\230\160\135\229\136\134\230\148\175StageID"
            }
          },
          {
            Text = "\229\155\158\230\186\175/\229\155\158\233\128\128\230\161\136\228\187\182",
            ExecuteFunc = "CasePushBack"
          },
          {
            Text = "\229\133\172\229\184\131\230\161\136\228\187\182",
            ExecuteFunc = "CasePublishStage"
          },
          {
            Text = "\231\160\180\232\167\163\232\175\129\231\137\169",
            ExecuteFunc = "CaseReqEvidenceExplored"
          },
          {
            Text = "\232\183\179\232\189\172\230\161\136\228\187\182\230\128\157\231\187\180\231\169\186\233\151\180",
            ExecuteFunc = "CaseTravelToCaseMindPalace"
          },
          {
            Text = "\233\162\134\229\143\150\230\161\136\228\187\182\229\165\150\229\138\177",
            ExecuteFunc = "CaseClaimReward"
          }
        }
      }
    }
  },
  {
    Text = "\230\136\191\228\186\167\231\179\187\231\187\159",
    SubMenuList = {
      {
        Text = "\230\136\191\228\186\167\231\155\184\229\133\179",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\188\128\230\136\191\228\186\167\231\149\140\233\157\162",
            ExecuteFunc = "OpenHouseUI"
          },
          {
            Text = "\230\136\191\229\156\176\228\186\167\232\167\163\233\148\129",
            ExecuteFunc = "House_ReqUnlock",
            ParaNum = 1,
            ParaNames = {"HouseID"}
          },
          {
            Text = "\228\185\176\230\136\191\228\186\167",
            ExecuteFunc = "House_ReqBuy",
            ParaNum = 1,
            ParaNames = {"HouseID"}
          },
          {
            Text = "\230\136\191\228\186\167\229\141\135\231\186\167",
            ExecuteFunc = "House_ReqLevelUp",
            ParaNum = 1,
            ParaNames = {"HouseID"}
          },
          {
            Text = "\230\160\184\229\191\131\230\136\191\228\186\167\229\188\128\228\184\154",
            ExecuteFunc = "House_ReqOpen"
          },
          {
            Text = "\230\146\173\230\148\190\232\180\167\229\184\129\230\160\143\230\148\182\231\155\138\229\138\168\230\149\136",
            ExecuteFunc = "PlayCliamIncomeAnim"
          },
          {
            Text = "\230\137\147\229\141\176\230\136\191\228\186\167\230\149\176\230\141\174",
            ExecuteFunc = "GM_PrintAllHouseInfo",
            ParaNum = 1,
            ParaNames = {
              "NeedNotOwned? 1/0?"
            }
          },
          {
            Text = "\230\137\147\229\141\176\230\136\191\228\186\167\229\149\134\229\186\151\230\149\176\230\141\174",
            ExecuteFunc = "GM_PrintHouseShopInfo"
          },
          {
            Text = "\232\175\183\230\177\130\230\136\191\228\186\167\229\149\134\229\186\151\230\149\176\230\141\174",
            ExecuteFunc = "House_ReqShopInfo"
          },
          {
            Text = "\229\136\183\230\150\176\230\136\191\228\186\167\229\149\134\229\186\151\230\149\176\230\141\174",
            ExecuteFunc = "House_ReqRefreshShop"
          },
          {
            Text = "\232\180\173\228\185\176\230\136\191\228\186\167\229\149\134\229\186\151\231\137\169\229\147\129",
            ExecuteFunc = "House_ReqBuyShopGoods",
            ParaNum = 2,
            ParaNames = {"ItemID", "Count"}
          },
          {
            Text = "\230\137\147\229\188\128\230\180\190\233\169\187\231\149\140\233\157\162",
            ExecuteFunc = "RealtySystemOpenTest",
            ParaNum = 1,
            ParaNames = {"HouseID"}
          },
          {
            Text = "\230\137\147\229\188\128\230\180\190\233\169\187\230\128\187\232\167\136\231\149\140\233\157\162",
            ExecuteFunc = "RealtySystemOpenAll"
          },
          {
            Text = "\230\137\147\229\188\128LQ0\228\184\187\231\149\140\233\157\162",
            ExecuteFunc = "GM_UIAction_OpenLQ0RealtyMainUI"
          },
          {
            Text = "\230\137\147\229\188\128\232\175\166\230\131\133\231\149\140\233\157\162",
            ExecuteFunc = "GM_HouseOpenDetailPanel"
          },
          {
            Text = "\230\137\147\229\188\128\230\136\191\228\186\167\231\187\143\232\144\165\231\173\137\231\186\167\230\143\144\229\141\135\231\149\140\233\157\162",
            ExecuteFunc = "GM_HouseOpenLevelUpRewardUI"
          },
          {
            Text = "\230\136\191\228\186\167\232\167\163\233\148\129\228\190\167\232\190\185\230\160\143\230\181\139\232\175\149",
            ExecuteFunc = "GMPushNewSideHouseUnlockTip",
            ParaNum = 1,
            ParaNames = {"HouseID"}
          },
          {
            Text = "\230\155\180\230\148\185\230\136\191\228\186\167\231\138\182\230\128\129",
            ExecuteFunc = "House_ForceSetState",
            ParaNum = 2,
            ParaNames = {"HouseID", "State"}
          },
          {
            Text = "\230\146\173\230\148\190\230\148\182\231\155\138\230\148\182\229\143\150\229\138\168\230\149\136",
            ExecuteFunc = "GM_HousePlayClaimEarningsEffect"
          }
        }
      },
      {
        Text = "\230\136\191\228\186\167\230\180\190\233\129\163\231\155\184\229\133\179",
        MenuEntryList = {
          {
            Text = "\230\180\190\233\129\163\232\167\146\232\137\178\229\136\176\230\136\191\228\186\167",
            ExecuteFunc = "House_ReqDispatch",
            ParaNum = 4,
            ParaNames = {
              "HouseID",
              "CharacterID1",
              "CharacterID2",
              "CharacterID3"
            }
          },
          {
            Text = "\228\187\142\230\136\191\229\173\144\230\146\164\229\155\158\232\167\146\232\137\178",
            ExecuteFunc = "House_ReqExitDispatch",
            ParaNum = 1,
            ParaNames = {"HouseID"}
          },
          {
            Text = "\233\162\134\229\143\150\230\180\190\233\129\163\229\165\150\229\138\177",
            ExecuteFunc = "House_ReqClaimDispatchReward",
            ParaNum = 1,
            ParaNames = {"HouseID"}
          },
          {
            Text = "\228\184\128\233\148\174\233\162\134\229\143\150\230\180\190\233\129\163\229\165\150\229\138\177",
            ExecuteFunc = "House_ReqBatchClaimDispatchReward"
          },
          {
            Text = "\228\184\128\233\148\174\233\135\141\230\150\176\230\180\190\233\129\163",
            ExecuteFunc = "House_ReqReDispatchFromSnapshot"
          },
          {
            Text = "\230\137\147\229\141\176\232\167\146\232\137\178\229\133\168\229\177\128\230\138\128\232\131\189",
            ExecuteFunc = "GM_HouseDispatch_PrintGlobalEffect",
            ParaNum = 2,
            ParaNames = {"CharaID", "HouseID"}
          },
          {
            Text = "\230\181\139\232\175\149\230\180\190\233\129\163\229\165\150\229\138\177",
            ExecuteFunc = "House_TestSettlementCollectPrompt"
          }
        }
      },
      {
        Text = "\230\136\191\228\186\167\231\155\184\230\156\186\231\155\184\229\133\179",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\141\176\229\189\147\229\137\141\231\154\132\228\189\141\231\189\174",
            ExecuteFunc = "GM_PrintPlayerCurrentCameraInfo"
          },
          {
            Text = "\231\167\187\229\138\168\229\136\176\230\159\144\228\184\170\231\130\185",
            ExecuteFunc = "GM_HouseMoveCamera",
            ParaNum = 4,
            ParaNames = {
              "Pos: X$Y$Z",
              "Rot: X$Y$Z",
              "FOV",
              "BlendTime"
            }
          },
          {
            Text = "\228\187\142\230\159\144\231\130\185\231\167\187\229\138\168\229\136\176\230\159\144\231\130\185",
            ExecuteFunc = "GM_HouseMoveCameraFromAToB",
            ParamNum = 6,
            ParaNames = {
              "FromPos: X$Y$Z",
              "FromRot: X$Y$Z",
              "ToPos: X$Y$Z",
              "ToRot: X$Y$Z",
              "FOV",
              "Duration"
            }
          },
          {
            Text = "\233\128\128\229\135\186\230\136\191\228\186\167\231\155\184\230\156\186",
            ExecuteFunc = "GM_QuitHouseCamera"
          },
          {
            Text = "\231\167\187\229\138\168\229\136\176\230\136\191\228\186\167\231\155\184\230\156\186",
            ExecuteFunc = "GM_MoveHouseCameraToArea",
            ParaNum = 1,
            ParaNames = {"AreaID"}
          },
          {
            Text = "\231\167\187\229\138\168\229\136\176\230\136\191\228\186\167\231\155\184\230\156\186\229\136\176\230\159\144\230\136\191\229\173\144\228\184\138\230\150\185",
            ExecuteFunc = "GM_HouseMoveToHouseTop",
            ParaNum = 2,
            ParaNames = {
              "HouseID",
              "HeightOffset"
            }
          }
        }
      },
      {
        Text = "\231\142\169\230\179\149",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\188\128\232\176\131\232\175\149\229\138\159\232\131\189",
            ExecuteFunc = "OpenHouseGameplayDebug"
          },
          {
            Text = "\229\133\179\233\151\173\232\176\131\232\175\149\229\138\159\232\131\189",
            ExecuteFunc = "CloseHouseGameplayDebug"
          },
          {
            Text = "\230\152\190\231\164\186LoadPoint",
            ExecuteFunc = "House_ToggleLoadPointDebug"
          }
        }
      },
      {
        Text = "\229\134\133\230\153\175\230\136\191\228\186\167",
        MenuEntryList = {
          {
            Text = "\229\134\133\230\153\175\230\136\191\228\186\167\229\133\165\228\189\143",
            ExecuteFunc = "GM_HouseInteriorResident",
            ParaNum = 6,
            ParaNames = {
              "HouseID",
              "ButlerCharacterID",
              "CharacterID1",
              "CharacterID2",
              "CharacterID3",
              "CharacterID4"
            }
          },
          {
            Text = "\229\134\133\230\153\175\230\136\191\228\186\167\232\167\146\232\137\178\228\186\146\229\138\168",
            ExecuteFunc = "GM_HouseInteriorCharInteract",
            ParaNum = 2,
            ParaNames = {
              "HouseID",
              "CharacterID"
            }
          },
          {
            Text = "\230\137\147\229\141\176\230\136\191\228\186\167\229\174\182\229\133\183\228\184\137\229\177\130\230\149\176\230\141\174",
            ExecuteFunc = "GM_HouseFurniturePrintThreeLevel",
            ParaNum = 1,
            ParaNames = {"HouseID"}
          },
          {
            Text = "\230\137\147\229\141\176\230\136\191\228\186\167\229\174\182\229\133\183\230\136\191\233\151\180\229\136\151\232\161\168",
            ExecuteFunc = "GM_HouseFurniturePrintRooms",
            ParaNum = 1,
            ParaNames = {"HouseID"}
          },
          {
            Text = "\230\137\147\229\141\176\230\136\191\228\186\167\229\174\182\229\133\183\230\143\146\230\167\189\229\136\151\232\161\168",
            ExecuteFunc = "GM_HouseFurniturePrintSlots",
            ParaNum = 1,
            ParaNames = {"RoomID"}
          },
          {
            Text = "\230\137\147\229\141\176\230\143\146\230\167\189\229\143\175\230\155\191\230\141\162\229\174\182\229\133\183\229\136\151\232\161\168",
            ExecuteFunc = "GM_HouseFurniturePrintCandidates",
            ParaNum = 1,
            ParaNames = {"PositionID"}
          },
          {
            Text = "\230\137\147\229\141\176\232\189\175\230\167\189\228\189\141\229\143\175\230\155\191\230\141\162\229\174\182\229\133\183\229\136\151\232\161\168",
            ExecuteFunc = "GM_HouseFurniturePrintTwoLevel",
            ParaNum = 2,
            ParaNames = {
              "PositionID",
              "SlotPath(\233\128\151\229\143\183\229\136\134\233\154\148\239\188\140\229\143\175\231\169\186)"
            }
          },
          {
            Text = "\229\136\157\229\167\139\229\140\150\229\134\133\230\153\175\230\136\191\228\186\167\231\155\184\230\156\186",
            ExecuteFunc = "GM_HouseFurnitureCameraInit"
          },
          {
            Text = "\231\167\187\229\138\168\229\134\133\230\153\175\230\136\191\228\186\167\231\155\184\230\156\186",
            ExecuteFunc = "GM_HouseFurnitureCameraMove",
            ParaNum = 2,
            ParaNames = {
              "PositionID",
              "BlackScreen(0/1)"
            }
          },
          {
            Text = "\233\135\138\230\148\190\229\134\133\230\153\175\230\136\191\228\186\167\231\155\184\230\156\186",
            ExecuteFunc = "GM_HouseFurnitureCameraRelease"
          },
          {
            Text = "\232\142\183\229\143\150\230\136\191\228\186\167\229\174\182\229\133\183",
            ExecuteFunc = "GM_HouseFurnitureGet",
            ParaNum = 1,
            ParaNames = {"HouseID"}
          },
          {
            Text = "\230\155\191\230\141\162\230\136\191\228\186\167\229\174\182\229\133\183",
            ExecuteFunc = "GM_HouseFurnitureReplace",
            ParaNum = 3,
            ParaNames = {
              "PositionID",
              "FurnitureID",
              "TargetPath(\233\128\151\229\143\183\229\136\134\233\154\148)"
            }
          },
          {
            Text = "\232\191\155\229\133\165\229\174\182\229\133\183\233\162\132\232\167\136",
            ExecuteFunc = "GM_HouseFurniturePreviewBegin",
            ParaNum = 1,
            ParaNames = {"RoomID"}
          },
          {
            Text = "\233\162\132\232\167\136\229\174\182\229\133\183",
            ExecuteFunc = "GM_HouseFurniturePreviewFurniture",
            ParaNum = 2,
            ParaNames = {
              "PositionID",
              "FurnitureID"
            }
          },
          {
            Text = "\233\162\132\232\167\136\233\153\132\229\177\158\232\163\133\233\165\176\231\137\169",
            ExecuteFunc = "GM_HouseFurniturePreviewAttachment",
            ParaNum = 4,
            ParaNames = {
              "PositionID",
              "DecorationItemID",
              "ContainerSlotID",
              "AttachmentItemID"
            }
          },
          {
            Text = "\229\136\135\230\141\162\229\174\182\229\133\183\233\162\132\232\167\136\230\167\189\228\189\141",
            ExecuteFunc = "GM_HouseFurniturePreviewSwitchSlot",
            ParaNum = 2,
            ParaNames = {
              "PositionID",
              "SlotPath(\233\128\151\229\143\183\229\136\134\233\154\148)"
            }
          },
          {
            Text = "\229\136\135\230\141\162\229\174\182\229\133\183\233\162\132\232\167\136\230\136\191\233\151\180",
            ExecuteFunc = "GM_HouseFurniturePreviewSwitchRoom",
            ParaNum = 1,
            ParaNames = {"RoomID"}
          },
          {
            Text = "\233\128\128\229\135\186\229\174\182\229\133\183\233\162\132\232\167\136",
            ExecuteFunc = "GM_HouseFurniturePreviewEnd"
          },
          {
            Text = "\230\159\165\232\175\162\229\174\182\229\133\183\233\129\147\229\133\183ID",
            ExecuteFunc = "GM_HouseFurnitureGetItemID",
            ParaNum = 1,
            ParaNames = {
              "FurnitureID"
            }
          },
          {
            Text = "\229\162\158\229\138\160\229\174\182\229\133\183\239\188\136\228\187\133\230\156\172\229\156\176\239\188\137",
            ExecuteFunc = "GM_HouseFurnitureAddLocal",
            ParaNum = 2,
            ParaNames = {
              "FurnitureID",
              "Count"
            }
          },
          {
            Text = "\232\167\146\232\137\178\229\174\182\229\133\183\230\146\173\230\148\190G\231\177\187",
            ExecuteFunc = "GM_HouseFurnitureUsagePlayGScenario",
            ParaNum = 3,
            ParaNames = {
              "CharacterID",
              "SlotID",
              "FurnitureItemID"
            }
          },
          {
            Text = "\230\139\137\232\181\183\230\152\190\231\164\186\233\130\128\231\186\166\232\167\146\232\137\178",
            ExecuteFunc = "GM_HomesteadStartInviteCharacter",
            ParaNum = 1,
            ParaNames = {
              "CharacterID"
            }
          },
          {
            Text = "\229\136\135\230\141\162\230\152\190\231\164\186\233\130\128\231\186\166\232\167\146\232\137\178",
            ExecuteFunc = "GM_HomesteadCreateCharacter",
            ParaNum = 1,
            ParaNames = {
              "CharacterID"
            }
          },
          {
            Text = "\229\129\156\230\173\162\230\152\190\231\164\186\233\130\128\231\186\166\232\167\146\232\137\178",
            ExecuteFunc = "GM_HomesteadStopInviteCharacter"
          }
        }
      },
      {
        Text = "\229\134\133\230\153\175\230\136\191\228\186\167UI",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\188\128\229\134\133\230\153\175\230\136\191\228\186\167\229\144\140\229\177\133\233\130\128\231\186\166\231\149\140\233\157\162",
            ExecuteFunc = "GM_HouseInterior_OpenButlerUI"
          },
          {
            Text = "\230\137\147\229\188\128\229\134\133\230\153\175\230\136\191\228\186\167\231\174\161\229\174\182\230\138\128\232\131\189\232\175\166\230\131\133\231\149\140\233\157\162",
            ExecuteFunc = "GM_HouseInterior_OpenButlerSkillUI"
          },
          {
            Text = "\230\137\147\229\188\128\229\134\133\230\153\175\230\136\191\228\186\167\231\174\161\229\174\182\228\184\147\229\177\158\229\145\168\230\156\172/\230\137\171\232\141\161\231\149\140\233\157\162",
            ExecuteFunc = "GM_HouseInterior_OpenButlerDungeonUI"
          },
          {
            Text = "\230\137\147\229\188\128\229\134\133\230\153\175\230\136\191\228\186\167\232\163\133\228\191\174\228\184\187\231\149\140\233\157\162",
            ExecuteFunc = "GM_HouseInterior_OpenDecorationUI"
          },
          {
            Text = "\230\137\147\229\188\128\229\134\133\230\153\175\230\136\191\228\186\167\232\163\133\228\191\174\231\149\140\233\157\162",
            ExecuteFunc = "GM_HouseInterior_OpenDecorationUI",
            ParaNum = 3,
            ParaNames = {
              "PositionID\239\188\1360\239\188\154\228\184\187\231\149\140\233\157\162\239\188\155\230\173\163\230\149\180\230\149\176\239\188\154\229\155\186\229\174\154\229\174\182\229\133\183\228\184\128\231\186\167\231\130\185\228\189\141\239\188\137",
              "\230\156\128\229\164\167\230\149\176\233\135\143\230\181\139\232\175\149\239\188\1360\239\188\154\229\133\179\233\151\173\239\188\1551\239\188\154\229\188\128\229\144\175\239\188\137",
              "\232\183\179\232\191\135\233\162\132\232\167\136\230\181\139\232\175\149\239\188\1360\239\188\154\229\133\179\233\151\173\239\188\1551\239\188\154\229\188\128\229\144\175\239\188\137"
            },
            DefaultParams = {
              0,
              0,
              0
            },
            SaveConfig = false
          }
        }
      }
    }
  },
  {
    Text = "\232\189\189\229\133\183\231\179\187\231\187\159",
    SubMenuList = {
      {
        Text = "Sequence",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\188\128\232\189\189\229\133\183 Sequence",
            ExecuteFunc = "GM_VehicleOpenSequence",
            ParaNum = 1,
            ParaNames = {
              "SequenceID\239\188\136\231\169\186\229\128\188\228\189\191\231\148\168 Vehicle SMC \233\187\152\232\174\164\233\133\141\231\189\174\239\188\137"
            },
            DefaultParams = {},
            SaveConfig = false,
            AutoClose = true
          },
          {
            Text = "\229\141\184\232\189\189\232\189\189\229\133\183 Sequence",
            ExecuteFunc = "GM_VehicleUnloadSequence",
            ParaNum = 1,
            ParaNames = {
              "SequenceID\239\188\136\231\169\186\229\128\188\228\189\191\231\148\168 Vehicle SMC \233\187\152\232\174\164\233\133\141\231\189\174\239\188\137"
            },
            DefaultParams = {},
            SaveConfig = false,
            AutoClose = true
          }
        }
      },
      {
        Text = "\233\169\172\229\140\185\229\174\158\228\190\139\228\184\142\231\154\174\232\130\164",
        MenuEntryList = {
          {
            Text = "\229\136\135\230\141\162\233\169\172\231\154\174\232\130\164",
            ExecuteFunc = "GM_Horse_ChangeSkin",
            ParaNum = 2,
            ParaNames = {
              "PawnID",
              "CharacterSkinID"
            },
            DefaultParams = {"110001", "110001002"},
            AutoClose = true
          },
          {
            Text = "\230\129\162\229\164\141\233\187\152\232\174\164\233\169\172\231\154\174\232\130\164",
            ExecuteFunc = "GM_Horse_ResetSkin",
            AutoClose = true
          }
        }
      },
      {
        Text = "\233\169\172\231\154\174\229\177\149\231\164\186",
        MenuEntryList = {
          {
            Text = "\233\169\172\231\154\174\229\177\149\231\164\186\229\128\141\231\142\135GM\229\188\128\229\133\179",
            ExecuteFunc = "GM_VehicleToggleHorseShowRateGM",
            ParaNum = 1,
            ParaNames = {"0\229\133\1791\229\188\128"},
            DefaultParams = {"0"},
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\232\174\190\231\189\174\228\184\137\232\174\190\229\164\135\231\188\169\230\148\190\233\128\159\231\142\135",
            ParaNum = 3,
            ParaNames = {
              "\233\188\160\230\160\135\228\185\152\229\128\188",
              "\230\137\139\230\159\132\228\185\152\229\128\188",
              "\232\167\166\230\142\167\228\185\152\229\128\188"
            },
            ExecuteFunc = "GM_VehicleSetHorseShowScaleRates",
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\232\174\190\231\189\174\228\184\137\232\174\190\229\164\135\230\151\139\232\189\172\233\128\159\231\142\135",
            ParaNum = 3,
            ParaNames = {
              "\233\188\160\230\160\135\228\185\152\229\128\188",
              "\230\137\139\230\159\132\228\185\152\229\128\188",
              "\232\167\166\230\142\167\228\185\152\229\128\188"
            },
            ExecuteFunc = "GM_VehicleSetHorseShowRotateRates",
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\232\174\190\231\189\174\230\151\139\232\189\172\232\189\180\229\129\143\231\167\187",
            ParaNum = 1,
            ParaNames = {
              "X\232\189\180\229\129\143\231\167\187\239\188\136\228\184\141\228\188\160\229\136\153\230\137\147\229\141\176\229\189\147\229\137\141\229\128\188\239\188\137"
            },
            ExecuteFunc = "GM_VehicleSetHorseShowRotateAxisOffset",
            SaveConfig = false,
            AutoClose = false
          }
        }
      },
      {
        Text = "\233\169\172\229\140\185",
        MenuEntryList = {
          {
            Text = "\228\184\128\233\148\174\230\158\132\229\187\186\233\169\172\229\140\185\230\168\161\230\139\159\230\149\176\230\141\174",
            ExecuteFunc = "UINavigationTest_VehicleHorse_BuildData",
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\230\159\165\232\175\162\233\169\172\229\140\185\230\149\176\230\141\174",
            ExecuteFunc = "UINavigationTest_VehicleHorse_Data",
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\230\137\147\229\141\176\229\189\147\229\137\141\233\169\172\229\140\185\230\149\176\230\141\174\239\188\136\229\144\171\232\163\133\229\164\135\239\188\137",
            ExecuteFunc = "UINavigationTest_VehicleHorse_PrintData",
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\229\136\135\230\141\162\233\169\172\229\140\185",
            ParaNum = 2,
            ParaNames = {
              "\232\189\189\229\133\183\229\148\175\228\184\128\231\188\150\229\143\183\239\188\136\233\155\182\228\184\186\229\189\147\229\137\141\233\166\150\229\140\185\239\188\137",
              "\231\154\174\232\130\164ID\239\188\136\233\155\182\228\184\186\233\187\152\232\174\164\231\154\174\232\130\164\239\188\137"
            },
            DefaultParams = {"0", "0"},
            ExecuteFunc = "UINavigationTest_VehicleHorse_Change",
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\230\150\176\229\162\158\233\169\172\229\140\185\231\154\174\232\130\164\233\128\154\231\159\165",
            ParaNum = 2,
            ParaNames = {
              "\232\189\189\229\133\183\229\148\175\228\184\128\231\188\150\229\143\183\239\188\136\233\155\182\228\184\186\229\189\147\229\137\141\233\166\150\229\140\185\239\188\137",
              "\231\154\174\232\130\164ID\239\188\136\233\155\182\228\184\186\232\135\170\229\138\168\239\188\137"
            },
            DefaultParams = {"0", "0"},
            ExecuteFunc = "UINavigationTest_VehicleHorse_AddSkin",
            SaveConfig = false,
            AutoClose = false
          }
        }
      },
      {
        Text = "\233\169\172\230\156\175",
        MenuEntryList = {
          {
            Text = "\228\184\128\233\148\174\230\158\132\229\187\186\233\169\172\230\156\175\230\168\161\230\139\159\230\149\176\230\141\174",
            ExecuteFunc = "UINavigationTest_HorseSkill_BuildData",
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\230\159\165\232\175\162\233\169\172\230\156\175\230\149\176\230\141\174",
            ExecuteFunc = "UINavigationTest_HorseSkill_Data",
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\230\137\147\229\141\176\229\189\147\229\137\141\233\169\172\230\156\175\230\149\176\230\141\174",
            ExecuteFunc = "UINavigationTest_HorseSkill_PrintData",
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\233\169\172\230\156\175\229\138\160\231\130\185",
            ParaNum = 2,
            ParaNames = {
              "\232\138\130\231\130\185\231\188\150\229\143\183\239\188\136\233\155\182\228\184\186\232\135\170\229\138\168\239\188\137",
              "\230\138\128\232\131\189\230\160\145\231\177\187\229\158\139"
            },
            DefaultParams = {"0", "2"},
            ExecuteFunc = "UINavigationTest_HorseSkill_Upgrade",
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\230\168\161\230\139\159\233\135\141\231\189\174\233\169\172\230\156\175",
            ExecuteFunc = "UINavigationTest_HorseSkill_Reset",
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\229\186\148\231\148\168\233\170\145\230\156\175\229\191\171\231\133\167",
            ExecuteFunc = "UINavigationTest_HorseSkill_ApplySnapshot",
            SaveConfig = false,
            AutoClose = false
          }
        }
      },
      {
        Text = "\229\177\158\230\128\167",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\141\176\229\177\158\230\128\167\229\128\188",
            ParaNum = 1,
            ParaNames = {"\229\177\158\230\128\167\229\144\141"},
            ExecuteFunc = "Vehicle_PrintAttribute",
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\230\137\147\229\141\176\229\189\147\229\137\141Buff",
            ExecuteFunc = "Vehicle_PrintBuffs",
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\230\183\187\229\138\160Buff",
            ParaNum = 1,
            ParaNames = {"BuffID"},
            ExecuteFunc = "Vehicle_ApplyBuff",
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\231\167\187\233\153\164Buff",
            ParaNum = 1,
            ParaNames = {"BuffID"},
            ExecuteFunc = "Vehicle_CancelBuff",
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\230\184\133\231\169\186Buff",
            ExecuteFunc = "Vehicle_ClearBuffs",
            SaveConfig = false,
            AutoClose = false
          }
        }
      }
    }
  },
  {
    Text = "\229\188\149\229\175\188",
    SubMenuList = {
      {
        Text = "\229\136\134\229\143\145",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\141\176\229\189\147\229\137\141\229\188\149\229\175\188",
            ExecuteFunc = "PrintCurrentGuide"
          },
          {
            Text = "\230\137\147\229\141\176\230\142\146\233\152\159\229\188\149\229\175\188",
            ExecuteFunc = "PrintWaitingGuide"
          },
          {
            Text = "\229\188\128\229\167\139\229\188\149\229\175\188[\229\188\149\229\175\188ID]",
            ExecuteFunc = "StartGuide"
          },
          {
            Text = "\232\183\179\232\191\135\229\189\147\229\137\141\229\188\149\229\175\188\230\173\165\233\170\164",
            ExecuteFunc = "FinishCurrentGuideStep"
          },
          {
            Text = "\231\187\147\230\157\159\229\189\147\229\137\141\229\188\149\229\175\188",
            ExecuteFunc = "StopGuide"
          },
          {
            Text = "\229\144\175\229\138\168\230\137\128\230\156\137\229\188\149\229\175\188(\232\176\131\232\175\149\231\137\136\230\156\172)",
            ExecuteFunc = "StartAllGuide"
          },
          {
            Text = "\231\187\147\230\157\159\230\137\128\230\156\137\229\188\149\229\175\188",
            ExecuteFunc = "StopAllGuide"
          },
          {
            Text = "\231\166\129\231\148\168\230\137\128\230\156\137\229\188\149\229\175\188(\230\156\172\229\156\176)",
            ExecuteFunc = "DisableAllGuide",
            IsCheckBox = true,
            SaveConfig = true,
            AutoClose = false
          },
          {
            Text = "\230\137\147\229\188\128\229\155\190\230\150\135[\229\188\149\229\175\188ID]",
            ExecuteFunc = "OpenGraphicGuide"
          },
          {
            Text = "\230\137\147\229\188\128\230\149\153\231\168\139\230\148\182\229\189\149(\228\188\170\230\149\176\230\141\174)",
            ExecuteFunc = "OpenTutorial"
          },
          {
            Text = "\230\183\187\229\138\160\228\184\128\230\157\161\230\149\153\231\168\139",
            ExecuteFunc = "AddNewGuideBookItem"
          },
          {
            Text = "\229\129\156\230\173\162\230\149\153\231\168\139shortcut",
            ExecuteFunc = "StopGuideBookShortcut"
          },
          {
            Text = "\229\188\186\232\161\140\229\188\128\229\144\175\230\137\139\230\159\132\229\188\149\229\175\188(toggle)",
            ExecuteFunc = "GuideForceEnableGamePadMode"
          },
          {
            Text = "\230\137\147\229\141\176\229\188\149\229\175\188\231\179\187\231\187\159\231\138\182\230\128\129",
            ExecuteFunc = "PrintGuideSystemInfo"
          },
          {
            Text = "\229\129\156\230\173\162\232\167\166\229\143\145\229\188\149\229\175\188",
            ExecuteFunc = "StopTriggerGuide"
          }
        }
      }
    }
  },
  {
    Text = "\229\133\168\229\177\128\228\186\139\228\187\182",
    SubMenuList = {
      {
        Text = "\228\186\139\228\187\182&\232\167\163\233\148\129",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\141\176\232\167\163\233\148\129\230\157\161\228\187\182",
            ParaNames = {
              "UnlockConditionID"
            },
            ExecuteFunc = "DebugPrintUnlockCondition"
          },
          {
            Text = "\230\137\147\229\141\176\231\179\187\231\187\159\232\167\163\233\148\129\231\138\182\230\128\129",
            ParaNames = {"FeatureID"},
            ExecuteFunc = "DebugPrintFeatureUnlockState"
          },
          {
            Text = "\230\137\147\229\141\176\229\174\162\230\136\183\231\171\175\231\187\159\232\174\161\228\184\138\230\138\165\228\186\139\228\187\182\231\138\182\230\128\129",
            ExecuteFunc = "DebugPrintClientEventState"
          }
        }
      },
      {
        Text = "\230\136\144\229\176\177",
        MenuEntryList = {
          {
            Text = "\230\136\144\229\176\177\230\149\176\230\141\174\229\136\183\230\150\176",
            ExecuteFunc = "DebugRefreshAchievementData"
          },
          {
            Text = "\230\137\147\229\141\176\230\136\144\229\176\177\228\191\161\230\129\175",
            ParaNames = {
              "AchievementID"
            },
            ExecuteFunc = "DebugAchievementPrintAchievement"
          },
          {
            Text = "\230\137\147\229\141\176\228\186\140\231\186\167\230\136\144\229\176\177\228\191\161\230\129\175",
            ParaNames = {"GroupID"},
            ExecuteFunc = "DebugAchievementPrintGroup"
          },
          {
            Text = "\230\137\147\229\141\176\228\184\128\231\186\167\230\136\144\229\176\177\228\191\161\230\129\175",
            ParaNames = {"CategoryID"},
            ExecuteFunc = "DebugAchievementPrintCategory"
          },
          {
            Text = "\230\137\147\229\141\176\230\136\144\229\176\177\231\187\159\232\174\161\228\191\161\230\129\175",
            ExecuteFunc = "DebugAchievementPrintSum"
          },
          {
            Text = "\230\136\144\229\176\177\233\162\134\229\165\150",
            ExecuteFunc = "DebugReqAchievementReward"
          }
        }
      },
      {
        Text = "\229\137\141\230\156\159\229\142\134\231\168\139",
        MenuEntryList = {
          {
            Text = "\230\149\176\230\141\174\229\136\183\230\150\176",
            ExecuteFunc = "DebugRefreshNewbieData"
          },
          {
            Text = "\230\137\147\229\141\176\231\138\182\230\128\129",
            ParaNames = {"NewbieID"},
            ExecuteFunc = "DebugNewbiePrintNewbie"
          },
          {
            Text = "\230\137\147\229\141\176\233\152\182\230\174\181\231\138\182\230\128\129",
            ParaNames = {
              "NewbieStageID"
            },
            ExecuteFunc = "DebugNewbiePrintNewbieStage"
          },
          {
            Text = "\233\162\134\229\143\150\229\165\150\229\138\177",
            ParaNames = {"NewbieID"},
            ExecuteFunc = "DebugNewbieReqNewbieReward"
          },
          {
            Text = "\233\162\134\229\143\150\233\152\182\230\174\181\229\165\150\229\138\177",
            ParaNames = {
              "NewbieStageID"
            },
            ExecuteFunc = "DebugNewbieReqNewbieStageReward"
          }
        }
      }
    }
  },
  {
    Text = "\229\133\172\229\145\138&\233\130\174\228\187\182",
    SubMenuList = {
      {
        Text = "\229\133\172\229\145\138&\233\130\174\228\187\182",
        MenuEntryList = {
          {
            Text = "\229\133\172\229\145\138\231\188\150\232\190\145",
            ExecuteFunc = "OpenAnnouncePreviewPanel"
          },
          {
            Text = "\230\137\147\229\188\128\229\133\172\229\145\138\231\149\140\233\157\162",
            ExecuteFunc = "OpenAnnouncePanel"
          },
          {
            Text = "\230\183\187\229\138\160\233\130\174\228\187\182",
            ExecuteFunc = "AddMail"
          },
          {
            Text = "\230\137\147\229\188\128\233\130\174\228\187\182\233\157\162\230\157\191",
            ExecuteFunc = "OpenMail"
          },
          {
            Text = "\231\142\169\230\179\149\232\175\180\230\152\142\231\188\150\232\190\145",
            ExecuteFunc = "OpenFeatureInfoPreviewPanel"
          }
        }
      }
    }
  },
  {
    Text = "\228\185\166\231\177\141\232\167\163\229\175\134",
    SubMenuList = {
      {
        Text = "\228\185\166\231\177\141\232\167\163\229\175\134UI",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\188\128\231\149\140\233\157\162UI",
            ExecuteFunc = "OpenBookDecryptionPanel"
          }
        }
      }
    }
  },
  {
    Text = "\231\179\187\231\187\159\230\142\167\229\136\182",
    SubMenuList = {
      {
        Text = "\230\159\165\232\175\162",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\141\176\230\137\128\230\156\137\231\179\187\231\187\159\231\174\128\231\149\165\228\191\161\230\129\175",
            ExecuteFunc = "PrintAllSystemSimpleInfo"
          },
          {
            Text = "\230\137\147\229\141\176\230\137\128\230\156\137\231\179\187\231\187\159\232\175\166\231\187\134\228\191\161\230\129\175",
            ExecuteFunc = "PrintAllSystemDetailInfo"
          },
          {
            Text = "\230\137\147\229\141\176\231\137\185\229\174\154\231\179\187\231\187\159\231\174\128\231\149\165\228\191\161\230\129\175",
            ExecuteFunc = "PrintSystemSimpleInfo"
          },
          {
            Text = "\230\137\147\229\141\176\231\137\185\229\174\154\231\179\187\231\187\159\232\175\166\231\187\134\228\191\161\230\129\175",
            ExecuteFunc = "PrintSystemDetailInfo"
          },
          {
            Text = "\230\179\168\229\134\140\230\137\128\230\156\137\231\179\187\231\187\159\228\186\139\228\187\182\231\155\145\229\144\172",
            ExecuteFunc = "RegisterAllSystemObserver"
          },
          {
            Text = "\230\179\168\233\148\128\230\137\128\230\156\137\231\179\187\231\187\159\228\186\139\228\187\182\231\155\145\229\144\172",
            ExecuteFunc = "UnRegisterAllSystemObserver"
          },
          {
            Text = "\230\179\168\229\134\140\231\137\185\229\174\154\231\179\187\231\187\159\228\186\139\228\187\182\231\155\145\229\144\172",
            ExecuteFunc = "RegisterSystemObserver"
          },
          {
            Text = "\230\179\168\233\148\128\231\137\185\229\174\154\231\179\187\231\187\159\228\186\139\228\187\182\231\155\145\229\144\172",
            ExecuteFunc = "UnRegisterSystemObserver"
          },
          {
            Text = "\230\137\147\229\141\176\229\189\147\229\137\141\231\179\187\231\187\159\231\187\132\228\191\161\230\129\175",
            ExecuteFunc = "PrintCurrentSystemFunctionGroup"
          },
          {
            Text = "\230\137\147\229\141\176\229\136\135\230\141\162\231\179\187\231\187\159\231\187\132\228\191\161\230\129\175",
            ExecuteFunc = "PrintSwitchingSystemFunctionGroup"
          },
          {
            Text = "\230\137\147\229\141\176\230\142\146\233\152\159\231\179\187\231\187\159\231\187\132\228\191\161\230\129\175",
            ExecuteFunc = "PrintWaitingSystemFunctionGroup"
          }
        }
      },
      {
        Text = "\232\167\163\233\148\129(Unlock)",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\141\176\231\179\187\231\187\159\232\175\166\231\187\134\228\191\161\230\129\175",
            ExecuteFunc = "PrintSystemDetailInfo"
          },
          {
            Text = "\230\179\168\229\134\140\231\179\187\231\187\159\228\186\139\228\187\182\231\155\145\229\144\172",
            ExecuteFunc = "RegisterSystemObserver"
          },
          {
            Text = "\232\167\163\233\148\129\230\137\128\230\156\137\231\179\187\231\187\159",
            ExecuteFunc = "UnlockAllSystemFunction"
          },
          {
            Text = "\233\148\129\229\174\154\230\137\128\230\156\137\231\179\187\231\187\159",
            ExecuteFunc = "LockAllSystemFunction"
          },
          {
            Text = "\232\167\163\233\148\129\231\137\185\229\174\154\231\179\187\231\187\159",
            ExecuteFunc = "UnlockSystemFunction"
          },
          {
            Text = "\233\148\129\229\174\154\231\137\185\229\174\154\231\179\187\231\187\159",
            ExecuteFunc = "LockSystemFunction"
          }
        }
      },
      {
        Text = "\229\144\175\231\148\168(Enable)",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\141\176\231\179\187\231\187\159\232\175\166\231\187\134\228\191\161\230\129\175",
            ExecuteFunc = "PrintSystemDetailInfo"
          },
          {
            Text = "\230\179\168\229\134\140\231\179\187\231\187\159\228\186\139\228\187\182\231\155\145\229\144\172",
            ExecuteFunc = "RegisterSystemObserver"
          },
          {
            Text = "\229\188\128\229\167\139\229\144\175\231\148\168\231\179\187\231\187\159",
            ExecuteFunc = "SetSystemFunctionEnable"
          },
          {
            Text = "\229\129\156\230\173\162\229\144\175\231\148\168\231\179\187\231\187\159",
            ExecuteFunc = "StopSystemFunctionEnable"
          },
          {
            Text = "\229\188\128\229\167\139\231\166\129\231\148\168\231\179\187\231\187\159",
            ExecuteFunc = "SetSystemFunctionDisable"
          },
          {
            Text = "\229\129\156\230\173\162\231\166\129\231\148\168\231\179\187\231\187\159",
            ExecuteFunc = "StopSystemFunctionDisable"
          }
        }
      },
      {
        Text = "\229\138\160\232\189\189(Load)",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\141\176\231\179\187\231\187\159\232\175\166\231\187\134\228\191\161\230\129\175",
            ExecuteFunc = "PrintSystemDetailInfo"
          },
          {
            Text = "\230\179\168\229\134\140\231\179\187\231\187\159\228\186\139\228\187\182\231\155\145\229\144\172",
            ExecuteFunc = "RegisterSystemObserver"
          },
          {
            Text = "\229\188\128\229\167\139\229\138\160\232\189\189\231\179\187\231\187\159",
            ExecuteFunc = "SetSystemFunctionLoad"
          },
          {
            Text = "\229\129\156\230\173\162\229\138\160\232\189\189\231\179\187\231\187\159",
            ExecuteFunc = "StopSystemFunctionLoad"
          }
        }
      },
      {
        Text = "\230\191\128\230\180\187(Active)",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\141\176\231\179\187\231\187\159\232\175\166\231\187\134\228\191\161\230\129\175",
            ExecuteFunc = "PrintSystemDetailInfo"
          },
          {
            Text = "\230\179\168\229\134\140\231\179\187\231\187\159\228\186\139\228\187\182\231\155\145\229\144\172",
            ExecuteFunc = "RegisterSystemObserver"
          },
          {
            Text = "\229\188\128\229\167\139\230\191\128\230\180\187\231\179\187\231\187\159",
            ExecuteFunc = "SetSystemFunctionActive"
          },
          {
            Text = "\229\129\156\230\173\162\230\191\128\230\180\187\231\179\187\231\187\159",
            ExecuteFunc = "StopSystemFunctionActive"
          },
          {
            Text = "\229\188\128\229\167\139\230\138\145\229\136\182\231\179\187\231\187\159",
            ExecuteFunc = "SetSystemFunctionDeActive"
          },
          {
            Text = "\229\129\156\230\173\162\230\138\145\229\136\182\231\179\187\231\187\159",
            ExecuteFunc = "StopSystemFunctionDeActive"
          }
        }
      },
      {
        Text = "\231\179\187\231\187\159\231\187\132(Group)",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\141\176\231\179\187\231\187\159\232\175\166\231\187\134\228\191\161\230\129\175",
            ExecuteFunc = "PrintSystemDetailInfo"
          },
          {
            Text = "\230\179\168\229\134\140\231\179\187\231\187\159\228\186\139\228\187\182\231\155\145\229\144\172",
            ExecuteFunc = "RegisterSystemObserver"
          },
          {
            Text = "\230\137\147\229\141\176\229\189\147\229\137\141\231\179\187\231\187\159\231\187\132\228\191\161\230\129\175",
            ExecuteFunc = "PrintCurrentSystemFunctionGroup"
          },
          {
            Text = "\230\137\147\229\141\176\229\136\135\230\141\162\231\179\187\231\187\159\231\187\132\228\191\161\230\129\175",
            ExecuteFunc = "PrintSwitchingSystemFunctionGroup"
          },
          {
            Text = "\230\137\147\229\141\176\230\142\146\233\152\159\231\179\187\231\187\159\231\187\132\228\191\161\230\129\175",
            ExecuteFunc = "PrintWaitingSystemFunctionGroup"
          },
          {
            Text = "\229\136\135\230\141\162\231\179\187\231\187\159\231\187\132",
            ExecuteFunc = "SwitchSystemFunctionGroup"
          },
          {
            Text = "\233\128\128\229\135\186\231\179\187\231\187\159\231\187\132",
            ExecuteFunc = "ExitSystemFunctionGroup"
          },
          {
            Text = "\233\128\128\229\135\186\229\189\147\229\137\141\228\186\146\230\150\165\231\187\132",
            ExecuteFunc = "ExitCurrentMutexGroup"
          },
          {
            Text = "\233\128\128\229\135\186\229\189\147\229\137\141\228\190\157\232\181\150\231\187\132",
            ExecuteFunc = "ExitCurrentDependentGroup"
          },
          {
            Text = "\229\155\158\229\136\176HUD",
            ExecuteFunc = "ExitToBackground"
          },
          {
            Text = "\230\184\133\231\169\186\231\179\187\231\187\159\231\187\132",
            ExecuteFunc = "ExitAllSystemFunctionGroup"
          }
        }
      },
      {
        Text = "\232\183\179\232\189\172(SystemJump)",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\141\176\232\183\179\232\189\172\228\191\161\230\129\175",
            ExecuteFunc = "PrintSystemJumpDetails"
          },
          {
            Text = "\230\137\167\232\161\140\232\183\179\232\189\172",
            ExecuteFunc = "ExecuteSystemJump"
          }
        }
      }
    }
  },
  {
    Text = "\229\138\159\232\131\189\231\166\129\231\148\168",
    SubMenuList = {
      {
        Text = "\231\138\182\230\128\129\232\174\190\231\189\174",
        MenuEntryList = {
          {
            Text = "\229\129\135\232\163\133\233\170\145\233\169\172",
            ExecuteFunc = "ManulySystemStateChange",
            DefaultParams = {
              _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.Riding
            },
            SaveConfig = false
          },
          {
            Text = "\229\129\135\232\163\133\230\136\152\230\150\151",
            ExecuteFunc = "ManulySystemStateChange",
            DefaultParams = {
              _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.Fighting
            },
            SaveConfig = false
          },
          {
            Text = "\229\129\135\232\163\133\231\169\182\230\158\129\230\137\139",
            ExecuteFunc = "ManulySystemStateChange",
            DefaultParams = {
              _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.Interaction
            },
            SaveConfig = false
          },
          {
            Text = "\229\129\135\232\163\133\231\137\185\230\174\138\231\167\187\229\138\168",
            ExecuteFunc = "ManulySystemStateChange",
            DefaultParams = {
              _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.SpecialMove
            },
            SaveConfig = false
          },
          {
            Text = "\229\129\135\232\163\133\231\137\185\230\174\138\231\167\187\229\138\168\231\178\190\231\161\174\231\138\182\230\128\129",
            ExecuteFunc = "ManulySystemStateChange",
            DefaultParams = {
              _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.SpecialMoveAccurate
            },
            SaveConfig = false
          },
          {
            Text = "\229\129\135\232\163\133\230\146\173\229\137\167\230\131\133",
            ExecuteFunc = "ManulySystemStateChange",
            DefaultParams = {
              _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.Scenario
            },
            SaveConfig = false
          },
          {
            Text = "\229\129\135\232\163\133\233\170\145\233\169\172\233\163\158\232\161\140",
            ExecuteFunc = "ManulySystemStateChange",
            DefaultParams = {
              _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.RidingFly
            },
            SaveConfig = false
          },
          {
            Text = "\229\129\135\232\163\133\233\170\145\233\169\172\231\167\187\229\138\168",
            ExecuteFunc = "ManulySystemStateChange",
            DefaultParams = {
              _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.RidingRun
            },
            SaveConfig = false
          },
          {
            Text = "\230\129\162\229\164\141\231\138\182\230\128\129\231\155\145\230\142\167",
            ExecuteFunc = "ToggleSystemStateChangeTick",
            DefaultParams = {false},
            SaveConfig = false
          },
          {
            Text = "\229\129\156\230\173\162\231\138\182\230\128\129\231\155\145\230\142\167",
            ExecuteFunc = "ToggleSystemStateChangeTick",
            DefaultParams = {true},
            SaveConfig = false
          },
          {
            Text = "\230\137\147\229\141\176\230\137\128\230\156\137\231\138\182\230\128\129\231\155\145\230\142\167\231\138\182\230\128\129",
            ExecuteFunc = "PrintAllMonitorsState",
            SaveConfig = false
          },
          {
            Text = "\230\168\161\230\139\159\231\166\129\231\148\168\230\157\161\228\187\182",
            ExecuteFunc = "SimulateSystemDisableConditions",
            ParaNum = 2,
            ParaNames = {
              "\231\166\129\231\148\168\230\186\144\229\128\188\229\136\151\232\161\168(\233\128\151\229\143\183\229\136\134\233\154\148)",
              "\231\138\182\230\128\129(1\229\144\175\231\148\168,0\229\129\156\231\148\168)"
            },
            SaveConfig = false
          },
          {
            Text = "\232\174\190\231\189\174MonitorToast\229\188\128\229\133\179",
            ExecuteFunc = "SetMonitorToastEnabled",
            ParaNum = 2,
            ParaNames = {"SourceType", "Enable"},
            SaveConfig = false
          },
          {
            Text = "\230\137\147\229\141\176MonitorToast\229\188\128\229\133\179\231\138\182\230\128\129",
            ExecuteFunc = "PrintMonitorToastState",
            SaveConfig = false
          },
          {
            Text = "\230\140\137Reason\231\166\129\231\148\168GameFunction",
            ExecuteFunc = "GameFunctionDisable",
            ParaNum = 2,
            ParaNames = {
              "GameFunctionalType\229\144\141\231\167\176\230\136\150\230\149\176\229\128\188",
              "Reason"
            },
            DefaultParams = {"NPCMonster", "GMSystem"},
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\230\140\137Reason\229\144\175\231\148\168GameFunction",
            ExecuteFunc = "GameFunctionEnable",
            ParaNum = 2,
            ParaNames = {
              "GameFunctionalType\229\144\141\231\167\176\230\136\150\230\149\176\229\128\188",
              "Reason"
            },
            DefaultParams = {"NPCMonster", "GMSystem"},
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\230\137\147\229\141\176\230\137\128\230\156\137GameFunction\231\138\182\230\128\129",
            ExecuteFunc = "GameFunctionPrintDisableState",
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\230\159\165\232\175\162GameFunction\230\152\175\229\144\166\231\166\129\231\148\168",
            ExecuteFunc = "GameFunctionQueryDisabled",
            ParaNum = 1,
            ParaNames = {
              "GameFunctionalType\229\144\141\231\167\176\230\136\150\230\149\176\229\128\188"
            },
            DefaultParams = {"NPCMonster"},
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\231\166\129\231\148\168D\231\177\187\229\137\167\230\131\133\230\188\148\229\145\152",
            ExecuteFunc = "DirectDisableDScenarioActor"
          },
          {
            Text = "\229\144\175\231\148\168D\231\177\187\229\137\167\230\131\133\230\188\148\229\145\152",
            ExecuteFunc = "DirectEnableDScenarioActor"
          },
          {
            Text = "\231\166\129\231\148\168\232\161\140\228\186\186",
            ExecuteFunc = "DirectDisableNPCFlow"
          },
          {
            Text = "\229\144\175\231\148\168\232\161\140\228\186\186",
            ExecuteFunc = "DirectEnableNPCFlow"
          },
          {
            Text = "\231\166\129\231\148\168\229\138\159\232\131\189NPC",
            ExecuteFunc = "DirectDisableFunctionNPC"
          },
          {
            Text = "\229\144\175\231\148\168\229\138\159\232\131\189NPC",
            ExecuteFunc = "DirectEnableFunctionNPC"
          },
          {
            Text = "\231\166\129\231\148\168\229\183\161\233\128\187\230\128\170",
            ExecuteFunc = "DirectDisableNPCMonster"
          },
          {
            Text = "\229\144\175\231\148\168\229\183\161\233\128\187\230\128\170",
            ExecuteFunc = "DirectEnableNPCMonster"
          },
          {
            Text = "\231\166\129\231\148\168\232\189\168\233\129\147\231\148\181\232\189\166",
            ExecuteFunc = "DirectDisableTram"
          },
          {
            Text = "\229\144\175\231\148\168\232\189\168\233\129\147\231\148\181\232\189\166",
            ExecuteFunc = "DirectEnableTram"
          },
          {
            Text = "\231\166\129\231\148\168\231\188\134\232\189\166",
            ExecuteFunc = "DirectDisableCableCar"
          },
          {
            Text = "\229\144\175\231\148\168\231\188\134\232\189\166",
            ExecuteFunc = "DirectEnableCableCar"
          },
          {
            Text = "\231\166\129\231\148\168\231\169\186\230\176\148\229\162\153\239\188\136\231\137\185\230\149\136\239\188\137",
            ExecuteFunc = "DirectDisableAirWall"
          },
          {
            Text = "\229\144\175\231\148\168\231\169\186\230\176\148\229\162\153\239\188\136\231\137\185\230\149\136\239\188\137",
            ExecuteFunc = "DirectEnableAirWall"
          }
        }
      },
      {
        Text = "\230\136\152\230\150\151\230\140\137\233\146\174\233\154\144\232\151\143",
        MenuEntryList = {
          {
            Text = "\233\154\144\232\151\143\230\138\128\232\131\189\230\140\137\233\146\174",
            ExecuteFunc = "ShowSkillButtonByState",
            ParaNum = 6,
            ParaNames = {
              "isShowAttack",
              "isShowStrafe",
              "isShowUltimate",
              "isShowSprint",
              "isShowBlock",
              "isShowAim"
            }
          }
        }
      }
    }
  },
  {
    Text = "\233\128\154\231\188\137\228\187\164(\230\150\176)",
    SubMenuList = {
      {
        Text = "\229\177\128\229\164\150",
        MenuEntryList = {
          {
            Text = "\230\159\165\232\175\162\229\145\138\231\164\186\230\157\191",
            ExecuteFunc = "DebugHuntQueryBoardList"
          },
          {
            Text = "\230\142\165\229\143\150\233\128\154\231\188\137\228\187\164",
            ParaNames = {"hunt_id"},
            ExecuteFunc = "DebugAcceptHuntTarget"
          },
          {
            Text = "\230\191\128\230\180\187\233\128\154\231\188\137\228\187\164",
            ParaNames = {"hunt_id"},
            ExecuteFunc = "DebugActivateHuntTarget"
          },
          {
            Text = "\232\167\163\233\148\129\233\152\182\230\174\181",
            ParaNames = {"hunt_id"},
            ExecuteFunc = "DebugUnlockHuntTargetStage"
          },
          {
            Text = "\230\137\147\229\141\176\229\189\147\229\137\141\233\128\154\231\188\137\228\187\164\232\175\166\231\187\134\228\191\161\230\129\175\239\188\136\228\184\141\228\188\160\229\143\130\230\149\176\230\137\147\229\141\176\230\137\128\230\156\137\239\188\137",
            ParaNames = {"hunt_id"},
            ExecuteFunc = "DebugPrintHuntTargetInfo"
          },
          {
            Text = "\230\137\147\229\141\176\229\189\147\229\137\141\229\145\138\231\164\186\230\157\191\232\175\166\231\187\134\228\191\161\230\129\175\239\188\136\228\184\141\228\188\160\229\143\130\230\149\176\230\137\147\229\141\176\230\137\128\230\156\137\239\188\137",
            ParaNames = {"boardID"},
            ExecuteFunc = "DebugPrintHuntBoardInfo"
          }
        }
      }
    }
  },
  {
    Text = "\232\130\137\233\184\189\229\137\175\230\156\172",
    SubMenuList = {
      {
        Text = "\229\177\128\229\164\150",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\188\128\233\128\154\231\188\137\228\187\164\228\184\187UI",
            ExecuteFunc = "DebugOpenWantedPosterMainUI"
          },
          {
            Text = "\233\133\141\231\189\174\233\128\154\231\188\137\228\187\164\231\188\150\233\152\159",
            ParaNames = {"EntryID", "TeamIndex"},
            ExecuteFunc = "DebugSetWantedPosterTeam"
          },
          {
            Text = "\232\191\155\229\133\165\233\128\154\231\188\137\228\187\164",
            ParaNames = {"EntryID"},
            ExecuteFunc = "DebugEnterWantedPoster"
          },
          {
            Text = "\230\137\147\229\141\176\229\191\171\231\133\167\228\191\161\230\129\175",
            ExecuteFunc = "DebugPrintWantedPosterSnapshot"
          },
          {
            Text = "\233\128\154\231\188\137\228\187\164\229\177\128\229\164\150\231\187\147\231\174\151",
            ExecuteFunc = "DebugWantedPosterOutsideSettlement"
          },
          {
            Text = "\230\191\128\230\180\187\229\164\169\232\181\139\232\138\130\231\130\185",
            ExecuteFunc = "WantedPosterTalentNodeAct"
          },
          {
            Text = "\233\135\141\231\189\174\229\164\169\232\181\139\230\160\145",
            ExecuteFunc = "WantedPosterTalentReset"
          },
          {
            Text = "\230\137\147\229\141\176\229\164\169\232\181\139\230\160\145\228\191\161\230\129\175",
            ExecuteFunc = "WantedPosterTalentInfo"
          },
          {
            Text = "\230\137\147\229\188\128\229\164\169\232\181\139\230\160\145UI",
            ExecuteFunc = "OpenWantedPosterTalentUI"
          },
          {
            Text = "\232\174\190\231\189\174\232\135\170\229\174\154\228\185\137\230\142\137\232\144\189",
            ExecuteFunc = "WPSetChooseDrop"
          }
        }
      },
      {
        Text = "\229\177\128\229\134\133",
        MenuEntryList = {
          {
            Text = "\233\128\128\229\135\186\233\128\154\231\188\137\228\187\164\229\156\176\229\155\190(\228\184\180\230\151\182)",
            ExecuteFunc = "DebugExitWantedPosterMap"
          },
          {
            Text = "\228\189\147\229\138\155\229\133\145\230\141\162\229\165\150\229\138\177",
            ExecuteFunc = "DebugWPStaminaExchange"
          },
          {
            Text = "\230\137\147\229\141\176\229\177\128\229\134\133\231\187\147\231\174\151\231\149\140\233\157\162",
            ExecuteFunc = "Debug_OpenWantedPosterSettlementUI"
          }
        }
      },
      {
        Text = "\229\174\157\231\159\179",
        MenuEntryList = {
          {
            Text = "\229\184\184\232\167\1323\233\128\1371",
            ParaNames = {"gemID"},
            ExecuteFunc = "DebugWantedPostergGem_Normal"
          },
          {
            Text = "\229\144\136\230\136\1443\233\128\1371",
            ParaNames = {"gemID"},
            ExecuteFunc = "DebugWantedPostergGem_Merge"
          },
          {
            Text = "\232\191\155\229\140\1503\233\128\1371",
            ParaNames = {"gemID"},
            ExecuteFunc = "DebugWantedPostergGem_Evolve"
          },
          {
            Text = "\228\184\128\233\148\174\232\163\133\233\133\141\229\174\157\231\159\179",
            ExecuteFunc = "DebugApplyRecommendGem_WantedPoster"
          },
          {
            Text = "\231\187\153\231\188\150\233\152\159\230\136\144\229\145\152\232\163\133\233\133\141\229\174\157\231\159\179",
            ParaNames = {
              "CharacterIndex",
              "SlotIndex",
              "gemID"
            },
            ExecuteFunc = "DebugApplyGem_WantedPoster"
          },
          {
            Text = "\232\142\183\229\143\150\229\174\157\231\159\179\231\173\137\231\186\167\229\143\130\230\149\176",
            ParaNames = {"gemID", "level"},
            ExecuteFunc = "DebugGetGemLevelParamByLevel"
          },
          {
            Text = "\232\142\183\229\143\150\229\174\157\231\159\179\230\152\175\229\144\166\232\163\133\233\133\141",
            ParaNames = {"gemID"},
            ExecuteFunc = "DebugGetGemInBag"
          },
          {
            Text = "\232\142\183\229\143\150\229\174\157\231\159\179\230\136\152\230\150\151\229\177\158\230\128\167",
            ParaNames = {"gemID"},
            ExecuteFunc = "DebugGetGemFightParam"
          }
        }
      },
      {
        Text = "\229\174\157\231\159\179\233\147\190\232\183\175\239\188\136\229\141\149\229\133\131\230\181\139\232\175\149\239\188\137",
        MenuEntryList = {
          {
            Text = "[\230\142\165\229\143\163] GetGemChainViewData",
            ParaNames = {
              "SourceGemID"
            },
            ExecuteFunc = "UINavigationTest_GemChainViewData"
          },
          {
            Text = "[\230\142\165\229\143\163] GetGemChainBriefData",
            ParaNames = {
              "SourceGemID"
            },
            ExecuteFunc = "UINavigationTest_GemChainBriefData"
          },
          {
            Text = "[\230\142\165\229\143\163] HasGemChainSource",
            ParaNames = {
              "SourceGemID"
            },
            ExecuteFunc = "UINavigationTest_GemChainHasSource"
          },
          {
            Text = "[\230\142\165\229\143\163] GetCompendiumIDByGemID",
            ParaNames = {
              "SourceGemID"
            },
            ExecuteFunc = "UINavigationTest_GemChainCompendiumByGem"
          },
          {
            Text = "[\230\142\165\229\143\163] GetGemIDByCompendiumID",
            ParaNames = {
              "SourceGemID"
            },
            ExecuteFunc = "UINavigationTest_GemChainGemByCompendium"
          },
          {
            Text = "[\230\142\165\229\143\163] IsGemNewForCompendium",
            ParaNames = {
              "SourceGemID"
            },
            ExecuteFunc = "UINavigationTest_GemIsNewCompendium"
          }
        }
      },
      {
        Text = "\229\174\157\231\159\179\233\147\190\232\183\175\239\188\136\230\173\163\229\188\143\231\142\175\229\162\131\239\188\137",
        MenuEntryList = {
          {
            Text = "\232\175\183\230\177\130\233\128\154\231\188\137\228\187\164\229\174\157\231\159\179\232\142\183\229\143\150\233\147\190\232\183\175\239\188\136\229\133\168\233\135\143\239\188\137",
            ExecuteFunc = "DebugRequestWantedGemChainFull"
          },
          {
            Text = "\230\159\165\232\175\162\229\174\140\230\149\180\233\147\190\232\183\175",
            ParaNum = 1,
            ParaNames = {"GemID"},
            ExecuteFunc = "DebugGetWantedGemChainViewData"
          },
          {
            Text = "\230\159\165\232\175\162\233\147\190\232\183\175\230\145\152\232\166\129",
            ParaNum = 1,
            ParaNames = {"GemID"},
            ExecuteFunc = "DebugGetWantedGemChainBriefData"
          },
          {
            Text = "\230\163\128\230\159\165\233\147\190\232\183\175\230\157\165\230\186\144",
            ParaNum = 1,
            ParaNames = {"GemID"},
            ExecuteFunc = "DebugHasWantedGemChainSource"
          }
        }
      },
      {
        Text = "\229\155\190\233\137\180\239\188\136\229\141\149\229\133\131\230\181\139\232\175\149\239\188\137",
        MenuEntryList = {
          {
            Text = "[CS/SC 10930/10931 + Notify 10932] \229\133\168\233\135\143\228\184\142\229\162\158\233\135\143",
            ExecuteFunc = "UINavigationTest_CompendiumFullAndIncrement"
          },
          {
            Text = "[\230\142\165\229\143\163] \229\165\150\229\138\177ViewData\228\184\142\232\191\148\229\155\158\229\137\175\230\156\172",
            ExecuteFunc = "UINavigationTest_CompendiumAwardViewData"
          },
          {
            Text = "[CS/SC 10933/10934] \229\141\149\233\162\134\228\184\142\229\164\177\232\180\165",
            ExecuteFunc = "UINavigationTest_CompendiumClaimSingle"
          },
          {
            Text = "[CS/SC 10935/10936] \229\133\168\233\162\134\228\184\142\233\148\153\233\133\141",
            ExecuteFunc = "UINavigationTest_CompendiumClaimAll"
          },
          {
            Text = "[\231\138\182\230\128\129] \229\155\190\233\137\180\228\184\142\229\165\150\229\138\177\231\139\172\231\171\139\229\191\171\231\133\167",
            ExecuteFunc = "UINavigationTest_CompendiumIndependentSnapshots"
          },
          {
            Text = "[\230\142\165\229\143\163] Wanted\228\186\148\231\177\187Handler",
            ExecuteFunc = "UINavigationTest_CompendiumWantedHandlers"
          },
          {
            Text = "[\229\133\168\233\131\168] \230\137\167\232\161\140\229\155\190\233\137\180\230\149\176\230\141\174\229\177\130\230\181\139\232\175\149",
            ExecuteFunc = "UINavigationTest_CompendiumRunAll"
          },
          {
            Text = "[\231\187\147\230\158\156] \230\137\147\229\141\176\228\184\138\230\172\161\229\155\190\233\137\180\230\181\139\232\175\149\230\138\165\229\145\138",
            ExecuteFunc = "UINavigationTest_CompendiumPrintReport"
          }
        }
      },
      {
        Text = "UI",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\188\128\233\128\154\231\188\137\228\187\164\229\133\168\229\177\143\229\188\185\231\170\151",
            ExecuteFunc = "OpenFullScreenNoticeWantedPosterStart"
          },
          {
            Text = "\230\137\147\229\188\128\233\128\154\231\188\137\228\187\164\229\165\150\229\138\177\229\188\185\231\170\151",
            ExecuteFunc = "OpenWantedPosterRewardTip"
          },
          {
            Text = "\230\137\147\229\188\128\233\128\154\231\188\137\228\187\164\228\184\137\233\128\137\228\184\128\231\149\140\233\157\162",
            ExecuteFunc = "OpenWantedPosterRandomReward"
          },
          {
            Text = "\230\137\147\229\188\128\233\128\154\231\188\137\228\187\164\232\175\180\230\152\142\229\188\185\231\170\151",
            ExecuteFunc = "OpenWantedPosterDetailDesc"
          },
          {
            Text = "\230\137\147\229\188\128\233\128\154\231\188\137\228\187\164\229\133\145\229\165\150\229\188\185\231\170\151",
            ExecuteFunc = "Debug_RequestOpenWantedPosterRedeemRewardUI"
          },
          {
            Text = "\229\133\179\233\151\173\233\128\154\231\188\137\228\187\164\229\133\145\229\165\150\229\188\185\231\170\151",
            ExecuteFunc = "Debug_RequestCloseWantedPosterRedeemRewardUI"
          },
          {
            Text = "\230\159\165\231\156\139\233\128\154\231\188\137\228\187\164\230\158\132\231\173\145\233\161\181\233\157\162",
            ExecuteFunc = "Debug_RequestOpenViewBuildUI"
          },
          {
            Text = "\229\133\179\233\151\173\233\128\154\231\188\137\228\187\164\230\158\132\231\173\145\233\161\181\233\157\162",
            ExecuteFunc = "Debug_RequestCloseViewBuildUI"
          },
          {
            Text = "\230\137\147\229\188\128\233\128\154\231\188\137\228\187\164\230\136\152\228\187\164\231\149\140\233\157\162",
            ExecuteFunc = "Debug_RequestOpenWPBPUI"
          },
          {
            Text = "\230\137\147\229\188\128\233\128\154\231\188\137\228\187\164\230\138\137\230\139\169\229\138\168\230\149\136",
            ExecuteFunc = "Debug_OpenTaskBranchUI"
          }
        }
      },
      {
        Text = "\233\128\154\231\188\137\228\187\164\230\150\176\229\133\165\229\143\163\231\149\140\233\157\162",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\188\128\233\128\154\231\188\137\228\187\164\232\191\155\229\133\165\231\149\140\233\157\162",
            ExecuteFunc = "Debug_OpenWantedPosterEntranceUI",
            ParaNum = 2,
            ParaNames = {
              "WantedMode",
              "WantedGroup"
            }
          }
        }
      },
      {
        Text = "\229\184\140\229\176\148\228\188\175\231\137\185\230\151\133\233\166\134",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\188\128https://rzvo5fieru.feishu.cn/wiki/Mlkfwo8E4iDouikKlk7cYG2qnEg?from=from_copylink\232\131\140\229\140\133\231\149\140\233\157\162",
            ExecuteFunc = "Debug_OpenHilbertActivatorBagUI",
            ParaNum = 1,
            ParaNames = {"BagType"}
          },
          {
            Text = "\230\137\147\229\188\128\229\174\157\231\159\179\228\184\137\233\128\137\228\184\128",
            ExecuteFunc = "OpenGemChoice_GemRandom",
            AutoClose = true
          },
          {
            Text = "\230\137\147\229\188\128\229\174\157\229\188\186\229\140\150\228\184\137\233\128\137\228\184\128",
            ExecuteFunc = "OpenGemChoice_GemReinforcement",
            AutoClose = true
          },
          {
            Text = "\230\137\147\229\188\128\229\174\157\231\159\179\229\144\136\230\136\144\228\184\137\233\128\137\228\184\128",
            ExecuteFunc = "OpenGemChoice_GemSynthesis",
            AutoClose = true
          },
          {
            Text = "\229\188\186\229\136\182\233\128\137\230\139\169\233\152\159\229\136\151\230\137\167\232\161\140\228\184\139\228\184\128\230\173\165",
            ExecuteFunc = "OpenGemChoice_EnforceTheNextStep",
            AutoClose = true
          },
          {
            Text = "\229\144\175\231\148\168\230\150\176\231\137\136\228\188\160\233\128\129\233\151\168",
            ExecuteFunc = "ToggleWantedPosterRoguePortal",
            IsCheckBox = true,
            SaveConfig = false,
            AutoClose = false,
            InitValue = false
          }
        }
      }
    }
  },
  {
    Text = "\229\143\153\228\186\139\229\137\175\230\156\172",
    SubMenuList = {
      {
        Text = "\233\128\154\231\148\168",
        MenuEntryList = {
          {
            Text = "\229\144\175\231\148\168\230\156\186\229\133\179",
            ExecuteFunc = "StoryResumePuzzle"
          },
          {
            Text = "\231\166\129\231\148\168\230\156\186\229\133\179",
            ExecuteFunc = "StoryPausePuzzle"
          }
        }
      },
      {
        Text = "\230\189\156\232\161\140\229\136\186\230\157\128",
        MenuEntryList = {
          {
            Text = "\231\148\159\230\136\144\229\143\175\229\136\186\230\157\128\229\183\161\233\128\187\230\128\170",
            ExecuteFunc = "Debug_Story_GenerateMonster"
          },
          {
            Text = "\230\159\165\232\175\162\230\156\128\232\191\145\229\143\175\229\136\186\230\157\128\232\174\173\231\187\131\230\128\170",
            ExecuteFunc = "Debug_Story_GetClosestAsssassinatableNPCID"
          }
        }
      },
      {
        Text = "\232\183\159\232\184\170\231\142\169\230\179\149",
        MenuEntryList = {
          {
            Text = "\229\188\128\229\167\139\232\183\159\232\184\170",
            ExecuteFunc = "Debug_Story_StartTrack"
          },
          {
            Text = "\232\183\159\232\184\170\231\142\169\230\179\149Debug",
            ExecuteFunc = "ToggleDebug_StoryTrack",
            IsCheckBox = true,
            SaveConfig = false,
            InitValue = false,
            AutoClose = false
          }
        }
      }
    }
  },
  {
    Text = "\229\143\175\232\167\129\230\128\167\231\179\187\231\187\159",
    SubMenuList = {
      {
        Text = "PVS",
        MenuEntryList = {
          {
            Text = "\230\152\190\231\164\186PVS\230\149\176\230\141\174",
            ExecuteFunc = "VisibilitySetDrawPVSData"
          },
          {
            Text = "\233\154\144\232\151\143PVS\230\149\176\230\141\174",
            ExecuteFunc = "VisibilitySetUnDrawPVSData"
          }
        }
      },
      {
        Text = "\228\189\147\231\180\160",
        MenuEntryList = {
          {
            Text = "\230\152\190\231\164\186\229\145\168\229\155\180\228\189\147\231\180\160",
            ExecuteFunc = "VisibilityShowVoxel"
          },
          {
            Text = "\232\174\190\231\189\174\228\186\140\229\136\134/DDA",
            ExecuteFunc = "VisibilitySetCheckType"
          },
          {
            Text = "\232\174\190\231\189\174\230\163\128\230\181\139\230\173\165\233\149\191",
            ExecuteFunc = "VisibilitySetCheckStep"
          }
        }
      },
      {
        Text = "\231\179\187\231\187\159\229\188\128\229\133\179",
        MenuEntryList = {
          {
            Text = "\229\188\128\229\144\175\233\157\153\230\128\129PVS\230\163\128\230\181\139",
            ExecuteFunc = "VisibilityOpenStaticPVS"
          },
          {
            Text = "\229\133\179\233\151\173\233\157\153\230\128\129PVS\230\163\128\230\181\139",
            ExecuteFunc = "VisibilityCloseStaticPVS"
          },
          {
            Text = "\229\188\128\229\144\175\229\138\168\230\128\129\228\189\147\231\180\160\230\163\128\230\181\139",
            ExecuteFunc = "VisibilityOpenDynamicVoxel"
          },
          {
            Text = "\229\133\179\233\151\173\229\138\168\230\128\129\228\189\147\231\180\160\230\163\128\230\181\139",
            ExecuteFunc = "VisibilityCloseDynamicVoxel"
          }
        }
      }
    }
  },
  {
    Text = "\229\164\154\232\175\173\232\168\128",
    SubMenuList = {
      {
        Text = "\229\164\154\232\175\173\232\168\128",
        MenuEntryList = {
          {
            Text = "\229\188\128\229\144\175\229\164\154\232\175\173\232\168\128\230\181\139\232\175\149",
            ExecuteFunc = "OpenMultiLanguageTest"
          },
          {
            Text = "\229\133\179\233\151\173\229\164\154\232\175\173\232\168\128\230\181\139\232\175\149",
            ExecuteFunc = "CloseMultiLanguageTest"
          },
          {
            Text = "\229\136\135\230\141\162\231\129\171\230\152\159\230\150\135",
            ExecuteFunc = "ChangeUnReadFont"
          },
          {
            Text = "\229\133\179\233\151\173\231\129\171\230\152\159\230\150\135",
            ExecuteFunc = "DisableMartianTextMode"
          }
        }
      },
      {
        Text = "\232\175\173\233\159\179\229\140\133",
        MenuEntryList = {
          {
            Text = "\228\184\139\232\189\189\232\175\173\233\159\179\229\140\133",
            ExecuteFunc = "DownLoadAudioPak_Debug"
          },
          {
            Text = "\229\136\135\230\141\162\232\175\173\233\159\179\229\140\133",
            ExecuteFunc = "SwitchAudioPak_Debug"
          },
          {
            Text = "\230\137\147\229\141\176\232\175\173\233\159\179\229\140\133\232\181\132\230\186\144\229\136\151\232\161\168",
            ExecuteFunc = "DumpAudioPakList_Debug"
          },
          {
            Text = "\230\137\147\229\141\176\232\175\173\233\159\179\229\140\133\231\142\175\229\162\131\232\175\138\230\150\173",
            ExecuteFunc = "DumpAudioPakEnv_Debug"
          },
          {
            Text = "\229\141\184\232\189\189\232\175\173\233\159\179\229\140\133",
            ExecuteFunc = "UninstallAudioPak_Debug",
            ParaNum = 1,
            ParaNames = {
              "VoiceType(1\228\184\1732\232\139\1773\230\151\1654\233\159\169)"
            },
            DefaultParams = {""}
          }
        }
      }
    }
  },
  {
    Text = "\231\187\159\232\174\161",
    SubMenuList = {
      {
        Text = "PerfSight",
        MenuEntryList = {
          {
            Text = "PerfSight\229\188\128\229\133\179",
            ExecuteFunc = "EnablePerfSight",
            IsCheckBox = true,
            SaveConfig = true,
            InitValue = true
          }
        }
      }
    }
  },
  {
    Text = "\232\181\155\233\169\172\231\179\187\231\187\159",
    SubMenuList = {
      {
        Text = "\232\181\155\233\169\172\230\181\129\231\168\139",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\188\128Lua\230\151\165\229\191\151",
            ExecuteFunc = "HorseRace_OpenLog",
            ParaNum = 0,
            ParaNames = {},
            AutoClose = true
          },
          {
            Text = "\230\137\147\229\188\128\232\183\168\230\160\143Debug",
            ExecuteFunc = "HorseRace_OpenHurdlesDebug",
            ParaNum = 0,
            ParaNames = {},
            AutoClose = true
          },
          {
            Text = "\230\137\147\229\188\128\232\143\156\229\141\149",
            ExecuteFunc = "HorseRace_OpenMenu",
            ParaNum = 0,
            ParaNames = {},
            AutoClose = true
          },
          {
            Text = "\232\132\177\231\166\187\229\141\161\230\173\187",
            ExecuteFunc = "HorseRace_RelieveStagnate",
            ParaNum = 0,
            ParaNames = {},
            AutoClose = true
          },
          {
            Text = "\231\166\187\229\188\128\230\184\184\230\136\143",
            ExecuteFunc = "HorseRace_ExitGame",
            ParaNum = 0,
            ParaNames = {},
            AutoClose = true
          },
          {
            Text = "\231\187\167\231\187\173\230\184\184\230\136\143",
            ExecuteFunc = "HorseRace_ContinueRace",
            ParaNum = 0,
            ParaNames = {},
            AutoClose = true
          },
          {
            Text = "\233\135\141\230\150\176\229\188\128\229\167\139",
            ExecuteFunc = "HorseRace_RestartRace",
            ParaNum = 0,
            ParaNames = {},
            AutoClose = true
          }
        }
      },
      {
        Text = "\232\181\155\233\169\172\230\149\176\230\141\174\231\155\184\229\133\179",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\141\176\232\181\155\233\129\147\232\175\166\230\131\133",
            ExecuteFunc = "PrintHorseRaceTrackInfo",
            ParaNum = 1,
            ParaNames = {"\232\181\155\233\129\147ID"},
            DefaultParams = {1},
            SaveConfig = false
          },
          {
            Text = "\232\181\155\233\129\147\230\152\175\229\144\166\232\167\163\233\148\129",
            ExecuteFunc = "IsHorseRaceTrackUnlock",
            ParaNum = 2,
            ParaNames = {"\232\181\155\233\129\147ID"},
            DefaultParams = {1},
            SaveConfig = false
          },
          {
            Text = "\232\167\163\233\148\129\232\181\155\233\129\147",
            ExecuteFunc = "UnlockHorseRaceTrack",
            ParaNum = 2,
            ParaNames = {"\232\181\155\233\129\147ID"},
            DefaultParams = {1},
            SaveConfig = false
          },
          {
            Text = "\229\138\160\229\133\165\232\181\155\233\129\147",
            ExecuteFunc = "JoinHorseRaceTrack",
            ParaNum = 2,
            ParaNames = {"\232\181\155\233\129\147ID", "\232\167\146\232\137\178ID"},
            DefaultParams = {1, 1},
            SaveConfig = false
          }
        }
      },
      {
        Text = "\232\181\155\233\169\172\229\177\128\229\134\133UI",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\188\128\232\181\155\233\169\172\229\188\128\229\177\128\232\191\135\229\156\186UI",
            ExecuteFunc = "OpenHorseRaceBeginningUI",
            AutoClose = true
          },
          {
            Text = "\229\133\179\233\151\173\232\181\155\233\169\172\229\188\128\229\177\128\232\191\135\229\156\186UI",
            ExecuteFunc = "CloseHorseRaceBeginningUI",
            AutoClose = true
          },
          {
            Text = "\230\137\147\229\188\128\232\181\155\233\169\172\231\187\147\230\157\159\232\191\135\229\156\186UI",
            ExecuteFunc = "OpenHorseRaceEndUI",
            AutoClose = true
          },
          {
            Text = "\229\133\179\233\151\173\232\181\155\233\169\172\231\187\147\230\157\159\232\191\135\229\156\186UI",
            ExecuteFunc = "CloseHorseRaceEndUI",
            AutoClose = true
          },
          {
            Text = "\230\137\147\229\188\128\232\181\155\233\169\172\229\128\146\232\174\161\230\151\182\231\154\132UI",
            ExecuteFunc = "OpenHorseRaceCountDown",
            AutoClose = true
          },
          {
            Text = "\230\137\147\229\188\128\232\181\155\233\169\172\231\187\147\231\174\151\231\154\132UI",
            ExecuteFunc = "OpenHorseRaceSettlementUI",
            AutoClose = true
          }
        }
      },
      {
        Text = "\232\181\155\233\169\172\229\177\128\229\164\150",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\188\128\232\143\156\229\141\149",
            ExecuteFunc = "HorseRace_OpenTraceUI",
            ParaNum = 0,
            ParaNames = {},
            AutoClose = true
          }
        }
      }
    }
  },
  {
    Text = "HUD\229\140\186\229\159\159\229\143\141\233\166\136\230\143\144\231\164\186",
    SubMenuList = {
      {
        Text = "A\231\186\167\229\140\186\229\159\159\229\143\141\233\166\136",
        MenuEntryList = {
          {
            Text = "\230\150\176\229\162\158\233\128\154\231\188\137\228\187\164\232\138\130\231\130\185\229\174\140\230\136\144\230\143\144\231\164\186",
            ExecuteFunc = "ShowMiddleHuntProgress",
            ParaNum = 2,
            ParaNames = {
              "\233\128\154\231\188\137\228\187\164id",
              "\232\138\130\231\130\185id"
            },
            DefaultParams = {"", ""},
            SaveConfig = false
          }
        }
      },
      {
        Text = "B\231\186\167\229\140\186\229\159\159\229\143\141\233\166\136",
        MenuEntryList = {
          {
            Text = "\230\150\176\229\162\158\229\140\186\229\159\159\231\166\187\229\188\128POI\230\143\144\231\164\186",
            ExecuteFunc = "PushNewPOITips",
            ParaNum = 2,
            ParaNames = {
              "\230\143\144\231\164\186ID",
              "\230\143\144\231\164\186\230\149\176\233\135\143"
            },
            DefaultParams = {"", 1},
            SaveConfig = false
          },
          {
            Text = "\230\150\176\229\162\158\231\169\186\230\176\148\229\162\153\230\143\144\231\164\186",
            ExecuteFunc = "PushNewAirWallTips",
            ParaNum = 2,
            ParaNames = {
              "\230\143\144\231\164\186ID",
              "\230\143\144\231\164\186\230\149\176\233\135\143"
            },
            DefaultParams = {"", 1},
            SaveConfig = false
          },
          {
            Text = "\230\150\176\229\162\158\230\136\144\229\176\177\230\143\144\231\164\186",
            ExecuteFunc = "PushNewAchievementTips",
            ParaNum = 2,
            ParaNames = {"\230\136\144\229\176\177ID", "\230\149\176\233\135\143"},
            DefaultParams = {"", 1},
            SaveConfig = false
          },
          {
            Text = "\230\181\139\232\175\149\233\154\143\230\156\186\228\188\152\229\133\136\231\186\167\232\191\155\229\133\165\230\137\147\230\150\173",
            ExecuteFunc = "GMPushEveryTips",
            ParaNum = 1,
            ParaNames = {
              "\230\143\144\231\164\186\230\149\176\233\135\143"
            },
            DefaultParams = {"", 1},
            SaveConfig = false
          },
          {
            Text = "\230\150\176\229\162\158\233\128\154\231\188\137\228\187\164\230\142\165\229\143\150\230\143\144\231\164\186",
            ExecuteFunc = "GMPushNewRegionalAcceptedTip",
            ParaNum = 2,
            ParaNames = {
              "\233\128\154\231\188\137\228\187\164ID",
              "\230\152\175\229\144\166\230\152\190\231\164\186\230\143\144\231\164\186\233\148\174"
            },
            DefaultParams = {"", 1},
            SaveConfig = false
          },
          {
            Text = "ShortCut\229\188\149\229\175\188\229\188\185\229\135\186\230\181\139\232\175\149",
            ExecuteFunc = "GMPushNewShortcutTip",
            ParaNum = 2,
            ParaNames = {
              "PopupGuideID"
            },
            DefaultParams = {"", 1},
            SaveConfig = false
          },
          {
            Text = "\230\150\176\229\162\158\229\138\159\232\131\189\229\188\128\229\144\175\230\143\144\231\164\186",
            ExecuteFunc = "GMPushNewUnlockFeatureTip",
            ParaNum = 2,
            ParaNames = {
              "\229\138\159\232\131\189ID",
              "\229\188\185\231\170\151\231\177\187\229\158\139"
            },
            DefaultParams = {"", 1},
            SaveConfig = false
          }
        }
      },
      {
        Text = "C\231\186\167\229\140\186\229\159\159\229\143\141\233\166\136",
        MenuEntryList = {
          {
            Text = "\232\142\183\229\143\150\230\148\182\233\155\134\229\147\129\230\143\144\231\164\186",
            ExecuteFunc = "GMPushNewSideCollectionTip",
            ParaNum = 3,
            ParaNames = {
              "\231\137\169\229\147\129ID",
              "\230\149\176\233\135\143",
              "\230\152\175\229\144\166\231\172\172\228\184\128\230\172\161\232\142\183\229\190\151"
            },
            DefaultParams = {
              "14030001",
              1,
              1
            },
            SaveConfig = false
          },
          {
            Text = "\232\142\183\229\143\150\232\189\189\229\133\183\230\143\144\231\164\186",
            ExecuteFunc = "GMPushNewVehicleTip",
            ParaNum = 2,
            ParaNames = {
              "\231\137\169\229\147\129ID",
              "\230\152\175\229\144\166\231\172\172\228\184\128\230\172\161\232\142\183\229\190\151"
            },
            DefaultParams = {
              "14030001",
              1,
              1
            },
            SaveConfig = false
          },
          {
            Text = "\233\128\154\231\188\137\228\187\164\232\191\155\229\186\166\230\143\144\231\164\186",
            ExecuteFunc = "GMPushNewSideHuntProgressTip",
            ParaNum = 2,
            ParaNames = {
              "\229\189\147\229\137\141\233\128\154\231\188\137\228\187\164",
              "\229\189\147\229\137\141\229\174\140\230\136\144\232\138\130\231\130\185"
            },
            DefaultParams = {},
            SaveConfig = false
          },
          {
            Text = "\230\150\176\231\186\191\231\180\162\232\142\183\229\143\150",
            ExecuteFunc = "GMPushNewSideClueTip",
            ParaNum = 1,
            ParaNames = {"\231\186\191\231\180\162ID"},
            DefaultParams = {},
            SaveConfig = false
          }
        }
      }
    }
  },
  {
    Text = "\230\148\182\233\155\134\229\147\129\231\179\187\231\187\159",
    SubMenuList = {
      {
        Text = "\230\148\182\233\155\134\229\147\129\231\179\187\231\187\159",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\188\128\230\148\182\233\155\134\229\147\129\232\175\166\230\131\133\231\149\140\233\157\162(ItemID)",
            ExecuteFunc = "GMOpenCollectionViewWidgetByItemID",
            ParaNum = 1,
            ParaNames = {
              "\230\148\182\233\155\134\229\147\129\231\137\169\229\147\129id"
            },
            DefaultParams = {21701001},
            SaveConfig = false
          },
          {
            Text = "\230\137\147\229\188\128\230\148\182\233\155\134\229\147\129\232\175\166\230\131\133\231\149\140\233\157\162(BookUIID)",
            ExecuteFunc = "GMOpenCollectionViewWidgetByBookUIID",
            ParaNum = 1,
            ParaNames = {
              "\230\148\182\233\155\134\229\147\129BookUIID"
            },
            DefaultParams = {10001},
            SaveConfig = false
          },
          {
            Text = "\230\137\147\229\188\128\230\148\182\233\155\134\229\147\129\232\175\166\230\131\133\231\149\140\233\157\162(\231\142\169\230\179\149\229\144\175\229\138\168\229\153\168)",
            ExecuteFunc = "GMOpenCollectionViewWidgetByGameplaySystem",
            ParaNum = 1,
            ParaNames = {
              "\230\148\182\233\155\134\229\147\129BookUIID"
            },
            DefaultParams = {10001},
            SaveConfig = false
          },
          {
            Text = "\230\137\147\229\188\128\229\189\147\229\137\141\229\140\186\229\159\159\231\154\132\230\148\182\233\155\134\229\147\129\230\143\144\228\186\164",
            ExecuteFunc = "GMOpenCollectionSubmitWidgetByServer",
            ParaNum = 0,
            ParaNames = {},
            DefaultParams = {},
            SaveConfig = false
          },
          {
            Text = "\229\136\183\230\150\176\229\189\147\229\137\141\229\140\186\229\159\159\231\154\132\230\148\182\233\155\134\229\147\129\230\143\144\228\186\164",
            ExecuteFunc = "GMUpdateSubmitDataWidget",
            ParaNum = 1,
            ParaNames = {
              "\230\143\144\228\186\164\230\182\136\232\128\151\231\154\132\230\160\184\229\191\131\230\149\176\233\135\143"
            },
            DefaultParams = {1},
            SaveConfig = false
          }
        }
      }
    }
  },
  {
    Text = "\231\155\174\230\160\135\229\159\185\229\133\187",
    SubMenuList = {
      {
        Text = "\231\155\174\230\160\135\229\159\185\229\133\187\228\184\187\231\149\140\233\157\162",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\188\128\231\155\174\230\160\135\229\159\185\229\133\187\231\149\140\233\157\162",
            ExecuteFunc = "GMOpenRoleTrainWidget",
            ParaNum = 1,
            ParaNames = {
              "\229\159\185\229\133\187\232\167\146\232\137\178ID(\233\187\152\232\174\164\229\165\179\228\184\187), \229\159\185\229\133\187\231\177\187\229\158\139\233\161\181\231\173\190(\233\187\152\232\174\164\229\136\134\233\161\1811)"
            },
            DefaultParams = {1001, 1},
            SaveConfig = false,
            AutoClose = true
          }
        }
      }
    }
  },
  {
    Text = "\232\167\146\232\137\178\231\154\174\232\130\164\231\179\187\231\187\159",
    SubMenuList = {
      {
        Text = "\232\142\183\229\143\150\233\128\148\229\190\132\229\188\185\231\170\151",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\188\128\232\142\183\229\143\150\233\128\148\229\190\132\230\157\161\228\187\182\229\188\185\231\170\151",
            ExecuteFunc = "GMOpenAccessPath",
            ParaNum = 1,
            ParaNames = {"\231\137\169\229\147\129ID"},
            DefaultParams = {12350006},
            SaveConfig = false,
            AutoClose = true
          }
        }
      },
      {
        Text = "\232\167\146\232\137\178\231\154\174\232\130\164\231\149\140\233\157\162",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\188\128\232\167\146\232\137\178\231\154\174\232\130\164\231\149\140\233\157\162",
            ExecuteFunc = "GMOpenCharacterSkin",
            ParaNum = 1,
            ParaNames = {"\232\167\146\232\137\178ID"},
            DefaultParams = {1001},
            SaveConfig = false,
            AutoClose = true
          }
        }
      }
    }
  },
  {
    Text = "\229\140\186\229\159\159\230\130\172\232\181\143\239\188\136\230\150\176\233\128\154\231\188\137\228\187\164\239\188\137",
    SubMenuList = {
      {
        Text = "\229\133\172\229\145\138\230\157\191&\232\175\166\230\131\133",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\188\128\233\128\154\231\188\137\228\187\164\232\175\166\230\131\133\231\149\140\233\157\162",
            ExecuteFunc = "GMOpenHuntDetailUI",
            ParaNum = 1,
            ParaNames = {
              "\233\128\154\231\188\137\228\187\164ID"
            },
            DefaultParams = {},
            SaveConfig = false,
            AutoClose = true
          },
          {
            Text = "\230\137\147\229\188\128\233\128\154\231\188\137\228\187\164\232\131\140\229\140\133\231\149\140\233\157\162",
            ExecuteFunc = "GMOpenHuntDetailBagUI",
            ParaNum = 0,
            ParaNames = {""},
            DefaultParams = {},
            SaveConfig = false,
            AutoClose = true
          },
          {
            Text = "\230\137\147\229\188\128\229\133\172\229\145\138\230\157\191\231\149\140\233\157\162",
            ExecuteFunc = "GMOpenHuntBillboardUI",
            ParaNum = 1,
            ParaNames = {
              "\229\133\172\229\145\138\230\157\191id"
            },
            DefaultParams = {},
            SaveConfig = false,
            AutoClose = true
          },
          {
            Text = "\230\137\147\229\188\128\228\190\166\230\142\162\230\137\139\229\134\140\229\143\179\228\190\167\230\160\143\239\188\136\229\191\133\233\161\187\229\133\136\232\191\155\229\133\165\228\190\166\230\142\162\230\137\139\229\134\140\239\188\137",
            ExecuteFunc = "GMOpenHuntRightDetail",
            ParaNum = 1,
            ParaNames = {"\232\138\130\231\130\185id"},
            DefaultParams = {},
            SaveConfig = false,
            AutoClose = true
          },
          {
            Text = "\230\146\173\230\148\190\230\167\189\228\189\141\229\136\183\230\150\176\229\138\168\230\149\136",
            ExecuteFunc = "GMPlayRefreshAnimation",
            ParaNum = 1,
            ParaNames = {
              "\230\167\189\228\189\141index"
            },
            DefaultParams = {},
            SaveConfig = false,
            AutoClose = true
          }
        }
      }
    }
  },
  {
    Text = "UI\231\149\140\233\157\162\228\184\180\230\151\182\230\181\139\232\175\149",
    SubMenuList = {
      {
        Text = "UI\231\149\140\233\157\162\228\184\180\230\151\182\230\181\139\232\175\149",
        MenuEntryList = {
          {
            Text = "\232\161\151\230\153\175\232\191\152\229\142\159",
            ExecuteFunc = "SystemJumpToStreetRestoration",
            AutoClose = true
          },
          {
            Text = "\232\174\190\231\189\174\229\138\169\230\137\139",
            ExecuteFunc = "SetUpAffinityUI",
            AutoClose = true
          }
        }
      }
    }
  },
  {
    Text = "\230\139\141\231\133\167\231\179\187\231\187\159",
    SubMenuList = {
      {
        Text = "\230\139\141\231\133\167\231\179\187\231\187\159",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\188\128\230\139\141\231\133\167\231\149\140\233\157\162UI",
            ExecuteFunc = "GM_UIAction_PhotoViewWidget",
            AutoClose = true,
            ParaNum = 2,
            ParaNames = {
              "1\230\153\174\233\128\1542\228\187\187\229\138\161",
              "\230\163\128\230\181\139\231\187\132ID"
            },
            DefaultParams = {1},
            SaveConfig = false
          },
          {
            Text = "\230\137\147\229\188\128Debug\230\163\128\230\181\139\231\130\185",
            ExecuteFunc = "ShowPhotoDetectionPoints",
            AutoClose = true,
            ParaNum = 1,
            ParaNames = {
              "\230\140\129\231\187\173\230\151\182\233\151\180"
            }
          },
          {
            Text = "\230\139\141\231\133\167-\230\155\180\230\141\162\230\151\182\233\151\180\229\164\169\230\176\148",
            ExecuteFunc = "GM_Photo_UpdateWeatherAndTime",
            AutoClose = true,
            ParaNum = 2,
            ParaNames = {"\229\164\169\230\176\148", "\230\151\182\233\151\180"}
          },
          {
            Text = "\230\139\141\231\133\167-\230\137\147\229\141\176\229\143\175\231\148\168\232\174\190\231\189\174\233\161\185",
            ExecuteFunc = "GM_Photo_GetCameraSettingList",
            AutoClose = true,
            ParaNum = 0
          },
          {
            Text = "\230\139\141\231\133\167-\232\174\190\231\189\174\232\174\190\231\189\174\233\161\185\229\128\188",
            ExecuteFunc = "GM_Photo_SetSettingValue",
            AutoClose = true,
            ParaNum = 2,
            ParaNames = {
              "\232\174\190\231\189\174\233\161\185ID",
              "\229\128\188"
            }
          },
          {
            Text = "\230\139\141\231\133\167-\230\137\147\229\141\176\232\174\190\231\189\174\233\161\185\229\128\188",
            ExecuteFunc = "GM_Photo_GetSettingValue",
            AutoClose = true,
            ParaNum = 1,
            ParaNames = {
              "\232\174\190\231\189\174\233\161\185ID"
            }
          },
          {
            Text = "\230\139\141\231\133\167-\233\135\141\231\189\174\229\141\149\228\184\170\232\174\190\231\189\174\233\161\185",
            ExecuteFunc = "GM_Photo_ResetSettingValue",
            AutoClose = true,
            ParaNum = 1,
            ParaNames = {
              "\232\174\190\231\189\174\233\161\185ID"
            }
          },
          {
            Text = "\230\139\141\231\133\167-\233\135\141\231\189\174\229\133\168\233\131\168\232\174\190\231\189\174",
            ExecuteFunc = "GM_Photo_ResetAllSetting",
            AutoClose = true,
            ParaNum = 0
          },
          {
            Text = "\230\139\141\231\133\167-\230\137\147\229\141\176\229\143\175\233\128\137\232\167\146\232\137\178\229\136\151\232\161\168",
            ExecuteFunc = "GM_Photo_GetCharacterList",
            AutoClose = true,
            ParaNum = 0
          },
          {
            Text = "\230\139\141\231\133\167-\230\137\147\229\141\176\232\167\146\232\137\178\229\138\168\228\189\156\229\136\151\232\161\168",
            ExecuteFunc = "GM_Photo_GetCharacterAnimationList",
            AutoClose = true,
            ParaNum = 1,
            ParaNames = {"\232\167\146\232\137\178ID"}
          },
          {
            Text = "\230\139\141\231\133\167-\230\137\147\229\141\176\232\167\146\232\137\178\232\161\168\230\131\133\229\136\151\232\161\168",
            ExecuteFunc = "GM_Photo_GetCharacterEmojiList",
            AutoClose = true,
            ParaNum = 1,
            ParaNames = {"\232\167\146\232\137\178ID"}
          },
          {
            Text = "\230\139\141\231\133\167-\230\183\187\229\138\160\229\144\136\229\189\177\232\167\146\232\137\178",
            ExecuteFunc = "GM_Photo_AddGroupCharacter",
            AutoClose = true,
            ParaNum = 1,
            ParaNames = {"\232\167\146\232\137\178ID"}
          },
          {
            Text = "\230\139\141\231\133\167-\231\167\187\233\153\164\229\144\136\229\189\177\232\167\146\232\137\178",
            ExecuteFunc = "GM_Photo_RemoveGroupCharacter",
            AutoClose = true,
            ParaNum = 1,
            ParaNames = {"\232\167\146\232\137\178ID"}
          },
          {
            Text = "\230\139\141\231\133\167-\230\151\139\232\189\172\229\144\136\229\189\177\232\167\146\232\137\178",
            ExecuteFunc = "GM_Photo_RotateCharacter",
            AutoClose = true,
            ParaNum = 2,
            ParaNames = {"\232\167\146\232\137\178ID", "\230\151\139\232\189\172\229\128\188"}
          },
          {
            Text = "\230\139\141\231\133\167-\230\146\173\230\148\190\232\167\146\232\137\178\229\138\168\228\189\156",
            ExecuteFunc = "GM_Photo_PlayCharacterAnimation",
            AutoClose = true,
            ParaNum = 2,
            ParaNames = {"\232\167\146\232\137\178ID", "\229\138\168\228\189\156ID"}
          },
          {
            Text = "\230\139\141\231\133\167-\230\154\130\229\129\156\232\167\146\232\137\178\229\138\168\228\189\156",
            ExecuteFunc = "GM_Photo_PauseCharacterAnimation",
            AutoClose = true,
            ParaNum = 1,
            ParaNames = {"\232\167\146\232\137\178ID"}
          },
          {
            Text = "\230\139\141\231\133\167-\229\129\156\230\173\162\232\167\146\232\137\178\229\138\168\228\189\156",
            ExecuteFunc = "GM_Photo_StopCharacterAnimation",
            AutoClose = true,
            ParaNum = 1,
            ParaNames = {"\232\167\146\232\137\178ID"}
          },
          {
            Text = "\230\139\141\231\133\167-\230\146\173\230\148\190\232\167\146\232\137\178\232\161\168\230\131\133",
            ExecuteFunc = "GM_Photo_PlayCharacterEmoji",
            AutoClose = true,
            ParaNum = 2,
            ParaNames = {"\232\167\146\232\137\178ID", "\232\161\168\230\131\133ID"}
          },
          {
            Text = "\230\139\141\231\133\167-\229\129\156\230\173\162\232\167\146\232\137\178\232\161\168\230\131\133",
            ExecuteFunc = "GM_Photo_StopCharacterEmoji",
            AutoClose = true,
            ParaNum = 1,
            ParaNames = {"\232\167\146\232\137\178ID"}
          }
        }
      },
      {
        Text = "\230\139\141\231\133\167\232\167\146\232\137\178\232\176\131\232\175\149",
        MenuEntryList = {
          {
            Text = "\229\136\155\229\187\186\230\139\141\231\133\167\228\187\163\231\144\134\232\167\146\232\137\178",
            ExecuteFunc = "GM_PhotoCharacter_Add",
            ParaNum = 1,
            ParaNames = {"PawnID"},
            DefaultParams = {1002},
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\232\174\190\231\189\174\229\167\191\229\138\191",
            ExecuteFunc = "GM_PhotoCharacter_Pose",
            ParaNum = 2,
            ParaNames = {
              "PawnID",
              "\229\167\191\229\138\191\231\180\162\229\188\149\239\188\1360\233\187\152\232\174\164\239\188\137"
            },
            DefaultParams = {"", 1},
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\229\133\168\232\167\146\232\137\178 LookAt \229\188\128\229\133\179",
            ExecuteFunc = "GM_Photo_LookAt",
            ParaNum = 1,
            ParaNames = {
              "1\229\188\128\229\144\175/0\229\133\179\233\151\173"
            },
            DefaultParams = {1},
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\233\154\144\232\151\143/\230\152\190\231\164\186",
            ExecuteFunc = "GM_PhotoCharacter_Hidden",
            ParaNum = 2,
            ParaNames = {
              "PawnID",
              "1\233\154\144\232\151\143/0\230\152\190\231\164\186"
            },
            DefaultParams = {"", 0},
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\231\167\187\233\153\164\230\139\141\231\133\167\228\187\163\231\144\134\232\167\146\232\137\178",
            ExecuteFunc = "GM_PhotoCharacter_Remove",
            ParaNum = 1,
            ParaNames = {"PawnID"},
            DefaultParams = {""},
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\230\184\133\231\169\186\229\133\168\233\131\168\230\139\141\231\133\167\228\187\163\231\144\134\232\167\146\232\137\178",
            ExecuteFunc = "GM_PhotoCharacter_Clear",
            ParaNum = 0,
            SaveConfig = false,
            AutoClose = false
          }
        }
      }
    }
  },
  {
    Text = "WC\229\173\144\229\156\186\230\153\175",
    SubMenuList = {
      {
        Text = "\230\128\167\232\131\189\230\181\139\232\175\149",
        MenuEntryList = {
          {
            Text = "\229\138\160\232\189\189\229\173\144\229\133\179\229\141\161",
            ExecuteFunc = "GM_SubLevel_Load",
            AutoClose = true,
            ParaNum = 1,
            ParaNames = {"SubLevelID"},
            DefaultParams = {1},
            SaveConfig = false
          },
          {
            Text = "\229\141\184\232\189\189\229\173\144\229\133\179\229\141\161",
            ExecuteFunc = "GM_SubLevel_UnLoad",
            AutoClose = true,
            ParaNum = 1,
            ParaNames = {"SubLevelID"},
            DefaultParams = {1},
            SaveConfig = false
          },
          {
            Text = "\230\191\128\230\180\187\229\173\144\229\133\179\229\141\161",
            ExecuteFunc = "GM_SubLevel_Active",
            AutoClose = true,
            ParaNum = 1,
            ParaNames = {"SubLevelID"},
            DefaultParams = {1},
            SaveConfig = false
          },
          {
            Text = "\229\143\150\230\182\136\230\191\128\230\180\187\229\173\144\229\133\179\229\141\161",
            ExecuteFunc = "GM_SubLevel_DeActive",
            AutoClose = true,
            ParaNum = 1,
            ParaNames = {"SubLevelID"},
            DefaultParams = {1},
            SaveConfig = false
          },
          {
            Text = "\229\138\160\232\189\189\229\173\144\229\140\186\229\159\159",
            ExecuteFunc = "GM_SubLevelRegion_Load",
            AutoClose = true,
            ParaNum = 2,
            ParaNames = {"LevelID", "SubLevelID"},
            DefaultParams = {1},
            SaveConfig = false
          },
          {
            Text = "\229\141\184\232\189\189\229\173\144\229\140\186\229\159\159",
            ExecuteFunc = "GM_SubLevelRegion_UnLoad",
            AutoClose = true,
            ParaNum = 2,
            ParaNames = {"LevelID", "SubLevelID"},
            DefaultParams = {1},
            SaveConfig = false
          },
          {
            Text = "\229\136\135\230\141\162\230\152\190\231\164\186\229\173\144\229\133\179\229\141\161\232\175\166\230\131\133",
            ExecuteFunc = "GM_SubLevel_Details",
            AutoClose = true,
            ParaNum = 0,
            DefaultParams = {1},
            SaveConfig = false
          }
        }
      }
    }
  },
  {
    Text = "\230\181\129\233\128\129\229\134\178\231\170\129\230\168\161\229\157\151",
    SubMenuList = {
      {
        Text = "\229\138\159\232\131\189NPC\229\141\160\231\148\168",
        MenuEntryList = {
          {
            Text = "\232\190\147\229\135\186\229\141\160\231\148\168\228\191\161\230\129\175",
            ExecuteFunc = "GM_Conflict_DebugPrint",
            AutoClose = true,
            ParaNum = 2,
            DefaultParams = {1},
            SaveConfig = false
          },
          {
            Text = "\230\155\180\230\150\176\228\188\152\229\133\136\231\186\167",
            ExecuteFunc = "GM_Conflict_ImprovePriority",
            AutoClose = true,
            ParaNum = 2,
            ParaNames = {"InstanceID"},
            DefaultParams = {1},
            SaveConfig = false
          },
          {
            Text = "\230\137\167\232\161\140\231\153\189\231\155\146\230\181\139\232\175\149",
            ExecuteFunc = "GM_Conflict_RunWhiteBoxTest",
            AutoClose = true,
            ParaNum = 2,
            DefaultParams = {1},
            SaveConfig = false
          }
        }
      }
    }
  },
  {
    Text = "\230\131\133\230\138\165\228\184\173\229\191\131",
    SubMenuList = {
      {
        Text = "\230\131\133\230\138\165\228\184\173\229\191\131",
        MenuEntryList = {
          {
            Text = "\232\175\183\230\177\130\230\131\133\230\138\165\228\184\173\229\191\131\228\191\161\230\129\175",
            ExecuteFunc = "GM_IntelCenter_IntelCenterInfo"
          },
          {
            Text = "\230\137\147\229\141\176\230\131\133\230\138\165\230\148\182\233\155\134\228\191\161\230\129\175",
            ExecuteFunc = "GM_IntelCenter_PrintCollectInfo"
          },
          {
            Text = "\232\175\183\230\177\130\230\131\133\230\138\165\228\184\173\229\191\131\229\141\135\231\186\167",
            ExecuteFunc = "GM_IntelCenter_IntelUpgrade"
          }
        }
      },
      {
        Text = "\230\143\173\229\143\145\232\191\189\232\184\170",
        MenuEntryList = {
          {
            Text = "[\230\131\133\230\138\165\230\143\173\229\143\145]\232\191\189\232\184\170\230\156\128\232\191\145\230\156\170\229\174\140\230\136\144\231\130\185",
            ExecuteFunc = "GM_IntelMonsterExpose_TryOpenNearestTrack",
            AutoClose = true
          },
          {
            Text = "[\230\131\133\230\138\165\230\143\173\229\143\145]\228\189\191\229\189\147\229\137\141\232\161\140\228\186\186\231\186\191\229\174\140\230\136\144",
            ExecuteFunc = "GM_IntelMonsterExpose_CompleteCurrentSpline",
            AutoClose = true
          }
        }
      },
      {
        Text = "\231\153\189\230\158\156\229\146\150\229\149\161\229\136\182\228\189\156",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\188\128\229\146\150\229\149\161\231\142\169\230\179\149\228\184\187\231\149\140\233\157\162",
            ExecuteFunc = "GM_CoffeePlayMainUI"
          },
          {
            Text = "\232\191\155\229\133\165\229\146\150\229\149\161\231\142\169\230\179\149",
            ExecuteFunc = "GM_CoffeePlay",
            AutoClose = true,
            ParaNum = 1,
            DefaultParams = {5001}
          },
          {
            Text = "\230\137\147\229\141\176\229\146\150\229\149\161\231\142\169\230\179\149\230\181\129\231\168\139\228\191\161\230\129\175",
            ExecuteFunc = "GM_CoffeePlayPrintProcess"
          },
          {
            Text = "\229\174\140\230\136\144\229\189\147\229\137\141\230\173\165\233\170\164",
            ExecuteFunc = "GM_CoffeePlayNextStep"
          },
          {
            Text = "\229\188\186\229\136\182\231\187\147\231\174\151",
            ExecuteFunc = "GM_CoffeePlayForceFinish",
            ParaNum = 1,
            ParaNames = {"\230\152\159\231\186\167"}
          }
        }
      }
    }
  },
  {
    Text = "\230\131\133\230\138\165\228\184\173\229\191\131 - Balatro",
    SubMenuList = {
      {
        Text = "\229\175\185\229\177\128\230\181\129\231\168\139",
        MenuEntryList = {
          {
            Text = "\229\175\185\229\177\128\230\181\129\231\168\139-\229\188\128\229\167\139\229\175\185\229\177\128",
            ParaNames = {"level_id"},
            ExecuteFunc = "Balatro_Start"
          },
          {
            Text = "\229\175\185\229\177\128\230\181\129\231\168\139-\229\188\128\229\167\139\231\155\178\230\179\168",
            ExecuteFunc = "Balatro_BlindStart"
          },
          {
            Text = "\229\175\185\229\177\128\230\181\129\231\168\139-\231\187\147\230\157\159\231\155\178\230\179\168(\232\131\156)",
            ExecuteFunc = "Balatro_BlindEndWin"
          },
          {
            Text = "\229\175\185\229\177\128\230\181\129\231\168\139-\231\187\147\230\157\159\231\155\178\230\179\168(\232\180\165)",
            ExecuteFunc = "Balatro_BlindEndLose"
          },
          {
            Text = "\229\175\185\229\177\128\230\181\129\231\168\139-\233\128\128\229\135\186\229\175\185\229\177\128",
            ExecuteFunc = "Balatro_Quit"
          },
          {
            Text = "\229\175\185\229\177\128\230\181\129\231\168\139-\231\187\147\231\174\151\229\175\185\229\177\128",
            ExecuteFunc = "Balatro_End"
          },
          {
            Text = "\229\175\185\229\177\128\230\181\129\231\168\139-\230\159\165\232\175\162\231\138\182\230\128\129",
            ExecuteFunc = "Balatro_Query"
          },
          {
            Text = "\232\175\183\230\177\130\229\175\185\229\177\128\228\191\161\230\129\175(\229\133\165\229\143\163)",
            ExecuteFunc = "Balatro_GetEntranceInfo"
          },
          {
            Text = "\232\175\183\230\177\130\232\191\155\229\133\165\229\175\185\229\177\128\229\156\186\230\153\175(\229\133\165\229\143\163)",
            ExecuteFunc = "Balatro_EnterMap"
          },
          {
            Text = "\230\137\147\229\188\128\231\137\140\231\177\187\231\142\169\230\179\149\229\133\165\229\143\163UI",
            ExecuteFunc = "Balatro_OpenEntrance"
          },
          {
            Text = "\229\176\143\228\184\145\231\137\140\232\167\146\232\137\178/\233\154\190\229\186\166UI",
            ExecuteFunc = "Balatro_OpenSelection"
          },
          {
            Text = "\230\137\147\229\188\128-RoundStart(\231\155\178\230\179\168\229\188\128\229\167\139)",
            ExecuteFunc = "Balatro_OpenRoundStart"
          },
          {
            Text = "\229\133\179\233\151\173-RoundStart(\231\155\178\230\179\168\229\188\128\229\167\139)",
            ExecuteFunc = "Balatro_CloseRoundStart"
          },
          {
            Text = "\230\137\147\229\188\128-OpponentScore(\229\175\185\230\137\139\228\191\161\230\129\175)",
            ExecuteFunc = "Balatro_OpenOpponentScore"
          },
          {
            Text = "\229\133\179\233\151\173-OpponentScore(\229\175\185\230\137\139\228\191\161\230\129\175)",
            ExecuteFunc = "Balatro_CloseOpponentScore"
          },
          {
            Text = "\230\137\147\229\188\128-ChallengeVictory(\229\155\158\229\144\136\232\131\156\229\136\169)",
            ExecuteFunc = "Balatro_OpenChallengeVictory"
          },
          {
            Text = "\229\133\179\233\151\173-ChallengeVictory(\229\155\158\229\144\136\232\131\156\229\136\169)",
            ExecuteFunc = "Balatro_CloseChallengeVictory"
          },
          {
            Text = "\230\137\147\229\188\128-Settlement(\230\140\145\230\136\152\229\174\140\230\136\144)",
            ExecuteFunc = "Balatro_OpenSettlement_Win"
          },
          {
            Text = "\230\137\147\229\188\128-Settlement(\230\140\145\230\136\152\228\184\173\230\150\173)",
            ExecuteFunc = "Balatro_OpenSettlement_Lose"
          },
          {
            Text = "\229\133\179\233\151\173-Settlement",
            ExecuteFunc = "Balatro_CloseSettlement"
          }
        }
      },
      {
        Text = "\229\149\134\229\186\151",
        MenuEntryList = {
          {
            Text = "\229\149\134\229\186\151-\232\180\173\228\185\176\229\149\134\229\147\129",
            ParaNames = {"item_index"},
            ExecuteFunc = "Balatro_ShopBuy"
          },
          {
            Text = "\229\149\134\229\186\151-\229\136\183\230\150\176\229\149\134\229\186\151",
            ExecuteFunc = "Balatro_ShopRefresh"
          },
          {
            Text = "\229\149\134\229\186\151-\229\135\186\229\148\174\233\129\147\229\133\183",
            ParaNames = {"item_type", "item_id"},
            ExecuteFunc = "Balatro_SellItem"
          },
          {
            Text = "\228\189\156\229\188\138-\230\137\147\229\141\176\231\138\182\230\128\129",
            ExecuteFunc = "Balatro_PrintStatus"
          }
        }
      },
      {
        Text = "\228\189\156\229\188\138",
        MenuEntryList = {
          {
            Text = "\228\189\156\229\188\138-\230\137\147\229\141\176\231\138\182\230\128\129",
            ExecuteFunc = "Balatro_PrintStatus"
          },
          {
            Text = "\228\189\156\229\188\138-\229\162\158\229\138\160\229\188\131\231\137\140\230\172\161\230\149\176",
            ExecuteFunc = "Balatro_AddDiscardsAndHandsRemaining"
          },
          {
            Text = "\228\189\156\229\188\138-\229\162\158\229\138\160\233\135\145\229\184\129",
            ParaNames = {"count"},
            ExecuteFunc = "Balatro_GMAddGoldReward"
          }
        }
      },
      {
        Text = "\231\155\178\230\179\168\230\147\141\228\189\156",
        MenuEntryList = {
          {
            Text = "\231\155\178\230\179\168\230\147\141\228\189\156-\229\135\186\231\137\140(\233\128\151\229\143\183\229\136\134\233\154\148\231\180\162\229\188\149)",
            ParaNames = {"indices"},
            ExecuteFunc = "Balatro_PlayHand"
          },
          {
            Text = "\231\155\178\230\179\168\230\147\141\228\189\156-\229\188\131\231\137\140(\233\128\151\229\143\183\229\136\134\233\154\148\231\180\162\229\188\149)",
            ParaNames = {"indices"},
            ExecuteFunc = "Balatro_Discard"
          },
          {
            Text = "\231\155\178\230\179\168\230\147\141\228\189\156-\228\189\191\231\148\168\230\182\136\232\128\151\229\147\129",
            ParaNames = {
              "consumableIndex",
              "cardIndices"
            },
            ExecuteFunc = "Balatro_UseConsumable"
          },
          {
            Text = "\231\155\178\230\179\168\230\147\141\228\189\156-\228\189\191\231\148\168\230\152\159\231\144\131\231\137\140(\231\169\186=\229\133\168\233\131\168)",
            ParaNames = {"count"},
            ExecuteFunc = "Balatro_UsePendingPlanets"
          },
          {
            Text = "\231\167\187\229\138\168-\229\176\143\228\184\145",
            ParaNames = {"jokerId", "newIndex"},
            ExecuteFunc = "Balatro_MoveJokerTo"
          }
        }
      },
      {
        Text = "\229\177\128\229\164\150\232\176\131\232\175\149",
        MenuEntryList = {
          {
            Text = "\229\177\128\229\164\150\232\176\131\232\175\149-\230\137\147\229\141\176\232\167\146\232\137\178\231\155\174\229\189\149",
            ExecuteFunc = "Balatro_PrintOutgameCatalog",
            SaveConfig = false
          },
          {
            Text = "\229\177\128\229\164\150\232\176\131\232\175\149-\230\137\147\229\141\176\232\167\146\232\137\178\233\154\190\229\186\166",
            ParaNum = 1,
            ParaNames = {"PlayerID"},
            DefaultParams = {1},
            ExecuteFunc = "Balatro_PrintOutgamePlayer",
            SaveConfig = false
          },
          {
            Text = "\229\177\128\229\164\150\232\176\131\232\175\149-\230\137\147\229\141\176\229\133\179\229\141\161\230\152\160\229\176\132",
            ParaNum = 1,
            ParaNames = {"level_id"},
            DefaultParams = {101},
            ExecuteFunc = "Balatro_PrintOutgameLevel",
            SaveConfig = false
          }
        }
      }
    }
  },
  {
    Text = "\228\191\161\233\184\189\231\179\187\231\187\159",
    SubMenuList = {
      {
        Text = "UI",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\188\128\228\191\161\233\184\189\231\179\187\231\187\159UI",
            ExecuteFunc = "GM_UIAction_OpenLetterUI"
          },
          {
            Text = "\230\137\147\229\188\128\231\139\172\231\171\139\228\191\161\233\184\189UI",
            ExecuteFunc = "GM_UIAction_OpenLetterUIByLetterID",
            ParaNum = 1,
            ParaNames = {"LetterID"},
            DefaultParams = {"31150001"},
            SaveConfig = false
          },
          {
            Text = "\229\143\145\233\128\129\230\183\187\229\138\160\228\191\161\228\187\182GM",
            ExecuteFunc = "GM_LetterUIAction_AddLetter",
            ParaNum = 1,
            ParaNames = {"LetterID"},
            DefaultParams = {"31150001"},
            SaveConfig = false
          },
          {
            Text = "\229\143\145\233\128\129\233\152\133\232\175\187\228\191\161\228\187\182GM",
            ExecuteFunc = "GM_LetterUIAction_ReadLetter",
            ParaNum = 1,
            ParaNames = {"LetterID"},
            DefaultParams = {"31150001"},
            SaveConfig = false
          }
        }
      }
    }
  },
  {
    Text = "\231\164\190\228\186\164\231\179\187\231\187\159",
    SubMenuList = {
      {
        Text = "\229\165\189\229\143\139",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\188\128\229\165\189\229\143\139UI",
            ExecuteFunc = "GM_SocializationUI_Open",
            AutoClose = true
          },
          {
            Text = "\229\133\179\233\151\173\229\165\189\229\143\139UI",
            ExecuteFunc = "GM_SocializationUI_Close",
            AutoClose = true
          },
          {
            Text = "\232\175\183\230\177\130\229\165\189\229\143\139\229\136\151\232\161\168",
            ExecuteFunc = "GM_Socialization_RequestFriendList"
          },
          {
            Text = "\230\137\147\229\141\176\229\165\189\229\143\139\229\136\151\232\161\168",
            ExecuteFunc = "GM_Socialization_PrintFriendList"
          },
          {
            Text = "\232\175\183\230\177\130\230\148\182\229\136\176\231\154\132\229\165\189\229\143\139\231\148\179\232\175\183\229\136\151\232\161\168",
            ExecuteFunc = "GM_Socialization_RequestReceivedFriendApplyList"
          },
          {
            Text = "\230\137\147\229\141\176\230\148\182\229\136\176\231\154\132\229\165\189\229\143\139\231\148\179\232\175\183\229\136\151\232\161\168",
            ExecuteFunc = "GM_Socialization_PrintReceivedFriendApplyList"
          },
          {
            Text = "\232\175\183\230\177\130\229\143\145\229\135\186\231\154\132\229\165\189\229\143\139\231\148\179\232\175\183\229\136\151\232\161\168",
            ExecuteFunc = "GM_Socialization_RequestSentFriendApplyList"
          },
          {
            Text = "\230\137\147\229\141\176\229\143\145\229\135\186\231\154\132\229\165\189\229\143\139\231\148\179\232\175\183\229\136\151\232\161\168",
            ExecuteFunc = "GM_Socialization_PrintSentFriendApplyList"
          },
          {
            Text = "\229\144\140\230\132\143\229\165\189\229\143\139\231\148\179\232\175\183\239\188\136\229\143\130\230\149\1761\239\188\154UID\239\188\137",
            ExecuteFunc = "GM_Socialization_AcceptFriendApply",
            ParaNum = 1,
            ParaNames = {"UID"},
            DefaultParams = {"900201"}
          },
          {
            Text = "\230\139\146\231\187\157\229\165\189\229\143\139\231\148\179\232\175\183\239\188\136\229\143\130\230\149\1761\239\188\154UID\239\188\137",
            ExecuteFunc = "GM_Socialization_RejectFriendApply",
            ParaNum = 1,
            ParaNames = {"UID"},
            DefaultParams = {"900203"}
          },
          {
            Text = "\230\144\156\231\180\162\229\165\189\229\143\139\239\188\136\229\143\130\230\149\1761\239\188\154\229\133\179\233\148\174\232\175\141\239\188\137",
            ExecuteFunc = "GM_Socialization_SearchFriend",
            ParaNum = 1,
            ParaNames = {"\229\133\179\233\148\174\232\175\141"},
            DefaultParams = {"Mock"}
          },
          {
            Text = "\230\137\147\229\141\176\229\165\189\229\143\139\230\144\156\231\180\162\231\187\147\230\158\156",
            ExecuteFunc = "GM_Socialization_PrintFriendSearchResult"
          },
          {
            Text = "\231\148\179\232\175\183\229\138\160\229\165\189\229\143\139\239\188\136\229\143\130\230\149\1761\239\188\154UID\239\188\137",
            ExecuteFunc = "GM_Socialization_ApplyFriend",
            ParaNum = 1,
            ParaNames = {"UID"},
            DefaultParams = {"900401"}
          },
          {
            Text = "\232\191\135\230\187\164\229\165\189\229\143\139\239\188\136\229\143\130\230\149\1761\239\188\154\229\133\179\233\148\174\232\175\141\239\188\137",
            ExecuteFunc = "GM_Socialization_FilterFriendList",
            ParaNum = 1,
            ParaNames = {"\229\133\179\233\148\174\232\175\141"},
            DefaultParams = {"Friend"}
          },
          {
            Text = "\228\191\174\230\148\185\229\165\189\229\143\139\229\164\135\230\179\168\239\188\136\229\143\130\230\149\1761\239\188\154UID\239\188\140\229\143\130\230\149\1762\239\188\154\229\164\135\230\179\168\229\144\141\239\188\137",
            ExecuteFunc = "GM_Socialization_UpdateFriendRemarkName",
            ParaNum = 2,
            ParaNames = {"UID", "\229\164\135\230\179\168\229\144\141"},
            DefaultParams = {"900101", "Remark01"}
          },
          {
            Text = "\231\167\187\233\153\164\229\165\189\229\143\139\239\188\136\229\143\130\230\149\1761\239\188\154UID\239\188\137",
            ExecuteFunc = "GM_Socialization_RemoveFriend",
            ParaNum = 1,
            ParaNames = {"UID"},
            DefaultParams = {"900101"}
          },
          {
            Text = "\232\175\183\230\177\130\233\187\145\229\144\141\229\141\149",
            ExecuteFunc = "GM_Socialization_RequestBlacklist"
          },
          {
            Text = "\230\137\147\229\141\176\233\187\145\229\144\141\229\141\149",
            ExecuteFunc = "GM_Socialization_PrintBlacklist"
          },
          {
            Text = "\230\183\187\229\138\160\233\187\145\229\144\141\229\141\149\239\188\136\229\143\130\230\149\1761\239\188\154UID\239\188\137",
            ExecuteFunc = "GM_Socialization_AddToBlacklist",
            ParaNum = 1,
            ParaNames = {"UID"},
            DefaultParams = {"900102"}
          },
          {
            Text = "\231\167\187\233\153\164\233\187\145\229\144\141\229\141\149\239\188\136\229\143\130\230\149\1761\239\188\154UID\239\188\137",
            ExecuteFunc = "GM_Socialization_RemoveFromBlacklist",
            ParaNum = 1,
            ParaNames = {"UID"},
            DefaultParams = {"900102"}
          },
          {
            Text = "\230\142\168\232\141\144\228\184\128\230\137\185\229\165\189\229\143\139",
            ExecuteFunc = "GM_Socialization_RequestRecommendFriendList"
          },
          {
            Text = "\230\159\165\232\175\162\229\165\189\229\143\139\229\133\179\231\179\187\239\188\136\229\143\130\230\149\1761\239\188\154UID\239\188\137",
            ExecuteFunc = "GM_Socialization_QueryFriendRelation",
            ParaNum = 1,
            ParaNames = {"UID"},
            DefaultParams = {"900101"}
          }
        }
      },
      {
        Text = "PSN",
        MenuEntryList = {
          {
            Text = "\232\175\183\230\177\130PSN\229\165\189\229\143\139",
            ExecuteFunc = "GM_Socialization_PSNRequestFriendList",
            AutoClose = false
          },
          {
            Text = "\230\137\147\229\141\176PSN\229\165\189\229\143\139",
            ExecuteFunc = "GM_Socialization_PSNPrintFriendList",
            AutoClose = false
          },
          {
            Text = "\232\175\183\230\177\130PSN\233\187\145\229\144\141\229\141\149",
            ExecuteFunc = "GM_Socialization_PSNRequestBlacklist",
            AutoClose = false
          },
          {
            Text = "\230\137\147\229\141\176PSN\233\187\145\229\144\141\229\141\149",
            ExecuteFunc = "GM_Socialization_PSNPrintBlacklist",
            AutoClose = false
          },
          {
            Text = "\230\168\161\230\139\159PSN\229\165\189\229\143\139\229\143\152\229\140\150",
            ExecuteFunc = "GM_Socialization_PSNNotifyFriendChanged",
            AutoClose = false
          },
          {
            Text = "\230\168\161\230\139\159PSN\233\187\145\229\144\141\229\141\149\229\143\152\229\140\150",
            ExecuteFunc = "GM_Socialization_PSNNotifyBlacklistChanged",
            AutoClose = false
          },
          {
            Text = "\230\137\147\229\141\176PS\233\187\145\229\144\141\229\141\149\229\143\152\229\140\150\232\135\170\229\138\168\229\136\183\230\150\176",
            ExecuteFunc = "GM_Socialization_GetPSListSyncOnBlacklistChanged",
            AutoClose = false
          },
          {
            Text = "\232\174\190\231\189\174PS\233\187\145\229\144\141\229\141\149\229\143\152\229\140\150\232\135\170\229\138\168\229\136\183\230\150\176",
            ExecuteFunc = "GM_Socialization_SetPSListSyncOnBlacklistChanged",
            ParaNum = 1,
            ParaNames = {"0/1"},
            DefaultParams = {"1"},
            AutoClose = false
          },
          {
            Text = "\232\175\183\230\177\130PS\229\165\189\229\143\139\232\174\190\231\189\174",
            ExecuteFunc = "GM_Socialization_RequestFriendSettingList",
            AutoClose = false
          },
          {
            Text = "\230\137\147\229\141\176PS\229\165\189\229\143\139\232\174\190\231\189\174",
            ExecuteFunc = "GM_Socialization_PrintFriendSettings",
            AutoClose = false
          },
          {
            Text = "\232\175\183\230\177\130\230\140\135\229\174\154PS\232\174\190\231\189\174",
            ExecuteFunc = "GM_Socialization_RequestFriendSettingGet",
            ParaNum = 1,
            ParaNames = {
              "SettingType"
            },
            DefaultParams = {"2"},
            AutoClose = false
          },
          {
            Text = "\230\137\147\229\141\176PS\232\183\168\229\185\179\229\143\176\233\153\144\229\136\182",
            ExecuteFunc = "GM_Socialization_GetPSCrossPlayRestricted",
            AutoClose = false
          },
          {
            Text = "\232\174\190\231\189\174PS\232\183\168\229\185\179\229\143\176\233\153\144\229\136\182",
            ExecuteFunc = "GM_Socialization_SetPSCrossPlayRestricted",
            ParaNum = 1,
            ParaNames = {"0/1"},
            DefaultParams = {"0"},
            AutoClose = false
          },
          {
            Text = "\230\137\147\229\141\176PS\231\164\190\228\186\164\233\153\144\229\136\182",
            ExecuteFunc = "GM_Socialization_GetPSCommunicationRestricted",
            AutoClose = false
          },
          {
            Text = "\232\175\183\230\177\130PS\231\164\190\228\186\164\233\153\144\229\136\182",
            ExecuteFunc = "GM_Socialization_RequestPSCommunicationRestricted",
            AutoClose = false
          },
          {
            Text = "\232\174\190\231\189\174PS\231\164\190\228\186\164\233\153\144\229\136\182",
            ExecuteFunc = "GM_Socialization_SetPSCommunicationRestricted",
            ParaNum = 1,
            ParaNames = {"0/1"},
            DefaultParams = {"0"},
            AutoClose = false
          },
          {
            Text = "\233\170\140\232\175\129PS\232\183\168\229\185\179\229\143\176\233\153\144\229\136\182",
            ExecuteFunc = "GM_Socialization_VerifyPSCrossPlayRestricted",
            AutoClose = false
          },
          {
            Text = "PS\230\137\185\233\135\143GM",
            ExecuteFunc = "GM_Socialization_PSNBatch",
            AutoClose = false
          }
        }
      },
      {
        Text = "\229\144\136\232\167\132&\233\153\144\229\136\182",
        MenuEntryList = {
          {
            Text = "\229\133\129\232\174\184\232\162\171\229\138\160\229\165\189\229\143\139",
            ExecuteFunc = "GM_Socialization_SetAllowBeApplied",
            ParaNum = 1,
            ParaNames = {"0/1"},
            DefaultParams = {"1"},
            AutoClose = false
          },
          {
            Text = "\230\142\165\230\148\182\231\179\187\231\187\159\230\142\168\232\141\144",
            ExecuteFunc = "GM_Socialization_SetRecvSysRecommend",
            ParaNum = 1,
            ParaNames = {"0/1"},
            DefaultParams = {"1"},
            AutoClose = false
          },
          {
            Text = "\229\144\141\231\137\135\229\143\175\232\167\129\230\128\167",
            ExecuteFunc = "GM_Socialization_SetProfileVisibility",
            ParaNum = 1,
            ParaNames = {"0/1/2"},
            DefaultParams = {"0"},
            AutoClose = false
          },
          {
            Text = "\229\143\175\232\129\138\229\164\169",
            ExecuteFunc = "GM_Socialization_SetAllowChat",
            ParaNum = 1,
            ParaNames = {"0/1"},
            DefaultParams = {"1"},
            AutoClose = false
          },
          {
            Text = "\230\156\172\229\156\176\228\191\174\230\148\185\231\164\190\228\186\164\232\174\190\231\189\174",
            ExecuteFunc = "GM_Socialization_SetFriendSetting",
            ParaNum = 2,
            ParaNames = {
              "SettingType",
              "Value"
            },
            DefaultParams = {"7", "0"},
            AutoClose = false
          },
          {
            Text = "\230\137\147\229\141\176SDK\231\164\190\228\186\164\232\181\132\230\160\188",
            ExecuteFunc = "GM_Socialization_GetSDKSocialRestricted",
            AutoClose = false
          },
          {
            Text = "\230\159\165\232\175\162SDK\231\164\190\228\186\164\232\181\132\230\160\188",
            ExecuteFunc = "GM_Socialization_RequestSDKSocialRestricted",
            AutoClose = false
          },
          {
            Text = "\232\174\190\231\189\174SDK\231\164\190\228\186\164\233\153\144\229\136\182\239\188\136\229\132\191\228\191\157\239\188\137",
            ExecuteFunc = "GM_Socialization_SetSDKSocialRestricted",
            ParaNum = 1,
            ParaNames = {"0/1"},
            DefaultParams = {"0"},
            AutoClose = false
          },
          {
            Text = "\232\174\190\231\189\174\230\156\141\229\138\161\229\153\168\231\166\129\231\148\168",
            ExecuteFunc = "GM_Socialization_SetServerDisable",
            ParaNum = 2,
            ParaNames = {
              "system_id\229\136\151\232\161\168(\233\128\151\229\143\183\229\136\134\233\154\148)",
              "0/1"
            },
            DefaultParams = {
              "323,328,331,314,336,335,363,370",
              "1"
            },
            AutoClose = false
          }
        }
      },
      {
        Text = "\232\129\138\229\164\169",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\188\128\232\129\138\229\164\169UI",
            ExecuteFunc = "GM_Socialization_ChatOpenUI",
            AutoClose = true
          },
          {
            Text = "\230\137\147\229\141\176\232\129\138\229\164\169\233\133\141\231\189\174",
            ExecuteFunc = "GM_Socialization_ChatPrintConfig",
            AutoClose = false
          },
          {
            Text = "\229\138\160\232\189\189\233\187\152\232\174\164Mock\230\149\176\230\141\174",
            ExecuteFunc = "GM_Socialization_ChatMockLoadDefault",
            ParaNum = 1,
            ParaNames = {
              "\232\181\183\229\167\139RoleID"
            },
            DefaultParams = {"900101"},
            AutoClose = false
          },
          {
            Text = "Mock\230\142\165\230\148\182\230\150\135\230\156\172\230\182\136\230\129\175",
            ExecuteFunc = "GM_Socialization_ChatMockNotifyText",
            ParaNum = 2,
            ParaNames = {"RoleID", "\230\182\136\230\129\175"},
            DefaultParams = {
              "900101",
              "MockIncomingText"
            },
            AutoClose = false
          },
          {
            Text = "Mock\230\142\165\230\148\182\232\161\168\230\131\133\230\182\136\230\129\175",
            ExecuteFunc = "GM_Socialization_ChatMockNotifyEmoji",
            ParaNum = 2,
            ParaNames = {"RoleID", "EmojiID"},
            DefaultParams = {"900101", "1"},
            AutoClose = false
          },
          {
            Text = "\230\184\133\231\169\186Mock\232\129\138\229\164\169\230\149\176\230\141\174",
            ExecuteFunc = "GM_Socialization_ChatMockClear",
            AutoClose = false
          },
          {
            Text = "\232\175\183\230\177\130\228\188\154\232\175\157\229\136\151\232\161\168",
            ExecuteFunc = "GM_Socialization_ChatRequestConversationList",
            AutoClose = false
          },
          {
            Text = "\230\137\147\229\141\176\228\188\154\232\175\157\229\136\151\232\161\168",
            ExecuteFunc = "GM_Socialization_ChatPrintConversationList",
            AutoClose = false
          },
          {
            Text = "\229\136\155\229\187\186\228\188\154\232\175\157",
            ExecuteFunc = "GM_Socialization_ChatCreateConversation",
            ParaNum = 1,
            ParaNames = {"RoleID"},
            DefaultParams = {"900101"},
            AutoClose = false
          },
          {
            Text = "\229\136\160\233\153\164\228\188\154\232\175\157",
            ExecuteFunc = "GM_Socialization_ChatDeleteConversation",
            ParaNum = 1,
            ParaNames = {"RoleID"},
            DefaultParams = {"900101"},
            AutoClose = false
          },
          {
            Text = "\232\175\183\230\177\130\233\166\150\229\177\143\230\182\136\230\129\175",
            ExecuteFunc = "GM_Socialization_ChatRequestInitialMessages",
            ParaNum = 1,
            ParaNames = {"RoleID"},
            DefaultParams = {"900101"},
            AutoClose = false
          },
          {
            Text = "\232\175\183\230\177\130\230\155\180\230\151\169\230\182\136\230\129\175",
            ExecuteFunc = "GM_Socialization_ChatRequestOlderMessages",
            ParaNum = 1,
            ParaNames = {"RoleID"},
            DefaultParams = {"900101"},
            AutoClose = false
          },
          {
            Text = "\230\137\147\229\141\176\228\188\154\232\175\157\230\182\136\230\129\175",
            ExecuteFunc = "GM_Socialization_ChatPrintMessages",
            ParaNum = 1,
            ParaNames = {"RoleID"},
            DefaultParams = {"900101"},
            AutoClose = false
          },
          {
            Text = "\229\143\145\233\128\129\230\150\135\230\156\172\230\182\136\230\129\175",
            ExecuteFunc = "GM_Socialization_ChatSendText",
            ParaNum = 2,
            ParaNames = {"RoleID", "\230\182\136\230\129\175"},
            DefaultParams = {
              "900101",
              "HelloChatGM"
            },
            AutoClose = false
          },
          {
            Text = "\230\137\185\233\135\143\229\143\145\233\128\129\230\150\135\230\156\172\230\182\136\230\129\175",
            ExecuteFunc = "GM_Socialization_ChatBatchSendText",
            ParaNum = 3,
            ParaNames = {
              "\229\143\145\233\128\129\229\175\185\232\177\161RoleID",
              "\229\143\145\233\128\129\229\134\133\229\174\185",
              "\229\190\170\231\142\175\230\172\161\230\149\176"
            },
            DefaultParams = {
              "900101",
              "HelloChatGM",
              "10"
            },
            AutoClose = false
          },
          {
            Text = "\229\143\145\233\128\129\232\161\168\230\131\133\230\182\136\230\129\175",
            ExecuteFunc = "GM_Socialization_ChatSendEmoji",
            ParaNum = 2,
            ParaNames = {"RoleID", "EmojiID"},
            DefaultParams = {"900101", "1"},
            AutoClose = false
          },
          {
            Text = "\230\184\133\233\153\164\228\188\154\232\175\157\230\156\170\232\175\187",
            ExecuteFunc = "GM_Socialization_ChatClearUnread",
            ParaNum = 1,
            ParaNames = {"RoleID"},
            DefaultParams = {"900101"},
            AutoClose = false
          }
        }
      },
      {
        Text = "\228\184\190\230\138\165",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\141\176\228\184\190\230\138\165\233\133\141\231\189\174",
            ExecuteFunc = "GM_Socialization_ReportPrintConfig",
            AutoClose = false
          },
          {
            Text = "\230\137\147\229\141\176\228\184\190\230\138\165\231\138\182\230\128\129",
            ExecuteFunc = "GM_Socialization_ReportPrintState",
            AutoClose = false
          },
          {
            Text = "\230\137\147\229\141\176\232\129\138\229\164\169\228\184\190\230\138\165\232\175\129\230\141\174\229\128\153\233\128\137",
            ExecuteFunc = "GM_Socialization_ReportPrintEvidenceCandidates",
            ParaNum = 2,
            ParaNames = {
              "\231\155\174\230\160\135\232\180\166\229\143\183ID",
              "\230\137\147\229\141\176\230\149\176\233\135\143"
            },
            DefaultParams = {"900101", "100"},
            AutoClose = false
          },
          {
            Text = "\232\174\190\231\189\174\228\184\190\230\138\165Mock\228\188\160\232\190\147\231\187\147\230\158\156",
            ExecuteFunc = "GM_Socialization_ReportSetMockTransport",
            ParaNum = 1,
            ParaNames = {
              "\231\187\147\230\158\156(success/failure)"
            },
            DefaultParams = {"success"},
            AutoClose = false
          },
          {
            Text = "\230\143\144\228\186\164\228\184\190\230\138\165",
            ExecuteFunc = "GM_Socialization_ReportSubmit",
            ParaNum = 4,
            ParaNames = {
              "\231\155\174\230\160\135\232\180\166\229\143\183ID",
              "\228\184\190\230\138\165\231\177\187\229\158\139ID",
              "\229\142\159\229\155\160ID(\233\128\151\229\143\183\229\136\134\233\154\148)",
              "\230\143\143\232\191\176"
            },
            DefaultParams = {
              "900101",
              "1",
              "1",
              "TestReport"
            },
            AutoClose = false
          }
        }
      },
      {
        Text = "\229\144\141\231\137\135",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\141\176\233\187\152\232\174\164\229\144\141\231\137\135\229\133\131\231\180\160ID\239\188\136\229\133\168\233\131\168\239\188\137",
            ExecuteFunc = "GM_Profile_PrintDefaultElementIDs",
            AutoClose = false
          },
          {
            Text = "\230\137\147\229\141\176\233\187\152\232\174\164\229\164\180\229\131\143ID\239\188\136\230\140\137\230\128\167\229\136\171\239\188\140\229\143\130\230\149\176\239\188\1540/1/2\239\188\137",
            ExecuteFunc = "GM_Profile_PrintDefaultHeadIconID",
            ParaNum = 1,
            ParaNames = {
              "\230\128\167\229\136\1710/1/2"
            },
            DefaultParams = {"0"},
            AutoClose = false
          },
          {
            Text = "\230\137\147\229\141\176\230\156\172\229\156\176\229\144\141\231\137\135\230\128\167\229\136\171",
            ExecuteFunc = "GM_Profile_PrintLocalGender",
            AutoClose = false
          }
        }
      }
    }
  },
  {
    Text = "\231\129\171\232\189\166\232\189\166\229\142\162\230\136\152\230\150\151",
    SubMenuList = {
      {
        Text = "UI\231\149\140\233\157\162\230\181\139\232\175\149",
        MenuEntryList = {
          {
            Text = "\230\139\137\232\181\183\231\129\171\232\189\166\232\189\166\229\142\162HUD\231\149\140\233\157\162",
            ExecuteFunc = "GM_TrainCarBattleUI_HUDChangeFunc",
            ParaNum = 1,
            ParaNames = {"bShow"},
            DefaultParams = {"1"},
            SaveConfig = false
          }
        }
      }
    }
  },
  {
    Text = "PV\229\189\149\229\136\182",
    SubMenuList = {
      {
        Text = "PV\229\189\149\229\136\182\230\168\161\229\188\143",
        MenuEntryList = {
          {
            Text = "PV\229\189\149\229\136\182\230\168\161\229\188\143",
            ExecuteFunc = "TogglePVRecordMode",
            IsCheckBox = true,
            SaveConfig = false,
            AutoClose = false,
            InitValue = false
          }
        }
      }
    }
  },
  {
    Text = "\233\148\129\229\174\154",
    SubMenuList = {
      {
        Text = "Debug\229\188\128\229\133\179",
        MenuEntryList = {
          {
            Text = "\231\131\173\229\138\155\229\155\190",
            ExecuteFunc = "SwitchLockDebugHeatMap",
            DefaultParams = {
              "sp.Lock.Debug.HeatMap"
            },
            IsCheckBox = false,
            SaveConfig = false,
            InitValue = false,
            AutoClose = false
          },
          {
            Text = "\230\144\156\231\180\162\229\143\175\232\167\134\229\140\150",
            ExecuteFunc = "ToggleLockDebugSearchVisual",
            DefaultParams = {
              "sp.Lock.Debug.SearchVisual"
            },
            IsCheckBox = true,
            SaveConfig = false,
            InitValue = false,
            AutoClose = false
          },
          {
            Text = "\231\155\174\230\160\135\228\191\161\230\129\175",
            ExecuteFunc = "ToggleLockDebugTargetInfo",
            DefaultParams = {
              "sp.Lock.Debug.TargetInfo"
            },
            IsCheckBox = true,
            SaveConfig = false,
            InitValue = false,
            AutoClose = false
          },
          {
            Text = "\231\138\182\230\128\129\230\156\186",
            ExecuteFunc = "ToggleLockDebugStateMachine",
            DefaultParams = {
              "sp.Lock.Debug.StateMachine"
            },
            IsCheckBox = true,
            SaveConfig = false,
            InitValue = false,
            AutoClose = false
          },
          {
            Text = "\232\190\147\229\133\165\228\191\161\230\129\175",
            ExecuteFunc = "ToggleLockDebugInput",
            DefaultParams = {
              "sp.Lock.Debug.Input"
            },
            IsCheckBox = true,
            SaveConfig = false,
            InitValue = false,
            AutoClose = false
          }
        }
      }
    }
  },
  {
    Text = "\229\188\128\233\148\129\230\181\139\232\175\149",
    SubMenuList = {
      {
        Text = "\230\137\147\229\188\128UI",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\188\128\229\188\128\233\148\129UI",
            ExecuteFunc = "GM_Lockpicking_Open",
            ParaNum = 1,
            ParaNames = {
              "LockInstanceID"
            },
            DefaultParams = {""},
            SaveConfig = false,
            AutoClose = true
          }
        }
      },
      {
        Text = "\232\176\131\232\175\149\229\188\128\229\133\179",
        MenuEntryList = {
          {
            Text = "\229\188\128\233\148\129\230\137\147\229\141\176-\232\190\147\229\133\165\231\138\182\230\128\129",
            ExecuteFunc = "GM_Lockpicking_ToggleDebugScreenInput",
            IsCheckBox = true,
            SaveConfig = true,
            InitValue = false,
            AutoClose = false
          },
          {
            Text = "\229\188\128\233\148\129\230\137\147\229\141\176-\231\142\169\230\179\149\231\138\182\230\128\129",
            ExecuteFunc = "GM_Lockpicking_ToggleDebugScreenGameplayState",
            IsCheckBox = true,
            SaveConfig = true,
            InitValue = false,
            AutoClose = false
          },
          {
            Text = "\229\188\128\233\148\129\230\137\147\229\141\176-\228\188\154\232\175\157\231\138\182\230\128\129",
            ExecuteFunc = "GM_Lockpicking_ToggleDebugScreenUISession",
            IsCheckBox = true,
            SaveConfig = true,
            InitValue = false,
            AutoClose = false
          },
          {
            Text = "\232\174\190\231\189\174\230\156\128\229\164\167\230\151\139\232\189\172\233\128\159\229\186\166-PC",
            ExecuteFunc = "GM_Lockpicking_SetMaxRotationSpeedPC",
            ParaNum = 1,
            ParaNames = {
              "MaxRotationSpeed"
            },
            DefaultParams = {"360"},
            SaveConfig = false,
            AutoClose = true
          },
          {
            Text = "\232\174\190\231\189\174\230\156\128\229\164\167\230\151\139\232\189\172\233\128\159\229\186\166-\231\167\187\229\138\168\231\171\175",
            ExecuteFunc = "GM_Lockpicking_SetMaxRotationSpeedMobile",
            ParaNum = 1,
            ParaNames = {
              "MaxRotationSpeed"
            },
            DefaultParams = {"360"},
            SaveConfig = false,
            AutoClose = true
          },
          {
            Text = "\232\174\190\231\189\174\230\156\128\229\164\167\230\151\139\232\189\172\233\128\159\229\186\166-Controller",
            ExecuteFunc = "GM_Lockpicking_SetMaxRotationSpeedController",
            ParaNum = 1,
            ParaNames = {
              "MaxRotationSpeed"
            },
            DefaultParams = {"360"},
            SaveConfig = false,
            AutoClose = true
          },
          {
            Text = "\232\174\190\231\189\174\233\148\129\232\138\175\233\156\135\229\138\168\230\156\128\229\164\167\232\167\146\229\186\166",
            ExecuteFunc = "GM_Lockpicking_SetLockViberateMaxAngle",
            ParaNum = 1,
            ParaNames = {"Angle"},
            DefaultParams = {"10"},
            SaveConfig = false,
            AutoClose = true
          },
          {
            Text = "\232\174\190\231\189\174\233\148\129\232\138\175\233\156\135\229\138\168\233\162\145\231\142\135",
            ExecuteFunc = "GM_Lockpicking_SetLockViberateFrequency",
            ParaNum = 1,
            ParaNames = {"Frequency"},
            DefaultParams = {"0.1"},
            SaveConfig = false,
            AutoClose = true
          },
          {
            Text = "\232\174\190\231\189\174\229\188\128\233\148\129\229\153\168\233\156\135\229\138\168\230\156\128\229\164\167\232\167\146\229\186\166",
            ExecuteFunc = "GM_Lockpicking_SetLockpickViberateMaxAngle",
            ParaNum = 1,
            ParaNames = {"Angle"},
            DefaultParams = {"10"},
            SaveConfig = false,
            AutoClose = true
          },
          {
            Text = "\232\174\190\231\189\174\229\188\128\233\148\129\229\153\168\233\156\135\229\138\168\233\162\145\231\142\135",
            ExecuteFunc = "GM_Lockpicking_SetLockpickViberateFrequency",
            ParaNum = 1,
            ParaNames = {"Frequency"},
            DefaultParams = {"0.1"},
            SaveConfig = false,
            AutoClose = true
          }
        }
      }
    }
  },
  {
    Text = "\233\155\170\231\144\131\230\181\139\232\175\149",
    SubMenuList = {
      {
        Text = "\233\155\170\231\144\131\230\168\161\229\188\143",
        MenuEntryList = {
          {
            Text = "\229\188\128\229\144\175\233\155\170\231\144\131\230\168\161\229\188\143",
            ExecuteFunc = "GM_Snowball_EnableMode",
            AutoClose = true
          },
          {
            Text = "\229\133\179\233\151\173\233\155\170\231\144\131\230\168\161\229\188\143",
            ExecuteFunc = "GM_Snowball_DisableMode",
            AutoClose = true
          }
        }
      }
    }
  },
  {
    Text = "\229\130\172\229\140\150\229\137\130\233\147\190\232\183\175\230\181\139\232\175\149",
    SubMenuList = {
      {
        Text = "\230\137\147\229\188\128\233\147\190\232\183\175",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\188\128\233\147\190\232\183\175UI",
            ExecuteFunc = "GM_RequestOpenGemLinkUI",
            AutoClose = true
          }
        }
      }
    }
  },
  {
    Text = "\232\191\158\231\187\173\232\191\189\232\184\170",
    SubMenuList = {
      {
        Text = "\232\176\131\232\175\149",
        MenuEntryList = {
          {
            Text = "\229\188\128\229\167\139\232\191\158\231\187\173\232\191\189\232\184\170",
            ExecuteFunc = "GMStartGoTrack",
            ParaNames = {
              "GoTrackType",
              "ExtraParam1"
            },
            AutoClose = true
          },
          {
            Text = "\229\129\156\230\173\162\232\191\158\231\187\173\232\191\189\232\184\170",
            ExecuteFunc = "GMStopGoTrack",
            ParaNames = {
              "GoTrackType"
            },
            AutoClose = true
          },
          {
            Text = "\232\191\189\232\184\170\230\140\135\229\174\154\231\155\174\230\160\135",
            ExecuteFunc = "GMGoTrackSetNavPointTarget",
            ParaNames = {
              "GoTrackType",
              "MapTagType",
              "TargetID"
            },
            AutoClose = true
          },
          {
            Text = "\229\143\150\230\182\136\232\191\189\232\184\170\230\140\135\229\174\154\231\155\174\230\160\135",
            ExecuteFunc = "GMRemoveNavPointForTarget",
            ParaNames = {
              "GoTrackType",
              "MapTagType",
              "TargetID"
            },
            AutoClose = true
          },
          {
            Text = "\229\174\140\230\136\144\230\140\135\229\174\154\231\155\174\230\160\135",
            ExecuteFunc = "GMGoTrackFinishTarget",
            ParaNames = {
              "GoTrackType",
              "MapTagType",
              "TargetID"
            },
            AutoClose = true
          },
          {
            Text = "\229\188\128\229\167\139\232\191\158\231\187\173\232\191\189\232\184\170(\230\137\147\229\188\128\229\156\176\229\155\190)",
            ExecuteFunc = "GMBigMapGoTrack",
            ParaNames = {
              "GoTrackType",
              "ExtraParam1"
            },
            AutoClose = true
          },
          {
            Text = "\230\163\128\230\159\165\232\191\189\232\184\170\232\131\189\229\144\166\229\188\128\229\144\175",
            ExecuteFunc = "GMGoTrackPreCheck",
            ParaNames = {
              "GoTrackType",
              "ExtraParam1"
            },
            AutoClose = true
          },
          {
            Text = "\230\131\133\230\138\165\230\143\173\229\143\145-\232\191\189\232\184\170\230\156\128\232\191\145\231\130\185",
            ExecuteFunc = "GM_IntelMonsterExpose_TryOpenNearestTrack",
            AutoClose = true
          }
        }
      }
    }
  },
  {
    Text = "\233\128\154\231\148\168\233\151\175\229\133\179",
    SubMenuList = {
      {
        Text = "\233\128\154\231\148\168\230\140\145\230\136\152\230\180\187\229\138\168",
        MenuEntryList = {
          {
            Text = "\232\175\183\230\177\130\230\180\187\229\138\168\230\149\176\230\141\174",
            ExecuteFunc = "GM_ChallengeActivity_RequestData",
            ParaNum = 1,
            ParaNames = {"ActivityID"},
            DefaultParams = {},
            AutoClose = false
          },
          {
            Text = "\232\175\183\230\177\130\233\162\134\229\143\150\229\165\150\229\138\177",
            ExecuteFunc = "GM_ChallengeActivity_RequestClaimReward",
            ParaNum = 1,
            ParaNames = {"ActivityID"},
            DefaultParams = {},
            AutoClose = false
          },
          {
            Text = "\232\175\183\230\177\130\229\188\128\229\167\139\229\133\179\229\141\161",
            ExecuteFunc = "GM_ChallengeActivity_RequestStartLevel",
            ParaNum = 2,
            ParaNames = {"ActivityID", "LevelID"},
            DefaultParams = {},
            AutoClose = false
          },
          {
            Text = "\230\137\147\229\188\128\230\180\187\229\138\168\231\149\140\233\157\162",
            ExecuteFunc = "GM_ChallengeActivity_OpenMainUI",
            ParaNum = 1,
            ParaNames = {"ActivityID"},
            DefaultParams = {},
            AutoClose = true
          },
          {
            Text = "\230\137\147\229\141\176\230\180\187\229\138\168\230\149\176\230\141\174",
            ExecuteFunc = "GM_ChallengeActivity_PrintInfo",
            ParaNum = 1,
            ParaNames = {"ActivityID"},
            DefaultParams = {},
            AutoClose = false
          }
        }
      },
      {
        Text = "\230\138\149\229\189\177\232\167\163\229\175\134",
        MenuEntryList = {
          {
            Text = "\230\138\149\229\189\177\233\128\137\229\133\179\231\149\140\233\157\162",
            ExecuteFunc = "GM_ProjectionPuzzle_OpenSelectionUI",
            ParaNum = 1,
            ParaNames = {},
            DefaultParams = {},
            AutoClose = false
          },
          {
            Text = "\230\137\147\229\188\128\230\138\149\229\189\177HUD",
            ExecuteFunc = "GM_ProjectionPuzzle_OpenHUD",
            ParaNum = 1,
            ParaNames = {},
            DefaultParams = {},
            AutoClose = false
          },
          {
            Text = "\229\133\179\233\151\173\230\138\149\229\189\177HUD",
            ExecuteFunc = "GM_ProjectionPuzzle_CloseHUD",
            ParaNum = 1,
            ParaNames = {},
            DefaultParams = {},
            AutoClose = false
          },
          {
            Text = "\230\138\149\229\189\177\231\187\147\231\174\151\231\149\140\233\157\162",
            ExecuteFunc = "GM_ProjectionPuzzle_OpenSettlementUI",
            ParaNum = 1,
            ParaNames = {},
            DefaultParams = {},
            AutoClose = true
          }
        }
      }
    }
  },
  {
    Text = "\231\167\187\229\138\168\231\171\175\230\147\141\228\189\156\230\181\139\232\175\149",
    SubMenuList = {
      {
        Text = "\231\167\187\229\138\168\230\145\135\230\157\134",
        MenuEntryList = {
          {
            Text = "\229\188\128\229\144\175\229\138\168\230\128\129\230\145\135\230\157\134",
            ExecuteFunc = "GM_StartDymcicJoyStick",
            ParaNum = 1,
            ParaNames = {},
            DefaultParams = {},
            AutoClose = true
          },
          {
            Text = "\229\129\156\230\173\162\229\138\168\230\128\129\230\145\135\230\157\134",
            ExecuteFunc = "GM_StopDymcicJoyStick",
            ParaNum = 1,
            ParaNames = {},
            DefaultParams = {},
            AutoClose = true
          }
        }
      }
    }
  },
  {
    Text = "\230\150\135\230\156\172\230\143\173\231\164\186",
    SubMenuList = {
      {
        Text = "\232\129\148\232\176\131",
        MenuEntryList = {
          {
            Text = "\228\184\187\229\138\168\230\143\173\231\164\186\230\150\135\230\156\172",
            ExecuteFunc = "GM_TextMask_Reveal",
            ParaNum = 1,
            ParaNames = {"MaskIDList"},
            DefaultParams = {""},
            AutoClose = false
          },
          {
            Text = "\230\159\165\232\175\162\229\183\178\230\143\173\231\164\186\229\136\151\232\161\168",
            ExecuteFunc = "GM_TextMask_QueryRevealedIDs",
            AutoClose = false
          },
          {
            Text = "\230\137\147\229\141\176\232\167\163\233\148\129\230\157\161\228\187\182transid",
            ExecuteFunc = "GM_TextMask_QueryUnlockConditionTexts",
            ParaNum = 1,
            ParaNames = {"MaskID"},
            DefaultParams = {""},
            AutoClose = false
          }
        }
      }
    }
  },
  {
    Text = "\228\184\139\230\176\180\233\129\147",
    SubMenuList = {
      {
        Text = "\228\184\139\230\176\180\233\129\147\230\181\139\232\175\149",
        MenuEntryList = {
          {
            Text = "\230\152\190\231\164\186\228\184\139\230\176\180\233\129\147\229\138\160\232\189\189\232\175\166\230\131\133",
            ExecuteFunc = "DistrictSewer_Debug_Draw"
          },
          {
            Text = "\229\138\160\232\189\189\228\184\139\230\176\180\233\129\147GI",
            ExecuteFunc = "DistrictSewer_Debug_LoadGI"
          },
          {
            Text = "\229\141\184\232\189\189\228\184\139\230\176\180\233\129\147GI",
            ExecuteFunc = "DistrictSewer_Debug_UnLoadGI"
          },
          {
            Text = "\229\141\184\232\189\189WP\229\156\186\230\153\175\239\188\140\230\148\185\232\183\157\231\166\187",
            ExecuteFunc = "DistrictSewer_Debug_UnLoadWP_Range"
          },
          {
            Text = "\230\129\162\229\164\141WP\229\156\186\230\153\175\239\188\140\230\148\185\232\183\157\231\166\187",
            ExecuteFunc = "DistrictSewer_Debug_LoadWP_Range"
          },
          {
            Text = "\229\141\184\232\189\189WP\229\156\186\230\153\175\239\188\140\230\148\185TargetGrid",
            ExecuteFunc = "DistrictSewer_Debug_UnLoadWP_TargetGrid"
          },
          {
            Text = "\230\129\162\229\164\141WP\229\156\186\230\153\175\239\188\140\230\148\185TargetGrid",
            ExecuteFunc = "DistrictSewer_Debug_LoadWP_TargetGrid"
          }
        }
      }
    }
  },
  {
    Text = "\230\138\165\229\136\138",
    SubMenuList = {
      {
        Text = "\231\149\140\233\157\162",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\188\128\230\138\165\229\136\138UI",
            ExecuteFunc = "GM_NewspaperUI_Open",
            AutoClose = true
          },
          {
            Text = "\229\133\179\233\151\173\230\138\165\229\136\138UI",
            ExecuteFunc = "GM_NewspaperUI_Close",
            AutoClose = true
          },
          {
            Text = "\230\137\147\229\188\128\229\142\134\229\143\178\230\138\165\229\136\138UI",
            ExecuteFunc = "GM_NewspaperHistoryUI_Open",
            AutoClose = true
          }
        }
      },
      {
        Text = "\230\149\176\230\141\174\232\176\131\232\175\149",
        MenuEntryList = {
          {
            Text = "\230\137\147\229\141\176\230\138\165\229\136\138\230\149\176\230\141\174\231\138\182\230\128\129",
            ExecuteFunc = "GM_Newspaper_DumpState",
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\230\163\128\230\159\165\229\142\134\229\143\178\230\156\159\232\191\152\229\142\159",
            ExecuteFunc = "GM_Newspaper_InspectHistory",
            ParaNum = 1,
            ParaNames = {
              "\229\142\134\229\143\178\231\180\162\229\188\149(\228\187\1421\229\188\128\229\167\139)"
            },
            DefaultParams = {"1"},
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\230\160\161\233\170\140\230\138\165\229\136\138\233\133\141\231\189\174",
            ExecuteFunc = "GM_Newspaper_ValidateConfig",
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\233\135\141\230\150\176\232\175\183\230\177\130\230\138\165\229\136\138\230\149\176\230\141\174",
            ExecuteFunc = "GM_Newspaper_RequestAllData",
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\230\140\137ID\230\148\190\229\133\165/\230\155\191\230\141\162\232\174\175\230\129\175",
            ExecuteFunc = "GM_Newspaper_PutMessage",
            ParaNum = 2,
            ParaNames = {
              "\230\167\189\228\189\141(1\228\184\1872-4\229\137\175)",
              "\229\143\175\231\148\168\232\174\175\230\129\175ID"
            },
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\233\154\143\230\156\1864\230\157\161\229\143\175\231\148\168\232\174\175\230\129\175\229\143\145\229\136\138(\232\166\134\231\155\150\232\141\137\231\168\191)",
            ExecuteFunc = "GM_Newspaper_PublishRandom",
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\230\184\133\231\169\186\230\156\172\229\156\176\228\184\180\230\151\182\231\187\132\231\168\191",
            ExecuteFunc = "GM_Newspaper_ClearComposition",
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\229\175\188\232\136\170\230\181\139\232\175\149\233\154\143\230\156\186\230\183\187\229\138\160\228\184\128\230\157\161\232\174\175\230\129\175",
            ExecuteFunc = "GM_Newspaper_AddRandomMessage",
            SaveConfig = false,
            AutoClose = false
          }
        }
      },
      {
        Text = "NPC\229\164\150\233\131\168\232\191\135\230\187\164\232\176\131\232\175\149",
        MenuEntryList = {
          {
            Text = "\230\163\128\230\159\165\230\138\165\229\136\138NPC\232\191\135\230\187\164\230\143\144\228\186\164\228\191\161\230\129\175",
            ExecuteFunc = "GM_Newspaper_InspectNPCFlow",
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\230\140\137\229\189\147\230\156\159\229\143\145\229\136\138\231\187\147\230\158\156\233\135\141\230\150\176\229\144\140\230\173\165NPC\232\191\135\230\187\164",
            ExecuteFunc = "GM_Newspaper_RefreshNPCFlow",
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\228\184\180\230\151\182\230\184\133\231\169\186\230\138\165\229\136\138NPC\232\191\135\230\187\164(\229\175\185\231\133\167\229\141\184\232\189\189)",
            ExecuteFunc = "GM_Newspaper_ClearNPCFlow",
            SaveConfig = false,
            AutoClose = false
          }
        }
      }
    }
  },
  {
    Text = "\231\164\190\229\170\146\229\133\179\230\179\168",
    SubMenuList = {
      {
        Text = "\232\129\148\232\176\131",
        MenuEntryList = {
          {
            Text = "[\231\164\190\229\170\146\229\133\179\230\179\168]\230\137\147\229\188\128\231\164\190\229\170\146\231\149\140\233\157\162",
            ExecuteFunc = "GM_FollowReward_OpenFollowReward",
            IsCheckBox = false,
            SaveConfig = false,
            AutoClose = true
          },
          {
            Text = "[\231\164\190\229\170\146\229\133\179\230\179\168]\230\137\147\229\141\176\229\133\179\230\179\168\231\138\182\230\128\129",
            ExecuteFunc = "GM_FollowReward_DumpState",
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "[\231\164\190\229\170\146\229\133\179\230\179\168]\232\175\183\230\177\130\230\156\141\229\138\161\229\153\168\231\138\182\230\128\129",
            ExecuteFunc = "GM_FollowReward_RequestState",
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "[\231\164\190\229\170\146\229\133\179\230\179\168]\229\137\141\229\190\128\229\133\179\230\179\168",
            ExecuteFunc = "GM_FollowReward_Report",
            ParaNum = 1,
            ParaNames = {"\231\164\190\229\170\146ID"},
            DefaultParams = {"1"},
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "[\231\164\190\229\170\146\229\133\179\230\179\168]\233\162\134\229\143\150\229\133\179\230\179\168\229\165\150\229\138\177",
            ExecuteFunc = "GM_FollowReward_Claim",
            ParaNum = 1,
            ParaNames = {"\230\161\163\228\189\141ID"},
            DefaultParams = {"1"},
            SaveConfig = false,
            AutoClose = false
          }
        }
      }
    }
  }
}

local function _FindGMTabIndexByText(text)
  if type(text) ~= "string" then
    return nil
  end
  for index, tab in ipairs(SMC_Common_GM.GMTable) do
    if tab and tab.Text == text then
      return index
    end
  end
  return nil
end

local function _AppendExternalGMTabs(tabs, insertAfterText)
  if type(tabs) ~= "table" then
    return
  end
  local insertIndex = _FindGMTabIndexByText(insertAfterText)
  if nil ~= insertAfterText and not insertIndex and _SP and _SP.Logger and _SP.Logger.LogWarn then
    _SP.Logger.LogWarn(string.format("[GM] External GM tab anchor not found: %s", tostring(insertAfterText)))
  end
  for _, tab in ipairs(tabs) do
    if insertIndex then
      insertIndex = insertIndex + 1
      table.insert(SMC_Common_GM.GMTable, insertIndex, tab)
    else
      SMC_Common_GM.GMTable[#SMC_Common_GM.GMTable + 1] = tab
    end
  end
end

_AppendExternalGMTabs(require("Module.CommonSubModule.SubModule_GM.GMConfig_CVar"))
_AppendExternalGMTabs(require("Module.CommonSubModule.SubModule_GM.GMConfig_Audio"), "\231\149\140\233\157\162UI")
_AppendExternalGMTabs(require("Module.CommonSubModule.SubModule_GM.GMConfig_Media"), "\232\167\134\233\162\145")
_AppendExternalGMTabs(require("Module.CommonSubModule.SubModule_GM.GMConfig_InstanceSystem"))
SMC_Common_GM.DebugType = {
  Text = 1,
  Button = 2,
  Input = 3
}
return SMC_Common_GM
