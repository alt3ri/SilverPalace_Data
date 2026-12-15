local s_CSM_BF_BattleEndSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_BF_BattleEndSystem:OnConstruct()
  self.leaveStateHandle = _SP.WorldStateSystem:RegisterOnWorldStateLeave(self, self.OnLevelWorldState)
end

function s_CSM_BF_BattleEndSystem:OnLevelWorldState(fromState, toState)
end

function s_CSM_BF_BattleEndSystem:OnClickRebirth()
  local battleFieldSystem = self:GetSubModuleOtherSystem("BattleFieldSystem")
  if not battleFieldSystem then
    _SP.Logger.LogWarn("s_CSM_BF_BattleEndSystem:OnClickRebirth battleFieldSystem is nil")
    return
  end
  local roleManager = self:GetOtherSubModule("RoleManager")
  if not roleManager then
    _SP.Logger.LogWarn("s_CSM_BF_BattleEndSystem:OnClickRebirth RoleManager is nil")
    return
  end
  if _SP.NetWork:IsNetMode() then
  else
    self:ClientReborn()
  end
  _SP.GetSPGameSystem(UE.USPWorldStateManager):OnDieEnd()
  local lastBattleFieldType = battleFieldSystem:GetLastBattleFieldType()
end

function s_CSM_BF_BattleEndSystem:SendBattleEndReport(bVictory)
  local worldRegion = self:GetOtherSubModule("WorldRegionModule")
  if nil == worldRegion then
    _SP.Logger.LogWarn("LuaEventCenter:SendBattleEndReport WorldRegionModule is nil")
    return
  end
  local battleFieldSystem = self:GetSubModuleOtherSystem("BattleFieldSystem")
  if not battleFieldSystem then
    _SP.Logger.LogWarn("s_CSM_BF_BattleEndSystem:OnClickRebirth battleFieldSystem is nil")
    return
  end
  local roleManager = self:GetOtherSubModule("RoleManager")
  if not roleManager then
    _SP.Logger.LogWarn("s_CSM_BF_BattleEndSystem:OnClickRebirth RoleManager is nil")
    return
  end
  local battleAttribute = self:GetOtherSubModule("BattleAttribute")
  if not battleAttribute then
    _SP.Logger.LogWarn("s_CSM_BF_BattleEndSystem:OnClickRebirth battleAttribute is nil")
    return
  end
  local currentMapID = worldRegion:GetCurrentMapID()
  local lastDiedMonsterPosition = battleFieldSystem:GetLastDiedMonsterPosition()
  local body = {}
  body.cfg_id = battleFieldSystem:GetLastBattleLevelID()
  body.battleType = battleFieldSystem:GetLastBattleFieldType()
  body.collection = {}
  body.collection.block_id = currentMapID
  body.collection.vector3 = {
    x = lastDiedMonsterPosition and math.floor(lastDiedMonsterPosition.X) or 0,
    y = lastDiedMonsterPosition and math.floor(lastDiedMonsterPosition.Y) or 0,
    z = lastDiedMonsterPosition and math.floor(lastDiedMonsterPosition.Z) or 0
  }
  body.victory = bVictory
  body.monsters = battleFieldSystem:GetAllBattleWaveMonster()
  body.character_data = {}
  local currentCharacterIDMap = roleManager:GetCurrentCharacterInstIDMap()
  local characterIDArray = UE.TArray(0)
  for characterID, _ in pairs(currentCharacterIDMap) do
    characterIDArray:Add(characterID)
  end
  local OutHP_Percentage, OutLiquid_Percentage, OutElementAttributeInfo = roleManager:GetPersistenceAttribute(characterIDArray)
  for index, characterID in pairs(characterIDArray) do
    body.character_data[#body.character_data + 1] = {
      character_id = characterID,
      remain_hp_ratio = OutHP_Percentage[index],
      permanent_liquid = OutLiquid_Percentage[index]
    }
  end
  self:ClientFixAttribute(bVictory, body.character_data, not bVictory and {} or nil)
  _SP.Logger.LogFormat("s_CSM_BF_BattleEndSystem:SendBattleEndReport cfg_id: %q, battle_type: %q, currentMapID: %q, bVictory: %q", body.cfg_id, body.battleType, currentMapID, bVictory)
  roleManager:RebirthAll()
end

