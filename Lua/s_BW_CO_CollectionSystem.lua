local s_BW_CO_CollectionSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local LogPrefixStr = "[CollectionObjSystem]"
local EnmTextCode_0 = 0
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_CollectionObject/SMC_BW_CollectionObject")
local Util = require("Module/MainModule_BigWorld/SM_BW_CollectionObject/ModuleSystem/lt_BW_CO_CollectionUtil")

function s_BW_CO_CollectionSystem:OnConstruct(WaitingList)
  self.CollectionGetListRspEventId = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_COLLECTION_GET_LIST.cmd, self, self.OnCollectionGetListFromServer)
  self.CollectionOperateRspEventId = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_COLLECTION_OPERATE.cmd, self, self.OnCollectionObectOperateFromServer)
  self.CollectionNTFRspEventId = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_COLLECTION_DATA_NTF.cmd, self, self.OnCollectionNtfFromServer)
  self.CollectionStateRefreshDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CollectionStatisticsDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.PendingOperateObject = {}
  self.PendingCollectionServerItems = {}
  self.PendingCollectionGetListRequestCount = 0
  self.CollectionGetListQueue = {}
  self.ActiveCollectionGetListRequest = nil
  self.SyncedCollectionMapIDs = {}
  self:SetInFight(false)
  self.ShouldLockAllInstances = false
  self.InWantedPoster = false
  self.bGlobalHide = false
  local CollectSystemConstTable = _SP.DataManager.DBConfig.TableType.C_CollectSystemConst
  local CollectSystemConst = _SP.DataManager:GetTableRowByID(CollectSystemConstTable, 1)
  if nil ~= CollectSystemConst then
    SubModuleConfig.DestroyState = CollectSystemConst.DestroyStateID
    SubModuleConfig.ExitInteractiveState = CollectSystemConst.ExitInteractiveState
    SubModuleConfig.LockState = CollectSystemConst.LockStateID
    SubModuleConfig.OperatedStartState = CollectSystemConst.OperatedInitialStateID
    SubModuleConfig.OperatedState = CollectSystemConst.OperatedStateID
    SubModuleConfig.StartLockPickingStateID = CollectSystemConst.StartLockPickingStateID
    SubModuleConfig.FlyState = CollectSystemConst.FlyStateID
    SubModuleConfig.FlyTime = CollectSystemConst.FlyTime
    SubModuleConfig.ServerLockState = CollectSystemConst.ServerLockStateID
    SubModuleConfig.ServerUnlockState = CollectSystemConst.ServerUnlockedStateID
    SubModuleConfig.ServerUnlockLogicEvent = CollectSystemConst.ServerUnlockLogicEvent
    SubModuleConfig.AutoOperateLogicEvent = CollectSystemConst.AutoOperateLogicEvent
    SubModuleConfig.AutoOperateFlyRange = CollectSystemConst.AutoCollectRange
    SubModuleConfig.AutoOperateFlyNum = CollectSystemConst.AutoCollectNum
    SubModuleConfig.CollectSuccessLogicKey = CollectSystemConst.CollectSuccessLogicEvent
    SubModuleConfig.CollectFailedRestartKey = CollectSystemConst.RestartOnCollectFailedKey
    SubModuleConfig.FlyLogicKey = CollectSystemConst.FlyLogicEvent
    SubModuleConfig.LockLogicKey = CollectSystemConst.LockLogicEvent
    SubModuleConfig.UnlocLogicKeyPrefix = CollectSystemConst.UnlockLogicEvent .. "_"
    SubModuleConfig.ExceedLimitTipsID = CollectSystemConst.ExceedLimitTipsID
    SubModuleConfig.PreloadAssetPath = CollectSystemConst.PreloadAssetPath
  else
    _SP.Logger.LogCfgError("C_CollectSystemConst", 1, nil, "OnConstruct can't find CollectSystemConst for from CollectSystemConstTable")
  end
  self.WorldCollectClientDataWaitingHandle = WaitingList:RegisterWaitingList("CollectionWorldClientData")
  local WorldCollectClientData = _SP.DataManager.DBConfig.TableType.C_WorldCollectClientData
  _SP.DataManager:LoadTable(WorldCollectClientData, self, self.OnWorldCollectClientDataLoaded)
  self.CollectionObjectTableWaitingHandle = WaitingList:RegisterWaitingList("CollectionObjectInstanceTable")
  local CollectionObjectTable = _SP.DataManager.DBConfig.TableType.P_CollectionTable
  _SP.DataManager:LoadTable(CollectionObjectTable, self, self.OnCollectionObjectTableLoaded)
  self.WorldCollectObjTableWaitingHandle = WaitingList:RegisterWaitingList("WorldCollectObjTable")
  local WorldCollectObjTable = _SP.DataManager.DBConfig.TableType.P_WorldCollectObjTable
  _SP.DataManager:LoadTable(WorldCollectObjTable, self, self.OnWorldCollectObjTableLoaded)
