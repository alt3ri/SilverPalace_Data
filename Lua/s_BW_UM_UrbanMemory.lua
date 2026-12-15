local s_BW_UM_UrbanMemory = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local CollectionUtil = require("Module/MainModule_BigWorld/SM_BW_CollectionObject/ModuleSystem/lt_BW_CO_CollectionUtil")
local DiscoveryCacheSystem = "UrbanMemoryCoreCollection"
local DiscoveryCacheVersion = 1

function s_BW_UM_UrbanMemory:OnConstruct()
  self.Config_P_UrbanMemoryTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_UrbanMemoryTable)
  self.Config_P_UrbanMemoryLevelGroupTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_UrbanMemoryLevelGroupTable)
  self.Config_P_ObserveCollectionTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ObserveCollectionTable)
  self.UrbanMemoryData = {}
  self.FullDataRequestQueue = {}
  self.CurrentFullDataRequest = nil
  self.SystemNameIndex = UE.ESPLESystemType.WorldRegionEditMode
  self.Handle_SC_URBAN_MEMORY_LEVEL_UP_NTF = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_URBAN_MEMORY_LEVEL_UP_NTF.cmd, self, self.On_SC_URBAN_MEMORY_LEVEL_UP_NTF_Ntf)
  self.Handle_SC_URBAN_MEMORY_OBTAIN_ITEM_NTF = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_URBAN_MEMORY_OBTAIN_ITEM_NTF.cmd, self, self.On_SC_URBAN_MEMORY_OBTAIN_ITEM_NTF_Ntf)
  self.Handle_SC_URBAN_MEMORY_GET_DATA = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_URBAN_MEMORY_GET_DATA.cmd, self, self.On_SC_URBAN_MEMORY_GET_DATA_Rsp)
  self.Handle_SC_URBAN_MEMORY_SUBMIT_RESPONSE = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_URBAN_MEMORY_SUBMIT_RESPONSE.cmd, self, self.On_SC_URBAN_MEMORY_SUBMIT_RESPONSE_Rsp)
  self.Handle_SC_URBAN_MEMORY_CLAIM_LEVEL_REWARD_RESPONSE = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_URBAN_MEMORY_CLAIM_LEVEL_REWARD_RESPONSE.cmd, self, self.On_SC_URBAN_MEMORY_CLAIM_LEVEL_REWARD_RESPONSE_Rsp)
  self.Handle_SC_URBAN_MEMORY_SET_TRACK_RSP = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_URBAN_MEMORY_SET_TRACK_RSP.cmd, self, self.On_SC_URBAN_MEMORY_SET_TRACK_RSP)
  self.Handle_SC_URBAN_MEMORY_GET_TRACK_RSP = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_URBAN_MEMORY_GET_TRACK_RSP.cmd, self, self.On_SC_URBAN_MEMORY_GET_TRACK_RSP)
  self.Handle_SC_COLLECTION_OPERATE = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_COLLECTION_OPERATE.cmd, self, self.On_SC_COLLECTION_OPERATE_ForTrack)
  self.Handle_SC_ITEM_USE_COUNT = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_ITEM_USE_COUNT.cmd, self, self.On_SC_ITEM_USE_COUNT_ForDiscovery)
  self.TrackedCollectionInstanceID = 0
  self.DiscoveredCoreCollectionInstanceIDs = {}
  self.PendingCoreCollectionSearch = nil
  self.LastCoreCollectionSearchResponse = nil
  self.LastCoreCollectionSearchInstanceID = nil
  self.LastCoreCollectionSearchConfirmed = nil
  self.LocalDiscoveryCacheKey = nil
  self.CollectedCoreCollectionInstanceIDs = {}
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.Handle_NetEstablish = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablish)
  self.SubRegionID2UrbanMemoryID = {}
  self:InitCollectionData()
  self.ShowCompendiumTipMap = {}
  self:InitShowCompendiumTipMap()
end

function s_BW_UM_UrbanMemory:OnInitializeNetworkData()
end

function s_BW_UM_UrbanMemory:OnInitialize()
  self.MapModule = self:GetOtherSubModule("MapSubModule")
  if self.MapModule and self.SystemNameIndex then
    self.MapSystem = self.MapModule:GetSubModuleSystem("Map")
    self.MapSetTagBindID = self.MapModule:RegisterSystemSetTagNotify(self.SystemNameIndex, self, self.OnSetMapTagNotify)
  end
  self.WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  self.NavModule = self:GetOtherSubModule("NavigationSubModule")
  self:LoadLocalCoreCollectionDiscovery()
  self:Send_CS_URBAN_MEMORY_GET_DATA_Req()
  self:Send_CS_URBAN_MEMORY_GET_TRACK_REQ()
end

function s_BW_UM_UrbanMemory:OnUnInitialize()
  if self.MapModule and self.MapSetTagBindID then
    self.MapModule:UnRegisterSystemSetTagNotify(self.SystemNameIndex, self.MapSetTagBindID)
    self.MapSetTagBindID = nil
  end
  if self.Handle_SC_URBAN_MEMORY_LEVEL_UP_NTF then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_SC_URBAN_MEMORY_LEVEL_UP_NTF)
    self.Handle_SC_URBAN_MEMORY_LEVEL_UP_NTF = nil
  end
  if self.Handle_SC_URBAN_MEMORY_OBTAIN_ITEM_NTF then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_SC_URBAN_MEMORY_OBTAIN_ITEM_NTF)
    self.Handle_SC_URBAN_MEMORY_OBTAIN_ITEM_NTF = nil
  end
  if self.Handle_SC_URBAN_MEMORY_GET_DATA then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_SC_URBAN_MEMORY_GET_DATA)
    self.Handle_SC_URBAN_MEMORY_GET_DATA = nil
  end
  if self.Handle_SC_URBAN_MEMORY_SUBMIT_RESPONSE then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_SC_URBAN_MEMORY_SUBMIT_RESPONSE)
    self.Handle_SC_URBAN_MEMORY_SUBMIT_RESPONSE = nil
  end
  if self.Handle_SC_URBAN_MEMORY_CLAIM_LEVEL_REWARD_RESPONSE then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_SC_URBAN_MEMORY_CLAIM_LEVEL_REWARD_RESPONSE)
    self.Handle_SC_URBAN_MEMORY_CLAIM_LEVEL_REWARD_RESPONSE = nil
  end
  if self.Handle_SC_URBAN_MEMORY_SET_TRACK_RSP then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_SC_URBAN_MEMORY_SET_TRACK_RSP)
    self.Handle_SC_URBAN_MEMORY_SET_TRACK_RSP = nil
  end
  if self.Handle_SC_URBAN_MEMORY_GET_TRACK_RSP then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_SC_URBAN_MEMORY_GET_TRACK_RSP)
    self.Handle_SC_URBAN_MEMORY_GET_TRACK_RSP = nil
  end
  if self.Handle_SC_COLLECTION_OPERATE then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_SC_COLLECTION_OPERATE)
    self.Handle_SC_COLLECTION_OPERATE = nil
  end
  if self.Handle_SC_ITEM_USE_COUNT then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_SC_ITEM_USE_COUNT)
    self.Handle_SC_ITEM_USE_COUNT = nil
  end
  if self.Handle_NetEstablish then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_NetEstablish)
    self.Handle_NetEstablish = nil
  end
  self.PendingCoreCollectionSearch = nil
  self.LastCoreCollectionSearchResponse = nil
  self.LastCoreCollectionSearchInstanceID = nil
  self.LastCoreCollectionSearchConfirmed = nil
  self.FullDataRequestQueue = nil
  self.CurrentFullDataRequest = nil
  self.MapSystem = nil
  self.WorldRegionModule = nil
  self.NavModule = nil
