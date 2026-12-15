local GameSettingSystem = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")
local ESettingSaveLevel = _SP.DataManager.DataEnumTypeConfig.ESettingSaveLevel

function GameSettingSystem:OnInitialize(...)
  _SP.Logger.Log("GameSettingSystem OnInitialize")
  self._bInitServerUserSetting = false
  self._bInitLocalCommonSetting = false
  self._localSetting = nil
  self._serverSetting = nil
  self._localSettingUnsaved = nil
  self._localSettingUnsavedSearch = nil
  self._serverSettingUnsaved = nil
  self._serverSettingUnsavedSearch = nil
  self._pendingServerSettings = {}
  self._pendingServerSettingsSearch = {}
  self._optionInfo = nil
  self._dirtySettingIDLookup = {}
  self._changedSettingIDLookup = {}
  self._inputDevice = nil
  self._gameSettingVersion = 0
  self._onGameSettingCalOptionDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._onGameSettingChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._onInputDeviceChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._onOptionChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._saveGameSettingDelegate = _SP.DeclarationUtil.LuaDelegate()
  self._calSettingOptDelegate = _SP.DeclarationUtil.LuaDelegate()
  self._settingConfigTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SettingConfig)
  self._settingTypeDiscreteDisplayTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SettingTypeDiscreteDisplay)
  self._gameCustomSetting = require("Global/GlobalSystem/GameSettingSystem/GameCustomSetting")
  self._gameCustomSetting:OnInitialize()
  self._onInitPatchFinishedHandle = _SP.DataManager.OnInitPatchFinished:Register(self, self.OnInitPatchFinished)
end

function GameSettingSystem:OnInitPatchFinished()
  self._settingConfigTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SettingConfig)
  self._settingTypeDiscreteDisplayTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SettingTypeDiscreteDisplay)
end

function GameSettingSystem:OnPostInitialize(...)
end

function GameSettingSystem:OnUnInitialize(...)
  _SP.Logger.Log("GameSettingSystem OnUnInitialize")
  if self._onGameSettingCalOptionDelegate then
    self._onGameSettingCalOptionDelegate:RemoveAll()
    self._onGameSettingCalOptionDelegate = nil
  end
  if self._onGameSettingChangedDelegate then
    self._onGameSettingChangedDelegate:RemoveAll()
    self._onGameSettingChangedDelegate = nil
  end
  if self._onInputDeviceChangedDelegate then
    self._onInputDeviceChangedDelegate:RemoveAll()
    self._onInputDeviceChangedDelegate = nil
  end
  if self._onOptionChangedDelegate then
    self._onOptionChangedDelegate:RemoveAll()
    self._onOptionChangedDelegate = nil
  end
  if self._saveGameSettingDelegate then
    self._saveGameSettingDelegate:UnBind()
    self._saveGameSettingDelegate = nil
  end
  if self._calSettingOptDelegate then
    self._calSettingOptDelegate:UnBind()
    self._calSettingOptDelegate = nil
  end
  if self._onInitPatchFinishedHandle then
    if _SP.DataManager and _SP.DataManager.OnInitPatchFinished then
      _SP.DataManager.OnInitPatchFinished:UnRegister(self._onInitPatchFinishedHandle)
    end
    self._onInitPatchFinishedHandle = nil
  end
  if self._coreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_Global(self._coreTickHandle)
    self._coreTickHandle = nil
  end
  self._bInitServerUserSetting = false
  self._bInitLocalCommonSetting = false
  self._gameCustomSetting:OnUnInitialize()
end

function GameSettingSystem:RegisterGameSettingCalOptionDelegate(luaobject, callback, ...)
  return self._onGameSettingCalOptionDelegate:Register(luaobject, callback, ...)
end

function GameSettingSystem:UnRegisterGameSettingCalOptionDelegate(BindID)
  if self._onGameSettingCalOptionDelegate then
    self._onGameSettingCalOptionDelegate:UnRegister(BindID)
  end
end

function GameSettingSystem:RegisterGameSettingChangedDelegate(luaobject, callback, ...)
  return self._onGameSettingChangedDelegate:Register(luaobject, callback, ...)
end

function GameSettingSystem:UnRegisterGameSettingChangedDelegate(BindID)
  self._onGameSettingChangedDelegate:UnRegister(BindID)
end

function GameSettingSystem:BindCalSettingOptDelegate(luaobject, callback, ...)
  if self._calSettingOptDelegate:IsBinded() then
    _SP.Logger.LogWarn("GameSettingSystem:BindCalSettingOptDelegate already bound!")
    return
  end
  self._calSettingOptDelegate:Bind(luaobject, callback, ...)
end

function GameSettingSystem:UnBindCalSettingOptDelegate()
  self._calSettingOptDelegate:UnBind()
end

function GameSettingSystem:BindSaveGameSettingDelegate(luaobject, callback, ...)
  if self._saveGameSettingDelegate:IsBinded() then
    _SP.Logger.LogWarn("GameSettingSystem:BindSaveGameSettingDelegate already bound!")
    return
  end
  self._saveGameSettingDelegate:Bind(luaobject, callback, ...)
end

function GameSettingSystem:UnBindSaveGameSettingDelegate()
  self._saveGameSettingDelegate:UnBind()
end

function GameSettingSystem:RegisterInputDeviceChangedDelegate(luaobject, callback, ...)
  return self._onInputDeviceChangedDelegate:Register(luaobject, callback, ...)
end

function GameSettingSystem:UnRegisterInputDeviceChangedDelegate(BindID)
  self._onInputDeviceChangedDelegate:UnRegister(BindID)
end

function GameSettingSystem:RegisterOptionChangedDelegate(luaobject, callback, ...)
  return self._onOptionChangedDelegate:Register(luaobject, callback, ...)
end

function GameSettingSystem:UnRegisterOptionChangedDelegate(BindID)
  self._onOptionChangedDelegate:UnRegister(BindID)
