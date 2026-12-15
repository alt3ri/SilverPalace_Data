local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")
local s_BW_H_HouseSystemInfo = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_H_HouseSystemInfo:OnConstruct()
  self.Handle_HouseInfo = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_HOUSE_INFO.cmd, self, self.OnRecv_HouseInfo)
  self.Handle_UnlockHouse = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_UNLOCK_HOUSE_RSP.cmd, self, self.OnRecv_UnlockHouse)
  self.Handle_HouseBuy = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_BUY_HOUSE.cmd, self, self.OnRecv_HouseBuy)
  self.Handle_HouseUpgrade = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_UPGRADE_HOUSE.cmd, self, self.OnRecv_HouseUpgrade)
  self.Handle_Dispatch = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_DISPATCH_CHARACTER_TO_HOUSE_RSP.cmd, self, self.OnRecv_StartDispatch)
  self.Handle_Exit = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_EXIT_CHARACTER_FROM_HOUSE_RSP.cmd, self, self.OnRecv_ExitDispatch)
  self.Handle_Claim = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CLAIM_DISPATCH_REWARD_RSP.cmd, self, self.OnRecv_ClaimDispatchReward)
  self.Handle_SysChange = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_HOUSE_SYS_CHANGE_NTF.cmd, self, self.OnRecv_SysChange)
  self.Handle_BatchDispatch = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BATCH_DISPATCH_CHARACTER_RSP.cmd, self, self.OnRecv_BatchDispatchCharacter)
  self.Handle_BatchClaimReward = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BATCH_CLAIM_DISPATCH_REWARD_RSP.cmd, self, self.OnRecv_BatchClaimDispatchReward)
  self.Handle_UpdateHouseInfo = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_UPDATE_HOUSE_INFO_NTF.cmd, self, self.OnRecv_UpdateHouseInfo)
  self._delegate_claimDispatchReward = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._delegate_batchClaimDispatchReward = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_BW_H_HouseSystemInfo:OnInitialize()
  self._latestServerHouseSysInfo = nil
  self._latestServerHouseInfoMap = {}
end

function s_BW_H_HouseSystemInfo:OnUnInitialize()
  if self.Handle_SysChange then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_SysChange)
    self.Handle_SysChange = nil
  end
  if self.Handle_HouseInfo then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_HouseInfo)
    self.Handle_HouseInfo = nil
  end
  if self.Handle_UnlockHouse then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_UnlockHouse)
    self.Handle_UnlockHouse = nil
  end
  if self.Handle_HouseBuy then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_HouseBuy)
    self.Handle_HouseBuy = nil
  end
  if self.Handle_HouseUpgrade then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_HouseUpgrade)
    self.Handle_HouseUpgrade = nil
  end
  if self.Handle_Dispatch then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_Dispatch)
    self.Handle_Dispatch = nil
  end
  if self.Handle_Exit then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_Exit)
    self.Handle_Exit = nil
  end
  if self.Handle_Claim then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_Claim)
    self.Handle_Claim = nil
  end
  if self.Handle_BatchDispatch then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_BatchDispatch)
    self.Handle_BatchDispatch = nil
  end
  if self.Handle_BatchClaimReward then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_BatchClaimReward)
    self.Handle_BatchClaimReward = nil
  end
  if self.Handle_UpdateHouseInfo then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_UpdateHouseInfo)
    self.Handle_UpdateHouseInfo = nil
  end
  if self._delegate_claimDispatchReward then
    self._delegate_claimDispatchReward:RemoveAll()
    self._delegate_claimDispatchReward = nil
  end
  if self._delegate_batchClaimDispatchReward then
    self._delegate_batchClaimDispatchReward:RemoveAll()
    self._delegate_batchClaimDispatchReward = nil
  end
end

function s_BW_H_HouseSystemInfo:OnInitializeNetworkData(WaitingList)
end

function s_BW_H_HouseSystemInfo:_cacheServerHouseSysInfo(HouseSysInfo)
  if not HouseSysInfo then
    return
  end
  self._latestServerHouseSysInfo = _SP.DeepCopyTable(HouseSysInfo, {})
