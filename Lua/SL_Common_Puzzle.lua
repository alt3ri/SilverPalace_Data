local SL_Common_Puzzle = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_Puzzle.value = {
  {
    SystemName = "PuzzleRuleProcessor",
    SystemPath = "Module/CommonSubModule/SubModule_Puzzle/ModuleSystem/s_Common_PuzzleRuleProcessor"
  },
  {
    SystemName = "PuzzleManager",
    SystemPath = "Module/CommonSubModule/SubModule_Puzzle/ModuleSystem/s_Common_PuzzleManager"
  },
  {
    SystemName = "PuzzleCommonFunc",
    SystemPath = "/Module/CommonSubModule/SubModule_Puzzle/ModuleSystem/s_CSM_P_PuzzleCommonFunc"
  },
  {
    SystemName = "PuzzleDataSystem",
    SystemPath = "Module/CommonSubModule/SubModule_Puzzle/ModuleSystem/s_Common_PuzzleDataSystem"
  },
  {
    SystemName = "PuzzlePostProcess",
    SystemPath = "Module/CommonSubModule/SubModule_Puzzle/ModuleSystem/s_Common_PuzzlePostProcess"
  },
  {
    SystemName = "PuzzleLoadingSystem",
    SystemPath = "Module/CommonSubModule/SubModule_Puzzle/ModuleSystem/s_Common_PuzzleLoadingSystem"
  },
  {
    SystemName = "PuzzleDiagnostics",
    SystemPath = "Module/CommonSubModule/SubModule_Puzzle/ModuleSystem/s_Common_PuzzleDiagnostics"
  }
}
return SL_Common_Puzzle
