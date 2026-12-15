local s_MT_AI_AITrainingSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ENPCDebugCommand = UE.ENPCDebugCommand

function s_MT_AI_AITrainingSystem:OnConstruct(WaitingList)
  self:RegisterAllEvents()
end

function s_MT_AI_AITrainingSystem:OnInitialize(WaitingList)
  if self.bBattleMonsterSystemConfigLoaded then
    self:_DoInitialize()
  else
    self._InitializeTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self._OnWaitConfigLoadTick)
  end
  self:SetConfirmAndPause()
end

function s_MT_AI_AITrainingSystem:SetConfirmAndPause()
  self.ConfirmAndPauseModule = self.ParentSubModule:GetOtherSubModule("ConfirmAndPause")
  if self.ConfirmAndPauseModule ~= nil then
    local PopupDialogParams = {
      PauseType = _SP.DataManager.DataEnumTypeConfig.PauseType.BigWorldBattle,
      LuaObject = self,
      BattlePauseParamFunc = self.GetPauseParam,
      PauseButtonCallback = self.PauseButtonCallBack
    }
    self.PauseHandle = self.ConfirmAndPauseModule:SetPauseParam(PopupDialogParams)
  end
end

function s_MT_AI_AITrainingSystem:GetPauseParam()
  return nil, _SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_WEEK_DUNGEON, 2222
end

function s_MT_AI_AITrainingSystem:PauseButtonCallBack(PauseButtonEnum)
end

function s_MT_AI_AITrainingSystem:_OnWaitConfigLoadTick(DeltaTime)
  if self.bBattleMonsterSystemConfigLoaded then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._InitializeTickHandle)
    self._InitializeTickHandle = nil
    self:_DoInitialize()
  end
end

function s_MT_AI_AITrainingSystem:_DoInitialize()
  local NPCDebugSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPNPCDebugSystem.StaticClass())
  if nil ~= NPCDebugSystem then
    NPCDebugSystem:LoadNPCDebugSystemData(self.ParentSubModule.SubModuleConfig.NPCDebugSystemConfigPath)
    self:SetDebugSettings()
  end
  self:ResetGMInfo()
  self:ToggleBattleReplay(true)
  _SP.WorldStateSystem:OnBattleStartDirectly()
end

function s_MT_AI_AITrainingSystem:OnActive(WaitingList)
  local NPCDebugSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPNPCDebugSystem.StaticClass())
  if nil == NPCDebugSystem then
    _SP.Logger.LogWarn(string.format("s_MT_AI_AITrainingSystem:OnActive GetNPCDebugSystemUE not found"))
    return
  end
  NPCDebugSystem:LoadBattleLevel()
  local RoleManagerSubModule = self.ParentSubModule:GetOtherSubModule("RoleManager")
  local NPCEnterBattle = self.ParentSubModule:GetOtherSubModule("NPCEnterBattle")
  if nil ~= RoleManagerSubModule and nil ~= NPCEnterBattle then
    local CharacterOperatorSystem = RoleManagerSubModule:GetSubModuleSystem("CharacterOperatorSystem")
    if nil ~= CharacterOperatorSystem then
      CharacterOperatorSystem:RefreshBattleAttributesToCharacters()
      CharacterOperatorSystem:InitCharacterAffix()
    end
    NPCEnterBattle:NormalEnterBattle()
  end
  self:_RegisterLocalFightTeamChangeHandler()
  self.WaitingListHandle = WaitingList:RegisterWaitingList("s_MT_AI_AITrainingSystem:OnActive")
  if UE.USPNPCDebugSystem.IsEnableTOD_CPP(_SP.GetWorld()) then
    local tod_module = self.ParentSubModule:GetOtherSubModule("TODModule")
    if nil ~= tod_module then
      tod_module:SetTOD(UE.USPNPCDebugSystem.GetTODTime_CPP(_SP.GetWorld()), UE.USPNPCDebugSystem.GetTODWeather_CPP(_SP.GetWorld()))
    end
  end
end

function s_MT_AI_AITrainingSystem:OnClear(WaitingList)
  self:_UnRegisterLocalFightTeamChangeHandler()
  if self._InitializeTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._InitializeTickHandle)
    self._InitializeTickHandle = nil
  end
  self.bBattleMonsterSystemConfigLoaded = false
  self:ResetGMInfo()
  local NPCDebugSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPNPCDebugSystem.StaticClass())
  if nil == NPCDebugSystem then
    _SP.Logger.LogWarn(string.format("s_MT_AI_AITrainingSystem:GetNPCDebugSystemUE not found"))
    return
  end
  NPCDebugSystem:ResetData()
  NPCDebugSystem:DeactivateSystem()
end

