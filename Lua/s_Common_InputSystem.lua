local table = require("table")
local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
local s_Common_InputSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_Common_InputSystem:OnConstruct()
  _SP.Logger.Log("InputHubSystem:OnConstruct")
  self.EventHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnSPInputHubMessageCallback, self, self.OnSPInputHubMessageCallbackFunc)
  self.EventHandleAxisValue = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnSPInputHubAxisValueMessageCallback, self, self.OnSPInputHuAxisValueMessageCallbackFunc)
  self.ReportAFKStateHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_IDLE_STATE_REPORT_RSP.cmd, self, self.ResAFKStateReport)
  self.NetEstablishedHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablished)
  self.CurrentInputState = nil
  self.LastFrameInputState = nil
  self.OnInputStateChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.LuaSysLogicKeyConfigTable = nil
  self.InputSystemConfigTable = nil
  self.CurrentGamepadInputConfigTable = nil
  self.GamepadInputConfigTable_One = nil
  self.GamepadInputConfigTable_Two = nil
  self.CurrentGamepadKeyMapByStateAndLogicKey = nil
  self.PlayControlInputConfigTable = nil
  self.InputActionNonNativeRowsByAction = nil
  self.ActionNameToLogicKeyMap = nil
  self.ActionNameToLogicKeyByInputStateMap = nil
  self.InputStateAndActionInfoMap = {}
  self.AllRegisterInfoMap = {}
  self.AllRegisterLogicKeyCallbackInfoMap = {}
  self.HandleToBindCallbackFuncMap = {}
  self.DisabledInputBindingStates = {}
  self.DisabledLogicKeyBindingsByState = {}
  self.DisabledInputActionBindingsByState = {}
  self.AllowedLogicKeyBindingsByState = {}
  self.IsAbsorbingState = false
  self.CurrentObservingNPCId = 0
  self:UpdateInputSystemConfigTable()
  if self.GamepadInputConfigTable_One then
    self.CurrentGamepadInputConfigTable = self.GamepadInputConfigTable_One
    self:RebuildCurrentGamepadKeyIndex()
  end
  local WorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  self.CurrentInputState = self:ConvertWorldStateToInputState(WorldState)
  self:InitControlSettingIDs()
  self.GameSettingCalOptionBindID = _SP.GameSettingSystem:RegisterGameSettingCalOptionDelegate(self, self.CalOptionFunc)
  self.SettingChangeHandle = _SP.GameSettingSystem:RegisterGameSettingChangedDelegate(self, self.OnSettingChanged)
  self.TestFuncCounter = 0
  self.bAFKDetectionEnabled = false
  self.bIsAFK = false
  self.AFKCheckTimer = 0
  self.AFKLastPosition = nil
  self.AFKEndTimestamp = 0
  self.AFKNeedResetCooldownAfterLevelSwitch = false
  self.bAFKWaitForHeartbeatAfterLevelSwitch = false
  self.AFKHeartbeatSyncBindID = nil
end

function s_Common_InputSystem:OnPostInitialize()
  _SP.Logger.Log("InputHubSystem:OnPostInitialize")
end

function s_Common_InputSystem:ResolveEnumValues(rawValue, invalidValue)
  local result = {}
  local seen = {}
  
  local function addValue(value)
    if nil == value or value == invalidValue then
      return
    end
    local key = tostring(value)
    if seen[key] then
      return
    end
    seen[key] = true
    table.insert(result, value)
  end
  
  if type(rawValue) == "table" then
    for _, value in pairs(rawValue) do
      addValue(value)
    end
  elseif type(rawValue) == "userdata" and rawValue.Length ~= nil then
    for index = 1, rawValue:Length() do
      addValue(rawValue[index])
    end
  else
    addValue(rawValue)
  end
  return result
end

function s_Common_InputSystem:ResolveInputStates(rawValue)
  return self:ResolveEnumValues(rawValue, UE.ESPInputStateGroup.NONE)
end

function s_Common_InputSystem:ResolvePlayControlStates(rawValue)
  return self:ResolveEnumValues(rawValue, UE.ESPInputStateForPlayControl.None)
end

function s_Common_InputSystem:BuildExpandedGamepadConfigRows()
  local rowsByStateAndLogicKey = {}
  local conflicts = {}
  local sourceTable = self.CurrentGamepadInputConfigTable or {}
  for _, value in pairs(sourceTable) do
    local logicKey = value.InputLogicKey
    if nil ~= logicKey then
      for _, inputState in ipairs(self:ResolveInputStates(value.InputState)) do
        local stateKey = tostring(inputState) .. "|" .. tostring(logicKey)
        local candidate = {
          InputStateGroup = inputState,
          LogicKey = logicKey,
          GamepadKey = value.GamepadKey,
          GamepadSecondaryKey = value.GamepadSecondaryKey
        }
        local existing = rowsByStateAndLogicKey[stateKey]
        if conflicts[stateKey] then
        elseif nil == existing then
          rowsByStateAndLogicKey[stateKey] = candidate
        elseif tostring(existing.GamepadKey) ~= tostring(candidate.GamepadKey) or tostring(existing.GamepadSecondaryKey) ~= tostring(candidate.GamepadSecondaryKey) then
          conflicts[stateKey] = true
          rowsByStateAndLogicKey[stateKey] = nil
          _SP.Logger.LogCfgError("C_GamepadInputConfigTable", nil, nil, "Conflicting gamepad mapping state=%s logicKey=%s; mapping row skipped", tostring(inputState), tostring(logicKey))
        end
      end
    end
  end
  local result = {}
  for _, row in pairs(rowsByStateAndLogicKey) do
    table.insert(result, row)
  end
  return result
end

function s_Common_InputSystem:CalOptionFunc(DefaultOption, LuaObj, OptionCallback)
  local options = {}
  local Changes = _SP.GameSettingSystem:GetEmptySetting()
  local typeConfig = _SP.DataManager.DataEnumTypeConfig
  local InputType = typeConfig.ESubSystemType.Input
  local LocalVer = _SP.GameSettingSystem:GetSettingSubVersion(InputType, typeConfig.ESettingSaveLevel.Local) or 0
  local ServerVer = _SP.GameSettingSystem:GetSettingSubVersion(InputType, typeConfig.ESettingSaveLevel.Server) or 0
  Changes.sub_version = math.max(LocalVer, ServerVer)
  if LuaObj and OptionCallback then
    OptionCallback(LuaObj, InputType, options, Changes)
  end
end

function s_Common_InputSystem:TestLogicKeyInputClickFunc()
  _SP.Logger.Log("InputHubSystem:TestLogicKeyInputClickFunc")
end

function s_Common_InputSystem:TestLogicKeyInputPressFunc()
  _SP.Logger.Log("InputHubSystem:TestLogicKeyInputPressFunc Button_Skip_OnButtonClicked")
end

function s_Common_InputSystem:TestLogicKeyInputReleaseFunc()
  _SP.Logger.Log("InputHubSystem:TestLogicKeyInputReleaseFunc 111")
end

function s_Common_InputSystem:TestLogicKeyInputValue(LogicKey, KeyValue)
  _SP.Logger.Log("InputHubSystem:TestLogicKeyInput KeyValue:" .. tostring(KeyValue) .. " LogicKey " .. tostring(LogicKey))
end

function s_Common_InputSystem:SendGamepadKeyConfigToCPP()
  self.InputHubMessageFilterSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UInputHubMessageFilterSystem.StaticClass())
  if self.InputHubMessageFilterSystem ~= nil and nil ~= self.CurrentGamepadInputConfigTable then
    local GamepadKeyList = UE.TArray(UE.FGamepadKeyMappingConfig)
    for _, value in ipairs(self:BuildExpandedGamepadConfigRows()) do
      local Iter = UE.FGamepadKeyMappingConfig()
      Iter.InputStateGroup = value.InputStateGroup
      Iter.LogicKey = value.LogicKey
      Iter.GamepadKey = value.GamepadKey
      Iter.GamepadSecondaryKey = value.GamepadSecondaryKey
      GamepadKeyList:Add(Iter)
    end
    self.InputHubMessageFilterSystem:SetGamepadInputMappingConfig(GamepadKeyList)
  end
end

function s_Common_InputSystem:SwitchGamepadInputConfig(Index)
  if 1 == Index or 2 == Index then
    if 1 == Index then
      self.CurrentGamepadInputConfigTable = self.GamepadInputConfigTable_One
    elseif 2 == Index then
      self.CurrentGamepadInputConfigTable = self.GamepadInputConfigTable_Two
    end
    self:RebuildCurrentGamepadKeyIndex()
    self:SendGamepadKeyConfigToCPP()
    self.InputHubMessageFilterSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UInputHubMessageFilterSystem.StaticClass())
    if self.InputHubMessageFilterSystem ~= nil then
      self.InputHubMessageFilterSystem:SetCurrentInputStateGroup(self.CurrentInputState)
      _SP.Logger.Log("SwitchGamepadInputConfig " .. tostring(Index))
    end
  end
end

