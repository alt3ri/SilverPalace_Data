local s_BW_AssassinateAbility = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local DEFAULT_PRELOAD_PSM_NAMES = {
  "SM_Assassinate"
}
local DEFAULT_ASSASSINATE_PSM_NAME = "SM_Assassinate"
local FUNCTION_DISABLE_REASON = "AssassinateGameplay"
local DISABLED_SYSTEM_FUNCTION_NAMES = {"Focus"}
local AnchorSelector_FaceFromPlayer = {}

function AnchorSelector_FaceFromPlayer:Select(Ctx)
  local YawRad = math.atan(Ctx.NPCLoc.y - Ctx.PlayerLoc.y, Ctx.NPCLoc.x - Ctx.PlayerLoc.x)
  local Rot = _SP.BaseType.FRotator:new(0, math.deg(YawRad), 0)
  return _SP.TypeConversion.NewTransform(Ctx.PlayerLoc, Rot)
end

function s_BW_AssassinateAbility:OnConstruct(waitingList)
  self.NPCMonsterManagerCpp = nil
  self.CharacterInfoFacade = nil
  self.AssassinateStartedEventID = nil
  self.AssassinatePostIdleEventID = nil
  self.AssassinateTickHandle = nil
  self.LoadedPSMsByCharacter = {}
  self.AnchorSelector = AnchorSelector_FaceFromPlayer
  self.CharacterCreatedEventID = nil
  self.bDrawDebugTrace = false
  self.OnAssassinateStartDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnAssassinatePostIdleDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_BW_AssassinateAbility:SetAnchorSelector(selector)
  self.AnchorSelector = selector or AnchorSelector_FaceFromPlayer
end

function s_BW_AssassinateAbility:OnInitialize(waitingList)
  local GameSystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  if nil == GameSystemManager then
    _SP.Logger.LogError("s_BW_AssassinateAbility:OnInitialize: GameSystemManager is nil")
    return
  end
  self.NPCMonsterManagerCpp = GameSystemManager:GetGameSystem(UE.UNPCMonsterManager.StaticClass())
  if nil == self.NPCMonsterManagerCpp then
    _SP.Logger.LogError("s_BW_AssassinateAbility:OnInitialize: NPCMonsterManagerCpp is nil")
  end
  self.CharacterInfoFacade = GameSystemManager:GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  if nil == self.CharacterInfoFacade then
    _SP.Logger.LogError("s_BW_AssassinateAbility:OnInitialize: CharacterInfoFacade is nil")
  end
  if nil == _SP.CppEventCenter then
    _SP.Logger.LogError("s_BW_AssassinateAbility:OnInitialize: CppEventCenter is nil")
    return
  end
  self.AssassinateStartedEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnNPCMonsterAssassinateStarted, self, self.OnAssassinateStarted)
  self.AssassinatePostIdleEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnNPCMonsterAssassinatePostIdle, self, self.OnAssassinatePostIdle)
  self.CharacterCreatedEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnRoleManagerCharacterCreated, self, self.OnRoleManagerCharacterCreated)
  _SP.Logger.Log("s_BW_AssassinateAbility:OnInitialize done")
end

function s_BW_AssassinateAbility:OnInitializeNetworkData(waitingList)
end

function s_BW_AssassinateAbility:OnActive()
  _SP.Logger.Log("s_BW_AssassinateAbility:OnActive triggering preload")
  self:_RequestPreload()
end

function s_BW_AssassinateAbility:OnClear(waitingList)
  self:_ClearAssassinateRestrictions()
end

