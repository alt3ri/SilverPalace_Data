local s_CSM_LPUI_FlowSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ControllerPushDeadZone = 0.15

local function RemapControllerPushWithDeadZone(PushRatio)
  PushRatio = math.max(-1, math.min(1, PushRatio))
  local AbsPush = math.abs(PushRatio)
  if AbsPush <= ControllerPushDeadZone then
    return 0
  end
  return (AbsPush - ControllerPushDeadZone) / (1 - ControllerPushDeadZone) * (PushRatio < 0 and -1 or 1)
end

function s_CSM_LPUI_FlowSystem:OnConstruct()
  self.LockpickingCommon = nil
  self.LockpickingGameplay = nil
  self.HandleProxy = nil
  self.PinActionResponseBindID = nil
  self.PinInfoUpdatedBindID = nil
  self.GameplayResultBindID = nil
  self.RuntimeDataBindID = nil
  self.SessionParams = nil
  self.LockInstanceID = 0
  self.bSessionActive = false
  self.bInputEnabled = false
  self.bActionPending = false
  self.ActivePinDurabilityConsume = 0
  self.PinStartDurability = 0
  self.CurrentPinDurability = 0
  self.PinMaxDurability = 0
  self.CurrentPinCount = 0
  self.PinMaxCount = 0
  self.CurrentPinQuality = 0
  self.LastActionResult = -1
  self.LastActionIsSuccess = false
  self.LastActionNoConsume = false
  self.bNoConsumeMode = false
  self.bExitRequested = false
  self.PinEmptyExitTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.PinEmptyExitTimer:Bind(self, self._OnPinEmptyExitTimeout)
  self.PinEmptyExitTickHandle = nil
  self.DebugScreenTickHandle = nil
  self.OnPinDurabilityChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnPinBroken = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnPinCountChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnPinQualityChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_LPUI_FlowSystem:OnInitialize()
  self.LockpickingCommon = self:GetOtherSubModule("LockpickingCommon")
  if self.LockpickingCommon ~= nil then
    self.PinActionResponseBindID = self.LockpickingCommon:RegisterPinActionResponse(self, self.OnPinActionResponse)
    self.PinInfoUpdatedBindID = self.LockpickingCommon:RegisterLockPickingInfoUpdated(self, self.OnLockPickingInfoUpdated)
  end
  self.LockpickingGameplay = self:GetOtherSubModule("LockpickingGameplay")
  if nil ~= self.LockpickingGameplay then
    self.GameplayResultBindID = self.LockpickingGameplay:RegisterOnGameplayResultChange(self, self.OnGameplayResultChange)
    self.RuntimeDataBindID = self.LockpickingGameplay:RegisterOnLockPickingRuntimeDataChange(self, self.OnLockPickingRuntimeDataChange)
  else
    _SP.Logger.LogWarn("s_CSM_LPUI_FlowSystem:OnInitialize LockpickingGameplay unavailable; gameplay-side flow skipped")
  end
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.LockpickingUI,
    AudioID = 0,
    WidgetName = "UMG_Lockpick_Main"
  })
end

function s_CSM_LPUI_FlowSystem:OnUnInitialize()
  if self.LockpickingCommon ~= nil then
    self.LockpickingCommon:UnRegisterPinActionResponse(self.PinActionResponseBindID)
    self.LockpickingCommon:UnRegisterLockPickingInfoUpdated(self.PinInfoUpdatedBindID)
  end
  if nil ~= self.LockpickingGameplay then
    if nil ~= self.GameplayResultBindID then
      self.LockpickingGameplay:UnRegisterOnGameplayResultChange(self.GameplayResultBindID)
    end
    if nil ~= self.RuntimeDataBindID then
      self.LockpickingGameplay:UnRegisterOnLockPickingRuntimeDataChange(self.RuntimeDataBindID)
    end
  end
  self:_UnscheduleDebugScreenTick()
  self:_CancelPinEmptyExitDelay()
  if nil ~= self.PinEmptyExitTimer then
    self.PinEmptyExitTimer:UnBind()
    self.PinEmptyExitTimer = nil
  end
  if nil ~= self.OnPinDurabilityChanged then
    self.OnPinDurabilityChanged:RemoveAll()
  end
  if nil ~= self.OnPinBroken then
    self.OnPinBroken:RemoveAll()
  end
  if nil ~= self.OnPinCountChanged then
    self.OnPinCountChanged:RemoveAll()
  end
  if nil ~= self.OnPinQualityChanged then
    self.OnPinQualityChanged:RemoveAll()
  end
  self.PinActionResponseBindID = nil
  self.PinInfoUpdatedBindID = nil
  self.GameplayResultBindID = nil
  self.RuntimeDataBindID = nil
  self.LockpickingCommon = nil
  self.LockpickingGameplay = nil
  self.HandleProxy = nil
