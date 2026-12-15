local s_CSM_BM_MonsterExecuteSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_BM_MonsterExecuteSystem:OnConstruct(waitingList)
end

function s_CSM_BM_MonsterExecuteSystem:OnInitialize(waitingList)
end

function s_CSM_BM_MonsterExecuteSystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_BM_MonsterExecuteSystem:OnActive()
end

function s_CSM_BM_MonsterExecuteSystem:OnClear(waitingList)
end

function s_CSM_BM_MonsterExecuteSystem:OnUnInitialize()
end

function s_CSM_BM_MonsterExecuteSystem:GetExecuteTargetScreenPosition(uid)
  return UE.USPHealthWidgetSystem.GetExecuteTargetScreenPosition_CPP(_SP.GetWorld(), uid)
end

return s_CSM_BM_MonsterExecuteSystem