end

function GameSettingSystem:UpdateInputDevice(InputDevice)
  if self._inputDevice ~= InputDevice then
    self._inputDevice = InputDevice
    self:_onValueChanged()
    self._onInputDeviceChangedDelegate:Broadcast(InputDevice)
  end
end

function GameSettingSystem:GetCurrentInputDevice()
  return self._inputDevice
end

function GameSettingSystem:GetAllLocalSettingConst()
  return _SP.SPUtil.MakeDeepConst(self._localSettingUnsaved)
end

function GameSettingSystem:GetAllServerSettingConst()
  return _SP.SPUtil.MakeDeepConst(self._serverSettingUnsaved)
end

function GameSettingSystem:_setSettingSearch(SettingSearch, LocalSetting, bLookUp)
  for Type, Setting in pairs(LocalSetting) do
    for SettingID, _ in pairs(Setting.setting_list) do
      SettingSearch[SettingID] = {SubType = Type}
      if bLookUp then
        self._changedSettingIDLookup[SettingID] = true
      end
    end
  end
end

function GameSettingSystem:_updateLocalSetting(LocalSetting)
  _SP.Logger.Log("GameSettingSystem:_updateLocalSetting")
  self._localSettingUnsavedSearch = {}
  self:_setSettingSearch(self._localSettingUnsavedSearch, LocalSetting, true)
  self._localSetting = LocalSetting
  local dirtyTable = self:ReplaceDirtyData(LocalSetting, ESettingSaveLevel.Local)
  self._localSettingUnsaved = {}
  _SP.DeepCopyTable(dirtyTable, self._localSettingUnsaved)
end

function GameSettingSystem:_updateServerSetting(ServerSetting)
  _SP.Logger.Log("GameSettingSystem _updateServerSetting")
  self._serverSettingUnsavedSearch = {}
  self:_setSettingSearch(self._serverSettingUnsavedSearch, ServerSetting, true)
  self._serverSetting = ServerSetting
  local dirtyTable = self:ReplaceDirtyData(ServerSetting, ESettingSaveLevel.Server)
  self._serverSettingUnsaved = {}
  _SP.DeepCopyTable(dirtyTable, self._serverSettingUnsaved)
end

function GameSettingSystem:ReplaceDirtyData(Settings, ConfigLevel)
  local retTable = {}
  _SP.DeepCopyTable(Settings, retTable)
  for SettingID, Value in pairs(self._dirtySettingIDLookup) do
    if true == Value then
      local Level = self:_getSettingSaveLevel(SettingID)
      if Level == ConfigLevel then
        local Info = self:GetSettingInfo(SettingID)
        if nil ~= Info and nil ~= self._settingConfigTable[SettingID] then
          local SubType = self._settingConfigTable[SettingID].SubType
          if not retTable[SubType] then
            retTable[SubType] = {
              sub_version = 0,
              setting_list = {}
            }
          end
          retTable[SubType].setting_list[SettingID] = {
            value = Info.Value
          }
        end
      end
    end
  end
  return retTable
end

function GameSettingSystem:_applyPendingServerSettings()
  if not next(self._pendingServerSettingsSearch) then
    return
  end
  for SettingID, SearchInfo in pairs(self._pendingServerSettingsSearch) do
    local SubType = SearchInfo.SubType
    local PendingSubTable = self._pendingServerSettings[SubType]
    if PendingSubTable and PendingSubTable.setting_list[SettingID] then
      self:_setSettingUnsaved(SubType, SettingID, PendingSubTable.setting_list[SettingID])
      self._dirtySettingIDLookup[SettingID] = true
      self._changedSettingIDLookup[SettingID] = true
    end
  end
  self._pendingServerSettings = {}
  self._pendingServerSettingsSearch = {}
end

function GameSettingSystem:InitLocalCommonSetting(LocalSetting)
  _SP.Logger.Log("GameSettingSystem:InitLocalCommonSetting")
  if self._bInitLocalCommonSetting then
    _SP.Logger.LogFormat("GameSettingSystem:InitLocalCommonSetting already initialized")
    return
  end
  self._bInitLocalCommonSetting = true
  self:_updateLocalSetting(LocalSetting)
  self:_calOption()
  self:_tryBroadcastSettingChange("Load")
end

function GameSettingSystem:InitServerUserSetting(ServerSetting)
  _SP.Logger.Log("GameSettingSystem:InitServerUserSetting")
  if self._bInitServerUserSetting then
    _SP.Logger.LogFormat("GameSettingSystem:_bInitServerUserSetting already initialized")
    return
  end
  self._bInitServerUserSetting = true
  self:_updateServerSetting(ServerSetting)
  self:_applyPendingServerSettings()
  self:_calOption()
  self:_tryBroadcastSettingChange("Load")
end

function GameSettingSystem:GetSettingValue(SettingID)
  if not self:HasInitialized() then
    _SP.Logger.LogWarn("GameSettingSystem:GetSettingValue: Get value before init. SettingID: %d", SettingID)
    return nil, false
  end
  local SettingSearch, SettingUnsaved = self:_getSettingUnsaved(SettingID)
  if not SettingUnsaved then
    return nil, false
  end
  if not SettingSearch then
    return self:GetSettingDefaultValue(SettingID), true
  end
  local Value = SettingUnsaved[SettingSearch.SubType].setting_list[SettingID].value
  if type(Value) == "table" then
    Value = _SP.SPUtil.MakeDeepConst(Value)
  end
  return Value, false
end

function GameSettingSystem:GetSettingDefaultValue(SettingID)
  local OptionInfo = self:GetSettingOption(SettingID)
  if not OptionInfo then
    _SP.Logger.LogFormat("GameSettingSystem:GetSettingDefaultValue: No option for such setting. SettingID: %d", SettingID)
    return nil
  end
  local Value = OptionInfo.Default
  if type(Value) == "table" then
    Value = _SP.SPUtil.MakeDeepConst(Value)
  end
  return Value
