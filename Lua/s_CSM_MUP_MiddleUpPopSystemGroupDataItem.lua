local s_CSM_MUP_MiddleUpPopSystemGroupDataItem = {}

function s_CSM_MUP_MiddleUpPopSystemGroupDataItem:OnConstruct(ParentSubModule, ShowType)
  self.ParentSubModule = ParentSubModule
  self.ShowType = ShowType
  self.FeaturesID = {}
end

function s_CSM_MUP_MiddleUpPopSystemGroupDataItem:ReadyToShow()
  return true
end

function s_CSM_MUP_MiddleUpPopSystemGroupDataItem:CreateWidget()
end

function s_CSM_MUP_MiddleUpPopSystemGroupDataItem:ShowWidget()
  local FeatureID
  if #self.FeaturesID > 0 then
    FeatureID = self.FeaturesID[1]
    table.remove(self.FeaturesID, 1)
  else
    _SP.Logger.LogWarn("s_CSM_MUP_MiddleUpPopSystemGroupDataItem:ShowWidget - No FeatureID to show")
    return false
  end
  self.SystemFunctionHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.MiddlePopupSystemUnlockUI)
  self.SystemFunctionHandle:RegisterOnSystemFunctionActive(self, self.OnSystemFunctionActive)
  self.SystemFunctionHandle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFunctionDeActive)
  local result = _SP.SystemFunctionController:SwitchGroupBySystemLogic("MiddlePopupSystemUnlockUI", {FeatureID}, "MiddlePopupSystemUnlockUI") ~= nil
  if not result and self.SystemFunctionHandle then
    _SP.SystemFunctionController:ReleaseSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.MiddlePopupSystemUnlockUI)
    self.SystemFunctionHandle = nil
  end
  return result
end

function s_CSM_MUP_MiddleUpPopSystemGroupDataItem:ResumeAnimation()
end

function s_CSM_MUP_MiddleUpPopSystemGroupDataItem:PauseAnimation()
end

function s_CSM_MUP_MiddleUpPopSystemGroupDataItem:OnSystemFunctionActive(Params)
  self.SwitchHandle = Params.SwitcherHandle
  local FeatureID = Params.ActiveParams.MiddlePopupSystemUnlockUI
  local Choice_Lua = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_System_Unlock_Popup")
  Choice_Lua:InitData(FeatureID)
  self.ParentSubModule:OpenWidget("UMG_System_Unlock_Popup")
end

function s_CSM_MUP_MiddleUpPopSystemGroupDataItem:OnSystemFunctionDeActive(Params)
  self.ParentSubModule:CloseWidget("UMG_System_Unlock_Popup")
  if self.ParentSubModule:GetSubModuleSystem("SystemUnlockPopup") then
    self.ParentSubModule:GetSubModuleSystem("SystemUnlockPopup"):OnWidgetClosed()
  else
    self:Destroy()
  end
end

function s_CSM_MUP_MiddleUpPopSystemGroupDataItem:Destroy()
  if self.SystemFunctionHandle then
    _SP.SystemFunctionController:ReleaseSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.MiddlePopupSystemUnlockUI)
    self.SystemFunctionHandle = nil
  end
end

function s_CSM_MUP_MiddleUpPopSystemGroupDataItem:SetData(ShowData, bMerge)
  if ShowData then
    table.insert(self.FeaturesID, ShowData[1])
  end
end

function s_CSM_MUP_MiddleUpPopSystemGroupDataItem:CloseWidget()
  if self.SwitchHandle then
    self.SwitchHandle:OnSystemExit()
  end
end

return s_CSM_MUP_MiddleUpPopSystemGroupDataItem
