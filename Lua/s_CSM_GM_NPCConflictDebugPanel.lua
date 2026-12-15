local s_CSM_GM_NPCConflictDebugPanel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GM_NPCConflictDebugPanel:OnConstruct()
  self.AutoRefreshEnabled = false
  self.QueryType = "InstanceID"
  self.QueryID = 0
end

function s_CSM_GM_NPCConflictDebugPanel:OnInitialize()
  self.InstanceConflictModule = _SP.ModuleManager.CurrentModule:GetSubModule("InstanceConflict")
  if self.InstanceConflictModule == nil then
    _SP.Logger.LogWarn("s_CSM_GM_NPCConflictDebugPanel:OnInitialize, InstanceConflict module not found")
    return
  end
  self.InstanceID = 0
  self.InteractingEntityID = 0
  self.InteractingActorTypeID = 0
  self.PlotActorID = 0
  self.InstanceIDInput = {
    type = "input",
    hinttext = "InstanceID",
    width = 500
  }
  self.EntityIDInput = {
    type = "input",
    hinttext = "InteractingEntityID",
    width = 500
  }
  self.ActorTypeInput = {
    type = "input",
    hinttext = "InteractingActorTypeID",
    width = 500
  }
  self.PlotActorInput = {
    type = "input",
    hinttext = "PlotActorID",
    width = 500
  }
  self.RealtimeToggle = {
    type = "checkbox",
    text = "RealtimeRefresh",
    value = false
  }
  self:RefreshDebugInfoText("NPCConflict debug panel ready")
end

function s_CSM_GM_NPCConflictDebugPanel:OnUnInitialize()
  self.InstanceConflictModule = nil
end

function s_CSM_GM_NPCConflictDebugPanel:OnCoreTick(DeltaTime)
  if self.InstanceConflictModule == nil then
    return
  end
  if self.AutoRefreshEnabled ~= true then
    return
  end
  self:OnRefreshAll()
end

function s_CSM_GM_NPCConflictDebugPanel:OnQueryByInstanceID(instanceIDStr)
  self.QueryType = "InstanceID"
  self.QueryID = math.floor(tonumber(instanceIDStr) or 0)
  self:RefreshQueryText()
end

function s_CSM_GM_NPCConflictDebugPanel:OnQueryByEntityID(entityIDStr)
  self.QueryType = "InteractingEntityID"
  self.QueryID = math.floor(tonumber(entityIDStr) or 0)
  self:RefreshQueryText()
end

function s_CSM_GM_NPCConflictDebugPanel:OnQueryByActorTypeID(actorTypeIDStr)
  self.QueryType = "InteractingActorTypeID"
  self.QueryID = math.floor(tonumber(actorTypeIDStr) or 0)
  self:RefreshQueryText()
end

function s_CSM_GM_NPCConflictDebugPanel:OnQueryByPlotActorID(plotActorIDStr)
  self.QueryType = "PlotActorID"
  self.QueryID = math.floor(tonumber(plotActorIDStr) or 0)
  self:RefreshQueryText()
end

function s_CSM_GM_NPCConflictDebugPanel:OnRefreshAll()
  if self.InstanceConflictModule == nil then
    return
  end
  local info = self.InstanceConflictModule:GetOccupancyDebugInfo()
  self:RefreshDebugInfoText(self:FormatOccupancyDebugInfo(info))
end

function s_CSM_GM_NPCConflictDebugPanel:OnRealtimeRefreshChanged(bEnabled)
  self.AutoRefreshEnabled = true == bEnabled
  if self.AutoRefreshEnabled then
    self:OnRefreshAll()
  end
end

function s_CSM_GM_NPCConflictDebugPanel:RefreshQueryText()
  if self.InstanceConflictModule == nil then
    return
  end
  local info = self.InstanceConflictModule:DebugResolveCategory(self.QueryType, self.QueryID)
  self:RefreshDebugInfoText(self:FormatResolveDebugInfo(info))
end

function s_CSM_GM_NPCConflictDebugPanel:FormatResolveDebugInfo(info)
  local lines = {}
  table.insert(lines, string.format("QueryType=%s", tostring(info.queryType)))
  table.insert(lines, string.format("QueryID=%s", tostring(info.queryID)))
  table.insert(lines, string.format("OK=%s", tostring(info.ok)))
  table.insert(lines, string.format("Reason=%s", tostring(info.reason)))
  table.insert(lines, string.format("InstanceID=%s", tostring(info.instanceID)))
  table.insert(lines, string.format("InteractingEntityID=%s", tostring(info.interactingEntityID)))
  table.insert(lines, string.format("InteractingActorTypeID=%s", tostring(info.interactingActorTypeID)))
  table.insert(lines, string.format("PlotActorID=%s", tostring(info.plotActorID)))
  table.insert(lines, string.format("CategoryID=%s", tostring(info.categoryID)))
  table.insert(lines, string.format("NPCType=%s", tostring(info.npcType)))
  table.insert(lines, string.format("UpstreamState=%s", tostring(info.upstreamState)))
  table.insert(lines, string.format("EffectivePriority=%s", tostring(info.effectivePriority)))
  table.insert(lines, string.format("HoldOnEnd=%s", tostring(info.holdOnEnd)))
  if info.taskInfo ~= nil then
    table.insert(lines, string.format("TaskID=%s", tostring(info.taskInfo.taskID)))
    table.insert(lines, string.format("TaskType=%s", tostring(info.taskInfo.taskType)))
    table.insert(lines, string.format("Index=%s", tostring(info.taskInfo.index)))
    table.insert(lines, string.format("TemplateID=%s", tostring(info.taskInfo.templateID)))
    table.insert(lines, string.format("SystemType=%s", tostring(info.taskInfo.systemType)))
  else
    table.insert(lines, "TaskInfo=nil")
  end
  return table.concat(lines, "\n")
