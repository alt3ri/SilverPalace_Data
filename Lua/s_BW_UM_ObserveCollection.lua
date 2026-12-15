local s_BW_UM_ObserveCollection = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")

function s_BW_UM_ObserveCollection:OnConstruct()
  self.Config_P_ObserveCollectionTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ObserveCollectionTable)
  self.Config_P_UrbanMemoryLevelGroupTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_UrbanMemoryLevelGroupTable)
  self.Config_C_ObserveCollectionParamTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ObserveCollectionParamTable)
  self.ObserveCollectionData = {}
  self.EveryLevelUnlockCollections = {}
  self:InitCollectionData()
  self:InitWithoutConditionCollectionState()
  self.Handle_SC_URBAN_MEMORY_OBSERVE_RESPONSE = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_URBAN_MEMORY_OBSERVE_RESPONSE.cmd, self, self.On_SC_URBAN_MEMORY_OBSERVE_RESPONSE_Rsp)
end

function s_BW_UM_ObserveCollection:OnInitializeNetworkData()
end

function s_BW_UM_ObserveCollection:OnInitialize()
end

function s_BW_UM_ObserveCollection:OnUnInitialize()
  if self.Handle_SC_URBAN_MEMORY_OBSERVE_RESPONSE then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_SC_URBAN_MEMORY_OBSERVE_RESPONSE)
    self.Handle_SC_URBAN_MEMORY_OBSERVE_RESPONSE = nil
  end
end

function s_BW_UM_ObserveCollection:InitCollectionData()
  for _, ObserveCollectionItem in pairs(self.Config_P_ObserveCollectionTable) do
    local ObserveCollectionType = ObserveCollectionItem.ObserveCollectionType
    if ObserveCollectionType == _SP.DataManager.DataEnumTypeConfig.ObserveCollectionType.Invisible or ObserveCollectionType == _SP.DataManager.DataEnumTypeConfig.ObserveCollectionType.Tag then
      local LevelGroup = ObserveCollectionItem.UrbanMemoryLevelGroupID
      if nil ~= LevelGroup and self.Config_P_UrbanMemoryLevelGroupTable[LevelGroup] then
        local UrbanMemoryID = self.Config_P_UrbanMemoryLevelGroupTable[LevelGroup].UrbanMemoryID
        local LevelCondition = self.Config_P_UrbanMemoryLevelGroupTable[LevelGroup].UrbanMemoryLevel
        if nil ~= UrbanMemoryID and nil ~= LevelCondition then
          if not self.EveryLevelUnlockCollections[UrbanMemoryID] then
            self.EveryLevelUnlockCollections[UrbanMemoryID] = {}
          end
          if not self.EveryLevelUnlockCollections[UrbanMemoryID][LevelCondition] then
            self.EveryLevelUnlockCollections[UrbanMemoryID][LevelCondition] = {}
          end
          table.insert(self.EveryLevelUnlockCollections[UrbanMemoryID][LevelCondition], ObserveCollectionItem.ID)
        end
      end
    end
  end
end

function s_BW_UM_ObserveCollection:Send_CS_URBAN_MEMORY_OBSERVE_REQUEST_Req(ObserveCollectionID)
  local ReqBody = {observe_cfg_id = ObserveCollectionID}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_URBAN_MEMORY_OBSERVE_REQUEST, ReqBody, false)
end

function s_BW_UM_ObserveCollection:On_SC_URBAN_MEMORY_OBSERVE_RESPONSE_Rsp(msg)
  if msg and 0 == msg.result then
    self:SetObserveCollectionStateByID(msg.observe_cfg_id, msg.observe_state)
    if msg.new_level and msg.new_experience then
      local UrbanMemorySystem = self:GetSubModuleOtherSystem("UrbanMemory")
      if UrbanMemorySystem and self.Config_P_ObserveCollectionTable and self.Config_P_ObserveCollectionTable[msg.observe_cfg_id] then
        local ObserveExp = self.Config_P_ObserveCollectionTable[msg.observe_cfg_id].ObserveExp
        if ObserveExp and ObserveExp[1] then
          if ObserveExp[2] and 0 ~= ObserveExp[2] then
            local CurrentUrbanMemoryData = UrbanMemorySystem:GetUrbanMemoryDataByID(ObserveExp[1])
            if CurrentUrbanMemoryData.Level ~= msg.new_level or CurrentUrbanMemoryData.Exp ~= msg.new_experience then
              local PopupSystem = self:GetOtherSubModule("Popup")
              if PopupSystem then
                PopupSystem:ShowToastWidgetByID(1011703000, nil, ObserveExp[2])
              end
            end
          end
          UrbanMemorySystem:SetUrbanMemoryLevelOrExpByID(ObserveExp[1], msg.new_level, msg.new_experience)
        end
      end
    end
    self.ParentSubModule.Delegate_ObserveCollection_State:Broadcast(msg.observe_cfg_id)
    self.ParentSubModule.Delegate_ObserveCollection_Update:Broadcast()
  else
    _SP.Logger.LogFormat("s_BW_UM_UrbanMemory:On_SC_URBAN_MEMORY_OBSERVE_RESPONSE_Rsp --- result: %d", msg.result)
  end
