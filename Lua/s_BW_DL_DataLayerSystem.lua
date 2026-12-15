local s_BW_DL_DataLayerSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_DL_DataLayerSystem:OnConstruct()
  local cppSystem = self:GetCppSystem()
  if not cppSystem then
    _SP.Logger.LogError("s_BW_DL_DataLayerSystem", "Failed to get USPDataLayerSystem")
    return
  end
  self.groupTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_DataLayerGroup)
  if not self.groupTable then
    _SP.Logger.LogCfgError("C_DataLayerGroup", nil, nil, "s_BW_DL_DataLayerSystem C_DataLayerGroup table not found")
    return
  end
  local groupPaths = UE.TMap(UE.int32, UE.FString)
  local count = 0
  for _, row in pairs(self.groupTable) do
    if row.GroupAssetPath and row.GroupAssetPath ~= "" and row.ID then
      groupPaths:Add(row.ID, row.GroupAssetPath)
      count = count + 1
    end
  end
  if count > 0 then
    cppSystem:LoadDataLayerGroups(groupPaths, false)
    _SP.Logger.Log("s_BW_DL_DataLayerSystem", "LoadDataLayerGroups called with %d groups", count)
  end
  for _, row in pairs(self.groupTable) do
    if row.ID ~= nil then
      if row.bActive == true then
        cppSystem:SetDataLayerGroupState(row.ID, UE.EDataLayerRuntimeState.Activated, true)
      else
        cppSystem:SetDataLayerGroupState(row.ID, UE.EDataLayerRuntimeState.Unloaded, true)
      end
    end
  end
end

function s_BW_DL_DataLayerSystem:OnInitialize()
end

function s_BW_DL_DataLayerSystem:OnUnInitialize()
end

function s_BW_DL_DataLayerSystem:GetCppSystem()
  local GameSystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  if nil == GameSystemManager then
    _SP.Logger.Log("s_BW_DL_DataLayerSystem:GetCppSystem GameSystemManager is nil")
    return nil
  end
  local DataLayerSystem = GameSystemManager:GetGameSystem(UE.USPDataLayerSystem.StaticClass())
  if nil == DataLayerSystem then
    _SP.Logger.Log("s_BW_DL_DataLayerSystem:GetCppSystem USPDataLayerSystem is nil")
    return nil
  end
  return DataLayerSystem
end

function s_BW_DL_DataLayerSystem:ActivateGroup(GroupID)
  local cppSystem = self:GetCppSystem()
  if not cppSystem then
    _SP.Logger.LogError("s_BW_DL_DataLayerSystem", "CppSystem is nil")
    return false
  end
  if not cppSystem:IsGroupDataLoaded() then
    _SP.Logger.LogWarning("s_BW_DL_DataLayerSystem", "Group data not loaded yet")
    return false
  end
  return cppSystem:SetDataLayerGroupState(GroupID, UE.EDataLayerRuntimeState.Activated, true)
end

function s_BW_DL_DataLayerSystem:DeactivateGroup(GroupID)
  local cppSystem = self:GetCppSystem()
  if not cppSystem then
    _SP.Logger.LogError("s_BW_DL_DataLayerSystem", "CppSystem is nil")
    return false
  end
  if not cppSystem:IsGroupDataLoaded() then
    _SP.Logger.LogWarning("s_BW_DL_DataLayerSystem", "Group data not loaded yet")
    return false
  end
  return cppSystem:SetDataLayerGroupState(GroupID, UE.EDataLayerRuntimeState.Unloaded, true)
end

function s_BW_DL_DataLayerSystem:GetGroupState(GroupID)
  local cppSystem = self:GetCppSystem()
  if not cppSystem then
    return UE.EDataLayerRuntimeState.Unloaded
  end
  return cppSystem:GetDataLayerGroupState(GroupID)
end

function s_BW_DL_DataLayerSystem:IsGroupDataReady()
  local cppSystem = self:GetCppSystem()
  if not cppSystem then
    return false
  end
  return cppSystem:IsGroupDataLoaded()
end

return s_BW_DL_DataLayerSystem