function s_BW_AssassinateAbility:OnUnInitialize()
  self:_ClearAssassinateRestrictions()
  local RoleManager = _SP.ModuleManager:GetSubModule("RoleManager")
  if nil ~= RoleManager and nil ~= RoleManager.RequestExtraPSMUnLoadForCharacter then
    for CharID, PSMNames in pairs(self.LoadedPSMsByCharacter) do
      for _, PSMName in ipairs(PSMNames) do
        RoleManager:RequestExtraPSMUnLoadForCharacter(CharID, PSMName)
      end
    end
  end
  self.LoadedPSMsByCharacter = {}
  if nil ~= self.AssassinateStartedEventID then
    if nil ~= _SP.CppEventCenter then
      _SP.CppEventCenter:UnRegisterCppEvent(self.AssassinateStartedEventID)
    end
    self.AssassinateStartedEventID = nil
  end
  if nil ~= self.AssassinatePostIdleEventID then
    if nil ~= _SP.CppEventCenter then
      _SP.CppEventCenter:UnRegisterCppEvent(self.AssassinatePostIdleEventID)
    end
    self.AssassinatePostIdleEventID = nil
  end
  if nil ~= self.CharacterCreatedEventID then
    if nil ~= _SP.CppEventCenter then
      _SP.CppEventCenter:UnRegisterCppEvent(self.CharacterCreatedEventID)
    end
    self.CharacterCreatedEventID = nil
  end
  self.NPCMonsterManagerCpp = nil
  self.CharacterInfoFacade = nil
  _SP.Logger.Log("s_BW_AssassinateAbility:OnUnInitialize done")
end

function s_BW_AssassinateAbility:_SetConflictingFunctionsDisabled(bDisabled)
  local SFC = _SP.SystemFunctionController
  local Types = SFC and SFC.Config and SFC.Config.SystemFunctionType
  if nil == Types then
    return
  end
  for _, SystemName in ipairs(DISABLED_SYSTEM_FUNCTION_NAMES) do
    local FunctionType = Types[SystemName]
    if nil ~= FunctionType then
      if bDisabled then
        SFC:SetSystemFunctionDisable(FunctionType, FUNCTION_DISABLE_REASON)
      else
        SFC:StopSystemFunctionDisable(FunctionType, FUNCTION_DISABLE_REASON)
      end
      SFC:CheckAndApplyEnableStateChanged(FunctionType)
    end
  end
end

function s_BW_AssassinateAbility:_ClearAssassinateRestrictions()
  if self.AssassinateTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.AssassinateTickHandle)
    self.AssassinateTickHandle = nil
  end
  self:_SetConflictingFunctionsDisabled(false)
end

function s_BW_AssassinateAbility:_OnAssassinateTick(DeltaTime)
  if not self:IsInAssassinate() then
    self:_ClearAssassinateRestrictions()
  end
end

function s_BW_AssassinateAbility:_GetPreloadPSMNames()
  if self.SubModuleConfig ~= nil and type(self.SubModuleConfig.PreloadPSMNames) == "table" then
    return self.SubModuleConfig.PreloadPSMNames
  end
  return DEFAULT_PRELOAD_PSM_NAMES
end

function s_BW_AssassinateAbility:_GetAssassinatePSMName()
  if self.SubModuleConfig ~= nil and type(self.SubModuleConfig.AssassinatePSMName) == "string" then
    return self.SubModuleConfig.AssassinatePSMName
  end
  return DEFAULT_ASSASSINATE_PSM_NAME
end

