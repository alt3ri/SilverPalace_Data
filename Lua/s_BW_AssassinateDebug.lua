local s_BW_AssassinateDebug = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local DEBUG_SPHERE_RADIUS = 80
local DEBUG_SPHERE_SEGMENTS = 12
local DEBUG_TEXT_Z_OFFSET = 150
local COLOR_SPHERE = {
  x = 1.0,
  y = 0.0,
  z = 0.0,
  w = 1.0
}
local COLOR_TEXT = {
  x = 1.0,
  y = 1.0,
  z = 0.0,
  w = 1.0
}
local SNAPSHOT_LIFETIME = 5.0
local SNAPSHOT_SPHERE_RADIUS = 60
local SNAPSHOT_ARROW_SIZE = 60
local SNAPSHOT_ARROW_THICKNESS = 3.0
local SNAPSHOT_PLAYER_Z_OFFSET = 150
local SNAPSHOT_NPC_Z_OFFSET = 90
local SNAPSHOT_TEXT_Z_OFFSET = 60
local COLOR_SNAPSHOT_PLAYER_BEFORE = {
  x = 0.5,
  y = 0.9,
  z = 1.0,
  w = 1.0
}
local COLOR_SNAPSHOT_PLAYER_AFTER = {
  x = 0.0,
  y = 0.6,
  z = 1.0,
  w = 1.0
}
local COLOR_SNAPSHOT_NPC_BEFORE = {
  x = 1.0,
  y = 0.7,
  z = 0.4,
  w = 1.0
}
local COLOR_SNAPSHOT_NPC_AFTER = {
  x = 1.0,
  y = 0.3,
  z = 0.0,
  w = 1.0
}

local function DrawSnapshotArrow(Start, End_, Color)
end

function s_BW_AssassinateDebug:OnConstruct(waitingList)
  self.bDrawDebug = false
  self.bDrawSnapshot = false
  self.OnFastCoreTickHandle = nil
  self.NPCMonsterManagerCpp = nil
end

function s_BW_AssassinateDebug:OnInitialize(waitingList)
  if _SP.LuaCoreTicker == nil then
    _SP.Logger.LogError("s_BW_AssassinateDebug:OnInitialize: LuaCoreTicker is nil")
    return
  end
  self.OnFastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
  local GameSystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  if nil ~= GameSystemManager then
    self.NPCMonsterManagerCpp = GameSystemManager:GetGameSystem(UE.UNPCMonsterManager.StaticClass())
  end
  if nil == self.NPCMonsterManagerCpp then
    _SP.Logger.LogWarn("s_BW_AssassinateDebug:OnInitialize: NPCMonsterManagerCpp is nil")
  end
  _SP.Logger.Log("s_BW_AssassinateDebug:OnInitialize done")
end

function s_BW_AssassinateDebug:OnInitializeNetworkData(waitingList)
end

function s_BW_AssassinateDebug:OnActive()
end

function s_BW_AssassinateDebug:OnClear(waitingList)
end

function s_BW_AssassinateDebug:OnUnInitialize()
  if self.OnFastCoreTickHandle ~= nil then
    if nil ~= _SP.LuaCoreTicker then
      _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.OnFastCoreTickHandle)
    end
    self.OnFastCoreTickHandle = nil
  end
  self.bDrawDebug = false
  self.bDrawSnapshot = false
  self.NPCMonsterManagerCpp = nil
  _SP.Logger.Log("s_BW_AssassinateDebug:OnUnInitialize done")
end

function s_BW_AssassinateDebug:_ForEachAssassinatableNPCID(Callback)
  if self.NPCMonsterManagerCpp == nil or nil == Callback then
    return
  end
  local NPCIDs = self.NPCMonsterManagerCpp:GetAssassinatableNPCIDs()
  if nil == NPCIDs then
    return
  end
  if nil ~= NPCIDs.Length and nil ~= NPCIDs.Get then
    local Count = NPCIDs:Length()
    for Index = 1, Count do
      Callback(NPCIDs:Get(Index))
    end
    return
  end
  if type(NPCIDs) == "table" then
    for _, NPCID in ipairs(NPCIDs) do
      Callback(NPCID)
    end
  end
end

