local SM_Common_Element = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_Element.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Element/SMC_Common_Element"):New()
SM_Common_Element.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Element/SL_Common_Element"):New()

function SM_Common_Element:OnInitialize(MainModuleConfig)
end

function SM_Common_Element:OnUnInitialize()
end

function SM_Common_Element:GetElementManager()
  return self:GetSubModuleSystem("ElementManager")
end

return SM_Common_Element
