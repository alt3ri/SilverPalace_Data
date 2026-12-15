local SM_CR_CreateRoleUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_CR_CreateRoleUI.SubModuleConfig = _SP.MakeClass("Module/MainModule_CreateRole/SM_CR_CreateRoleUI/SMC_CR_CreateRoleUI"):New()
SM_CR_CreateRoleUI.SystemListConfig = _SP.MakeClass("Module/MainModule_CreateRole/SM_CR_CreateRoleUI/SL_CR_CreateRoleUI"):New()

function SM_CR_CreateRoleUI:OnConstruct(MainModuleConfig)
end

function SM_CR_CreateRoleUI:OnInitialize(MainModuleConfig)
end

function SM_CR_CreateRoleUI:OnUnInitialize()
end

function SM_CR_CreateRoleUI:MakeWarnText(text)
  return "*" .. (text or "")
end

function SM_CR_CreateRoleUI:MakeWarnTrans(trans_index)
  return self:MakeWarnText(_SP.MultiLanguageManager:GetLanguageTransData(trans_index))
end

return SM_CR_CreateRoleUI
