local c_UMG_BigWorld_InteractingObject_UIAction = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigWorld_InteractingObject_UIAction:OnInitialize()
  self.CurrentInteractingInstanceID = -1
  self.CurrentInteractingActionID = -1
  self.bind = self.ParentSubModule:GetSubModuleSystem("UIActionSystem").OnRefrshUIActionTable:Register(self, self.RefreshUIAction)
end

function c_UMG_BigWorld_InteractingObject_UIAction:OnUnInitialize()
  self.ParentSubModule:GetSubModuleSystem("UIActionSystem").OnRefrshUIActionTable:UnRegister(self.bind)
end

function c_UMG_BigWorld_InteractingObject_UIAction:OnShow()
end

function c_UMG_BigWorld_InteractingObject_UIAction:RefreshUIAction(CurrentShowInstanceID)
  local UIShowList = self.ParentSubModule:GetSubModuleSystem("UIActionSystem").UIActionTable
  local CurrentInteractingUIList = UIShowList[CurrentShowInstanceID]
  local isempty = true
  local text = ""
  if nil ~= CurrentInteractingUIList then
    for key, value in pairs(CurrentInteractingUIList) do
      isempty = false
    end
  end
  if false == isempty then
    local showtbl = {
      [UE.EWorldState.EWS_Min] = 0,
      [UE.EWorldState.EWS_Normal] = 1,
      [UE.EWorldState.EWS_Focus] = 0,
      [UE.EWorldState.EWS_Interrogate] = 0,
      [UE.EWorldState.EWS_PostFight] = 0,
      [UE.EWorldState.EWS_Fight] = 0,
      [UE.EWorldState.EWS_PreFight] = 0,
      [UE.EWorldState.EWS_Dialogue] = 0,
      [UE.EWorldState.EWS_Die] = 0,
      [UE.EWorldState.EWS_Max] = 0,
      [UE.EWorldState.EWS_MAX] = 0
    }
    local WorldState = _SP.WorldStateSystem:GetCurrentWorldState()
    local showvalue = showtbl[WorldState]
    if 1 == showvalue and 1 == _SP.SPUtil.CountTableNum(CurrentInteractingUIList) then
      self:ShowAction(CurrentShowInstanceID)
    else
      self:HideAction()
    end
  else
    self:HideAction()
  end
end

function c_UMG_BigWorld_InteractingObject_UIAction:ShowAction(CurrentShowInstanceID)
  local UIActionSystem = self.ParentSubModule:GetSubModuleSystem("UIActionSystem")
  local ActionList = UIActionSystem:GetTargetInteractingObjectActions(CurrentShowInstanceID)
  self.CurrentInteractingInstanceID = CurrentShowInstanceID
  for k, v in pairs(ActionList) do
    self.CurrentInteractingActionID = v.ActionID
    self.WidgetBP.TextBlock_Action:SetText(_SP.MultiLanguageManager:GetLanguageTransData(v.ActionName))
  end
  self.WidgetBP.Button_PickUp:SetVisibility(UE.ESlateVisibility.Visible)
  self.WidgetBP:PlayAnimation(self.WidgetBP.In_Option)
  local InputSystemSubModule = self:GetOtherSubModule("InputSystem")
  _SP.Logger.LogWithGFrameNumber("c_UMG_BigWorld_InteractingObject_UIAction:ShowAction InteractingInstanceID : %s ActionID : %s", tostring(self.CurrentInteractingInstanceID), tostring(self.CurrentInteractingActionID))
  InputSystemSubModule:BindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.CommonInteract, true, self, self.Button_PickUp_OnButtonClicked)
end

function c_UMG_BigWorld_InteractingObject_UIAction:HideAction()
  self.CurrentInteractingInstanceID = -1
  self.CurrentInteractingActionID = -1
  self.WidgetBP.Button_PickUp:SetVisibility(UE.ESlateVisibility.Collapsed)
  local InputSystemSubModule = self:GetOtherSubModule("InputSystem")
  _SP.Logger.LogWithGFrameNumber("c_UMG_BigWorld_InteractingObject_UIAction:HideAction InteractingInstanceID : %s ActionID : %s", tostring(self.CurrentInteractingInstanceID), tostring(self.CurrentInteractingActionID))
  InputSystemSubModule:UnBindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.CommonInteract, true, self)
end

function c_UMG_BigWorld_InteractingObject_UIAction:OnHidden()
  self:HideAction()
end

function c_UMG_BigWorld_InteractingObject_UIAction:Button_PickUp_OnButtonClicked()
  self.ParentSubModule:GetSubModuleSystem("UIActionSystem"):OnButtonClicked(self.CurrentInteractingInstanceID, self.CurrentInteractingActionID)
end

return c_UMG_BigWorld_InteractingObject_UIAction