function s_MT_AI_AITrainingSystem:OnUnInitialize()
  self:_UnRegisterLocalFightTeamChangeHandler()
  self:UnregisterAllEvents()
  self:ToggleBattleReplay(false)
  if self.ConfirmAndPauseModule and self.PauseHandle then
    self.ConfirmAndPauseModule:ClearPauseParam(self.PauseHandle)
    self.PauseHandle = nil
  end
  self.ConfirmAndPauseModule = nil
end

function s_MT_AI_AITrainingSystem:RegisterAllEvents()
  self.AITrainingSystemCPPEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.BattleMonsterSystemEvent, self, self.OnBattleMonsterSystemCPPEvent)
  self.CPPEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.MonsterTrainingSystemEvent, self, self.OnMonsterTrainingCPPEvent)
  self.BattleMonsterSystemConfigLoadEvent = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnBattleMonsterConfigDataLoadFinish, self, self.OnBattleMonsterSystemConfigLoadFinish)
  self.RoleManagerStateFinishEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnRoleManagerStateFinish, self, self.OnRoleManagerStateFinish)
end

function s_MT_AI_AITrainingSystem:UnregisterAllEvents()
  _SP.CppEventCenter:UnRegisterCppEvent(self.AITrainingSystemCPPEventID)
  self.AITrainingSystemCPPEventID = nil
  _SP.CppEventCenter:UnRegisterCppEvent(self.CPPEventID)
  self.CPPEventID = nil
  _SP.CppEventCenter:UnRegisterCppEvent(self.BattleMonsterSystemConfigLoadEvent)
  self.BattleMonsterSystemConfigLoadEvent = nil
  if nil ~= self.RoleManagerStateFinishEventID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.RoleManagerStateFinishEventID)
    self.RoleManagerStateFinishEventID = nil
  end
end

function s_MT_AI_AITrainingSystem:_RegisterLocalFightTeamChangeHandler()
  self:_UnRegisterLocalFightTeamChangeHandler()
  local PlayerDetailDataModule = self.ParentSubModule:GetOtherSubModule("PlayerDetailDataModule")
  if nil == PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_MT_AI_AITrainingSystem:_RegisterLocalFightTeamChangeHandler PlayerDetailDataModule is nil")
    return
  end
  local TeamData = PlayerDetailDataModule:GetSubModuleSystem("TeamData")
  if nil == TeamData then
    _SP.Logger.LogWarn("s_MT_AI_AITrainingSystem:_RegisterLocalFightTeamChangeHandler TeamData is nil")
    return
  end
  self.TeamData = TeamData
  self.ActiveTeamCharacterChangeHandle = TeamData:RegisterOnActiveTeamCharacterChange(self, self.OnActiveTeamCharacterChange)
end

function s_MT_AI_AITrainingSystem:_UnRegisterLocalFightTeamChangeHandler()
  if self.TeamData ~= nil and nil ~= self.ActiveTeamCharacterChangeHandle then
    self.TeamData:UnRegisterOnActiveTeamCharacterChange(self.ActiveTeamCharacterChangeHandle)
  end
  self.TeamData = nil
  self.ActiveTeamCharacterChangeHandle = nil
  self.bRestoreFightStateAfterTeamUp = nil
end

function s_MT_AI_AITrainingSystem:OnActiveTeamCharacterChange()
  if _SP.NetWork:IsNetMode() or _SP.WorldStateSystem:GetCurrentWorldState() ~= UE.EWorldState.EWS_Fight then
    return
  end
  if _SP.GMSystem ~= nil and _SP.GMSystem.CharacterTeamRestoreFightStatePending then
    return
  end
  local NPCEnterBattle = self.ParentSubModule:GetOtherSubModule("NPCEnterBattle")
  if nil == NPCEnterBattle then
    _SP.Logger.LogWarn("s_MT_AI_AITrainingSystem:OnActiveTeamCharacterChange NPCEnterBattle is nil")
    return
  end
  self.bRestoreFightStateAfterTeamUp = true
  NPCEnterBattle:ForceExitBattleRole()
end

function s_MT_AI_AITrainingSystem:OnRoleManagerStateFinish(StateType)
  if StateType ~= UE.ESPRoleState.TeamUp or not self.bRestoreFightStateAfterTeamUp then
    return
  end
  self.bRestoreFightStateAfterTeamUp = nil
  local NPCEnterBattle = self.ParentSubModule:GetOtherSubModule("NPCEnterBattle")
  if nil == NPCEnterBattle then
    _SP.Logger.LogWarn("s_MT_AI_AITrainingSystem:OnRoleManagerStateFinish NPCEnterBattle is nil")
    return
  end
  local RoleManagerSubModule = self.ParentSubModule:GetOtherSubModule("RoleManager")
  if nil == RoleManagerSubModule then
    _SP.Logger.LogWarn("s_MT_AI_AITrainingSystem:OnRoleManagerStateFinish RoleManager is nil")
    return
  end
  local CharacterOperatorSystem = RoleManagerSubModule:GetSubModuleSystem("CharacterOperatorSystem")
  if nil ~= CharacterOperatorSystem then
    CharacterOperatorSystem:RefreshBattleAttributesToCharacters()
    CharacterOperatorSystem:InitCharacterAffix()
  end
  NPCEnterBattle:ForceEnterBattle()
