local SM = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM.SubModuleConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_FallViewEntranceTest/SMC_UT_FallViewEntranceTest"):New()
SM.SystemListConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_FallViewEntranceTest/SL_UT_FallViewEntranceTest"):New()

function SM:OnInitialize(MainModuleConfig)
end

function SM:OnUnInitialize()
end

function SM:NeedAutoTickSystem()
  return false
end

function SM:DoTest()
  if UE.LoadClass("/Game/UI/Common/UIBP_P/MainModule_UnitTest/SM_UT_FallViewEntranceTest/UMG_FallViewEntranceTest_Main.UMG_FallViewEntranceTest_Main_C") == nil then
    _SP.Logger.LogError("[FallViewEntranceTest] Main UMG is not built yet; see FallViewEntranceValidation.md")
    return
  end
  self:OpenWidget("UMG_FallViewEntranceTest_Main")
end

return SM
