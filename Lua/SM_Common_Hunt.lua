local SM_Common_Hunt = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_Hunt.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Hunt/SMC_Common_Hunt"):New()
SM_Common_Hunt.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Hunt/SL_Common_Hunt"):New()
SM_Common_Hunt.OpenDetectiveHandbookSource = {
  MainMenu = 1,
  Billboard = 2,
  AcceptNotice = 3,
  MapStateBtn = 4,
  ActivityCenter = 5,
  ProgressAdvance = 6,
  KilledBoss = 7
}

function SM_Common_Hunt:OnConstruct(MainModuleConfig)
  self.TaskToNodeID = {}
end

function SM_Common_Hunt:OnInitialize(MainModuleConfig)
  self.TaskNavModule = self:GetOtherSubModule("TaskNavModule")
  self:InitNodeTaskData()
end

function SM_Common_Hunt:InitNodeTaskData()
  local NodeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HuntNodeTable)
  for NodeID, NodeData in pairs(NodeTable) do
    local TaskType, TaskID = NodeData.TaskType, NodeData.TaskID
    if TaskType and TaskID then
      if not self.TaskToNodeID[TaskType] then
        self.TaskToNodeID[TaskType] = {}
      end
      self.TaskToNodeID[TaskType][TaskID] = NodeID
    end
  end
end

function SM_Common_Hunt:GetHunterSystem()
  return self.SubSystems.MonsterHunter
end

function SM_Common_Hunt:GetNetworkSystem()
  return self.SubSystems.Network
end

function SM_Common_Hunt:ReqAcceptHunt(hunt_id, accept_type, board_id)
  if not hunt_id or 0 == hunt_id then
    _SP.Logger.LogError("SM_Common_Hunt:ReqAcceptHunt, invalid hunt_id: %s", tostring(hunt_id))
    return false
  end
  local network_sys = self:GetNetworkSystem()
  if network_sys then
    network_sys:ReqAcceptHunt(hunt_id, accept_type, board_id)
  end
end

function SM_Common_Hunt:IsHuntTargetAccepted(hunt_id)
  if not hunt_id or 0 == hunt_id then
    _SP.Logger.LogError("SM_Common_Hunt:IsHuntTargetAccepted, invalid hunt_id: %s", tostring(hunt_id))
    return false
  end
  local hunter_sys = self:GetHunterSystem()
  if hunter_sys then
    return hunter_sys:IsAcceptedHunt(hunt_id)
  end
  return false
end

function SM_Common_Hunt:GetCurrentHuntID()
  local hunter_sys = self:GetHunterSystem()
  if hunter_sys then
    return hunter_sys:_GetCurrentHuntID()
  end
  return 0
end

function SM_Common_Hunt:GetCurrentHuntObject()
  local hunter_sys = self:GetHunterSystem()
  if hunter_sys then
    return hunter_sys:_GetCurrentHuntObject()
  end
  return nil
end

function SM_Common_Hunt:GetHuntObject(hunt_id)
  local hunter_sys = self:GetHunterSystem()
  if hunter_sys then
    return hunter_sys:_GetHuntObject(hunt_id)
  end
  return nil
end

function SM_Common_Hunt:GetAllHuntObjects()
  local hunter_sys = self:GetHunterSystem()
  if hunter_sys then
    return hunter_sys:_GetAllHuntObjects()
  end
  return {}
end

function SM_Common_Hunt:GetAllBagHuntObjects()
  local BagHuntList = {}
  for _, hunt_object in pairs(self:GetAllHuntObjects() or {}) do
    if not hunt_object:IsCompleted() then
      BagHuntList[hunt_object:GetHuntID()] = hunt_object
    end
  end
  return BagHuntList
end

function SM_Common_Hunt:GetBoardObject(board_id)
  local hunter_sys = self:GetHunterSystem()
  if hunter_sys then
    return hunter_sys:_GetBoardObject(board_id)
  end
  return nil
end

function SM_Common_Hunt:GetAllBoardObjects()
  local hunter_sys = self:GetHunterSystem()
  if hunter_sys then
    return hunter_sys:_GetAllBoardObjects()
  end
  return {}
