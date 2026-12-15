local SM_BW_NPCEnterBattle = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_NPCEnterBattle.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_NPCEnterBattle/SMC_BW_NPCEnterBattle"):New()
SM_BW_NPCEnterBattle.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_NPCEnterBattle/SL_BW_NPCEnterBattle"):New()

local function FmtParam(p)
  if not p then
    return "{}"
  end
  return string.format("{Area=%s Field=%s BattleAssetLoadHandle=%s Level=%s ScaleID=%s HasRateMap=%s BattleUID=%s FightCount=%s PlayID=%s Type=%s}", tostring(p.BattleAreaID), tostring(p.BattleFieldID), tostring(p.BattleAssetLoadHandle), tostring(p.OverrideMonsterLevel), tostring(p.MonsterAttributeScaleID), tostring(p.MonsterAttributeRateMap ~= nil), tostring(p.battleUniqueID), tostring(p.ContinuousFightCount), tostring(p.BattlePlayID), tostring(p.BattleType))
end

local function CallManager(self, methodName, ...)
  local manager = self:GetSubModuleSystem("NPCEnterBattleManager")
  local method = manager and manager[methodName]
  if type(method) ~= "function" then
    _SP.Logger.LogWarn("SM_BW_NPCEnterBattle: manager method is unavailable: %s", methodName)
    return false
  end
  return method(manager, ...)
end

function SM_BW_NPCEnterBattle:RegisterOnAllCharacterDeadInBattle(luaObject, callback)
  local manager = self:GetSubModuleSystem("NPCEnterBattleManager")
  if not manager or not manager.OnAllCharacterDeadInBattleDelegate then
    return
  end
  return manager.OnAllCharacterDeadInBattleDelegate:Register(luaObject, callback)
end

function SM_BW_NPCEnterBattle:UnRegisterOnAllCharacterDeadInBattle(handle)
  local manager = self:GetSubModuleSystem("NPCEnterBattleManager")
  if not manager or not manager.OnAllCharacterDeadInBattleDelegate then
    return
  end
  manager.OnAllCharacterDeadInBattleDelegate:UnRegister(handle)
end

function SM_BW_NPCEnterBattle:IsAnyEventsRunning()
  local manager = self:GetSubModuleSystem("NPCEnterBattleManager")
  if not manager then
    return false
  end
  return manager:IsAnyEventsRunning()
end

function SM_BW_NPCEnterBattle:GetCurrentBattleFieldID()
  local manager = self:GetSubModuleSystem("NPCEnterBattleManager")
  if not manager then
    return nil
  end
  return manager:GetCurrentBattleFieldID()
end

function SM_BW_NPCEnterBattle:RegisterOnDefeatInBattle(luaObject, callback)
  local manager = self:GetSubModuleSystem("NPCEnterBattleManager")
  if not manager or not manager.OnDefeatInBattleDelegate then
    return
  end
  return manager.OnDefeatInBattleDelegate:Register(luaObject, callback)
end

function SM_BW_NPCEnterBattle:UnRegisterOnDefeatInBattle(handle)
  local manager = self:GetSubModuleSystem("NPCEnterBattleManager")
  if not manager or not manager.OnDefeatInBattleDelegate then
    return
  end
  manager.OnDefeatInBattleDelegate:UnRegister(handle)
end

function SM_BW_NPCEnterBattle:RegisterOnLeaveBattleFinish(luaObject, callback)
  local manager = self:GetSubModuleSystem("NPCEnterBattleManager")
  if not manager or not manager.OnLeaveBattleFinishDelegate then
    return
  end
  return manager.OnLeaveBattleFinishDelegate:Register(luaObject, callback)
end

function SM_BW_NPCEnterBattle:UnBindLeaveBattleFinishCallback(handle)
  local manager = self:GetSubModuleSystem("NPCEnterBattleManager")
  if not manager or not manager.OnLeaveBattleFinishDelegate then
    return
  end
  manager.OnLeaveBattleFinishDelegate:UnRegister(handle)
end

