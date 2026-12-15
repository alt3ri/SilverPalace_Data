local s_UINT_FNW_Achievement = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_UINT_FNW_Achievement:OnConstruct()
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_ACHIEVEMENT_QUERY.cmd, self, self.FakeResponse_Query)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_ACHIEVEMENT_CLAIM_REWARD.cmd, self, self.FakeResponse_ClaimReward)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_ACHIEVEMENT_COMPLETE_NOTIFY.cmd, self, self.FakeResponse_CompleteNotify)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_ACHIEVEMENT_QUERY.cmd, _SP.MsgInfo.MsgType.SC_ACHIEVEMENT_QUERY.cmd)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_ACHIEVEMENT_CLAIM_REWARD.cmd, _SP.MsgInfo.MsgType.SC_ACHIEVEMENT_CLAIM_REWARD.cmd)
end

function s_UINT_FNW_Achievement:OnInitialize()
  self.PreciousAwardFNW = self.ParentSubModule:GetSubModuleSystem("PreciousAward")
  if self.PreciousAwardFNW == nil then
    _SP.Logger.LogError("s_UINT_FNW_Achievement:OnInitialize PreciousAward FNW not found")
  end
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil ~= PlayerDetailDataModule then
    self.ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  end
  self._AchievementList = {}
  self._AchievementGroupList = {}
  self._AchievementDataById = {}
  self._AchievementGroupDataById = {}
  self._AchievementNeedCountById = {}
  self._AchievementGroupIdById = {}
  self._AchievementConfigById = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AchievementTable)
  self._AchievementGroupConfigById = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AchievementGroupTable)
  if nil == self._AchievementConfigById then
    _SP.Logger.LogCfgError("P_AchievementTable", nil, nil, "s_UINT_FNW_Achievement:OnInitialize P_AchievementTable not found")
    return
  end
  if nil == self._AchievementGroupConfigById then
    _SP.Logger.LogCfgError("P_AchievementGroupTable", nil, nil, "s_UINT_FNW_Achievement:OnInitialize P_AchievementGroupTable not found")
    return
  end
  self:_BuildInitialState()
end

function s_UINT_FNW_Achievement:OnUnInitialize()
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_ACHIEVEMENT_QUERY.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_ACHIEVEMENT_CLAIM_REWARD.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_ACHIEVEMENT_COMPLETE_NOTIFY.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_ACHIEVEMENT_QUERY.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_ACHIEVEMENT_CLAIM_REWARD.cmd)
end

function s_UINT_FNW_Achievement:FakeResponse_Query(lua_obj, callback, body)
  _SP.Logger.Log("s_UINT_FNW_Achievement:FakeResponse_Query")
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    data = {
      achievement_list = self._AchievementList,
      achievement_group_list = self._AchievementGroupList
    }
  })
end

function s_UINT_FNW_Achievement:FakeResponse_ClaimReward(lua_obj, callback, body)
  _SP.Logger.Log("s_UINT_FNW_Achievement:FakeResponse_ClaimReward")
  if nil == body or nil ~= body.all_achievement_ids and type(body.all_achievement_ids) ~= "table" or nil ~= body.all_achievement_group_ids and "table" ~= type(body.all_achievement_group_ids) then
    _SP.Logger.LogWarn("s_UINT_FNW_Achievement:FakeResponse_ClaimReward invalid body")
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local ClaimedAchievementIds = {}
  local ClaimedGroupIds = {}
  local RewardCounts = {}
  local SeenAchievementIds = {}
  local SeenGroupIds = {}
  for _, AchievementId in ipairs(body.all_achievement_ids or {}) do
    local AchievementData = self._AchievementDataById[AchievementId]
    local AchievementConfig = self._AchievementConfigById[AchievementId]
    if true ~= SeenAchievementIds[AchievementId] and self:_CanClaim(AchievementData, AchievementConfig) then
      SeenAchievementIds[AchievementId] = true
      ClaimedAchievementIds[#ClaimedAchievementIds + 1] = AchievementId
      self:_AppendRewardCounts(AchievementConfig.Reward, RewardCounts)
    end
  end
  for _, GroupId in ipairs(body.all_achievement_group_ids or {}) do
    local GroupData = self._AchievementGroupDataById[GroupId]
    local GroupConfig = self._AchievementGroupConfigById[GroupId]
    if true ~= SeenGroupIds[GroupId] and self:_CanClaim(GroupData, GroupConfig) then
      SeenGroupIds[GroupId] = true
      ClaimedGroupIds[#ClaimedGroupIds + 1] = GroupId
      self:_AppendRewardCounts(GroupConfig.Reward, RewardCounts)
    end
  end
  self:_NotifyRewards(RewardCounts)
  for _, AchievementId in ipairs(ClaimedAchievementIds) do
    self._AchievementDataById[AchievementId].is_rewarded = true
  end
  for _, GroupId in ipairs(ClaimedGroupIds) do
    self._AchievementGroupDataById[GroupId].is_rewarded = true
  end
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    all_achievement_ids = ClaimedAchievementIds,
    all_achievement_group_ids = ClaimedGroupIds
  })
