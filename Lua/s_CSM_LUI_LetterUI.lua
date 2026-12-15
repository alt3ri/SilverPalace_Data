local s_CSM_LUI_LetterUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local MainWidgetName = "UMG_LetterUI_Main"
local ContentWidgetName = "UMG_LetterUI_Content"

function s_CSM_LUI_LetterUI:OnConstruct(waitingList)
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.LetterUI,
    AudioID = 0
  })
  self.LetterModule = self:GetOtherSubModule("Letter")
  self.CategoryExpandStateMap = {}
  self.DirtyCategories = {}
  self.DirtyLetterIds = {}
  self.bNeedFullListRefresh = false
  self.CurrentLetterId = nil
  self.PendingOpenLetterId = nil
  self.bFromTaskLevelAction = false
  self.ActiveWidgetName = nil
  self.ReplyTaskInfoCacheByTaskKey = {}
  self.OnDataChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_LUI_LetterUI:OnInitialize(waitingList)
  if self.LetterModule ~= nil then
    self.OnLetterRecvBindId = self.LetterModule:RegisterOnLetterRecvDelegate(self, self.OnLetterRecv)
    self.OnLetterAllReadBindId = self.LetterModule:RegisterOnLetterAllReadDelegate(self, self.OnLetterAllRead)
    self.OnLetterGetRewardBindId = self.LetterModule:RegisterOnLetterGetRewardDelegate(self, self.OnLetterGetReward)
    self.OnLetterReplyBindId = self.LetterModule:RegisterOnLetterReplyDelegate(self, self.OnLetterReply)
    self.OnLetterReadBindId = self.LetterModule:RegisterOnLetterReadDelegate(self, self.OnLetterRead)
  end
  self.PlayerDetailModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.WorldRegion = self:GetOtherSubModule("WorldRegionModule")
  self.TaskNavModule = self:GetOtherSubModule("TaskNavModule")
  local TaskModule = self:GetOtherSubModule("GameTaskSystem")
  self.TaskInfoSystem = TaskModule and TaskModule:GetSubModuleSystem("TaskInfoSystem") or nil
end

function s_CSM_LUI_LetterUI:OnInitializeNetworkData(waitingList)
end

function s_CSM_LUI_LetterUI:OnActive()
  self:CachePlayerInfo()
end

function s_CSM_LUI_LetterUI:OnClear(waitingList)
end

function s_CSM_LUI_LetterUI:OnUnInitialize()
  if self.PlayerHeadLoadHandle and self.PlayerHeadLoadHandle > 0 then
    _SP.LoadManager:ReleaseLoadHandle(self.PlayerHeadLoadHandle)
  end
  self.PlayerHeadLoadHandle = nil
  self.PlayerHeadTexture = nil
  if nil ~= self.LetterModule then
    self.LetterModule:UnRegisterOnLetterRecvDelegate(self.OnLetterRecvBindId)
    self.LetterModule:UnRegisterOnLetterAllReadDelegate(self.OnLetterAllReadBindId)
    self.LetterModule:UnRegisterOnLetterGetRewardDelegate(self.OnLetterGetRewardBindId)
    self.LetterModule:UnRegisterOnLetterReplyDelegate(self.OnLetterReplyBindId)
    self.LetterModule:UnRegisterOnLetterReadDelegate(self.OnLetterReadBindId)
  end
  self.LetterModule = nil
  self.TaskInfoSystem = nil
  self.OnDataChangedDelegate:RemoveAll()
end

function s_CSM_LUI_LetterUI:OnLetterRecv(LetterId)
  self:MarkDirtyByLetterId(LetterId)
  self.bNeedFullListRefresh = true
  self.OnDataChangedDelegate:Broadcast()
end