function SM_BW_NPCEnterBattle:StartBattleWithNPCExpose(NPCInstanceID, BattleOverrideParam)
  local EnterBattleConfigID = self:GetOtherSubModule("ExposeModule"):GetEnterBattleConfigID(NPCInstanceID)
  if self.ForceEnterBattleConfigID_GM then
    EnterBattleConfigID = self.ForceEnterBattleConfigID_GM
  end
  if not EnterBattleConfigID then
    _SP.Logger.LogWarn("SM_BW_NPCEnterBattle:StartBattleWithNPCExpose, can not find valid EnterBattleConfigID for Expose NPC with InstanceID: %q", NPCInstanceID)
    return false, 0
  end
  _SP.Logger.LogFormat("SM_BW_NPCEnterBattle:StartBattleWithNPCExpose EnterBattleConfigID: %d, NPCInstanceID: %d, Param=%s", EnterBattleConfigID, NPCInstanceID, FmtParam(BattleOverrideParam))
  local bSuccess, BattleFieldID = self:GetSubModuleSystem("NPCEnterBattleManager"):InitEnterBattleConfig(EnterBattleConfigID, _SP.DataManager.DataEnumTypeConfig.NPCType.Flow, NPCInstanceID, BattleOverrideParam)
  return bSuccess, BattleFieldID, EnterBattleConfigID
end

function SM_BW_NPCEnterBattle:GetBattleAssetsInfoByNPCInstance(NPCInstanceID)
  return self:GetSubModuleSystem("NPCEnterBattleManager"):GetBattleAssetsInfoByNPCInstance(NPCInstanceID)
end

function SM_BW_NPCEnterBattle:StartBattleWithPatrol(NPCInstanceID, bIsExpose, BattleOverrideParam)
  _SP.Logger.LogFormat("SM_BW_NPCEnterBattle:StartBattleWithPatrol | upstream NPCInstanceID=%s bIsExpose=%s Param=%s", tostring(NPCInstanceID), tostring(bIsExpose), FmtParam(BattleOverrideParam))
  local NPCMonsterSM = self:GetOtherSubModule("NPCMonster")
  if not NPCMonsterSM then
    _SP.Logger.LogWarn("SM_BW_NPCEnterBattle:StartBattleWithPatrol, NPCMonster system is not available")
    return false, 0
  end
  local PatrolIDs = UE.TArray(0)
  local MonsterIDs = UE.TArray(UE.int32)
  local bSuccess, BattleAreaID, BattleFieldID, BattleAssetLoadHandle
  bSuccess, BattleAreaID, BattleFieldID, BattleAssetLoadHandle, PatrolIDs, MonsterIDs = _SP.ModuleManager:GetSubModule("NPCMonster").SubSystems.NPCMonsterManager:GetNPCMonsterManager():GetNPCMonsterBattleInfo(NPCInstanceID, nil, nil, nil, nil, nil)
  PatrolIDs = _SP.TypeConversion.toLuaTArray(PatrolIDs)
  if 0 == #PatrolIDs then
    _SP.Logger.LogWarn("SM_BW_NPCEnterBattle:StartBattleWithPatrol, can not find valid NPCMonsterIDs for NPCMonster with InstanceID: %q", NPCInstanceID)
    return false, 0
  end
  MonsterIDs = _SP.TypeConversion.toLuaTArray(MonsterIDs)
  if not bSuccess then
    _SP.Logger.LogWarn("SM_BW_NPCEnterBattle:StartBattleWithPatrol, can not find valid BattleInfo for NPCMonster with InstanceID: %q", NPCInstanceID)
    return false, 0
  end
  return self:GetSubModuleSystem("NPCEnterBattleManager"):StartBattleWithPatrol(BattleAreaID, BattleFieldID, BattleAssetLoadHandle, PatrolIDs, MonsterIDs, bIsExpose, BattleOverrideParam)
end