function s_BW_AssassinateDebug:_GetGameplaySystem()
  local Parent = self:GetSubModule()
  if nil == Parent then
    _SP.Logger.LogError("s_BW_AssassinateDebug: parent SubModule is nil")
    return nil
  end
  local Sys = Parent:GetSubModuleSystem("AssassinateAbility")
  if nil == Sys then
    _SP.Logger.LogError("s_BW_AssassinateDebug: AssassinateAbility system not found")
    return nil
  end
  return Sys
end

function s_BW_AssassinateDebug:SetDebugDraw(bEnable)
  local NewValue = true == bEnable
  if self.bDrawDebug == NewValue then
    return
  end
  self.bDrawDebug = NewValue
  _SP.Logger.Log(string.format("s_BW_AssassinateDebug:SetDebugDraw bDrawDebug=%s", tostring(self.bDrawDebug)))
end

function s_BW_AssassinateDebug:IsDebugDrawEnabled()
  return self.bDrawDebug == true
end

function s_BW_AssassinateDebug:SetSnapshotDraw(bEnable)
  local NewValue = true == bEnable
  if self.bDrawSnapshot == NewValue then
    return
  end
  self.bDrawSnapshot = NewValue
  _SP.Logger.Log(string.format("s_BW_AssassinateDebug:SetSnapshotDraw bDrawSnapshot=%s", tostring(self.bDrawSnapshot)))
end

function s_BW_AssassinateDebug:IsSnapshotDrawEnabled()
  return self.bDrawSnapshot == true
end

function s_BW_AssassinateDebug:RecordSnapshot(PlayerBeforeLoc, NPCBeforeLoc, AnchorLoc, NPCID)
  if not self.bDrawSnapshot then
    return
  end
  if _SP.DebugDrawUtil == nil then
    return
  end
  if nil == PlayerBeforeLoc or nil == NPCBeforeLoc or nil == AnchorLoc then
    _SP.Logger.LogError("s_BW_AssassinateDebug:RecordSnapshot: nil location")
    return
  end
  local NPCIDLabel = NPCID and tostring(NPCID) or "?"
  
  local function lift(Loc, Z)
    return _SP.BaseType.FVector:new(Loc.x, Loc.y, Loc.z + Z)
  end
  
  local PB = lift(PlayerBeforeLoc, SNAPSHOT_PLAYER_Z_OFFSET)
  local PA = lift(AnchorLoc, SNAPSHOT_PLAYER_Z_OFFSET)
  local NB = lift(NPCBeforeLoc, SNAPSHOT_NPC_Z_OFFSET)
  local NA = lift(AnchorLoc, SNAPSHOT_NPC_Z_OFFSET)
  DrawSnapshotArrow(PB, PA, COLOR_SNAPSHOT_PLAYER_AFTER)
  DrawSnapshotArrow(NB, NA, COLOR_SNAPSHOT_NPC_AFTER)
end

function s_BW_AssassinateDebug:OnFastCoreTick(DeltaTime)
  if not self.bDrawDebug then
    return
  end
  if _SP.DebugDrawUtil == nil then
    return
  end
  if nil == self.NPCMonsterManagerCpp then
    return
  end
  self:_ForEachAssassinatableNPCID(function(NPCID)
    if type(NPCID) ~= "number" or NPCID <= 0 then
      return
    end
    local LocUE = self.NPCMonsterManagerCpp:GetNPCLocation(NPCID)
    if nil == LocUE then
      return
    end
    local Loc = _SP.TypeConversion.toLuaVector(LocUE)
    if nil == Loc then
      return
    end
  end)
end

function s_BW_AssassinateDebug:TriggerAssassinateOnFirstCandidate()
  local Gameplay = self:_GetGameplaySystem()
  if nil == Gameplay then
    return false
  end
  local NPCID
  self:_ForEachAssassinatableNPCID(function(InNPCID)
    if nil == NPCID and type(InNPCID) == "number" and InNPCID > 0 then
      NPCID = InNPCID
    end
  end)
  if nil == NPCID then
    _SP.Logger.LogError("s_BW_AssassinateDebug:TriggerAssassinateOnFirstCandidate: no candidate found")
    return false
  end
  _SP.Logger.Log(string.format("s_BW_AssassinateDebug:TriggerAssassinateOnFirstCandidate, picked NPCID=%s", tostring(NPCID)))
  local bOk = Gameplay:TryAssassinate(NPCID)
  return bOk
end

return s_BW_AssassinateDebug