end

function SM_Common_Hunt:RegistOnHuntTargetAcceptedEvent(luaobject, callback, ...)
  local hunter_sys = self:GetHunterSystem()
  if hunter_sys then
    return hunter_sys:_RegistOnHuntTargetAcceptedEvent(luaobject, callback, ...)
  end
  return nil
end

function SM_Common_Hunt:UnRegistOnHuntTargetAcceptedEvent(bindid)
  local hunter_sys = self:GetHunterSystem()
  if hunter_sys then
    return hunter_sys:_UnRegistOnHuntTargetAcceptedEvent(bindid)
  end
  return nil
end

function SM_Common_Hunt:RegistOnBoardRefreshedEvent(luaobject, callback, ...)
  local hunter_sys = self:GetHunterSystem()
  if hunter_sys then
    return hunter_sys:_RegistOnBoardRefreshedEvent(luaobject, callback, ...)
  end
  return nil
end

function SM_Common_Hunt:_UnRegistOnBoardRefreshedEvent(bindid)
  local hunter_sys = self:GetHunterSystem()
  if hunter_sys then
    return hunter_sys:_UnRegistOnBoardRefreshedEvent(bindid)
  end
  return nil
end

function SM_Common_Hunt:RegistClueStatusUpdatedEvent(luaobject, callback, ...)
  local hunter_sys = self:GetHunterSystem()
  if hunter_sys then
    return hunter_sys:_RegistClueStatusUpdatedEvent(luaobject, callback, ...)
  end
  return nil
end

function SM_Common_Hunt:_UnRegistClueStatusUpdatedEvent(bindid)
  local hunter_sys = self:GetHunterSystem()
  if hunter_sys then
    return hunter_sys:_UnRegistClueStatusUpdatedEvent(bindid)
  end
  return nil
end

function SM_Common_Hunt:RegistHuntTargetStatusChangedEvent(luaobject, callback, ...)
  local hunter_sys = self:GetHunterSystem()
  if hunter_sys then
    return hunter_sys:_RegistHuntTargetStatusChangedEvent(luaobject, callback, ...)
  end
  return nil
end

function SM_Common_Hunt:_UnRegistHuntTargetStatusChangedEvent(bindid)
  local hunter_sys = self:GetHunterSystem()
  if hunter_sys then
    return hunter_sys:_UnRegistHuntTargetStatusChangedEvent(bindid)
  end
  return nil
end

function SM_Common_Hunt:OnUnInitialize()
end

local function GetStageIDByNodeID(NodeID)
  local StageCfgs = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HuntStageTable)
  for StageID, StageCfg in pairs(StageCfgs or {}) do
    for _, InvestigationID in ipairs(StageCfg.NodeIDList or {}) do
      if InvestigationID == NodeID then
        return StageID
      end
    end
  end
  return 0
end

