local s_CSM_PGM_PlayerGMUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local Player_DEBUG_GM_NAME = "PlayerGM"
local NPC_DEBUG_SYSTEM_CONFIG_PATH = "/Game/LogicRes/DevelopGame/BattleDevelop/WorldConfig/System/NPCDebug/DA_NPCDebugSystemConfig.DA_NPCDebugSystemConfig"

function s_CSM_PGM_PlayerGMUI:OnConstruct(waitingList)
end

function s_CSM_PGM_PlayerGMUI:OnInitialize(waitingList)
  self.PlayerGM = self.ParentSubModule:GetSubModuleSystem("PlayerGM")
  if self.PlayerGM == nil then
    _SP.Logger.LogWarn("s_CSM_PGM_PlayerGMUI:OnInitialize GetPlayerGM not found")
  end
end

function s_CSM_PGM_PlayerGMUI:OnCoreTick(DeltaTime)
  if _SP.IsEditor then
    self:UpdateSlomoKeyBindByTab()
  end
  self:UpdateDebugSkillBindingUI()
end

function s_CSM_PGM_PlayerGMUI:OnInitializeNetworkData(waitingList)
end

function s_CSM_PGM_PlayerGMUI:OnActive()
  self:InitPlayerGMInfo()
end

function s_CSM_PGM_PlayerGMUI:OnClear(waitingList)
  self.DebugSkillBindingUIInitialized = false
  self.DebugSkillBindingUISignature = nil
  self.DebugSkillDescriptionCache = nil
  self.NPCDebugSystemConfig = nil
end

function s_CSM_PGM_PlayerGMUI:OnUnInitialize()
end

function s_CSM_PGM_PlayerGMUI:GetPlayerGMSystem()
  return self.PlayerGM
end