function s_CSM_LUI_LetterUI:OnLetterAllRead()
  local LetterCategory = _SP.DataManager.DataEnumTypeConfig.LetterCategory
  self.DirtyCategories[LetterCategory.Invitation] = true
  self.DirtyCategories[LetterCategory.Task] = true
  self.DirtyCategories[LetterCategory.Announcement] = true
  self.bNeedFullListRefresh = true
  self.OnDataChangedDelegate:Broadcast()
end

function s_CSM_LUI_LetterUI:OnLetterGetReward(LetterId)
  self:MarkDirtyByLetterId(LetterId)
  self.OnDataChangedDelegate:Broadcast()
end

function s_CSM_LUI_LetterUI:OnLetterReply(LetterId)
  self:MarkDirtyByLetterId(LetterId)
  self.OnDataChangedDelegate:Broadcast()
end

function s_CSM_LUI_LetterUI:OnLetterRead(LetterId)
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if RedDotUIModule then
    RedDotUIModule:MarkDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Letter_Item, {LetterId})
  end
  self:MarkDirtyByLetterId(LetterId)
  self.OnDataChangedDelegate:Broadcast()
end

function s_CSM_LUI_LetterUI:MarkDirtyByLetterId(LetterId)
  if not self.LetterModule or not LetterId then
    return
  end
  self.DirtyLetterIds[LetterId] = true
  local UIInfo = self.LetterModule:GetLetterUIInfoByLetterId(LetterId)
  if UIInfo then
    self.DirtyCategories[UIInfo.Category] = true
  end
end

function s_CSM_LUI_LetterUI:OnSystemFunctionActive(Params, SystemFunctionType)
  self.SwitcherHandle = Params and Params.SwitcherHandle or nil
  local LetterId = self:ResolveOpenLetterIdFromParams(Params)
  if nil == LetterId and Params.ActiveParams.SystemJump and Params.ActiveParams.SystemJump.StrArgs and next(Params.ActiveParams.SystemJump.StrArgs) and Params.ActiveParams.SystemJump.StrArgs[1] == "TaskNavLetter" then
    LetterId = self:GetCurrentTaskNavJumpLetterID()
  end
  self.bFromTaskLevelAction = self:ResolveContentPageFromParams(Params)
  self.ActiveWidgetName = self.bFromTaskLevelAction and ContentWidgetName or MainWidgetName
  if self.bFromTaskLevelAction then
    self:SetCurrentLetterId(LetterId)
    self:SetPendingOpenLetterId(nil)
  else
    self:SetPendingOpenLetterId(LetterId)
  end
  local LetterUIParams = Params and Params.ActiveParams and Params.ActiveParams.LetterUI or nil
  local _previous_system_group = _SP.SystemFunctionController:GetAnotherSwitchingGroup("LetterUI")
  local SourceType = LetterUIParams and LetterUIParams.Source or _previous_system_group
  self:TrackDataReport_LetterUI_MainExposure(LetterId, SourceType)
  self.ViewModel:OpenWidget(self.ActiveWidgetName)
end

function s_CSM_LUI_LetterUI:OnSystemFunctionUpdate(Params, Reason, SystemFunctionType)
end

function s_CSM_LUI_LetterUI:OnSystemFunctionDeActive(Params, SystemFunctionType)
  if self.SwitcherHandle and self.SwitcherHandle:IsSwitcherParamsValuable() and self.CurrentLetterId then
    self.SwitcherHandle:SetSwitcherParams(_SP.SystemFunctionController.Config.SystemFunctionType.LetterUI, {
      LetterID = self.CurrentLetterId,
      bFromTaskLevelAction = self.bFromTaskLevelAction == true
    })
  end
  self.SwitcherHandle = nil
  self.PendingOpenLetterId = nil
  self.ViewModel:CloseWidget(self.ActiveWidgetName or MainWidgetName)
  self.ActiveWidgetName = nil
  self.bFromTaskLevelAction = false
end

function s_CSM_LUI_LetterUI:TryExitSystem()
  self.HandleProxy:TryExitSystem()
