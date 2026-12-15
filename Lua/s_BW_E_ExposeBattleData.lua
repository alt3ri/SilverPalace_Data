local s_BW_E_ExposeBattleData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local CheckRadius = 40000

function s_BW_E_ExposeBattleData:OnConstruct()
  self.RegionBattleData = {}
  self.CheckAccTime = 0
  self.WaitingListHandle = nil
  self.ReqPendingMap = {}
  self.bForceUpdate = false
  self.CacheSubRegionMap = {}
  self.CacheNeedRemoveList = {}
  self.CacheNeedReqList = {}
  self.PlayerPosition = _SP.BaseType.FVector:new(0, 0, 0)
  self.SubRegionExposeCfgTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_SubRegionNPCGroup)
  self.NPCGroupEnterBattleCfgTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_NPCGroupEnterBattle)
  self.Handle_ListRsp = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_EXPOSE_GET_MONSTER_LIST.cmd, self, self.OnExposeBattleListRsp)
  self.Delegate_OnSubRegionDataUpdate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.LastGetDataRegionIDList = {}
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetHandler_NetEstablished = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablished)
end

function s_BW_E_ExposeBattleData:OnInitialize()
  self.WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if not self.WorldRegionModule then
    _SP.Logger.LogWarn("s_BW_E_ExposeBattleData:OnInitialize WorldRegionModule is nil")
  end
  self.RoleManager = self:GetOtherSubModule("RoleManager")
  if not self.RoleManager then
    _SP.Logger.LogWarn("s_BW_E_ExposeBattleData:OnInitialize RoleManager is nil")
  end
  self.GameBigWorldTime = self:GetOtherSubModule("GameBigWorldTime")
  if not self.GameBigWorldTime then
    _SP.Logger.LogWarn("s_BW_E_ExposeBattleData:OnInitialize GameBigWorldTime is nil")
  else
    self.GameBigWorldTime:RegisterGameTimePeriodChange(self, self.OnGameTimePeriodChange)
    self.GameBigWorldTime:RegisterGameWeatherChange(self, self.OnGameTimePeriodChange)
  end
  self.ExposeSystem = self:GetSubModuleOtherSystem("Expose")
end

function s_BW_E_ExposeBattleData:OnActive(WaitingList)
end

function s_BW_E_ExposeBattleData:OnUnInitialize()
  _SP.NetWork:UnRegisterNetHandler(self.Handle_ListRsp)
  if self.NetHandler_NetEstablished then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetEstablished)
    self.NetHandler_NetEstablished = nil
  end
end

function s_BW_E_ExposeBattleData:OnEstablished()
  _SP.SPUtil.ResetTable(self.ReqPendingMap)
  self.bForceUpdate = true
end

function s_BW_E_ExposeBattleData:CheckDependencies()
  if not (self.WorldRegionModule and self.RoleManager) or not self.GameBigWorldTime then
    return false
  end
  return true
end

function s_BW_E_ExposeBattleData:OnCoreTick(DeltaTime)
  self:LogLastGetDataRegionIDList()
  self.CheckAccTime = self.CheckAccTime + DeltaTime
  if not self.bForceUpdate and self.CheckAccTime < self.SubModuleConfig.CheckRegionInterval then
    return
  end
  local bOnlyReqNewRegion = not self.bForceUpdate
  self.bForceUpdate = false
  self.CheckAccTime = 0
  self:DoReqSubRegionsBattleData(bOnlyReqNewRegion)
end

function s_BW_E_ExposeBattleData:OnGameTimePeriodChange()
  self.bForceUpdate = true
end