end

function GameSettingSystem:GetSettingInfo(SettingID)
  local SettingSearch, SettingUnsaved = self:_getSettingUnsaved(SettingID)
  if not SettingUnsaved then
    _SP.Logger.LogFormat("GameSettingSystem:GetSettingInfo: Invalid SettingID: %d", SettingID)
    return nil
  end
  if not SettingSearch then
    return {
      Value = self:GetSettingDefaultValue(SettingID)
    }
  end
  local Value = SettingUnsaved[SettingSearch.SubType].setting_list[SettingID].value
  if type(Value) == "table" then
    Value = _SP.SPUtil.MakeDeepConst(Value)
  end
  return {Value = Value}
end

function GameSettingSystem:GetSettingSubVersion(InType, InLevel)
  local version = 0
  local Level = InLevel or ESettingSaveLevel.Local
  local Type = InType
  if Level == ESettingSaveLevel.Local then
    if self._localSettingUnsaved and self._localSettingUnsaved[Type] then
      version = self._localSettingUnsaved[Type].sub_version
    end
  elseif Level == ESettingSaveLevel.Server and self._serverSettingUnsaved and self._serverSettingUnsaved[Type] then
    version = self._serverSettingUnsaved[Type].sub_version
  end
  return version
end

function GameSettingSystem:_clearValue(SettingID)
  _SP.Logger.LogFormat("GameSettingSystem:_clearValue SettingID: %d", SettingID)
  local SettingSearch, SettingUnsaved = self:_getSettingUnsaved(SettingID)
  if not SettingSearch then
    _SP.Logger.LogFormat("GameSettingSystem:_clearValue Invalid Setting. SettingID: %d", SettingID)
    return false
  end
  self:_setSettingUnsaved(SettingSearch.SubType, SettingID, nil)
  self._dirtySettingIDLookup[SettingID] = true
  self._changedSettingIDLookup[SettingID] = true
  return true
end

function GameSettingSystem:_clearAllValue()
  _SP.Logger.Log("GameSettingSystem:_clearAllValue")
  for SettingID, _ in pairs(self._localSettingUnsavedSearch) do
    self._dirtySettingIDLookup[SettingID] = true
    self._changedSettingIDLookup[SettingID] = true
  end
  for SettingID, _ in pairs(self._serverSettingUnsavedSearch) do
    self._dirtySettingIDLookup[SettingID] = true
    self._changedSettingIDLookup[SettingID] = true
  end
  self._localSettingUnsaved = {}
  self._localSettingUnsavedSearch = {}
  self._serverSettingUnsaved = {}
  self._serverSettingUnsavedSearch = {}
end

function GameSettingSystem:_isSameValue(SettingID, A, B)
  local SettingType = self:GetSettingType(SettingID)
  if SettingType == _SP.DataManager.DataEnumTypeConfig.ESettingType.Discrete or SettingType == _SP.DataManager.DataEnumTypeConfig.ESettingType.Float or SettingType == _SP.DataManager.DataEnumTypeConfig.ESettingType.InputKey then
    return A == B
  end
  return false
end

function GameSettingSystem:IsSameAsCurrent(SettingID, Value)
  local CurrentValue = self:GetSettingValue(SettingID)
  if not CurrentValue then
    _SP.Logger.LogFormat("GameSettingSystem:IsSameAsCurrent: Can't find current value! SettingID: %d", SettingID)
    return false
  end
  return self:_isSameValue(SettingID, CurrentValue, Value)
end

function GameSettingSystem:IsSameAsDefault(SettingID, Value)
  local DefaultValue = self:GetSettingDefaultValue(SettingID)
  if not DefaultValue then
    _SP.Logger.LogWarn("GameSettingSystem:IsSameAsDefault: Can't find default value! SettingID: %d", SettingID)
    return false
  end
  return self:_isSameValue(SettingID, DefaultValue, Value)
end

function GameSettingSystem:SetSettingValue(SettingID, Value, bSameForced)
  _SP.Logger.LogFormat("GameSettingSystem:SetSettingValue. SettingID: %s, Value: %s", tostring(SettingID), tostring(Value))
  if not self:HasInitialized() then
    _SP.Logger.LogWarn("GameSettingSystem:SetSettingValue _bInitServerUserSetting is false. Don't set value now.")
    return false
  end
  local OptionInfo = self:GetSettingOption(SettingID)
  if not OptionInfo then
    _SP.Logger.LogWarn("GameSettingSystem:SetSettingValue: No option for such setting! SettingID: %s", tostring(SettingID))
    return false
  end
  if 0 == OptionInfo.bEnable then
    _SP.Logger.LogFormat("GameSettingSystem:SetSettingValue: Setting disabled! SettingID: %d", SettingID)
    return false
  end
  if 0 == OptionInfo.bValid then
    _SP.Logger.LogFormat("GameSettingSystem:SetSettingValue: Setting NotValid! SettingID: %d", SettingID)
    return false
  end
  if not self:_checkValueValid(SettingID, OptionInfo, Value) then
    _SP.Logger.LogWarn("GameSettingSystem:SetSettingValue: Value invalid! SettingID: %d", SettingID)
    return false
  end
  if not bSameForced and self:IsSameAsCurrent(SettingID, Value) then
    _SP.Logger.LogFormat("GameSettingSystem:SetSettingValue: value is the same as current. Don't update value. SettingID: %d", SettingID)
    return false
  end
  local SettingSearch, SettingUnsaved = self:_getSettingUnsaved(SettingID)
  if not SettingUnsaved then
    _SP.Logger.LogFormat("GameSettingSystem:SetSettingValue: Invalid SettingID: %d", SettingID)
    return false
  end
  self:_setSettingUnsaved(self._settingConfigTable[SettingID].SubType, SettingID, {value = Value})
  self._dirtySettingIDLookup[SettingID] = true
  self._changedSettingIDLookup[SettingID] = true
  self:_onValueChanged("Runtime")
  _SP.Logger.LogFormat("GameSettingSystem:SetSettingValue end. SettingID: %s", tostring(SettingID))
  return true
