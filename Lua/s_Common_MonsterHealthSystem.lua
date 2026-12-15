local s_Common_MonsterHealthSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_Common_MonsterHealthSystem:OnConstruct()
  self.CachedAllSpawnedMonsters = {}
end

function s_Common_MonsterHealthSystem:Register(MonsterUniqueID)
  if not MonsterUniqueID then
    return
  end
  self.CachedAllSpawnedMonsters[MonsterUniqueID] = self:GetHealthWidgetData_CPP(MonsterUniqueID)
end

function s_Common_MonsterHealthSystem:UnRegister(MonsterUniqueID)
  if not MonsterUniqueID then
    return
  end
  self.CachedAllSpawnedMonsters[MonsterUniqueID] = nil
end

function s_Common_MonsterHealthSystem:GetHealthWidgetData_CPP(MonsterUniqueID)
  return UE.USPHealthWidgetSystem.GetHealthWidgetData_CPP(_SP.GetWorld(), MonsterUniqueID)
end

function s_Common_MonsterHealthSystem:GetHealthWidgetData(MonsterUniqueID)
  if not self.CachedAllSpawnedMonsters then
    return nil
  end
  return self.CachedAllSpawnedMonsters[MonsterUniqueID]
end

function s_Common_MonsterHealthSystem:OnUnInitialize()
  if self.CachedAllSpawnedMonsters then
    for MonsterUniqueID in pairs(self.CachedAllSpawnedMonsters) do
      self.CachedAllSpawnedMonsters[MonsterUniqueID] = nil
    end
    self.CachedAllSpawnedMonsters = nil
  end
end

return s_Common_MonsterHealthSystem
