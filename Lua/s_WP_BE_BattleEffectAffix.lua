local s_WP_BE_BattleEffectAffix = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_WP_BE_BattleEffectAffix:OnConstruct()
  self.AllEffectList = {}
  self.EffectTable_P = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterEffect)
  self.BattleEffectTable_P = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterBattleEffect)
  self.Handler_BattleEffect = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_EFFECT_RSP.cmd, self, self.OnRecv_WantedEffect)
  self.Handler_BattleEffectNTF = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_EFFECT_NTF.cmd, self, self.OnRecv_WantedEffect_NTF)
end

function s_WP_BE_BattleEffectAffix:OnInitializeNetworkData()
end

function s_WP_BE_BattleEffectAffix:OnInitialize()
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  local WPGameplayModule = self:GetOtherSubModule("WantedPosterGameplay")
  if WPGameplayModule then
    local wantedID = WPGameplayModule:GetWantedPosterTypeID()
    if wantedID > 0 then
      _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_EFFECT_REQ, {wanted_id = wantedID}, false)
    else
      _SP.Logger.LogError("s_WP_BE_BattleEffectAffix:OnInitializeNetworkData wantedID = %d is invalid", wantedID)
    end
  end
end

function s_WP_BE_BattleEffectAffix:OnUnInitialize()
  if self.Handler_BattleEffect then
    _SP.NetWork:UnRegisterNetHandler(self.Handler_BattleEffect)
    self.Handler_BattleEffect = nil
  end
  if self.Handler_BattleEffectNTF then
    _SP.NetWork:UnRegisterNetHandler(self.Handler_BattleEffectNTF)
    self.Handler_BattleEffectNTF = nil
  end
  self.BattleEffectTable_P = nil
  self.PlayerDetailDataModule = nil
  self.AllEffectList = {}
end

function s_WP_BE_BattleEffectAffix:OnRecv_WantedEffect(msg)
  if 0 ~= msg.result then
    _SP.Logger.LogError("s_WP_BE_BattleEffectAffix:OnRecv_WantedEffect result = %q", _SP.NetWork:GetErrorMessage(msg.result))
    return
  end
  for _, effectID in ipairs(msg.effect_ids) do
    if self.EffectTable_P[effectID] ~= nil then
      self.AllEffectList[effectID] = self.EffectTable_P[effectID].EffectType
    else
      _SP.Logger.LogError("s_WP_BE_BattleEffectAffix:OnRecv_WantedEffect Client Not Find =[%s]", tostring(effectID))
    end
  end
  _SP.Logger.Log("s_WP_BE_BattleEffectAffix:OnRecv_WantedEffect AllEffect =[%s]", _SP.TableToString(self.AllEffectList))
end

function s_WP_BE_BattleEffectAffix:OnRecv_WantedEffect_NTF(msg)
  for _, del_EffectID in ipairs(msg.delete_ids) do
    if self.AllEffectList[del_EffectID] then
      self.AllEffectList[del_EffectID] = nil
    end
  end
  for _, effectID in ipairs(msg.add_ids) do
    if nil ~= self.EffectTable_P[effectID] then
      self.AllEffectList[effectID] = self.EffectTable_P[effectID].EffectType
    else
      _SP.Logger.LogError("s_WP_BE_BattleEffectAffix:OnRecv_WantedEffect_NTF Client Not Find =[%s]", tostring(effectID))
    end
  end
  _SP.Logger.Log("s_WP_BE_BattleEffectAffix:OnRecv_WantedEffect_NTF AllEffect =[%s]", _SP.TableToString(self.AllEffectList))
end

function s_WP_BE_BattleEffectAffix:_InsertAffixes(roleAffixList, affixList, predicate, ...)
  for charInsID, affixTbl in pairs(roleAffixList) do
    local roleID = self.PlayerDetailDataModule:GetCharacterIDByInstID(charInsID)
    if not predicate or predicate(self, roleID, ...) then
      for _, affix in ipairs(affixList) do
        table.insert(affixTbl, affix)
      end
    end
  end
end

function s_WP_BE_BattleEffectAffix:_InsertSilverCreatureAffixes(roleAffixList, affixList, predicate, ...)
  for silverCreatureID, affixTbl in pairs(roleAffixList) do
    if not predicate or predicate(self, silverCreatureID, ...) then
      for _, affix in ipairs(affixList) do
        table.insert(affixTbl, affix)
      end
    end
  end
end

function s_WP_BE_BattleEffectAffix:_Predicate_ValidateCharacter(roleID)
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterTable, roleID) ~= nil
end

function s_WP_BE_BattleEffectAffix:_Predicate_ValidateSilverCreature(silver_creature_id)
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_SilverCreatureGrowthTable, silver_creature_id) ~= nil
end

function s_WP_BE_BattleEffectAffix:_Predicate_ValidateCharacterIdentity(roleID, params)
  local charInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterTable, roleID)
  if charInfo then
    for _, typeID in ipairs(params or {}) do
      if charInfo.Identity_Type == typeID then
        return true
      end
    end
  end
  return false
end

