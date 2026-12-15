local SM_TestMain = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_TestMain.SubModuleConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_TestMain/SMC_TestMain"):New()
SM_TestMain.SystemListConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_TestMain/SL_TestMain"):New()

function SM_TestMain:OnInitialize(MainModuleConfig)
end

function SM_TestMain:NeedAutoTickSystem()
  return false
end

return SM_TestMain
