local AudioUtil = {}

function AudioUtil.GetShortEventName(AudioID)
  if nil == AudioID then
    return "None"
  end
  local EventName = tostring(UE.USPAudioSystem.GetAudioEventNameForLog(tonumber(AudioID) or -1, 0, false, _SP.GetWorld()) or "None")
  return EventName:match("([^\\/]+)$") or EventName
end

local function ReadVecXYZ(v)
  if nil == v then
    return 0, 0, 0
  end
  return v.x or v.X or 0, v.y or v.Y or 0, v.z or v.Z or 0
end

local function ReadRotatorPYR(v)
  if nil == v then
    return 0, 0, 0
  end
  return v.Pitch or v.pitch or v.x or v.X or 0, v.Yaw or v.yaw or v.y or v.Y or 0, v.Roll or v.roll or v.z or v.Z or 0
end

function AudioUtil:OnInitialize(DynamicScaleConfig)
  self.DynamicScaleConfig = DynamicScaleConfig
  self.ConversionAudioEventEndCallbacks = {}
  self.OnScaleLevelChangedBindID = _SP.DynamicScaleSystem:RegisterCurrentScaleLevelChangedDelegate(self, self.OnScaleLevelChanged)
  self.MaxPalyingSFXNum = 5
  self.AudioTickInterval = 0.1
  self.EnableLog = false
  self.InitLanguage()
  self:OnScaleLevelChanged(_SP.DynamicScaleSystem:GetCurrentScaleLevel())
end

function AudioUtil:OnUnInitialize()
  self.ConversionAudioEventEndCallbacks = {}
  if self.OnScaleLevelChangedBindID then
    _SP.DynamicScaleSystem:UnRegisterCurrentScaleLevelChangedDelegate(self.OnScaleLevelChangedBindID)
    self.OnScaleLevelChangedBindID = nil
  end
end

function AudioUtil.InitLanguage()
  local AudioSettingVal = _SP.GameSettingSystem:GetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingID.VoiceLanguage)
  local AudioLangType = _SP.MultiLanguageManager:GetVoiceType(AudioSettingVal)
  if nil ~= AudioLangType then
    AudioUtil.SetLanguage(AudioLangType)
  end
end

function AudioUtil.PlayAudioAt2DSync(AudioID, Tag)
  Tag = Tag or "Audio_PlayAudioAt2DSync_None"
  return UE.USPAudioSystem.PlayAudioAt2DSync_CPP(AudioID, Tag, _SP.GetWorld())
end

function AudioUtil.PlayAudioAt2DWithDurationSync(AudioID, Tag)
  Tag = Tag or "Audio_PlayAudioAt2DWithDurationSync_None"
  return UE.USPAudioSystem.PlayAudioAt2DWithDurationSync_CPP(AudioID, Tag, _SP.GetWorld())
end

function AudioUtil.PlayAudioAt2DAsync(AudioID, Tag)
  Tag = Tag or "Audio_PlayAudioAt2DAsync_None"
  UE.USPAudioSystem.PlayAudioAt2DAsync_CPP(AudioID, Tag, _SP.GetWorld())
end

function AudioUtil.PlayAudioAtLocationSync(AudioID, Location, Orientation, Tag)
  Tag = Tag or "Audio_PlayAudioAtLocationSync_None"
  local lx, ly, lz = ReadVecXYZ(Location)
  local ox, oy, oz = ReadRotatorPYR(Orientation)
  return UE.USPAudioSystem.PlayAudioAtLocationSync_CPP(AudioID, UE.FVector(lx, ly, lz), UE.FRotator(ox, oy, oz), Tag, _SP.GetWorld())
end

