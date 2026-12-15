local lt_BW_InteractingCondition_TrapDisAction = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")
local TrapTraceCapsuleRadius = 20
local TrapTraceCapsuleHalfHeight = 20

function lt_BW_InteractingCondition_TrapDisAction:OnInitialize(ConditionConfig)
  self.DistanceType = ConditionConfig.DistanceType
  self.CheckDistance = ConditionConfig.CheckDistance
  self.ActionShowNameID = ConditionConfig.ActionShowNameID
  self.IconID = ConditionConfig.IconID
  self.ShowPriority = ConditionConfig.ShowPriority
  self.WaitPlayerCaptureAnimTime = ConditionConfig.WaitPlayerCaptureAnimTime
  self.WaitPlayerExitCaptureAnimTime = ConditionConfig.WaitPlayerExitCaptureAnimTime
  self.bInDistance = false
  self:InitIconData()
  self.OwnerStateFlowItem:SetNeedTickDistanceToPlayer(true)
  if self.InteractingActor ~= nil then
    self.LuaInitLocation = _SP.TypeConversion.toLuaVector(self.InteractingActor:K2_GetActorLocation())
  end
  local MaxCompensation = math.max(SubModuleConfig.RoleStopDistance or 0, SubModuleConfig.HorseStopDistance or 0)
  self.MaxSpatialTickDistance = self.CheckDistance + MaxCompensation
  if self.DistanceType == UE.ESPConditionDistanceType.DistanceHorizontal then
    local ZOffset = self.InteractingActor and self.InteractingActor.TraceDistance or 2000
    if self.InteractingActor ~= nil and self.InteractingActor.TargetLocation then
      ZOffset = self.LuaInitLocation.z - self.InteractingActor.TargetLocation.Z
    end
    self.MaxSpatialTickDistance = math.sqrt(ZOffset * ZOffset + self.MaxSpatialTickDistance * self.MaxSpatialTickDistance)
    self.DisRangeCheckType = SubModuleConfig.RangeCheckType.Cylindrical
  end
end

function lt_BW_InteractingCondition_TrapDisAction:OnUnInitialize()
  self.OwnerStateFlowItem:SetNeedTickDistanceToPlayer(false)
  self:OnLeaveDistance()
end

function lt_BW_InteractingCondition_TrapDisAction:OnConditionDeActive()
  self:OnLeaveDistance()
end

function lt_BW_InteractingCondition_TrapDisAction:InitIconData()
  self.ActionIcon = ""
  if self.ActionShowNameID <= 0 or self.IconID <= 0 then
    local FunctionalNPCModule = _SP.ModuleManager:GetSubModule("FunctionalNPCModule")
    if nil == FunctionalNPCModule then
      return
    end
    local NPCIconData = FunctionalNPCModule:GetNPCIconDataByObjectInstanceID(self.InteractingInstanceID)
    if NPCIconData then
      if self.ActionShowNameID <= 0 then
        self.ActionShowNameID = NPCIconData.IconNameID or 0
      end
      if self.IconID <= 0 then
        self.IconID = NPCIconData.IconType or 0
      end
    end
  end
  if self.IconID > 0 then
    local NPCIconConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_FunctionalNPCIconTable, self.IconID)
    if NPCIconConfig then
      self.ActionIcon = NPCIconConfig.IconPath
    end
  end
end

function lt_BW_InteractingCondition_TrapDisAction:OnCoreTick()
  local CurrentDistance = self:GetOwnerDistanceToPlayer(self.DisRangeCheckType)
  if CurrentDistance < 0 then
    return
  end
  if CurrentDistance > self.MaxSpatialTickDistance then
    self:OnLeaveDistance()
    return
  end
  if CurrentDistance > self.CheckDistance then
    self:OnLeaveDistance()
  else
    local bBlocked = self:CheckPlayerToTrapBlocked()
    if bBlocked then
      self:OnLeaveDistance()
    else
      self:OnEnterDistance()
    end
  end
end

function lt_BW_InteractingCondition_TrapDisAction:IsSpatialTickCondition()
  return true
end