end

function s_BW_H_HouseSystemInfo:_cacheServerHouseInfo(HouseInfo)
  if not HouseInfo or not HouseInfo.house_id then
    return
  end
  self._latestServerHouseInfoMap = self._latestServerHouseInfoMap or {}
  self._latestServerHouseInfoMap[HouseInfo.house_id] = _SP.DeepCopyTable(HouseInfo, {})
end

function s_BW_H_HouseSystemInfo:_cacheServerHouseInfoList(HouseListInfo)
  if not HouseListInfo then
    return
  end
  for _, HouseInfo in pairs(HouseListInfo) do
    self:_cacheServerHouseInfo(HouseInfo)
  end
end

function s_BW_H_HouseSystemInfo:_processSingleHouseInfo(HouseInfo)
  self:_cacheServerHouseInfo(HouseInfo)
  for _, EachSystem in ipairs(self.ParentSubModule.Systems) do
    if EachSystem.OnOtherHouseInfoChange then
      EachSystem:OnOtherHouseInfoChange(HouseInfo)
    end
  end
end

function s_BW_H_HouseSystemInfo:_processHouseSysInfoAndHouseInfo(HouseSysInfo, HouseInfo)
  self:_cacheServerHouseSysInfo(HouseSysInfo)
  self:_cacheServerHouseInfo(HouseInfo)
  for _, EachSystem in ipairs(self.ParentSubModule.Systems) do
    if EachSystem.OnOtherHouseSysInfoChange then
      EachSystem:OnOtherHouseSysInfoChange(HouseSysInfo)
    end
    if EachSystem.OnOtherHouseInfoChange then
      EachSystem:OnOtherHouseInfoChange(HouseInfo)
    end
  end
end

function s_BW_H_HouseSystemInfo:GetLatestServerHouseSysInfoSnapshot()
  if not self._latestServerHouseSysInfo then
    return nil
  end
  return _SP.DeepCopyTable(self._latestServerHouseSysInfo, {})
end

function s_BW_H_HouseSystemInfo:GetLatestServerHouseInfoSnapshot(HouseID)
  local HouseInfo = self._latestServerHouseInfoMap and self._latestServerHouseInfoMap[HouseID]
  if not HouseInfo then
    return nil
  end
  return _SP.DeepCopyTable(HouseInfo, {})
end

function s_BW_H_HouseSystemInfo:GetLatestServerHouseInfoSnapshotMap()
  return _SP.DeepCopyTable(self._latestServerHouseInfoMap or {}, {})
end

function s_BW_H_HouseSystemInfo:SyncLatestServerHouseSnapshot(HouseSysInfo, HouseInfo, HouseInfoList)
  self:_cacheServerHouseSysInfo(HouseSysInfo)
  self:_cacheServerHouseInfo(HouseInfo)
  self:_cacheServerHouseInfoList(HouseInfoList)
end

function s_BW_H_HouseSystemInfo:RegisterClaimDispatchRewardDelegate(luaObject, callback)
  return self._delegate_claimDispatchReward:Register(luaObject, callback)
end

function s_BW_H_HouseSystemInfo:UnRegisterClaimDispatchRewardDelegate(bindID)
  if self._delegate_claimDispatchReward then
    self._delegate_claimDispatchReward:UnRegister(bindID)
  end
end

function s_BW_H_HouseSystemInfo:RegisterBatchClaimDispatchRewardDelegate(luaObject, callback)
  return self._delegate_batchClaimDispatchReward:Register(luaObject, callback)
end

function s_BW_H_HouseSystemInfo:UnRegisterBatchClaimDispatchRewardDelegate(bindID)
  if self._delegate_batchClaimDispatchReward then
    self._delegate_batchClaimDispatchReward:UnRegister(bindID)
  end
end

