local GDevSetting = {}
GDevSetting.DebugWithHook = false
GDevSetting.DebugHost = "127.0.0.1"
GDevSetting.DebugPort = 8828
GDevSetting.AutoBreakPointOnError = true
GDevSetting.LuaPanda = nil
GDevSetting.StepFilter = {
  FileSuffix = "GlobalFunction.lua",
  StepInIgnore = {"__index", "__newindex"},
  StepOverIgnore = {"__index", "__newindex"},
  ForceLuaHook = true
}
local DebugFlag = false
if _SP.IsEditor then
  DebugFlag = UE.UUnLuaEditorFunctionLibrary.IsDebugEnable()
elseif not _SP.IsShipping then
  DebugFlag = UE.UUnLuaFunctionLibrary.IsDebugEnable()
end

local function ApplyLuaPandaStepFilter()
  if GDevSetting.LuaPanda ~= nil and type(GDevSetting.LuaPanda.setStepFilter) == "function" then
    GDevSetting.LuaPanda.setStepFilter(GDevSetting.StepFilter)
  end
end

function GDevSetting:initDebugger()
  _SP.Logger.LogFormat("LuaPanda: Init LuaPanda Now.")
  _SP.Logger.LogFormat("GDevSetting.LuaPanda == nil is %s", tostring(GDevSetting.LuaPanda == nil))
  if GDevSetting.LuaPanda == nil then
    local function errorfun(errorinfo)
      print("LuaPanda: DebugWithHook is true but LuaPanda can not be required !!!")
    end
    
    local res, LuaPanda = xpcall(require, errorfun, "LuaPanda")
    if res then
      GDevSetting.LuaPanda = LuaPanda
      _SP.Logger.LogFormat("LuaPanda: Init LuaPanda succesed.")
    end
  else
    _SP.Logger.LogFormat("LuaPanda: Is Already Running.")
  end
  ApplyLuaPandaStepFilter()
end

function GDevSetting:StopDebug()
  _SP.Logger.LogFormat("LuaPanda: Stop Attach to Debug Host.")
  GDevSetting:initDebugger()
  GDevSetting.LuaPanda.stopAttach()
end

function GDevSetting:EnableDebugger()
  local info = debug.getinfo(1)
  if nil == info or info.source == "=?" then
    _SP.Logger.LogFormat("LuaPanda: Lua bytecode is not support remote debug, Please use 'luac -o filename.lua' [without -r option] to compile lua code.")
    return
  end
  GDevSetting:initDebugger()
  _SP.Logger.LogFormat("LuaPanda: GDevSetting Start With DebugWithHook")
  _SP.Logger.LogFormat("LuaPanda: LuaPanda Start DebugHost : " .. tostring(GDevSetting.DebugHost) .. " DebugPort : " .. tostring(GDevSetting.DebugPort))
  if nil ~= GDevSetting.LuaPanda then
    GDevSetting.LuaPanda.start(GDevSetting.DebugHost, GDevSetting.DebugPort)
  end
end

function GDevSetting:SwitchDebugHost(DebugHost, DebugPort)
  if GDevSetting.DebugWithHook then
    GDevSetting:initDebugger()
    GDevSetting.DebugHost = DebugHost or "127.0.0.1"
    GDevSetting.DebugPort = DebugPort or 8828
    GDevSetting.LuaPanda.reopenAttachMode()
    GDevSetting:EnableDebugger()
  else
    _SP.Logger.LogFormat("LuaPanda: DebugWithHook is %s, cannot start remote debug.", tostring(GDevSetting.DebugWithHook))
  end
end

function GDevSetting:BP()
  if GDevSetting.LuaPanda ~= nil then
    GDevSetting.LuaPanda.BP()
  end
end

function GDevSetting:checkHasBreakpoint(fileName)
  if GDevSetting.LuaPanda ~= nil then
    GDevSetting.LuaPanda.checkHasBreakpoint(fileName)
  end
end

GDevSetting.DebugWithHook = DebugFlag
if GDevSetting.DebugWithHook then
  GDevSetting:EnableDebugger()
