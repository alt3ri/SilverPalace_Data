local s_CSM_QW_QuickWheel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local MouseCursorInstigator = "QuickWheel"

local function MaxListIndex(List)
  if type(List) ~= "table" then
    return 0
  end
  local MaxIndex = 0
  for Index in pairs(List) do
    if type(Index) == "number" and Index >= 1 and 0 == Index % 1 and Index > MaxIndex then
      MaxIndex = Index
    end
  end
  return MaxIndex
end

function s_CSM_QW_QuickWheel:OnConstruct()
  self.InputSystem = self.ParentSubModule:GetOtherSubModule("InputSystem")
  self.OnSessionChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnSelectedChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnSelectedConfirmDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnWheelCloseDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Phase = self:_config().Phase.Closed
  self.bSwitchPressed = false
  self.bPendingJump = false
  self.PendingSystemJumpID = nil
  self.bSelectionAccepted = false
  self.bInsideExit = false
  self.DeferredJumpID = nil
  self.bReopenAfterExit = false
  self.Session = {
    Phase = self:_config().Phase.Closed,
    DisplayType = self:_displayTypeForDevice(nil),
    Wheels = {},
    bSubmitRequested = false
  }
  self.RedDotEnumToDynamicID = {}
  if self.InputSystem then
    local InputAction = _SP.DataManager.DataEnumTypeConfig.InputAction
    self.InputSystem:BindInputStateAndInputActionForOtherSystem(InputAction.RadialMenuSwitch, true, self, self._onSwitchPressed)
    self.InputSystem:BindInputStateAndInputActionForOtherSystem(InputAction.RadialMenuSwitch, false, self, self._onSwitchReleased)
  end
end

function s_CSM_QW_QuickWheel:OnInitialize()
end

function s_CSM_QW_QuickWheel:OnUnInitialize()
  self:_forceClose()
  self:_syncMouseCursor(false)
  if self.InputSystem then
    local InputAction = _SP.DataManager.DataEnumTypeConfig.InputAction
    self.InputSystem:UnBindInputStateAndInputActionForOtherSystem(InputAction.RadialMenuSwitch, true, self)
    self.InputSystem:UnBindInputStateAndInputActionForOtherSystem(InputAction.RadialMenuSwitch, false, self)
  end
  self:_unbindDeviceChanged()
end

function s_CSM_QW_QuickWheel:OnCoreTick()
end

function s_CSM_QW_QuickWheel:GetSession()
  return self.Session
end

function s_CSM_QW_QuickWheel:RegisterSessionChanged(LuaObject, Callback, ...)
  return self.OnSessionChangedDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_QW_QuickWheel:UnRegisterSessionChanged(BindID)
  if self.OnSessionChangedDelegate and BindID then
    self.OnSessionChangedDelegate:UnRegister(BindID)
  end
end

function s_CSM_QW_QuickWheel:SubmitSelection(WheelSlot, Index, Source)
  local Phase = self:_config().Phase
  local bSelectable = self.Phase == Phase.Enter or self.Phase == Phase.Active
  if not bSelectable or self.bSelectionAccepted then
    _SP.Logger.LogFormat("[QuickWheel] submit ignore phase=%s slot=%s index=%s accepted=%s source=%s", tostring(self.Phase), tostring(WheelSlot), tostring(Index), tostring(self.bSelectionAccepted), tostring(Source))
    return false
  end
  local SystemJumpID = self:_resolveJumpTarget(WheelSlot, Index)
  _SP.Logger.LogFormat("[QuickWheel] submit source=%s slot=%s index=%s jump=%s", tostring(Source), tostring(WheelSlot), tostring(Index), tostring(SystemJumpID))
  if SystemJumpID then
    self.bSelectionAccepted = true
    self:_reportJumpClick(SystemJumpID, WheelSlot, Index)
    self:_beginFade(true, SystemJumpID)
    return true
  end
  if "SwitchRelease" == Source then
    self:_beginFade(false, nil)
  end
  return false
end

