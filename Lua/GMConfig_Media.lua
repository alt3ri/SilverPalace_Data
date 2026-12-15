return {
  {
    Text = "\232\167\134\233\162\145",
    SubMenuList = {
      {
        Text = "\230\146\173\230\148\190",
        MenuEntryList = {
          {
            Text = "\230\146\173\230\148\190\230\140\135\229\174\154\232\167\134\233\162\145",
            ExecuteFunc = "GMMedia_PlayPath",
            ParaNum = 2,
            ParaNames = {
              "\232\167\134\233\162\145\232\183\175\229\190\132",
              "\229\190\170\231\142\175(0/1)"
            },
            DefaultParams = {
              "Clue/Main/1006/Clue_1006100",
              "1"
            },
            SaveConfig = false,
            AutoClose = true
          },
          {
            Text = "\229\129\156\230\173\162\229\185\182\233\135\138\230\148\190\232\167\134\233\162\145",
            ExecuteFunc = "GMMedia_StopPlayback",
            SaveConfig = false,
            AutoClose = true
          },
          {
            Text = "\230\168\161\230\139\159\229\141\129\232\191\158\228\184\137\230\174\181\232\167\134\233\162\145",
            ExecuteFunc = "GMMedia_PlayTenPullSequence",
            ParaNum = 1,
            ParaNames = {
              "\230\156\128\233\171\152\231\168\128\230\156\137\229\186\166(3/4/5)"
            },
            DefaultParams = {"5"},
            SaveConfig = false,
            AutoClose = true
          },
          {
            Text = "\230\137\147\229\141\176\230\146\173\230\148\190\231\138\182\230\128\129",
            ExecuteFunc = "GMMedia_DumpPlaybackState",
            SaveConfig = false,
            AutoClose = false
          }
        }
      }
    }
  }
}