function s_CSM_BF_BattleEndSystem:ClientReborn()
  local battleFieldSystem = self:GetSubModuleOtherSystem("BattleFieldSystem")
  if not battleFieldSystem then
    _SP.Logger.LogWarn("s_CSM_BF_BattleEndSystem:ClientReborn battleFieldSystem is nil")
    return
  end
  local roleManager = self:GetOtherSubModule("RoleManager")
  if not roleManager then
    _SP.Logger.LogWarn("s_CSM_BF_BattleEndSystem:ClientReborn RoleManager is nil")
    return
  end
  local battleAttribute = self:GetOtherSubModule("BattleAttribute")
  if not battleAttribute then
    _SP.Logger.LogWarn("s_CSM_BF_BattleEndSystem:ClientReborn battleAttribute is nil")
    return
  end
  local currentCharacterIDMap = roleManager:GetCurrentCharacterInstIDMap()
  local characterIDArray = UE.TArray(0)
  for characterID, _ in pairs(currentCharacterIDMap) do
    characterIDArray:Add(characterID)
  end
  local OutHP_Percentage, OutLiquid_Percentage, OutElementAttributeInfo = roleManager:GetPersistenceAttribute(characterIDArray)
  local character_data = {}
  for index, characterID in pairs(characterIDArray) do
    character_data[#character_data + 1] = {
      character_id = characterID,
      remain_hp_ratio = OutHP_Percentage[index],
      permanent_liquid = OutLiquid_Percentage[index]
    }
  end
  self:ClientFixAttribute(false, character_data, {})
end

function s_CSM_BF_BattleEndSystem:ClientFixAttribute(bVictory, characterData, characterTemporaryLiquid)
  local battleAttribute = self:GetOtherSubModule("BattleAttribute")
  if not battleAttribute then
    _SP.Logger.LogWarn("s_CSM_BF_BattleEndSystem:ClientFixAttribute battleAttribute is nil")
    return
  end
  if nil ~= characterTemporaryLiquid then
    battleAttribute:GetSubModuleSystem("MainData"):OnElementAttributeChange(characterTemporaryLiquid)
  end
  local battleFieldSystem = self:GetSubModuleOtherSystem("BattleFieldSystem")
  if not battleFieldSystem then
    _SP.Logger.LogWarn("s_CSM_BF_BattleEndSystem:ClientFixAttribute battleFieldSystem is nil")
    return
  end
  local rowConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BattleFailed, 1)
  if nil == rowConfig then
    _SP.Logger.LogCfgError("C_BattleFailed", 1, nil, "s_CSM_BF_BattleEndSystem:ClientFixAttribute rowConfig is nil")
    return
  end
  local lastBattleFieldType = battleFieldSystem:GetLastBattleFieldType()
  if lastBattleFieldType == _SP.DataManager.DataEnumTypeConfig.BattleTypeEnum.BossWar then
    for _, characterInfo in pairs(characterData) do
      characterInfo.remain_hp_ratio = 10000
      self:ApplyCharacterDataToAttribute(characterInfo.character_id, characterInfo.remain_hp_ratio, characterInfo.permanent_liquid)
    end
  elseif bVictory then
    for _, characterInfo in pairs(characterData) do
      if 1 == characterInfo.character_id and characterInfo.remain_hp_ratio <= 1 then
        characterInfo.remain_hp_ratio = rowConfig.MainCharacterDieRebirthRatio
      end
      self:ApplyCharacterDataToAttribute(characterInfo.character_id, characterInfo.remain_hp_ratio, characterInfo.permanent_liquid)
    end
  else
    for _, characterInfo in pairs(characterData) do
      characterInfo.remain_hp_ratio = rowConfig.AllTeamDieRebirthRatio
      self:ApplyCharacterDataToAttribute(characterInfo.character_id, characterInfo.remain_hp_ratio, characterInfo.permanent_liquid)
    end
  end
end

function s_CSM_BF_BattleEndSystem:OnUnInitialize()
  _SP.WorldStateSystem:UnRegisterOnWorldStateLeave(self.leaveStateHandle)
end

function s_CSM_BF_BattleEndSystem:ApplyCharacterDataToAttribute(characterID, HPRatio, permanentLiquid)
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogError("s_CSM_BF_BattleEndSystem:PlayerDetailDataModule is nil")
  else
    PlayerDetailDataModule:SetCharacterHPAndPermanentLiquid(characterID, HPRatio, permanentLiquid)
  end
end

function s_CSM_BF_BattleEndSystem:OnBattlePostFight(BattleResult)
  if false == BattleResult then
    return
  end
  local battleFieldSystem = self:GetSubModuleOtherSystem("BattleFieldSystem")
  if not battleFieldSystem then
    _SP.Logger.LogWarn("s_CSM_BF_BattleEndSystem:OnClickRebirth battleFieldSystem is nil")
    return
  end
  local NPCEnterBattle = self:GetOtherSubModule("NPCEnterBattle")
  if not NPCEnterBattle then
    _SP.Logger.LogWarn("s_CSM_BF_BattleEndSystem:OnBattlePostFight NPCEnterBattle is nil")
    return
  end
  local lastBattleFieldType = battleFieldSystem:GetLastBattleFieldType()
  if lastBattleFieldType == _SP.DataManager.DataEnumTypeConfig.BattleTypeEnum.BossWar then
    self:SendBattleEndReport(true)
    NPCEnterBattle:ForceExitBattleRole()
  end
end

return s_CSM_BF_BattleEndSystem
