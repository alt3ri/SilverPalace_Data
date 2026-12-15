local ConflictSourceBase = require("Module/CommonSubModule/SubModule_InstanceConflict/ConflictSources/s_Common_IC_ConflictSourceBase")
local AffinityConflictSource = ConflictSourceBase:New()
AffinityConflictSource.DisableCache = true

function AffinityConflictSource:GetNPCType()
  return _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType.AssistantArea
end

function AffinityConflictSource:OnInitialize(arbitrator)
  self._arbitrator = arbitrator
  self._instanceCategoryMap = {}
end

function AffinityConflictSource:OnUnInitialize()
  self._instanceCategoryMap = {}
  self._arbitrator = nil
end

function AffinityConflictSource:GetInstancePriority(instanceID)
  return ConflictSourceBase.Priority.NormalTask
end

function AffinityConflictSource:ResolveCategoryID(instanceID)
  return self._instanceCategoryMap[instanceID]
end

function AffinityConflictSource:RegisterOnPriorityChanged(callback)
end

function AffinityConflictSource:UnregisterOnPriorityChanged(bindID)
end

function AffinityConflictSource:_OnAssistantCreated(instanceID, interactingEntityID)
end

function AffinityConflictSource:_OnAssistantRemoved(instanceID)
  self._instanceCategoryMap[instanceID] = nil
end

function AffinityConflictSource:_OnAssistantSwitched(instanceID, newInteractingEntityID)
  local oldCategoryID = self._instanceCategoryMap[instanceID] or 0
  local newCategoryID = 0
  self._instanceCategoryMap[instanceID] = newCategoryID
  if self._arbitrator ~= nil then
    self._arbitrator:_OnInstanceCategoryChanged(instanceID, oldCategoryID, newCategoryID)
  end
end

function AffinityConflictSource:_ResolveCategoryFromEntityID(interactingEntityID)
  if self._arbitrator == nil then
    return 0
  end
  return self._arbitrator:_ResolveCategoryIDBySystem(interactingEntityID)
end

return AffinityConflictSource
