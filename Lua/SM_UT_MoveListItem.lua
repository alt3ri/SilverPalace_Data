local SM_UT_MoveListItem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_UT_MoveListItem.SubModuleConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_MoveListItem/SMC_UT_MoveListItem"):New()
SM_UT_MoveListItem.SystemListConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_MoveListItem/SL_UT_MoveListItem"):New()

function SM_UT_MoveListItem:OnConstruct(MainModuleConfig)
end

function SM_UT_MoveListItem:OnInitialize(MainModuleConfig)
end

function SM_UT_MoveListItem:OnUnInitialize()
end

function SM_UT_MoveListItem:DoTest()
  self:OpenWidget("TestJoker")
end

return SM_UT_MoveListItem