function s_Common_InputSystem:SendPlayControlConfigToCPP()
  self.InputHubMessageFilterSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UInputHubMessageFilterSystem.StaticClass())
  if self.InputHubMessageFilterSystem ~= nil then
    local PlayControlKeyList = UE.TArray(UE.FPlayControlKeyMappingConfig)
    local Seen = {}
    for _, value in pairs(self.PlayControlInputConfigTable) do
      if nil ~= value.InputLogicKey then
        for _, inputState in ipairs(self:ResolvePlayControlStates(value.InputStateForPlayControl)) do
          local stateKey = tostring(inputState) .. "|" .. tostring(value.InputLogicKey)
          if not Seen[stateKey] then
            local Iter = UE.FPlayControlKeyMappingConfig()
            Iter.InputStateForPlayControl = inputState
            Iter.LogicKey = value.InputLogicKey
            PlayControlKeyList:Add(Iter)
            Seen[stateKey] = true
          end
        end
      end
    end
    self.InputHubMessageFilterSystem:SetPlayControlInputMappingConfig(PlayControlKeyList)
  end
end

function s_Common_InputSystem:SendInputConfigForDebugToCPP()
  if not self.InputSystemConfigTable or not self.InputHubMessageFilterSystem then
    self.InputHubMessageFilterSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UInputHubMessageFilterSystem.StaticClass())
  end
  if not self.InputHubMessageFilterSystem or not self.InputSystemConfigTable then
    return
  end
  local stateGrouped = {}
  for _, row in pairs(self.InputSystemConfigTable) do
    for _, state in ipairs(self:ResolveInputStates(row.InputState)) do
      if not stateGrouped[state] then
        stateGrouped[state] = {}
      end
      table.insert(stateGrouped[state], {
        LogicKey = row.InputLogicKey,
        bIsNativeInput = 1 == row.bIsNativeInput
      })
    end
  end
  for state, entries in pairs(stateGrouped) do
    local arr = UE.TArray(UE.FSPInputConfigEntry)
    for _, e in ipairs(entries) do
      local item = UE.FSPInputConfigEntry()
      item.LogicKey = e.LogicKey
      item.bIsNativeInput = e.bIsNativeInput
      arr:Add(item)
    end
    self.InputHubMessageFilterSystem:SetInputConfigForDebug(state, arr)
  end
end

function s_Common_InputSystem:ShowMouseCursor(bShow, Instigator)
  self.CPPInputHubSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPInputHubSystem.StaticClass())
  if self.CPPInputHubSystem ~= nil then
    _SP.Logger.Log("ShowMouseCursor:bShow:" .. tostring(bShow) .. " Instigator:" .. tostring(Instigator))
    self.CPPInputHubSystem:ShowMouseCursorWithInstigator(bShow, Instigator)
  end
end

function s_Common_InputSystem:OnActive(WaitingList)
  _SP.Logger.Log("InputHubSystem:OnActive")
  self:RefreshControlSettings()
  local GamepadKeySettingValue = _SP.GameSettingSystem:GetSettingValue(111000)
  if nil ~= GamepadKeySettingValue then
    _SP.Logger.Log("InputHubSystem:OnActive Gamepad SettingValue:" .. tostring(GamepadKeySettingValue))
    self:SwitchGamepadInputConfig(GamepadKeySettingValue)
  end
end

function s_Common_InputSystem:OnInitialize()
  self.OnWorldStateChangeHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  self.BindID_StateChange = _SP.SceneManager.OnMainLevelSwitchStateChange:Register(self, self.OnMainLevelSwitchStateChange)
  self:SendGamepadKeyConfigToCPP()
  self:SendPlayControlConfigToCPP()
  self:SendInputConfigForDebugToCPP()
  self:RefreshControlSettings()
end

function s_Common_InputSystem:OnEnterWorldState(FromWorldState, ToWorldState)
  self:UpdateCurrentInputState()
end

function s_Common_InputSystem:OnMainLevelSwitchStateChange(SwitchToTargetModuleType, ArriveState, StateWaitingList)
  if ArriveState == UE.ESPGameMainLevelSwitchState.SwitchMainLevelOver then
    _SP.Logger.Log("InputHubSystem:SwitchMainLevelOver")
    self.InputHubMessageFilterSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UInputHubMessageFilterSystem.StaticClass())
    if self.InputHubMessageFilterSystem ~= nil then
      self.InputHubMessageFilterSystem:ResetGamepadInputMapping()
    end
    local SettingValue = _SP.GameSettingSystem:GetSettingValue(170004)
    if nil ~= SettingValue then
      local PlayerController = UE.UGameplayStatics.GetPlayerController(_SP.GetWorld(), 0)
      if nil ~= PlayerController then
        PlayerController.bForceFeedbackEnabled = 1 == SettingValue
      end
    end
    self:AFKDetection_Enable()
  elseif ArriveState == UE.ESPGameMainLevelSwitchState.BeforeShowLoading then
    self:AFKDetection_Disable()
  end
end

function s_Common_InputSystem:OnUnInitialize()
  _SP.Logger.Log("InputHubSystem:UnInit")
  self.InputSystemConfigTable = nil
  self.LuaSysLogicKeyConfigTable = nil
  self.InputActionNonNativeRowsByAction = nil
  self.RadialMenuState = false
  self.InputStateAndActionInfoMap = {}
  self.AllRegisterInfoMap = {}
  self.AllRegisterLogicKeyCallbackInfoMap = {}
  self.DisabledInputBindingStates = {}
  self.DisabledLogicKeyBindingsByState = {}
  self.DisabledInputActionBindingsByState = {}
  self.AllowedLogicKeyBindingsByState = {}
  self.bIsNewPlayerGuideState = false
  self:AFKDetection_UnregisterHeartbeatSyncCallback()
  _SP.CppEventCenter:UnRegisterCppEvent(self.EventHandle)
  _SP.CppEventCenter:UnRegisterCppEvent(self.EventHandleAxisValue)
  _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnWorldStateChangeHandle)
  self.OnWorldStateChangeHandle = nil
  _SP.SceneManager.OnMainLevelSwitchStateChange:UnRegister(self.BindID_StateChange)
  _SP.GameSettingSystem:UnRegisterGameSettingChangedDelegate(self.SettingChangeHandle)
  self.SettingChangeHandle = nil
  _SP.GameSettingSystem:UnRegisterGameSettingCalOptionDelegate(self.GameSettingCalOptionBindID)
  self.GameSettingCalOptionBindID = nil
  if nil ~= self.ReportAFKStateHandle then
    _SP.NetWork:UnRegisterNetHandler(self.ReportAFKStateHandle)
    self.ReportAFKStateHandle = nil
  end
  if nil ~= self.NetEstablishedHandle then
    _SP.NetWork:UnRegisterNetHandler(self.NetEstablishedHandle)
    self.NetEstablishedHandle = nil
  end
end

function s_Common_InputSystem:InitControlSettingIDs()
  local SettingID = _SP.DataManager.DataEnumTypeConfig.ESettingID
  local Device = UE.EHardwareDevicePrimaryType
  self.ControlSettingIDs = {
    [Device.Gamepad] = {
      [SettingID.HorizontalSensitivity] = SettingID.HorizontalSensitivity,
      [SettingID.VerticalSensitivity] = SettingID.VerticalSensitivity,
      [SettingID.FocusLSensitivity] = SettingID.FocusLSensitivity,
      [SettingID.FocusRSensitivity] = SettingID.FocusRSensitivity,
      [SettingID.CharacterCameraCorrection] = SettingID.CharacterCameraCorrection,
      [SettingID.RidingCameraCorrection] = SettingID.RidingCameraCorrection
    },
    [Device.KeyboardAndMouse] = {
      [SettingID.HorizontalSensitivity] = SettingID.HorizontalSensitivityKeyboardMouse,
      [SettingID.VerticalSensitivity] = SettingID.VerticalSensitivityKeyboardMouse,
      [SettingID.FocusLSensitivity] = SettingID.FocusLSensitivityKeyboardMouse,
      [SettingID.FocusRSensitivity] = SettingID.FocusRSensitivityKeyboardMouse,
      [SettingID.CharacterCameraCorrection] = SettingID.CharacterCameraCorrectionKeyboardMouse,
      [SettingID.RidingCameraCorrection] = SettingID.RidingCameraCorrectionKeyboardMouse
    },
    [Device.Touch] = {
      [SettingID.HorizontalSensitivity] = SettingID.HorizontalSensitivityMobile,
      [SettingID.VerticalSensitivity] = SettingID.VerticalSensitivityMobile,
      [SettingID.FocusLSensitivity] = SettingID.FocusLSensitivityMobile,
      [SettingID.FocusRSensitivity] = SettingID.FocusRSensitivityMobile,
      [SettingID.CharacterCameraCorrection] = SettingID.CharacterCameraCorrectionMobile,
      [SettingID.RidingCameraCorrection] = SettingID.RidingCameraCorrectionMobile
    }
  }
  self.ControlSettingBaseIDs = {}
  for _, SettingIDs in pairs(self.ControlSettingIDs) do
    for BaseSettingID, ActualSettingID in pairs(SettingIDs) do
      self.ControlSettingBaseIDs[ActualSettingID] = BaseSettingID
    end
  end
end

function s_Common_InputSystem:GetControlSettingID(BaseSettingID)
  local SettingIDs = self.ControlSettingIDs[_SP.GameSettingSystem:GetCurrentInputDevice()]
  return SettingIDs and SettingIDs[BaseSettingID]
end

function s_Common_InputSystem:GetControlSettingValue(BaseSettingID)
  local SettingID = self:GetControlSettingID(BaseSettingID)
  if nil == SettingID then
    return nil, nil
  end
  return _SP.GameSettingSystem:GetSettingValue(SettingID), SettingID
end

