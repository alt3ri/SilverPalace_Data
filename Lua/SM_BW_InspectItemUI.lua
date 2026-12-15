local SM_BW_InspectItemUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_BW_InspectItemUI.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_InspectItemUI/SMC_BW_InspectItemUI"):New()
SM_BW_InspectItemUI.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_InspectItemUI/SL_BW_InspectItemUI"):New()

function SM_BW_InspectItemUI:OnInitialize(MainModuleConfig)
end

function SM_BW_InspectItemUI:OnUnInitialize()
end

function SM_BW_InspectItemUI:NeedAutoTickSystem()
  return true
end

return SM_BW_InspectItemUI
