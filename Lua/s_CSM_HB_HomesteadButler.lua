local s_CSM_HB_HomesteadButler = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")
local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")

function s_CSM_HB_HomesteadButler:OnConstruct(waitingList)
  self.OnHouseButlerInfoDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnHouseButlerSkillUpdateDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnHouseButlerClaimPeriodicDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnHouseButlerUpdateDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnHouseButlerPendingDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnHouseButlerDataChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnHouseResident = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnDungeonSweepDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.WaitInitNetDataHandle = nil
  self.bConfigInited = false
  self.bNetDataReady = false
  self.IsDisConnected = false
  self.CurrentHouseId = 0
  self.PendingInfoHouseId = 0
  self.PendingUpgradeSkillGroup = 0
  self.PendingClaimHouseId = 0
  self.ButlerConfigByButlerId = {}
  self.ButlerConfigByHouseId = {}
  self.SkillConfigById = {}
  self.SkillConfigListByGroup = {}
  self.SkillConfigByGroupLevel = {}
  self.SkillEffectTypeToShowItemId = {}
  self.SkillDataBySkillGroup = {}
  self.SkillDataByHouseId = {}
  self.SkillDataListByHouseId = {}
  self.PendingDataByHouseId = {}
  self.PendingDataListByHouseId = {}
  self._HouseInteriorButlerWeeklyDungeonTypeInstToDungeonID = {
    [self.ParentSubModule.SubModuleConfig.ButlerWeeklyDungeonTypeInst] = 0
  }
  self.bTeleportToHouseSkillUnlocked = false
  self.bButlerWeeklyDungeonSkillUnlocked = false
  self.bButlerDungeonSweepSkillUnlocked = false
  self.ButlerWeeklyDungeonID = 0
  self.ButlerWeeklyDungeonLeftCount = 0
  self.ButlerWeeklyDungeonTotalCount = 0
  self.ButlerDungeonSweepLeftCount = 0
  self.ButlerDungeonSweepTotalCount = 0
  self:_ResetResidentData()
end

function s_CSM_HB_HomesteadButler:OnInitializeNetworkData(waitingList)
  self.Handle_HouseInfo = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_HOUSE_INFO.cmd, self, self.OnRecv_HouseInfo)
  self.DungeonSweepHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_DUNGEONS_SWEEP_RSP.cmd, self, self.DungeonSweepRsp)
  self.ButlerResidentEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_STATION_INTERIOR_RESIDENT_RSP.cmd, self, self._OnRspHouseButlerResident)
  self.ButlerInfoEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_HOUSE_BUTLER_INFO_RSP.cmd, self, self._OnRspHouseButlerInfo)
  self.ButlerUpgradeSkillEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_HOUSE_BUTLER_UNLOCK_SKILL_RSP.cmd, self, self._OnRspHouseButlerUpgradeSkill)
  self.ButlerClaimPeriodicEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_HOUSE_BUTLER_CLAIM_PERIODIC_RSP.cmd, self, self._OnRspHouseButlerClaimPeriodic)
  self.ButlerClaimAllPeriodicEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_HOUSE_BUTLER_CLAIM_ALL_PERIODIC_RSP.cmd, self, self._OnRspHouseButlerClaimAllPeriodic)
  self.ButlerUpdateNotifyEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_HOUSE_BUTLER_UPDATE_NTF.cmd, self, self._OnNtfHouseButlerUpdate)
  self.ButlerPendingNotifyEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_HOUSE_BUTLER_PENDING_NTF.cmd, self, self._OnNtfHouseButlerPending)
  if _SP.NetWork:IsNetMode() then
    self.NetHandler_NetDisConnected = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self._OnDisConnected)
    self.NetHandler_NetEstablished = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self._OnEstablished)
  end
  if self.ParentSubModule:IsInHomeDecorateMainModule() then
    self:_RequestCurrentInteriorFurniture()
    self:GetHouseSystemInfo()
    self:ReqCurrentHouseButlerInfo(waitingList)
  end
end

function s_CSM_HB_HomesteadButler:OnInitialize(waitingList)
  self:_InitConfigData()
end

function s_CSM_HB_HomesteadButler:OnUnInitialize()
  if self.Handle_HouseInfo then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_HouseInfo)
    self.Handle_HouseInfo = nil
  end
  if self.ButlerInfoEventID then
    _SP.NetWork:UnRegisterNetHandler(self.ButlerInfoEventID)
    self.ButlerInfoEventID = nil
  end
  if self.ButlerResidentEventID then
    _SP.NetWork:UnRegisterNetHandler(self.ButlerResidentEventID)
    self.ButlerResidentEventID = nil
  end
  if self.ButlerClaimPeriodicEventID then
    _SP.NetWork:UnRegisterNetHandler(self.ButlerClaimPeriodicEventID)
    self.ButlerClaimPeriodicEventID = nil
  end
  if self.ButlerClaimAllPeriodicEventID then
    _SP.NetWork:UnRegisterNetHandler(self.ButlerClaimAllPeriodicEventID)
    self.ButlerClaimAllPeriodicEventID = nil
  end
  if self.ButlerUpdateNotifyEventID then
    _SP.NetWork:UnRegisterNetHandler(self.ButlerUpdateNotifyEventID)
    self.ButlerUpdateNotifyEventID = nil
  end
  if self.ButlerUpgradeSkillEventID then
    _SP.NetWork:UnRegisterNetHandler(self.ButlerUpgradeSkillEventID)
    self.ButlerUpgradeSkillEventID = nil
  end
  if self.ButlerPendingNotifyEventID then
    _SP.NetWork:UnRegisterNetHandler(self.ButlerPendingNotifyEventID)
    self.ButlerPendingNotifyEventID = nil
  end
  if nil ~= self.DungeonSweepHandle then
    _SP.NetWork:UnRegisterNetHandler(self.DungeonSweepHandle)
    self.DungeonSweepHandle = nil
  end
  if self.NetHandler_NetDisConnected then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetDisConnected)
    self.NetHandler_NetDisConnected = nil
  end
  if self.NetHandler_NetEstablished then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetEstablished)
    self.NetHandler_NetEstablished = nil
  end
  self:_FinishWaiting()
  self:_ResetNetworkData()
end

function s_CSM_HB_HomesteadButler:OnClear(waitingList)
end

function s_CSM_HB_HomesteadButler:OnActive()
end

function s_CSM_HB_HomesteadButler:ReqCurrentHouseButlerInfo(waitingList)
  self.CurrentHouseId = tonumber(self.CurrentHouseId) or 0
  if self.CurrentHouseId > 0 and _SP.NetWork:IsNetMode() then
    self:RequestHouseButlerInfo(self.CurrentHouseId, waitingList)
  end
end

function s_CSM_HB_HomesteadButler:_RequestCurrentInteriorFurniture()
  local world_region_module = self:GetOtherSubModule("WorldRegionModule")
  if nil == world_region_module then
    return
  end
  local map_id = tonumber(world_region_module:GetCurrentMapID())
  self:_RequestFurnitureForMapID(map_id)
end

function s_CSM_HB_HomesteadButler:_RequestFurnitureForMapID(map_id)
  map_id = tonumber(map_id)
  local house_id = self:GetHouseIDByMapID(map_id)
  self.CurrentHouseId = house_id or 0
end

function s_CSM_HB_HomesteadButler:_OnWorldRegionMapIDChanged(map_id)
  self:_RequestFurnitureForMapID(map_id)
end

function s_CSM_HB_HomesteadButler:_FindFurnitureConfigRow(config_table, row_id)
  row_id = tonumber(row_id)
  if nil == config_table or nil == row_id then
    return nil
  end
  local direct_row = config_table[row_id]
  if nil ~= direct_row then
    return direct_row
  end
  for _, row in pairs(config_table) do
    if tonumber(row.ID) == row_id then
      return row
    end
  end
  return nil
end

function s_CSM_HB_HomesteadButler:_BuildInteriorHouseIDByMapID()
  local map_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HomeDecorationMapTable)
  local house_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseInteriorTable)
  if nil == map_table or nil == house_table then
    return nil
  end
  local map_house_index = {}
  for map_key, map_row in pairs(map_table) do
    local map_id = tonumber(map_row.MapId)
    local config_id = tonumber(map_row.ID or map_key)
    local house_row = self:_FindFurnitureConfigRow(house_table, config_id)
    if nil ~= map_id and map_id > 0 and nil ~= house_row then
      map_house_index[map_id] = tonumber(house_row.HouseID)
    end
  end
  return map_house_index
end

function s_CSM_HB_HomesteadButler:GetHouseIDByMapID(map_id)
  map_id = tonumber(map_id)
  if nil == map_id or map_id <= 0 then
    return nil
  end
  if nil == self._InteriorHouseIDByMapID then
    self._InteriorHouseIDByMapID = self:_BuildInteriorHouseIDByMapID() or {}
  end
  return self._InteriorHouseIDByMapID[map_id]
end

function s_CSM_HB_HomesteadButler:_FinishWaiting()
  if self.WaitInitNetDataHandle ~= nil then
    self.WaitInitNetDataHandle:OnWaitingOver()
    self.WaitInitNetDataHandle = nil
  end
end

function s_CSM_HB_HomesteadButler:_ResetNetworkData()
  self.bNetDataReady = false
  self.PendingInfoHouseId = 0
  self.PendingUpgradeSkillGroup = 0
  self.PendingClaimHouseId = 0
  self.SkillDataBySkillGroup = {}
  self.SkillDataByHouseId = {}
  self.SkillDataListByHouseId = {}
  self.PendingDataByHouseId = {}
  self.PendingDataListByHouseId = {}
  self:_ResetResidentData()
end

function s_CSM_HB_HomesteadButler:_ResetResidentData()
  self.ResidentCharacterUIDToHouseID = {}
  self.ButlerCharacterUIDToHouseID = {}
  self.HouseIDToButlerCharacterUID = {}
  self.HouseResidenCharacterUIDMap = {}
end