function s_Common_InputSystem:RefreshControlSettings()
  if not _SP.GameSettingSystem:HasInitialized() then
    return
  end
  local SettingID = _SP.DataManager.DataEnumTypeConfig.ESettingID
  for _, BaseSettingID in ipairs({
    SettingID.HorizontalSensitivity,
    SettingID.VerticalSensitivity,
    SettingID.CharacterCameraCorrection,
    SettingID.RidingCameraCorrection
  }) do
    local SettingValue, ActualSettingID = self:GetControlSettingValue(BaseSettingID)
    if nil ~= SettingValue then
      self:ProcessSettingValue(ActualSettingID, SettingValue)
    end
  end
end

function s_Common_InputSystem:OnSettingChanged(changed_setting_id)
  for k, v in pairs(changed_setting_id) do
    local setting_id = k
    local setting_val = _SP.GameSettingSystem:GetSettingValue(setting_id)
    if true == v then
      local setting_val = _SP.GameSettingSystem:GetSettingValue(k)
      if setting_val then
        self:ProcessSettingValue(k, setting_val)
      end
    end
  end
end

function s_Common_InputSystem:ProcessSettingValue(SettingID, SettingValue)
  local BaseSettingID = self.ControlSettingBaseIDs[SettingID]
  if nil ~= BaseSettingID then
    if SettingID ~= self:GetControlSettingID(BaseSettingID) then
      return
    end
    SettingID = BaseSettingID
  end
  self.CPPInputHubSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPInputHubSystem.StaticClass())
  if nil == self.CPPInputHubSystem then
    return
  end
  local typeConfig = _SP.DataManager.DataEnumTypeConfig.ESettingID
  if SettingID == typeConfig.HorizontalSensitivity then
    self.CPPInputHubSystem.RightStickSensitivity_Yaw = SettingValue / 5.0
  elseif SettingID == typeConfig.VerticalSensitivity then
    self.CPPInputHubSystem.RightStickSensitivity_Pitch = SettingValue / 5.0
  elseif SettingID == typeConfig.HorizontalSensitivityAim then
    self.CPPInputHubSystem.RightStickSensitivity_Yaw_Strafe = SettingValue / 5.0
  elseif SettingID == typeConfig.VerticalSensitivityAim then
    self.CPPInputHubSystem.RightStickSensitivity_Pitch_Strafe = SettingValue / 5.0
  elseif SettingID == typeConfig.CharacterCameraCorrection then
    self.CPPInputHubSystem.bAssistCharacterAutoResetView = 1 == SettingValue and true or false
  elseif SettingID == typeConfig.AimAssist then
    self.CPPInputHubSystem.bAssistCharacterAutoAim = 1 == SettingValue and true or false
  elseif SettingID == typeConfig.RidingCameraCorrection then
    self.CPPInputHubSystem.bAssistRidingAutoResetView = 1 == SettingValue and true or false
  end
end

function s_Common_InputSystem:OnCoreTick(DeltaTime)
  self:UpdateCurrentInputState()
  self:AFKDetection_Tick(DeltaTime)
end

function s_Common_InputSystem:GetMouseSmoothData()
  self.CPPInputHubSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPInputHubSystem.StaticClass())
  if self.CPPInputHubSystem ~= nil then
    local MouseLoc = self.CPPInputHubSystem:GetSmoothFixedInputDelta()
    return MouseLoc
  end
end

function s_Common_InputSystem:GetNoSmoothMouseInputDelta()
  self.CPPInputHubSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPInputHubSystem.StaticClass())
  if self.CPPInputHubSystem ~= nil then
    local MouseLoc = self.CPPInputHubSystem:GetNoSmoothMouseInputDelta()
    return MouseLoc
  end
end

function s_Common_InputSystem:GetMouseWheelDelta()
  self.CPPInputHubSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPInputHubSystem.StaticClass())
  if self.CPPInputHubSystem ~= nil then
    return self.CPPInputHubSystem:GetMouseWheelDelta()
  end
  return 0.0
end

function s_Common_InputSystem:SetRadialMenuState(bEnable)
  self.RadialMenuState = true == bEnable and true or false
  self:UpdateCurrentInputState()
end

function s_Common_InputSystem:SetHorseRaceState(bEnable)
  self.bIsHorseRaceState = true == bEnable and true or false
  self:UpdateCurrentInputState()
end

function s_Common_InputSystem:SetNewPlayerGuideState(bEnable)
  self.bIsNewPlayerGuideState = true == bEnable and true or false
end

function s_Common_InputSystem:SetFightGuideState(bEnable)
  self.bIsFightGuideState = true == bEnable and true or false
end

function s_Common_InputSystem:UpdateCurrentInputState()
  local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
  if nil ~= RoleManagerModule then
    self.bIsSecondDayOnlineShowState = RoleManagerModule:IsGettingUpFromSavePoint()
  end
  local CurrentWorldStateEnum = _SP.WorldStateSystem:GetCurrentWorldState()
  self.CurrentInputState = self:ConvertWorldStateToInputState(CurrentWorldStateEnum)
  if self.CurrentInputState == UE.ESPInputStateGroup.Fighting then
    local WorldStateManager = _SP.GetSPGameSystem(UE.USPWorldStateManager.StaticClass())
    if nil ~= WorldStateManager then
      local bIsUISystemState = WorldStateManager:IsTargetStateInQuene(UE.EWorldState.EWS_UISystem)
      if bIsUISystemState then
        self.CurrentInputState = UE.ESPInputStateGroup.UISystem
      end
    end
  end
  if self.CurrentInputState ~= UE.ESPInputStateGroup.Fighting and self.CurrentInputState ~= UE.ESPInputStateGroup.LittleGame and self.CurrentInputState ~= UE.ESPInputStateGroup.UISystem and self.CurrentInputState ~= UE.ESPInputStateGroup.NPCInteractive and self.CurrentInputState ~= UE.ESPInputStateGroup.Die then
    local ModuleType = _SP.ModuleManager.CurrentModuleType
    if ModuleType == _SP.CommonDefine.ModuleType.Dungeon then
      self.CurrentInputState = UE.ESPInputStateGroup.DungeonNormal
    end
  end
  if self.CurrentInputState == UE.ESPInputStateGroup.BigWorld and nil ~= RoleManagerModule then
    local bIsRiding, bWithWings, bGrounded = RoleManagerModule:GetRidingStateDetail()
    if bIsRiding then
      if bWithWings and not bGrounded then
        self.CurrentInputState = UE.ESPInputStateGroup.FlyingRiding
      else
        self.CurrentInputState = UE.ESPInputStateGroup.Riding
      end
    end
  end
  if self.bIsHorseRaceState and (self.CurrentInputState == UE.ESPInputStateGroup.BigWorld or self.CurrentInputState == UE.ESPInputStateGroup.Riding or self.CurrentInputState == UE.ESPInputStateGroup.FlyingRiding) then
    self.CurrentInputState = UE.ESPInputStateGroup.HorseRace
  end
  if self.bIsSecondDayOnlineShowState and self.CurrentInputState == UE.ESPInputStateGroup.BigWorld then
    self.CurrentInputState = UE.ESPInputStateGroup.SecondOnlineShowState
  end
  if self.bIsNewPlayerGuideState then
    self.CurrentInputState = UE.ESPInputStateGroup.NewPlayerGuide
  end
  if self.bIsFightGuideState and self.CurrentInputState ~= UE.ESPInputStateGroup.UISystem and self.CurrentInputState ~= UE.ESPInputStateGroup.DramaState then
    self.CurrentInputState = UE.ESPInputStateGroup.NewPlayerGuideInFight
  end
  if self.RadialMenuState == true then
    self.CurrentInputState = UE.ESPInputStateGroup.RadialMenu
  end
  self:HandleAbsorbingStateAndTargetNPC()
  if self.LastFrameInputState ~= self.CurrentInputState then
    self.InputHubMessageFilterSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UInputHubMessageFilterSystem.StaticClass())
    if nil ~= self.InputHubMessageFilterSystem then
      self.InputHubMessageFilterSystem:SetCurrentInputStateGroup(self.CurrentInputState)
      local OldInputState = self.LastFrameInputState
      self.LastFrameInputState = self.CurrentInputState
      _SP.Logger.Log("InputHubSystem InputState Changed CurrentInputState: " .. tostring(self.CurrentInputState))
      self.OnInputStateChangedDelegate:Broadcast(OldInputState, self.CurrentInputState)
    end
  end
end

function s_Common_InputSystem:QueryIsGamePauseState()
  local bIsGamePaused = false
  local GlobalTimeModule = self:GetOtherSubModule("GlobalTime")
  if nil ~= GlobalTimeModule then
    bIsGamePaused = GlobalTimeModule:IsGamePaused()
  end
  return bIsGamePaused
end

