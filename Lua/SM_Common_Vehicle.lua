local SM_Common_Vehicle = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_Vehicle.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Vehicle/SMC_Common_Vehicle"):New()
SM_Common_Vehicle.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Vehicle/SL_Common_Vehicle"):New()

function SM_Common_Vehicle:OnInitialize(MainModuleConfig)
end

function SM_Common_Vehicle:OnUnInitialize()
end

function SM_Common_Vehicle:GetHorseSkillTreeRedDotState()
  local System = self:GetSubModuleSystem("HorseSkillRedDot")
  if nil == System then
    return false, false
  end
  return System:GetHorseSkillTreeRedDotState()
end

function SM_Common_Vehicle:RefreshHorseSkillTreeRedDot()
  local System = self:GetSubModuleSystem("HorseSkillRedDot")
  if nil == System then
    return false, false
  end
  return System:RefreshHorseSkillRedDot()
end

function SM_Common_Vehicle:GetHorseSkillRedDotInfos()
  local System = self:GetSubModuleSystem("HorseSkillRedDot")
  return nil ~= System and System:GetHorseSkillRedDotInfos() or {}
end

function SM_Common_Vehicle:TrackDataReport_Mount_Switch(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local track_config = self.SubModuleConfig.MountTrackConfig
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID(track_config.ActionName.Switch)
  event_data.source = tostring(Params.source or "")
  event_data.mount_id = tostring(Params.mount_id or "")
  event_data.mount_uid = tostring(Params.mount_uid or "")
  event_data.current_tab = tonumber(Params.current_tab) or track_config.Tab.Unknown
  event_data.old_tab = tonumber(Params.old_tab) or track_config.Tab.Unknown
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Mount, config.SubCategoryType.Mount_Switch, event_data)
end