end

function s_CSM_LUI_LetterUI:RegisterOnDataChanged(Obj, Func)
  return self.OnDataChangedDelegate:Register(Obj, Func)
end

function s_CSM_LUI_LetterUI:UnRegisterOnDataChanged(BindId)
  self.OnDataChangedDelegate:UnRegister(BindId)
end

function s_CSM_LUI_LetterUI:CachePlayerInfo()
  local PlayerInfo = _SP.NetWork:GetPlayerInfo()
  self.PlayerName = PlayerInfo and PlayerInfo.role_name or ""
  if self.PlayerHeadLoadHandle and self.PlayerHeadLoadHandle > 0 then
    _SP.LoadManager:ReleaseLoadHandle(self.PlayerHeadLoadHandle)
  end
  self.PlayerHeadLoadHandle = nil
  self.PlayerHeadTexture = nil
  if self.PlayerDetailModule then
    local MainRoleID = self.PlayerDetailModule:GetCurrentMainCharacterID()
    local HeadIconPath = _SP.UIManager.UIIconManager:GetCharacterHeadIcon(MainRoleID)
    if HeadIconPath and "" ~= HeadIconPath then
      self.PlayerHeadLoadHandle, self.PlayerHeadTexture = _SP.LoadManager:SyncLoadAsset(HeadIconPath, "LetterUI")
    end
  end
end

function s_CSM_LUI_LetterUI:GetPlayerName()
  return self.PlayerName or ""
end

function s_CSM_LUI_LetterUI:GetPlayerHeadTexture()
  return self.PlayerHeadTexture
end

function s_CSM_LUI_LetterUI:BuildFlatListData()
  local LetterCategory = _SP.DataManager.DataEnumTypeConfig.LetterCategory
  local CategoryOrder = {
    LetterCategory.Invitation,
    LetterCategory.Task,
    LetterCategory.Announcement
  }
  local LetterUIInfos = self.LetterModule:GetLetterUIInfos()
  local AllLetterData = self.LetterModule:GetLetterData()
  local RedDotUISubModule = self:GetOtherSubModule("RedDotUI")
  local CategoryIdMap = {}
  for LetterId, UIInfo in pairs(LetterUIInfos) do
    local Category = UIInfo.Category
    if not CategoryIdMap[Category] then
      CategoryIdMap[Category] = {}
    end
    table.insert(CategoryIdMap[Category], LetterId)
    local DynamicInfos = {
      {
        RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Letter_Category,
        DynamicId = Category
      },
      {
        RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Letter_Item,
        DynamicId = LetterId
      }
    }
    if RedDotUISubModule then
      RedDotUISubModule:AddMultiLayerDynamicRedDotNode(DynamicInfos)
    end
  end
  local InfoList = {}
  local WidgetTypeList = {}
  for _, Category in ipairs(CategoryOrder) do
    local bExpanded = self:IsCategoryExpanded(Category)
    table.insert(InfoList, {WidgetType = 0, Category = Category})
    table.insert(WidgetTypeList, 0)
    local IdList = CategoryIdMap[Category]
    if nil ~= IdList then
      table.sort(IdList, function(a, b)
        local aData = AllLetterData[a]
        local bData = AllLetterData[b]
        local aTime = aData and aData.RecvTime or 0
        local bTime = bData and bData.RecvTime or 0
        if aTime == bTime then
          return b < a
        end
        return aTime > bTime
      end)
      for _, LetterId in ipairs(IdList) do
        table.insert(InfoList, {
          WidgetType = 1,
          Category = Category,
          LetterId = LetterId,
          bVisible = bExpanded
        })
        table.insert(WidgetTypeList, 1)
      end
    end
  end
  return InfoList, WidgetTypeList
end

