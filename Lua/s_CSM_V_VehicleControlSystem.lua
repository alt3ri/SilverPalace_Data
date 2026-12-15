local s_CSM_V_VehicleControlSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_V_VehicleControlSystem:OnConstruct(waitingList)
  self:_ClearPreviewInstIDState()
  self:_ClearHorseShowLifecycleState()
  self._VehicleDataChangedBindID = nil
  self._HorseShowRateConfig = {}
  self._HorseShowFocusScaleDistanceMax = 55
  self._HorseShowRateGM = {}
  self.bUseHorseShowRateGM = false
  self:_LoadHorseShowRateConfig()
  self:_LoadHorseShowCameraConfig()
  local CharacterPawnIDTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterPawnIDTable)
  if nil == CharacterPawnIDTable then
    _SP.Logger.LogCfgError("C_CharacterPawnIDTable", nil, nil, "s_CSM_V_VehicleControlSystem:OnConstruct() CharacterPawnIDTable == nil")
    return
  end
  local CharacterClientTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable)
  if nil == CharacterClientTable then
    _SP.Logger.LogCfgError("C_CharacterClientTable", nil, nil, "s_CSM_V_VehicleControlSystem:OnConstruct() CharacterClientTable == nil")
    return
  end
  if nil == _SP.OwningGameInstance then
    _SP.Logger.LogWarn("s_CSM_V_VehicleControlSystem:OnConstruct OwningGameInstance is nil")
    return
  end
  local GameSystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  if nil == GameSystemManager then
    _SP.Logger.LogWarn("s_CSM_V_VehicleControlSystem:OnConstruct GameSystemManager is nil")
    return
  end
  self.HorsemanshipManager = GameSystemManager:GetGameSystem(UE.USPHorsemanshipManager.StaticClass())
  if nil == self.HorsemanshipManager then
    _SP.Logger.LogWarn("s_CSM_V_VehicleControlSystem:OnConstruct HorsemanshipManager is nil")
    return
  end
  local CharacterIDs = _SP.BaseType.TArray.New()
  local PawnIDs = _SP.BaseType.TArray.New()
  local Offsets = _SP.BaseType.TArray.New()
  local AxisOffset = tonumber(self.SubModuleConfig.HorseShowRotateAxisOffset) or 0
  local VehicleOffsetByPawnID = {}
  VehicleOffsetByPawnID[110001] = _SP.BaseType.FVector:new(-AxisOffset, 0, 0)
  for _, Row in pairs(CharacterPawnIDTable) do
    CharacterIDs:Add(Row.ID)
    PawnIDs:Add(Row.PawnID)
    Offsets:Add(VehicleOffsetByPawnID[Row.PawnID] or _SP.BaseType.FVector:new(0, 0, 0))
  end
  CharacterIDs:Add(110001)
  PawnIDs:Add(110001)
  Offsets:Add(VehicleOffsetByPawnID[110001] or _SP.BaseType.FVector:new(0, 0, 0))
  local HorseShowOffset = VehicleOffsetByPawnID[110001]
  _SP.Logger.LogFormat("[Vehicle][HorseShow] RotateAxisOffset map CharacterID=110001 PawnID=110001 offset=(%s,%s,%s)", tostring(HorseShowOffset.x), tostring(HorseShowOffset.y), tostring(HorseShowOffset.z))
  self.HorsemanshipManager:InitCharacterID2PawnIDMap(_SP.TypeConversion.toUETArray(CharacterIDs), _SP.TypeConversion.toUETArray(PawnIDs), self:_ToUEVectorArray(Offsets))
  local GroupCharacterIDs = _SP.BaseType.TArray.New()
  local GroupNames = _SP.BaseType.TArray.New()
  for _, Row in pairs(CharacterClientTable) do
    if Row.HorseGroupName then
      GroupCharacterIDs:Add(Row.ID)
      GroupNames:Add(Row.HorseGroupName)
    end
  end
  self.HorsemanshipManager:SetCharacterPartGroupName(_SP.TypeConversion.toUETArray(GroupCharacterIDs), _SP.TypeConversion.toUETArray(GroupNames, _SP.TypeConversion.CppBaseType.string))
