local SM_Common_POVUIKit = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_POVUIKit.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_POVUIKit/SMC_Common_POVUIKit"):New()
SM_Common_POVUIKit.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_POVUIKit/SL_Common_POVUIKit"):New()

function SM_Common_POVUIKit:OnInitialize(MainModuleConfig)
end

function SM_Common_POVUIKit:OnUnInitialize()
end

return SM_Common_POVUIKit