function s_CSM_LUI_LetterUI:BuildUnopenedListData()
  local EnmLetterState = _SP.MsgEnum.EnmLetterState
  local AllLetterData = self.LetterModule:GetLetterData()
  local LetterUIInfos = self.LetterModule:GetLetterUIInfos()
  local CategoryIdMap = {}
  for LetterId, UIInfo in pairs(LetterUIInfos) do
    local LetterData = AllLetterData[LetterId]
    if LetterData and LetterData.State == EnmLetterState.ENM_LETTER_STATE_UNREAD then
      local Category = UIInfo.Category
      if not CategoryIdMap[Category] then
        CategoryIdMap[Category] = {}
      end
      table.insert(CategoryIdMap[Category], LetterId)
    end
  end
  local CategoryOrder = {
    _SP.DataManager.DataEnumTypeConfig.LetterCategory.Invitation,
    _SP.DataManager.DataEnumTypeConfig.LetterCategory.Task,
    _SP.DataManager.DataEnumTypeConfig.LetterCategory.Announcement
  }
  local UnreadIds = {}
  for _, Category in ipairs(CategoryOrder) do
    local IdList = CategoryIdMap[Category]
    if nil ~= IdList then
      table.sort(IdList, function(a, b)
        local aData = AllLetterData[a]
        local bData = AllLetterData[b]
        local aTime = aData and aData.RecvTime or 0
        local bTime = bData and bData.RecvTime or 0
        if aTime == bTime then
          return b < a
        end
        return aTime > bTime
      end)
      for _, LetterId in ipairs(IdList) do
        table.insert(UnreadIds, LetterId)
      end
    end
  end
  return UnreadIds
end

function s_CSM_LUI_LetterUI:IsCategoryExpanded(Category)
  if self.CategoryExpandStateMap[Category] == nil then
    return true
  end
  return self.CategoryExpandStateMap[Category]
end

function s_CSM_LUI_LetterUI:ToggleCategoryExpand(Category)
  local bNew = not self:IsCategoryExpanded(Category)
  self.CategoryExpandStateMap[Category] = bNew
  return bNew
end

function s_CSM_LUI_LetterUI:GetCategoryTitle(Category)
  local Row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_Letter_Category, Category)
  if Row and Row.Name then
    return _SP.MultiLanguageManager:GetLanguageTransData(Row.Name)
  end
  return ""
end

function s_CSM_LUI_LetterUI:SetCurrentLetterId(LetterId)
  self.CurrentLetterId = LetterId
end

function s_CSM_LUI_LetterUI:SetPendingOpenLetterId(LetterId)
  self.PendingOpenLetterId = LetterId
end

function s_CSM_LUI_LetterUI:ConsumePendingOpenLetterId()
  local LetterId = self.PendingOpenLetterId
  self.PendingOpenLetterId = nil
  return LetterId
end

function s_CSM_LUI_LetterUI:ResolveOpenLetterIdFromParams(Params)
  if not Params then
    return nil
  end
  local LetterId
  local LetterUIParams = Params.ActiveParams and Params.ActiveParams.LetterUI or nil
  if type(LetterUIParams) == "table" then
    LetterId = LetterUIParams.LetterID
  end
  if not LetterId and Params.SwitcherParams then
    LetterId = Params.SwitcherParams.LetterID
  end
  LetterId = tonumber(LetterId)
  if LetterId and LetterId > 0 then
    return LetterId
  end
  return nil
end

function s_CSM_LUI_LetterUI:ResolveContentPageFromParams(Params)
  if not Params then
    return false
  end
  local LetterUIParams = Params.ActiveParams and Params.ActiveParams.LetterUI or nil
  if type(LetterUIParams) == "table" and LetterUIParams.bFromTaskLevelAction ~= nil then
    return LetterUIParams.bFromTaskLevelAction == true
  end
  local SwitcherParams = Params.SwitcherParams
  return type(SwitcherParams) == "table" and SwitcherParams.bFromTaskLevelAction == true
end