end

function s_BW_UM_UrbanMemory:OnActive()
  if not self.LocalDiscoveryCacheKey then
    self:LoadLocalCoreCollectionDiscovery()
  end
  for InstanceID, WorldID in pairs(self.DiscoveredCoreCollectionInstanceIDs) do
    self:AddCoreCollectionMapTag(WorldID, InstanceID)
  end
  local TrackedWorldID = self.DiscoveredCoreCollectionInstanceIDs[self.TrackedCollectionInstanceID]
  if TrackedWorldID then
    self:SetCoreCollectionNavigation(TrackedWorldID, self.TrackedCollectionInstanceID)
  end
end

function s_BW_UM_UrbanMemory:Send_CS_URBAN_MEMORY_GET_DATA_Req(RequestToken)
  if not self.FullDataRequestQueue then
    return
  end
  self.FullDataRequestQueue[#self.FullDataRequestQueue + 1] = {Token = RequestToken}
  if not self.CurrentFullDataRequest then
    self:SendPendingFullDataRequest()
  end
end

function s_BW_UM_UrbanMemory:SendPendingFullDataRequest()
  if not self.FullDataRequestQueue then
    return
  end
  if not self.CurrentFullDataRequest then
    self.CurrentFullDataRequest = table.remove(self.FullDataRequestQueue, 1)
  end
  if not self.CurrentFullDataRequest then
    return
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_URBAN_MEMORY_GET_DATA, {}, false)
end

function s_BW_UM_UrbanMemory:Send_CS_URBAN_MEMORY_CLAIM_LEVEL_REWARD_REQUEST_Req(UrbanMemoryID)
  local ReqBody = {urban_memory_id = UrbanMemoryID}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_URBAN_MEMORY_CLAIM_LEVEL_REWARD_REQUEST, ReqBody, false)
end

function s_BW_UM_UrbanMemory:On_SC_URBAN_MEMORY_OBTAIN_ITEM_NTF_Ntf(msg)
  if msg and msg.item_id ~= nil then
    local ItemsidePanelModule = self:GetOtherSubModule("ItemsidePanel")
    if not ItemsidePanelModule then
      _SP.Logger.LogWarn("s_BW_UM_UrbanMemory:OnGetCollectionItem ItemsidePanelModule is nil")
      return
    end
    local IsShow = self.ShowCompendiumTipMap[msg.item_id]
    local Item = {
      id = msg.item_id,
      TipType = ItemsidePanelModule.SubModuleConfig.PreciousItemType.Collection,
      Num = msg.count or 1,
      bIsNew = false,
      IsShow = IsShow
    }
    ItemsidePanelModule:PushNewSideTip({Item})
  end
end

function s_BW_UM_UrbanMemory:On_SC_URBAN_MEMORY_LEVEL_UP_NTF_Ntf(msg)
  _SP.Logger.Log("s_BW_UM_UrbanMemory:On_SC_URBAN_MEMORY_LEVEL_UP_NTF_Ntf --- Enter")
  if self.UrbanMemoryData[msg.urban_memory_id] then
    self.UrbanMemoryData[msg.urban_memory_id].Level = tonumber(msg.new_level)
    self.UrbanMemoryData[msg.urban_memory_id].Exp = tonumber(msg.new_experience)
  end
  if msg.reason == _SP.MsgEnum.EnmLevelUpReason.ENM_LUR_REASON_SUBMIT then
    self:RefreshRewardInfoByLevel(msg.urban_memory_id, msg.old_level, msg.new_level)
  end
  if self:GetObserveCollectionNewInfoBreakState(msg.urban_memory_id, msg.old_level, msg.new_level) then
    local ObserveCollectionSystem = self:GetSubModuleOtherSystem("ObserveCollection")
    if ObserveCollectionSystem then
      ObserveCollectionSystem:InitUnlockCollectionState(msg.urban_memory_id, msg.old_level, msg.new_level)
    end
    self.ParentSubModule.Delegate_ObserveCollection_Update:Broadcast()
  end
  if msg.reason == _SP.MsgEnum.EnmLevelUpReason.ENM_LUR_REASON_OBSERVE then
    local popup = self:GetOtherSubModule("Popup")
    if popup then
      popup:ShowToastWidgetByID(1011701010)
    end
  else
    self.ParentSubModule.Delegate_UrbanMemory_LevelUp:Broadcast(msg.reason, msg.urban_memory_id, msg.old_level, msg.new_level)
  end
end

