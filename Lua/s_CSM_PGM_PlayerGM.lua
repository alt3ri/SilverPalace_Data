local s_CSM_PGM_PlayerGM = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local CONSTELLATION_EFFECT_AFFIX_ID = 99

function s_CSM_PGM_PlayerGM:OnConstruct(waitingList)
end

function s_CSM_PGM_PlayerGM:OnInitialize(waitingList)
  self._bPlayerAttributeMax = false
  self._bPlayerAttributeMaxApplied = false
end

function s_CSM_PGM_PlayerGM:OnInitializeNetworkData(waitingList)
end

function s_CSM_PGM_PlayerGM:OnActive()
  local BattleFieldModule = self:GetOtherSubModule("BattleFieldModule")
  if nil == BattleFieldModule then
    _SP.Logger.LogWarn("s_CSM_PGM_PlayerGM:OnActive() BattleFieldModule is nil")
    return
  end
  self.StartBattleFieldHandle = BattleFieldModule:RegisterOnStartBattleField(self, self.OnStartBattleField)
end

function s_CSM_PGM_PlayerGM:OnClear(waitingList)
  local BattleFieldModule = self:GetOtherSubModule("BattleFieldModule")
  if nil ~= BattleFieldModule and nil ~= self.StartBattleFieldHandle then
    BattleFieldModule:UnregisterOnStartBattleField(self.StartBattleFieldHandle)
    self.StartBattleFieldHandle = nil
  end
  self:ResetData()
end

function s_CSM_PGM_PlayerGM:OnUnInitialize()
end

function s_CSM_PGM_PlayerGM:ChangePlayerLevel(PlayerLevel)
  local Level = tonumber(PlayerLevel)
  if not Level then
    _SP.Logger.LogError("s_CSM_PGM_PlayerGM:ChangePlayerLevel level must be a number.")
    return
  end
  local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
  if RoleManagerModule then
    local CurrentCharacterInstID = RoleManagerModule:GetCurrentCharacterInstID()
    RoleManagerModule:GetSubModuleSystem("CharacterOperatorSystem"):GM_LocalSetCharacterLevel(CurrentCharacterInstID, Level)
  end
end

function s_CSM_PGM_PlayerGM:ChangePlayerConstellation(ConstellationLevel)
  local Level = tonumber(ConstellationLevel)
  if not Level then
    _SP.Logger.LogError("s_CSM_PGM_PlayerGM:ChangePlayerConstellation constellation level must be a number.")
    return
  end
  local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
  if RoleManagerModule then
    local CurrentCharacterInstID = RoleManagerModule:GetCurrentCharacterInstID()
    RoleManagerModule:GetSubModuleSystem("CharacterOperatorSystem"):GM_LocalSetCharacterConstellation(CurrentCharacterInstID, Level)
  end
end

function s_CSM_PGM_PlayerGM:ToggleConstellationEffectAffix(state)
  local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
  if nil == RoleManagerModule then
    _SP.Logger.LogWarn("s_CSM_PGM_PlayerGM:ToggleConstellationEffectAffix RoleManagerModule is nil")
    return
  end
  local CurrentCharacterInstID = RoleManagerModule:GetCurrentCharacterInstID()
  self:SetGMAffixEnable(CurrentCharacterInstID, CONSTELLATION_EFFECT_AFFIX_ID, state)
end