function s_BW_AssassinateAbility:_AdjustAnchorForClearPath(OriginalAnchor, NPCID)
  local Cfg = self.SubModuleConfig
  local MaxDisp = Cfg and Cfg.AssassinateMaxDisplacement or 200.0
  local MaxRetreat = Cfg and Cfg.AnchorMaxRetreat or 150.0
  local Margin = Cfg and Cfg.AnchorClearMargin or 5.0
  local bDebug = self.bDrawDebugTrace == true
  local UELoc, UERot, _UEScale = UE.UKismetMathLibrary.BreakTransform(OriginalAnchor)
  local UEForward = UE.UKismetMathLibrary.GetForwardVector(UERot)
  local Loc = _SP.TypeConversion.toLuaVector(UELoc)
  local Rot = _SP.TypeConversion.toLuaRotator(UERot)
  local Forward = _SP.TypeConversion.toLuaVector(UEForward)
  local bOk1, bBlocked1, HitDist1 = UE.USPGameTraceSystem.LuaCapsuleSweepAlongDirection(_SP.GetWorld(), UELoc, UERot, MaxDisp, nil, nil, bDebug)
  if not bOk1 then
    _SP.Logger.LogError(string.format("s_BW_AssassinateAbility:_AdjustAnchorForClearPath NPCID=%d: sweep setup failed; falling back to original anchor", NPCID))
    return OriginalAnchor
  end
  if not bBlocked1 then
    return OriginalAnchor
  end
  local NeededRetreat = MaxDisp - HitDist1 + Margin
  local ActualRetreat = math.min(NeededRetreat, MaxRetreat)
  if ActualRetreat <= 0.0 then
    _SP.Logger.LogWarn(string.format("s_BW_AssassinateAbility:_AdjustAnchorForClearPath NPCID=%d: blocked at %.1f cm but no retreat budget; penetration \226\137\136 %.1f cm", NPCID, HitDist1, MaxDisp - HitDist1))
    return OriginalAnchor
  end
  local AdjustedLoc = _SP.BaseType.FVector:new(Loc.x - Forward.x * ActualRetreat, Loc.y - Forward.y * ActualRetreat, Loc.z - Forward.z * ActualRetreat)
  local UEAdjustedLoc = _SP.TypeConversion.toUEVector(AdjustedLoc)
  local bOk2, bBlocked2, HitDist2 = UE.USPGameTraceSystem.LuaCapsuleSweepAlongDirection(_SP.GetWorld(), UEAdjustedLoc, UERot, MaxDisp, nil, nil, bDebug)
  if not bOk2 then
    _SP.Logger.LogError(string.format("s_BW_AssassinateAbility:_AdjustAnchorForClearPath NPCID=%d: sweep2 setup failed; falling back to original anchor", NPCID))
    return OriginalAnchor
  end
  if not bBlocked2 then
    _SP.Logger.Log(string.format("s_BW_AssassinateAbility:_AdjustAnchorForClearPath NPCID=%d: retreated by %.1f cm (hit at %.1f / %.1f)", NPCID, ActualRetreat, HitDist1, MaxDisp))
    return _SP.TypeConversion.NewTransform(AdjustedLoc, Rot)
  end
  if HitDist1 < HitDist2 then
    _SP.Logger.LogWarn(string.format("s_BW_AssassinateAbility:_AdjustAnchorForClearPath NPCID=%d: tight pocket; best-effort = retreated by %.1f cm, penetration \226\137\136 %.1f cm (D1=%.1f D2=%.1f / %.1f)", NPCID, ActualRetreat, MaxDisp - HitDist2, HitDist1, HitDist2, MaxDisp))
    return _SP.TypeConversion.NewTransform(AdjustedLoc, Rot)
  else
    _SP.Logger.LogWarn(string.format("s_BW_AssassinateAbility:_AdjustAnchorForClearPath NPCID=%d: tight pocket; best-effort = original anchor, penetration \226\137\136 %.1f cm (retreat made it worse: D1=%.1f D2=%.1f / %.1f)", NPCID, MaxDisp - HitDist1, HitDist1, HitDist2, MaxDisp))
    return OriginalAnchor
  end
end

local function _SetToString(Set)
  local Sorted = {}
  for ID, _ in pairs(Set) do
    table.insert(Sorted, ID)
  end
  table.sort(Sorted)
  if 0 == #Sorted then
    return "<empty>"
  end
  return table.concat(Sorted, ",")
end

local function _ArrayToString(Arr)
  if nil == Arr then
    return "<nil>"
  end
  local Out = {}
  for _, V in pairs(Arr) do
    table.insert(Out, tostring(V))
  end
  if 0 == #Out then
    return "<empty>"
  end
  return table.concat(Out, ",")
end

local function _LoadedMapToString(Map)
  local Entries = {}
  for ID, PSMs in pairs(Map) do
    table.insert(Entries, string.format("%d=[%s]", ID, table.concat(PSMs, ",")))
  end
  if 0 == #Entries then
    return "<empty>"
  end
  return table.concat(Entries, "; ")
end