function s_BW_UM_UrbanMemory:On_SC_URBAN_MEMORY_GET_DATA_Rsp(msg)
  local Request = self.CurrentFullDataRequest
  local Result = msg and msg.result or -1
  if 0 == Result then
    if msg.observe_collection_list then
      local ObserveCollectionSystem = self:GetSubModuleOtherSystem("ObserveCollection")
      if ObserveCollectionSystem then
        for _, ObserveCollectionInfo in pairs(msg.observe_collection_list) do
          ObserveCollectionSystem:SetObserveCollectionStateByID(ObserveCollectionInfo.observe_cfg_id, ObserveCollectionInfo.observe_state)
        end
        self.ParentSubModule.Delegate_ObserveCollection_Update:Broadcast()
      else
        _SP.Logger.LogWarning("s_BW_UM_ObserveCollection:On_SC_URBAN_MEMORY_GET_DATA_Rsp --- ObserveCollectionSystem is nil")
      end
    end
    if msg.urban_memory_list then
      for _, UrbanMemoryInfo in pairs(msg.urban_memory_list) do
        if not self.UrbanMemoryData[UrbanMemoryInfo.urban_memory_id] then
          self.UrbanMemoryData[UrbanMemoryInfo.urban_memory_id] = {}
        end
        self.UrbanMemoryData[UrbanMemoryInfo.urban_memory_id].UrbanMemoryID = UrbanMemoryInfo.urban_memory_id
        self.UrbanMemoryData[UrbanMemoryInfo.urban_memory_id].Level = UrbanMemoryInfo.level
        self.UrbanMemoryData[UrbanMemoryInfo.urban_memory_id].Exp = UrbanMemoryInfo.experience
        local ObserveCollectionSystem = self:GetSubModuleOtherSystem("ObserveCollection")
        if ObserveCollectionSystem and UrbanMemoryInfo.level > 0 then
          ObserveCollectionSystem:InitUnlockCollectionState(UrbanMemoryInfo.urban_memory_id, 0, UrbanMemoryInfo.level)
        end
        if UrbanMemoryInfo.level_rewards ~= nil and #UrbanMemoryInfo.level_rewards > 0 then
          if not self.UrbanMemoryData[UrbanMemoryInfo.urban_memory_id].RewardInfo then
            self.UrbanMemoryData[UrbanMemoryInfo.urban_memory_id].RewardInfo = {}
          end
          for _, SingleRewardInfo in pairs(UrbanMemoryInfo.level_rewards) do
            self.UrbanMemoryData[UrbanMemoryInfo.urban_memory_id].RewardInfo[SingleRewardInfo.level] = SingleRewardInfo.is_rewarded
          end
        else
          self.UrbanMemoryData[UrbanMemoryInfo.urban_memory_id].RewardInfo = {}
        end
      end
    end
  else
    _SP.Logger.LogFormat("s_BW_UM_UrbanMemory:On_SC_URBAN_MEMORY_GET_DATA_Rsp --- result : %d", Result)
  end
  self.ParentSubModule.Delegate_RefreshCoreCollectionUI_AllData:Broadcast(Result, Request and Request.Token)
  if self.CurrentFullDataRequest == Request then
    self.CurrentFullDataRequest = nil
    self:SendPendingFullDataRequest()
  end
end

function s_BW_UM_UrbanMemory:On_SC_URBAN_MEMORY_CLAIM_LEVEL_REWARD_RESPONSE_Rsp(msg)
  local RewardLevelList = {}
  if msg and 0 == msg.result then
    if self.UrbanMemoryData[msg.urban_memory_id] and self.UrbanMemoryData[msg.urban_memory_id].RewardInfo then
      for _, SingleRewardInfo in pairs(msg.rewarded_list) do
        if SingleRewardInfo.urban_memory_id == msg.urban_memory_id then
          if not self.UrbanMemoryData[msg.urban_memory_id].RewardInfo then
            self.UrbanMemoryData[msg.urban_memory_id].RewardInfo = {}
          end
          table.insert(RewardLevelList, SingleRewardInfo.level)
          self.UrbanMemoryData[msg.urban_memory_id].RewardInfo[SingleRewardInfo.level] = SingleRewardInfo.is_rewarded
        else
          _SP.Logger.LogFormat("s_BW_UM_UrbanMemory:On_SC_URBAN_MEMORY_CLAIM_LEVEL_REWARD_RESPONSE_Rsp --- Different urban_memory_id: %d", SingleRewardInfo.urban_memory_id)
        end
      end
    end
  else
    _SP.Logger.LogFormat("s_BW_UM_UrbanMemory:On_SC_URBAN_MEMORY_CLAIM_LEVEL_REWARD_RESPONSE_Rsp --- result: %d", msg.result)
  end
  self.ParentSubModule.Delegate_RefreshCoreCollectionUI_LevelReward:Broadcast(msg.result, msg.urban_memory_id, RewardLevelList)
end

function s_BW_UM_UrbanMemory:On_SC_URBAN_MEMORY_SUBMIT_RESPONSE_Rsp(msg)
  local SubmitItemData = {}
  if msg and 0 == msg.result then
    if msg.urban_memory_id and msg.submitted_items then
      local UrbanMemoryID = msg.urban_memory_id
      if self.UrbanMemoryData[UrbanMemoryID] == nil then
        self.UrbanMemoryData[UrbanMemoryID] = {}
        self.UrbanMemoryData[UrbanMemoryID].UrbanMemoryID = UrbanMemoryID
        self.UrbanMemoryData[UrbanMemoryID].Level = 0
        self.UrbanMemoryData[UrbanMemoryID].Exp = 0
      end
      if msg.new_level and msg.new_experience then
        self.UrbanMemoryData[UrbanMemoryID].Level = tonumber(msg.new_level)
        self.UrbanMemoryData[UrbanMemoryID].Exp = tonumber(msg.new_experience)
      end
      for _, ItemData in pairs(msg.submitted_items) do
        local SingleSubmitItem = {}
        SingleSubmitItem.ItemID = ItemData.item_id
        SingleSubmitItem.Count = ItemData.count
        table.insert(SubmitItemData, SingleSubmitItem)
      end
    end
  else
    _SP.Logger.LogFormat("s_BW_UM_UrbanMemory:On_SC_URBAN_MEMORY_SUBMIT_RESPONSE_Rsp --- result: %d", msg.result)
  end
  self.ParentSubModule.Delegate_RefreshCoreCollectionUI_SubmitData:Broadcast(msg.result, SubmitItemData)
end

function s_BW_UM_UrbanMemory:Send_CS_URBAN_MEMORY_SET_TRACK_REQ(CollectionInstanceID, InNeedOpenBigMap)
  self.NeedOpenBigMapAfterSetTrack = InNeedOpenBigMap
  if self.NeedOpenBigMapAfterSetTrack == nil then
    self.NeedOpenBigMapAfterSetTrack = true
  end
  local ReqBody = {
    tracked_core_collection_id = CollectionInstanceID or 0
  }
  _SP.Logger.LogFormat("[UrbanMemory] s_BW_UM_UrbanMemory:Send_CS_URBAN_MEMORY_SET_TRACK_REQ - Send track request, InstanceID=%s, OpenBigMap=%s", tostring(ReqBody.tracked_core_collection_id), tostring(self.NeedOpenBigMapAfterSetTrack))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_URBAN_MEMORY_SET_TRACK_REQ, ReqBody, true)
end

function s_BW_UM_UrbanMemory:Send_CS_URBAN_MEMORY_GET_TRACK_REQ()
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_URBAN_MEMORY_GET_TRACK_REQ, {}, false)
end

function s_BW_UM_UrbanMemory:On_SC_URBAN_MEMORY_SET_TRACK_RSP(Msg)
  _SP.Logger.LogFormat("[UrbanMemory] s_BW_UM_UrbanMemory:On_SC_URBAN_MEMORY_SET_TRACK_RSP - Track response, Result=%s, InstanceID=%s", tostring(Msg and Msg.result), tostring(Msg and Msg.tracked_core_collection_id))
  if Msg and 0 == Msg.result then
    self:UpdateCoreCollectionTrackCache(Msg.tracked_core_collection_id, self.NeedOpenBigMapAfterSetTrack)
  end
  self.NeedOpenBigMapAfterSetTrack = nil
