local SM_Common_RealtySystemShopUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_RealtySystemShopUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_RealtySystem/Shop/SMC_Common_RealtySystemShopUI"):New()
SM_Common_RealtySystemShopUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_RealtySystem/Shop/SL_Common_RealtySystemShopUI"):New()

function SM_Common_RealtySystemShopUI:OnInitialize(MainModuleConfig)
end

function SM_Common_RealtySystemShopUI:OnUnInitialize()
end

function SM_Common_RealtySystemShopUI:NeedAutoTickSystem()
  return true
end

return SM_Common_RealtySystemShopUI