end

function s_CSM_V_VehicleControlSystem:_LoadHorseShowRateConfig()
  local ConfigTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_VehicleSkinConfig)
  if nil == ConfigTable then
    _SP.Logger.LogCfgError("C_VehicleSkinConfig", nil, nil, "s_CSM_V_VehicleControlSystem:_LoadHorseShowRateConfig ConfigTable == nil")
    return
  end
  for _, ID in pairs(self.SubModuleConfig.HorseShowRateConfigID) do
    local Row = ConfigTable[ID]
    local Rate = Row and tonumber(Row.Param)
    self._HorseShowRateConfig[ID] = type(Rate) == "number" and Rate > 0 and Rate or 1
  end
end

function s_CSM_V_VehicleControlSystem:_LoadHorseShowCameraConfig()
  local ConfigTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_VehicleSkinConfig)
  if nil == ConfigTable then
    _SP.Logger.LogCfgError("C_VehicleSkinConfig", nil, nil, "s_CSM_V_VehicleControlSystem:_LoadHorseShowCameraConfig ConfigTable == nil")
    return
  end
  local ConfigID = self.SubModuleConfig.HorseShowCameraConfigID.FocusScaleDistanceMax
  local Row = ConfigTable[ConfigID]
  local MaxDistance = Row and tonumber(Row.Param)
  if type(MaxDistance) == "number" and MaxDistance > 0 and MaxDistance == MaxDistance and MaxDistance < math.huge then
    self._HorseShowFocusScaleDistanceMax = MaxDistance
    return
  end
  _SP.Logger.LogCfgError("C_VehicleSkinConfig", ConfigID, Row and Row.Param, "s_CSM_V_VehicleControlSystem:_LoadHorseShowCameraConfig invalid focus scale distance max, fallback=55")
end

function s_CSM_V_VehicleControlSystem:_ToUEVectorArray(LuaArray)
  local UEArray = UE.TArray(UE.FVector(0, 0, 0))
  for Index = 1, LuaArray:Length() do
    UEArray:Add(_SP.TypeConversion.toUEVector(LuaArray:Get(Index)))
  end
  return UEArray
end

function s_CSM_V_VehicleControlSystem:OnInitialize(waitingList)
end

function s_CSM_V_VehicleControlSystem:OnInitializeNetworkData(waitingList)
  if self._VehicleDataChangedBindID ~= nil then
    return
  end
  local VehicleDataSystem = self.ParentSubModule and self.ParentSubModule:GetSubModuleSystem("VehicleData") or nil
  if nil == VehicleDataSystem then
    _SP.Logger.LogWarn("s_CSM_V_VehicleControlSystem:OnInitializeNetworkData VehicleDataSystem is unavailable")
    return
  end
  self._VehicleDataChangedBindID = VehicleDataSystem:RegisterVehicleDataChangedDelegate(self, self._OnVehicleDataChanged)
end

function s_CSM_V_VehicleControlSystem:OnActive()
end

function s_CSM_V_VehicleControlSystem:OnClear(waitingList)
end

function s_CSM_V_VehicleControlSystem:OnUnInitialize()
  local VehicleDataSystem = self.ParentSubModule and self.ParentSubModule:GetSubModuleSystem("VehicleData") or nil
  if nil ~= VehicleDataSystem and nil ~= self._VehicleDataChangedBindID then
    VehicleDataSystem:UnRegisterVehicleDataChangedDelegate(self._VehicleDataChangedBindID)
  end
  self._VehicleDataChangedBindID = nil
  if nil ~= self.HorsemanshipManager then
    self.HorsemanshipManager:ResetSystem()
    self.HorsemanshipManager = nil
  end
  self:_ClearPreviewInstIDState()
  self:_ClearHorseShowLifecycleState()
end

function s_CSM_V_VehicleControlSystem:_ClearPreviewInstIDState()
  self._PreviewInstIDBySkinID = {}
  self._NextPreviewInstID = 1
end