function s_CSM_LUI_LetterUI:ConsumeDirtyState()
  local DirtyCategories = self.DirtyCategories
  local DirtyLetterIds = self.DirtyLetterIds
  local bNeedFullListRefresh = self.bNeedFullListRefresh
  self.DirtyCategories = {}
  self.DirtyLetterIds = {}
  self.bNeedFullListRefresh = false
  return DirtyCategories, DirtyLetterIds, bNeedFullListRefresh
end

function s_CSM_LUI_LetterUI:GetReplyTriggerTaskInfo(TaskType, TaskID)
  TaskType = tonumber(TaskType)
  TaskID = tonumber(TaskID)
  if not (TaskType and TaskID) or TaskID <= 0 then
    return nil
  end
  local CacheKey = self:GetReplyTriggerTaskCacheKey(TaskType, TaskID)
  local CachedInfo = self.ReplyTaskInfoCacheByTaskKey[CacheKey]
  if CachedInfo then
    return CachedInfo or nil
  end
  local TaskInfoSystem = self.TaskInfoSystem
  if not TaskInfoSystem then
    local TaskModule = self:GetOtherSubModule("GameTaskSystem")
    TaskInfoSystem = TaskModule and TaskModule:GetSubModuleSystem("TaskInfoSystem") or nil
    self.TaskInfoSystem = TaskInfoSystem
  end
  local TaskUIConfig = TaskInfoSystem and TaskInfoSystem:GetTargetTaskUIConfig(TaskType, TaskID) or nil
  if not TaskUIConfig then
    self.ReplyTaskInfoCacheByTaskKey[CacheKey] = false
    return nil
  end
  local DisplayTaskType = self:GetReplyTriggerTaskDisplayType(TaskType, TaskUIConfig)
  local TaskPanelTypeConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskPanel_TaskTypeTable, DisplayTaskType)
  local TaskTypeUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskTypeUITable, DisplayTaskType)
  local AreaName = ""
  if TaskUIConfig.SubregionID then
    AreaName = self:GetReplyTriggerTaskSubregionName(TaskUIConfig.SubregionID)
  elseif TaskUIConfig.TaskAreaName then
    AreaName = _SP.MultiLanguageManager:GetLanguageTransData(TaskUIConfig.TaskAreaName)
  end
  local TaskInfo = {
    TaskType = TaskType,
    DisplayTaskType = DisplayTaskType,
    TaskID = TaskID,
    TaskNameId = TaskUIConfig.task_name,
    TaskName = TaskUIConfig.task_name and _SP.MultiLanguageManager:GetLanguageTransData(TaskUIConfig.task_name) or "",
    AreaName = AreaName,
    LeftDecorationPath = TaskPanelTypeConfig and TaskPanelTypeConfig.LeftDecorationPath or "",
    TaskTypeIconPath = TaskTypeUIConfig and TaskTypeUIConfig.task_type_icon or ""
  }
  self.ReplyTaskInfoCacheByTaskKey[CacheKey] = TaskInfo
  return TaskInfo
end

function s_CSM_LUI_LetterUI:GetReplyTriggerTaskCacheKey(TaskType, TaskID)
  return tostring(TaskType) .. "_" .. tostring(TaskID)
end

function s_CSM_LUI_LetterUI:GetReplyTriggerTaskDisplayType(TaskType, TaskUIConfig)
  if TaskUIConfig and TaskUIConfig.task_type then
    return TaskUIConfig.task_type
  end
  local GameTaskType = _SP.DataManager.DataEnumTypeConfig.GameTaskType
  return self:IsReplyTriggerPOITaskConfigType(TaskType) and GameTaskType.POITask or GameTaskType.MainTask
end

