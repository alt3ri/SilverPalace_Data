local FilterImplBaseTemplate = require("Module/CommonSubModule/SubModule_InstanceSystem/ModuleSystem/Filter/lt_Common_FilterImplementBase")
local TaskSystemConfig = require("Module/CommonSubModule/SubModule_TaskSystem/SMC_Common_TaskSystem")
local lt_Common_FilterImpl_FunctionalNPCByTask = _SP.LuaClass(FilterImplBaseTemplate)

function lt_Common_FilterImpl_FunctionalNPCByTask:OnConstruct(FilterSystem)
  self.Super.OnConstruct(self)
  self.FilterSystem = FilterSystem
  self.TaskBlocks = {}
  self.InstanceFiltersTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_InstanceFilters)
  self.SystemType = _SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType.InstanceFilter
end

function lt_Common_FilterImpl_FunctionalNPCByTask:OnInit()
  local TaskInfoSystem = self:_GetTaskInfoSystem()
  if nil == TaskInfoSystem then
    _SP.Logger.LogWarn("lt_Common_FilterImpl_FunctionalNPCByTask:OnInit TaskInfoSystem is nil")
    return
  end
  self.OnTaskPersistentCreateBindID = TaskInfoSystem.MultiCastDelegate_OnTaskPersistentCreate:Register(self, self.OnTaskPersistentCreate)
  self.OnTaskPersistentDestroyBindID = TaskInfoSystem.MultiCastDelegate_OnTaskPersistentDestroy:Register(self, self.OnTaskPersistentDestroy)
end

function lt_Common_FilterImpl_FunctionalNPCByTask:OnUninit()
  local TaskInfoSystem = self:_GetTaskInfoSystem()
  if nil ~= TaskInfoSystem then
    if nil ~= self.OnTaskPersistentCreateBindID then
      TaskInfoSystem.MultiCastDelegate_OnTaskPersistentCreate:UnRegister(self.OnTaskPersistentCreateBindID)
      self.OnTaskPersistentCreateBindID = nil
    end
    if nil ~= self.OnTaskPersistentDestroyBindID then
      TaskInfoSystem.MultiCastDelegate_OnTaskPersistentDestroy:UnRegister(self.OnTaskPersistentDestroyBindID)
      self.OnTaskPersistentDestroyBindID = nil
    end
  end
  self.ExpectedFilterCountMap = {}
  self.TaskBlocks = {}
end

function lt_Common_FilterImpl_FunctionalNPCByTask:_GetTaskInfoSystem()
  if self.FilterSystem == nil then
    return nil
  end
  local TaskModule = self.FilterSystem:GetOtherSubModule("GameTaskSystem")
  if nil == TaskModule then
    return nil
  end
  return TaskModule:GetSubModuleSystem("TaskInfoSystem")
end

function lt_Common_FilterImpl_FunctionalNPCByTask:MakePersistentObjectID(Data)
  local TaskInfoSystem = self:_GetTaskInfoSystem()
  if nil == TaskInfoSystem then
    _SP.Logger.LogError("lt_Common_FilterImpl_FunctionalNPCByTask:MakePersistentObjectID TaskInfoSystem is nil")
    return nil
  end
  return TaskInfoSystem:MakeInstanceIDByPersistData(Data)
end

