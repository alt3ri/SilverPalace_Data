local lt_SSO_ReturnPosMonitor = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_MonitorBase")
local WorldMoveUtil = require("Module/CommonSubModule/SubModule_WorldRegion/ModuleSystem/WorldMoveUtil")
local WorldRegionConfig = require("Module/CommonSubModule/SubModule_WorldRegion/SMC_Common_WorldRegion")

function lt_SSO_ReturnPosMonitor:OnCoreTick_Derived(dt, CharacterInfoFacade)
  self:OnStateChanged(self:CanUseReturnPos(CharacterInfoFacade))
end

function lt_SSO_ReturnPosMonitor:CanUseReturnPos(CharacterInfoFacade)
  local Elevator = self.ParentSubModule:GetOtherSubModule("Elevator")
  if Elevator and Elevator:CheckPlayerInElevator() then
    return false
  end
  local PublicTransit = self.ParentSubModule:GetOtherSubModule("PublicTransit")
  if PublicTransit and PublicTransit:CheckPlayerInTransit() then
    return false
  end
  local RoleManager = self.ParentSubModule:GetOtherSubModule("RoleManager")
  if not CharacterInfoFacade or not RoleManager then
    return false
  end
  local bValid, bIsRiding = CharacterInfoFacade:GetRidingMode()
  local SpecialMoveState = CharacterInfoFacade:GetCharacterSpecialMoveState()
  local MoveGait = CharacterInfoFacade:GetCurControlCharacterMoveState()
  if not bValid or nil == SpecialMoveState or nil == MoveGait or MoveGait == UE.ESPMoveState.Count then
    return false
  end
  bIsRiding = bIsRiding or RoleManager:IsTransitingRidingState()
  local bVehicleRiding, bWithWings, bGrounded = RoleManager:GetRidingStateDetail()
  local bIsRidingFly = bVehicleRiding and bWithWings and not bGrounded
  local MoveType = WorldMoveUtil.GetMoveType(SpecialMoveState, MoveGait)
  local VehicleType = WorldMoveUtil.GetVehicleType(bIsRiding, bIsRidingFly)
  local TMT = WorldRegionConfig.TrackMoveType
  local TVT = WorldRegionConfig.TrackVehicleType
  return (MoveType == TMT.Other or MoveType == TMT.Walk or MoveType == TMT.Run or MoveType == TMT.Sprint) and (VehicleType == TVT.Human or VehicleType == TVT.GroundHorse)
end

function lt_SSO_ReturnPosMonitor:GetName()
  return "ReturnPos"
end

return _SP.LuaClass(lt_SSO_ReturnPosMonitor)