function s_WP_BE_BattleEffectAffix:_Predicate_ValidateCharacterIDList(roleID, params)
  local charInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterTable, roleID)
  if charInfo then
    for _, id in ipairs(params or {}) do
      if charInfo.ID == id then
        return true
      end
    end
  end
  return false
end

function s_WP_BE_BattleEffectAffix:_Predicate_ValidateSilverCreatureIDList(silver_creature_id, params)
  if nil == params then
    return true
  end
  for _, param in ipairs(params) do
    if silver_creature_id == param then
      return true
    end
  end
  return false
end

function s_WP_BE_BattleEffectAffix:_Predicate_ValidateCharacterElement(roleID, params)
  local charInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterTable, roleID)
  if charInfo then
    for _, Element_Type in ipairs(params or {}) do
      if charInfo.Element_Type == Element_Type then
        return true
      end
    end
  end
  return false
end

function s_WP_BE_BattleEffectAffix:_Predicate_ValidateSilverCreatureElement(silver_creature_id, params)
  local sliver_creature_growth_info = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_SilverCreatureGrowthTable, silver_creature_id)
  if sliver_creature_growth_info then
    for _, Element_Type in ipairs(params or {}) do
      if sliver_creature_growth_info.Element_Type == Element_Type then
        return true
      end
    end
  end
  return false
end

function s_WP_BE_BattleEffectAffix:_Predicate_ValidateCharacterPosition(roleID, params)
  local curTeamInfo = self.PlayerDetailDataModule:GetCurrentTeamCharacterCIDsConst()
  for slot, charID in ipairs(curTeamInfo or {}) do
    if charID == roleID then
      for _, assignedSlot in ipairs(params or {}) do
        if assignedSlot == slot then
          return true
        end
      end
    end
  end
  return false
end

function s_WP_BE_BattleEffectAffix:GetWPBattleEffectAffix(targetList)
  local allEffect = {}
  for effectID, effectType in pairs(self.AllEffectList) do
    if effectType == _SP.DataManager.DataEnumTypeConfig.EWantedPosterEffectType.AddBattleEffect and self.EffectTable_P[effectID] ~= nil then
      local effectParamArr = _SP.SPUtil.split(self.EffectTable_P[effectID].EffectParam, "#")
      if nil ~= effectParamArr then
        for _, singleEffect in pairs(effectParamArr) do
          table.insert(allEffect, tonumber(singleEffect))
        end
      end
    end
  end
  local roleAffixList = self:GetBattleEffectAffix(targetList, allEffect)
  _SP.Logger.Log("s_WP_BE_BattleEffectAffix:GetWPBattleEffectAffix [%s]", _SP.TableToString(roleAffixList))
  return roleAffixList
end

function s_WP_BE_BattleEffectAffix:GetBattleEffectAffix(targetList, effectList)
  local roleAffixList = {}
  for _, role in pairs(targetList) do
    roleAffixList[role] = {}
  end
  if not self.BattleEffectTable_P then
    return roleAffixList
  end
  if not self.PlayerDetailDataModule then
    return roleAffixList
  end
  for _, effectID in ipairs(effectList) do
    local effectIDNumber = tonumber(effectID)
    local effectInfo = self.BattleEffectTable_P[effectIDNumber]
    if effectInfo then
      local targetType = effectInfo.AffixTargetType
      local params = effectInfo.AffixTargetParam
      if 0 == targetType then
        self:_InsertAffixes(roleAffixList, effectInfo.AffixList, nil)
      elseif 1 == targetType then
        self:_InsertAffixes(roleAffixList, effectInfo.AffixList, self._Predicate_ValidateCharacter)
      elseif 2 == targetType then
        self:_InsertSilverCreatureAffixes(roleAffixList, effectInfo.AffixList, self._Predicate_ValidateSilverCreature)
      elseif 3 == targetType then
        self:_InsertAffixes(roleAffixList, effectInfo.AffixList, self._Predicate_ValidateCharacterIdentity, params)
      elseif 4 == targetType then
        self:_InsertAffixes(roleAffixList, effectInfo.AffixList, self._Predicate_ValidateCharacterIDList, params)
      elseif 5 == targetType then
        self:_InsertSilverCreatureAffixes(roleAffixList, effectInfo.AffixList, self._Predicate_ValidateSilverCreatureIDList, params)
      elseif 6 == targetType then
        self:_InsertAffixes(roleAffixList, effectInfo.AffixList, self._Predicate_ValidateCharacterElement, params)
      elseif 7 == targetType then
        self:_InsertSilverCreatureAffixes(roleAffixList, effectInfo.AffixList, self._Predicate_ValidateSilverCreatureElement, params)
      elseif 8 == targetType then
        self:_InsertAffixes(roleAffixList, effectInfo.AffixList, self._Predicate_ValidateCharacterElement, params)
        self:_InsertSilverCreatureAffixes(roleAffixList, effectInfo.AffixList, self._Predicate_ValidateSilverCreatureElement, params)
      elseif 9 == targetType then
        self:_InsertAffixes(roleAffixList, effectInfo.AffixList, self._Predicate_ValidateCharacterPosition, params)
      end
    end
  end
  return roleAffixList
end

return s_WP_BE_BattleEffectAffix
