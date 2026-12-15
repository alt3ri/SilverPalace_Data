return {
  {
    Text = "\233\159\179\233\162\145",
    SubMenuList = {
      {
        Text = "\230\146\173\230\148\190",
        MenuEntryList = {
          {
            Text = "At2D \230\146\173\230\148\190",
            ExecuteFunc = "GMAudio_PlayAt2D",
            ParaNum = 2,
            ParaNames = {"AudioID", "Tag"},
            DefaultParams = {"", "GM"}
          },
          {
            Text = "AtES2D \230\146\173\230\148\190",
            ExecuteFunc = "GMAudio_PlayAtES2D",
            ParaNum = 2,
            ParaNames = {"PlotID", "Tag"},
            DefaultParams = {"", "GM"}
          },
          {
            Text = "\229\129\156\230\173\162\230\140\135\229\174\154 PlayingID",
            ExecuteFunc = "GMAudio_StopByPlayingID",
            ParaNum = 1,
            ParaNames = {"PlayingID"},
            DefaultParams = {""}
          },
          {
            Text = "\229\129\156\230\173\162\229\133\168\233\131\168\230\146\173\230\148\190",
            ExecuteFunc = "GMAudio_StopAll"
          },
          {
            Text = "\232\174\190\231\189\174 RTPC",
            ExecuteFunc = "GMAudio_SetRTPC",
            ParaNum = 2,
            ParaNames = {
              "RTPC\229\144\141(\229\166\130Volume_Mus)",
              "\229\128\188(0-100)"
            },
            DefaultParams = {"", 0}
          },
          {
            Text = "\230\137\147\229\141\176\229\189\147\229\137\141\230\146\173\230\148\190\229\136\151\232\161\168",
            ExecuteFunc = "GMAudio_DumpPlayingList"
          },
          {
            Text = "\230\137\147\229\141\176State\229\136\151\232\161\168",
            ExecuteFunc = "GMAudio_DumpStateList"
          }
        }
      },
      {
        Text = "\232\181\132\230\186\144",
        MenuEntryList = {
          {
            Text = "\229\138\160\232\189\189 ES \232\161\168",
            ExecuteFunc = "GMAudio_LoadESTable",
            ParaNum = 6,
            ParaNames = {
              "Chapter",
              "Act",
              "TablePath",
              "Tag",
              "Gender",
              "NeedCommonDT(true/false)"
            },
            DefaultParams = {
              "",
              "",
              "",
              "GM",
              "",
              "false"
            }
          },
          {
            Text = "\229\141\184\232\189\189 ES \232\161\168",
            ExecuteFunc = "GMAudio_UnloadESTable",
            ParaNum = 5,
            ParaNames = {
              "Chapter",
              "Act",
              "TablePath",
              "Gender",
              "NeedCommonDT(true/false)"
            },
            DefaultParams = {
              "",
              "",
              "",
              "",
              "false"
            }
          },
          {
            Text = "\233\162\132\229\138\160\232\189\189\229\141\149\228\184\170AudioID",
            ExecuteFunc = "GMAudio_PreloadEvent",
            ParaNum = 1,
            ParaNames = {"AudioID"},
            DefaultParams = {""}
          },
          {
            Text = "\233\135\138\230\148\190\229\141\149\228\184\170AudioID",
            ExecuteFunc = "GMAudio_ReleaseEvent",
            ParaNum = 1,
            ParaNames = {"AudioID"},
            DefaultParams = {""}
          },
          {
            Text = "\230\137\147\229\141\176Cache\231\138\182\230\128\129",
            ExecuteFunc = "GMAudio_DumpCacheStatus"
          }
        }
      },
      {
        Text = "3D Audio",
        MenuEntryList = {
          {
            Text = "\230\146\173\230\148\190\228\187\187\229\138\161\230\142\167\229\136\182\233\159\179\233\162\145",
            ExecuteFunc = "GMAudio_PlayTaskControlledAudio",
            ParaNum = 1,
            ParaNames = {"InstanceID"},
            DefaultParams = {""}
          },
          {
            Text = "\233\162\132\232\167\136Point\233\159\179\233\162\145",
            ExecuteFunc = "GMAudio_Toggle3DPointPreview",
            IsCheckBox = true,
            SaveConfig = false,
            ExecOnStart = false,
            InitValue = false,
            IgnoreSavedConfig = true
          },
          {
            Text = "\229\191\189\231\149\165\233\162\132\232\167\136\232\183\157\231\166\187\233\153\144\229\136\182",
            ExecuteFunc = "GMAudio_Toggle3DPointPreviewIgnoreDistance",
            IsCheckBox = true,
            SaveConfig = false,
            ExecOnStart = false,
            InitValue = false,
            IgnoreSavedConfig = true
          },
          {
            Text = "\231\173\155\233\128\137\233\162\132\232\167\136AudioID\239\188\136\231\149\153\231\169\186\230\152\190\231\164\186\229\133\168\233\131\168\239\188\137",
            ExecuteFunc = "GMAudio_Set3DPointPreviewAudioID",
            ParaNum = 1,
            ParaNames = {
              "AudioID\239\188\136\231\149\153\231\169\186=\229\133\168\233\131\168\239\188\137"
            },
            DefaultParams = {""}
          },
          {
            Text = "\230\152\190\231\164\186\232\161\176\229\135\143\231\144\131",
            ExecuteFunc = "GMAudio_Toggle3DPointPreviewAttenuation",
            IsCheckBox = true,
            SaveConfig = false,
            ExecOnStart = false,
            InitValue = true,
            IgnoreSavedConfig = true
          },
          {
            Text = "Disabled",
            ExecuteFunc = "GMAudio_Toggle3DPointPreviewDisabled",
            IsCheckBox = true,
            SaveConfig = false,
            ExecOnStart = false,
            InitValue = true,
            IgnoreSavedConfig = true
          },
          {
            Text = "MultiSources",
            ExecuteFunc = "GMAudio_Toggle3DPointPreviewSources",
            IsCheckBox = true,
            SaveConfig = false,
            ExecOnStart = false,
            InitValue = true,
            IgnoreSavedConfig = true
          },
          {
            Text = "MultiDirections",
            ExecuteFunc = "GMAudio_Toggle3DPointPreviewDirections",
            IsCheckBox = true,
            SaveConfig = false,
            ExecOnStart = false,
            InitValue = true,
            IgnoreSavedConfig = true
          }
        }
      },
      {
        Text = "\232\174\190\231\189\174",
        MenuEntryList = {
          {
            Text = "\232\175\166\231\187\134C++ Log(SP.Audio.Full)",
            ExecuteFunc = "GMAudio_ToggleFullLog",
            IsCheckBox = true,
            SaveConfig = false,
            ExecOnStart = false,
            InitValue = false,
            IgnoreSavedConfig = true
          },
          {
            Text = "\233\159\179\233\162\145DebugPanel(3D\229\164\180\233\161\182)",
            ExecuteFunc = "GMAudio_ToggleDebugPanel",
            IsCheckBox = true,
            SaveConfig = true
          },
          {
            Text = "\229\144\175\231\148\168\233\159\179\233\162\145\229\174\158\228\190\139\229\143\175\232\167\134\229\140\150",
            ExecuteFunc = "GMAudio_ToggleAudioInstanceVisualization",
            IsCheckBox = true,
            SaveConfig = true,
            ExecOnStart = true
          },
          {
            Text = "\230\152\190\231\164\186\233\159\179\233\162\145\229\174\158\228\190\139\229\143\175\232\167\134\229\140\150\232\161\176\229\135\143",
            ExecuteFunc = "GMAudio_ToggleAudioInstanceAttenuation",
            IsCheckBox = true,
            SaveConfig = true,
            ExecOnStart = true
          },
          {
            Text = "\230\152\190\231\164\1862D\233\159\179\233\162\145\229\174\158\228\190\139\229\136\151\232\161\168",
            ExecuteFunc = "GMAudio_Toggle2DAudioInstanceList",
            IsCheckBox = true,
            SaveConfig = true,
            ExecOnStart = true
          },
          {
            Text = "\232\174\190\231\189\174\233\159\179\228\185\144\233\159\179\233\135\143",
            ExecuteFunc = "GMAudio_SetMusicVolume",
            ParaNum = 1,
            ParaNames = {"\229\128\188(0-100)"},
            DefaultParams = {100}
          },
          {
            Text = "\232\174\190\231\189\174\232\175\173\233\159\179\233\159\179\233\135\143",
            ExecuteFunc = "GMAudio_SetVoiceVolume",
            ParaNum = 1,
            ParaNames = {"\229\128\188(0-100)"},
            DefaultParams = {100}
          },
          {
            Text = "\232\174\190\231\189\174\233\159\179\230\149\136\233\159\179\233\135\143",
            ExecuteFunc = "GMAudio_SetSFXVolume",
            ParaNum = 1,
            ParaNames = {"\229\128\188(0-100)"},
            DefaultParams = {100}
          },
          {
            Text = "\232\174\190\231\189\174 TickInterval",
            ExecuteFunc = "GMAudio_SetTickInterval",
            ParaNum = 1,
            ParaNames = {
              "Interval(\231\167\146)"
            },
            DefaultParams = {0.1}
          },
          {
            Text = "\229\188\128\229\167\139\230\141\149\232\142\183Wwise\230\151\165\229\191\151",
            ExecuteFunc = "StartProfilerCapture"
          },
          {
            Text = "\229\129\156\230\173\162\230\141\149\232\142\183Wwise\230\151\165\229\191\151",
            ExecuteFunc = "StopProfilerCapture"
          },
          {
            Text = "\230\137\147\229\141\176.prof\232\144\189\231\155\152\232\183\175\229\190\132",
            ExecuteFunc = "GMAudio_ShowProfilerPath"
          }
        }
      }
    }
  }
}