end

function s_BW_UM_ObserveCollection:GetAllObserveCollectionsState()
  return self.ObserveCollectionData
end

function s_BW_UM_ObserveCollection:GetObserveCollectionStateIsReachNotObserve(UrbanMemoryID)
  if self.EveryLevelUnlockCollections[UrbanMemoryID] then
    local CurLevel, CurExp = self.ParentSubModule:GetUrbanMemoryExpAndLevelByID(UrbanMemoryID)
    if nil ~= CurLevel then
      for Level, Collections in pairs(self.EveryLevelUnlockCollections[UrbanMemoryID]) do
        if Level <= CurLevel then
          for _, ObserveCollectionConfigID in ipairs(Collections) do
            if nil ~= self.ObserveCollectionData[ObserveCollectionConfigID] and self.ObserveCollectionData[ObserveCollectionConfigID] == self.ParentSubModule.SubModuleConfig.ObserveCollectionWatchState.Reach_NotObserve then
              return true
            end
          end
        end
      end
    end
  end
  return false
end

function s_BW_UM_ObserveCollection:ObserveCollectionByID(ObserveCollectionID)
  if self.Config_P_ObserveCollectionTable and self.Config_P_ObserveCollectionTable[ObserveCollectionID] then
    self:TrackDataReport_ObserveCollection(ObserveCollectionID)
    self:Send_CS_URBAN_MEMORY_OBSERVE_REQUEST_Req(ObserveCollectionID)
  else
    _SP.Logger.LogFormat("s_BW_UM_ObserveCollection:ObserveCollectionByID --- Config_P_ObserveCollectionTable is nil --- ObserveCollectionID : %d", ObserveCollectionID)
  end
end

function s_BW_UM_ObserveCollection:SetObserveCollectionStateByID(ObserveCollectionID, InState)
  self.ObserveCollectionData[ObserveCollectionID] = self:TranslateObserveCollectionState(ObserveCollectionID, InState)
end

function s_BW_UM_ObserveCollection:SetObserveCollectionWatchStateByID(ObserveCollectionID, InWatchState)
  self.ObserveCollectionData[ObserveCollectionID] = InWatchState
end

function s_BW_UM_ObserveCollection:GetObserveCollectionStateByID(ObserveCollectionID)
  if self.ObserveCollectionData[ObserveCollectionID] then
    return self.ObserveCollectionData[ObserveCollectionID]
  else
    return self.ParentSubModule.SubModuleConfig.ObserveCollectionWatchState.NotReach_NotObserve
  end
end

function s_BW_UM_ObserveCollection:TranslateObserveCollectionState(ObserveCollectionID, InState)
  local ClientObserveState = self.ParentSubModule.SubModuleConfig.ObserveCollectionWatchState.NotReach_NotObserve
  if self.Config_P_ObserveCollectionTable[ObserveCollectionID] then
    if InState == ProtoCommMacroEnum.EnmObserveCollectibleState.ENM_OCS_NOT_OBSERVED then
      local UnlockCondition = self.Config_P_ObserveCollectionTable[ObserveCollectionID].UrbanMemoryLevelGroupID
      if self.Config_P_UrbanMemoryLevelGroupTable[UnlockCondition] then
        local ConditionLevel = self.Config_P_UrbanMemoryLevelGroupTable[UnlockCondition].UrbanMemoryLevel
        local UrbanMemoryID = self.Config_P_UrbanMemoryLevelGroupTable[UnlockCondition].UrbanMemoryID
        local UrbanMemorySystem = self:GetSubModuleOtherSystem("UrbanMemory")
        if UrbanMemorySystem then
          local CurrentUrbanMemoryData = UrbanMemorySystem:GetUrbanMemoryDataByID(UrbanMemoryID)
          if CurrentUrbanMemoryData then
            local CurrentUrbanMemoryLevel = CurrentUrbanMemoryData.Level
            if ConditionLevel <= CurrentUrbanMemoryLevel then
              ClientObserveState = self.ParentSubModule.SubModuleConfig.ObserveCollectionWatchState.Reach_NotObserve
            else
              ClientObserveState = self.ParentSubModule.SubModuleConfig.ObserveCollectionWatchState.NotReach_NotObserve
            end
          end
        end
      end
    elseif InState == ProtoCommMacroEnum.EnmObserveCollectibleState.ENM_OCS_MARKED then
      ClientObserveState = self.ParentSubModule.SubModuleConfig.ObserveCollectionWatchState.NotReach_Observe
    elseif InState == ProtoCommMacroEnum.EnmObserveCollectibleState.ENM_OCS_FULLY_OBSERVED then
      ClientObserveState = self.ParentSubModule.SubModuleConfig.ObserveCollectionWatchState.Reach_Observe
    end
  end
  return ClientObserveState