function s_CSM_QW_QuickWheel:RequestPageSwitch(WheelSlot)
end

function s_CSM_QW_QuickWheel:NotifyCommonInFinished()
  local Phase = self:_config().Phase
  if self.Phase ~= Phase.Opening then
    _SP.Logger.LogFormat("[QuickWheel] common in finish, ignore phase=%s trigger=%s", tostring(self.Phase), tostring(self.bSwitchPressed))
    return
  end
  if self.bSwitchPressed then
    _SP.Logger.LogFormat("[QuickWheel] common in finish, trigger=true action=enter")
    self:_beginEnter()
    return
  end
  _SP.Logger.LogFormat("[QuickWheel] common in finish, trigger=false action=fade")
  self:_beginFade(false, nil)
end

function s_CSM_QW_QuickWheel:NotifyCommonOutFinished()
  local Phase = self:_config().Phase
  if self.Phase ~= Phase.Closing then
    _SP.Logger.LogFormat("[QuickWheel] common out finish, ignore phase=%s", tostring(self.Phase))
    return
  end
  local JumpID = self.bPendingJump and self.PendingSystemJumpID or nil
  local bReopen = nil == JumpID and self.bSwitchPressed == true
  _SP.Logger.LogFormat("[QuickWheel] common out finish, jump=%s reopen=%s insideExit=%s", tostring(JumpID), tostring(bReopen), tostring(self.bInsideExit))
  self:_enterClosed()
  if self.bInsideExit then
    self.DeferredJumpID = JumpID
    self.bReopenAfterExit = bReopen
    return
  end
  self:_finishClose(JumpID, bReopen)
end

function s_CSM_QW_QuickWheel:NotifyEnterFinished()
  local Phase = self:_config().Phase
  if self.Phase ~= Phase.Enter then
    _SP.Logger.LogFormat("[QuickWheel] enter finished ignore phase=%s", tostring(self.Phase))
    return
  end
  _SP.Logger.LogFormat("[QuickWheel] phase from=%s to=Active trigger=%s", tostring(self.Phase), tostring(self.bSwitchPressed))
  self.Phase = Phase.Active
  self.Session.Phase = Phase.Active
  self:_broadcastSession()
end

function s_CSM_QW_QuickWheel:NotifyFadeFinished()
  local Phase = self:_config().Phase
  if self.Phase ~= Phase.Fade then
    _SP.Logger.LogFormat("[QuickWheel] fade finished ignore phase=%s", tostring(self.Phase))
    return
  end
  _SP.Logger.LogFormat("[QuickWheel] phase from=%s to=Closing pending=%s trigger=%s", tostring(self.Phase), tostring(self.bPendingJump), tostring(self.bSwitchPressed))
  self.Phase = Phase.Closing
  self.Session.Phase = Phase.Closing
  self.Session.bSubmitRequested = false
  self:_broadcastSession()
  self.bInsideExit = true
  local Roulette = self.ParentSubModule and self.ParentSubModule:GetOtherSubModule("RouletteUI") or nil
  if Roulette and Roulette.TryExitSystem then
    Roulette:TryExitSystem()
  else
    _SP.Logger.LogFormat("[QuickWheel] fade finished exit skipped")
  end
  self.bInsideExit = false
  self:_flushDeferredClose()
end

function s_CSM_QW_QuickWheel:NotifyWidgetUnloaded()
  self:_forceClose()
end

function s_CSM_QW_QuickWheel:RegisterOnSelectedChanged(LuaObj, Callback, ...)
  return self.OnSelectedChangedDelegate:Register(LuaObj, Callback, ...)
end

function s_CSM_QW_QuickWheel:UnregisterOnSelectedChanged(BindID)
  if self.OnSelectedChangedDelegate and BindID then
    self.OnSelectedChangedDelegate:UnRegister(BindID)
  end
end

function s_CSM_QW_QuickWheel:RegisterOnSelectedConfirm(LuaObj, Callback, ...)
  return self.OnSelectedConfirmDelegate:Register(LuaObj, Callback, ...)
end

