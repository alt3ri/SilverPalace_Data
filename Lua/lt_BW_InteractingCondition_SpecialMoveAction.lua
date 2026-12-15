local lt_BW_InteractingCondition_SpecialMoveAction = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()

function lt_BW_InteractingCondition_SpecialMoveAction:OnInitialize(ConditionConfig)
  self.Config = {
    ICSM_Action = ConditionConfig.ICSM_Action,
    ICSM_UI_ShowNameID = ConditionConfig.ICSM_UI_ShowNameID
  }
  self.ShowPriority = ConditionConfig.ShowPriority
  self.UIActionID = nil
end

function lt_BW_InteractingCondition_SpecialMoveAction:OnUnInitialize()
end

function lt_BW_InteractingCondition_SpecialMoveAction:OnCoreTick()
end

function lt_BW_InteractingCondition_SpecialMoveAction:NeedTick()
  return false
end

function lt_BW_InteractingCondition_SpecialMoveAction:OnConditionActive()
end

function lt_BW_InteractingCondition_SpecialMoveAction:OnConditionDeActive()
end

function lt_BW_InteractingCondition_SpecialMoveAction:OnReceiveLogicEvent(LogicEventKey)
end

function lt_BW_InteractingCondition_SpecialMoveAction:ShowCommonUI(InShowNameID)
  local UIActionSystem = self.ParentSubModule:GetSubModuleSystem("UIActionSystem")
  if nil ~= UIActionSystem then
    self.UIActionID = UIActionSystem:RegisterUIAction(self.InteractingInstanceID, InShowNameID, "", self.ShowPriority, self, self.OnUIActionExecute)
  end
end

function lt_BW_InteractingCondition_SpecialMoveAction:HideCommonUI()
  if self.UIActionID == nil then
    return
  end
  local UIActionSystem = self.ParentSubModule:GetSubModuleSystem("UIActionSystem")
  if nil ~= UIActionSystem then
    self.ParentSubModule:GetSubModuleSystem("UIActionSystem"):UnRegisterUIAction(self.InteractingInstanceID, self.UIActionID)
  end
  self.UIActionID = nil
end

function lt_BW_InteractingCondition_SpecialMoveAction:OnUIActionExecute()
  local SpecialMove_Manager = self.ParentSubModule:GetOtherSubModule("SpecialMove"):GetSubModuleSystem("SpecialMove_Manager")
  if nil ~= SpecialMove_Manager then
    local Success = SpecialMove_Manager:CallSpecialMoveAction(self.InteractingInstanceID, self.Config.ICSM_Action)
    if Success then
      self:HideCommonUI()
      self:OnConditionFinish()
    end
  end
end

return lt_BW_InteractingCondition_SpecialMoveAction