function s_Common_InputSystem:HandleAbsorbingStateAndTargetNPC()
  local FocusSubModule = self:GetOtherSubModule("FocusSubModule")
  if nil ~= FocusSubModule then
    local IsAbsorbing = FocusSubModule:IsAbsorbing()
    local ObservingNPCInstanceID = FocusSubModule:GetObservingNPCInstanceID()
    if nil == ObservingNPCInstanceID then
      ObservingNPCInstanceID = 0
    end
    if nil ~= self.InputHubMessageFilterSystem then
      if self.IsAbsorbingState ~= IsAbsorbing then
        self.IsAbsorbingState = IsAbsorbing
        self.InputHubMessageFilterSystem.IsAbsorbingState = IsAbsorbing
      end
      if self.CurrentObservingNPCId ~= ObservingNPCInstanceID then
        self.CurrentObservingNPCId = ObservingNPCInstanceID
        self.InputHubMessageFilterSystem.ObservingNPCInstanceID = ObservingNPCInstanceID
      end
      local bCanExposeMonster = false
      if self.CurrentInputState == UE.ESPInputStateGroup.Focus and nil ~= self.CurrentObservingNPCId and self.CurrentObservingNPCId > 0 then
        bCanExposeMonster = FocusSubModule:CheckCanExposeMonster()
        self.InputHubMessageFilterSystem.bCanExposeMonster = bCanExposeMonster
      end
      local bIsGetInfo, VecInfoLocation, AdsorbTargetType = FocusSubModule:GetAdsorbInfo()
      if bIsGetInfo and nil ~= VecInfoLocation and 0 ~= AdsorbTargetType then
        self.InputHubMessageFilterSystem.ObservingFuncNPCLocation = _SP.TypeConversion.toUEVector(VecInfoLocation)
      end
    end
  end
end

function s_Common_InputSystem:ConvertWorldStateToInputState(WorldState)
  if WorldState == UE.EWorldState.EWS_Normal then
    return UE.ESPInputStateGroup.BigWorld
  elseif WorldState == UE.EWorldState.EWS_Fight or WorldState == UE.EWorldState.EWS_PostFight or WorldState == UE.EWorldState.EWS_PreFight then
    return UE.ESPInputStateGroup.Fighting
  elseif WorldState == UE.EWorldState.EWS_Focus then
    return UE.ESPInputStateGroup.Focus
  elseif WorldState == UE.EWorldState.EWS_LittleGame then
    return UE.ESPInputStateGroup.LittleGame
  elseif WorldState == UE.EWorldState.EWS_UISystem then
    return UE.ESPInputStateGroup.UISystem
  elseif WorldState == UE.EWorldState.EWS_Dialogue then
    return UE.ESPInputStateGroup.DramaState
  elseif WorldState == UE.EWorldState.EWS_Die then
    return UE.ESPInputStateGroup.Die
  elseif WorldState == UE.EWorldState.EWS_Interactive then
    return UE.ESPInputStateGroup.NPCInteractive
  end
  return UE.ESPInputStateGroup.NONE
end

function s_Common_InputSystem:UpdateInputSystemConfigTable(...)
  self.InputSystemConfigTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_InputConfigInfoTable)
  if not self.InputSystemConfigTable then
    _SP.Logger.LogCfgError("C_InputConfigInfoTable", nil, nil, "InputHubSystem UpdateInputSystemConfigTable Error !")
    return false
  end
  self.GamepadInputConfigTable_One = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GamepadInputConfigTable_1)
  if not self.GamepadInputConfigTable_One then
    _SP.Logger.LogCfgError("C_GamepadInputConfigTable_1", nil, nil, "InputHubSystem UpdateGamepadInputSystemConfigTable Error !")
    return false
  end
  self.GamepadInputConfigTable_Two = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GamepadInputConfigTable_2)
  if not self.GamepadInputConfigTable_Two then
    _SP.Logger.LogCfgError("C_GamepadInputConfigTable_2", nil, nil, "InputHubSystem UpdateGamepadInputSystemConfigTable Error !")
    return false
  end
  self.LuaSysLogicKeyConfigTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_LuaSysRegistLogicKeyTable)
  if not self.LuaSysLogicKeyConfigTable then
    _SP.Logger.LogCfgError("C_LuaSysRegistLogicKeyTable", nil, nil, "InputHubSystem LuaSysLogicKeyConfigTable Error !")
    return false
  end
  self.PlayControlInputConfigTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_PlayControlKeyBindsTable)
  if not self.PlayControlInputConfigTable then
    _SP.Logger.LogCfgError("C_PlayControlKeyBindsTable", nil, nil, "InputHubSystem PlayControlInputConfigTable Error !")
    return false
  end
  self:RebuildInputActionNonNativeIndex()
  self:RebuildActionNameToLogicKeyIndex()
  if self.CurrentGamepadInputConfigTable ~= nil then
    self:RebuildCurrentGamepadKeyIndex()
  end
end

function s_Common_InputSystem:RebuildInputActionNonNativeIndex()
  self.InputActionNonNativeRowsByAction = {}
  local logicKeyByActionAndState = {}
  if not self.InputSystemConfigTable then
    return
  end
  for _, value in pairs(self.InputSystemConfigTable) do
    if 0 == value.bIsNativeInput then
      local action = value.InputAction
      local list = self.InputActionNonNativeRowsByAction[action]
      if not list then
        list = {}
        self.InputActionNonNativeRowsByAction[action] = list
      end
      for _, inputState in ipairs(self:ResolveInputStates(value.InputState)) do
        local stateKey = tostring(action) .. "|" .. tostring(inputState)
        local existingLogicKey = logicKeyByActionAndState[stateKey]
        local bConflict = nil ~= existingLogicKey and existingLogicKey ~= value.InputLogicKey
        if bConflict then
          _SP.Logger.LogCfgError("C_InputConfigInfoTable", nil, nil, "Conflicting InputAction LogicKey state=%s action=%s; binding skipped", tostring(inputState), tostring(action))
        else
          logicKeyByActionAndState[stateKey] = value.InputLogicKey
          table.insert(list, {
            InputState = inputState,
            InputLogicKey = value.InputLogicKey
          })
        end
      end
    end
  end
end

function s_Common_InputSystem:RebuildActionNameToLogicKeyIndex()
  self.ActionNameToLogicKeyMap = {}
  self.ActionNameToLogicKeyByInputStateMap = {}
  if not self.InputSystemConfigTable then
    return
  end
  local DataEnumTypeConfig = _SP.DataManager.DataEnumTypeConfig
  local InputActionEnum = DataEnumTypeConfig and DataEnumTypeConfig.InputAction
  if not InputActionEnum then
    _SP.Logger.LogError("InputHubSystem RebuildActionNameToLogicKeyIndex: InputAction enum not found")
    return
  end
  local inputActionValueToName = {}
  for name, value in pairs(InputActionEnum) do
    if type(value) == "number" then
      inputActionValueToName[value] = name
    end
  end
  for _, row in pairs(self.InputSystemConfigTable) do
    if row.InputAction and row.InputLogicKey then
      local actionName = inputActionValueToName[row.InputAction]
      if actionName then
        if not self.ActionNameToLogicKeyMap[actionName] then
          self.ActionNameToLogicKeyMap[actionName] = row.InputLogicKey
        end
        for _, inputState in ipairs(self:ResolveInputStates(row.InputState)) do
          local stateMap = self.ActionNameToLogicKeyByInputStateMap[inputState]
          if not stateMap then
            stateMap = {}
            self.ActionNameToLogicKeyByInputStateMap[inputState] = stateMap
          end
          if nil == stateMap[actionName] then
            stateMap[actionName] = row.InputLogicKey
          elseif stateMap[actionName] ~= row.InputLogicKey then
            _SP.Logger.LogCfgError("C_InputConfigInfoTable", nil, nil, "Conflicting InputAction mapping state=%s action=%s; first LogicKey is kept", tostring(inputState), tostring(actionName))
          end
        end
      end
    end
  end
end

