local s_BW_MM_MapExplorationProgressSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")
local PROGRESS_PERMYRIAD_TO_PERCENT = 100

local function NormalizeProgressPercent(permyriad)
  return (permyriad or 0) / PROGRESS_PERMYRIAD_TO_PERCENT
end

local function CountReachedRewardTier(thresholds, progressPercent)
  local count = 0
  for _, threshold in ipairs(thresholds) do
    if threshold <= (progressPercent or 0) then
      count = count + 1
    end
  end
  return count
end

function s_BW_MM_MapExplorationProgressSystem:OnConstruct()
  self.OnEnterNewSubRegionDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnUpdateSubRegionDataDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnQueryRewardDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.preSubRegionID = 0
  self.TraceTaskID = 0
  self.preSubRegionID = 0
  self.CurrentRegsiterSubRegionID = 0
  self.IsDisConnected = false
  self.UnlockPOITaskTable = {}
  self.RewardBroadcastRecord = {}
  self.DuctBroadcastRecord = {}
  self.SubRegionRewardThresholds = {}
  self.SubRegionDataTable = {}
  self:InitRegionProgress()
  self:InitDuct()
  self.OnRewardProgressReachedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self:BindNetWorkEvt()
  self.SubRegionConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_SubRegionTable)
end

function s_BW_MM_MapExplorationProgressSystem:OnInitialize(WaitingList)
  self.POITaskModule = self:GetOtherSubModule("POITaskModule")
  if _SP.NetWork:IsNetMode() and not self.TaskInfoSystem then
    local TaskSystem = _SP.ModuleManager:GetSubModule("GameTaskSystem")
    if TaskSystem and TaskSystem:GetSubModuleSystem("TaskInfoSystem") then
      self.TaskInfoSystem = TaskSystem:GetSubModuleSystem("TaskInfoSystem")
    end
  end
end

function s_BW_MM_MapExplorationProgressSystem:InitDuct()
  self.DuctTable = {}
  local DuctCfg = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_DuctUI)
  for _, row in pairs(DuctCfg) do
    self.DuctTable[row.RewardID] = row
  end
end

function s_BW_MM_MapExplorationProgressSystem:OnDuctStateChange(DuctID, DuctState)
  if DuctState ~= _SP.DataManager.DataEnumTypeConfig.DuctState.Unlocked then
    return
  end
  local BottomPopupModule = self:GetOtherSubModule("BottomPopup")
  if not BottomPopupModule then
    return
  end
  local Info = {
    TipType = BottomPopupModule.SubModuleConfig.BottomPopupType.Duct,
    Data = {DuctID = DuctID}
  }
  BottomPopupModule:PushNewTip(Info)
end

function s_BW_MM_MapExplorationProgressSystem:ShowDuctTip(res)
  local BottomPopupModule = self:GetOtherSubModule("BottomPopup")
  if not BottomPopupModule then
    return
  end
  local Info = {
    TipType = BottomPopupModule.SubModuleConfig.BottomPopupType.Duct,
    Data = {RewardValue = res}
  }
  BottomPopupModule:PushNewTip(Info)
end

function s_BW_MM_MapExplorationProgressSystem:OnUnInitialize()
  self:UnInitRegionProgress()
  self.TraceTaskID = 0
  self.preSubRegionID = 0
  self.CurrentRegsiterSubRegionID = 0
  self.UnlockPOITaskTable = {}
  self.RewardBroadcastRecord = {}
  self.DuctBroadcastRecord = {}
  self.SubRegionRewardThresholds = {}
  self.SubRegionDataTable = {}
  self.IsDisConnected = false
  if self.NetHandler_NetDisConnected then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetDisConnected)
    self.NetHandler_NetDisConnected = nil
  end
  if self.NetHandler_NetEstablished then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetEstablished)
    self.NetHandler_NetEstablished = nil
  end
end

function s_BW_MM_MapExplorationProgressSystem:OnInitializeNetworkData(waitingList)
  if _SP.NetWork:IsNetMode() then
    self.WaitingListHandle_Initialize = waitingList:RegisterWaitingList(self.ParentSubModule.SubModulePath .. tostring("MapExplorationProgressSystem"))
    self:RequestRegionProgress()
  end
end

function s_BW_MM_MapExplorationProgressSystem:BindNetWorkEvt()
  self.regionalProgressEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_REGION_PROGRESS.cmd, self, self.OnRegionalProgressRes)
  self.regionalUnlockEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_UNLOCK_SUB_REGION_NTF.cmd, self, self.OnRegionalUnlockRes)
  self.rewardEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_CLAIM_REWARD.cmd, self, self.OnRewardRes)
  self.subRegionUpdateEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_SUB_REGION_UPDATE_NTF.cmd, self, self.OnSubRegionUpdateRes)
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetHandler_NetDisConnected = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.onDisConnected)
  self.NetHandler_NetEstablished = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.onEstablished)
end

