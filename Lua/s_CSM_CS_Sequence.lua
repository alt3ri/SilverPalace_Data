local s_CSM_CS_Sequence = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_CS_Sequence:OnConstruct()
  self._character_skin_show_manager = nil
  self._sp_sequence_system = nil
  self._show_ready_event_id = nil
  self._character_waiting_handle = nil
  self._sequence_waiting_handle = nil
  self._loaded_sequence_handle_map = {}
  self._unloaded_sequence_handle_map = {}
  self._unload_waiting_handle_map = {}
  self._managed_sequence_id_map = {}
  self._sequence_use_count_map = {}
  self._pending_play_sequence_id = nil
  self._current_playing_sequence_id = nil
  self._is_preparing_exit = nil
  self._deactive_wait_done = nil
  self._widget_exit_ready = nil
  self._sequence_exit_ready = nil
  self._skin_apply_exit_ready = nil
  self._exit_finished = nil
  self._exit_timeout_timer = _SP.DeclarationUtil.LuaTimerEvent()
  self._exit_timeout_timer:Bind(self, self._OnExitTimeout)
  self._fast_core_tick_delta_time = 0
end

function s_CSM_CS_Sequence:OnInitializeNetworkData()
end

function s_CSM_CS_Sequence:OnInitialize()
  self._fast_core_tick_handle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
end

function s_CSM_CS_Sequence:OnActive()
end

function s_CSM_CS_Sequence:OnCoreTick(DeltaTime)
  if self._exit_timeout_timer ~= nil then
    self._exit_timeout_timer:TickEvent(DeltaTime)
  end
end

function s_CSM_CS_Sequence:OnFastCoreTick(DeltaTime)
  self._fast_core_tick_delta_time = DeltaTime
end

function s_CSM_CS_Sequence:OnClear(waiting_list)
  self:_ResetExitState()
  self:_UnregisterShowReadyEvent()
  self:_FinishShowWaitingHandles()
  self:_FinishAllSequenceLoads()
  _SP.SPUtil.ResetTable(self._sequence_use_count_map)
  self._pending_play_sequence_id = nil
  self:_StopCurrentSequence()
  self:_UnloadManagedSequences(waiting_list)
end

function s_CSM_CS_Sequence:OnUnInitialize()
  self:_ResetExitState()
  self:_UnregisterShowReadyEvent()
  self:_FinishShowWaitingHandles()
  self:_FinishAllSequenceLoads()
  _SP.SPUtil.ResetTable(self._sequence_use_count_map)
  self._pending_play_sequence_id = nil
  self:_StopCurrentSequence()
  self:_UnloadManagedSequences(nil)
  self:_FinishAllSequenceUnloads()
  self._sp_sequence_system = nil
  self._character_skin_show_manager = nil
  if nil ~= self._fast_core_tick_handle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self._fast_core_tick_handle)
    self._fast_core_tick_handle = nil
  end
end

function s_CSM_CS_Sequence:PrepareShow(WaitingList, PawnID, PawnSkinID)
  _SP.Logger.LogWithGFrameNumber("s_CSM_CS_Sequence:PrepareShow PawnID: %s PawnSkinID: %s", tostring(PawnID), tostring(PawnSkinID))
  local CharacterSkinShowManager = self:_GetCharacterSkinShowManager()
  if nil == CharacterSkinShowManager then
    _SP.Logger.LogWarn("s_CSM_CS_Sequence:PrepareShow CharacterSkinShowManager is nil")
    return false
  end
  if nil ~= self._show_ready_event_id then
    CharacterSkinShowManager:RequestShowCharacter(PawnID, PawnSkinID)
    return true
  end
  self._character_waiting_handle = WaitingList:RegisterWaitingList("CharacterSkin_Loading_Character")
  self._sequence_waiting_handle = WaitingList:RegisterWaitingList("CharacterSkin_Loading_Sequence")
  self._show_ready_event_id = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnCharacterSkinShowReady, self, self.OnCharacterSkinShowReady)
  self:_ApplyShowParamConfig(CharacterSkinShowManager)
  CharacterSkinShowManager:OnLuaDriverInitialize()
  CharacterSkinShowManager:RequestShowCharacter(PawnID, PawnSkinID)
  local BodySize = self:_QueryShowCharacterBodySize()
  self:_ApplyCameraHeightRange(CharacterSkinShowManager, BodySize)
  local SequenceID = 0
  if nil ~= BodySize then
    SequenceID = self:QuerySequenceIDByBodySize(BodySize)
  end
  if nil == SequenceID or SequenceID <= 0 then
    self:_FinishSequenceShowWaitingHandle()
    return true
  end
  if not self:LoadShowSequence(SequenceID) then
    _SP.Logger.LogWarn("s_CSM_CS_Sequence:PrepareShow load show sequence failed SequenceID: %s", tostring(SequenceID))
    self:_FinishSequenceShowWaitingHandle()
  end
  return true