end

function s_MT_AI_AITrainingSystem:OnMonsterTrainingCPPEvent(EventType)
  if self.WaitingListHandle ~= nil then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
  local NPCDebugSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPNPCDebugSystem.StaticClass())
  if nil ~= NPCDebugSystem then
    NPCDebugSystem:ActivateSystem()
    local BattleFieldModule = self.ParentSubModule:GetOtherSubModule("BattleFieldModule")
    if nil ~= BattleFieldModule then
      BattleFieldModule:StartBattleFieldByHandle(NPCDebugSystem:GetBattleFieldAssetLoadHandle())
    end
  end
end

function s_MT_AI_AITrainingSystem:OnBattleMonsterSystemConfigLoadFinish(EventType)
  self.bBattleMonsterSystemConfigLoaded = true
end

function s_MT_AI_AITrainingSystem:OnBattleMonsterSystemCPPEvent(EventType)
  if EventType <= 10 then
    return
  end
  local EventSubType = EventType % 10
  if 1 ~= EventSubType and 3 ~= EventSubType then
    return
  end
  local MonsterUniqueID = EventType - EventSubType
  if 1 == EventSubType then
    table.insert(self.tbBattleMonsterUid, MonsterUniqueID)
  elseif 3 == EventSubType then
    for i = #self.tbBattleMonsterUid, 1, -1 do
      if self.tbBattleMonsterUid[i] == MonsterUniqueID then
        table.remove(self.tbBattleMonsterUid, i)
        break
      end
    end
    if self.SelectMonsterUid == MonsterUniqueID then
      self:ResetSelectMonster()
      self:ChangeSelectMonsterUidChangedState(true)
    end
  end
  self:ChangeMonsterListDirtyState(true)
end

function s_MT_AI_AITrainingSystem:ResetGMInfo()
  self:ResetSelectMonster()
  self.tbBattleMonster = {}
  self.tbBattleMonsterSkill = {}
  self.tbBattleMonsterDeathSkill = {}
  self.tbBattleMonsterBodyPart = {}
  self.tbBattleMonsterUid = {}
  self.CharacterAttackInfo = {}
  self:ResetSelectAttackCharacterID()
  self.WorldGridInfo = nil
  self.DefaultBirthPosition = nil
  self.bMonsterListDirty = false
  self.bSelectMonsterUidChanged = false
  self._GMEditableAttributeConfig = nil
  self._GMAttributeNameMap = nil
  self._GMElementStateConfig = nil
  self._GMElementStateNameMap = nil
end

function s_MT_AI_AITrainingSystem:SpawnMonster(InMonsterID, Level, BirthPos2D, bSpawnByInstanceID)
  local MonsterID = tonumber(InMonsterID)
  if not MonsterID then
    _SP.Logger.LogError(string.format("Invalid MonsterArcheTypeID: %s", tostring(InMonsterID)))
    return
  end
  local MAX_MONSTER_LEVEL = 80
  local MonsterLevel = tonumber(Level) or 1
  if MonsterLevel < 1 then
    MonsterLevel = 1
  elseif MAX_MONSTER_LEVEL < MonsterLevel then
    _SP.Logger.LogError(string.format("s_MT_AI_AITrainingSystem:SpawnMonster MonsterLevel[%d] exceeds max level[%d]", MonsterLevel, MAX_MONSTER_LEVEL))
    MonsterLevel = MAX_MONSTER_LEVEL
  end
  local NPCDebugSystem = _SP.GetSPGameSystem(UE.USPNPCDebugSystem)
  if nil == NPCDebugSystem then
    _SP.Logger.LogWarn("s_MT_AI_AITrainingSystem:SpawnMonster NPCDebugSystem not found.")
    return
  end
  local CommandInfo = UE.FSPCommandInfo()
  local CommandParam = CommandInfo.CommandParam
  CommandInfo.CommandType = UE.ENPCDebugCommand.SpawnMonster
  CommandParam.NPCIDs = {MonsterID}
  CommandParam.MonsterLevel = MonsterLevel
  CommandParam.bSpawnMonsterInstance = bSpawnByInstanceID or false
  if nil ~= BirthPos2D then
    CommandParam.BirthPositions = {
      UE.FVector(BirthPos2D.X, BirthPos2D.Y, 0)
    }
    CommandParam.bSetBirthPosition = true
  else
    CommandParam.BirthPositions = {
      UE.FVector(0, 0, 0)
    }
    CommandParam.bSetBirthPosition = false
  end
  NPCDebugSystem:HandlePlayerInput(CommandInfo)
