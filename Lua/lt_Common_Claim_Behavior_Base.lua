local lt_Common_Claim_Behavior_Base = {}

function lt_Common_Claim_Behavior_Base:OnConstruct(Owner)
  self.Owner = Owner
end

function lt_Common_Claim_Behavior_Base:OnInteractingObjectStateChange(LastState, CurrentState)
  _SP.Logger.LogError("lt_Common_Claim_Behavior_Base:OnInteractingObjectStateChange not implemented by subclass")
end

function lt_Common_Claim_Behavior_Base:FindNearestSlot()
  _SP.Logger.LogError("lt_Common_Claim_Behavior_Base:FindNearestSlot not implemented by subclass")
  return nil
end

function lt_Common_Claim_Behavior_Base:OnDestroy()
end

return lt_Common_Claim_Behavior_Base