function s_CSM_LUI_LetterUI:BuildDebugReplyTaskTestInfo(TaskType, TaskID)
  local DisplayTaskType = self:GetReplyTriggerTaskDisplayType(TaskType, nil)
  local TaskPanelTypeConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskPanel_TaskTypeTable, DisplayTaskType)
  local TaskTypeUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskTypeUITable, DisplayTaskType)
  return {
    TaskType = TaskType,
    DisplayTaskType = DisplayTaskType,
    TaskID = TaskID,
    TaskNameId = 1010700073,
    TaskName = string.format("Debug Task %s", tostring(TaskID)),
    AreaName = "Debug Area",
    LeftDecorationPath = TaskPanelTypeConfig and TaskPanelTypeConfig.LeftDecorationPath or "",
    TaskTypeIconPath = TaskTypeUIConfig and TaskTypeUIConfig.task_type_icon or ""
  }
end

function s_CSM_LUI_LetterUI:ResolveDebugReplyTaskTestTarget(TaskType, TaskID)
  TaskType = tonumber(TaskType) or _SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain
  TaskID = tonumber(TaskID)
  if TaskID and TaskID > 0 then
    return TaskType, TaskID
  end
  local TaskTableType = self:IsReplyTriggerPOITaskConfigType(TaskType) and _SP.DataManager.DBConfig.TableType.C_TaskTaskUITable_POI or _SP.DataManager.DBConfig.TableType.C_TaskTaskUITable
  local TaskTable = _SP.DataManager:GetTable(TaskTableType)
  for ConfigId, Row in pairs(TaskTable or {}) do
    local ResolvedTaskID = tonumber(ConfigId) or tonumber(Row and (Row.ID or Row.TaskID or Row.task_id))
    if ResolvedTaskID and ResolvedTaskID > 0 then
      return TaskType, ResolvedTaskID
    end
  end
  return TaskType, 990000001
end

function s_CSM_LUI_LetterUI:IsReplyTriggerPOITaskConfigType(TaskType)
  return TaskType == _SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest
end

function s_CSM_LUI_LetterUI:GetReplyTriggerTaskActionList(TaskID, TaskType)
  if not self.TaskNavModule or not self.TaskNavModule.SubSystems then
    return {}
  end
  if self:IsReplyTriggerPOITaskConfigType(TaskType) then
    local POITaskNavSystem = self.TaskNavModule.SubSystems.TaskNavSystem_POI
    if POITaskNavSystem and POITaskNavSystem.GetDisplayActionIDListByTaskID then
      return POITaskNavSystem:GetDisplayActionIDListByTaskID(TaskID) or {}
    end
  else
    local TaskNavSystem = self.TaskNavModule.SubSystems.TaskNavSystem
    if TaskNavSystem and TaskNavSystem.GetDisplayActionIDListByTaskID then
      return TaskNavSystem:GetDisplayActionIDListByTaskID(TaskID) or {}
    end
  end
  return {}
end

function s_CSM_LUI_LetterUI:GetReplyTriggerTaskActionUIConfig(ActionID, TaskType)
  if not ActionID then
    return nil
  end
  if self:IsReplyTriggerPOITaskConfigType(TaskType) then
    return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskActionUITable_POI, ActionID)
  end
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskActionsUITable, ActionID)
end

function s_CSM_LUI_LetterUI:IsReplyTriggerTaskActionFinished(ActionID, TaskType)
  if not ActionID or not self.TaskNavModule then
    return false
  end
  if self:IsReplyTriggerPOITaskConfigType(TaskType) then
    return self.TaskNavModule:IsActionFinished_POI(ActionID)
  end
  return self.TaskNavModule:IsActionFinished(ActionID)
end

