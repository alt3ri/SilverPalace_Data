local s_CSM_BP_BattlePass = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_BP_BattlePass:OnConstruct()
  self:InitBattlePassData()
  self.OnBattlePassDataUpdateDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnClaimBattlePassRewardDelegate = _SP.DeclarationUtil.LuaDelegate()
  self.BattlePassDataRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BATTLE_PASS_DATA.cmd, self, self.OnBattlePassDataRsp)
  self.BattlePassDataNtfHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BATTLE_PASS_NTF.cmd, self, self.OnBattlePassDataNtf)
  self.ClaimBattlePassRewardRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BATTLE_PASS_AWARD.cmd, self, self.OnClaimBattlePassRewardRsp)
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetOnEstablishEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablish)
end

function s_CSM_BP_BattlePass:OnInitializeNetworkData()
  if not _SP.NetWork:IsNetMode() then
    return
  end
  local MsgBody = {
    battle_pass_id = self.NeedInitializeBattlePassIDList
  }
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BATTLE_PASS_DATA, MsgBody, false)
end

function s_CSM_BP_BattlePass:OnEstablish()
  _SP.Logger.Log("s_CSM_BP_BattlePass:OnEstablish")
  if not _SP.NetWork:IsNetMode() then
    return
  end
  local MsgBody = {
    battle_pass_id = self.NeedInitializeBattlePassIDList
  }
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BATTLE_PASS_DATA, MsgBody, false)
end

function s_CSM_BP_BattlePass:OnInitialize()
  self:_InitRedDotForward()
end

function s_CSM_BP_BattlePass:OnUnInitialize()
  if self.BattlePassDataRspHandle then
    _SP.NetWork:UnRegisterNetHandler(self.BattlePassDataRspHandle)
    self.BattlePassDataRspHandle = nil
  end
  if self.BattlePassDataNtfHandle then
    _SP.NetWork:UnRegisterNetHandler(self.BattlePassDataNtfHandle)
    self.BattlePassDataNtfHandle = nil
  end
  if self.ClaimBattlePassRewardRspHandle then
    _SP.NetWork:UnRegisterNetHandler(self.ClaimBattlePassRewardRspHandle)
    self.ClaimBattlePassRewardRspHandle = nil
  end
  _SP.NetWork:UnRegisterNetHandler(self.NetOnEstablishEventID)
  if self._RedDotChangeRegisterId and self.RedDotUIModule then
    self.RedDotUIModule:UnRegisterRedDotNodeActiveChange(self._RedDotChangeRegisterId)
    self._RedDotChangeRegisterId = nil
  end
  self.NeedInitializeBattlePassIDList = nil
  self.BattlePassData = nil
  self.OnClaimBattlePassRewardDelegate:UnBind()
end

function s_CSM_BP_BattlePass:_InitRedDotForward()
  self._ForwardRules = self.SubModuleConfig.RedDotForwardRules
  if not self._ForwardRules or not next(self._ForwardRules) then
    return
  end
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if not self.RedDotUIModule then
    _SP.Logger.LogWarn("s_CSM_BP_BattlePass:_InitRedDotForward RedDotUI module nil, skip")
    return
  end
  for BattlePassID, rule in pairs(self._ForwardRules) do
    if rule.bDisableSource then
      self.RedDotUIModule:DisableRedDot(rule.SourceConfigType, BattlePassID)
    end
  end
  self._RedDotChangeRegisterId = self.RedDotUIModule:RegisterRedDotNodeActiveChange(self, self._OnRedDotNodeActiveChange)
  for BattlePassID, rule in pairs(self._ForwardRules) do
    local bActive = self.RedDotUIModule:IsRedDotActive(rule.SourceConfigType, BattlePassID)
    self:_OnRedDotNodeActiveChange(rule.SourceConfigType, BattlePassID, bActive)
  end
end

function s_CSM_BP_BattlePass:_OnRedDotNodeActiveChange(RedDotConfigId, DynamicId, bActive)
  if not self._ForwardRules or not self.RedDotUIModule then
    return
  end
  local rule = self._ForwardRules[DynamicId]
  if not rule or rule.SourceConfigType ~= RedDotConfigId then
    return
  end
  self.RedDotUIModule:SetRedDotActive(rule.DestConfigType, rule.DestDynamicId, bActive, "BattlePass RedDot forward")
end

