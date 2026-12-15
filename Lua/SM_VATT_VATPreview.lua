local SM_VATT_VATPreview = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_VATT_VATPreview.SubModuleConfig = _SP.MakeClass("Module/MainModule_VATTest/SM_VATT_VATPreview/SMC_VATT_VATPreview"):New()
SM_VATT_VATPreview.SystemListConfig = _SP.MakeClass("Module/MainModule_VATTest/SM_VATT_VATPreview/SL_VATT_VATPreview"):New()

function SM_VATT_VATPreview:OnInitialize(MainModuleConfig)
end

function SM_VATT_VATPreview:OnUnInitialize()
end

function SM_VATT_VATPreview:NeedAutoTickSystem()
  return true
end

return SM_VATT_VATPreview
