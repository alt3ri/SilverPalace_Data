return {
  {
    Text = "\229\188\149\230\147\142\230\181\139\232\175\149",
    SubMenuList = {
      {
        Text = "\231\148\187\232\180\168\233\162\132\232\174\190",
        MenuEntryList = {
          {
            Text = "\231\167\187\229\138\168\231\171\175\228\189\142\231\148\187\232\180\168",
            ExecuteFunc = "GMCVar_ApplyPresetLow",
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\231\167\187\229\138\168\231\171\175\228\184\173\231\148\187\232\180\168",
            ExecuteFunc = "GMCVar_ApplyPresetMedium",
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\231\167\187\229\138\168\231\171\175\233\171\152\231\148\187\232\180\168",
            ExecuteFunc = "GMCVar_ApplyPresetHigh",
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\231\167\187\229\138\168\231\171\175\230\158\129\233\171\152\231\148\187\232\180\168",
            ExecuteFunc = "GMCVar_ApplyPresetUltra",
            SaveConfig = false,
            AutoClose = false
          }
        }
      },
      {
        Text = "\228\188\160\233\128\129\229\157\144\230\160\135",
        MenuEntryList = {
          {
            Text = "\228\188\160\233\128\129\233\133\146\229\144\167",
            ExecuteFunc = "GMCVar_TeleportBar",
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\228\188\160\233\128\129\228\186\139\229\138\161\230\137\128",
            ExecuteFunc = "GMCVar_TeleportOffice",
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\229\190\151\229\136\176\229\157\144\230\160\135",
            ExecuteFunc = "GMCVar_GetLocation",
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\232\167\163\233\148\129\233\149\156\229\164\180",
            ExecuteFunc = "GMCVar_UnlockCamera",
            SaveConfig = false,
            AutoClose = false
          }
        }
      },
      {
        Text = "\229\156\186\230\153\175\232\174\190\231\189\174",
        MenuEntryList = {
          {
            Text = "\230\152\190\231\164\186HLOD",
            ExecuteFunc = "GMCVar_ShowHLOD",
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\229\133\179\233\151\173HLOD\230\152\190\231\164\186",
            ExecuteFunc = "GMCVar_HideHLOD",
            SaveConfig = false,
            AutoClose = false
          }
        }
      },
      {
        Text = "\232\135\170\229\174\154\228\185\137\230\140\135\228\187\164",
        MenuEntryList = {
          {
            Text = "\232\174\190\231\189\174CVar",
            ExecuteFunc = "GMCVar_SetCVar",
            ParaNum = 2,
            ParaNames = {
              "CVar\229\144\141(\229\166\130r.ScreenPercentage)",
              "\229\128\188"
            },
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\230\137\167\232\161\140\230\142\167\229\136\182\229\143\176\229\145\189\228\187\164",
            ExecuteFunc = "GMCVar_ExecCommand",
            ParaNum = 1,
            ParaNames = {
              "\229\174\140\230\149\180\229\145\189\228\187\164"
            },
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\232\174\190\231\189\174\229\184\167\231\142\135\228\184\138\233\153\144",
            ExecuteFunc = "GMCVar_SetMaxFPS",
            ParaNum = 1,
            ParaNames = {
              "MaxFPS(\231\149\153\231\169\186\233\187\152\232\174\16460)"
            },
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\232\174\190\231\189\174\229\136\134\232\190\168\231\142\135\231\153\190\229\136\134\230\175\148",
            ExecuteFunc = "GMCVar_SetScreenPercentage",
            ParaNum = 1,
            ParaNames = {
              "\231\153\190\229\136\134\230\175\148(\231\149\153\231\169\186\233\187\152\232\174\164100)"
            },
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\228\188\160\233\128\129\229\136\176\230\140\135\229\174\154\228\189\141\231\189\174",
            ExecuteFunc = "GMCVar_TeleportTo",
            ParaNum = 1,
            ParaNames = {
              "X Y Z Pitch Yaw Roll ...(\231\149\153\231\169\186\229\136\176\233\133\146\229\144\167)"
            },
            SaveConfig = false,
            AutoClose = false
          },
          {
            Text = "\230\137\185\233\135\143\232\174\190\231\189\174WP\229\138\160\232\189\189\232\183\157\231\166\187",
            ExecuteFunc = "GMCVar_BatchSetWPLoadingRange",
            ParaNum = 1,
            ParaNames = {
              "\229\138\160\232\189\189\232\183\157\231\166\187"
            },
            SaveConfig = false,
            AutoClose = false
          }
        }
      }
    }
  }
}