function AudioUtil.PlayAudioAtLocationAsync(AudioID, Location, Orientation, Tag)
  Tag = Tag or "Audio_PlayAudioAtLocationAsync_None"
  local lx, ly, lz = ReadVecXYZ(Location)
  local ox, oy, oz = ReadRotatorPYR(Orientation)
  UE.USPAudioSystem.PlayAudioAtLocationAsync_CPP(AudioID, UE.FVector(lx, ly, lz), UE.FRotator(ox, oy, oz), Tag, _SP.GetWorld())
end

function AudioUtil.PlayAudioAtActorSync(AudioID, Actor, bStopWhenAttachedObjectDestroyed, Tag)
  Tag = Tag or "Audio_PlayAudioAtActorSync_None"
  return UE.USPAudioSystem.PlayAudioAtActorSync_CPP(AudioID, Tag, _SP.GetWorld(), true == bStopWhenAttachedObjectDestroyed, Actor)
end

function AudioUtil.PlayAudioAtActorAsync(AudioID, Actor, bStopWhenAttachedObjectDestroyed, Tag)
  UE.USPAudioSystem.PlayAudioAtActorAsync_CPP(AudioID, Tag or "Audio_PlayAudioAtActorAsync_None", _SP.GetWorld(), true == bStopWhenAttachedObjectDestroyed, Actor)
end

function AudioUtil.IsAudioEventLoop(AudioID)
  return UE.USPAudioSystem.IsAudioEventLoop_CPP(AudioID, _SP.GetWorld())
end

function AudioUtil.RegisterMultiPositionPoint(InstanceID, AudioID, Location, Mode)
  local lx, ly, lz = ReadVecXYZ(Location)
  UE.USPAudioSystem.RegisterMultiPositionPoint_CPP(InstanceID, AudioID, UE.FVector(lx, ly, lz), Mode, _SP.GetWorld())
end

function AudioUtil.ActivateMultiPositionPoint(InstanceID)
  UE.USPAudioSystem.ActivateMultiPositionPoint_CPP(InstanceID, _SP.GetWorld())
end

function AudioUtil.DeactivateMultiPositionPoint(InstanceID)
  UE.USPAudioSystem.DeactivateMultiPositionPoint_CPP(InstanceID, _SP.GetWorld())
end

function AudioUtil.UnregisterMultiPositionPoint(InstanceID)
  UE.USPAudioSystem.UnregisterMultiPositionPoint_CPP(InstanceID, _SP.GetWorld())
end

function AudioUtil.UpdateMultiPositionPoint(InstanceID, Location)
  local lx, ly, lz = ReadVecXYZ(Location)
  UE.USPAudioSystem.UpdateMultiPositionPoint_CPP(InstanceID, UE.FVector(lx, ly, lz), _SP.GetWorld())
end

function AudioUtil.StopAllMultiPositionPoints()
  UE.USPAudioSystem.StopAllMultiPositionPoints_CPP(_SP.GetWorld())
end

function AudioUtil.StopPlayAudio(audioPlayingID, Tag)
  if type(audioPlayingID) ~= "number" or audioPlayingID <= 0 then
    return
  end
  Tag = Tag or "Audio_StopPlayAudio_None"
  UE.USPAudioSystem.StopPlayAudio_CPP(audioPlayingID, _SP.GetWorld(), Tag)
end

function AudioUtil.IsPlayingIDActive(PlayingID)
  if type(PlayingID) ~= "number" or PlayingID <= 0 then
    return false
  end
  return UE.USPAudioSystem.IsPlayingIDActive_CPP(PlayingID, _SP.GetWorld())
end

function AudioUtil.StopAllPlayAudio(Tag)
  Tag = Tag or "Audio_StopAllPlayAudio_None"
  UE.USPAudioSystem.StopAllPlayAudio_CPP(_SP.GetWorld(), Tag)
end

function AudioUtil.ExecuteActionByPlayingID(PlayingID, ActionTypeNum, Tag)
  Tag = Tag or "Audio_ExecuteActionByPlayingID_None"
  if nil == ActionTypeNum then
    ActionTypeNum = 0
  end
  UE.USPAudioSystem.ExecuteActionByPlayingID_CPP(PlayingID, _SP.GetWorld(), ActionTypeNum, Tag)
