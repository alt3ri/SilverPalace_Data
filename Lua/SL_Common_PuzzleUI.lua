local SL_Common_PuzzleUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_PuzzleUI.value = {
  {
    SystemName = "PuzzleUIMain",
    SystemPath = "/Module/CommonSubModule/SubModule_PuzzleUI/ModuleSystem/s_CSM_PUI_PuzzleUIMain"
  },
  {
    SystemName = "PuzzleCountdown",
    SystemPath = "/Module/CommonSubModule/SubModule_PuzzleUI/ModuleSystem/s_CSM_PUI_PuzzleCountdown"
  },
  {
    SystemName = "PuzzleHint",
    SystemPath = "/Module/CommonSubModule/SubModule_PuzzleUI/ModuleSystem/s_CSM_PUI_PuzzleHint"
  }
}
return SL_Common_PuzzleUI