end

function s_CSM_CS_Sequence:OnCharacterSkinShowReady(BodySize)
  _SP.Logger.LogWithGFrameNumber("s_CSM_CS_Sequence:OnCharacterSkinShowReady BodySize: %s", tostring(BodySize))
  self:_FinishShowWaitingHandle()
end

function s_CSM_CS_Sequence:ChangeSkin(PawnSkinID)
  _SP.Logger.LogWithGFrameNumber("s_CSM_CS_Sequence:ChangeSkin PawnSkinID: %s", tostring(PawnSkinID))
  local CharacterSkinShowManager = self:_GetCharacterSkinShowManager()
  if nil == CharacterSkinShowManager then
    _SP.Logger.LogWarn("s_CSM_CS_Sequence:ChangeSkin CharacterSkinShowManager is nil")
    return false
  end
  CharacterSkinShowManager:ChangeSkin(PawnSkinID)
  return true
end

function s_CSM_CS_Sequence:RotateCharacter(DeltaYaw, InputDevice)
  if type(DeltaYaw) ~= "number" or 0 == DeltaYaw then
    return false
  end
  local CharacterSkinShowManager = self:_GetCharacterSkinShowManager()
  if nil == CharacterSkinShowManager then
    return false
  end
  CharacterSkinShowManager:RotateCharacterByDelta(DeltaYaw * self:_GetCameraControlScale("RotateScale", InputDevice))
  return true
end

function s_CSM_CS_Sequence:ScaleCharacter(Delta, InputDevice)
  if type(Delta) ~= "number" or 0 == Delta then
    return false
  end
  local CharacterSkinShowManager = self:_GetCharacterSkinShowManager()
  if nil == CharacterSkinShowManager then
    return false
  end
  if InputDevice == UE.EHardwareDevicePrimaryType.Gamepad then
    CharacterSkinShowManager:ScaleCharacterByDelta(Delta * self._fast_core_tick_delta_time * self:_GetCameraControlScale("DollyScale", InputDevice))
  else
    CharacterSkinShowManager:ScaleCharacterByDelta(Delta * self:_GetCameraControlScale("DollyScale", InputDevice))
  end
  return true
end

function s_CSM_CS_Sequence:AddCameraHeight(Delta, InputDevice)
  if type(Delta) ~= "number" or 0 == Delta then
    return false
  end
  local CharacterSkinShowManager = self:_GetCharacterSkinShowManager()
  if nil == CharacterSkinShowManager then
    return false
  end
  CharacterSkinShowManager:AddCameraHeightByDelta(Delta * self:_GetCameraControlScale("LiftScale", InputDevice))
  return true
end