function s_CSM_LUI_LetterUI:GetReplyTriggerTaskNavDis(ActionID, TaskType)
  if not ActionID then
    return nil
  end
  local NavigationSubModule = self:GetOtherSubModule("NavigationSubModule")
  if not NavigationSubModule then
    return nil
  end
  local NavSys = NavigationSubModule:GetSubModuleSystem("Navigation")
  if not NavSys or not NavSys.SubModuleConfig then
    return nil
  end
  local Distance
  local NavType = self:IsReplyTriggerPOITaskConfigType(TaskType) and NavSys.SubModuleConfig.NavType.POITask or NavSys.SubModuleConfig.NavType.Task
  local NavInfo = NavSys:GetNavPointInfo(NavType, ActionID)
  if NavInfo then
    local DistanceCM = NavSys:CalcPointDistanceToPlayer(NavInfo.UIWorldLocation)
    Distance = math.ceil(DistanceCM / 100)
  else
    local ActionUIConfig = self:GetReplyTriggerTaskActionUIConfig(ActionID, TaskType)
    if not ActionUIConfig or not ActionUIConfig.nav_point then
      return nil
    end
    local ParamArr = _SP.SPUtil.split(ActionUIConfig.nav_point, ",")
    if nil ~= ParamArr and 3 == #ParamArr then
      local x, y, z = tonumber(ParamArr[1]), tonumber(ParamArr[2]), tonumber(ParamArr[3])
      if x and y and z then
        local TargetPosition = _SP.TypeConversion.toUEVector(_SP.BaseType.FVector:new(x, y, z))
        local DistanceCM = NavSys:CalcPointDistanceToPlayer(TargetPosition)
        Distance = math.ceil(DistanceCM / 100)
      end
    end
  end
  return Distance
end

function s_CSM_LUI_LetterUI:GetReplyTriggerTaskDistance(TaskType, TaskID)
  local TaskActions = self:GetReplyTriggerTaskActionList(TaskID, TaskType)
  if _SP.SPUtil.CountTableNum(TaskActions) <= 0 then
    return nil
  end
  local DisActionID = TaskActions[1]
  for _, ActionID in ipairs(TaskActions) do
    local ActionUIConfig = self:GetReplyTriggerTaskActionUIConfig(ActionID, TaskType)
    if not self:IsReplyTriggerTaskActionFinished(ActionID, TaskType) and ActionUIConfig and ActionUIConfig.nav_point then
      DisActionID = ActionID
      break
    end
  end
  return self:GetReplyTriggerTaskNavDis(DisActionID, TaskType)
end

function s_CSM_LUI_LetterUI:GetReplyTriggerTaskSubregionName(SubRegionID)
  if not SubRegionID or not self.WorldRegion then
    return ""
  end
  local RegionID = self.WorldRegion:GetRegionID(SubRegionID)
  local WorldID = self.WorldRegion:GetZoneID(SubRegionID)
  local SubRegionCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SubRegionData, SubRegionID)
  local RegionCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RegionData, RegionID)
  local ZoneCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ZoneData, WorldID)
  if SubRegionCfg and RegionCfg and ZoneCfg then
    local PositionStr = table.concat({
      "<Address ",
      ZoneCfg.NameID,
      "|",
      RegionCfg.NameID,
      "|",
      SubRegionCfg.NameID,
      "></Address>"
    })
    return _SP.RichTextUtil.TryRichTextConversation(PositionStr)
  end
  return ""
end

function s_CSM_LUI_LetterUI:TrackDataReport_LetterUI_MainExposure(LetterId, SourceType)
  local source = 0
  if "MainHUD_MainMenu" == SourceType then
    source = "1"
  elseif "MainHUD_BigWorld" == SourceType then
    source = "2"
  elseif "WorldMailBox" == SourceType then
    source = "3"
  else
    _SP.Logger.LogWarn("s_CSM_LUI_LetterUI:TrackDataReport_LetterUI_MainExposure SourceType is nil")
    return
  end
  local LetterActionID = _SP.TrackSystem:UpdateActionID("Letter")
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = LetterActionID
  event_data.source = source
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Letter, config.SubCategoryType.Letter_Main_Exposure, event_data)
  _SP.Logger.Log("s_CSM_LUI_LetterUI:TrackDataReport_LetterUI_MainExposure")