end

function s_CSM_LPUI_FlowSystem:OnSystemFunctionLoad(Params, WaitingList, SystemFunctionType)
  local sessionParams = type(Params) == "table" and "table" == type(Params.LoadParams) and Params.LoadParams.LockpickingUI or nil
  self.SessionParams = type(sessionParams) == "table" and sessionParams or {}
  self.LockInstanceID = tonumber(self.SessionParams.LockInstanceID) or 0
  local LockInstanceRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_LockInstanceTable, self.LockInstanceID)
  self.bNoConsumeMode = nil ~= LockInstanceRow and LockInstanceRow.IsConsumeLockPin == false
  if nil == self.LockpickingCommon then
    _SP.Logger.LogError("s_CSM_LPUI_FlowSystem:OnSystemFunctionLoad LockpickingCommon is unavailable")
    self:_DoExit()
    return
  end
  if _SP.NetWork:IsNetMode() and not self.LockpickingCommon:RequestPinData(WaitingList) then
    _SP.Logger.LogError("s_CSM_LPUI_FlowSystem:OnSystemFunctionLoad request lockpicking data failed")
    self:_DoExit()
    return
  end
  if nil ~= self.LockpickingGameplay and not self.LockpickingGameplay:LoadLockPickingGameplaySystem(self.SessionParams, WaitingList) then
    _SP.Logger.LogError(string.format("s_CSM_LPUI_FlowSystem:OnSystemFunctionLoad LoadLockPickingGameplaySystem failed, LockInstanceID=%s", tostring(self.LockInstanceID)))
    self:_DoExit()
    return
  end
end

function s_CSM_LPUI_FlowSystem:OnSystemFunctionActive(Params, SystemFunctionType)
  if not self:_CanEnterSession() then
    if self.HandleProxy ~= nil then
      self.HandleProxy:OnSystemFunctionActiveFinish()
    end
    self:_DoExit()
    return
  end
  local lockPickingInfo = self.LockpickingCommon and self.LockpickingCommon:GetLockPickingInfo() or nil
  self:_ApplyNoConsumeOverride(lockPickingInfo)
  self.bSessionActive = true
  self.bActionPending = false
  self.bExitRequested = false
  self.ActivePinDurabilityConsume = 0
  self.PinStartDurability = self:_GetDurabilityFromInfo(lockPickingInfo)
  self.CurrentPinDurability = self.PinStartDurability
  self.PinMaxDurability = self:_GetMaxDurabilityFromInfo(lockPickingInfo)
  self.CurrentPinCount = self:_GetCountFromInfo(lockPickingInfo)
  self.PinMaxCount = self:_GetMaxCountFromInfo(lockPickingInfo)
  self.CurrentPinQuality = self:_GetQualityFromInfo(lockPickingInfo)
  self.LastActionResult = -1
  self.LastActionIsSuccess = false
  self.LastActionNoConsume = false
  if nil ~= self.LockpickingGameplay and not self.LockpickingGameplay:StartLockPickingGameplay(lockPickingInfo) then
    _SP.Logger.LogError("s_CSM_LPUI_FlowSystem:OnSystemFunctionActive StartLockPickingGameplay failed")
    self.bSessionActive = false
    if self.HandleProxy ~= nil then
      self.HandleProxy:OnSystemFunctionActiveFinish()
    end
    self:_DoExit()
    return
  end
  self:SetInputEnable(true)
  self:_ScheduleDebugScreenTick()
  s_CSM_LPUI_FlowSystem.Super.OnSystemFunctionActive(self, Params, SystemFunctionType)
  self.OnPinDurabilityChanged:Broadcast(self.CurrentPinDurability, self.PinMaxDurability)
  self.OnPinCountChanged:Broadcast(self.CurrentPinCount, self.PinMaxCount)
  self.OnPinQualityChanged:Broadcast(self.CurrentPinQuality)