function s_BW_MM_MapExplorationProgressSystem:onDisConnected()
  self.IsDisConnected = false
  if _SP.SystemFunctionController:IsActiveGroup("RegionalExplorationTotal") then
    local RandomRewardSwitcherHandle = _SP.SystemFunctionController:GetActiveSwitcherHandle(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.RegionalExplorationTotal)
    if RandomRewardSwitcherHandle then
      RandomRewardSwitcherHandle:OnSystemExit("OnDisConnected", true)
    end
    self.IsDisConnected = true
  end
  if _SP.SystemFunctionController:IsActiveGroup("RegionalExplorationDetail") then
    local RandomRewardSwitcherHandle = _SP.SystemFunctionController:GetActiveSwitcherHandle(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.RegionalExplorationDetail)
    if RandomRewardSwitcherHandle then
      RandomRewardSwitcherHandle:OnSystemExit("OnDisConnected", true)
    end
    self.IsDisConnected = true
  end
end

function s_BW_MM_MapExplorationProgressSystem:onEstablished()
  if self.IsDisConnected then
    self.IsDisConnected = false
    self:RequestRegionProgress()
  end
end

function s_BW_MM_MapExplorationProgressSystem:InitRegionProgress()
  self.RegionalTableReader = self:GetSubModuleOtherSystem("RegionTableReader")
  self.RegionalProgressData = {}
  self.SubRegionDataTable = {}
end

function s_BW_MM_MapExplorationProgressSystem:UnInitRegionProgress()
  if self.regionalProgressEventID then
    _SP.NetWork:UnRegisterNetHandler(self.regionalProgressEventID)
  end
  if self.regionalUnlockEventID then
    _SP.NetWork:UnRegisterNetHandler(self.regionalUnlockEventID)
  end
  if self.rewardEventID then
    _SP.NetWork:UnRegisterNetHandler(self.rewardEventID)
  end
  if self.subRegionUpdateEventID then
    _SP.NetWork:UnRegisterNetHandler(self.subRegionUpdateEventID)
  end
  self.RegionalProgressData = nil
  self.RegionalTableReader = nil
end

function s_BW_MM_MapExplorationProgressSystem:RequestRegionProgress()
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_REGION_PROGRESS, {}, false)
end

function s_BW_MM_MapExplorationProgressSystem:OnEnterNewSubRegion(newSubRegionID)
  if not newSubRegionID then
    _SP.Logger.Log("OnEnterNewSubRegion: newSubRegionID is nil")
    return
  end
  if not self.RegionalTableReader:CheckSubRegionInvaid(newSubRegionID) then
    _SP.Logger.Log("OnEnterNewSubRegion: newSubRegionID is invalid")
    return
  end
  if not self.SubRegionDataTable[newSubRegionID] then
    self.SubRegionDataTable[newSubRegionID] = newSubRegionID
  end
  self.OnEnterNewSubRegionDelegate:Broadcast(newSubRegionID)
  local MiddlePopupModule = self:GetOtherSubModule("MiddleUpPopModule")
  if not MiddlePopupModule then
    _SP.Logger.LogWarn("s_BW_MM_MapExplorationProgressSystem:OnEnterNewSubRegion MiddleUpPopModule is nil")
    return
  end
  local showData = {
    tonumber(newSubRegionID)
  }
  MiddlePopupModule:ShowMiddlePopUp(MiddlePopupModule.SubModuleConfig.UMGType.RegionUnlock, showData)
end

function s_BW_MM_MapExplorationProgressSystem:OnRegionalUnlockRes(msgInfo)
  if not msgInfo then
    _SP.Logger.LogWarn("OnRegionalUnlockRes: msgInfo is nil")
    return
  end
  _SP.Logger.Log("OnRegionalUnlockRes: SC_Res_Unlock_SubRegion = " .. tostring(msgInfo.sub_region_id))
  self:OnEnterNewSubRegion(msgInfo.sub_region_id)
end

function s_BW_MM_MapExplorationProgressSystem:OnSubRegionUpdateRes(msgInfo)
  if not msgInfo then
    _SP.Logger.LogWarn("OnSubRegionUpdateRes: msgInfo or msgInfo.msg is nil")
    return
  end
  local msg = msgInfo
  local regionID = msg.region_id
  if not regionID then
    _SP.Logger.LogWarn("OnSubRegionUpdateRes: regionID is nil")
    return
  end
  local subRegions = msg.sub_region_data or {}
  local subRegionID = subRegions.sub_region_id or 0
  local oldProgress = self:GetSubRegionTotalProgress(regionID, subRegionID)
  self:UpdateSubRegionData(regionID, subRegions)
  local curProgress = NormalizeProgressPercent(subRegions.cur_progress)
  if oldProgress ~= curProgress then
    self:CheckRewardProgress(subRegionID, curProgress, subRegions.claimed_progress_value)
  end
  _SP.Logger.Log("OnSubRegionUpdateRes: Sub_regionID is " .. tostring(subRegions.sub_region_id))
  _SP.Logger.Log("OnSubRegionUpdateRes: progress is ")
  for key, value in pairs(subRegions.progress) do
    _SP.Logger.Log("OnSubRegionUpdateRes: sequence_id is " .. tostring(value.sequence_id) .. " value is " .. tostring(value.count))
  end
  self.OnUpdateSubRegionDataDelegate:Broadcast(regionID, msg.sub_region_id)
