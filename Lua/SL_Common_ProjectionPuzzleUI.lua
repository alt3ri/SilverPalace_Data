local SL_Common_ProjectionPuzzleUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_ProjectionPuzzleUI.value = {
  {
    SystemName = "ProjectionPuzzle_Main",
    SystemPath = "/Module/CommonSubModule/SubModule_ProjectionPuzzleUI/ModuleSystem/s_CSM_PPUI_ProjectionPuzzle_Main"
  },
  {
    SystemName = "ProjectionPuzzle_Fight",
    SystemPath = "/Module/CommonSubModule/SubModule_ProjectionPuzzleUI/ModuleSystem/s_CSM_PPUI_ProjectionPuzzle_Fight"
  }
}
return SL_Common_ProjectionPuzzleUI