function SM_Common_Hunt:SetHuntNodeTrack(NodeID)
  local _Stage = GetStageIDByNodeID(NodeID)
  local TaskNavModule = self:GetOtherSubModule("TaskNavModule")
  if not TaskNavModule then
    _SP.Logger.LogError("SM_Common_Hunt:SetHuntNodeTrack, TaskNavModule is nil")
    return
  end
  local TaskModule = _SP.ModuleManager:GetSubModule("GameTaskSystem")
  if not TaskModule then
    _SP.Logger.LogError("SM_Common_Hunt:SetHuntNodeTrack, TaskModule is nil")
    return
  end
  local TaskInfoSystem = TaskModule:GetSubModuleSystem("TaskInfoSystem")
  if not TaskInfoSystem then
    _SP.Logger.LogError("SM_Common_Hunt:SetHuntNodeTrack, TaskInfoSystem is nil")
    return
  end
  local NodeCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HuntNodeTable, NodeID)
  if not NodeCfg then
    _SP.Logger.LogCfgError("P_HuntNodeTable", NodeID, nil, "SM_Common_Hunt:SetHuntNodeTrack, NodeCfg is nil in P_HuntNodeTable, NodeID: %q", NodeID)
    return
  end
  if not NodeCfg.TaskType or not NodeCfg.TaskID then
    _SP.Logger.LogError("SM_Common_Hunt:SetHuntNodeTrack, NodeCfg TaskType or TaskID is invalid, NodeID: %q", NodeID)
    return
  end
  local TaskType, TaskID = NodeCfg.TaskType, NodeCfg.TaskID
  local WorldID = TaskInfoSystem:GetTaskCurrentActionWorldID(TaskType, TaskID)
  if not WorldID then
    _SP.Logger.LogError("SM_Common_Hunt:SetHuntNodeTrack, Task Action WorldID is nil, TaskType: %d, TaskID: %d", TaskType, TaskID)
    return
  end
  local TagIDList = TaskNavModule:GetTagIDListByTaskID_Hunt(TaskType, TaskID)
  if TagIDList and TagIDList[1] then
    _SP.SystemFunctionController:SwitchMutexGroup("BigMapPanel", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "SystemJump", {
      IntArgs = {
        WorldID,
        _SP.DataManager.DataEnumTypeConfig.MapTagType.HuntTask,
        TagIDList[1]
      }
    }, false)
  else
    _SP.Logger.LogWarn("SM_Common_Hunt:SetHuntNodeTrack, no TrackActionList found, TaskID: %d", TaskID)
  end
end

function SM_Common_Hunt:RemoveHuntNodeTrack(NodeID)
end

function SM_Common_Hunt:IsHuntNodeTrack(NodeID)
  return false
end

function SM_Common_Hunt:GetNodeIDByTagInfo(TagInfo)
  if not self.TaskNavModule then
    return 0
  end
  local IntegerTagType = TagInfo.TagType or 0
  local TaskID = TagInfo.TagID or 0
  if IntegerTagType == _SP.DataManager.DataEnumTypeConfig.MapTagType.HuntTask then
    local TaskType, TaskID = self.TaskNavModule:GetTaskByActionID_Hunt(TagInfo.TagID)
    if TaskType and TaskID then
      return self:GetNodeIDByMapTag(IntegerTagType, TaskType, TaskID)
    end
  end
  return 0
end

function SM_Common_Hunt:GetNodeIDByMapTag(MapTagType, TaskType, TaskID)
  if MapTagType == _SP.DataManager.DataEnumTypeConfig.MapTagType.POITask then
    local TaskToNodeID = self.TaskToNodeID[_SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest]
    if TaskToNodeID then
      return TaskToNodeID[TaskID]
    end
  elseif MapTagType == _SP.DataManager.DataEnumTypeConfig.MapTagType.HuntTask then
    local TaskToNodeID = self.TaskToNodeID[TaskType]
    if TaskToNodeID then
      return TaskToNodeID[TaskID]
    end
  else
    _SP.Logger.LogWarn("SM_Common_Hunt:GetNodeIDByMapTag, unsupported MapTagType: %d, TagID: %d", MapTagType, TaskID)
  end
end