end

function AudioUtil.PlayConversionAudioAt2DSync(CharacterID, EventID, bUseDefault, bBypassCoolDown, LuaObject, EventEndCallback, ...)
  CharacterID = CharacterID or 0
  EventID = EventID or 0
  bUseDefault = bUseDefault or false
  bBypassCoolDown = bBypassCoolDown or false
  local bNotifyEventEnd = nil ~= LuaObject and type(EventEndCallback) == "function"
  local PlayingID = UE.USPAudioSystem.PlayConversionAudioAt2DSync_CPP(CharacterID, EventID, bUseDefault, bBypassCoolDown, bNotifyEventEnd, _SP.GetWorld())
  if bNotifyEventEnd then
    if PlayingID > 0 then
      AudioUtil.ConversionAudioEventEndCallbacks = AudioUtil.ConversionAudioEventEndCallbacks or {}
      AudioUtil.ConversionAudioEventEndCallbacks[PlayingID] = {
        LuaObject = LuaObject,
        Callback = EventEndCallback,
        Args = {
          ...
        }
      }
    end
  elseif nil ~= LuaObject or nil ~= EventEndCallback then
    _SP.Logger.LogWarn("AudioUtil.PlayConversionAudioAt2DSync: invalid EventEnd callback")
  end
  return PlayingID
end

function AudioUtil.CancelConversionAudioEventEndCallback(PlayingID)
  if type(PlayingID) ~= "number" or PlayingID <= 0 then
    return
  end
  if AudioUtil.ConversionAudioEventEndCallbacks then
    AudioUtil.ConversionAudioEventEndCallbacks[PlayingID] = nil
  end
  UE.USPAudioSystem.CancelLuaEventEndNotification_CPP(PlayingID, _SP.GetWorld())
end

function AudioUtil:OnConversionAudioEventEnd(PlayingID)
  local CallbackMap = self.ConversionAudioEventEndCallbacks
  local CallbackInfo = CallbackMap and CallbackMap[PlayingID]
  if nil == CallbackInfo then
    return
  end
  CallbackMap[PlayingID] = nil
  CallbackInfo.Callback(CallbackInfo.LuaObject, PlayingID, table.unpack(CallbackInfo.Args))
end

function AudioUtil.PlayConversionAudioAt2DAsync(CharacterID, EventID, bUseDefault, bBypassCoolDown)
  UE.USPAudioSystem.PlayConversionAudioAt2DAsync_CPP(CharacterID or 0, EventID or 0, bUseDefault or false, bBypassCoolDown or false, _SP.GetWorld())
end

function AudioUtil.PlayESAudioAt2DSync(PlotId, Tag)
  if nil ~= AudioUtil and AudioUtil.EnableLog == true then
    _SP.Logger.Log(string.format("AudioUtil:PlayESAudioAt2D.=%d", PlotId))
  end
  Tag = Tag or "Audio_PlayESAudioAt2DSync_None"
  local playingID = UE.USPAudioSystem.PlayESAudioAt2DSync_CPP(PlotId, Tag, _SP.GetWorld())
  return playingID
end

function AudioUtil.PlayESAudioAt2DAsync(PlotId, Tag)
  Tag = Tag or "Audio_PlayESAudioAt2DAsync_None"
  UE.USPAudioSystem.PlayESAudioAt2DAsync_CPP(PlotId, Tag, _SP.GetWorld())
end

function AudioUtil.PlayESAudioAtLocationSync(PlotID, Location, Rotation, Tag)
  PlotID = PlotID or 0
  Tag = Tag or "Audio_PlayESAudioAtLocationSync_None"
  local lx, ly, lz = ReadVecXYZ(Location)
  local rx, ry, rz = ReadRotatorPYR(Rotation)
  local PlayingID = UE.USPAudioSystem.PlayESAudioAtLocationSync_CPP(PlotID, UE.FVector(lx, ly, lz), UE.FRotator(rx, ry, rz), Tag, _SP.GetWorld())
  return PlayingID