end

function s_CSM_LPUI_FlowSystem:OnSystemFunctionDeActive(Params, SystemFunctionType)
  self:_CancelPinEmptyExitDelay()
  self:_UnscheduleDebugScreenTick()
  self:SetInputEnable(false)
  self.bSessionActive = false
  s_CSM_LPUI_FlowSystem.Super.OnSystemFunctionDeActive(self, Params, SystemFunctionType)
end

function s_CSM_LPUI_FlowSystem:OnSystemFunctionUnLoad(Params, SystemFunctionType)
  self:_CancelPinEmptyExitDelay()
  if self.LockpickingGameplay ~= nil then
    self.LockpickingGameplay:FinishLockPickingGameplay()
  end
  self.SessionParams = nil
  self.LockInstanceID = 0
  self.bSessionActive = false
  self.bInputEnabled = false
  self.bActionPending = false
  self.ActivePinDurabilityConsume = 0
  self.PinStartDurability = 0
  self.CurrentPinDurability = 0
  self.PinMaxDurability = 0
  self.CurrentPinCount = 0
  self.PinMaxCount = 0
  self.CurrentPinQuality = 0
  self.LastActionResult = -1
  self.LastActionIsSuccess = false
  self.LastActionNoConsume = false
  self.bNoConsumeMode = false
  self.bExitRequested = false
  self:_UnscheduleDebugScreenTick()
end

function s_CSM_LPUI_FlowSystem:TryExitSystem()
  if self.HandleProxy == nil then
    return false
  end
  if self.bSessionActive then
    if nil ~= self.PinEmptyExitTickHandle then
      return self:_DoExit()
    end
    self.bExitRequested = true
    self:SetInputEnable(false)
    if self.bActionPending then
      return true
    end
    if not self:_RequestPinAction(self.ActivePinDurabilityConsume, false) then
      return self:_DoExit()
    end
    return true
  end
  return self:_DoExit()
end

function s_CSM_LPUI_FlowSystem:_DoExit()
  if self.HandleProxy == nil then
    return false
  end
  self:_CancelPinEmptyExitDelay()
  return self.HandleProxy:TryExitSystem()
end

function s_CSM_LPUI_FlowSystem:SetInputEnable(bEnabled)
  local bNextEnabled = true == bEnabled and self.bSessionActive and not self.bActionPending
  if self.bInputEnabled and not bNextEnabled and self.LockpickingGameplay ~= nil then
    self.LockpickingGameplay:RotateCylinderReleased()
    self.LockpickingGameplay:OnControllerPush(0)
  end
  self.bInputEnabled = bNextEnabled
  if self.LockpickingGameplay == nil or not self.bInputEnabled then
  end
end

function s_CSM_LPUI_FlowSystem:OnMouseDrag(PositionX, PositionY, bMobile)
  if not self.bInputEnabled or type(PositionX) ~= "number" or type(PositionY) ~= "number" then
    return
  end
  if self.LockpickingGameplay ~= nil then
    self.LockpickingGameplay:OnMouseDrag(PositionX, PositionY, true == bMobile)
  end
end

function s_CSM_LPUI_FlowSystem:OnMobileDragEnd()
  if self.LockpickingGameplay ~= nil then
    self.LockpickingGameplay:OnMobileDragEnd()
  end