function SM_Common_Hunt:OpenDetectiveHandbook(into_type)
  self._PendingOpenIntoType = into_type or 1
  if into_type == self.OpenDetectiveHandbookSource.KilledBoss then
    _SP.SystemFunctionController:SwitchMutexGroup("HuntProcessBoardUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "KilledBoss", true, false)
  else
    _SP.SystemFunctionController:ExecuteSystemJump(20501, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
  end
  local cur = self:GetCurrentHuntObject()
  if not cur or cur:IsCompleted() then
    local HuntList = self:GetAllBagHuntObjects()
    if HuntList and next(HuntList) then
      self:OpenHuntBagUI()
    end
  end
end

function SM_Common_Hunt:OpenHuntBagUI()
  local HuntList = self:GetAllBagHuntObjects()
  if HuntList and next(HuntList) then
    local Data = {ContextType = 2, HuntEnterType = "1"}
    _SP.SystemFunctionController:SwitchDependentGroup("HuntDetailUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "HuntDetailUI", Data, false)
  end
end

function SM_Common_Hunt:GetCurStageList()
  local HuntObject = self:GetCurrentHuntObject()
  if not HuntObject then
    _SP.Logger.LogWarn("[GetCurStageList] GetPreviousStageID - \232\142\183\229\143\150 HuntObject \229\164\177\232\180\165")
    return
  end
  local HuntID = HuntObject:GetHuntID()
  local PHuntConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HuntTable, HuntID)
  if not PHuntConfig then
    _SP.Logger.LogCfgError("P_HuntTable", HuntID, nil, "[GetCurStageList] GetPreviousStageID - \232\142\183\229\143\150 PHuntConfig \229\164\177\232\180\165,HuntID: %q", HuntID)
    return
  end
  if not PHuntConfig.StageIDList then
    _SP.Logger.LogWarn("[SM_Common_Hunt] GetPreviousStageID - \232\142\183\229\143\150 StageIDList \229\164\177\232\180\165,HuntID: %q", HuntID)
    return
  end
  return PHuntConfig.StageIDList
end

function SM_Common_Hunt:GetPreviousStageID(StageID)
  local StageIDList = self:GetCurStageList() or {}
  for i = 1, #StageIDList do
    if StageIDList[i] == StageID then
      return StageIDList[i - 1] or 0
    end
  end
  return -1
end

function SM_Common_Hunt:GetCurrentStageIDByIndex(CurIndex)
  local StageIDList = self:GetCurStageList() or {}
  return StageIDList[CurIndex]
end

function SM_Common_Hunt:GetPStageConfigByID(StageID)
  local PStageConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HuntStageTable, StageID)
  if not PStageConfig then
    _SP.Logger.LogCfgError("P_HuntStageTable", StageID, nil, "[SM_Common_Hunt] GetPStageConfigByID - \232\142\183\229\143\150 PStageConfig \229\164\177\232\180\165,StageID: %q", StageID)
    return
  end
  return PStageConfig
end

function SM_Common_Hunt:MapSideTrackHuntNode(TagID, NodeID)
  self:TrackDataReport_Hunt_InvestigationNodeTeleport(NodeID)
  local TaskNavModule = self:GetOtherSubModule("TaskNavModule")
  if not TaskNavModule then
    _SP.Logger.LogError("SM_Common_Hunt:MapSideTrackHuntNode,TaskNavModule is nil")
    return
  end
  local TransmitModule = self:GetOtherSubModule("TransmitSystem")
  if not TransmitModule then
    _SP.Logger.LogError("SM_Common_Hunt:MapSideTrackHuntNode, TransmitModule is nil")
    return
  end
  local LuaPosition = _SP.BaseType.FVector:new(0, 0, 0)
  local LuaRotation = _SP.BaseType.FRotator:new(0, 0, 0)
  local NodeUICfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntNodeUITable, NodeID)
  if NodeUICfg then
    if NodeUICfg.TeleportLocation and not NodeUICfg.TeleportLocation:IsNearlyZero() then
      LuaPosition = NodeUICfg.TeleportLocation
    else
      local NavPointLocationX, NavPointLocationY, NavPointLocationZ = TaskNavModule:GetTagLocation_Hunt(TagID)
      LuaPosition.x = NavPointLocationX
      LuaPosition.y = NavPointLocationY
      LuaPosition.z = NavPointLocationZ
    end
    if NodeUICfg.TeleportRotation then
      LuaRotation = NodeUICfg.TeleportRotation
    end
  end
  if not LuaPosition:IsNearlyZero() then
    local TransmitTransform = _SP.TypeConversion.NewTransform(LuaPosition, LuaRotation)
    TransmitModule:TransmitByTransform(TransmitTransform)
  else
    _SP.Logger.LogWarn("SM_Common_Hunt:MapSideTrackHuntNode, LuaPosition is zero TagID is %s,NodeID is %s", tostring(TagID), tostring(NodeID))
  end
end

function SM_Common_Hunt:MapSideRemoveHuntNodeTrack(TagID, NodeID)
end

