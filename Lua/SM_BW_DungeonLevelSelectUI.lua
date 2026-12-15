local SM_BW_DungeonLevelSelectUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_BW_DungeonLevelSelectUI.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_DungeonLevelSelectUI/SMC_BW_DungeonLevelSelectUI"):New()
SM_BW_DungeonLevelSelectUI.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_DungeonLevelSelectUI/SL_BW_DungeonLevelSelectUI"):New()

function SM_BW_DungeonLevelSelectUI:OnInitialize(MainModuleConfig)
end

function SM_BW_DungeonLevelSelectUI:OnUnInitialize()
end

function SM_BW_DungeonLevelSelectUI:ExitSystem()
  self.SubSystems.DungeonLevelSelectUI:CloseThisWidget()
end

return SM_BW_DungeonLevelSelectUI
