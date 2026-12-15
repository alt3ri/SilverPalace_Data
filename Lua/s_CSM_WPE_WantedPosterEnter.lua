local s_CSM_WPE_WantedPosterEnter = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_WPE_WantedPosterEnter:OnConstruct()
  self.WPEntry = {}
  self.WPDescBriefSwitches = {}
  self.OnSnapShotUpdateDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnFreeStaminaRemainingDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OutsideDataHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_OUTSIDE_DATA.cmd, self, self.OnOutsideDataRsp)
  self.OutsideDataUpdateHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_OUTSIDE_DATA_NTF.cmd, self, self.OnOutsideDataUpdateNtf)
  self.EnterHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_ENTER_WANTED.cmd, self, self.OnRequestEnterWPRsp)
  self.ChooseDropSetHandler = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_CHOOSE_DROP_SET_RSP.cmd, self, self.OnRsp_ChooseDropSet)
  self.QueryChooseDropHandler = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_CHOOSE_DROP_QUERY_RSP.cmd, self, self.OnRsp_QueryChooseDrop)
  self.FreeStaminaRemainingHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_STAMINA_WEEK_FREE_NTF.cmd, self, self.OnFreeStaminaRemainingNtf)
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetDisConnectedEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.OnDisConnected)
  self.bReadyToEnterWP = nil
end

function s_CSM_WPE_WantedPosterEnter:OnDisConnected()
  _SP.Logger.Log("s_CSM_WPE_WantedPosterEnter:OnDisConnected")
  self.bReadyToEnterWP = nil
  if self.WaitOutsideDataHandle then
    self.WaitOutsideDataHandle:OnWaitingOver()
    self.WaitOutsideDataHandle = nil
  end
end

function s_CSM_WPE_WantedPosterEnter:OnInitialize()
end

function s_CSM_WPE_WantedPosterEnter:OnUnInitialize()
  if self.WaitOutsideDataHandle then
    self.WaitOutsideDataHandle:OnWaitingOver()
    self.WaitOutsideDataHandle = nil
  end
  self.DataReady = nil
  self.EnterRequestBody = nil
  self.Snapshot = nil
  self.WPEntry = nil
  if nil ~= self.OutsideDataHandle then
    _SP.NetWork:UnRegisterNetHandler(self.OutsideDataHandle)
    self.OutsideDataHandle = nil
  end
  if nil ~= self.OutsideDataUpdateHandle then
    _SP.NetWork:UnRegisterNetHandler(self.OutsideDataUpdateHandle)
    self.OutsideDataUpdateHandle = nil
  end
  if nil ~= self.EnterHandle then
    _SP.NetWork:UnRegisterNetHandler(self.EnterHandle)
    self.EnterHandle = nil
  end
  if nil ~= self.NetDisConnectedEventID then
    _SP.NetWork:UnRegisterNetHandler(self.NetDisConnectedEventID)
    self.NetDisConnectedEventID = nil
  end
  if nil ~= self.FreeStaminaRemainingHandle then
    _SP.NetWork:UnRegisterNetHandler(self.FreeStaminaRemainingHandle)
    self.FreeStaminaRemainingHandle = nil
  end
  if nil ~= self.ChooseDropSetHandler then
    _SP.NetWork:UnRegisterNetHandler(self.ChooseDropSetHandler)
    self.ChooseDropSetHandler = nil
  end
  if nil ~= self.QueryChooseDropHandler then
    _SP.NetWork:UnRegisterNetHandler(self.QueryChooseDropHandler)
    self.QueryChooseDropHandler = nil
  end
end