end

function s_MT_AI_AITrainingSystem:SpawnMonsterTeam(TeamID)
  local NPCDebugSystem = _SP.GetSPGameSystem(UE.USPNPCDebugSystem)
  if nil == NPCDebugSystem then
    _SP.Logger.LogWarn("s_MT_AI_AITrainingSystem:SpawnMonsterTeam NPCDebugSystem not found.")
    return
  end
  local CommandInfo = UE.FSPCommandInfo()
  CommandInfo.CommandType = UE.ENPCDebugCommand.SpawnMonsterTeam
  local CommandParam = CommandInfo.CommandParam
  CommandParam.NPCIDs = {TeamID}
  CommandParam.bSpawnMonsterInstance = true
  NPCDebugSystem:HandlePlayerInput(CommandInfo)
end

function s_MT_AI_AITrainingSystem:StartGroupAI()
  self:_SendCommand(UE.ENPCDebugCommand.StartGroupAI)
end

function s_MT_AI_AITrainingSystem:StopGroupAI()
  self:_SendCommand(UE.ENPCDebugCommand.StopGroupAI)
end

function s_MT_AI_AITrainingSystem:StrafeMove()
  self:_HandleMoveCommand(UE.ENPCDebugCommand.StrafeMove)
end

function s_MT_AI_AITrainingSystem:TPSMove()
  self:_HandleMoveCommand(UE.ENPCDebugCommand.TPSMove)
end

function s_MT_AI_AITrainingSystem:_HandleMoveCommand(CommandType)
  local CommandInfo = UE.FSPCommandInfo()
  local CommandParam = CommandInfo.CommandParam
  CommandParam.MoveTargetType = UE.ENPCMoveTargetType.TargetPoint
  CommandInfo.CommandType = CommandType
  CommandInfo.CommandParam.NPCIDs = self:GetSelectMonsterUidList()
  self:HandlePlayerInput(CommandInfo)
end

function s_MT_AI_AITrainingSystem:StopMove()
  self:_SendCommand(UE.ENPCDebugCommand.StopMove)
end

function s_MT_AI_AITrainingSystem:ResetMonsterPosition()
  self:_SendCommand(UE.ENPCDebugCommand.ResetMonsterPosition)
end

function s_MT_AI_AITrainingSystem:RecycleMonster()
  self:_SendCommand(UE.ENPCDebugCommand.RecycleMonster)
end

function s_MT_AI_AITrainingSystem:MonsterBodyPartDeath(BodyPartID)
  if "" == BodyPartID then
    _SP.Logger.LogError("Please input params.")
    return
  end
  local CommandInfo = UE.FSPCommandInfo()
  local CommandParam = CommandInfo.CommandParam
  CommandParam.BodyPartID = tonumber(BodyPartID)
  CommandParam.NPCIDs = self:GetSelectMonsterUidList()
  CommandInfo.CommandType = UE.ENPCDebugCommand.DestroyMonster
  self:HandlePlayerInput(CommandInfo)
end

function s_MT_AI_AITrainingSystem:ReleaseMonsterSkill(SkillGroupID, SkillIndex, LoopNum, LoopInterval)
  self:_ReleaseMonsterSkillInternal(UE.ENPCDebugCommand.ReleaseSkill, SkillGroupID, SkillIndex, LoopNum, LoopInterval)
end

function s_MT_AI_AITrainingSystem:ReleaseMonsterSkillByCheckRule(SkillGroupID, SkillIndex, LoopNum, LoopInterval)
  self:_ReleaseMonsterSkillInternal(UE.ENPCDebugCommand.ReleaseSkillByCheckRule, SkillGroupID, SkillIndex, LoopNum, LoopInterval)
end

function s_MT_AI_AITrainingSystem:_ReleaseMonsterSkillInternal(CommandType, SkillGroupID, SkillIndex, LoopNum, LoopInterval)
  if "" == SkillGroupID then
    _SP.Logger.LogError("Please input params.")
    return
  end
  local CommandInfo = UE.FSPCommandInfo()
  local CommandParam = CommandInfo.CommandParam
  CommandParam.SkillGroupID = tonumber(SkillGroupID)
  if "" == SkillIndex then
    CommandParam.SkillIndex = 0
  else
    CommandParam.SkillIndex = tonumber(SkillIndex)
  end
  if "" == LoopNum then
    CommandParam.bReleaseSkillLoop = true
  else
    local bReleaseSkillLoopNum = tonumber(LoopNum)
    if 1 == bReleaseSkillLoopNum then
      CommandParam.bReleaseSkillLoop = false
    else
      CommandParam.bReleaseSkillLoop = true
    end
  end
  if "" ~= LoopInterval then
    CommandParam.ReleaseSkillLoopInterval = tonumber(LoopInterval)
  end
  CommandParam.NPCIDs = self:GetSelectMonsterUidList()
  CommandInfo.CommandType = CommandType
  CommandInfo.CommandParam = CommandParam
  self:HandlePlayerInput(CommandInfo)