end

function s_UINT_FNW_Achievement:FakeResponse_CompleteNotify(lua_obj, callback, body)
  local AchievementId = body and body.achievement_id
  local Msg = self:_BuildCompleteNotify(AchievementId)
  if nil == Msg then
    _SP.Logger.LogWarn("s_UINT_FNW_Achievement:FakeResponse_CompleteNotify invalid achievement_id")
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  self.ParentSubModule:Call(lua_obj, callback, Msg)
end

function s_UINT_FNW_Achievement:NotifyAchievementComplete(AchievementId)
  local Msg = self:_BuildCompleteNotify(AchievementId)
  if nil == Msg then
    _SP.Logger.LogWarn("s_UINT_FNW_Achievement:NotifyAchievementComplete achievement not found id=%s", tostring(AchievementId))
    return false
  end
  self.ParentSubModule:NotifyPak(_SP.MsgInfo.MsgType.SC_ACHIEVEMENT_COMPLETE_NOTIFY, Msg)
  return true
end

function s_UINT_FNW_Achievement:_BuildInitialState()
  local FinishTimeMs = math.floor(_SP.GameTimeClockSystem:GetCurrentTimeInZone() * 1000)
  for _, GroupConfig in pairs(self._AchievementGroupConfigById) do
    local Mode = GroupConfig.ID % 3
    local IsFinished = 1 ~= Mode
    local GroupData = {
      achievement_group_id = GroupConfig.ID,
      finish_time = IsFinished and FinishTimeMs or 0,
      is_rewarded = IsFinished and 2 == Mode
    }
    self._AchievementGroupList[#self._AchievementGroupList + 1] = GroupData
    self._AchievementGroupDataById[GroupConfig.ID] = GroupData
  end
  for _, AchievementConfig in pairs(self._AchievementConfigById) do
    local NeedCount = math.max(1, tonumber(AchievementConfig.NeedCount) or 1)
    local ModeSeed = AchievementConfig.GroupID or AchievementConfig.ID
    local Mode = ModeSeed % 3
    local IsFinished = 1 ~= Mode
    local AchievementData = {
      achievement_id = AchievementConfig.ID,
      progress = IsFinished and NeedCount or math.floor(NeedCount / 2),
      finish_time = IsFinished and FinishTimeMs or 0,
      is_rewarded = IsFinished and 2 == Mode
    }
    self._AchievementList[#self._AchievementList + 1] = AchievementData
    self._AchievementDataById[AchievementConfig.ID] = AchievementData
    self._AchievementNeedCountById[AchievementConfig.ID] = NeedCount
    if AchievementConfig.GroupID ~= nil then
      self._AchievementGroupIdById[AchievementConfig.ID] = AchievementConfig.GroupID
      if self._AchievementGroupDataById[AchievementConfig.GroupID] == nil then
        _SP.Logger.LogWarn("s_UINT_FNW_Achievement:_BuildInitialState group not found achievement_id=%s group_id=%s", tostring(AchievementConfig.ID), tostring(AchievementConfig.GroupID))
      end
    end
  end
end

function s_UINT_FNW_Achievement:_CanClaim(StateData, ConfigData)
  return nil ~= StateData and StateData.finish_time > 0 and StateData.is_rewarded ~= true and nil ~= ConfigData and type(ConfigData.Reward) == "table" and #ConfigData.Reward > 0
end

function s_UINT_FNW_Achievement:_AppendRewardCounts(RewardConfig, RewardCounts)
  for _, RewardText in ipairs(RewardConfig) do
    if type(RewardText) == "string" then
      local Parts = _SP.SPUtil.split(RewardText, "=")
      if type(Parts) ~= "table" or #Parts < 2 then
        _SP.Logger.LogWarn("s_UINT_FNW_Achievement:_AppendRewardCounts invalid reward format=%s, expected ItemId=Count", RewardText)
      else
        local ItemId = tonumber(Parts[1])
        local ItemCount = tonumber(Parts[2])
        if nil ~= ItemId and ItemId > 0 and nil ~= ItemCount and ItemCount > 0 then
          RewardCounts[ItemId] = (RewardCounts[ItemId] or 0) + ItemCount
        else
          _SP.Logger.LogWarn("s_UINT_FNW_Achievement:_AppendRewardCounts invalid reward value=%s", RewardText)
        end
      end
    end
  end
end

function s_UINT_FNW_Achievement:_NotifyRewards(RewardCounts)
  if self.PreciousAwardFNW == nil then
    return
  end
  local AwardItems = {}
  local HighValueItems = {}
  local ItemType = _SP.DataManager.DataEnumTypeConfig.ItemType
  local ItemRare = _SP.DataManager.DataEnumTypeConfig.ItemRare
  for ItemId, ItemCount in pairs(RewardCounts) do
    local Award = self.PreciousAwardFNW:BuildPreciousAward(ItemId, false, {}, {})
    Award.item_count = ItemCount
    AwardItems[#AwardItems + 1] = Award
    local ItemConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, ItemId)
    local ItemTypeValue = self.ItemTableReader and self.ItemTableReader:GetItemTypeByItemID(ItemId) or 0
    if nil ~= ItemConfig then
      if ItemTypeValue == ItemType.CharacterCard then
        HighValueItems[#HighValueItems + 1] = Award
      elseif ItemTypeValue == ItemType.Motive and nil ~= ItemConfig.Rare and ItemConfig.Rare >= ItemRare.Purple then
        HighValueItems[#HighValueItems + 1] = Award
      end
    end
  end
  if 0 == #AwardItems then
    return
  end
  local Reason = _SP.MsgEnum.EnmItemReason.ENM_ITEM_CHANGE_ACHIEVEMENT
  if #HighValueItems > 0 then
    self.PreciousAwardFNW:NotifyPreciousAward(HighValueItems, Reason)
  end
  self.PreciousAwardFNW:NotifyDefaultAward({
    result = 0,
    items = AwardItems,
    type = _SP.MsgEnum.EnmAwardShowType.ENM_AST_SCREEN,
    source = Reason
  }, Reason)
end

function s_UINT_FNW_Achievement:_BuildCompleteNotify(AchievementId)
  local AchievementData = AchievementId and self._AchievementDataById[AchievementId] or nil
  if nil == AchievementData then
    return nil
  end
  local FinishTimeMs = math.floor(_SP.GameTimeClockSystem:GetCurrentTimeInZone() * 1000)
  local Progress = self._AchievementNeedCountById[AchievementId] or AchievementData.progress
  AchievementData.progress = Progress
  AchievementData.finish_time = FinishTimeMs
  AchievementData.is_rewarded = false
  self:_RefreshGroupCompletion(self._AchievementGroupIdById[AchievementId], FinishTimeMs)
  return {
    achievement_id = AchievementId,
    progress = Progress,
    finish_time = FinishTimeMs
  }
end

function s_UINT_FNW_Achievement:_RefreshGroupCompletion(GroupId, FinishTimeMs)
  local GroupData = GroupId and self._AchievementGroupDataById[GroupId] or nil
  if nil == GroupData then
    return
  end
  local HasAchievement = false
  local IsComplete = true
  for AchievementId, AchievementGroupId in pairs(self._AchievementGroupIdById) do
    if AchievementGroupId == GroupId then
      HasAchievement = true
      local AchievementData = self._AchievementDataById[AchievementId]
      if nil == AchievementData or AchievementData.finish_time <= 0 then
        IsComplete = false
        break
      end
    end
  end
  if HasAchievement and IsComplete then
    GroupData.finish_time = FinishTimeMs
    GroupData.is_rewarded = false
  end
end

return s_UINT_FNW_Achievement