end

function GameSettingSystem:SetSettingValueForce(SettingChanges)
  for Type, Change in pairs(SettingChanges) do
    if self:_setSettingSubVersion(Type, Change.sub_version) then
      for SettingID, SettingInfo in pairs(Change.setting_list) do
        local SettingSearch, SettingUnsaved = self:_getSettingUnsaved(SettingID)
        if not SettingUnsaved then
          _SP.Logger.LogFormat("GameSettingSystem:SetSettingValueForce: Invalid SettingID: %d", SettingID)
          return false
        end
        self:_setSettingUnsaved(Type, SettingID, SettingInfo)
        self._dirtySettingIDLookup[SettingID] = true
        self._changedSettingIDLookup[SettingID] = true
      end
    end
  end
  return true
end

function GameSettingSystem:_checkValueValid(SettingID, OptionInfo, Value)
  local SettingType = self:GetSettingType(SettingID)
  if not SettingType then
    _SP.Logger.LogFormat("GameSettingSystem:_checkValueValid: Can't find setting type. SettingID: %s", tostring(SettingID))
    return false
  end
  if SettingType == _SP.DataManager.DataEnumTypeConfig.ESettingType.Discrete then
    if not math.tointeger(Value) then
      _SP.Logger.LogWarn("GameSettingSystem:_checkValueValid: [Discrete] Value is not integer! SettingID: %d", SettingID)
      return false
    end
    local bOptionEnable = OptionInfo.Option[Value]
    if not bOptionEnable then
      _SP.Logger.LogFormat("GameSettingSystem:_checkValueValid: [Discrete] No such option! SettingID: %d, Value: %d", SettingID, Value)
      return false
    end
    if 0 == bOptionEnable then
      _SP.Logger.LogFormat("GameSettingSystem:_checkValueValid: [Discrete] Option disabled. SettingID: %d, Value: %d", SettingID, Value)
      return false
    end
  elseif SettingType == _SP.DataManager.DataEnumTypeConfig.ESettingType.Float then
    if type(Value) ~= "number" then
      _SP.Logger.LogWarn("GameSettingSystem:_checkValueValid: [Float] Value is not number! SettingID: %d", SettingID)
      return false
    end
    if Value < OptionInfo.Option.Min or Value > OptionInfo.Option.Max then
      _SP.Logger.LogWarn("GameSettingSystem:_checkValueValid: [Float] Value not in range. SettingID: %d, Value: %f, Min: %f, Max: %f", SettingID, Value, OptionInfo.Option.Min, OptionInfo.Option.Max)
      return false
    end
  elseif SettingType == _SP.DataManager.DataEnumTypeConfig.ESettingType.InputKey then
    local bNotOptionWhite = true
    if OptionInfo.Option then
      if not _SP.FindValueKeyInTbl(OptionInfo.Option, Value) then
        _SP.Logger.LogWarn("GameSettingSystem:_checkValueValid: [InputKey] Value not in Option. SettingID: %d, Value: %s", SettingID, tostring(Value))
        return false
      end
      bNotOptionWhite = false
    end
    if OptionInfo.OptionBlacklist and bNotOptionWhite and _SP.FindValueKeyInTbl(OptionInfo.OptionBlacklist, Value) then
      _SP.Logger.LogFormat("GameSettingSystem:_checkValueValid: [InputKey] Value in OptionBlacklist. SettingID: %d, Value: %s", SettingID, tostring(Value))
      return false
    end
    if not UE.EKeys[Value] then
      _SP.Logger.LogFormat("GameSettingSystem:_checkValueValid: Value is not a valid input key! v: %s", tostring(Value))
      return false
    end
  end
  return true
end

function GameSettingSystem:SaveSetting()
  _SP.Logger.Log("GameSettingSystem:SaveSetting")
  local bSaveLocal = false
  local bSaveServer = false
  for SettingID, _ in pairs(self._dirtySettingIDLookup) do
    local SaveLevel = self:_getSettingSaveLevel(SettingID)
    if SaveLevel == ESettingSaveLevel.Local then
      bSaveLocal = true
    elseif SaveLevel == ESettingSaveLevel.Server then
      bSaveServer = true
    end
    if bSaveLocal and bSaveServer then
      break
    end
  end
  self._dirtySettingIDLookup = {}
  if not bSaveLocal and not bSaveServer then
    _SP.Logger.Log("GameSettingSystem:SaveSetting: Nothing need save.")
    return false
  end
  if bSaveLocal and self._localSettingUnsaved then
    self._localSetting = {}
    _SP.DeepCopyTable(self._localSettingUnsaved, self._localSetting)
    self._saveGameSettingDelegate:ExecuteIfBind(ESettingSaveLevel.Local)
    _SP.Logger.Log("GameSettingSystem:SaveSetting: _localSettingUnsaved saved")
  end
  if bSaveServer and self._bInitServerUserSetting and self._serverSettingUnsaved then
    self._serverSetting = {}
    _SP.DeepCopyTable(self._serverSettingUnsaved, self._serverSetting)
    self._saveGameSettingDelegate:ExecuteIfBind(ESettingSaveLevel.Server)
    _SP.Logger.Log("GameSettingSystem:SaveSetting: _serverSettingUnsaved saved")
  end
  return true
end