function s_BW_AssassinateAbility:_ComputePreloadTargetCharIDs(PDD)
  local Targets = {}
  if nil == PDD then
    _SP.Logger.LogError("s_BW_AssassinateAbility:_ComputePreloadTargetCharIDs: PDD is nil")
    return Targets
  end
  local TeamData = PDD.SubSystems and PDD.SubSystems.TeamData
  if nil == TeamData then
    _SP.Logger.LogWarn("s_BW_AssassinateAbility:_ComputePreloadTargetCharIDs: TeamData subsystem is nil; will retry on next CharacterCreated")
    return Targets
  end
  if nil == TeamData.GetCurrentTeamCharacterCharacterIDsConst then
    _SP.Logger.LogError("s_BW_AssassinateAbility:_ComputePreloadTargetCharIDs: TeamData.GetCurrentTeamCharacterCharacterIDsConst missing (API renamed?)")
    return Targets
  end
  local MaleID = PDD:GetMainCharacterID_Male()
  local FemaleID = PDD:GetMainCharacterID_Female()
  local TeamCharacterIDs = TeamData:GetCurrentTeamCharacterCharacterIDsConst()
  _SP.Logger.Log(string.format("s_BW_AssassinateAbility:_ComputePreloadTargetCharIDs MaleID=%s FemaleID=%s TeamCharIDs=[%s]", tostring(MaleID), tostring(FemaleID), _ArrayToString(TeamCharacterIDs)))
  if nil == TeamCharacterIDs then
    _SP.Logger.LogWarn("s_BW_AssassinateAbility:_ComputePreloadTargetCharIDs: TeamData returned nil; will retry on next CharacterCreated")
    return Targets
  end
  for _, CharID in pairs(TeamCharacterIDs) do
    if MaleID and CharID == MaleID then
      Targets[CharID] = true
      _SP.Logger.Log(string.format("s_BW_AssassinateAbility:_ComputePreloadTargetCharIDs: matched Male protagonist CharID=%d", CharID))
    elseif FemaleID and CharID == FemaleID then
      Targets[CharID] = true
      _SP.Logger.Log(string.format("s_BW_AssassinateAbility:_ComputePreloadTargetCharIDs: matched Female protagonist CharID=%d", CharID))
    end
  end
  if nil == next(Targets) then
    _SP.Logger.LogWarn(string.format("s_BW_AssassinateAbility:_ComputePreloadTargetCharIDs: no protagonist in team (Male=%s Female=%s Team=[%s]); SM_Assassinate will not be loaded this round", tostring(MaleID), tostring(FemaleID), _ArrayToString(TeamCharacterIDs)))
  end
  return Targets
end

function s_BW_AssassinateAbility:_RequestPreload()
  _SP.Logger.Log(string.format("s_BW_AssassinateAbility:_RequestPreload entry; currently loaded by char: %s", _LoadedMapToString(self.LoadedPSMsByCharacter)))
  local RoleManager = _SP.ModuleManager:GetSubModule("RoleManager")
  if nil == RoleManager then
    _SP.Logger.LogError("s_BW_AssassinateAbility:_RequestPreload: RoleManager is nil")
    return
  end
  if nil == RoleManager.RequestExtraPSMLoadForCharacter then
    _SP.Logger.LogError("s_BW_AssassinateAbility:_RequestPreload: RequestExtraPSMLoadForCharacter unavailable on RoleManager")
    return
  end
  local PDD = _SP.ModuleManager:GetSubModule("PlayerDetailDataModule")
  if nil == PDD then
    _SP.Logger.LogError("s_BW_AssassinateAbility:_RequestPreload: PlayerDetailDataModule is nil")
    return
  end
  local Targets = self:_ComputePreloadTargetCharIDs(PDD)
  _SP.Logger.Log(string.format("s_BW_AssassinateAbility:_RequestPreload computed targets=[%s] PreloadPSMs=[%s]", _SetToString(Targets), table.concat(self:_GetPreloadPSMNames(), ",")))
  if nil ~= RoleManager.RequestExtraPSMUnLoadForCharacter then
    for OldID, PSMNames in pairs(self.LoadedPSMsByCharacter) do
      if not Targets[OldID] then
        for _, PSMName in ipairs(PSMNames) do
          RoleManager:RequestExtraPSMUnLoadForCharacter(OldID, PSMName)
        end
        self.LoadedPSMsByCharacter[OldID] = nil
        _SP.Logger.Log(string.format("s_BW_AssassinateAbility:_RequestPreload unloaded all PSMs for MainCharacter=%d", OldID))
      end
    end
  end
  local PreloadPSMNames = self:_GetPreloadPSMNames()
  for NewID, _ in pairs(Targets) do
    if self.LoadedPSMsByCharacter[NewID] == nil then
      local DispatchedPSMs = {}
      local bAllOk = true
      for _, PSMName in ipairs(PreloadPSMNames) do
        if RoleManager:RequestExtraPSMLoadForCharacter(NewID, PSMName) then
          table.insert(DispatchedPSMs, PSMName)
          _SP.Logger.Log(string.format("s_BW_AssassinateAbility:_RequestPreload %s dispatched for MainCharacter=%d", tostring(PSMName), NewID))
        else
          _SP.Logger.LogWarn(string.format("s_BW_AssassinateAbility:_RequestPreload %s NOT dispatched for MainCharacter=%d (rollback batch, retry on next CharacterCreated)", tostring(PSMName), NewID))
          bAllOk = false
          break
        end
      end
      if bAllOk then
        self.LoadedPSMsByCharacter[NewID] = DispatchedPSMs
      elseif nil ~= RoleManager.RequestExtraPSMUnLoadForCharacter then
        for _, AlreadyDispatched in ipairs(DispatchedPSMs) do
          RoleManager:RequestExtraPSMUnLoadForCharacter(NewID, AlreadyDispatched)
        end
      end
    end
  end