end

function s_BW_CO_CollectionSystem:OnInitialize(WaitingList)
  self.ShouldLockAllInstances = false
  self.WorldSystem = self:GetSubModuleOtherSystem("WorldCollectionSystem")
  self.DynamicSystem = self:GetSubModuleOtherSystem("DynamicCollectionSystem")
  self.UISystem = self:GetSubModuleOtherSystem("CollectionUISystem")
  local WorldEnemyEncounter = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
  if nil ~= WorldEnemyEncounter then
    self.DelegateHandle_OnBattleStarted = WorldEnemyEncounter:RegisterOnWorldBattleStarted(self, self.OnBattleStarted)
    self.DelegateHandle_OnBattleFinished = WorldEnemyEncounter:RegisterOnWorldBattleFinished(self, self.OnBattleFinished)
  else
    self.OnWorldStateEnterHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnWorldStateEnter)
    self.OnWorldStateLeaveHandle = _SP.WorldStateSystem:RegisterOnWorldStateLeave(self, self.OnWorldStateLeave)
  end
  self.SystemStateObserver = self:GetOtherSubModule("SystemStateObserver")
  if self.SystemStateObserver then
    self.CollectionObjectEnableHandle = self.SystemStateObserver:RegisterOnFunctionalStateChanged(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.CollectionObject, self, self.OnCollectionObjectEnableChanged)
  end
end

function s_BW_CO_CollectionSystem:OnInitializeNetworkData(WaitingList)
  self.CollectionDataWaitingHandle = WaitingList:RegisterWaitingList("CollectionServerData")
  self:RequestInitialCollectionData()
end

function s_BW_CO_CollectionSystem:OnActive(waitingList)
  self:DrainPendingCollectionServerItems()
end

function s_BW_CO_CollectionSystem:OnClear(waitingList)
  local PendingRequests = self.CollectionGetListQueue
  self.CollectionGetListQueue = {}
  self.SyncedCollectionMapIDs = {}
  local ActiveRequest = self.ActiveCollectionGetListRequest
  if nil ~= ActiveRequest then
    ActiveRequest.Cancelled = true
  end
  self:FinishCollectionDataWaiting()
  self:SetInFight(false)
  self.ShouldLockAllInstances = false
  self.InWantedPoster = false
  self.bGlobalHide = false
  self.PendingOperateObject = {}
  self.PendingCollectionServerItems = {}
  self.PendingCollectionGetListRequestCount = 0
  if nil ~= ActiveRequest and nil ~= ActiveRequest.Categories then
    self.CollectionStatisticsDelegate:Broadcast(ActiveRequest.BlockList[1], ActiveRequest.Categories, self:BuildZeroCountList(ActiveRequest.Categories), self:BuildZeroCountList(ActiveRequest.Categories))
  end
  for _, Request in ipairs(PendingRequests) do
    if nil ~= Request.Categories then
      self.CollectionStatisticsDelegate:Broadcast(Request.BlockList[1], Request.Categories, self:BuildZeroCountList(Request.Categories), self:BuildZeroCountList(Request.Categories))
    end
  end
end