end

function s_MT_AI_AITrainingSystem:StopReleaseMonsterSkill()
  self:_SendCommand(UE.ENPCDebugCommand.StopReleaseMonsterSkill)
end

function s_MT_AI_AITrainingSystem:ResetSelectMonster()
  self.SelectMonsterUid = 0
  self.SelectMonsterArcheTypeID = 0
end

function s_MT_AI_AITrainingSystem:SetLockStunValue(state)
  local CommandInfo = UE.FSPCommandInfo()
  CommandInfo.CommandType = UE.ENPCDebugCommand.LockStunValue
  CommandInfo.CommandParam.bLockStunValue = state
  self:HandlePlayerInput(CommandInfo)
end

function s_MT_AI_AITrainingSystem:SetDisableStun(state)
  local CommandInfo = UE.FSPCommandInfo()
  CommandInfo.CommandType = UE.ENPCDebugCommand.DisableStun
  CommandInfo.CommandParam.bDisableStun = state
  self:HandlePlayerInput(CommandInfo)
end

function s_MT_AI_AITrainingSystem:SetInvincible(state)
  local CommandInfo = UE.FSPCommandInfo()
  CommandInfo.CommandType = UE.ENPCDebugCommand.Invincible
  CommandInfo.CommandParam.bInvincible = state
  self:HandlePlayerInput(CommandInfo)
end

function s_MT_AI_AITrainingSystem:TriggerMonsterHit(InAttackInfoID)
  if not InAttackInfoID or "" == InAttackInfoID then
    return
  end
  local AttackInfoID = tonumber(InAttackInfoID)
  if not AttackInfoID or AttackInfoID <= 0 then
    _SP.Logger.LogError("s_MT_AI_AITrainingSystem AttackInfoID is invalid.")
    return
  end
  local CommandInfo = UE.FSPCommandInfo()
  local CommandParam = CommandInfo.CommandParam
  CommandInfo.CommandType = UE.ENPCDebugCommand.MonsterHit
  CommandParam.NPCIDs = self:GetSelectMonsterUidList()
  CommandParam.MonsterAttackInfoBGIDNetIndex = AttackInfoID
  CommandParam.AttackCharacterID = tonumber(self.SelectAttackCharacterID) or -1
  self:HandlePlayerInput(CommandInfo)
end

function s_MT_AI_AITrainingSystem:ShowDamageInfo(state)
  local NPCDebugSystem = _SP.GetSPGameSystem(UE.USPNPCDebugSystem)
  if nil ~= NPCDebugSystem then
    NPCDebugSystem:SetShowDamageInfoState(state)
  end
end

function s_MT_AI_AITrainingSystem:ShowAttributeInfo(state)
  local NPCDebugSystem = _SP.GetSPGameSystem(UE.USPNPCDebugSystem)
  if nil ~= NPCDebugSystem then
    NPCDebugSystem:SetShowAttributeInfoState(state)
  end
end

function s_MT_AI_AITrainingSystem:ChangeMonsterAttribute(AttributeName, Value)
  if not AttributeName or "" == AttributeName then
    _SP.Logger.LogError("s_MT_AI_AITrainingSystem Please select AttributeType.")
    return
  end
  local AttributeValue = tonumber(Value)
  if not AttributeValue then
    _SP.Logger.LogError("s_MT_AI_AITrainingSystem AttributeValue must be a number.")
    return
  end
  local GMAttributeNameMap = self:GetGMAttributeNameMap()
  local AttributeType = GMAttributeNameMap[AttributeName]
  if not AttributeType then
    _SP.Logger.LogError("s_MT_AI_AITrainingSystem Invalid AttributeName: " .. tostring(AttributeName))
    return
  end
  local CommandInfo = UE.FSPCommandInfo()
  local CommandParam = CommandInfo.CommandParam
  CommandInfo.CommandType = UE.ENPCDebugCommand.ChangeMonsterAttribute
  CommandParam.NPCIDs = self:GetSelectMonsterUidList()
  CommandParam.AttributeType = AttributeType
  CommandParam.AttributeValue = AttributeValue
  self:HandlePlayerInput(CommandInfo)
end

function s_MT_AI_AITrainingSystem:GetSelectMonsterUidList()
  local UIDs = {}
  if self.SelectMonsterUid > 0 then
    table.insert(UIDs, self.SelectMonsterUid)
  end
  return UIDs
end

