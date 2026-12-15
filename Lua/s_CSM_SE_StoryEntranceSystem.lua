local s_CSM_SE_StoryEntranceSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_SE_StoryEntranceSystem:OnConstruct()
  self.StoryDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_StoryData)
  self.PendingTravelMapID = 0
  self.TravelToMapHandle = nil
end

function s_CSM_SE_StoryEntranceSystem:OnInitialize()
end

function s_CSM_SE_StoryEntranceSystem:OnUnInitialize()
  if self.TravelToMapHandle then
    local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
    self:UnregisterTravelToMapHandle(WorldRegionModule)
  end
end

function s_CSM_SE_StoryEntranceSystem:UnregisterTravelToMapHandle(WorldRegionModule)
  if self.TravelToMapHandle and nil ~= WorldRegionModule then
    WorldRegionModule:UnregisterOnTravelToMapConfirm(self.TravelToMapHandle)
    self.TravelToMapHandle = nil
  end
end

function s_CSM_SE_StoryEntranceSystem:EnterGameplay(EntranceDataID, bResetProcess)
  if 0 ~= self.PendingTravelMapID then
    _SP.Logger.LogError("s_CSM_SE_StoryEntranceSystem:EnterGameplay, pending map id is:%d", self.PendingTravelMapID)
    return
  end
  local EntranceData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_StoryEntranceData, EntranceDataID)
  if not EntranceData then
    _SP.Logger.LogError("s_CSM_SE_StoryEntranceSystem:EnterGameplay, invalid entrance data, entrance data id:%d", EntranceDataID)
    return
  end
  local StoryMapID = EntranceData.MapID
  local OverrideTaskIds = EntranceData.ResetTaskIDs
  if bResetProcess then
    local StoryData = self.StoryDataTable[StoryMapID]
    if not StoryData then
      _SP.Logger.LogError("s_CSM_SE_StoryEntranceSystem:EnterGameplay, invalid data, map id:%d", StoryMapID)
      return
    end
    local ResetTaskInfoList = {}
    if OverrideTaskIds and next(OverrideTaskIds) ~= nil then
      _SP.CopyTable(OverrideTaskIds, ResetTaskInfoList)
    else
      table.insert(ResetTaskInfoList, StoryData.ResetTaskID)
    end
    self:ResetProcess(StoryMapID, ResetTaskInfoList, EntranceData.TaskIDWithResetPoint)
  else
    self.PendingTravelMapID = StoryMapID
    local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
    if nil == WorldRegionModule then
      _SP.Logger.LogError("s_CSM_SE_StoryEntranceSystem:EnterGameplay, WorldRegionModule is nil")
      return
    end
    self:UnregisterTravelToMapHandle(WorldRegionModule)
    self.TravelToMapHandle = WorldRegionModule:RegisterOnTravelToMapConfirm(self, self.OnTravelToMapConfirm, EntranceData.TaskIDWithResetPoint)
    WorldRegionModule:TravelToMapFormal(StoryMapID, true, false, self, self.OnTravelToLevel)
  end
end

function s_CSM_SE_StoryEntranceSystem:OnTravelToLevel()
  assert(self.PendingTravelMapID > 0)
  local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if nil ~= WorldRegionModule then
    _SP.Logger.LogFormat("s_CSM_SE_StoryEntranceSystem:OnTravelToLevel, travel to mapid=%d", self.PendingTravelMapID)
    WorldRegionModule:ReleaseHoldForTravelToMap(self.PendingTravelMapID)
  end
end