end

function s_BW_AssassinateAbility:_GetDebugSystem()
  local Parent = self:GetSubModule()
  if nil == Parent then
    return nil
  end
  return Parent:GetSubModuleSystem("AssassinateDebug")
end

function s_BW_AssassinateAbility:_CanInitiateAssassinate()
  if self:IsInAssassinate() then
    return false, "already assassinating"
  end
  local RoleManager = _SP.ModuleManager:GetSubModule("RoleManager")
  if nil == RoleManager then
    return false, "RoleManager nil"
  end
  if nil ~= RoleManager.IsRidingState and RoleManager:IsRidingState() then
    return false, "riding"
  end
  if nil ~= RoleManager.Vr_IsFalling and RoleManager:Vr_IsFalling() then
    return false, "falling"
  end
  if nil == self.CharacterInfoFacade then
    return false, "CharacterInfoFacade nil"
  end
  local SpecialMoveState = self.CharacterInfoFacade:GetCharacterSpecialMoveState()
  if SpecialMoveState > UE.ECharacterSpecialMoveState.Normal then
    return false, "special move"
  end
  local bIsNormalLoco = select(8, self.CharacterInfoFacade:GetEncounterState_CPP())
  if not bIsNormalLoco then
    return false, "not grounding locomotion"
  end
  return true, nil
end

function s_BW_AssassinateAbility:CanAssassinateNPC(NPCID)
  local bCan, Reason = self:_CanInitiateAssassinate()
  if not bCan then
    return false, Reason
  end
  if self.NPCMonsterManagerCpp == nil then
    return false, "NPCMonsterManagerCpp nil"
  end
  if type(NPCID) ~= "number" or NPCID <= 0 then
    return false, "invalid NPCID"
  end
  if not self.NPCMonsterManagerCpp:IsNPCAssassinatable(NPCID) then
    return false, "NPC not assassinatable"
  end
  local RoleManager = _SP.ModuleManager:GetSubModule("RoleManager")
  if nil == RoleManager or nil == RoleManager.TryPlayerAssassinate then
    return false, "RoleManager unavailable"
  end
  local AssassinatePSMName = self:_GetAssassinatePSMName()
  if not RoleManager:WasExtraPSMLoadCompleted(AssassinatePSMName) then
    return false, "PSM not loaded"
  end
  local NPCLoc = self.NPCMonsterManagerCpp:GetNPCLocation(NPCID)
  local PX, PY, PZ = RoleManager:GetCurrentCharacterLocation()
  if nil == NPCLoc or nil == PX then
    return false, "location query failed"
  end
  local PlayerLoc = UE.FVector(PX, PY, PZ)
  local MaxHeightDiff = self.SubModuleConfig and self.SubModuleConfig.AssassinateMaxHeightDiff or 150.0
  local HeightDiff = math.abs(PZ - NPCLoc.Z)
  if MaxHeightDiff < HeightDiff then
    if self.bDrawDebugTrace then
      _SP.Logger.Log(string.format("[AssassinateTrace] NPCID=%s height rejected: diff=%.1f max=%.1f | PlayerZ=%.1f NPCZ=%.1f", tostring(NPCID), HeightDiff, MaxHeightDiff, PZ, NPCLoc.Z))
    end
    return false, "height diff"
  end
  local bHit = UE.USPGameTraceSystem.LuaLineTraceSingleIgnorePlayer and UE.USPGameTraceSystem.LuaLineTraceSingleIgnorePlayer(_SP.GetWorld(), PlayerLoc, NPCLoc, UE.ECollisionChannel.ECC_Visibility, self.bDrawDebugTrace) or false
  if self.bDrawDebugTrace then
    _SP.Logger.Log(string.format("[AssassinateTrace] NPCID=%s bHit=%s | Player=(%.0f,%.0f,%.0f) NPC=(%.0f,%.0f,%.0f)", tostring(NPCID), tostring(bHit), PX, PY, PZ, NPCLoc.X, NPCLoc.Y, NPCLoc.Z))
  end
  if bHit then
    return false, "obstructed"
  end
  return true, nil