function s_BW_H_HouseSystemInfo:OnRecv_HouseInfo(msg)
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_BW_H_HouseDispatch:OnGetHouseSystemInfo", msg.result)
    return
  end
  self:_cacheServerHouseSysInfo(msg.house_sys_info)
  self:_cacheServerHouseInfoList(msg.house_list)
  self.ParentSubModule.AdvSys:OnRecv_HouseInfo(msg)
  for _, EachSystem in ipairs(self.ParentSubModule.Systems) do
    if EachSystem.OnOtherHouseSysInfoChange then
      EachSystem:OnOtherHouseSysInfoChange(msg.house_sys_info, true)
    end
    if EachSystem.OnOtherHouseListInfoChange then
      EachSystem:OnOtherHouseListInfoChange(msg.house_list)
    end
  end
  self:_ForwardTimedDataToIntelCenter(msg.house_list)
end

function s_BW_H_HouseSystemInfo:Req_HouseUnlock(HouseID)
  if type(HouseID) ~= "number" or HouseID <= 0 or 0 ~= HouseID % 1 or HouseID ~= HouseID or HouseID == math.huge or HouseID == -math.huge then
    _SP.Logger.LogWarn("s_BW_H_HouseSystemInfo:Req_HouseUnlock invalid HouseID=%s", tostring(HouseID))
    return
  end
  local reqBody = {house_id = HouseID}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_UNLOCK_HOUSE_REQ, reqBody, false)
end

function s_BW_H_HouseSystemInfo:OnRecv_UnlockHouse(msg)
  self.ParentSubModule:PushHouseUnlockSideTip(msg.house_info.house_id)
  if 0 ~= msg.result then
    return
  end
  _SP.Logger.Log("s_BW_H_HouseSystemInfo:OnRecv_UnlockHouse")
  self.ParentSubModule.AdvSys:OnRecv_UnlockHouse(msg)
  self:_processSingleHouseInfo(msg.house_info)
end

function s_BW_H_HouseSystemInfo:OnRecv_HouseBuy(msg)
  local RealtySystem = self:GetOtherSubModule("RealtySystem")
  local SubModuleConfig = RealtySystem and RealtySystem.SubModuleConfig
  local TrackResultType = SubModuleConfig and SubModuleConfig.TrackResultType
  local houseID = msg.house_info and 0 ~= msg.house_info.house_id and msg.house_info.house_id or self.ParentSubModule.PendingBuyHouseID
  self.ParentSubModule.PendingBuyHouseID = nil
  local HouseV2Data = houseID and self.ParentSubModule.AdvSys:GetHouseData(houseID)
  local trackHouseID = houseID or 0
  local trackHouseType = HouseV2Data and HouseV2Data.HouseType or 0
  if 0 ~= msg.result then
    if RealtySystem and TrackResultType and msg.result == ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_CENTRAL_HOUSE_NOT_OPEN then
      RealtySystem:TrackDataReport_House_Transaction(trackHouseID, trackHouseType, TrackResultType.ServerError)
    end
    self.ParentSubModule:OnProtocolErrorCode("s_BW_H_HouseDispatch:OnGetHouseSystemInfo", msg.result)
    return
  end
  if RealtySystem and TrackResultType then
    RealtySystem:TrackDataReport_House_Transaction(trackHouseID, trackHouseType, TrackResultType.Success)
  end
  self.ParentSubModule.AdvSys:OnRecv_HouseBuy(msg)
  if RealtySystem and 0 ~= trackHouseID then
    local TargetMapID = self.ParentSubModule:GetHouseMapID(trackHouseID)
    if 0 ~= TargetMapID then
      local OwnedCount, TotalCount = self.ParentSubModule:GetRegionHouseCount(TargetMapID)
      RealtySystem:TrackDataReport_House_HouseTransaction({
        house_id = trackHouseID,
        house_type = trackHouseType,
        region_purchased_count = OwnedCount,
        region_total_count = TotalCount
      })
    end
  end
  self:_processHouseSysInfoAndHouseInfo(msg.house_sys_info, msg.house_info)
  local HouseID = msg.house_info.house_id
  local HouseData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseTable)[HouseID]
  local SequenceID = HouseData.SequenceID
  if SequenceID and 0 ~= SequenceID then
    local HouseRegionModule = self:GetOtherSubModule("HouseRegion")
    local HouseScenario = HouseRegionModule:GetSubModuleSystem("HouseScenario")
    local HouseContainerSystem = HouseRegionModule:GetSubModuleSystem("HouseContainerSystem")
    HouseContainerSystem.OpeningHouseID = HouseID
    self.ParentSubModule.AdvSys:OnRecv_HouseOpen(msg)
    if RealtySystem then
      RealtySystem:MarkNextDetailDeActiveSkipCameraReset()
    end
    local bSequenceRequested = HouseScenario:RequestPlayOpeningSequence(HouseID)
    if not bSequenceRequested and RealtySystem then
      RealtySystem:MarkNextDetailDeActiveSkipCameraReset(false)
    end
  end