function s_CSM_HB_HomesteadButler:_ClearHouseButlerData(houseId)
  local butlerId = self.HouseIDToButlerCharacterUID[houseId]
  if nil ~= butlerId and self.ButlerCharacterUIDToHouseID[butlerId] == houseId then
    self.ButlerCharacterUIDToHouseID[butlerId] = nil
  end
  self.HouseIDToButlerCharacterUID[houseId] = nil
end

function s_CSM_HB_HomesteadButler:_ReplaceHouseResidentData(houseId, interiorInfo)
  houseId = tonumber(houseId) or 0
  if houseId <= 0 or type(interiorInfo) ~= "table" then
    return false
  end
  local interiorHouseId = tonumber(interiorInfo.house_id) or 0
  if interiorHouseId > 0 and interiorHouseId ~= houseId then
    _SP.Logger.LogWarn("s_CSM_HB_HomesteadButler:_ReplaceHouseResidentData house_id mismatch: %d/%d", houseId, interiorHouseId)
  end
  local residentSet = {}
  for _, residentUID in ipairs(interiorInfo.resident_char_uid or {}) do
    local residentId = tonumber(residentUID) or 0
    if residentId > 0 then
      residentSet[residentId] = true
    end
  end
  local butlerId = tonumber(interiorInfo.housekeeper_char_uid) or 0
  if butlerId > 0 and not residentSet[butlerId] then
    _SP.Logger.LogWarn("s_CSM_HB_HomesteadButler:_ReplaceHouseResidentData housekeeper is not resident. house_id: %d, uid: %d", houseId, butlerId)
    return false
  end
  for residentId in pairs(self.HouseResidenCharacterUIDMap[houseId] or {}) do
    if self.ResidentCharacterUIDToHouseID[residentId] == houseId then
      self.ResidentCharacterUIDToHouseID[residentId] = nil
    end
  end
  self:_ClearHouseButlerData(houseId)
  self.HouseResidenCharacterUIDMap[houseId] = residentSet
  for residentId in pairs(residentSet) do
    local oldHouseId = self.ResidentCharacterUIDToHouseID[residentId]
    if nil ~= oldHouseId and oldHouseId ~= houseId then
      local oldResidentSet = self.HouseResidenCharacterUIDMap[oldHouseId]
      if nil ~= oldResidentSet then
        oldResidentSet[residentId] = nil
      end
      if self.HouseIDToButlerCharacterUID[oldHouseId] == residentId then
        self:_ClearHouseButlerData(oldHouseId)
      end
    end
    self.ResidentCharacterUIDToHouseID[residentId] = houseId
  end
  if butlerId > 0 then
    local oldHouseId = self.ButlerCharacterUIDToHouseID[butlerId]
    if nil ~= oldHouseId and oldHouseId ~= houseId then
      self:_ClearHouseButlerData(oldHouseId)
    end
    self.HouseIDToButlerCharacterUID[houseId] = butlerId
    self.ButlerCharacterUIDToHouseID[butlerId] = houseId
  end
  return true
end

function s_CSM_HB_HomesteadButler:_OnDisConnected()
  self.IsDisConnected = true
  self:_FinishWaiting()
  self:_ResetNetworkData()
end

function s_CSM_HB_HomesteadButler:_OnEstablished()
  if not self.IsDisConnected then
    return
  end
  self.IsDisConnected = false
  self:_ResetNetworkData()
  if self.ParentSubModule:IsInHomeDecorateMainModule() then
    self:_RequestCurrentInteriorFurniture()
    self:GetHouseSystemInfo()
    self:ReqCurrentHouseButlerInfo()
  end
end

function s_CSM_HB_HomesteadButler:PrintMsgErrorCode(text, errorCode)
  if self.ParentSubModule ~= nil and nil ~= self.ParentSubModule.OnProtocolErrorCode then
    self.ParentSubModule:OnProtocolErrorCode(text, errorCode)
  else
    _SP.Logger.LogWarn("%s: %s", tostring(text), _SP.NetWork:GetErrorMessage(errorCode))
  end
end

function s_CSM_HB_HomesteadButler:GetHouseSystemInfo()
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_HOUSE_INFO, {}, false)
end

function s_CSM_HB_HomesteadButler:RequestHouseInteriorResident(houseId, characterIdList, butlerCharacterId)
  _SP.Logger.Log("s_CSM_HB_HomesteadButler: RequestHouseInteriorResident HouseId: %d", houseId)
  butlerCharacterId = butlerCharacterId or 0
  characterIdList = characterIdList or {}
  if butlerCharacterId > 0 then
    local butlerCharacterIdExist = false
    for i = 1, #characterIdList do
      if characterIdList[i] == butlerCharacterId then
        butlerCharacterIdExist = true
        break
      end
    end
    if not butlerCharacterIdExist then
      characterIdList[#characterIdList + 1] = butlerCharacterId
    end
  end
  local req = {
    house_id = houseId,
    char_uid = characterIdList,
    housekeeper_char_uid = butlerCharacterId or 0
  }
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_STATION_INTERIOR_RESIDENT_REQ, req, false)
end

function s_CSM_HB_HomesteadButler:RequestHouseButlerInfo(houseId, waitingList)
  houseId = tonumber(houseId) or 0
  if houseId <= 0 then
    _SP.Logger.LogWarn("s_CSM_HB_HomesteadButler:RequestHouseButlerInfo invalid houseId: %s", tostring(houseId))
    return false
  end
  self:_InitConfigData()
  self.PendingInfoHouseId = houseId
  self.bNetDataReady = false
  if nil ~= waitingList and nil == self.WaitInitNetDataHandle then
    self.WaitInitNetDataHandle = waitingList:RegisterWaitingList("WaitHouseButlerInfo")
  end
  _SP.Logger.Log("s_CSM_HB_HomesteadButler: RequestHouseButlerInfo HouseId: %d", houseId)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_HOUSE_BUTLER_INFO_REQ, {house_id = houseId}, false)
  return true
end

function s_CSM_HB_HomesteadButler:RequestHouseButlerUpgradeSkill(skillGroup)
  skillGroup = tonumber(skillGroup) or 0
  if skillGroup <= 0 then
    _SP.Logger.LogWarn("s_CSM_HB_HomesteadButler:RequestHouseButlerUpgradeSkill invalid skillGroup: %s", tostring(skillGroup))
    return false
  end
  if self.PendingUpgradeSkillGroup > 0 then
    _SP.Logger.LogWarn("s_CSM_HB_HomesteadButler:RequestHouseButlerUpgradeSkill request pending. SkillGroup: %d", self.PendingUpgradeSkillGroup)
    return false
  end
  self.PendingUpgradeSkillGroup = skillGroup
  _SP.Logger.Log("s_CSM_HB_HomesteadButler: RequestHouseButlerUpgradeSkill SkillGroup: %d", skillGroup)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_HOUSE_BUTLER_UNLOCK_SKILL_REQ, {skill_group = skillGroup}, false)
  return true
end

function s_CSM_HB_HomesteadButler:RequestHouseButlerClaimPeriodic(houseId, skill_group)
  houseId = tonumber(houseId) or 0
  if houseId <= 0 then
    _SP.Logger.LogWarn("s_CSM_HB_HomesteadButler:RequestHouseButlerClaimPeriodic invalid houseId: %s", tostring(houseId))
    return false
  end
  if self.PendingClaimHouseId > 0 then
    _SP.Logger.LogWarn("s_CSM_HB_HomesteadButler:RequestHouseButlerClaimPeriodic request pending. HouseId: %d", self.PendingClaimHouseId)
    return false
  end
  self.PendingClaimHouseId = houseId
  _SP.Logger.Log("s_CSM_HB_HomesteadButler: RequestHouseButlerClaimPeriodic HouseId: %d, SkillGroup: %d", houseId, skill_group)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_HOUSE_BUTLER_CLAIM_PERIODIC_REQ, {house_id = houseId, skill_group = skill_group}, false)
  return true
end

function s_CSM_HB_HomesteadButler:RequestHouseButlerClaimAllPeriodic(houseId)
  houseId = tonumber(houseId) or 0
  if houseId <= 0 then
    _SP.Logger.LogWarn("s_CSM_HB_HomesteadButler:RequestHouseButlerClaimPeriodic invalid houseId: %s", tostring(houseId))
    return false
  end
  if self.PendingClaimHouseId > 0 then
    _SP.Logger.LogWarn("s_CSM_HB_HomesteadButler:RequestHouseButlerClaimPeriodic request pending. HouseId: %d", self.PendingClaimHouseId)
    return false
  end
  self.PendingClaimHouseId = houseId
  _SP.Logger.Log("s_CSM_HB_HomesteadButler: RequestHouseButlerClaimPeriodic HouseId: %d", houseId)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_HOUSE_BUTLER_CLAIM_ALL_PERIODIC_REQ, {house_id = houseId}, false)
  return true
end

function s_CSM_HB_HomesteadButler:RequestHouseButlerUnlockSkill(skillGroup)
  return self:RequestHouseButlerUpgradeSkill(skillGroup)
end

function s_CSM_HB_HomesteadButler:_OnRspHouseButlerResident(msg)
  if nil == msg then
    _SP.Logger.LogWarn("s_CSM_HB_HomesteadButler:_OnRspHouseButlerResident msg is nil")
    return
  end
  if 0 ~= msg.result then
    self:PrintMsgErrorCode("s_CSM_HB_HomesteadButler: _OnRspHouseButlerResident", msg.result)
    return
  end
  local interiorInfo = msg.interior_info
  if type(interiorInfo) ~= "table" then
    _SP.Logger.LogWarn("s_CSM_HB_HomesteadButler:_OnRspHouseButlerResident invalid interior_info")
    return
  end
  local houseId = interiorInfo.house_id
  local butler_UID = tonumber(interiorInfo.housekeeper_char_uid) or 0
  for CharUID, _ in pairs(self.HouseResidenCharacterUIDMap[houseId] or {}) do
    self.ParentSubModule:UpdateNonButlerResidentByCharacterUID(houseId, CharUID, true)
  end
  local old_butlerUID = self.HouseIDToButlerCharacterUID[houseId] or 0
  if not self:_ReplaceHouseResidentData(interiorInfo.house_id, interiorInfo) then
    _SP.Logger.LogWarn("s_CSM_HB_HomesteadButler:_OnRspHouseButlerResident _ReplaceHouseResidentData invalid interior_info")
    return
  end
  if butler_UID > 0 and old_butlerUID ~= butler_UID then
    self:RequestHouseButlerInfo(houseId)
  end
  for CharUID, _ in pairs(self.HouseResidenCharacterUIDMap[houseId] or {}) do
    if CharUID ~= butler_UID then
      self.ParentSubModule:UpdateNonButlerResidentByCharacterUID(houseId, CharUID, false)
    end
  end
  self.OnHouseResident:Broadcast(tonumber(interiorInfo.house_id), interiorInfo.resident_char_uid or {}, butler_UID)