function SM_BW_NPCEnterBattle:StartBattleWithPatrolByCluster(ClusterID, ClusterType, BattleOverrideParam)
  BattleOverrideParam = BattleOverrideParam or {}
  _SP.Logger.LogFormat("SM_BW_NPCEnterBattle:StartBattleWithPatrolByCluster | upstream ClusterID=%s ClusterType=%s Param=%s", tostring(ClusterID), tostring(ClusterType), FmtParam(BattleOverrideParam))
  local NPCMonsterSM = self:GetOtherSubModule("NPCMonster")
  if not NPCMonsterSM then
    _SP.Logger.LogWarn("SM_BW_NPCEnterBattle:StartBattleWithPatrolByCluster, NPCMonster system is not available")
    return false, 0
  end
  local PatrolIDs = UE.TArray(0)
  local MonsterIDs = UE.TArray(0)
  local bSuccess, BattleAreaID, BattleFieldID, BattleAssetLoadHandle
  bSuccess, BattleAreaID, BattleFieldID, BattleAssetLoadHandle, PatrolIDs, MonsterIDs = _SP.ModuleManager:GetSubModule("NPCMonster").SubSystems.NPCMonsterManager:GetNPCMonsterManager():GetNPCMonsterBattleInfoByClusterID(ClusterID, ClusterType, UE.ENPCMonsterCategory.Patrol, nil, nil, nil, nil, nil)
  PatrolIDs = _SP.TypeConversion.toLuaTArray(PatrolIDs)
  if 0 == #PatrolIDs then
    _SP.Logger.LogWarn("SM_BW_NPCEnterBattle:StartBattleWithPatrolByCluster, can not find valid NPCMonsterIDs for ClusterID: %q, ClusterType: %q", ClusterID, ClusterType)
    return false, 0
  end
  MonsterIDs = _SP.TypeConversion.toLuaTArray(MonsterIDs)
  if not bSuccess then
    _SP.Logger.LogWarn("SM_BW_NPCEnterBattle:StartBattleWithPatrolByCluster, can not find valid BattleInfo for ClusterID: %q, ClusterType: %q", ClusterID, ClusterType)
    return false, 0
  end
  if nil == BattleAssetLoadHandle or BattleAssetLoadHandle <= 0 then
    BattleAssetLoadHandle = BattleOverrideParam.BattleAssetLoadHandle or -1
  end
  local NPCEnterBattleManager = self:GetSubModuleSystem("NPCEnterBattleManager")
  return NPCEnterBattleManager:StartBattleWithPatrol(BattleAreaID, BattleFieldID, BattleAssetLoadHandle, PatrolIDs, MonsterIDs, false, BattleOverrideParam)
end

function SM_BW_NPCEnterBattle:StartBattle(BattleOverrideParam)
  BattleOverrideParam = BattleOverrideParam or {}
  _SP.Logger.LogFormat("SM_BW_NPCEnterBattle:StartBattle | upstream Param=%s", FmtParam(BattleOverrideParam))
  local manager = self:GetSubModuleSystem("NPCEnterBattleManager")
  if not manager then
    _SP.Logger.LogWarn("SM_BW_NPCEnterBattle:StartBattle, NPCEnterBattleManager system is not available")
    return false
  end
  return manager:_DoInitEnterBattle(BattleOverrideParam, "Normal")
end

function SM_BW_NPCEnterBattle:PreCheckCanEnterBattle(BattleOverrideParam)
  local manager = self:GetSubModuleSystem("NPCEnterBattleManager")
  if not manager then
    _SP.Logger.LogWarn("SM_BW_NPCEnterBattle:PreCheckCanEnterBattle, NPCEnterBattleManager system is not available")
    return false
  end
  return manager:PreCheckCanEnterBattle(BattleOverrideParam)
end

function SM_BW_NPCEnterBattle:StartBattleManual(BattleOverrideParam, bNeedLockInput, bHoldingStartBattle)
  BattleOverrideParam = BattleOverrideParam or {}
  _SP.Logger.LogFormat("SM_BW_NPCEnterBattle:StartBattleManual | upstream Param=%s bNeedLockInput=%s bHoldingStartBattle=%s", FmtParam(BattleOverrideParam), tostring(bNeedLockInput), tostring(bHoldingStartBattle))
  local manager = self:GetSubModuleSystem("NPCEnterBattleManager")
  if not manager then
    _SP.Logger.LogWarn("SM_BW_NPCEnterBattle:StartBattleManual, NPCEnterBattleManager system is not available")
    return false
  end
  return manager:_DoInitEnterBattle(BattleOverrideParam, "Manual", {bNeedLockInput = bNeedLockInput, bHoldingStartBattle = bHoldingStartBattle})
end

function SM_BW_NPCEnterBattle:ReleaseManualWaiting_LockInput()
  _SP.Logger.LogFormat("SM_BW_NPCEnterBattle:ReleaseManualWaiting")
  self:GetSubModuleSystem("NPCEnterBattleManager"):ReleaseManualWaiting("LockInput")
end

function SM_BW_NPCEnterBattle:ReleaseManualWaiting_StartBattle(StartBattleImmediately)
  _SP.Logger.LogFormat("SM_BW_NPCEnterBattle:ReleaseManualWaiting_StartBattle, StartBattleImmediately: %s", tostring(StartBattleImmediately))
  self:GetSubModuleSystem("NPCEnterBattleManager"):ReleaseManualWaiting("StartBattle", StartBattleImmediately)
end