function s_CSM_WPE_WantedPosterEnter:OnActive()
  if _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.BigWorld then
    self.EnterEntryParam = _SP.SystemFunctionController:GetSystemParam("WantedPosterAutoOpen_EnterWantedPoster")
    self.ExitEntryID = _SP.SystemFunctionController:GetSystemParam("WantedPosterAutoOpen_ExitWantedPoster")
    self.EnterID = self.EnterEntryParam and self.EnterEntryParam.EntryID
    _SP.Logger.LogFormat("EnterWantedPosterEnterWantedPoster:OnActive self.EnterID = %q, self.ExitEntryID = %q", self.EnterID, self.ExitEntryID)
    if self.EnterEntryParam ~= nil and self.EnterEntryParam.EntryID == self.ExitEntryID then
      _SP.SystemFunctionController:SetSystemParam("WantedPosterAutoOpen_EnterWantedPoster", nil)
      _SP.SystemFunctionController:SetSystemParam("WantedPosterAutoOpen_ExitWantedPoster", nil)
      _SP.SystemFunctionController:SwitchGroupBySystemLogicImmediately("WantedPosterEntranceUI", {
        WantedMode = self.EnterEntryParam.Type,
        WantedGroup = self.EnterEntryParam.Group,
        WantedPosterID = self.EnterEntryParam.WantedPosterID
      }, "RollBack")
      _SP.Logger.LogFormat("s_CSM_WPE_WantedPosterEnter:OnActive open WantedPosterEnterUI by EntryID=%q", self.EnterID)
    end
  end
  if _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.WantedPoster then
    self:InitWPData()
    self:Req_QueryChooseDrop()
  end
end

function s_CSM_WPE_WantedPosterEnter:InitNetworkData(Group, WaitingList)
  if next(self.WPEntry) == nil then
    self:InitWPData()
  end
  if WaitingList then
    self.WaitOutsideDataHandle = WaitingList:RegisterWaitingList("s_CSM_WPE_WantedPosterEnter")
  end
  self.DataReady = nil
  local RequestBody = {group_id = Group}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_OUTSIDE_DATA, RequestBody, false)
  local WPCredit = self:GetOtherSubModule("WantedPosterCredit")
  if nil ~= WPCredit then
    _SP.Logger.Log("s_CSM_WPE_WantedPosterEnter:InitNetworkData Request CreditInfo.")
    WPCredit:RequestWantedCreditInfo(WaitingList)
  end
end

function s_CSM_WPE_WantedPosterEnter:InitWPData()
  local RawWantedPosterEntryTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterEntryTable)
  if not RawWantedPosterEntryTable then
    _SP.Logger.LogCfgError("P_WantedPosterEntryTable", nil, nil, "s_CSM_WPE_WantedPosterEnter:InitWPTypeData: P_WantedPosterEntryTable not found")
    return
  end
  for _, WPEntry in pairs(RawWantedPosterEntryTable) do
    local TempEntry = {
      ID = WPEntry.ID,
      UnlockCondition = WPEntry.UnlockCondition,
      FinishCount = 0,
      WantedPosterID = WPEntry.WantedPosterID,
      ChooseDrop = {}
    }
    self.WPEntry[WPEntry.ID] = TempEntry
  end
end