function s_CSM_BP_BattlePass:InitBattlePassData()
  self.NeedInitializeBattlePassIDList = {}
  if self.SubModuleConfig.BattlePassIDs then
    for _, id in ipairs(self.SubModuleConfig.BattlePassIDs) do
      self.NeedInitializeBattlePassIDList[#self.NeedInitializeBattlePassIDList + 1] = id
    end
  elseif self.SubModuleConfig.BattlePassID then
    self.NeedInitializeBattlePassIDList[1] = self.SubModuleConfig.BattlePassID
  end
  _SP.Logger.LogFormat("s_CSM_BP_BattlePass:InitBattlePassData IDs=[%s]", table.concat(self.NeedInitializeBattlePassIDList, ","))
  self.BattlePassData = {}
  for _, v in pairs(self.NeedInitializeBattlePassIDList) do
    local SingleBattlePassData = {
      ID = v,
      Level = 0,
      LevelCurrentExp = 0,
      LevelTotalExp = 0,
      ClaimedRewardLevel = 0
    }
    self.BattlePassData[v] = SingleBattlePassData
  end
end

function s_CSM_BP_BattlePass:GetNextLandmarkLevelRow(BattlePassID)
  if not self.BattlePassData[BattlePassID] then
    _SP.Logger.LogWarn("s_CSM_BP_BattlePass:GetNextLandmarkLevelRow BattlePassID:%q not found", BattlePassID)
    return nil
  end
  local levelTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BattlePassLevel)
  if not levelTable then
    return nil
  end
  local nowLevel = self.BattlePassData[BattlePassID].Level or 0
  local rows = {}
  for _, row in pairs(levelTable) do
    if row.BP == BattlePassID and row.LandmarkOrNot then
      rows[#rows + 1] = row
    end
  end
  table.sort(rows, function(a, b)
    return (a.Level or 0) < (b.Level or 0)
  end)
  for _, row in ipairs(rows) do
    if nowLevel < (row.Level or 0) then
      return row
    end
  end
  return nil
end

function s_CSM_BP_BattlePass:OnBattlePassDataRsp(MsgInfo)
  _SP.Logger.LogWithGFrameNumber("s_CSM_BP_BattlePass:OnBattlePassDataRsp")
  if 0 == MsgInfo.result then
    for _, v in pairs(MsgInfo.datas or {}) do
      local TempBattlePassData = self.BattlePassData[v.id] or {}
      TempBattlePassData.ID = v.id
      TempBattlePassData.Level = v.level
      TempBattlePassData.LevelCurrentExp = v.exp
      TempBattlePassData.LevelTotalExp = self:CalcBattlePassLevelTargetExp(v.id, v.level)
      TempBattlePassData.ClaimedRewardLevel = v.award_lv
    end
  else
    _SP.Logger.LogWarn("s_CSM_BP_BattlePass:OnBattlePassDataRsp, result = %q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
  end
end

function s_CSM_BP_BattlePass:OnBattlePassDataNtf(MsgInfo)
  _SP.Logger.Log("s_CSM_BP_BattlePass:OnBattlePassDataNtf")
  self:UpdateServerBattlePassData(MsgInfo.data)
end

function s_CSM_BP_BattlePass:UpdateServerBattlePassData(BattlePassServerData)
  if not BattlePassServerData or not self.BattlePassData then
    _SP.Logger.Log("s_CSM_BP_BattlePass:UpdateServerBattlePassData Data is nil")
    return
  end
  _SP.Logger.LogFormat("s_CSM_BP_BattlePass:UpdateServerBattlePassData, BattlePassID:%q", BattlePassServerData.id)
  local LocalBattlePassData = self.BattlePassData[BattlePassServerData.id]
  if not LocalBattlePassData then
    _SP.Logger.LogWarn("s_CSM_BP_BattlePass:UpdateServerBattlePassData BattlePassID:%q not found", BattlePassServerData.id)
    return
  end
  local FieldMap = {
    Level = "level",
    LevelCurrentExp = "exp",
    ClaimedRewardLevel = "award_lv"
  }
  local bIsUpdated = false
  local TempUpdateParam
  for LocalKey, ServerKey in pairs(FieldMap) do
    local NewValue = BattlePassServerData[ServerKey]
    local OldValue = LocalBattlePassData[LocalKey]
    if OldValue ~= NewValue then
      TempUpdateParam = TempUpdateParam or {
        ID = LocalBattlePassData.ID,
        PrevLevel = LocalBattlePassData.Level,
        PrevExp = LocalBattlePassData.LevelCurrentExp,
        NewLevel = LocalBattlePassData.Level,
        NewExp = LocalBattlePassData.LevelCurrentExp,
        GainedExp = 0
      }
      LocalBattlePassData[LocalKey] = NewValue
      bIsUpdated = true
    end
  end
  LocalBattlePassData.LevelTotalExp = self:CalcBattlePassLevelTargetExp(LocalBattlePassData.ID, LocalBattlePassData.Level)
  if true == bIsUpdated then
    if TempUpdateParam then
      TempUpdateParam.NewLevel = LocalBattlePassData.Level
      TempUpdateParam.NewExp = LocalBattlePassData.LevelCurrentExp
      for i = TempUpdateParam.PrevLevel, TempUpdateParam.NewLevel - 1 do
        TempUpdateParam.GainedExp = TempUpdateParam.GainedExp + self:CalcBattlePassLevelTargetExp(TempUpdateParam.ID, i)
      end
      TempUpdateParam.GainedExp = TempUpdateParam.GainedExp + TempUpdateParam.NewExp - TempUpdateParam.PrevExp
      LocalBattlePassData.UpdateParam = TempUpdateParam
    end
    _SP.Logger.LogFormat("s_CSM_BP_BattlePass:UpdateServerBattlePassData, BattlePassID:%q Updated", LocalBattlePassData.ID)
    self.OnBattlePassDataUpdateDelegate:Broadcast(LocalBattlePassData.UpdateParam)
  end
end

function s_CSM_BP_BattlePass:RequestClaimBattlePassReward(BattlePassID, LuaObject, Callback)
  if not BattlePassID then
    _SP.Logger.LogWarn("s_CSM_BP_BattlePass:RequestClaimBattlePassReward BattlePassID is nil")
    return
  end
  local MsgBody = {id = BattlePassID}
  if LuaObject and Callback then
    self.OnClaimBattlePassRewardDelegate:Bind(LuaObject, Callback)
  end
  _SP.Logger.LogFormat("s_CSM_BP_BattlePass:RequestClaimBattlePassReward, BattlePassID = %q", BattlePassID)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BATTLE_PASS_AWARD, MsgBody, true)
end

function s_CSM_BP_BattlePass:OnClaimBattlePassRewardRsp(MsgInfo)
  _SP.Logger.LogFormat("s_CSM_BP_BattlePass:OnClaimBattlePassRewardRsp, result = %q", MsgInfo.result)
  local ResultBody = {
    BattlePassID = MsgInfo.id,
    Level = MsgInfo.level,
    RewardList = MsgInfo.items
  }
  if 0 == MsgInfo.result then
    ResultBody.bSuccess = true
  else
    ResultBody.bSuccess = false
    _SP.Logger.LogWarn("s_CSM_BP_BattlePass:OnClaimBattlePassRewardRsp, result = %q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
  end
  _SP.Logger.LogFormat("s_CSM_BP_BattlePass:OnClaimBattlePassRewardRsp, OnClaimBattlePassRewardDelegate Broadcast")
  self.OnClaimBattlePassRewardDelegate:ExecuteIfBind(ResultBody)
  self.OnClaimBattlePassRewardDelegate:UnBind()
end

function s_CSM_BP_BattlePass:GetBattlePassUpdateParam(BattlePassID)
  if not self.BattlePassData[BattlePassID] then
    _SP.Logger.LogWarn("s_CSM_BP_BattlePass:GetBattlePassUpdateParam BattlePassID:%q not found", BattlePassID)
    return nil
  end
  local bIsBattlePassLevelMax = false
  if self:GetBattlePassMaxLevel(BattlePassID) == self.BattlePassData[BattlePassID].Level then
    bIsBattlePassLevelMax = true
  end
  if not self.BattlePassData[BattlePassID].UpdateParam then
    self.BattlePassData[BattlePassID].UpdateParam = {
      ID = BattlePassID,
      PrevLevel = self.BattlePassData[BattlePassID].Level,
      PrevExp = self.BattlePassData[BattlePassID].LevelCurrentExp,
      NewLevel = self.BattlePassData[BattlePassID].Level,
      NewExp = self.BattlePassData[BattlePassID].LevelCurrentExp,
      GainedExp = 0,
      bIsBattlePassLevelMax = bIsBattlePassLevelMax
    }
  end
  return self.BattlePassData[BattlePassID].UpdateParam
end

function s_CSM_BP_BattlePass:GetBattlePassLevel(BattlePassID)
  if not self.BattlePassData[BattlePassID] then
    _SP.Logger.LogWarn("s_CSM_BP_BattlePass:GetBattlePassLevel BattlePassID:%q not found", BattlePassID)
    return 0
  end
  return self.BattlePassData[BattlePassID].Level
end

function s_CSM_BP_BattlePass:GetBattlePassLevelExp(BattlePassID)
  if not self.BattlePassData[BattlePassID] then
    _SP.Logger.LogWarn("s_CSM_BP_BattlePass:GetBattlePassLevelExp BattlePassID:%q not found", BattlePassID)
    return 0
  end
  if self:GetBattlePassMaxLevel(BattlePassID) == self.BattlePassData[BattlePassID].Level then
    return self.BattlePassData[BattlePassID].LevelTotalExp
  end
  return self.BattlePassData[BattlePassID].LevelCurrentExp
end

function s_CSM_BP_BattlePass:GetBattlePassLevelTotalExp(BattlePassID)
  if not self.BattlePassData[BattlePassID] then
    _SP.Logger.LogWarn("s_CSM_BP_BattlePass:GetBattlePassLevelTotalExp BattlePassID:%q not found", BattlePassID)
    return 0
  end
  return self.BattlePassData[BattlePassID].LevelTotalExp
end

function s_CSM_BP_BattlePass:GetBattlePassHasTotalExp(BattlePassID)
  if not self.BattlePassData[BattlePassID] then
    _SP.Logger.LogWarn("s_CSM_BP_BattlePass:GetBattlePassHasTotalExp BattlePassID:%q not found", BattlePassID)
    return 0
  end
  local TotalExp = 0
  for i = 0, self.BattlePassData[BattlePassID].Level - 1 do
    TotalExp = TotalExp + self:CalcBattlePassLevelTargetExp(BattlePassID, i)
  end
  TotalExp = TotalExp + self:GetBattlePassLevelExp(BattlePassID)
  return TotalExp
end

function s_CSM_BP_BattlePass:GetBattlePassClaimedRewardLevel(BattlePassID)
  if not self.BattlePassData[BattlePassID] then
    _SP.Logger.LogWarn("s_CSM_BP_BattlePass:GetBattlePassClaimedRewardLevel BattlePassID:%q not found", BattlePassID)
    return 0
  end
  return self.BattlePassData[BattlePassID].ClaimedRewardLevel
end

function s_CSM_BP_BattlePass:CalcBattlePassLevelTargetExp(BattlePassID, Level)
  local BattlePassTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BattlePassLevel)
  if not BattlePassTable then
    _SP.Logger.LogCfgError("P_BattlePassLevel", nil, nil, "s_CSM_BP_BattlePass:GetBattlePassLevelTotalExp P_BattlePassLevel not found")
    return 0
  end
  for _, v in pairs(BattlePassTable) do
    if v.BP == BattlePassID and v.Level - 1 == Level then
      return v.ExpNeed
    end
  end
  _SP.Logger.LogFormat("s_CSM_BP_BattlePass:GetBattlePassLevelTotalExp P_BattlePassLevel BattlePassID:%q, Level:%q not found, Regard as max level", BattlePassID, Level)
  return 0
end

function s_CSM_BP_BattlePass:GetBattlePassMaxLevel(BattlePassID)
  local BattlePassTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BattlePassLevel)
  if not BattlePassTable then
    _SP.Logger.LogCfgError("P_BattlePassLevel", nil, nil, "s_CSM_BP_BattlePass:GetBattlePassMaxLevel P_BattlePassLevel not found")
    return 0
  end
  local MaxLevel = 0
  for _, v in pairs(BattlePassTable) do
    if v.BP == BattlePassID and MaxLevel < (v.Level or 0) then
      MaxLevel = v.Level
    end
  end
  return MaxLevel
end

function s_CSM_BP_BattlePass:GetBattlePassMaxExp(BattlePassID)
  local BattlePassTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BattlePassLevel)
  if not BattlePassTable then
    _SP.Logger.LogCfgError("P_BattlePassLevel", nil, nil, "s_CSM_BP_BattlePass:GetBattlePassMaxExp P_BattlePassLevel not found")
    return 0
  end
  local MaxExp = 0
  for _, v in pairs(BattlePassTable) do
    if v.BP == BattlePassID then
      MaxExp = v.ExpNeed + MaxExp
    end
  end
  return MaxExp
end

return s_CSM_BP_BattlePass