function SM_BW_NPCEnterBattle:NormalExitBattle(bClearBattleGeneratedObjects)
  local Manager = self:GetSubModuleSystem("NPCEnterBattleManager")
  if not Manager then
    _SP.Logger.LogWarn("SM_BW_NPCEnterBattle:NormalExitBattle, Manager is nil")
    return false
  end
  _SP.Logger.LogFormat("SM_BW_NPCEnterBattle:NormalExitBattle, bClearBattleGeneratedObjects: %s", tostring(bClearBattleGeneratedObjects))
  local result = Manager:NormalExitBattle()
  if bClearBattleGeneratedObjects then
    local USPBattleFieldSystem = self:GetSubModuleSystem(UE.USPBattleFieldSystem.StaticClass())
    if USPBattleFieldSystem then
      USPBattleFieldSystem:DestroyBattleGeneratedObjects()
      _SP.Logger.LogWithGFrameNumber("SM_BW_NPCEnterBattle:NormalExitBattle DestroyBattleGeneratedObjects called")
    end
  end
  return result
end

function SM_BW_NPCEnterBattle:ExposeExitBattle()
  local Manager = self:GetSubModuleSystem("NPCEnterBattleManager")
  if not Manager then
    _SP.Logger.LogWarn("SM_BW_NPCEnterBattle:ExposeExitBattle, Manager is nil")
    return false
  end
  _SP.Logger.LogFormat("SM_BW_NPCEnterBattle:ExposeExitBattle")
  return Manager:ExposeExitBattle()
end

function SM_BW_NPCEnterBattle:ForceExitBattle(Reason)
  local Manager = self:GetSubModuleSystem("NPCEnterBattleManager")
  if not Manager then
    _SP.Logger.LogWarn("SM_BW_NPCEnterBattle:ForceExitBattle, Manager is nil")
    return false
  end
  if nil == Reason then
    _SP.Logger.LogWarn("SM_BW_NPCEnterBattle:ForceExitBattle called without Reason; caller should pass a Reason string for tracing")
    Reason = "Unknown"
  end
  _SP.Logger.LogFormat("SM_BW_NPCEnterBattle:ForceExitBattle Reason=%s", tostring(Reason))
  return Manager:ForceExitBattle()
end

function SM_BW_NPCEnterBattle:ForceExitBattleImmediate(Reason)
  local Manager = self:GetSubModuleSystem("NPCEnterBattleManager")
  if not Manager then
    _SP.Logger.LogWarn("SM_BW_NPCEnterBattle:ForceExitBattleImmediate, Manager is nil")
    return false
  end
  if nil == Reason then
    _SP.Logger.LogWarn("SM_BW_NPCEnterBattle:ForceExitBattleImmediate called without Reason; caller should pass a Reason string for tracing")
    Reason = "Unknown"
  end
  _SP.Logger.LogFormat("SM_BW_NPCEnterBattle:ForceExitBattleImmediate Reason=%s", tostring(Reason))
  return Manager:ForceExitBattleImmediate()
end

function SM_BW_NPCEnterBattle:SetExitBattleReason(Reason)
  local Manager = self:GetSubModuleSystem("NPCEnterBattleManager")
  if not Manager then
    _SP.Logger.LogWarn("SM_BW_NPCEnterBattle:SetExitBattleReason, Manager is nil")
    return false
  end
  return Manager:SetExitBattleReason(Reason)
end

function SM_BW_NPCEnterBattle:GetExitBattleReason()
  local Manager = self:GetSubModuleSystem("NPCEnterBattleManager")
  if not Manager then
    _SP.Logger.LogWarn("SM_BW_NPCEnterBattle:GetExitBattleReason, Manager is nil")
    return UE.ESPEnterExitBattleReason.None
  end
  return Manager:GetExitBattleReason()
end

function SM_BW_NPCEnterBattle:NormalEnterBattle()
  return CallManager(self, "NormalEnterBattle")
end

function SM_BW_NPCEnterBattle:ForceEnterBattle()
  return CallManager(self, "ForceEnterBattle")
end

function SM_BW_NPCEnterBattle:NormalExitBattleRole()
  return CallManager(self, "NormalExitBattleRole")
end

function SM_BW_NPCEnterBattle:ForceExitBattleRole()
  return CallManager(self, "ForceExitBattleRole")
end

function SM_BW_NPCEnterBattle:SpecialEnterBattle()
  return CallManager(self, "SpecialEnterBattle")
end

function SM_BW_NPCEnterBattle:SpecialExitBattleRole()
  return CallManager(self, "SpecialExitBattleRole")
end

function SM_BW_NPCEnterBattle:ExposeEnterBattle(gameEffectID, warpLocation)
  return CallManager(self, "ExposeEnterBattle", gameEffectID, warpLocation)
end