function s_CSM_QW_QuickWheel:UnregisterOnSelectedConfirm(BindID)
  if self.OnSelectedConfirmDelegate and BindID then
    self.OnSelectedConfirmDelegate:UnRegister(BindID)
  end
end

function s_CSM_QW_QuickWheel:RegisterOnWheelClose(LuaObj, Callback, ...)
  return self.OnWheelCloseDelegate:Register(LuaObj, Callback, ...)
end

function s_CSM_QW_QuickWheel:UnregisterOnWheelClose(BindID)
  if self.OnWheelCloseDelegate and BindID then
    self.OnWheelCloseDelegate:UnRegister(BindID)
  end
end

function s_CSM_QW_QuickWheel:SetActiveMouseQuickWheel(bActive)
end

function s_CSM_QW_QuickWheel:IsRadialMenuActive()
  return self.Phase ~= self:_config().Phase.Closed
end

function s_CSM_QW_QuickWheel:IsInQuickWheelWhiteList(QuickWheelID)
  local WhiteListRow = self:_getWhiteListRow()
  local WheelIDList = WhiteListRow and WhiteListRow.WheelIDList
  if type(WheelIDList) ~= "table" then
    return false
  end
  for _, EachID in ipairs(WheelIDList) do
    if EachID == QuickWheelID then
      return true
    end
  end
  return false
end