function s_Common_InputSystem:GetInputActionBindingRows(InputActionName)
  local Result = {}
  if not InputActionName or "" == InputActionName or not self.ActionNameToLogicKeyByInputStateMap then
    return Result
  end
  for InputState, StateMap in pairs(self.ActionNameToLogicKeyByInputStateMap) do
    local LogicKey = StateMap[InputActionName]
    if nil ~= LogicKey then
      Result[#Result + 1] = {InputState = InputState, LogicKey = LogicKey}
    end
  end
  return Result
end

function s_Common_InputSystem:RebuildCurrentGamepadKeyIndex()
  self.CurrentGamepadKeyMapByStateAndLogicKey = {}
  if not self.CurrentGamepadInputConfigTable then
    return
  end
  for _, row in ipairs(self:BuildExpandedGamepadConfigRows()) do
    if row.InputStateGroup and row.LogicKey and row.GamepadKey then
      local gamepadKey = tostring(row.GamepadKey)
      if "" ~= gamepadKey and "None" ~= gamepadKey then
        local stateMap = self.CurrentGamepadKeyMapByStateAndLogicKey[row.InputStateGroup]
        if not stateMap then
          stateMap = {}
          self.CurrentGamepadKeyMapByStateAndLogicKey[row.InputStateGroup] = stateMap
        end
        if not stateMap[row.LogicKey] then
          stateMap[row.LogicKey] = gamepadKey
        end
      end
    end
  end
end

function s_Common_InputSystem:GetGamepadMappingKeyFromConfig(PlayerMappingName, InputState)
  if nil == PlayerMappingName or nil == InputState then
    return ""
  end
  local logicKeyEnum
  local stateActionMap = self.ActionNameToLogicKeyByInputStateMap and self.ActionNameToLogicKeyByInputStateMap[InputState]
  if stateActionMap then
    logicKeyEnum = stateActionMap[PlayerMappingName]
  end
  if nil == logicKeyEnum and self.ActionNameToLogicKeyMap then
    logicKeyEnum = self.ActionNameToLogicKeyMap[PlayerMappingName]
  end
  if nil == logicKeyEnum then
    local inputLogicKeyEnum = _SP.DataManager.DataEnumTypeConfig.InputLogicKey
    if inputLogicKeyEnum then
      logicKeyEnum = inputLogicKeyEnum[PlayerMappingName]
    end
  end
  if nil == logicKeyEnum then
    return ""
  end
  if nil == self.CurrentGamepadKeyMapByStateAndLogicKey then
    self:RebuildCurrentGamepadKeyIndex()
  end
  local stateKeyMap = self.CurrentGamepadKeyMapByStateAndLogicKey and self.CurrentGamepadKeyMapByStateAndLogicKey[InputState]
  if stateKeyMap and stateKeyMap[logicKeyEnum] then
    return stateKeyMap[logicKeyEnum]
  end
  return ""
end

function s_Common_InputSystem:GetCurrentInputState()
  return self.CurrentInputState
end

function s_Common_InputSystem:IsRegisterInfoDuplicate(IN_InputActionEnumType, IN_InputState, IN_LogicKey, IN_bIsPress, IN_luaObject)
  for _, v in pairs(self.AllRegisterInfoMap) do
    if v and v.InputActionEnumType == IN_InputActionEnumType and v.InputStateEnumType == IN_InputState and v.LogicKeyValue == IN_LogicKey and v.bIsPress == IN_bIsPress and v.luaObject == IN_luaObject then
      return true
    end
  end
  return false
end

function s_Common_InputSystem:BindInputStateAndInputActionForOtherSystem(InputActionEnumType, bIsPress, luaObject, Callback)
  self:BindInputActionForOtherSystem(InputActionEnumType, bIsPress, luaObject, Callback)
end

function s_Common_InputSystem:UnBindInputStateAndInputActionForOtherSystem(InputActionEnumType, bIsPress, luaObject)
  self:UnBindInputActionForOtherSystem(InputActionEnumType, bIsPress, luaObject)
end

function s_Common_InputSystem:IsInputBindingInfoEnabled(BindingInfo)
  local InputState = BindingInfo.InputState
  local AllowedLogicKeys = self.AllowedLogicKeyBindingsByState[InputState]
  if self.DisabledInputBindingStates[InputState] and (nil == AllowedLogicKeys or not AllowedLogicKeys[BindingInfo.LogicKey]) then
    return false
  end
  local DisabledLogicKeys = self.DisabledLogicKeyBindingsByState[InputState]
  if DisabledLogicKeys and DisabledLogicKeys[BindingInfo.LogicKey] then
    return false
  end
  if nil ~= BindingInfo.InputAction then
    local DisabledInputActions = self.DisabledInputActionBindingsByState[InputState]
    if DisabledInputActions and DisabledInputActions[BindingInfo.InputAction] then
      return false
    end
  end
  return true
end

function s_Common_InputSystem:ApplyInputBindingHandleEnableState(BindingInfo)
  if self.InputHubMessageFilterSystem == nil or nil == BindingInfo or nil == BindingInfo.Handle then
    return false
  end
  local bHandleEnable = self:IsInputBindingInfoEnabled(BindingInfo)
  return self.InputHubMessageFilterSystem:SetLuaBindingHandleEnable(bHandleEnable, BindingInfo.Handle)
end

function s_Common_InputSystem:RefreshAllInputBindingHandleEnableState()
  if self.InputHubMessageFilterSystem == nil then
    local GameSystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
    if nil ~= GameSystemManager then
      self.InputHubMessageFilterSystem = GameSystemManager:GetGameSystem(UE.UInputHubMessageFilterSystem.StaticClass())
    end
  end
  if self.InputHubMessageFilterSystem == nil then
    return
  end
  for _, BindingInfo in pairs(self.HandleToBindCallbackFuncMap) do
    self:ApplyInputBindingHandleEnableState(BindingInfo)
  end
end

function s_Common_InputSystem:SetAllInputBindingEnableAtState(bEnable, InputState)
  if type(bEnable) ~= "boolean" then
    _SP.Logger.LogError("SetAllInputBindingEnableAtState: bEnable must be boolean, value = %s", tostring(bEnable))
    return false
  end
  if type(InputState) ~= "number" or InputState <= 0 or not _SP.DataManager:IsValidEnumValue(_SP.DataManager.DataEnumTypeConfig.InputState, InputState) then
    _SP.Logger.LogError("SetAllInputBindingEnableAtState: invalid InputState = %s", tostring(InputState))
    return false
  end
  local bTargetDisabled = not bEnable
  local bCurrentDisabled = self.DisabledInputBindingStates[InputState] == true
  if bCurrentDisabled == bTargetDisabled then
    return true
  end
  self.DisabledInputBindingStates[InputState] = bTargetDisabled and true or nil
  self:RefreshAllInputBindingHandleEnableState()
  return true
end

function s_Common_InputSystem:SetLogicKeyBindingEnableAtState(bEnable, InputState, LogicKey)
  if type(bEnable) ~= "boolean" then
    _SP.Logger.LogError("SetLogicKeyBindingEnableAtState: bEnable must be boolean, value = %s", tostring(bEnable))
    return false
  end
  if type(InputState) ~= "number" or InputState <= 0 or not _SP.DataManager:IsValidEnumValue(_SP.DataManager.DataEnumTypeConfig.InputState, InputState) then
    _SP.Logger.LogError("SetLogicKeyBindingEnableAtState: invalid InputState = %s", tostring(InputState))
    return false
  end
  if type(LogicKey) ~= "number" or LogicKey <= 0 or not _SP.DataManager:IsValidEnumValue(_SP.DataManager.DataEnumTypeConfig.InputLogicKey, LogicKey) then
    _SP.Logger.LogError("SetLogicKeyBindingEnableAtState: invalid LogicKey = %s", tostring(LogicKey))
    return false
  end
  local DisabledLogicKeys = self.DisabledLogicKeyBindingsByState[InputState]
  local bTargetDisabled = not bEnable
  local bCurrentDisabled = nil ~= DisabledLogicKeys and true == DisabledLogicKeys[LogicKey]
  if bCurrentDisabled == bTargetDisabled then
    return true
  end
  if bEnable then
    DisabledLogicKeys[LogicKey] = nil
    if nil == next(DisabledLogicKeys) then
      self.DisabledLogicKeyBindingsByState[InputState] = nil
    end
  else
    if nil == DisabledLogicKeys then
      DisabledLogicKeys = {}
      self.DisabledLogicKeyBindingsByState[InputState] = DisabledLogicKeys
    end
    DisabledLogicKeys[LogicKey] = true
  end
  self:RefreshAllInputBindingHandleEnableState()
  return true
end

function s_Common_InputSystem:SetLogicKeyBindingWhitelistAtState(bEnable, InputState, LogicKey)
  if type(bEnable) ~= "boolean" then
    _SP.Logger.LogError("SetLogicKeyBindingWhitelistAtState: bEnable must be boolean, value = %s", tostring(bEnable))
    return false
  end
  if type(InputState) ~= "number" or InputState <= 0 or not _SP.DataManager:IsValidEnumValue(_SP.DataManager.DataEnumTypeConfig.InputState, InputState) then
    _SP.Logger.LogError("SetLogicKeyBindingWhitelistAtState: invalid InputState = %s", tostring(InputState))
    return false
  end
  if type(LogicKey) ~= "number" or LogicKey <= 0 or not _SP.DataManager:IsValidEnumValue(_SP.DataManager.DataEnumTypeConfig.InputLogicKey, LogicKey) then
    _SP.Logger.LogError("SetLogicKeyBindingWhitelistAtState: invalid LogicKey = %s", tostring(LogicKey))
    return false
  end
  local AllowedLogicKeys = self.AllowedLogicKeyBindingsByState[InputState]
  local bCurrentAllowed = nil ~= AllowedLogicKeys and true == AllowedLogicKeys[LogicKey]
  if bCurrentAllowed == bEnable then
    return true
  end
  if bEnable then
    if nil == AllowedLogicKeys then
      AllowedLogicKeys = {}
      self.AllowedLogicKeyBindingsByState[InputState] = AllowedLogicKeys
    end
    AllowedLogicKeys[LogicKey] = true
  else
    AllowedLogicKeys[LogicKey] = nil
    if nil == next(AllowedLogicKeys) then
      self.AllowedLogicKeyBindingsByState[InputState] = nil
    end
  end
  self:RefreshAllInputBindingHandleEnableState()
  return true
end

function s_Common_InputSystem:SetInputActionBindingEnableAtState(bEnable, InputState, InputAction)
  if type(bEnable) ~= "boolean" then
    _SP.Logger.LogError("SetInputActionBindingEnableAtState: bEnable must be boolean, value = %s", tostring(bEnable))
    return false
  end
  if type(InputState) ~= "number" or InputState <= 0 or not _SP.DataManager:IsValidEnumValue(_SP.DataManager.DataEnumTypeConfig.InputState, InputState) then
    _SP.Logger.LogError("SetInputActionBindingEnableAtState: invalid InputState = %s", tostring(InputState))
    return false
  end
  if type(InputAction) ~= "number" or InputAction <= 0 or not _SP.DataManager:IsValidEnumValue(_SP.DataManager.DataEnumTypeConfig.InputAction, InputAction) then
    _SP.Logger.LogError("SetInputActionBindingEnableAtState: invalid InputAction = %s", tostring(InputAction))
    return false
  end
  local DisabledInputActions = self.DisabledInputActionBindingsByState[InputState]
  local bTargetDisabled = not bEnable
  local bCurrentDisabled = nil ~= DisabledInputActions and true == DisabledInputActions[InputAction]
  if bCurrentDisabled == bTargetDisabled then
    return true
  end
  if bEnable then
    DisabledInputActions[InputAction] = nil
    if nil == next(DisabledInputActions) then
      self.DisabledInputActionBindingsByState[InputState] = nil
    end
  else
    if nil == DisabledInputActions then
      DisabledInputActions = {}
      self.DisabledInputActionBindingsByState[InputState] = DisabledInputActions
    end
    DisabledInputActions[InputAction] = true
  end
  self:RefreshAllInputBindingHandleEnableState()
  return true
end

function s_Common_InputSystem:BindInputActionForOtherSystem(IN_InputActionEnumType, IN_bIsPress, IN_luaObject, IN_Callback)
  local newNodes = self:BuildRegisterInfo(IN_InputActionEnumType, IN_bIsPress, IN_luaObject, IN_Callback)
  self.InputHubMessageFilterSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UInputHubMessageFilterSystem.StaticClass())
  if self.InputHubMessageFilterSystem ~= nil then
    for _, value in ipairs(newNodes) do
      local TriggerType = UE.ESPInputTriggerType.Pressed
      if false == IN_bIsPress then
        TriggerType = UE.ESPInputTriggerType.Released
      end
      local RegisteredBindingHandle = self.InputHubMessageFilterSystem:BindStateGroupInputActionForLua(value.InputStateEnumType, value.LogicKeyValue, TriggerType)
      if RegisteredBindingHandle > 0 then
        local t = {
          Handle = RegisteredBindingHandle,
          LogicKey = value.LogicKeyValue,
          RegisterObj = IN_luaObject,
          CallbackFunc = IN_Callback,
          InputAction = IN_InputActionEnumType,
          bIsPress = IN_bIsPress,
          InputState = value.InputStateEnumType
        }
        table.insert(self.HandleToBindCallbackFuncMap, t)
        self:ApplyInputBindingHandleEnableState(t)
      else
        _SP.Logger.Log("BindInputActionForOtherSystem ERROR! " .. tostring(IN_InputActionEnumType) .. " IN_LogicKey " .. tostring(value.LogicKeyValue) .. " bIsPress " .. tostring(IN_bIsPress))
      end
    end
  end
