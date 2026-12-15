local s_CSM_ED_Detector = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_ED_Detector:OnCoreTick(DeltaTime)
end

function s_CSM_ED_Detector:OnConstruct(waitingList)
  self.FilterRadius = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_FocusConfig, "FocusDistance")) or 500
  self.bDrawDebug = true
end

function s_CSM_ED_Detector:OnInitialize(waitingList)
  self.WorldEnemyEncounter = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
  if not self.WorldEnemyEncounter then
    _SP.Logger:LogError("s_CSM_ED_Detector:OnInitialize: WorldEnemyEncounter is nil!")
    return
  end
  self.RoleManager = _SP.ModuleManager:GetSubModule("RoleManager")
  if not self.RoleManager then
    _SP.Logger:LogError("s_CSM_ED_Detector:OnInitialize: RoleManager is nil!")
    return
  end
  _SP.ModuleManager:GetSubModule("InputSystem"):BindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.EnterAbsorb, true, self, self.OnLKeyPress)
  _SP.ModuleManager:GetSubModule("InputSystem"):BindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.EnterAbsorb, false, self, self.OnLKeyRelease)
end

function s_CSM_ED_Detector:OnInitializeNetworkData(waitingList)
end

function s_CSM_ED_Detector:OnActive()
  self:SetSystemEnabled(true)
end

function s_CSM_ED_Detector:OnClear(waitingList)
  self:SetSystemEnabled(false)
end

function s_CSM_ED_Detector:OnUnInitialize()
  _SP.ModuleManager:GetSubModule("InputSystem"):UnBindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.ActionInFocus, true, self)
  _SP.ModuleManager:GetSubModule("InputSystem"):UnBindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.ActionInFocus, false, self)
end

function s_CSM_ED_Detector:SetSystemEnabled(bEnabled)
  if self.bActive == bEnabled then
    return
  end
  if bEnabled then
    self.bActive = true
  else
    self.bActive = false
    self:ClearInputFlag()
  end
end

function s_CSM_ED_Detector:ClearInputFlag()
  self.InputKey_QueryAttack = false
end

function s_CSM_ED_Detector:OnLKeyPress()
  if not self.bActive then
    return
  end
  self.InputKey_QueryAttack = true
end

function s_CSM_ED_Detector:OnLKeyRelease()
end

return s_CSM_ED_Detector