function s_CSM_PGM_PlayerGM:SetGMAffixEnable(character_inst_id, affix_id, bEnable)
  if nil == character_inst_id or 0 == character_inst_id then
    _SP.Logger.LogError("s_CSM_PGM_PlayerGM:SetGMAffixEnable: invalid character instance id = %s", tostring(character_inst_id))
    return
  end
  local target_affix_id = math.tointeger(tonumber(affix_id))
  if nil == target_affix_id or target_affix_id <= 0 then
    _SP.Logger.LogError("s_CSM_PGM_PlayerGM:SetGMAffixEnable: invalid affix id = %s", tostring(affix_id))
    return
  end
  local RoleManagerSystem = self:GetRoleManagerSystem()
  if nil == RoleManagerSystem then
    _SP.Logger.LogError("s_CSM_PGM_PlayerGM:SetGMAffixEnable: RoleManagerSystem is nil")
    return
  end
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil == PlayerDetailDataModule then
    _SP.Logger.LogError("s_CSM_PGM_PlayerGM:SetGMAffixEnable: PlayerDetailData module not found")
    return
  end
  local AffixSubModule = self:GetOtherSubModule("Affix")
  if nil == AffixSubModule then
    _SP.Logger.LogError("s_CSM_PGM_PlayerGM:SetGMAffixEnable: AffixSubModule is nil")
    return
  end
  local character_id = PlayerDetailDataModule:GetCharacterIDByInstID(character_inst_id)
  if nil == character_id or 0 == character_id then
    _SP.Logger.LogError("s_CSM_PGM_PlayerGM:SetGMAffixEnable: character id not found by inst id = %s", tostring(character_inst_id))
    return
  end
  AffixSubModule:Debug_ClearGMAffix(character_id)
  if bEnable then
    AffixSubModule:Debug_AddGMAffix(character_id, target_affix_id)
  end
  RoleManagerSystem:ReleaseCharacterAffixByInstID(character_inst_id)
  local CharacterAffixIDs = AffixSubModule:CollectAffixByCharacterInstID({character_inst_id})
  local UEAffixInitDataArray = UE.TArray(UE.FSPAffixInitData())
  local UEAffixInitData = UE.FSPAffixInitData()
  for instID, AffixIDs in pairs(CharacterAffixIDs) do
    local UEAffixIDArray = UE.TArray(0)
    for _, affixID in ipairs(AffixIDs) do
      UEAffixIDArray:Add(affixID)
    end
    UEAffixInitData.InstID = instID
    UEAffixInitData.AffixIDs = UEAffixIDArray
    UEAffixInitDataArray:Add(UEAffixInitData)
  end
  RoleManagerSystem:InitCharacterAffix(UEAffixInitDataArray)
  _SP.Logger.LogFormat("s_CSM_PGM_PlayerGM:SetGMAffixEnable: InstID = %s, AffixID = %d, Enable = %s", tostring(character_inst_id), target_affix_id, tostring(bEnable))
end

function s_CSM_PGM_PlayerGM:SetPlayerInfiniteReactorEnergy(state)
  local NPCDebugSystem = self:GetNPCDebugSystem()
  if nil == NPCDebugSystem then
    _SP.Logger.LogWarn("s_CSM_PGM_PlayerGM:SetPlayerInfiniteReactorEnergy NPCDebugSystem is nil")
    return
  end
  NPCDebugSystem:ExecuteSetPlayerInfiniteReactorEnergy(state)
end

function s_CSM_PGM_PlayerGM:SetPlayerInfiniteStamina(state)
  local NPCDebugSystem = self:GetNPCDebugSystem()
  if nil == NPCDebugSystem then
    _SP.Logger.LogWarn("s_CSM_PGM_PlayerGM:SetPlayerInfiniteStamina NPCDebugSystem is nil")
    return
  end
  NPCDebugSystem:ExecuteSetPlayerInfiniteStamina(state)
end

function s_CSM_PGM_PlayerGM:SetWeaponDepotEnergyUnlimited(state)
end

function s_CSM_PGM_PlayerGM:SetPlayerInvincible(state)
  local NPCDebugSystem = self:GetNPCDebugSystem()
  if nil == NPCDebugSystem then
    _SP.Logger.LogWarn("s_CSM_PGM_PlayerGM:SetPlayerInvincible NPCDebugSystem is nil")
    return
  end
  NPCDebugSystem:ExecuteSetPlayerInvincible(state)
end

function s_CSM_PGM_PlayerGM:SetPlayerSuperArmor(state)
  local NPCDebugSystem = self:GetNPCDebugSystem()
  if nil == NPCDebugSystem then
    _SP.Logger.LogWarn("s_CSM_PGM_PlayerGM:SetPlayerSuperArmor NPCDebugSystem is nil")
    return
  end
  NPCDebugSystem:ExecuteSetPlayerSuperArmor(state)