end

function s_CSM_LPUI_FlowSystem:OnControllerPush(PushRatio)
  if type(PushRatio) ~= "number" then
    return
  end
  PushRatio = RemapControllerPushWithDeadZone(PushRatio)
  if not self.bInputEnabled and 0 ~= PushRatio then
    return
  end
  if self.LockpickingGameplay ~= nil then
    self.LockpickingGameplay:OnControllerPush(PushRatio)
  end
end

function s_CSM_LPUI_FlowSystem:RotateCylinderPressed()
  if not self.bInputEnabled then
    return
  end
  if self.LockpickingGameplay ~= nil then
    self.LockpickingGameplay:RotateCylinderPressed()
  end
end

function s_CSM_LPUI_FlowSystem:RotateCylinderReleased()
  if self.LockpickingGameplay ~= nil then
    self.LockpickingGameplay:RotateCylinderReleased()
  end
end

function s_CSM_LPUI_FlowSystem:OnGameplayResultChange(bResult, LockPickingInfo)
  if not self.bSessionActive then
    return
  end
  local consume = self:_ComputeConsumeFromInfo(LockPickingInfo)
  self.ActivePinDurabilityConsume = consume
  if false == bResult then
    self.CurrentPinDurability = 0
    self.OnPinDurabilityChanged:Broadcast(0, self.PinMaxDurability)
    self.OnPinBroken:Broadcast()
  end
  self:_RequestPinAction(consume, bResult)
end

function s_CSM_LPUI_FlowSystem:OnLockPickingRuntimeDataChange(CurrentDurability, _VibrationScale)
  if not self.bSessionActive or self.bActionPending then
    return
  end
  if type(CurrentDurability) ~= "number" then
    return
  end
  local consume = math.max(0, math.floor(self.PinStartDurability - CurrentDurability))
  self.ActivePinDurabilityConsume = consume
  self.CurrentPinDurability = CurrentDurability
  self.OnPinDurabilityChanged:Broadcast(self.CurrentPinDurability, self.PinMaxDurability)
end

function s_CSM_LPUI_FlowSystem:OnPinActionResponse(Result, IsSuccess, LockPickingInfo, bNoConsume)
  if not self.bActionPending then
    return
  end
  self.bActionPending = false
  self.LastActionResult = tonumber(Result) or -1
  self.LastActionIsSuccess = true == IsSuccess
  self.LastActionNoConsume = true == bNoConsume
  if not self.bSessionActive then
    return
  end
  local bContinue = 0 == Result and not IsSuccess and self:_HasAvailablePin(LockPickingInfo)
  if self.bExitRequested then
    bContinue = false
  end
  self:_ApplyNoConsumeOverride(LockPickingInfo)
  if self.LockpickingGameplay ~= nil then
    self.LockpickingGameplay:ApplyAuthoritativePinInfo(LockPickingInfo, bContinue)
  end
  if self.bExitRequested then
    self.bExitRequested = false
    self:_DoExit()
  elseif 0 == Result and IsSuccess then
    self:_DoExit()
  elseif bContinue then
    self.PinStartDurability = self:_GetDurabilityFromInfo(LockPickingInfo)
    self.ActivePinDurabilityConsume = 0
    self.CurrentPinDurability = self.PinStartDurability
    self.PinMaxDurability = self:_GetMaxDurabilityFromInfo(LockPickingInfo)
    self.CurrentPinCount = self:_GetCountFromInfo(LockPickingInfo)
    self.PinMaxCount = self:_GetMaxCountFromInfo(LockPickingInfo)
    self.CurrentPinQuality = self:_GetQualityFromInfo(LockPickingInfo)
    self.OnPinDurabilityChanged:Broadcast(self.CurrentPinDurability, self.PinMaxDurability)
    self.OnPinCountChanged:Broadcast(self.CurrentPinCount, self.PinMaxCount)
    self.OnPinQualityChanged:Broadcast(self.CurrentPinQuality)
    self:SetInputEnable(true)
  elseif 0 == Result and not IsSuccess then
    self.CurrentPinCount = self:_GetCountFromInfo(LockPickingInfo)
    self.PinMaxCount = self:_GetMaxCountFromInfo(LockPickingInfo)
    self.OnPinCountChanged:Broadcast(self.CurrentPinCount, self.PinMaxCount)
    self:_SchedulePinEmptyExit()
  else
    self:_DoExit()
  end