end

function s_CSM_HB_HomesteadButler:_OnRspHouseButlerInfo(msg)
  local requestHouseId = self.PendingInfoHouseId
  if nil == msg then
    self.PendingInfoHouseId = 0
    self:_FinishWaiting()
    _SP.Logger.LogWarn("s_CSM_HB_HomesteadButler:_OnRspHouseButlerInfo msg is nil")
    self.OnHouseButlerInfoDelegate:Broadcast(false, requestHouseId, -1)
    return
  end
  local responseHouseId = tonumber(msg.house_id) or 0
  if requestHouseId > 0 and responseHouseId > 0 and responseHouseId ~= requestHouseId then
    _SP.Logger.LogWarn("s_CSM_HB_HomesteadButler:_OnRspHouseButlerInfo stale response. RequestHouseId: %d, ResponseHouseId: %d", requestHouseId, responseHouseId)
    return
  end
  self.PendingInfoHouseId = 0
  self:_FinishWaiting()
  local result = tonumber(msg.result) or -1
  if 0 ~= result then
    self:PrintMsgErrorCode("s_CSM_HB_HomesteadButler: _OnRspHouseButlerInfo", result)
    self.OnHouseButlerInfoDelegate:Broadcast(false, responseHouseId > 0 and responseHouseId or requestHouseId, result)
    return
  end
  local houseId = responseHouseId > 0 and responseHouseId or requestHouseId
  if houseId <= 0 then
    _SP.Logger.LogWarn("s_CSM_HB_HomesteadButler:_OnRspHouseButlerInfo invalid house_id")
    self.OnHouseButlerInfoDelegate:Broadcast(false, houseId, -1)
    return
  end
  self:_ReplaceSkillDataList(msg.skill_list or {})
  self:_RefreshHouseSkillData(houseId)
  self:_ReplacePendingData(houseId, msg.pending_list or {})
  self.bNetDataReady = true
  self.OnHouseButlerInfoDelegate:Broadcast(true, houseId, 0)
  self:_BroadcastHouseSkillDataChanged()
end

function s_CSM_HB_HomesteadButler:_OnRspHouseButlerUpgradeSkill(msg)
  local requestSkillGroup = self.PendingUpgradeSkillGroup
  self.PendingUpgradeSkillGroup = 0
  if nil == msg then
    _SP.Logger.LogWarn("s_CSM_HB_HomesteadButler:_OnRspHouseButlerUpgradeSkill msg is nil")
    self.OnHouseButlerSkillUpdateDelegate:Broadcast(false, requestSkillGroup, -1)
    return
  end
  local result = tonumber(msg.result) or -1
  if 0 ~= result then
    self:PrintMsgErrorCode("s_CSM_HB_HomesteadButler: _OnRspHouseButlerUpgradeSkill", result)
    self.OnHouseButlerSkillUpdateDelegate:Broadcast(false, requestSkillGroup, result)
    return
  end
  local changedSkillGroups = {}
  if nil ~= msg.skill_list then
    changedSkillGroups = self:_ReplaceSkillDataList(msg.skill_list)
  end
  if 0 == #changedSkillGroups and requestSkillGroup > 0 then
    changedSkillGroups[1] = requestSkillGroup
  end
  self.OnHouseButlerSkillUpdateDelegate:Broadcast(true, changedSkillGroups, 0)
  self:_BroadcastHouseSkillDataChanged()
end

function s_CSM_HB_HomesteadButler:_OnRspHouseButlerClaimPeriodic(msg)
  local requestHouseId = self.PendingClaimHouseId
  if nil == msg then
    self.PendingClaimHouseId = 0
    _SP.Logger.LogWarn("s_CSM_HB_HomesteadButler:_OnRspHouseButlerClaimPeriodic msg is nil")
    self.OnHouseButlerClaimPeriodicDelegate:Broadcast(false, requestHouseId, {}, -1)
    return
  end
  local responseHouseId = tonumber(msg.house_id) or 0
  if requestHouseId > 0 and responseHouseId > 0 and responseHouseId ~= requestHouseId then
    self.PendingClaimHouseId = 0
    _SP.Logger.LogWarn("s_CSM_HB_HomesteadButler:_OnRspHouseButlerClaimPeriodic house mismatch. RequestHouseId: %d, ResponseHouseId: %d", requestHouseId, responseHouseId)
    self.OnHouseButlerClaimPeriodicDelegate:Broadcast(false, requestHouseId, {}, -1)
    return
  end
  self.PendingClaimHouseId = 0
  local houseId = responseHouseId > 0 and responseHouseId or requestHouseId
  local result = tonumber(msg.result) or -1
  if 0 ~= result then
    self:PrintMsgErrorCode("s_CSM_HB_HomesteadButler: _OnRspHouseButlerClaimPeriodic", result)
    self.OnHouseButlerClaimPeriodicDelegate:Broadcast(false, houseId, {}, result)
    return
  end
  if houseId <= 0 then
    _SP.Logger.LogWarn("s_CSM_HB_HomesteadButler:_OnRspHouseButlerClaimPeriodic invalid house_id")
    self.OnHouseButlerClaimPeriodicDelegate:Broadcast(false, houseId, {}, -1)
    return
  end
  local claimedList = self:_CopyPendingDataList({
    msg.claimed
  })
  if houseId > 0 then
    self:_ClearPendingData(houseId)
  end
  self.OnHouseButlerClaimPeriodicDelegate:Broadcast(true, houseId, claimedList, 0)
  self.OnHouseButlerPendingDelegate:Broadcast(houseId)
  self.OnHouseButlerDataChangedDelegate:Broadcast(houseId)
end

function s_CSM_HB_HomesteadButler:_OnRspHouseButlerClaimAllPeriodic(msg)
  local requestHouseId = self.PendingClaimHouseId
  if nil == msg then
    self.PendingClaimHouseId = 0
    _SP.Logger.LogWarn("s_CSM_HB_HomesteadButler:_OnRspHouseButlerClaimAllPeriodic msg is nil")
    self.OnHouseButlerClaimPeriodicDelegate:Broadcast(false, requestHouseId, {}, -1)
    return
  end
  local responseHouseId = tonumber(msg.house_id) or 0
  if requestHouseId > 0 and responseHouseId > 0 and responseHouseId ~= requestHouseId then
    self.PendingClaimHouseId = 0
    _SP.Logger.LogWarn("s_CSM_HB_HomesteadButler:_OnRspHouseButlerClaimAllPeriodic house mismatch. RequestHouseId: %d, ResponseHouseId: %d", requestHouseId, responseHouseId)
    self.OnHouseButlerClaimPeriodicDelegate:Broadcast(false, requestHouseId, {}, -1)
    return
  end
  self.PendingClaimHouseId = 0
  local houseId = responseHouseId > 0 and responseHouseId or requestHouseId
  local result = tonumber(msg.result) or -1
  if 0 ~= result then
    self:PrintMsgErrorCode("s_CSM_HB_HomesteadButler: _OnRspHouseButlerClaimAllPeriodic", result)
    self.OnHouseButlerClaimPeriodicDelegate:Broadcast(false, houseId, {}, result)
    return
  end
  if houseId <= 0 then
    _SP.Logger.LogWarn("s_CSM_HB_HomesteadButler:_OnRspHouseButlerClaimAllPeriodic invalid house_id")
    self.OnHouseButlerClaimPeriodicDelegate:Broadcast(false, houseId, {}, -1)
    return
  end
  local claimedList = self:_CopyPendingDataList(msg.claimed or {})
  self.OnHouseButlerClaimPeriodicDelegate:Broadcast(true, houseId, claimedList, 0)
  self.OnHouseButlerPendingDelegate:Broadcast(houseId)
  self.OnHouseButlerDataChangedDelegate:Broadcast(houseId)
end

function s_CSM_HB_HomesteadButler:_OnNtfHouseButlerUpdate(msg)
  if nil == msg then
    return
  end
  local skillGroup = tonumber(msg.skill_group) or 0
  local conditionProgress = tonumber(msg.condition_progress)
  if skillGroup <= 0 or nil == conditionProgress or conditionProgress < 0 then
    return
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_VEHICLE_HORSE_PARAM_REQ, {}, false)
  local skillData = self.SkillDataBySkillGroup[skillGroup]
  if nil == skillData then
    self.OnHouseButlerUpdateDelegate:Broadcast({skillGroup}, 0)
    return
  end
  skillData.ConditionProgress = conditionProgress
  for houseId, skillMap in pairs(self.SkillDataByHouseId) do
    if nil ~= skillMap[skillGroup] then
      self:_RefreshHouseSkillData(houseId)
    end
  end
  self:_BroadcastHouseSkillDataChanged(skillGroup)
end

function s_CSM_HB_HomesteadButler:_OnNtfHouseButlerPending(msg)
  if nil == msg then
    return
  end
  local houseId = tonumber(msg.house_id) or 0
  if houseId <= 0 then
    _SP.Logger.LogWarn("s_CSM_HB_HomesteadButler:_OnNtfHouseButlerPending invalid house_id")
    return
  end
  self:_ReplacePendingData(houseId, msg.pending_list)
  self.OnHouseButlerPendingDelegate:Broadcast(houseId)
  self.OnHouseButlerDataChangedDelegate:Broadcast(houseId)