function s_CSM_V_VehicleControlSystem:_ClearHorseShowLifecycleState()
  self._HorseShowLifecycleActive = false
  self._EntryEquippedHorseSkinID = nil
  self._CurrentHorseShowSkinID = nil
end

function s_CSM_V_VehicleControlSystem:_GetCurrentEquippedHorseInstanceIDs()
  local VehicleDataSystem = self.ParentSubModule and self.ParentSubModule:GetSubModuleSystem("VehicleData") or nil
  local EquippedVehicle = VehicleDataSystem and VehicleDataSystem:GetEquippedVehicle() or nil
  local VehicleSkinID = EquippedVehicle and EquippedVehicle.id or nil
  if type(VehicleSkinID) ~= "number" or VehicleSkinID <= 0 or 0 ~= VehicleSkinID % 1 then
    return nil, nil
  end
  local HorseSkinManager = self.ParentSubModule and self.ParentSubModule:GetSubModuleSystem("HorseSkinManager") or nil
  local HorseSkinID = HorseSkinManager and HorseSkinManager:GetCharacterSkinPawnIDByVehicleSkinID(VehicleSkinID) or nil
  local SkinData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_VehicleSkinTable, VehicleSkinID)
  local VehicleData = SkinData and _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_VehicleTable, SkinData.VehicleType) or nil
  local HorsePawnID = VehicleData and VehicleData.PawnID or nil
  if type(HorsePawnID) ~= "number" or HorsePawnID <= 0 or 0 ~= HorsePawnID % 1 or type(HorseSkinID) ~= "number" or HorseSkinID <= 0 or 0 ~= HorseSkinID % 1 then
    _SP.Logger.LogError("s_CSM_V_VehicleControlSystem:_GetCurrentEquippedHorseInstanceIDs invalid vehicle config VehicleSkinID=%s PawnID=%s SkinID=%s", tostring(VehicleSkinID), tostring(HorsePawnID), tostring(HorseSkinID))
    return nil, nil
  end
  return HorsePawnID, HorseSkinID
end

function s_CSM_V_VehicleControlSystem:_GetCurrentEquippedHorseSkinID()
  local _, HorseSkinID = self:_GetCurrentEquippedHorseInstanceIDs()
  return HorseSkinID
end

function s_CSM_V_VehicleControlSystem:_ApplyHorseSkin(HorsePawnID, HorseSkinID)
  local HorseModule = self:GetOtherSubModule("Horse")
  if nil == HorseModule or type(HorseModule.ChangeHorseSkin) ~= "function" then
    _SP.Logger.LogWarn("s_CSM_V_VehicleControlSystem:_ApplyHorseSkin Horse module interface is unavailable")
    return false
  end
  local bAccepted = HorseModule:ChangeHorseSkin(HorsePawnID, HorseSkinID)
  return bAccepted
end

function s_CSM_V_VehicleControlSystem:_OnVehicleDataChanged(Reason)
  if Reason ~= self.SubModuleConfig.VehicleDataChangedReason.FullData then
    return
  end
  local HorsePawnID, HorseSkinID = self:_GetCurrentEquippedHorseInstanceIDs()
  if type(HorsePawnID) ~= "number" or HorsePawnID <= 0 or 0 ~= HorsePawnID % 1 or type(HorseSkinID) ~= "number" or HorseSkinID <= 0 or 0 ~= HorseSkinID % 1 then
    return
  end
  self:_ApplyHorseSkin(HorsePawnID, HorseSkinID)
  if self._HorseShowLifecycleActive and self._EntryEquippedHorseSkinID == nil then
    self._EntryEquippedHorseSkinID = HorseSkinID
  end
end

function s_CSM_V_VehicleControlSystem:_IsInstIDInUse(InstID, OwnedVehicleList, IgnoreSkinID)
  for _, VehicleData in ipairs(OwnedVehicleList) do
    if VehicleData.uid == InstID then
      return true
    end
  end
  for SkinID, PreviewInstID in pairs(self._PreviewInstIDBySkinID) do
    if SkinID ~= IgnoreSkinID and PreviewInstID == InstID then
      return true
    end
  end
  return false
end