end

function AudioUtil.PlayESAudioAtLocationAsync(PlotID, Location, Rotation, Tag)
  Tag = Tag or "Audio_PlayESAudioAtLocationAsync_None"
  local lx, ly, lz = ReadVecXYZ(Location)
  local rx, ry, rz = ReadRotatorPYR(Rotation)
  UE.USPAudioSystem.PlayESAudioAtLocationAsync_CPP(PlotID or 0, UE.FVector(lx, ly, lz), UE.FRotator(rx, ry, rz), Tag, _SP.GetWorld())
end

function AudioUtil.PlayESAudioAtActorSync(PlotId, Actor, bStopWhenAttachedObjectDestroyed, Tag)
  if nil ~= AudioUtil and AudioUtil.EnableLog == true then
    _SP.Logger.Log(string.format("AudioUtil:PlayESAudioAtActor.=%d", PlotId))
  end
  Tag = Tag or "Audio_PlayESAudioAtActorSync_None"
  local playingID = UE.USPAudioSystem.PlayESAudioAtActorSync_CPP(PlotId, Tag, _SP.GetWorld(), true == bStopWhenAttachedObjectDestroyed, Actor)
  return playingID
end

function AudioUtil.PlayESAudioAtActorAsync(PlotId, Actor, bStopWhenAttachedObjectDestroyed, Tag)
  UE.USPAudioSystem.PlayESAudioAtActorAsync_CPP(PlotId, Tag or "Audio_PlayESAudioAtActorAsync_None", _SP.GetWorld(), true == bStopWhenAttachedObjectDestroyed, Actor)
end

function AudioUtil.PlayAudioOnTransformSync(AudioID, Tag, Location, Rotation)
  Tag = Tag or "Audio_PlayAudioOnTransformSync_None"
  local lx, ly, lz = ReadVecXYZ(Location)
  local rx, ry, rz = ReadRotatorPYR(Rotation)
  Location = UE.FVector(lx, ly, lz)
  Rotation = UE.FRotator(rx, ry, rz)
  if nil ~= AudioUtil and AudioUtil.EnableLog == true then
    _SP.Logger.Log(string.format("AudioUtil:PlayAudioOnTransform, AudioID = %d, Location=(%.1f,%.1f,%.1f)", AudioID, lx, ly, lz))
  end
  return UE.USPAudioSystem.PlayAudioOnTransformSync_CPP(_SP.GetWorld(), AudioID, Tag, Location, Rotation)
end

function AudioUtil.PlayAudioOnTransformAsync(AudioID, Tag, Location, Rotation)
  Tag = Tag or "Audio_PlayAudioOnTransformAsync_None"
  local lx, ly, lz = ReadVecXYZ(Location)
  local rx, ry, rz = ReadRotatorPYR(Rotation)
  return UE.USPAudioSystem.PlayAudioOnTransformAsync_CPP(_SP.GetWorld(), AudioID, Tag, UE.FVector(lx, ly, lz), UE.FRotator(rx, ry, rz))
end

function AudioUtil.PostAudioOnTransformEmitterSync(EmitterID, AudioID, Tag)
  Tag = Tag or "Audio_PostAudioOnTransformEmitterSync_None"
  if nil ~= AudioUtil and AudioUtil.EnableLog == true then
    _SP.Logger.Log(string.format("AudioUtil:PostAudioOnTransformEmitter, EmitterID = %d, AudioID = %d", EmitterID, AudioID))
  end
  return UE.USPAudioSystem.PostAudioOnTransformEmitterSync_CPP(_SP.GetWorld(), EmitterID, AudioID, Tag)
end