end

function s_CSM_LPUI_FlowSystem:OnLockPickingInfoUpdated(LockPickingInfo)
  if not self.bSessionActive or self.bActionPending or self.bExitRequested or self.bPinEmptyExitPending then
    return
  end
  self.CurrentPinCount = self:_GetCountFromInfo(LockPickingInfo)
  self.PinMaxCount = self:_GetMaxCountFromInfo(LockPickingInfo)
  self.CurrentPinQuality = self:_GetQualityFromInfo(LockPickingInfo)
  self.OnPinCountChanged:Broadcast(self.CurrentPinCount, self.PinMaxCount)
end

function s_CSM_LPUI_FlowSystem:RegisterOnPinDurabilityChanged(LuaObject, Callback, ...)
  return self.OnPinDurabilityChanged:Register(LuaObject, Callback, ...)
end

function s_CSM_LPUI_FlowSystem:UnRegisterOnPinDurabilityChanged(BindID)
  self.OnPinDurabilityChanged:UnRegister(BindID)
end

function s_CSM_LPUI_FlowSystem:RegisterOnPinBroken(LuaObject, Callback, ...)
  return self.OnPinBroken:Register(LuaObject, Callback, ...)
end

function s_CSM_LPUI_FlowSystem:UnRegisterOnPinBroken(BindID)
  self.OnPinBroken:UnRegister(BindID)
end

function s_CSM_LPUI_FlowSystem:RegisterOnPinCountChanged(LuaObject, Callback, ...)
  return self.OnPinCountChanged:Register(LuaObject, Callback, ...)
end

function s_CSM_LPUI_FlowSystem:UnRegisterOnPinCountChanged(BindID)
  self.OnPinCountChanged:UnRegister(BindID)
end

function s_CSM_LPUI_FlowSystem:RegisterOnPinQualityChanged(LuaObject, Callback, ...)
  return self.OnPinQualityChanged:Register(LuaObject, Callback, ...)
end

function s_CSM_LPUI_FlowSystem:UnRegisterOnPinQualityChanged(BindID)
  self.OnPinQualityChanged:UnRegister(BindID)
end

function s_CSM_LPUI_FlowSystem:GetPinCount()
  return self.CurrentPinCount or 0, self.PinMaxCount or 0
end

function s_CSM_LPUI_FlowSystem:IsNoConsumeLockPin()
  return self.bNoConsumeMode == true
end

function s_CSM_LPUI_FlowSystem:GetPinDurability()
  return self.CurrentPinDurability or 0, self.PinMaxDurability or 0
end

function s_CSM_LPUI_FlowSystem:GetPinQuality()
  return self.CurrentPinQuality or 0
end

function s_CSM_LPUI_FlowSystem:_CanEnterSession()
  return self.LockpickingCommon ~= nil and self.LockpickingCommon:IsDataReady()
end

function s_CSM_LPUI_FlowSystem:_RequestPinAction(consume, IsSuccess)
  if not self.bSessionActive or self.bActionPending then
    return false
  end
  if type(consume) ~= "number" or consume < 0 or consume ~= math.floor(consume) then
    _SP.Logger.LogWarn("s_CSM_LPUI_FlowSystem:_RequestPinAction invalid consume: %s", tostring(consume))
    return false
  end
  if self.bNoConsumeMode then
    consume = 0
  end
  self:SetInputEnable(false)
  self.bActionPending = true
  if self.LockpickingCommon ~= nil and self.LockpickingCommon:RequestPinAction(self.LockInstanceID, consume, IsSuccess) then
    return true
  end
  self.bActionPending = false
  _SP.Logger.LogWarn("s_CSM_LPUI_FlowSystem:_RequestPinAction request rejected")
  if IsSuccess then
    self:_DoExit()
  elseif not self.bExitRequested then
    self:SetInputEnable(true)
  end
  return false