function s_CSM_QW_QuickWheel:_trySwitchRouletteUI()
  local Handle = _SP.SystemFunctionController:SwitchDependentGroup("RouletteUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "RouletteUI", {}, false)
  return nil ~= Handle
end

function s_CSM_QW_QuickWheel:_onSwitchPressed()
  local Phase = self:_config().Phase
  if self.Phase == Phase.Closed then
    if not self:_trySwitchRouletteUI() then
      _SP.Logger.LogFormat("[QuickWheel] press phase=%s trigger=true action=open-rejected", tostring(self.Phase))
      return
    end
    self.bSwitchPressed = true
    _SP.Logger.LogFormat("[QuickWheel] press phase=%s trigger=true action=open", tostring(self.Phase))
    self:_beginOpening()
    return
  end
  self.bSwitchPressed = true
  if self.Phase == Phase.Fade and not self.bPendingJump then
    _SP.Logger.LogFormat("[QuickWheel] press phase=%s trigger=true action=enter", tostring(self.Phase))
    self:_beginEnter()
    return
  end
  _SP.Logger.LogFormat("[QuickWheel] press phase=%s trigger=true action=align pending=%s", tostring(self.Phase), tostring(self.bPendingJump))
end

function s_CSM_QW_QuickWheel:_onSwitchReleased()
  if not self.bSwitchPressed then
    return
  end
  self.bSwitchPressed = false
  local Phase = self:_config().Phase
  if self.Phase ~= Phase.Enter and self.Phase ~= Phase.Active then
    _SP.Logger.LogFormat("[QuickWheel] release phase=%s trigger=false action=align", tostring(self.Phase))
    return
  end
  if self:_isGamepad() then
    _SP.Logger.LogFormat("[QuickWheel] release phase=%s trigger=false action=gamepad-close", tostring(self.Phase))
    self:_beginFade(false, nil)
    return
  end
  _SP.Logger.LogFormat("[QuickWheel] release phase=%s trigger=false action=submit-requested", tostring(self.Phase))
  self.Session.bSubmitRequested = true
  self:_broadcastSession()
end

function s_CSM_QW_QuickWheel:_beginOpening()
  _SP.Logger.LogFormat("[QuickWheel] phase from=%s to=Opening trigger=%s", tostring(self.Phase), tostring(self.bSwitchPressed))
  self.Phase = self:_config().Phase.Opening
  self.bPendingJump = false
  self.PendingSystemJumpID = nil
  self.bSelectionAccepted = false
  self.DeferredJumpID = nil
  self.bReopenAfterExit = false
  if self.InputSystem then
    self.InputSystem:SetRadialMenuState(true)
  end
  self:_bindDeviceChanged()
  self:_rebuildSession()
  self:_broadcastSession()
end

function s_CSM_QW_QuickWheel:_beginEnter()
  local Phase = self:_config().Phase
  _SP.Logger.LogFormat("[QuickWheel] phase from=%s to=Enter trigger=%s", tostring(self.Phase), tostring(self.bSwitchPressed))
  self.Phase = Phase.Enter
  self.Session.Phase = Phase.Enter
  self.Session.bSubmitRequested = false
  self:_syncMouseCursor(true)
  self:_broadcastSession()
end

function s_CSM_QW_QuickWheel:_beginFade(bPendingJump, SystemJumpID)
  local Phase = self:_config().Phase
  _SP.Logger.LogFormat("[QuickWheel] phase from=%s to=Fade pending=%s jump=%s trigger=%s", tostring(self.Phase), tostring(true == bPendingJump), tostring(bPendingJump and SystemJumpID or nil), tostring(self.bSwitchPressed))
  self.Phase = Phase.Fade
  self.bPendingJump = true == bPendingJump
  self.PendingSystemJumpID = bPendingJump and SystemJumpID or nil
  self.Session.Phase = Phase.Fade
  self.Session.bSubmitRequested = false
  self:_syncMouseCursor(false)
  self:_broadcastSession()
end

function s_CSM_QW_QuickWheel:_executeJumpByID(SystemJumpID)
  if not SystemJumpID then
    _SP.Logger.LogFormat("[QuickWheel] execute jump skipped id=nil")
    return
  end
  if not _SP.SystemFunctionController:IsSystemJumpUnlock(SystemJumpID) then
    _SP.Logger.LogFormat("[QuickWheel] execute jump skipped id=%s unlock=false", tostring(SystemJumpID))
    return
  end
  _SP.Logger.LogFormat("[QuickWheel] execute jump id=%s", tostring(SystemJumpID))
  _SP.SystemFunctionController:ExecuteSystemJump(SystemJumpID, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
end

function s_CSM_QW_QuickWheel:_finishClose(JumpID, bReopen)
  if JumpID then
    self:_executeJumpByID(JumpID)
    return
  end
  if bReopen then
    if not self:_trySwitchRouletteUI() then
      _SP.Logger.LogFormat("[QuickWheel] reopen rejected")
      return
    end
    self:_beginOpening()
  end
end

function s_CSM_QW_QuickWheel:_flushDeferredClose()
  local JumpID = self.DeferredJumpID
  local bReopen = self.bReopenAfterExit == true
  self.DeferredJumpID = nil
  self.bReopenAfterExit = false
  if JumpID or bReopen then
    _SP.Logger.LogFormat("[QuickWheel] deferred close jump=%s reopen=%s", tostring(JumpID), tostring(bReopen))
    self:_finishClose(JumpID, bReopen)
  end
end

function s_CSM_QW_QuickWheel:_enterClosed()
  _SP.Logger.LogFormat("[QuickWheel] phase from=%s to=Closed trigger=%s", tostring(self.Phase), tostring(self.bSwitchPressed))
  self.Phase = self:_config().Phase.Closed
  self.bPendingJump = false
  self.PendingSystemJumpID = nil
  self.bSelectionAccepted = false
  self.DeferredJumpID = nil
  self.bReopenAfterExit = false
  if self.InputSystem then
    self.InputSystem:SetRadialMenuState(false)
  end
  self:_unbindDeviceChanged()
  self.Session.Phase = self:_config().Phase.Closed
  self.Session.bSubmitRequested = false
  self:_syncMouseCursor(false)
  self:_broadcastSession()
end

function s_CSM_QW_QuickWheel:_forceClose()
  if self.Phase == self:_config().Phase.Closed then
    return
  end
  _SP.Logger.LogFormat("[QuickWheel] force close phase=%s pending=%s jump=%s", tostring(self.Phase), tostring(self.bPendingJump), tostring(self.PendingSystemJumpID))
  self.bPendingJump = false
  self.PendingSystemJumpID = nil
  self:_enterClosed()
end

function s_CSM_QW_QuickWheel:_onInputDeviceChanged()
  if self.Phase == self:_config().Phase.Closed or self.Phase == self:_config().Phase.Closing then
    _SP.Logger.LogFormat("[QuickWheel] device ignore phase=%s", tostring(self.Phase))
    return
  end
  self:_rebuildSession()
  _SP.Logger.LogFormat("[QuickWheel] device rebuild phase=%s display=%s", tostring(self.Phase), tostring(self.Session and self.Session.DisplayType))
  self:_broadcastSession()
end

function s_CSM_QW_QuickWheel:_bindDeviceChanged()
  if self.Handle_InputDeviceChanged then
    return
  end
  self.Handle_InputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self._onInputDeviceChanged)
end

function s_CSM_QW_QuickWheel:_unbindDeviceChanged()
  if not self.Handle_InputDeviceChanged then
    return
  end
  _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.Handle_InputDeviceChanged)
  self.Handle_InputDeviceChanged = nil