end

function s_BW_AssassinateAbility:TryAssassinate(NPCID)
  _SP.Logger.Log(string.format("s_BW_AssassinateAbility:TryAssassinate, NPCID=%s", tostring(NPCID)))
  local bCan, Reason = self:_CanInitiateAssassinate()
  if not bCan then
    _SP.Logger.LogError(string.format("s_BW_AssassinateAbility:TryAssassinate: gate failed (%s), NPCID=%s", tostring(Reason), tostring(NPCID)))
    return false, 0
  end
  if self.NPCMonsterManagerCpp == nil then
    _SP.Logger.LogError("s_BW_AssassinateAbility:TryAssassinate: NPCMonsterManagerCpp is nil")
    return false, 0
  end
  if type(NPCID) ~= "number" or NPCID <= 0 then
    _SP.Logger.LogError(string.format("s_BW_AssassinateAbility:TryAssassinate: invalid NPCID=%s", tostring(NPCID)))
    return false, 0
  end
  if not self.NPCMonsterManagerCpp:IsNPCAssassinatable(NPCID) then
    _SP.Logger.LogError(string.format("s_BW_AssassinateAbility:TryAssassinate: NPC %d is not assassinatable", NPCID))
    return false, 0
  end
  local RoleManager = _SP.ModuleManager:GetSubModule("RoleManager")
  if nil == RoleManager or nil == RoleManager.TryPlayerAssassinate then
    _SP.Logger.LogError("s_BW_AssassinateAbility:TryAssassinate: RoleManager TryPlayerAssassinate is unavailable")
    return false, 0
  end
  local NPCFeetLocUE = self.NPCMonsterManagerCpp:GetNPCFeetLocation(NPCID)
  local NPCRotUE = self.NPCMonsterManagerCpp:GetNPCRotation(NPCID)
  local PX, PY, PZ = RoleManager:GetCurrentCharacterFeetLocation()
  if nil == NPCFeetLocUE or nil == PX then
    _SP.Logger.LogError(string.format("s_BW_AssassinateAbility:TryAssassinate: failed to query NPC/Player transform, NPCID=%d", NPCID))
    return false, 0
  end
  local Ctx = {
    NPCID = NPCID,
    NPCLoc = _SP.TypeConversion.toLuaVector(NPCFeetLocUE),
    NPCRot = NPCRotUE and _SP.TypeConversion.toLuaRotator(NPCRotUE) or _SP.BaseType.FRotator:new(0, 0, 0),
    PlayerLoc = _SP.BaseType.FVector:new(PX, PY, PZ),
    NPCMonsterMgr = self.NPCMonsterManagerCpp
  }
  local Anchor = self.AnchorSelector:Select(Ctx)
  if nil == Anchor then
    _SP.Logger.LogError(string.format("s_BW_AssassinateAbility:TryAssassinate: anchor selector returned nil, NPCID=%d", NPCID))
    return false, 0
  end
  Anchor = self:_AdjustAnchorForClearPath(Anchor, NPCID)
  local AssassinatePSMName = self:_GetAssassinatePSMName()
  if not RoleManager:WasExtraPSMLoadCompleted(AssassinatePSMName) then
    _SP.Logger.LogError(string.format("s_BW_AssassinateAbility:TryAssassinate: %s not ready (preload still in flight); abort before NPC mutation, NPCID=%d", tostring(AssassinatePSMName), NPCID))
    return false, 0
  end
  local PDD = _SP.ModuleManager:GetSubModule("PlayerDetailDataModule")
  local CurrentCharID = RoleManager:GetCurrentCharacterID()
  local MaleID = PDD and PDD:GetMainCharacterID_Male() or nil
  local bByMale = nil ~= MaleID and CurrentCharID == MaleID
  bCan, Reason = self:_CanInitiateAssassinate()
  if not bCan then
    _SP.Logger.LogWarn(string.format("s_BW_AssassinateAbility:TryAssassinate: pre-commit gate failed (%s), NPCID=%s", tostring(Reason), tostring(NPCID)))
    return false, 0
  end
  self:_SetConflictingFunctionsDisabled(true)
  local Duration = self.NPCMonsterManagerCpp:NPCBeAssassinated(NPCID, Anchor, bByMale) or 0
  if Duration <= 0 then
    _SP.Logger.LogWarn(string.format("s_BW_AssassinateAbility:TryAssassinate failed, NPCID=%d, Duration=%s, bByMale=%s", NPCID, tostring(Duration), tostring(bByMale)))
  end
  if not RoleManager:TryPlayerAssassinate(Anchor) then
    self:_ClearAssassinateRestrictions()
    _SP.Logger.LogError(string.format("s_BW_AssassinateAbility:TryAssassinate: TryPlayerAssassinate failed, NPCID=%d (NPC side already triggered)", NPCID))
    return false, Duration
  end
  if nil == self.AssassinateTickHandle then
    self.AssassinateTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self._OnAssassinateTick)
  end
  local DebugSys = self:_GetDebugSystem()
  if nil ~= DebugSys then
    local AnchorLocUE = UE.UKismetMathLibrary.BreakTransform(Anchor)
    local AnchorLoc = _SP.TypeConversion.toLuaVector(AnchorLocUE)
    DebugSys:RecordSnapshot(Ctx.PlayerLoc, Ctx.NPCLoc, AnchorLoc, NPCID)
  end
  _SP.Logger.Log(string.format("s_BW_AssassinateAbility:TryAssassinate ok, NPCID=%d, AnimDuration=%f", NPCID, Duration))
  return true, Duration