function s_CSM_CS_Sequence:ReleaseShow()
  _SP.Logger.LogWithGFrameNumber("s_CSM_CS_Sequence:ReleaseShow")
  local CharacterSkinShowManager = self:_GetCharacterSkinShowManager()
  if nil ~= CharacterSkinShowManager then
    CharacterSkinShowManager:ResetSystem()
  end
  self:_ResetExitState()
  self:_UnregisterShowReadyEvent()
  self:_FinishShowWaitingHandles()
  local SequenceIDList = {}
  for SequenceID in pairs(self._sequence_use_count_map) do
    SequenceIDList[#SequenceIDList + 1] = SequenceID
  end
  for _, SequenceID in ipairs(SequenceIDList) do
    self:UnloadShowSequence(nil, SequenceID)
  end
  self:_FinishAllSequenceLoads()
  self._pending_play_sequence_id = nil
  self:_StopCurrentSequence()
  self:_UnloadManagedSequences(nil)
  self:_FinishAllSequenceUnloads()
end

function s_CSM_CS_Sequence:BeginExit()
  if self._is_preparing_exit then
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_CS_Sequence:BeginExit")
  self._is_preparing_exit = true
  self._deactive_wait_done = false
  self._widget_exit_ready = false
  self._sequence_exit_ready = false
  self._skin_apply_exit_ready = false
  self._exit_finished = false
  return true
end

function s_CSM_CS_Sequence:PrepareExit()
  if not self._is_preparing_exit then
    _SP.Logger.LogWarn("s_CSM_CS_Sequence:PrepareExit called before BeginExit")
    return
  end
  if self._deactive_wait_done then
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_CS_Sequence:PrepareExit")
  self._deactive_wait_done = true
  self._exit_timeout_timer:Start(false, self.SubModuleConfig.SKIN_SHOW_EXIT_TIMEOUT_SECONDS)
  local CharacterSkinShowManager = self:_GetCharacterSkinShowManager()
  if nil ~= CharacterSkinShowManager then
    CharacterSkinShowManager:ResetSystem()
  end
  self:_UnregisterShowReadyEvent()
  self:_FinishShowWaitingHandles()
  local SequenceIDList = {}
  for SequenceID in pairs(self._sequence_use_count_map) do
    SequenceIDList[#SequenceIDList + 1] = SequenceID
  end
  for _, SequenceID in ipairs(SequenceIDList) do
    self:UnloadShowSequence(nil, SequenceID)
  end
  self:_FinishAllSequenceLoads()
  self._pending_play_sequence_id = nil
  self:_StopCurrentSequence()
  self:_UnloadManagedSequences(nil)
  self:_CheckSequenceExitReady()
end

function s_CSM_CS_Sequence:NotifyWidgetExitReady()
  if not self._is_preparing_exit then
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_CS_Sequence:NotifyWidgetExitReady")
  self._widget_exit_ready = true
  self:_CheckExitReady()
  return true
end

function s_CSM_CS_Sequence:NotifySkinApplyExitReady()
  if not self._is_preparing_exit or self._exit_finished then
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_CS_Sequence:NotifySkinApplyExitReady")
  self._skin_apply_exit_ready = true
  self:_CheckExitReady()
end

function s_CSM_CS_Sequence:QuerySequenceIDByBodySize(BodySize)
  local Row = self:_GetShowSequenceRowByBodySize(BodySize)
  if nil == Row then
    return 0
  end
  return Row.SequenceID or 0
end

function s_CSM_CS_Sequence:LoadShowSequence(SequenceID)
  _SP.Logger.LogWithGFrameNumber("s_CSM_CS_Sequence:LoadShowSequence SequenceID: %s", tostring(SequenceID))
  SequenceID = math.tointeger(SequenceID)
  if nil == SequenceID or SequenceID <= 0 then
    _SP.Logger.LogWarn("s_CSM_CS_Sequence:LoadShowSequence invalid integer SequenceID: %s", tostring(SequenceID))
    return false
  end
  local SPSequenceSystem = self:_GetSPSequenceSystem()
  if nil == SPSequenceSystem then
    _SP.Logger.LogWarn("s_CSM_CS_Sequence:LoadShowSequence SPSequenceSystem is nil")
    return false
  end
  self._pending_play_sequence_id = SequenceID
  local bAccepted = self:_PreloadSequence(SequenceID)
  if not bAccepted and not SPSequenceSystem:HasSPSequenceLoaded(SequenceID) then
    if self._pending_play_sequence_id == SequenceID then
      self._pending_play_sequence_id = nil
    end
    _SP.Logger.LogWarn("s_CSM_CS_Sequence:LoadShowSequence load failed SequenceID: %s", tostring(SequenceID))
    return false
  end
  self._sequence_use_count_map[SequenceID] = (self._sequence_use_count_map[SequenceID] or 0) + 1
  if SPSequenceSystem:HasSPSequenceLoaded(SequenceID) then
    self:_PlaySequence(SequenceID)
    self:_FinishSequenceShowWaitingHandle()
  end
  return true
end

function s_CSM_CS_Sequence:UnloadShowSequence(WaitingList, SequenceID)
  SequenceID = tonumber(SequenceID)
  if nil == SequenceID or SequenceID <= 0 then
    _SP.Logger.LogWarn("s_CSM_CS_Sequence:UnloadShowSequence invalid SequenceID: %s", tostring(SequenceID))
    return false
  end
  local UseCount = self._sequence_use_count_map[SequenceID] or 0
  if UseCount <= 0 then
    _SP.Logger.LogWarn("s_CSM_CS_Sequence:UnloadShowSequence unmatched preload SequenceID: %s", tostring(SequenceID))
    return false
  end
  if UseCount > 1 then
    self._sequence_use_count_map[SequenceID] = UseCount - 1
    return true
  end
  self._sequence_use_count_map[SequenceID] = nil
  self:_FinishSequenceLoad(SequenceID)
  if self._pending_play_sequence_id == SequenceID then
    self._pending_play_sequence_id = nil
  end
  if self._current_playing_sequence_id == SequenceID then
    self:_StopCurrentSequence()
  end
  if not self._managed_sequence_id_map[SequenceID] then
    return true
  end
  self:_UnloadSequence(WaitingList, SequenceID)
  return true
end

function s_CSM_CS_Sequence:OnSPSequenceLoaded(SequenceID)
  self:_FinishSequenceLoad(SequenceID)
  if self._pending_play_sequence_id == SequenceID then
    self:_PlaySequence(SequenceID)
  end
end

function s_CSM_CS_Sequence:OnSPSequenceUnloaded(SequenceID)
  self:_FinishSequenceUnload(SequenceID)
end

function s_CSM_CS_Sequence:_CheckSequenceExitReady()
  if not self._is_preparing_exit then
    return
  end
  if not self._sequence_exit_ready then
    if next(self._unloaded_sequence_handle_map) ~= nil or nil ~= next(self._managed_sequence_id_map) then
      return
    end
    self._sequence_exit_ready = true
  end
  self:_CheckExitReady()
end

function s_CSM_CS_Sequence:_CheckExitReady()
  if not self._is_preparing_exit or self._exit_finished then
    return
  end
  if not self._deactive_wait_done then
    return
  end
  if not (self._widget_exit_ready and self._sequence_exit_ready) or not self._skin_apply_exit_ready then
    return
  end
  self:_FinishExit()
end

function s_CSM_CS_Sequence:_FinishExit()
  if self._exit_finished then
    return
  end
  self._exit_finished = true
  self._exit_timeout_timer:Reset()
  _SP.Logger.LogWithGFrameNumber("s_CSM_CS_Sequence:_FinishExit")
  local HandleProxy = self.ParentSubModule ~= nil and self.ParentSubModule.HandleProxy or nil
  if nil == HandleProxy then
    _SP.Logger.LogError("s_CSM_CS_Sequence:_FinishExit HandleProxy not found !")
    return
  end
  HandleProxy:OnSystemFunctionDeActiveFinish()
end

function s_CSM_CS_Sequence:_OnExitTimeout()
  if not self._is_preparing_exit or self._exit_finished then
    return
  end
  if not self._deactive_wait_done then
    return
  end
  if self._widget_exit_ready and self._sequence_exit_ready then
    return
  end
  _SP.Logger.LogWarn("s_CSM_CS_Sequence:_OnExitTimeout: wait timeout, force widget/sequence ready. widget_exit_ready=%s, sequence_exit_ready=%s, skin_apply_exit_ready=%s", tostring(self._widget_exit_ready), tostring(self._sequence_exit_ready), tostring(self._skin_apply_exit_ready))
  self._widget_exit_ready = true
  self._sequence_exit_ready = true
  self:_CheckExitReady()
end

function s_CSM_CS_Sequence:_ResetExitState()
  self._is_preparing_exit = nil
  self._deactive_wait_done = nil
  self._widget_exit_ready = nil
  self._sequence_exit_ready = nil
  self._skin_apply_exit_ready = nil
  self._exit_finished = nil
  if nil ~= self._exit_timeout_timer then
    self._exit_timeout_timer:Reset()
  end
end

function s_CSM_CS_Sequence:_UnregisterShowReadyEvent()
  if self._show_ready_event_id ~= nil and self._show_ready_event_id > 0 then
    _SP.CppEventCenter:UnRegisterCppEvent(self._show_ready_event_id)
  end
  self._show_ready_event_id = nil
end

function s_CSM_CS_Sequence:_FinishShowWaitingHandle()
  local ShowWaitingHandle = self._character_waiting_handle
  self._character_waiting_handle = nil
  if nil ~= ShowWaitingHandle then
    ShowWaitingHandle:OnWaitingOver()
  end
end

function s_CSM_CS_Sequence:_FinishSequenceShowWaitingHandle()
  local SequenceWaitingHandle = self._sequence_waiting_handle
  self._sequence_waiting_handle = nil
  if nil ~= SequenceWaitingHandle then
    SequenceWaitingHandle:OnWaitingOver()
  end
end

function s_CSM_CS_Sequence:_FinishShowWaitingHandles()
  self:_FinishShowWaitingHandle()
  self:_FinishSequenceShowWaitingHandle()
end

function s_CSM_CS_Sequence:_ApplyShowParamConfig(CharacterSkinShowManager)
  if nil == CharacterSkinShowManager then
    return
  end
  local ConstConfigTableType = _SP.DataManager.DBConfig.TableType.C_CharacterSkinConstConfig
  local FadeTime = tonumber(_SP.DataManager:GetTablePairValue(ConstConfigTableType, "CharacterFadeDuration"))
  if nil ~= FadeTime then
    CharacterSkinShowManager:SetFadeTime(FadeTime)
  end
  local CameraDollyMin = tonumber(_SP.DataManager:GetTablePairValue(ConstConfigTableType, "CameraDollyMin"))
  if nil ~= CameraDollyMin then
    CharacterSkinShowManager:SetCameraDollyMin(CameraDollyMin)
  end
  local CameraDollyMax = tonumber(_SP.DataManager:GetTablePairValue(ConstConfigTableType, "CameraDollyMax"))
  if nil ~= CameraDollyMax then
    CharacterSkinShowManager:SetCameraDollyMax(CameraDollyMax)
  end
  local RotateAxisOffset = tonumber(_SP.DataManager:GetTablePairValue(ConstConfigTableType, "RotateAxisOffset"))
  if nil ~= RotateAxisOffset then
    CharacterSkinShowManager:SetCharacterShowRotateAxisOffset(RotateAxisOffset)
  end
  self:_ApplyCharacterPartGroupConfig(CharacterSkinShowManager)
end

function s_CSM_CS_Sequence:_ApplyCharacterPartGroupConfig(CharacterSkinShowManager)
  if nil == CharacterSkinShowManager then
    return
  end
  local CharacterClientTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable)
  if nil == CharacterClientTable then
    _SP.Logger.LogCfgError("C_CharacterClientTable", nil, nil, "s_CSM_CS_Sequence:_ApplyCharacterPartGroupConfig CharacterClientTable == nil")
    return
  end
  local CharacterPawnIDTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterPawnIDTable)
  if nil == CharacterPawnIDTable then
    _SP.Logger.LogCfgError("C_CharacterPawnIDTable", nil, nil, "s_CSM_CS_Sequence:_ApplyCharacterPartGroupConfig CharacterPawnIDTable == nil")
    return
  end
  local PawnIDs = _SP.BaseType.TArray.New()
  local CharacterPartGroupNames = _SP.BaseType.TArray.New()
  for _, Row in pairs(CharacterClientTable) do
    local PawnRow = CharacterPawnIDTable[Row.ID]
    local PawnID = nil ~= PawnRow and math.tointeger(PawnRow.PawnID) or nil
    if nil ~= Row.HorseGroupName and nil ~= PawnID and PawnID > 0 then
      PawnIDs:Add(PawnID)
      CharacterPartGroupNames:Add(Row.HorseGroupName)
    end
  end
  if 0 == PawnIDs:Length() then
    return
  end
  CharacterSkinShowManager:SetCharacterPartGroupName(_SP.TypeConversion.toUETArray(PawnIDs), _SP.TypeConversion.toUETArray(CharacterPartGroupNames, _SP.TypeConversion.CppBaseType.string))