end

function s_CSM_GM_NPCConflictDebugPanel:FormatOccupancyDebugInfo(info)
  local lines = {}
  table.insert(lines, "=== TaskOccupancy ===")
  for _, category in ipairs(info.categories or {}) do
    table.insert(lines, string.format("[Category] %s", tostring(category.categoryID)))
    if category.active ~= nil then
      self:_AppendInstanceSnapshot(lines, "  Active:", category.active)
    end
    if nil ~= category.suppressed then
      for _, item in ipairs(category.suppressed) do
        self:_AppendInstanceSnapshot(lines, "  UnActive:", item)
      end
    end
  end
  table.insert(lines, "=== TrackedTaskOccupancy ===")
  for _, item in ipairs(info.trackedTaskVirtualOccupancy or {}) do
    table.insert(lines, string.format("TrackedTaskID=%s", tostring(item.taskID)))
    self:_AppendInstanceSnapshot(lines, "  TrackedTask", item)
  end
  table.insert(lines, "=== ExternalOccupancy ===")
  for _, item in ipairs(info.external or {}) do
    self:_AppendExternalInstanceSnapshot(lines, "  External", item)
  end
  if nil ~= next(info.holdOnEnd) then
    table.insert(lines, "=== HoldOnEnd ===")
  end
  for _, item in ipairs(info.holdOnEnd or {}) do
    self:_AppendInstanceSnapshot(lines, "  HoldOnEnd", item)
    table.insert(lines, string.format("    MarkedTime=%s", tostring(item.markedTime)))
  end
  if nil ~= info.warnings and #info.warnings > 0 then
    table.insert(lines, "=== Warnings ===")
    for _, warn in ipairs(info.warnings) do
      table.insert(lines, "  " .. tostring(warn))
    end
  end
  return table.concat(lines, "\n")
end

function s_CSM_GM_NPCConflictDebugPanel:_AppendInstanceSnapshot(lines, prefix, item)
  table.insert(lines, prefix)
  table.insert(lines, string.format("    InstanceID=%s", tostring(item.instanceID)))
  table.insert(lines, string.format("    CategoryID=%s", tostring(item.categoryID)))
  table.insert(lines, string.format("    InteractingID=%s", tostring(item.interactingEntityID)))
  table.insert(lines, string.format("    PlotActorID=%s", tostring(item.plotActorID)))
  table.insert(lines, string.format("    Priority=%s", tostring(item.effectivePriority)))
  table.insert(lines, string.format("    HoldOnEnd=%s", tostring(item.holdOnEnd)))
  table.insert(lines, string.format("    TaskID=%s", tostring(item.taskInfo and item.taskInfo.taskID or nil)))
  table.insert(lines, string.format("    TaskType=%s", tostring(item.taskInfo and item.taskInfo.taskType or nil)))
  table.insert(lines, string.format("    TaskIndex=%s", tostring(item.taskInfo and item.taskInfo.index or nil)))
  table.insert(lines, string.format("    TaskTemplateID=%s", tostring(item.taskInfo and item.taskInfo.templateID or nil)))
end

function s_CSM_GM_NPCConflictDebugPanel:_AppendExternalInstanceSnapshot(lines, prefix, item)
  table.insert(lines, prefix)
  table.insert(lines, string.format("    InstanceID=%s", tostring(item.interactingID)))
  table.insert(lines, string.format("    CategoryID=%s", tostring(item.categoryID)))
  table.insert(lines, string.format("    InteractingActorID=%s", tostring(item.interactingActorTypeID)))
  table.insert(lines, string.format("    PlotActorID=%s", tostring(item.plotActorID)))
  table.insert(lines, string.format("    System=%s", tostring(item.systemName)))
  table.insert(lines, string.format("    Priority=%s", tostring(item.priority)))
end

function s_CSM_GM_NPCConflictDebugPanel:RefreshDebugInfoText(debugInfo)
end

return s_CSM_GM_NPCConflictDebugPanel
