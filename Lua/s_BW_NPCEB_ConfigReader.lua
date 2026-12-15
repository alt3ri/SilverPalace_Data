local s_BW_NPCEB_ConfigReader = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_NPCEB_ConfigReader:OnConstruct(waitingList)
end

function s_BW_NPCEB_ConfigReader:OnInitialize(waitingList)
end

function s_BW_NPCEB_ConfigReader:OnInitializeNetworkData(waitingList)
end

function s_BW_NPCEB_ConfigReader:OnActive()
end

function s_BW_NPCEB_ConfigReader:OnClear(waitingList)
end

function s_BW_NPCEB_ConfigReader:OnUnInitialize()
end

function s_BW_NPCEB_ConfigReader:_GetCharacterEEBTable()
  if self.CharacterEEBTable == nil then
    self.CharacterEEBTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterEnterExitBattleTable)
  end
  if self.CharacterEEBTable == nil then
    _SP.Logger.LogCfgError("C_CharacterEnterExitBattleTable", nil, nil, "s_BW_NPCEB_ConfigReader:_GetCharacterEEBTable table is nil")
  end
  return self.CharacterEEBTable
end

function s_BW_NPCEB_ConfigReader:_GetCharacterEEBBaseID(character_or_skin_id)
  local playerDetailData = self:GetOtherSubModule("PlayerDetailDataModule")
  if not playerDetailData or type(playerDetailData.GetSkinIDByPawnSkinID) ~= "function" then
    return character_or_skin_id
  end
  local businessSkinID = playerDetailData:GetSkinIDByPawnSkinID(character_or_skin_id)
  if nil == businessSkinID then
    return character_or_skin_id
  end
  local skinConfig = playerDetailData:GetCharacterSkinConfig(businessSkinID, true)
  return skinConfig and skinConfig.CharacterID or character_or_skin_id
end

function s_BW_NPCEB_ConfigReader:GetCharacterEEBConfigID(character_or_skin_id)
  local tableConfig = self:_GetCharacterEEBTable()
  if nil == tableConfig then
    return character_or_skin_id
  end
  if nil ~= tableConfig[character_or_skin_id] then
    return character_or_skin_id
  end
  local baseID = self:_GetCharacterEEBBaseID(character_or_skin_id)
  return nil ~= tableConfig[baseID] and baseID or character_or_skin_id
end

function s_BW_NPCEB_ConfigReader:GetCharacterEEBConfig(character_or_skin_id)
  local tableConfig = self:_GetCharacterEEBTable()
  if nil == tableConfig then
    return
  end
  local rowConfig = tableConfig[character_or_skin_id]
  local baseID = self:_GetCharacterEEBBaseID(character_or_skin_id)
  local baseConfig = tableConfig[baseID]
  if nil == rowConfig then
    rowConfig = baseConfig
  elseif nil ~= baseConfig and baseConfig ~= rowConfig then
    local mergedConfig = {}
    for fieldName, value in pairs(baseConfig) do
      mergedConfig[fieldName] = value
    end
    for fieldName, value in pairs(rowConfig) do
      if nil ~= value then
        mergedConfig[fieldName] = value
      end
    end
    rowConfig = mergedConfig
  end
  if nil == rowConfig then
    _SP.Logger.LogWarn(string.format("s_BW_NPCEB_ConfigReader:GetCharacterEEBConfig row is nil with character_or_skin_id: %s", tostring(character_or_skin_id)))
  end
  return rowConfig
end

function s_BW_NPCEB_ConfigReader:GetCurrentCharacterEEBConfig()
  local roleManager = self:GetOtherSubModule("RoleManager")
  local playerDetailData = self:GetOtherSubModule("PlayerDetailDataModule")
  if not roleManager or not playerDetailData then
    return nil
  end
  local characterID = roleManager:GetCurrentCharacterID()
  local instID = roleManager:GetCurrentCharacterInstID()
  local pawnSkinID = playerDetailData:GetCharacterCurrentPawnSkinID(instID)
  local defaultSkinID = playerDetailData.SubModuleConfig.SP_CHARACTER_DEFAULT_SKIN_ID
  local candidateID = nil ~= pawnSkinID and pawnSkinID ~= defaultSkinID and pawnSkinID or characterID
  local configID = self:GetCharacterEEBConfigID(candidateID)
  return self:GetCharacterEEBConfig(configID), configID, characterID
end

function s_BW_NPCEB_ConfigReader:GetMonsterEEBConfig(monster_id)
  if self.MonsterEEBTable == nil then
    self.MonsterEEBTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MonsterEnterBattleShowTable)
  end
  if self.MonsterEEBTable == nil then
    _SP.Logger.LogCfgError("C_MonsterEnterBattleShowTable", nil, nil, "s_CSM_RoleManager_CharacterOperator:GetEnterExitBattleConfig EnterExitBattleTable is nil")
    return
  end
  local rowConfig = self.MonsterEEBTable[monster_id]
  if nil == rowConfig then
    _SP.Logger.LogFormat(string.format("s_CSM_RoleManager_CharacterOperator:GetEnterExitBattleConfig rowConfig is nil with monster_id: %d, use 36004 config instead.", monster_id))
    return self.MonsterEEBTable[36004]
  end
  return rowConfig