end

function s_CSM_QW_QuickWheel:_syncMouseCursor(bShow)
  _SP.SPUtil.ShowMouseCursor(true == bShow, MouseCursorInstigator)
end

function s_CSM_QW_QuickWheel:_broadcastSession()
  if self.OnSessionChangedDelegate then
    self.OnSessionChangedDelegate:Broadcast()
  end
end

function s_CSM_QW_QuickWheel:_config()
  return self.ParentSubModule.SubModuleConfig
end

function s_CSM_QW_QuickWheel:_isGamepad()
  return _SP.GameSettingSystem:GetCurrentInputDevice() == self:_config().InputDevice.Gamepad
end

function s_CSM_QW_QuickWheel:_displayTypeForDevice(DeviceType)
  local Config = self:_config()
  if DeviceType == Config.InputDevice.Gamepad then
    return Config.WheelDisplayType.Gamepad
  end
  return Config.WheelDisplayType.KeyboardMouse
end

function s_CSM_QW_QuickWheel:_candidateSlots()
  local Config = self:_config()
  local DeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  return Config.ActiveWheelSlots[DeviceType] or Config.ActiveWheelSlots[Config.InputDevice.KeyboardMouse]
end

function s_CSM_QW_QuickWheel:_getWhiteListRow()
  local WhiteListInfos = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_QuickWheelWhiteListTable)
  if not WhiteListInfos then
    return nil
  end
  local WhiteListRow = WhiteListInfos[_SP.ModuleManager.CurrentModuleType]
  WhiteListRow = WhiteListRow or WhiteListInfos[_SP.CommonDefine.ModuleType.BigWorld]
  return WhiteListRow
end

function s_CSM_QW_QuickWheel:_pageList(WhiteListRow, ColumnName)
  if not WhiteListRow or not ColumnName then
    return nil
  end
  return WhiteListRow[ColumnName]
end

function s_CSM_QW_QuickWheel:_buildItems(IdList)
  local MaxIndex = MaxListIndex(IdList)
  if MaxIndex <= 0 then
    return nil
  end
  local EntryTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_QuickWheelTable)
  local Items = {}
  for Index = 1, MaxIndex do
    local QuickWheelID = IdList[Index]
    if nil == QuickWheelID or 0 == QuickWheelID then
      Items[Index] = {bPlaceholder = true}
    elseif type(QuickWheelID) == "number" and QuickWheelID > 0 then
      local Info = EntryTable and EntryTable[QuickWheelID] or nil
      if not Info then
        _SP.Logger.LogFormat("[QuickWheel] missing quick wheel id %s at index %s", tostring(QuickWheelID), tostring(Index))
        Items[Index] = {bPlaceholder = false, bEmpty = true}
      else
        local SystemJumpID = Info.SystemJumpID
        local bIsUnlock = _SP.SystemFunctionController:IsSystemJumpUnlock(SystemJumpID)
        local bIsEnable = _SP.SystemFunctionController:IsSystemJumpEnable(SystemJumpID)
        if bIsUnlock then
          Items[Index] = {
            bPlaceholder = false,
            SystemJumpID = SystemJumpID,
            IconPath = Info.IconPath,
            SystemName = Info.SystemName,
            RedDotEnum = Info.RedDotEnum,
            bIsUnlock = true,
            bIsEnable = bIsEnable
          }
        else
          Items[Index] = {
            bPlaceholder = false,
            SystemJumpID = SystemJumpID,
            bIsUnlock = false,
            bIsEnable = bIsEnable
          }
        end
      end
    else
      Items[Index] = {bPlaceholder = true}
    end
  end
  return Items
