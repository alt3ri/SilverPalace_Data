local s_CSM_A_AffixCollector = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_A_AffixCollector:CollectAffixByCharacterInstID(character_inst_id_list)
  _SP.Logger.LogFormat("s_CSM_A_AffixCollector: CollectAffixByCharacterInstID, InstIDs:[%s]", table.concat(character_inst_id_list, ", "))
  local CharacterAffixes = {}
  local PDDModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PDDModule then
    _SP.Logger.LogError("s_CSM_A_AffixCollector: PlayerDetailDataModule is nil")
  end
  local inst_id_to_character_id = nil ~= PDDModule and PDDModule:GetInstIDToCharacterIDMap(character_inst_id_list, nil, true) or {}
  if PDDModule then
    local affixesTable = PDDModule:GetAffixesFromConstellation(character_inst_id_list)
    if affixesTable then
      for inst_id, affixes in pairs(affixesTable) do
        CharacterAffixes[inst_id] = CharacterAffixes[inst_id] or {}
        for _, AffixID in pairs(affixes) do
          table.insert(CharacterAffixes[inst_id], AffixID)
        end
        _SP.Logger.LogFormat("s_CSM_A_AffixCollector: [Constellation] InstID:%s, CharID:%s, Affixes:[%s]", tostring(inst_id), tostring(inst_id_to_character_id[inst_id] or "unknown"), table.concat(affixes, ", "))
      end
    else
      _SP.Logger.Log("s_CSM_A_AffixCollector: [Constellation] affixesTable is nil, no constellation affixes")
    end
  else
    _SP.Logger.Log("s_CSM_A_AffixCollector: [Constellation] ConstellationSystem is nil, skipped")
  end
  if PDDModule then
    local affixesTable = PDDModule:GetAffixesFromMotive(character_inst_id_list)
    for inst_id, affixes in pairs(affixesTable) do
      CharacterAffixes[inst_id] = CharacterAffixes[inst_id] or {}
      for _, AffixID in pairs(affixes) do
        table.insert(CharacterAffixes[inst_id], AffixID)
      end
      _SP.Logger.LogFormat("s_CSM_A_AffixCollector: [Motive] InstID:%s, CharID:%s, Affixes:[%s]", tostring(inst_id), tostring(inst_id_to_character_id[inst_id] or "unknown"), table.concat(affixes, ", "))
    end
  else
    _SP.Logger.Log("s_CSM_A_AffixCollector: [Motive] MotiveDataSystem is nil, skipped")
  end
  if PDDModule then
    for _, inst_id in pairs(character_inst_id_list) do
      local affix_id_list = CharacterAffixes[inst_id]
      if nil == affix_id_list then
        affix_id_list = {}
        CharacterAffixes[inst_id] = affix_id_list
      end
      local countBefore = #affix_id_list
      PDDModule:CollectCharacterEquipmentAffixIDList(inst_id, affix_id_list)
      local countAfter = #affix_id_list
      if countBefore < countAfter then
        local equipAffixes = {}
        for i = countBefore + 1, countAfter do
          table.insert(equipAffixes, affix_id_list[i])
        end
        _SP.Logger.LogFormat("s_CSM_A_AffixCollector: [Equipment] InstID:%s, CharID:%s, Affixes:[%s]", tostring(inst_id), tostring(inst_id_to_character_id[inst_id] or "unknown"), table.concat(equipAffixes, ", "))
      else
        _SP.Logger.LogFormat("s_CSM_A_AffixCollector: [Equipment] InstID:%s, CharID:%s, no equipment affixes", tostring(inst_id), tostring(inst_id_to_character_id[inst_id] or "unknown"))
      end
    end
  else
    _SP.Logger.Log("s_CSM_A_AffixCollector: [Equipment] PlayerDetailDataModule is nil, skipped")
  end
  if PDDModule then
    for _, inst_id in pairs(character_inst_id_list) do
      local affix_id_list = CharacterAffixes[inst_id]
      if nil == affix_id_list then
        affix_id_list = {}
        CharacterAffixes[inst_id] = affix_id_list
      end
      local countBefore = #affix_id_list
      PDDModule:CollectCharacterSkillAffixIDList(inst_id, affix_id_list)
      local countAfter = #affix_id_list
      if countBefore < countAfter then
        local skillAffixes = {}
        for i = countBefore + 1, countAfter do
          table.insert(skillAffixes, affix_id_list[i])
        end
        _SP.Logger.LogFormat("s_CSM_A_AffixCollector: [Skill] InstID:%s, CharID:%s, Affixes:[%s]", tostring(inst_id), tostring(inst_id_to_character_id[inst_id] or "unknown"), table.concat(skillAffixes, ", "))
      else
        _SP.Logger.LogFormat("s_CSM_A_AffixCollector: [Skill] InstID:%s, CharID:%s, no skill affixes", tostring(inst_id), tostring(inst_id_to_character_id[inst_id] or "unknown"))
      end
    end
  else
    _SP.Logger.Log("s_CSM_A_AffixCollector: [Skill] PlayerDetailDataModule is nil, skipped")
  end
  local TeamData = nil ~= PDDModule and PDDModule:GetSubModuleSystem("TeamData") or nil
  if TeamData and TeamData:CanUseAffix() then
    for _, inst_id in pairs(character_inst_id_list) do
      local data_source = PDDModule:GuessCharacterDataSource(inst_id)
      if data_source == _SP.DataManager.DataEnumTypeConfig.CharacterDataSource.Trial then
        local tempCharacterData = TeamData:GetTmpCharacterDataBy_InstID(inst_id)
        if tempCharacterData and tempCharacterData.Affix_Params then
          CharacterAffixes[inst_id] = CharacterAffixes[inst_id] or {}
          for _, AffixID in pairs(tempCharacterData.Affix_Params) do
            table.insert(CharacterAffixes[inst_id], AffixID)
          end
          _SP.Logger.LogFormat("s_CSM_A_AffixCollector: [TempTeam] InstID:%s, CharID:%s, Affixes:[%s]", tostring(inst_id), tostring(inst_id_to_character_id[inst_id] or "unknown"), table.concat(tempCharacterData.Affix_Params, ", "))
        end
      end
    end
  else
    _SP.Logger.LogFormat("s_CSM_A_AffixCollector: [TempTeam] TeamData:%s, CanUseAffix:%s, skipped", tostring(nil ~= TeamData), tostring(nil ~= TeamData and TeamData:CanUseAffix() or false))
  end
  if TeamData and TeamData:CanUseAffix() then
    local CharacterDataSource = _SP.DataManager.DataEnumTypeConfig.CharacterDataSource
    local C_TmpCharacterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_TmpCharacterTable)
    for _, inst_id in pairs(character_inst_id_list) do
      local data_source = PDDModule:GuessCharacterDataSource(inst_id)
      if data_source == CharacterDataSource.Trial then
        local affix_id_list = CharacterAffixes[inst_id]
        if nil == affix_id_list then
          affix_id_list = {}
          CharacterAffixes[inst_id] = affix_id_list
        end
        local countBefore = #affix_id_list
        PDDModule:CollectTempCharacterAffixIDList(inst_id, affix_id_list)
        local countAfter = #affix_id_list
        if countBefore < countAfter then
          local skillAffixes = {}
          for i = countBefore + 1, countAfter do
            table.insert(skillAffixes, affix_id_list[i])
          end
          _SP.Logger.LogFormat("s_CSM_A_AffixCollector: [TrialTempCharacter] InstID:%s, CharID:%s, Affixes:[%s]", tostring(inst_id), tostring(inst_id_to_character_id[inst_id] or "unknown"), table.concat(skillAffixes, ", "))
        else
          _SP.Logger.LogFormat("s_CSM_A_AffixCollector: [TrialTempCharacter] InstID:%s, CharID:%s, no temp character affixes", tostring(inst_id), tostring(inst_id_to_character_id[inst_id] or "unknown"))
        end
      end
    end
  else
    _SP.Logger.LogFormat("s_CSM_A_AffixCollector: [TempCharacter] TeamData:%s, CanUseAffix:%s, skipped", tostring(nil ~= TeamData), tostring(nil ~= TeamData and TeamData:CanUseAffix() or false))
  end
  if PDDModule then
    local CharacterDataSource = _SP.DataManager.DataEnumTypeConfig.CharacterDataSource
    local C_TmpCharacterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_TmpCharacterTable)
    if C_TmpCharacterTable then
      for _, inst_id in pairs(character_inst_id_list) do
        local data_source = PDDModule:GuessCharacterDataSource(inst_id)
        if data_source == CharacterDataSource.AutoFight then
          local affix_id_list = CharacterAffixes[inst_id]
          if nil == affix_id_list then
            affix_id_list = {}
            CharacterAffixes[inst_id] = affix_id_list
          end
          local character_data = PDDModule:GetCharacterData(inst_id, CharacterDataSource.AutoFight, true)
          if character_data and character_data.tmp_character_id then
            local tmp_character_cfg = C_TmpCharacterTable[character_data.tmp_character_id]
            if tmp_character_cfg and tmp_character_cfg.Affixes then
              for _, AffixID in pairs(tmp_character_cfg.Affixes) do
                if nil == _SP.FindValueKeyInTbl(affix_id_list, AffixID) then
                  table.insert(affix_id_list, AffixID)
                end
              end
              _SP.Logger.LogFormat("s_CSM_A_AffixCollector: [AutoFightTempCharacter] InstID:%s, CharID:%s, tmp_character_id:%s, Affixes:[%s]", tostring(inst_id), tostring(inst_id_to_character_id[inst_id] or "unknown"), tostring(character_data.tmp_character_id), table.concat(tmp_character_cfg.Affixes, ", "))
            else
              _SP.Logger.LogFormat("s_CSM_A_AffixCollector: [AutoFightTempCharacter] InstID:%s, CharID:%s, no affixes in C_TmpCharacterTable", tostring(inst_id), tostring(inst_id_to_character_id[inst_id] or "unknown"))
            end
          end
        end
      end
    end
  end
  local GemDataSystem = PDDModule:GetSubModuleSystem("GemData")
  for _, inst_id in pairs(character_inst_id_list) do
    CharacterAffixes[inst_id] = CharacterAffixes[inst_id] or {}
    local GemCharacterAffixes = GemDataSystem:GetCurrentTeamAffixesByCharacterID(inst_id)
    for _, AffixID in pairs(GemCharacterAffixes) do
      table.insert(CharacterAffixes[inst_id], AffixID)
    end
    if #GemCharacterAffixes > 0 then
      _SP.Logger.LogFormat("s_CSM_A_AffixCollector: [Gem] InstID:%s, CharID:%s, Affixes:[%s]", tostring(inst_id), tostring(inst_id_to_character_id[inst_id] or "unknown"), table.concat(GemCharacterAffixes, ", "))
    else
      _SP.Logger.LogFormat("s_CSM_A_AffixCollector: [Gem] InstID:%s, CharID:%s, no gem affixes", tostring(inst_id), tostring(inst_id_to_character_id[inst_id] or "unknown"))
    end
  end
  local battleEffectModule = self:GetOtherSubModule("WantedPosterBattleEffect")
  if battleEffectModule then
    local WPCharacterAffixes = battleEffectModule:GetWPBattleEffectAffix(character_inst_id_list)
    for CharInsID, Affixes in pairs(WPCharacterAffixes) do
      for _, AffixID in pairs(Affixes) do
        table.insert(CharacterAffixes[CharInsID], AffixID)
      end
      if #Affixes > 0 then
        _SP.Logger.LogFormat("s_CSM_A_AffixCollector: [WantedPoster] InstID:%s, CharID:%s, Affixes:[%s]", tostring(CharInsID), tostring(inst_id_to_character_id[CharInsID] or "unknown"), table.concat(Affixes, ", "))
      end
    end
  else
    _SP.Logger.Log("s_CSM_A_AffixCollector: [WantedPoster] battleEffectModule is nil, skipped")
  end
  local currentBattleFieldID = 0
  local battleFieldIDSource = "none"
  local BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
  if BattleFieldModule then
    local id = BattleFieldModule:GetCurrentBattleFieldID()
    if id and id > 0 then
      currentBattleFieldID = id
      battleFieldIDSource = "BattleFieldModule"
    end
  else
    _SP.Logger.Log("s_CSM_A_AffixCollector: [BattleField] BattleFieldModule is nil, try NPCEnterBattle fallback")
  end
  if currentBattleFieldID <= 0 then
    local NPCEnterBattleModule = _SP.ModuleManager:GetSubModule("NPCEnterBattle")
    if NPCEnterBattleModule then
      local id = NPCEnterBattleModule:GetCurrentBattleFieldID()
      if id and id > 0 then
        currentBattleFieldID = id
        battleFieldIDSource = "NPCEnterBattle(fallback)"
        _SP.Logger.LogFormat("s_CSM_A_AffixCollector: [BattleField] BattleFieldModule invalid, fell back to NPCEnterBattle, BattleFieldID:%s", tostring(currentBattleFieldID))
      end
    end
  end
  if currentBattleFieldID > 0 then
    _SP.Logger.LogFormat("s_CSM_A_AffixCollector: [BattleField] BattleFieldID:%s (source:%s)", tostring(currentBattleFieldID), battleFieldIDSource)
    local battleFieldAffixes = self:CollectBattleFieldAffixes(currentBattleFieldID, character_inst_id_list, inst_id_to_character_id)
    for inst_id, affixes in pairs(battleFieldAffixes) do
      CharacterAffixes[inst_id] = CharacterAffixes[inst_id] or {}
      for _, AffixID in pairs(affixes) do
        table.insert(CharacterAffixes[inst_id], AffixID)
      end
      _SP.Logger.LogFormat("s_CSM_A_AffixCollector: [BattleField] InstID:%s, CharID:%s, Affixes:[%s]", tostring(inst_id), tostring(inst_id_to_character_id[inst_id] or "unknown"), table.concat(affixes, ", "))
    end
  else
    _SP.Logger.Log("s_CSM_A_AffixCollector: [BattleField] no valid BattleFieldID from BattleFieldModule or NPCEnterBattle, skipped")
  end
  local RoleManagerSubModule = _SP.ModuleManager:GetSubModule("RoleManager")
  if RoleManagerSubModule then
    for inst_id, _ in pairs(inst_id_to_character_id) do
      local elementStateAffixes = RoleManagerSubModule:GetAffixIDsFromElementState(inst_id)
      for _, affix_id in pairs(elementStateAffixes) do
        table.insert(CharacterAffixes[inst_id], affix_id)
      end
      if #elementStateAffixes > 0 then
        _SP.Logger.LogFormat("s_CSM_A_AffixCollector: [ElementState] InstID:%s, CharID:%s, Affixes:[%s]", tostring(inst_id), tostring(inst_id_to_character_id[inst_id] or "unknown"), table.concat(elementStateAffixes, ", "))
      end
    end
  else
    _SP.Logger.Log("s_CSM_A_AffixCollector: [ElementState] RoleManagerSubModule is nil, skipped")
  end
  for inst_id, character_id in pairs(inst_id_to_character_id) do
    local data_source = PDDModule and PDDModule:GuessCharacterDataSource(inst_id)
    if data_source ~= _SP.DataManager.DataEnumTypeConfig.CharacterDataSource.AutoFight and nil ~= self.GM_CharacterAffixesMap[character_id] and #self.GM_CharacterAffixesMap[character_id] > 0 then
      CharacterAffixes[inst_id] = CharacterAffixes[inst_id] or {}
      for _, affix_id in pairs(self.GM_CharacterAffixesMap[character_id]) do
        table.insert(CharacterAffixes[inst_id], affix_id)
      end
      _SP.Logger.LogFormat("s_CSM_A_AffixCollector: [GM Debug] InstID:%s, CharID:%s, Affixes:[%s]", tostring(inst_id), tostring(character_id), table.concat(self.GM_CharacterAffixesMap[character_id], ", "))
    elseif data_source == _SP.DataManager.DataEnumTypeConfig.CharacterDataSource.AutoFight and nil ~= self.GM_CharacterAffixesMap[character_id] and #self.GM_CharacterAffixesMap[character_id] > 0 then
      _SP.Logger.LogFormat("s_CSM_A_AffixCollector: [GM Debug] InstID:%s, CharID:%s, skipped for AutoFight data source", tostring(inst_id), tostring(character_id))
    end
  end
  if not _SP.NetWork:IsNetMode() and PDDModule then
    for inst_id, character_id in pairs(inst_id_to_character_id) do
      local data_source = PDDModule:GuessCharacterDataSource(inst_id)
      if data_source ~= _SP.DataManager.DataEnumTypeConfig.CharacterDataSource.AutoFight and nil ~= self.LocalDebugCharacterAffixesMap[character_id] and #self.LocalDebugCharacterAffixesMap[character_id] > 0 then
        CharacterAffixes[inst_id] = CharacterAffixes[inst_id] or {}
        for _, affix_id in pairs(self.LocalDebugCharacterAffixesMap[character_id]) do
          table.insert(CharacterAffixes[inst_id], affix_id)
        end
        _SP.Logger.LogFormat("s_CSM_A_AffixCollector: [LocalDebug] InstID:%s, CharID:%s, Affixes:[%s]", tostring(inst_id), tostring(character_id), table.concat(self.LocalDebugCharacterAffixesMap[character_id], ", "))
      elseif data_source == _SP.DataManager.DataEnumTypeConfig.CharacterDataSource.AutoFight and nil ~= self.LocalDebugCharacterAffixesMap[character_id] and #self.LocalDebugCharacterAffixesMap[character_id] > 0 then
        _SP.Logger.LogFormat("s_CSM_A_AffixCollector: [LocalDebug] InstID:%s, CharID:%s, skipped for AutoFight data source", tostring(inst_id), tostring(character_id))
      end
    end
  end
  _SP.Logger.Log("s_CSM_A_AffixCollector: ========== Final Affix Summary ==========")
  for inst_id, affixes in pairs(CharacterAffixes) do
    _SP.Logger.LogFormat("s_CSM_A_AffixCollector: [Summary] CharID:%s, InstID:%s, TotalCount:%d, Affixes:[%s]", tostring(inst_id_to_character_id[inst_id] or "unknown"), tostring(inst_id), #affixes, table.concat(affixes, ", "))
  end
  _SP.Logger.Log("s_CSM_A_AffixCollector: =========================================")
  return CharacterAffixes
end

function s_CSM_A_AffixCollector:Debug_AddGMAffix(character_id, affix_id)
  if self.GM_CharacterAffixesMap[character_id] == nil then
    self.GM_CharacterAffixesMap[character_id] = {}
  end
  table.insert(self.GM_CharacterAffixesMap[character_id], affix_id)
end

function s_CSM_A_AffixCollector:Debug_ClearGMAffix(character_id)
  self.GM_CharacterAffixesMap[character_id] = {}
end

function s_CSM_A_AffixCollector:CollectBattleFieldAffixes(battlefield_id, character_inst_id_list, inst_id_to_character_id)
  local result = {}
  local BattleFieldAffix = {}
  local affixSource = "FieldEffectCollector(override)"
  local FieldEffectCollectorModule = _SP.ModuleManager:GetSubModule("FieldEffectCollector")
  if FieldEffectCollectorModule then
    FieldEffectCollectorModule:GetBattleFieldAffixList(battlefield_id, BattleFieldAffix)
  end
  if 0 == #BattleFieldAffix then
    affixSource = "C_BattleFieldSystem(default)"
    local BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
    if BattleFieldModule then
      BattleFieldAffix = BattleFieldModule:GetAffixListByBattleFieldID(battlefield_id) or {}
    end
  end
  local affixCallIDStrList = {}
  for _, affixCallID in pairs(BattleFieldAffix) do
    affixCallIDStrList[#affixCallIDStrList + 1] = tostring(affixCallID)
    local affixRow = self.BattleFieldAffixTable[affixCallID]
    if affixRow then
      local targetType = affixRow.AffixTargetType
      local targetParam = affixRow.AffixTargetParam or {}
      local affixList = affixRow.AffixList or {}
      local targetInstIDs = self:FilterCharactersByTargetType(targetType, targetParam, character_inst_id_list, inst_id_to_character_id)
      for _, inst_id in pairs(targetInstIDs) do
        result[inst_id] = result[inst_id] or {}
        for _, affixID in pairs(affixList) do
          table.insert(result[inst_id], affixID)
        end
      end
    else
      _SP.Logger.LogWarn("s_CSM_A_AffixCollector: [BattleField] BattleFieldID:%s, AffixSource:%s, AffixCallID:%s not found in C_BattleFieldAffixTable, skipped", tostring(battlefield_id), affixSource, tostring(affixCallID))
    end
  end
  _SP.Logger.LogFormat("s_CSM_A_AffixCollector: [BattleField] BattleFieldID:%s, AffixSource:%s, AffixCallIDs:[%s]", tostring(battlefield_id), affixSource, table.concat(affixCallIDStrList, ", "))
  return result
end

function s_CSM_A_AffixCollector:FilterCharactersByTargetType(targetType, targetParam, character_inst_id_list, inst_id_to_character_id)
  local AffixTargetTypeEnum = _SP.DataManager.DataEnumTypeConfig.AffixTargetTypeEnum
  local result = {}
  if targetType == AffixTargetTypeEnum.All or targetType == AffixTargetTypeEnum.AllCharacter then
    return character_inst_id_list
  elseif targetType == AffixTargetTypeEnum.SpecifyCharacterByID then
    local targetCharacterIDs = {}
    for _, param in pairs(targetParam) do
      targetCharacterIDs[param] = true
    end
    for inst_id, character_id in pairs(inst_id_to_character_id) do
      if targetCharacterIDs[character_id] then
        table.insert(result, inst_id)
      end
    end
  elseif targetType == AffixTargetTypeEnum.SpecifyCharacterByCareer then
    local targetIdentityTypes = {}
    for _, param in pairs(targetParam) do
      targetIdentityTypes[param] = true
    end
    local PDDModule = self:GetOtherSubModule("PlayerDetailDataModule")
    if PDDModule then
      for _, inst_id in pairs(character_inst_id_list) do
        local characterData = PDDModule:GetCharacterData(inst_id, nil, true)
        if characterData and targetIdentityTypes[characterData.Identity_Type] then
          table.insert(result, inst_id)
        end
      end
    end
  elseif targetType == AffixTargetTypeEnum.SpecifyCharacterByElement then
    local targetElementTypes = {}
    for _, param in pairs(targetParam) do
      targetElementTypes[param] = true
    end
    local PDDModule = self:GetOtherSubModule("PlayerDetailDataModule")
    if PDDModule then
      for _, inst_id in pairs(character_inst_id_list) do
        local characterData = PDDModule:GetCharacterData(inst_id, nil, true)
        if characterData and targetElementTypes[characterData.Element_Type] then
          table.insert(result, inst_id)
        end
      end
    end
  end
  return result
end

function s_CSM_A_AffixCollector:OnConstruct(waitingList)
  self.GM_CharacterAffixesMap = {}
  self.LocalDebugCharacterAffixesMap = {}
  self.CharacterTeamDebugTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterTeamDebugTable)
  if self.CharacterTeamDebugTable then
    for _, row in pairs(self.CharacterTeamDebugTable) do
      self.LocalDebugCharacterAffixesMap[row.character_id] = _SP.CopyTable(row.DebugAffixes, {})
    end
  end
  self.BattleFieldSystemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BattleFieldSystemTable) or {}
  self.BattleFieldAffixTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BattleFieldAffixTable) or {}
end

function s_CSM_A_AffixCollector:OnInitialize(waitingList)
end

function s_CSM_A_AffixCollector:OnInitializeNetworkData(waitingList)
end

function s_CSM_A_AffixCollector:OnActive()
end

function s_CSM_A_AffixCollector:OnClear(waitingList)
end

function s_CSM_A_AffixCollector:OnUnInitialize()
end

return s_CSM_A_AffixCollector