end

function s_BW_MM_MapExplorationProgressSystem:OnRegionalProgressRes(msgInfo)
  if self.WaitingListHandle_Initialize then
    self.WaitingListHandle_Initialize:OnWaitingOver()
    self.WaitingListHandle_Initialize = nil
  end
  if not msgInfo then
    _SP.Logger.LogWarn("OnRegionalProgressRes: msgInfo or msgInfo.msg is nil")
    return
  end
  local msg = msgInfo
  _SP.Logger.Log("OnRegionalProgressRes: SC_Res_Region_Progress = " .. tostring(msg.result))
  if 0 == msg.result then
    self:ProcessRegionProgress(msg.region_progress)
  else
    _SP.Logger.LogWarn("Region progress request failed with result: " .. tostring(msg.result))
  end
end

function s_BW_MM_MapExplorationProgressSystem:ProcessRegionProgress(regionProgressData)
  if not regionProgressData then
    _SP.Logger.LogWarn("ProcessRegionProgress: regionProgressData is nil")
    return
  end
  for _, regionData in ipairs(regionProgressData) do
    local regionID = regionData.region_id
    if not regionID then
      _SP.Logger.LogWarn("ProcessRegionProgress: regionData.region_id is nil")
    else
      if not self.RegionalProgressData[regionID] then
        self.RegionalProgressData[regionID] = {}
      end
      local subRegions = regionData.sub_region_progress or {}
      for _, subRegionData in ipairs(subRegions) do
        local subRegionID = subRegionData.sub_region_id
        if not subRegionID then
          _SP.Logger.LogWarn("ProcessRegionProgress: subRegionData.sub_region_id is nil")
        else
          self:UpdateSubRegionData(regionID, subRegionData)
          self:InitRewardProgressRecord(subRegionID, NormalizeProgressPercent(subRegionData.cur_progress), subRegionData.claimed_progress_value)
        end
      end
    end
  end
end

function s_BW_MM_MapExplorationProgressSystem:InitRewardProgressRecord(subRegionID, curProgress, claimedProgressValue)
  if not subRegionID then
    return
  end
  if not self.RewardBroadcastRecord[subRegionID] then
    self.RewardBroadcastRecord[subRegionID] = {}
  end
  local record = self.RewardBroadcastRecord[subRegionID]
  curProgress = curProgress or 0
  for _, rewardValue in ipairs(self:GetSubRegionRewardThresholds(subRegionID)) do
    if curProgress >= rewardValue then
      record[rewardValue] = true
    end
  end
  if claimedProgressValue then
    for _, rewardValue in pairs(claimedProgressValue) do
      record[rewardValue] = true
    end
  end
  if self.DuctTable then
    if not self.DuctBroadcastRecord[subRegionID] then
      self.DuctBroadcastRecord[subRegionID] = {}
    end
    local ductRecord = self.DuctBroadcastRecord[subRegionID]
    for ductValue in pairs(self.DuctTable) do
      if curProgress >= ductValue then
        ductRecord[ductValue] = true
      end
    end
  end
end

