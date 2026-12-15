local SMC_Common_FightTestSpawnMonster = {}
local CommonDefine = require("Global/Common/CommonDefine")
local ModuleType = CommonDefine.ModuleType
SMC_Common_FightTestSpawnMonster.WidgetPanelList = {}
SMC_Common_FightTestSpawnMonster.SpawnPointClass = "/Game/Maps/WP/PeerageDistrict/SpawnPoint_WP_FightTest.SpawnPoint_WP_FightTest_C"
SMC_Common_FightTestSpawnMonster.SpawnLocation = {
  [ModuleType.WP_FightTest] = _SP.BaseType.FVector:new(-35039, 40707, 1187)
}
return SMC_Common_FightTestSpawnMonster