function s_CSM_PGM_PlayerGMUI:InitPlayerGMInfo()
  local InputData_PlayerLevel = {
    type = "input",
    hinttext = "\231\173\137\231\186\167(\233\187\152\232\174\1641)",
    width = 300
  }
  local InputData_PlayerConstellation = {
    type = "input",
    hinttext = "\229\145\189\229\186\167\231\173\137\231\186\167(\233\187\152\232\174\1640)",
    width = 300
  }
  local CheckboxConfig = {
    {
      name = "\230\151\160\233\153\144\229\143\141\229\186\148\233\135\156\232\131\189\233\135\143",
      callback = self.GMSetPlayerInfiniteReactorEnergy
    },
    {
      name = "\230\151\160\233\153\144\228\189\147\229\138\155",
      callback = self.GMSetPlayerInfiniteStamina
    },
    {
      name = "\230\151\160\233\153\144\232\135\170\228\189\147\232\131\189\233\135\143",
      callback = self.GMSetWeaponDepotEnergyUnlimited
    },
    {
      name = "\228\184\141\229\143\151\228\188\164\229\174\179",
      callback = self.GMSetPlayerInvincible
    },
    {
      name = "\229\188\128\229\144\175\233\156\184\228\189\147",
      callback = self.GMSetPlayerSuperArmor
    },
    {
      name = "\231\178\190\233\151\170\229\188\128\229\133\179",
      callback = self.GMSetPlayerPerfectDodge
    },
    {
      name = "\230\151\160\233\153\144\229\164\132\229\134\179",
      callback = self.GMToggleExecutionSkillUnlimited
    },
    {
      name = "\230\151\160\233\153\144\229\164\167\230\139\155",
      callback = self.GMSetPlayerUnlimitedUltimate
    },
    {
      name = "\230\148\187\229\135\187\233\152\178\229\190\161\232\161\128\233\135\143Max",
      callback = self.GMSetPlayerAttributeMax
    }
  }
  for _, cfg in ipairs(CheckboxConfig) do
  end
  local boxcontent_0 = {
    "\232\174\190\231\189\174\232\167\146\232\137\178\231\173\137\231\186\167",
    "\232\174\190\231\189\174\232\167\146\232\137\178\229\145\189\229\186\167"
  }
  local scrollboxinfo_0 = {
    type = "scrollbox",
    orientation = "horizontal",
    content = boxcontent_0
  }
  local boxcontent_Constellation = {
    "6\229\145\189\231\137\185\230\149\136\229\188\128\229\133\179"
  }
  local scrollboxinfo_Constellation = {
    type = "scrollbox",
    orientation = "horizontal",
    content = boxcontent_Constellation
  }
  self:InitDebugSkillBindingUI()
  local boxcontent_SkillBinding = {
    "J\233\148\174\229\188\186\229\136\182\230\138\128\232\131\189",
    "K\233\148\174\229\188\186\229\136\182\230\138\128\232\131\189",
    "L\233\148\174\229\188\186\229\136\182\230\138\128\232\131\189"
  }
  local scrollboxinfo_SkillBinding = {
    type = "scrollbox",
    orientation = "horizontal",
    content = boxcontent_SkillBinding
  }
  local boxcontent_1 = {
    "\230\151\160\233\153\144\229\143\141\229\186\148\233\135\156\232\131\189\233\135\143",
    "\230\151\160\233\153\144\228\189\147\229\138\155",
    "\230\151\160\233\153\144\232\135\170\228\189\147\232\131\189\233\135\143",
    "\228\184\141\229\143\151\228\188\164\229\174\179"
  }
  local scrollboxinfo_1 = {
    type = "scrollbox",
    orientation = "horizontal",
    content = boxcontent_1
  }
  local boxcontent_2 = {
    "\229\188\128\229\144\175\233\156\184\228\189\147",
    "\231\178\190\233\151\170\229\188\128\229\133\179",
    "\230\151\160\233\153\144\229\164\132\229\134\179",
    "\230\151\160\233\153\144\229\164\167\230\139\155"
  }
  local scrollboxinfo_2 = {
    type = "scrollbox",
    orientation = "horizontal",
    content = boxcontent_2
  }
  local boxcontent_3 = {
    "\230\148\187\229\135\187\233\152\178\229\190\161\232\161\128\233\135\143Max"
  }
  local scrollboxinfo_3 = {
    type = "scrollbox",
    orientation = "horizontal",
    content = boxcontent_3
  }
  local PlayerGMSystem = self:GetPlayerGMSystem()
  if nil ~= PlayerGMSystem then
    local tbAttributeConfig = PlayerGMSystem:GetGMEditableAttributeConfig()
    local ChangeAttributeText = "\229\177\158\230\128\167\230\155\180\230\148\185"
    local elements = {}
    for _, cfg in ipairs(tbAttributeConfig) do
      table.insert(elements, cfg.name)
    end
    local AttributeComboBox = {type = "combobox", elements = elements}
    local InputData_ChangeValue = {
      type = "input",
      hinttext = "",
      width = 300
    }
  end
  local InputData_AttackInfoID = {
    type = "input",
    hinttext = "AttackInfoID",
    width = 400
  }
  local InputData_MonsterInstanceID = {
    type = "input",
    hinttext = "MonsterInstanceID",
    width = 500
  }
  local HitButtons = {
    "\229\143\151\229\135\1871",
    "\229\143\151\229\135\1872",
    "\229\143\151\229\135\1873"
  }
  for _, HitText in ipairs(HitButtons) do
  end
  self.bEnableSlomoKey = true
  self.SlomoValue = 0.2
  local EnableSlomoText = "\229\188\128\229\144\175\230\140\137\233\148\174Slomo"
  local InputData_SlomoValue = {
    type = "input",
    hinttext = "\233\187\152\232\174\1640.2",
    width = 300
  }
  local DisableSlomoText = "\229\133\179\233\151\173\230\140\137\233\148\174Slomo"
  local boxcontent_Slomo = {
    "\229\188\128\229\144\175\230\140\137\233\148\174Slomo",
    "\229\133\179\233\151\173\230\140\137\233\148\174Slomo"
  }
  local scrollboxinfo_Slomo = {
    type = "scrollbox",
    orientation = "horizontal",
    content = boxcontent_Slomo
  }
  local AttackCheckboxConfig = {
    {
      name = "\230\148\187\233\152\178\230\151\165\229\191\151\229\188\128\229\133\179",
      callback = self.GMSetBattleFlowLog
    },
    {
      name = "FieldAttackTrace\229\188\128\229\133\179",
      callback = self.GMDrawFieldAttack
    },
    {
      name = "PreSimulationTrace\229\188\128\229\133\179",
      callback = self.GMDrawPreSimulation
    },
    {
      name = "AttackEffect\229\188\128\229\133\179",
      callback = self.GMDrawAttackEffect
    },
    {
      name = "Replay\230\136\152\230\150\151\231\187\147\230\157\159\229\134\153\231\155\152\229\188\128\229\133\179",
      callback = self.GMToggleBattleReplay
    }
  }
  for _, cfg in ipairs(AttackCheckboxConfig) do
  end
  local boxcontent_attack = {
    "\230\148\187\233\152\178\230\151\165\229\191\151\229\188\128\229\133\179",
    "FieldAttackTrace\229\188\128\229\133\179",
    "PreSimulationTrace\229\188\128\229\133\179",
    "AttackEffect\229\188\128\229\133\179",
    "Replay\230\136\152\230\150\151\231\187\147\230\157\159\229\134\153\231\155\152\229\188\128\229\133\179"
  }
  local scrollboxinfo_attack = {
    type = "scrollbox",
    orientation = "horizontal",
    content = boxcontent_attack
  }