function s_BW_MM_MapExplorationProgressSystem:UpdateSubRegionData(regionID, subRegionData)
  if not regionID or not subRegionData then
    _SP.Logger.LogWarn("UpdateSubRegionData: regionID or subRegionID is nil")
    return
  end
  local subRegionID = subRegionData.sub_region_id or 0
  local progressData = subRegionData.progress or {}
  if not self.RegionalProgressData[regionID] then
    self.RegionalProgressData[regionID] = {}
  end
  if not self.SubRegionDataTable[subRegionID] then
    self.SubRegionDataTable[subRegionID] = subRegionID
  end
  local subRegionObj = self.RegionalProgressData[regionID][subRegionID]
  if not subRegionObj then
    subRegionObj = _SP.MakeClass(self.SubModuleConfig.SubRegionProgressPath).New(subRegionID)
    self.RegionalProgressData[regionID][subRegionID] = subRegionObj
    local totalSequences = 0
    local totalSequencesIds = {}
    local totalSequencesTable = self.RegionalTableReader:GetSubRegionTotalSequences(subRegionID)
    if nil ~= totalSequencesTable then
      for regionRegistType, sequences in pairs(totalSequencesTable) do
        local SequenceTab = self.RegionalTableReader:GetSubRegionSequenceConfigTableByID(subRegionID, sequences)
        local realType = 0
        if SequenceTab then
          realType = self.RegionalTableReader:GetRealRegionProgressTypeByID(SequenceTab.Type)
        end
        local value = 1
        if SequenceTab then
          local typeTable = self.RegionalTableReader:GetRegionProgressTypeRegistTableByID(SequenceTab.Type)
          if typeTable then
            value = typeTable.Weight
          end
        end
        local paramNum = self.RegionalTableReader:GetParamNum(subRegionID, sequences)
        totalSequences = totalSequences + value * paramNum
        if SequenceTab then
          if totalSequencesIds[realType] then
            totalSequencesIds[realType] = totalSequencesIds[realType] + paramNum
          else
            totalSequencesIds[realType] = paramNum
          end
        end
      end
    end
    subRegionObj:SetTotalSequences(totalSequences)
    subRegionObj:SetTotalSequenceIds(totalSequencesIds)
  end
  if #progressData > 0 then
    for _, sequenceData in ipairs(progressData) do
      local sequenceID = sequenceData.sequence_id
      if not sequenceID then
        _SP.Logger.LogWarn("UpdateSubRegionData: sequenceData.sequence_id is nil")
      else
        local count = sequenceData.count or 0
        local needNum = self.RegionalTableReader:GetParamNeedNum(subRegionID, sequenceID)
        local regionRegistType = self.RegionalTableReader:GetRegionRegistTypeBySequenceID(subRegionID, sequenceID)
        if not regionRegistType then
          _SP.Logger.LogWarn(string.format("UpdateSubRegionData: \229\186\143\229\136\151 %d \230\156\170\230\137\190\229\136\176\230\179\168\229\134\140\231\177\187\229\158\139", sequenceID))
        else
          local realtype = self.RegionalTableReader:GetRealRegionProgressTypeByID(regionRegistType) or regionRegistType
          subRegionObj:UpdateSequenceData(self.SubModuleConfig.SequenceDataClassPath, realtype, sequenceID, count, needNum)
        end
      end
    end
  end
  subRegionObj:SetSafetyValue(subRegionData.security_level or 0)
  subRegionObj:SetProgressPercent(NormalizeProgressPercent(subRegionData.cur_progress))
  subRegionObj:SetProgressValue(subRegionData.claimed_progress_value or {})
end

function s_BW_MM_MapExplorationProgressSystem:CheckRewardProgress(subRegionID, curProgress, claimedProgressValue)
  if not curProgress then
    return
  end
  if not self.RewardBroadcastRecord[subRegionID] then
    self.RewardBroadcastRecord[subRegionID] = {}
  end
  local claimedSet = {}
  if claimedProgressValue then
    for _, v in pairs(claimedProgressValue) do
      claimedSet[v] = true
    end
  end
  local claimed = claimedProgressValue
  if 0 == _SP.SPUtil.CountTableNum(claimedProgressValue) then
    claimed = {}
  end
  local record = self.RewardBroadcastRecord[subRegionID]
  for _, rewardValue in ipairs(self:GetSubRegionRewardThresholds(subRegionID)) do
    if curProgress >= rewardValue and not record[rewardValue] then
      record[rewardValue] = true
      local res = {
        SubregionID = subRegionID,
        RewardValue = rewardValue,
        Claimed = claimed or {}
      }
      self:ShowPopUp(res)
    end
  end
  self:CheckDuctTip(subRegionID, curProgress, claimed)
end

function s_BW_MM_MapExplorationProgressSystem:CheckDuctTip(subRegionID, curProgress, claimed)
  if not self.DuctTable then
    return
  end
  if not self.DuctBroadcastRecord[subRegionID] then
    self.DuctBroadcastRecord[subRegionID] = {}
  end
  local ductRecord = self.DuctBroadcastRecord[subRegionID]
  for ductValue in pairs(self.DuctTable) do
    if ductValue <= (curProgress or 0) and not ductRecord[ductValue] then
      ductRecord[ductValue] = true
      self:ShowDuctTip({
        SubregionID = subRegionID,
        RewardValue = ductValue,
        Claimed = claimed or {}
      })
    end
  end
end

function s_BW_MM_MapExplorationProgressSystem:ShowPopUp(res)
  local MiddlePopupModule = self:GetOtherSubModule("MiddleUpPopModule")
  if not MiddlePopupModule then
    _SP.Logger.LogWarn("s_BW_MM_MapExplorationProgressSystem:ShowPopUp MiddleUpPopModule is nil")
    return
  end
  MiddlePopupModule:ShowMiddlePopUp(MiddlePopupModule.SubModuleConfig.UMGType.RegionalProgressFeedback, res)
end

function s_BW_MM_MapExplorationProgressSystem:GetRegionData(RegionID)
  local regionData = {}
  if self.RegionalProgressData[RegionID] then
    for subRegionID, subRegionObj in pairs(self.RegionalProgressData[RegionID]) do
      local subRegionProgressDataCopy = self:GetSubRegionProgressDataCopy(subRegionObj.SubRegionProgressData)
      table.insert(regionData, {
        SubregionID = subRegionID,
        ProgressValue = subRegionObj.ProgressValue,
        ProgressPercent = subRegionObj:GetProgressPercent(),
        SubRegionProgressData = subRegionProgressDataCopy
      })
    end
  end
  return regionData
end

