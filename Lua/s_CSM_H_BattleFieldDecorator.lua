local s_CSM_H_BattleFieldDecorator = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_H_BattleFieldDecorator:OnConstruct()
  self._hunt_target_affix_cache = {}
  self._hunt_target_followers_cache = {}
  self.SystemName = "Hunt"
end

function s_CSM_H_BattleFieldDecorator:OnInitialize()
end

function s_CSM_H_BattleFieldDecorator:OnUnInitialize()
end

function s_CSM_H_BattleFieldDecorator:RemoveBossAffixAndFollowers(Hunt_ID)
  local HuntCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntUITable, Hunt_ID)
  if not HuntCfg then
    _SP.Logger.LogCfgError("C_HuntUITable", Hunt_ID, nil, "[HuntBattleFieldDecorator] RemoveBossAffixAndFollowers - \230\151\160\230\179\149\230\137\190\229\136\176Hunt\233\133\141\231\189\174\239\188\140Hunt_ID: %s", Hunt_ID)
    return
  end
  local BattlefieldID = HuntCfg.BossBattleFieldID
  if not BattlefieldID or 0 == BattlefieldID then
    _SP.Logger.LogError("[HuntBattleFieldDecorator] RemoveBossAffixAndFollowers - \230\151\160\230\149\136\231\154\132BossBattleFieldID\239\188\140Hunt_ID: %s, BossBattleFieldID: %s", Hunt_ID, BattlefieldID)
    return
  end
  self._hunt_target_affix_cache[BattlefieldID] = nil
  self._hunt_target_followers_cache[BattlefieldID] = nil
  local _battlefield_module = self:GetOtherSubModule("FieldEffectCollector")
  if _battlefield_module then
    _battlefield_module:ClearBattleFieldAffix(BattlefieldID, self.SystemName)
    _battlefield_module:ClearExtraBattleMonster(BattlefieldID, self.SystemName)
  end
end

function s_CSM_H_BattleFieldDecorator:InitBossAffixAndFollowers(Hunt_ID)
  local HuntCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntUITable, Hunt_ID)
  if not HuntCfg then
    _SP.Logger.LogCfgError("C_HuntUITable", Hunt_ID, nil, "[HuntBattleFieldDecorator] InitBossAffixAndFollowers - \230\151\160\230\179\149\230\137\190\229\136\176Hunt\233\133\141\231\189\174\239\188\140Hunt_ID: %s", Hunt_ID)
    return
  end
  local BattlefieldID = HuntCfg.BossBattleFieldID
  if not BattlefieldID or 0 == BattlefieldID then
    _SP.Logger.LogError("[HuntBattleFieldDecorator] InitBossAffixAndFollowers - \230\151\160\230\149\136\231\154\132BossBattleFieldID\239\188\140Hunt_ID: %s, BossBattleFieldID: %s", Hunt_ID, BattlefieldID)
    return
  end
  local EffectGroupCfg = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HuntEffectGroupTable)
  local AffixList = {}
  for _, effect in pairs(EffectGroupCfg or {}) do
    if effect.EffectGroupID == HuntCfg.EffectGroupID then
      AffixList[effect.ID] = effect.BattleFieldAffixList
      for _, affix_id in pairs(effect.BattleFieldAffixList or {}) do
        local _battlefield_module = self:GetOtherSubModule("FieldEffectCollector")
        if _battlefield_module then
          _battlefield_module:AddBattleFieldAffix(BattlefieldID, affix_id, self.SystemName)
        end
      end
    end
  end
  self._hunt_target_affix_cache[BattlefieldID] = AffixList
  local FollowerGroupCfg = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HuntFollowerGroupTable)
  local FollowerList = {}
  for _, follower in pairs(FollowerGroupCfg or {}) do
    if follower.NodeFollowGroup == HuntCfg.FollowGroupID then
      for _, follerCfg in pairs(follower.PositionTag or {}) do
        local position_tag = _SP.SPUtil.split(follerCfg, "=")
        if position_tag and 2 == #position_tag then
          FollowerList[follower.ID] = FollowerList[follower.ID] or {}
          table.insert(FollowerList[follower.ID], position_tag)
          local _battlefield_module = self:GetOtherSubModule("FieldEffectCollector")
          if _battlefield_module then
            _battlefield_module:AddExtraBattleMonster(BattlefieldID, position_tag[1], position_tag[2], self.SystemName)
          end
        end
      end
    end
  end
  self._hunt_target_followers_cache[BattlefieldID] = FollowerList
end

function s_CSM_H_BattleFieldDecorator:GetAffixesForBattleField(BattleFieldID)
  return self._hunt_target_affix_cache[BattleFieldID] or {}
end

function s_CSM_H_BattleFieldDecorator:GetFollowersForBattleField(BattleFieldID)
  return self._hunt_target_followers_cache[BattleFieldID] or {}
end

function s_CSM_H_BattleFieldDecorator:RemoveFollower(BattlefieldID, FlollowerID)
  local followers = self._hunt_target_followers_cache[BattlefieldID]
  if followers and followers[FlollowerID] then
    local position_tags = followers[FlollowerID]
    for _, position_tag in pairs(position_tags) do
      if position_tag and 2 == #position_tag then
        local _battlefield_module = self:GetOtherSubModule("FieldEffectCollector")
        if _battlefield_module then
          _battlefield_module:RemoveExtraBattleMonster(BattlefieldID, position_tag[1], self.SystemName)
        end
      end
    end
    followers[FlollowerID] = nil
  else
    _SP.Logger.LogWarn("[HuntBattleFieldDecorator] RemoveFollower - \230\156\170\230\137\190\229\136\176\229\175\185\229\186\148\231\154\132FollowerID\239\188\140\230\151\160\230\179\149\231\167\187\233\153\164\239\188\140BattlefieldID: %s, FollowerID: %s", BattlefieldID, FlollowerID)
  end
end

function s_CSM_H_BattleFieldDecorator:RemoveAffix(BattlefieldID, AffixID)
  local affixes = self._hunt_target_affix_cache[BattlefieldID]
  if affixes and affixes[AffixID] then
    local affix_list = affixes[AffixID]
    for _, affix_id in pairs(affix_list or {}) do
      local _battlefield_module = self:GetOtherSubModule("FieldEffectCollector")
      if _battlefield_module then
        _battlefield_module:RemoveBattleFieldAffix(BattlefieldID, affix_id, self.SystemName)
      end
    end
    affixes[AffixID] = nil
  else
    _SP.Logger.LogWarn("[HuntBattleFieldDecorator] RemoveAffix - \230\156\170\230\137\190\229\136\176\229\175\185\229\186\148\231\154\132AffixID\239\188\140\230\151\160\230\179\149\231\167\187\233\153\164\239\188\140BattlefieldID: %s, AffixID: %s", BattlefieldID, AffixID)
  end
end

return s_CSM_H_BattleFieldDecorator