end

function s_CSM_HB_HomesteadButler:OnRecv_HouseInfo(msg)
  if nil == msg then
    _SP.Logger.LogWarn("s_CSM_HB_HomesteadButler:OnRecv_HouseInfo msg is nil")
    return
  end
  if 0 ~= msg.result then
    self:PrintMsgErrorCode("s_CSM_HB_HomesteadButler:OnRecv_HouseInfo", msg.result)
    return
  end
  self:_ResetResidentData()
  for _, houseInfo in ipairs(msg.house_list or {}) do
    if type(houseInfo.interior_resident_info) == "table" then
      self:_ReplaceHouseResidentData(houseInfo.house_id, houseInfo.interior_resident_info)
    end
  end
end

function s_CSM_HB_HomesteadButler:RegisterOnHouseButlerInfoDelegate(luaObject, callback, ...)
  return self.OnHouseButlerInfoDelegate:Register(luaObject, callback, ...)
end

function s_CSM_HB_HomesteadButler:UnRegisterOnHouseButlerInfoDelegate(bindId)
  self.OnHouseButlerInfoDelegate:UnRegister(bindId)
end

function s_CSM_HB_HomesteadButler:RegisterOnHouseButlerSkillUpdateDelegate(luaObject, callback, ...)
  return self.OnHouseButlerSkillUpdateDelegate:Register(luaObject, callback, ...)
end

function s_CSM_HB_HomesteadButler:UnRegisterOnHouseButlerSkillUpdateDelegate(bindId)
  self.OnHouseButlerSkillUpdateDelegate:UnRegister(bindId)
end

function s_CSM_HB_HomesteadButler:RegisterOnHouseButlerClaimPeriodicDelegate(luaObject, callback, ...)
  return self.OnHouseButlerClaimPeriodicDelegate:Register(luaObject, callback, ...)
end

function s_CSM_HB_HomesteadButler:UnRegisterOnHouseButlerClaimPeriodicDelegate(bindId)
  self.OnHouseButlerClaimPeriodicDelegate:UnRegister(bindId)
end

function s_CSM_HB_HomesteadButler:RegisterOnHouseButlerUpdateDelegate(luaObject, callback, ...)
  return self.OnHouseButlerUpdateDelegate:Register(luaObject, callback, ...)
end

function s_CSM_HB_HomesteadButler:UnRegisterOnHouseButlerUpdateDelegate(bindId)
  self.OnHouseButlerUpdateDelegate:UnRegister(bindId)
end

function s_CSM_HB_HomesteadButler:RegisterOnHouseButlerPendingDelegate(luaObject, callback, ...)
  return self.OnHouseButlerPendingDelegate:Register(luaObject, callback, ...)
end

function s_CSM_HB_HomesteadButler:UnRegisterOnHouseButlerPendingDelegate(bindId)
  self.OnHouseButlerPendingDelegate:UnRegister(bindId)
end

function s_CSM_HB_HomesteadButler:RegisterOnHouseButlerDataChangedDelegate(luaObject, callback, ...)
  return self.OnHouseButlerDataChangedDelegate:Register(luaObject, callback, ...)
end

function s_CSM_HB_HomesteadButler:UnRegisterOnHouseButlerDataChangedDelegate(bindId)
  self.OnHouseButlerDataChangedDelegate:UnRegister(bindId)
end

function s_CSM_HB_HomesteadButler:RegisterOnHouseResidentDelegate(luaObject, callback, ...)
  return self.OnHouseResident:Register(luaObject, callback, ...)
end

function s_CSM_HB_HomesteadButler:UnRegisterOnHouseResidentDelegate(bindId)
  self.OnHouseResident:UnRegister(bindId)
end

function s_CSM_HB_HomesteadButler:RegisterOnDungeonSweepDelegate(luaObject, callback, ...)
  return self.OnDungeonSweepDelegate:Register(luaObject, callback, ...)
end

function s_CSM_HB_HomesteadButler:UnRegisterOnDungeonSweepDelegate(bindId)
  self.OnDungeonSweepDelegate:UnRegister(bindId)
end

function s_CSM_HB_HomesteadButler:_CopyItemList(itemList)
  local result = {}
  local itemListArray = itemList
  local maxCount = ProtoCommMacroEnum.MAX_HOUSE_BUTLER_PENDING_ITEM_NUM or 0
  if maxCount > 0 and maxCount < #itemListArray then
    _SP.Logger.LogWarn("s_CSM_HB_HomesteadButler:_CopyItemList items overflow. count: %d", #itemListArray)
  end
  for _, item in ipairs(itemListArray) do
    if type(item) == "table" then
      local itemId = tonumber(item.item_id) or 0
      local count = tonumber(item.count) or 0
      if itemId > 0 then
        result[#result + 1] = {item_id = itemId, count = count}
      end
    end
  end
  return result
end

function s_CSM_HB_HomesteadButler:_ParseItemCountList(itemCountStrList, moneyTypeCountStrList)
  local result = {}
  for _, item in ipairs(itemCountStrList or {}) do
    local splitArray = _SP.SPUtil.split(tostring(item), "=", true) or {}
    local itemId = tonumber(splitArray[1]) or 0
    local count = tonumber(splitArray[2]) or 0
    if itemId > 0 then
      result[#result + 1] = {item_id = itemId, count = count}
    end
  end
  local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  for _, item in ipairs(moneyTypeCountStrList or {}) do
    local splitArray = _SP.SPUtil.split(tostring(item), "=", true) or {}
    local moneyType = tonumber(splitArray[1]) or 0
    local count = tonumber(splitArray[2]) or 0
    if moneyType > 0 and ItemTableReader then
      local moneyItemId = ItemTableReader:GetMoneyItemID(moneyType)
      if moneyItemId > 0 then
        result[#result + 1] = {item_id = moneyItemId, count = count}
      end
    end
  end
  return result
end

function s_CSM_HB_HomesteadButler:_InitConfigData()
  if self.bConfigInited then
    return
  end
  self:_LoadDungeonList()
  self.bConfigInited = true
  local butlerTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseInteriorButlerTable)
  if nil == butlerTable then
    _SP.Logger.LogCfgError("P_HouseInteriorButlerTable", nil, nil, "s_CSM_HB_HomesteadButler:_InitConfigData table not found")
  else
    for _, row in pairs(butlerTable) do
      local butlerId = tonumber(row.ID) or 0
      local houseId = tonumber(row.HouseID) or 0
      if butlerId <= 0 or houseId <= 0 then
        _SP.Logger.LogCfgError("P_HouseInteriorButlerTable", row.ID, nil, "s_CSM_HB_HomesteadButler:_InitConfigData invalid ButlerID/HouseID")
      else
        local groupIdList = row.SkillGroupIDList
        local levelCapList = row.SkillGroupLevelCapList
        local config = {
          ButlerId = butlerId,
          HouseId = houseId,
          SkillGroupIDList = groupIdList,
          SkillGroupLevelCapList = levelCapList,
          SkillGroupLevelCapByGroup = {}
        }
        for index, skillGroup in ipairs(groupIdList) do
          local levelCap = tonumber(levelCapList[index]) or 0
          config.SkillGroupLevelCapByGroup[skillGroup] = levelCap
        end
        if #groupIdList ~= #levelCapList then
          _SP.Logger.LogCfgError("P_HouseInteriorButlerTable", butlerId, "SkillGroupLevelCapList", "s_CSM_HB_HomesteadButler:_InitConfigData skill group/cap count mismatch")
        end
        self.ButlerConfigByButlerId[butlerId] = config
        if nil ~= self.ButlerConfigByHouseId[houseId] then
          _SP.Logger.LogCfgError("P_HouseInteriorButlerTable", butlerId, "HouseID", "s_CSM_HB_HomesteadButler:_InitConfigData duplicate HouseID: %d", houseId)
        else
          self.ButlerConfigByHouseId[houseId] = config
        end
      end
    end
  end
  local skillTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseInteriorButlerSkillTable)
  if nil == skillTable then
    _SP.Logger.LogCfgError("P_HouseInteriorButlerSkillTable", nil, nil, "s_CSM_HB_HomesteadButler:_InitConfigData table not found")
    return
  end
  for _, row in pairs(skillTable) do
    local skillId = tonumber(row.ID) or 0
    local skillGroup = tonumber(row.SkillGroup) or 0
    local skillLevel = tonumber(row.SkillLevel) or 0
    if skillId <= 0 or skillGroup <= 0 or skillLevel <= 0 then
      _SP.Logger.LogCfgError("P_HouseInteriorButlerSkillTable", row.ID, nil, "s_CSM_HB_HomesteadButler:_InitConfigData invalid skill ID/group/level")
    else
      local skillConfig = {
        SkillId = skillId,
        SkillGroup = skillGroup,
        SkillLevel = skillLevel,
        bDefaultUnlock = row.DefaultUnlock,
        Cost = self:_ParseItemCountList(row.Cost, row.CostMoney),
        SubType = row.SubType,
        NeedCount = row.NeedCount or 0,
        Args = row.Args,
        SkillEffectType = row.SkillEffectType,
        SkillEffectParam = row.SkillEffectParam,
        SkillEffectDesParam = row.SkillEffectDesParam,
        SkillEffectDes = row.SkillEffectDes,
        SkillEffectCompareValue = row.SkillEffectCompareValue
      }
      self.SkillConfigById[skillId] = skillConfig
      local groupList = self.SkillConfigListByGroup[skillGroup]
      if nil == groupList then
        groupList = {}
        self.SkillConfigListByGroup[skillGroup] = groupList
      end
      groupList[#groupList + 1] = skillConfig
      local levelMap = self.SkillConfigByGroupLevel[skillGroup]
      if nil == levelMap then
        levelMap = {}
        self.SkillConfigByGroupLevel[skillGroup] = levelMap
      end
      if nil ~= levelMap[skillLevel] then
        _SP.Logger.LogCfgError("P_HouseInteriorButlerSkillTable", skillId, "SkillLevel", "s_CSM_HB_HomesteadButler:_InitConfigData duplicate SkillGroup/SkillLevel: %d/%d", skillGroup, skillLevel)
      else
        levelMap[skillLevel] = skillConfig
      end
    end
  end
  for _, groupList in pairs(self.SkillConfigListByGroup) do
    table.sort(groupList, s_CSM_HB_HomesteadButler._SortSkillConfig)
  end
  local SkillRewardShowTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ButlerSkillRewardShow)
  if nil == SkillRewardShowTable then
    _SP.Logger.LogCfgError("C_ButlerSkillRewardShow", nil, nil, "s_CSM_HB_HomesteadButler:_InitConfigData table not found")
    return
  end
  for _, row in pairs(SkillRewardShowTable) do
    local ItemID = row.ItemID
    local SkillEffectType = row.SkillEffectType
    if ItemID and SkillEffectType then
      self.SkillEffectTypeToShowItemId[SkillEffectType] = ItemID
    else
      _SP.Logger.LogWarn("s_CSM_HB_HomesteadButler:_InitConfigData C_ButlerSkillRewardShow ItemID is nil, SkillEffectType: %d", SkillEffectType)
    end
  end
end

function s_CSM_HB_HomesteadButler:_LoadDungeonList()
  local TabTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsTabTable)
  local DungeonTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable)
  local ClientTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsClientTable)
  if not (TabTable and DungeonTable) or not ClientTable then
    _SP.Logger.LogCfgError("P_RepeatableDungeonsTable", nil, nil, "s_CSM_HB_HomesteadButler:_LoadDungeonList - TabTable or DungeonTable or ClientTable not found")
    return
  end
  local DungeonGroupIDToDungeonTypeInstID = {}
  for _, Config in pairs(TabTable) do
    if self._HouseInteriorButlerWeeklyDungeonTypeInstToDungeonID[Config.DungeonTypeInst] then
      for _, GroupID in ipairs(Config.ListID) do
        DungeonGroupIDToDungeonTypeInstID[GroupID] = Config.DungeonTypeInst
      end
    end
  end
  if not next(DungeonGroupIDToDungeonTypeInstID) then
    _SP.Logger.LogWarn("s_CSM_HB_HomesteadButler:_LoadDungeonList - _HouseInteriorButlerWeeklyDungeonTypeInst config not found")
    return
  end
  for DungeonID, DungeonData in pairs(DungeonTable) do
    if DungeonGroupIDToDungeonTypeInstID[DungeonData.DungeonGroupID] then
      local DungeonTypeInstID = DungeonGroupIDToDungeonTypeInstID[DungeonData.DungeonGroupID]
      if ClientTable[DungeonID] then
        self._HouseInteriorButlerWeeklyDungeonTypeInstToDungeonID[DungeonTypeInstID] = DungeonID
      else
        _SP.Logger.LogFormat("s_CSM_HB_HomesteadButler:_LoadDungeonList - skip hidden DungeonID=%s because C_RepeatableDungeonsClientTable row is missing", tostring(DungeonID))
      end
    end
  end
