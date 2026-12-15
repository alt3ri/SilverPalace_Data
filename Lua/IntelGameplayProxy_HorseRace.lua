local IntelGameplayProxy_HorseRace = _SP.MakeClass("Module/CommonSubModule/SubModule_IntelCenter_SettlementUI/GameplayProxy/IntelGameplayProxyBase")

function IntelGameplayProxy_HorseRace:OnConstruct(settlement_flow, active_params)
  IntelGameplayProxy_HorseRace.Super.OnConstruct(self, settlement_flow, active_params)
  self._replay_award_list = {}
  self._is_replaying = false
  self._step_list = {}
  local step_config = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_HorseRaceConfig, "SettlementSteps")
  if type(step_config) ~= "string" or "" == step_config then
    settlement_flow:ReportConfigurationError("C_HorseRaceConfig SettlementSteps is missing", false)
    return
  end
  for step_id_string in string.gmatch(step_config, "([^#]+)") do
    local step_id = math.tointeger(step_id_string)
    if nil == step_id then
      settlement_flow:ReportConfigurationError(string.format("C_HorseRaceConfig SettlementSteps contains invalid ID: %s", tostring(step_id_string)), false)
      return
    end
    local step = settlement_flow:CreateCommonStep(step_id)
    if nil == step then
      return
    end
    self._step_list[#self._step_list + 1] = step
  end
  if #self._step_list < 1 then
    settlement_flow:ReportConfigurationError("C_HorseRaceConfig SettlementSteps is empty", true)
  end
end

function IntelGameplayProxy_HorseRace:GetSubModules()
  return {
    "HorseRaceSettlementUI"
  }
end

function IntelGameplayProxy_HorseRace:GetStep(index, previous_step)
  return self._step_list[index]
end

function IntelGameplayProxy_HorseRace:IsComplete()
  return true
end

function IntelGameplayProxy_HorseRace:_GetHorseRaceModule()
  return self:GetOtherSubModule("HorseRaceGameplay")
end

function IntelGameplayProxy_HorseRace:_GetHorseRaceHudSystem()
  local module = self:GetOtherSubModule("HorseRaceHudSystem")
  return nil ~= module and module:GetSubModuleSystem("HorseRaceHudSystem") or nil
end

function IntelGameplayProxy_HorseRace:GetCurCostTime()
  local module = self:_GetHorseRaceModule()
  return nil ~= module and module:GetCurProcessTime() or 0
end

function IntelGameplayProxy_HorseRace:GetLastBestCostTime()
  local module = self:_GetHorseRaceModule()
  return nil ~= module and module:GetLastPersonalBest() or 0
end

function IntelGameplayProxy_HorseRace:IsNewRecord()
  local previous_best = self:GetLastBestCostTime()
  return previous_best <= 0 or previous_best > self:GetCurCostTime()
end

function IntelGameplayProxy_HorseRace:GetCurRankInfoList()
  local result = {}
  local hud_system = self:_GetHorseRaceHudSystem()
  if nil == hud_system then
    return result
  end
  local rank_list = hud_system:GetAllRank()
  for rank, participant_id in pairs(rank_list) do
    local participant_info = hud_system:GetParticipantInfoByID(participant_id)
    if nil ~= participant_info then
      result[rank] = {
        bCurrentPlayer = participant_info.bCurrentPlayer,
        Name = participant_info.Name,
        FinishTime = nil ~= participant_info.FinishTime and participant_info.FinishTime * 1000 or nil
      }
    end
  end
  return result
end

function IntelGameplayProxy_HorseRace:HasFirstClearReward()
  local module = self:_GetHorseRaceModule()
  local reward_msg = nil ~= module and module:GetGameRewardMsg() or nil
  return nil ~= reward_msg and type(reward_msg.items) == "table" and #reward_msg.items > 0
end

function IntelGameplayProxy_HorseRace:GetReplayAwardMinCount()
  return 1
end

function IntelGameplayProxy_HorseRace:GetReplayAwardMaxCount()
  return 1
end

function IntelGameplayProxy_HorseRace:GetReplayAwardCountBgIndex()
  return 1
end

function IntelGameplayProxy_HorseRace:_GetTrackConfig()
  local module = self:_GetHorseRaceModule()
  local track_id = nil ~= module and module:GetTrackID() or nil
  if nil == track_id then
    return nil
  end
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HorseRaceTrack, track_id)
end

function IntelGameplayProxy_HorseRace:GetReplayAwardCostNum()
  local row = self:_GetTrackConfig()
  return nil ~= row and tonumber(row.ReplayRiskCost) or 0
end

