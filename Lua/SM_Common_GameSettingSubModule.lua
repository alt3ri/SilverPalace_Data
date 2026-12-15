local SM_Common_GameSettingSubModule = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_GameSettingSubModule.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_GameSettingSubModule/SMC_Common_GameSettingSubModule"):New()

function SM_Common_GameSettingSubModule:OnConstruct(MainModuleConfig)
  _SP.Logger.Log("SM_Common_GameSettingSubModule:OnConstruct()")
  self.CurrentInputDeviceType = 0
  self.DeviceChangeCallBackMap = {}
  self.ESettingID = _SP.DataManager.DataEnumTypeConfig.ESettingID
  self.CPPInputHubSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPInputHubSystem.StaticClass())
  self.UserKeyMappingConfigTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_UserKeyMappingConfigTable)
  if not self.UserKeyMappingConfigTable then
    _SP.Logger.LogCfgError("C_UserKeyMappingConfigTable", nil, nil, "GameSettingSubModule UserKeyMappingConfigTable Error !")
  end
  self.FunctionalKeyMappingIndexBuilt = false
  self.FunctionalKeyMappingsByActionName = {}
  self.FunctionalKeyMappingsBySettingId = {}
  self.FunctionalKeyMappingsByMappingName = {}
  self.FunctionalKeyAuthorityBySettingId = {}
  self.FunctionalInputRowsByLogicKey = {}
  self.FunctionalInputActionNameByValue = {}
  self.FunctionalInputLogicKeyNameByValue = {}
  self.SettingChangeHandle = _SP.GameSettingSystem:RegisterGameSettingChangedDelegate(self, self.OnSettingChanged)
end

function SM_Common_GameSettingSubModule:ResolveInputStates(rowValue)
  local result = {}
  if nil == rowValue or nil == rowValue.InputState then
    return result
  end
  local raw = rowValue.InputState
  if type(raw) == "table" then
    for _, v in pairs(raw) do
      if nil ~= v and v ~= UE.ESPInputStateGroup.NONE then
        table.insert(result, v)
      end
    end
  elseif type(raw) == "userdata" and nil ~= raw.Length then
    for i = 1, raw:Length() do
      local v = raw[i]
      if nil ~= v and v ~= UE.ESPInputStateGroup.NONE then
        table.insert(result, v)
      end
    end
  elseif raw ~= UE.ESPInputStateGroup.NONE then
    table.insert(result, raw)
  end
  return result
end

function SM_Common_GameSettingSubModule:ToInputStateTArray(states)
  local arr = UE.TArray(UE.ESPInputStateGroup)
  if nil ~= states then
    for _, v in pairs(states) do
      arr:Add(v)
    end
  end
  return arr
end