end

function s_CSM_CS_Sequence:_GetShowSequenceRowByBodySize(BodySize, try)
  if nil == BodySize or BodySize <= 0 then
    if not try then
      _SP.Logger.LogCfgError("C_SkinUIShowSequenceTable", BodySize, "BodySize", "s_CSM_CS_Sequence:_GetShowSequenceRowByBodySize invalid BodySize = %s", tostring(BodySize))
    end
    return nil
  end
  local C_SkinUIShowSequenceTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SkinUIShowSequenceTable)
  if nil == C_SkinUIShowSequenceTable then
    if not try then
      _SP.Logger.LogCfgError("C_SkinUIShowSequenceTable", nil, nil, "C_SkinUIShowSequenceTable not found !")
    end
    return nil
  end
  local CharacterBodySize = _SP.DataManager.DataEnumTypeConfig.CharacterBodySize
  if nil == CharacterBodySize then
    if not try then
      _SP.Logger.LogCfgError("C_CharacterTable", nil, "CharacterBodySize", "s_CSM_CS_Sequence:_GetShowSequenceRowByBodySize CharacterBodySize enum missing")
    end
    return nil
  end
  for _, Row in pairs(C_SkinUIShowSequenceTable) do
    if Row.BodySize == BodySize then
      return Row
    end
  end
  if not try then
    _SP.Logger.LogCfgError("C_SkinUIShowSequenceTable", nil, "BodySize", "row not found by BodySize = %s", tostring(BodySize))
  end
  return nil