function GameSettingSystem:RevertAllChanges()
  _SP.Logger.Log("GameSettingSystem:RevertAllChanges")
  local bRevertLocal = false
  local bRevertServer = false
  for SettingID, _ in pairs(self._dirtySettingIDLookup) do
    local SaveLevel = self:_getSettingSaveLevel(SettingID)
    if SaveLevel == ESettingSaveLevel.Local then
      bRevertLocal = true
    elseif SaveLevel == ESettingSaveLevel.Server then
      bRevertServer = true
    end
    if bRevertLocal and bRevertServer then
      break
    end
  end
  if bRevertLocal then
    self._localSettingUnsaved = {}
    self._localSettingUnsavedSearch = {}
    _SP.DeepCopyTable(self._localSetting, self._localSettingUnsaved)
    self:_setSettingSearch(self._localSettingUnsavedSearch, self._localSetting, true)
  end
  if bRevertServer then
    self._serverSettingUnsaved = {}
    self._serverSettingUnsavedSearch = {}
    _SP.DeepCopyTable(self._serverSetting, self._serverSettingUnsaved)
    self:_setSettingSearch(self._serverSettingUnsavedSearch, self._serverSetting, true)
  end
  for SettingID, isDirty in pairs(self._dirtySettingIDLookup) do
    self._changedSettingIDLookup[SettingID] = true
  end
  self._dirtySettingIDLookup = {}
  self:_onValueChanged()
end

function GameSettingSystem:RevertChange(SettingList)
  if SettingList:Length() <= 0 then
    _SP.Logger.LogFormat("GameSettingSystem:RevertChange SettingList Length = 0")
    return
  end
  for _, SettingID in ipairs(SettingList) do
    _SP.Logger.LogFormat("GameSettingSystem:RevertChange SettingID: %s", tostring(SettingID))
    local Setting = self:_getSetting(SettingID)
    local SettingSearch, SettingUnsaved = self:_getSettingUnsaved(SettingID)
    if not (SettingSearch and SettingUnsaved) or not Setting then
      _SP.Logger.LogFormat("GameSettingSystem:RevertChange: Invalid SettingID: %s", tostring(SettingID))
      return
    end
    local SettingItem = Setting[SettingSearch.SubType].setting_list[SettingID]
    self:_setSettingUnsaved(SettingSearch.SubType, SettingID, SettingItem)
    self._dirtySettingIDLookup[SettingID] = false
    self._changedSettingIDLookup[SettingID] = true
  end
  self:_onValueChanged()
end

function GameSettingSystem:ResetToDefault(SettingList)
  if SettingList:Length() <= 0 then
    _SP.Logger.LogFormat("GameSettingSystem:ResetToDefault SettingList Length = 0")
    return
  end
  for _, SettingID in ipairs(SettingList) do
    _SP.Logger.LogFormat("GameSettingSystem:ResetToDefault SettingID: %s", tostring(SettingID))
    self:_clearValue(SettingID)
  end
  self:_onValueChanged()
end

function GameSettingSystem:ResetAllToDefault()
  _SP.Logger.Log("GameSettingSystem:ResetAllToDefault")
  self:_clearAllValue()
  self:_onValueChanged()
end

function GameSettingSystem:GetSettingOption(SettingID)
  if not self._optionInfo then
    return nil
  end
  local OptionInfo = self._optionInfo[SettingID]
  if not OptionInfo then
    _SP.Logger.LogWarn("GameSettingSystem:GetSettingOption: Invalid SettingID: %s", tostring(SettingID))
    return nil
  end
  return _SP.SPUtil.MakeDeepConst(OptionInfo)
end

function GameSettingSystem:GetAllSettingOptions()
  if not self._optionInfo then
    _SP.Logger.LogWarn("GameSettingSystem:GetAllSettingOptions: OptionInfo is nil")
    return nil
  end
  return _SP.SPUtil.MakeDeepConst(self._optionInfo)
end

function GameSettingSystem:SetSettingOption(OptionInfo)
  _SP.Logger.Log("GameSettingSystem:SetSettingOption")
  local OldOption = self._optionInfo
  local CopiedOptionInfo = {}
  _SP.DeepCopyTable(OptionInfo, CopiedOptionInfo)
  self._optionInfo = CopiedOptionInfo
  self:_checkAllOptionValid()
  self:_checkDefaultValueChanged(OldOption)
  self:_resolveConflictValue()
  self._onOptionChangedDelegate:Broadcast()
end

function GameSettingSystem:UpdateOption()
  self:_calOption()
end

function GameSettingSystem:_checkAllOptionValid()
  if not self._optionInfo then
    _SP.Logger.LogWarn("GameSettingSystem:_checkAllOptionValid: Invalid OptionInfo!")
    return
  end
  if not self._settingConfigTable then
    _SP.Logger.LogWarn("GameSettingSystem:_checkAllOptionValid: Invalid SettingConfig!")
    return
  end
  for SettingID, OptionInfo in pairs(self._optionInfo) do
    if not self:_checkOptionValid(SettingID, OptionInfo) then
      self._optionInfo[SettingID] = nil
    end
  end
end

function GameSettingSystem:_checkDefaultValueChanged(OldOption)
  _SP.Logger.Log("GameSettingSystem:_checkDefaultValueChanged")
  for SettingID, OptionInfo in pairs(self._optionInfo) do
    if 0 ~= OptionInfo.bValid and 0 ~= OptionInfo.bEnable then
      local OldOptionInfo = self:_checkOldOptionValue(OldOption, SettingID)
      if OldOptionInfo and not self:_isSameValue(SettingID, OptionInfo.Default, OldOptionInfo.Default) then
        self._changedSettingIDLookup[SettingID] = true
      end
    end
  end
end

function GameSettingSystem:_checkOldOptionValue(OldOption, SettingID)
  if self:_isValueModified(SettingID) then
    return nil
  end
  if not OldOption then
    self._changedSettingIDLookup[SettingID] = true
    return nil
  end
  local OldOptionInfo = OldOption[SettingID]
  if not OldOptionInfo then
    self._changedSettingIDLookup[SettingID] = true
    _SP.Logger.Log("GameSettingSystem:_checkDefaultValueChanged No such setting in old option! SettingID: %s", tostring(SettingID))
    return nil
  end
  return OldOptionInfo