end

function s_BW_UM_UrbanMemory:On_SC_URBAN_MEMORY_GET_TRACK_RSP(Msg)
  _SP.Logger.LogFormat("[UrbanMemory] s_BW_UM_UrbanMemory:On_SC_URBAN_MEMORY_GET_TRACK_RSP - Track query response, Result=%s, InstanceID=%s", tostring(Msg and Msg.result), tostring(Msg and Msg.tracked_core_collection_id))
  if Msg and 0 == Msg.result then
    if Msg.tracked_core_collection_id and 0 ~= Msg.tracked_core_collection_id then
      self:RecordDiscoveredCoreCollectionInstanceID(Msg.tracked_core_collection_id)
    end
    self:UpdateCoreCollectionTrackCache(Msg.tracked_core_collection_id, false)
  end
end

function s_BW_UM_UrbanMemory:SetCoreCollectionTrackCache(NewInstanceID)
  self.TrackedCollectionInstanceID = NewInstanceID
end

function s_BW_UM_UrbanMemory:UpdateCoreCollectionTrackCache(NewInstanceID, InNeedOpenBigMap)
  local OldInstanceID = self.TrackedCollectionInstanceID or 0
  NewInstanceID = NewInstanceID or 0
  local WorldID = self.DiscoveredCoreCollectionInstanceIDs[NewInstanceID]
  if 0 ~= NewInstanceID and not WorldID then
    _SP.Logger.LogWarn("[UrbanMemory] s_BW_UM_UrbanMemory:UpdateCoreCollectionTrackCache - Undiscovered or invalid target, InstanceID=%s", tostring(NewInstanceID))
    NewInstanceID = 0
  end
  self:SetCoreCollectionTrackCache(NewInstanceID)
  _SP.Logger.LogFormat("[UrbanMemory] s_BW_UM_UrbanMemory:UpdateCoreCollectionTrackCache - Apply track state, OldInstanceID=%s, NewInstanceID=%s, KeepOldIcon=%s", tostring(OldInstanceID), tostring(NewInstanceID), tostring(self.DiscoveredCoreCollectionInstanceIDs[OldInstanceID] ~= nil))
  if OldInstanceID == NewInstanceID then
    self.ParentSubModule.Delegate_CoreCollectionTrack_Update:Broadcast()
    return
  end
  if 0 ~= OldInstanceID then
    self:RemoveCoreCollectionNavigation(OldInstanceID)
  end
  if 0 ~= NewInstanceID then
    self:AddCoreCollectionMapTag(WorldID, NewInstanceID)
    self:SetCoreCollectionNavigation(WorldID, NewInstanceID)
    if InNeedOpenBigMap then
      self:JumpToMapCoreCollectionByInstanceID(WorldID, NewInstanceID)
    end
  end
  self.ParentSubModule.Delegate_CoreCollectionTrack_Update:Broadcast()
end

function s_BW_UM_UrbanMemory:GetCoreCollectionItemIDByInstanceID(InWorldCollectionInstanceID)
  local ItemID = 0
  local WorldCollectionObjectConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WorldCollectObjTable)
  if WorldCollectionObjectConfig and WorldCollectionObjectConfig[InWorldCollectionInstanceID] then
    local InstanceConfig = WorldCollectionObjectConfig[InWorldCollectionInstanceID]
    if InstanceConfig.TemplateID then
      local CollectionTemplateID = InstanceConfig.TemplateID
      if CollectionTemplateID then
        local CollectionObjectConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CollectionTable, CollectionTemplateID)
        if nil ~= CollectionObjectConfig then
          local CoreCollectionID = CollectionObjectConfig.DropCoreCollectionID
          if CoreCollectionID then
            ItemID = CoreCollectionID
          end
        end
      end
    end
  end
  return ItemID
end

function s_BW_UM_UrbanMemory:GetCoreCollectionWorldID(InstanceID)
  if type(InstanceID) ~= "number" or InstanceID <= 0 or 0 ~= InstanceID % 1 or self.CollectedCoreCollectionInstanceIDs[InstanceID] then
    return nil
  end
  local WorldData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WorldCollectObjTable, InstanceID)
  if not (WorldData and WorldData.ClientBlockID) or 0 == self:GetCoreCollectionItemIDByInstanceID(InstanceID) or not self.WorldRegionModule then
    return nil
  end
  local CollectionObjectModule = self:GetOtherSubModule("CollectionObjectSystem")
  if not CollectionObjectModule then
    return nil
  end
  local HasState, IsCompleted = CollectionObjectModule:GetCollectionObjectCompletionState(InstanceID)
  if HasState and IsCompleted then
    return nil
  end
  local IsSuccess, Location = CollectionObjectModule:GetCollectionLocationFromInstanceID(InstanceID)
  if not IsSuccess or not Location then
    return nil
  end
  local WorldID = self.WorldRegionModule:GetWorldID(WorldData.ClientBlockID)
  return 0 ~= WorldID and WorldID or nil
end

function s_BW_UM_UrbanMemory:GetLocalCoreCollectionDiscoveryCacheKey()
  local LocalCacheManager = _SP.LocalCacheManager
  local NetWork = _SP.NetWork
  if not (LocalCacheManager and LocalCacheManager.CurUserId) or not NetWork then
    return nil
  end
  local UserID = NetWork:GetUserID()
  local ServerID = NetWork:GetServerID()
  local RoleID = NetWork:GetPlayerUID()
  if not (UserID and "" ~= UserID and ServerID and "" ~= ServerID and RoleID) or 0 == RoleID or tostring(LocalCacheManager.CurUserId) ~= tostring(UserID) then
    return nil
  end
  return tostring(UserID) .. ":" .. tostring(ServerID) .. ":" .. tostring(RoleID)
end