function AudioUtil.PostAudioOnTransformEmitterAsync(EmitterID, AudioID, Tag)
  UE.USPAudioSystem.PostAudioOnTransformEmitterAsync_CPP(_SP.GetWorld(), EmitterID, AudioID, Tag or "Audio_PostAudioOnTransformEmitterAsync_None")
end

function AudioUtil.PlayMultipleAudioOnTransformSync(AudioIDList, Tag, Location, Rotation)
  Tag = Tag or "Audio_PlayMultipleAudioOnTransformSync_None"
  local lx, ly, lz = ReadVecXYZ(Location)
  local rx, ry, rz = ReadRotatorPYR(Rotation)
  Location = UE.FVector(lx, ly, lz)
  Rotation = UE.FRotator(rx, ry, rz)
  if nil ~= AudioUtil and AudioUtil.EnableLog == true then
    _SP.Logger.Log(string.format("AudioUtil:PlayMultipleAudioOnTransform, Location=(%.1f,%.1f,%.1f))", lx, ly, lz))
  end
  return UE.USPAudioSystem.PlayMultipleAudioOnTransformSync_CPP(_SP.GetWorld(), AudioIDList, Tag, Location, Rotation)
end

function AudioUtil.PlayMultipleAudioOnTransformAsync(AudioIDList, Tag, Location, Rotation)
  local lx, ly, lz = ReadVecXYZ(Location)
  local rx, ry, rz = ReadRotatorPYR(Rotation)
  return UE.USPAudioSystem.PlayMultipleAudioOnTransformAsync_CPP(_SP.GetWorld(), AudioIDList, Tag or "Audio_PlayMultipleAudioOnTransformAsync_None", UE.FVector(lx, ly, lz), UE.FRotator(rx, ry, rz))
end

function AudioUtil.UpdateAudioTransform(EmitterID, Location, Rotation)
  local lx, ly, lz = ReadVecXYZ(Location)
  local rx, ry, rz = ReadRotatorPYR(Rotation)
  Location = UE.FVector(lx, ly, lz)
  Rotation = UE.FRotator(rx, ry, rz)
  if nil ~= AudioUtil and AudioUtil.EnableLog == true then
    _SP.Logger.Log(string.format("AudioUtil:UpdateAudioTransform, Location=(%.1f,%.1f,%.1f))", lx, ly, lz))
  end
  UE.USPAudioSystem.UpdateAudioTransform_CPP(_SP.GetWorld(), EmitterID, Location, Rotation)
end

function AudioUtil.SetRTPCValueByEmitterID(EmitterID, RtpcValue, RTPC)
  RTPC = RTPC or "Func_Set_Spatialization"
  UE.USPAudioSystem.SetRTPCValueByEmitterID_CPP(_SP.GetWorld(), EmitterID, RtpcValue, RTPC)
end

function AudioUtil.SetRTPCValue(RtpcValue, RTPC)
  if AudioUtil.EnableLog == true then
    _SP.Logger.Log(string.format("AudioUtil:SetRTPCValue, RTPC = %s, RtpcValue = %f", RTPC or "", RtpcValue or 0))
  end
  UE.USPAudioSystem.SetRTPCValueByName_CPP(RtpcValue, RTPC, _SP.GetWorld())
end

function AudioUtil.StopAudioOnTransform(EmitterID, Tag)
  Tag = Tag or "Audio_StopAudioOnTransform_None"
  UE.USPAudioSystem.StopAudioOnTransform_CPP(_SP.GetWorld(), EmitterID, Tag)
end

function AudioUtil.ReleaseAudioOnTransformAfterPlayback(EmitterID, Tag)
  Tag = Tag or "Audio_ReleaseAudioOnTransformAfterPlayback_None"
  UE.USPAudioSystem.ReleaseAudioOnTransformAfterPlayback_CPP(_SP.GetWorld(), EmitterID, Tag)
end