end

function s_CSM_LPUI_FlowSystem:_ScheduleDebugScreenTick()
  if self.DebugScreenTickHandle ~= nil then
    return
  end
  self.DebugScreenTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self._OnDebugScreenTick)
end

function s_CSM_LPUI_FlowSystem:_UnscheduleDebugScreenTick()
  if self.DebugScreenTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.DebugScreenTickHandle)
    self.DebugScreenTickHandle = nil
  end
end

function s_CSM_LPUI_FlowSystem:_SchedulePinEmptyExit()
  self:_CancelPinEmptyExitDelay()
  local Delay = self.ParentSubModule.SubModuleConfig.PinEmptyExitDelay
  if Delay <= 0 then
    self:_DoExit()
    return
  end
  self:SetInputEnable(false)
  self.bPinEmptyExitPending = true
  self.PinEmptyExitTimer:Reset()
  self.PinEmptyExitTimer:Start(false, Delay)
  self.PinEmptyExitTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self._OnPinEmptyExitTick)
end

function s_CSM_LPUI_FlowSystem:_CancelPinEmptyExitDelay()
  if self.PinEmptyExitTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.PinEmptyExitTickHandle)
    self.PinEmptyExitTickHandle = nil
  end
  if nil ~= self.PinEmptyExitTimer then
    self.PinEmptyExitTimer:Reset()
  end
  self.bPinEmptyExitPending = false
end

function s_CSM_LPUI_FlowSystem:_OnPinEmptyExitTick(DeltaTime)
  if not self.bPinEmptyExitPending or self.PinEmptyExitTimer == nil then
    return
  end
  if not self.bSessionActive or nil == self.HandleProxy then
    self:_CancelPinEmptyExitDelay()
    return
  end
  self.PinEmptyExitTimer:TickEvent(DeltaTime)
end

function s_CSM_LPUI_FlowSystem:_OnPinEmptyExitTimeout()
  if not self.bPinEmptyExitPending then
    return
  end
  self:_CancelPinEmptyExitDelay()
  self:_DoExit()
end

function s_CSM_LPUI_FlowSystem:_OnDebugScreenTick(_DeltaTime)
  if _SP.GMSystem == nil or not _SP.GMSystem:IsLockpickingDebugScreenUISessionEnabled() then
    return
  end
  if not self.bSessionActive then
    return
  end
  local LockPickingInfo = nil ~= self.LockpickingCommon and self.LockpickingCommon:GetLockPickingInfo() or nil
  local PinInfo = type(LockPickingInfo) == "table" and LockPickingInfo.pin_info or nil
  local Level = LockPickingInfo and tonumber(LockPickingInfo.level) or 0
  local Exp = LockPickingInfo and tonumber(LockPickingInfo.exp) or 0
  local Count = self:_GetCountFromInfo(LockPickingInfo)
  local MaxCount = PinInfo and tonumber(PinInfo.max_count) or 0
  local Quality = PinInfo and tonumber(PinInfo.quality) or 0
  local Durability = PinInfo and tonumber(PinInfo.durability) or 0
  local MaxDurability = PinInfo and tonumber(PinInfo.max_durability) or 0
  local LastActionText
  if self.LastActionResult < 0 then
    LastActionText = "(\230\156\170\230\148\182\229\136\176)"
  else
    LastActionText = string.format("result=%d is_success=%s no_consume=%s", self.LastActionResult, tostring(self.LastActionIsSuccess), tostring(self.LastActionNoConsume))
  end
  UE.UKismetSystemLibrary.PrintString(_SP.GetWorld(), string.format("[\229\188\128\233\148\129\231\138\182\230\128\129]\nLockID: %d  \230\151\160\230\182\136\232\128\151\230\168\161\229\188\143: %s\nLevel: %d  Exp: %d\nPins(\229\189\147\229\137\141/\228\184\138\233\153\144): %d/%d  Quality: %d\nDurability(\229\189\147\229\137\141/\228\184\138\233\153\144): %d/%d  (start=%d, consume=%d)\nLastAction: %s\nSession: Active=%s Input=%s Pending23963=%s Exit=%s", self.LockInstanceID, tostring(self.bNoConsumeMode), Level, Exp, Count, MaxCount, Quality, Durability, MaxDurability, self.PinStartDurability, self.ActivePinDurabilityConsume or 0, LastActionText, tostring(self.bSessionActive), tostring(self.bInputEnabled), tostring(self.bActionPending), tostring(self.bExitRequested)), true, false, UE.FLinearColor(0.4, 0.8, 1, 1), 1, "LockpickingUI_Session")
