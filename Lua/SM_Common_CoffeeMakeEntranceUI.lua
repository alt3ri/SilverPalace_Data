local SM_Common_CoffeeMakeEntranceUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_CoffeeMakeEntranceUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_CoffeeMakeEntranceUI/SMC_Common_CoffeeMakeEntranceUI"):New()
SM_Common_CoffeeMakeEntranceUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_CoffeeMakeEntranceUI/SL_Common_CoffeeMakeEntranceUI"):New()

function SM_Common_CoffeeMakeEntranceUI:OnConstruct(MainModuleConfig)
end

function SM_Common_CoffeeMakeEntranceUI:OnInitialize(MainModuleConfig)
end

function SM_Common_CoffeeMakeEntranceUI:OnUnInitialize()
end

return SM_Common_CoffeeMakeEntranceUI