function s_BW_UM_UrbanMemory:SaveLocalCoreCollectionDiscovery()
  if not self.LocalDiscoveryCacheKey or self.LocalDiscoveryCacheKey ~= self:GetLocalCoreCollectionDiscoveryCacheKey() then
    _SP.Logger.LogWarn("[UrbanMemory] s_BW_UM_UrbanMemory:SaveLocalCoreCollectionDiscovery - Cache user unavailable")
    return false
  end
  local InstanceIDs = self:GetDiscoveredCoreCollectionInstanceIDs()
  table.sort(InstanceIDs)
  for Index, InstanceID in ipairs(InstanceIDs) do
    InstanceIDs[Index] = tostring(InstanceID)
  end
  local LocalCacheManager = _SP.LocalCacheManager
  local IsSaved = LocalCacheManager:SaveUserSetting(DiscoveryCacheVersion, DiscoveryCacheSystem, self.LocalDiscoveryCacheKey, LocalCacheManager.json.encode(InstanceIDs))
  _SP.Logger.LogFormat("[UrbanMemory] s_BW_UM_UrbanMemory:SaveLocalCoreCollectionDiscovery - Save cache, Count=%d, Accepted=%s", #InstanceIDs, tostring(IsSaved))
  return IsSaved
end

function s_BW_UM_UrbanMemory:LoadLocalCoreCollectionDiscovery()
  local CacheKey = self:GetLocalCoreCollectionDiscoveryCacheKey()
  if not (CacheKey and self.WorldRegionModule) or not self:GetOtherSubModule("CollectionObjectSystem") then
    return
  end
  self.LocalDiscoveryCacheKey = CacheKey
  local LocalCacheManager = _SP.LocalCacheManager
  local RawValue = LocalCacheManager:GetLCUserSetting(DiscoveryCacheVersion, DiscoveryCacheSystem, CacheKey)
  if type(RawValue) ~= "string" or "" == RawValue then
    return
  end
  local InstanceIDs = LocalCacheManager.json.decode(RawValue)
  if type(InstanceIDs) ~= "table" then
    _SP.Logger.LogWarn("[UrbanMemory] s_BW_UM_UrbanMemory:LoadLocalCoreCollectionDiscovery - Invalid cache")
    return
  end
  local RestoredCount = 0
  for _, CachedID in ipairs(InstanceIDs) do
    local InstanceID = tonumber(CachedID)
    local WorldID = self:GetCoreCollectionWorldID(InstanceID)
    if WorldID then
      self.DiscoveredCoreCollectionInstanceIDs[InstanceID] = WorldID
      self:AddCoreCollectionMapTag(WorldID, InstanceID)
      RestoredCount = RestoredCount + 1
    end
  end
  _SP.Logger.LogFormat("[UrbanMemory] s_BW_UM_UrbanMemory:LoadLocalCoreCollectionDiscovery - Restore cache, CachedCount=%d, RestoredCount=%d", #InstanceIDs, RestoredCount)
end

function s_BW_UM_UrbanMemory:RecordDiscoveredCoreCollectionInstanceID(InstanceID)
  local WorldID = self:GetCoreCollectionWorldID(InstanceID)
  if not WorldID then
    return false
  end
  if not self.LocalDiscoveryCacheKey then
    self:LoadLocalCoreCollectionDiscovery()
  end
  if self.DiscoveredCoreCollectionInstanceIDs[InstanceID] then
    return false
  end
  self.DiscoveredCoreCollectionInstanceIDs[InstanceID] = WorldID
  self:SaveLocalCoreCollectionDiscovery()
  self:AddCoreCollectionMapTag(WorldID, InstanceID)
  self.ParentSubModule.Delegate_CoreCollectionTrack_Update:Broadcast()
  return true
end

function s_BW_UM_UrbanMemory:IsDiscoveredCoreCollectionInstanceID(InstanceID)
  return self.DiscoveredCoreCollectionInstanceIDs[InstanceID] ~= nil and not self.CollectedCoreCollectionInstanceIDs[InstanceID]
end

function s_BW_UM_UrbanMemory:GetDiscoveredCoreCollectionInstanceIDs()
  local InstanceIDs = {}
  for InstanceID in pairs(self.DiscoveredCoreCollectionInstanceIDs) do
    InstanceIDs[#InstanceIDs + 1] = InstanceID
  end
  return InstanceIDs
end

function s_BW_UM_UrbanMemory:BeginCoreCollectionIconSearch(ItemID, InstanceID)
  _SP.Logger.LogFormat("[UrbanMemory] s_BW_UM_UrbanMemory:BeginCoreCollectionIconSearch - Begin search, ItemID=%s, InstanceID=%s, HasPending=%s", tostring(ItemID), tostring(InstanceID), tostring(self.PendingCoreCollectionSearch ~= nil))
  if self.PendingCoreCollectionSearch or not self:GetCoreCollectionWorldID(InstanceID) then
    return false
  end
  local ItemConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, ItemID)
  if not ItemConfig or ItemConfig.UseType ~= _SP.DataManager.DataEnumTypeConfig.UseEffectType.ShowCoreCollectionIcon then
    return false
  end
  self.PendingCoreCollectionSearch = {ItemID = ItemID, InstanceID = InstanceID}
  self.LastCoreCollectionSearchResponse = nil
  self.LastCoreCollectionSearchInstanceID = nil
  self.LastCoreCollectionSearchConfirmed = nil
  return true
end

function s_BW_UM_UrbanMemory:IsCoreCollectionIconSearchPending(ItemID, InstanceID)
  local Pending = self.PendingCoreCollectionSearch
  return nil ~= Pending and Pending.ItemID == ItemID and Pending.InstanceID == InstanceID
end

function s_BW_UM_UrbanMemory:CancelCoreCollectionIconSearch(ItemID, InstanceID)
  local Pending = self.PendingCoreCollectionSearch
  if Pending and Pending.ItemID == ItemID and Pending.InstanceID == InstanceID then
    _SP.Logger.LogFormat("[UrbanMemory] s_BW_UM_UrbanMemory:CancelCoreCollectionIconSearch - Cancel unsent search, ItemID=%s, InstanceID=%s", tostring(ItemID), tostring(InstanceID))
    self.PendingCoreCollectionSearch = nil
  end
end

function s_BW_UM_UrbanMemory:ResolveCoreCollectionIconSearchResponse(Msg, InstanceID)
  if not Msg then
    return false
  end
  if self.LastCoreCollectionSearchResponse == Msg then
    return self.LastCoreCollectionSearchInstanceID == InstanceID and self.LastCoreCollectionSearchConfirmed or false
  end
  local Pending = self.PendingCoreCollectionSearch
  if not Pending or Msg.item_id ~= Pending.ItemID or InstanceID and InstanceID ~= Pending.InstanceID then
    if InstanceID then
      _SP.Logger.LogFormat("[UrbanMemory] s_BW_UM_UrbanMemory:ResolveCoreCollectionIconSearchResponse - Ignore unmatched response, ItemID=%s, InstanceID=%s, HasPending=%s", tostring(Msg.item_id), tostring(InstanceID), tostring(nil ~= Pending))
    end
    return false
  end
  self.PendingCoreCollectionSearch = nil
  local Confirmed = false
  if 0 == Msg.result and (Msg.success or 0) > 0 then
    self:RecordDiscoveredCoreCollectionInstanceID(Pending.InstanceID)
    Confirmed = self:IsDiscoveredCoreCollectionInstanceID(Pending.InstanceID)
  end
  self.LastCoreCollectionSearchResponse = Msg
  self.LastCoreCollectionSearchInstanceID = Pending.InstanceID
  self.LastCoreCollectionSearchConfirmed = Confirmed
  _SP.Logger.LogFormat("[UrbanMemory] s_BW_UM_UrbanMemory:ResolveCoreCollectionIconSearchResponse - Resolve discovery, ItemID=%s, InstanceID=%s, Result=%s, SuccessCount=%s, Confirmed=%s", tostring(Msg.item_id), tostring(Pending.InstanceID), tostring(Msg.result), tostring(Msg.success), tostring(Confirmed))
  return Confirmed
end

function s_BW_UM_UrbanMemory:JumpToMapCoreCollectionByInstanceID(WorldID, InWorldCollectionInstanceID)
  WorldID = WorldID or self.WorldRegionModule and self.WorldRegionModule:GetCurrentWorldID() or 0
  _SP.SystemFunctionController:SwitchMutexGroup("BigMapPanel", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "SystemJump", {
    IntArgs = {
      WorldID,
      _SP.DataManager.DataEnumTypeConfig.MapTagType.CoreCollectionTrack,
      InWorldCollectionInstanceID
    }
  }, false)
end

function s_BW_UM_UrbanMemory:OnSetMapTagNotify(bSetAll, InstanceIds)
  if false == bSetAll then
    for _, InstanceID in ipairs(InstanceIds or {}) do
      local WorldID = self.DiscoveredCoreCollectionInstanceIDs[InstanceID]
      if WorldID then
        self:AddCoreCollectionMapTag(WorldID, InstanceID)
      end
    end
  else
    for InstanceID, WorldID in pairs(self.DiscoveredCoreCollectionInstanceIDs) do
      self:AddCoreCollectionMapTag(WorldID, InstanceID)
    end
  end
end

function s_BW_UM_UrbanMemory:AddCoreCollectionMapTag(WorldID, InstanceID)
  if not self.MapSystem or self.DiscoveredCoreCollectionInstanceIDs[InstanceID] ~= WorldID or self.CollectedCoreCollectionInstanceIDs[InstanceID] then
    return
  end
  if not self.CoreCollectionTrackIconPath then
    local MapIconID = 72
    local IconCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MapIconTable, MapIconID)
    if IconCfg and IconCfg.IconPath then
      self.CoreCollectionTrackIconPath = IconCfg.IconPath
    else
      self.CoreCollectionTrackIconPath = "/Game/UI/Common/Atlas/Icon/Navigation/T_Navigation_Regional_LostackPage.T_Navigation_Regional_LostackPage"
    end
  end
  local CollectionObjectModule = self:GetOtherSubModule("CollectionObjectSystem")
  if not CollectionObjectModule then
    _SP.Logger.Log("s_BW_UM_UrbanMemory:AddCoreCollectionMapTag, CollectionObjectModule is nil")
    return
  end
  local IsSuccess, Location = CollectionObjectModule:GetCollectionLocationFromInstanceID(InstanceID)
  if not IsSuccess or not Location then
    _SP.Logger.Log(string.format("s_BW_UM_UrbanMemory:AddCoreCollectionMapTag location not found, InstanceID: %d", InstanceID))
    return
  end
  local Param = self.MapSystem:GetTagParam()
  Param.SystemIndex = self.SystemNameIndex
  Param.LocationX = Location.x or Location.X or 0
  Param.LocationY = Location.y or Location.Y or 0
  Param.LocationZ = Location.z or Location.Z or 0
  Param.IconID = 72
  Param.IconPath = self.CoreCollectionTrackIconPath
  local TagType = _SP.DataManager.DataEnumTypeConfig.MapTagType.CoreCollectionTrack
  self.MapSystem:SetTagData(WorldID, TagType, InstanceID, Param)
end

function s_BW_UM_UrbanMemory:RemoveCoreCollectionMapTag(WorldID, InstanceID)
  if not self.MapSystem then
    return
  end
  local TagType = _SP.DataManager.DataEnumTypeConfig.MapTagType.CoreCollectionTrack
  self.MapSystem:RemoveTagData(WorldID, TagType, InstanceID, true)
end

function s_BW_UM_UrbanMemory:SetCoreCollectionNavigation(WorldID, InstanceID)
  if not self.NavModule then
    return
  end
  if not self.CoreCollectionTrackIconPath then
    local MapIconID = 72
    local IconCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MapIconTable, MapIconID)
    if IconCfg and IconCfg.IconPath then
      self.CoreCollectionTrackIconPath = IconCfg.IconPath
    else
      self.CoreCollectionTrackIconPath = "/Game/UI/Common/Atlas/Icon/Navigation/T_Navigation_Regional_LostackPage.T_Navigation_Regional_LostackPage"
    end
  end
  local CollectionObjectModule = self:GetOtherSubModule("CollectionObjectSystem")
  if not CollectionObjectModule then
    _SP.Logger.Log("s_BW_UM_UrbanMemory:SetCoreCollectionNavigation, CollectionObjectModule is nil")
    return
  end
  local IsSuccess, Location = CollectionObjectModule:GetCollectionLocationFromInstanceID(InstanceID)
  if not IsSuccess or not Location then
    return
  end
  local NavParam = self.NavModule:GetNavParam()
  NavParam.WorldID = WorldID
  NavParam.LocationX = Location.x or Location.X or 0
  NavParam.LocationY = Location.y or Location.Y or 0
  NavParam.LocationZ = Location.z or Location.Z or 0
  NavParam.IconPath = self.CoreCollectionTrackIconPath
  local TrackPair = self.NavModule:GetTrackTagPair()
  TrackPair.TrackType = _SP.DataManager.DataEnumTypeConfig.MapTrackType.MapTag
  TrackPair.MapID = WorldID
  TrackPair.TagType = _SP.DataManager.DataEnumTypeConfig.MapTagType.CoreCollectionTrack
  TrackPair.TagID = InstanceID
  self.NavModule:EndNavigation(_SP.DataManager.DataEnumTypeConfig.NavType.CoreCollectionSearch)
  self.NavModule:SetNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.CoreCollectionSearch, InstanceID, NavParam, TrackPair)