function s_BW_E_ExposeBattleData:DoReqSubRegionsBattleData(bOnlyReqNewRegion)
  if not _SP.NetWork:IsNetMode() then
    return false
  end
  if not self:CheckDependencies() then
    return false
  end
  local X, Y, Z = self.RoleManager:GetCharacterLocation()
  self.PlayerPosition.x = X
  self.PlayerPosition.y = Y
  self.PlayerPosition.z = Z
  local SubRegionList = self.WorldRegionModule:GetSubRegionsByRange(self.PlayerPosition, CheckRadius)
  if nil == SubRegionList or 0 == #SubRegionList then
    return false
  end
  _SP.SPUtil.ResetTable(self.CacheNeedReqList)
  if true == bOnlyReqNewRegion then
    for _, SubRegionID in ipairs(SubRegionList) do
      if not self.RegionBattleData[SubRegionID] and self.SubRegionExposeCfgTable[SubRegionID] then
        self.CacheNeedReqList[#self.CacheNeedReqList + 1] = SubRegionID
      end
    end
  else
    for _, SubRegionID in ipairs(SubRegionList) do
      if self.SubRegionExposeCfgTable[SubRegionID] then
        self.CacheNeedReqList[#self.CacheNeedReqList + 1] = SubRegionID
      end
    end
  end
  for _, SubRegionID in ipairs(self.CacheNeedReqList) do
    self:ReqRegionBattleData(SubRegionID)
  end
  _SP.SPUtil.ResetTable(self.CacheSubRegionMap)
  _SP.SPUtil.ResetTable(self.CacheNeedRemoveList)
  if self.ExposeSystem and not self.ExposeSystem:GetCurrentObserveInfo() then
    for _, SubRegionID in ipairs(SubRegionList) do
      self.CacheSubRegionMap[SubRegionID] = true
    end
    for SubRegionID, _ in pairs(self.RegionBattleData) do
      if nil == self.CacheSubRegionMap[SubRegionID] then
        self.CacheNeedRemoveList[#self.CacheNeedRemoveList + 1] = SubRegionID
      end
    end
    for _, SubRegionID in ipairs(self.CacheNeedRemoveList) do
      self.RegionBattleData[SubRegionID] = nil
    end
  end
  if #self.CacheNeedReqList > 0 then
    _SP.Logger.LogFormat("s_BW_E_ExposeBattleData:HandleSubRegionsBattleData self.CacheNeedReqList: [%s], bOnlyReqNewRegion: %q", table.concat(self.CacheNeedReqList, ", "), bOnlyReqNewRegion)
  end
  if #self.CacheNeedRemoveList > 0 then
    _SP.Logger.LogFormat("s_BW_E_ExposeBattleData:HandleSubRegionsBattleData NeedRemoveList: [%s], Position: (%.0f, %.0f, %.0f)", table.concat(self.CacheNeedRemoveList, ", "), X, Y, Z)
  end
  return #self.CacheNeedReqList > 0
end

function s_BW_E_ExposeBattleData:HasSubRegionData(SubRegionID)
  if not self.RegionBattleData[SubRegionID] then
    return false
  end
  return true
end

function s_BW_E_ExposeBattleData:CheckAndReqSubRegionData(SubRegionID)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  if self.RegionBattleData[SubRegionID] then
    return
  end
  _SP.Logger.LogFormat("s_BW_E_ExposeBattleData:CheckAndReqSubRegionData SubRegionID: %q, Position: (%.0f, %.0f, %.0f)", SubRegionID, self.PlayerPosition.x, self.PlayerPosition.y, self.PlayerPosition.z)
  self:ReqRegionBattleData(SubRegionID)
end

function s_BW_E_ExposeBattleData:ReqRegionBattleData(SubRegionID)
  if self.ReqPendingMap[SubRegionID] then
    _SP.Logger.LogFormat("s_BW_E_ExposeBattleData:ReqRegionBattleData SubRegionID already in pending, SubRegionID: %q", SubRegionID)
    return
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_EXPOSE_GET_MONSTER_LIST, {subregion = SubRegionID}, false)
  self.ReqPendingMap[SubRegionID] = true
  _SP.Logger.LogWithGFrameNumber("s_BW_E_ExposeBattleData:ReqRegionBattleData SubRegionID: %q", SubRegionID)
end

function s_BW_E_ExposeBattleData:OnExposeBattleListRsp(MsgInfo)
  self.ReqPendingMap[MsgInfo.subregion] = nil
  if 0 ~= MsgInfo.result then
    _SP.Logger.LogError("s_BW_E_ExposeBattleData:OnExposeMonsterListRsp result = %q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    local Popup = self:GetOtherSubModule("Popup")
    if Popup then
      Popup:ShowErrorCodeToast(MsgInfo.result)
    end
    return
  end
  local PoolObject = self.SubModuleConfig.RegionBattlePoolClassPath.New(MsgInfo.subregion)
  for _, NPCGroupData in ipairs(MsgInfo.npcgroup_data) do
    local NPCGroupID = NPCGroupData.npc_group_id
    local BattleList = {}
    for _, BattleData in ipairs(NPCGroupData.battle_list) do
      local BattleInfo = {}
      BattleInfo.EnterBattleID = BattleData.battle_id
      BattleInfo.Weight = BattleData.weight
      BattleList[#BattleList + 1] = BattleInfo
    end
    PoolObject.NPCGroup2BattleList[NPCGroupID] = BattleList
  end
  self.RegionBattleData[PoolObject.SubRegionID] = PoolObject
  table.insert(self.LastGetDataRegionIDList, PoolObject.SubRegionID)
  self.Delegate_OnSubRegionDataUpdate:Broadcast()
end

function s_BW_E_ExposeBattleData:GetRandomEnterBattleID(SubRegionID, NPCGroupID)
  if not _SP.NetWork:IsNetMode() then
    return self:GetLocalEnterBattleID(SubRegionID, NPCGroupID)
  end
  local RegionData = self.RegionBattleData[SubRegionID]
  if not RegionData then
    local CurSubRegionID = self.WorldRegionModule:GetCurrentMapID()
    local WarnMsg = string.format("s_BW_E_ExposeBattleData:GetRandomEnterBattleID SubRegion Config is not exist in P_ExposeMonster.xlsx, TargetSubRegionID: %q, NPCGroupID: %q, CurSubRegionID: %q", SubRegionID, NPCGroupID, CurSubRegionID)
    _SP.Logger.LogWarn(WarnMsg)
    _SP.UIManager:ShowErrorPanel(WarnMsg)
    return self:GetLocalEnterBattleID(SubRegionID, NPCGroupID)
  end
  local BattleList = RegionData.NPCGroup2BattleList[NPCGroupID]
  if not BattleList then
    local WarnMsg = string.format("s_BW_E_ExposeBattleData:GetRandomEnterBattleID NPCGroup Config is not exist in P_ExposeMonster.xlsx, SubRegionID: %q, NPCGroupID: %q", SubRegionID, NPCGroupID)
    _SP.Logger.LogWarn(WarnMsg)
    _SP.UIManager:ShowErrorPanel(WarnMsg)
    return self:GetLocalEnterBattleID(SubRegionID, NPCGroupID)
  end
  local WeightSum = 0
  for _, BattleInfo in ipairs(BattleList) do
    WeightSum = WeightSum + BattleInfo.Weight
  end
  local RandomValue = math.random(0, WeightSum)
  local CurrentWeight = 0
  for _, BattleInfo in ipairs(BattleList) do
    CurrentWeight = CurrentWeight + BattleInfo.Weight
    if RandomValue <= CurrentWeight then
      return BattleInfo.EnterBattleID
    end
  end
  return nil
end

function s_BW_E_ExposeBattleData:GetLocalEnterBattleID(SubRegionID, NPCGroupID)
  local LocalEnterBattleID
  for _, Row in pairs(self.NPCGroupEnterBattleCfgTable) do
    if Row.NPCGroupID == NPCGroupID then
      for _, BattleVector in pairs(Row.EnterBattleList) do
        LocalEnterBattleID = BattleVector.x
        break
      end
    end
  end
  if nil ~= LocalEnterBattleID then
    local Msg = string.format("s_BW_E_ExposeBattleData, BattleData not found, Get From Local, SubRegionID: %q, NPCGroupID: %q, LocalEnterBattleID: %q", SubRegionID, NPCGroupID, LocalEnterBattleID)
    _SP.Logger.LogFormat(Msg)
  else
    LocalEnterBattleID = 10001
    _SP.Logger.LogError("s_BW_E_ExposeBattleData Config error, NPCGroup EnterBattleID not found, SubRegionID: %q, NPCGroupID: %q", SubRegionID, NPCGroupID)
  end
  return LocalEnterBattleID
end

function s_BW_E_ExposeBattleData:LogLastGetDataRegionIDList()
  if #self.LastGetDataRegionIDList > 0 then
    _SP.Logger.LogWithGFrameNumber("s_BW_E_ExposeBattleData:LogLastGetDataRegionIDList RegionIDList: [%s]", table.concat(self.LastGetDataRegionIDList, ", "))
    _SP.SPUtil.ResetTable(self.LastGetDataRegionIDList)
  end
end

return s_BW_E_ExposeBattleData
