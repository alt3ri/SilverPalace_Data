local SM_UINT_UIPoolV2Test = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_UINT_UIPoolV2Test.SubModuleConfig = _SP.MakeClass("Module/MainModule_UINavigationTest/SM_UINT_UIPoolV2Test/SMC_UINT_UIPoolV2Test"):New()
SM_UINT_UIPoolV2Test.SystemListConfig = _SP.MakeClass("Module/MainModule_UINavigationTest/SM_UINT_UIPoolV2Test/SL_UINT_UIPoolV2Test"):New()

function SM_UINT_UIPoolV2Test:OnInitialize(MainModuleConfig)
  self:OpenWidget("UMG_UIPollV2Test_Main")
end

function SM_UINT_UIPoolV2Test:OnUnInitialize()
end

return SM_UINT_UIPoolV2Test