function s_CSM_WPE_WantedPosterEnter:OnOutsideDataRsp(MsgInfo)
  if self.WaitOutsideDataHandle then
    self.WaitOutsideDataHandle:OnWaitingOver()
    self.WaitOutsideDataHandle = nil
  end
  if 0 == MsgInfo.result then
    self.DataReady = true
    for _, wantedInfo in pairs(MsgInfo.wanted_types or {}) do
      self:UpdateSnapshot(wantedInfo.type_id, wantedInfo.current_id, wantedInfo.current_step)
      self:UpdateWPData(wantedInfo.wanted_list)
    end
    self:UpdateChooseDropData(MsgInfo.choose_drops)
    self.FreeStaminaRemaining = MsgInfo.stamina_week_free_remaining or 0
    self:UpdateSwitchData(MsgInfo.switches)
  else
    _SP.Logger.LogWarn("s_CSM_WPE_WantedPosterEnter:OnOutsideDataRsp, result=%q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    self:ShowErrorCode(MsgInfo.result)
  end
end

function s_CSM_WPE_WantedPosterEnter:OnOutsideDataUpdateNtf(MsgInfo)
  if MsgInfo.data then
    self:UpdateSnapshot(MsgInfo.data.type_id, MsgInfo.data.current_id, MsgInfo.data.current_step)
    self.OnSnapShotUpdateDelegate:Broadcast()
    self:UpdateWPData(MsgInfo.data.wanted_list)
    self:UpdateChooseDropData(MsgInfo.choose_drops)
  end
end

function s_CSM_WPE_WantedPosterEnter:UpdateSnapshot(WantedID, EntryID, EntryStep)
  _SP.Logger.LogFormat("s_CSM_WPE_WantedPosterEnter:UpdateSnapshot Receive Snapshot WantedID:%q, EntryID:%q, EntryStep:%q", WantedID, EntryID, EntryStep)
  if not WantedID or WantedID <= 0 then
    _SP.Logger.LogWarn("s_CSM_WPE_WantedPosterEnter:UpdateSnapshot Invalid Param WantedID:%q", WantedID)
    return
  end
  if EntryID and EntryID > 0 then
    self.Snapshot = self.Snapshot or {}
    self.Snapshot[WantedID] = {
      WantedID = WantedID,
      EntryID = EntryID,
      EntryStep = EntryStep
    }
    _SP.Logger.LogFormat("s_CSM_WPE_WantedPosterEnter:UpdateSnapshot Set WantedID:%q, EntryID:%q, EntryStep:%q", WantedID, EntryID, EntryStep)
  else
    _SP.Logger.Log("s_CSM_WPE_WantedPosterEnter:UpdateSnapshot Clear Snapshot WantedID:%q", WantedID)
    if self.Snapshot then
      self.Snapshot[WantedID] = nil
    end
  end
end

function s_CSM_WPE_WantedPosterEnter:UpdateWPData(WPTypeList)
  if nil == WPTypeList then
    _SP.Logger.LogWarn("s_CSM_WPE_WantedPosterEnter:UpdateWPData WPTypeList is nil")
    return
  end
  for _, WPEntry in pairs(WPTypeList) do
    if self.WPEntry[WPEntry.id] then
      self.WPEntry[WPEntry.id].FinishCount = WPEntry.finish_count
    else
      _SP.Logger.LogWarn("s_CSM_WPE_WantedPosterEnter:UpdateWPData Invalid EntryID:%q", WPEntry.id)
    end
  end
end

function s_CSM_WPE_WantedPosterEnter:UpdateChooseDropData(chooseDrops)
  for _, dropInfo in pairs(chooseDrops or {}) do
    if self.WPEntry[dropInfo.entry_id] then
      local clientIndex = {}
      for k, v in ipairs(dropInfo.indexes) do
        clientIndex[k] = v + 1
      end
      self.WPEntry[dropInfo.entry_id].ChooseDrop = clientIndex
    end
  end
end

function s_CSM_WPE_WantedPosterEnter:UpdateSwitchData(switchData)
  if nil == switchData then
    return
  end
  for _, switchInfo in ipairs(switchData) do
    local switchCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WPSwitch, switchInfo.id)
    if nil ~= switchCfg then
      self.WPDescBriefSwitches[switchCfg.ShopType] = switchInfo.value
    end
  end
end

function s_CSM_WPE_WantedPosterEnter:IsWantedPosterUnlocked(wantedPosterID)
  if nil == wantedPosterID then
    return false
  end
  local WPData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterTable, wantedPosterID)
  if not WPData then
    _SP.Logger.LogCfgError("P_WantedPosterTable", "wantedPosterID", nil, "Not Find.")
    return false
  end
  local GlobalEventModule = self:GetOtherSubModule("GlobalEvent")
  if not GlobalEventModule then
    _SP.Logger.LogWarn("s_CSM_WPE_WantedPosterEnter:IsWantedPosterUnlocked: SubModule GlobalEvent not found")
    return false
  end
  return GlobalEventModule:IsUnlockConditionReached(WPData.UnlockCondition)
end

function s_CSM_WPE_WantedPosterEnter:IsEntryUnlocked(EntryID)
  if self.WPEntry[EntryID] == nil then
    _SP.Logger.LogWarn("s_CSM_WPE_WantedPosterEnter:IsEntryUnlocked Invalid EntryID:%q", EntryID)
    return false
  end
  if not self.WPEntry[EntryID].UnlockCondition then
    return true
  end
  local GlobalEventModule = self:GetOtherSubModule("GlobalEvent")
  if not GlobalEventModule then
    _SP.Logger.LogWarn("s_CSM_WPE_WantedPosterEnter:IsEntryUnlocked: SubModule GlobalEvent not found")
    return false
  end
  return GlobalEventModule:IsUnlockConditionReached(self.WPEntry[EntryID].UnlockCondition)
