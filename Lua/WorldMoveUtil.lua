local WorldMoveUtil = {}
local WorldRegionConfig = require("Module/CommonSubModule/SubModule_WorldRegion/SMC_Common_WorldRegion")

function WorldMoveUtil.GetMoveType(specialState, gait)
  local ECSMS = UE.ECharacterSpecialMoveState
  local TMT = WorldRegionConfig.TrackMoveType
  if nil == specialState or specialState == ECSMS.Normal or specialState == ECSMS.NoCare then
    local ESPMS = UE.ESPMoveState
    if gait == ESPMS.Walk then
      return TMT.Walk
    elseif gait == ESPMS.Run then
      return TMT.Run
    elseif gait == ESPMS.Sprint then
      return TMT.Sprint
    elseif gait == ESPMS.Fall then
      return TMT.Fall
    else
      return TMT.Other
    end
  end
  if specialState == ECSMS.CS_SM_Crouching then
    return TMT.Crouch
  end
  if specialState == ECSMS.CS_SM_NarrowWalking then
    return TMT.NarrowWalking
  end
  if specialState == ECSMS.CS_SM_JumpUp then
    return TMT.Jump
  end
  if specialState == ECSMS.CS_SM_HookMove then
    return TMT.Hook
  end
  if specialState == ECSMS.CS_SM_TrackFlying then
    return TMT.TrackFlying
  end
  if specialState == ECSMS.CS_SM_RapidAscent then
    return TMT.RapidAscent
  end
  if specialState == ECSMS.CS_SM_RapidDescent then
    return TMT.RapidDescent
  end
  return TMT.Other
end

function WorldMoveUtil.GetVehicleType(isRiding, isRidingFly)
  local TVT = WorldRegionConfig.TrackVehicleType
  if not isRiding then
    return TVT.Human
  end
  if isRidingFly then
    return TVT.FlyingHorse
  end
  return TVT.GroundHorse
end

return WorldMoveUtil