function s_BW_MM_MapExplorationProgressSystem:GetRegionDataForUI(RegionID)
  local regionData
  if self.RegionalProgressData[RegionID] then
    regionData = {}
    for subRegionID, subRegionObj in pairs(self.RegionalProgressData[RegionID]) do
      local subRegionProgressDataCopy = self:GetSubRegionProgressDataCopyForUI(RegionID, subRegionObj)
      table.insert(regionData, {
        SubregionID = subRegionID,
        ProgressValue = subRegionObj.ProgressValue,
        ProgressPercent = subRegionObj:GetProgressPercent(),
        SubRegionProgressData = subRegionProgressDataCopy
      })
    end
  end
  return regionData
end

function s_BW_MM_MapExplorationProgressSystem:GetSubRegionProgressDataCopy(progressData)
  if not progressData then
    return {}
  end
  local copy = {}
  for regionRegistType, sequences in pairs(progressData) do
    copy[regionRegistType] = {}
    for sequenceID, sequenceData in pairs(sequences) do
      local Active = false
      local regionRegistTypeTable = self.RegionalTableReader:GetRegionProgressTypeRegistTableByID(regionRegistType)
      if regionRegistTypeTable and 1 == regionRegistTypeTable.IsTask then
        Active = true
      end
      copy[regionRegistType][sequenceID] = {
        SequenceID = sequenceData.SequenceID,
        ProgressPercent = sequenceData.ProgressPercent,
        IsCompleted = sequenceData.IsCompleted,
        ParamNum = sequenceData.ParamNum,
        NeedNum = sequenceData.NeedNum,
        IsPOIActived = Active
      }
    end
  end
  return copy
end

function s_BW_MM_MapExplorationProgressSystem:GetSubRegionProgressDataCopyForUI(RegionID, subRegionObj)
  local progressData = subRegionObj.SubRegionProgressData
  if not progressData then
    return {}
  end
  local subRegionID = subRegionObj.SubRegionID
  local registerParamTable = {}
  local totalSequencesTable = self.RegionalTableReader:GetSubRegionTotalSequences(subRegionID)
  if nil ~= totalSequencesTable then
    for regionRegistType, sequences in pairs(totalSequencesTable) do
      local sequenceTable = self.RegionalTableReader:GetRegionSequenceTableByID(subRegionID, sequences)
      if sequenceTable then
        local tabelParam = sequenceTable.ParamNum or 0
        local RegistTable = self.RegionalTableReader:GetRegionProgressTypeRegistTableByID(sequenceTable.Type)
        local realType = 0
        if RegistTable then
          realType = RegistTable.RegistType
        end
        if nil == registerParamTable[realType] then
          registerParamTable[realType] = tabelParam
        else
          local value = registerParamTable[realType]
          value = value + tabelParam
          registerParamTable[realType] = value
        end
      end
    end
  end
  local copy = {}
  for regionRegistType, sequences in pairs(progressData) do
    copy[regionRegistType] = {
      TotalParam = 0,
      NeedParam = 0,
      ProgressPercent = 0,
      IsCompleted = false,
      SecquenceData = {}
    }
    local TotalParam = 0
    for sequenceID, sequenceData in pairs(sequences) do
      local Active = false
      local regionRegistTypeTable = self.RegionalTableReader:GetRegionProgressTypeRegistTableByID(regionRegistType)
      if regionRegistTypeTable and 1 == regionRegistTypeTable.IsTask then
        Active = true
      end
      copy[regionRegistType].SecquenceData[sequenceID] = {
        SequenceID = sequenceData.SequenceID,
        ProgressPercent = sequenceData.ProgressPercent,
        IsCompleted = sequenceData.IsCompleted,
        ParamNum = sequenceData.ParamNum,
        NeedNum = sequenceData.NeedNum,
        IsPOIActived = Active
      }
      TotalParam = TotalParam + sequenceData.ParamNum
    end
    if copy[regionRegistType] then
      copy[regionRegistType].TotalParam = TotalParam
      copy[regionRegistType].NeedParam = registerParamTable and registerParamTable[regionRegistType] or 0
      copy[regionRegistType].ProgressPercent = math.min(copy[regionRegistType].TotalParam / copy[regionRegistType].NeedParam * 100, 100)
      copy[regionRegistType].IsCompleted = copy[regionRegistType].TotalParam >= copy[regionRegistType].NeedParam
    end
  end
  return copy
end

function s_BW_MM_MapExplorationProgressSystem:GetSubRegionData(RegionID, SubRegionID)
  if not self.RegionalProgressData[RegionID] or not self.RegionalProgressData[RegionID][SubRegionID] then
    return nil
  end
  local subRegionObj = self.RegionalProgressData[RegionID][SubRegionID]
  return {
    SubregionID = subRegionObj.SubregionID,
    ProgressValue = subRegionObj.ProgressValue,
    ProgressPercent = subRegionObj:GetProgressPercent(),
    SubRegionProgressData = self:GetSubRegionProgressDataCopy(subRegionObj.SubRegionProgressData)
  }
end

function s_BW_MM_MapExplorationProgressSystem:IsSubRegionUnLock(SubRegionID)
  if not self.SubRegionConfig[SubRegionID] then
    return true
  end
  return self.SubRegionDataTable[SubRegionID] ~= nil