local function SortConfigRows(configTable)
  local rows = {}
  if nil == configTable then
    return rows
  end
  for key, row in pairs(configTable) do
    if nil ~= row then
      rows[#rows + 1] = {Key = key, Value = row}
    end
  end
  table.sort(rows, function(a, b)
    local aId = tonumber(a.Value.ID or a.Key) or 0
    local bId = tonumber(b.Value.ID or b.Key) or 0
    return aId < bId
  end)
  return rows
end

local function BuildEnumReverseMap(enumTable)
  local result = {}
  if nil ~= enumTable then
    for name, value in pairs(enumTable) do
      if type(value) == "number" then
        result[value] = name
      end
    end
  end
  return result
end

local function ResolveEnumName(rawValue, enumTable, reverseEnumTable)
  if nil == rawValue then
    return nil
  end
  if type(rawValue) == "number" then
    return reverseEnumTable[rawValue]
  end
  local value = tostring(rawValue)
  if "" == value or "None" == value then
    return nil
  end
  if nil ~= enumTable[value] then
    return value
  end
  local numericValue = tonumber(value)
  return numericValue and reverseEnumTable[numericValue] or nil
end

function SM_Common_GameSettingSubModule:BuildFunctionalKeyMappingIndex()
  if self.FunctionalKeyMappingIndexBuilt then
    return true
  end
  if self.UserKeyMappingConfigTable == nil then
    return false
  end
  local DataEnumTypeConfig = _SP.DataManager.DataEnumTypeConfig or {}
  local InputActionEnum = DataEnumTypeConfig.InputAction or {}
  local InputLogicKeyEnum = DataEnumTypeConfig.InputLogicKey or {}
  local InputActionNameByValue = BuildEnumReverseMap(InputActionEnum)
  self.FunctionalInputActionNameByValue = InputActionNameByValue
  self.FunctionalInputLogicKeyNameByValue = BuildEnumReverseMap(InputLogicKeyEnum)
  local InputConfigTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_InputConfigInfoTable)
  local InputConfigRows = SortConfigRows(InputConfigTable)
  local InputRowsByLogicKey = {}
  local InputRowsByActionName = {}
  for _, pair in ipairs(InputConfigRows) do
    local row = pair.Value
    local logicKey = row.InputLogicKey
    local actionName = ResolveEnumName(row.InputAction, InputActionEnum, InputActionNameByValue)
    if nil ~= logicKey then
      local logicRows = InputRowsByLogicKey[logicKey]
      if nil == logicRows then
        logicRows = {}
        InputRowsByLogicKey[logicKey] = logicRows
      end
      logicRows[#logicRows + 1] = row
    end
    if nil ~= actionName then
      local actionRows = InputRowsByActionName[actionName]
      if nil == actionRows then
        actionRows = {}
        InputRowsByActionName[actionName] = actionRows
      end
      actionRows[#actionRows + 1] = row
    end
  end
  self.FunctionalInputRowsByLogicKey = InputRowsByLogicKey
  
  local function appendIndex(index, key, record)
    if nil == key or "" == key then
      return
    end
    local list = index[key]
    if nil == list then
      list = {}
      index[key] = list
    end
    list[#list + 1] = record
  end
  
  for _, pair in ipairs(SortConfigRows(self.UserKeyMappingConfigTable)) do
    local settingId = tonumber(pair.Value.ID or pair.Key) or pair.Key
    local settingRow = pair.Value
    local mappingName = tostring(settingRow.PlayerMapKeyName or "")
    if "" ~= mappingName then
      local mappingStates = self:ResolveInputStates(settingRow)
      local configuredActionName = ResolveEnumName(settingRow.InputAction, InputActionEnum, InputActionNameByValue)
      local mappingLogicKey = InputLogicKeyEnum[mappingName]
      local candidateRows
      if nil ~= configuredActionName then
        candidateRows = InputRowsByActionName[configuredActionName]
        if nil == mappingLogicKey and nil ~= candidateRows and nil ~= candidateRows[1] then
          mappingLogicKey = candidateRows[1].InputLogicKey
        end
      elseif nil ~= InputRowsByActionName[mappingName] then
        candidateRows = InputRowsByActionName[mappingName]
        if nil == mappingLogicKey and nil ~= candidateRows[1] then
          mappingLogicKey = candidateRows[1].InputLogicKey
        end
      elseif nil ~= mappingLogicKey then
        candidateRows = InputRowsByLogicKey[mappingLogicKey]
      end
      local records = {}
      if nil ~= candidateRows then
        do
          local seenCandidate = {}
          for _, inputRow in ipairs(candidateRows) do
            local actionName = configuredActionName or ResolveEnumName(inputRow.InputAction, InputActionEnum, InputActionNameByValue) or mappingName
            local candidateKey = tostring(actionName) .. "|" .. tostring(inputRow.ID or "")
            if not seenCandidate[candidateKey] then
              seenCandidate[candidateKey] = true
              local pendingKey = ""
              if _SP.GameSettingSystem and _SP.GameSettingSystem.GetSettingValue then
                pendingKey = tostring(_SP.GameSettingSystem:GetSettingValue(settingId) or "")
              end
              local record = {
                SettingId = settingId,
                FunctionalActionName = actionName,
                MappingType = configuredActionName and "FunctionalAction" or "MappingOnly",
                InputStates = self:ResolveInputStates(inputRow),
                MappingInputStates = mappingStates,
                LogicKey = inputRow.InputLogicKey or mappingLogicKey,
                InputAction = inputRow.InputAction,
                IsNativeInput = 1 == inputRow.bIsNativeInput,
                MappingName = mappingName,
                DeviceSlots = {0, 1},
                DefaultKeyByDevice = {
                  [0] = "",
                  [1] = ""
                },
                StateProjectedKeyByDevice = {
                  [0] = "",
                  [1] = ""
                },
                CurrentKeyByDevice = {
                  [0] = "",
                  [1] = ""
                },
                PendingKeyByDevice = {
                  [0] = pendingKey,
                  [1] = ""
                },
                EffectiveKeyByDevice = {
                  [0] = "",
                  [1] = ""
                },
                EffectiveState = nil,
                SettingGroupIds = {},
                ConflictGroupIds = {},
                SourceAssets = {}
              }
              records[#records + 1] = record
            end
          end
        end
      end
      if 0 == #records then
        records[1] = {
          SettingId = settingId,
          FunctionalActionName = configuredActionName or mappingName,
          MappingType = configuredActionName and "FunctionalAction" or "MappingOnly",
          InputStates = mappingStates,
          MappingInputStates = mappingStates,
          LogicKey = mappingLogicKey,
          InputAction = nil,
          IsNativeInput = false,
          MappingName = mappingName,
          DeviceSlots = {0, 1},
          DefaultKeyByDevice = {
            [0] = "",
            [1] = ""
          },
          StateProjectedKeyByDevice = {
            [0] = "",
            [1] = ""
          },
          CurrentKeyByDevice = {
            [0] = "",
            [1] = ""
          },
          PendingKeyByDevice = {
            [0] = tostring(_SP.GameSettingSystem and _SP.GameSettingSystem:GetSettingValue(settingId) or ""),
            [1] = ""
          },
          EffectiveKeyByDevice = {
            [0] = "",
            [1] = ""
          },
          EffectiveState = nil,
          SettingGroupIds = {},
          ConflictGroupIds = {},
          SourceAssets = {}
        }
      end
      self.FunctionalKeyMappingsBySettingId[settingId] = records
      self.FunctionalKeyAuthorityBySettingId[settingId] = records
      for _, record in ipairs(records) do
        appendIndex(self.FunctionalKeyMappingsByMappingName, mappingName, record)
      end
      for _, record in ipairs(records) do
        appendIndex(self.FunctionalKeyMappingsByActionName, record.FunctionalActionName, record)
      end
    end
  end
  self.FunctionalKeyMappingIndexBuilt = true
  return true
end

function SM_Common_GameSettingSubModule:EnsureFunctionalKeyMappingIndex()
  return self:BuildFunctionalKeyMappingIndex()
end

function SM_Common_GameSettingSubModule:ResolveFunctionalDevice(Device)
  local DeviceValue = Device
  if nil == DeviceValue and nil ~= _SP.GameSettingSystem then
    DeviceValue = _SP.GameSettingSystem:GetCurrentInputDevice()
  end
  local DeviceString = string.lower(tostring(DeviceValue or ""))
  local bGamepad = 2 == DeviceValue or DeviceValue == UE.EHardwareDevicePrimaryType.Gamepad or nil ~= string.find(DeviceString, "gamepad", 1, true)
  if bGamepad then
    return "Gamepad", 1
  end
  return "KeyboardAndMouse", 0
end

function SM_Common_GameSettingSubModule:IsFunctionalStateMatched(states, targetState)
  if nil == states or 0 == #states then
    return true
  end
  if nil == targetState then
    return false
  end
  for _, state in ipairs(states) do
    if state == targetState then
      return true
    end
  end
  return false
end

function SM_Common_GameSettingSubModule:GetFunctionalMappingCandidates(ActionName)
  self:EnsureFunctionalKeyMappingIndex()
  local candidates = self.FunctionalKeyMappingsByActionName[ActionName]
  if nil == candidates then
    candidates = self.FunctionalKeyMappingsByMappingName[ActionName]
  end
  return candidates or {}
end

function SM_Common_GameSettingSubModule:GetFunctionalRecordsByMappingName(MappingName)
  self:EnsureFunctionalKeyMappingIndex()
  local records = self.FunctionalKeyMappingsByMappingName[MappingName]
  if nil ~= records and #records > 0 then
    return records
  end
  local logicKey = (_SP.DataManager.DataEnumTypeConfig.InputLogicKey or {})[MappingName]
  local inputRows = logicKey and self.FunctionalInputRowsByLogicKey[logicKey] or nil
  if nil == inputRows then
    return {}
  end
  local result = {}
  local seen = {}
  local actionNames = self.FunctionalInputActionNameByValue or {}
  local inputActionEnum = (_SP.DataManager.DataEnumTypeConfig or {}).InputAction or {}
  for _, inputRow in ipairs(inputRows) do
    local actionName = ResolveEnumName(inputRow.InputAction, inputActionEnum, actionNames) or MappingName
    local rowKey = tostring(actionName) .. "|" .. tostring(inputRow.ID or "")
    if not seen[rowKey] then
      seen[rowKey] = true
      result[#result + 1] = {
        SettingId = nil,
        FunctionalActionName = actionName,
        MappingType = nil ~= inputRow.InputAction and "FunctionalAction" or "MappingOnly",
        InputStates = self:ResolveInputStates(inputRow),
        MappingInputStates = {},
        LogicKey = inputRow.InputLogicKey or logicKey,
        InputAction = inputRow.InputAction,
        IsNativeInput = 1 == inputRow.bIsNativeInput,
        MappingName = MappingName,
        DeviceSlots = {0, 1},
        DefaultKeyByDevice = {
          [0] = "",
          [1] = ""
        },
        StateProjectedKeyByDevice = {
          [0] = "",
          [1] = ""
        },
        CurrentKeyByDevice = {
          [0] = "",
          [1] = ""
        },
        PendingKeyByDevice = {
          [0] = "",
          [1] = ""
        },
        EffectiveKeyByDevice = {
          [0] = "",
          [1] = ""
        },
        EffectiveState = nil,
        SettingGroupIds = {},
        ConflictGroupIds = {},
        SourceAssets = {}
      }
    end
  end
  return result
end

function SM_Common_GameSettingSubModule:GetFunctionalKeyInfo(ActionName, Device, TargetState)
  local candidates = self:GetFunctionalMappingCandidates(ActionName)
  if 0 == #candidates then
    return nil
  end
  local InputModule = self:GetOtherSubModule("InputSystem")
  local resolvedState = TargetState
  if nil == resolvedState and InputModule and InputModule.GetCurrentInputState then
    resolvedState = InputModule:GetCurrentInputState()
  end
  local deviceName, deviceSlot = self:ResolveFunctionalDevice(Device)
  local selected
  for _, record in ipairs(candidates) do
    if self:IsFunctionalStateMatched(record.InputStates, resolvedState) and self:IsFunctionalStateMatched(record.MappingInputStates, resolvedState) then
      selected = record
      break
    end
  end
  if nil == selected then
    return nil
  end
  local defaultKey = ""
  local stateProjectedKey = ""
  local pendingKey = selected.PendingKeyByDevice and selected.PendingKeyByDevice[deviceSlot] or ""
  local effectiveKey = ""
  local currentKey = ""
  if "Gamepad" == deviceName and InputModule and InputModule.GetGamepadMappingKeyFromConfig then
    stateProjectedKey = InputModule:GetGamepadMappingKeyFromConfig(selected.FunctionalActionName, resolvedState)
    if not self:IsValidMappingKey(stateProjectedKey) then
      stateProjectedKey = InputModule:GetGamepadMappingKeyFromConfig(selected.MappingName, resolvedState)
    end
    currentKey = stateProjectedKey
  end
  if nil ~= self.CPPInputHubSystem then
    if self.CPPInputHubSystem.GetPlayerMappingDefaultKeyForSlot then
      defaultKey = self.CPPInputHubSystem:GetPlayerMappingDefaultKeyForSlot(selected.MappingName, deviceSlot)
    else
      local keyDefaults = self.CPPInputHubSystem:GetPlayerMappingDefaultKey(selected.MappingName)
      if nil ~= keyDefaults then
        local defaultCount = keyDefaults:Num()
        if deviceSlot < defaultCount then
          defaultKey = keyDefaults[deviceSlot + 1]
        end
      end
    end
    if self.CPPInputHubSystem.GetPlayerMappingEffectiveKeyForSlot then
      effectiveKey = self.CPPInputHubSystem:GetPlayerMappingEffectiveKeyForSlot(selected.MappingName, deviceSlot)
    end
    if "Gamepad" ~= deviceName and self.CPPInputHubSystem.GetPlayerMappingKeyForState then
      currentKey = self.CPPInputHubSystem:GetPlayerMappingKeyForState(selected.MappingName, resolvedState, deviceSlot)
    elseif "Gamepad" == deviceName and not self:IsValidMappingKey(currentKey) and self.CPPInputHubSystem.GetPlayerMappingKeyForState then
      currentKey = self.CPPInputHubSystem:GetPlayerMappingKeyForState(selected.MappingName, resolvedState, deviceSlot)
    end
  end
  if "Gamepad" == deviceName then
    pendingKey = ""
  elseif self:IsValidMappingKey(pendingKey) then
    currentKey = pendingKey
  elseif self:IsValidMappingKey(currentKey) then
    pendingKey = currentKey
  end
  selected.DefaultKeyByDevice[deviceSlot] = defaultKey or ""
  selected.StateProjectedKeyByDevice[deviceSlot] = stateProjectedKey or ""
  selected.PendingKeyByDevice[deviceSlot] = pendingKey or ""
  selected.EffectiveKeyByDevice[deviceSlot] = effectiveKey or ""
  selected.CurrentKeyByDevice[deviceSlot] = currentKey or ""
  return {
    SettingId = selected.SettingId,
    FunctionalActionName = selected.FunctionalActionName,
    MappingType = selected.MappingType,
    InputStates = selected.InputStates,
    MappingInputStates = selected.MappingInputStates,
    LogicKey = selected.LogicKey,
    InputAction = selected.InputAction,
    IsNativeInput = selected.IsNativeInput,
    MappingName = selected.MappingName,
    DeviceName = deviceName,
    DeviceSlot = deviceSlot,
    TargetState = resolvedState,
    DefaultKey = defaultKey or "",
    StateProjectedKey = stateProjectedKey or "",
    PendingKey = pendingKey or "",
    EffectiveKey = effectiveKey or "",
    CurrentKey = currentKey or "",
    DefaultKeyByDevice = selected.DefaultKeyByDevice,
    StateProjectedKeyByDevice = selected.StateProjectedKeyByDevice,
    CurrentKeyByDevice = selected.CurrentKeyByDevice,
    PendingKeyByDevice = selected.PendingKeyByDevice,
    EffectiveKeyByDevice = selected.EffectiveKeyByDevice,
    EffectiveState = selected.EffectiveState,
    SettingGroupIds = selected.SettingGroupIds,
    ConflictGroupIds = selected.ConflictGroupIds,
    SourceAssets = selected.SourceAssets
  }
end

function SM_Common_GameSettingSubModule:GetPlayerMappingCurrentKeyByState(ActionName, Device, TargetState)
  local info = self:GetFunctionalKeyInfo(ActionName, Device, TargetState)
  return info and info.CurrentKey or ""
end

function SM_Common_GameSettingSubModule:GetFunctionalKeyPrompt(ActionName, Device, TargetState)
  return self:GetPlayerMappingCurrentKeyByState(ActionName, Device, TargetState)
end

function SM_Common_GameSettingSubModule:GetKeyMappingConflictQueryStates(ChangingSettingId)
  local queryStates = {}
  if nil ~= ChangingSettingId and nil ~= self.UserKeyMappingConfigTable then
    local row = self.UserKeyMappingConfigTable[ChangingSettingId]
    if nil ~= row then
      queryStates = self:ResolveInputStates(row)
    end
  end
  return queryStates
end

function SM_Common_GameSettingSubModule:CollectKeyMappingConflictNames(Key, QueryStates)
  local names = {}
  local seen = {}
  
  local function addName(name)
    if nil ~= name and "" ~= name and not seen[name] then
      seen[name] = true
      names[#names + 1] = name
    end
  end
  
  local configuredNames = self.CPPInputHubSystem:QueryKeyMappingConflictForStates(Key, self:ToInputStateTArray(QueryStates)) or {}
  for _, mappingName in pairs(configuredNames) do
    addName(tostring(mappingName))
  end
  if #QueryStates > 0 then
    self:EnsureFunctionalKeyMappingIndex()
    for logicKey, _ in pairs(self.FunctionalInputRowsByLogicKey or {}) do
      local mappingName = (self.FunctionalInputLogicKeyNameByValue or {})[logicKey]
      if nil ~= mappingName then
        local records = self:GetFunctionalRecordsByMappingName(mappingName)
        for _, record in ipairs(records) do
          for _, state in ipairs(QueryStates) do
            if self:IsFunctionalStateMatched(record.InputStates, state) then
              local currentKey = self.CPPInputHubSystem:GetPlayerMappingKeyForState(mappingName, state, 0)
              if self:IsValidMappingKey(currentKey) and tostring(currentKey) == tostring(Key) then
                addName(mappingName)
              end
              break
            end
          end
          if seen[mappingName] then
            break
          end
        end
      end
    end
  end
  return names
end

function SM_Common_GameSettingSubModule:QueryKeyMappingConflictDetails(QueryKeyName, ChangingSettingId)
  local result = {}
  if self.CPPInputHubSystem == nil or not self:IsValidMappingKey(QueryKeyName) then
    return result
  end
  self:EnsureFunctionalKeyMappingIndex()
  local queryStates = self:GetKeyMappingConflictQueryStates(ChangingSettingId)
  local mappingNames = self:CollectKeyMappingConflictNames(QueryKeyName, queryStates)
  local currentDevice = _SP.GameSettingSystem and _SP.GameSettingSystem:GetCurrentInputDevice() or nil
  local seenDetails = {}
  
  local function addDetail(record, mappingName)
    if nil == record then
      return
    end
    if nil ~= ChangingSettingId and nil ~= record.SettingId and tonumber(record.SettingId) == tonumber(ChangingSettingId) then
      return
    end
    if #queryStates > 0 then
      local bStateMatch = false
      for _, state in ipairs(queryStates) do
        if self:IsFunctionalStateMatched(record.InputStates, state) then
          bStateMatch = true
          break
        end
      end
      if not bStateMatch then
        return
      end
    end
    local detailKey = tostring(record.SettingId or "nil") .. "|" .. tostring(record.FunctionalActionName or mappingName) .. "|" .. tostring(mappingName)
    if seenDetails[detailKey] then
      return
    end
    seenDetails[detailKey] = true
    local currentKey = QueryKeyName
    for _, state in ipairs(queryStates) do
      local candidateKey = self.CPPInputHubSystem:GetPlayerMappingKeyForState(mappingName, state, 0)
      if self:IsValidMappingKey(candidateKey) then
        currentKey = candidateKey
        break
      end
    end
    local bIndependentSetting = nil ~= record.SettingId and tostring(record.FunctionalActionName or "") == tostring(mappingName)
    result[#result + 1] = {
      SettingId = bIndependentSetting and record.SettingId or nil,
      OwnerSettingId = record.SettingId,
      SettingIds = bIndependentSetting and {
        record.SettingId
      } or {},
      FunctionalActionName = record.FunctionalActionName or mappingName,
      MappingName = mappingName,
      InputStates = record.InputStates or {},
      CurrentKey = currentKey,
      TargetKey = QueryKeyName,
      DeviceName = currentDevice,
      DeviceSlot = 0,
      ConflictKind = bIndependentSetting and "Setting" or "RuntimeSemantic",
      CanAutoReplace = bIndependentSetting,
      IsNativeInput = true == record.IsNativeInput
    }
  end
  
  for _, mappingName in ipairs(mappingNames) do
    local records = self:GetFunctionalRecordsByMappingName(mappingName)
    if 0 == #records then
      addDetail({FunctionalActionName = mappingName, MappingName = mappingName}, mappingName)
    else
      for _, record in ipairs(records) do
        addDetail(record, mappingName)
      end
    end
  end
  return result
end

function SM_Common_GameSettingSubModule:QueryKeyMappingConflicts(QueryKeyName, ChangingSettingId)
  return self:QueryKeyMappingConflictDetails(QueryKeyName, ChangingSettingId)
end

function SM_Common_GameSettingSubModule:QueryKeyMappingConflictIds(QueryKeyName, ChangingSettingId)
  local details = self:QueryKeyMappingConflictDetails(QueryKeyName, ChangingSettingId)
  local conflictIds = {}
  local seen = {}
  local changingId = tonumber(ChangingSettingId)
  
  local function appendId(rawId)
    local id = tonumber(rawId)
    if nil ~= id and id > 0 and id ~= changingId and not seen[id] then
      seen[id] = true
      conflictIds[#conflictIds + 1] = id
    end
  end
  
  for _, detail in ipairs(details) do
    appendId(detail.SettingId)
  end
  if 0 == #conflictIds then
    for _, detail in ipairs(details) do
      appendId(detail.OwnerSettingId)
    end
  end
  return conflictIds
end

function SM_Common_GameSettingSubModule:QueryFunctionalKeyConflicts(ActionName, Device, Key, TargetState)
  local info = self:GetFunctionalKeyInfo(ActionName, Device, TargetState)
  if nil == info or nil == self.CPPInputHubSystem or not self:IsValidMappingKey(Key) then
    return {}
  end
  if 0 ~= info.DeviceSlot then
    return {}
  end
  local queryStates = {}
  if nil ~= TargetState then
    queryStates[1] = TargetState
  else
    queryStates = info.MappingInputStates or {}
  end
  local mappingNames = self.CPPInputHubSystem:QueryKeyMappingConflictForStates(Key, self:ToInputStateTArray(queryStates)) or {}
  local result = {}
  for _, mappingName in pairs(mappingNames) do
    local mappingString = tostring(mappingName)
    local records = self:GetFunctionalRecordsByMappingName(mappingString)
    if 0 == #records then
      result[#result + 1] = {
        SettingId = nil,
        FunctionalActionName = mappingString,
        MappingName = mappingString,
        CurrentKey = "",
        TargetKey = Key,
        DeviceSlot = info.DeviceSlot
      }
    else
      for _, record in ipairs(records) do
        result[#result + 1] = {
          SettingId = record.SettingId,
          FunctionalActionName = record.FunctionalActionName,
          MappingName = record.MappingName,
          CurrentKey = self:GetPlayerMappingCurrentKeyByState(record.FunctionalActionName, Device, TargetState),
          TargetKey = Key,
          DeviceSlot = info.DeviceSlot
        }
      end
    end
  end
  return result
end

function SM_Common_GameSettingSubModule:SyncMappingNameInputStatesToCPP()
  if self.CPPInputHubSystem == nil or nil == self.UserKeyMappingConfigTable then
    return
  end
  for _, value in pairs(self.UserKeyMappingConfigTable) do
    if nil ~= value and nil ~= value.PlayerMapKeyName and value.PlayerMapKeyName ~= "" then
      local states = self:ResolveInputStates(value)
      self.CPPInputHubSystem:RegisterMappingNameInputStates(value.PlayerMapKeyName, self:ToInputStateTArray(states))
    end
  end
  self.CPPInputHubSystem:BootstrapOverlayFromKeyProfile()
end

function SM_Common_GameSettingSubModule:OnInitialize(MainModuleConfig)
  _SP.Logger.Log("SM_Common_GameSettingSubModule:OnInitialize()")
  self.DevicesChangedEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnSPInputDevicesChanged, self, self.OnSPInputDevicesChangedCallbackFunc)
  self.CPPInputHubSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPInputHubSystem.StaticClass())
  if self.CPPInputHubSystem then
    _SP.GameSettingSystem:UpdateInputDevice(self.CPPInputHubSystem.CurrentDevicePrimaryType)
    self:BuildFunctionalKeyMappingIndex()
    self:SyncMappingNameInputStatesToCPP()
  end
end

function SM_Common_GameSettingSubModule:OnUnInitialize()
  _SP.Logger.Log("SM_Common_GameSettingSubModule:OnUnInitialize()")
  _SP.CppEventCenter:UnRegisterCppEvent(self.DevicesChangedEventID)
  _SP.GameSettingSystem:UnRegisterGameSettingChangedDelegate(self.SettingChangeHandle)
  self.SettingChangeHandle = nil
end

function SM_Common_GameSettingSubModule:UpdateFunctionalKeyPendingKey(SettingId, SettingValue)
  self:EnsureFunctionalKeyMappingIndex()
  local records = self.FunctionalKeyMappingsBySettingId[SettingId] or {}
  local pendingKey = nil ~= SettingValue and tostring(SettingValue) or ""
  for _, record in ipairs(records) do
    record.PendingKeyByDevice = record.PendingKeyByDevice or {
      [0] = "",
      [1] = ""
    }
    record.PendingKeyByDevice[0] = pendingKey
    record.CurrentKeyByDevice = record.CurrentKeyByDevice or {
      [0] = "",
      [1] = ""
    }
    record.CurrentKeyByDevice[0] = pendingKey
  end
end

function SM_Common_GameSettingSubModule:OnSettingChanged(changed_setting_id)
  for k, v in pairs(changed_setting_id) do
    if true == v then
      local setting_id = k
      local setting_val = _SP.GameSettingSystem:GetSettingValue(setting_id)
      self:UpdateFunctionalKeyPendingKey(setting_id, setting_val)
      _SP.Logger.Log("SM_Common_GameSettingSubModule OnSettingChanged: changed_setting_id:" .. tostring(setting_id) .. " setting_val:" .. tostring(setting_val))
      local PlayerMappingKeyName
      local InputStates = {}
      for key, value in pairs(self.UserKeyMappingConfigTable) do
        if setting_id == key then
          PlayerMappingKeyName = value.PlayerMapKeyName
          InputStates = self:ResolveInputStates(value)
          break
        end
      end
      if self.CPPInputHubSystem ~= nil and nil ~= PlayerMappingKeyName then
        local statesArr = self:ToInputStateTArray(InputStates)
        if nil ~= setting_val then
          self.CPPInputHubSystem:SetPlayerMappingPendingKeyForStates(PlayerMappingKeyName, setting_val, statesArr)
        else
          self.CPPInputHubSystem:ResetPlayerMappingPendingKeyForStates(PlayerMappingKeyName, setting_val, statesArr)
        end
      end
      if 111000 == setting_id and nil ~= setting_val then
        local InputSubModule = self:GetOtherSubModule("InputSystem")
        if nil ~= InputSubModule then
          InputSubModule:SwitchGamepadInputConfig(setting_val)
        end
      end
    end
  end
end

function SM_Common_GameSettingSubModule:QueryKeyMappingConflict(QueryKeyName, ChangingSettingId)
  local details = self:QueryKeyMappingConflictDetails(QueryKeyName, ChangingSettingId)
  local ownerSettingId = 0
  for _, detail in ipairs(details) do
    if detail.SettingId ~= nil then
      return detail.SettingId
    end
    if 0 == ownerSettingId and nil ~= detail.OwnerSettingId then
      ownerSettingId = detail.OwnerSettingId
    end
  end
  return ownerSettingId
end

function SM_Common_GameSettingSubModule:AreStateSetsOverlapping(A, B)
  local function isAll(set)
    if nil == set or 0 == #set then
      return true
    end
    for _, v in pairs(set) do
      if v == UE.ESPInputStateGroup.NONE then
        return true
      end
    end
    return false
  end
  
  if isAll(A) or isAll(B) then
    return true
  end
  for _, a in pairs(A) do
    for _, b in pairs(B) do
      if a == b then
        return true
      end
    end
  end
  return false
end

function SM_Common_GameSettingSubModule:OnSPInputDevicesChangedCallbackFunc()
  self.CPPInputHubSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPInputHubSystem.StaticClass())
  if self.CPPInputHubSystem then
    _SP.GameSettingSystem:UpdateInputDevice(self.CPPInputHubSystem.CurrentDevicePrimaryType)
  end
end

function SM_Common_GameSettingSubModule:IsValidMappingKey(MappingKey)
  if nil == MappingKey then
    return false
  end
  local MappingKeyStr = tostring(MappingKey)
  return "" ~= MappingKeyStr and "None" ~= MappingKeyStr
end

function SM_Common_GameSettingSubModule:TryGetGamepadBigWorldMappingKey(PlayerMappingName, InputModule)
  if not InputModule or not InputModule.GetGamepadMappingKeyFromConfig then
    return ""
  end
  local CurrentInputDevice = _SP.GameSettingSystem:GetCurrentInputDevice()
  if CurrentInputDevice ~= UE.EHardwareDevicePrimaryType.Gamepad and 2 ~= CurrentInputDevice then
    return ""
  end
  local DataEnumTypeConfig = _SP.DataManager and _SP.DataManager.DataEnumTypeConfig
  local InputState = DataEnumTypeConfig and DataEnumTypeConfig.InputState
  local BigWorldNormal = InputState and InputState.BigWorldNormal
  if nil == BigWorldNormal then
    return ""
  end
  return InputModule:GetGamepadMappingKeyFromConfig(PlayerMappingName, BigWorldNormal)
end

function SM_Common_GameSettingSubModule:GetPlayerMappingCurrentKey(PlayerMappingName)
  local MappingKey = ""
  if self.CPPInputHubSystem ~= nil then
    MappingKey = self:GetPlayerMappingCurrentKeyByState(PlayerMappingName, nil, nil)
    if self:IsValidMappingKey(MappingKey) then
      return MappingKey
    end
    local InputModule = self:GetOtherSubModule("InputSystem")
    if InputModule and InputModule.GetActionNameToLogicKeyMap then
      local actionMap = InputModule:GetActionNameToLogicKeyMap()
      if actionMap then
        local logicKeyEnum = actionMap[PlayerMappingName]
        if logicKeyEnum then
          MappingKey = self.CPPInputHubSystem:GetPlayerMappingKeyFromLogicKey(logicKeyEnum)
          if not self:IsValidMappingKey(MappingKey) then
            local GamepadMappingKey = self:TryGetGamepadBigWorldMappingKey(PlayerMappingName, InputModule)
            if self:IsValidMappingKey(GamepadMappingKey) then
              MappingKey = GamepadMappingKey
            end
          end
          return MappingKey
        end
      end
    end
    MappingKey = self.CPPInputHubSystem:GetPlayerMappingKey(PlayerMappingName)
    if not self:IsValidMappingKey(MappingKey) then
      local GamepadMappingKey = self:TryGetGamepadBigWorldMappingKey(PlayerMappingName, InputModule)
      if self:IsValidMappingKey(GamepadMappingKey) then
        MappingKey = GamepadMappingKey
      end
    end
    _SP.Logger.Log("GetPlayerMappingCurrentKey PlayerMappingName " .. tostring(PlayerMappingName) .. " Key " .. tostring(MappingKey))
  end
  return MappingKey
end

function SM_Common_GameSettingSubModule:GetPlayerMappingCurrentKeyFromLogicKeyName(LogicKeyEnum)
  local MappingKey = ""
  if self.CPPInputHubSystem ~= nil then
    MappingKey = self.CPPInputHubSystem:GetPlayerMappingKeyFromLogicKey(LogicKeyEnum)
  end
  return MappingKey
end

function SM_Common_GameSettingSubModule:GetPlayerMappingDefaultKey(PlayerMappingName)
  local KeyList = {}
  local KeyInfo = {MouseAndKeyBoard = "", GamePad = ""}
  if self.CPPInputHubSystem ~= nil then
    KeyList = self.CPPInputHubSystem:GetPlayerMappingDefaultKey(PlayerMappingName)
    local listLen = KeyList:Num()
    if listLen > 0 then
      for i = 1, listLen do
        if 1 == i then
          KeyInfo.MouseAndKeyBoard = KeyList[i]
        elseif 2 == i then
          KeyInfo.GamePad = KeyList[i]
        end
      end
    end
    _SP.Logger.Log("GetPlayerMappingDefaultKey PlayerMappingName" .. tostring(PlayerMappingName) .. " M&KKey " .. tostring(KeyInfo.MouseAndKeyBoard) .. " GamePad " .. tostring(KeyInfo.GamePad))
  end
  return KeyInfo
end

function SM_Common_GameSettingSubModule:GetSpecifiedPlayerMappingKeyInfo(PlayerMappingNameList)
  local ResPlayerKeyInfoTable = {}
  if self.CPPInputHubSystem ~= nil then
    local MappingNameArray = UE.TArray(UE.FName)
    MappingNameArray = PlayerMappingNameList
    local ResInfoArray = self.CPPInputHubSystem:GetSpecifiedPlayerMappingKeyInfo(MappingNameArray)
    for _, v in pairs(ResInfoArray) do
      local ResPlayerKeyInfoNode = {}
      ResPlayerKeyInfoNode.ActionName = v.ActionName
      ResPlayerKeyInfoNode.DeviceType = "MouseAndKeyBoard"
      if 0 == tonumber(v.Slot) then
        ResPlayerKeyInfoNode.DeviceType = "MouseAndKeyBoard"
      elseif 1 == tonumber(v.Slot) then
        ResPlayerKeyInfoNode.DeviceType = "GamePad"
      end
      ResPlayerKeyInfoNode.DefaultKeyName = v.DefaultKeyName
      ResPlayerKeyInfoNode.CurrentKeyName = v.CurrentKeyName
      table.insert(ResPlayerKeyInfoTable, ResPlayerKeyInfoNode)
    end
  end
  return ResPlayerKeyInfoTable
end

return SM_Common_GameSettingSubModule