end

function s_BW_UM_UrbanMemory:RemoveCoreCollectionNavigation(InstanceID)
  if not self.NavModule then
    return
  end
  self.NavModule:RemoveNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.CoreCollectionSearch, InstanceID)
end

function s_BW_UM_UrbanMemory:On_SC_ITEM_USE_COUNT_ForDiscovery(Msg)
  self:ResolveCoreCollectionIconSearchResponse(Msg)
end

function s_BW_UM_UrbanMemory:On_SC_COLLECTION_OPERATE_ForTrack(Msg)
  if not (Msg and 0 == Msg.result and Msg.collection_item) or not CollectionUtil.IsCompletedStatus(Msg.collection_item.status) then
    return
  end
  local CollectedInstanceID = Msg.collection_item.uniq_id
  if not CollectedInstanceID or 0 == CollectedInstanceID then
    return
  end
  local WorldID = self.DiscoveredCoreCollectionInstanceIDs[CollectedInstanceID]
  local TrackedID = self.TrackedCollectionInstanceID or 0
  if not WorldID and TrackedID ~= CollectedInstanceID then
    return
  end
  _SP.Logger.LogFormat("[UrbanMemory] s_BW_UM_UrbanMemory:On_SC_COLLECTION_OPERATE_ForTrack - Remove collected discovery, InstanceID=%s, ClearTrack=%s", tostring(CollectedInstanceID), tostring(TrackedID == CollectedInstanceID))
  self.CollectedCoreCollectionInstanceIDs[CollectedInstanceID] = true
  self.DiscoveredCoreCollectionInstanceIDs[CollectedInstanceID] = nil
  self:SaveLocalCoreCollectionDiscovery()
  if WorldID then
    self:RemoveCoreCollectionMapTag(WorldID, CollectedInstanceID)
  end
  if TrackedID == CollectedInstanceID then
    self:UpdateCoreCollectionTrackCache(0, false)
    self:Send_CS_URBAN_MEMORY_SET_TRACK_REQ(0, false)
  else
    self.ParentSubModule.Delegate_CoreCollectionTrack_Update:Broadcast()
  end