end

function s_CSM_WPE_WantedPosterEnter:GetEntryFinishCount(EntryID)
  if self.DataReady ~= true then
    _SP.Logger.LogWarn("s_CSM_WPE_WantedPosterEnter:IsEntryUnlocked call before network data initialized")
    return 0
  end
  if not self.WPEntry[EntryID] then
    _SP.Logger.LogWarn("s_CSM_WPE_WantedPosterEnter:IsEntryUnlocked Invalid EntryID:%q", EntryID)
    return 0
  end
  return self.WPEntry[EntryID].FinishCount or 0
end

function s_CSM_WPE_WantedPosterEnter:GetEntryChooseItems(EntryID)
  if not self.WPEntry[EntryID] then
    _SP.Logger.LogWarn("s_CSM_WPE_WantedPosterEnter:IsEntryUnlocked Invalid EntryID:%q", EntryID)
    return {}
  end
  return self.WPEntry[EntryID].ChooseDrop or {}
end

function s_CSM_WPE_WantedPosterEnter:IsWPHasNewSub(WantedPosterID)
  local EnteredWPEntryIDString = _SP.LocalCacheManager:GetLCUserSetting("1", _SP.LocalCacheManager.SystemType.WantedPosterLastEnter, tostring(WantedPosterID))
  local NewWPEntryIDList = {}
  local GlobalEventModule = self:GetOtherSubModule("GlobalEvent")
  if not GlobalEventModule then
    _SP.Logger.LogWarn("s_CSM_WPE_WantedPosterEnter:IsWPEntryHasNewSub: SubModule GlobalEvent not found")
    return false
  end
  for _, Entry in pairs(self.WPEntry) do
    if Entry.WantedPosterID == WantedPosterID then
      local RecordKey = Entry.ID .. "#"
      if not string.find(EnteredWPEntryIDString, RecordKey, 1, true) and (Entry.UnlockCondition == nil or GlobalEventModule:IsUnlockConditionReached(Entry.UnlockCondition)) then
        table.insert(NewWPEntryIDList, RecordKey)
      end
    end
  end
  if nil ~= next(NewWPEntryIDList) then
    _SP.LocalCacheManager:SaveUserSetting("1", _SP.LocalCacheManager.SystemType.WantedPosterLastEnter, tostring(WantedPosterID), EnteredWPEntryIDString .. table.concat(NewWPEntryIDList))
    return true
  end
  return false
end

function s_CSM_WPE_WantedPosterEnter:GetSnapShot(WantedID)
  if self.DataReady ~= true then
    _SP.Logger.LogWarn("s_CSM_WPE_WantedPosterEnter:GetSnapShot call before network data initialized")
    return nil
  end
  if not self.Snapshot then
    return nil
  end
  return self.Snapshot[WantedID]
end

function s_CSM_WPE_WantedPosterEnter:RequestEnterWP(EntryID)
  _SP.Logger.LogFormat("s_CSM_WPE_WantedPosterEnter:RequestEnterWP, ID=%q", EntryID)
  if nil == EntryID then
    _SP.Logger.LogWarn("s_CSM_WPE_WantedPosterEnter:RequestEnterWP Invalid Param")
    return
  end
  if self.bReadyToEnterWP == true then
    _SP.Logger.LogWarn("s_CSM_WPE_WantedPosterEnter:RequestEnterWP Already in entering process")
    return
  end
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_CSM_WPE_WantedPosterEnter:RequestEnterWP PlayerDetailDataModule is nil")
    return
  end
  local TeamDataSystem = PlayerDetailDataModule:GetSubModuleSystem("TeamData")
  if not TeamDataSystem then
    _SP.Logger.LogWarn("s_CSM_WPE_WantedPosterEnter:RequestEnterWP TeamDataSystem is nil")
    return
  end
  local CurrentTeam = TeamDataSystem:GetCurrentTeam()
  if not CurrentTeam then
    _SP.Logger.LogWarn("s_CSM_WPE_WantedPosterEnter:RequestEnterWP CurrentTeam is nil")
    return
  end
  self.EnterRequestBody = {
    id = EntryID,
    character_ids = CurrentTeam.characters
  }
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_ENTER_WANTED, self.EnterRequestBody, false)
end