end

function s_BW_MM_MapExplorationProgressSystem:GetSubRegionDataForUI(RegionID, SubRegionID)
  if not self.RegionalProgressData[RegionID] or not self.RegionalProgressData[RegionID][SubRegionID] then
    return nil
  end
  local subRegionObj = self.RegionalProgressData[RegionID][SubRegionID]
  return {
    SubregionID = subRegionObj.SubRegionID,
    ProgressValue = subRegionObj.ProgressValue,
    ProgressPercent = subRegionObj:GetProgressPercent(),
    SubRegionProgressData = self:GetSubRegionProgressDataCopyForUI(RegionID, subRegionObj)
  }
end

function s_BW_MM_MapExplorationProgressSystem:GetSubRegionTotalProgress(RegionID, SubRegionID)
  if not self.RegionalProgressData[RegionID] or not self.RegionalProgressData[RegionID][SubRegionID] then
    return 0
  end
  local subRegionObj = self.RegionalProgressData[RegionID][SubRegionID]
  if not subRegionObj then
    return 0
  end
  return subRegionObj:GetProgressPercent()
end

function s_BW_MM_MapExplorationProgressSystem:GetSubRegionRewardThresholds(subRegionID)
  if not subRegionID then
    return {}
  end
  if not self.SubRegionRewardThresholds[subRegionID] then
    self.SubRegionRewardThresholds[subRegionID] = self.RegionalTableReader:GetSubRegionRewardThresholds(subRegionID)
  end
  return self.SubRegionRewardThresholds[subRegionID]
end

function s_BW_MM_MapExplorationProgressSystem:GetReachedRewardTierCount(subRegionID, progressPercent)
  return CountReachedRewardTier(self:GetSubRegionRewardThresholds(subRegionID), progressPercent)
end

function s_BW_MM_MapExplorationProgressSystem:GetRewardTierIndex(subRegionID, rewardValue)
  local thresholds = self:GetSubRegionRewardThresholds(subRegionID)
  for i, threshold in ipairs(thresholds) do
    if threshold == rewardValue then
      return i
    end
  end
  return nil
end

function s_BW_MM_MapExplorationProgressSystem:GetRewardThresholdByIndex(subRegionID, index)
  return self:GetSubRegionRewardThresholds(subRegionID)[index]
end

function s_BW_MM_MapExplorationProgressSystem:GetRegionTotalProgress(RegionID)
  if not self.RegionalProgressData[RegionID] then
    return 0, 0, 0
  end
  local totalProgress = 0
  local completedSubRegions = 0
  local totalSubRegions = 0
  for subRegionID, subRegionObj in pairs(self.RegionalProgressData[RegionID]) do
    local progressPercent = subRegionObj:GetProgressPercent()
    totalProgress = totalProgress + progressPercent
    totalSubRegions = totalSubRegions + 1
    if subRegionObj:IsCompleted() then
      completedSubRegions = completedSubRegions + 1
    end
  end
  if totalSubRegions > 0 then
    return totalProgress / totalSubRegions, completedSubRegions, totalSubRegions
  else
    return 0, 0, 0
  end
end

function s_BW_MM_MapExplorationProgressSystem:GetSortedSequenceProgress(RegionID, SubRegionID)
  local subRegionData = self:GetSubRegionData(RegionID, SubRegionID)
  if not subRegionData or not subRegionData.SubRegionProgressData then
    return {}
  end
  local subRegionObj = self.RegionalProgressData[RegionID][SubRegionID]
  if not subRegionObj then
    return {}
  end
  local subRegionProgressData = self:GetSubRegionProgressDataCopyForUI(RegionID, subRegionObj)
  local sortedKeys = {}
  local allType = self.RegionalTableReader:GetSubRegionTotalRegisterType(SubRegionID)
  for _, type in pairs(allType) do
    if subRegionProgressData[type] then
      if subRegionProgressData[type].IsCompleted == false then
        table.insert(sortedKeys, type)
      end
    else
      table.insert(sortedKeys, type)
    end
  end
  if 0 == #sortedKeys then
    return {}
  end
  table.sort(sortedKeys, function(a, b)
    if subRegionProgressData[a] and subRegionProgressData[b] then
      return subRegionProgressData[a].ProgressPercent > subRegionProgressData[b].ProgressPercent
    end
    return false
  end)
  local sortedResult = {}
  for index, regionRegistType in ipairs(sortedKeys) do
    local needParam = self.RegionalTableReader:GetSubRegionTotalSecequenceNumByType(SubRegionID, regionRegistType)
    if subRegionProgressData[regionRegistType] then
      sortedResult[index] = {
        TotalSequences = subRegionProgressData[regionRegistType].NeedParam,
        CompletedSequences = subRegionProgressData[regionRegistType].TotalParam,
        ProgressPercent = subRegionProgressData[regionRegistType].ProgressPercent,
        RegionRegistType = regionRegistType
      }
    else
      sortedResult[index] = {
        TotalSequences = needParam,
        CompletedSequences = 0,
        ProgressPercent = 0,
        RegionRegistType = regionRegistType
      }
    end
  end
  return sortedResult