end

function s_CSM_LUI_LetterUI:TrackDataReport_LetterUI_MainClick(LetterId, ReportType)
  if not LetterId then
    _SP.Logger.LogWarn("s_CSM_LUI_LetterUI:TrackDataReport_LetterUI_MainClick LetterId is nil")
    return
  end
  local button_name = ""
  if 1 == ReportType then
    button_name = "1"
  elseif 2 == ReportType then
    button_name = "2"
  elseif 3 == ReportType then
    button_name = "3"
  elseif 4 == ReportType then
    button_name = "4"
  else
    _SP.Logger.LogWarn("s_CSM_LUI_LetterUI:TrackDataReport_LetterUI_MainClick ReportType is nil")
    return
  end
  local LetterActionID = _SP.TrackSystem:UpdateActionID("Letter")
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = LetterActionID
  event_data.letter_id = tostring(LetterId)
  event_data.button_name = button_name
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Letter, config.SubCategoryType.Letter_Main_Click, event_data)
  if 1 == ReportType then
    self:_TrackAffinityMailIfNeeded(LetterId)
  end
  _SP.Logger.Log("s_CSM_LUI_LetterUI:TrackDataReport_LetterUI_MainClick")
end

function s_CSM_LUI_LetterUI:_TrackAffinityMailIfNeeded(LetterId)
  local LetterConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_Letters, LetterId)
  if not LetterConfig then
    _SP.Logger.LogWarn("s_CSM_LUI_LetterUI:_TrackAffinityMailIfNeeded LetterConfig not found LetterId:%s", tostring(LetterId))
    return
  end
  if LetterConfig.Event ~= _SP.DataManager.DataEnumTypeConfig.LetterTriggerType.Affinity then
    return
  end
  local TriggerIntArgs = LetterConfig.TriggerIntArgs
  if not TriggerIntArgs or #TriggerIntArgs < 2 then
    _SP.Logger.LogWarn("s_CSM_LUI_LetterUI:_TrackAffinityMailIfNeeded TriggerIntArgs invalid LetterId:%s", tostring(LetterId))
    return
  end
  local AffinityModule = self:GetOtherSubModule("Affinity")
  if not AffinityModule then
    _SP.Logger.LogWarn("s_CSM_LUI_LetterUI:_TrackAffinityMailIfNeeded AffinityModule is nil")
    return
  end
  AffinityModule:TrackDataReport_Affinity_Mail({
    fav_character_id = TriggerIntArgs[1] or 0,
    favorability_level = TriggerIntArgs[2] or 0,
    source = "1"
  })
end

function s_CSM_LUI_LetterUI:GetCurrentTaskNavJumpLetterID()
  local LetterAllConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_Letters)
  if not LetterAllConfig then
    _SP.Logger.LogWarn("s_CSM_LUI_LetterUI:GetCurrentTaskNavJumpLetterID LetterConfig not found")
    return
  end
  if not self.TaskNavModule then
    _SP.Logger.LogWarn("s_CSM_LUI_LetterUI:GetCurrentTaskNavJumpLetterID TaskNavSubModule is nil")
    return
  end
  local CurrentNavTaskID = self.TaskNavModule:GetCurTrackTaskID()
  if not CurrentNavTaskID then
    _SP.Logger.LogWarn("s_CSM_LUI_LetterUI:GetCurrentTaskNavJumpLetterID CurrentNavTaskID is nil")
    return
  end
  for LetterId, LetterConfig in pairs(LetterAllConfig) do
    if LetterConfig.Event == _SP.DataManager.DataEnumTypeConfig.LetterTriggerType.TaskRecv and LetterConfig.TriggerIntArgs and #LetterConfig.TriggerIntArgs >= 2 and CurrentNavTaskID == LetterConfig.TriggerIntArgs[2] then
      return LetterId
    end
  end
end

return s_CSM_LUI_LetterUI
