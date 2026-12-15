local s_BW_E_ExposeLimit = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_E_ExposeLimit:OnConstruct()
  self.ExposeMain = nil
  self.EnemyEncounter = nil
  self.ExposeLimitMap = {}
  self.Tbl_BattleFieldReward_P = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BattleFieldRewardTable)
  self.Tbl_BattleFieldRewardGroup_P = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BattleFieldRewardGroupTable)
end

function s_BW_E_ExposeLimit:OnInitialize()
  self.ExposeMain = self:GetSubModuleOtherSystem("Expose")
  self.EnemyEncounter = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
  if self.EnemyEncounter ~= nil then
    self.Delegate_OnBattleFieldEnd = self.EnemyEncounter:RegisterOnWorldBattleEnded(self, self.OnBattleFieldEnd)
  end
  self.PeriodicCountLimit = self:GetOtherSubModule("PeriodicCountLimit")
  if nil == self.PeriodicCountLimit then
    _SP.Logger.LogError("s_BW_E_ExposeLimit:OnInitialize: Sub module PeriodicCountLimit not found !")
  end
end

function s_BW_E_ExposeLimit:OnInitializeNetworkData(WaitingList)
end

function s_BW_E_ExposeLimit:OnUnInitialize()
  if self.EnemyEncounter then
    self.EnemyEncounter:UnRegisterOnWorldBattleEnded(self.Delegate_OnBattleFieldEnd)
    self.Delegate_OnBattleFieldEnd = nil
  end
  self.ExposeLimitMap = {}
  self.EnemyEncounter = nil
  self.ExposeMain = nil
end

function s_BW_E_ExposeLimit:IsExposeLimitDrop()
  local DropNumLeft, _ = self:GetCurExposeLimitInfo()
  return DropNumLeft > 0
end

function s_BW_E_ExposeLimit:GetCurExposeLimitInfo()
  local curObserverInfo = self.ExposeMain:GetCurrentObserveInfo()
  if not curObserverInfo then
    return 0, nil
  end
  if not curObserverInfo:IsMonsterNPC() then
    return 0, nil
  end
  local ret, leftNum, rewardItem = self:GetBattleFieldRewardInfo(curObserverInfo.EnterBattleID)
  if not ret then
    return 0, nil
  end
  return leftNum, rewardItem
end

function s_BW_E_ExposeLimit:GetBattleFieldRewardInfo(battleFiledID)
  if self.Tbl_BattleFieldReward_P[battleFiledID] == nil then
    return false, 0, {}
  end
  local rewardGroupID = self.Tbl_BattleFieldReward_P[battleFiledID].RewardGroupID
  if rewardGroupID < 1 then
    return false, 0, {}
  end
  local limitID = 0
  local maxLevelLimit = 0
  local rewardItemRawData = {}
  for _, row in pairs(self.Tbl_BattleFieldRewardGroup_P) do
    if row.RewardGroupID == rewardGroupID and _SP.NetWork:GetWorldLevelCur() >= row.WorldLevelLowerLimit and maxLevelLimit < row.WorldLevelLowerLimit then
      maxLevelLimit = row.WorldLevelLowerLimit
      limitID = row.RewardLimitID
      rewardItemRawData = _SP.UIManager.UIFunctionLibrary:GetDropRewardShow(row.DropID) or {}
    end
  end
  local rewardItemData = {}
  for _, data in pairs(rewardItemRawData) do
    local itemData = _SP.SPUtil.split(data, "=")
    rewardItemData[tonumber(itemData[1])] = tonumber(itemData[2])
  end
  local leftDropNum = 0
  if nil ~= self.PeriodicCountLimit then
    local limitCfg = self.PeriodicCountLimit:GetLimitGroupConfig(limitID, true)
    if nil ~= limitCfg and 0 == limitCfg.RewardLimit then
      leftDropNum = math.huge
    else
      leftDropNum = self.PeriodicCountLimit:GetRemainCount(limitID)
    end
  end
  return true, leftDropNum, rewardItemData
end

function s_BW_E_ExposeLimit:OnBattleFieldEnd(BattleType, ClientBattleResult, BattleInfo)
  if BattleType ~= _SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_PATROL or nil == BattleInfo then
    return
  end
  local ret, leftNum, rewardItem = self:GetBattleFieldRewardInfo(BattleInfo.battle_field_id)
  if not ret then
    return
  end
  if leftNum <= 0 then
    local Popup = self:GetOtherSubModule("Popup")
    if Popup then
      Popup:ShowToastWidgetByID(1810410001)
    end
  end
end

return s_BW_E_ExposeLimit