function lt_Common_FilterImpl_FunctionalNPCByTask:OnTaskPersistentCreate(Data)
  if nil == Data or Data.SystemType ~= self.SystemType then
    return
  end
  local SubModuleConfig = self.FilterSystem.SubModuleConfig
  local ColumnMapping = SubModuleConfig.FilterColumnMapping
  if nil == ColumnMapping then
    _SP.Logger.LogWarn("lt_Common_FilterImpl_FunctionalNPCByTask:OnTaskPersistentCreate FilterColumnMapping is nil")
    return
  end
  local TemplateID = math.floor(tonumber(Data.TemplateID) or -1)
  _SP.Logger.LogFormat("lt_Common_FilterImpl_FunctionalNPCByTask:OnTaskPersistentCreate TaskID:%s TemplateID:%s", tostring(Data.TaskID), tostring(Data.TemplateID))
  local Row = self.InstanceFiltersTable[TemplateID]
  if nil == Row then
    _SP.Logger.LogWarn("lt_Common_FilterImpl_FunctionalNPCByTask:OnTaskPersistentCreate TemplateID not found in C_InstanceFilters, TemplateID:%d TaskID:%s", TemplateID, tostring(Data.TaskID))
    return
  end
  local PersistentObjectID = self:MakePersistentObjectID(Data)
  if nil == PersistentObjectID then
    _SP.Logger.LogWarn("lt_Common_FilterImpl_FunctionalNPCByTask:OnTaskPersistentCreate PersistentObjectID is nil, TemplateID:%d TaskID:%s", TemplateID, tostring(Data.TaskID))
    return
  end
  local TaskBlocksThis = self.TaskBlocks[PersistentObjectID]
  if nil ~= TaskBlocksThis then
    _SP.Logger.LogError("lt_Common_FilterImpl_FunctionalNPCByTask:OnTaskPersistentCreate duplicated, PersistentObjectID:%d TemplateID:%d", PersistentObjectID, TemplateID)
    return
  end
  local SelfAddedBySys = {}
  for ColumnName, SysIdx in pairs(ColumnMapping) do
    local IDs = Row[ColumnName]
    if IDs and #IDs > 0 then
      if nil == TaskBlocksThis then
        TaskBlocksThis = {}
        self.TaskBlocks[PersistentObjectID] = TaskBlocksThis
      end
      local PerSys = TaskBlocksThis[SysIdx]
      if nil == PerSys then
        PerSys = {}
        TaskBlocksThis[SysIdx] = PerSys
      end
      local SubMap = self.ExpectedFilterCountMap[SysIdx]
      if nil == SubMap then
        SubMap = {}
        self.ExpectedFilterCountMap[SysIdx] = SubMap
      end
      for i = 1, #IDs do
        local IID = IDs[i]
        local Prev = SubMap[IID] or 0
        SubMap[IID] = Prev + 1
        table.insert(PerSys, IID)
        if 0 == Prev then
          local Bucket = SelfAddedBySys[SysIdx]
          if nil == Bucket then
            Bucket = {}
            SelfAddedBySys[SysIdx] = Bucket
          end
          table.insert(Bucket, IID)
        end
      end
    end
  end
  if nil ~= next(SelfAddedBySys) then
    self.OnExpectedFilterChanged:ExecuteIfBind(SelfAddedBySys, {})
  end
end

function lt_Common_FilterImpl_FunctionalNPCByTask:OnTaskPersistentDestroy(Data, DestroyReason)
  if DestroyReason == TaskSystemConfig.DestroyTaskReason.DestroyAll then
    return
  end
  if nil == Data or Data.SystemType ~= self.SystemType then
    return
  end
  local PersistentObjectID = self:MakePersistentObjectID(Data)
  if nil == PersistentObjectID then
    return
  end
  local TaskBlocksThis = self.TaskBlocks[PersistentObjectID]
  if nil == TaskBlocksThis then
    return
  end
  local SelfRemovedBySys = {}
  for SysIdx, IIDs in pairs(TaskBlocksThis) do
    local SubMap = self.ExpectedFilterCountMap[SysIdx]
    if nil ~= SubMap then
      for i = 1, #IIDs do
        local IID = IIDs[i]
        local Cnt = SubMap[IID]
        if nil ~= Cnt then
          if Cnt <= 1 then
            SubMap[IID] = nil
            local Bucket = SelfRemovedBySys[SysIdx]
            if nil == Bucket then
              Bucket = {}
              SelfRemovedBySys[SysIdx] = Bucket
            end
            table.insert(Bucket, IID)
          else
            SubMap[IID] = Cnt - 1
          end
        end
      end
    end
  end
  self.TaskBlocks[PersistentObjectID] = nil
  if nil ~= next(SelfRemovedBySys) then
    self.OnExpectedFilterChanged:ExecuteIfBind({}, SelfRemovedBySys)
  end
end

function lt_Common_FilterImpl_FunctionalNPCByTask:GetEnableDebug()
  return false
end

return lt_Common_FilterImpl_FunctionalNPCByTask