end

function s_CSM_PGM_PlayerGMUI:GetNPCDebugSystemConfig()
  if self.NPCDebugSystemConfig ~= nil then
    return self.NPCDebugSystemConfig
  end
  local NPCDebugSystem = _SP.GetSPGameSystem(UE.USPNPCDebugSystem)
  if nil == NPCDebugSystem then
    return nil
  end
  NPCDebugSystem:LoadNPCDebugSystemData(NPC_DEBUG_SYSTEM_CONFIG_PATH)
  self.NPCDebugSystemConfig = UE.LoadObject(NPC_DEBUG_SYSTEM_CONFIG_PATH)
  return self.NPCDebugSystemConfig
end

function s_CSM_PGM_PlayerGMUI:GetCurrentCharacterSkillOptions()
  local SkillIDArray = UE.USPSkillManageSystem.GetCurrentCharacterSkillIDList(_SP.GetWorld())
  if nil == SkillIDArray then
    return {}, false, {}
  end
  local SkillIDList = SkillIDArray:ToTable()
  if nil == SkillIDList then
    return {}, false, {}
  end
  local SkillIDSet = {}
  local SkillNameByID = {}
  local SkillDescriptionCache = self.DebugSkillDescriptionCache
  if nil == SkillDescriptionCache then
    SkillDescriptionCache = {}
    self.DebugSkillDescriptionCache = SkillDescriptionCache
  end
  for _, SkillKey in ipairs(SkillIDList) do
    local SkillID = tonumber(SkillKey)
    if nil ~= SkillID and SkillID >= 0 then
      SkillIDSet[SkillID] = true
      local SkillDescription = SkillDescriptionCache[SkillID]
      if nil == SkillDescription or "" == SkillDescription then
        SkillDescription = tostring(UE.USPSkillManageSystem.GetSkillDescription(_SP.GetWorld(), SkillID) or "")
        if "" ~= SkillDescription then
          SkillDescriptionCache[SkillID] = SkillDescription
        end
      end
      SkillNameByID[SkillID] = SkillDescription or ""
    end
  end
  local SkillIDs = {}
  for SkillID in pairs(SkillIDSet) do
    table.insert(SkillIDs, SkillID)
  end
  table.sort(SkillIDs)
  local SkillOptions = {}
  local SkillOptionByID = {}
  for _, SkillID in ipairs(SkillIDs) do
    local SkillName = SkillNameByID[SkillID]
    if nil == SkillName or "" == SkillName then
      SkillName = "Skill"
    end
    local SkillOption = string.format("%s | %d", SkillName, SkillID)
    table.insert(SkillOptions, SkillOption)
    SkillOptionByID[SkillID] = SkillOption
  end
  return SkillOptions, #SkillIDs > 0, SkillOptionByID
