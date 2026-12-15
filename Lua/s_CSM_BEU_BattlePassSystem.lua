local s_CSM_BEU_BattlePassSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_BEU_BattlePassSystem:OnConstruct(waitingList)
  self.AudioIdTab = {0}
  for _, audioId in pairs(self.AudioIdTab) do
    if audioId and audioId > 0 then
      _SP.AudioUtil.LoadAudioEventAssetAsync(audioId)
    end
  end
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetDisConnectedEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.OnDisConnected)
  self._DataUpdateDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._bRequestPending = false
end

function s_CSM_BEU_BattlePassSystem:OnInitialize(waitingList)
  self:_InitConst()
  self:_InitBPDataSubscription()
  self:UpdateBPData()
end

function s_CSM_BEU_BattlePassSystem:OnUnInitialize()
  if self.BattlePassModule and self._BPDataBindID then
    self.BattlePassModule:UnregisterBattlePassDataUpdate(self._BPDataBindID)
    self._BPDataBindID = nil
  end
  if self._DataUpdateDelegate then
    self._DataUpdateDelegate = nil
  end
  for _, audioId in pairs(self.AudioIdTab) do
    if audioId and audioId > 0 then
      _SP.AudioUtil.ReleaseAudioEventAsset(audioId)
    end
  end
  if self.NetDisConnectedEventID then
    _SP.NetWork:UnRegisterNetHandler(self.NetDisConnectedEventID)
    self.NetDisConnectedEventID = nil
  end
  self._BPData = nil
end

function s_CSM_BEU_BattlePassSystem:OnDisConnected()
  _SP.Logger.Log("s_CSM_BEU_BattlePassSystem:OnDisConnected")
  local entranceSystem = self:GetSubModuleOtherSystem("BalatroEntranceUI")
  if entranceSystem and entranceSystem.TryExitSystem then
    entranceSystem:TryExitSystem()
  end
end

function s_CSM_BEU_BattlePassSystem:OnSwitchToBattlePass(Params)
  self:UpdateBPData()
  self.UIPanelLua = self.ViewModel:GetWidgetLuaObject("UMG_Balatro_BattlePass_Main")
  if self.UIPanelLua then
    self.UIPanelLua:OpenSelfWidget(Params)
  end
end

function s_CSM_BEU_BattlePassSystem:_InitConst()
  local rawVal = self:_GetBalatroConstByKey("BattlePassId")
  local numVal = tonumber(rawVal)
  self._BattlePassID = numVal and math.floor(numVal) or 1002
  if 0 == self._BattlePassID then
    _SP.Logger.LogWarn("s_CSM_BEU_BattlePassSystem:_InitConst P_BalatroConst[Key=BattlePassId] \230\156\170\233\133\141\231\189\174\239\188\140\229\155\158\233\128\128\229\136\176 1002")
    self._BattlePassID = 1002
  end
end

function s_CSM_BEU_BattlePassSystem:_GetBalatroConstByKey(key)
  local constTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BalatroConst)
  if nil == constTable then
    _SP.Logger.LogCfgError("P_BalatroConst", nil, nil, "s_CSM_BEU_BattlePassSystem:_GetBalatroConstByKey P_BalatroConst table not loaded")
    return nil
  end
  for _, row in pairs(constTable) do
    if row.Key == key then
      return row.Value
    end
  end
  return nil
end

function s_CSM_BEU_BattlePassSystem:_InitBPDataSubscription()
  self.BattlePassModule = self:GetOtherSubModule("BattlePass")
  if self.BattlePassModule then
    self._BPDataBindID = self.BattlePassModule:RegisterBattlePassDataUpdate(self, self.RefreshList)
  else
    _SP.Logger.LogWarn("s_CSM_BEU_BattlePassSystem:_InitBPDataSubscription BattlePassModule is nil")
  end
end

function s_CSM_BEU_BattlePassSystem:RegisterDataUpdateDelegate(luaObject, callback)
  if self._DataUpdateDelegate == nil then
    return -1
  end
  return self._DataUpdateDelegate:Register(luaObject, callback)
end

function s_CSM_BEU_BattlePassSystem:UnregisterDataUpdateDelegate(bindID)
  if self._DataUpdateDelegate ~= nil and bindID then
    self._DataUpdateDelegate:UnRegister(bindID)
  end
end