function s_MT_AI_AITrainingSystem:SelectMonster(MonsterUid)
  local NewUid = tonumber(MonsterUid)
  if not NewUid then
    return
  end
  if self.SelectMonsterUid == NewUid then
    return
  end
  self:ResetSelectMonster()
  self.SelectMonsterUid = NewUid
  local BattleMonsterSubModule = self:GetOtherSubModule("BattleMonsterSubModule")
  if nil ~= BattleMonsterSubModule then
    self.SelectMonsterArcheTypeID = BattleMonsterSubModule:GetBattleMonsterArcheTypeIDByUID(self.SelectMonsterUid)
  end
  self:ChangeSelectMonsterUidChangedState(true)
end

function s_MT_AI_AITrainingSystem:_SendCommand(CommandType, CommandParam)
  local CommandInfo = UE.FSPCommandInfo()
  CommandInfo.CommandType = CommandType
  CommandInfo.CommandParam = CommandParam or CommandInfo.CommandParam
  CommandInfo.CommandParam.NPCIDs = self:GetSelectMonsterUidList()
  self:HandlePlayerInput(CommandInfo)
end

function s_MT_AI_AITrainingSystem:HandlePlayerInput(CommandInfo)
  local NPCDebugSystem = _SP.GetSPGameSystem(UE.USPNPCDebugSystem)
  if nil ~= NPCDebugSystem then
    NPCDebugSystem:HandlePlayerInput(CommandInfo)
  end
end

function s_MT_AI_AITrainingSystem:GetGMAttributeNameMap()
  if self._GMAttributeNameMap then
    return self._GMAttributeNameMap
  end
  self._GMAttributeNameMap = {}
  for _, cfg in ipairs(self:GetGMEditableAttributeConfig()) do
    self._GMAttributeNameMap[cfg.name] = cfg.type
  end
  return self._GMAttributeNameMap
end

function s_MT_AI_AITrainingSystem:GetGMElementStateNameMap()
  if self._GMElementStateNameMap then
    return self._GMElementStateNameMap
  end
  self._GMElementStateNameMap = {}
  for _, cfg in ipairs(self:GetGMElementStateConfig()) do
    self._GMElementStateNameMap[cfg.name] = cfg.type
  end
  return self._GMElementStateNameMap
end

function s_MT_AI_AITrainingSystem:SendElementCommand(ElementName, CommandType)
  if not ElementName or "" == ElementName then
    _SP.Logger.LogError("s_MT_AI_AITrainingSystem:SendElementCommand Please select ElementState.")
    return
  end
  local GMElementStateNameMap = self:GetGMElementStateNameMap()
  local ElementType = GMElementStateNameMap[ElementName]
  if not ElementType then
    _SP.Logger.LogError("s_MT_AI_AITrainingSystem: SendElementCommand Invalid ElementName: " .. tostring(ElementName))
    return
  end
  local CommandInfo = UE.FSPCommandInfo()
  local CommandParam = CommandInfo.CommandParam
  CommandInfo.CommandType = CommandType
  CommandParam.NPCIDs = self:GetSelectMonsterUidList()
  CommandParam.ElementType = ElementType
  self:HandlePlayerInput(CommandInfo)
end

function s_MT_AI_AITrainingSystem:MonsterDeathByElement(ElementName)
  self:SendElementCommand(ElementName, UE.ENPCDebugCommand.DeathByElement)
end

function s_MT_AI_AITrainingSystem:MonsterAddElement(ElementName)
  self:SendElementCommand(ElementName, UE.ENPCDebugCommand.AddElement)
end

function s_MT_AI_AITrainingSystem:MonsterRemoveElement(ElementName)
  self:SendElementCommand(ElementName, UE.ENPCDebugCommand.RemoveElement)
end

function s_MT_AI_AITrainingSystem:AddAffix(InAffixID)
  if "" == InAffixID then
    _SP.Logger.LogError("Please input params.")
    return
  end
  local CommandInfo = UE.FSPCommandInfo()
  local CommandParam = CommandInfo.CommandParam
  CommandParam.AffixID = tonumber(InAffixID)
  CommandParam.NPCIDs = self:GetSelectMonsterUidList()
  CommandInfo.CommandType = UE.ENPCDebugCommand.AddAffix
  self:HandlePlayerInput(CommandInfo)
end