function AudioUtil.IsEmitterIDValid(EmitterID)
  return UE.USPAudioSystem.IsEmitterIDValid_CPP(_SP.GetWorld(), EmitterID)
end

function AudioUtil.LoadAudioEventAssetAsync(AudioID, Tag)
  Tag = Tag or "Audio_LoadAudioEventAssetAsync_None"
  UE.USPAudioSystem.LoadEventAsyncForPreload_CPP(AudioID, Tag, _SP.GetWorld())
end

function AudioUtil.LoadAudioEventAssetAsyncByTab(AudioTbl, Tag)
  for _, AudioID in pairs(AudioTbl) do
    Tag = Tag or "Audio_LoadAudioEventAssetAsyncByTab_None"
    UE.USPAudioSystem.LoadEventAsyncForPreload_CPP(AudioID, Tag, _SP.GetWorld())
  end
end

function AudioUtil.ReleaseAudioEventAsset(AudioID)
  UE.USPAudioSystem.ReleaseEventForPreload_CPP(AudioID, _SP.GetWorld())
end

function AudioUtil.ReleaseAudioEventAssetByTab(AudioTbl)
  for _, AudioID in pairs(AudioTbl) do
    UE.USPAudioSystem.ReleaseEventForPreload_CPP(AudioID, _SP.GetWorld())
  end
end

function AudioUtil.LoadTableToESMediaAndCookieTable(Chapter, Act, TablePathToAdd, Tag, MainCharacterGenderName, NeedCommonDT)
  Tag = Tag or "Audio_LoadTableToESMediaAndCookieTable_None"
  return UE.USPAudioSystem.LoadTableToESMediaAndCookieTableEx_CPP(Chapter, Act, TablePathToAdd, Tag, MainCharacterGenderName, true == NeedCommonDT, _SP.GetWorld())
end

function AudioUtil.UnloadTableFromESMediaAndCookieTable(Chapter, Act, TablePathToRemove, MainCharacterGenderName, NeedCommonDT)
  return UE.USPAudioSystem.UnloadTableFromESMediaAndCookieTableEx_CPP(Chapter, Act, TablePathToRemove, MainCharacterGenderName, true == NeedCommonDT, _SP.GetWorld())
end

function AudioUtil.SetLanguage(Language, OldLanguage)
  local fullType = _SP.MultiLanguageManager.Config.Short2Full[Language]
  if nil ~= fullType then
    UE.USPAudioSystem.SetLanguage_CPP(fullType, _SP.GetWorld())
    if nil ~= OldLanguage then
      AudioUtil.TrackVoiceLanguageChange(Language, OldLanguage)
    end
  end
end

function AudioUtil.TrackVoiceLanguageChange(Language, OldLanguage)
  local event_data = {}
  event_data.result = 0
  event_data.language_before = OldLanguage
  event_data.language = Language
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Language_Voice_Change, config.SubCategoryType.Language_Voice_Change, event_data)
end

function AudioUtil.PlayAudioByActorIDSync(AudioID, ActorType, ActorID, bDialogue)
  bDialogue = true == bDialogue
  if nil ~= AudioUtil and true == AudioUtil.EnableLog then
    _SP.Logger.Log(string.format("AudioUtil:PlayAudioAtActor, AudioID = %d, ActorType = %d, ActorID = %d, bDialogue = %s", AudioID, ActorType, ActorID, tostring(bDialogue)))
  end
  return UE.USPAudioSystem.RequestAudioAssembleSync_CPP(_SP.GetWorld(), AudioID, ActorType, ActorID, bDialogue)
end

function AudioUtil.PlayAudioByActorIDAsync(AudioID, ActorType, ActorID, bDialogue)
  bDialogue = true == bDialogue
  UE.USPAudioSystem.RequestAudioAssembleAsync_CPP(_SP.GetWorld(), AudioID, ActorType, ActorID, bDialogue)
end

