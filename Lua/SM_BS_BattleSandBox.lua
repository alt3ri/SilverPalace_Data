local SM_BS_BattleSandBox = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BS_BattleSandBox.SubModuleConfig = _SP.MakeClass("Module/MainModule_BattleSandbox/SM_BS_BattleSandBox/SMC_BS_BattleSandBox"):New()
SM_BS_BattleSandBox.SystemListConfig = _SP.MakeClass("Module/MainModule_BattleSandbox/SM_BS_BattleSandBox/SL_BS_BattleSandBox"):New()

function SM_BS_BattleSandBox:OnInitialize(MainModuleConfig)
end

function SM_BS_BattleSandBox:OnUnInitialize()
end

return SM_BS_BattleSandBox