function s_BW_CO_CollectionSystem:OnUnInitialize()
  if self.DelegateHandle_OnBattleStarted ~= nil then
    local WorldEnemyEncounter = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
    if nil ~= WorldEnemyEncounter then
      WorldEnemyEncounter:UnRegisterOnWorldBattleStarted(self.DelegateHandle_OnBattleStarted)
      WorldEnemyEncounter:UnRegisterOnWorldBattleFinished(self.DelegateHandle_OnBattleFinished)
    end
  end
  self.DelegateHandle_OnBattleStarted = nil
  self.DelegateHandle_OnBattleFinished = nil
  if nil ~= self.OnWorldStateEnterHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnWorldStateEnterHandle)
    _SP.WorldStateSystem:UnRegisterOnWorldStateLeave(self.OnWorldStateLeaveHandle)
  end
  self.OnWorldStateEnterHandle = nil
  self.OnWorldStateLeaveHandle = nil
  _SP.NetWork:UnRegisterNetHandler(self.CollectionGetListRspEventId)
  self.CollectionGetListRspEventId = nil
  _SP.NetWork:UnRegisterNetHandler(self.CollectionOperateRspEventId)
  self.CollectionOperateRspEventId = nil
  _SP.NetWork:UnRegisterNetHandler(self.CollectionNTFRspEventId)
  self.CollectionNTFRspEventId = nil
  self.CollectionGetListQueue = {}
  self.ActiveCollectionGetListRequest = nil
  self.SyncedCollectionMapIDs = {}
  if nil ~= self.CollectionObjectEnableHandle then
    self.SystemStateObserver:UnRegisterOnFunctionalStateChanged(self.CollectionObjectEnableHandle)
    self.CollectionObjectEnableHandle = nil
  end
  self.WorldSystem = nil
  self.DynamicSystem = nil
  self.UISystem = nil
end

function s_BW_CO_CollectionSystem:GetWorldSystem()
  if self.WorldSystem == nil then
    self.WorldSystem = self:GetSubModuleOtherSystem("WorldCollectionSystem")
  end
  return self.WorldSystem
end

function s_BW_CO_CollectionSystem:GetDynamicSystem()
  if self.DynamicSystem == nil then
    self.DynamicSystem = self:GetSubModuleOtherSystem("DynamicCollectionSystem")
  end
  return self.DynamicSystem
end

function s_BW_CO_CollectionSystem:GetUISystem()
  if self.UISystem == nil then
    self.UISystem = self:GetSubModuleOtherSystem("CollectionUISystem")
  end
  return self.UISystem
end

function s_BW_CO_CollectionSystem:OnCoreTick(DeltaTime)
  if self.ParentSubModule:IsGlobalSystemPauseActive(UE.ESPGameSystemPauseType.UIOpen) then
    return
  end
  for ServerID, RetryTime in pairs(self.PendingOperateObject) do
    RetryTime = RetryTime - DeltaTime
    self.PendingOperateObject[ServerID] = RetryTime
    if RetryTime <= 0 then
      self.WorldSystem:OnRetryPendingOperateObject(ServerID)
      self.DynamicSystem:OnRetryPendingOperateObject(ServerID)
    end
  end
end

function s_BW_CO_CollectionSystem:OnWorldCollectClientDataLoaded(TableName)
  self.WorldClientDataTable = _SP.DataManager:GetTable(TableName)
  if self.WorldCollectClientDataWaitingHandle ~= nil then
    self.WorldCollectClientDataWaitingHandle:OnWaitingOver()
    self.WorldCollectClientDataWaitingHandle = nil
  end
end

function s_BW_CO_CollectionSystem:OnCollectionObjectTableLoaded(TableName)
  self.CollectionObjectTable = _SP.DataManager:GetTable(TableName)
  if self.CollectionObjectTableWaitingHandle ~= nil then
    self.CollectionObjectTableWaitingHandle:OnWaitingOver()
    self.CollectionObjectTableWaitingHandle = nil
  end
end

function s_BW_CO_CollectionSystem:OnWorldCollectObjTableLoaded(TableName)
  self.WorldCollectObjTable = _SP.DataManager:GetTable(TableName)
  if self.WorldCollectObjTableWaitingHandle ~= nil then
    self.WorldCollectObjTableWaitingHandle:OnWaitingOver()
    self.WorldCollectObjTableWaitingHandle = nil
  end
end

function s_BW_CO_CollectionSystem:RequestInitialCollectionData()
  if self.WorldCollectObjTable == nil or nil == self.WorldClientDataTable then
    self:LogError("RequestInitialCollectionData collection tables are not loaded")
    self:FinishCollectionDataWaiting()
    return
  end
  local WorldRegion = _SP.ModuleManager:GetSubModule("WorldRegionModule")
  if nil == WorldRegion then
    self:LogError("RequestInitialCollectionData WorldRegionModule is nil")
    self:FinishCollectionDataWaiting()
    return
  end
  self:SendCollectionGetListRequests(WorldRegion:GetCurrentWorldMapIDs())