function s_CSM_V_VehicleControlSystem:_GetOrCreatePreviewInstID(SkinID, OwnedVehicleList)
  local PreviewInstID = self._PreviewInstIDBySkinID[SkinID]
  if type(PreviewInstID) == "number" and PreviewInstID > 0 and not self:_IsInstIDInUse(PreviewInstID, OwnedVehicleList, SkinID) then
    return PreviewInstID
  end
  PreviewInstID = self._NextPreviewInstID
  while self:_IsInstIDInUse(PreviewInstID, OwnedVehicleList, nil) do
    PreviewInstID = PreviewInstID + 1
  end
  self._PreviewInstIDBySkinID[SkinID] = PreviewInstID
  self._NextPreviewInstID = PreviewInstID + 1
  return PreviewInstID
end

function s_CSM_V_VehicleControlSystem:_GetHorsemanshipManager()
  if self.HorsemanshipManager ~= nil then
    return self.HorsemanshipManager
  end
  if nil == _SP.OwningGameInstance then
    _SP.Logger.LogWarn("s_CSM_V_VehicleControlSystem:_GetHorsemanshipManager OwningGameInstance is nil")
    return nil
  end
  local GameSystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  if nil == GameSystemManager then
    _SP.Logger.LogWarn("s_CSM_V_VehicleControlSystem:_GetHorsemanshipManager GameSystemManager is nil")
    return nil
  end
  local HorsemanshipManager = GameSystemManager:GetGameSystem(UE.USPHorsemanshipManager.StaticClass())
  if nil == HorsemanshipManager then
    _SP.Logger.LogWarn("s_CSM_V_VehicleControlSystem:_GetHorsemanshipManager HorsemanshipManager is nil")
  end
  return HorsemanshipManager
end

function s_CSM_V_VehicleControlSystem:InitHorseShow()
  if self._HorseShowLifecycleActive then
    return
  end
  if self.HorsemanshipManager == nil then
    _SP.Logger.LogWarn("s_CSM_V_VehicleControlSystem:InitHorseShow HorsemanshipManager is nil")
    return
  end
  self.HorsemanshipManager:OnLuaDriverInitialize()
  self.HorsemanshipManager:InitHorsemanship(self._HorseShowFocusScaleDistanceMax)
  self._HorseShowLifecycleActive = true
  self._EntryEquippedHorseSkinID = self:_GetCurrentEquippedHorseSkinID()
end

function s_CSM_V_VehicleControlSystem:SetHorseShow(SkinID)
  if type(SkinID) ~= "number" or SkinID <= 0 or 0 ~= SkinID % 1 then
    _SP.Logger.LogWarn("s_CSM_V_VehicleControlSystem:SetHorseShow invalid SkinID: %s", tostring(SkinID))
    return
  end
  local SkinData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_VehicleSkinTable, SkinID)
  if nil == SkinData then
    _SP.Logger.LogWarn("s_CSM_V_VehicleControlSystem:SetHorseShow skin data not found, SkinID: %s", tostring(SkinID))
    return
  end
  if "number" ~= type(SkinData.CharaterSkinPawnID) or SkinData.CharaterSkinPawnID <= 0 then
    _SP.Logger.LogWarn("s_CSM_V_VehicleControlSystem:SetHorseShow invalid CharaterSkinPawnID, SkinID: %s", tostring(SkinID))
    return
  end
  local VehicleDataConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_VehicleTable, SkinData.VehicleType)
  if nil == VehicleDataConfig then
    _SP.Logger.LogWarn("s_CSM_V_VehicleControlSystem:SetHorseShow vehicle config not found, VehicleType: %s", tostring(SkinData.VehicleType))
    return
  end
  if "number" ~= type(VehicleDataConfig.PawnID) or VehicleDataConfig.PawnID <= 0 then
    _SP.Logger.LogWarn("s_CSM_V_VehicleControlSystem:SetHorseShow invalid PawnID, VehicleType: %s", tostring(SkinData.VehicleType))
    return
  end
  local VehicleDataSystem = self.ParentSubModule and self.ParentSubModule:GetSubModuleSystem("VehicleData")
  local OwnedVehicleList = nil ~= VehicleDataSystem and VehicleDataSystem:GetOwnedVehicleList() or nil
  if type(OwnedVehicleList) ~= "table" then
    _SP.Logger.LogWarn("s_CSM_V_VehicleControlSystem:SetHorseShow owned vehicle list is unavailable, SkinID: %s", tostring(SkinID))
    return
  end
  local InstID
  for _, VehicleData in ipairs(OwnedVehicleList) do
    if VehicleData.id == SkinID and "number" == type(VehicleData.uid) and VehicleData.uid > 0 and 0 == VehicleData.uid % 1 then
      InstID = VehicleData.uid
      break
    end
  end
  local HorsemanshipManager = self:_GetHorsemanshipManager()
  if nil == HorsemanshipManager then
    return
  end
  if nil == InstID then
    InstID = self:_GetOrCreatePreviewInstID(SkinID, OwnedVehicleList)
  end
  local CharacterIDData = UE.FSPCharacterIDData()
  CharacterIDData.InstID = InstID
  CharacterIDData.CharacterID = VehicleDataConfig.PawnID
  CharacterIDData.SkinID = SkinID
  CharacterIDData.SkinIndex = SkinData.CharaterSkinPawnID
  self._CurrentHorseShowSkinID = SkinID
  _SP.Logger.LogFormat("[Vehicle][HorseShow] SetHorseShow CharacterID=%s PawnID=%s SkinIndex=%s", tostring(CharacterIDData.CharacterID), tostring(VehicleDataConfig.PawnID), tostring(CharacterIDData.SkinIndex))
  HorsemanshipManager:SetHorseShow(CharacterIDData)