end

function s_BW_NPCEB_ConfigReader:GetCharacterEnterBattleGEs(characterOrSkin_id)
  characterOrSkin_id = self:GetCharacterEEBConfigID(characterOrSkin_id)
  local GEArray = UE.TArray(UE.FSPCharacterEnterExitBattleGESet)
  for TypeEnum, field_name in pairs(self.SubModuleConfig.GEType2GEFieldMap) do
    local gameEffectID = self:GetCharacterEEBConfigByFieldName(characterOrSkin_id, field_name)
    local gameEffectIDElem = UE.FSPCharacterEnterExitBattleGESet()
    gameEffectIDElem.Type = TypeEnum
    gameEffectIDElem.GameEffectID = gameEffectID
    GEArray:Add(gameEffectIDElem)
  end
  return GEArray
end

function s_BW_NPCEB_ConfigReader:GetExposePositionConfig(monster_id)
  local defaults = self.SubModuleConfig.DefaultExposePosition
  local monsterConfig = self:GetMonsterEEBConfig(monster_id)
  if not monsterConfig then
    _SP.Logger.LogFormat("[NPCEB][PositionSelector] Config fallback to SMC defaults for monster %s", tostring(monster_id))
    return {
      R = defaults.R,
      Offset = defaults.Offset,
      AngleStep = defaults.AngleStep
    }
  end
  return {
    R = monsterConfig.ExposePositionR or defaults.R,
    Offset = monsterConfig.ExposePositionOffset or defaults.Offset,
    AngleStep = monsterConfig.ExposeAngleStep or defaults.AngleStep
  }
end

function s_BW_NPCEB_ConfigReader:GetExposeReactionGEConfig(reactionType, subReactionType)
  if reactionType == _SP.DataManager.DataEnumTypeConfig.NPCExposeReactionType.Henshin then
    if self._ExposeHenshinGEByType == nil then
      local rawTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_NPCExposeHenshinGETable)
      if not rawTable then
        _SP.Logger.LogCfgError("C_NPCExposeHenshinGETable", nil, nil, "[NPCEB] ConfigReader: C_NPCExposeHenshinGETable is nil")
        return nil
      end
      self._ExposeHenshinGEByType = {}
      for _, row in pairs(rawTable) do
        if row.NPCExposeSubReactionType then
          self._ExposeHenshinGEByType[row.NPCExposeSubReactionType] = row
        end
      end
    end
    return self._ExposeHenshinGEByType[subReactionType]
  elseif reactionType == _SP.DataManager.DataEnumTypeConfig.NPCExposeReactionType.Escape then
    if nil == self._ExposeEscapeGEByType then
      local rawTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_NPCExposeEscapeGETable)
      if not rawTable then
        _SP.Logger.LogCfgError("C_NPCExposeEscapeGETable", nil, nil, "[NPCEB] ConfigReader: C_NPCExposeEscapeGETable is nil")
        return nil
      end
      self._ExposeEscapeGEByType = {}
      for _, row in pairs(rawTable) do
        if row.NPCExposeSubReactionType then
          self._ExposeEscapeGEByType[row.NPCExposeSubReactionType] = row
        end
      end
    end
    return self._ExposeEscapeGEByType[subReactionType]
  elseif reactionType == _SP.DataManager.DataEnumTypeConfig.NPCExposeReactionType.Taunt then
    if nil == self._ExposeTauntGEByType then
      local rawTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_NPCExposeTauntGETable)
      if not rawTable then
        _SP.Logger.LogCfgError("C_NPCExposeTauntGETable", nil, nil, "[NPCEB] ConfigReader: C_NPCExposeTauntGETable is nil")
        return nil
      end
      self._ExposeTauntGEByType = {}
      for _, row in pairs(rawTable) do
        if row.NPCExposeSubReactionType then
          self._ExposeTauntGEByType[row.NPCExposeSubReactionType] = row
        end
      end
    end
    return self._ExposeTauntGEByType[subReactionType]
  end
  return nil
end

function s_BW_NPCEB_ConfigReader:GetAllExposeReactionGEConfigs()
  self:GetExposeReactionGEConfig(_SP.DataManager.DataEnumTypeConfig.NPCExposeReactionType.Henshin)
  self:GetExposeReactionGEConfig(_SP.DataManager.DataEnumTypeConfig.NPCExposeReactionType.Escape)
  self:GetExposeReactionGEConfig(_SP.DataManager.DataEnumTypeConfig.NPCExposeReactionType.Taunt)
  local configMaps = {
    self._ExposeHenshinGEByType,
    self._ExposeEscapeGEByType,
    self._ExposeTauntGEByType
  }
  for _, configMap in ipairs(configMaps) do
    if not configMap then
      return nil
    end
  end
  local allConfigs = {}
  for _, configMap in ipairs(configMaps) do
    for _, config in pairs(configMap) do
      allConfigs[#allConfigs + 1] = config
    end
  end
  return allConfigs
end

function s_BW_NPCEB_ConfigReader:GetCharacterEEBConfigByFieldName(character_id, field_name)
  local rowConfig = self:GetCharacterEEBConfig(character_id)
  return rowConfig and rowConfig[field_name] or nil
end

return s_BW_NPCEB_ConfigReader
