local SM_PT_PuzzleTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_PT_PuzzleTest.SubModuleConfig = _SP.MakeClass("Module/MainModule_PuzzleTest/SM_PT_PuzzleTest/SMC_PT_PuzzleTest"):New()
SM_PT_PuzzleTest.SystemListConfig = _SP.MakeClass("Module/MainModule_PuzzleTest/SM_PT_PuzzleTest/SL_PT_PuzzleTest"):New()

function SM_PT_PuzzleTest:OnConstruct(MainModuleConfig)
end

function SM_PT_PuzzleTest:OnInitialize(MainModuleConfig)
end

function SM_PT_PuzzleTest:OnUnInitialize()
end

return SM_PT_PuzzleTest