end

function s_Common_InputSystem:IsLuaLogicKeyAllowedAtState(inputState, logicKey)
  for _, value in pairs(self.LuaSysLogicKeyConfigTable or {}) do
    if value.InputLogicKey == logicKey then
      for _, configuredState in ipairs(self:ResolveInputStates(value.InputState)) do
        if configuredState == inputState then
          return true
        end
      end
    end
  end
  return false
end

function s_Common_InputSystem:BindLogicKeyClickEvent(IN_InputState, IN_LogicKey, IN_TriggerType, IN_luaObject, IN_Callback)
  local bAllowRegister = self:IsLuaLogicKeyAllowedAtState(IN_InputState, IN_LogicKey)
  self.InputHubMessageFilterSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UInputHubMessageFilterSystem.StaticClass())
  if self.InputHubMessageFilterSystem ~= nil and bAllowRegister then
    local TriggerType = IN_TriggerType
    local RegisteredBindingHandle = self.InputHubMessageFilterSystem:BindLogicKeyForLua(IN_InputState, IN_LogicKey, TriggerType)
    if RegisteredBindingHandle > 0 then
      local BindingInfo = {
        Handle = RegisteredBindingHandle,
        LogicKey = IN_LogicKey,
        RegisterObj = IN_luaObject,
        CallbackFunc = IN_Callback,
        InputState = IN_InputState
      }
      table.insert(self.HandleToBindCallbackFuncMap, BindingInfo)
      self:ApplyInputBindingHandleEnableState(BindingInfo)
      return RegisteredBindingHandle
    else
      _SP.Logger.Log("BindLogicKeyClickEvent ERROR! " .. tostring(IN_InputState) .. " IN_LogicKey " .. tostring(IN_LogicKey) .. " bIsPress " .. tostring(IN_TriggerType))
    end
  end
  return 0
end

function s_Common_InputSystem:BindLogicKeyAxisValueEvent(IN_InputState, IN_LogicKey, IN_luaObject, IN_Callback)
  local bAllowRegister = self:IsLuaLogicKeyAllowedAtState(IN_InputState, IN_LogicKey)
  self.InputHubMessageFilterSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UInputHubMessageFilterSystem.StaticClass())
  if self.InputHubMessageFilterSystem ~= nil and bAllowRegister then
    local TriggerType = UE.ESPInputTriggerType.Hold
    local RegisteredBindingHandle = self.InputHubMessageFilterSystem:BindLogicKeyForLua(IN_InputState, IN_LogicKey, TriggerType)
    if RegisteredBindingHandle > 0 then
      local BindingInfo = {
        Handle = RegisteredBindingHandle,
        LogicKey = IN_LogicKey,
        RegisterObj = IN_luaObject,
        CallbackFunc = IN_Callback,
        InputState = IN_InputState
      }
      table.insert(self.HandleToBindCallbackFuncMap, BindingInfo)
      self:ApplyInputBindingHandleEnableState(BindingInfo)
      _SP.Logger.Log("BindLogicKeyAxisValueEvent ! " .. tostring(IN_InputState) .. " IN_LogicKey " .. tostring(IN_LogicKey) .. " Handle " .. tostring(RegisteredBindingHandle))
      return RegisteredBindingHandle
    else
      _SP.Logger.Log("BindLogicKeyAxisValueEvent ERROR! " .. tostring(IN_InputState) .. " IN_LogicKey " .. tostring(IN_LogicKey))
    end
  end
  return 0
end

function s_Common_InputSystem:UnBindLogicKeyEvent(Handle)
  if self.InputHubMessageFilterSystem == nil then
    self.InputHubMessageFilterSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UInputHubMessageFilterSystem.StaticClass())
  end
  if self.InputHubMessageFilterSystem then
    self.InputHubMessageFilterSystem:UnBindLogicKeyForLua(Handle)
  end
  for Key, value in pairs(self.HandleToBindCallbackFuncMap) do
    if Handle == value.Handle then
      self.HandleToBindCallbackFuncMap[Key] = nil
      break
    end
  end
end

function s_Common_InputSystem:UnBindInputActionForOtherSystem(IN_InputActionEnumType, IN_bIsPress, IN_luaObject)
  for key, value in pairs(self.AllRegisterInfoMap) do
    if value.InputActionEnumType == IN_InputActionEnumType and IN_luaObject == value.luaObject and IN_bIsPress == value.bIsPress then
      self.AllRegisterInfoMap[key] = nil
    end
  end
  for Key, value in pairs(self.HandleToBindCallbackFuncMap) do
    if IN_InputActionEnumType == value.InputAction and IN_bIsPress == value.bIsPress and IN_luaObject == value.RegisterObj then
      self:UnBindLogicKeyEvent(value.Handle)
      self.HandleToBindCallbackFuncMap[Key] = nil
    end
  end
end

function s_Common_InputSystem:BuildRegisterInfo(IN_InputActionEnumType, IN_bIsPress, IN_luaObject, IN_Callback)
  local newNodes = {}
  if not self.InputActionNonNativeRowsByAction then
    self:RebuildInputActionNonNativeIndex()
  end
  local rows = self.InputActionNonNativeRowsByAction[IN_InputActionEnumType]
  if not rows then
    return newNodes
  end
  for _, row in ipairs(rows) do
    if not self:IsRegisterInfoDuplicate(IN_InputActionEnumType, row.InputState, row.InputLogicKey, IN_bIsPress, IN_luaObject) then
      local registerInfoNode = {
        InputStateEnumType = row.InputState,
        InputActionEnumType = IN_InputActionEnumType,
        LogicKeyValue = row.InputLogicKey,
        bIsPress = IN_bIsPress,
        luaObject = IN_luaObject,
        Callback = IN_Callback
      }
      table.insert(self.AllRegisterInfoMap, registerInfoNode)
      table.insert(newNodes, registerInfoNode)
    end
  end
  return newNodes
end

function s_Common_InputSystem:OnSPInputHubMessageCallbackFunc()
  if self.InputHubMessageFilterSystem ~= nil and self.InputHubMessageFilterSystem.BindingHandleStateForLuaQueryMap:Num() > 0 then
    local QUeryMap = self.InputHubMessageFilterSystem.BindingHandleStateForLuaQueryMap:ToTable()
    for handle, State in pairs(QUeryMap) do
      if true == State then
        for _, v in pairs(self.HandleToBindCallbackFuncMap) do
          if v.Handle == handle and v.InputState == self.CurrentInputState then
            if self:IsInputBindingInfoEnabled(v) then
              v.CallbackFunc(v.RegisterObj)
            end
            self.InputHubMessageFilterSystem:ConsumeActivatedBindingHandle(handle)
          end
        end
      end
    end
  end
end