end
local CommonDefine = require("Global/Common/CommonDefine")
local ModuleType = CommonDefine.ModuleType
GDevSetting.LevelModuleTypeConfig = {
  StartUpLevelDev = ModuleType.Splash,
  FightTest = ModuleType.BattleTest,
  ElementOctreeTest = ModuleType.BattleTest,
  TourTest = ModuleType.BigWorld,
  TourTest_RC = ModuleType.RaceCharacterUnitTest,
  LevelMetrics = ModuleType.BigWorld,
  Gym_Battle_Complex = ModuleType.MonsterTraining,
  Gym_Battle_P = ModuleType.MonsterTraining,
  Gym_Battle_PostprocessTest_P = ModuleType.MonsterTraining,
  Gym_Tour_P = ModuleType.BigWorld,
  Dun_Crematorium01_P = ModuleType.BattleTest,
  ["99999012"] = ModuleType.BattleTest,
  ["99999013"] = ModuleType.BattleTest,
  ["99999014"] = ModuleType.BattleTest,
  ["99999015"] = ModuleType.BattleTest,
  ["99999016"] = ModuleType.BattleTest,
  ["99999017"] = ModuleType.BattleTest,
  ["99999018"] = ModuleType.BattleTest,
  ["99999019"] = ModuleType.BattleTest,
  Gym_Battle_LA_P = ModuleType.BattleTest,
  NewBeeGuide_LA_P = ModuleType.BattleTest,
  BossFXTest = ModuleType.BossWarTest,
  CommA = ModuleType.BattleTest,
  PD_BLDN_Archway_A = ModuleType.BattleTest,
  HighTowerA = ModuleType.BattleTest,
  PD_BLDN_Corridor = ModuleType.BattleTest,
  PD_Foundation_Stone_A = ModuleType.BattleTest,
  QuestMain_P = ModuleType.BigWorld,
  VersionTest = ModuleType.BattleTest,
  LookDev_Env_P = ModuleType.BigWorld,
  AshleyFinalTest = ModuleType.BattleTest,
  DefenseTest = ModuleType.BattleTest,
  CityFightTest = ModuleType.BattleTest,
  Gratia3CTest = ModuleType.BattleTest,
  MapRunningTestMainLevel = ModuleType.BattleTest,
  SummonTest = ModuleType.BattleTest,
  Y1Q3AttributeTest = ModuleType.BattleTest,
  dun_crematorium01_PV1_0 = ModuleType.BattleTest,
  PuzzleTest = ModuleType.PuzzleTest,
  PortalTest = ModuleType.PortalTest,
  MindPalace_P = ModuleType.MindPalace,
  CommC = ModuleType.BigWorld,
  TheCornerClinic = ModuleType.BigWorld,
  PH_LookDev = ModuleType.BigWorld,
  SP_OW_Main_ChaosCollisionTest = ModuleType.BigWorld,
  MindPalaceFinal_P = ModuleType.MindPalace,
  MonsterRush_P = ModuleType.BigWorld,
  NewBeeGuide_P1 = ModuleType.BigWorld,
  SystemTest01_P = ModuleType.BigWorld,
  SystemTest02_P = ModuleType.BigWorld,
  SystemTest03_P = ModuleType.BigWorld,
  SP_OW_Main = ModuleType.BigWorld,
  SP_OW_Main2 = ModuleType.BigWorld,
  CommB = ModuleType.BigWorld,
  InteractingObjectTest = ModuleType.InteractingObjectTest,
  LookDev_Env_P_ChaosCollisionTest = ModuleType.BigWorld,
  Dun_HomeDecoraionM_01_P = ModuleType.HomeDecorate,
  Dun_HomeDecoraionS_01_P = ModuleType.HomeDecorate,
  Dun_HomeDecoraionS_02_P = ModuleType.HomeDecorate,
  BossMovementTest = ModuleType.BattleTest,
  Munin3CTest = ModuleType.BigWorld,
  PD_P = ModuleType.BigWorld,
  BossBattleTestLevel = ModuleType.BossWarTest,
  NPCFlowTest = ModuleType.NPCFlow,
  PlotUnitTest = ModuleType.PlotActorUnitTest,
  SnowballTest = ModuleType.SnowballTest,
  TrackableTest = ModuleType.TrackableTest,
  MuninBattleTest = ModuleType.BattleTest,
  Gacha_P = ModuleType.BigWorld,
  GachaTest_P = ModuleType.BigWorld,
  CameraCurveEditorLevel = ModuleType.BigWorld,
  LevelSequenceUnitTest = ModuleType.SequenceUnitTest,
  WindTestLevel = ModuleType.BattleTest,
  TestLevel = ModuleType.UnitTest,
  ScenarioPreview = ModuleType.DialoguePreview,
  DestructableObjectTest = ModuleType.DestructableObject,
  UINavigationTest = ModuleType.UINavigationTest,
  IC_BalatroGame_P = ModuleType.CasinoBalatro,
  GuideUnitTestLevel = ModuleType.GuideUnitTest,
  Dun_MindPalace_Abyss_P = ModuleType.DungeonsEnvTest,
  Dun_MindPalace_Abyss_Test_Env = ModuleType.DungeonsEnvTest,
  Dun_Airship_BattleTest = ModuleType.BossWarTest,
  VATSystemTest = ModuleType.VATTest,
  CreateRoleTestLevel = ModuleType.CreateRoleTest,
  PlayerTutorialTest = ModuleType.PlayerTutorialTest,
  CombatTutorialTest = ModuleType.PlayerTutorialTest,
  Gym_Battle_DungeonTest = ModuleType.DungeonTest,
  DScenarioTest = ModuleType.DScenarioTest,
  ShootingTest = ModuleType.BattleTest,
  TrainTest = ModuleType.BattleTest,
  LI_PD_BishopBOSS_Stage2 = ModuleType.CommonBattleTest
}
return GDevSetting
