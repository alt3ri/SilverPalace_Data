local lt_Common_Claim_Behavior_Chair = _SP.MakeClass("Module/CommonSubModule/SubModule_Claim/ModuleSystem/Instances/Behaviors/lt_Common_Claim_Behavior_Base")

function lt_Common_Claim_Behavior_Chair:GetInteractiveSystem()
  local FunctionalNPCModule = _SP.ModuleManager.CurrentModule:GetSubModule("FunctionalNPCModule")
  if FunctionalNPCModule then
    return FunctionalNPCModule:GetSubModuleSystem("InteractiveSystem")
  end
  return nil
end

function lt_Common_Claim_Behavior_Chair:OnDestroy()
  self:UnbindSeatedKey()
end

function lt_Common_Claim_Behavior_Chair:UnbindSeatedKey()
  if self.LK_Key_Handle == nil then
    return
  end
  local InputSys = _SP.ModuleManager:GetSubModule("InputSystem")
  if InputSys then
    InputSys:UnBindLogicKeyEvent(self.LK_Key_Handle)
  end
  self.LK_Key_Handle = nil
end

function lt_Common_Claim_Behavior_Chair:OnMoveKeyPressed()
  local Handle = self.Owner.InteractingObjectHandle
  self:UnbindSeatedKey()
  if Handle then
    Handle:SendLogicEvent("LogickEvent_GOGOGO")
  end
end

function lt_Common_Claim_Behavior_Chair:FindNearestSlot()
  local slots = self.Owner:GetSlotWorldTransforms()
  if 0 == #slots then
    return nil
  end
  local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
  if nil == RoleManagerModule then
    _SP.Logger.LogWarn("lt_Common_Claim_Behavior_Chair:FindNearestSlot, RoleManagerModule is nil")
    return nil
  end
  local px, py, pz = RoleManagerModule:GetCurrentCharacterLocation()
  local bestIndex = 1
  local bestDistSq = math.huge
  for i, slot in ipairs(slots) do
    local dx = slot.Position.x - px
    local dy = slot.Position.y - py
    local dz = slot.Position.z - pz
    local distSq = dx * dx + dy * dy + dz * dz
    if bestDistSq > distSq then
      bestDistSq = distSq
      bestIndex = i
    end
  end
  return {
    Position = slots[bestIndex].Position,
    Rotation = slots[bestIndex].Rotation,
    SlotIndex = bestIndex
  }
end

function lt_Common_Claim_Behavior_Chair:BindSeatedKey()
  self:UnbindSeatedKey()
  local InputSys = _SP.ModuleManager:GetSubModule("InputSystem")
  if nil == InputSys then
    return
  end
  self.LK_Key_Handle = InputSys:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.NPCInteractive, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move, UE.ESPInputTriggerType.Pressed, self, self.OnMoveKeyPressed)
end

function lt_Common_Claim_Behavior_Chair:OnInteractingObjectStateChange(LastState, CurrentState)
  local ClaimState = self.Owner.ParentSystem.ParentSubModule.SubModuleConfig.ClaimState
  if CurrentState == ClaimState.Seated then
    self:BindSeatedKey()
  elseif LastState == ClaimState.Seated then
    self:UnbindSeatedKey()
  end
  if LastState == ClaimState.Standed and CurrentState == ClaimState.SittingDown then
    self:TrackDataReport_Interaction()
    local slotInfo = self:FindNearestSlot()
    if slotInfo then
      local GameSystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
      local RoleManager = GameSystemManager and GameSystemManager:GetGameSystem(UE.USPRoleManagerSystem.StaticClass()) or nil
      if RoleManager then
        local sitTransform = _SP.TypeConversion.NewTransform(slotInfo.Position, slotInfo.Rotation)
        RoleManager:TryRequestSitChair(sitTransform, false)
      end
    end
    local InteractiveSystem = self:GetInteractiveSystem()
    if InteractiveSystem and self.Owner.InteractingObjectHandle then
      InteractiveSystem:SetHideMouseAllTime(true)
    end
  elseif LastState == ClaimState.SittingDown and CurrentState == ClaimState.Seated then
    local PlayerDetailDataModule = _SP.ModuleManager.CurrentModule:GetSubModule("PlayerDetailDataModule")
    if PlayerDetailDataModule then
      PlayerDetailDataModule:TryHealAllCharacter()
    end
  elseif LastState == ClaimState.Seated and CurrentState == ClaimState.StandingUp then
    local GameSystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
    local RoleManager = GameSystemManager and GameSystemManager:GetGameSystem(UE.USPRoleManagerSystem.StaticClass()) or nil
    if RoleManager then
      RoleManager:TryExitSitChair()
    end
  elseif LastState == ClaimState.StandingUp and CurrentState == ClaimState.Standed then
    local InteractiveSystem = self:GetInteractiveSystem()
    if InteractiveSystem and self.Owner.InteractingObjectHandle then
      InteractiveSystem:SetHideMouseAllTime(false)
      InteractiveSystem:FinishInteractive(self.Owner.InteractingObjectHandle.InteractingObjectInstanceID, false)
    end
  elseif LastState == ClaimState.Standed and CurrentState == ClaimState.EnterDoubSit then
    if self.Owner.InstanceData then
      local FollowAssistantModule = _SP.ModuleManager.CurrentModule.SubModules.FollowAssistantModule
      if FollowAssistantModule then
        local InteractiveSystem = self:GetInteractiveSystem()
        if InteractiveSystem then
          InteractiveSystem:SetHideUIActionForce(true)
        end
        if FollowAssistantModule:RequestDuoSit({
          Location = self.Owner.InstanceData.Position,
          Rotation = self.Owner.InstanceData.Rotation
        }) then
          if not self.DuoSitPlayOverHandle then
            self.DuoSitPlayOverHandle = FollowAssistantModule:RegisterOnScenarioPlayOver(self, self.OnDuoSitScenarioPlayOver)
          end
        else
          self:OnDuoSitScenarioPlayOver()
        end
      end
    end
  elseif LastState == ClaimState.EnterDoubSit and CurrentState == ClaimState.Standed then
    local InteractiveSystem = self:GetInteractiveSystem()
    if InteractiveSystem and self.Owner.InteractingObjectHandle then
      InteractiveSystem:SetHideUIActionForce(false)
    end
    self:UnRegisterDuoSitPlayOver()
  end
end

function lt_Common_Claim_Behavior_Chair:OnDuoSitScenarioPlayOver()
  self:LeaveChair()
end

function lt_Common_Claim_Behavior_Chair:UnRegisterDuoSitPlayOver()
  if self.DuoSitPlayOverHandle then
    local FollowAssistantModule = _SP.ModuleManager.CurrentModule.SubModules.FollowAssistantModule
    if FollowAssistantModule then
      FollowAssistantModule:UnRegisterOnScenarioPlayOver(self.DuoSitPlayOverHandle)
    end
    self.DuoSitPlayOverHandle = nil
  end
end

function lt_Common_Claim_Behavior_Chair:LeaveChair()
  if self.Owner.InteractingObjectHandle then
    self.Owner.InteractingObjectHandle:SendLogicEvent("LeaveChair")
  end
end

function lt_Common_Claim_Behavior_Chair:TrackDataReport_Interaction()
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.npc_type = "4"
  event_data.npc_id = tostring(self.Owner.InstanceData.InteractingEntityID)
  event_data.npc_entity_id = tostring(self.Owner.ID)
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Npc, config.SubCategoryType.Npc_Interaction, event_data)
end

return lt_Common_Claim_Behavior_Chair
