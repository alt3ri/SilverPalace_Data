local PositionSelector = {}
local math_floor = math.floor
local math_cos = math.cos
local math_sin = math.sin
local math_rad = math.rad
local math_sqrt = math.sqrt
local math_huge = math.huge

function PositionSelector:GetWarpLocation(NPCDataCache)
  if NPCDataCache then
    return NPCDataCache.location
  end
  return nil
end

function PositionSelector:GetReturnTransform(EnterBattleContext, NPCDataCache)
  return EnterBattleContext.PlayerInitTransform
end

function PositionSelector:GetMonsterInitTransform(NPCDataCache, EnterBattleContext)
  if not NPCDataCache or not NPCDataCache.feetlocation then
    _SP.Logger.LogError("[NPCEB][PositionSelector] GetMonsterInitTransform, NPCDataCache or feetlocation is nil")
    return nil, nil
  end
  local feetLocation = NPCDataCache.feetlocation
  local rotation
  if EnterBattleContext and EnterBattleContext.bPositioningValid and EnterBattleContext.TargetBasePoint then
    local bp = EnterBattleContext.TargetBasePoint
    local dx = bp.x - feetLocation.X
    local dy = bp.y - feetLocation.Y
    local yawDeg = math.deg(math.atan(dy, dx))
    rotation = UE.FRotator(0, yawDeg, 0)
  else
    local rot = NPCDataCache.rotation
    if rot then
      rotation = UE.FRotator(rot.Pitch or rot.pitch or 0, rot.Yaw or rot.yaw or 0, rot.Roll or rot.roll or 0)
    else
      rotation = UE.FRotator(0, 0, 0)
    end
  end
  return feetLocation, rotation
end

local function BattleAreaValidator(candidatePoint, ctx)
  local battleAreaModule = ctx.battleAreaModule
  local battleAreaID = ctx.currentBattleAreaID
  if not (battleAreaModule and battleAreaID) or 0 == battleAreaID then
    return false, "BattleAreaModule or BattleAreaID invalid"
  end
  local uePos = _SP.BaseType.FVector:new(candidatePoint.x, candidatePoint.y, candidatePoint.z)
  if battleAreaModule:IsTargetInBattleArea(battleAreaID, uePos) then
    return true, nil
  end
  return false, "outside BattleArea"
end

local CAPSULE_RADIUS = 42
local CAPSULE_HALF_HEIGHT = 90
local OVERLAP_OBJECT_TYPES

local function CapsuleOverlapValidator(candidatePoint, ctx)
  local world = _SP.GetWorld()
  if not world then
    return false, "no world context"
  end
  if not OVERLAP_OBJECT_TYPES then
    OVERLAP_OBJECT_TYPES = UE.TArray(UE.EObjectTypeQuery)
    OVERLAP_OBJECT_TYPES:Add(UE.EObjectTypeQuery.ObjectTypeQuery1)
  end
  local pos = UE.FVector(candidatePoint.x, candidatePoint.y, candidatePoint.z + CAPSULE_HALF_HEIGHT)
  local bHit = UE.USPGameTraceSystem.LuaCapsuleTraceSingleForObjects(world, pos, pos, CAPSULE_RADIUS, CAPSULE_HALF_HEIGHT, OVERLAP_OBJECT_TYPES, ctx.bDebugVisualize or false)
  if bHit then
    return false, "capsule overlap"
  end
  return true, nil
end

PositionSelector.Validators = {
  {
    name = "BattleAreaValidator",
    fn = BattleAreaValidator
  },
  {
    name = "CapsuleOverlapValidator",
    fn = CapsuleOverlapValidator
  }
}

function PositionSelector:GenerateCandidatePoints(monsterPos, R, lateralOffset, angleStep)
  local candidates = {}
  local count = math_floor(360 / angleStep)
  local mx, my, mz = monsterPos.x, monsterPos.y, monsterPos.z
  for i = 0, count - 1 do
    local angleDeg = i * angleStep
    local angleRad = math_rad(angleDeg)
    local bx = mx + R * math_cos(angleRad)
    local by = my + R * math_sin(angleRad)
    local basePoint = {
      x = bx,
      y = by,
      z = mz
    }
    local dirToMonsterX = mx - bx
    local dirToMonsterY = my - by
    local dirLen = math_sqrt(dirToMonsterX * dirToMonsterX + dirToMonsterY * dirToMonsterY)
    if dirLen > 0 then
      dirToMonsterX = dirToMonsterX / dirLen
      dirToMonsterY = dirToMonsterY / dirLen
    end
    local localXx = dirToMonsterY
    local localXy = -dirToMonsterX
    local cx = bx + localXx * lateralOffset
    local cy = by + localXy * lateralOffset
    local characterPoint = {
      x = cx,
      y = cy,
      z = mz
    }
    candidates[#candidates + 1] = {
      basePoint = basePoint,
      characterPoint = characterPoint,
      angleIndex = i
    }
  end
  _SP.Logger.LogFormat("[NPCEB][PositionSelector] Generated %d candidates, R=%.0f, Offset=%.0f, AngleStep=%.0f", #candidates, R, lateralOffset, angleStep)
  return candidates
end

function PositionSelector:SortByDistance(candidates, playerPos)
  local px, py, pz = playerPos.x, playerPos.y, playerPos.z
  for _, c in ipairs(candidates) do
    local bp = c.basePoint
    local dx, dy, dz = bp.x - px, bp.y - py, bp.z - pz
    c._distSq = dx * dx + dy * dy + dz * dz
  end
  table.sort(candidates, function(a, b)
    if a._distSq ~= b._distSq then
      return a._distSq < b._distSq
    end
    return a.angleIndex < b.angleIndex
  end)
end

function PositionSelector:FindExposeEntryPosition(monsterPos, playerPos, config, ctx, bDebugVisualize)
  ctx.playerPosition = playerPos
  ctx.bDebugVisualize = bDebugVisualize
  local candidates = self:GenerateCandidatePoints(monsterPos, config.R, config.Offset, config.AngleStep)
  self:SortByDistance(candidates, playerPos)
  for i, candidate in ipairs(candidates) do
    local passed = true
    for _, validator in ipairs(self.Validators) do
      local ok, reason = validator.fn(candidate.characterPoint, ctx)
      if not ok then
        _SP.Logger.LogFormat("[NPCEB][PositionSelector] Candidate #%d rejected by %s: %s", i, validator.name, reason or "unknown")
        passed = false
        break
      end
    end
    if passed then
      local cp = candidate.characterPoint
      _SP.Logger.LogFormat("[NPCEB][PositionSelector] Selected candidate #%d at (%.1f, %.1f, %.1f)", i, cp.x, cp.y, cp.z)
      local result = {
        characterPosition = candidate.characterPoint,
        basePoint = candidate.basePoint,
        valid = true
      }
      return result
    end
  end
  _SP.Logger.LogFormat("[NPCEB][PositionSelector] All %d candidates rejected", #candidates)
  return {valid = false}
end

return PositionSelector