function AudioUtil.AddAudioBox(AudioID, LuaBoxList)
  if nil == AudioID then
    _SP.Logger.LogWarn(string.format("AudioUtil:AddAudioBox, AudioID passed in is nil"))
    return
  end
  if nil == LuaBoxList then
    _SP.Logger.LogWarn(string.format("AudioUtil:AddAudioBox, LuaBoxList is nil with AudioID %d", AudioID))
    return
  end
  local IsContainsAudioBox = UE.USPAudioSystem.IsContainsAudioBox_CPP(_SP.GetWorld(), AudioID)
  if IsContainsAudioBox then
    return
  end
  local len = #LuaBoxList
  local FBoxList = table.create and table.create(len, 0) or {}
  for i = 1, len do
    FBoxList[i] = LuaBoxList[i].Box
  end
  UE.USPSystemFunctionLibrary.AddAudioBox(AudioID, FBoxList)
end

function AudioUtil.GetAudioBoxBounds(AudioID)
  if nil == AudioID then
    return false, 0, 0, 0, 0
  end
  return UE.USPAudioSystem.GetAudioBoxBounds_CPP(_SP.GetWorld(), AudioID)
end

function AudioUtil.IsPointInBoxs(AudioID, point)
  local px, py, pz = ReadVecXYZ(point)
  return UE.USPAudioSystem.IsPointInBoxs_CPP(_SP.GetWorld(), AudioID, UE.FVector(px, py, pz))
end

function AudioUtil.FindNearestPoint(AudioID, point)
  local px, py, pz = ReadVecXYZ(point)
  return UE.USPAudioSystem.FindNearestPoint_CPP(_SP.GetWorld(), AudioID, UE.FVector(px, py, pz))
end

function AudioUtil.EnterTimeDilation(DilationValue)
  if nil ~= AudioUtil and AudioUtil.EnableLog == true then
    _SP.Logger.Log("AudioUtil:EnterTimeDilation, DilationValue = ", DilationValue)
  end
  AudioUtil.SetRTPCValue(DilationValue, "Func_Set_Game_Velocity")
end

function AudioUtil.CancelTimeDilation()
  if nil ~= AudioUtil and AudioUtil.EnableLog == true then
    _SP.Logger.Log("AudioUtil:CancelTimeDilation")
  end
  AudioUtil.SetRTPCValue(1, "Func_Set_Game_Velocity")
end

function AudioUtil.SetAudioListenerScenarioState(bEnter, ScenarioType)
  UE.USPAudioSystem.SetAudioListenerScenarioState_CPP(bEnter, ScenarioType, _SP.GetWorld())
end

function AudioUtil.GetAudioSpatialLocation()
  local bEnabled, x, y, z = UE.USPAudioSystem.GetAudioSpatialLocation_CPP(_SP.GetWorld())
  return bEnabled, UE.FVector(x, y, z)
end

function AudioUtil.SetHeigthRTPC(RTPCValue)
  if nil ~= RTPCValue then
    UE.USPAudioSystem.SetHeightRTPC_CPP(RTPCValue, _SP.GetWorld())
  end
end

function AudioUtil.SeekToPosition(AudioID, PlayingID, Position)
  AudioID = AudioID or 0
  PlayingID = PlayingID or 0
  Position = Position and math.floor(Position + 0.5) or 0
  UE.USPAudioSystem.SeekOnEvent_CPP(AudioID, PlayingID, Position, _SP.GetWorld())
end

function AudioUtil.SeekBGMToPosition(Position)
  Position = Position and math.floor(Position + 0.5) or 0
  UE.USPAudioSystem.SeekOnBGM_CPP(Position, _SP.GetWorld())
end

