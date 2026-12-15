local SM_Common_StoreUIV2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_StoreUIV2.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_StoreUIV2/SMC_Common_StoreUIV2"):New()
SM_Common_StoreUIV2.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_StoreUIV2/SL_Common_StoreUIV2"):New()

function SM_Common_StoreUIV2:OnConstruct(MainModuleConfig)
end

function SM_Common_StoreUIV2:OnInitialize(MainModuleConfig)
  self.SysControlHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.StoreUI)
  if self.SysControlHandle then
    self.SysControlHandle:RegisterOnSystemFunctionActive(self, self.OnSystemFuncActive)
    self.SysControlHandle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFuncDeActive)
    self.SysControlHandle:RegisterOnSystemFunctionUpdate(self, self.OnSystemFunctionUpdate)
  end
end

function SM_Common_StoreUIV2:OnUnInitialize()
  if self.SysControlHandle then
    self.SysControlHandle:UnRegisterOnSystemFunctionActive()
    self.SysControlHandle:UnRegisterOnSystemFunctionDeActive()
    self.SysControlHandle:UnRegisterOnSystemFunctionUpdate()
    _SP.SystemFunctionController:ReleaseSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.StoreUI)
    self.SysControlHandle = nil
  end
end

function SM_Common_StoreUIV2:NeedAutoTickSystem()
  return true
end

function SM_Common_StoreUIV2:CloseStore()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

function SM_Common_StoreUIV2:OnSystemFuncActive(Params)
  _SP.Logger.Log("SM_Common_StoreUI:OnSystemFuncActive")
  self.SwitcherHandle = Params.SwitcherHandle
  if self.SubSystems.CommonSys then
    local SourceGroup = self.SwitcherHandle and self.SwitcherHandle:GetAnotherSwitchingGroup() or nil
    self.SubSystems.CommonSys.TrackEnterSource = SourceGroup or "None"
  end
  self:SetTargetStore(Params)
  self:OpenWidget("UMG_StoreUI_Main_V2")
end

function SM_Common_StoreUIV2:OnSystemFuncDeActive(Params)
  _SP.Logger.Log("SM_Common_StoreUI:OnSystemFuncDeActive")
  local CommonSys = self.SubSystems.CommonSys
  if CommonSys and CommonSys.bStoreOpened then
    CommonSys:TrackDataReport_Store_StoreLeave({})
    CommonSys.bStoreOpened = false
  end
  if CommonSys then
    CommonSys:DeActivateActiveTab()
  end
  self:CloseWidget("UMG_StoreUI_Main_V2")
end

function SM_Common_StoreUIV2:OnSystemFunctionUpdate(Params)
  local StoreID, SubStoreID = self:SetTargetStore(Params)
  if StoreID and self.SubSystems.CommonSys and self.SubSystems.CommonSys:SwitchTabToStore(StoreID, SubStoreID) then
    return
  end
  self.SubSystems.CommonSys:OpenStore()
end

function SM_Common_StoreUIV2:SetTargetStore(Params)
  local ChargeType, SubStoreID
  local ParamsVars = Params.ActiveParams
  if ParamsVars and ParamsVars.SystemJump then
    local JumpArgs = ParamsVars.SystemJump.IntArgs
    if JumpArgs then
      ChargeType = JumpArgs[1]
      SubStoreID = JumpArgs[2]
    end
  elseif ParamsVars then
    local ActiveReason = ParamsVars.active_reason
    if ActiveReason then
      ChargeType = ActiveReason[1]
      SubStoreID = ActiveReason[2]
    end
  end
  if self.SubSystems.CommonSys then
    local StoreID = self.SubSystems.CommonSys:GetStoreIdByChargeType(ChargeType)
    self.SubSystems.CommonSys:SetTargetStore(StoreID, SubStoreID)
    return StoreID, SubStoreID
  end
end

function SM_Common_StoreUIV2:SetSubStoreActive(SubStoreSystemType)
  local SystemFunctionTypeList = {
    _SP.SystemFunctionController.Config.SystemFunctionType.StoreUI
  }
  if SubStoreSystemType then
    table.insert(SystemFunctionTypeList, SubStoreSystemType)
  end
  if self.SwitcherHandle then
    self.SwitcherHandle:SetSystemFunctionActive(SystemFunctionTypeList)
  end
end

return SM_Common_StoreUIV2