function s_MT_AI_AITrainingSystem:InitBattleMonsterConfig()
  local NPCDebugSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPNPCDebugSystem.StaticClass())
  if nil == NPCDebugSystem then
    _SP.Logger.LogWarn(string.format("s_MT_AI_AITrainingSystem:InitBattleMonsterConfig GetNPCDebugSystemUE not found"))
    return
  end
  self.WorldGridInfo = NPCDebugSystem:GetNPCDebugWorldGridInfo()
  self.DefaultBirthPosition = NPCDebugSystem:GetDefaultBirthPosition()
  local BattleMonsterConfig = NPCDebugSystem:GetAllBattleMonsterConfig():ToTable()
  for _, v in ipairs(BattleMonsterConfig) do
    if v.MonsterArcheTypeID < 9001 or v.MonsterArcheTypeID > 9005 then
      table.insert(self.tbBattleMonster, v.MonsterArcheTypeID .. "|" .. v.MonsterDes)
      local tbBattleMonsterSkill = {}
      for i = 1, v.SkillGroupArr:Length() do
        local skillInfo = v.SkillGroupArr[i]
        table.insert(tbBattleMonsterSkill, skillInfo.ID .. "|" .. skillInfo.Des)
      end
      self.tbBattleMonsterSkill[v.MonsterArcheTypeID] = tbBattleMonsterSkill
      local tbBattleMonsterBodyPart = {}
      for i = 1, v.BodyPartArr:Length() do
        local bodypartinfo = v.BodyPartArr[i]
        table.insert(tbBattleMonsterBodyPart, bodypartinfo.ID .. "|" .. bodypartinfo.Des)
      end
      self.tbBattleMonsterBodyPart[v.MonsterArcheTypeID] = tbBattleMonsterBodyPart
    end
  end
  self.CharacterAttackInfo = NPCDebugSystem.GetCharacterAttackInfo_CPP(_SP.GetWorld())
end

function s_MT_AI_AITrainingSystem:GetMonsterMapPos(MonsterUID)
  if not MonsterUID then
    return nil
  end
  local BattleMonsterSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBattleMonsterSystem.StaticClass())
  if not BattleMonsterSystem then
    return nil
  end
  local MonsterLocation = BattleMonsterSystem:GetMonsterCurrentLocation(MonsterUID)
  if not MonsterLocation then
    return nil
  end
  return UE.FVector2D(MonsterLocation.X, MonsterLocation.Y)
end

function s_MT_AI_AITrainingSystem:ChangeMonsterListDirtyState(state)
  self.bMonsterListDirty = state
end

function s_MT_AI_AITrainingSystem:IsMonsterListDirty()
  return self.bMonsterListDirty == true
end

function s_MT_AI_AITrainingSystem:GetMonsterArcheTypeList()
  return self.tbBattleMonster
end

function s_MT_AI_AITrainingSystem:GetBattleMonsterUidList()
  return self.tbBattleMonsterUid
end

function s_MT_AI_AITrainingSystem:GetBattleMonsterSkillList(ArcheTypeID)
  if not ArcheTypeID or ArcheTypeID <= 0 then
    return {}
  end
  if not self.tbBattleMonsterSkill then
    return {}
  end
  return self.tbBattleMonsterSkill[ArcheTypeID] or {}
end

function s_MT_AI_AITrainingSystem:GetBattleMonsterBodyPartList(ArcheTypeID)
  if not ArcheTypeID or ArcheTypeID <= 0 then
    return {}
  end
  if not self.tbBattleMonsterBodyPart then
    return {}
  end
  return self.tbBattleMonsterBodyPart[ArcheTypeID] or {}
end

function s_MT_AI_AITrainingSystem:GetDebugMapInitData()
  return self.WorldGridInfo, self.DefaultBirthPosition
end

function s_MT_AI_AITrainingSystem:GetSelectMonsterUid()
  return self.SelectMonsterUid
end

function s_MT_AI_AITrainingSystem:GetSelectMonsterArcheTypeID()
  return self.SelectMonsterArcheTypeID
end

function s_MT_AI_AITrainingSystem:ChangeSelectMonsterUidChangedState(state)
  self.bSelectMonsterUidChanged = state
end

function s_MT_AI_AITrainingSystem:IsSelectMonsterUidChanged()
  return self.bSelectMonsterUidChanged
end

function s_MT_AI_AITrainingSystem:GetGMEditableAttributeConfig()
  if self._GMEditableAttributeConfig then
    return self._GMEditableAttributeConfig
  end
  local Config = self.ParentSubModule.SubModuleConfig.GMEditableAttributeConfig
  if not Config then
    _SP.Logger.LogWarn("s_MT_AI_AITrainingSystem GMEditableAttributeConfig not found in SMC")
    self._GMEditableAttributeConfig = {}
    return self._GMEditableAttributeConfig
  end
  self._GMEditableAttributeConfig = Config
  return self._GMEditableAttributeConfig
end

function s_MT_AI_AITrainingSystem:GetGMElementStateConfig()
  if self._GMElementStateConfig then
    return self._GMElementStateConfig
  end
  local Config = self.ParentSubModule.SubModuleConfig.GMElementStateConfig
  if not Config then
    _SP.Logger.LogWarn("s_MT_AI_AITrainingSystem GetGMElementStateConfig not found in SMC")
    self._GMElementStateConfig = {}
    return self._GMElementStateConfig
  end
  self._GMElementStateConfig = Config
  return self._GMElementStateConfig