end

function s_CSM_PGM_PlayerGMUI:InitDebugSkillBindingUI()
  local Config = self:GetNPCDebugSystemConfig()
  local Settings = nil ~= Config and Config.DebugKeyBindings or nil
  local SkillOptions, bSkillListValid, SkillOptionByID = self:GetCurrentCharacterSkillOptions()
  local BindingFields = {
    "JSkillID",
    "KSkillID",
    "LSkillID"
  }
  local BindingValueNames = {}
  local SkillOptionSet = {}
  for SkillID in pairs(SkillOptionByID) do
    SkillOptionSet[tostring(SkillID)] = true
  end
  local bSettingsChanged = false
  for Index, FieldName in ipairs(BindingFields) do
    local SkillID = tonumber(nil ~= Settings and Settings[FieldName] or -1) or -1
    if bSkillListValid and SkillID >= 0 and not SkillOptionSet[tostring(SkillID)] then
      SkillID = -1
      if nil ~= Settings then
        Settings[FieldName] = SkillID
        bSettingsChanged = true
      end
    end
    BindingValueNames[Index] = SkillID >= 0 and (SkillOptionByID[SkillID] or "options") or "options"
  end
  if nil ~= Config and nil ~= Settings and bSettingsChanged then
    Config.DebugKeyBindings = Settings
  end
  if not self.DebugSkillBindingUIInitialized then
    self.DebugSkillBindingUIInitialized = true
  else
  end
  self.DebugSkillBindingUISignature = table.concat(SkillOptions, ",") .. "|" .. table.concat(BindingValueNames, ",")
end

function s_CSM_PGM_PlayerGMUI:UpdateDebugSkillBindingUI()
  if not self.DebugSkillBindingUIInitialized then
    return
  end
  local GMModule = self:GetOtherSubModule("GMSubModule")
  if nil == GMModule or GMModule:GetDebugPanelMainTabName() ~= Player_DEBUG_GM_NAME then
    return
  end
  local SkillOptions, _, SkillOptionByID = self:GetCurrentCharacterSkillOptions()
  local Config = self:GetNPCDebugSystemConfig()
  local Settings = nil ~= Config and Config.DebugKeyBindings or nil
  local CurrentValues = {
    tonumber(nil ~= Settings and Settings.JSkillID or -1) or -1,
    tonumber(nil ~= Settings and Settings.KSkillID or -1) or -1,
    tonumber(nil ~= Settings and Settings.LSkillID or -1) or -1
  }
  local CurrentValueNames = {}
  for _, SkillID in ipairs(CurrentValues) do
    table.insert(CurrentValueNames, SkillID >= 0 and (SkillOptionByID[SkillID] or "options") or "options")
  end
  local Signature = table.concat(SkillOptions, ",") .. "|" .. table.concat(CurrentValueNames, ",")
  if Signature ~= self.DebugSkillBindingUISignature then
    self:InitDebugSkillBindingUI()
  end
end

function s_CSM_PGM_PlayerGMUI:SetDebugSkillBinding(FieldName, SkillID)
  local Config = self:GetNPCDebugSystemConfig()
  if nil == Config then
    _SP.Logger.LogWarn("s_CSM_PGM_PlayerGMUI: NPCDebugSystemConfig not found")
    return
  end
  local ParsedSkillID = -1
  local SkillOption = nil ~= SkillID and tostring(SkillID) or ""
  if "" ~= SkillOption and "options" ~= SkillOption then
    ParsedSkillID = tonumber(string.match(SkillOption, "([%-]?%d+)%s*$"))
    if nil == ParsedSkillID or ParsedSkillID < 0 or 0 ~= ParsedSkillID % 1 then
      _SP.Logger.LogWarn(string.format("Invalid debug skill ID: %s", tostring(SkillID)))
      return
    end
  end
  local Settings = Config.DebugKeyBindings
  if nil == Settings then
    return
  end
  Settings[FieldName] = ParsedSkillID
  Config.DebugKeyBindings = Settings
  self.DebugSkillBindingUISignature = nil
