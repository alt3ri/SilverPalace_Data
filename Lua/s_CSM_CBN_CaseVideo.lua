local s_CSM_CBN_CaseVideo = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_CBN_CaseVideo:OnConstruct()
  self.PendingPerformID = nil
end

function s_CSM_CBN_CaseVideo:OnInitialize()
end

function s_CSM_CBN_CaseVideo:OnUnInitialize()
  self.PendingPerformID = nil
end

function s_CSM_CBN_CaseVideo:SetPendingPerformID(performID)
  self.PendingPerformID = performID
end

function s_CSM_CBN_CaseVideo:ConsumePendingPerformID()
  local id = self.PendingPerformID
  self.PendingPerformID = nil
  return id
end

return s_CSM_CBN_CaseVideo