function SM_Common_Hunt:GetBossListInternal(HuntConfig, DisabledFollowerIDMap)
  local BossList = {}
  local BattleMonsterSubModule = self:GetOtherSubModule("BattleMonsterSubModule")
  if not BattleMonsterSubModule or not HuntConfig then
    return BossList
  end
  local BossMonsterInstanceID = HuntConfig.BosMonsterInstanceID or 0
  local BossMonsterInfo = self:GetMonsterInfoByInstanceID(BossMonsterInstanceID, BattleMonsterSubModule)
  if BossMonsterInfo then
    BossList[#BossList + 1] = self:BuildMonsterInfo(BossMonsterInfo, self:GetLocalizedText(HuntConfig.ShowLevel), true)
  end
  local FollowGroupID = HuntConfig.FollowGroupID or 0
  local FollowerGroupTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HuntFollowerGroupTable) or {}
  for _, FollowerGroupInfo in pairs(FollowerGroupTable) do
    if FollowerGroupInfo.NodeFollowGroup == FollowGroupID then
      local FollowerID = FollowerGroupInfo.ID
      if not DisabledFollowerIDMap or not DisabledFollowerIDMap[FollowerID] then
        for _, PositionTagValue in pairs(FollowerGroupInfo.PositionTag or {}) do
          local MonsterInstanceID = self:GetMonsterInstanceIDFromFollowerPositionTag(PositionTagValue)
          local MonsterInfo = self:GetMonsterInfoByInstanceID(MonsterInstanceID, BattleMonsterSubModule)
          if MonsterInfo then
            BossList[#BossList + 1] = self:BuildMonsterInfo(MonsterInfo, self:GetLocalizedText(FollowerGroupInfo.ShowLevel), false)
          end
        end
      end
    end
  end
  return BossList
end

function SM_Common_Hunt:BuildMonsterInfo(MonsterInfo, LevelText, IsBoss)
  local HeadIconConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MonsterIconTable, MonsterInfo and MonsterInfo.IconID or 0)
  return {
    IsBoss = IsBoss,
    IconPath = HeadIconConfig and HeadIconConfig.IconPath or "",
    Level = LevelText,
    ElementResistanceList = MonsterInfo and MonsterInfo.ElementResistance or {}
  }
end

function SM_Common_Hunt:GetMonsterInfoByInstanceID(MonsterInstanceID, BattleMonsterSubModule)
  if MonsterInstanceID <= 0 then
    return nil
  end
  local MonsterArcheTypeID = BattleMonsterSubModule:GetBattleMonsterArcheTypeIDByInstanceID(MonsterInstanceID) or 0
  if MonsterArcheTypeID <= 0 then
    return nil
  end
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MonsterInfoTable, MonsterArcheTypeID)
end

function SM_Common_Hunt:GetMonsterInstanceIDFromFollowerPositionTag(PositionTagValue)
  if nil == PositionTagValue or "" == PositionTagValue then
    return 0
  end
  local PositionTagPartList = _SP.SPUtil.split(tostring(PositionTagValue), "=")
  if PositionTagPartList and #PositionTagPartList > 0 then
    local MonsterInstanceID = tonumber(PositionTagPartList[1]) or 0
    return MonsterInstanceID
  end
  return 0
end

function SM_Common_Hunt:GetLocalizedText(TextID)
  if nil == TextID or 0 == TextID or "" == TextID then
    return "\230\151\160\233\133\141\231\189\174"
  end
  return _SP.MultiLanguageManager:GetLanguageTransData(TextID) or "\233\133\141\231\189\174\233\148\153\232\175\175"
end

function SM_Common_Hunt:GetNodeMonsterInfoList(NodeID)
  local System = self:GetHunterSystem()
  if System then
    return System:GetNodeMonsterInfoList(NodeID)
  end
  return {}
end

function SM_Common_Hunt:RequestCurKilledBossReward()
  local HuntObject = self:GetCurrentHuntObject()
  if not HuntObject then
    return
  end
  local NetWorkSystem = self:GetSubModuleSystem("Network")
  if not NetWorkSystem then
    return
  end
  local CurStageID = HuntObject:GetStageID()
  local BossStageID = HuntObject:GetBossNodeStageID()
  if CurStageID == BossStageID then
    NetWorkSystem:ReqUnlockNode(HuntObject:GetHuntID(), BossStageID)
  end