end

function s_CSM_QW_QuickWheel:_firstConfiguredPage(WhiteListRow, WheelSlot)
  local Columns = self:_config().WheelPageColumn[WheelSlot]
  if not Columns then
    return nil
  end
  for _, ColumnName in ipairs(Columns) do
    local Items = self:_buildItems(self:_pageList(WhiteListRow, ColumnName))
    if Items then
      return Items
    end
  end
  return nil
end

function s_CSM_QW_QuickWheel:_rebuildSession()
  local Config = self:_config()
  local DeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  local WhiteListRow = self:_getWhiteListRow()
  local Wheels = {}
  for _, WheelSlot in ipairs(self:_candidateSlots()) do
    local Items = self:_firstConfiguredPage(WhiteListRow, WheelSlot)
    if WheelSlot == Config.WheelSlot.Main then
      Wheels[WheelSlot] = {
        Items = Items or {},
        CanSwitchPage = false
      }
    elseif Items then
      Wheels[WheelSlot] = {Items = Items, CanSwitchPage = false}
    end
  end
  self.Session = {
    Phase = self.Phase,
    DisplayType = self:_displayTypeForDevice(DeviceType),
    Wheels = Wheels,
    bSubmitRequested = false
  }
  _SP.Logger.LogFormat("[QuickWheel] rebuild phase=%s display=%s wheels=%s", tostring(self.Session.Phase), tostring(self.Session.DisplayType), _SP.TableToString(Wheels))
end

function s_CSM_QW_QuickWheel:_resolveJumpTarget(WheelSlot, Index)
  if type(Index) ~= "number" or Index < 1 then
    return nil
  end
  local Wheel = self.Session and self.Session.Wheels and self.Session.Wheels[WheelSlot] or nil
  local Item = Wheel and Wheel.Items and Wheel.Items[Index] or nil
  if not Item or Item.bPlaceholder or Item.bEmpty or not Item.SystemJumpID then
    return nil
  end
  if not _SP.SystemFunctionController:IsSystemJumpUnlock(Item.SystemJumpID) then
    return nil
  end
  return Item.SystemJumpID
end

function s_CSM_QW_QuickWheel:_reportJumpClick(SystemJumpID, WheelSlot, Index)
  local Wheel = self.Session and self.Session.Wheels and self.Session.Wheels[WheelSlot] or nil
  local Item = Wheel and Wheel.Items and Wheel.Items[Index] or nil
  local Helper = self.ParentSubModule and self.ParentSubModule:GetMenu_TrackHelper() or nil
  if Helper and Helper.ReportRouletteClick then
    Helper:ReportRouletteClick(SystemJumpID, Item and Item.RedDotEnum or nil)
  end
end

function s_CSM_QW_QuickWheel:OverrideRedDotEnumDynamicID(RedDotEnum, DynamicIDList)
  if next(DynamicIDList) == nil then
    return
  end
  self.RedDotEnumToDynamicID[RedDotEnum] = self.RedDotEnumToDynamicID[RedDotEnum] or {}
  for _, DynamicID in ipairs(DynamicIDList) do
    self.RedDotEnumToDynamicID[RedDotEnum][DynamicID] = true
  end
end

function s_CSM_QW_QuickWheel:GetRedDotEnumDynamicIDMap(RedDotEnum)
  return self.RedDotEnumToDynamicID[RedDotEnum]
end

return s_CSM_QW_QuickWheel