end

function s_CSM_PGM_PlayerGM:SetPlayerPerfectDodge(state)
end

function s_CSM_PGM_PlayerGM:ToggleExecutionSkillUnlimited(state)
  local NPCDebugSystem = self:GetNPCDebugSystem()
  if nil == NPCDebugSystem then
    _SP.Logger.LogWarn("s_CSM_PGM_PlayerGM:ToggleExecutionSkillUnlimited NPCDebugSystem is nil")
    return
  end
  NPCDebugSystem:ExecuteToggleExecutionSkillUnlimited(state)
end

function s_CSM_PGM_PlayerGM:SetPlayerUnlimitedUltimate(state)
end

function s_CSM_PGM_PlayerGM:ChangePlayerAttribute(AttributeName, Value)
  local NPCDebugSystem = self:GetNPCDebugSystem()
  if nil == NPCDebugSystem then
    _SP.Logger.LogWarn("s_CSM_PGM_PlayerGM:ChangePlayerAttribute NPCDebugSystem not found")
    return
  end
  if not AttributeName or "" == AttributeName then
    _SP.Logger.LogError("s_CSM_PGM_PlayerGM Please select AttributeType.")
    return
  end
  local AttributeValue = tonumber(Value)
  if not AttributeValue then
    _SP.Logger.LogError("s_CSM_PGM_PlayerGM AttributeValue must be a number.")
    return
  end
  local AttributeMap = self:GetGMAttributeNameMap()
  local AttributeType = AttributeMap[AttributeName]
  if not AttributeType then
    _SP.Logger.LogError("s_CSM_PGM_PlayerGM Invalid AttributeName: " .. tostring(AttributeName))
    return
  end
  NPCDebugSystem:ExecuteChangePlayerAttribute(AttributeType, AttributeValue)
end

function s_CSM_PGM_PlayerGM:SetPlayerAttributeMax(state)
  if self._bPlayerAttributeMax == state then
    return
  end
  self._bPlayerAttributeMax = state
  self:ApplyPersistentAttributeGMs()
end

function s_CSM_PGM_PlayerGM:OnStartBattleField()
  self._bPlayerAttributeMaxApplied = false
  self:ApplyPersistentAttributeGMs()
end

local function IsGMAvailable(methodName)
  return _SP ~= nil and nil ~= _SP.GMSystem and type(_SP.GMSystem[methodName]) == "function"
end

local function TryCallGM(FuncName)
  if IsGMAvailable(FuncName) then
    _SP.GMSystem[FuncName]()
  end
end

local ATTRIBUTE_MAX_VALUE = 900000000

function s_CSM_PGM_PlayerGM:ChangeAllPlayerAttribute(AttributeType, DeltaValue)
end

function s_CSM_PGM_PlayerGM:ApplyPersistentAttributeGMs()
  if self._bPlayerAttributeMax then
    if self._bPlayerAttributeMaxApplied then
      return
    end
    TryCallGM("Attribute_Debug_ChangeCharacterAttackToMAX")
    self:ChangeAllPlayerAttribute("DEF", ATTRIBUTE_MAX_VALUE)
    self:ChangeAllPlayerAttribute("MaxHP", ATTRIBUTE_MAX_VALUE)
    self:ChangeAllPlayerAttribute("HP", ATTRIBUTE_MAX_VALUE)
    self._bPlayerAttributeMaxApplied = true
  else
    if not self._bPlayerAttributeMaxApplied then
      return
    end
    TryCallGM("Attribute_Debug_RevertCharacterAttackToMAX")
    self:ChangeAllPlayerAttribute("DEF", -ATTRIBUTE_MAX_VALUE)
    self:ChangeAllPlayerAttribute("MaxHP", -ATTRIBUTE_MAX_VALUE)
    self._bPlayerAttributeMaxApplied = false
  end
end