end

function s_CSM_V_VehicleControlSystem:RestoreEquippedHorseShow()
  local VehicleDataSystem = self.ParentSubModule and self.ParentSubModule:GetSubModuleSystem("VehicleData") or nil
  local EquippedVehicle = nil ~= VehicleDataSystem and VehicleDataSystem:GetEquippedVehicle() or nil
  local EquippedSkinID = nil ~= EquippedVehicle and EquippedVehicle.id or nil
  if type(EquippedSkinID) ~= "number" or EquippedSkinID <= 0 or 0 ~= EquippedSkinID % 1 then
    _SP.Logger.LogWarn("s_CSM_V_VehicleControlSystem:RestoreEquippedHorseShow equipped skin is unavailable")
    return false
  end
  if self._CurrentHorseShowSkinID == EquippedSkinID then
    return true
  end
  if nil == self:_GetHorsemanshipManager() then
    return false
  end
  self:_ClearPreviewInstIDState()
  self:SetHorseShow(EquippedSkinID)
  return self._CurrentHorseShowSkinID == EquippedSkinID
end

function s_CSM_V_VehicleControlSystem:_RefreshHorseShowRotateAxisOffset()
  if self.HorsemanshipManager == nil then
    return false
  end
  local CharacterPawnIDTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterPawnIDTable)
  if nil == CharacterPawnIDTable then
    return false
  end
  local CharacterIDs = _SP.BaseType.TArray.New()
  local PawnIDs = _SP.BaseType.TArray.New()
  local Offsets = _SP.BaseType.TArray.New()
  local AxisOffset = tonumber(self.SubModuleConfig.HorseShowRotateAxisOffset) or 0
  for _, Row in pairs(CharacterPawnIDTable) do
    CharacterIDs:Add(Row.ID)
    PawnIDs:Add(Row.PawnID)
    Offsets:Add(_SP.BaseType.FVector:new(Row.PawnID == 110001 and -AxisOffset or 0, 0, 0))
  end
  CharacterIDs:Add(110001)
  PawnIDs:Add(110001)
  Offsets:Add(_SP.BaseType.FVector:new(-AxisOffset, 0, 0))
  self.HorsemanshipManager:InitCharacterID2PawnIDMap(_SP.TypeConversion.toUETArray(CharacterIDs), _SP.TypeConversion.toUETArray(PawnIDs), self:_ToUEVectorArray(Offsets))
  if type(self._CurrentHorseShowSkinID) == "number" and self._CurrentHorseShowSkinID > 0 then
    self.HorsemanshipManager:ResetSystem()
    self:SetHorseShow(self._CurrentHorseShowSkinID)
  end
  return true