end

function s_BW_UM_ObserveCollection:InitUnlockCollectionState(UrbanMemoryID, OldLevel, NewLevel)
  if nil == UrbanMemoryID or nil == OldLevel or nil == NewLevel then
    return
  end
  if self.EveryLevelUnlockCollections[UrbanMemoryID] then
    for Index = OldLevel + 1, NewLevel do
      if self.EveryLevelUnlockCollections[UrbanMemoryID][Index] then
        for _, ObserveCollectionConfigID in ipairs(self.EveryLevelUnlockCollections[UrbanMemoryID][Index]) do
          if not self.ObserveCollectionData[ObserveCollectionConfigID] then
            self:SetObserveCollectionWatchStateByID(ObserveCollectionConfigID, self.ParentSubModule.SubModuleConfig.ObserveCollectionWatchState.Reach_NotObserve)
          elseif self.ObserveCollectionData[ObserveCollectionConfigID] == self.ParentSubModule.SubModuleConfig.ObserveCollectionWatchState.NotReach_NotObserve or self.ObserveCollectionData[ObserveCollectionConfigID] == self.ParentSubModule.SubModuleConfig.ObserveCollectionWatchState.NotReach_Observe then
            self:SetObserveCollectionWatchStateByID(ObserveCollectionConfigID, self.ParentSubModule.SubModuleConfig.ObserveCollectionWatchState.Reach_NotObserve)
          end
        end
      end
    end
  end
end

function s_BW_UM_ObserveCollection:InitWithoutConditionCollectionState()
  for _, ObserveCollectionItem in pairs(self.Config_P_ObserveCollectionTable) do
    local ObserveCollectionType = ObserveCollectionItem.ObserveCollectionType
    if ObserveCollectionType == _SP.DataManager.DataEnumTypeConfig.ObserveCollectionType.WithoutCondition then
      local ObserveCollectionConfigID = ObserveCollectionItem.ID
      if not self.ObserveCollectionData[ObserveCollectionConfigID] then
        self:SetObserveCollectionWatchStateByID(ObserveCollectionConfigID, self.ParentSubModule.SubModuleConfig.ObserveCollectionWatchState.Reach_NotObserve)
      end
    end
  end
end

function s_BW_UM_ObserveCollection:TrackDataReport_ObserveCollection(CollectionId)
  _SP.Logger.Log("s_BW_UM_ObserveCollection:TrackDataReport_ObserveCollection - Enter - CollectionId: %d", CollectionId)
  if not CollectionId then
    _SP.Logger.LogWarn("s_BW_UM_ObserveCollection:TrackDataReport_ObserveCollection - CollectionId is nil")
    return
  end
  if self.Config_P_ObserveCollectionTable and self.Config_P_ObserveCollectionTable[CollectionId] then
    local CollectionType = self.Config_P_ObserveCollectionTable[CollectionId].ObserveCollectionType
    if CollectionType then
      local event_data = {}
      event_data.collection_id = tonumber(CollectionId)
      event_data.collection_type = tostring(CollectionType)
      local config = _SP.TrackSystem.Config
      _SP.Logger.LogFormat("s_BW_UM_ObserveCollection:TrackDataReport_ObserveCollection - CollectionId: %d - CollectionType: %s", CollectionId, tostring(event_data.collection_type))
      _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.UrbanMemory, config.SubCategoryType.Collection_Info_Watch, event_data)
    end
  else
    _SP.Logger.LogWarn("s_BW_UM_ObserveCollection:TrackDataReport_ObserveCollection - Collection Config is nil - CollectionId: %d ", CollectionId)
  end
end

return s_BW_UM_ObserveCollection