end

function s_MT_AI_AITrainingSystem:SetDebugSettings()
  local World = _SP.GetWorld()
  local ESettingID = _SP.DataManager.DataEnumTypeConfig.ESettingID
  local ECustomSettingID = _SP.DataManager.DataEnumTypeConfig.ECustomSettingID
  local ECustomSettingType = _SP.DataManager.DataEnumTypeConfig.ECustomSettingType
  local bEnableNewPlayerGuide = UE.USPNPCDebugSystem.IsEnableNewPlayerGuide_CPP(World)
  local guideShownData = {
    version = 1,
    value = bEnableNewPlayerGuide and 0 or 1
  }
  _SP.GameSettingSystem:SetCustomSetting(ECustomSettingType.User, ECustomSettingID.BattleSuggest_DifficultyDowngrade, guideShownData)
  local bEnableAdaptiveDifficultySystem = UE.USPNPCDebugSystem.IsEnableAdaptiveDifficultySystem_CPP(World)
  local DifficultyLevel = UE.USPNPCDebugSystem.GetDifficultyLevel_CPP(World)
  local bEnableDefenseAssist = UE.USPNPCDebugSystem.IsEnableDefenseAssist_CPP(World)
  local bEnableOffensiveAssist = UE.USPNPCDebugSystem.IsEnableOffensiveAssist_CPP(World)
  _SP.GameSettingSystem:SetSettingValue(ESettingID.DefenseAssist, bEnableDefenseAssist and 1 or 2, true)
  _SP.GameSettingSystem:SetSettingValue(ESettingID.OffensiveAssist, bEnableOffensiveAssist and 1 or 2, true)
  _SP.GameSettingSystem:SetSettingValue(ESettingID.DifficultySelection, DifficultyLevel, true)
  local BattleCommonModule = self.ParentSubModule:GetOtherSubModule("BattleCommon")
  if BattleCommonModule then
    local AdaptiveDifficultySystem = BattleCommonModule:GetAdaptiveDifficultySystem()
    if AdaptiveDifficultySystem then
      AdaptiveDifficultySystem:SetSystemEnabled(bEnableAdaptiveDifficultySystem)
      AdaptiveDifficultySystem:HandleInitAdaptiveDifficultySystem()
    end
  end
end

function s_MT_AI_AITrainingSystem:ToggleBattleReplay(Enable)
  if Enable then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "sp.Replay.Enabled 1")
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "sp.Replay.WriteOnEnd 1")
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "sp.Replay.FlushInterval 15")
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "sp.Replay.Enabled 0")
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "sp.Replay.WriteOnEnd 0")
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "sp.Replay.FlushInterval 0")
  end
end

function s_MT_AI_AITrainingSystem:GetAttackInfoCharacterIDList()
  local Result = {}
  if self.CharacterAttackInfo == nil then
    return Result
  end
  for CharacterID, AttackInfo in pairs(self.CharacterAttackInfo) do
    table.insert(Result, CharacterID)
  end
  table.sort(Result)
  return Result
end

function s_MT_AI_AITrainingSystem:GetAttackInfoIDListByCharacter(InCharacterID)
  local AttackInfoIDList = {}
  local CharacterID = tonumber(InCharacterID)
  if not CharacterID then
    _SP.Logger.LogError("s_MT_AI_AITrainingSystem:GetAttackInfoIDListByCharacter CharacterID is invalid.")
    return AttackInfoIDList
  end
  return self.CharacterAttackInfo[CharacterID] or AttackInfoIDList
end

function s_MT_AI_AITrainingSystem:SetSelectAttackCharacterID(InCharacterID)
  local CharacterID = tonumber(InCharacterID)
  if not CharacterID then
    _SP.Logger.LogError("s_MT_AI_AITrainingSystem:SetSelectAttackCharacterID CharacterID is invalid.")
    self:ResetSelectAttackCharacterID()
    return
  end
  self.SelectAttackCharacterID = CharacterID
end

function s_MT_AI_AITrainingSystem:ResetSelectAttackCharacterID()
  self.SelectAttackCharacterID = -1
end

function s_MT_AI_AITrainingSystem:GetAttackInfoIDByHitType(HitType)
  local SelectAttackCharacterID = tonumber(self.SelectAttackCharacterID)
  if not SelectAttackCharacterID or SelectAttackCharacterID < 0 then
    return nil
  end
  local AttackInfoIDList = self:GetAttackInfoIDListByCharacter(SelectAttackCharacterID)
  if nil == AttackInfoIDList then
    return nil
  end
  return AttackInfoIDList[HitType]
end

return s_MT_AI_AITrainingSystem