end

function s_BW_H_HouseSystemInfo:OnRecv_HouseUpgrade(msg)
  local RealtySystem = self:GetOtherSubModule("RealtySystem")
  local SubModuleConfig = RealtySystem and RealtySystem.SubModuleConfig
  local TrackResultType = SubModuleConfig and SubModuleConfig.TrackResultType
  local houseID = msg.house_info and 0 ~= msg.house_info.house_id and msg.house_info.house_id or self.ParentSubModule.PendingUpgradeHouseID
  self.ParentSubModule.PendingUpgradeHouseID = nil
  local HouseV2Data = houseID and self.ParentSubModule.AdvSys:GetHouseData(houseID)
  local trackHouseID = houseID or 0
  local trackHouseType = HouseV2Data and HouseV2Data.HouseType or 0
  if 0 ~= msg.result then
    if RealtySystem and TrackResultType and msg.result == ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_HOUSE_SYS_LEVEL_NOT_ENOUGH then
      RealtySystem:TrackDataReport_House_LevelUp(trackHouseID, trackHouseType, TrackResultType.ServerError)
    end
    self.ParentSubModule:OnProtocolErrorCode("s_BW_H_HouseDispatch:OnGetHouseSystemInfo", msg.result)
    return
  end
  if RealtySystem and TrackResultType then
    RealtySystem:TrackDataReport_House_LevelUp(trackHouseID, trackHouseType, TrackResultType.Success)
  end
  _SP.Logger.Log("s_BW_H_HouseSystemInfo:OnRecv_HouseUpgrade")
  self.ParentSubModule.AdvSys:OnRecv_HouseUpgrade(msg)
  self:_processHouseSysInfoAndHouseInfo(msg.house_sys_info, msg.house_info)
end

function s_BW_H_HouseSystemInfo:OnRecv_StartDispatch(msg)
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_BW_H_HouseDispatch:OnRecv_StartDispatch", msg.result)
    return
  end
  self:_cacheServerHouseSysInfo(msg.house_sys_info)
  self:_cacheServerHouseInfoList(msg.house_info)
  for _, EachHouseInfo in pairs(msg.house_info or {}) do
    self.ParentSubModule.AdvSys:OnDispatchInfoChange(EachHouseInfo)
  end
  self:_ForwardTimedDataToIntelCenter(msg.house_info)
  local DispatchInfoList = self.ParentSubModule.HouseDispatchSys:OnOtherHouseListInfoChange(msg.house_info, true)
  for _, EachSystem in ipairs(self.ParentSubModule.Systems) do
    if EachSystem.OnOtherHouseSysInfoChange then
      EachSystem:OnOtherHouseSysInfoChange(msg.house_sys_info)
    end
  end
  self.ParentSubModule.HouseDispatchSys:BroadcastDispatchChanged(DispatchInfoList)
end

