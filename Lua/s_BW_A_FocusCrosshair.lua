local s_BW_A_FocusCrosshair = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_A_FocusCrosshair:OnConstruct(waitingList)
  self.bInObserveState = false
end

function s_BW_A_FocusCrosshair:OnInitialize(waitingList)
  self.FocusCrosshair_Lua = self.ViewModel:GetWidgetLuaObject("UMG_FocusCrosshair")
  self.bInProgressMax = false
  self.bObserveMonster = false
  local CommonUISubModule = self:GetOtherSubModule("CommonUISubModule")
  if CommonUISubModule then
    self.OperationTipController = CommonUISubModule:GetOperationTipController("Focus")
    if self.OperationTipController then
      self.OperationTipController:SetOperationType(_SP.DataManager.DataEnumTypeConfig.OperationType.Empty)
    end
  end
  self.ExposeModule = self:GetOtherSubModule("ExposeModule")
  if self.ExposeModule then
    self.OnObserveBarShowHandle = self.ExposeModule.OnObserveBarShow_Event:Register(self, self.OnObserveBarShow)
    self.OnObserveBarHideHandle = self.ExposeModule.OnObserveBarHide_Event:Register(self, self.OnObserveBarHide)
    self.OnObserveUIStateChangeHandle = self.ExposeModule.MultiCastDelegate_OnObserveUIStateChange:Register(self, self.OnObserveUIStateChange)
    self.ExposeSystem = self.ExposeModule:GetSubModuleSystem("Expose")
    if self.ExposeSystem then
      self.OnProgressReachMaxHandle = self.ExposeSystem.MultiCastDelegate_OnProgressReachMax:Register(self, self.OnProgressReachMax)
    end
  end
  self.HouseRegionModule = self:GetOtherSubModule("HouseRegion")
  if self.HouseRegionModule then
    self.OnHouseObserveUILaunchedHandle = self.HouseRegionModule:RegisterHouseObserveUILaunchedEvent(self, self.OnHouseObserveUILaunched)
    self.OnHouseSubStateChangedHandle = self.HouseRegionModule:RegisterHouseSubStateChangedEvent(self, self.OnHouseSubStateChanged)
  end
  self:InitMobileOperationController()
end

function s_BW_A_FocusCrosshair:OnUnInitialize()
  if self.ExposeModule then
    self.ExposeModule.OnObserveBarShow_Event:UnRegister(self.OnObserveBarShowHandle)
    self.ExposeModule.OnObserveBarHide_Event:UnRegister(self.OnObserveBarHideHandle)
    self.ExposeModule.MultiCastDelegate_OnObserveUIStateChange:UnRegister(self.OnObserveUIStateChangeHandle)
  end
  if self.ExposeSystem then
    self.ExposeSystem.MultiCastDelegate_OnProgressReachMax:UnRegister(self.OnProgressReachMaxHandle)
  end
  if self.OperationTipController then
    self.OperationTipController:Release()
    self.OperationTipController = nil
  end
  if self.OnHouseObserveUILaunchedHandle then
    self.HouseRegionModule:UnregisterHouseObserveUILaunchedEvent(self.OnHouseObserveUILaunchedHandle)
    self.OnHouseObserveUILaunchedHandle = nil
  end
  if self.OnHouseSubStateChangedHandle then
    self.HouseRegionModule:UnregisterHouseSubStateChangedEvent(self.OnHouseSubStateChangedHandle)
    self.OnHouseSubStateChangedHandle = nil
  end
  self:UnInitMobileOperationController()
end

function s_BW_A_FocusCrosshair:OnActive()
end

function s_BW_A_FocusCrosshair:OnClear(waitingList)
end

function s_BW_A_FocusCrosshair:OnObserveBarShow()
  if self.FocusCrosshair_Lua then
    self.FocusCrosshair_Lua:Open()
  end
  if self.OperationTipController then
    self.OperationTipController:Activate()
  end
end