end

function GameSettingSystem:_isValueModified(SettingID)
  local SettingSearch, SettingUnsaved = self:_getSettingUnsaved(SettingID)
  if not SettingSearch then
    return false
  end
  local SettingItem = SettingUnsaved[SettingSearch.SubType].setting_list[SettingID]
  if SettingItem then
    return true
  end
  return false
end

function GameSettingSystem:_checkOptionValid(SettingID, OptionInfo)
  local SettingType = self:GetSettingType(SettingID)
  if not SettingType then
    _SP.Logger.LogFormat("GameSettingSystem:_checkOptionValid: Can't find setting type. SettingID: %s", tostring(SettingID))
    return false
  end
  if not OptionInfo.Default then
    _SP.Logger.LogWarn("GameSettingSystem:_checkOptionValid: OptionInfo.Default is nil! SettingID: %d", SettingID)
    return false
  end
  if SettingType == _SP.DataManager.DataEnumTypeConfig.ESettingType.Discrete then
    local OptionID = self:_getSettingOptionID(SettingID)
    if not OptionID then
      _SP.Logger.LogWarn("GameSettingSystem:_checkOptionValid: Can't find setting option ID. SettingID: %s", tostring(SettingID))
      return false
    end
    if not self._settingTypeDiscreteDisplayTable then
      _SP.Logger.LogWarn("GameSettingSystem:_checkOptionValid: Invalid _settingTypeDiscreteDisplayTable")
      return false
    end
    local DiscreteOptionConfig = self._settingTypeDiscreteDisplayTable[OptionID[1]]
    local OptionNum = #OptionInfo.Option
    local OptionNumInConfig = #DiscreteOptionConfig.OptionDisplay
    if OptionNum ~= OptionNumInConfig then
      _SP.Logger.LogWarn("GameSettingSystem:_checkOptionValid: Option num is not equal to Config! SettingID: %d, OptionNum: %d, OptionNumInConfig: %d", SettingID, OptionNum, OptionNumInConfig)
      return false
    end
  elseif SettingType == _SP.DataManager.DataEnumTypeConfig.ESettingType.Float then
    if not OptionInfo.Option.Min or not OptionInfo.Option.Max then
      _SP.Logger.LogWarn("GameSettingSystem:_checkOptionValid: OptionInfo.Option.Min or OptionInfo.Option.Max is nil! SettingID: %d", SettingID)
      return false
    end
  elseif SettingType == _SP.DataManager.DataEnumTypeConfig.ESettingType.InputKey then
    if OptionInfo.OptionBlacklist then
      if type(OptionInfo.OptionBlacklist) ~= "table" then
        _SP.Logger.LogWarn("GameSettingSystem:_checkOptionValid: OptionInfo.OptionBlacklist is not table! SettingID: %d", SettingID)
        return false
      end
      for _, v in pairs(OptionInfo.OptionBlacklist) do
        if "None" ~= v and not UE.EKeys[v] then
          _SP.Logger.LogWarn("GameSettingSystem:_checkOptionValid: OptionBlacklist contains invalid input key! v: %s", tostring(v))
          return false
        end
      end
    end
    if OptionInfo.Option then
      if type(OptionInfo.Option) ~= "table" then
        _SP.Logger.LogWarn("GameSettingSystem:_checkOptionValid: OptionInfo.Option is not table! SettingID: %d", SettingID)
        return false
      end
      for _, v in pairs(OptionInfo.Option) do
        if "None" ~= v and not UE.EKeys[v] then
          _SP.Logger.LogWarn("GameSettingSystem:_checkOptionValid: Option contains invalid input key! v: %s", tostring(v))
          return false
        end
      end
    end
  end
  if not self:_checkValueValid(SettingID, OptionInfo, OptionInfo.Default) then
    _SP.Logger.LogFormat("GameSettingSystem:_checkOptionValid: OptionInfo.Default invalid! SettingID: %d", SettingID)
    return false
  end
  return true
end

function GameSettingSystem:_resolveConflictValue()
  _SP.Logger.Log("GameSettingSystem:_resolveConflictValue")
  local bResolved = false
  if self._localSettingUnsaved then
    if not bResolved then
      bResolved = self:_doResolveConflictedValue(self._localSettingUnsavedSearch, self._localSettingUnsaved)
    end
  else
    _SP.Logger.Log("GameSettingSystem:_resolveConflictValue: _localSettingUnsaved is nil. Don't resolve local.")
  end
  if self._serverSettingUnsaved then
    if not bResolved then
      bResolved = self:_doResolveConflictedValue(self._serverSettingUnsavedSearch, self._serverSettingUnsaved)
    end
  else
    _SP.Logger.Log("GameSettingSystem:_resolveConflictValue: _serverSettingUnsaved is nil. Don't resolve server.")
  end
  _SP.Logger.LogFormat("GameSettingSystem:_resolveConflictValue: resolve finished. bResolved: %s", tostring(bResolved))
  return bResolved
end

function GameSettingSystem:_doResolveConflictedValue(SettingSearch, SettingList)
  local bResolved = false
  if not self._optionInfo then
    _SP.Logger.LogFormat("GameSettingSystem:_doResolveConflictedValue: _optionInfo is nil")
    return bResolved
  end
  for SettingID, Search in pairs(SettingSearch) do
    local SettingInfo = SettingList[Search.SubType].setting_list[SettingID]
    if self:_CheckConflictedValue(SettingID, SettingInfo.value) then
      bResolved = true
    end
  end
  return bResolved
end

