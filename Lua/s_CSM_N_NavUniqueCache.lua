local s_CSM_N_NavUniqueCache = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_N_NavUniqueCache:OnConstruct()
  self.UniqueIDCounter = 1001
  self.UniqueIDCache = {}
  if _SP.DataManager.DataEnumTypeConfig.NavType then
    for _, NavType in pairs(_SP.DataManager.DataEnumTypeConfig.NavType) do
      self.UniqueIDCache[NavType] = {}
    end
  end
end

function s_CSM_N_NavUniqueCache:OnInitialize()
end

function s_CSM_N_NavUniqueCache:OnUnInitialize()
end

function s_CSM_N_NavUniqueCache:GetUniqueID(NavType, NavID)
  if not self.UniqueIDCache[NavType] then
    self.UniqueIDCache[NavType] = {}
    _SP.Logger.LogWarn("s_CSM_N_NavUniqueCache:GetUniqueID, NavType not found, NavType: %q", NavType)
  end
  if not self.UniqueIDCache[NavType][NavID] then
    self.UniqueIDCache[NavType][NavID] = self.UniqueIDCounter
    self.UniqueIDCounter = self.UniqueIDCounter + 1
  end
  return self.UniqueIDCache[NavType][NavID]
end

return s_CSM_N_NavUniqueCache