end

function s_BW_UM_UrbanMemory:GetTrackedCollectionInstanceID()
  return self.TrackedCollectionInstanceID or 0
end

function s_BW_UM_UrbanMemory:OnEstablish()
  _SP.Logger.LogFormat("[UrbanMemory] s_BW_UM_UrbanMemory:OnEstablish - Reset pending search and query track, HadPending=%s, TrackedInstanceID=%s", tostring(self.PendingCoreCollectionSearch ~= nil), tostring(self.TrackedCollectionInstanceID))
  self.PendingCoreCollectionSearch = nil
  self.LastCoreCollectionSearchResponse = nil
  self.LastCoreCollectionSearchInstanceID = nil
  self.LastCoreCollectionSearchConfirmed = nil
  if self.CurrentFullDataRequest or self.FullDataRequestQueue and #self.FullDataRequestQueue > 0 then
    self:SendPendingFullDataRequest()
  else
    self:Send_CS_URBAN_MEMORY_GET_DATA_Req()
  end
  self:Send_CS_URBAN_MEMORY_GET_TRACK_REQ()
end

function s_BW_UM_UrbanMemory:GetUrbanMemoryAllData()
  return self.UrbanMemoryData
end

function s_BW_UM_UrbanMemory:IsUrbanMemoryRewardCanBeClaimed(UrbanMemoryID)
  local CanBeClaimed = false
  if self.UrbanMemoryData[UrbanMemoryID] then
    local CurrentLevel = self.UrbanMemoryData[UrbanMemoryID].Level
    if CurrentLevel > 0 and self.UrbanMemoryData[UrbanMemoryID].RewardInfo then
      for i = 1, CurrentLevel do
        if self.UrbanMemoryData[UrbanMemoryID].RewardInfo[i] == nil or self.UrbanMemoryData[UrbanMemoryID].RewardInfo[i] == false then
          CanBeClaimed = true
          break
        end
      end
    end
  end
  return CanBeClaimed
end

function s_BW_UM_UrbanMemory:GetObserveCollectionNewInfoBreakState(UrbanMemoryID, OldLevel, NewLevel)
  local HasNewInfoBreak = false
  if nil == UrbanMemoryID or nil == OldLevel or nil == NewLevel then
    return HasNewInfoBreak
  end
  if self.UrbanMemoryData[UrbanMemoryID] then
    for Index = OldLevel + 1, NewLevel do
      local LevelFormat = string.format("%03d", Index)
      local LevelGroup = tonumber(UrbanMemoryID .. LevelFormat)
      if self.Config_P_UrbanMemoryLevelGroupTable[LevelGroup] then
        if nil ~= self.Config_P_UrbanMemoryLevelGroupTable[LevelGroup].NewInfoBreak then
          if self.Config_P_UrbanMemoryLevelGroupTable[LevelGroup].NewInfoBreak then
            HasNewInfoBreak = true
            break
          end
        else
          _SP.Logger.Log("s_BW_UM_UrbanMemory:GetObserveCollectionNewInfoBreakState --- NewInfoBreak is nil")
        end
      else
        _SP.Logger.Log("s_BW_UM_UrbanMemory:GetObserveCollectionNewInfoBreakState --- P_UrbanMemoryLevelGroupTable Config is nil")
      end
    end
  end
  return HasNewInfoBreak
end

function s_BW_UM_UrbanMemory:GetUrbanMemoryIDByCurrentMapID()
  local CurMapID = 0
  local WorldRegion = self:GetOtherSubModule("WorldRegionModule")
  if WorldRegion then
    CurMapID = WorldRegion:GetCurrentMapID()
  end
  return self:GetUrbanMemoryIDBySubRegionID(CurMapID)
end

function s_BW_UM_UrbanMemory:GetUrbanMemoryIDBySubRegionID(SubRegionID)
  if self.SubRegionID2UrbanMemoryID and self.SubRegionID2UrbanMemoryID[SubRegionID] then
    return self.SubRegionID2UrbanMemoryID[SubRegionID]
  end
  return nil
end

function s_BW_UM_UrbanMemory:GetUrbanMemoryExpAndLevelByID(UrbanMemoryID)
  if self.UrbanMemoryData[UrbanMemoryID] then
    local CurrentLevel = self.UrbanMemoryData[UrbanMemoryID].Level
    local CurrentExp = self.UrbanMemoryData[UrbanMemoryID].Exp
    return CurrentLevel, CurrentExp
  else
    _SP.Logger.Log("s_BW_UM_UrbanMemory:GetUrbanMemoryExpAndLevelByID --- UrbanMemory data is nil")
    return 0, 0
  end
end

function s_BW_UM_UrbanMemory:GetUrbanMemoryRewardStateByLevel(UrbanMemoryID, UrbanMemoryLevel)
  if self.UrbanMemoryData[UrbanMemoryID] then
    if self.UrbanMemoryData[UrbanMemoryID].RewardInfo ~= nil and self.UrbanMemoryData[UrbanMemoryID].RewardInfo[UrbanMemoryLevel] ~= nil then
      return self.UrbanMemoryData[UrbanMemoryID].RewardInfo[UrbanMemoryLevel]
    end
  else
    _SP.Logger.Log("s_BW_UM_UrbanMemory:GetUrbanMemoryRewardStateByLevel --- UrbanMemory data is nil")
  end
  return false
end