end

function s_CSM_HB_HomesteadButler._SortSkillConfig(left, right)
  return left.SkillLevel < right.SkillLevel
end

function s_CSM_HB_HomesteadButler:_GetSkillGroupLevelCap(houseId, skillGroup)
  local groupList = self.SkillConfigListByGroup[skillGroup] or {}
  local configCap = 0
  local butlerConfig = self.ButlerConfigByHouseId[houseId]
  if nil ~= butlerConfig then
    configCap = tonumber(butlerConfig.SkillGroupLevelCapByGroup[skillGroup]) or 0
  end
  if configCap <= 0 then
    return #groupList
  end
  return math.min(configCap, #groupList)
end

function s_CSM_HB_HomesteadButler:InitCurrentHouseHomeDecorationResident()
  if self.CurrentHouseId <= 0 then
    return
  end
  for CharUID, _ in pairs(self.HouseResidenCharacterUIDMap[self.CurrentHouseId] or {}) do
    if CharUID ~= self.HouseIDToButlerCharacterUID[self.CurrentHouseId] then
      self.ParentSubModule:UpdateNonButlerResidentByCharacterUID(self.CurrentHouseId, CharUID, false)
    end
  end
end

function s_CSM_HB_HomesteadButler:_CheckTeleportToHouseSkillUnlockState(SkillData)
  if nil == SkillData or nil == SkillData.CurrentSkillConfig then
    return
  end
  if SkillData.CurrentSkillConfig.SkillEffectType == _SP.DataManager.DataEnumTypeConfig.HouseButlerSkillEffectType.TeleportToHouse then
    self.bTeleportToHouseSkillUnlocked = SkillData.Level > 0
  end
end

function s_CSM_HB_HomesteadButler:_BuildSkillData(skillMsg)
  if type(skillMsg) ~= "table" then
    return nil
  end
  self:_InitConfigData()
  local skillGroup = tonumber(skillMsg.skill_group) or 0
  if skillGroup <= 0 then
    return nil
  end
  local level = tonumber(skillMsg.level) or 0
  local skillConfigList = self.SkillConfigListByGroup[skillGroup] or {}
  local skillConfigCount = #skillConfigList
  local levelCap = tonumber(skillMsg.level_cap)
  if nil == levelCap then
    levelCap = skillConfigCount
  elseif levelCap > 0 and skillConfigCount > 0 then
    levelCap = math.min(levelCap, skillConfigCount)
  elseif levelCap < 0 then
    levelCap = 0
  end
  local levelMap = self.SkillConfigByGroupLevel[skillGroup] or {}
  local CurrentSkillConfig = level > 0 and levelMap[level] or nil
  if CurrentSkillConfig then
    if CurrentSkillConfig.SkillEffectType == _SP.DataManager.DataEnumTypeConfig.HouseButlerSkillEffectType.WeeklyDungeon then
      if skillMsg.weekly_dungeon then
        self.ButlerWeeklyDungeonLeftCount = skillMsg.weekly_dungeon.remain_count or 0
        self.ButlerWeeklyDungeonTotalCount = skillMsg.weekly_dungeon.total_count or 0
      end
    elseif CurrentSkillConfig.SkillEffectType == _SP.DataManager.DataEnumTypeConfig.HouseButlerSkillEffectType.DungeonSweep and skillMsg.dungeon_sweep then
      self.ButlerDungeonSweepLeftCount = skillMsg.dungeon_sweep.remain_count or 0
      self.ButlerDungeonSweepTotalCount = skillMsg.dungeon_sweep.total_count or 0
    end
  end
  return {
    SkillGroup = skillGroup,
    Level = level,
    LevelCap = levelCap,
    ConditionProgress = tonumber(skillMsg.condition_progress) or 0,
    CurrentSkillConfig = CurrentSkillConfig,
    NextSkillConfig = levelMap[level + 1] or nil
  }
end

function s_CSM_HB_HomesteadButler:_MergeSkillDataList(skillList)
  local changedSkillGroups = {}
  local skillListArray = skillList
  local maxCount = ProtoCommMacroEnum.MAX_HOUSE_BUTLER_SKILL_GROUP_NUM or 0
  if maxCount > 0 and maxCount < #skillListArray then
    _SP.Logger.LogWarn("s_CSM_HB_HomesteadButler:_MergeSkillDataList skill_list overflow. count: %d", #skillListArray)
  end
  for _, skillMsg in ipairs(skillListArray) do
    local skillData = self:_BuildSkillData(skillMsg)
    if nil ~= skillData then
      self:_CheckTeleportToHouseSkillUnlockState(skillData)
      self.SkillDataBySkillGroup[skillData.SkillGroup] = skillData
      changedSkillGroups[#changedSkillGroups + 1] = skillData.SkillGroup
    end
  end
  return changedSkillGroups
end

function s_CSM_HB_HomesteadButler:_ReplaceSkillDataList(skillList)
  self.SkillDataBySkillGroup = {}
  local changedSkillGroups = self:_MergeSkillDataList(skillList or {})
  for houseId in pairs(self.SkillDataByHouseId) do
    self:_RefreshHouseSkillData(houseId)
  end
  return changedSkillGroups
end

function s_CSM_HB_HomesteadButler:_RefreshHouseSkillData(houseId)
  self:_InitConfigData()
  local config = self.ButlerConfigByHouseId[houseId]
  if nil == config then
    return
  end
  local skillMap = {}
  local skillList = {}
  local HouseHasSkillCanUpgrade = false
  for _, skillGroup in ipairs(config.SkillGroupIDList) do
    local globalData = self.SkillDataBySkillGroup[skillGroup]
    local view = {
      HouseId = houseId,
      SkillGroup = skillGroup,
      bNetDataReady = nil ~= globalData,
      Level = 0,
      LevelCap = self:_GetSkillGroupLevelCap(houseId, skillGroup)
    }
    if nil ~= globalData then
      view.Level = globalData.Level
      view.LevelCap = math.max(view.LevelCap, globalData.LevelCap)
      view.ConditionProgress = globalData.ConditionProgress
      view.CurrentSkillConfig = globalData.CurrentSkillConfig
      local levelMap = self.SkillConfigByGroupLevel[skillGroup] or {}
      view.NextSkillConfig = levelMap[view.Level + 1] or nil
      local bSkillRedDotActive = self:CheckSkillGroupUnlockOrUpdateRedDot(globalData) or false
      HouseHasSkillCanUpgrade = HouseHasSkillCanUpgrade or bSkillRedDotActive
    end
    skillMap[skillGroup] = view
    skillList[#skillList + 1] = view
  end
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if RedDotUIModule then
    RedDotUIModule:SetRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.HomesteadButler_SkillUnlockUpdateHouseEntry, houseId, HouseHasSkillCanUpgrade)
  end
  self.SkillDataByHouseId[houseId] = skillMap
  self.SkillDataListByHouseId[houseId] = skillList
end

function s_CSM_HB_HomesteadButler:_BroadcastHouseSkillDataChanged(skillGroup)
  local houseIdList = {}
  for houseId, config in pairs(self.ButlerConfigByHouseId) do
    if nil == skillGroup or nil ~= config.SkillGroupLevelCapByGroup[skillGroup] then
      houseIdList[#houseIdList + 1] = houseId
    end
  end
  table.sort(houseIdList)
  for _, houseId in ipairs(houseIdList) do
    if nil == self.SkillDataByHouseId[houseId] then
      self:_RefreshHouseSkillData(houseId)
    end
    if nil ~= skillGroup then
      self.OnHouseButlerUpdateDelegate:Broadcast({skillGroup}, houseId)
    end
    self.OnHouseButlerDataChangedDelegate:Broadcast(houseId)
  end
end

function s_CSM_HB_HomesteadButler:_BuildPendingData(pendingMsg)
  if type(pendingMsg) ~= "table" then
    return nil
  end
  local skillGroup = tonumber(pendingMsg.skill_group) or 0
  if skillGroup <= 0 then
    return nil
  end
  local result = {
    SkillGroup = skillGroup,
    Level = tonumber(pendingMsg.level) or 0,
    RewardType = "None",
    GainItems = {},
    AffinityExp = 0,
    CharExp = 0,
    StoreEndTime = 0,
    NextGainTime = 0
  }
  local rewardField = pendingMsg.reward
  if "gain_items" == rewardField or nil == rewardField and pendingMsg.gain_items ~= nil then
    local gainItems = pendingMsg.gain_items
    result.RewardType = "GainItem"
    if gainItems.items then
      result.GainItems = self:_CopyItemList(gainItems.items)
    end
    result.StoreEndTime = tonumber(gainItems.store_end_time) or 0
    result.NextGainTime = tonumber(gainItems.next_gain_time) or 0
  elseif "affinity_exp" == rewardField or nil == rewardField and nil ~= pendingMsg.affinity_exp then
    result.RewardType = "ButlerAffinity"
    result.AffinityExp = tonumber(pendingMsg.affinity_exp.exp) or 0
    result.StoreEndTime = tonumber(pendingMsg.affinity_exp.store_end_time) or 0
    result.NextGainTime = tonumber(pendingMsg.affinity_exp.next_gain_time) or 0
  elseif "char_exp" == rewardField or nil == rewardField and nil ~= pendingMsg.char_exp then
    result.RewardType = "ButlerExp"
    result.CharExp = tonumber(pendingMsg.char_exp.exp) or 0
    result.StoreEndTime = tonumber(pendingMsg.char_exp.store_end_time) or 0
    result.NextGainTime = tonumber(pendingMsg.char_exp.next_gain_time) or 0
  end
  return result
end

function s_CSM_HB_HomesteadButler:_CopyPendingDataList(pendingList)
  local result = {}
  local pendingListArray = pendingList
  local maxCount = ProtoCommMacroEnum.MAX_HOUSE_BUTLER_TIMER_NUM or 0
  if maxCount > 0 and maxCount < #pendingListArray then
    _SP.Logger.LogWarn("s_CSM_HB_HomesteadButler:_CopyPendingDataList pending_list overflow. count: %d", #pendingListArray)
  end
  for _, pendingMsg in ipairs(pendingListArray) do
    local pendingData = self:_BuildPendingData(pendingMsg)
    if nil ~= pendingData then
      result[#result + 1] = pendingData
    end
  end
  return result
end

function s_CSM_HB_HomesteadButler:_ReplacePendingData(houseId, pendingList)
  houseId = tonumber(houseId) or 0
  if houseId <= 0 then
    return {}
  end
  local pendingDataList = self:_CopyPendingDataList(pendingList or {})
  local pendingDataMap = {}
  for _, pendingData in ipairs(pendingDataList) do
    pendingDataMap[pendingData.SkillGroup] = pendingData
  end
  self.PendingDataListByHouseId[houseId] = pendingDataList
  self.PendingDataByHouseId[houseId] = pendingDataMap
  return pendingDataList
end

function s_CSM_HB_HomesteadButler:_ClearPendingData(houseId)
  houseId = tonumber(houseId) or 0
  if houseId > 0 then
    self.PendingDataListByHouseId[houseId] = {}
    self.PendingDataByHouseId[houseId] = {}
  end
end

function s_CSM_HB_HomesteadButler:IsNetDataReady()
  return self.bNetDataReady == true
end

function s_CSM_HB_HomesteadButler:GetCurrentHouseId()
  return self.CurrentHouseId
end

function s_CSM_HB_HomesteadButler:GetButlerConfigByHouseId(houseId)
  self:_InitConfigData()
  return self.ButlerConfigByHouseId[tonumber(houseId) or 0]
end

function s_CSM_HB_HomesteadButler:GetButlerConfigMap()
  self:_InitConfigData()
  return self.ButlerConfigByHouseId
end

function s_CSM_HB_HomesteadButler:GetSkillDataBySkillGroup(skillGroup)
  return self.SkillDataBySkillGroup[tonumber(skillGroup) or 0]
end

function s_CSM_HB_HomesteadButler:GetSkillDataMap()
  return self.SkillDataBySkillGroup
end

function s_CSM_HB_HomesteadButler:GetHouseSkillDataBySkillGroup(houseId, skillGroup)
  houseId = tonumber(houseId) or 0
  skillGroup = tonumber(skillGroup) or 0
  if houseId <= 0 or skillGroup <= 0 then
    return nil
  end
  if self.SkillDataByHouseId[houseId] == nil then
    self:_RefreshHouseSkillData(houseId)
  end
  local skillMap = self.SkillDataByHouseId[houseId]
  local view = skillMap and skillMap[skillGroup]
  return view and _SP.SPUtil.MakeDeepConst(view) or nil
end

function s_CSM_HB_HomesteadButler:GetHouseSkillDataMap(houseId)
  houseId = tonumber(houseId) or 0
  if houseId > 0 and self.SkillDataByHouseId[houseId] == nil then
    self:_RefreshHouseSkillData(houseId)
  end
  return _SP.SPUtil.MakeDeepConst(self.SkillDataByHouseId[houseId] or {})
end

function s_CSM_HB_HomesteadButler:GetHouseSkillDataList(houseId)
  houseId = tonumber(houseId) or 0
  if houseId > 0 and self.SkillDataByHouseId[houseId] == nil then
    self:_RefreshHouseSkillData(houseId)
  end
  return _SP.SPUtil.MakeDeepConst(self.SkillDataListByHouseId[houseId] or {})
end

function s_CSM_HB_HomesteadButler:GetHouseActivatedSkillCount(houseId)
  houseId = tonumber(houseId) or 0
  local config = self:GetButlerConfigByHouseId(houseId)
  local skillGroupIDList = config and config.SkillGroupIDList or {}
  local activatedCount = 0
  for _, skillGroup in ipairs(skillGroupIDList) do
    if self:IsHouseSkillGroupUnlocked(houseId, skillGroup) then
      activatedCount = activatedCount + 1
    end
  end
  return activatedCount, _SP.SPUtil.CountTableNum(skillGroupIDList)
end

function s_CSM_HB_HomesteadButler:IsHouseSkillGroupUnlocked(houseId, skillGroup)
  local skillData = self:GetHouseSkillDataBySkillGroup(houseId, skillGroup)
  return nil ~= skillData and skillData.bNetDataReady and skillData.Level > 0
end

function s_CSM_HB_HomesteadButler:GetSkillConfigListBySkillGroup(skillGroup)
  self:_InitConfigData()
  return self.SkillConfigListByGroup[tonumber(skillGroup) or 0]
end

function s_CSM_HB_HomesteadButler:GetSkillConfigBySkillGroupAndLevel(skillGroup, skillLevel)
  self:_InitConfigData()
  local levelMap = self.SkillConfigByGroupLevel[tonumber(skillGroup) or 0]
  return nil ~= levelMap and levelMap[tonumber(skillLevel) or 0] or nil
end

function s_CSM_HB_HomesteadButler:GetSkillGroupLevelCap(houseId, skillGroup)
  local SkillData = self:GetSkillDataBySkillGroup(skillGroup)
  if SkillData then
    return SkillData.LevelCap
  end
  return 0
end

function s_CSM_HB_HomesteadButler:IsSkillGroupUnlocked(skillGroup)
  local skillData = self:GetSkillDataBySkillGroup(skillGroup)
  return nil ~= skillData and skillData.Level > 0
end

function s_CSM_HB_HomesteadButler:GetAllHouseIdPendingDataList()
  return self.PendingDataListByHouseId
end

function s_CSM_HB_HomesteadButler:GetPendingDataListByHouseId(houseId)
  return self.PendingDataListByHouseId[tonumber(houseId) or 0]
end

function s_CSM_HB_HomesteadButler:GetPendingDataByHouseId(houseId)
  return self.PendingDataByHouseId[tonumber(houseId) or 0]
end

function s_CSM_HB_HomesteadButler:GetPendingDataBySkillGroup(houseId, skillGroup)
  local pendingMap = self.PendingDataByHouseId[tonumber(houseId) or 0]
  return nil ~= pendingMap and pendingMap[tonumber(skillGroup) or 0] or nil
end

function s_CSM_HB_HomesteadButler:HasPendingData(houseId)
  local pendingList = self.PendingDataListByHouseId[tonumber(houseId) or 0]
  return nil ~= pendingList and #pendingList > 0
end

function s_CSM_HB_HomesteadButler:IsClaimPeriodicPending(houseId)
  return self.PendingClaimHouseId == tonumber(houseId)
end

function s_CSM_HB_HomesteadButler:IsUpgradeSkillPending()
  return self.PendingUpgradeSkillGroup > 0
end

function s_CSM_HB_HomesteadButler:GetCurrentHouseButlerCharacterUID(houseId)
  houseId = tonumber(houseId) or 0
  local butlerId = self.HouseIDToButlerCharacterUID[houseId]
  if nil ~= butlerId and self.ButlerCharacterUIDToHouseID[butlerId] == houseId then
    return butlerId
  end
end

function s_CSM_HB_HomesteadButler:GetHouseResidentCharacterUIDListByHouseID(houseId)
  houseId = tonumber(houseId) or 0
  local residentList = {}
  for residentId in pairs(self.HouseResidenCharacterUIDMap[houseId] or {}) do
    residentList[#residentList + 1] = residentId
  end
  table.sort(residentList)
  return residentList
end

function s_CSM_HB_HomesteadButler:IsCharacterButler(characterID)
  if not characterID or characterID <= 0 then
    return false
  end
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    return false
  end
  local CharacterUID = PlayerDetailDataModule:GetInstIDByCharacterID(characterID, nil, true)
  if not CharacterUID or CharacterUID <= 0 then
    return false
  end
  local HouseID = self.ButlerCharacterUIDToHouseID[CharacterUID]
  return nil ~= HouseID and self:GetCurrentHouseButlerCharacterUID(HouseID) == CharacterUID
end

function s_CSM_HB_HomesteadButler:IsHouseResidentAlreadyFull(houseID)
  local HouseResidentCount = 0
  for _, _ in pairs(self.HouseResidenCharacterUIDMap[houseID] or {}) do
    HouseResidentCount = HouseResidentCount + 1
  end
  local MaxHouseResidentCount = self.ParentSubModule:GetHouseResidentMaxCountByHouseID(houseID)
  if HouseResidentCount >= MaxHouseResidentCount then
    return true
  end
  return false
end

function s_CSM_HB_HomesteadButler:GetCharacterResidentHouseID(characterID)
  if not characterID then
    return nil
  end
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    return nil
  end
  local CharacterUID = PlayerDetailDataModule:GetInstIDByCharacterID(characterID, nil, true)
  if not CharacterUID or CharacterUID <= 0 then
    return nil
  end
  return self.ResidentCharacterUIDToHouseID[CharacterUID]
end

function s_CSM_HB_HomesteadButler:CanCharacterResidentInHouse(houseID, characterID)
  if not houseID or not characterID then
    return false
  end
  if self:IsHouseResidentAlreadyFull(houseID) then
    return false
  end
  if not self.ParentSubModule:IsHouseResidentAffinityLevelReachedByHouseID(houseID, characterID) then
    return false
  end
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    return false
  end
  local CharacterUID = PlayerDetailDataModule:GetInstIDByCharacterID(characterID, nil, true)
  if not CharacterUID or CharacterUID <= 0 then
    return false
  end
  return true
end

function s_CSM_HB_HomesteadButler:GetSkillGroupLevel(houseID, skillGroupID)
  if not houseID or not skillGroupID then
    return 0
  end
  local SkillData = self:GetHouseSkillDataBySkillGroup(houseID, skillGroupID)
  if not SkillData or not SkillData.bNetDataReady then
    return 0
  end
  return SkillData.Level
end

function s_CSM_HB_HomesteadButler:CanSkillGroupUpgrade(houseID, skillGroupID)
  if not houseID or not skillGroupID then
    return false
  end
  local HouseModule = self:GetOtherSubModule("House")
  if HouseModule and not HouseModule:IsOwnedHouse(houseID) then
    return false
  end
  local SkillData = self:GetHouseSkillDataBySkillGroup(houseID, skillGroupID)
  if not SkillData or not SkillData.bNetDataReady then
    return false
  end
  if SkillData.Level > 0 and SkillData.Level >= SkillData.LevelCap then
    return false
  end
  if not SkillData.NextSkillConfig then
    return false
  end
  if SkillData.NextSkillConfig.bDefaultUnlock then
    return false
  end
  if SkillData.ConditionProgress < SkillData.NextSkillConfig.NeedCount then
    return false
  end
  return self:CheckSkillGroupUngradeCostEnough(skillGroupID)
end

function s_CSM_HB_HomesteadButler:CanSkillGroupUnlock(houseID, skillGroupID)
  if not houseID or not skillGroupID then
    return false
  end
  local SkillData = self:GetHouseSkillDataBySkillGroup(houseID, skillGroupID)
  if not SkillData or not SkillData.bNetDataReady then
    return false
  end
  if SkillData.Level > 0 then
    return false
  end
  return self:CanSkillGroupUpgrade(houseID, skillGroupID)
end

function s_CSM_HB_HomesteadButler:CheckSkillGroupUngradeCostEnough(SkillGroupID)
  local UpgradeCost = self:GetSkillNextLevelUpdateCost(SkillGroupID)
  if not UpgradeCost or 0 == #UpgradeCost then
    return true
  end
  local SMPlayerData = self:GetOtherSubModule("PlayerDetailDataModule")
  if not SMPlayerData then
    return false
  end
  for _, CostInfo in pairs(UpgradeCost) do
    local ItemId, NeedCount = CostInfo.item_id, CostInfo.count
    local OwnCount = SMPlayerData:GetItemCount(ItemId)
    if NeedCount > OwnCount then
      return false
    end
  end
  return true
end

function s_CSM_HB_HomesteadButler:IsSkillGroupDefaultUnlocked(skillGroupID)
  local skillData = self:GetSkillDataBySkillGroup(skillGroupID)
  return nil ~= skillData and skillData.Level > 0
end

function s_CSM_HB_HomesteadButler:GetSkillNextLevelUpdateCost(skillGroupID)
  local skillData = self:GetSkillDataBySkillGroup(skillGroupID)
  if not skillData or not skillData.NextSkillConfig then
    return {}
  end
  return skillData.NextSkillConfig.Cost
end

function s_CSM_HB_HomesteadButler:IsTeleportToHouseButlerSkillUnlocked(houseID)
  return true
end

function s_CSM_HB_HomesteadButler:IsButlerWeeklyDungeonSkillUnlocked()
  self.bButlerWeeklyDungeonSkillUnlocked = false
  for _, SkillData in pairs(self.SkillDataListByHouseId[self.CurrentHouseId] or {}) do
    local SkillConfig = SkillData.CurrentSkillConfig or SkillData.NextSkillConfig
    if SkillConfig and SkillConfig.SkillEffectType == _SP.DataManager.DataEnumTypeConfig.HouseButlerSkillEffectType.WeeklyDungeon then
      self.bButlerWeeklyDungeonSkillUnlocked = SkillData.Level > 0
    end
  end
  return self.bButlerWeeklyDungeonSkillUnlocked
end

function s_CSM_HB_HomesteadButler:IsButlerDungeonSweepSkillUnlocked()
  self.bButlerDungeonSweepSkillUnlocked = false
  for _, SkillData in pairs(self.SkillDataListByHouseId[self.CurrentHouseId] or {}) do
    local SkillConfig = SkillData.CurrentSkillConfig or SkillData.NextSkillConfig
    if SkillConfig and SkillConfig.SkillEffectType == _SP.DataManager.DataEnumTypeConfig.HouseButlerSkillEffectType.DungeonSweep then
      self.bButlerDungeonSweepSkillUnlocked = SkillData.Level > 0
    end
  end
  return self.bButlerDungeonSweepSkillUnlocked
end

function s_CSM_HB_HomesteadButler:GetButlerWeeklyDungeonID()
  for _, SkillData in pairs(self.SkillDataListByHouseId[self.CurrentHouseId] or {}) do
    local SkillConfig = SkillData.CurrentSkillConfig or SkillData.NextSkillConfig
    if SkillConfig and SkillConfig.SkillEffectType == _SP.DataManager.DataEnumTypeConfig.HouseButlerSkillEffectType.WeeklyDungeon then
      local DungeonTypeInst = SkillConfig.SkillEffectParam and tonumber(SkillConfig.SkillEffectParam[1]) or 0
      self.ButlerWeeklyDungeonID = self._HouseInteriorButlerWeeklyDungeonTypeInstToDungeonID[DungeonTypeInst] or 0
    end
  end
  return self.ButlerWeeklyDungeonID
end

function s_CSM_HB_HomesteadButler:GetButlerWeeklyDungeonLeftCount()
  return self.ButlerWeeklyDungeonLeftCount or 0
end

function s_CSM_HB_HomesteadButler:GetButlerDungeonSweepLeftCount()
  return self.ButlerDungeonSweepLeftCount or 0
end

function s_CSM_HB_HomesteadButler:GetButlerSkillAllReward()
  local AllRewardShowData = {}
  local SkillGroupIDToPendingData = {}
  for _, PendingData in pairs(self.PendingDataListByHouseId[self.CurrentHouseId] or {}) do
    local SkillGroup = PendingData.SkillGroup
    SkillGroupIDToPendingData[SkillGroup] = PendingData
  end
  for _, SkillData in pairs(self.SkillDataListByHouseId[self.CurrentHouseId] or {}) do
    local SkillGroup = SkillData.SkillGroup
    local RewardValidType
    local GainItems = {}
    local RewardShowItemID
    local RewardShowItemCount = 0
    local NextGainTime = 0
    local bSkillLocked = 0 == SkillData.Level or SkillData.CurrentSkillConfig == nil
    local SkillConfig = SkillData.CurrentSkillConfig or SkillData.NextSkillConfig
    if SkillConfig then
      if SkillConfig.SkillEffectType == _SP.DataManager.DataEnumTypeConfig.HouseButlerSkillEffectType.ButlerAffinity then
        RewardValidType = SkillConfig.SkillEffectType
        if self.SkillEffectTypeToShowItemId[RewardValidType] then
          RewardShowItemID = self.SkillEffectTypeToShowItemId[RewardValidType]
        end
        local PendingData = SkillGroupIDToPendingData[SkillGroup]
        if PendingData then
          RewardShowItemCount = PendingData.AffinityExp or 0
          NextGainTime = PendingData.NextGainTime or 0
        end
      elseif SkillConfig.SkillEffectType == _SP.DataManager.DataEnumTypeConfig.HouseButlerSkillEffectType.ButlerExp then
        RewardValidType = SkillConfig.SkillEffectType
        if self.SkillEffectTypeToShowItemId[RewardValidType] then
          RewardShowItemID = self.SkillEffectTypeToShowItemId[RewardValidType]
        end
        local PendingData = SkillGroupIDToPendingData[SkillGroup]
        if PendingData then
          RewardShowItemCount = PendingData.CharExp or 0
          NextGainTime = PendingData.NextGainTime or 0
        end
      elseif SkillConfig.SkillEffectType == _SP.DataManager.DataEnumTypeConfig.HouseButlerSkillEffectType.GainItem then
        RewardValidType = SkillConfig.SkillEffectType
        if self.SkillEffectTypeToShowItemId[RewardValidType] then
          RewardShowItemID = self.SkillEffectTypeToShowItemId[RewardValidType]
        end
        local bIsMoneyTypeItem = false
        local DropID = tonumber(SkillConfig.SkillEffectParam[3]) or 0
        local ConfigCount = tonumber(SkillConfig.SkillEffectParam[4]) or 0
        local RewardShow = _SP.UIManager.UIFunctionLibrary:GetDropRewardShow(DropID)
        for _, RewardText in ipairs(RewardShow or {}) do
          local RewardParams = _SP.SPUtil.split(RewardText, "=")
          local DropItemID = tonumber(RewardParams[1]) or 0
          if DropItemID <= 0 then
            _SP.Logger.LogCfgError("P_DropTable", DropID, nil, "s_CSM_HB_HomesteadButler:GetButlerSkillAllReward invalid reward:%s, DropID:%d", tostring(RewardText), DropID)
          else
            local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
            if ItemTableReader then
              local MoneyType = ItemTableReader:GetItemMoneyType(DropItemID)
              if MoneyType > 0 then
                RewardShowItemID = DropItemID
                bIsMoneyTypeItem = true
              end
            end
          end
        end
        local PendingData = SkillGroupIDToPendingData[SkillGroup]
        if PendingData then
          NextGainTime = PendingData.NextGainTime or 0
          for _, ItemIdCount in pairs(PendingData.GainItems) do
            local ItemId = ItemIdCount.item_id
            local ItemCount = ItemIdCount.count
            if ItemId == RewardShowItemID then
              RewardShowItemCount = ItemCount
            end
          end
          if 0 == RewardShowItemCount then
            local StoreEndTime = PendingData.StoreEndTime or 0
            local Interval = tonumber(SkillConfig.SkillEffectParam[1]) or 0
            local TimeLimit = tonumber(SkillConfig.SkillEffectParam[2]) or 0
            local LastStartTime = StoreEndTime - TimeLimit
            local CurrentTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
            if not bIsMoneyTypeItem and Interval > 0 then
              if StoreEndTime < CurrentTime then
                RewardShowItemCount = math.floor(TimeLimit * ConfigCount / Interval)
              elseif LastStartTime < CurrentTime then
                RewardShowItemCount = math.floor((CurrentTime - LastStartTime) * ConfigCount / Interval)
              end
            end
          end
        end
      end
    end
    if RewardValidType and RewardShowItemID then
      GainItems[#GainItems + 1] = {item_id = RewardShowItemID, count = RewardShowItemCount}
      local RewardShowData = {
        RewardType = _SP.DataManager.DataEnumTypeConfig.HouseButlerSkillEffectType.GainItem,
        GainItems = GainItems,
        AffinityExp = 0,
        CharExp = 0,
        StoreEndTime = NextGainTime,
        Limit = self:GetButlerSkillGroupRewardLimit(SkillGroup, SkillData.Level),
        bSkillLocked = bSkillLocked
      }
      AllRewardShowData[#AllRewardShowData + 1] = RewardShowData
    end
  end
  return AllRewardShowData
end

function s_CSM_HB_HomesteadButler:GetButlerSkillGroupRewardLimit(SkillGroup, Level)
  local SkillData = self:GetSkillDataBySkillGroup(SkillGroup)
  if SkillData.Level == Level and SkillData.CurrentSkillConfig then
    if SkillData.CurrentSkillConfig.SkillEffectType == _SP.DataManager.DataEnumTypeConfig.HouseButlerSkillEffectType.GainItem then
      local IntervalTime = SkillData.CurrentSkillConfig.SkillEffectParam and SkillData.CurrentSkillConfig.SkillEffectParam[1] or 0
      local LimitTime = SkillData.CurrentSkillConfig.SkillEffectParam and SkillData.CurrentSkillConfig.SkillEffectParam[2] or 0
      local ItemCount = SkillData.CurrentSkillConfig.SkillEffectParam and SkillData.CurrentSkillConfig.SkillEffectParam[#SkillData.CurrentSkillConfig.SkillEffectParam] or 0
      local DropID = tonumber(SkillData.CurrentSkillConfig.SkillEffectParam[3]) or 0
      local RewardShow = _SP.UIManager.UIFunctionLibrary:GetDropRewardShow(DropID)
      local DropItemCount = 0
      for _, RewardText in ipairs(RewardShow or {}) do
        local RewardParams = _SP.SPUtil.split(RewardText, "=")
        local DropItemID = tonumber(RewardParams[1]) or 0
        if DropItemID <= 0 then
          _SP.Logger.LogCfgError("P_DropTable", DropID, nil, "s_CSM_HB_HomesteadButler:GetButlerSkillAllReward invalid reward:%s, DropID:%d", tostring(RewardText), DropID)
        else
          local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
          if ItemTableReader then
            local MoneyType = ItemTableReader:GetItemMoneyType(DropItemID)
            if MoneyType > 0 then
              DropItemCount = tonumber(RewardParams[2]) or 0
            end
          end
        end
      end
      if DropItemCount > 0 then
        ItemCount = ItemCount * DropItemCount
      end
      if tonumber(LimitTime) > 0 and tonumber(IntervalTime) > 0 then
        return math.floor(LimitTime / IntervalTime * ItemCount)
      end
    elseif SkillData.CurrentSkillConfig.SkillEffectType == _SP.DataManager.DataEnumTypeConfig.HouseButlerSkillEffectType.ButlerAffinity or SkillData.CurrentSkillConfig.SkillEffectType == _SP.DataManager.DataEnumTypeConfig.HouseButlerSkillEffectType.ButlerExp then
      local IntervalTime = SkillData.CurrentSkillConfig.SkillEffectParam and SkillData.CurrentSkillConfig.SkillEffectParam[1] or 0
      local LimitTime = SkillData.CurrentSkillConfig.SkillEffectParam and SkillData.CurrentSkillConfig.SkillEffectParam[2] or 0
      local ItemCount = SkillData.CurrentSkillConfig.SkillEffectParam and SkillData.CurrentSkillConfig.SkillEffectParam[#SkillData.CurrentSkillConfig.SkillEffectParam] or 0
      if tonumber(LimitTime) > 0 and tonumber(IntervalTime) > 0 then
        return math.floor(LimitTime / IntervalTime * ItemCount)
      end
    end
  end
  return 0
end

function s_CSM_HB_HomesteadButler:GetButlerDungeonSweepDungeonTypeIDMap()
  local DungeonInstTypeIDMap = {}
  for _, SkillData in pairs(self.SkillDataBySkillGroup) do
    local SkillConfig = SkillData.Level > 0 and SkillData.CurrentSkillConfig or SkillData.NextSkillConfig
    if SkillConfig and SkillConfig.SkillEffectType == _SP.DataManager.DataEnumTypeConfig.HouseButlerSkillEffectType.DungeonSweep then
      local SkillEffectParam = SkillConfig.SkillEffectParam
      for i = 1, #SkillEffectParam do
        if i < #SkillEffectParam then
          local DungeonTypeIDStr = SkillEffectParam[i]
          DungeonInstTypeIDMap[tonumber(DungeonTypeIDStr)] = true
        end
      end
    end
  end
  return DungeonInstTypeIDMap
end

function s_CSM_HB_HomesteadButler:DungeonSweepReq(DungeonID, SweepCount)
  local body = {dungeons_id = DungeonID, count = SweepCount}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_DUNGEONS_SWEEP_REQ, body, false)
end

function s_CSM_HB_HomesteadButler:DungeonSweepRsp(msg)
  _SP.Logger.Log(string.format("s_CSM_HB_HomesteadButler:DungeonSweepRsp"))
  local bSuccess = false
  if 0 == msg.result then
    bSuccess = true
    self.ButlerDungeonSweepLeftCount = msg.remain_count
  else
  end
  self.OnDungeonSweepDelegate:Broadcast(bSuccess, msg.dungons_id, msg.remain_count, msg.reward_list)
end

function s_CSM_HB_HomesteadButler:CheckSkillGroupUnlockOrUpdateRedDot(HouseButlerSkillData)
  if not HouseButlerSkillData then
    return
  end
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if RedDotUIModule and PlayerDetailDataModule then
    local bLevelCondition = false
    local bCostValid = false
    if HouseButlerSkillData.NextSkillConfig and HouseButlerSkillData.ConditionProgress >= HouseButlerSkillData.NextSkillConfig.NeedCount and (HouseButlerSkillData.Level < HouseButlerSkillData.LevelCap or 0 == HouseButlerSkillData.Level) then
      bLevelCondition = true
      for i = 1, #HouseButlerSkillData.NextSkillConfig.Cost do
        local ItemID = HouseButlerSkillData.NextSkillConfig.Cost[i].item_id or 0
        local NeedCount = HouseButlerSkillData.NextSkillConfig.Cost[i].count or 0
        if ItemID > 0 and NeedCount > 0 then
          local ItemCount = PlayerDetailDataModule:GetItemCount(ItemID)
          if NeedCount > ItemCount then
            bCostValid = false
            break
          end
          bCostValid = true
        end
      end
    end
    local bActive = bLevelCondition and bCostValid
    local SkillGroupID = HouseButlerSkillData.SkillGroup
    RedDotUIModule:SetRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.HomesteadButler_SkillUnlockUpdate, SkillGroupID, bActive)
    return bActive
  end
end

return s_CSM_HB_HomesteadButler
