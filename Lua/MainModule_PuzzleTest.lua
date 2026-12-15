local MainModule_PuzzleTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleBase)
MainModule_PuzzleTest.MainModuleConfig = _SP.MakeClass("Module/MainModule_PuzzleTest/MainModuleConfig_PuzzleTest"):New()
MainModule_PuzzleTest.SubModuleListConfig = _SP.MakeClass("Module/MainModule_PuzzleTest/SubModuleList_PuzzleTest"):New()

function MainModule_PuzzleTest:OnConstruct()
  self.Timer = 5
end

function MainModule_PuzzleTest:OnInitialize()
end

function MainModule_PuzzleTest:GetDefaultInitializeSubModuleGroup(...)
  return {"CommonUI"}
end

return MainModule_PuzzleTest