end

function s_CSM_CS_Sequence:_ApplyCameraHeightRange(CharacterSkinShowManager, BodySize)
  if nil == CharacterSkinShowManager then
    return
  end
  local ShowSequenceRow = self:_GetShowSequenceRowByBodySize(BodySize, true)
  if nil == ShowSequenceRow then
    return
  end
  local NearCameraHeightMin = ShowSequenceRow.NearCameraHeightMin
  local NearCameraHeightMax = ShowSequenceRow.NearCameraHeightMax
  local FarCameraHeightMin = ShowSequenceRow.FarCameraHeightMin
  local FarCameraHeightMax = ShowSequenceRow.FarCameraHeightMax
  if nil == NearCameraHeightMin or nil == NearCameraHeightMax or nil == FarCameraHeightMin or nil == FarCameraHeightMax then
    _SP.Logger.LogCfgError("C_SkinUIShowSequenceTable", BodySize, "CameraHeight", "s_CSM_CS_Sequence:_ApplyCameraHeightRange camera height missing BodySize = %s", tostring(BodySize))
    return
  end
  CharacterSkinShowManager:SetCameraHeightRange(NearCameraHeightMin, NearCameraHeightMax, FarCameraHeightMin, FarCameraHeightMax)
end

function s_CSM_CS_Sequence:_QueryShowCharacterBodySize()
  local DataSystem = self:GetSubModuleOtherSystem("Data")
  if nil == DataSystem then
    _SP.Logger.LogCfgError("C_CharacterClientTable", nil, "BodySize", "s_CSM_CS_Sequence:_QueryShowCharacterBodySize Data system missing")
    return nil
  end
  local CharacterID = DataSystem:GetCharacterID()
  if nil == CharacterID or CharacterID <= 0 then
    _SP.Logger.LogCfgError("C_CharacterClientTable", CharacterID, "BodySize", "s_CSM_CS_Sequence:_QueryShowCharacterBodySize invalid CharacterID = %s", tostring(CharacterID))
    return nil
  end
  local PlayerDetailData = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil == PlayerDetailData then
    _SP.Logger.LogCfgError("C_CharacterClientTable", CharacterID, "BodySize", "s_CSM_CS_Sequence:_QueryShowCharacterBodySize PlayerDetailDataModule missing")
    return nil
  end
  return PlayerDetailData:GetCharacterBodySize(CharacterID)
