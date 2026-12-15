local SM_Common_TaskChangeSkin = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_TaskChangeSkin.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_TaskChangeSkin/SMC_Common_TaskChangeSkin"):New()
SM_Common_TaskChangeSkin.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_TaskChangeSkin/SL_Common_TaskChangeSkin"):New()

function SM_Common_TaskChangeSkin:OnConstruct(MainModuleConfig)
end

function SM_Common_TaskChangeSkin:OnInitialize(MainModuleConfig)
end

function SM_Common_TaskChangeSkin:OnUnInitialize()
end

function SM_Common_TaskChangeSkin:NeedAutoTickSystem()
  return true
end

return SM_Common_TaskChangeSkin