function GameSettingSystem:_CheckConflictedValue(SettingID, value)
  local OptionInfo = self._optionInfo[SettingID]
  if not OptionInfo or 0 == OptionInfo.bValid or 0 == OptionInfo.bEnable then
    self:_clearValue(SettingID)
    return true
  end
  if not self:_checkValueValid(SettingID, OptionInfo, value) then
    _SP.Logger.LogFormat("GameSettingSystem:_CheckConflictedValue: clear on Value Valid at SettingID: %d", SettingID)
    self:_clearValue(SettingID)
    return true
  end
  return false
end

function GameSettingSystem:_getSetting(SettingID)
  local SaveLevel = self:_getSettingSaveLevel(SettingID)
  if SaveLevel == ESettingSaveLevel.Local then
    if not self._localSetting then
      _SP.Logger.LogFormat("GameSettingSystem:_getSetting: _localSetting is nil")
      return nil
    end
    return self._localSetting
  elseif SaveLevel == ESettingSaveLevel.Server then
    if not self._serverSetting then
      _SP.Logger.LogFormat("GameSettingSystem:_getSetting: _serverSetting is nil")
      return nil
    end
    return self._serverSetting
  else
    _SP.Logger.LogFormat("GameSettingSystem:_getSetting: Invalid SettingID: %s", tostring(SettingID))
    return nil
  end
end

function GameSettingSystem:_setSettingSubVersion(Type, verison)
  if self._localSettingUnsaved then
    if verison < self._localSettingUnsaved[Type].sub_version then
      _SP.Logger.LogError("GameSettingSystem:_setSettingSubVersion: local sub_version Error=%s", tostring(verison))
      return false
    end
    self._localSettingUnsaved[Type].sub_version = verison
  end
  if self._serverSettingUnsaved and self._serverSettingUnsaved[Type] then
    if verison < self._serverSettingUnsaved[Type].sub_version then
      _SP.Logger.LogError("GameSettingSystem:_setSettingSubVersion: server sub_version Error=%s", tostring(verison))
      return false
    end
    self._serverSettingUnsaved[Type].sub_version = verison
  end
  return true
end

function GameSettingSystem:_setSettingUnsaved(Type, SettingID, SettingInfo)
  if not Type or "" == Type then
    _SP.Logger.LogError("GameSettingSystem:_setSettingUnsaved SubType is nil")
    return
  end
  local SettingSearch, setting_list
  local SaveLevel = self:_getSettingSaveLevel(SettingID)
  if SaveLevel == ESettingSaveLevel.Local then
    if not self._localSettingUnsaved or not self._localSettingUnsavedSearch then
      return
    end
    SettingSearch = self._localSettingUnsavedSearch
    if not self._localSettingUnsaved[Type] then
      self._localSettingUnsaved[Type] = {
        sub_version = 0,
        setting_list = {}
      }
    end
    setting_list = self._localSettingUnsaved[Type].setting_list
  elseif SaveLevel == ESettingSaveLevel.Server then
    local serverTable = self._serverSettingUnsaved
    local serverSearch = self._serverSettingUnsavedSearch
    if not serverTable or not serverSearch then
      serverTable = self._pendingServerSettings
      serverSearch = self._pendingServerSettingsSearch
    end
    SettingSearch = serverSearch
    if not serverTable[Type] then
      serverTable[Type] = {
        sub_version = 0,
        setting_list = {}
      }
    end
    setting_list = serverTable[Type].setting_list
  end
  if not SettingSearch or not setting_list then
    return
  end
  if SettingSearch[SettingID] then
    if SettingInfo then
      _SP.DeepCopyTable(SettingInfo, setting_list[SettingID])
    else
      SettingSearch[SettingID] = nil
      setting_list[SettingID] = nil
    end
  elseif SettingInfo then
    SettingSearch[SettingID] = {SubType = Type}
    setting_list[SettingID] = {}
    _SP.DeepCopyTable(SettingInfo, setting_list[SettingID])
  end
end

function GameSettingSystem:_getSettingUnsaved(SettingID)
  local SaveLevel = self:_getSettingSaveLevel(SettingID)
  if SaveLevel == ESettingSaveLevel.Local then
    if not self._localSettingUnsaved or not self._localSettingUnsavedSearch then
      return nil, nil
    end
    return self._localSettingUnsavedSearch[SettingID], self._localSettingUnsaved
  elseif SaveLevel == ESettingSaveLevel.Server then
    if not self._serverSettingUnsaved or not self._serverSettingUnsavedSearch then
      return self._pendingServerSettingsSearch[SettingID], self._pendingServerSettings
    end
    return self._serverSettingUnsavedSearch[SettingID], self._serverSettingUnsaved
  else
    _SP.Logger.LogWarn("GameSettingSystem:_getSettingUnsaved: Invalid SettingID: %s", tostring(SettingID))
    return nil, nil
  end
end

function GameSettingSystem:_getSettingSaveLevel(SettingID)
  if not self._settingConfigTable then
    _SP.Logger.LogWarn("GameSettingSystem:_getSettingSaveLevel: Invalid SettingConfigTable")
    return nil
  end
  local SettingConfig = self._settingConfigTable[SettingID]
  if not SettingConfig then
    return nil
  end
  return SettingConfig.SaveLevel
end

function GameSettingSystem:IsServerSetting(SettingID)
  if not self._settingConfigTable then
    _SP.Logger.LogWarn("GameSettingSystem:IsServerSetting: Invalid SettingConfigTable")
    return nil
  end
  local SettingConfig = self._settingConfigTable[SettingID]
  if not SettingConfig then
    _SP.Logger.LogWarn("GameSettingSystem:IsServerSetting: SettingID not in SettingConfigTable SettingID: %s", tostring(SettingID))
    return nil
  end
  return SettingConfig.SaveLevel == ESettingSaveLevel.Server
end