function s_CSM_WPE_WantedPosterEnter:OnRequestEnterWPRsp(MsgInfo)
  if 0 == MsgInfo.result then
    local EntryData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterEntryTable, self.EnterRequestBody.id)
    if not EntryData then
      _SP.Logger.LogCfgError("P_WantedPosterEntryTable", self.EnterRequestBody.id, nil, "s_CSM_WPE_WantedPosterEnter:OnRequestEnterWPRsp, Invalid EntryID:%q", self.EnterRequestBody.id)
      return
    end
    local WPData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterTable, EntryData.WantedPosterID)
    if not WPData then
      _SP.Logger.LogCfgError("P_WantedPosterTable", EntryData.WantedPosterID, nil, "s_CSM_WPE_WantedPosterEnter:OnRequestEnterWPRsp, Invalid WantedPosterID:%q", EntryData.WantedPosterID)
      return
    end
    local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
    if not WorldRegionModule then
      _SP.Logger.LogWarn("s_CSM_WPE_WantedPosterEnter:OnRequestEnterWPRsp, WorldRegionModule is nil")
      return
    end
    _SP.SystemFunctionController:SetSystemParam("WantedPosterAutoOpen_EnterWantedPoster", {
      Type = WPData.WantedMode,
      Group = WPData.Group,
      EntryID = self.EnterRequestBody.id,
      WantedPosterID = EntryData.WantedPosterID
    })
    _SP.Logger.LogFormat("s_CSM_WPE_WantedPosterEnter:OnRequestEnterWPRsp, SwitchMap to %q", WPData.MapID)
    self.bReadyToEnterWP = true
    WorldRegionModule:TravelToMap(WPData.MapID)
  else
    _SP.Logger.LogWarn("s_CSM_WPE_WantedPosterEnter:OnRequestEnterWPRsp, result=%q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    self:ShowErrorCode(MsgInfo.result)
  end
end

function s_CSM_WPE_WantedPosterEnter:RequestExitWP()
  local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if WorldRegionModule then
    local FinishEnterMapMsg = WorldRegionModule:GetCurrentFinishEnterMapMsg()
    _SP.Logger.LogFormat("s_CSM_WPE_WantedPosterEnter:RequestExitWP, back to mapid=%d", FinishEnterMapMsg.world_map_id)
    local WantedPosterGameplayModule = self:GetOtherSubModule("WantedPosterGameplay")
    if WantedPosterGameplayModule then
      local EntryID = WantedPosterGameplayModule:GetWPEntryID() or 0
      _SP.SystemFunctionController:SetSystemParam("WantedPosterAutoOpen_ExitWantedPoster", EntryID)
    end
    WorldRegionModule:TravelToMap(FinishEnterMapMsg.world_map_id)
  end
end

function s_CSM_WPE_WantedPosterEnter:OnFreeStaminaRemainingNtf(msg)
  if self.FreeStaminaRemaining ~= msg.stamina_week_free_remaining then
    self.FreeStaminaRemaining = msg.stamina_week_free_remaining
    self.OnFreeStaminaRemainingDelegate:Broadcast(self.FreeStaminaRemaining)
  end
end

function s_CSM_WPE_WantedPosterEnter:Req_QueryChooseDrop()
  local wpGamePlay = self:GetOtherSubModule("WantedPosterGameplay")
  if nil == wpGamePlay then
    _SP.Logger.LogWarn("s_CSM_WPE_WantedPosterEnter:Req_QueryChooseDrop WantedPosterGameplay is nil")
    return
  end
  local wpEntryID = wpGamePlay:GetWantedPosterID()
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_CHOOSE_DROP_QUERY_REQ, {entry_id = wpEntryID}, false)
end

