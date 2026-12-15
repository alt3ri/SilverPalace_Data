local SM_UT_MultiHoleMask = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_UT_MultiHoleMask.SubModuleConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_MultiHoleMask/SMC_UT_MultiHoleMask"):New()
SM_UT_MultiHoleMask.SystemListConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_MultiHoleMask/SL_UT_MultiHoleMask"):New()

function SM_UT_MultiHoleMask:OnInitialize(MainModuleConfig)
end

function SM_UT_MultiHoleMask:OnUnInitialize()
end

function SM_UT_MultiHoleMask:DoTest()
  self:OpenWidget("UMG_MultiHoleMask_Main")
end

return SM_UT_MultiHoleMask