end

function s_BW_MM_MapExplorationProgressSystem:RequestReward(SubRegionID)
  if not SubRegionID then
    _SP.Logger.LogWarn("RequestReward: SubRegionID is nil")
    return
  end
  local msg = {sub_region_id = SubRegionID}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_CLAIM_REWARD, msg)
end

function s_BW_MM_MapExplorationProgressSystem:OnRewardRes(msgInfo)
  if not msgInfo then
    _SP.Logger.LogWarn("OnRewardRes: msgInfo or msgInfo.msg is nil")
    return
  end
  local msg = msgInfo
  _SP.Logger.Log("OnRewardRes: SC_Res_Claim_Reward = " .. tostring(msg.result))
  local progressValues = msg.progress_values or {}
  local subRegionID = msg.sub_region_id
  self.OnQueryRewardDelegate:Broadcast(msg.result, subRegionID, progressValues)
end

function s_BW_MM_MapExplorationProgressSystem:ChangeEnum(progress_values)
  local EnmProgressValue = ProtoCommMacroEnum.EnmProgressValue
  local pro_values = {}
  for k, v in pairs(progress_values) do
    pro_values[k] = EnmProgressValue[v]
  end
  return pro_values
end

function s_BW_MM_MapExplorationProgressSystem:IsPOITaskTriggered(TaskID)
  if not self.POITaskModule then
    return false
  end
  return self.POITaskModule:IsPOITaskTriggered(TaskID)
end

function s_BW_MM_MapExplorationProgressSystem:TriggerExplorationEvent(SubRegionID, SequenceID, RegionRegistType, ParamID, DeltaNum)
  _SP.Logger.Log(string.format("TriggerExplorationEvent: SubRegionID=%d, SequenceID=%d, RegionRegistType=%s, ParamID=%d, DeltaNum=%d", SubRegionID, SequenceID, RegionRegistType, ParamID, DeltaNum))
  local regionID = self.RegionalTableReader:GetRegionIDBySubRegionID(SubRegionID)
  if not regionID then
    return
  end
  local subRegionObj = self.RegionalProgressData[regionID][SubRegionID]
  if not subRegionObj then
    return
  end
  local sequenceData = subRegionObj:GetSequenceData(RegionRegistType, SequenceID)
  if not sequenceData then
    return
  end
  subRegionObj:UpdateSequenceData(self.SubModuleConfig.SequenceDataClassPath, RegionRegistType, SequenceID, sequenceData.ParamNum + DeltaNum, sequenceData.NeedNum)
end

function s_BW_MM_MapExplorationProgressSystem:RegionHasClaimedReward(RegionID)
  if not self.RegionalProgressData[RegionID] then
    _SP.Logger.LogWarn(string.format("RegionHasClaimedReward: RegionID %d not exist", RegionID))
    return false
  end
  for subRegionID, subRegionObj in pairs(self.RegionalProgressData[RegionID]) do
    local progressValues = subRegionObj.ProgressValues
    if progressValues and #progressValues > 4 then
      _SP.Logger.Log(string.format("RegionHasClaimedReward: RegionID %d subRegionID %d has claimed reward", RegionID, subRegionID))
      return true
    end
  end
  _SP.Logger.Log(string.format("RegionHasClaimedReward: RegionID %d has no subRegion claimed reward", RegionID))
  return false
end

function s_BW_MM_MapExplorationProgressSystem:GetSequenceData(RegionID, SubRegionID, RegionRegistType, SequenceID)
  local subRegionObj = self.RegionalProgressData[RegionID] and self.RegionalProgressData[RegionID][SubRegionID]
  if not subRegionObj then
    return nil
  end
  return subRegionObj:GetSequenceData(RegionRegistType, SequenceID)
end

function s_BW_MM_MapExplorationProgressSystem:Debug_GetRegionReward(RegionID)
  self:RequestReward(RegionID)
end

function s_BW_MM_MapExplorationProgressSystem:GetSubregionPOITask(RegionID, CurSubregion)
  local SubRegionData = self:GetSubRegionData(RegionID, CurSubregion)
  if nil == SubRegionData then
    return nil
  end
  local ProgressData = SubRegionData.SubRegionProgressData
  if nil == ProgressData then
    return nil
  end
  local POITaskID = {}
  local SubRegionSequenceConfig = self.RegionalTableReader:GetSubRegionConfigTableByID(CurSubregion)
  for _, sequence in pairs(SubRegionSequenceConfig.SequenceID) do
    local sequenceData = self.RegionalTableReader:GetSubRegionSequenceConfigTableByID(CurSubregion, sequence)
    if nil ~= sequenceData then
      local regionRegistTypeTable = self.RegionalTableReader:GetRegionProgressTypeRegistTableByID(sequenceData.Type)
      if regionRegistTypeTable and 1 == regionRegistTypeTable.IsTask then
        for _, paramID in pairs(sequenceData.ParamID) do
          table.insert(POITaskID, paramID)
        end
      end
    end
  end
  return POITaskID