function lt_BW_InteractingCondition_TrapDisAction:GetSpatialTickDistance()
  return self.MaxSpatialTickDistance
end

function lt_BW_InteractingCondition_TrapDisAction:CheckPlayerToTrapBlocked()
  if self.InteractingActor == nil or not self.InteractingActor:IsValid() then
    return false
  end
  local World = _SP.GetWorld()
  if nil == World then
    _SP.Logger.LogError("lt_BW_InteractingCondition_TrapDisAction:CheckPlayerToTrapBlocked GetWorld failed, InstanceID : %s", tostring(self.InteractingInstanceID))
    return false
  end
  local PlayerCharacter
  local GameSystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  if nil ~= GameSystemManager then
    local RoleManagerSystem = GameSystemManager:GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
    if nil ~= RoleManagerSystem then
      PlayerCharacter = RoleManagerSystem:Ca_GetCurrentCharacter()
    end
  end
  if nil == PlayerCharacter then
    return false
  end
  local ActorsToIgnore = UE.TArray(UE.AActor)
  ActorsToIgnore:Add(PlayerCharacter)
  ActorsToIgnore:Add(self.InteractingActor)
  local TraceStart = PlayerCharacter:K2_GetActorLocation()
  local TraceEnd = self.InteractingActor:K2_GetActorLocation()
  local bBlocked = UE.USPGameTraceSystem.LuaCapsuleTraceSingleByChannelWithIgnore(World, TraceStart, TraceEnd, TrapTraceCapsuleRadius, TrapTraceCapsuleHalfHeight, UE.ECollisionChannel.ECC_GameTraceChannel7, ActorsToIgnore, self.bEnableDebug == true)
  return true == bBlocked
end

function lt_BW_InteractingCondition_TrapDisAction:OnEnterDistance()
  if self.bInDistance == true then
    return
  end
  self.bInDistance = true
  _SP.Logger.LogWithGFrameNumber("lt_BW_InteractingCondition_TrapDisAction:OnEnterDistance()")
  local UIHookActionSystem = self.ParentSubModule:GetSubModuleSystem("UIHookAction")
  if nil ~= UIHookActionSystem then
    self.UIActionID = UIHookActionSystem:RegisterUIAction(self.InteractingInstanceID, self.ActionShowNameID, self.ActionIcon, self.ShowPriority, self.LuaInitLocation, self, self.OnDistanceActionExecute)
  else
    _SP.Logger.LogWarn("lt_BW_InteractingCondition_TrapDisAction:OnEnterDistance() get s_BW_InteractingObject_UIHookAction fail, can not RegisterUIAction")
  end
end

function lt_BW_InteractingCondition_TrapDisAction:OnLeaveDistance()
  if self.bInDistance == false then
    return
  end
  _SP.Logger.LogWithGFrameNumber("=====lt_BW_InteractingCondition_TrapDisAction:OnLeaveDistance()======")
  local UIHookActionSystem = self.ParentSubModule:GetSubModuleSystem("UIHookAction")
  if nil ~= UIHookActionSystem and nil ~= self.UIActionID then
    UIHookActionSystem:UnRegisterUIAction(self.InteractingInstanceID, self.UIActionID)
    self.UIActionID = nil
  end
  self.bInDistance = false
end

function lt_BW_InteractingCondition_TrapDisAction:OnDistanceActionExecute()
  self:OnLeaveDistance()
  local InteractiveSystem = self:GetInteractiveSystem()
  if nil ~= InteractiveSystem then
    local TrapLocation = self.InteractingActor:K2_GetActorLocation()
    InteractiveSystem:OnEnterTrapInteractive(self.InteractingInstanceID, TrapLocation, self.WaitPlayerCaptureAnimTime, self.WaitPlayerExitCaptureAnimTime)
  end
  self:OnConditionFinish()
end

function lt_BW_InteractingCondition_TrapDisAction:RefreshInteractingDebug_Initialize()
end

function lt_BW_InteractingCondition_TrapDisAction:RefreshInteractingDebug_UnInitialize()
end

return lt_BW_InteractingCondition_TrapDisAction
