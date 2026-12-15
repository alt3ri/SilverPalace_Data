local SM_BW_Detect = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_BW_Detect.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_Detect/SMC_BW_Detect"):New()
SM_BW_Detect.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_Detect/SL_BW_Detect"):New()

function SM_BW_Detect:OnInitialize(MainModuleConfig)
end

function SM_BW_Detect:OnUnInitialize()
end

function SM_BW_Detect:NeedAutoTickSystem()
  return true
end

function SM_BW_Detect:AddGainedClueNodeByCaseID(NodeID)
  self.SubSystems.Detect:AddGainedClueNodeByCaseID(NodeID)
end

return SM_BW_Detect