end

function s_CSM_LPUI_FlowSystem:_HasAvailablePin(LockPickingInfo)
  return self:_GetCountFromInfo(LockPickingInfo) > 0
end

function s_CSM_LPUI_FlowSystem:_GetDurabilityFromInfo(LockPickingInfo)
  if type(LockPickingInfo) ~= "table" or "table" ~= type(LockPickingInfo.pin_info) then
    return 0
  end
  return tonumber(LockPickingInfo.pin_info.durability) or 0
end

function s_CSM_LPUI_FlowSystem:_GetCountFromInfo(LockPickingInfo)
  if type(LockPickingInfo) ~= "table" or "table" ~= type(LockPickingInfo.pin_info) then
    return 0
  end
  local pin_info = LockPickingInfo.pin_info
  local Durability = tonumber(pin_info.durability) or 0
  if Durability <= 0 then
    return 0
  end
  return (tonumber(pin_info.count) or 0) + 1
end

function s_CSM_LPUI_FlowSystem:_GetMaxDurabilityFromInfo(LockPickingInfo)
  if type(LockPickingInfo) ~= "table" or "table" ~= type(LockPickingInfo.pin_info) then
    return 0
  end
  return tonumber(LockPickingInfo.pin_info.max_durability) or 0
end

function s_CSM_LPUI_FlowSystem:_GetMaxCountFromInfo(LockPickingInfo)
  if type(LockPickingInfo) ~= "table" or "table" ~= type(LockPickingInfo.pin_info) then
    return 0
  end
  return tonumber(LockPickingInfo.pin_info.max_count) or 0
end

function s_CSM_LPUI_FlowSystem:_GetQualityFromInfo(LockPickingInfo)
  if type(LockPickingInfo) ~= "table" or "table" ~= type(LockPickingInfo.pin_info) then
    return 0
  end
  return tonumber(LockPickingInfo.pin_info.quality) or 0
end

function s_CSM_LPUI_FlowSystem:_ComputeConsumeFromInfo(LockPickingInfo)
  local Durability = self:_GetDurabilityFromInfo(LockPickingInfo)
  if nil ~= LockPickingInfo and Durability <= self.PinStartDurability then
    return math.max(0, math.floor(self.PinStartDurability - Durability))
  end
  return math.max(0, math.floor(self.ActivePinDurabilityConsume or 0))
end

function s_CSM_LPUI_FlowSystem:_ApplyNoConsumeOverride(LockPickingInfo)
  if not self.bNoConsumeMode or type(LockPickingInfo) ~= "table" or "table" ~= type(LockPickingInfo.pin_info) then
    return
  end
  local MaxDurability = tonumber(LockPickingInfo.pin_info.max_durability)
  if nil == MaxDurability or MaxDurability <= 0 then
    _SP.Logger.LogWarn(string.format("s_CSM_LPUI_FlowSystem:_ApplyNoConsumeOverride missing max_durability, LockInstanceID=%s", tostring(self.LockInstanceID)))
    return
  end
  LockPickingInfo.pin_info.durability = MaxDurability
end

return s_CSM_LPUI_FlowSystem
