local SM_Common_MobileOperation = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_MobileOperation.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_MobileOperation/SMC_Common_MobileOperation"):New()
SM_Common_MobileOperation.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_MobileOperation/SL_Common_MobileOperation"):New()

function SM_Common_MobileOperation:OnInitialize(MainModuleConfig)
  self:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.MobileOperation,
    WidgetName = "UMG_MobileOperation_Main_New"
  })
end

function SM_Common_MobileOperation:OnUnInitialize()
end

function SM_Common_MobileOperation:NeedAutoTickSystem()
  return true
end

function SM_Common_MobileOperation:OpenMoveHandle()
  local ViewModel = self:GetViewModel()
  if ViewModel then
    ViewModel:OpenWidget("UMG_MobileOperation_Move_Handle")
  end
end

function SM_Common_MobileOperation:CloseMoveHandle()
  local ViewModel = self:GetViewModel()
  if ViewModel and not self.SubModuleConfig.CanMoveWorldStateList[_SP.WorldStateSystem:GetCurrentWorldState()] then
    ViewModel:CloseWidget("UMG_MobileOperation_Move_Handle")
  end
end

function SM_Common_MobileOperation:GetMobileOperationController(Tag, UsedMobileOperationTypeList)
  local System = self:GetSubModuleSystem("MobileOperation")
  if System then
    return System:GetMobileOperationController(Tag, UsedMobileOperationTypeList)
  end
end

function SM_Common_MobileOperation:TrackDataReport_MobileControl_SilverHand(Params)
  local System = self:GetSubModuleSystem("MobileOperation")
  if not System then
    _SP.Logger.LogError("[MobileOperation] SM_Common_MobileOperation:TrackDataReport_MobileControl_SilverHand System is nil")
    return
  end
  System:TrackDataReport_MobileControl_SilverHand(Params)
end

function SM_Common_MobileOperation:TrackDataReport_MobileControl_SilverHorse(Params)
  local System = self:GetSubModuleSystem("MobileOperation")
  if not System then
    _SP.Logger.LogError("[MobileOperation] SM_Common_MobileOperation:TrackDataReport_MobileControl_SilverHorse System is nil")
    return
  end
  System:TrackDataReport_MobileControl_SilverHorse(Params)
end

function SM_Common_MobileOperation:TrackDataReport_MobileControl_TargetChange(Params)
  local System = self:GetSubModuleSystem("MobileOperation")
  if not System then
    _SP.Logger.LogError("[MobileOperation] SM_Common_MobileOperation:TrackDataReport_MobileControl_TargetChange System is nil")
    return
  end
  System:TrackDataReport_MobileControl_TargetChange(Params)
end

function SM_Common_MobileOperation:UpdateMobileOperationEntryState(EntryIDList)
  local System = self:GetSubModuleSystem("MobileOperation")
  if not System then
    _SP.Logger.LogError("[MobileOperation] SM_Common_MobileOperation:TrackDataReport_MobileControl_TargetChange System is nil")
    return
  end
  System:UpdateMobileOperationEntryState(EntryIDList)
end

function SM_Common_MobileOperation:EnterPause(PauseType)
  if PauseType and self.SubModuleConfig.PauseTickSystemNameMap and self.SubModuleConfig.PauseTickSystemNameMap[PauseType] then
    for _, SystemName in ipairs(self.SubModuleConfig.PauseTickSystemNameMap[PauseType]) do
      local System = self:GetSubModuleSystem(SystemName)
      if System and System.bCoreTick ~= nil then
        System.bCoreTick = false
      end
    end
  end
  local ViewModel = self:GetViewModel()
  if PauseType and self.SubModuleConfig.PauseTickControllerNameMap and self.SubModuleConfig.PauseTickControllerNameMap[PauseType] and ViewModel then
    for _, ControllerName in ipairs(self.SubModuleConfig.PauseTickControllerNameMap[PauseType]) do
      local Controller = ViewModel:GetWidgetLuaObject(ControllerName)
      if Controller and Controller.bCoreTick ~= nil then
        Controller.bCoreTick = false
      end
    end
  end
end

function SM_Common_MobileOperation:ExitPause(PauseType)
  if PauseType and self.SubModuleConfig.PauseTickSystemNameMap and self.SubModuleConfig.PauseTickSystemNameMap[PauseType] then
    for _, SystemName in ipairs(self.SubModuleConfig.PauseTickSystemNameMap[PauseType]) do
      local System = self:GetSubModuleSystem(SystemName)
      if System and System.bCoreTick ~= nil then
        System.bCoreTick = true
      end
    end
  end
  local ViewModel = self:GetViewModel()
  if PauseType and self.SubModuleConfig.PauseTickControllerNameMap and self.SubModuleConfig.PauseTickControllerNameMap[PauseType] and ViewModel then
    for _, ControllerName in ipairs(self.SubModuleConfig.PauseTickControllerNameMap[PauseType]) do
      local Controller = ViewModel:GetWidgetLuaObject(ControllerName)
      if Controller and Controller.bCoreTick ~= nil then
        Controller.bCoreTick = true
      end
    end
  end
end

return SM_Common_MobileOperation