function SM_BW_NPCEnterBattle:SpecialExposeEnterBattle(gameEffectID, warpLocation)
  return CallManager(self, "SpecialExposeEnterBattle", gameEffectID, warpLocation)
end

function SM_BW_NPCEnterBattle:EnterBattleOnHorse()
  return CallManager(self, "EnterBattleOnHorse")
end

function SM_BW_NPCEnterBattle:OnInitialize(MainModuleConfig)
end

function SM_BW_NPCEnterBattle:OnUnInitialize()
end

function SM_BW_NPCEnterBattle:NeedAutoTickSystem()
  return true
end

function SM_BW_NPCEnterBattle:GetAllExposeNPCGameEffectIDs()
  local result = {}
  local seen = {}
  for _, id in pairs(self.SubModuleConfig.GEIDMap) do
    table.insert(result, id)
    seen[id] = true
  end
  local configReader = self:GetSubModuleSystem("ConfigReader")
  if not configReader then
    return result
  end
  local reactionTable = configReader:GetAllExposeReactionGEConfigs()
  if reactionTable then
    for _, reactionConfig in pairs(reactionTable) do
      local startID = reactionConfig.StartGEID and math.floor(reactionConfig.StartGEID) or 0
      local finishID = reactionConfig.FinishGEID and math.floor(reactionConfig.FinishGEID) or 0
      local hitGEID = reactionConfig.HitGEID and math.floor(reactionConfig.HitGEID) or 0
      if 0 ~= startID and not seen[startID] then
        seen[startID] = true
        table.insert(result, startID)
      end
      if 0 ~= finishID and not seen[finishID] then
        seen[finishID] = true
        table.insert(result, finishID)
      end
      if 0 ~= hitGEID and not seen[hitGEID] then
        seen[hitGEID] = true
        table.insert(result, hitGEID)
      end
    end
  end
  return result
end

function SM_BW_NPCEnterBattle:GetCharacterEnterExitBattleGEs(characterOrSkin_id)
  return self:GetSubModuleSystem("ConfigReader"):GetCharacterEnterBattleGEs(characterOrSkin_id)
end

function SM_BW_NPCEnterBattle:SetForceBigPassive(bForce)
  local NPCEnterBattleManagerSystem = self:GetSubModuleSystem("NPCEnterBattleManager")
  if NPCEnterBattleManagerSystem then
    NPCEnterBattleManagerSystem:SetForceBigPassive(bForce)
  end
end

function SM_BW_NPCEnterBattle:SetForceLittlePassive(bForce)
  local NPCEnterBattleManagerSystem = self:GetSubModuleSystem("NPCEnterBattleManager")
  if NPCEnterBattleManagerSystem then
    NPCEnterBattleManagerSystem:SetForceLittlePassive(bForce)
  end
end

function SM_BW_NPCEnterBattle:DirectSpecialExitBattle()
  return CallManager(self, "DirectSpecialExitBattle")
end

function SM_BW_NPCEnterBattle:DirectNormalExitBattle()
  return CallManager(self, "DirectNormalExitBattle")
end

function SM_BW_NPCEnterBattle:SetForceEnterBattleConfigID_GM(ConfigID)
  self.ForceEnterBattleConfigID_GM = ConfigID
  if not ConfigID or "" == ConfigID or 0 == ConfigID then
    self.ForceEnterBattleConfigID_GM = nil
  end
end

function SM_BW_NPCEnterBattle:GM_ToggleDebugVisualize()
  local NPCEnterBattleManagerSystem = self:GetSubModuleSystem("NPCEnterBattleManager")
  if NPCEnterBattleManagerSystem then
    NPCEnterBattleManagerSystem.bDebugVisualize = not NPCEnterBattleManagerSystem.bDebugVisualize
    return NPCEnterBattleManagerSystem.bDebugVisualize
  end
  return false
end

function SM_BW_NPCEnterBattle:GetCurrentEnterBattleType()
  local NPCEnterBattleManagerSystem = self:GetSubModuleSystem("NPCEnterBattleManager")
  if NPCEnterBattleManagerSystem then
    return NPCEnterBattleManagerSystem:GetCurrentEnterBattleType()
  end
  return nil
end

function SM_BW_NPCEnterBattle:IsRoleTransitioning()
  local manager = self:GetSubModuleSystem("NPCEnterBattleManager")
  if not manager then
    _SP.Logger.LogWarn("[NPCEB] IsRoleTransitioning: manager is nil")
    return true
  end
  return manager:IsRoleTransitioning()
end

return SM_BW_NPCEnterBattle