function GameSettingSystem:IsLocalSetting(SettingID)
  if not self._settingConfigTable then
    _SP.Logger.LogWarn("GameSettingSystem:IsLocalSetting: Invalid SettingConfigTable")
    return nil
  end
  local SettingConfig = self._settingConfigTable[SettingID]
  if not SettingConfig then
    _SP.Logger.LogWarn("GameSettingSystem:IsLocalSetting: SettingID not in SettingConfigTable SettingID: %s", tostring(SettingID))
    return nil
  end
  return SettingConfig.SaveLevel == ESettingSaveLevel.Local
end

function GameSettingSystem:GetSettingType(SettingID)
  if not self._settingConfigTable then
    _SP.Logger.LogWarn("GameSettingSystem:GetSettingType: Invalid SettingConfigTable")
    return nil
  end
  local SettingConfig = self._settingConfigTable[SettingID]
  if not SettingConfig then
    _SP.Logger.LogWarn("GameSettingSystem:GetSettingType: Invalid SettingID: %s", tostring(SettingID))
    return nil
  end
  return SettingConfig.Type
end

function GameSettingSystem:_getSettingOptionID(SettingID)
  if not self._settingConfigTable then
    _SP.Logger.LogWarn("GameSettingSystem:_getSettingOptionID: Invalid SettingConfigTable")
    return nil
  end
  local SettingConfig = self._settingConfigTable[SettingID]
  if not SettingConfig then
    _SP.Logger.LogWarn("GameSettingSystem:_getSettingOptionID: Invalid SettingID: %s", tostring(SettingID))
    return nil
  end
  return SettingConfig.OptionID
end

function GameSettingSystem:_onValueChanged(ChangeSource)
  self:_calOption()
  self:_tryBroadcastSettingChange(ChangeSource)
end

function GameSettingSystem:_calOption()
  self._calSettingOptDelegate:ExecuteIfBind()
end

function GameSettingSystem:_tryBroadcastGameSettingCalOption(DefaultOption, LuaObj, OptionCallBack)
  self._onGameSettingCalOptionDelegate:Broadcast(DefaultOption, LuaObj, OptionCallBack)
end

function GameSettingSystem:_tryBroadcastSettingChange(ChangeSource)
  if not next(self._changedSettingIDLookup) then
    return
  end
  self._onGameSettingChangedDelegate:Broadcast(self._changedSettingIDLookup, ChangeSource)
  self._changedSettingIDLookup = {}
end

function GameSettingSystem:GetEmptySetting()
  local EmptySetting = {
    sub_version = 0,
    setting_list = {}
  }
  return EmptySetting
end

function GameSettingSystem:GetEmptySettingItem()
  local SettingItem = {value = nil}
  return SettingItem
end

function GameSettingSystem:GetEmptyCustomSettingItem()
  local SettingItem = {version = 0, value = nil}
  return SettingItem
end

function GameSettingSystem:IsInitServerUserSetting()
  return self._bInitServerUserSetting
end

function GameSettingSystem:IsInitLocalCommonSetting()
  return self._bInitLocalCommonSetting
end

function GameSettingSystem:HasInitialized()
  return self._bInitServerUserSetting or self._bInitLocalCommonSetting
end

function GameSettingSystem:SetGameSettingVersion(SettingVersion)
  self._gameSettingVersion = SettingVersion
end

function GameSettingSystem:GetGameSettingVersion()
  return self._gameSettingVersion
end

function GameSettingSystem:RegisterGameCustomSettingChangedDelegate(...)
  return self._gameCustomSetting:RegisterGameCustomSettingChangedDelegate(...)
end

function GameSettingSystem:UnRegisterGameCustomSettingChangedDelegate(...)
  self._gameCustomSetting:UnRegisterGameCustomSettingChangedDelegate(...)
end

function GameSettingSystem:BindGameCustomSettingSaveDelegate(...)
  self._gameCustomSetting:BindGameCustomSettingSaveDelegate(...)
end

function GameSettingSystem:UnBindGameCustomSettingSaveDelegate()
  self._gameCustomSetting:UnBindGameCustomSettingSaveDelegate()
end

function GameSettingSystem:InitCustomCommonSetting(...)
  self._gameCustomSetting:InitCustomCommonSetting(...)
end

function GameSettingSystem:InitCustomUserSetting(...)
  self._gameCustomSetting:InitCustomUserSetting(...)
end

function GameSettingSystem:SetCustomSetting(Type, CustomSettingID, SettingInfo)
  self._gameCustomSetting:SetCustomSetting(Type, CustomSettingID, SettingInfo)
end

function GameSettingSystem:GetCustomSetting(...)
  return self._gameCustomSetting:GetCustomSetting(...)
end

function GameSettingSystem:GetAllCustomUserSettingConst()
  return self._gameCustomSetting:GetAllCustomUserSettingConst()
end

function GameSettingSystem:GetAllCustomCommonSettingConst()
  return self._gameCustomSetting:GetAllCustomCommonSettingConst()
end

function GameSettingSystem:SetCustomSettingCacheOnly(...)
  self._gameCustomSetting:SetCustomSettingCacheOnly(...)
end

function GameSettingSystem:GetCustomSettingCacheOnly(...)
  return self._gameCustomSetting:GetCustomSettingCacheOnly(...)
end

function GameSettingSystem:GetAllCustomSettingCacheOnlyConst()
  return self._gameCustomSetting:GetAllCustomSettingCacheOnlyConst()
end

function GameSettingSystem:IsInitCustomCommonSetting()
  return self._gameCustomSetting:IsInitCustomCommonSetting()
end

function GameSettingSystem:IsInitCustomUserSetting()
  return self._gameCustomSetting:IsInitCustomUserSetting()
end

function GameSettingSystem:SaveCustomCommonSetting()
  self._gameCustomSetting:SaveCustomCommonSetting()
end

function GameSettingSystem:SaveCustomSettingForTravelToMap()
  self._gameCustomSetting:SaveCustomSettingForTravelToMap()
end

return GameSettingSystem