function s_BW_H_HouseSystemInfo:OnRecv_ExitDispatch(msg)
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_BW_H_HouseDispatch:OnRecv_ExitDispatch", msg.result)
    return
  end
  _SP.Logger.Log("s_BW_H_HouseSystemInfo:OnRecv_ExitDispatch")
  self:_cacheServerHouseSysInfo(msg.house_sys_info)
  self:_cacheServerHouseInfo(msg.house_info)
  self.ParentSubModule.AdvSys:OnDispatchInfoChange(msg.house_info)
  self:_ForwardTimedDataToIntelCenter(msg.house_info)
  local DispatchInfoList = self.ParentSubModule.HouseDispatchSys:OnOtherHouseInfoChange(msg.house_info, true)
  for _, EachSystem in ipairs(self.ParentSubModule.Systems) do
    if EachSystem.OnOtherHouseSysInfoChange then
      EachSystem:OnOtherHouseSysInfoChange(msg.house_sys_info)
    end
  end
  self.ParentSubModule.HouseDispatchSys:BroadcastDispatchChanged(DispatchInfoList)
end

function s_BW_H_HouseSystemInfo:OnRecv_ClaimDispatchReward(msg)
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_BW_H_HouseDispatch:OnRecv_ClaimDispatchReward", msg.result)
    return
  end
  _SP.Logger.Log("s_BW_H_HouseSystemInfo:OnRecv_ClaimDispatchReward")
  self.ParentSubModule.HouseDispatchSys:SaveDispatchSnapshot({
    msg.house_info.house_id
  })
  local RealtySystemModule = self:GetOtherSubModule("RealtySystem")
  if RealtySystemModule then
    RealtySystemModule:OpenPopupSettlement({
      {
        house_id = msg.house_info.house_id,
        dispatch_rewards = msg.dispatch_rewards,
        effect_item_rewards = msg.effect_item_rewards,
        fragment_id = msg.fragment_id,
        fragment_count = msg.fragment_count
      }
    })
  end
  self:_processHouseSysInfoAndHouseInfo(msg.house_sys_info, msg.house_info)
  if msg.fragment_id and 0 ~= msg.fragment_id then
    self._delegate_claimDispatchReward:Broadcast(msg)
  end
  if msg.unlock_house_id and 0 ~= msg.unlock_house_id then
    self.ParentSubModule:PushHouseUnlockSideTip(msg.unlock_house_id)
  end
end

function s_BW_H_HouseSystemInfo:OnRecv_BatchDispatchCharacter(msg)
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_BW_H_HouseSystemInfo:OnRecv_BatchDispatchCharacter", msg.result)
    return
  end
  _SP.Logger.Log("s_BW_H_HouseSystemInfo:OnRecv_BatchDispatchCharacter")
  self:_cacheServerHouseSysInfo(msg.house_sys_info)
  self:_cacheServerHouseInfoList(msg.house_info_list)
  self.ParentSubModule.AdvSys:OnMultiDispatchInfoChange(msg.house_info_list)
  self:_ForwardTimedDataToIntelCenter(msg.house_info_list)
  local DispatchInfoList = self.ParentSubModule.HouseDispatchSys:OnOtherHouseListInfoChange(msg.house_info_list, true)
  for _, EachSystem in ipairs(self.ParentSubModule.Systems) do
    if EachSystem.OnOtherHouseSysInfoChange then
      EachSystem:OnOtherHouseSysInfoChange(msg.house_sys_info)
    end
  end
  self.ParentSubModule.HouseDispatchSys:BroadcastDispatchChanged(DispatchInfoList)
end