function AudioUtil:GetAudioScaleLevelConfig(ScaleLevel)
  if self.DynamicScaleConfig ~= nil then
    local CurrentScaleLevel = ScaleLevel or _SP.DynamicScaleSystem:GetCurrentScaleLevel()
    local ScalePlatform = _SP.DynamicScaleSystem:GetScalePlatform()
    local PlatformConfig = self.DynamicScaleConfig[ScalePlatform] or self.DynamicScaleConfig[-1]
    local LevelConfig = PlatformConfig and PlatformConfig[CurrentScaleLevel]
    if nil ~= LevelConfig then
      return LevelConfig
    end
    local PCConfig = self.DynamicScaleConfig[_SP.CommonEnumType.EDynamicScalePlatform.PC]
    local DefaultLevel = _SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle
    if nil ~= PCConfig and nil ~= PCConfig[DefaultLevel] then
      _SP.Logger.LogWarn(string.format("AudioUtil: invalid scale config platform=%s level=%s, use PC Middle config", tostring(ScalePlatform), tostring(CurrentScaleLevel)))
      return PCConfig[DefaultLevel]
    end
  end
  if not self.ScaleLevelConfig then
    self.ScaleLevelConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AudioScaleLevelConfig)
    if not self.ScaleLevelConfig then
      _SP.Logger.Log("Failed to get stable  C_AudioScaleLevelConfig")
      return
    end
  end
  local CurScenarioScaleLevel = _SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle
  if self.ScaleLevelConfig[ScaleLevel] then
    CurScenarioScaleLevel = ScaleLevel
  end
  return self.ScaleLevelConfig[CurScenarioScaleLevel]
end

function AudioUtil:SetMaxPalyingSFXNumLevel(ScaleLevel)
  local LevelConfig = self:GetAudioScaleLevelConfig(ScaleLevel)
  if nil == LevelConfig or nil == LevelConfig.MaxPalyingAudio then
    return
  end
  self.MaxPalyingSFXNum = LevelConfig.MaxPalyingAudio
  UE.USPAudioSystem.SetMaxPalyingSFXNum_CPP(_SP.GetWorld(), LevelConfig.MaxPalyingAudio)
end

function AudioUtil:SetTickIntervalLevel(ScaleLevel)
  local LevelConfig = self:GetAudioScaleLevelConfig(ScaleLevel)
  if nil == LevelConfig then
    return
  end
  self.AudioTickInterval = LevelConfig.AudioTickInterval
  local AudioSystemModule = _SP.ModuleManager.CurrentModule.SubModules.AudioSystem
  if AudioSystemModule then
    local AudioSystem = AudioSystemModule:GetSubModuleSystem("3DAudioSystem")
    if AudioSystem then
      AudioSystem:ApplyScaleLevelConfig(LevelConfig)
    end
  end
end

function AudioUtil:OnScaleLevelChanged(ScaleLevel)
  if nil ~= AudioUtil and AudioUtil.EnableLog == true then
    _SP.Logger.Log("AudioUtil:OnScaleLevelChanged ScaleLevel = " .. ScaleLevel)
  end
  local LevelConfig = self:GetAudioScaleLevelConfig(ScaleLevel)
  if nil == LevelConfig then
    _SP.Logger.LogWarn(string.format("AudioUtil: no audio scale config for level=%s", tostring(ScaleLevel)))
    return
  end
  if nil ~= LevelConfig.MaxPalyingAudio then
    UE.USPAudioSystem.SetMaxPalyingSFXNum_CPP(_SP.GetWorld(), LevelConfig.MaxPalyingAudio)
    self.MaxPalyingSFXNum = LevelConfig.MaxPalyingAudio
  end
  self.AudioTickInterval = LevelConfig.AudioTickInterval
  self:ShowDebug()
  local AudioSystemModule = _SP.ModuleManager.CurrentModule.SubModules.AudioSystem
  if AudioSystemModule then
    local AudioSystem = AudioSystemModule:GetSubModuleSystem("3DAudioSystem")
    if AudioSystem then
      AudioSystem:ApplyScaleLevelConfig(LevelConfig)
    end
  end
end

function AudioUtil:ShowDebug()
end

return AudioUtil