function s_Common_InputSystem:OnSPInputHuAxisValueMessageCallbackFunc()
  if self.InputHubMessageFilterSystem then
    local QUeryMap = self.InputHubMessageFilterSystem.BindingHandleAxisValueForLuaQueryMap:ToTable()
    for handle, KeyValue in pairs(QUeryMap) do
      if nil ~= KeyValue then
        for _, v in pairs(self.HandleToBindCallbackFuncMap) do
          if v.Handle == handle and v.InputState == self.CurrentInputState then
            if self:IsInputBindingInfoEnabled(v) then
              v.CallbackFunc(v.RegisterObj, v.LogicKey, KeyValue)
            end
            self.InputHubMessageFilterSystem:ConsumeActivatedBindingHandle(handle)
          end
        end
      end
    end
  end
end

function s_Common_InputSystem:GetMouseInputStateInfo()
  self.CPPInputHubSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPInputHubSystem.StaticClass())
  if self.CPPInputHubSystem ~= nil then
    return self.CPPInputHubSystem:GetCurrentMouseStateInfo()
  end
end

function s_Common_InputSystem:GetActivePointInScreenSpace()
  self.CPPInputHubSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPInputHubSystem.StaticClass())
  if self.CPPInputHubSystem ~= nil then
    return self.CPPInputHubSystem:GetActivePointInScreenSpace()
  end
end

function s_Common_InputSystem:ResetMousePositionToCenter()
  self.CPPInputHubSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPInputHubSystem.StaticClass())
  if self.CPPInputHubSystem ~= nil then
    self.CPPInputHubSystem:ResetMousePositionToCenter()
  end
end

function s_Common_InputSystem:SetPlayControlKeyEnableAtStateToCPP(bEnable, InputStateForPlayControlEnum, LogicKeyEnum)
  if self.InputHubMessageFilterSystem then
    self.InputHubMessageFilterSystem:SetPlayControlKeyEnableAtStateFromLua(bEnable, InputStateForPlayControlEnum, LogicKeyEnum)
  end
end

function s_Common_InputSystem:FreezePlayControlState(InputStateForPlayControlEnum)
  if self.InputHubMessageFilterSystem then
    self.InputHubMessageFilterSystem:FreezePlayControlStateFromLua(InputStateForPlayControlEnum)
  end
end

function s_Common_InputSystem:ResetPlayControlKeyConfig()
  self:SendPlayControlConfigToCPP()
end

function s_Common_InputSystem:ResetPlayControlKeyConfigWithInputState(InputStateForPlayControlEnum)
  self.InputHubMessageFilterSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UInputHubMessageFilterSystem.StaticClass())
  if self.InputHubMessageFilterSystem ~= nil then
    local PlayControlKeyList = UE.TArray(UE.FPlayControlKeyMappingConfig)
    for _, value in pairs(self.PlayControlInputConfigTable) do
      if nil ~= value.InputLogicKey then
        for _, inputState in ipairs(self:ResolvePlayControlStates(value.InputStateForPlayControl)) do
          if InputStateForPlayControlEnum == inputState then
            local Iter = UE.FPlayControlKeyMappingConfig()
            Iter.InputStateForPlayControl = inputState
            Iter.LogicKey = value.InputLogicKey
            PlayControlKeyList:Add(Iter)
          end
        end
      end
    end
    self.InputHubMessageFilterSystem:ResetPlayControlKeyConfigWithInputStateFromLua(InputStateForPlayControlEnum, PlayControlKeyList)
  end
end

function s_Common_InputSystem:SimulateMoveInput(X, Y, bIsOverride)
  if self.CPPInputHubSystem == nil then
    self.CPPInputHubSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPInputHubSystem.StaticClass())
  end
  if self.CPPInputHubSystem then
    self.CPPInputHubSystem:SimulateMoveInput_CPP(X, Y, bIsOverride)
  end
end

function s_Common_InputSystem:SimulateLookInput(PitchInput, YawInput, bIsOverride)
  if self.CPPInputHubSystem == nil then
    self.CPPInputHubSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPInputHubSystem.StaticClass())
  end
  if self.CPPInputHubSystem then
    self.CPPInputHubSystem:SimulateLookInput_CPP(PitchInput, YawInput, bIsOverride)
  end
end

function s_Common_InputSystem:SimulateLogicKeyInput(LogicKey, X, Y, bIsOverride, TriggerType)
  if self.CPPInputHubSystem == nil then
    self.CPPInputHubSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPInputHubSystem.StaticClass())
  end
  if self.CPPInputHubSystem then
    local triggerType = TriggerType or UE.ESPInputTriggerType.Pressed
    self.CPPInputHubSystem:SimulateLogicKeyInput(LogicKey, X, Y, bIsOverride, triggerType)
  end
end

function s_Common_InputSystem:SetForbidPlayerLookInput(bIsForbid)
  if self.CPPInputHubSystem == nil then
    self.CPPInputHubSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPInputHubSystem.StaticClass())
  end
  if self.CPPInputHubSystem then
    self.CPPInputHubSystem:SetForbidPlayerLookInput(bIsForbid)
  end
end

function s_Common_InputSystem:SetInputAssistEnable(bEnable)
  if self.CPPInputHubSystem == nil then
    self.CPPInputHubSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPInputHubSystem.StaticClass())
  end
  if self.CPPInputHubSystem == nil then
    return false
  end
  self.CPPInputHubSystem:SetInputAssistEnable(true == bEnable)
  return true
end

function s_Common_InputSystem:GetInputAssistEnable()
  if self.CPPInputHubSystem == nil then
    self.CPPInputHubSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPInputHubSystem.StaticClass())
  end
  if self.CPPInputHubSystem == nil then
    return false
  end
  return self.CPPInputHubSystem:GetInputAssistEnable()
end

function s_Common_InputSystem:SetGameplaySensitivity(GameplayName, AxisScale, bRightStick)
  if self.CPPInputHubSystem == nil then
    self.CPPInputHubSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPInputHubSystem.StaticClass())
  end
  if self.CPPInputHubSystem == nil or nil == AxisScale then
    return false
  end
  return self.CPPInputHubSystem:SetGameplaySensitivity(GameplayName, AxisScale, false ~= bRightStick)
end

function s_Common_InputSystem:SetGameplaySensitivityUniform(GameplayName, Scalar, bRightStick)
  if self.CPPInputHubSystem == nil then
    self.CPPInputHubSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPInputHubSystem.StaticClass())
  end
  if self.CPPInputHubSystem == nil then
    return false
  end
  return self.CPPInputHubSystem:SetGameplaySensitivityUniform(GameplayName, Scalar, false ~= bRightStick)
end

function s_Common_InputSystem:ResetGameplaySensitivity(GameplayName, bRightStick)
  if self.CPPInputHubSystem == nil then
    self.CPPInputHubSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPInputHubSystem.StaticClass())
  end
  if self.CPPInputHubSystem == nil then
    return false
  end
  return self.CPPInputHubSystem:ResetGameplaySensitivity(GameplayName, false ~= bRightStick)
end

function s_Common_InputSystem:GetGameplaySensitivity(GameplayName, bRightStick)
  if self.CPPInputHubSystem == nil then
    self.CPPInputHubSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPInputHubSystem.StaticClass())
  end
  if self.CPPInputHubSystem == nil then
    return UE.FVector2D(1.0, 1.0)
  end
  return self.CPPInputHubSystem:GetGameplaySensitivity(GameplayName, false ~= bRightStick)
end

function s_Common_InputSystem:HasGameplaySensitivity(GameplayName, bRightStick)
  if self.CPPInputHubSystem == nil then
    self.CPPInputHubSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPInputHubSystem.StaticClass())
  end
  return self.CPPInputHubSystem ~= nil and self.CPPInputHubSystem:HasGameplaySensitivity(GameplayName, false ~= bRightStick)
end

function s_Common_InputSystem:CalculateFinalGameplaySensitivity(bRightStick)
  if self.CPPInputHubSystem == nil then
    self.CPPInputHubSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPInputHubSystem.StaticClass())
  end
  if self.CPPInputHubSystem == nil then
    return UE.FVector2D(1.0, 1.0)
  end
  return self.CPPInputHubSystem:CalculateFinalGameplaySensitivity(false ~= bRightStick)
end

function s_Common_InputSystem:GetGameplaySensitivityDebugInfo()
  if self.CPPInputHubSystem == nil then
    self.CPPInputHubSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPInputHubSystem.StaticClass())
  end
  if self.CPPInputHubSystem == nil then
    return "GameplaySensitivity: <InputHubSystem nil>"
  end
  return self.CPPInputHubSystem:GetGameplaySensitivityDebugInfo()
end

function s_Common_InputSystem:SetViewportCaptureMouseMode(bCaptureMouse)
end

local AFK_THRESHOLD_SECONDS = 180
local AFK_CHECK_INTERVAL = 5
local AFK_POSITION_TOLERANCE_SQ = 100
local AFK_VALID_SERVER_TIME_MIN_SECONDS = 1600000000
local AFK_VALID_SERVER_TIME_MAX_SECONDS = 4102444800

local function GetValidAFKServerTimeSeconds()
  if _SP.NetWork == nil or not _SP.NetWork:IsNetMode() then
    return nil
  end
  if nil == _SP.GameTimeClockSystem then
    return nil
  end
  local server_time = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  if nil == server_time then
    return nil
  end
  if server_time < AFK_VALID_SERVER_TIME_MIN_SECONDS or server_time > AFK_VALID_SERVER_TIME_MAX_SECONDS then
    return nil
  end
  return server_time
end