function s_CSM_PGM_PlayerGM:TriggerPlayerHit(AttackInfoID, MonsterInstanceID)
  local NPCDebugSystem = self:GetNPCDebugSystem()
  if nil == NPCDebugSystem then
    _SP.Logger.LogWarn("s_CSM_PGM_PlayerGM:TriggerPlayerHit NPCDebugSystem not found")
    return
  end
  if not tonumber(AttackInfoID) then
    _SP.Logger.LogError("[AttackInfo] s_CSM_PGM_PlayerGM Please input AttackInfoID")
    return
  end
  NPCDebugSystem:ExecutePlayerHit(tonumber(AttackInfoID), tonumber(MonsterInstanceID))
end

function s_CSM_PGM_PlayerGM:GetGMEditableAttributeConfig()
  if self._GMEditableAttributeConfig then
    return self._GMEditableAttributeConfig
  end
  local Config = self.ParentSubModule.SubModuleConfig.GMEditableAttributeConfig
  if not Config then
    _SP.Logger.LogWarn("s_CSM_PGM_PlayerGM GMEditableAttributeConfig not found in SMC")
    self._GMEditableAttributeConfig = {}
    return self._GMEditableAttributeConfig
  end
  self._GMEditableAttributeConfig = Config
  return self._GMEditableAttributeConfig
end

function s_CSM_PGM_PlayerGM:GetGMAttributeNameMap()
  if self._GMAttributeNameMap then
    return self._GMAttributeNameMap
  end
  self._GMAttributeNameMap = {}
  for _, cfg in ipairs(self:GetGMEditableAttributeConfig()) do
    self._GMAttributeNameMap[cfg.name] = cfg.type
  end
  return self._GMAttributeNameMap
end

function s_CSM_PGM_PlayerGM:GetRoleManagerSystem()
  local GameSystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  if nil == GameSystemManager then
    return nil
  end
  return GameSystemManager:GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
end

function s_CSM_PGM_PlayerGM:GetNPCDebugSystem()
  local GameSystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  if nil == GameSystemManager then
    return nil
  end
  return GameSystemManager:GetGameSystem(UE.USPNPCDebugSystem.StaticClass())
end

function s_CSM_PGM_PlayerGM:GetAttackSystem()
  local GameSystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  if nil == GameSystemManager then
    return nil
  end
  return GameSystemManager:GetGameSystem(UE.USPAttackSystem.StaticClass())
end

function s_CSM_PGM_PlayerGM:ResetData()
  self._GMEditableAttributeConfig = nil
  self._GMAttributeNameMap = nil
  self._bPlayerAttributeMax = false
  self._bPlayerAttributeMaxApplied = false
end

function s_CSM_PGM_PlayerGM:GMSetBattleFlowLog(state)
  local AttackSystem = self:GetAttackSystem()
  if nil == AttackSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:AttackSystem is nil"))
    return
  end
  AttackSystem:SetDebugEnable(state)
end

function s_CSM_PGM_PlayerGM:GMDrawFieldAttack(state)
  local AttackSystem = self:GetAttackSystem()
  if nil == AttackSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:AttackSystem is nil"))
    return
  end
  AttackSystem:SetDrawDebugEnable(state)
end

function s_CSM_PGM_PlayerGM:GMDrawPreSimulation(state)
  local AttackSystem = self:GetAttackSystem()
  if nil == AttackSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:AttackSystem is nil"))
    return
  end
  AttackSystem:SetDrawDebugEnable_PreSimulation(state)
end

function s_CSM_PGM_PlayerGM:GMDrawAttackEffect(state)
  local AttackSystem = self:GetAttackSystem()
  if nil == AttackSystem then
    _SP.Logger.LogWarn(string.format("GMSystem:AttackSystem is nil"))
    return
  end
  AttackSystem:SetDrawDebugEnable_AttackEffect(state)
end

function s_CSM_PGM_PlayerGM:GMToggleBattleReplay(state)
  if state then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "sp.Replay.Enabled 1")
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "sp.Replay.WriteOnEnd 1")
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "sp.Replay.FlushInterval 15")
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "sp.Replay.Enabled 0")
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "sp.Replay.WriteOnEnd 0")
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "sp.Replay.FlushInterval 0")
  end
end

return s_CSM_PGM_PlayerGM