function SM_Common_Vehicle:TrackDataReport_Mount_AttrEnter(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local track_config = self.SubModuleConfig.MountTrackConfig
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID(track_config.ActionName.Attr)
  event_data.mount_id = tostring(Params.mount_id or "")
  event_data.is_owned = tonumber(Params.is_owned) or track_config.Owned.Unowned
  event_data.mount_uid = tostring(Params.mount_uid or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Mount, config.SubCategoryType.Mount_Attr_Enter, event_data)
end

function SM_Common_Vehicle:TrackDataReport_Mount_Attr(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local track_config = self.SubModuleConfig.MountTrackConfig
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID(track_config.ActionName.AttrClick)
  event_data.mount_id = tostring(Params.mount_id or "")
  event_data.is_owned = tonumber(Params.is_owned) or track_config.Owned.Unowned
  event_data.mount_uid = tostring(Params.mount_uid or "")
  event_data.mount_info = tostring(Params.mount_info or "")
  event_data.button_name = tostring(Params.button_name or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Mount, config.SubCategoryType.Mount_Attr, event_data)
end

function SM_Common_Vehicle:TrackDataReport_Mount_AttrLeave(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local track_config = self.SubModuleConfig.MountTrackConfig
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:GetActionID(track_config.ActionName.Attr) or track_config.InvalidActionID
  event_data.mount_id = tostring(Params.mount_id or "")
  event_data.is_owned = tonumber(Params.is_owned) or track_config.Owned.Unowned
  event_data.mount_uid = tostring(Params.mount_uid or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Mount, config.SubCategoryType.Mount_Attr_Leave, event_data)
end

function SM_Common_Vehicle:TrackDataReport_Mount_ShowEnter(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local track_config = self.SubModuleConfig.MountTrackConfig
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID(track_config.ActionName.Show)
  event_data.mount_id = tostring(Params.mount_id or "")
  event_data.is_owned = tonumber(Params.is_owned) or track_config.Owned.Unowned
  event_data.mount_uid = tostring(Params.mount_uid or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Mount, config.SubCategoryType.Mount_Show_Enter, event_data)
end

function SM_Common_Vehicle:TrackDataReport_Mount_Show(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local track_config = self.SubModuleConfig.MountTrackConfig
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID(track_config.ActionName.ShowClick)
  event_data.mount_id = tostring(Params.mount_id or "")
  event_data.mount_uid = tostring(Params.mount_uid or "")
  event_data.is_owned = tonumber(Params.is_owned) or track_config.Owned.Unowned
  event_data.skin_id = tostring(Params.skin_id or "")
  event_data.button_name = tostring(Params.button_name or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Mount, config.SubCategoryType.Mount_Show, event_data)
end

function SM_Common_Vehicle:TrackDataReport_Mount_ShowLeave(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local track_config = self.SubModuleConfig.MountTrackConfig
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:GetActionID(track_config.ActionName.Show) or track_config.InvalidActionID
  event_data.mount_id = tostring(Params.mount_id or "")
  event_data.is_owned = tonumber(Params.is_owned) or track_config.Owned.Unowned
  event_data.mount_uid = tostring(Params.mount_uid or "")
  event_data.skin_id = tostring(Params.skin_id or "")
  event_data.skin_id_before = tostring(Params.skin_id_before or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Mount, config.SubCategoryType.Mount_Show_Leave, event_data)
end

function SM_Common_Vehicle:OnProtocolErrorCode(ErrorCode)
  _SP.Logger.LogWarn("Protocol error code: %s, message: %s", tostring(ErrorCode), _SP.NetWork:GetErrorMessage(ErrorCode))
  local PopupModule = self:GetOtherSubModule("Popup")
  if nil == PopupModule then
    return
  end
  PopupModule:ShowErrorCodeToast(ErrorCode)
end

function SM_Common_Vehicle:Request_VehicleData()
  local VehicleDataSystem = self:GetSubModuleSystem("VehicleData")
  return nil ~= VehicleDataSystem and VehicleDataSystem:Request_VehicleData() or false
end

function SM_Common_Vehicle:Request_ChangeVehicle(UID, SkinID)
  local VehicleDataSystem = self:GetSubModuleSystem("VehicleData")
  return nil ~= VehicleDataSystem and VehicleDataSystem:Request_ChangeVehicle(UID, SkinID) or false
end

function SM_Common_Vehicle:IsVehicleDataReady()
  local VehicleDataSystem = self:GetSubModuleSystem("VehicleData")
  return nil ~= VehicleDataSystem and VehicleDataSystem:IsVehicleDataReady() or false
end

function SM_Common_Vehicle:IsHorseSkinOwnedByItemID(ItemID)
  local VehicleDataSystem = self:GetSubModuleSystem("VehicleData")
  return nil ~= VehicleDataSystem and VehicleDataSystem:IsHorseSkinOwnedByItemID(ItemID) or false
end

function SM_Common_Vehicle:GetEquippedVehicle()
  local VehicleDataSystem = self:GetSubModuleSystem("VehicleData")
  return nil ~= VehicleDataSystem and VehicleDataSystem:GetEquippedVehicle() or nil
end

function SM_Common_Vehicle:GetOwnedVehicleByUID(UID)
  local VehicleDataSystem = self:GetSubModuleSystem("VehicleData")
  return nil ~= VehicleDataSystem and VehicleDataSystem:GetOwnedVehicleByUID(UID) or nil
end

function SM_Common_Vehicle:GetOwnedVehicleList()
  local VehicleDataSystem = self:GetSubModuleSystem("VehicleData")
  return nil ~= VehicleDataSystem and VehicleDataSystem:GetOwnedVehicleList() or nil
end

function SM_Common_Vehicle:GetAllVehicleList()
  local VehicleDataSystem = self:GetSubModuleSystem("VehicleData")
  return nil ~= VehicleDataSystem and VehicleDataSystem:GetAllVehicleList() or nil
end

function SM_Common_Vehicle:GetVehicleDataSnapshot()
  local VehicleDataSystem = self:GetSubModuleSystem("VehicleData")
  return nil ~= VehicleDataSystem and VehicleDataSystem:GetVehicleDataSnapshot() or nil
end

function SM_Common_Vehicle:RegisterVehicleDataChangedDelegate(LuaObject, Callback, ...)
  local VehicleDataSystem = self:GetSubModuleSystem("VehicleData")
  return nil ~= VehicleDataSystem and VehicleDataSystem:RegisterVehicleDataChangedDelegate(LuaObject, Callback, ...) or nil
end

function SM_Common_Vehicle:UnRegisterVehicleDataChangedDelegate(BindID)
  local VehicleDataSystem = self:GetSubModuleSystem("VehicleData")
  if nil ~= VehicleDataSystem then
    VehicleDataSystem:UnRegisterVehicleDataChangedDelegate(BindID)
  end
end

function SM_Common_Vehicle:RebuildHorseMountSkillSnapshot()
  local VehicleAbilityModifier = self:GetSubModuleSystem("VehicleAbilityModifier")
  if nil == VehicleAbilityModifier then
    _SP.Logger.LogWarn("SM_Common_Vehicle:RebuildHorseMountSkillSnapshot VehicleAbilityModifier is nil")
    return false
  end
  return VehicleAbilityModifier:RebuildSnapshotFromTree()
end

function SM_Common_Vehicle:GetHorseMountSkillLevel(EffectTypeName)
  local VehicleAbilityModifier = self:GetSubModuleSystem("VehicleAbilityModifier")
  if nil == VehicleAbilityModifier then
    _SP.Logger.LogWarn("SM_Common_Vehicle:GetHorseMountSkillLevel VehicleAbilityModifier is nil")
    return nil
  end
  return VehicleAbilityModifier:GetHorseMountSkillLevel(EffectTypeName)
end

function SM_Common_Vehicle:IsHorseMountSkillAvailable(EffectTypeID)
  local VehicleAbilityModifier = self:GetSubModuleSystem("VehicleAbilityModifier")
  if nil == VehicleAbilityModifier then
    _SP.Logger.LogWarn("SM_Common_Vehicle:IsHorseMountSkillAvailable VehicleAbilityModifier is nil")
    return false
  end
  return VehicleAbilityModifier:IsHorseMountSkillAvailable(EffectTypeID)
end

function SM_Common_Vehicle:SetHorseMountSkillExternalValue(SystemName, Variable, Value)
  local VehicleAbilityModifier = self:GetSubModuleSystem("VehicleAbilityModifier")
  if nil == VehicleAbilityModifier then
    _SP.Logger.LogWarn("SM_Common_Vehicle:SetHorseMountSkillExternalValue VehicleAbilityModifier is nil")
    return false
  end
  return VehicleAbilityModifier:SetHorseMountSkillExternalValue(SystemName, Variable, Value)
end

function SM_Common_Vehicle:SetHorseMountSkillExternalValues(SystemName, KeyValueTable)
  local VehicleAbilityModifier = self:GetSubModuleSystem("VehicleAbilityModifier")
  if nil == VehicleAbilityModifier then
    _SP.Logger.LogWarn("SM_Common_Vehicle:SetHorseMountSkillExternalValues VehicleAbilityModifier is nil")
    return false
  end
  return VehicleAbilityModifier:SetHorseMountSkillExternalValues(SystemName, KeyValueTable)
end

function SM_Common_Vehicle:PreloadVehicleSequence(WaitingList, SequenceID)
  local VehicleSequenceManager = self:GetSubModuleSystem("VehicleSequenceManager")
  if nil == VehicleSequenceManager then
    _SP.Logger.LogError("SM_Common_Vehicle:PreloadVehicleSequence VehicleSequenceManager is nil")
    return false
  end
  return VehicleSequenceManager:PreloadVehicleSequence(WaitingList, SequenceID)
end

function SM_Common_Vehicle:UnloadVehicleSequence(WaitingList, SequenceID)
  local VehicleSequenceManager = self:GetSubModuleSystem("VehicleSequenceManager")
  if nil == VehicleSequenceManager then
    _SP.Logger.LogError("SM_Common_Vehicle:UnloadVehicleSequence VehicleSequenceManager is nil")
    return false
  end
  return VehicleSequenceManager:UnloadVehicleSequence(WaitingList, SequenceID)
end

function SM_Common_Vehicle:OpenVehicleSequence(SequenceID)
  local VehicleSequenceManager = self:GetSubModuleSystem("VehicleSequenceManager")
  if nil == VehicleSequenceManager then
    _SP.Logger.LogError("SM_Common_Vehicle:OpenVehicleSequence VehicleSequenceManager is nil")
    return false
  end
  return VehicleSequenceManager:OpenVehicleSequence(SequenceID)
end

function SM_Common_Vehicle:SwitchHorseTeamState(StateID)
  local VehicleSequenceManager = self:GetSubModuleSystem("VehicleSequenceManager")
  if nil == VehicleSequenceManager then
    _SP.Logger.LogError("SM_Common_Vehicle:SwitchHorseTeamState VehicleSequenceManager is nil")
    return false
  end
  return VehicleSequenceManager:SwitchHorseTeamState(StateID)
end

function SM_Common_Vehicle:InitHorseShow()
  local VehicleControlSystem = self:GetSubModuleSystem("VehicleControlSystem")
  if nil ~= VehicleControlSystem then
    VehicleControlSystem:InitHorseShow()
  end
end

function SM_Common_Vehicle:SetHorseShow(SkinID)
  local VehicleControlSystem = self:GetSubModuleSystem("VehicleControlSystem")
  if nil ~= VehicleControlSystem then
    VehicleControlSystem:SetHorseShow(SkinID)
  end
end

function SM_Common_Vehicle:RestoreEquippedHorseShow()
  local VehicleControlSystem = self:GetSubModuleSystem("VehicleControlSystem")
  if nil == VehicleControlSystem then
    _SP.Logger.LogWarn("SM_Common_Vehicle:RestoreEquippedHorseShow VehicleControlSystem is nil")
    return false
  end
  return VehicleControlSystem:RestoreEquippedHorseShow() == true
end

function SM_Common_Vehicle:ResetHorseShow()
  local VehicleControlSystem = self:GetSubModuleSystem("VehicleControlSystem")
  if nil ~= VehicleControlSystem then
    VehicleControlSystem:ResetHorseShow()
  end
end

function SM_Common_Vehicle:SetFocusShow(InIsFocus)
  local VehicleControlSystem = self:GetSubModuleSystem("VehicleControlSystem")
  if nil ~= VehicleControlSystem then
    VehicleControlSystem:SetFocusShow(InIsFocus)
  end
end

function SM_Common_Vehicle:RotateCharacterByDelta(DeltaX, InputDevice)
  local VehicleControlSystem = self:GetSubModuleSystem("VehicleControlSystem")
  if nil ~= VehicleControlSystem then
    VehicleControlSystem:RotateCharacterByDelta(DeltaX, InputDevice)
  end
end

function SM_Common_Vehicle:ScaleCharacterByDelta(DeltaX, InputDevice)
  local VehicleControlSystem = self:GetSubModuleSystem("VehicleControlSystem")
  if nil ~= VehicleControlSystem then
    VehicleControlSystem:ScaleCharacterByDelta(DeltaX, InputDevice)
  end
end

function SM_Common_Vehicle:GetHorseShowScaleRate(InputDevice)
  local VehicleControlSystem = self:GetSubModuleSystem("VehicleControlSystem")
  if nil == VehicleControlSystem then
    return 1
  end
  return VehicleControlSystem:GetHorseShowScaleRate(InputDevice)
end

function SM_Common_Vehicle:SetHorseShowScaleRates(MouseRate, GamepadRate, TouchRate)
  local VehicleControlSystem = self:GetSubModuleSystem("VehicleControlSystem")
  return nil ~= VehicleControlSystem and VehicleControlSystem:SetHorseShowScaleRates(MouseRate, GamepadRate, TouchRate) or false
end

function SM_Common_Vehicle:SetHorseShowRateGMEnabled(bEnabled)
  local VehicleControlSystem = self:GetSubModuleSystem("VehicleControlSystem")
  return nil ~= VehicleControlSystem and VehicleControlSystem:SetHorseShowRateGMEnabled(bEnabled) or false
end

function SM_Common_Vehicle:IsHorseShowRateGMEnabled()
  local VehicleControlSystem = self:GetSubModuleSystem("VehicleControlSystem")
  return nil ~= VehicleControlSystem and VehicleControlSystem:IsHorseShowRateGMEnabled() or false
end

function SM_Common_Vehicle:SetHorseShowRotateRate(Rate, InputDevice)
  local VehicleControlSystem = self:GetSubModuleSystem("VehicleControlSystem")
  return nil ~= VehicleControlSystem and VehicleControlSystem:SetHorseShowRotateRate(Rate, InputDevice) or false
end

function SM_Common_Vehicle:GetHorseShowRotateRate(InputDevice)
  local VehicleControlSystem = self:GetSubModuleSystem("VehicleControlSystem")
  return nil ~= VehicleControlSystem and VehicleControlSystem:GetHorseShowRotateRate(InputDevice) or 1
end

function SM_Common_Vehicle:SetHorseShowRotateRates(MouseRate, GamepadRate, TouchRate)
  local VehicleControlSystem = self:GetSubModuleSystem("VehicleControlSystem")
  return nil ~= VehicleControlSystem and VehicleControlSystem:SetHorseShowRotateRates(MouseRate, GamepadRate, TouchRate) or false
end

function SM_Common_Vehicle:SetHorseShowRotateAxisOffset(Offset)
  local VehicleControlSystem = self:GetSubModuleSystem("VehicleControlSystem")
  return nil ~= VehicleControlSystem and VehicleControlSystem:SetHorseShowRotateAxisOffset(Offset) or false
end

function SM_Common_Vehicle:GetHorseShowRotateAxisOffset()
  local VehicleControlSystem = self:GetSubModuleSystem("VehicleControlSystem")
  return nil ~= VehicleControlSystem and VehicleControlSystem:GetHorseShowRotateAxisOffset() or 0
end

return SM_Common_Vehicle