end

function s_BW_MM_MapExplorationProgressSystem:BindUpdateSubRegionDataDelegate(luaobject, callback, ...)
  if self.OnUpdateSubRegionDataDelegate ~= nil then
    return self.OnUpdateSubRegionDataDelegate:Register(luaobject, callback, ...)
  else
    return nil
  end
end

function s_BW_MM_MapExplorationProgressSystem:UnBindUpdateSubRegionDataDelegate(bind_id)
  if self.OnUpdateSubRegionDataDelegate ~= nil then
    self.OnUpdateSubRegionDataDelegate:UnRegister(bind_id)
  end
end

function s_BW_MM_MapExplorationProgressSystem:BindEnterNewSubRegionDelegate(luaobject, callback, ...)
  if self.OnEnterNewSubRegionDelegate ~= nil then
    return self.OnEnterNewSubRegionDelegate:Register(luaobject, callback, ...)
  else
    return nil
  end
end

function s_BW_MM_MapExplorationProgressSystem:UnBindEnterNewSubRegionDelegate(bind_id)
  if self.OnEnterNewSubRegionDelegate ~= nil then
    self.OnEnterNewSubRegionDelegate:UnRegister(bind_id)
  end
end

function s_BW_MM_MapExplorationProgressSystem:BindQueryRewardDelegate(luaobject, callback, ...)
  if self.OnQueryRewardDelegate ~= nil then
    return self.OnQueryRewardDelegate:Register(luaobject, callback, ...)
  else
    return nil
  end
end

function s_BW_MM_MapExplorationProgressSystem:UnBindQueryRewardDelegate(bind_id)
  if self.OnQueryRewardDelegate ~= nil then
    self.OnQueryRewardDelegate:UnRegister(bind_id)
  end
end

function s_BW_MM_MapExplorationProgressSystem:BindOnRewardProgressReachedDelegate(luaobject, callback, ...)
  if self.OnRewardProgressReachedDelegate ~= nil then
    return self.OnRewardProgressReachedDelegate:Register(luaobject, callback, ...)
  else
    return nil
  end
end

function s_BW_MM_MapExplorationProgressSystem:UnBindOnRewardProgressReachedDelegate(bind_id)
  if self.OnRewardProgressReachedDelegate ~= nil then
    self.OnRewardProgressReachedDelegate:UnRegister(bind_id)
  end
end

function s_BW_MM_MapExplorationProgressSystem:BindOnSubRegionProgressUpdateDelegate(luaobject, callback, ...)
  if self.OnSubRegionProgressUpdateDelegate ~= nil then
    return self.OnSubRegionProgressUpdateDelegate:Register(luaobject, callback, ...)
  else
    return nil
  end
end

function s_BW_MM_MapExplorationProgressSystem:UnBindOnSubRegionProgressUpdateDelegate(bind_id)
  if self.OnSubRegionProgressUpdateDelegate ~= nil then
    self.OnSubRegionProgressUpdateDelegate:UnRegister(bind_id)
  end
end

function s_BW_MM_MapExplorationProgressSystem:IsSubRegionAllRewardClaimed(RegionID, SubRegionID)
  if not self.RegionalProgressData[RegionID] or not self.RegionalProgressData[RegionID][SubRegionID] then
    return false
  end
  local subRegionObj = self.RegionalProgressData[RegionID][SubRegionID]
  if not subRegionObj then
    return false
  end
  local finishedReward = CountReachedRewardTier(self:GetSubRegionRewardThresholds(SubRegionID), subRegionObj.ProgressPercent)
  local progressValues = _SP.SPUtil.CountTableNum(subRegionObj.ProgressValue)
  if finishedReward <= 0 then
    return false
  end
  if finishedReward > 0 and progressValues and finishedReward > progressValues then
    return true
  end
  return false
end

function s_BW_MM_MapExplorationProgressSystem:GetSubregionRewardProgress(RegionID, SubRegionID)
  if not self.RegionalProgressData[RegionID] or not self.RegionalProgressData[RegionID][SubRegionID] then
    return 0
  end
  local subRegionObj = self.RegionalProgressData[RegionID][SubRegionID]
  if not subRegionObj then
    return 0
  end
  local value = 0
  local reward = subRegionObj.ProgressValue
  if not reward or _SP.SPUtil.CountTableNum(reward) <= 0 then
    return 0
  end
  for _, v in pairs(reward) do
    value = v
  end
  return value
end

function s_BW_MM_MapExplorationProgressSystem:GetSubregionSafeProgress(RegionID, SubRegionID)
  if not self.RegionalProgressData[RegionID] or not self.RegionalProgressData[RegionID][SubRegionID] then
    return 0
  end
  local subRegionObj = self.RegionalProgressData[RegionID][SubRegionID]
  if not subRegionObj then
    return 0
  end
  local value = subRegionObj:GetSafetyValue()
  return value
end

return s_BW_MM_MapExplorationProgressSystem