end

function s_CSM_PGM_PlayerGMUI:GMSetJSkillBinding(SkillID)
  self:SetDebugSkillBinding("JSkillID", SkillID)
end

function s_CSM_PGM_PlayerGMUI:GMSetKSkillBinding(SkillID)
  self:SetDebugSkillBinding("KSkillID", SkillID)
end

function s_CSM_PGM_PlayerGMUI:GMSetLSkillBinding(SkillID)
  self:SetDebugSkillBinding("LSkillID", SkillID)
end

function s_CSM_PGM_PlayerGMUI:GMChangePlayerLevel(PlayerLevel)
  if self.PlayerGM ~= nil then
    self.PlayerGM:ChangePlayerLevel(PlayerLevel)
  end
end

function s_CSM_PGM_PlayerGMUI:GMChangePlayerConstellation(ConstellationLevel)
  if self.PlayerGM ~= nil then
    self.PlayerGM:ChangePlayerConstellation(ConstellationLevel)
  end
end

function s_CSM_PGM_PlayerGMUI:GMToggleConstellationEffectAffix(state)
  if self.PlayerGM ~= nil then
    self.PlayerGM:ToggleConstellationEffectAffix(state)
  end
end

function s_CSM_PGM_PlayerGMUI:GMSetPlayerInfiniteReactorEnergy(state)
  if self.PlayerGM ~= nil then
    self.PlayerGM:SetPlayerInfiniteReactorEnergy(state)
  end
end

function s_CSM_PGM_PlayerGMUI:GMSetPlayerInfiniteStamina(state)
  if self.PlayerGM ~= nil then
    self.PlayerGM:SetPlayerInfiniteStamina(state)
  end
end

function s_CSM_PGM_PlayerGMUI:GMSetWeaponDepotEnergyUnlimited(state)
  if self.PlayerGM ~= nil then
    self.PlayerGM:SetWeaponDepotEnergyUnlimited(state)
  end
end

function s_CSM_PGM_PlayerGMUI:GMSetPlayerInvincible(state)
  if self.PlayerGM ~= nil then
    self.PlayerGM:SetPlayerInvincible(state)
  end
end

function s_CSM_PGM_PlayerGMUI:GMSetPlayerSuperArmor(state)
  if self.PlayerGM ~= nil then
    self.PlayerGM:SetPlayerSuperArmor(state)
  end
end

function s_CSM_PGM_PlayerGMUI:GMSetPlayerPerfectDodge(state)
  if _SP.IsEditor and self.PlayerGM ~= nil then
    self.PlayerGM:SetPlayerPerfectDodge(state)
  end
end

function s_CSM_PGM_PlayerGMUI:GMToggleExecutionSkillUnlimited(state)
  if self.PlayerGM ~= nil then
    self.PlayerGM:ToggleExecutionSkillUnlimited(state)
  end
end

function s_CSM_PGM_PlayerGMUI:GMSetPlayerUnlimitedUltimate(state)
  if _SP.IsEditor and self.PlayerGM ~= nil then
    self.PlayerGM:SetPlayerUnlimitedUltimate(state)
  end
end

function s_CSM_PGM_PlayerGMUI:GMSetPlayerAttributeMax(state)
  if self.PlayerGM ~= nil then
    self.PlayerGM:SetPlayerAttributeMax(state)
  end
end

function s_CSM_PGM_PlayerGMUI:GMChangePlayerAttribute(ChangeAttributeType, ChangeValue)
  if self.PlayerGM ~= nil then
    self.PlayerGM:ChangePlayerAttribute(ChangeAttributeType, ChangeValue)
  end
end

function s_CSM_PGM_PlayerGMUI:GMTriggerPlayerHit(AttackInfoID, MonsterInstanceID)
  if _SP.IsEditor and self.PlayerGM ~= nil then
    self.PlayerGM:TriggerPlayerHit(AttackInfoID, MonsterInstanceID)
  end
