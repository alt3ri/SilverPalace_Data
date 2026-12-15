local SM_Common_BookDecryption = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_BookDecryption.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_BookDecryption/SMC_Common_BookDecryption"):New()
SM_Common_BookDecryption.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_BookDecryption/SL_Common_BookDecryption"):New()

function SM_Common_BookDecryption:OnConstruct(MainModuleConfig)
end

function SM_Common_BookDecryption:OnInitialize(MainModuleConfig)
end

function SM_Common_BookDecryption:OnSystemFunctionActive(ActiveParamsTbl)
end

function SM_Common_BookDecryption:OnSystemFunctionDeActive(DeActiveParamsTbl)
end

function SM_Common_BookDecryption:OnUnInitialize()
end

function SM_Common_BookDecryption:OnSubModuleActive()
  _SP.WorldStateSystem:OnUISystemStart()
  local FileID = self.MainModule:GetCurrentSwitcherParamTable()
  if not FileID then
    return
  end
  self:StartBookDecryption(FileID)
end

function SM_Common_BookDecryption:OnSubModuleClear()
  _SP.WorldStateSystem:OnUISystemEnd()
end

function SM_Common_BookDecryption:StartBookDecryption(FileID)
  self:GetSubModuleSystem("BookDecryption"):StartBookDecryption(FileID)
end

function SM_Common_BookDecryption:GetOcclusionType(OcclusionID)
  return self:GetSubModuleSystem("BookDecryption"):GetOcclusionType(OcclusionID)
end

function SM_Common_BookDecryption:GetToolInfo(ToolID)
  return self:GetSubModuleSystem("BookDecryption"):GetToolInfo(ToolID)
end

return SM_Common_BookDecryption