end

function s_CSM_CS_Sequence:_GetCharacterSkinShowManager()
  if self._character_skin_show_manager ~= nil then
    return self._character_skin_show_manager
  end
  if nil == _SP.OwningGameInstance then
    _SP.Logger.LogWarn("s_CSM_CS_Sequence:_GetCharacterSkinShowManager OwningGameInstance is nil")
    return nil
  end
  local GameSystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  if nil == GameSystemManager then
    _SP.Logger.LogWarn("s_CSM_CS_Sequence:_GetCharacterSkinShowManager GameSystemManager is nil")
    return nil
  end
  self._character_skin_show_manager = GameSystemManager:GetGameSystem(UE.USPCharacterSkinShowManager.StaticClass())
  if self._character_skin_show_manager == nil then
    _SP.Logger.LogWarn("s_CSM_CS_Sequence:_GetCharacterSkinShowManager CharacterSkinShowManager is nil")
  end
  return self._character_skin_show_manager
end

function s_CSM_CS_Sequence:_GetSPSequenceSystem()
  if self._sp_sequence_system ~= nil then
    return self._sp_sequence_system
  end
  local SPSequenceManager = self:GetOtherSubModule("SPSequenceManager")
  if nil ~= SPSequenceManager then
    self._sp_sequence_system = SPSequenceManager:GetSubModuleSystem("SPSequenceManager")
  end
  return self._sp_sequence_system
end