function s_CSM_BEU_BattlePassSystem:UpdateBPData()
  if not self.BattlePassModule then
    _SP.Logger.LogVerbose("s_CSM_BEU_BattlePassSystem:UpdateBPData BattlePassModule nil, skip")
    self._BPData = self:_BuildEmptyBPData()
    return
  end
  local NowExp = self.BattlePassModule:GetBattlePassLevelExp(self._BattlePassID) or 0
  local TotalExp = self.BattlePassModule:GetBattlePassLevelTotalExp(self._BattlePassID) or 0
  local NowLevel = self.BattlePassModule:GetBattlePassLevel(self._BattlePassID) or 0
  local ClaimedLevel = self.BattlePassModule:GetBattlePassClaimedRewardLevel(self._BattlePassID) or 0
  local MaxLevel = self.BattlePassModule:GetBattlePassMaxLevel(self._BattlePassID) or 0
  local LevelRows = {}
  local BattlePassLevelTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BattlePassLevel)
  if BattlePassLevelTable then
    local rawRows = {}
    for _, row in pairs(BattlePassLevelTable) do
      if row.BP == self._BattlePassID then
        rawRows[#rawRows + 1] = row
      end
    end
    table.sort(rawRows, function(a, b)
      return (a.Level or 0) < (b.Level or 0)
    end)
    for i, row in ipairs(rawRows) do
      local rewardItems = {}
      for _, awardEntry in ipairs(row.Award or {}) do
        local ItemID, ItemNum
        if type(awardEntry) == "string" then
          local parts = _SP.SPUtil.split(awardEntry, "=")
          ItemID = tonumber(parts[1])
          ItemNum = tonumber(parts[2])
        elseif "table" == type(awardEntry) then
          ItemID = tonumber(awardEntry.ItemID or awardEntry.Id or awardEntry.id)
          ItemNum = tonumber(awardEntry.Num or awardEntry.ItemNum or awardEntry.num)
        end
        if ItemID and ItemNum then
          rewardItems[#rewardItems + 1] = {ItemID = ItemID, Num = ItemNum}
        end
      end
      if 0 == #rewardItems then
        _SP.Logger.LogWarn(string.format("s_CSM_BEU_BattlePassSystem:UpdateBPData BP=%s Lv=%s Award \233\133\141\231\189\174\228\184\186\231\169\186", tostring(self._BattlePassID), tostring(row.Level)))
      end
      LevelRows[i] = {
        Level = row.Level or i,
        RewardItems = rewardItems
      }
    end
  else
    _SP.Logger.LogWarn("s_CSM_BEU_BattlePassSystem:UpdateBPData P_BattlePassLevel not found")
  end
  self._BPData = {
    NowLevel = NowLevel,
    NowExp = NowExp,
    TotalExp = TotalExp,
    ClaimedLevel = ClaimedLevel,
    MaxLevel = MaxLevel,
    bIsMaxLevel = MaxLevel > 0 and NowLevel >= MaxLevel,
    LevelRows = LevelRows
  }
end

function s_CSM_BEU_BattlePassSystem:_BuildEmptyBPData()
  return {
    NowLevel = 0,
    NowExp = 0,
    TotalExp = 0,
    ClaimedLevel = 0,
    MaxLevel = 0,
    bIsMaxLevel = false,
    LevelRows = {}
  }
end

function s_CSM_BEU_BattlePassSystem:GetBPData()
  return self._BPData
end

function s_CSM_BEU_BattlePassSystem:GetBattlePassID()
  return self._BattlePassID
end

function s_CSM_BEU_BattlePassSystem:RefreshList(UpdateParam)
  self:UpdateBPData()
  if self._DataUpdateDelegate then
    self._DataUpdateDelegate:Broadcast(UpdateParam)
  end
end

function s_CSM_BEU_BattlePassSystem:RequestReward(level)
  if not self.BattlePassModule then
    _SP.Logger.LogWarn("s_CSM_BEU_BattlePassSystem:RequestReward BattlePassModule nil")
    return
  end
  if self._bRequestPending then
    _SP.Logger.LogWarn(string.format("s_CSM_BEU_BattlePassSystem:RequestReward already pending, ignoring duplicate request (level=%s)", tostring(level)))
    return
  end
  self._bRequestPending = true
  self.BattlePassModule:RequestClaimBattlePassReward(self._BattlePassID, self, self.RequestRewardCallBack)
end

function s_CSM_BEU_BattlePassSystem:RequestRewardCallBack(Params)
  self._bRequestPending = false
  local RewardTbl = {}
  for _, v in pairs(Params and Params.RewardList or {}) do
    RewardTbl[#RewardTbl + 1] = {
      id = v.item_id,
      num = v.item_num
    }
  end
  local SystemFunctionController = self:GetOtherSubModule("SystemFunctionController")
  if nil ~= SystemFunctionController and #RewardTbl > 0 then
    SystemFunctionController:SwitchGroupBySystemLogic("ObtainItemsPopup", RewardTbl, "ObtainItemsUI", {
      DependentGroups = {
        "BalatroEntranceUI"
      }
    })
  end
end

function s_CSM_BEU_BattlePassSystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_BEU_BattlePassSystem:OnActive()
end

function s_CSM_BEU_BattlePassSystem:OnClear(waitingList)
end

return s_CSM_BEU_BattlePassSystem