end

function s_BW_CO_CollectionSystem:SendCollectionGetListRequests(BlockIDs)
  local MaxBlockCount = SubModuleConfig.MaxBlockCount
  local TotalCount = #(BlockIDs or {})
  if 0 == TotalCount then
    self:FinishCollectionDataWaiting()
    return
  end
  local BlockIDStrings = {}
  for _, BlockID in ipairs(BlockIDs) do
    table.insert(BlockIDStrings, tostring(BlockID))
  end
  self:Log(string.format("SendCollectionGetListRequests block_ids=[%s]", table.concat(BlockIDStrings, ",")))
  if MaxBlockCount < TotalCount then
    self:LogError(string.format("Collection block count %d exceeds max %d, split requests", TotalCount, MaxBlockCount))
  end
  self.PendingCollectionGetListRequestCount = self.PendingCollectionGetListRequestCount + math.ceil(TotalCount / MaxBlockCount)
  for StartIndex = 1, TotalCount, MaxBlockCount do
    local BlockList = {}
    local EndIndex = math.min(StartIndex + MaxBlockCount - 1, TotalCount)
    for Index = StartIndex, EndIndex do
      table.insert(BlockList, BlockIDs[Index])
    end
    self.CollectionGetListQueue[#self.CollectionGetListQueue + 1] = {BlockList = BlockList}
  end
  self:SendNextCollectionGetListRequest()
end

function s_BW_CO_CollectionSystem:SendNextCollectionGetListRequest()
  while self.ActiveCollectionGetListRequest == nil and #self.CollectionGetListQueue > 0 do
    local Request = table.remove(self.CollectionGetListQueue, 1)
    local MapID = Request.BlockList[1]
    if nil ~= Request.Categories and self.SyncedCollectionMapIDs[MapID] then
      local TotalCounts, CompletedCounts = self:GetCollectionStatisticsList(MapID, Request.Categories)
      self.CollectionStatisticsDelegate:Broadcast(MapID, Request.Categories, TotalCounts, CompletedCounts)
    else
      self.ActiveCollectionGetListRequest = Request
      _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_COLLECTION_GET_LIST, {
        block_list = Request.BlockList,
        skip_dynamic = nil ~= Request.Categories
      }, false, false, nil)
    end
  end
end

function s_BW_CO_CollectionSystem:QueryCollectionStatistics(MapID, Categories)
  if self.SyncedCollectionMapIDs[MapID] then
    self:DrainPendingCollectionServerItems()
    local TotalCounts, CompletedCounts = self:GetCollectionStatisticsList(MapID, Categories)
    self.CollectionStatisticsDelegate:Broadcast(MapID, Categories, TotalCounts, CompletedCounts)
    return
  end
  self.CollectionGetListQueue[#self.CollectionGetListQueue + 1] = {
    BlockList = {MapID},
    Categories = Categories
  }
  self:SendNextCollectionGetListRequest()
end

function s_BW_CO_CollectionSystem:GetCollectionStatisticsList(MapID, Categories, StatusMap)
  local WorldSystem = self:GetWorldSystem()
  local TotalCounts = {}
  local CompletedCounts = {}
  for Index, Category in ipairs(Categories) do
    TotalCounts[Index], CompletedCounts[Index] = WorldSystem:GetCollectionStatistics(MapID, Category, StatusMap)
  end
  return TotalCounts, CompletedCounts
end

function s_BW_CO_CollectionSystem:BuildZeroCountList(Categories)
  local Counts = {}
  for Index = 1, #Categories do
    Counts[Index] = 0
  end
  return Counts
end

function s_BW_CO_CollectionSystem:FinishCollectionDataWaiting()
  if self.CollectionDataWaitingHandle ~= nil then
    self.CollectionDataWaitingHandle:OnWaitingOver()
    self.CollectionDataWaitingHandle = nil
  end
end

function s_BW_CO_CollectionSystem:DrainPendingCollectionServerItems()
  local PendingItems = self.PendingCollectionServerItems
  self.PendingCollectionServerItems = {}
  for _, ItemInfo in ipairs(PendingItems) do
    self:DispatchCollectionItem(ItemInfo)
  end
end