function s_BW_H_HouseSystemInfo:OnRecv_BatchClaimDispatchReward(msg)
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_BW_H_HouseSystemInfo:OnRecv_BatchClaimDispatchReward", msg.result)
    return
  end
  _SP.Logger.Log("s_BW_H_HouseSystemInfo:OnRecv_BatchClaimDispatchReward")
  local ClaimedHouseIDList = {}
  local SettlementDataList = {}
  for _, ClaimItem in ipairs(msg.claim_result_list or {}) do
    if 0 == ClaimItem.result then
      table.insert(ClaimedHouseIDList, ClaimItem.house_id)
      table.insert(SettlementDataList, {
        house_id = ClaimItem.house_id,
        dispatch_rewards = ClaimItem.dispatch_rewards,
        effect_item_rewards = ClaimItem.effect_item_rewards,
        fragment_id = ClaimItem.fragment_id,
        fragment_count = ClaimItem.fragment_count
      })
    end
  end
  if #ClaimedHouseIDList > 0 then
    self.ParentSubModule.HouseDispatchSys:SaveDispatchSnapshot(ClaimedHouseIDList)
    local RealtySystemModule = self:GetOtherSubModule("RealtySystem")
    if RealtySystemModule then
      RealtySystemModule:OpenPopupSettlement(SettlementDataList)
    end
  end
  self:_cacheServerHouseSysInfo(msg.house_sys_info)
  self:_cacheServerHouseInfoList(msg.house_info_list)
  for _, EachSystem in ipairs(self.ParentSubModule.Systems) do
    if EachSystem.OnOtherHouseSysInfoChange then
      EachSystem:OnOtherHouseSysInfoChange(msg.house_sys_info)
    end
    if EachSystem.OnOtherHouseListInfoChange then
      EachSystem:OnOtherHouseListInfoChange(msg.house_info_list)
    end
  end
  local HasFragment = false
  for _, ClaimItem in ipairs(msg.claim_result_list or {}) do
    if 0 == ClaimItem.result then
      if ClaimItem.fragment_id and 0 ~= ClaimItem.fragment_id then
        HasFragment = true
      end
      if ClaimItem.unlock_house_id and 0 ~= ClaimItem.unlock_house_id then
        self.ParentSubModule:PushHouseUnlockSideTip(ClaimItem.unlock_house_id)
      end
    end
  end
  if HasFragment then
    self._delegate_batchClaimDispatchReward:Broadcast(msg)
  end
end

function s_BW_H_HouseSystemInfo:OnRecv_SysChange(msg)
  self:_cacheServerHouseSysInfo(msg.house_sys_info)
  for _, EachSystem in ipairs(self.ParentSubModule.Systems) do
    if EachSystem.OnOtherHouseSysInfoChange then
      EachSystem:OnOtherHouseSysInfoChange(msg.house_sys_info)
    end
  end
end

function s_BW_H_HouseSystemInfo:OnRecv_UpdateHouseInfo(msg)
  _SP.Logger.Log("s_BW_H_HouseSystemInfo:OnRecv_UpdateHouseInfo")
  self:_cacheServerHouseSysInfo(msg.house_sys_info)
  self:_cacheServerHouseInfoList(msg.house_list)
  for _, EachSystem in ipairs(self.ParentSubModule.Systems) do
    if msg.house_sys_info and EachSystem.OnOtherHouseSysInfoChange then
      EachSystem:OnOtherHouseSysInfoChange(msg.house_sys_info)
    end
    if msg.house_list and EachSystem.OnOtherHouseListInfoChange then
      EachSystem:OnOtherHouseListInfoChange(msg.house_list)
    end
  end
  if msg.house_list then
    self:_ForwardTimedDataToIntelCenter(msg.house_list)
  end
end

function s_BW_H_HouseSystemInfo:_ForwardTimedDataToIntelCenter(houseList)
  if type(houseList) ~= "table" then
    return
  end
  local houseListToScan = houseList
  if houseListToScan.house_id ~= nil then
    houseListToScan = {houseListToScan}
  end
  local pendingList, charList
  for _, houseInfo in ipairs(houseListToScan) do
    if houseInfo.timed_item_pending_list and #houseInfo.timed_item_pending_list > 0 then
      pendingList = houseInfo.timed_item_pending_list
      charList = houseInfo.timed_output_char_list
      break
    end
    if houseInfo.timed_output_char_list and #houseInfo.timed_output_char_list > 0 then
      pendingList = houseInfo.timed_item_pending_list
      charList = houseInfo.timed_output_char_list
      break
    end
  end
  if not pendingList and not charList then
    return
  end
  local IntelCenterModule = self.ParentSubModule:GetOtherSubModule("IntelCenter")
  if IntelCenterModule then
    IntelCenterModule:OnHouseInfoTimedDataUpdate(pendingList, charList)
  end
end

return s_BW_H_HouseSystemInfo