function s_BW_UM_UrbanMemory:GetUrbanMemoryMaxLevelOfRewardStateIsTrue(UrbanMemoryID)
  local MaxLevel = -1
  if self.UrbanMemoryData[UrbanMemoryID] then
    if self.UrbanMemoryData[UrbanMemoryID].RewardInfo then
      local CurrentLevel = self.UrbanMemoryData[UrbanMemoryID].Level
      for i = CurrentLevel, 1, -1 do
        if self.UrbanMemoryData[UrbanMemoryID].RewardInfo[i] == nil or self.UrbanMemoryData[UrbanMemoryID].RewardInfo[i] == false then
          MaxLevel = i
          break
        end
      end
    end
  else
    _SP.Logger.Log("s_BW_UM_UrbanMemory:GetUrbanMemoryMaxLevelOfRewardStateIsTrue --- UrbanMemory data is nil")
  end
  return MaxLevel
end

function s_BW_UM_UrbanMemory:GetUrbanMemoryDataByID(UrbanMemoryID)
  if self.UrbanMemoryData[UrbanMemoryID] then
    return self.UrbanMemoryData[UrbanMemoryID]
  end
  return nil
end

function s_BW_UM_UrbanMemory:SetUrbanMemoryLevelOrExpByID(UrbanMemoryID, InLevel, InExp)
  if not UrbanMemoryID then
    return
  end
  if self.UrbanMemoryData[UrbanMemoryID] then
    if InLevel then
      self.UrbanMemoryData[UrbanMemoryID].Level = tonumber(InLevel)
    end
    if InExp then
      self.UrbanMemoryData[UrbanMemoryID].Exp = tonumber(InExp)
    end
  end
end

function s_BW_UM_UrbanMemory:InitCollectionData()
  if self.Config_P_ObserveCollectionTable then
    for _, ObserveCollectionItem in pairs(self.Config_P_ObserveCollectionTable) do
      local SubRegionID = ObserveCollectionItem.SubregionID
      if SubRegionID then
        local ObserveExp = ObserveCollectionItem.ObserveExp
        if ObserveExp and ObserveExp[1] then
          self.SubRegionID2UrbanMemoryID[SubRegionID] = ObserveExp[1]
        end
      else
        _SP.Logger.Log("s_BW_UM_UrbanMemory:InitCollectionData --- P_ObserveCollectionTable SubRegionID is nil")
      end
    end
  else
    _SP.Logger.Log("s_BW_UM_UrbanMemory:InitCollectionData --- Config_P_ObserveCollectionTable is nil")
  end
end

function s_BW_UM_UrbanMemory:InitShowCompendiumTipMap()
  local Config_C_CollectionBookContentTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CollectionBookContentTable)
  if Config_C_CollectionBookContentTable then
    for _, CollectionBookItem in pairs(Config_C_CollectionBookContentTable) do
      local ItemID = CollectionBookItem.ItemID
      if ItemID then
        self.ShowCompendiumTipMap[ItemID] = CollectionBookItem.ShowCompendiumTip
      end
    end
  else
    _SP.Logger.Log("s_BW_UM_UrbanMemory:InitShowCompendiumTipMap --- Config_C_CollectionBookContentTable is nil")
  end
end

function s_BW_UM_UrbanMemory:RefreshRewardInfoByLevel(InUrbanMemoryID, InOldLevel, InNewLevel)
  if nil == InUrbanMemoryID or nil == InOldLevel or nil == InNewLevel or InNewLevel < InOldLevel then
    return
  end
  if self.UrbanMemoryData[InUrbanMemoryID] then
    for Index = InOldLevel + 1, InNewLevel do
      if not self.UrbanMemoryData[InUrbanMemoryID].RewardInfo then
        self.UrbanMemoryData[InUrbanMemoryID].RewardInfo = {}
      end
      self.UrbanMemoryData[InUrbanMemoryID].RewardInfo[Index] = true
    end
  end
end

function s_BW_UM_UrbanMemory:GetCoreCollectionTrackIconData()
  local IconDataList = {}
  local TrackedID = self.TrackedCollectionInstanceID or 0
  if 0 == TrackedID then
    return IconDataList
  end
  local CollectionObjectModule = self:GetOtherSubModule("CollectionObjectSystem")
  if nil == CollectionObjectModule then
    return IconDataList
  end
  local IsSuccess, Location = CollectionObjectModule:GetCollectionLocationFromInstanceID(TrackedID)
  if IsSuccess and nil ~= Location then
    table.insert(IconDataList, {
      InstanceID = TrackedID,
      Location = Location,
      IsActiveTrack = true
    })
  end
  return IconDataList
end

function s_BW_UM_UrbanMemory:GetIconState(observe_state, ObserveID)
  local ObserveCollection = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ObserveCollectionTable, ObserveID)
  if nil == ObserveCollection then
    _SP.Logger.LogCfgError("P_ObserveCollectionTable", ObserveID, nil, "s_BW_UM_UrbanMemory:GetIconState --- ObserveCollection is nil, ObserveID=%s", tostring(ObserveID))
    return _SP.DataManager.DataEnumTypeConfig.ObserveCollectionState.Complete
  end
  local ObserveCollectionType = ObserveCollection.ObserveCollectionType
  if ObserveCollectionType == _SP.DataManager.DataEnumTypeConfig.ObserveCollectionType.WithoutCondition then
    if observe_state == self.ParentSubModule.SubModuleConfig.ObserveCollectionWatchState.Reach_Observe then
      return _SP.DataManager.DataEnumTypeConfig.ObserveCollectionState.Complete
    else
      return _SP.DataManager.DataEnumTypeConfig.ObserveCollectionState.Reach
    end
  elseif ObserveCollectionType == _SP.DataManager.DataEnumTypeConfig.ObserveCollectionType.Invisible then
    if observe_state == self.ParentSubModule.SubModuleConfig.ObserveCollectionWatchState.Reach_NotObserve then
      return _SP.DataManager.DataEnumTypeConfig.ObserveCollectionState.Reach
    else
      return _SP.DataManager.DataEnumTypeConfig.ObserveCollectionState.Complete
    end
  elseif ObserveCollectionType == _SP.DataManager.DataEnumTypeConfig.ObserveCollectionType.Tag then
    if observe_state == self.ParentSubModule.SubModuleConfig.ObserveCollectionWatchState.NotReach_NotObserve then
      return _SP.DataManager.DataEnumTypeConfig.ObserveCollectionState.Complete
    elseif observe_state == self.ParentSubModule.SubModuleConfig.ObserveCollectionWatchState.NotReach_Observe then
      return _SP.DataManager.DataEnumTypeConfig.ObserveCollectionState.Not
    elseif observe_state == self.ParentSubModule.SubModuleConfig.ObserveCollectionWatchState.Reach_NotObserve then
      return _SP.DataManager.DataEnumTypeConfig.ObserveCollectionState.Reach
    elseif observe_state == self.ParentSubModule.SubModuleConfig.ObserveCollectionWatchState.Reach_Observe then
      return _SP.DataManager.DataEnumTypeConfig.ObserveCollectionState.Complete
    end
  end
end

return s_BW_UM_UrbanMemory