function s_Common_InputSystem:AFKDetection_RegisterHeartbeatSyncCallback()
  if self.AFKHeartbeatSyncBindID ~= nil then
    return true
  end
  local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if nil == WorldRegionModule then
    return false
  end
  self.AFKHeartbeatSyncBindID = WorldRegionModule:RegisterCharacterTransformUpdate(self, self.AFKDetection_OnFirstHeartbeatSyncPosition)
  if self.AFKHeartbeatSyncBindID == nil or self.AFKHeartbeatSyncBindID < 0 then
    self.AFKHeartbeatSyncBindID = nil
    return false
  end
  return true
end

function s_Common_InputSystem:AFKDetection_UnregisterHeartbeatSyncCallback()
  if self.AFKHeartbeatSyncBindID == nil then
    return
  end
  local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if nil ~= WorldRegionModule then
    WorldRegionModule:UnregisterCharacterTransformUpdate(self.AFKHeartbeatSyncBindID)
  end
  self.AFKHeartbeatSyncBindID = nil
end

function s_Common_InputSystem:AFKDetection_OnFirstHeartbeatSyncPosition()
  if not self.bAFKDetectionEnabled or not self.bAFKWaitForHeartbeatAfterLevelSwitch then
    return
  end
  self.bAFKWaitForHeartbeatAfterLevelSwitch = false
  self:AFKDetection_UnregisterHeartbeatSyncCallback()
  _SP.Logger.Log("AFK first heartbeat sync position observed: reset cooldown")
  self:AFKDetection_ResetCooldownIfServerTimeReady()
end

function s_Common_InputSystem:AFKDetection_ResetCooldownIfServerTimeReady(server_time)
  if not self.AFKNeedResetCooldownAfterLevelSwitch then
    return false
  end
  if self.bAFKWaitForHeartbeatAfterLevelSwitch then
    return false
  end
  if nil == server_time then
    server_time = GetValidAFKServerTimeSeconds()
  end
  if nil == server_time then
    _SP.Logger.Log("AFK reset cooldown pending: server time invalid")
    return false
  end
  _SP.Logger.Log(string.format("AFK reset cooldown applied: serverTime=%s oldEndTimestamp=%s", tostring(server_time), tostring(self.AFKEndTimestamp)))
  self.AFKEndTimestamp = server_time
  self.AFKNeedResetCooldownAfterLevelSwitch = false
  self.AFKCheckTimer = 0
  return true
end

function s_Common_InputSystem:AFKDetection_Tick(DeltaTime)
  if not self.bAFKDetectionEnabled then
    return
  end
  local server_time = GetValidAFKServerTimeSeconds()
  if nil == server_time then
    return
  end
  if self.AFKNeedResetCooldownAfterLevelSwitch then
    if self.bAFKWaitForHeartbeatAfterLevelSwitch then
      self:AFKDetection_RegisterHeartbeatSyncCallback()
      return
    end
    _SP.Logger.Log(string.format("AFK Tick sees pending cooldown reset: serverTime=%s AFKEndTimestamp=%s", tostring(server_time), tostring(self.AFKEndTimestamp)))
    if self:AFKDetection_ResetCooldownIfServerTimeReady(server_time) then
      return
    end
  end
  self.AFKCheckTimer = self.AFKCheckTimer + DeltaTime
  if self.AFKCheckTimer < AFK_CHECK_INTERVAL then
    return
  end
  self.AFKCheckTimer = 0
  if nil == self.InputHubMessageFilterSystem then
    return
  end
  local timeSinceInput = self.InputHubMessageFilterSystem:GetTimeSinceLastAnyInput()
  local bHasRecentInput = timeSinceInput >= 0 and timeSinceInput < AFK_THRESHOLD_SECONDS
  if self.AFKEndTimestamp > 0 and server_time - self.AFKEndTimestamp < AFK_THRESHOLD_SECONDS then
    bHasRecentInput = true
  end
  local bPositionChanged = self:AFKDetection_CheckPositionChanged()
  if not self.bIsAFK then
    if not bHasRecentInput and not bPositionChanged then
      self.bIsAFK = true
      self:AFKDetection_TrackStart()
    end
  elseif bHasRecentInput or bPositionChanged then
    self:AFKDetection_TrackEnd()
    self.bIsAFK = false
  end
end

function s_Common_InputSystem:AFKDetection_CheckPositionChanged()
  local currentPos
  if _SP.ModuleManager.CurrentModule then
    local RoleManagerSubModule = _SP.ModuleManager.CurrentModule:GetSubModule("RoleManager")
    if nil ~= RoleManagerSubModule then
      local transform = RoleManagerSubModule:GetCharacterTransform()
      if transform then
        currentPos = transform.Translation
      end
    end
  end
  if nil == currentPos then
    return false
  end
  if nil == self.AFKLastPosition then
    self.AFKLastPosition = {
      X = currentPos.X,
      Y = currentPos.Y,
      Z = currentPos.Z
    }
    return false
  end
  local dx = currentPos.X - self.AFKLastPosition.X
  local dy = currentPos.Y - self.AFKLastPosition.Y
  local dz = currentPos.Z - self.AFKLastPosition.Z
  local distSq = dx * dx + dy * dy + dz * dz
  self.AFKLastPosition.X = currentPos.X
  self.AFKLastPosition.Y = currentPos.Y
  self.AFKLastPosition.Z = currentPos.Z
  return distSq > AFK_POSITION_TOLERANCE_SQ
end

function s_Common_InputSystem:AFKDetection_TrackStart()
  local server_time = GetValidAFKServerTimeSeconds()
  if nil == server_time then
    return
  end
  local afkActionID = _SP.TrackSystem:UpdateActionID("AFK")
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = tostring(afkActionID)
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.AFK, config.SubCategoryType.AFK_Start, event_data)
  self:ReqAFKStateReport(true)
  _SP.Logger.Log("AFK start detected! ActionID: " .. tostring(afkActionID) .. "ServerTime: " .. tostring(server_time))
end

function s_Common_InputSystem:AFKDetection_TrackEnd()
  local server_time = GetValidAFKServerTimeSeconds()
  if nil == server_time then
    return
  end
  local afkActionID = _SP.TrackSystem:GetActionID("AFK")
  if nil == afkActionID then
    return
  end
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = tostring(afkActionID)
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.AFK, config.SubCategoryType.AFK_End, event_data)
  self:ReqAFKStateReport(false)
  _SP.Logger.Log("AFK end detected! ActionID: " .. tostring(afkActionID) .. "ServerTime: " .. tostring(server_time))
  self.AFKEndTimestamp = server_time
end

function s_Common_InputSystem:AFKDetection_Enable()
  self:AFKDetection_UnregisterHeartbeatSyncCallback()
  self.bAFKDetectionEnabled = true
  self.bIsAFK = false
  self.AFKCheckTimer = 0
  self.AFKLastPosition = nil
  self.AFKNeedResetCooldownAfterLevelSwitch = true
  self.bAFKWaitForHeartbeatAfterLevelSwitch = true
  self.AFKEndTimestamp = 0
  _SP.Logger.Log("AFKDetection_Enable: wait for first heartbeat sync position to reset cooldown")
  self:AFKDetection_RegisterHeartbeatSyncCallback()
end

function s_Common_InputSystem:AFKDetection_Disable()
  if self.bIsAFK then
    self:AFKDetection_TrackEnd()
    self.bIsAFK = false
  end
  self.bAFKDetectionEnabled = false
  self.AFKNeedResetCooldownAfterLevelSwitch = false
  self.bAFKWaitForHeartbeatAfterLevelSwitch = false
  self.AFKCheckTimer = 0
  self:AFKDetection_UnregisterHeartbeatSyncCallback()
  _SP.Logger.Log(string.format("AFKDetection_Disable: bIsAFK=%s AFKEndTimestamp=%s", tostring(self.bIsAFK), tostring(self.AFKEndTimestamp)))
end

function s_Common_InputSystem:ReqAFKStateReport(bAFK)
  if _SP.NetWork ~= nil and _SP.NetWork:IsNetMode() then
    local msgBody = {is_idle = bAFK}
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_IDLE_STATE_REPORT_REQ, msgBody, false)
    _SP.Logger.LogFormat("s_Common_InputSystem:ReqAFKStateReport bAFK: %s", tostring(bAFK))
  end
end

function s_Common_InputSystem:ResAFKStateReport(resMsg)
  if not resMsg then
    _SP.Logger.LogWarn("s_Common_InputSystem:ResIdleStateReport SC_IDLE_STATE_REPORT_RSP resMsg is nil! ")
    return
  end
  if 0 ~= resMsg.result then
    _SP.Logger.LogWarn("s_Common_InputSystem:ResIdleStateReport SC_IDLE_STATE_REPORT_RSP resMsg.result is Invalid! result: %s", tostring(resMsg.result))
    return
  end
  _SP.Logger.LogFormat("s_Common_InputSystem:ResIdleStateReport SC_IDLE_STATE_REPORT_RSP serverIdle: %s, clientIdle", tostring(resMsg.is_idle), tostring(self.bIsAFK))
end

function s_Common_InputSystem:OnEstablished()
  if not _SP.NetWork:IsNetMode() then
    return
  end
  self:ReqAFKStateReport(self.bIsAFK)
end

function s_Common_InputSystem:RegisterOnInputStateChanged(luaobject, callback, ...)
  return self.OnInputStateChangedDelegate:Register(luaobject, callback, ...)
end

function s_Common_InputSystem:UnRegisterOnInputStateChanged(BindID)
  self.OnInputStateChangedDelegate:UnRegister(BindID)
end

return s_Common_InputSystem