end

function s_CSM_PGM_PlayerGMUI:GMEnableSlomoKey(SlomoValue)
  if _SP.IsEditor then
    self.SlomoValue = tonumber(SlomoValue) or self.SlomoValue
    self.bEnableSlomoKey = true
  end
end

function s_CSM_PGM_PlayerGMUI:GMDisableSlomoKey()
  if _SP.IsEditor then
    self.bEnableSlomoKey = false
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "Slomo 1")
  end
end

function s_CSM_PGM_PlayerGMUI:OnSlomoKeyPressed()
  if _SP.IsEditor and self.bEnableSlomoKey then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "Slomo " .. self.SlomoValue)
  end
end

function s_CSM_PGM_PlayerGMUI:OnSlomoKeyReleased()
  if _SP.IsEditor then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "Slomo 1")
  end
end

function s_CSM_PGM_PlayerGMUI:UpdateSlomoKeyBindByTab()
  local GMModule = self:GetOtherSubModule("GMSubModule")
  if not GMModule then
    return
  end
  local MainTabName = GMModule:GetDebugPanelMainTabName()
  local bNowInTab = MainTabName == Player_DEBUG_GM_NAME
  if bNowInTab and not self.bInNPCDebugTab then
    self:BindSlomoKey()
  elseif not bNowInTab and self.bInNPCDebugTab then
    self:UnbindSlomoKey()
  end
  self.bInNPCDebugTab = bNowInTab
end

function s_CSM_PGM_PlayerGMUI:BindSlomoKey()
  if self.bSlomoKeyBound then
    return
  end
  local InputSubModule = self:GetOtherSubModule("InputSystem")
  if not InputSubModule then
    return
  end
  self.SlomoKeyPressedHandle = InputSubModule:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.Fighting, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_CapsLK, UE.ESPInputTriggerType.Pressed, self, self.OnSlomoKeyPressed)
  self.SlomoKeyReleasedHandle = InputSubModule:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.Fighting, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_CapsLK, UE.ESPInputTriggerType.Released, self, self.OnSlomoKeyReleased)
  self.bSlomoKeyBound = true
end

function s_CSM_PGM_PlayerGMUI:UnbindSlomoKey()
  if not self.bSlomoKeyBound then
    return
  end
  local InputSubModule = self:GetOtherSubModule("InputSystem")
  if InputSubModule then
    if self.SlomoKeyPressedHandle then
      InputSubModule:UnBindLogicKeyEvent(self.SlomoKeyPressedHandle)
    end
    if self.SlomoKeyReleasedHandle then
      InputSubModule:UnBindLogicKeyEvent(self.SlomoKeyReleasedHandle)
    end
  end
  self.SlomoKeyPressedHandle = nil
  self.SlomoKeyReleasedHandle = nil
  self.bSlomoKeyBound = false
end

function s_CSM_PGM_PlayerGMUI:GMSetBattleFlowLog(state)
  if self.PlayerGM ~= nil then
    self.PlayerGM:GMSetBattleFlowLog(state)
  end
end

function s_CSM_PGM_PlayerGMUI:GMDrawFieldAttack(state)
  if self.PlayerGM ~= nil then
    self.PlayerGM:GMDrawFieldAttack(state)
  end
end

function s_CSM_PGM_PlayerGMUI:GMDrawPreSimulation(state)
  if self.PlayerGM ~= nil then
    self.PlayerGM:GMDrawPreSimulation(state)
  end
end

function s_CSM_PGM_PlayerGMUI:GMDrawAttackEffect(state)
  if self.PlayerGM ~= nil then
    self.PlayerGM:GMDrawAttackEffect(state)
  end
end

function s_CSM_PGM_PlayerGMUI:GMToggleBattleReplay(state)
  if self.PlayerGM ~= nil then
    self.PlayerGM:GMToggleBattleReplay(state)
  end
end

return s_CSM_PGM_PlayerGMUI