end

function s_CSM_V_VehicleControlSystem:ResetHorseShow()
  local HorsemanshipManager = self:_GetHorsemanshipManager()
  if nil ~= HorsemanshipManager then
    HorsemanshipManager:ResetSystem()
  end
  self:_ClearPreviewInstIDState()
  local EntryEquippedHorseSkinID = self._EntryEquippedHorseSkinID
  local bLifecycleActive = self._HorseShowLifecycleActive
  self:_ClearHorseShowLifecycleState()
  if not bLifecycleActive then
    return
  end
  local CurrentHorsePawnID, CurrentHorseSkinID = self:_GetCurrentEquippedHorseInstanceIDs()
  if nil == CurrentHorsePawnID or nil == CurrentHorseSkinID or CurrentHorseSkinID == EntryEquippedHorseSkinID then
    return
  end
  self:_ApplyHorseSkin(CurrentHorsePawnID, CurrentHorseSkinID)
end

function s_CSM_V_VehicleControlSystem:SetFocusShow(InIsFocus)
  local HorsemanshipManager = self:_GetHorsemanshipManager()
  if nil ~= HorsemanshipManager then
    HorsemanshipManager:SetFocusShow(InIsFocus)
  end
end

function s_CSM_V_VehicleControlSystem:RotateCharacterByDelta(DeltaX, InputDevice)
  local HorsemanshipManager = self:_GetHorsemanshipManager()
  if nil ~= HorsemanshipManager then
    local Rate = self:GetHorseShowRotateRate(InputDevice)
    local EffectiveDelta = DeltaX * Rate
    _SP.Logger.LogFormat("[Vehicle][HorseShow] Rotate raw=%s device=%s rate=%s effective=%s", tostring(DeltaX), tostring(self:_GetHorseShowInputDevice(InputDevice)), tostring(Rate), tostring(EffectiveDelta))
    HorsemanshipManager:RotateCharacterByDelta(EffectiveDelta)
  end
end

function s_CSM_V_VehicleControlSystem:ScaleCharacterByDelta(DeltaX, InputDevice)
  local HorsemanshipManager = self:_GetHorsemanshipManager()
  if nil ~= HorsemanshipManager then
    local Rate = self:GetHorseShowScaleRate(InputDevice)
    local EffectiveDelta = DeltaX * Rate
    _SP.Logger.LogFormat("[Vehicle][HorseShow] Scale raw=%s device=%s rate=%s effective=%s", tostring(DeltaX), tostring(self:_GetHorseShowInputDevice(InputDevice)), tostring(Rate), tostring(EffectiveDelta))
    HorsemanshipManager:ScaleCharacterByDelta(EffectiveDelta)
  end
end

function s_CSM_V_VehicleControlSystem:_GetHorseShowInputDevice(InputDevice)
  InputDevice = tonumber(InputDevice) or _SP.GameSettingSystem and _SP.GameSettingSystem:GetCurrentInputDevice() or UE.EHardwareDevicePrimaryType.KeyboardAndMouse
  if InputDevice == UE.EHardwareDevicePrimaryType.Gamepad or InputDevice == UE.EHardwareDevicePrimaryType.Touch then
    return InputDevice
  end
  return UE.EHardwareDevicePrimaryType.KeyboardAndMouse
end

function s_CSM_V_VehicleControlSystem:GetHorseShowRotateRate(InputDevice)
  local Device = self:_GetHorseShowInputDevice(InputDevice)
  local GMField = Device == UE.EHardwareDevicePrimaryType.Gamepad and "GamepadRotate" or Device == UE.EHardwareDevicePrimaryType.Touch and "TouchRotate" or "MouseRotate"
  if self.bUseHorseShowRateGM then
    local GMRate = self._HorseShowRateGM[GMField]
    if type(GMRate) == "number" and GMRate > 0 then
      return GMRate
    end
  end
  local ConfigID = self.SubModuleConfig.HorseShowRateConfigID[GMField]
  return self._HorseShowRateConfig[ConfigID] or 1