function s_CSM_CS_Sequence:_PreloadSequence(SequenceID)
  local SPSequenceSystem = self:_GetSPSequenceSystem()
  if nil == SequenceID or SequenceID <= 0 or nil == SPSequenceSystem then
    _SP.Logger.LogWarn("s_CSM_CS_Sequence:_PreloadSequence invalid SequenceID or SPSequenceSystem")
    return false
  end
  if SPSequenceSystem:HasSPSequenceLoaded(SequenceID) then
    return true
  end
  if nil ~= self._loaded_sequence_handle_map[SequenceID] then
    return true
  end
  local bAlreadyLoading = SPSequenceSystem:IsSPSequenceLoading(SequenceID)
  local LoadedSequenceHandleID = SPSequenceSystem:RegisterSPSequenceLoadedCallback(SequenceID, self, self.OnSPSequenceLoaded)
  if nil == LoadedSequenceHandleID then
    _SP.Logger.LogWarn("s_CSM_CS_Sequence:_PreloadSequence register loaded callback failed")
    return false
  end
  self._loaded_sequence_handle_map[SequenceID] = LoadedSequenceHandleID
  if bAlreadyLoading then
    return true
  end
  self._managed_sequence_id_map[SequenceID] = true
  if not SPSequenceSystem:LoadSPSequence(SequenceID, self.ParentSubModule.SubModulePath) then
    self._managed_sequence_id_map[SequenceID] = nil
    self:_FinishSequenceLoad(SequenceID)
    if self._pending_play_sequence_id == SequenceID then
      if SPSequenceSystem:HasSPSequenceLoaded(SequenceID) then
        self:_PlaySequence(SequenceID)
      else
        self._pending_play_sequence_id = nil
      end
    end
    return SPSequenceSystem:HasSPSequenceLoaded(SequenceID)
  end
  SPSequenceSystem:PrestreamTextures(SequenceID)
  return true
end

function s_CSM_CS_Sequence:_FinishSequenceLoad(SequenceID)
  self:_FinishSequenceShowWaitingHandle()
  local LoadedSequenceHandleID = self._loaded_sequence_handle_map[SequenceID]
  if nil ~= LoadedSequenceHandleID then
    local SPSequenceSystem = self:_GetSPSequenceSystem()
    if nil ~= SPSequenceSystem then
      SPSequenceSystem:UnRegisterSPSequenceLoadedCallback(SequenceID, LoadedSequenceHandleID)
    end
    self._loaded_sequence_handle_map[SequenceID] = nil
  end
end