function s_CSM_SE_StoryEntranceSystem:OnTravelToMapConfirm(TargetMapID, TaskIDWithResetPoint, bResetProcess)
  if self.PendingTravelMapID == TargetMapID then
    self.PendingTravelMapID = 0
    if bResetProcess then
      self:UnregisterTravelToMapHandle(self:GetOtherSubModule("WorldRegionModule"))
      _SP.Logger.LogFormat("s_CSM_SE_StoryEntranceSystem:OnTravelToMapConfirm, reset process, keep default spawn, TargetMapID: %d", TargetMapID)
      return
    end
    local ResetPointModule = self:GetOtherSubModule("ResetPoint")
    if nil == ResetPointModule then
      _SP.Logger.LogError("s_CSM_SE_StoryEntranceSystem:OnTravelToMapConfirm, ResetPointModule is nil")
      return
    end
    local TaskModule = _SP.ModuleManager:GetSubModule("GameTaskSystem")
    if nil == TaskModule then
      _SP.Logger.LogError("s_S_S_StorySystem:TeleportByResetPoint, TaskModule is nil")
      return
    end
    TaskIDWithResetPoint = TaskIDWithResetPoint or 0
    local TaskType = _SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain
    local ResetPointID = TaskModule:GetTaskResetPointData(TaskType, TaskIDWithResetPoint)
    local bHasPoint, ResetPointLocation, ResetPointRotator = ResetPointModule:QueryResetPoint(ResetPointID)
    _SP.Logger.LogFormat("s_CSM_SE_StoryEntranceSystem:OnTravelToMapConfirm, TaskID:%d, ResetPointID:%d, bHasPoint:%s, Location:%s", TaskIDWithResetPoint, ResetPointID or -1, tostring(bHasPoint), tostring(ResetPointLocation))
    if not bHasPoint then
      bHasPoint, ResetPointLocation, ResetPointRotator = ResetPointModule:QueryResetPointByMapID(TargetMapID)
    end
    if bHasPoint then
      local WorldRegionSystemUE = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPWorldRegionSystem.StaticClass())
      local BornType = _SP.MsgEnum.EnmBornPosType.ENM_BORN_POSITION
      local ResetTransformUE = _SP.TypeConversion.NewTransform(ResetPointLocation, ResetPointRotator)
      WorldRegionSystemUE:SetSpawnInfo(0, 0, ResetTransformUE, BornType)
      _SP.Logger.LogFormat("s_CSM_SE_StoryEntranceSystem:OnTravelToMapConfirm, override spawn point, TargetMapID: %d", TargetMapID)
    end
    local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
    if nil ~= WorldRegionModule and self.TravelToMapHandle then
      WorldRegionModule:UnregisterOnTravelToMapConfirm(self.TravelToMapHandle)
      self.TravelToMapHandle = nil
    end
  end
end

function s_CSM_SE_StoryEntranceSystem:ResetProcess(InMapID, InResetTaskIDs, TaskIDWithResetPoint)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    return
  end
  local Args = {}
  Args.title = _SP.MultiLanguageManager:GetLanguageTransData(1000012166)
  Args.content = _SP.MultiLanguageManager:GetLanguageTransData(1511017024)
  Args.luaObject = self
  Args.confirmCallBack = self.OnResetProcess
  Args.cancelCallBack = self.OnCancelResetProcess
  Args.isNotShowClose = true
  Args.dates = {
    MapID = InMapID,
    ResetTaskIDs = InResetTaskIDs,
    TaskIDWithResetPoint = TaskIDWithResetPoint
  }
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  PopupSystem:OnOpenDialog(Args)
end

function s_CSM_SE_StoryEntranceSystem:OnResetProcess(InDatas)
  local TaskModule = self:GetOtherSubModule("GameTaskSystem")
  if not TaskModule then
    _SP.Logger.LogError("s_CSM_SE_StoryEntranceSystem:OnResetProcess, Invalid task module")
    return
  end
  local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if nil == WorldRegionModule then
    _SP.Logger.LogError("s_CSM_SE_StoryEntranceSystem:OnResetProcess, WorldRegionModule is nil")
    return
  end
  local ResetPointModule = self:GetOtherSubModule("ResetPoint")
  if nil == ResetPointModule then
    _SP.Logger.LogError("s_CSM_SE_StoryEntranceSystem:OnResetProcess, ResetPointModule is nil")
    return
  end
  local TaskType = _SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain
  local ReseTaskInfoList = {}
  for _, ResetTaskID in ipairs(InDatas.ResetTaskIDs) do
    table.insert(ReseTaskInfoList, {TaskType = TaskType, TaskID = ResetTaskID})
  end
  TaskModule:RequestResetTask(ReseTaskInfoList)
  local StoryMapID = InDatas.MapID
  ResetPointModule:ClearSavedResetPointByMapID(StoryMapID)
  self.PendingTravelMapID = StoryMapID
  self:UnregisterTravelToMapHandle(WorldRegionModule)
  self.TravelToMapHandle = WorldRegionModule:RegisterOnTravelToMapConfirm(self, self.OnTravelToMapConfirm, InDatas.TaskIDWithResetPoint or 0, true)
  WorldRegionModule:TravelToMapFormal(StoryMapID, true, false, self, self.OnTravelToLevel)
end

function s_CSM_SE_StoryEntranceSystem:OnCancelResetProcess()
end

return s_CSM_SE_StoryEntranceSystem