end

function SM_Common_Hunt:GetAllBagHuntIDList()
  local HuntMap = self:GetAllBagHuntObjects()
  local HuntIDList = {}
  for HuntID, _ in pairs(HuntMap) do
    HuntIDList[#HuntIDList + 1] = HuntID
  end
  table.sort(HuntIDList)
  return HuntIDList
end

function SM_Common_Hunt:OpenHuntBagUI_KilledBoss()
  local HuntIDList = self:GetAllBagHuntIDList()
  if HuntIDList and next(HuntIDList) then
    local SelectIndex = -1
    for index, HuntID in ipairs(HuntIDList) do
      local HuntObject = self:GetHuntObject(HuntID)
      if HuntObject then
        SelectIndex = index
        break
      end
    end
    if SelectIndex < 0 then
      _SP.Logger.Log("SM_Common_Hunt:OpenHuntBagUI_KilledBoss no Boss can Select")
      return
    end
    local Data = {
      ContextType = 2,
      HuntEnterType = "1",
      SelectIndex = SelectIndex
    }
    _SP.SystemFunctionController:SwitchDependentGroup("HuntDetailUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "HuntDetailUI", Data, false)
  end
end

function SM_Common_Hunt:GetHuntRewardInfoList(HuntID)
  if not HuntID then
    return {}
  end
  local RewardShow
  local hunt_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HuntTable, HuntID)
  if hunt_cfg and hunt_cfg.DropID then
    local DropRewardShow = _SP.UIManager.UIFunctionLibrary:GetDropRewardShow(hunt_cfg.DropID) or {}
    if DropRewardShow then
      RewardShow = DropRewardShow
    end
  end
  if not RewardShow then
    local hunt_uiCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntUITable, HuntID)
    if hunt_uiCfg and hunt_uiCfg.RewardShow then
      RewardShow = hunt_uiCfg.RewardShow
    end
  end
  local RewardInfoList = {}
  if RewardShow then
    for _, Seg in ipairs(RewardShow) do
      local Pair = _SP.SPUtil.split(Seg, "=")
      if #Pair >= 2 then
        local ItemID = tonumber(Pair[1])
        local Count = tonumber(Pair[2])
        if ItemID and Count then
          local RewardInfo = {ItemID = ItemID, ItemNum = Count}
          table.insert(RewardInfoList, RewardInfo)
        end
      end
    end
  end
  return RewardInfoList
end

function SM_Common_Hunt:GetHuntNodeNameByTagID(TagID)
  if not TagID or not self.TaskNavModule then
    return ""
  end
  local TaskType, TaskID = self.TaskNavModule:GetTaskByActionID_Hunt(TagID)
  if TaskType and TaskID and self.TaskToNodeID[TaskType] and self.TaskToNodeID[TaskType][TaskID] then
    local NodeID = self.TaskToNodeID[TaskType][TaskID]
    local NodeUICfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntNodeUITable, NodeID)
    if NodeUICfg and NodeUICfg.CardNameID then
      return _SP.MultiLanguageManager:GetLanguageTransData(NodeUICfg.CardNameID)
    end
  end
  return ""
end

function SM_Common_Hunt:TrackDataReport_Hunt_InvestigationNodeTeleport(NodeID)
  local NodeCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HuntNodeTable, NodeID)
  local HuntID = tonumber(NodeCfg and NodeCfg.HuntID) or 0
  local HuntObject = self:GetHuntObject(HuntID)
  if HuntObject then
    local config = _SP.TrackSystem.Config
    local event_data = _SP.TrackSystem:GetEventDataFromPool()
    event_data.hunt_id = HuntID
    event_data.conclusion_node_id = HuntObject:GetBossNodeID() or 0
    event_data.investigation_node_id = NodeID
    _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Hunt, config.SubCategoryType.Investigation_Node_Teleport, event_data)
  else
    _SP.Logger.LogWarn("SM_Common_Hunt:TrackDataReport_Hunt_InvestigationNodeTeleport HuntObject is nil,HuntID is %q, NodeID is %q", HuntID, NodeID)
  end
end

return SM_Common_Hunt