end

function s_BW_AssassinateAbility:IsInAssassinate()
  local RoleManager = _SP.ModuleManager:GetSubModule("RoleManager")
  if nil == RoleManager or nil == RoleManager.GetFunctionState then
    return false
  end
  return RoleManager:GetFunctionState(UE.ERoleFunctionalState.Assassinate) == true
end

function s_BW_AssassinateAbility:OnAssassinateStarted(NPCID)
  _SP.Logger.Log(string.format("s_BW_AssassinateAbility:OnAssassinateStarted, NPCID=%s", tostring(NPCID)))
  if self.OnAssassinateStartDelegate ~= nil then
    self.OnAssassinateStartDelegate:Broadcast(NPCID)
  end
end

function s_BW_AssassinateAbility:OnAssassinatePostIdle(NPCID)
  _SP.Logger.Log(string.format("s_BW_AssassinateAbility:OnAssassinatePostIdle, NPCID=%s", tostring(NPCID)))
  if self.OnAssassinatePostIdleDelegate ~= nil then
    self.OnAssassinatePostIdleDelegate:Broadcast(NPCID)
  end
end

function s_BW_AssassinateAbility:OnRoleManagerCharacterCreated()
  _SP.Logger.Log("s_BW_AssassinateAbility:OnRoleManagerCharacterCreated")
  self:_RequestPreload()
end

function s_BW_AssassinateAbility:GM_SetDebugTrace(bEnable)
  self.bDrawDebugTrace = true == bEnable
  _SP.Logger.Log(string.format("[AssassinateTrace] GM_SetDebugTrace=%s", tostring(self.bDrawDebugTrace)))
end

return s_BW_AssassinateAbility