function s_CSM_WPE_WantedPosterEnter:OnRsp_QueryChooseDrop(msg)
  if 0 ~= msg.result then
    _SP.Logger.LogWarn("s_CSM_WPE_WantedPosterEnter:OnRsp_QueryChooseDrop, result=%q", _SP.NetWork:GetErrorMessage(msg.result))
    self:ShowErrorCode(msg.result)
    return
  end
  local wpGamePlay = self:GetOtherSubModule("WantedPosterGameplay")
  if nil == wpGamePlay then
    _SP.Logger.LogWarn("s_CSM_WPE_WantedPosterEnter:OnRsp_QueryChooseDrop WantedPosterGameplay is nil")
    return
  end
  local wpEntryID = wpGamePlay:GetWantedPosterID()
  for _, dropInfo in pairs(msg.choose_drops) do
    if nil ~= self.WPEntry[wpEntryID] and dropInfo.entry_id == wpEntryID then
      local clientIndex = {}
      for k, v in ipairs(dropInfo.indexes) do
        clientIndex[k] = v + 1
      end
      self.WPEntry[wpEntryID].ChooseDrop = clientIndex
    end
  end
end

function s_CSM_WPE_WantedPosterEnter:Req_SetChooseDrop(WPEntryID, chooseItemIndexTbl)
  local itemMax, dropItem = self.ParentSubModule:GetChooseDropItemAll(WPEntryID)
  if nil == dropItem then
    return
  end
  local indexes = {}
  for _, itemIdx in pairs(chooseItemIndexTbl) do
    if nil ~= dropItem[itemIdx] then
      indexes[#indexes + 1] = itemIdx - 1
    end
  end
  if #indexes ~= itemMax then
    _SP.Logger.LogError(string.format("s_CSM_WPE_WantedPosterEnter:Req_SetChooseDrop choose count %d not equal %d", #indexes, itemMax))
    return
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_CHOOSE_DROP_SET_REQ, {entry_id = WPEntryID, indexes = indexes}, false)
end

function s_CSM_WPE_WantedPosterEnter:OnRsp_ChooseDropSet(msg)
  if 0 ~= msg.result then
    _SP.Logger.LogWarn("s_CSM_WPE_WantedPosterEnter:OnRsp_ChooseDropSet, result=%q", _SP.NetWork:GetErrorMessage(msg.result))
    self:ShowErrorCode(msg.result)
    return
  end
  local _, rewardShow = self.ParentSubModule:GetChooseDropItem(msg.choose_drop.entry_id, msg.choose_drop.indexes)
  if self.WPEntry[msg.choose_drop.entry_id] then
    local clientIndex = {}
    for k, v in ipairs(msg.choose_drop.indexes) do
      clientIndex[k] = v + 1
    end
    self.WPEntry[msg.choose_drop.entry_id].ChooseDrop = clientIndex
  else
    _SP.Logger.LogError(string.format("s_CSM_WPE_WantedPosterEnter:OnRsp_ChooseDropSet : entry=%d not find", msg.choose_drop.entry_id))
  end
  self.ParentSubModule.OnChooseDropSuccessDelegate:Broadcast(msg.choose_drop.entry_id, rewardShow)
end

function s_CSM_WPE_WantedPosterEnter:ShowErrorCode(errorCode)
  local PopupModule = self:GetOtherSubModule("Popup")
  if nil ~= PopupModule then
    PopupModule:ShowErrorCodeToast(errorCode)
  end
end

function s_CSM_WPE_WantedPosterEnter:DebugPrintWantedPosterSnapshot()
  if self.DataReady ~= true then
    _SP.Logger.Log("s_CSM_WPE_WantedPosterEnter:DebugPrintWantedPosterSnapshot NetWorkData not initialized")
  elseif not self.Snapshot then
    _SP.Logger.Log("s_CSM_WPE_WantedPosterEnter:DebugPrintWantedPosterSnapshot Snapshot not exists")
  else
    for _, v in pairs(self.Snapshot) do
      _SP.Logger.Log("s_CSM_WPE_WantedPosterEnter:DebugPrintWantedPosterSnapshot EntryID:%q Step:%q", v.EntryID, v.EntryStep)
    end
  end
end

return s_CSM_WPE_WantedPosterEnter