function s_CSM_CS_Sequence:_FinishAllSequenceLoads()
  local SequenceIDList = {}
  for SequenceID in pairs(self._loaded_sequence_handle_map) do
    SequenceIDList[#SequenceIDList + 1] = SequenceID
  end
  for _, SequenceID in ipairs(SequenceIDList) do
    self:_FinishSequenceLoad(SequenceID)
  end
end

function s_CSM_CS_Sequence:_UnloadSequence(WaitingList, SequenceID)
  local SPSequenceSystem = self:_GetSPSequenceSystem()
  if nil == SPSequenceSystem then
    self._managed_sequence_id_map[SequenceID] = nil
    return
  end
  if not SPSequenceSystem:HasSPSequenceLoaded(SequenceID) and not SPSequenceSystem:IsSPSequenceLoading(SequenceID) then
    self._managed_sequence_id_map[SequenceID] = nil
    return
  end
  if nil ~= self._unloaded_sequence_handle_map[SequenceID] then
    return
  end
  local UnloadedSequenceHandleID = SPSequenceSystem:RegisterSPSequenceUnloadedCallback(SequenceID, self, self.OnSPSequenceUnloaded)
  if nil == UnloadedSequenceHandleID then
    _SP.Logger.LogWarn("s_CSM_CS_Sequence:_UnloadSequence register unloaded callback failed")
    SPSequenceSystem:UnPrestreamTextures(SequenceID)
    SPSequenceSystem:UnLoadSPSequence(SequenceID)
    self._managed_sequence_id_map[SequenceID] = nil
    return
  end
  self._unloaded_sequence_handle_map[SequenceID] = UnloadedSequenceHandleID
  if nil ~= WaitingList then
    self._unload_waiting_handle_map[SequenceID] = WaitingList:RegisterWaitingList(self.ParentSubModule.SubModulePath .. "UnloadSkinShowSequence" .. tostring(SequenceID))
  end
  SPSequenceSystem:UnPrestreamTextures(SequenceID)
  SPSequenceSystem:UnLoadSPSequence(SequenceID)
end

function s_CSM_CS_Sequence:_UnloadManagedSequences(WaitingList)
  local SequenceIDList = {}
  for SequenceID in pairs(self._managed_sequence_id_map) do
    SequenceIDList[#SequenceIDList + 1] = SequenceID
  end
  for _, SequenceID in ipairs(SequenceIDList) do
    self:_UnloadSequence(WaitingList, SequenceID)
  end
end

function s_CSM_CS_Sequence:_FinishSequenceUnload(SequenceID)
  local UnloadWaitingHandle = self._unload_waiting_handle_map[SequenceID]
  if nil ~= UnloadWaitingHandle then
    UnloadWaitingHandle:OnWaitingOver()
    self._unload_waiting_handle_map[SequenceID] = nil
  end
  local UnloadedSequenceHandleID = self._unloaded_sequence_handle_map[SequenceID]
  if nil ~= UnloadedSequenceHandleID then
    local SPSequenceSystem = self:_GetSPSequenceSystem()
    if nil ~= SPSequenceSystem then
      SPSequenceSystem:UnRegisterSPSequenceUnloadedCallback(SequenceID, UnloadedSequenceHandleID)
    end
    self._unloaded_sequence_handle_map[SequenceID] = nil
  end
  self._managed_sequence_id_map[SequenceID] = nil
  self:_CheckSequenceExitReady()
end

function s_CSM_CS_Sequence:_FinishAllSequenceUnloads()
  local SequenceIDList = {}
  for SequenceID in pairs(self._unloaded_sequence_handle_map) do
    SequenceIDList[#SequenceIDList + 1] = SequenceID
  end
  for _, SequenceID in ipairs(SequenceIDList) do
    self:_FinishSequenceUnload(SequenceID)
  end
end

function s_CSM_CS_Sequence:_PlaySequence(SequenceID)
  local SPSequenceSystem = self:_GetSPSequenceSystem()
  if nil == SPSequenceSystem or not SPSequenceSystem:HasSPSequenceLoaded(SequenceID) then
    return false
  end
  if nil ~= self._current_playing_sequence_id and self._current_playing_sequence_id ~= SequenceID then
    SPSequenceSystem:StopSPSequence(self._current_playing_sequence_id)
  end
  self._pending_play_sequence_id = nil
  self._current_playing_sequence_id = SequenceID
  SPSequenceSystem:PlaySPSequence(SequenceID)
  self:_BindShowActorToSequence()
  return true
end

function s_CSM_CS_Sequence:_BindShowActorToSequence()
  local CharacterSkinShowManager = self:_GetCharacterSkinShowManager()
  if nil ~= CharacterSkinShowManager then
    CharacterSkinShowManager:BindShowActorToSequence()
  end
end

function s_CSM_CS_Sequence:_StopCurrentSequence()
  if self._current_playing_sequence_id == nil then
    return
  end
  local SPSequenceSystem = self:_GetSPSequenceSystem()
  if nil ~= SPSequenceSystem then
    SPSequenceSystem:StopSPSequence(self._current_playing_sequence_id)
  end
  self._current_playing_sequence_id = nil
end

function s_CSM_CS_Sequence:_GetCameraControlScale(Name, InputDevice)
  if type(InputDevice) ~= "number" then
    InputDevice = _SP.GameSettingSystem and _SP.GameSettingSystem:GetCurrentInputDevice() or UE.EHardwareDevicePrimaryType.KeyboardAndMouse
    if type(InputDevice) ~= "number" then
      return 1
    end
  end
  if self._camera_control_scale_cache ~= nil and self._camera_control_scale_cache[InputDevice] ~= nil and self._camera_control_scale_cache[InputDevice][Name] ~= nil then
    return self._camera_control_scale_cache[InputDevice][Name]
  end
  local C_SkinUICameraControlTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SkinUICameraControlTable)
  if nil == C_SkinUICameraControlTable then
    _SP.Logger.LogCfgError("C_SkinUICameraControlTable", nil, nil, "C_SkinUICameraControlTable not found !")
    return 1
  end
  local EHardwareDevicePrimaryType = UE.EHardwareDevicePrimaryType
  for _, row in pairs(C_SkinUICameraControlTable) do
    if EHardwareDevicePrimaryType[row.InputDevice] == InputDevice then
      if nil ~= row[Name] then
        local scale = row[Name] * 1.0E-4
        if self._camera_control_scale_cache == nil then
          self._camera_control_scale_cache = {}
        end
        if self._camera_control_scale_cache[InputDevice] == nil then
          self._camera_control_scale_cache[InputDevice] = {}
        end
        self._camera_control_scale_cache[InputDevice][Name] = scale
        return scale
      end
      break
    end
  end
  return 1
end

return s_CSM_CS_Sequence