function IntelGameplayProxy_HorseRace:GetReplayAwardPreviewList()
  local row = self:_GetTrackConfig()
  return self:_ParseConfiguredRewardList(nil ~= row and row.ReplayReward or nil)
end

function IntelGameplayProxy_HorseRace:_ParseConfiguredRewardList(raw)
  local result = {}
  local segment_list = {}
  if type(raw) == "table" then
    segment_list = raw
  elseif type(raw) == "string" then
    for segment in string.gmatch(raw, "([^#]+)") do
      segment_list[#segment_list + 1] = segment
    end
  end
  for _, segment in ipairs(segment_list) do
    if type(segment) == "string" then
      local item_id, num = string.match(segment, "([^=]+)=([^=]+)")
      if tonumber(item_id) ~= nil and tonumber(num) ~= nil then
        result[#result + 1] = {
          ItemID = tonumber(item_id),
          Num = tonumber(num)
        }
      end
    end
  end
  return result
end

function IntelGameplayProxy_HorseRace:ClaimReplayAward(count, callback)
  local module = self:_GetHorseRaceModule()
  if nil == module then
    _SP.Logger.LogError("[HorseRaceSettlementProxy] HorseRaceGameplay module not found")
    callback(-1)
    return false
  end
  return module:ClaimReplayAward(count, function(result_code, replay_rewards)
    if 0 == result_code then
      self._replay_award_list = replay_rewards or {}
    end
    callback(result_code)
  end)
end

function IntelGameplayProxy_HorseRace:GetSettlementRewardList()
  local result = {}
  local badge_type = self._settlement_flow.ParentSubModule.SubModuleConfig.SettlementRewardBadgeType
  local module = self:_GetHorseRaceModule()
  local reward_msg = nil ~= module and module:GetGameRewardMsg() or nil
  for _, reward in ipairs(nil ~= reward_msg and reward_msg.items or {}) do
    result[#result + 1] = {
      ItemID = reward.item_id,
      Num = reward.count,
      BadgeType = badge_type.FirstClear
    }
  end
  for _, reward in ipairs(self._replay_award_list) do
    result[#result + 1] = {
      ItemID = reward.item_id,
      Num = reward.count,
      BadgeType = badge_type.None
    }
  end
  return result
end

function IntelGameplayProxy_HorseRace:GetSettlementButtonVisible(step, button_name)
  local step_index = step:GetIndex()
  if 2 == step_index then
    if "Dark_1" == button_name or "Light_1" == button_name then
      return true
    end
    if "Dark_2" == button_name then
      return not self:HasFirstClearReward()
    end
  elseif 3 == step_index then
    return "Dark_1" == button_name or "Dark_2" == button_name
  end
  return nil
end

function IntelGameplayProxy_HorseRace:GetSettlementButtonText(step, button_name)
  local step_index = step:GetIndex()
  if 2 == step_index then
    if "Dark_1" == button_name then
      return self._settlement_flow:GetLocID(self:HasFirstClearReward() and "BtnLeft_Skip" or "BtnRight_Exit")
    end
    if "Dark_2" == button_name then
      return self._settlement_flow:GetLocID("BtnLeft_Restart")
    end
  elseif 3 == step_index then
    if "Dark_1" == button_name then
      return self._settlement_flow:GetLocID("BtnRight_Exit")
    end
    if "Dark_2" == button_name then
      return self._settlement_flow:GetLocID("BtnLeft_Restart")
    end
  end
  return nil
end

function IntelGameplayProxy_HorseRace:OnSettlementButtonClicked(step, button_name)
  local step_index = step:GetIndex()
  if 2 == step_index then
    if "Dark_1" == button_name then
      if self:HasFirstClearReward() then
        self:GotoNextStep()
      else
        self:ExitSettlementFlow()
      end
      return true
    end
    if "Dark_2" == button_name then
      self:Replay()
      self:ExitSettlementFlow()
      return true
    end
  elseif 3 == step_index then
    if "Dark_1" == button_name then
      self:ExitSettlementFlow()
      return true
    end
    if "Dark_2" == button_name then
      self:Replay()
      self:ExitSettlementFlow()
      return true
    end
  end
  return false
end

function IntelGameplayProxy_HorseRace:Replay()
  self._is_replaying = true
  local module = self:_GetHorseRaceModule()
  if nil ~= module then
    module:RestartRace()
  end
end

function IntelGameplayProxy_HorseRace:OnSettlementFinished()
  if self._is_replaying then
    return
  end
  local module = self:_GetHorseRaceModule()
  if nil ~= module then
    module:ExitGame()
  end
end

return IntelGameplayProxy_HorseRace