function s_BW_A_FocusCrosshair:OnObserveBarHide()
  if self.FocusCrosshair_Lua then
    self.FocusCrosshair_Lua:Close()
  end
  if self.OperationTipController then
    self.OperationTipController:DeActivate()
  end
end

function s_BW_A_FocusCrosshair:OnObserveUIStateChange(bInObserveState)
  if bInObserveState then
    if self.FocusCrosshair_Lua then
      self.bInObserveState = true
      self.bInProgressMax = self.ExposeSystem:IsProgressReachMax()
      self.bObserveMonster = self.ExposeSystem:IsObserveMonster()
      self.FocusCrosshair_Lua:StartObserve()
      if self.MobileOperationController and self.bObserveMonster and self.bInProgressMax then
        self.MobileOperationController:Activate()
      end
    end
  else
    if self.FocusCrosshair_Lua then
      self.bInObserveState = false
      self.FocusCrosshair_Lua:EndObserve()
    end
    if self.MobileOperationController then
      self.MobileOperationController:DeActivate()
    end
  end
end

function s_BW_A_FocusCrosshair:OnProgressReachMax()
  if self.FocusCrosshair_Lua then
    self.FocusCrosshair_Lua:OnProgressReachMax()
  end
  if self.MobileOperationController and self.bObserveMonster then
    self.MobileOperationController:Activate()
  end
  self.bInProgressMax = true
end

function s_BW_A_FocusCrosshair:IsObserveMonster()
  if self.ExposeSystem and self.bInObserveState then
    return self.ExposeSystem:IsObserveMonster()
  end
  return self.bObserveMonster
end

function s_BW_A_FocusCrosshair:GetCurProgress()
  local CurProgress = 0
  if self.ExposeSystem then
    local CurObserveInfo = self.ExposeSystem:GetCurrentObserveInfo()
    if CurObserveInfo then
      CurProgress = CurObserveInfo.CurrentProgress / 100
    end
  end
  return CurProgress
end

function s_BW_A_FocusCrosshair:IsProgressReachMax()
  if self.ExposeSystem and self.bInObserveState then
    return self.ExposeSystem:IsProgressReachMax()
  end
  return self.bInProgressMax
end

function s_BW_A_FocusCrosshair:OnHouseObserveUILaunched(HouseId, bFocus)
  if self.OperationTipController then
    if bFocus then
      self.OperationTipController:SetOperationType(_SP.DataManager.DataEnumTypeConfig.OperationType.ExitFocus)
    else
      self.OperationTipController:SetOperationType(_SP.DataManager.DataEnumTypeConfig.OperationType.Empty)
    end
  end
  if self.MobileOperationController then
    if bFocus then
      local HouseSubState = self.HouseRegionModule:GetHouseSubState(HouseId)
      if HouseSubState == self.HouseRegionModule.SubModuleConfig.EHouseSubState.None then
        self.HouseID = HouseId
        self.MobileOperationController:Activate()
      end
    else
      self.HouseID = nil
      self.MobileOperationController:DeActivate()
    end
  end
end

function s_BW_A_FocusCrosshair:OnHouseSubStateChanged(HouseID, OldHouseSubState, NewHouseSubState)
  if self.HouseID == HouseID and OldHouseSubState == self.HouseRegionModule.SubModuleConfig.EHouseSubState.None then
    self.HouseID = nil
    if self.MobileOperationController then
      self.MobileOperationController:DeActivate()
    end
  end
end

function s_BW_A_FocusCrosshair:InitMobileOperationController()
  local MobileOperationModule = self:GetOtherSubModule("MobileOperation")
  if not MobileOperationModule then
    return
  end
  self.MobileOperationController = MobileOperationModule:GetMobileOperationController("Expose", {
    _SP.DataManager.DataEnumTypeConfig.EMobileOperationType.Expose
  })
end

function s_BW_A_FocusCrosshair:UnInitMobileOperationController()
  if self.MobileOperationController then
    self.MobileOperationController:Release()
    self.MobileOperationController = nil
  end
end

return s_BW_A_FocusCrosshair
