local s_CSM_RM_CharacterLockSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_RM_CharacterLockSystem:OnConstruct(waitingList)
end

function s_CSM_RM_CharacterLockSystem:OnInitialize(waitingList)
end

function s_CSM_RM_CharacterLockSystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_RM_CharacterLockSystem:OnActive()
end

function s_CSM_RM_CharacterLockSystem:OnClear(waitingList)
end

function s_CSM_RM_CharacterLockSystem:OnUnInitialize()
end

function s_CSM_RM_CharacterLockSystem:GetLockData()
  return _SP.LockSystem:GetLockData()
end

return s_CSM_RM_CharacterLockSystem