function s_BW_CO_CollectionSystem:OnCollectionGetListFromServer(msgInfo)
  local Request = self.ActiveCollectionGetListRequest
  if nil == Request then
    self:LogError("OnCollectionGetListFromServer has no pending request")
    return
  end
  if Request.Cancelled then
    self.ActiveCollectionGetListRequest = nil
    self:SendNextCollectionGetListRequest()
    return
  end
  local TotalCounts, CompletedCounts
  if msgInfo.result == EnmTextCode_0 then
    self:Log(string.format("GetList : %d", #(msgInfo.item_list or {})))
    if nil ~= Request.Categories then
      local StatusMap = {}
      for _, Item in ipairs(msgInfo.item_list or {}) do
        if Util.IsStaticCollectionUID(Item.uniq_id) then
          StatusMap[Item.uniq_id] = Item.status
        end
      end
      TotalCounts, CompletedCounts = self:GetCollectionStatisticsList(Request.BlockList[1], Request.Categories, StatusMap)
    else
      local WorldSystem = self:GetWorldSystem()
      for _, MapID in ipairs(Request.BlockList) do
        for _, IDs in pairs(WorldSystem.CollectionStatisticsIDs[MapID] or {}) do
          for _, StaticID in ipairs(IDs) do
            WorldSystem.CollectionStatisticsStatus[StaticID] = nil
          end
        end
      end
      for _, Item in ipairs(msgInfo.item_list or {}) do
        self:DispatchCollectionItem(Item)
      end
      for _, MapID in ipairs(Request.BlockList) do
        self.SyncedCollectionMapIDs[MapID] = true
      end
    end
  else
    self:LogError(string.format("OnCollectionGetListFromServer ret is %s", msgInfo.result))
    if nil ~= Request.Categories then
      TotalCounts = self:BuildZeroCountList(Request.Categories)
      CompletedCounts = self:BuildZeroCountList(Request.Categories)
    end
  end
  if nil == Request.Categories then
    self.PendingCollectionGetListRequestCount = self.PendingCollectionGetListRequestCount - 1
    if 0 == self.PendingCollectionGetListRequestCount then
      self:FinishCollectionDataWaiting()
    end
  end
  self.ActiveCollectionGetListRequest = nil
  if nil ~= Request.Categories then
    self.CollectionStatisticsDelegate:Broadcast(Request.BlockList[1], Request.Categories, TotalCounts, CompletedCounts)
  end
  self:SendNextCollectionGetListRequest()
end

function s_BW_CO_CollectionSystem:RegisterOnCollectionStateRefreshDelegate(LuaObject, Callback, ...)
  return self.CollectionStateRefreshDelegate:Register(LuaObject, Callback, ...)
end

function s_BW_CO_CollectionSystem:UnRegisterOnCollectionStateRefreshDelegate(BindID)
  self.CollectionStateRefreshDelegate:UnRegister(BindID)
end

function s_BW_CO_CollectionSystem:RegisterOnCollectionStatisticsDelegate(LuaObject, Callback, ...)
  return self.CollectionStatisticsDelegate:Register(LuaObject, Callback, ...)
end

function s_BW_CO_CollectionSystem:UnRegisterOnCollectionStatisticsDelegate(BindID)
  self.CollectionStatisticsDelegate:UnRegister(BindID)
end

function s_BW_CO_CollectionSystem:DispatchCollectionItem(ItemInfo)
  if nil == ItemInfo or nil == ItemInfo.uniq_id then
    self:LogWarn("DispatchCollectionItem missing uniq_id")
    return
  end
  if nil == self.WorldSystem or nil == self.DynamicSystem then
    table.insert(self.PendingCollectionServerItems, ItemInfo)
    return
  end
  if Util.IsDynamicCollectionUID(ItemInfo.uniq_id) then
    self:GetDynamicSystem():AddServerItem(ItemInfo)
    return
  end
  if nil == ItemInfo.status then
    self:LogWarn(string.format("DispatchCollectionItem static ID=%s missing status", tostring(ItemInfo.uniq_id)))
    return
  end
  local StaticItemInfo = self.WorldSystem:GetOrCreateServerItem(ItemInfo.uniq_id)
  if nil == StaticItemInfo then
    self:LogError(string.format("DispatchCollectionItem static item create failed, ID=%s", tostring(ItemInfo.uniq_id)))
    return
  end
  self.WorldSystem:OnStaticStatusChanged(ItemInfo.uniq_id, ItemInfo.status)
  if not Util.IsDestroyedStatus(ItemInfo.status) and self:FilterWantedPoster(StaticItemInfo) == false then
    self:PrintItemInfo(StaticItemInfo, false)
  end
end

function s_BW_CO_CollectionSystem:OnCollectionNtfFromServer(msgInfo)
  if #msgInfo.delete_uid > 0 then
    for _, ToDeleteUUID in pairs(msgInfo.delete_uid) do
      self.PendingOperateObject[ToDeleteUUID] = nil
      if Util.IsDynamicCollectionUID(ToDeleteUUID) then
        self:GetDynamicSystem():DestroyObjectInternal(ToDeleteUUID, true)
      else
        self:GetWorldSystem():OnStaticStatusChanged(ToDeleteUUID, SubModuleConfig.EnmCollectionStatus.ECS_DESTROYED)
      end
    end
  end
  if #msgInfo.ntf_list > 0 then
    for k, v in pairs(msgInfo.ntf_list) do
      if Util.IsDestroyedStatus(v.status) then
        self.PendingOperateObject[v.uniq_id] = nil
      end
      self:DispatchCollectionItem(v)
    end
  end
end

function s_BW_CO_CollectionSystem:OnCollectionObectOperateFromServer(msgInfo)
  if nil == msgInfo then
    self:LogWarn("OnCollectionObectOperateFromServer msginfo == nil")
    return
  end
  if nil == msgInfo.collection_item then
    self:LogWarn("OnCollectionObectOperateFromServer msginfo.collection_item == nil")
    return
  end
  self:Log(string.format("OnCollectionObectOperateFromServer Result:%s, UUID:%d", tostring(msgInfo.result), msgInfo.collection_item.uniq_id))
  local uniq_id = msgInfo.collection_item.uniq_id
  if nil ~= uniq_id and nil ~= self.PendingOperateObject[uniq_id] then
    self.PendingOperateObject[uniq_id] = nil
  end
  local EnmResult = SubModuleConfig.EnmCollectionOperateResult
  if msgInfo.result == EnmResult.SUCCESS then
    if Util.IsDynamicCollectionUID(uniq_id) then
      self:PrintItemInfo(msgInfo.collection_item, true)
      self:GetDynamicSystem():OperateCollectionObjectInfo(uniq_id, msgInfo.collection_item)
    else
      self:GetWorldSystem():OperateCollectionObjectInfo(uniq_id, msgInfo.collection_item)
    end
  elseif msgInfo.result == EnmResult.EXCEED_LIMIT then
    self:Log(string.format("Collect Object Operate Exceed Limit! result is %s", msgInfo.result))
    if self:GetOtherSubModule("Popup") and nil ~= SubModuleConfig.ExceedLimitTipsID then
      self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(SubModuleConfig.ExceedLimitTipsID)
    end
    self:GetWorldSystem():OnOperateExceedLimit(uniq_id)
    self:GetDynamicSystem():OnOperateExceedLimit(uniq_id)
  elseif msgInfo.result == EnmResult.SERVER_FAIL_1 or msgInfo.result == EnmResult.SERVER_FAIL_2 then
    self:GetWorldSystem():OnOperateServerFail(uniq_id)
    self:GetDynamicSystem():OnOperateServerFail(uniq_id)
  else
    self:LogWarn(string.format("OnCollectionObectOperateFromServer result is %s", msgInfo.result))
    if msgInfo.result == EnmResult.NOT_EXISTS then
      self:LogWarn("Collect Object does not exists!")
    elseif msgInfo.result == EnmResult.INVALID_OP then
      self:LogWarn("Invalid operate type!")
    elseif msgInfo.result == EnmResult.INVALID_STATE then
      self:LogWarn("Invalid Collect Object State!")
    else
      self:LogWarn(string.format("Undefined server errorcode [%s]!", tostring(msgInfo.result)))
    end
    self:GetWorldSystem():OnOperateFailed(uniq_id)
    self:GetDynamicSystem():OnOperateFailed(uniq_id)
  end
  self.CollectionStateRefreshDelegate:Broadcast()
end

function s_BW_CO_CollectionSystem:ClearPendingOperateObject(InServerID)
  self.PendingOperateObject[InServerID] = nil
end

function s_BW_CO_CollectionSystem:Send_CS_COLLECTION_OPERATE_Req(InCollectionObject)
  if InCollectionObject.FromID and InCollectionObject.ServerID then
    self:Log(string.format("Obj: %d:%d Send CS_COLLECTION_OPERATE", InCollectionObject.FromID, InCollectionObject.ServerID))
    local msgInfo = {
      uniq_id = InCollectionObject.ServerID,
      type = 0,
      op = 1,
      param_place_hold = 0
    }
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_COLLECTION_OPERATE, msgInfo, false, false, nil)
    self.PendingOperateObject[InCollectionObject.ServerID] = SubModuleConfig.OperateTimeoutTime
    InCollectionObject.Delegate_OnEnterOperateState:UnBind()
  else
    self:LogWarn("Send_CS_COLLECTION_OPERATE_Req InCollectionObject.FromID or InCollectionObject.ServerID is nil")
  end
end

function s_BW_CO_CollectionSystem:GetCollectionObjByUUID(uuid)
  local WorldSystem = self:GetWorldSystem()
  local instance = WorldSystem.CollectionObjList[uuid]
  if nil ~= instance then
    return instance
  end
  local DynamicSystem = self:GetDynamicSystem()
  return DynamicSystem.CollectionObjList[uuid]
end

function s_BW_CO_CollectionSystem:OnWorldStateEnter(FromWorldState, ToWorldState)
  if ToWorldState.EWS == UE.EWorldState.EWS_PreFight then
    self:ConfirmBattleStarted()
  end
end

function s_BW_CO_CollectionSystem:OnWorldStateLeave(FromWorldState, ToWorldState)
  if ToWorldState.EWS == UE.EWorldState.EWS_PostFight or ToWorldState.EWS == UE.EWorldState.EWS_Die then
    self:ConfirmBattleFinished()
  end
end

function s_BW_CO_CollectionSystem:OnBattleStarted(BattleType)
  self:ConfirmBattleStarted()
end

function s_BW_CO_CollectionSystem:OnBattleFinished(BattleType, BattleResult)
  self:ConfirmBattleFinished()
end

function s_BW_CO_CollectionSystem:ConfirmBattleStarted()
  self:Log("ConfirmBattleStarted")
  if self:IsInFight() == false then
    self:TryLockAllObjects()
    self:SetInFight(true)
  end
end

function s_BW_CO_CollectionSystem:ConfirmBattleFinished()
  self:Log("ConfirmBattleFinished")
  if self:IsInFight() == true then
    self:TryUnlockAllObjects()
    self:SetInFight(false)
    self:GetDynamicSystem():RequeueRetainedBattleCandidates()
  end
end

function s_BW_CO_CollectionSystem:SetInFight(InValue)
  self.InFight = InValue
end

function s_BW_CO_CollectionSystem:IsInFight()
  return self.InFight == true
end

function s_BW_CO_CollectionSystem:TryLockAllObjects()
  if self.InWantedPoster == true then
    return
  end
  if self.ShouldLockAllInstances == false then
    self:Log("Enter Fight State, Lock All Collection Objects")
    self.ShouldLockAllInstances = true
    self:GetWorldSystem():LockAllObjects()
    self:GetDynamicSystem():LockAllObjects()
  end
end

function s_BW_CO_CollectionSystem:TryUnlockAllObjects()
  if self.InWantedPoster == true then
    return
  end
  if true == self.ShouldLockAllInstances then
    self:Log("Leave Fight State, Unlock All Collection Objects")
    self.ShouldLockAllInstances = false
    self:GetWorldSystem():UnlockAllObjects()
    self:GetDynamicSystem():UnlockAllObjects()
  end
end

function s_BW_CO_CollectionSystem:IsGlobalHide()
  return self.bGlobalHide
end

function s_BW_CO_CollectionSystem:OnCollectionObjectEnableChanged(bDisable)
  if self.bGlobalHide == bDisable then
    return
  end
  self.bGlobalHide = bDisable
  self:Log(string.format("OnCollectionObjectEnableChanged, bGlobalHide=%s", tostring(self.bGlobalHide)))
  self:GetWorldSystem():OnGlobalHide(bDisable)
  self:GetDynamicSystem():OnGlobalHide(bDisable)
end

function s_BW_CO_CollectionSystem:SetCollectObjLoadDist(InDist)
  self:GetWorldSystem():SetCollectObjLoadDist(InDist)
end

function s_BW_CO_CollectionSystem:SetSkyCollectObjLoadDist(InDist)
  self:GetWorldSystem():SetSkyCollectObjLoadDist(InDist)
end

function s_BW_CO_CollectionSystem:SetCalcDistanceMaxNum(InValue)
  self:GetWorldSystem():SetCalcDistanceMaxNum(InValue)
end

function s_BW_CO_CollectionSystem:SetCalcDistanceTimeInterval(InValue)
  self:GetWorldSystem():SetCalcDistanceTimeInterval(InValue)
end

function s_BW_CO_CollectionSystem:FilterWantedPoster(InItemInfo)
  if self.InWantedPoster == true then
    if InItemInfo.is_unlock == false then
      return true
    end
    if self.CollectionObjectTable == nil then
      return false
    end
    local configData = self:GetTableConfigData(InItemInfo.cfg_id)
    if nil ~= configData then
      return not configData.WantedPosterUsed
    end
  end
  return false
end

function s_BW_CO_CollectionSystem:InitWantedPosterCollectionList(InSubRegionIDs)
  self.InWantedPoster = true
  self:SendCollectionGetListRequests(InSubRegionIDs)
end

function s_BW_CO_CollectionSystem:GetNearestObjTransform()
  local WorldTrans, WorldDist = self:GetWorldSystem():GetNearestCandidate()
  local DynamicTrans, DynamicDist = self:GetDynamicSystem():GetNearestCandidate()
  if nil == WorldDist then
    return DynamicTrans
  end
  if nil == DynamicDist then
    return WorldTrans
  end
  if WorldDist <= DynamicDist then
    return WorldTrans
  end
  return DynamicTrans
end

function s_BW_CO_CollectionSystem:GetNearestRadarObjInfo()
  if self:IsInFight() == true then
    return nil, nil
  end
  local WorldID, WorldDist = self:GetWorldSystem():GetNearestRadarCandidate()
  local DynamicID, DynamicDist = self:GetDynamicSystem():GetNearestRadarCandidate()
  if nil == WorldDist then
    return DynamicID, DynamicDist
  end
  if nil == DynamicDist then
    return WorldID, WorldDist
  end
  if WorldDist <= DynamicDist then
    return WorldID, WorldDist
  end
  return DynamicID, DynamicDist
end

function s_BW_CO_CollectionSystem:GetObjTransform(InLocateID)
  local result = self:GetWorldSystem():GetObjTransformByLocateID(InLocateID)
  if nil ~= result then
    return result
  end
  return self:GetDynamicSystem():GetObjTransformByLocateID(InLocateID)
end

function s_BW_CO_CollectionSystem:GetTableConfigData(templatID)
  local configData = self.CollectionObjectTable[templatID]
  return configData
end

function s_BW_CO_CollectionSystem:GetGMInfo()
  return self:GetWorldSystem():GetGMInfo()
end

function s_BW_CO_CollectionSystem:PrintItemInfo(InItemInfo, ForceLog)
  if nil == InItemInfo then
    return
  end
  local logStr = string.format("ItemInfo: uniq_id:%d cfg_id:%d status:%s status_time:%d block_id:%s Location:(%d,%d,%d) Rotation(%d,%d,%d) from_type:%s, from_id:%d, FromLocation(%d,%d,%d)", InItemInfo.uniq_id, InItemInfo.cfg_id, InItemInfo.status, InItemInfo.status_time, InItemInfo.block_id, InItemInfo.location.x, InItemInfo.location.y, InItemInfo.location.z, InItemInfo.rotation.roll, InItemInfo.rotation.pitch, InItemInfo.rotation.yaw, tostring(InItemInfo.from_type), InItemInfo.from_id, InItemInfo.from_location.x, InItemInfo.from_location.y, InItemInfo.from_location.z)
  if true == ForceLog then
    self:Log(logStr)
  else
  end
end

function s_BW_CO_CollectionSystem:Log(LogString)
  _SP.Logger.LogWithGFrameNumber(LogPrefixStr .. " " .. LogString)
end

function s_BW_CO_CollectionSystem:LogWarn(LogString)
  _SP.Logger.LogWarn(LogPrefixStr .. " " .. LogString)
end

function s_BW_CO_CollectionSystem:LogError(LogString)
  _SP.Logger.LogError(LogPrefixStr .. " " .. LogString)
end

return s_BW_CO_CollectionSystem