end

function s_CSM_V_VehicleControlSystem:GetHorseShowScaleRate(InputDevice)
  local Device = self:_GetHorseShowInputDevice(InputDevice)
  local GMField = Device == UE.EHardwareDevicePrimaryType.Gamepad and "GamepadScale" or Device == UE.EHardwareDevicePrimaryType.Touch and "TouchScale" or "MouseScale"
  if self.bUseHorseShowRateGM then
    local GMRate = self._HorseShowRateGM[GMField]
    if type(GMRate) == "number" and GMRate > 0 then
      return GMRate
    end
  end
  local ConfigID = self.SubModuleConfig.HorseShowRateConfigID[GMField]
  return self._HorseShowRateConfig[ConfigID] or 1
end

function s_CSM_V_VehicleControlSystem:SetHorseShowRotateRate(Rate, InputDevice)
  if not self.bUseHorseShowRateGM or type(Rate) ~= "number" or Rate <= 0 then
    return false
  end
  local Device = self:_GetHorseShowInputDevice(InputDevice)
  local Field = Device == UE.EHardwareDevicePrimaryType.Gamepad and "GamepadRotate" or Device == UE.EHardwareDevicePrimaryType.Touch and "TouchRotate" or "MouseRotate"
  self._HorseShowRateGM[Field] = Rate
  return true
end

function s_CSM_V_VehicleControlSystem:SetHorseShowScaleRates(MouseRate, GamepadRate, TouchRate)
  if not self.bUseHorseShowRateGM then
    return false
  end
  if nil ~= MouseRate and (type(MouseRate) ~= "number" or MouseRate <= 0) or nil ~= GamepadRate and (type(GamepadRate) ~= "number" or GamepadRate <= 0) or nil ~= TouchRate and (type(TouchRate) ~= "number" or TouchRate <= 0) then
    return false
  end
  if nil ~= MouseRate then
    self._HorseShowRateGM.MouseScale = MouseRate
  end
  if nil ~= GamepadRate then
    self._HorseShowRateGM.GamepadScale = GamepadRate
  end
  if nil ~= TouchRate then
    self._HorseShowRateGM.TouchScale = TouchRate
  end
  return true
end

function s_CSM_V_VehicleControlSystem:SetHorseShowRotateAxisOffset(Offset)
  if type(Offset) ~= "number" then
    return false
  end
  self.SubModuleConfig.HorseShowRotateAxisOffset = Offset
  return self:_RefreshHorseShowRotateAxisOffset()
end

function s_CSM_V_VehicleControlSystem:GetHorseShowRotateAxisOffset()
  local Offset = self.SubModuleConfig and tonumber(self.SubModuleConfig.HorseShowRotateAxisOffset)
  return Offset or 0
end

function s_CSM_V_VehicleControlSystem:SetHorseShowRotateRates(MouseRate, GamepadRate, TouchRate)
  if not self.bUseHorseShowRateGM then
    return false
  end
  if nil ~= MouseRate and (type(MouseRate) ~= "number" or MouseRate <= 0) or nil ~= GamepadRate and (type(GamepadRate) ~= "number" or GamepadRate <= 0) or nil ~= TouchRate and (type(TouchRate) ~= "number" or TouchRate <= 0) then
    return false
  end
  if nil ~= MouseRate then
    self._HorseShowRateGM.MouseRotate = MouseRate
  end
  if nil ~= GamepadRate then
    self._HorseShowRateGM.GamepadRotate = GamepadRate
  end
  if nil ~= TouchRate then
    self._HorseShowRateGM.TouchRotate = TouchRate
  end
  return true
end

function s_CSM_V_VehicleControlSystem:SetHorseShowRateGMEnabled(bEnabled)
  self.bUseHorseShowRateGM = true == bEnabled
  return true
end

function s_CSM_V_VehicleControlSystem:IsHorseShowRateGMEnabled()
  return self.bUseHorseShowRateGM == true
end

return s_CSM_V_VehicleControlSystem
