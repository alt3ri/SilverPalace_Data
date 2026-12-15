local ScenarioComponentExecutor = require("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/Component/ScenarioComponentExecutor")
local DragStrategyRegistry = require("Module/CommonSubModule/SubModule_Scenario/Controller/DragStrategy/DragStrategyRegistry")
local CrowdProcessor = require("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/ScenarioPlayer/NodeContentProcessors/CrowdProcessor")
local SubLevelProcessor = require("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/ScenarioPlayer/NodeContentProcessors/SubLevelProcessor")
local WorldActorProcessor = require("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/ScenarioPlayer/NodeContentProcessors/WorldActorProcessor")
local CScenarioPlayer = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/ScenarioPlayer/ScenarioPlayerBase")
local ScenarioDataTypes = {
  EmotionData = UE.EScenarioDataType.EmotionData,
  PlayAnimNodeData = UE.EScenarioDataType.PlayAnimNodeData,
  PlayLookAtCommonData = UE.EScenarioDataType.PlayLookAtCommonData,
  PlayLookAtData = UE.EScenarioDataType.PlayLookAtData,
  PlayPupilMoveData = UE.EScenarioDataType.PlayPupilMoveData,
  PlayEmotionEditData = UE.EScenarioDataType.PlayEmotionEditData,
  PlayMIEffectData = UE.EScenarioDataType.PlayMIEffectData,
  ShiftSpeakerData = UE.EScenarioDataType.ShiftSpeakerData,
  LightSpeakerData = UE.EScenarioDataType.LightSpeakerData,
  PlayEmotionData = UE.EScenarioDataType.PlayEmotionData,
  PhysicsData = UE.EScenarioDataType.PhysicsData,
  PlayNiagaraData = UE.EScenarioDataType.PlayNiagaraData,
  PlayEmotionActionData = UE.EScenarioDataType.PlayEmotionActionData,
  PlotItemData = UE.EScenarioDataType.PlotItemData
}
local LightType = {
  Dawn = 1,
  Noon = 2,
  Dusk = 3,
  Night = 4
}
local ScenarioAnimType = {
  BodyAction = 1,
  BodyTrans = 2,
  EmotionAction = 3,
  EmotionTrans = 4,
  BodyState = 5,
  EmotionState = 6
}
local ScenarioCameraPOVType = {Default = 0, UIInput = 1}
local WinkAnimName = "Blink"
local DefaultPupilMoveIntervalRange = UE.FVector2D(1.0, 1.5)
local SMALL_NUMBER = 1.0E-4
local EnableLuaShiftAnimRootSpeedScale = true
local ProbeGIScrollingUpdateScenarioInstanceIDs = {
  [31548] = true,
  [31382] = true,
  [31380] = true,
  [31379] = true,
  [31377] = true,
  [31373] = true,
  [31372] = true,
  [30197] = true,
  [30144] = true,
  [30119] = true,
  [30110] = true,
  [30072] = true
}

local function GetPupilMoveAnimLength(AnimLengths, Index)
  return math.max(0, tonumber(AnimLengths and AnimLengths[Index]) or 0)
end

local DelayTimerInterruptSpeedScale = 10000

function CScenarioPlayer:OnConstruct(PlayerParams)
  CScenarioPlayer.Super.OnConstruct(self, PlayerParams)
  self.bEnableTimerFadeOut = true
  self.bEnablePrepareProtect = true
  self.PlayerCachedData = {}
  self.ProbeGIScrollingUpdateRequestId = nil
  self.PendingProbeGICameraCurveStartArgs = nil
  self.bProbeGIDeferNextCameraCurveStart = false
  self.ObjectCache = {}
  self.ViewLocationCaches = {}
  self.OriginViewLocationHandle = -1
  self.bEnableViewLocation = true
  self.bWaitQTE = false
  self.bForbidSkip = false
  self.bReopenStartPlayback = false
end

function CScenarioPlayer:InitComponent()
  self.ComExecutor = ScenarioComponentExecutor.New(self)
  self.ComExecutor:AddComponent(ScenarioComponentExecutor.ComponentEnum.CameraBlendOut)
  self.ComExecutor:AddComponent(ScenarioComponentExecutor.ComponentEnum.SimpleCameraPivot)
  self.ComExecutor:AddComponent(ScenarioComponentExecutor.ComponentEnum.Character)
end

function CScenarioPlayer:RegisterNodeContentProcessors()
  CScenarioPlayer.Super.RegisterNodeContentProcessors(self)
  table.insert(self.NodeContentProcessors, CrowdProcessor.New())
  table.insert(self.NodeContentProcessors, SubLevelProcessor.New())
  table.insert(self.NodeContentProcessors, WorldActorProcessor.New())
end

CScenarioPlayer.RecyclableTables = CScenarioPlayer.Super.RecyclableTables

function CScenarioPlayer:UnRegisterSectionStreamingSourceEvent()
  if self.SectionStreamingSourceEventID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.SectionStreamingSourceEventID)
    self.SectionStreamingSourceEventID = nil
  end
end

function CScenarioPlayer:OnInitialize()
  CScenarioPlayer.Super.OnInitialize(self)
  self.SectionStreamingSourceState = {}
  self:UnRegisterSectionStreamingSourceEvent()
  self.SectionStreamingSourceEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnScenarioSectionStreamingSourceCompleted, self, self.OnSectionStreamingSourceCompleted)
  CScenarioPlayer.RecyclableTables.SpeakerSlotID2SpeakerID = true
  self.SpeakerSlotID2SpeakerID = self.SpeakerSlotID2SpeakerID or {}
  CScenarioPlayer.RecyclableTables.SpeakerID2InitSlotID = true
  self.SpeakerID2InitSlotID = self.SpeakerID2InitSlotID or {}
  CScenarioPlayer.RecyclableTables.SpeakerID2UID = true
  self.SpeakerID2UID = self.SpeakerID2UID or {}
  CScenarioPlayer.RecyclableTables.DelayAnimStateTimers = true
  self.DelayAnimStateTimers = self.DelayAnimStateTimers or {}
  CScenarioPlayer.RecyclableTables.DelayAnimationTimers = true
  self.DelayAnimationTimers = self.DelayAnimationTimers or {}
  CScenarioPlayer.RecyclableTables.DelayPupilMoveTimers = true
  self.DelayPupilMoveTimers = self.DelayPupilMoveTimers or {}
  CScenarioPlayer.RecyclableTables.PupilMoveAnimEndTimers = true
  self.PupilMoveAnimEndTimers = self.PupilMoveAnimEndTimers or {}
  CScenarioPlayer.RecyclableTables.PupilMoveNextTriggerTimers = true
  self.PupilMoveNextTriggerTimers = self.PupilMoveNextTriggerTimers or {}
  CScenarioPlayer.RecyclableTables.ActivePupilMoveLoopTimers = true
  self.ActivePupilMoveLoopTimers = self.ActivePupilMoveLoopTimers or {}
  CScenarioPlayer.RecyclableTables.DefaultPupilMoveSpeakerTimers = true
  self.DefaultPupilMoveSpeakerTimers = self.DefaultPupilMoveSpeakerTimers or {}
  CScenarioPlayer.RecyclableTables.DelayEmotionTimers = true
  self.DelayEmotionTimers = self.DelayEmotionTimers or {}
  CScenarioPlayer.RecyclableTables.DelayEmotionAnimationTimers = true
  self.DelayEmotionAnimationTimers = self.DelayEmotionAnimationTimers or {}
  CScenarioPlayer.RecyclableTables.DelayEmotionActionTimers = true
  self.DelayEmotionActionTimers = self.DelayEmotionActionTimers or {}
  CScenarioPlayer.RecyclableTables.DelayEmotionLoopWinkTimers = true
  self.DelayEmotionLoopWinkTimers = self.DelayEmotionLoopWinkTimers or {}
  CScenarioPlayer.RecyclableTables.DelayLookAtCurveTimers = true
  self.DelayLookAtCurveTimers = self.DelayLookAtCurveTimers or {}
  CScenarioPlayer.RecyclableTables.DelayEmotionEditTimers = true
  self.DelayEmotionEditTimers = self.DelayEmotionEditTimers or {}
  CScenarioPlayer.RecyclableTables.DelayMIEffectTimers = true
  self.DelayMIEffectTimers = self.DelayMIEffectTimers or {}
  CScenarioPlayer.RecyclableTables.PlayerChooseEmotionEditTimers = true
  self.PlayerChooseEmotionEditTimers = self.PlayerChooseEmotionEditTimers or {}
  CScenarioPlayer.RecyclableTables.DelayPlotItemTimers = true
  self.DelayPlotItemTimers = self.DelayPlotItemTimers or {}
  CScenarioPlayer.RecyclableTables.DelayCameraCurveTimers = true
  self.DelayCameraCurveTimers = self.DelayCameraCurveTimers or {}
  CScenarioPlayer.RecyclableTables.DelayPostProcessingTimers = true
  self.DelayPostProcessingTimers = self.DelayPostProcessingTimers or {}
  CScenarioPlayer.RecyclableTables.DelayCanceledPostProcessingTimers = true
  self.DelayCanceledPostProcessingTimers = self.DelayCanceledPostProcessingTimers or {}
  CScenarioPlayer.RecyclableTables.DelayCameraPostProcessingTimers = true
  self.DelayCameraPostProcessingTimers = self.DelayCameraPostProcessingTimers or {}
  CScenarioPlayer.RecyclableTables.DelayCancelCameraPostProcessingTimers = true
  self.DelayCancelCameraPostProcessingTimers = self.DelayCancelCameraPostProcessingTimers or {}
  CScenarioPlayer.RecyclableTables.DelayResetPhysicsTimers = true
  self.DelayResetPhysicsTimers = self.DelayResetPhysicsTimers or {}
  CScenarioPlayer.RecyclableTables.DelayShiftTimers = true
  self.DelayShiftTimers = self.DelayShiftTimers or {}
  CScenarioPlayer.RecyclableTables.DelayCameraShakeTimers = true
  self.DelayCameraShakeTimers = self.DelayCameraShakeTimers or {}
  CScenarioPlayer.RecyclableTables.DelayCancelCameraShakeTimers = true
  self.DelayDisableCameraShakeTimers = self.DelayDisableCameraShakeTimers or {}
  CScenarioPlayer.RecyclableTables.DelayCameraPOVTimers = true
  self.DelayCameraPOVTimers = self.DelayCameraPOVTimers or {}
  CScenarioPlayer.RecyclableTables.DelayCancelCameraPOVTimers = true
  self.DelayDisableCameraPOVTimers = self.DelayDisableCameraPOVTimers or {}
  CScenarioPlayer.RecyclableTables.DelayNiagaraTimers = true
  self.DelayNiagaraTimers = self.DelayNiagaraTimers or {}
  CScenarioPlayer.RecyclableTables.DelayNodeSequenceTimers = true
  self.DelayNodeSequenceTimers = self.DelayNodeSequenceTimers or {}
  CScenarioPlayer.RecyclableTables.DelayNodeSequenceUnloadTimers = true
  self.DelayNodeSequenceUnloadTimers = self.DelayNodeSequenceUnloadTimers or {}
  CScenarioPlayer.RecyclableTables.NodeSequenceStartedIDs = true
  self.NodeSequenceStartedIDs = self.NodeSequenceStartedIDs or {}
  CScenarioPlayer.RecyclableTables.NodeSequenceUnloadedIDs = true
  self.NodeSequenceUnloadedIDs = self.NodeSequenceUnloadedIDs or {}
  CScenarioPlayer.RecyclableTables.NodeSequenceUnloadOnScenarioEndIDs = true
  self.NodeSequenceUnloadOnScenarioEndIDs = self.NodeSequenceUnloadOnScenarioEndIDs or {}
  CScenarioPlayer.RecyclableTables.NodeSequenceLoadedIDs = true
  self.NodeSequenceLoadedIDs = self.NodeSequenceLoadedIDs or {}
  CScenarioPlayer.RecyclableTables.NodeSequenceLoadCallbacks = true
  self.NodeSequenceLoadCallbacks = self.NodeSequenceLoadCallbacks or {}
  CScenarioPlayer.RecyclableTables.NodeSequencePendingLoads = true
  self.NodeSequencePendingLoads = self.NodeSequencePendingLoads or {}
  self.bPreparingNodeSequences = false
  self.bCollectingNodeSequenceLoads = false
  self.bNodeSequencesPrepared = false
  self.NodeSequencePrepareTimer = nil
  CScenarioPlayer.RecyclableTables.DelayTimers = true
  self.DelayTimers = self.DelayTimers or {}
  CScenarioPlayer.RecyclableTables.WinkActionTimers = true
  self.WinkActionTimers = self.WinkActionTimers or {}
  CScenarioPlayer.RecyclableTables.ReversePlotActorAction = true
  self.ReversePlotActorAction = self.ReversePlotActorAction or {}
  CScenarioPlayer.RecyclableTables.ReversePlotActorEmotion = true
  self.ReversePlotActorEmotion = self.ReversePlotActorEmotion or {}
  if self.InstanceConfigTable and self.InstanceConfigTable[1] then
    if self.InstanceConfigTable[1].TemplateId then
      self.TemplateId = self.InstanceConfigTable[1].TemplateId
    end
    if self.InstanceConfigTable[1].bDefaultEmotionWithBlink then
      self.bDefaultEmotionWithBlink = self.InstanceConfigTable[1].bDefaultEmotionWithBlink
    end
    if self.InstanceConfigTable[1].CameraTransitionInCurveID then
      self.CameraTransitionInCurveID = self.InstanceConfigTable[1].CameraTransitionInCurveID
    end
    if self.InstanceConfigTable[1].CameraTransitionOutCurveID then
      self.CameraTransitionOutCurveID = self.InstanceConfigTable[1].CameraTransitionOutCurveID
    end
  end
  table.insert(self.DelayTimers, self.DelayCameraCurveTimers)
  table.insert(self.DelayTimers, self.DelayPostProcessingTimers)
  table.insert(self.DelayTimers, self.DelayCanceledPostProcessingTimers)
  table.insert(self.DelayTimers, self.DelayCameraPostProcessingTimers)
  table.insert(self.DelayTimers, self.DelayCancelCameraPostProcessingTimers)
  table.insert(self.DelayTimers, self.DelayResetPhysicsTimers)
  table.insert(self.DelayTimers, self.DelayShiftTimers)
  table.insert(self.DelayTimers, self.DelayLookAtCurveTimers)
  table.insert(self.DelayTimers, self.DelayEmotionEditTimers)
  table.insert(self.DelayTimers, self.DelayMIEffectTimers)
  table.insert(self.DelayTimers, self.PlayerChooseEmotionEditTimers)
  table.insert(self.DelayTimers, self.DelayCameraShakeTimers)
  table.insert(self.DelayTimers, self.DelayDisableCameraShakeTimers)
  table.insert(self.DelayTimers, self.DelayCameraPOVTimers)
  table.insert(self.DelayTimers, self.DelayDisableCameraPOVTimers)
  table.insert(self.DelayTimers, self.DelayNiagaraTimers)
  table.insert(self.DelayTimers, self.DelayNodeSequenceTimers)
  table.insert(self.DelayTimers, self.DelayNodeSequenceUnloadTimers)
  table.insert(self.DelayTimers, self.DelayPlotItemTimers)
  table.insert(self.DelayTimers, self.DelayAnimationTimers)
  table.insert(self.DelayTimers, self.DelayPupilMoveTimers)
  table.insert(self.DelayTimers, self.PupilMoveAnimEndTimers)
  table.insert(self.DelayTimers, self.PupilMoveNextTriggerTimers)
  table.insert(self.DelayTimers, self.DelayAnimStateTimers)
  table.insert(self.DelayTimers, self.DelayEmotionTimers)
  table.insert(self.DelayTimers, self.DelayEmotionAnimationTimers)
  table.insert(self.DelayTimers, self.DelayEmotionActionTimers)
  table.insert(self.DelayTimers, self.DelayEmotionLoopWinkTimers)
  self:CreateReverseLookup(_SP.DataManager.DataEnumTypeConfig.PlotActorAction, self.ReversePlotActorAction)
  self:CreateReverseLookup(_SP.DataManager.DataEnumTypeConfig.PlotActorEmotion, self.ReversePlotActorEmotion)
  self.CameraPostProcessID = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ScenarioConfig, "CameraPostProcessID")
  self.CameraPostProcessID = tonumber(self.CameraPostProcessID) or 1
  self.CameraPostProcessID = math.floor(self.CameraPostProcessID)
  local DefaultIntervalMin = math.max(0, self:GetScenarioConfigValue("PupilMoveDefaultIntervalMin", 2) or 2)
  local DefaultIntervalMax = math.max(0, self:GetScenarioConfigValue("PupilMoveDefaultIntervalMax", 5) or 5)
  if DefaultIntervalMin <= 0 or DefaultIntervalMax <= 0 then
    DefaultIntervalMin = 2
    DefaultIntervalMax = 5
  end
  self.DefaultPupilMoveIntervalRange = UE.FVector2D(math.min(DefaultIntervalMin, DefaultIntervalMax), math.max(DefaultIntervalMin, DefaultIntervalMax))
  self.DefaultPupilMoveAmplitude = math.max(0, self:GetScenarioConfigValue("PupilMoveDefaultAmplitude", 0.5) or 0.5)
  local DefaultAmplitudeMin = math.max(0, self:GetScenarioConfigValue("PupilMoveDefaultAmplitudeMin", 0.2) or 0.2)
  local DefaultAmplitudeMax = math.max(0, self:GetScenarioConfigValue("PupilMoveDefaultAmplitudeMax", 0.8) or 0.8)
  self.DefaultPupilMoveAmplitudeRange = UE.FVector2D(math.min(DefaultAmplitudeMin, DefaultAmplitudeMax), math.max(DefaultAmplitudeMin, DefaultAmplitudeMax))
  self.DefaultPupilMoveInfos = nil
  self.GlobalTimeModule = self.ScenarioModule:GetOtherSubModule("GlobalTime")
  local SequenceSubModule = _SP.ModuleManager.CurrentModule.SubModules.SPSequenceManager
  self.SequenceManager = SequenceSubModule and SequenceSubModule.SubSystems.SPSequenceManager
  self.NodeSequenceStopCallbackID = self.SequenceManager and self.SequenceManager:RegisterSPSequenceStopedCallback(self, self.OnNodeSequenceStopped)
  self.bPlayingNewNode = false
end

function CScenarioPlayer:CreateCppObject(DataType)
  local Handle = self.ScenarioSys.ScenarioCppObjectCaches:AcquireObject(DataType)
  if not Handle then
    self:LogDetail(string.format("CScenarioPlayer:CreateCppObject Failed: DataType: %s", DataType))
    return nil
  end
  self.ObjectCache[Handle] = true
  return Handle
end

function CScenarioPlayer:GetCppObject(Handle)
  return self.ScenarioSys.ScenarioCppObjectCaches:GetObject(Handle)
end

function CScenarioPlayer:ReleaseCppObject(Handle)
  if not Handle then
    return
  end
  self.ScenarioSys.ScenarioCppObjectCaches:Release(Handle)
  self.ObjectCache[Handle] = nil
end

function CScenarioPlayer:IsCppObjectCached(Handle)
  return self.ObjectCache[Handle] == true
end

function CScenarioPlayer:ReleaseAllCppObject()
  for Handle, _ in pairs(self.ObjectCache) do
    self:ReleaseCppObject(Handle)
  end
end

function CScenarioPlayer:GetNodeContentTime(NodeContent)
  if not NodeContent then
    return
  end
  local ContentTime = NodeContent.ContentTime
  local bChangeContentTime = true
  if not bChangeContentTime then
    return ContentTime
  end
  if nil == ContentTime or 0 == ContentTime then
    return ContentTime
  end
  local AudioTransTypes, AudioTransTimes = self:GetNodeAudioTransData(NodeContent)
  if not AudioTransTypes or not AudioTransTimes then
    return ContentTime
  end
  local CurAudioTransType = _SP.GameSettingSystem:GetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingID.VoiceLanguage)
  if CurAudioTransType == _SP.DataManager.DataEnumTypeConfig.VoiceTypeEnum.c_zh then
    return ContentTime
  end
  local NodeContentMixSpeedScale = self:GetScenarioConfigValue("NodeContentMixSpeedScale", 0.7)
  for Ndx, AudioTransType in ipairs(AudioTransTypes) do
    if AudioTransType == CurAudioTransType then
      local AudioTransTime = AudioTransTimes[Ndx]
      if nil == AudioTransTime or 0 == AudioTransTime then
        return ContentTime
      end
      local SpeedScale = ContentTime / AudioTransTime
      if NodeContentMixSpeedScale <= SpeedScale then
        return ContentTime
      end
      local OffsetTime = AudioTransTime - ContentTime / NodeContentMixSpeedScale
      return ContentTime, true, ContentTime, OffsetTime * NodeContentMixSpeedScale
    end
  end
  return ContentTime
end

function CScenarioPlayer:GetSubtitleContentTimeScale(NodeContent)
  local ContentTimeScale = CScenarioPlayer.Super.GetSubtitleContentTimeScale(self, NodeContent)
  return ContentTimeScale * self:GetNodeContentSpeedScale(NodeContent)
end

function CScenarioPlayer:GetNodeContentSpeedScale(NodeContent)
  if nil == NodeContent then
    if not self.CurrentNode or not self.NodeContentTable[self.CurrentNode] then
      return 1.0
    end
    NodeContent = self.NodeContentTable[self.CurrentNode]
  end
  local AudioTransTypes, AudioTransTimes = self:GetNodeAudioTransData(NodeContent)
  if not AudioTransTypes or not AudioTransTimes then
    return 1.0
  end
  local CurAudioTransType = _SP.GameSettingSystem:GetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingID.VoiceLanguage)
  if CurAudioTransType == _SP.DataManager.DataEnumTypeConfig.VoiceTypeEnum.c_zh then
    return 1.0
  end
  local ContentTime = NodeContent.ContentTime
  if nil == ContentTime or 0 == ContentTime then
    return 1.0
  end
  local NodeContentMixSpeedScale = self:GetScenarioConfigValue("NodeContentMixSpeedScale", 0.7)
  local NodeContentMaxSpeedScale = self:GetScenarioConfigValue("NodeContentMaxSpeedScale", 1.3)
  for Ndx, AudioTransType in ipairs(AudioTransTypes) do
    if AudioTransType == CurAudioTransType then
      local AudioTransTime = AudioTransTimes[Ndx]
      if nil == AudioTransTime or 0 == AudioTransTime then
        return 1.0
      end
      return math.max(NodeContentMixSpeedScale, math.min(NodeContentMaxSpeedScale, ContentTime / AudioTransTime))
    end
  end
  return 1.0
end

function CScenarioPlayer:SetNodePlotGlobalPlayRate(bNodeStart)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == SPPlotActorManager then
    self:LogDetail("CScenarioPlayer:SetNodePlotGlobalPlayRate SPPlotActorManager is nil", self.LogVerbosity.Warning)
    return
  end
  local NodeContentSpeedScale = 1.0
  if bNodeStart then
    NodeContentSpeedScale = self:GetNodeContentSpeedScale()
  end
  for _, SpeakerUID in pairs(self.SpeakerID2UID) do
    if not SPPlotActorManager:SetPlotGlobalPlayRate(SpeakerUID, NodeContentSpeedScale) then
      self:LogDetail(string.format("CScenarioPlayer:SetNodePlotGlobalPlayRate SetPlotGlobalPlayRate failed, SpeakerUID: %s, PlayRate: %s", SpeakerUID, NodeContentSpeedScale), self.LogVerbosity.Warning)
    end
  end
end

function CScenarioPlayer:SetForbidInputOrbitalCameraPlayRate(bNodeStart)
  if not _SP.CameraSystem then
    return
  end
  local CameraPlayRate = 1.0
  if bNodeStart then
    CameraPlayRate = self:GetNodeContentSpeedScale()
  end
  if nil == CameraPlayRate or CameraPlayRate < 0 then
    self:LogDetail(string.format("CScenarioPlayer:SetForbidInputOrbitalCameraPlayRate invalid CameraPlayRate: %s, fallback to 1.0, CurrentNode: %s", tostring(CameraPlayRate), tostring(self.CurrentNode)), self.LogVerbosity.Warning)
    CameraPlayRate = 1.0
  end
  _SP.Logger.Log(string.format("CScenarioPlayer:SetForbidInputOrbitalCameraPlayRate CameraPlayRate: %s, CurrentNode: %s, bNodeStart: %s", tostring(CameraPlayRate), tostring(self.CurrentNode), tostring(bNodeStart)))
  _SP.CameraSystem:SetForbidInputOrbPlayRate(CameraPlayRate)
end

function CScenarioPlayer:GetShiftAnimRootCurveInvSpeedScale()
  local NodeSpeedScale = self:GetNodeContentSpeedScale()
  if not NodeSpeedScale or NodeSpeedScale <= 0 or 1 == NodeSpeedScale then
    return 1.0
  end
  return 1.0 / NodeSpeedScale
end

function CScenarioPlayer:ScaleShiftAnimRootCurveForSpeed(Data, InvSpeedScale)
  local Backups = {}
  if not InvSpeedScale or InvSpeedScale <= 0 or 1 == InvSpeedScale then
    return Backups
  end
  local Manager = self:GetScenarioPlayerManager()
  local Player = Manager and Manager.PlayersMap and Manager.PlayersMap:FindRef(self.ScenarioInstanceID)
  if not Player then
    return Backups
  end
  local CurveMap = Player.LoadedShiftAnimRootCurves
  if not CurveMap then
    return Backups
  end
  local ShiftModes = Data.ShiftPositionModes
  local CurveIDs = Data.SpeakerAnimRootCurveIDs
  if nil == ShiftModes or nil == CurveIDs then
    return Backups
  end
  local AnimCurveMode = _SP.DataManager.DataEnumTypeConfig.SPPlotPositionShiftMode.eShiftMode_AnimCurve
  for i = 1, ShiftModes:Length() do
    if ShiftModes[i] == AnimCurveMode then
      local Group = CurveMap:FindRef(CurveIDs[i])
      if Group then
        local Curves = Group.AnimRootCurveData
        for c = 1, Curves:Length() do
          local Curve = Curves:GetRef(c)
          local Keys = Curve and Curve.Keys
          if Keys then
            for k = 1, Keys:Length() do
              local Key = Keys:GetRef(k)
              table.insert(Backups, {
                Key = Key,
                Time = Key.Time,
                ArriveTangent = Key.ArriveTangent,
                LeaveTangent = Key.LeaveTangent
              })
              Key.Time = Key.Time * InvSpeedScale
              Key.ArriveTangent = Key.ArriveTangent / InvSpeedScale
              Key.LeaveTangent = Key.LeaveTangent / InvSpeedScale
            end
          end
        end
      end
    end
  end
  return Backups
end

function CScenarioPlayer:RestoreShiftAnimRootCurveForSpeed(Backups)
  for i = 1, #Backups do
    local Item = Backups[i]
    Item.Key.Time = Item.Time
    Item.Key.ArriveTangent = Item.ArriveTangent
    Item.Key.LeaveTangent = Item.LeaveTangent
  end
end

function CScenarioPlayer:GetNodeCameraData(NodeContent, NodeData)
  if not NodeContent.CameraCurveIDs or #NodeContent.CameraCurveIDs < 1 then
    return
  end
  local DelayTimes
  if not NodeContent.CameraCurveDelayTimes or 0 == #NodeContent.CameraCurveDelayTimes then
    DelayTimes = {0.0}
  else
    DelayTimes = NodeContent.CameraCurveDelayTimes
  end
  local CameraDataTable = self:GetParamTable()
  local bAdded = false
  local NodeContentTime = self:GetNodeContentTime(NodeContent)
  local NodeContentSpeedScale = self:GetNodeContentSpeedScale(NodeContent)
  for i, DelayTime in ipairs(DelayTimes) do
    if NodeContent.CameraCurveIDs[i] and NodeContent.CameraCurveIDs[i] > 0 then
      DelayTime = self:FormatDelayTime(DelayTime)
      local paramTab = self:GetParamTable()
      paramTab.OrbitalCameraID = NodeContent.CameraCurveIDs[i]
      paramTab.PlayTime = NodeContentTime or 0
      paramTab.StartPercent = 0
      paramTab.EndPercent = 100
      paramTab.bReverse = false
      paramTab.ClapperTransform = nil
      paramTab.PlayRate = NodeContentSpeedScale
      CameraDataTable[DelayTime] = paramTab
      bAdded = true
    end
  end
  if bAdded then
    local DelayTimeList = {}
    for DelayTime in pairs(CameraDataTable) do
      table.insert(DelayTimeList, DelayTime)
    end
    table.sort(DelayTimeList)
    if #DelayTimeList > 1 then
      for i = 1, #DelayTimeList - 1 do
        local Data = CameraDataTable[DelayTimeList[i]]
        local NextData = CameraDataTable[DelayTimeList[i + 1]]
        if Data and NextData and NextData.OrbitalCameraID and NextData.OrbitalCameraID > 0 then
          Data.NextOrbitalCameraID = NextData.OrbitalCameraID
        end
      end
    end
    NodeData.CameraDataTable = CameraDataTable
  else
    self:RecycleParamTable(CameraDataTable)
  end
end

function CScenarioPlayer:GetNodeShiftSpeakData(NodeContent, NodeData)
  local NodeSpeedScale = self:GetNodeContentSpeedScale(NodeContent)
  local bNeedAnimRootSpeedScale = EnableLuaShiftAnimRootSpeedScale and nil ~= NodeSpeedScale and NodeSpeedScale > 0 and 1 ~= NodeSpeedScale
  local AnimCurveMode = _SP.DataManager.DataEnumTypeConfig.SPPlotPositionShiftMode.eShiftMode_AnimCurve
  local ShiftDelayTimes = self.ScenarioSys.GetTmpTable("ShiftDelayTimes")
  if NodeContent.ShiftedSpeakerIDs then
    if not NodeContent.ShiftDelayTimes or 0 == #NodeContent.ShiftDelayTimes then
      for i = 1, #NodeContent.ShiftedSpeakerIDs do
        ShiftDelayTimes[i] = 0
      end
    else
      ShiftDelayTimes = NodeContent.ShiftDelayTimes
    end
  end
  local ShiftDelayTimeDataHandles = self:GetParamTable()
  for i, DelayTime in ipairs(ShiftDelayTimes) do
    DelayTime = self:FormatDelayTime(DelayTime)
    local Handle = ShiftDelayTimeDataHandles[DelayTime]
    if nil == Handle then
      Handle = self:CreateCppObject(ScenarioDataTypes.ShiftSpeakerData)
      ShiftDelayTimeDataHandles[DelayTime] = Handle
    end
    local Data = self:GetCppObject(Handle)
    local ShiftMode = NodeContent.ShiftPositionModes and NodeContent.ShiftPositionModes[i] or _SP.DataManager.DataEnumTypeConfig.SPPlotPositionShiftMode.eShiftMode_NoShift
    local MoveTime = NodeContent.ShiftedTimes and NodeContent.ShiftedTimes[i] or 0.001
    if bNeedAnimRootSpeedScale and ShiftMode == AnimCurveMode then
      MoveTime = MoveTime / NodeSpeedScale
    end
    Data.SpeakerIDs:Add(NodeContent.ShiftedSpeakerIDs[i])
    Data.SpeakerTargetSlotIDs:Add(NodeContent.ShiftedToSlotIDs and NodeContent.ShiftedToSlotIDs[i] or -1)
    Data.SpeakerStartSlotIDs:Add(NodeContent.ShiftStartSlotIDs and NodeContent.ShiftStartSlotIDs[i] or -1)
    Data.SpeakerMoveTimes:Add(MoveTime)
    Data.ShiftProgressCurveIDs:Add(NodeContent.ShiftProgressCurveIDs and NodeContent.ShiftProgressCurveIDs[i] or 0)
    Data.ShiftPositionModes:Add(ShiftMode)
    Data.TranslateSpeeds:Add(NodeContent.TranslateSpeeds and NodeContent.TranslateSpeeds[i] or 1)
    Data.SpeakerAnimRootCurveIDs:Add(NodeContent.AnimRootCurveIDs and NodeContent.AnimRootCurveIDs[i] or 0)
  end
  NodeData.ShiftSpeakerDataHandles = ShiftDelayTimeDataHandles
end

function CScenarioPlayer:GetAnimActionLength(NodeContent, Index)
  local AnimActionPlayRange = NodeContent.AnimActionPlayRanges and NodeContent.AnimActionPlayRanges[Index]
  local AnimActionPlayRate = NodeContent.AnimActionPlayRates and NodeContent.AnimActionPlayRates[Index] or 1.0
  if AnimActionPlayRange and AnimActionPlayRange.y - AnimActionPlayRange.x > 0 and AnimActionPlayRate > 0 then
    return (AnimActionPlayRange.y - AnimActionPlayRange.x) / AnimActionPlayRate
  end
  local SpeakerID = NodeContent.AnimActionSpeakerIDs and NodeContent.AnimActionSpeakerIDs[Index] or 0
  local ActionMode = NodeContent.ActionModes and NodeContent.ActionModes[Index] or 1
  local AnimAction = NodeContent.AnimActions and NodeContent.AnimActions[Index] or ""
  local AnimActionPreStates = NodeContent.AnimActionPreStates and NodeContent.AnimActionPreStates[Index] or ""
  local AnimActionCurStates = NodeContent.AnimActionCurStates and NodeContent.AnimActionCurStates[Index] or ""
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if ScenarioPlayerManager and SpeakerID > 0 then
    return ScenarioPlayerManager:GetBodyActionAnimLength(self.ScenarioInstanceID, SpeakerID, ActionMode, AnimActionPreStates, AnimActionCurStates, AnimAction) / AnimActionPlayRate
  else
    return 0
  end
end

function CScenarioPlayer:GetBodyAnimationLength(NodeContent, Index)
  local BodyAnimationPlayRange = NodeContent.BodyAnimationPlayRanges and NodeContent.BodyAnimationPlayRanges[Index]
  local BodyAnimationPlayRate = NodeContent.BodyAnimationPlayRates and NodeContent.BodyAnimationPlayRates[Index] or 1.0
  if BodyAnimationPlayRange and BodyAnimationPlayRange.y - BodyAnimationPlayRange.x > 0 and BodyAnimationPlayRate > 0 then
    return (BodyAnimationPlayRange.y - BodyAnimationPlayRange.x) / BodyAnimationPlayRate
  end
  local TableIndex = NodeContent.BodyAnimationTableIndices and NodeContent.BodyAnimationTableIndices[Index]
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if ScenarioPlayerManager and TableIndex then
    return ScenarioPlayerManager:GetBodyAnimationLength(self.ScenarioInstanceID, TableIndex) / BodyAnimationPlayRate
  else
    return 0
  end
end

function CScenarioPlayer:GetBodyAnimationHoldPoseOnFinishs(NodeContent, BodyAnimationDelayTimes)
  local HoldPoseOnFinishs = {}
  local SpeakerAnimations = {}
  local AssetLengths = {}
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  for Index, DelayTime in ipairs(BodyAnimationDelayTimes) do
    HoldPoseOnFinishs[Index] = false
    local SpeakerID = NodeContent.BodyAnimationSpeakerIDs[Index]
    local TableIndex = NodeContent.BodyAnimationTableIndices[Index]
    local PlayRate = NodeContent.BodyAnimationPlayRates and NodeContent.BodyAnimationPlayRates[Index] or 1.0
    local Length
    if ScenarioPlayerManager and TableIndex and PlayRate > 0 and PlayRate < math.huge then
      local AssetLength = AssetLengths[TableIndex]
      if nil == AssetLength then
        AssetLength = ScenarioPlayerManager:GetBodyAnimationLength(self.ScenarioInstanceID, TableIndex)
        AssetLengths[TableIndex] = AssetLength
      end
      if AssetLength and AssetLength > 0 and AssetLength < math.huge then
        local PlayRange = NodeContent.BodyAnimationPlayRanges and NodeContent.BodyAnimationPlayRanges[Index]
        if not PlayRange or 0 == PlayRange.x and 0 == PlayRange.y then
          Length = AssetLength / PlayRate
        elseif PlayRange.x >= 0 and PlayRange.x < PlayRange.y and AssetLength >= PlayRange.y then
          Length = (PlayRange.y - PlayRange.x) / PlayRate
        end
      end
    end
    if SpeakerID then
      local Animations = SpeakerAnimations[SpeakerID]
      if not Animations then
        Animations = {}
        SpeakerAnimations[SpeakerID] = Animations
      end
      Animations[#Animations + 1] = {
        Index = Index,
        DelayTime = self:FormatDelayTime(DelayTime),
        Length = Length
      }
    end
  end
  local ContinuityTolerance = 0.001000001
  for _, Animations in pairs(SpeakerAnimations) do
    table.sort(Animations, function(A, B)
      return A.DelayTime < B.DelayTime
    end)
    for Position = 1, #Animations - 1 do
      local Current = Animations[Position]
      local Next = Animations[Position + 1]
      local Index = Current.Index
      local IsLoop = NodeContent.BodyAnimationIsLoops and 1 == NodeContent.BodyAnimationIsLoops[Index]
      local BlendOut = NodeContent.BodyAnimationBlendTimes and NodeContent.BodyAnimationBlendTimes[Index * 2]
      if not IsLoop and 0 == BlendOut and Current.Length and Next.Length and ContinuityTolerance >= math.abs(Current.DelayTime + Current.Length - Next.DelayTime) then
        HoldPoseOnFinishs[Index] = true
        self:LogDetail(string.format("CScenarioPlayer:GetBodyAnimationHoldPoseOnFinishs NodeID=%s SpeakerID=%s DelayTime=%s Length=%s HoldPoseOnFinishs=true", tostring(NodeContent.ID), tostring(NodeContent.BodyAnimationSpeakerIDs[Index]), tostring(Current.DelayTime), tostring(Current.Length)))
      end
    end
  end
  return HoldPoseOnFinishs
end

function CScenarioPlayer:GetNodeAnimationData(NodeContent, NodeData)
  local AnimationStateDelayTimes = self.ScenarioSys.GetTmpTable("AnimationStateDelayTimes")
  if NodeContent.AnimationStates then
    if not NodeContent.AnimationStateDelayTimes or 0 == #NodeContent.AnimationStateDelayTimes then
      for i = 1, #NodeContent.AnimationStates do
        AnimationStateDelayTimes[i] = 0
      end
    else
      AnimationStateDelayTimes = NodeContent.AnimationStateDelayTimes
    end
  end
  local AnimStateDelayTimeHandles = self:GetParamTable()
  for i, DelayTime in ipairs(AnimationStateDelayTimes) do
    DelayTime = self:FormatDelayTime(DelayTime)
    local AnimStateHandle = AnimStateDelayTimeHandles[DelayTime]
    if nil == AnimStateHandle then
      AnimStateHandle = self:CreateCppObject(ScenarioDataTypes.PlayAnimNodeData)
      AnimStateDelayTimeHandles[DelayTime] = AnimStateHandle
    end
    local AnimStateData = self:GetCppObject(AnimStateHandle)
    AnimStateData.NodeContentID = NodeContent.ID
    AnimStateData.AnimStateSpeakerIDs:Add(NodeContent.AnimationStateSpeakerIDs[i])
    AnimStateData.AnimStates:Add(NodeContent.AnimationStates[i])
    if NodeContent.AnimStateBlendTimes then
      AnimStateData.AnimStateBlendTimes:Add(NodeContent.AnimStateBlendTimes[i])
    end
    if NodeContent.AnimStateBlendInTypes then
      AnimStateData.AnimStateBlendInTypes:Add(NodeContent.AnimStateBlendInTypes[i])
    end
  end
  NodeData.AnimStateHandles = AnimStateDelayTimeHandles
  local AnimationActionDelayTimes = self.ScenarioSys.GetTmpTable("AnimationActionDelayTimes")
  if NodeContent.AnimActions then
    if not NodeContent.AnimationActionDelayTimes or 0 == #NodeContent.AnimationActionDelayTimes then
      for i = 1, #NodeContent.AnimActions do
        AnimationActionDelayTimes[i] = 0
      end
    else
      AnimationActionDelayTimes = NodeContent.AnimationActionDelayTimes
    end
  end
  local NodeContentTime, bNeedBlendOut, ConfigContentTime, OffsetTime = self:GetNodeContentTime(NodeContent)
  NodeContentTime = NodeContentTime or 0
  OffsetTime = tonumber(OffsetTime) or 0
  local AnimActionDelayTimeHandles = self:GetParamTable()
  for i, DelayTime in ipairs(AnimationActionDelayTimes) do
    local Length = self:GetAnimActionLength(NodeContent, i)
    local ReminLength = Length - NodeContentTime + DelayTime
    local ConfigDelayTime = DelayTime
    DelayTime = self:FormatDelayTime(DelayTime)
    local AnimActionHandle = AnimActionDelayTimeHandles[DelayTime]
    if nil == AnimActionHandle then
      AnimActionHandle = self:CreateCppObject(ScenarioDataTypes.PlayAnimNodeData)
      AnimActionDelayTimeHandles[DelayTime] = AnimActionHandle
    end
    local ActionMode = NodeContent.ActionModes[i] or 1
    local AnimActionData, TargetAnimState
    if ActionMode == _SP.DataManager.DataEnumTypeConfig.PlotActionMode.eActMode_Transition then
      local executeTime = -1
      if NodeContent.AnimationStateSpeakerIDs and #NodeContent.AnimationStateSpeakerIDs > 0 then
        for x = 1, #NodeContent.AnimationStateSpeakerIDs do
          if NodeContent.AnimationStateSpeakerIDs[x] == NodeContent.AnimActionSpeakerIDs[i] then
            local time = self:FormatDelayTime(NodeContent.AnimationStateDelayTimes[x] or 0)
            if DelayTime <= time and (executeTime < 0 or executeTime >= time) then
              executeTime = time
              TargetAnimState = NodeContent.AnimationStates[x] or "Natural"
            end
          end
        end
      end
      if TargetAnimState then
        AnimActionData = self:GetCppObject(AnimActionHandle)
      end
    else
      AnimActionData = self:GetCppObject(AnimActionHandle)
      TargetAnimState = "Natural"
    end
    if AnimActionData then
      local NodeContentID = NodeContent.ID
      local SpeakerID = NodeContent.AnimActionSpeakerIDs[i]
      local AnimAction = NodeContent.AnimActions[i]
      local AnimActionPreState = NodeContent.AnimActionPreStates and NodeContent.AnimActionPreStates[i]
      if not AnimActionPreState then
        self:LogDetail("AnimActionPreState not find: ", self.LogVerbosity.Warning)
        AnimActionPreState = "Natural"
      end
      local AnimActionCurState = NodeContent.AnimActionCurStates and NodeContent.AnimActionCurStates[i]
      if not AnimActionCurState then
        self:LogDetail("AnimActionCurState not find: ", self.LogVerbosity.Warning)
        AnimActionCurState = "Natural"
      end
      AnimActionData.NodeContentID = NodeContentID
      AnimActionData.AnimActionSpeakerIDs:Add(SpeakerID)
      AnimActionData.AnimActions:Add(AnimAction)
      AnimActionData.AnimActionPreStates:Add(AnimActionPreState)
      AnimActionData.AnimActionCurStates:Add(AnimActionCurState)
      if NodeContentTime <= ConfigDelayTime + Length + SMALL_NUMBER and (not self:GetAutoStateByNodeContentID(NodeContentID) or OffsetTime > 0) then
        AnimActionData.AnimActionOnLastNodeContentTime:Add(true)
      else
        AnimActionData.AnimActionOnLastNodeContentTime:Add(false)
      end
      local ActRate = 1.0
      if NodeContent.AnimActionPlayRates then
        ActRate = nil ~= NodeContent.AnimActionPlayRates[i] and NodeContent.AnimActionPlayRates[i] or 1.0
      end
      AnimActionData.AnimActionPlayRates:Add(ActRate)
      local ActMode = 1
      if NodeContent.ActionModes then
        ActMode = ActionMode
      end
      AnimActionData.ActionModes:Add(ActMode)
      local ABlendIn = 0.2
      local ABlendOut = 0.2
      if NodeContent.AnimActionBlendTimes then
        ABlendIn = nil ~= NodeContent.AnimActionBlendTimes[i * 2 - 1] and NodeContent.AnimActionBlendTimes[i * 2 - 1] or 0.2
        ABlendOut = nil ~= NodeContent.AnimActionBlendTimes[i * 2] and NodeContent.AnimActionBlendTimes[i * 2] or 0.2
      end
      AnimActionData.AnimActionBlendTimes:Add(ABlendIn)
      AnimActionData.AnimActionBlendTimes:Add(ABlendOut)
      local AnimActionPlayRange = UE.FVector2D(0, 0)
      if NodeContent.AnimActionPlayRanges then
        local RawPlayRanges = NodeContent.AnimActionPlayRanges[i]
        if RawPlayRanges then
          AnimActionPlayRange = UE.FVector2D(RawPlayRanges.x, RawPlayRanges.y)
        end
      end
      AnimActionData.AnimActionPlayRanges:Add(AnimActionPlayRange)
      local AnimActionBlendInType = NodeContent.AnimActionBlendInTypes and NodeContent.AnimActionBlendInTypes[i] or 0
      local AnimActionBlendOutType = NodeContent.AnimActionBlendOutTypes and NodeContent.AnimActionBlendOutTypes[i] or 0
      AnimActionData.AnimActionBlendInTypes:Add(AnimActionBlendInType)
      AnimActionData.AnimActionBlendOutTypes:Add(AnimActionBlendOutType)
      if ReminLength > 0.001 then
        if not self.AnimActionOverNodeData then
          self.AnimActionOverNodeData = {}
        end
        if not self.AnimActionOverNodeData[NodeContentID] then
          self.AnimActionOverNodeData[NodeContentID] = {
            Played = false,
            SpeakersInfo = {}
          }
        end
        if not self.AnimActionOverNodeData[NodeContentID].SpeakersInfo[SpeakerID] then
          self.AnimActionOverNodeData[NodeContentID].SpeakersInfo[SpeakerID] = {}
        end
        local SpeakerInfo = self.AnimActionOverNodeData[NodeContentID].SpeakersInfo[SpeakerID]
        local info = {
          NodeContentID = NodeContentID,
          SpeakerID = SpeakerID,
          AnimAction = AnimAction,
          ActRate = ActRate,
          TargetAnimState = TargetAnimState,
          ActMode = ActMode,
          ABlendIn = ABlendIn,
          ABlendOut = ABlendOut,
          AnimActionPlayRange = AnimActionPlayRange,
          AnimActionBlendInType = AnimActionBlendInType,
          AnimActionBlendOutType = AnimActionBlendOutType,
          Length = Length,
          ReminLength = ReminLength,
          FirstReminLength = ReminLength,
          AnimActionPreState = AnimActionPreState,
          AnimActionCurState = AnimActionCurState,
          DelayTime = DelayTime
        }
        SpeakerInfo[#SpeakerInfo + 1] = info
      end
    end
  end
  NodeData.AnimActionHandles = AnimActionDelayTimeHandles
  if NodeContent.BodyAnimationTableIndices then
    local BodyAnimationDelayTimes = self.ScenarioSys.GetTmpTable("BodyAnimationDelayTimes")
    if not NodeContent.BodyAnimationDelayTimes or 0 == #NodeContent.BodyAnimationDelayTimes then
      for i = 1, #NodeContent.BodyAnimationTableIndices do
        BodyAnimationDelayTimes[i] = 0
      end
    else
      BodyAnimationDelayTimes = NodeContent.BodyAnimationDelayTimes
    end
    local BodyAnimationHoldPoseOnFinishs = self:GetBodyAnimationHoldPoseOnFinishs(NodeContent, BodyAnimationDelayTimes)
    local BodyAnimationBlendTimesLuaArray = _SP.BaseType.TArray.new()
    if NodeContent.BodyAnimationBlendTimes then
      for i = 1, #NodeContent.BodyAnimationBlendTimes do
        BodyAnimationBlendTimesLuaArray:Add(NodeContent.BodyAnimationBlendTimes[i])
      end
    end
    local BodyAnimationDelayTimeHandles = self:GetParamTable()
    local NodeContentID = NodeContent.ID
    for index, DelayTime in ipairs(BodyAnimationDelayTimes) do
      local Length = self:GetBodyAnimationLength(NodeContent, index)
      if bNeedBlendOut and math.abs(ConfigContentTime - DelayTime - Length) > 0.001 then
        bNeedBlendOut = false
      end
      local ReminLength = Length - NodeContentTime + DelayTime
      local ConfigDelayTime = DelayTime
      DelayTime = self:FormatDelayTime(DelayTime)
      local BodyAnimationDelayTimeHandle = BodyAnimationDelayTimeHandles[DelayTime]
      if nil == BodyAnimationDelayTimeHandle then
        BodyAnimationDelayTimeHandle = self:CreateCppObject(ScenarioDataTypes.PlayAnimNodeData)
        BodyAnimationDelayTimeHandles[DelayTime] = BodyAnimationDelayTimeHandle
      end
      local BodyAnimationDelayTimeElem = self:GetCppObject(BodyAnimationDelayTimeHandle)
      local SpeakerID = NodeContent.BodyAnimationSpeakerIDs[index]
      local TableIndex = NodeContent.BodyAnimationTableIndices[index]
      local IsLoop = NodeContent.BodyAnimationIsLoops and 1 == NodeContent.BodyAnimationIsLoops[index]
      BodyAnimationDelayTimeElem.NodeContentID = NodeContentID
      BodyAnimationDelayTimeElem.BodyAnimationTableIndices:Add(TableIndex)
      BodyAnimationDelayTimeElem.BodyAnimationSpeakerIDs:Add(SpeakerID)
      BodyAnimationDelayTimeElem.BodyAnimationIsLoops:Add(IsLoop)
      local HoldPoseOnFinish = true == BodyAnimationHoldPoseOnFinishs[index]
      BodyAnimationDelayTimeElem.BodyAnimationHoldPoseOnFinishs:Add(HoldPoseOnFinish)
      if not IsLoop and NodeContentTime <= ConfigDelayTime + Length + SMALL_NUMBER and (not self:GetAutoStateByNodeContentID(NodeContentID) or OffsetTime > 0) then
        BodyAnimationDelayTimeElem.BodyAnimOnLastNodeContentTime:Add(true)
      else
        BodyAnimationDelayTimeElem.BodyAnimOnLastNodeContentTime:Add(false)
      end
      local BlendInTime = BodyAnimationBlendTimesLuaArray:Get(index * 2 - 1)
      BlendInTime = nil ~= BlendInTime and BlendInTime or 0.25
      local BlendOutTime = BodyAnimationBlendTimesLuaArray:Get(index * 2)
      BlendOutTime = nil ~= BlendOutTime and BlendOutTime or 0.25
      if bNeedBlendOut and 0 == BlendOutTime and not HoldPoseOnFinish then
        BlendOutTime = 0.25
      end
      BodyAnimationDelayTimeElem.BodyAnimationBlendTimes:Add(BlendInTime)
      BodyAnimationDelayTimeElem.BodyAnimationBlendTimes:Add(BlendOutTime)
      local PlayRate = 1.0
      if NodeContent.BodyAnimationPlayRates then
        PlayRate = nil ~= NodeContent.BodyAnimationPlayRates[index] and NodeContent.BodyAnimationPlayRates[index] or 1.0
      end
      BodyAnimationDelayTimeElem.BodyAnimationPlayRates:Add(PlayRate)
      local PlayRange = UE.FVector2D(0, 0)
      if NodeContent.BodyAnimationPlayRanges then
        local RawPlayRanges = NodeContent.BodyAnimationPlayRanges[index]
        if RawPlayRanges then
          PlayRange = UE.FVector2D(RawPlayRanges.x, RawPlayRanges.y)
        end
      end
      BodyAnimationDelayTimeElem.BodyAnimationPlayRanges:Add(PlayRange)
      if ReminLength > 0.001 then
        if not self.BodyAnimationOverNodeData then
          self.BodyAnimationOverNodeData = {}
        end
        if not self.BodyAnimationOverNodeData[NodeContentID] then
          self.BodyAnimationOverNodeData[NodeContentID] = {
            Played = false,
            SpeakersInfo = {}
          }
        end
        if not self.BodyAnimationOverNodeData[NodeContentID].SpeakersInfo[SpeakerID] then
          self.BodyAnimationOverNodeData[NodeContentID].SpeakersInfo[SpeakerID] = {}
        end
        local SpeakerInfo = self.BodyAnimationOverNodeData[NodeContentID].SpeakersInfo[SpeakerID]
        local info = {
          NodeContentID = NodeContentID,
          SpeakerID = SpeakerID,
          TableIndex = TableIndex,
          IsLoop = IsLoop,
          HoldPoseOnFinish = HoldPoseOnFinish,
          BlendInTime = BlendInTime,
          BlendOutTime = BlendOutTime,
          PlayRate = PlayRate,
          PlayRange = PlayRange,
          Length = Length,
          ReminLength = ReminLength,
          FirstReminLength = ReminLength,
          DelayTime = DelayTime
        }
        SpeakerInfo[#SpeakerInfo + 1] = info
      end
    end
    NodeData.BodyAnimationHandles = BodyAnimationDelayTimeHandles
  end
end

function CScenarioPlayer:GetNodeEmotionData(NodeContent, NodeData)
  local EmotionDelayTimeHandles = self:GetParamTable()
  if not NodeContent.EmotionDelayTimes or 0 == #NodeContent.EmotionDelayTimes then
    if NodeContent.Emotions and #NodeContent.Emotions > 0 and NodeContent.EmotionSpeakerIDs and #NodeContent.EmotionSpeakerIDs > 0 and #NodeContent.Emotions == #NodeContent.EmotionSpeakerIDs then
      local EmotionHandle = self:CreateCppObject(ScenarioDataTypes.EmotionData)
      EmotionDelayTimeHandles[0] = EmotionHandle
      local EmotionData = self:GetCppObject(EmotionHandle)
      EmotionData.NodeContentID = NodeContent.ID
      for i = 1, #NodeContent.EmotionSpeakerIDs do
        EmotionData.SpeakerIDs:Add(NodeContent.EmotionSpeakerIDs[i])
      end
      for i = 1, #NodeContent.Emotions do
        EmotionData.Emotions:Add(NodeContent.Emotions[i])
      end
      if NodeContent.BlinkLoopTimes then
        for i = 1, #NodeContent.BlinkLoopTimes do
          EmotionData.BlinkLoopTimes:Add(NodeContent.BlinkLoopTimes[i])
        end
      end
      if NodeContent.bPlayMouthAnim then
        for i = 1, #NodeContent.bPlayMouthAnim do
          EmotionData.bPlayMouthAnims:Add(NodeContent.bPlayMouthAnim[i])
        end
      end
      if NodeContent.EmotionStateBlendTimes then
        for i = 1, #NodeContent.EmotionStateBlendTimes do
          EmotionData.EmotionStateBlendTimes:Add(NodeContent.EmotionStateBlendTimes[i])
        end
      end
      if NodeContent.EmotionStateBlendInTypes then
        for i = 1, #NodeContent.EmotionStateBlendInTypes do
          EmotionData.EmotionStateBlendInTypes:Add(NodeContent.EmotionStateBlendInTypes[i])
        end
      end
      if self.EmotionWeightTable then
        local NodeID = NodeContent.ID
        local EmotionWeightConfig = self.EmotionWeightTable[NodeID]
        if EmotionWeightConfig and EmotionWeightConfig.EmotionStateMouthWeight then
          for i = 1, #EmotionWeightConfig.EmotionStateMouthWeight do
            EmotionData.EmotionStateMouthWeight:Add(EmotionWeightConfig.EmotionStateMouthWeight[i] or -1)
          end
        end
      end
    end
  elseif NodeContent.Emotions and NodeContent.EmotionSpeakerIDs then
    for i, DelayTime in ipairs(NodeContent.EmotionDelayTimes) do
      DelayTime = self:FormatDelayTime(DelayTime)
      local EmotionHandle = EmotionDelayTimeHandles[DelayTime]
      if nil == EmotionHandle then
        EmotionHandle = self:CreateCppObject(ScenarioDataTypes.EmotionData)
        EmotionDelayTimeHandles[DelayTime] = EmotionHandle
      end
      local EmotionData = self:GetCppObject(EmotionHandle)
      EmotionData.NodeContentID = NodeContent.ID
      EmotionData.SpeakerIDs:Add(NodeContent.EmotionSpeakerIDs[i])
      EmotionData.Emotions:Add(NodeContent.Emotions[i])
      if NodeContent.EmotionStateBlendTimes then
        EmotionData.EmotionStateBlendTimes:Add(NodeContent.EmotionStateBlendTimes[i])
      end
      if NodeContent.EmotionStateBlendInTypes then
        EmotionData.EmotionStateBlendInTypes:Add(NodeContent.EmotionStateBlendInTypes[i])
      end
      if NodeContent.BlinkLoopTimes then
        EmotionData.BlinkLoopTimes:Add(NodeContent.BlinkLoopTimes[i])
      end
      if NodeContent.bPlayMouthAnim then
        EmotionData.bPlayMouthAnims:Add(NodeContent.bPlayMouthAnim[i])
      end
      if self.EmotionWeightTable then
        local NodeID = NodeContent.ID
        local EmotionWeightConfig = self.EmotionWeightTable[NodeID]
        if EmotionWeightConfig and EmotionWeightConfig.EmotionStateMouthWeight then
          EmotionData.EmotionStateMouthWeight:Add(EmotionWeightConfig.EmotionStateMouthWeight[i] or -1)
        end
      end
    end
  end
  NodeData.EmotionHandles = EmotionDelayTimeHandles
end

function CScenarioPlayer:GetNodePlayEmotionData(NodeContent, NodeData)
  local EmotionAnimationDelayTimes = self.ScenarioSys.GetTmpTable("EmotionAnimationDelayTimes")
  if NodeContent.EmotionAnimationTableIndices then
    if not NodeContent.EmotionAnimationDelayTimes or 0 == #NodeContent.EmotionAnimationDelayTimes then
      for i = 1, #NodeContent.EmotionAnimationTableIndices do
        EmotionAnimationDelayTimes[i] = 0
      end
    else
      EmotionAnimationDelayTimes = NodeContent.EmotionAnimationDelayTimes
    end
  end
  local PlayEmotionDelayTimeHandles = self:GetParamTable()
  local bAdded = false
  for i, DelayTime in ipairs(EmotionAnimationDelayTimes) do
    DelayTime = self:FormatDelayTime(DelayTime)
    local PlayEmotionHandle = PlayEmotionDelayTimeHandles[DelayTime]
    if nil == PlayEmotionHandle then
      PlayEmotionHandle = self:CreateCppObject(ScenarioDataTypes.PlayEmotionData)
      PlayEmotionDelayTimeHandles[DelayTime] = PlayEmotionHandle
    end
    local PlayEmotionData = self:GetCppObject(PlayEmotionHandle)
    PlayEmotionData.NodeContentID = NodeContent.ID
    PlayEmotionData.SpeakerIDs:Add(NodeContent.EmotionAnimationSpeakerIDs[i])
    PlayEmotionData.EmotionAnimationIndices:Add(NodeContent.EmotionAnimationTableIndices[i])
    local BlendInTime, BlendOutTime
    if NodeContent.EmotionAnimationBlendTimes then
      BlendInTime = NodeContent.EmotionAnimationBlendTimes[i * 2 - 1]
      BlendOutTime = NodeContent.EmotionAnimationBlendTimes[i * 2]
    end
    PlayEmotionData.EmotionAnimationBlendTimes:Add(nil ~= BlendInTime and BlendInTime or 0.25)
    PlayEmotionData.EmotionAnimationBlendTimes:Add(nil ~= BlendOutTime and BlendOutTime or 0.25)
    PlayEmotionData.EmotionAnimationIsLoops:Add(NodeContent.EmotionAnimationIsLoops and 1 == NodeContent.EmotionAnimationIsLoops[i] or false)
    PlayEmotionData.EmotionAnimationPlayRates:Add(NodeContent.EmotionAnimationPlayRates and NodeContent.EmotionAnimationPlayRates[i] or 1)
    PlayEmotionData.EmotionAnimationBlendInTypes:Add(NodeContent.EmotionAnimationBlendInTypes and NodeContent.EmotionAnimationBlendInTypes[i] or 0)
    PlayEmotionData.EmotionAnimationBlendOutTypes:Add(NodeContent.EmotionAnimationBlendOutTypes and NodeContent.EmotionAnimationBlendOutTypes[i] or 0)
    local EmotionAnimationPlayRange = UE.FVector2D(0, 0)
    if NodeContent.EmotionAnimationPlayRanges then
      local RawPlayRanges = NodeContent.EmotionAnimationPlayRanges[i]
      if RawPlayRanges then
        EmotionAnimationPlayRange = UE.FVector2D(RawPlayRanges.x, RawPlayRanges.y)
      end
    end
    PlayEmotionData.EmotionAnimationPlayRanges:Add(EmotionAnimationPlayRange)
    if self.EmotionWeightTable then
      local NodeID = NodeContent.ID
      local EmotionWeightConfig = self.EmotionWeightTable[NodeID]
      if EmotionWeightConfig and EmotionWeightConfig.EmotionOverrideWeight then
        PlayEmotionData.EmotionOverrideWeight:Add(EmotionWeightConfig.EmotionOverrideWeight[i] or -1)
      end
    end
    PlayEmotionData.bPlayEmotionOverrideMouthAnim:Add(NodeContent.bPlayEmotionOverrideMouthAnim and NodeContent.bPlayEmotionOverrideMouthAnim[i] or false)
    bAdded = true
  end
  if bAdded then
    NodeData.PlayEmotionHandles = PlayEmotionDelayTimeHandles
  end
end

function CScenarioPlayer:GetNodePlayEmotionActionData(NodeContent, NodeData)
  local EmotionActionDelayTimes = self.ScenarioSys.GetTmpTable("EmotionActionDelayTimes")
  if NodeContent.DesiredEmotionActions then
    if not NodeContent.EmotionActionDelayTimes or 0 == #NodeContent.EmotionActionDelayTimes then
      for i = 1, #NodeContent.DesiredEmotionActions do
        EmotionActionDelayTimes[i] = 0
      end
    else
      EmotionActionDelayTimes = NodeContent.EmotionActionDelayTimes
    end
  end
  local PlayEmotionActionDelayTimeHandles = self:GetParamTable()
  local PlayEmotionLoopWinkDelayTimeHandles = self:GetParamTable()
  local PlayEmotionLoopWinkCancelDelayTime = self:GetParamTable()
  for i, DelayTime in ipairs(EmotionActionDelayTimes) do
    DelayTime = self:FormatDelayTime(DelayTime)
    local PlayEmotionActionHandle
    local SpeakerID = NodeContent.EmotionActionSpeakerIDs[i]
    local ModeInt = NodeContent.EmotionActionModes[i] or 0
    local bLoopWink = NodeContent.EmotionActionLoopWinks[i] or false
    local WinkIntervalTime = NodeContent.EmotionActionWinkIntervalTimes[i] or 0
    local bWink = ModeInt == _SP.DataManager.DataEnumTypeConfig.ESPPlotEmotionActionMode.eEmoActMode_Wink
    if bWink and bLoopWink and WinkIntervalTime > 0 then
      if nil == PlayEmotionLoopWinkDelayTimeHandles[DelayTime] then
        PlayEmotionLoopWinkDelayTimeHandles[DelayTime] = self:GetParamTable()
      end
      if not PlayEmotionLoopWinkDelayTimeHandles[DelayTime][SpeakerID] then
        PlayEmotionLoopWinkDelayTimeHandles[DelayTime][SpeakerID] = self:GetParamTable()
      end
      PlayEmotionActionHandle = self:CreateCppObject(ScenarioDataTypes.PlayEmotionActionData)
      local targetInfo = PlayEmotionLoopWinkDelayTimeHandles[DelayTime][SpeakerID]
      targetInfo.SpeakerID = SpeakerID
      targetInfo.WinkIntervalTime = WinkIntervalTime
      targetInfo.Handle = PlayEmotionActionHandle
    elseif ModeInt == _SP.DataManager.DataEnumTypeConfig.ESPPlotEmotionActionMode.eEmoActMode_Cancel then
      if nil == PlayEmotionLoopWinkCancelDelayTime[DelayTime] then
        PlayEmotionLoopWinkCancelDelayTime[DelayTime] = self:GetParamTable()
      end
      table.insert(PlayEmotionLoopWinkCancelDelayTime[DelayTime], SpeakerID)
    else
      PlayEmotionActionHandle = PlayEmotionActionDelayTimeHandles[DelayTime]
      if nil == PlayEmotionActionHandle then
        PlayEmotionActionHandle = self:CreateCppObject(ScenarioDataTypes.PlayEmotionActionData)
        PlayEmotionActionDelayTimeHandles[DelayTime] = PlayEmotionActionHandle
      end
    end
    if PlayEmotionActionHandle then
      local EmotionActionPreState = NodeContent.EmotionActionPreStates and NodeContent.EmotionActionPreStates[i]
      if not EmotionActionPreState then
        self:LogDetail("EmotionActionPreState not find: ", self.LogVerbosity.Warning)
        EmotionActionPreState = "Natural"
      end
      local EmotionActionCurState = NodeContent.EmotionActionCurStates and NodeContent.EmotionActionCurStates[i]
      if not EmotionActionCurState then
        self:LogDetail("EmotionActionCurState not find: ", self.LogVerbosity.Warning)
        EmotionActionCurState = "Natural"
      end
      local PlayEmotionActionData = self:GetCppObject(PlayEmotionActionHandle)
      PlayEmotionActionData.NodeContentID = NodeContent.ID
      PlayEmotionActionData.SpeakerIDs:Add(SpeakerID)
      PlayEmotionActionData.EmotionActions:Add(bWink and WinkAnimName or NodeContent.DesiredEmotionActions[i])
      PlayEmotionActionData.EmotionActionModes:Add(ModeInt)
      PlayEmotionActionData.EmotionActionBlendInTimes:Add(NodeContent.EmotionActionBlendInTimes[i] or 0)
      PlayEmotionActionData.EmotionActionBlendOutTimes:Add(NodeContent.EmotionActionBlendOutTimes[i] or 0)
      PlayEmotionActionData.EmotionActionBlendInTypes:Add(NodeContent.EmotionActionBlendInTypes and NodeContent.EmotionActionBlendInTypes[i] or 0)
      PlayEmotionActionData.EmotionActionBlendOutTypes:Add(NodeContent.EmotionActionBlendOutTypes and NodeContent.EmotionActionBlendOutTypes[i] or 0)
      local EmotionActionPlayRange = UE.FVector2D(0, 0)
      if NodeContent.EmotionActionPlayRanges then
        local RawPlayRanges = NodeContent.EmotionActionPlayRanges[i]
        if RawPlayRanges then
          EmotionActionPlayRange = UE.FVector2D(RawPlayRanges.x, RawPlayRanges.y)
        end
      end
      PlayEmotionActionData.EmotionActionPlayRanges:Add(EmotionActionPlayRange)
      PlayEmotionActionData.EmotionActionLoopWinks:Add(bLoopWink)
      PlayEmotionActionData.EmotionActionWinkIntervalTimes:Add(WinkIntervalTime)
      PlayEmotionActionData.EmotionActionPlayRates:Add(NodeContent.EmotionActionPlayRates and NodeContent.EmotionActionPlayRates[i] or 0)
      PlayEmotionActionData.EmotionActionPreStates:Add(EmotionActionPreState)
      PlayEmotionActionData.EmotionActionCurStates:Add(EmotionActionCurState)
    end
  end
  NodeData.PlayEmotionActionHandles = PlayEmotionActionDelayTimeHandles
  NodeData.PlayEmotionLoopWinkHandles = PlayEmotionLoopWinkDelayTimeHandles
  NodeData.PlayEmotionLoopWinkCancel = PlayEmotionLoopWinkCancelDelayTime
end

function CScenarioPlayer:GetNodePlotItemDataData(NodeContent, NodeData)
  local ZeroVector = UE.FVector(0, 0, 0)
  local OneVector = UE.FVector(1, 1, 1)
  local ZeroRotator = UE.FRotator(0, 0, 0)
  local PlotItemTimeHandles = self:GetParamTable()
  if NodeContent.EnablePlotItemHandles and #NodeContent.EnablePlotItemHandles > 0 and NodeContent.EnablePlotItemDelayTimes and #NodeContent.EnablePlotItemDelayTimes > 0 and #NodeContent.EnablePlotItemHandles == #NodeContent.EnablePlotItemDelayTimes then
    for i = 1, #NodeContent.EnablePlotItemDelayTimes do
      local DelayTime = self:FormatDelayTime(NodeContent.EnablePlotItemDelayTimes[i])
      if not PlotItemTimeHandles[DelayTime] then
        PlotItemTimeHandles[DelayTime] = self:CreateCppObject(ScenarioDataTypes.PlotItemData)
      end
      local PlotItemHandle = PlotItemTimeHandles[DelayTime]
      local PlotItemData = self:GetCppObject(PlotItemHandle)
      PlotItemData.NodeContentID = NodeContent.ID
      PlotItemData.EnablePlotItemHandles:Add(NodeContent.EnablePlotItemHandles and NodeContent.EnablePlotItemHandles[i] or -1)
      PlotItemData.PlotItemSpeakerIDs:Add(NodeContent.PlotItemSpeakerIDs and NodeContent.PlotItemSpeakerIDs[i] or -1)
      PlotItemData.PlotItemIDs:Add(NodeContent.PlotItemIDs and NodeContent.PlotItemIDs[i] or -1)
      local Position = NodeContent.PlotItemAttachOffsetPosition and NodeContent.PlotItemAttachOffsetPosition[i]
      PlotItemData.PlotItemAttachOffsetPosition:Add(Position and _SP.TypeConversion.toUEVector(Position) or ZeroVector)
      local Rotator = NodeContent.PlotItemAttachOffsetRotator and NodeContent.PlotItemAttachOffsetRotator[i]
      PlotItemData.PlotItemAttachOffsetRotator:Add(Rotator and _SP.TypeConversion.toUERotator(Rotator) or ZeroRotator)
      PlotItemData.PlotItemAttachSockets:Add(NodeContent.PlotItemAttachSockets and NodeContent.PlotItemAttachSockets[i] or "")
      local Scale = NodeContent.PlotItemAttachOffsetScale and NodeContent.PlotItemAttachOffsetScale[i]
      PlotItemData.PlotItemAttachOffsetScale:Add(Scale and _SP.TypeConversion.toUEVector(Scale) or OneVector)
    end
  end
  if NodeContent.DisablePlotItemHandles and #NodeContent.DisablePlotItemHandles > 0 and NodeContent.DisablePlotItemDelayTimes and #NodeContent.DisablePlotItemDelayTimes > 0 and #NodeContent.DisablePlotItemHandles == #NodeContent.DisablePlotItemDelayTimes then
    for i = 1, #NodeContent.DisablePlotItemDelayTimes do
      local DelayTime = self:FormatDelayTime(NodeContent.DisablePlotItemDelayTimes[i])
      local PlotItemData
      if not PlotItemTimeHandles[DelayTime] then
        PlotItemTimeHandles[DelayTime] = self:CreateCppObject(ScenarioDataTypes.PlotItemData)
        local PlotItemHandle = PlotItemTimeHandles[DelayTime]
        PlotItemData = self:GetCppObject(PlotItemHandle)
        PlotItemData.NodeContentID = NodeContent.ID
      else
        local PlotItemHandle = PlotItemTimeHandles[DelayTime]
        PlotItemData = self:GetCppObject(PlotItemHandle)
      end
      PlotItemData.DisablePlotItemHandles:Add(NodeContent.DisablePlotItemHandles and NodeContent.DisablePlotItemHandles[i] or -1)
    end
  end
  NodeData.PlotItemHandles = PlotItemTimeHandles
end

function CScenarioPlayer:GetNodeLookAtData(NodeContent, NodeData)
  local NewLookAtMap = self.ScenarioSys.GetTmpTable("NewLookAtMap")
  local PlayLookAtCommonHandle = self:CreateCppObject(ScenarioDataTypes.PlayLookAtCommonData)
  local PlayLookAtCommonData = self:GetCppObject(PlayLookAtCommonHandle)
  PlayLookAtCommonData.NodeContentID = NodeContent.ID
  PlayLookAtCommonData.NodeContentSpeedScale = self:GetNodeContentSpeedScale(NodeContent)
  if NodeContent.bAllLookAtSpeaker then
    for _, SpeakerConfig in pairs(self.SpeakerConfigTable) do
      local Source = SpeakerConfig.SpeakerID
      local Target = NodeContent.SpeakerID
      if Source and Target and Source ~= Target and NewLookAtMap[Source] ~= Target then
        PlayLookAtCommonData.LookAtSpeakerIdPairs:Add(Source)
        PlayLookAtCommonData.LookAtSpeakerIdPairs:Add(Target)
        NewLookAtMap[Source] = Target
        PlayLookAtCommonData.LookAtModeValues:Add("Normal")
      end
    end
  end
  if NodeContent.LookAtPairs and 0 == #NodeContent.LookAtPairs % 2 then
    for i = 1, #NodeContent.LookAtPairs, 2 do
      local Source = NodeContent.LookAtPairs[i]
      local Target = NodeContent.LookAtPairs[i + 1]
      local LookAtModeName = "Normal"
      if NodeContent.LookAtModeNames and #NodeContent.LookAtModeNames >= (i + 1) / 2 then
        LookAtModeName = NodeContent.LookAtModeNames[(i + 1) / 2]
      else
        self:LogDetail("LookAtModeNames Count Not Match: Use Normal " .. (i + 1) / 2, self.LogVerbosity.Log)
      end
      if Source and Target and Source ~= Target and NewLookAtMap[Source] ~= Target then
        PlayLookAtCommonData.LookAtSpeakerIdPairs:Add(Source)
        PlayLookAtCommonData.LookAtSpeakerIdPairs:Add(Target)
        NewLookAtMap[Source] = Target
        PlayLookAtCommonData.LookAtModeValues:Add(LookAtModeName)
      end
    end
  end
  local LookAtCurveDelayTimes = self.ScenarioSys.GetTmpTable("LookAtCurveDelayTimes")
  if NodeContent.LookAtCurveIDs then
    if not NodeContent.LookAtCurveDelayTimes or 0 == #NodeContent.LookAtCurveDelayTimes then
      for i = 1, #NodeContent.LookAtCurveIDs do
        LookAtCurveDelayTimes[i] = 0
      end
    else
      LookAtCurveDelayTimes = NodeContent.LookAtCurveDelayTimes
    end
  end
  local LookAtCurveDelayTimeHandles = self:GetParamTable()
  if not LookAtCurveDelayTimes or next(LookAtCurveDelayTimes) == nil and 0 == #LookAtCurveDelayTimes then
    local LookAtHandle = self:CreateCppObject(ScenarioDataTypes.PlayLookAtData)
    LookAtCurveDelayTimeHandles[0.0] = LookAtHandle
  else
    for i, DelayTime in ipairs(LookAtCurveDelayTimes) do
      DelayTime = self:FormatDelayTime(DelayTime)
      local LookAtHandle = LookAtCurveDelayTimeHandles[DelayTime]
      if nil == LookAtHandle then
        LookAtHandle = self:CreateCppObject(ScenarioDataTypes.PlayLookAtData)
        LookAtCurveDelayTimeHandles[DelayTime] = LookAtHandle
      end
      local LookAtData = self:GetCppObject(LookAtHandle)
      LookAtData.LookAtCurveIDs:Add(NodeContent.LookAtCurveIDs[i])
      LookAtData.LookAtCurveSpeakerIDs:Add(NodeContent.LookAtCurveSpeakerIDs[i])
    end
  end
  NodeData.PlayLookAtCommonHandle = PlayLookAtCommonHandle
  NodeData.PlayLookAtHandles = LookAtCurveDelayTimeHandles
end

function CScenarioPlayer:GetNodeEmotionEditData(NodeContent, NodeData)
  local EmotionEditDelayTimes = self.ScenarioSys.GetTmpTable("EmotionEditDelayTimes")
  local EmotionEditRangeTimes = self.ScenarioSys.GetTmpTable("EmotionEditRangeTimes")
  if NodeContent.EmotionEditIDs and NodeContent.EmotionEditSpeakerIDs then
    if not NodeContent.EmotionEditDelayTimes or 0 == #NodeContent.EmotionEditDelayTimes then
      for i = 1, #NodeContent.EmotionEditIDs do
        EmotionEditDelayTimes[i] = 0
      end
    else
      EmotionEditDelayTimes = NodeContent.EmotionEditDelayTimes
    end
    if not NodeContent.EmotionEditRangeTimes or 0 == #NodeContent.EmotionEditRangeTimes then
      for i = 1, #NodeContent.EmotionEditIDs do
        EmotionEditRangeTimes[i] = 0
      end
    else
      EmotionEditRangeTimes = NodeContent.EmotionEditRangeTimes
    end
  end
  local EmotionEditDelayTimeHandles = self:GetParamTable()
  if EmotionEditDelayTimes and (next(EmotionEditDelayTimes) ~= nil or #EmotionEditDelayTimes > 0) then
    for i, DelayTime in ipairs(EmotionEditDelayTimes) do
      DelayTime = self:FormatDelayTime(DelayTime)
      local EmotionEditHandle = EmotionEditDelayTimeHandles[DelayTime]
      if nil == EmotionEditHandle then
        EmotionEditHandle = self:CreateCppObject(ScenarioDataTypes.PlayEmotionEditData)
        if nil == EmotionEditHandle then
          self:LogDetail("GetNodeEmotionEditData Create PlayEmotionEditData failed", self.LogVerbosity.Warning)
        else
          EmotionEditDelayTimeHandles[DelayTime] = EmotionEditHandle
        end
      end
      if nil ~= EmotionEditHandle then
        local EmotionEditData = self:GetCppObject(EmotionEditHandle)
        EmotionEditData.NodeContentID = NodeContent.ID
        EmotionEditData.NodeContentSpeedScale = self:GetNodeContentSpeedScale(NodeContent)
        if NodeContent.EmotionEditIDs[i] and NodeContent.EmotionEditSpeakerIDs[i] then
          EmotionEditData.EmotionEditIDs:Add(NodeContent.EmotionEditIDs[i])
          EmotionEditData.EmotionEditSpeakerIDs:Add(NodeContent.EmotionEditSpeakerIDs[i])
          EmotionEditData.EmotionEditRangeTimes:Add(EmotionEditRangeTimes[i] or 0)
        end
      end
    end
  end
  NodeData.PlayEmotionEditHandles = EmotionEditDelayTimeHandles
end

function CScenarioPlayer:GetNodeMIEffectData(NodeContent, NodeData)
  local IDs, Names, Curves, Speakers = NodeContent.MIEffectIDs, NodeContent.MIEffectNameIDs, NodeContent.MIEffectCurveIDs, NodeContent.MIEffectSpeakerIDs
  if IDs and Names and Speakers then
    local Delays, Ranges, Handles = NodeContent.MIEffectDelayTimes or {}, NodeContent.MIEffectRangeTimes or {}, self:GetParamTable()
    for i, EffectID in ipairs(IDs) do
      local Delay = self:FormatDelayTime(Delays[i] or 0)
      local Handle = Handles[Delay]
      if nil == Handle then
        Handle = self:CreateCppObject(ScenarioDataTypes.PlayMIEffectData)
        Handles[Delay] = Handle
      end
      if Handle then
        local Data = self:GetCppObject(Handle)
        Data.NodeContentID, Data.NodeContentSpeedScale = NodeContent.ID, self:GetNodeContentSpeedScale(NodeContent)
        Data.MIEffectIDs:Add(EffectID)
        Data.MIEffectNameIDs:Add(Names[i] or "MIE_NONE")
        Data.MIEffectCurveIDs:Add(Curves and Curves[i] or -1)
        Data.MIEffectSpeakerIDs:Add(Speakers[i])
        Data.MIEffectDelayTimes:Add(Delay)
        Data.MIEffectRangeTimes:Add(Ranges[i] or 0)
      end
    end
    NodeData.PlayMIEffectHandles = Handles
  end
end

function CScenarioPlayer:GetNodeLightSpeakerData(NodeContent, NodeData)
  if not self.allLightConfig then
    self.allLightConfig = {}
    self.allLightConfig[LightType.Dawn] = self.LightDawnTable
    self.allLightConfig[LightType.Noon] = self.LightNoonTable
    self.allLightConfig[LightType.Dusk] = self.LightDuskTable
    self.allLightConfig[LightType.Night] = self.LightNightTable
  end
  NodeData.LightSpeakerHandles = nil
  for k, v in pairs(self.allLightConfig) do
    local LightConf = v[NodeContent.ID]
    if LightConf and LightConf.LightRelativePositions and #LightConf.LightRelativePositions > 0 and LightConf.LightConfigIDs and #LightConf.LightConfigIDs > 0 and #LightConf.LightRelativePositions == #LightConf.LightConfigIDs then
      local PlayLightHandle = self:CreateCppObject(ScenarioDataTypes.LightSpeakerData)
      local PlayLightData = self:GetCppObject(PlayLightHandle)
      for i = 1, #LightConf.LightConfigIDs do
        PlayLightData.LightConfigIDs:Add(LightConf.LightConfigIDs[i])
      end
      for i = 1, #LightConf.LightRelativePositions do
        PlayLightData.RelativePositions:Add(_SP.TypeConversion.toUEVector(LightConf.LightRelativePositions[i]))
        local RelativeRotation
        if LightConf.LightRelativeRotations and LightConf.LightRelativeRotations[i] then
          RelativeRotation = _SP.TypeConversion.toUERotator(LightConf.LightRelativeRotations[i])
        else
          RelativeRotation = UE.FRotator(0, 0, 0)
        end
        PlayLightData.RelativeRotations:Add(RelativeRotation)
      end
      if not NodeData.LightSpeakerHandles then
        NodeData.LightSpeakerHandles = self:GetParamTable()
      end
      NodeData.LightSpeakerHandles[k] = PlayLightHandle
    end
  end
end

function CScenarioPlayer:GetNodePhysicsData(NodeContent, NodeData)
  if NodeContent.ResetPhysicsSpeakerIDs and #NodeContent.ResetPhysicsSpeakerIDs > 0 and NodeContent.ResetPhysicsDelayTimes and #NodeContent.ResetPhysicsDelayTimes > 0 and #NodeContent.ResetPhysicsSpeakerIDs == #NodeContent.ResetPhysicsDelayTimes then
    local ResetPhysicsTimeHandles = self:GetParamTable()
    for i = 1, #NodeContent.ResetPhysicsDelayTimes do
      local delayTime = NodeContent.ResetPhysicsDelayTimes[i]
      if math.abs(delayTime) < 0.001 then
        delayTime = 0
      end
      if not ResetPhysicsTimeHandles[delayTime] then
        ResetPhysicsTimeHandles[delayTime] = self:CreateCppObject(ScenarioDataTypes.PhysicsData)
      end
      local PhysicsHandle = ResetPhysicsTimeHandles[delayTime]
      local PhysicsData = self:GetCppObject(PhysicsHandle)
      PhysicsData.SpeakerIDs:Add(NodeContent.ResetPhysicsSpeakerIDs[i])
    end
    NodeData.PhysicsHandles = ResetPhysicsTimeHandles
  end
end

function CScenarioPlayer:GetNodeNiagaraData(NodeContent, NodeData)
  local ZeroVector = UE.FVector(0, 0, 0)
  local ZeroRotator = UE.FRotator(0, 0, 0)
  local OneVector = UE.FVector(1, 1, 1)
  local NodeContentSpeedScale = self:GetNodeContentSpeedScale(NodeContent)
  local NiagaraTimeHandles = self:GetParamTable()
  if NodeContent.EnableNiagaraHandles and #NodeContent.EnableNiagaraHandles > 0 and NodeContent.EnableNiagaraDelayTimes and #NodeContent.EnableNiagaraDelayTimes > 0 and #NodeContent.EnableNiagaraHandles == #NodeContent.EnableNiagaraDelayTimes then
    for i = 1, #NodeContent.EnableNiagaraDelayTimes do
      local DelayTime = self:FormatDelayTime(NodeContent.EnableNiagaraDelayTimes[i])
      if not NiagaraTimeHandles[DelayTime] then
        NiagaraTimeHandles[DelayTime] = self:CreateCppObject(ScenarioDataTypes.PlayNiagaraData)
      end
      local NiagaraHandle = NiagaraTimeHandles[DelayTime]
      local PlayNiagaraData = self:GetCppObject(NiagaraHandle)
      PlayNiagaraData.NodeContentID = NodeContent.ID
      PlayNiagaraData.EnableNiagaraHandles:Add(NodeContent.EnableNiagaraHandles and NodeContent.EnableNiagaraHandles[i] or -1)
      PlayNiagaraData.NiagaraSystemIDs:Add(NodeContent.NiagaraSystemIDs and NodeContent.NiagaraSystemIDs[i] or -1)
      local Position = NodeContent.NiagaraPositions and NodeContent.NiagaraPositions[i]
      PlayNiagaraData.NiagaraPositions:Add(Position and _SP.TypeConversion.toUEVector(Position) or ZeroVector)
      local Rotator = NodeContent.NiagaraRotations and NodeContent.NiagaraRotations[i]
      PlayNiagaraData.NiagaraRotations:Add(Rotator and _SP.TypeConversion.toUERotator(Rotator) or ZeroRotator)
      PlayNiagaraData.NiagaraAttachSpeakerIDs:Add(NodeContent.NiagaraAttachSpeakerIDs and NodeContent.NiagaraAttachSpeakerIDs[i] or -1)
      local NiagaraRate = NodeContent.NiagaraRate and NodeContent.NiagaraRate[i] or 1
      PlayNiagaraData.NiagaraRate:Add(NiagaraRate * NodeContentSpeedScale)
      PlayNiagaraData.NiagaraAttachSockets:Add(NodeContent.NiagaraAttachSockets and NodeContent.NiagaraAttachSockets[i] or "")
      local Scale = NodeContent.NiagaraScales and NodeContent.NiagaraScales[i]
      PlayNiagaraData.NiagaraScales:Add(Scale and _SP.TypeConversion.toUEVector(Scale) or OneVector)
    end
  end
  if NodeContent.DisableNiagaraHandles and #NodeContent.DisableNiagaraHandles > 0 and NodeContent.DisableNiagaraDelayTimes and #NodeContent.DisableNiagaraDelayTimes > 0 and #NodeContent.DisableNiagaraHandles == #NodeContent.DisableNiagaraDelayTimes then
    for i = 1, #NodeContent.DisableNiagaraDelayTimes do
      local DelayTime = self:FormatDelayTime(NodeContent.DisableNiagaraDelayTimes[i])
      local PlayNiagaraData
      if not NiagaraTimeHandles[DelayTime] then
        NiagaraTimeHandles[DelayTime] = self:CreateCppObject(ScenarioDataTypes.PlayNiagaraData)
        local NiagaraHandle = NiagaraTimeHandles[DelayTime]
        PlayNiagaraData = self:GetCppObject(NiagaraHandle)
        PlayNiagaraData.NodeContentID = NodeContent.ID
      else
        local NiagaraHandle = NiagaraTimeHandles[DelayTime]
        PlayNiagaraData = self:GetCppObject(NiagaraHandle)
      end
      PlayNiagaraData.DisableNiagaraHandles:Add(NodeContent.DisableNiagaraHandles and NodeContent.DisableNiagaraHandles[i] or -1)
    end
  end
  NodeData.NiagaraHandles = NiagaraTimeHandles
end

function CScenarioPlayer:ValidateNodeSequenceData(NodeContent)
  local SequenceIDs = NodeContent.NodeSequenceIDs
  if not SequenceIDs or 0 == #SequenceIDs then
    return 0
  end
  local DelayTimes = NodeContent.NodeSequenceDelayTimes
  local Positions = NodeContent.NodeSequencePositions
  local Rotations = NodeContent.NodeSequenceRotations
  if not (DelayTimes and Positions and Rotations) or #SequenceIDs ~= #DelayTimes or #SequenceIDs ~= #Positions or #SequenceIDs ~= #Rotations then
    self:LogDetail(string.format("CScenarioPlayer:ValidateNodeSequenceData invalid parallel arrays, NodeContentID: %s, IDs: %d, Delays: %d, Positions: %d, Rotations: %d", tostring(NodeContent.ID), #SequenceIDs, DelayTimes and #DelayTimes or 0, Positions and #Positions or 0, Rotations and #Rotations or 0), self.LogVerbosity.Warning, true)
    return 0
  end
  return #SequenceIDs
end

function CScenarioPlayer:ValidateNodeSequenceUnloadData(NodeContent)
  local UnloadIDs = NodeContent.NodeSequenceUnloadIDs
  if not UnloadIDs or 0 == #UnloadIDs then
    return 0
  end
  local UnloadDelayTimes = NodeContent.NodeSequenceUnloadDelayTimes
  if not UnloadDelayTimes or #UnloadIDs ~= #UnloadDelayTimes then
    self:LogDetail(string.format("CScenarioPlayer:ValidateNodeSequenceUnloadData invalid parallel arrays, NodeContentID: %s, IDs: %d, Delays: %d", tostring(NodeContent.ID), #UnloadIDs, UnloadDelayTimes and #UnloadDelayTimes or 0), self.LogVerbosity.Warning, true)
    return 0
  end
  return #UnloadIDs
end

function CScenarioPlayer:GetNodeSequenceUnloadData(NodeContent, NodeData)
  local UnloadCount = self:ValidateNodeSequenceUnloadData(NodeContent)
  if 0 == UnloadCount then
    return
  end
  local SequenceUnloadEvents = self:GetParamTable()
  for i = 1, UnloadCount do
    local SequenceID = NodeContent.NodeSequenceUnloadIDs[i]
    if SequenceID and SequenceID > 0 then
      local UnloadEvent = self:GetParamTable()
      UnloadEvent.SequenceID = SequenceID
      UnloadEvent.DelayTime = self:FormatDelayTime(NodeContent.NodeSequenceUnloadDelayTimes[i])
      table.insert(SequenceUnloadEvents, UnloadEvent)
    end
  end
  NodeData.SequenceUnloadEvents = SequenceUnloadEvents
end

function CScenarioPlayer:GetNodeSequenceData(NodeContent, NodeData)
  local SequenceCount = self:ValidateNodeSequenceData(NodeContent)
  if 0 == SequenceCount then
    return
  end
  local SequenceEvents = self:GetParamTable()
  local AddedSequenceIDs = self:GetParamTable()
  local UnloadOnScenarioEnd = NodeContent.NodeSequenceUnloadOnScenarioEnd
  for i = 1, SequenceCount do
    local SequenceID = NodeContent.NodeSequenceIDs[i]
    if SequenceID and SequenceID > 0 then
      if AddedSequenceIDs[SequenceID] then
        self:LogDetail(string.format("CScenarioPlayer:GetNodeSequenceData duplicate SequenceID ignored, NodeContentID: %s, Index: %d, SequenceID: %s", tostring(NodeContent.ID), i, tostring(SequenceID)), self.LogVerbosity.Warning, true)
      else
        AddedSequenceIDs[SequenceID] = true
        local SequenceEvent = self:GetParamTable()
        SequenceEvent.SequenceID = SequenceID
        SequenceEvent.DelayTime = self:FormatDelayTime(NodeContent.NodeSequenceDelayTimes[i])
        SequenceEvent.Position = _SP.TypeConversion.toUEVector(NodeContent.NodeSequencePositions[i])
        SequenceEvent.Rotation = _SP.TypeConversion.toUERotator(NodeContent.NodeSequenceRotations[i])
        if UnloadOnScenarioEnd and UnloadOnScenarioEnd[i] then
          self.NodeSequenceUnloadOnScenarioEndIDs[SequenceID] = true
        end
        table.insert(SequenceEvents, SequenceEvent)
      end
    else
      self:LogDetail(string.format("CScenarioPlayer:GetNodeSequenceData invalid SequenceID, NodeContentID: %s, Index: %d, SequenceID: %s", tostring(NodeContent.ID), i, tostring(SequenceID)), self.LogVerbosity.Warning, true)
    end
  end
  self:RecycleParamTable(AddedSequenceIDs)
  NodeData.SequenceEvents = SequenceEvents
end

function CScenarioPlayer:GetNodeContentData(NodeContent)
  local NodeData = self.PlayerCachedData[NodeContent.ID]
  if not NodeData then
    NodeData = self:GetParamTable()
    self:GetNodeCameraData(NodeContent, NodeData)
    self:GetNodeShiftSpeakData(NodeContent, NodeData)
    self:GetNodeAnimationData(NodeContent, NodeData)
    self:GetNodeEmotionData(NodeContent, NodeData)
    self:GetNodePlayEmotionData(NodeContent, NodeData)
    self:GetNodePlayEmotionActionData(NodeContent, NodeData)
    self:GetNodePlotItemDataData(NodeContent, NodeData)
    self:GetNodeLookAtData(NodeContent, NodeData)
    self:GetNodePupilMoveData(NodeContent, NodeData)
    self:GetNodeEmotionEditData(NodeContent, NodeData)
    self:GetNodeMIEffectData(NodeContent, NodeData)
    self:GetNodeLightSpeakerData(NodeContent, NodeData)
    self:GetNodePhysicsData(NodeContent, NodeData)
    self:GetNodeNiagaraData(NodeContent, NodeData)
    self:GetNodeSequenceData(NodeContent, NodeData)
    self:GetNodeSequenceUnloadData(NodeContent, NodeData)
    self.PlayerCachedData[NodeContent.ID] = NodeData
  end
  return NodeData
end

function CScenarioPlayer:CreatePupilMoveLoopData(NodeContentID, SpeakerID, Amplitude, PupilMoveType, AmplitudeRange, IntervalRange)
  local PupilModeEnum = _SP.DataManager.DataEnumTypeConfig.EScenarioPupilMode
  local Handle = self:CreateCppObject(ScenarioDataTypes.PlayPupilMoveData)
  if nil == Handle then
    return nil
  end
  local Data = self:GetCppObject(Handle)
  if nil == Data then
    self:ReleaseCppObject(Handle)
    return nil
  end
  Data.NodeContentID = NodeContentID
  Data.SpeakerIDs:Add(SpeakerID)
  Data.PupilMoveAmplitudes:Add(Amplitude)
  Data.PupilMoveTypes:Add(PupilMoveType)
  Data.PupilMoveAmplitudeRanges:Add(AmplitudeRange)
  Data.PupilModes:Add(PupilModeEnum.Loop)
  Data.PupilMoveIntervalRanges:Add(IntervalRange)
  return Handle
end

function CScenarioPlayer:GetNodePupilMoveData(NodeContent, NodeData)
  local PupilMoveTypeEnum = _SP.DataManager.DataEnumTypeConfig.EScenarioPupilMoveType
  local PupilModeEnum = _SP.DataManager.DataEnumTypeConfig.EScenarioPupilMode
  local SpeakerIDs = NodeContent.PupilMoveSpeakerIDs
  local Amplitudes = NodeContent.PupilMoveAmplitudes
  local PupilMoveTypes = NodeContent.PupilMoveTypes
  local AmplitudeRanges = NodeContent.PupilMoveAmplitudeRanges
  local PupilModes = NodeContent.PupilModes
  local IntervalRanges = NodeContent.PupilMoveIntervalRanges
  if nil == SpeakerIDs then
    return
  end
  local DelayTimes = NodeContent.PupilMoveDelayTimes
  local Handles = self:GetParamTable()
  local Infos = self:GetParamTable()
  for i, SpeakerID in ipairs(SpeakerIDs) do
    local DelayTime = self:FormatDelayTime(DelayTimes and DelayTimes[i] or 0)
    local Handle = Handles[DelayTime]
    local Data
    if nil == Handle then
      Handle = self:CreateCppObject(ScenarioDataTypes.PlayPupilMoveData)
      if nil ~= Handle then
        Data = self:GetCppObject(Handle)
        if nil ~= Data then
          Handles[DelayTime] = Handle
          Data.NodeContentID = NodeContent.ID
        else
          self:ReleaseCppObject(Handle)
          self:LogDetail(string.format("GetNodePupilMoveData Get PlayPupilMoveData failed, DelayTime: %s", tostring(DelayTime)), self.LogVerbosity.Warning)
        end
      else
        self:LogDetail(string.format("GetNodePupilMoveData Create PlayPupilMoveData failed, DelayTime: %s", tostring(DelayTime)), self.LogVerbosity.Warning)
      end
    else
      Data = self:GetCppObject(Handle)
      if nil == Data then
        self:ReleaseCppObject(Handle)
        Handles[DelayTime] = nil
        self:LogDetail(string.format("GetNodePupilMoveData Cached PlayPupilMoveData invalid, DelayTime: %s", tostring(DelayTime)), self.LogVerbosity.Warning)
      end
    end
    if nil ~= Data then
      local Amplitude = tonumber(Amplitudes and Amplitudes[i]) or 0.5
      local RawPupilMode = PupilModes and PupilModes[i]
      local PupilMode = tonumber(RawPupilMode)
      PupilMode = PupilMode or PupilModeEnum.Loop
      if PupilMode ~= PupilModeEnum.Once and PupilMode ~= PupilModeEnum.Loop and PupilMode ~= PupilModeEnum.Cancel then
        PupilMode = PupilModeEnum.Loop
      end
      local PupilMoveType = tonumber(PupilMoveTypes and PupilMoveTypes[i]) or PupilMoveTypeEnum.Left
      if PupilMode == PupilModeEnum.Loop then
        PupilMoveType = PupilMoveTypeEnum.Random
      elseif PupilMoveType ~= PupilMoveTypeEnum.Random and PupilMoveType ~= PupilMoveTypeEnum.Left and PupilMoveType ~= PupilMoveTypeEnum.Right and PupilMoveType ~= PupilMoveTypeEnum.Clockwise and PupilMoveType ~= PupilMoveTypeEnum.Anticlockwise then
        PupilMoveType = PupilMoveTypeEnum.Left
      end
      local AmplitudeRange = UE.FVector2D(Amplitude, Amplitude)
      local RawAmplitudeRange = AmplitudeRanges and AmplitudeRanges[i]
      if RawAmplitudeRange then
        AmplitudeRange = UE.FVector2D(RawAmplitudeRange.x, RawAmplitudeRange.y)
      end
      local IntervalRange = DefaultPupilMoveIntervalRange
      local RawIntervalRange = IntervalRanges and IntervalRanges[i]
      if RawIntervalRange then
        IntervalRange = UE.FVector2D(RawIntervalRange.x, RawIntervalRange.y)
      end
      local DelayInfos = Infos[DelayTime]
      if nil == DelayInfos then
        DelayInfos = self:GetParamTable()
        Infos[DelayTime] = DelayInfos
      end
      local Info = self:GetParamTable()
      Info.SpeakerID = SpeakerID
      Info.PupilMode = PupilMode
      Info.IntervalMin = math.max(0, math.min(IntervalRange.X, IntervalRange.Y))
      Info.IntervalMax = math.max(Info.IntervalMin, math.max(IntervalRange.X, IntervalRange.Y))
      Info.DataIndex = #DelayInfos + 1
      if PupilMode == PupilModeEnum.Loop then
        Info.LoopHandle = self:CreatePupilMoveLoopData(NodeContent.ID, SpeakerID, Amplitude, PupilMoveType, AmplitudeRange, IntervalRange)
      end
      DelayInfos[#DelayInfos + 1] = Info
      Data.SpeakerIDs:Add(SpeakerID)
      Data.PupilMoveAmplitudes:Add(Amplitude)
      Data.PupilMoveTypes:Add(PupilMoveType)
      Data.PupilMoveAmplitudeRanges:Add(AmplitudeRange)
      Data.PupilModes:Add(PupilMode)
      Data.PupilMoveIntervalRanges:Add(IntervalRange)
    end
  end
  NodeData.PupilMoveHandles = Handles
  NodeData.PupilMoveInfos = Infos
end

function CScenarioPlayer:FinishPrepareNodeSequences()
  if self.bNodeSequencesPrepared or self.bCollectingNodeSequenceLoads or next(self.NodeSequencePendingLoads) then
    return
  end
  if self.NodeSequencePrepareTimer then
    self.NodeSequencePrepareTimer:Reset()
    self.NodeSequencePrepareTimer:UnBind()
    self.NodeSequencePrepareTimer = nil
  end
  self.bPreparingNodeSequences = false
  self.bNodeSequencesPrepared = true
  CScenarioPlayer.Super.OnLuaAssetsPrepared(self)
end

function CScenarioPlayer:OnNodeSequenceLoaded(LoadedSequenceID)
  local CallbackID = self.NodeSequenceLoadCallbacks[LoadedSequenceID]
  if self.SequenceManager and CallbackID then
    self.SequenceManager:UnRegisterSPSequenceLoadedCallback(LoadedSequenceID, CallbackID)
  end
  self.NodeSequenceLoadCallbacks[LoadedSequenceID] = nil
  self.NodeSequencePendingLoads[LoadedSequenceID] = nil
  self:FinishPrepareNodeSequences()
end

function CScenarioPlayer:OnNodeSequencePrepareTimeout()
  self:LogDetail("CScenarioPlayer:OnNodeSequencePrepareTimeout", self.LogVerbosity.Warning, true)
  self.NodeSequencePrepareTimer = nil
  for SequenceID, CallbackID in pairs(self.NodeSequenceLoadCallbacks) do
    if self.SequenceManager then
      self.SequenceManager:UnRegisterSPSequenceLoadedCallback(SequenceID, CallbackID)
    end
    self.NodeSequenceLoadCallbacks[SequenceID] = nil
    self.NodeSequencePendingLoads[SequenceID] = nil
  end
  self:FinishPrepareNodeSequences()
end

function CScenarioPlayer:PrepareNodeSequences()
  if self.bPreparingNodeSequences or self.bNodeSequencesPrepared then
    return
  end
  self.bPreparingNodeSequences = true
  if not self.SequenceManager then
    self:LogDetail("CScenarioPlayer:PrepareNodeSequences SequenceManager is nil", self.LogVerbosity.Warning, true)
    self.bPreparingNodeSequences = false
    self.bNodeSequencesPrepared = true
    CScenarioPlayer.Super.OnLuaAssetsPrepared(self)
    return
  end
  self.NodeSequencePrepareTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent).New()
  self.NodeSequencePrepareTimer:Bind(self, self.OnNodeSequencePrepareTimeout)
  self.NodeSequencePrepareTimer:Start(false, 180)
  local SequenceIDs = self:GetParamTable()
  for _, NodeContent in pairs(self.NodeContentTable or {}) do
    local SequenceCount = self:ValidateNodeSequenceData(NodeContent)
    for i = 1, SequenceCount do
      local SequenceID = NodeContent.NodeSequenceIDs[i]
      if SequenceID and SequenceID > 0 then
        SequenceIDs[SequenceID] = true
      end
    end
  end
  self.bCollectingNodeSequenceLoads = true
  for SequenceID, _ in pairs(SequenceIDs) do
    self.NodeSequencePendingLoads[SequenceID] = true
    self.NodeSequenceLoadCallbacks[SequenceID] = self.SequenceManager:RegisterSPSequenceLoadedCallback(SequenceID, self, self.OnNodeSequenceLoaded)
    local bLoadAccepted = self.SequenceManager:LoadSPSequence(SequenceID, string.format("CScenarioPlayer:%s", tostring(self.ScenarioInstanceID)))
    if bLoadAccepted then
      self.NodeSequenceLoadedIDs[SequenceID] = true
    else
      local CallbackID = self.NodeSequenceLoadCallbacks[SequenceID]
      if CallbackID then
        self.SequenceManager:UnRegisterSPSequenceLoadedCallback(SequenceID, CallbackID)
      end
      self.NodeSequenceLoadCallbacks[SequenceID] = nil
      self.NodeSequencePendingLoads[SequenceID] = nil
      self:LogDetail(string.format("CScenarioPlayer:PrepareNodeSequences LoadSPSequence failed, SequenceID: %s", tostring(SequenceID)), self.LogVerbosity.Warning, true)
    end
  end
  self.bCollectingNodeSequenceLoads = false
  self:RecycleParamTable(SequenceIDs)
  self:FinishPrepareNodeSequences()
end

function CScenarioPlayer:OnLuaAssetsPrepared()
  if self.ScenarioLuaAssetsFlow ~= nil and self.ScenarioLuaAssetsFlow:IsAllDone() == false then
    CScenarioPlayer.Super.OnLuaAssetsPrepared(self)
    return
  end
  if self.bNodeSequencesPrepared then
    CScenarioPlayer.Super.OnLuaAssetsPrepared(self)
    return
  end
  self:PrepareNodeSequences()
end

function CScenarioPlayer:PreInstantiatePlayer()
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if ScenarioPlayerManager then
    ScenarioPlayerManager:InstantiateCPlayer(self.ScenarioInstanceID, self.TableId)
  end
  CScenarioPlayer.Super.PreInstantiatePlayer(self)
end

function CScenarioPlayer:PostInstantiatePlayer()
  self:SetStreamingViewLocationDataToCPP()
  self:SetWindDataToCPP()
  CScenarioPlayer.Super.PostInstantiatePlayer(self)
end

function CScenarioPlayer:PreSpeakerData()
  self:SetSpeakerIDDataToCPP()
  self:SetPlotItemIDsDataToCPP()
  CScenarioPlayer.Super.PreSpeakerData(self)
end

function CScenarioPlayer:PostSpeakerData()
  self:SetSpeakerAminDataToCPP()
  CScenarioPlayer.Super.PostSpeakerData(self)
end

function CScenarioPlayer:SetStreamingViewLocationDataToCPP()
  if self.bEnableViewLocation and self.ScenarioSys:IsOnlyScenarioPlaying(self.ScenarioInstanceID) then
    self:AddOriginToViewLocation()
  end
end

function CScenarioPlayer:SetSpeakerIDDataToCPP()
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if not ScenarioPlayerManager then
    return
  end
  ScenarioPlayerManager:SetTemplateId(self.ScenarioInstanceID, self.TemplateId)
  if self.SpeakerConfigTable then
    local InitData = self.ScenarioSys.SpeakerInstanceInitData
    for _, SpeakerConfig in pairs(self.SpeakerConfigTable) do
      local IDInTemplate = SpeakerConfig.IDInTemplate or 0
      local SpeakerID = SpeakerConfig.SpeakerID or 0
      self.SpeakerSlotID2SpeakerID[IDInTemplate] = self.SpeakerSlotID2SpeakerID[IDInTemplate] or {}
      self.SpeakerSlotID2SpeakerID[IDInTemplate][SpeakerID] = true
      self.SpeakerID2InitSlotID[SpeakerID] = IDInTemplate
      InitData.SpeakerID = SpeakerID
      InitData.InitSlotID = IDInTemplate
      InitData.InitAnimState = SpeakerConfig.InitAnimState ~= nil and SpeakerConfig.InitAnimState or "Natural"
      InitData.InitEmotionState = nil ~= SpeakerConfig.InitEmotionState and SpeakerConfig.InitEmotionState or "Natural"
      InitData.bUseDefaultEmotionWithBlink = self.bDefaultEmotionWithBlink
      InitData.bIgnoreInitEmotionState = self.bIgnoreInitEmotionState
      InitData.MinMipLevel = nil ~= SpeakerConfig.ForceMinMipLevel and SpeakerConfig.ForceMinMipLevel or -1
      ScenarioPlayerManager:SetSpeakerMap(self.ScenarioInstanceID, SpeakerID, InitData)
    end
    self:SetScenarioDitherMode()
    self:SetScenarioTransMode()
    self:SetPlayerBinding()
    self:SetPlotActorHandle()
  end
  local SpeakerID2SpeakerNameIDMap = UE.TMap(0, 0)
  ScenarioPlayerManager:GetSpeakerID2SpeakerNameID(self.ScenarioInstanceID, SpeakerID2SpeakerNameIDMap)
  self.SpeakerID2SpeakerNameID = SpeakerID2SpeakerNameIDMap and SpeakerID2SpeakerNameIDMap:ToTable() or {}
end

function CScenarioPlayer:SetPlotItemIDsDataToCPP()
  if self.NodeContentTable == nil then
    return
  end
  local PlotItems = {}
  local bHasPlotItem = false
  for _, NodeContent in pairs(self.NodeContentTable) do
    if NodeContent.PlotItemIDs then
      for _, v in pairs(NodeContent.PlotItemIDs) do
        PlotItems[v] = true
        bHasPlotItem = true
      end
    end
  end
  if bHasPlotItem then
    local ScenarioPlayerManager = self:GetScenarioPlayerManager()
    if not ScenarioPlayerManager then
      return
    end
    local PlotItemSet = UE.TSet(0)
    for k, _ in pairs(PlotItems) do
      PlotItemSet:Add(k)
    end
    ScenarioPlayerManager:SetPlotItemIDsToPrepare(self.ScenarioInstanceID, PlotItemSet)
  end
end

function CScenarioPlayer:AddScenarioAnimInfo(SpeakerID, AnimType, State, Name)
  if not self.ScenarioAnimInfo then
    self.ScenarioAnimInfo = {}
  end
  local SpeakerData = self.ScenarioAnimInfo[SpeakerID]
  if not SpeakerData then
    SpeakerData = {}
    self.ScenarioAnimInfo[SpeakerID] = SpeakerData
  end
  local TypeData = SpeakerData[AnimType]
  if not TypeData then
    TypeData = {}
    SpeakerData[AnimType] = TypeData
  end
  local StateData = TypeData[State]
  if not StateData then
    StateData = {}
    TypeData[State] = StateData
  end
  table.insert(StateData, Name)
end

function CScenarioPlayer:SetSpeakerAminDataToCPP()
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if not ScenarioPlayerManager then
    return
  end
  if self.NodeContentTable == nil or nil == self.SpeakerConfigTable then
    return
  end
  local SpeakerID2AnimInfoLua = {}
  for _, SpeakerConfig in pairs(self.SpeakerConfigTable) do
    local SpeakerID = SpeakerConfig.SpeakerID or 0
    SpeakerID2AnimInfoLua[SpeakerID] = UE.FScenarioAnimInfo()
    SpeakerID2AnimInfoLua[SpeakerID].SpeakerID = SpeakerID
    local InitAnimState = nil ~= SpeakerConfig.InitAnimState and SpeakerConfig.InitAnimState or "Natural"
    self:AddScenarioAnimInfo(SpeakerID, ScenarioAnimType.BodyState, InitAnimState, 1)
    if SpeakerConfig.EmotionWinkStates then
      for _, State in pairs(SpeakerConfig.EmotionWinkStates) do
        self:AddScenarioAnimInfo(SpeakerID, ScenarioAnimType.EmotionAction, State, WinkAnimName)
      end
    end
  end
  for _, NodeContent in pairs(self.NodeContentTable) do
    if NodeContent.BodyAnimationTableIndices and NodeContent.BodyAnimationSpeakerIDs then
      if #NodeContent.BodyAnimationTableIndices == #NodeContent.BodyAnimationSpeakerIDs then
        if #NodeContent.BodyAnimationTableIndices > 0 then
          for i = 1, #NodeContent.BodyAnimationTableIndices do
            local SpeakerID = NodeContent.BodyAnimationSpeakerIDs[i]
            if SpeakerID2AnimInfoLua[SpeakerID] then
              SpeakerID2AnimInfoLua[SpeakerID].BodyAnimationTableIndices:Add(NodeContent.BodyAnimationTableIndices[i])
            end
          end
        end
      else
        self:LogDetail("Size of Body Animation Speaker and Index are mismatched on Node Content: " .. tostring(_), self.LogVerbosity.Warning)
      end
    end
    if NodeContent.EmotionAnimationTableIndices and NodeContent.EmotionAnimationSpeakerIDs then
      if #NodeContent.EmotionAnimationTableIndices == #NodeContent.EmotionAnimationSpeakerIDs then
        if #NodeContent.EmotionAnimationTableIndices > 0 then
          for i = 1, #NodeContent.EmotionAnimationTableIndices do
            local SpeakerID = NodeContent.EmotionAnimationSpeakerIDs[i]
            if SpeakerID2AnimInfoLua[SpeakerID] then
              SpeakerID2AnimInfoLua[SpeakerID].EmotionAnimationTableIndices:Add(NodeContent.EmotionAnimationTableIndices[i])
            end
          end
        end
      else
        self:LogDetail("Size of Emotion Animation Speaker and Index are mismatched on Node Content: " .. tostring(_), self.LogVerbosity.Warning)
      end
    end
  end
  self.TempSpeakerID2LoopAt = {}
  for _, NodeContent in pairs(self.NodeContentTable) do
    self:GetSpeakerStateAndAnimInfo(NodeContent, SpeakerID2AnimInfoLua)
  end
  for SpeakerID, AnimInfo in pairs(SpeakerID2AnimInfoLua) do
    if self.ScenarioAnimInfo and self.ScenarioAnimInfo[SpeakerID] then
      local Units = {}
      local BodyActions = self.ScenarioAnimInfo[SpeakerID][ScenarioAnimType.BodyAction]
      if BodyActions then
        for State, Names in pairs(BodyActions) do
          if not Units[State] then
            Units[State] = UE.FScenarioAnimInfoUnit()
          end
          for _, Name in pairs(Names) do
            Units[State].ActionAnims:Add(Name)
          end
        end
      end
      local BodyTrans = self.ScenarioAnimInfo[SpeakerID][ScenarioAnimType.BodyTrans]
      if BodyTrans then
        for State, Names in pairs(BodyTrans) do
          if not Units[State] then
            Units[State] = UE.FScenarioAnimInfoUnit()
          end
          for _, Name in pairs(Names) do
            Units[State].TransToAnims:Add(Name)
          end
        end
      end
      local BodyState = self.ScenarioAnimInfo[SpeakerID][ScenarioAnimType.BodyState]
      if BodyState then
        for State, _ in pairs(BodyState) do
          if not Units[State] then
            Units[State] = UE.FScenarioAnimInfoUnit()
          end
        end
      end
      for State, Unit in pairs(Units) do
        AnimInfo.BodyOption:Add(State, Unit)
      end
      Units = {}
      local EmotionActions = self.ScenarioAnimInfo[SpeakerID][ScenarioAnimType.EmotionAction]
      if EmotionActions then
        for State, Names in pairs(EmotionActions) do
          if not Units[State] then
            Units[State] = UE.FScenarioAnimInfoUnit()
          end
          for _, Name in pairs(Names) do
            Units[State].ActionAnims:Add(Name)
          end
        end
      end
      local EmotionTrans = self.ScenarioAnimInfo[SpeakerID][ScenarioAnimType.EmotionTrans]
      if EmotionTrans then
        for State, Names in pairs(EmotionTrans) do
          if not Units[State] then
            Units[State] = UE.FScenarioAnimInfoUnit()
          end
          for _, Name in pairs(Names) do
            Units[State].TransToAnims:Add(Name)
          end
        end
      end
      local EmotionState = self.ScenarioAnimInfo[SpeakerID][ScenarioAnimType.EmotionState]
      if EmotionState then
        for State, _ in pairs(EmotionState) do
          if not Units[State] then
            Units[State] = UE.FScenarioAnimInfoUnit()
          end
        end
      end
      for State, Unit in pairs(Units) do
        AnimInfo.EmotionOption:Add(State, Unit)
      end
    end
    AnimInfo.bNeedLookAt = self.TempSpeakerID2LoopAt[SpeakerID] or false
  end
  self.ScenarioAnimInfo = nil
  if next(SpeakerID2AnimInfoLua) then
    for K, V in pairs(SpeakerID2AnimInfoLua) do
      ScenarioPlayerManager:AddAnimInfoToPrepare(self.ScenarioInstanceID, K, V)
    end
  end
end

function CScenarioPlayer:GetSpeakerDefaultState(SpeakerID)
  if not self._speakerDefaultStateCache then
    self._speakerDefaultStateCache = {}
    for _, SpeakerConfig in pairs(self.SpeakerConfigTable) do
      self._speakerDefaultStateCache[SpeakerConfig.SpeakerID or 0] = {
        body = SpeakerConfig.InitAnimState or "Natural",
        emotion = SpeakerConfig.InitEmotionState or "Natural"
      }
    end
  end
  local cache = self._speakerDefaultStateCache[SpeakerID]
  if cache then
    return cache.body, cache.emotion
  end
  return "Natural", "Natural"
end

function CScenarioPlayer:GetSpeakerStateAndAnimInfo(NodeContent, SpeakerID2AnimInfoLua)
  if not NodeContent then
    return
  end
  NodeContent = rawget(NodeContent, "__protected") or NodeContent
  local AnimationStates = NodeContent.AnimationStates
  local AnimationStateSpeakerIDs = NodeContent.AnimationStateSpeakerIDs
  if AnimationStates and AnimationStateSpeakerIDs and #AnimationStates == #AnimationStateSpeakerIDs then
    for i = 1, #AnimationStates do
      local SpeakerID = AnimationStateSpeakerIDs[i]
      local State = AnimationStates[i]
      self:AddScenarioAnimInfo(SpeakerID, ScenarioAnimType.BodyState, State, 1)
    end
  end
  local Emotions = NodeContent.Emotions
  local EmotionSpeakerIDs = NodeContent.EmotionSpeakerIDs
  if Emotions and EmotionSpeakerIDs and #Emotions == #EmotionSpeakerIDs then
    for i = 1, #Emotions do
      local SpeakerID = EmotionSpeakerIDs[i]
      local State = Emotions[i]
      self:AddScenarioAnimInfo(SpeakerID, ScenarioAnimType.EmotionState, State, 1)
    end
  end
  local PlotActionMode = _SP.DataManager.DataEnumTypeConfig.PlotActionMode
  local eActMode_Once = PlotActionMode.eActMode_Once
  local eActMode_Transition = PlotActionMode.eActMode_Transition
  local AnimActions = NodeContent.AnimActions
  local AnimActionSpeakerIDs = NodeContent.AnimActionSpeakerIDs
  local ActionModes = NodeContent.ActionModes
  local AnimActionPreStates = NodeContent.AnimActionPreStates
  local AnimActionCurStates = NodeContent.AnimActionCurStates
  if AnimActions and AnimActionSpeakerIDs and ActionModes and AnimActionPreStates and AnimActionCurStates then
    local AnimActionsCount = #AnimActions
    if AnimActionsCount > 0 and AnimActionsCount == #AnimActionSpeakerIDs and AnimActionsCount == #ActionModes and AnimActionsCount == #AnimActionPreStates and AnimActionsCount == #AnimActionCurStates then
      for i = 1, AnimActionsCount do
        local SpeakerID = AnimActionSpeakerIDs[i]
        local BodyAction = AnimActions[i]
        local ActionMode = ActionModes[i]
        local PreState = AnimActionPreStates[i]
        local CurState = AnimActionCurStates[i]
        if SpeakerID2AnimInfoLua[SpeakerID] then
          if eActMode_Once >= ActionMode then
            self:AddScenarioAnimInfo(SpeakerID, ScenarioAnimType.BodyAction, CurState, BodyAction)
          elseif ActionMode == eActMode_Transition then
            self:AddScenarioAnimInfo(SpeakerID, ScenarioAnimType.BodyTrans, PreState, CurState)
          end
        end
      end
    end
  end
  local ESPPlotEmotionActionMode = _SP.DataManager.DataEnumTypeConfig.ESPPlotEmotionActionMode
  local eEmoActMode_Once = ESPPlotEmotionActionMode.eEmoActMode_Once
  local eEmoActMode_Transition = ESPPlotEmotionActionMode.eEmoActMode_Transition
  local DesiredEmotionActions = NodeContent.DesiredEmotionActions
  local EmotionActionSpeakerIDs = NodeContent.EmotionActionSpeakerIDs
  local EmotionActionModes = NodeContent.EmotionActionModes
  local EmotionActionPreStates = NodeContent.EmotionActionPreStates
  local EmotionActionCurStates = NodeContent.EmotionActionCurStates
  if DesiredEmotionActions and EmotionActionSpeakerIDs and EmotionActionModes and EmotionActionPreStates and EmotionActionCurStates then
    local EmotionActionsCount = #DesiredEmotionActions
    if EmotionActionsCount > 0 and EmotionActionsCount == #EmotionActionSpeakerIDs and EmotionActionsCount == #EmotionActionModes and EmotionActionsCount == #EmotionActionPreStates and EmotionActionsCount == #EmotionActionCurStates then
      for i = 1, EmotionActionsCount do
        local SpeakerID = EmotionActionSpeakerIDs[i]
        local EmotionAction = DesiredEmotionActions[i]
        local ActionMode = EmotionActionModes[i]
        local PreState = EmotionActionPreStates[i]
        local CurState = EmotionActionCurStates[i]
        if SpeakerID2AnimInfoLua[SpeakerID] then
          if eEmoActMode_Once >= ActionMode then
            self:AddScenarioAnimInfo(SpeakerID, ScenarioAnimType.EmotionAction, CurState, EmotionAction)
          elseif ActionMode == eEmoActMode_Transition then
            self:AddScenarioAnimInfo(SpeakerID, ScenarioAnimType.EmotionTrans, PreState, CurState)
          end
        end
      end
    end
  end
  if NodeContent.bAllLookAtSpeaker then
    for _, SpeakerConfig in pairs(self.SpeakerConfigTable) do
      local Source = SpeakerConfig.SpeakerID
      local Target = NodeContent.SpeakerID
      if Source and Target and Source ~= Target then
        self.TempSpeakerID2LoopAt[Source] = true
      end
    end
  end
  if NodeContent.LookAtPairs and 0 == #NodeContent.LookAtPairs % 2 then
    for i = 1, #NodeContent.LookAtPairs, 2 do
      local Source = NodeContent.LookAtPairs[i]
      local Target = NodeContent.LookAtPairs[i + 1]
      if Source and Target and Source ~= Target then
        self.TempSpeakerID2LoopAt[Source] = true
      end
    end
  end
  if NodeContent.LookAtCurveSpeakerIDs then
    for _, v in pairs(NodeContent.LookAtCurveSpeakerIDs) do
      self.TempSpeakerID2LoopAt[v] = true
    end
  end
end

function CScenarioPlayer:SetScenarioDitherMode()
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if ScenarioPlayerManager and ScenarioPlayerManager.SetScenarioDitherMode then
    ScenarioPlayerManager:SetScenarioDitherMode(self.ScenarioInstanceID, self:GetScenarioDitherMode())
  end
end

function CScenarioPlayer:GetEnableCameraPivot()
  return self.InstanceConfigTable and self.InstanceConfigTable[1] and self.InstanceConfigTable[1].bEnableCameraPivot == true
end

function CScenarioPlayer:GetDisableDragPivotCamera()
  return self:GetEnableCameraPivot() == false
end

function CScenarioPlayer:GetScenarioDitherMode()
  return self:GetEnableCameraPivot()
end

function CScenarioPlayer:SetScenarioTransMode()
end

function CScenarioPlayer:GetScenarioTransMode()
  return 0
end

function CScenarioPlayer:SetPlotActorHandle()
  if self.SpeakerConfigTable ~= nil and nil ~= self.PlayerParams and nil ~= self.PlayerParams.PlotActorHandles then
    local ScenarioPlayerManager = self:GetScenarioPlayerManager()
    if not ScenarioPlayerManager then
      return
    end
    local PlotActorSlots = self.PlayerParams.PlotActorSlots or {}
    for index, PlotActorHandle in ipairs(self.PlayerParams.PlotActorHandles) do
      local PlotActorSlotIndex = PlotActorSlots[index] or -1
      ScenarioPlayerManager:SetPlotActorHandle(self.ScenarioInstanceID, PlotActorHandle, PlotActorSlotIndex)
    end
  end
end

function CScenarioPlayer:SetPlayerBinding()
  if not self.SpeakerConfigTable then
    return
  end
  if self.InstanceConfigTable and self.InstanceConfigTable[1] then
    local PlayerBindingSpeakerID = self.InstanceConfigTable[1].PlayerBindingSpeakerID
    local ScenarioPlayerManager = self:GetScenarioPlayerManager()
    if PlayerBindingSpeakerID and PlayerBindingSpeakerID > 0 and ScenarioPlayerManager then
      self.bPlayerBindingSuccess = ScenarioPlayerManager:SetPlayerBinding(self.ScenarioInstanceID, PlayerBindingSpeakerID)
    end
  end
end

function CScenarioPlayer:OnClapperTransformUpdate()
  if self.Status >= self.StatusEnum.Playing or self.Status < self.StatusEnum.AssetsPrepared then
    return
  end
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if not ScenarioPlayerManager then
    return
  end
  ScenarioPlayerManager:SetClapperTransform(self.ScenarioInstanceID, _SP.TypeConversion.NewTransform(self.ClapperPos, self.ClapperRot))
  ScenarioPlayerManager:RefreshSpawnedPlotActorTransform(self.ScenarioInstanceID)
end

function CScenarioPlayer:SetWindDataToCPP()
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if not ScenarioPlayerManager then
    return
  end
  if self.InstanceConfigTable and self.InstanceConfigTable[1] and (self.InstanceConfigTable[1].bUseBigWorldWind == nil or self.InstanceConfigTable[1].bUseBigWorldWind == false) then
    local WindDirection
    if nil ~= self.InstanceConfigTable[1].WindDirection then
      WindDirection = self.InstanceConfigTable[1].WindDirection
    else
      WindDirection = _SP.BaseType.FVector:Zero()
    end
    local WindSize
    if nil ~= self.InstanceConfigTable[1].WindSize then
      WindSize = self.InstanceConfigTable[1].WindSize
    else
      WindSize = 0
    end
    ScenarioPlayerManager:SetWindFieldParams(self.ScenarioInstanceID, _SP.TypeConversion.toUEVector(WindDirection), WindSize)
  end
end

function CScenarioPlayer:Tick(RawDeltaTime, DeltaTime)
  local PendingArgs = self.PendingProbeGICameraCurveStartArgs
  if PendingArgs then
    self.PendingProbeGICameraCurveStartArgs = nil
    self:OnProbeGICameraCurveStart(PendingArgs.CameraData, PendingArgs.NodeID)
  end
  if self.NodeSequencePrepareTimer and self.NodeSequencePrepareTimer:IsStart() then
    self.NodeSequencePrepareTimer:TickEvent(RawDeltaTime)
  end
  DeltaTime = DeltaTime * self:GetNodeContentSpeedScale()
  if self.Status == self.StatusEnum.Playing and DeltaTime > 0 then
    local ScenarioPlayerManager = self:GetScenarioPlayerManager()
    if ScenarioPlayerManager then
      ScenarioPlayerManager:TickLightSpeakers(self.ScenarioInstanceID, DeltaTime)
    end
  end
  CScenarioPlayer.Super.Tick(self, RawDeltaTime, DeltaTime)
  if self.Status == self.StatusEnum.Playing then
    self:DrawCPlayerDebugInfo()
  end
  if DeltaTime > 0 then
    local TickDelayTimer = false
    if self.bPlayingNewNode then
      self.bPlayingNewNode = false
    else
      TickDelayTimer = true
    end
    if TickDelayTimer and self.DelayTimers then
      for _, DelayTimers in ipairs(self.DelayTimers) do
        if next(DelayTimers) then
          for Timer, _ in pairs(DelayTimers) do
            Timer:TickEvent(DeltaTime)
          end
        end
      end
    end
    if self.WinkActionTimers then
      for _, Timer in pairs(self.WinkActionTimers) do
        Timer:TickEvent(DeltaTime)
      end
    end
    if self.BreathTimer then
      self.BreathTimer:TickEvent(DeltaTime)
    end
  end
end

function CScenarioPlayer:DrawCPlayerDebugInfo()
end

function CScenarioPlayer:GetDefaultUIStyleImp()
  return 2
end

function CScenarioPlayer:GetPlayStateAudioID()
  return nil
end

function CScenarioPlayer:TryPlayStateAudio()
  local StateAudioID = self:GetPlayStateAudioID()
  if not StateAudioID then
    CScenarioPlayer.Super.TryPlayStateAudio(self)
  else
    self:AcquireMusicState(StateAudioID)
  end
  local AllStartTimeNodes = self:GetAllStartTimeNode()
  local bHasStartAudioAt2D = false
  for _, StartTimeNode in pairs(AllStartTimeNodes) do
    local StartTimeNodeAudioData = StartTimeNode and self:GetNodeAudioData(StartTimeNode)
    local AudioAt2DIDs = StartTimeNodeAudioData and StartTimeNodeAudioData.AudioAt2DIDs
    if AudioAt2DIDs and #AudioAt2DIDs > 0 then
      for i = 1, #AudioAt2DIDs do
        if AudioAt2DIDs[i] > 0 then
          bHasStartAudioAt2D = true
          break
        end
      end
      if bHasStartAudioAt2D then
        break
      end
    end
  end
  self:RecycleParamTable(AllStartTimeNodes)
  if not bHasStartAudioAt2D then
    self:PlayDefaultAudioAt2D()
  end
end

function CScenarioPlayer:PrePlay()
  self.ScenarioSys.PostProcessManager:SetTargetPPVPriorityToCTypeScenario()
  if self.ScenarioUISys then
    self.ScenarioUISys:ResetOnlyScenarioState()
  end
  if self.ScenarioSys:GetIsCTypeAutoPlay() == true then
    self:SetIsAutoPlay(true)
  end
  if self.bEnableViewLocation and -1 == self.OriginViewLocationHandle then
    self:AddOriginToViewLocation()
  end
  self.ScenarioSys.MultiCastDelegate_OnScenarioWorldStateChanged:Broadcast(true, self.ScenarioType)
  self:TryPlayStateAudio()
  if self.ScenarioUISys then
    self.OnAutoBtnClickBindId = self.ScenarioUISys:RegisterOnAutoBtnClickedEvent(self, self.OnAutoBtnClick)
    self.OnNextLineClickBindId = self.ScenarioUISys:RegisterOnNextLineClickedEvent(self, self.OnNextLineClick)
    self.OnQTEStateChanged_Handle = self.ScenarioUISys:RegisterQTEStateChangedEvent(self, self.OnQTEStateChanged)
  else
    self:LogDetail("CScenarioPlayer:PrePlay() --- ScenarioUISys is nil!", self.LogVerbosity.Warning)
  end
  self:SetPlotActorHandle()
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if ScenarioPlayerManager then
    ScenarioPlayerManager:Play(self.ScenarioInstanceID)
  end
  self:UpdateSpeakerID2UID()
  self:SetRainyWetness()
  local startId = self:GetStartNode()
  if startId and self:IsProbeGIScrollingUpdateScenario() then
    self.bProbeGIDeferNextCameraCurveStart = true
    self:TryRequestProbeGIScrollingUpdateForOrbitalCamera(self:GetFirstOrbitalCameraID(startId))
  end
  self.bExistJumpNode = startId and self:GetNextJumpNode(startId) > 0
end

function CScenarioPlayer:PostPlay()
  CScenarioPlayer.Super.PostPlay(self)
  self:RefreshAutoButtonVisibilityByCurrentNode()
end

function CScenarioPlayer:OnQTEStateChanged(bState)
  if bState then
    self.bWaitQTE = true
  else
    if not self.bWaitQTE then
      return
    end
    self.bWaitQTE = false
    self:OnNextLineClick()
  end
end

function CScenarioPlayer:UpdateSpeakerID2UID()
  local SpeakerID2UID = UE.TMap(0, 0)
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if ScenarioPlayerManager then
    ScenarioPlayerManager:GetSpeakerID2UID(self.ScenarioInstanceID, SpeakerID2UID)
  end
  self.SpeakerID2UID = nil ~= SpeakerID2UID and SpeakerID2UID:ToTable() or {}
  if self.SpeakerID2UID == nil then
    self.SpeakerID2UID = {}
  end
end

function CScenarioPlayer:SetRainyWetness()
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if not ScenarioPlayerManager then
    return
  end
  if self.InstanceConfigTable and self.InstanceConfigTable[1] and self.InstanceConfigTable[1].bDisablePlotWet ~= nil and self.InstanceConfigTable[1].bDisablePlotWet == true then
    ScenarioPlayerManager:SetRainyWetness(self.ScenarioInstanceID, false)
  end
end

function CScenarioPlayer:OnSkip()
  local nextJumpNode, skipTODNodeContent = self:GetNextJumpNode(self.CurrentNode)
  if nextJumpNode > -1 then
    self:SetPlayerPause(true)
    local Args = self.ScenarioSys.GetTmpTable("OnSkipArgs")
    local TextID = self.NodeTable[nextJumpNode].SkipSynopsis
    if TextID and self.TextTable and self.TextTable[TextID] then
      local ScenarioLocalizedText = self.ScenarioUISys:GetScenarioTransFormatText(self.TextTable[TextID].Text)
      Args.content = ScenarioLocalizedText
      Args.title = _SP.MultiLanguageManager:GetLanguageTransData(self.ScenarioUISys.ParentSubModule.SubModuleConfig.Player_SkipTitleId)
    else
      Args.content = "NoConfig"
    end
    self:LogDetail(string.format("CScenarioPlayer:OnSkip: AddNodeViewLocation: nextJumpNode: %s", nextJumpNode))
    local NextNode = self:GetNextNode()
    local bJumpNodeIsNextNode = NextNode == nextJumpNode
    if not bJumpNodeIsNextNode then
      self:AddNodeViewLocation(nextJumpNode)
    end
    
    function Args.confirmCallBack()
      if not bJumpNodeIsNextNode then
        self:LogDetail(string.format("CScenarioPlayer:OnSkip:confirmCallBack: RemoveNodeViewLocation: NextNode: %s", NextNode))
        self:RemoveNodeViewLocation(NextNode)
      end
      local ScenarioUISys = self.ScenarioModule.SubSystems.ScenarioUISys
      self:SetPlayerPause(false)
      if self.Status == self.StatusEnum.Playing then
        if self.bWaitQTE then
          self.bWaitQTE = false
          if ScenarioUISys then
            ScenarioUISys:OnQTESkip()
          end
        end
        self:LookAtInstantly()
        self:ForceInterruptAllAnim()
        if skipTODNodeContent then
          self:OnPlayNormalNodeHandleTOD(skipTODNodeContent)
        end
        self:FinalizePendingProbeGIScrollingUpdate(self.CurrentNode)
        if self:IsProbeGIScrollingUpdateScenario() then
          self.bProbeGIDeferNextCameraCurveStart = true
          self:TryRequestProbeGIScrollingUpdateForOrbitalCamera(self:GetFirstOrbitalCameraID(nextJumpNode))
        end
        self:JumpToNode(nextJumpNode)
      else
        self:LogDetail("CScenarioPlayer:OnSkip:confirmCallBack While No Playing", self.LogVerbosity.Warning)
      end
      if ScenarioUISys then
        ScenarioUISys:SetSkipUIOpenState(false)
      end
    end
    
    function Args.cancelCallBack()
      self:SetPlayerPause(false)
      local ScenarioUISys = self.ScenarioModule.SubSystems.ScenarioUISys
      if ScenarioUISys then
        ScenarioUISys:SetSkipUIOpenState(false)
      end
      self:LogDetail(string.format("CScenarioPlayer:OnSkip:cancelCallBack: RemoveNodeViewLocation: nextJumpNode: %s", nextJumpNode))
      if not bJumpNodeIsNextNode then
        self:RemoveNodeViewLocation(nextJumpNode)
      end
    end
    
    Args.closeCallBack = Args.cancelCallBack
    Args.luaObject = self
    if not TextID or TextID < 1 then
      Args.confirmCallBack()
      return
    end
    self:OpenSkipUI(Args)
  else
    if skipTODNodeContent then
      self:OnPlayNormalNodeHandleTOD(skipTODNodeContent)
    end
    self:StopExit()
  end
end

function CScenarioPlayer:OnNextLineClick()
  if self.ShowCommonQTEOption or self.ShowScenarioPOVOption then
    return
  end
  local bPreClickNext = false
  if self.NodeTimer and self.NodeTimer:IsStart() and not self.IsInOption then
    bPreClickNext = true
  end
  self:OnCurrentNodeEnd()
  if bPreClickNext and self.ScenarioSys.bEnableResetPhysicsOnPreClick then
    self:ResetAllSpeakerPhysics()
  end
end

function CScenarioPlayer:LookAtInstantly()
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if ScenarioPlayerManager then
    ScenarioPlayerManager:LookAtInstantly(self.ScenarioInstanceID)
  end
end

function CScenarioPlayer:ForceInterruptAllAnim()
  if self.AnimActionOverNodeData then
    for _, NodeContentInfo in pairs(self.AnimActionOverNodeData) do
      NodeContentInfo.Played = false
    end
  end
  if self.BodyAnimationOverNodeData then
    for _, NodeContentInfo in pairs(self.BodyAnimationOverNodeData) do
      NodeContentInfo.Played = false
    end
  end
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if ScenarioPlayerManager then
    ScenarioPlayerManager:ForceInterruptAnim(self.ScenarioInstanceID)
  end
  for k, _ in pairs(self.DelayAnimationTimers) do
    self.DelayAnimationTimers[k] = nil
  end
end

function CScenarioPlayer:OnInterruptAnim(NodeContent)
  if not self.ForceInterruptBodyAction then
    self.ForceInterruptBodyAction = UE.TArray(0)
  end
  self.ForceInterruptBodyAction:Clear()
  if not self.IgnoreInterruptBodySpecial then
    self.IgnoreInterruptBodySpecial = UE.TArray(0)
  end
  self.IgnoreInterruptBodySpecial:Clear()
  if self.AnimActionOverNodeData then
    for _, NodeContentInfo in pairs(self.AnimActionOverNodeData) do
      if NodeContentInfo.Played then
        for SpeakerID, _ in pairs(NodeContentInfo.SpeakersInfo) do
          self.ForceInterruptBodyAction:Add(SpeakerID)
        end
        if not self.bPreNodeAutoNext then
          NodeContentInfo.Played = false
        end
      end
    end
  end
  if self.BodyAnimationOverNodeData then
    for _, NodeContentInfo in pairs(self.BodyAnimationOverNodeData) do
      if NodeContentInfo.Played and not self.bPreNodeAutoNext then
        for SpeakerID, SpeakerInfo in pairs(NodeContentInfo.SpeakersInfo) do
          for _, Info in pairs(SpeakerInfo) do
            if Info.ReminLength > 0.001 then
              self.IgnoreInterruptBodySpecial:Add(SpeakerID)
              break
            end
          end
        end
      end
    end
  end
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if self.bInterruptAnim == nil then
    self.bInterruptAnim = false
  end
  ScenarioPlayerManager:OnInterruptAnim(self.ScenarioInstanceID, NodeContent.ID, self.bInterruptAnim, self.ForceInterruptBodyAction, self.IgnoreInterruptBodySpecial)
  self.bInterruptAnim = not NodeContent.bNotInterruptAnim
  if self.AnimActionOverNodeData then
    for NodeContentID, NodeContentInfo in pairs(self.AnimActionOverNodeData) do
      if NodeContentID == NodeContent.ID and NodeContentInfo.Played then
        NodeContentInfo.Played = false
      end
    end
  end
  if self.BodyAnimationOverNodeData then
    for NodeContentID, NodeContentInfo in pairs(self.BodyAnimationOverNodeData) do
      if NodeContentID == NodeContent.ID and NodeContentInfo.Played then
        NodeContentInfo.Played = false
      end
    end
  end
  local NodeContentTime, _, _, OffsetTime = self:GetNodeContentTime(NodeContent)
  NodeContentTime = NodeContentTime or 0
  OffsetTime = tonumber(OffsetTime) or 0
  if self.AnimActionOverNodeData then
    for NodeContentID, NodeContentInfo in pairs(self.AnimActionOverNodeData) do
      if NodeContentInfo.Played then
        local AnimActionData, AnimActionHandle
        for _, SpeakerInfo in pairs(NodeContentInfo.SpeakersInfo) do
          for Index, Info in pairs(SpeakerInfo) do
            if Info.ReminLength > 0.001 then
              if not AnimActionData then
                AnimActionHandle = self:CreateCppObject(ScenarioDataTypes.PlayAnimNodeData)
                AnimActionData = self:GetCppObject(AnimActionHandle)
                AnimActionData.NodeContentID = NodeContentID
              end
              AnimActionData.AnimActions:Add(Info.AnimAction)
              AnimActionData.AnimActionPreStates:Add(Info.AnimActionPreState)
              AnimActionData.AnimActionCurStates:Add(Info.AnimActionCurState)
              AnimActionData.AnimActionSpeakerIDs:Add(Info.SpeakerID)
              AnimActionData.AnimActionPlayRates:Add(Info.ActRate)
              AnimActionData.ActionModes:Add(Info.ActMode)
              AnimActionData.AnimActionBlendTimes:Add(Info.ABlendIn)
              AnimActionData.AnimActionBlendTimes:Add(Info.ABlendOut)
              AnimActionData.AnimActionPlayRanges:Add(Info.AnimActionPlayRange)
              AnimActionData.AnimActionBlendInTypes:Add(Info.AnimActionBlendInType)
              AnimActionData.AnimActionBlendOutTypes:Add(Info.AnimActionBlendOutType)
              AnimActionData.AnimActionLifeTimes:Add(Info.Length - Info.ReminLength)
              Info.ReminLength = Info.ReminLength - NodeContentTime
              if NodeContentTime <= Info.DelayTime + Info.Length + SMALL_NUMBER and (not self:GetAutoStateByNodeContentID(NodeContentID) or OffsetTime > 0) then
                AnimActionData.AnimActionOnLastNodeContentTime:Add(true)
              else
                AnimActionData.AnimActionOnLastNodeContentTime:Add(false)
              end
            end
          end
        end
        if AnimActionData then
          ScenarioPlayerManager:OnPlayAnimNode(self.ScenarioInstanceID, AnimActionData)
          self:ReleaseCppObject(AnimActionHandle)
          AnimActionData = nil
          AnimActionHandle = nil
        end
      end
    end
  end
  if self.BodyAnimationOverNodeData then
    for NodeContentID, NodeContentInfo in pairs(self.BodyAnimationOverNodeData) do
      if NodeContentInfo.Played then
        local AnimActionData, AnimActionHandle
        for _, SpeakerInfo in pairs(NodeContentInfo.SpeakersInfo) do
          for Index, Info in pairs(SpeakerInfo) do
            if Info.ReminLength > 0.001 then
              if not AnimActionData then
                AnimActionHandle = self:CreateCppObject(ScenarioDataTypes.PlayAnimNodeData)
                AnimActionData = self:GetCppObject(AnimActionHandle)
                AnimActionData.NodeContentID = NodeContentID
              end
              AnimActionData.BodyAnimationTableIndices:Add(Info.TableIndex)
              AnimActionData.BodyAnimationSpeakerIDs:Add(Info.SpeakerID)
              AnimActionData.BodyAnimationIsLoops:Add(Info.IsLoop)
              AnimActionData.BodyAnimationHoldPoseOnFinishs:Add(Info.HoldPoseOnFinish == true)
              AnimActionData.BodyAnimationBlendTimes:Add(Info.BlendInTime)
              AnimActionData.BodyAnimationBlendTimes:Add(Info.BlendOutTime)
              AnimActionData.BodyAnimationPlayRates:Add(Info.PlayRate)
              AnimActionData.BodyAnimationPlayRanges:Add(Info.PlayRange)
              AnimActionData.BodyAnimationLifeTimes:Add(Info.Length - Info.ReminLength)
              Info.ReminLength = Info.ReminLength - NodeContentTime
              if not Info.IsLoop and NodeContentTime <= Info.DelayTime + Info.Length + SMALL_NUMBER and (not self:GetAutoStateByNodeContentID(NodeContentID) or OffsetTime > 0) then
                AnimActionData.BodyAnimOnLastNodeContentTime:Add(true)
              else
                AnimActionData.BodyAnimOnLastNodeContentTime:Add(false)
              end
            end
          end
        end
        if AnimActionData then
          ScenarioPlayerManager:OnPlayAnimNode(self.ScenarioInstanceID, AnimActionData)
          self:ReleaseCppObject(AnimActionHandle)
          AnimActionData = nil
          AnimActionHandle = nil
        end
      end
    end
  end
end

function CScenarioPlayer:OnPlayNormalNodeCamera(NodeData)
  self.ScenarioSys.PostProcessManager:ActiveCameraPostProcessOffset(self.CameraPostProcessID)
  local CameraData = NodeData.CameraDataTable
  if nil ~= CameraData then
    local ClapperTransform = _SP.TypeConversion.NewTransform(self.ClapperPos, self.ClapperRot)
    local ScenarioMgr = self:GetScenarioPlayerManager()
    for DelayTime, Data in pairs(CameraData) do
      if math.abs(DelayTime) < 0.001 then
        local OrbitalCameraID = Data.OrbitalCameraID
        ScenarioMgr:ActiveForbidInputOrbitalCameraByDT(self.ScenarioInstanceID, OrbitalCameraID, ClapperTransform, Data.StartPercent, Data.EndPercent, Data.bReverse, true, false, 0, Data.PlayRate)
        if OrbitalCameraID then
          local Location = ScenarioMgr:GetCameraLocation(ClapperTransform, self.ScenarioInstanceID, OrbitalCameraID, Data.StartPercent)
          if Location and (0 ~= Location.X or 0 ~= Location.Y or 0 ~= Location.Z) and (Location.X ~= self.ClapperPos.X or Location.Y ~= self.ClapperPos.Y or Location.Z ~= self.ClapperPos.Z) and not self:IsProbeGIScrollingUpdateScenario() then
            self:OnWaitPlayerLITransition(Location, true)
          end
          local NPCModule = self.ScenarioModule:GetOtherSubModule("NPCFlow")
          if NPCModule then
            local NPCFlowManager = NPCModule:GetSubModuleSystem("NPCFlowManager")
            if NPCFlowManager then
              local Rotation = ScenarioMgr:GetCameraRotation(ClapperTransform, self.ScenarioInstanceID, OrbitalCameraID, Data.StartPercent)
              if Rotation then
                local TempCameraTransform = _SP.TypeConversion.NewTransform(Location, Rotation)
                NPCFlowManager:SetTempCameraTransform(TempCameraTransform)
              end
            end
          end
        end
        self:OnProbeGICameraCurveStart(Data)
      else
        Data.ClapperTransform = ClapperTransform
        local DelayTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent).New()
        DelayTimer:Bind(self, self.OnDelayCameraCurveTimerEnd, DelayTimer)
        DelayTimer:Start(false, DelayTime)
        self.DelayCameraCurveTimers[DelayTimer] = Data
      end
    end
  end
end

function CScenarioPlayer:OnPlayNormalNodeMouth(NodeContent)
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  ScenarioPlayerManager:OnStopMouthAnim(self.ScenarioInstanceID, NodeContent.ID)
  ScenarioPlayerManager:SetCurrentSpeakerId(self.ScenarioInstanceID, NodeContent.SpeakerID)
  ScenarioPlayerManager:OnPlayMouthAnim(self.ScenarioInstanceID, NodeContent.ID)
end

function CScenarioPlayer:OnPlayNormalNodeShift(NodeData)
  local ShiftSpeakerHandle = NodeData.ShiftSpeakerDataHandles
  if nil ~= ShiftSpeakerHandle then
    local ScenarioPlayerManager = self:GetScenarioPlayerManager()
    for DelayTime, Handle in pairs(ShiftSpeakerHandle) do
      local DelayTimeData = self:GetCppObject(Handle)
      if math.abs(DelayTime) < 0.001 then
        local CurveBackups
        if EnableLuaShiftAnimRootSpeedScale then
          local InvSpeedScale = self:GetShiftAnimRootCurveInvSpeedScale()
          CurveBackups = self:ScaleShiftAnimRootCurveForSpeed(DelayTimeData, InvSpeedScale)
        end
        ScenarioPlayerManager:ShiftSpeakers(self.ScenarioInstanceID, DelayTimeData)
        if CurveBackups then
          self:RestoreShiftAnimRootCurveForSpeed(CurveBackups)
        end
      else
        local DelayTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent).New()
        DelayTimer:Bind(self, self.OnDelayShiftTimerEnd, DelayTimer)
        DelayTimer:Start(false, DelayTime)
        self.DelayShiftTimers[DelayTimer] = Handle
      end
    end
  end
end

function CScenarioPlayer:OnPlayNormalNodeAnimation(NodeData)
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  local BodyAnimationHandles = NodeData.BodyAnimationHandles
  if nil ~= BodyAnimationHandles then
    for DelayTime, Handle in pairs(BodyAnimationHandles) do
      local DelayTimeData = self:GetCppObject(Handle)
      if math.abs(DelayTime) < 0.001 then
        ScenarioPlayerManager:OnPlayAnimNode(self.ScenarioInstanceID, DelayTimeData)
      else
        local DelayTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent).New()
        DelayTimer:Bind(self, self.OnDelayAnimTimerEnd, DelayTimer)
        DelayTimer:Start(false, DelayTime)
        self.DelayAnimationTimers[DelayTimer] = Handle
      end
    end
  end
  local AnimActionHandle = NodeData.AnimActionHandles
  if nil ~= AnimActionHandle then
    for DelayTime, Handle in pairs(AnimActionHandle) do
      local DelayTimeData = self:GetCppObject(Handle)
      if math.abs(DelayTime) < 0.001 then
        ScenarioPlayerManager:OnPlayAnimNode(self.ScenarioInstanceID, DelayTimeData)
      else
        local DelayTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent).New()
        DelayTimer:Bind(self, self.OnDelayAnimTimerEnd, DelayTimer)
        DelayTimer:Start(false, DelayTime)
        self.DelayAnimationTimers[DelayTimer] = Handle
      end
    end
  end
  local AnimStateHandle = NodeData.AnimStateHandles
  if nil ~= AnimStateHandle then
    for DelayTime, Handle in pairs(AnimStateHandle) do
      local DelayTimeData = self:GetCppObject(Handle)
      if math.abs(DelayTime) < 0.001 then
        ScenarioPlayerManager:OnPlayAnimNode(self.ScenarioInstanceID, DelayTimeData)
      else
        local DelayTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent).New()
        DelayTimer:Bind(self, self.OnDelayAnimStateTimerEnd, DelayTimer)
        DelayTimer:Start(false, DelayTime)
        self.DelayAnimStateTimers[DelayTimer] = Handle
      end
    end
  end
end

function CScenarioPlayer:OnPlayNormalNodePupilMove(NodeData)
  local Handles = NodeData.PupilMoveHandles
  local Infos = NodeData.PupilMoveInfos
  if nil == Handles or nil == Infos then
    return
  end
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if nil == ScenarioPlayerManager then
    return
  end
  for DelayTime, Handle in pairs(Handles) do
    local Data = self:GetCppObject(Handle)
    local DelayInfos = Infos[DelayTime]
    if nil ~= Data and nil ~= DelayInfos and math.abs(DelayTime) < 0.001 then
      self:TriggerPupilMoveData(Data, DelayInfos, ScenarioPlayerManager)
    elseif nil ~= Data and nil ~= DelayInfos then
      local Timer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent).New()
      Timer:Bind(self, self.OnDelayPupilMoveTimerEnd, Timer)
      Timer:Start(false, DelayTime)
      self.DelayPupilMoveTimers[Timer] = {Handle = Handle, Infos = DelayInfos}
    end
  end
end

function CScenarioPlayer:TriggerPupilMoveData(Data, Infos, ScenarioPlayerManager)
  local PupilModeEnum = _SP.DataManager.DataEnumTypeConfig.EScenarioPupilMode
  for _, Info in ipairs(Infos) do
    self:CancelPupilMoveLoop(Info.SpeakerID)
  end
  local AnimLengths = ScenarioPlayerManager:OnPlayPupilMove(self.ScenarioInstanceID, Data)
  for _, Info in ipairs(Infos) do
    if Info.PupilMode == PupilModeEnum.Loop and Info.LoopHandle ~= nil then
      local LoopInfo = {
        SpeakerID = Info.SpeakerID,
        IntervalMin = Info.IntervalMin,
        IntervalMax = Info.IntervalMax,
        LoopHandle = Info.LoopHandle,
        bDefaultPupilMove = false
      }
      self:WaitForPupilMoveEnd(LoopInfo, GetPupilMoveAnimLength(AnimLengths, Info.DataIndex))
    end
  end
end

function CScenarioPlayer:CancelPupilMoveLoop(SpeakerID)
  local Timer = self.ActivePupilMoveLoopTimers[SpeakerID]
  if nil == Timer then
    return
  end
  self.ActivePupilMoveLoopTimers[SpeakerID] = nil
  local LoopInfo = self.PupilMoveAnimEndTimers[Timer] or self.PupilMoveNextTriggerTimers[Timer]
  if nil ~= LoopInfo then
    LoopInfo.bCancelled = true
  end
end

function CScenarioPlayer:FinishPupilMoveLoop(LoopInfo)
  if LoopInfo.bDefaultPupilMove then
    self.DefaultPupilMoveSpeakerTimers[LoopInfo.SpeakerID] = nil
    if self.DefaultPupilMoveInfos and self.DefaultPupilMoveInfos[LoopInfo.SpeakerID] == LoopInfo then
      self.DefaultPupilMoveInfos[LoopInfo.SpeakerID] = nil
    end
    if nil ~= LoopInfo.LoopHandle then
      self:ReleaseCppObject(LoopInfo.LoopHandle)
      LoopInfo.LoopHandle = nil
    end
  end
end

function CScenarioPlayer:WaitForPupilMoveEnd(LoopInfo, AnimLength)
  if AnimLength <= 0 then
    self:FinishPupilMoveLoop(LoopInfo)
    return
  end
  local Timer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent).New()
  Timer:Bind(self, self.OnPupilMoveAnimEnd, Timer)
  Timer:Start(false, AnimLength)
  self.PupilMoveAnimEndTimers[Timer] = LoopInfo
  self.ActivePupilMoveLoopTimers[LoopInfo.SpeakerID] = Timer
  if LoopInfo.bDefaultPupilMove then
    self.DefaultPupilMoveSpeakerTimers[LoopInfo.SpeakerID] = Timer
  end
end

function CScenarioPlayer:OnPupilMoveAnimEnd(Timer, bTimerInterrupt)
  local LoopInfo = self.PupilMoveAnimEndTimers[Timer]
  self.PupilMoveAnimEndTimers[Timer] = nil
  if nil == LoopInfo then
    return
  end
  if self.ActivePupilMoveLoopTimers[LoopInfo.SpeakerID] == Timer then
    self.ActivePupilMoveLoopTimers[LoopInfo.SpeakerID] = nil
  end
  local bCanScheduleNext = not bTimerInterrupt and not LoopInfo.bCancelled and nil ~= LoopInfo.LoopHandle
  if LoopInfo.bDefaultPupilMove then
    bCanScheduleNext = bCanScheduleNext and self.DefaultPupilMoveSpeakerTimers[LoopInfo.SpeakerID] == Timer and nil == self.ActivePupilMoveLoopTimers[LoopInfo.SpeakerID]
  end
  if bCanScheduleNext then
    self:SchedulePupilMoveLoop(LoopInfo)
  elseif LoopInfo.bDefaultPupilMove then
    self:FinishPupilMoveLoop(LoopInfo)
  end
end

function CScenarioPlayer:SchedulePupilMoveLoop(LoopInfo)
  if LoopInfo.IntervalMin == nil or nil == LoopInfo.IntervalMax then
    self:FinishPupilMoveLoop(LoopInfo)
    return
  end
  local Interval = LoopInfo.IntervalMin + math.random() * (LoopInfo.IntervalMax - LoopInfo.IntervalMin)
  if Interval <= 0 then
    self:FinishPupilMoveLoop(LoopInfo)
    return
  end
  local Timer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent).New()
  Timer:Bind(self, self.OnPupilMoveNextTriggerTimerEnd, Timer)
  Timer:Start(false, Interval)
  self.PupilMoveNextTriggerTimers[Timer] = LoopInfo
  self.ActivePupilMoveLoopTimers[LoopInfo.SpeakerID] = Timer
  if LoopInfo.bDefaultPupilMove then
    self.DefaultPupilMoveSpeakerTimers[LoopInfo.SpeakerID] = Timer
  end
end

function CScenarioPlayer:OnPupilMoveNextTriggerTimerEnd(Timer, bTimerInterrupt)
  local LoopInfo = self.PupilMoveNextTriggerTimers[Timer]
  self.PupilMoveNextTriggerTimers[Timer] = nil
  if nil == LoopInfo then
    return
  end
  if self.ActivePupilMoveLoopTimers[LoopInfo.SpeakerID] == Timer then
    self.ActivePupilMoveLoopTimers[LoopInfo.SpeakerID] = nil
  end
  if bTimerInterrupt or LoopInfo.bCancelled then
    if LoopInfo.bDefaultPupilMove then
      self:FinishPupilMoveLoop(LoopInfo)
    end
    return
  end
  local LoopData = self:GetCppObject(LoopInfo.LoopHandle)
  if nil == LoopData then
    self:FinishPupilMoveLoop(LoopInfo)
    return
  end
  local AnimLength = 0
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if nil ~= ScenarioPlayerManager then
    local AnimLengths = ScenarioPlayerManager:OnPlayPupilMove(self.ScenarioInstanceID, LoopData)
    AnimLength = GetPupilMoveAnimLength(AnimLengths, 1)
  end
  local bCanScheduleNext = nil ~= LoopInfo.LoopHandle
  if LoopInfo.bDefaultPupilMove then
    bCanScheduleNext = bCanScheduleNext and self.DefaultPupilMoveSpeakerTimers[LoopInfo.SpeakerID] == Timer and nil == self.ActivePupilMoveLoopTimers[LoopInfo.SpeakerID]
  end
  if bCanScheduleNext then
    self:WaitForPupilMoveEnd(LoopInfo, AnimLength)
  end
end

function CScenarioPlayer:StartDefaultPupilMoveLoops(NodeID)
  local PupilMoveTypeEnum = _SP.DataManager.DataEnumTypeConfig.EScenarioPupilMoveType
  if self.DefaultPupilMoveInfos ~= nil or nil == self.SpeakerID2UID or nil == self.ActivePupilMoveLoopTimers then
    return
  end
  local NodeTable = self.NodeTable and self.NodeTable[NodeID]
  local NodeContentID = NodeTable and NodeTable.NodeContent
  if nil == NodeContentID then
    self:LogDetail(string.format("StartDefaultPupilMoveLoops invalid NodeContentID, NodeID: %s", tostring(NodeID)), self.LogVerbosity.Warning)
    return
  end
  self.DefaultPupilMoveInfos = {}
  for SpeakerID, _ in pairs(self.SpeakerID2UID) do
    if nil == self.ActivePupilMoveLoopTimers[SpeakerID] then
      local LoopHandle = self:CreatePupilMoveLoopData(NodeContentID, SpeakerID, self.DefaultPupilMoveAmplitude, PupilMoveTypeEnum.Random, self.DefaultPupilMoveAmplitudeRange, self.DefaultPupilMoveIntervalRange)
      if nil ~= LoopHandle then
        local LoopInfo = {
          SpeakerID = SpeakerID,
          IntervalMin = math.max(0, math.min(self.DefaultPupilMoveIntervalRange.X, self.DefaultPupilMoveIntervalRange.Y)),
          IntervalMax = math.max(self.DefaultPupilMoveIntervalRange.X, self.DefaultPupilMoveIntervalRange.Y),
          LoopHandle = LoopHandle,
          bDefaultPupilMove = true
        }
        self.DefaultPupilMoveInfos[SpeakerID] = LoopInfo
        self:SchedulePupilMoveLoop(LoopInfo)
      end
    end
  end
  if nil == next(self.DefaultPupilMoveInfos) then
    self.DefaultPupilMoveInfos = nil
  end
end

function CScenarioPlayer:StopDefaultPupilMoveLoops()
  local DefaultPupilMoveInfos = self.DefaultPupilMoveInfos or {}
  self.DefaultPupilMoveInfos = nil
  for SpeakerID, LoopInfo in pairs(DefaultPupilMoveInfos) do
    local Timer = self.DefaultPupilMoveSpeakerTimers[SpeakerID]
    if nil ~= Timer and self.ActivePupilMoveLoopTimers[SpeakerID] == Timer then
      self:CancelPupilMoveLoop(SpeakerID)
    end
    if nil ~= LoopInfo.LoopHandle then
      self:ReleaseCppObject(LoopInfo.LoopHandle)
      LoopInfo.LoopHandle = nil
    end
    self.DefaultPupilMoveSpeakerTimers[SpeakerID] = nil
  end
end

function CScenarioPlayer:ResetPupilMoveLoops()
  if self.PupilMoveAnimEndTimers then
    for Timer, LoopInfo in pairs(self.PupilMoveAnimEndTimers) do
      Timer:Reset()
      LoopInfo.bCancelled = true
      self.PupilMoveAnimEndTimers[Timer] = nil
    end
  end
  if self.PupilMoveNextTriggerTimers then
    for Timer, LoopInfo in pairs(self.PupilMoveNextTriggerTimers) do
      Timer:Reset()
      LoopInfo.bCancelled = true
      self.PupilMoveNextTriggerTimers[Timer] = nil
    end
  end
  if self.ActivePupilMoveLoopTimers then
    for SpeakerID, _ in pairs(self.ActivePupilMoveLoopTimers) do
      self.ActivePupilMoveLoopTimers[SpeakerID] = nil
    end
  end
end

function CScenarioPlayer:OnDelayPupilMoveTimerEnd(Timer, bTimerInterrupt)
  local DelayInfo = self.DelayPupilMoveTimers[Timer]
  self.DelayPupilMoveTimers[Timer] = nil
  if bTimerInterrupt or nil == DelayInfo then
    return
  end
  local Data = self:GetCppObject(DelayInfo.Handle)
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if nil ~= Data and nil ~= ScenarioPlayerManager then
    self:TriggerPupilMoveData(Data, DelayInfo.Infos, ScenarioPlayerManager)
  end
end

function CScenarioPlayer:OnPlayNormalNodeEmotion(NodeData)
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  local EmotionDelayHandles = NodeData.EmotionHandles
  if nil ~= EmotionDelayHandles then
    for DelayTime, Handle in pairs(EmotionDelayHandles) do
      local DelayTimeData = self:GetCppObject(Handle)
      if math.abs(DelayTime) < 0.001 then
        ScenarioPlayerManager:OnDoEmotion(self.ScenarioInstanceID, DelayTimeData)
      else
        local DelayTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent).New()
        DelayTimer:Bind(self, self.OnDelayEmotionTimerEnd, DelayTimer)
        DelayTimer:Start(false, DelayTime)
        self.DelayEmotionTimers[DelayTimer] = Handle
      end
    end
  end
end

function CScenarioPlayer:OnPlayNormalNodeEmotionAnimation(NodeData)
  local PlayEmotionHandles = NodeData.PlayEmotionHandles
  if nil ~= PlayEmotionHandles then
    local ScenarioPlayerManager = self:GetScenarioPlayerManager()
    for DelayTime, Handle in pairs(PlayEmotionHandles) do
      local DelayTimeData = self:GetCppObject(Handle)
      if math.abs(DelayTime) < 0.001 then
        ScenarioPlayerManager:OnPlayEmotionAnimation(self.ScenarioInstanceID, DelayTimeData)
      else
        local DelayTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent).New()
        DelayTimer:Bind(self, self.OnDelayEmotionAnimTimerEnd, DelayTimer)
        DelayTimer:Start(false, DelayTime)
        self.DelayEmotionAnimationTimers[DelayTimer] = Handle
      end
    end
  end
end

function CScenarioPlayer:OnNodeTimerEnd()
end

function CScenarioPlayer:OnCurrentNodeEnd(isOptionNode)
  self:OnEndBreath()
  CScenarioPlayer.Super.OnCurrentNodeEnd(self, isOptionNode)
end

function CScenarioPlayer:PlayNextNode()
  local CurrentNodeData = self.CurrentNode and self.NodeTable[self.CurrentNode]
  if self.bReopenStartPlayback and CurrentNodeData and CurrentNodeData.NodeDriveType == _SP.DataManager.DataEnumTypeConfig.NodeDriveType.ScenarioStart then
    self.bReopenStartPlayback = false
    for NodeID, NodeData in pairs(self.NodeTable) do
      if NodeData.bReopenStartNode == true then
        self:LogDetail(string.format("CScenarioPlayer: ScenarioInstanceID %d reopen playback, start from NodeID %d", self.ScenarioInstanceID, NodeID))
        self:PlayNode(NodeID)
        return
      end
    end
  end
  CScenarioPlayer.Super.PlayNextNode(self)
end

function CScenarioPlayer:PreExit(bForce)
  self:OnEndBreath()
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if ScenarioPlayerManager then
    ScenarioPlayerManager:SetScenarioEmotionEditTickEnabled(self.ScenarioInstanceID, true)
  end
  CScenarioPlayer.Super.PreExit(self, bForce)
end

function CScenarioPlayer:OnStartBreath(Timer)
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  local ScenarioConfig = _SP.DataManager.DBConfig.TableType.C_ScenarioConfig
  local BreathBlendTime = tonumber(_SP.DataManager:GetTablePairValue(ScenarioConfig, "BreathBlendTime")) or 0.3
  if ScenarioPlayerManager then
    ScenarioPlayerManager:OnStartBreath(self.ScenarioInstanceID, BreathBlendTime)
  end
end

function CScenarioPlayer:OnPlayNormalNodeEmotionAction(NodeData)
  local PlayEmotionActionHandles = NodeData.PlayEmotionActionHandles
  if nil ~= PlayEmotionActionHandles then
    local ScenarioPlayerManager = self:GetScenarioPlayerManager()
    for DelayTime, Handle in pairs(PlayEmotionActionHandles) do
      local DelayTimeData = self:GetCppObject(Handle)
      if math.abs(DelayTime) < 0.001 then
        ScenarioPlayerManager:OnPlayEmotionAction(self.ScenarioInstanceID, DelayTimeData)
      else
        local DelayTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent).New()
        DelayTimer:Bind(self, self.OnDelayEmotionActionTimerEnd, DelayTimer)
        DelayTimer:Start(false, DelayTime)
        self.DelayEmotionActionTimers[DelayTimer] = Handle
      end
    end
  end
  local PlayEmotionLoopWinkHandles = NodeData.PlayEmotionLoopWinkHandles
  if nil ~= PlayEmotionLoopWinkHandles then
    for DelayTime, HandleInfos in pairs(PlayEmotionLoopWinkHandles) do
      if math.abs(DelayTime) < 0.001 then
        for SpeakerID, HandleInfo in pairs(HandleInfos) do
          self:OnPlayEmotionLoopWink(self.ScenarioInstanceID, HandleInfo)
        end
      else
        local DelayTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent).New()
        DelayTimer:Bind(self, self.OnDelayEmotionLoopWinkTimerEnd, DelayTimer)
        DelayTimer:Start(false, DelayTime)
        self.DelayEmotionLoopWinkTimers[DelayTimer] = HandleInfos
      end
    end
  end
  local PlayEmotionLoopWinkCancel = NodeData.PlayEmotionLoopWinkCancel
  if nil ~= PlayEmotionLoopWinkCancel then
    for DelayTime, SpeakerIDs in pairs(PlayEmotionLoopWinkCancel) do
      if math.abs(DelayTime) < 0.001 then
        for _, SpeakerID in pairs(SpeakerIDs) do
          self.WinkActionTimers[SpeakerID] = nil
        end
      else
        local DelayTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent).New()
        DelayTimer:Bind(self, self.OnDelayEmotionLoopWinkCancelTimerEnd, SpeakerIDs)
        DelayTimer:Start(false, DelayTime)
        self.DelayEmotionLoopWinkTimers[DelayTimer] = true
      end
    end
  end
end

function CScenarioPlayer:OnPlayEmotionLoopWink(ScenarioInstanceID, HandleInfo)
  local EmotionLoopWinkData = self:GetCppObject(HandleInfo.Handle)
  if not EmotionLoopWinkData then
    self:LogDetail("OnPlayEmotionLoopWink EmotionLoopWinkData is nil", self.LogVerbosity.Warning)
    return
  end
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  ScenarioPlayerManager:OnPlayEmotionAction(self.ScenarioInstanceID, EmotionLoopWinkData)
  local DelayTime = HandleInfo.WinkIntervalTime
  local SpeakerID = HandleInfo.SpeakerID
  local Timer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent).New()
  Timer:Bind(self, self.OnPlayEmotionLoopWinkTimerEnd, ScenarioInstanceID, EmotionLoopWinkData)
  Timer:Start(true, DelayTime)
  self.WinkActionTimers[SpeakerID] = Timer
end

function CScenarioPlayer:OnPlayEmotionLoopWinkTimerEnd(ScenarioInstanceID, EmotionLoopWinkData)
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  ScenarioPlayerManager:OnPlayEmotionAction(ScenarioInstanceID, EmotionLoopWinkData)
end

function CScenarioPlayer:OnPlayPlotItem(NodeData)
  if NodeData.PlotItemHandles then
    for DelayTime, Handle in pairs(NodeData.PlotItemHandles) do
      if DelayTime > 0.001 then
        DelayTime = self:FormatDelayTime(DelayTime)
        local DelayTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent).New()
        DelayTimer:Bind(self, self.OnDelayPlayPlotItemTimerEnd, DelayTimer)
        DelayTimer:Start(false, DelayTime)
        self.DelayPlotItemTimers[DelayTimer] = Handle
      else
        self:GetScenarioPlayerManager():OnPlayPlotItem(self.ScenarioInstanceID, self:GetCppObject(Handle))
      end
    end
  end
end

function CScenarioPlayer:OnDelayPlayPlotItemTimerEnd(Timer, bTimerInterrupt)
  do
    local PlotItemData = self:GetCppObject(self.DelayPlotItemTimers[Timer])
    self.DelayPlotItemTimers[Timer] = nil
    if not PlotItemData then
      self:LogDetail("CScenarioPlayer:OnDelayPlayPlotItemTimerEnd PlotItemData is nil", self.LogVerbosity.Warning)
    else
      local ScenarioPlayerManager = self:GetScenarioPlayerManager()
      ScenarioPlayerManager:OnPlayPlotItem(self.ScenarioInstanceID, PlotItemData)
    end
  end
end

function CScenarioPlayer:OnPlayNormalNodeLookAt(NodeData)
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  local PlayLookAtCommonData = self:GetCppObject(NodeData.PlayLookAtCommonHandle)
  local PlayLookAtDelayHandles = NodeData.PlayLookAtHandles
  if nil ~= PlayLookAtCommonData and nil ~= PlayLookAtDelayHandles then
    for DelayTime, Handle in pairs(PlayLookAtDelayHandles) do
      local DelayTimeData = self:GetCppObject(Handle)
      if math.abs(DelayTime) < 0.001 then
        ScenarioPlayerManager:OnPlayLookAt(self.ScenarioInstanceID, PlayLookAtCommonData, DelayTimeData)
      else
        local DelayTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent).New()
        DelayTimer:Bind(self, self.OnDelayLookAtCurveTimerEnd, DelayTimer)
        DelayTimer:Start(false, DelayTime)
        local paramTable = self:GetParamTable()
        paramTable[1] = NodeData.PlayLookAtCommonHandle
        paramTable[2] = Handle
        self.DelayLookAtCurveTimers[DelayTimer] = paramTable
      end
    end
  end
end

function CScenarioPlayer:OnPlayNormalNodeEmotionEdit(NodeData)
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  local PlayEmotionEditDelayHandles = NodeData.PlayEmotionEditHandles
  if nil ~= ScenarioPlayerManager and nil ~= PlayEmotionEditDelayHandles then
    for DelayTime, Handle in pairs(PlayEmotionEditDelayHandles) do
      local DelayTimeData = self:GetCppObject(Handle)
      if math.abs(DelayTime) < 0.001 then
        ScenarioPlayerManager:OnPlayEmotionEdit(self.ScenarioInstanceID, DelayTimeData)
      else
        local DelayTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent).New()
        DelayTimer:Bind(self, self.OnDelayEmotionEditTimerEnd, DelayTimer)
        DelayTimer:Start(false, DelayTime)
        self.DelayEmotionEditTimers[DelayTimer] = Handle
      end
    end
  end
end

function CScenarioPlayer:OnPlayNormalNodeMIEffect(NodeData)
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if not ScenarioPlayerManager or not NodeData.PlayMIEffectHandles then
    return
  end
  for DelayTime, Handle in pairs(NodeData.PlayMIEffectHandles) do
    local Data = self:GetCppObject(Handle)
    if Data then
      if math.abs(DelayTime) < 0.001 then
        ScenarioPlayerManager:OnPlayMIEffect(self.ScenarioInstanceID, Data)
      else
        local DelayTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent).New()
        DelayTimer:Bind(self, self.OnDelayMIEffectTimerEnd, DelayTimer)
        DelayTimer:Start(false, DelayTime)
        self.DelayMIEffectTimers[DelayTimer] = Handle
      end
    end
  end
end

function CScenarioPlayer:GetCurLightType()
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if not ScenarioPlayerManager then
    return LightType.Dawn
  end
  local curTimePeriod = ScenarioPlayerManager:GetSkyTimePeriod(self.ScenarioInstanceID)
  local SkyTimePeriod = UE.ESkyTimePeriod
  if curTimePeriod == SkyTimePeriod.Noon then
    return LightType.Noon
  elseif curTimePeriod == SkyTimePeriod.Dusk or curTimePeriod == SkyTimePeriod.EveningGlow then
    return LightType.Dusk
  elseif curTimePeriod == SkyTimePeriod.Night or curTimePeriod == SkyTimePeriod.MidNight then
    return LightType.Night
  end
  return LightType.Dawn
end

function CScenarioPlayer:OnPlayNormalNodeLight(NodeData)
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  local curLightType = self:GetCurLightType()
  local LightHandle = NodeData.LightSpeakerHandles and NodeData.LightSpeakerHandles[curLightType]
  if nil ~= LightHandle then
    local LightData = self:GetCppObject(LightHandle)
    if ScenarioPlayerManager then
      ScenarioPlayerManager:LightSpeakers(self.ScenarioInstanceID, LightData)
    end
    self:LogDetail("CScenarioPlayer:OnPlayNormalNodeLight LightType is " .. tostring(curLightType))
  end
end

function CScenarioPlayer:GetNodePostProcessingFieldValues(NodeContent, FieldName)
  if not self.allLightPostProcessConfig then
    self.allLightPostProcessConfig = {}
    self.allLightPostProcessConfig[LightType.Dawn] = self.LightDawnPostProcessTable
    self.allLightPostProcessConfig[LightType.Noon] = self.LightNoonPostProcessTable
    self.allLightPostProcessConfig[LightType.Dusk] = self.LightDuskPostProcessTable
    self.allLightPostProcessConfig[LightType.Night] = self.LightNightPostProcessTable
  end
  local curLightType = self:GetCurLightType()
  local curLightPostProcessConfig = self.allLightPostProcessConfig[curLightType]
  self:LogDetail("CScenarioPlayer:GetNodePostProcessingFieldValues LightType is " .. tostring(curLightType))
  if not curLightPostProcessConfig then
    return NodeContent[FieldName]
  end
  local NodeID = NodeContent.ID
  local LightConfig = curLightPostProcessConfig[NodeID]
  if not LightConfig or not LightConfig[FieldName] then
    return NodeContent[FieldName]
  end
  local FieldValues = {}
  if NodeContent[FieldName] then
    for _, v in ipairs(NodeContent[FieldName]) do
      table.insert(FieldValues, v)
    end
  end
  for _, v in ipairs(LightConfig[FieldName]) do
    table.insert(FieldValues, v)
  end
  return FieldValues
end

function CScenarioPlayer:OnPlayNormalNodePostProcessing(NodeContent)
  local NodePostProcessingProfileNameIDs = self:GetNodePostProcessingFieldValues(NodeContent, "PostProcessingProfileNameIDs")
  local NodePostProcessingDelayTimes = self:GetNodePostProcessingFieldValues(NodeContent, "PostProcessingDelayTimes")
  local NodePostProcessingConfigIDs = self:GetNodePostProcessingFieldValues(NodeContent, "PostProcessingConfigIDs")
  local PostProcessingDelayTimes = self.ScenarioSys.GetTmpTable("PostProcessingDelayTimes")
  if NodePostProcessingProfileNameIDs then
    if not NodePostProcessingDelayTimes or 0 == #NodePostProcessingDelayTimes then
      for i = 1, #NodePostProcessingProfileNameIDs do
        PostProcessingDelayTimes[i] = 0
      end
    else
      PostProcessingDelayTimes = NodePostProcessingDelayTimes
    end
  end
  local NodeContentSpeedScale = self:GetNodeContentSpeedScale(NodeContent)
  local PostProcessingDelayTimeData = self.ScenarioSys.GetTmpTable("PostProcessingDelayTimeData")
  for i, DelayTime in ipairs(PostProcessingDelayTimes) do
    DelayTime = self:FormatDelayTime(DelayTime)
    PostProcessingDelayTimeData[DelayTime] = PostProcessingDelayTimeData[DelayTime] or {
      NodeContentID = NodeContent.ID,
      PostProcessingProfileNameIDs = _SP.BaseType.TArray.new(),
      PostProcessingConfigIDs = _SP.BaseType.TArray.new(),
      NodeContentSpeedScale = NodeContentSpeedScale
    }
    PostProcessingDelayTimeData[DelayTime].PostProcessingProfileNameIDs:Add(NodePostProcessingProfileNameIDs[i])
    if NodePostProcessingConfigIDs then
      PostProcessingDelayTimeData[DelayTime].PostProcessingConfigIDs:Add(NodePostProcessingConfigIDs[i])
    end
  end
  for DelayTime, DelayTimeData in pairs(PostProcessingDelayTimeData) do
    if math.abs(DelayTime) < 0.001 then
      self.ScenarioSys.PostProcessManager:RequestScenarioPostProcessingEffect(self.ScenarioInstanceID, DelayTimeData.PostProcessingProfileNameIDs, DelayTimeData.PostProcessingConfigIDs, DelayTimeData.NodeContentSpeedScale)
    else
      local DelayTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent).New()
      DelayTimer:Bind(self, self.OnDelayPostProcessingTimerEnd, DelayTimer)
      DelayTimer:Start(false, DelayTime)
      self.DelayPostProcessingTimers[DelayTimer] = DelayTimeData
    end
  end
end

function CScenarioPlayer:OnPlayNormalNodeCancelPostProcessing(NodeContent)
  local NodeCanceledPostProcessingProfileNameIDs = self:GetNodePostProcessingFieldValues(NodeContent, "CanceledPostProcessingProfileNameIDs")
  local NodeCanceledPostProcessingDelayTimes = self:GetNodePostProcessingFieldValues(NodeContent, "CanceledPostProcessingDelayTimes")
  local CanceledPostProcessingDelayTimes = self.ScenarioSys.GetTmpTable("CanceledPostProcessingDelayTimes")
  if NodeCanceledPostProcessingProfileNameIDs then
    if not NodeCanceledPostProcessingDelayTimes or 0 == #NodeCanceledPostProcessingDelayTimes then
      for i = 1, #NodeCanceledPostProcessingProfileNameIDs do
        CanceledPostProcessingDelayTimes[i] = 0
      end
    else
      CanceledPostProcessingDelayTimes = NodeCanceledPostProcessingDelayTimes
    end
  end
  local CanceledPostProcessingDelayTimeData = self.ScenarioSys.GetTmpTable("CanceledPostProcessingDelayTimeData")
  for i, DelayTime in ipairs(CanceledPostProcessingDelayTimes) do
    DelayTime = self:FormatDelayTime(DelayTime)
    CanceledPostProcessingDelayTimeData[DelayTime] = CanceledPostProcessingDelayTimeData[DelayTime] or {
      NodeContentID = NodeContent.ID,
      CanceledPostProcessingProfileNameIDs = _SP.BaseType.TArray.new()
    }
    CanceledPostProcessingDelayTimeData[DelayTime].CanceledPostProcessingProfileNameIDs:Add(NodeCanceledPostProcessingProfileNameIDs[i])
  end
  for DelayTime, DelayTimeData in pairs(CanceledPostProcessingDelayTimeData) do
    if math.abs(DelayTime) < 0.001 then
      self.ScenarioSys.PostProcessManager:CancelScenarioPostProcessingEffect(self.ScenarioInstanceID, DelayTimeData.CanceledPostProcessingProfileNameIDs)
    else
      local DelayTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent).New()
      DelayTimer:Bind(self, self.OnDelayCanceledPostProcessingTimerEnd, DelayTimer)
      DelayTimer:Start(false, DelayTime)
      self.DelayCanceledPostProcessingTimers[DelayTimer] = DelayTimeData
    end
  end
end

function CScenarioPlayer:OnPlayNormalNodeCameraPostProcessing(NodeContent)
  local CameraPostProcessingDelayTimes = self.ScenarioSys.GetTmpTable("CameraPostProcessingDelayTimes")
  if NodeContent.CameraPostProcessingConfigIDs then
    if not NodeContent.CameraPostProcessingDelayTimes or 0 == #NodeContent.CameraPostProcessingDelayTimes then
      for i = 1, #NodeContent.CameraPostProcessingConfigIDs do
        CameraPostProcessingDelayTimes[i] = 0
      end
    else
      CameraPostProcessingDelayTimes = NodeContent.CameraPostProcessingDelayTimes
    end
  end
  local CameraPostProcessingDelayTimeData = self.ScenarioSys.GetTmpTable("CameraPostProcessingDelayTimeData")
  for i, DelayTime in ipairs(CameraPostProcessingDelayTimes) do
    DelayTime = self:FormatDelayTime(DelayTime)
    CameraPostProcessingDelayTimeData[DelayTime] = CameraPostProcessingDelayTimeData[DelayTime] or {
      NodeContentID = NodeContent.ID,
      CameraPostProcessingConfigIDs = _SP.BaseType.TArray.new()
    }
    CameraPostProcessingDelayTimeData[DelayTime].CameraPostProcessingConfigIDs:Add(NodeContent.CameraPostProcessingConfigIDs[i])
  end
  for DelayTime, DelayTimeData in pairs(CameraPostProcessingDelayTimeData) do
    if math.abs(DelayTime) < 0.001 then
      for i = 1, #DelayTimeData.CameraPostProcessingConfigIDs do
        self.ScenarioSys.PostProcessManager:ActiveCameraPostProcessOffset(DelayTimeData.CameraPostProcessingConfigIDs[i])
      end
    else
      local DelayTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent).New()
      DelayTimer:Bind(self, self.OnDelayCameraPostProcessingTimerEnd, DelayTimer)
      DelayTimer:Start(false, DelayTime)
      self.DelayCameraPostProcessingTimers[DelayTimer] = DelayTimeData
    end
  end
end

function CScenarioPlayer:OnPlayNormalNodeCancelCameraPostProcessing(NodeContent)
  if NodeContent.bCancelCameraPostProcessing then
    local CancelCameraPostProcessingDelayTime = 0
    if NodeContent.CancelCameraPostProcessingDelayTime then
      CancelCameraPostProcessingDelayTime = NodeContent.CancelCameraPostProcessingDelayTime
    end
    if math.abs(CancelCameraPostProcessingDelayTime) < 0.001 then
      _SP.CameraSystem:DeactivatePostProcessOffset()
    else
      local DelayTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent).New()
      DelayTimer:Bind(self, self.OnDelayCancelCameraPostProcessingTimerEnd, DelayTimer)
      DelayTimer:Start(false, CancelCameraPostProcessingDelayTime)
      self.DelayCancelCameraPostProcessingTimers[DelayTimer] = true
    end
  end
end

function CScenarioPlayer:OnPlayNormalNodeCameraShake(NodeContent)
  local CameraShakeDelayTimes = self.ScenarioSys.GetTmpTable("CameraShakeDelayTimes")
  if NodeContent.CameraShakeIDs then
    if not NodeContent.EnableCameraShakeDelayTimes or 0 == #NodeContent.EnableCameraShakeDelayTimes then
      for i = 1, #NodeContent.CameraShakeIDs do
        CameraShakeDelayTimes[i] = 0
      end
    else
      CameraShakeDelayTimes = NodeContent.EnableCameraShakeDelayTimes
    end
  end
  local CameraShakeDelayTimeData = self.ScenarioSys.GetTmpTable("CameraShakeDelayTimeData")
  for i, DelayTime in ipairs(CameraShakeDelayTimes) do
    DelayTime = self:FormatDelayTime(DelayTime)
    local CameraShakeData = self:GetParamTable()
    CameraShakeData.CameraShakeID = NodeContent.CameraShakeIDs[i] or 0
    CameraShakeData.CameraShakePlayRate = NodeContent.CameraShakePlayRates[i] or 0
    CameraShakeData.OverrideCameraShakeScale = NodeContent.OverrideCameraShakeScales[i] or 0
    CameraShakeData.CameraShakePlayTime = NodeContent.CameraShakePlayTimes[i] or 0
    CameraShakeData.DelayTime = DelayTime
    CameraShakeDelayTimeData[DelayTime] = CameraShakeData
  end
  for DelayTime, CameraShakeData in pairs(CameraShakeDelayTimeData) do
    if math.abs(DelayTime) < 0.001 then
      self:ActiveCameraShake(CameraShakeData)
    else
      local DelayTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent).New()
      DelayTimer:Bind(self, self.OnDelayCameraShakeTimerEnd, DelayTimer)
      DelayTimer:Start(false, DelayTime)
      self.DelayCameraShakeTimers[DelayTimer] = CameraShakeData
    end
  end
end

function CScenarioPlayer:OnDelayCameraShakeTimerEnd(Timer, bTimerInterrupt)
  local CameraShakeData = self.DelayCameraShakeTimers[Timer]
  if not CameraShakeData then
    return
  end
  if not bTimerInterrupt then
    self:ActiveCameraShake(CameraShakeData)
  end
  self:RecycleParamTable(CameraShakeData)
  self.DelayCameraShakeTimers[Timer] = nil
end

function CScenarioPlayer:OnPlayNormalNodeDisableCameraShake(NodeContent)
  if NodeContent.DisableCameraShakeDelayTimes then
    for i, DelayTime in ipairs(NodeContent.DisableCameraShakeDelayTimes) do
      DelayTime = self:FormatDelayTime(DelayTime)
      if math.abs(DelayTime) < 0.001 then
        self:DisableCameraShake()
      else
        local DelayTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent).New()
        DelayTimer:Bind(self, self.OnDelayDisableCameraShakeTimerEnd, DelayTimer)
        DelayTimer:Start(false, DelayTime)
        self.DelayDisableCameraShakeTimers[DelayTimer] = true
      end
    end
  end
end

function CScenarioPlayer:OnDelayDisableCameraShakeTimerEnd(Timer, bTimerInterrupt)
  self.DelayDisableCameraShakeTimers[Timer] = nil
  self:DisableCameraShake()
end

function CScenarioPlayer:ActiveCameraShake(CameraShakeData)
  local ScenarioMgr = self:GetScenarioPlayerManager()
  ScenarioMgr:ActiveCameraShake(self.ScenarioInstanceID, CameraShakeData.CameraShakeID, CameraShakeData.CameraShakePlayRate, CameraShakeData.OverrideCameraShakeScale, CameraShakeData.CameraShakePlayTime)
end

function CScenarioPlayer:DisableCameraShake()
  local ScenarioMgr = self:GetScenarioPlayerManager()
  ScenarioMgr:DisableCameraShake(self.ScenarioInstanceID)
end

function CScenarioPlayer:OnPlayNormalNodeCameraPOV(NodeContent)
  local CameraPOVDelayTimes = self.ScenarioSys.GetTmpTable("CameraPOVDelayTimes")
  if NodeContent.CameraPOVYawLimitRange then
    if not NodeContent.EnableCameraPOVDelayTimes or 0 == #NodeContent.EnableCameraPOVDelayTimes then
      for i = 1, #NodeContent.CameraPOVYawLimitRange do
        CameraPOVDelayTimes[i] = 0
      end
    else
      CameraPOVDelayTimes = NodeContent.EnableCameraPOVDelayTimes
    end
  end
  local DefaultRange = _SP.BaseType.FVector2D:new(-30, 30)
  local CameraPOVDelayTimeData = self.ScenarioSys.GetTmpTable("CameraPOVDelayTimeData")
  for i, DelayTime in ipairs(CameraPOVDelayTimes) do
    DelayTime = self:FormatDelayTime(DelayTime)
    local CameraPOVData = self:GetParamTable()
    CameraPOVData.CameraPOVType = NodeContent.CameraPOVType and NodeContent.CameraPOVType[i] or ScenarioCameraPOVType.Default
    CameraPOVData.bEnableCameraZoomFOV = NodeContent.bEnableCameraZoomFOV and NodeContent.bEnableCameraZoomFOV[i] or false
    CameraPOVData.CameraPOVSpeakerID = NodeContent.CameraPOVSpeakerID and NodeContent.CameraPOVSpeakerID[i] or 0
    CameraPOVData.CameraPOVYawLimitRange = _SP.TypeConversion.toUEVector2D(NodeContent.CameraPOVYawLimitRange[i] or DefaultRange)
    CameraPOVData.CameraPOVPitchLimitRange = _SP.TypeConversion.toUEVector2D(NodeContent.CameraPOVPitchLimitRange[i] or DefaultRange)
    CameraPOVData.DelayTime = DelayTime
    CameraPOVDelayTimeData[DelayTime] = CameraPOVData
  end
  for DelayTime, CameraPOVData in pairs(CameraPOVDelayTimeData) do
    if math.abs(DelayTime) < 0.001 then
      self:ActiveCameraPOV(CameraPOVData)
    else
      local DelayTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent).New()
      DelayTimer:Bind(self, self.OnDelayCameraPOVTimerEnd, DelayTimer)
      DelayTimer:Start(false, DelayTime)
      self.DelayCameraPOVTimers[DelayTimer] = CameraPOVData
    end
  end
end

function CScenarioPlayer:OnDelayCameraPOVTimerEnd(Timer, bTimerInterrupt)
  local CameraPOVData = self.DelayCameraPOVTimers[Timer]
  if not CameraPOVData then
    return
  end
  self:ActiveCameraPOV(CameraPOVData)
  self:RecycleParamTable(CameraPOVData)
  self.DelayCameraPOVTimers[Timer] = nil
end

function CScenarioPlayer:OnPlayNormalNodeDisableCameraPOV(NodeContent)
  if NodeContent.DisableCameraPOVDelayTimes then
    for i, DelayTime in ipairs(NodeContent.DisableCameraPOVDelayTimes) do
      DelayTime = self:FormatDelayTime(DelayTime)
      if math.abs(DelayTime) < 0.001 then
        self:DisableCameraPOV()
      else
        local DelayTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent).New()
        DelayTimer:Bind(self, self.OnDelayDisableCameraPOVTimerEnd, DelayTimer)
        DelayTimer:Start(false, DelayTime)
        self.DelayDisableCameraPOVTimers[DelayTimer] = true
      end
    end
  end
end

function CScenarioPlayer:OnDelayDisableCameraPOVTimerEnd(Timer, bTimerInterrupt)
  self.DelayDisableCameraPOVTimers[Timer] = nil
  self:DisableCameraPOV(true == bTimerInterrupt)
end

function CScenarioPlayer:ActiveCameraPOV(CameraPOVData)
  self.CurCameraPOVType = CameraPOVData.CameraPOVType
  if CameraPOVData.CameraPOVType == ScenarioCameraPOVType.Default then
    if self.ScenarioUISys then
      self.ScenarioUISys:UpdateMouseCursorState("CameraPOV", true, false)
    end
    local YawLookMoveSensitivity = self:GetScenarioConfigValue("CameraPOV_YawLookMoveSensitivity", 0.5)
    local PitchLookMoveSensitivity = self:GetScenarioConfigValue("CameraPOV_PitchLookMoveSensitivity", 0.5)
    local LookInterpSpeed = self:GetScenarioConfigValue("CameraPOV_LookInterpSpeed1", 0)
    local LookResetTimer = self:GetScenarioConfigValue("CameraPOV_LookResetTimer", 2)
    local ResetTime = self:GetScenarioConfigValue("CameraPOV_ResetTime", 1)
    local BlendOutTime = self:GetScenarioConfigValue("CameraPOV_BlendOutTime", 1)
    local ScenarioMgr = self:GetScenarioPlayerManager()
    ScenarioMgr:EnableScenarioModifyPOV(self.ScenarioInstanceID, CameraPOVData.CameraPOVSpeakerID, CameraPOVData.CameraPOVYawLimitRange, CameraPOVData.CameraPOVPitchLimitRange, YawLookMoveSensitivity, PitchLookMoveSensitivity, LookInterpSpeed, LookResetTimer, ResetTime, BlendOutTime)
  elseif CameraPOVData.CameraPOVType == ScenarioCameraPOVType.UIInput then
    local CurrentNodeContent = self.NodeContentTable[self.NodeTable[self.CurrentNode].NodeContent]
    local CameraUIInputBlend = false
    if CurrentNodeContent then
      local raw = CurrentNodeContent.bCameraUIInputBlend
      if raw and nil ~= raw[1] then
        CameraUIInputBlend = true == raw[1]
      end
    end
    if self.ScenarioUISys then
      local Context = {
        Player = self,
        bEnableCameraZoomFOV = CameraPOVData.bEnableCameraZoomFOV,
        CameraPOVYawLimitRange = CameraPOVData.CameraPOVYawLimitRange,
        CameraPOVPitchLimitRange = CameraPOVData.CameraPOVPitchLimitRange,
        FOV_Sensitivity = self:GetScenarioConfigValue("CameraPOV_FOV_Sensitivity", 1),
        FOV_MinFov = self:GetScenarioConfigValue("CameraPOV_FOV_MinFov", -30),
        Hover_MoveDelta = self:GetScenarioConfigValue("CameraPOV_Hover_MoveDelta", 0.005),
        Rot_FollowSpeed = self:GetScenarioConfigValue("CameraPOV_Rot_FollowSpeed", 2),
        Camera_UIInputBlend = CameraUIInputBlend
      }
      self.ScenarioUISys:EnableDrag(self.ScenarioType, DragStrategyRegistry.DragStrategyEnum.C_POV_UIInput_Camera, Context)
    end
  end
end

function CScenarioPlayer:GetScenarioConfigValue(ConfigKey, DefaultValue)
  local Result = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ScenarioConfig, ConfigKey)
  if nil ~= Result then
    Result = tonumber(Result)
  else
    Result = DefaultValue
  end
  return Result
end

function CScenarioPlayer:DisableCameraPOV(bImmediate)
  self.CurCameraPOVType = self.CurCameraPOVType or ScenarioCameraPOVType.Default
  if self.CurCameraPOVType == ScenarioCameraPOVType.Default then
    if self.ScenarioUISys then
      self.ScenarioUISys:UpdateMouseCursorState("CameraPOV", false, true)
    end
    local ScenarioMgr = self:GetScenarioPlayerManager()
    if ScenarioMgr then
      ScenarioMgr:DisableScenarioModifyPOV(self.ScenarioInstanceID, true == bImmediate)
    end
  elseif self.CurCameraPOVType == ScenarioCameraPOVType.UIInput and self.ScenarioUISys then
    self.ScenarioUISys:DisableDrag()
  end
end

function CScenarioPlayer:OnResetPhysics(NodeContent, NodeData)
  if NodeData.PhysicsHandles then
    for DelayTime, Handle in pairs(NodeData.PhysicsHandles) do
      if DelayTime > 0.001 then
        DelayTime = self:FormatDelayTime(DelayTime)
        local DelayTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent).New()
        DelayTimer:Bind(self, self.OnDelayResetPhysicsTimerEnd, DelayTimer)
        DelayTimer:Start(false, DelayTime)
        self.DelayResetPhysicsTimers[DelayTimer] = Handle
      else
        self:GetScenarioPlayerManager():ResetPhysics(self.ScenarioInstanceID, self:GetCppObject(Handle))
      end
    end
  end
end

function CScenarioPlayer:OnPlayNiagara(NodeContent, NodeData)
  if NodeData.NiagaraHandles then
    for DelayTime, Handle in pairs(NodeData.NiagaraHandles) do
      if DelayTime > 0.001 then
        DelayTime = self:FormatDelayTime(DelayTime)
        local DelayTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent).New()
        DelayTimer:Bind(self, self.OnDelayPlayNiagaraTimerEnd, DelayTimer)
        DelayTimer:Start(false, DelayTime)
        self.DelayNiagaraTimers[DelayTimer] = Handle
      else
        local NiagaraData = self:GetCppObject(Handle)
        self:GetScenarioPlayerManager():OnPlayNiagara(self.ScenarioInstanceID, NiagaraData)
        self:ApplyAttachedNiagaraRate(NiagaraData)
      end
    end
  end
end

function CScenarioPlayer:ApplyAttachedNiagaraRate(PlayNiagaraData)
  if not PlayNiagaraData then
    return
  end
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  local NiagaraSystem = ScenarioPlayerManager and ScenarioPlayerManager.NiagaraSystem
  local InstanceDataMap = NiagaraSystem and NiagaraSystem.InstanceDataMap
  local InstanceData = InstanceDataMap and InstanceDataMap:FindRef(self.ScenarioInstanceID)
  if not InstanceData then
    return
  end
  local EnableNiagaraHandles = PlayNiagaraData.EnableNiagaraHandles
  local NiagaraAttachSpeakerIDs = PlayNiagaraData.NiagaraAttachSpeakerIDs
  local NiagaraRates = PlayNiagaraData.NiagaraRate
  local NiagaraDataMap = InstanceData.NiagaraData
  if not (EnableNiagaraHandles and NiagaraAttachSpeakerIDs and NiagaraRates) or not NiagaraDataMap then
    return
  end
  local SpeakerIDCount = NiagaraAttachSpeakerIDs:Num()
  local RateCount = NiagaraRates:Num()
  for i = 1, EnableNiagaraHandles:Num() do
    local SpeakerID = i <= SpeakerIDCount and NiagaraAttachSpeakerIDs:Get(i) or -1
    local Handle = EnableNiagaraHandles:Get(i)
    if SpeakerID > 0 and Handle > 0 then
      local NiagaraData = NiagaraDataMap:FindRef(Handle)
      local NiagaraComponent = NiagaraData and NiagaraData.NiagaraComponent
      if NiagaraComponent then
        local Rate = i <= RateCount and NiagaraRates:Get(i) or 1
        NiagaraComponent:SetCustomTimeDilation(Rate)
      end
    end
  end
end

function CScenarioPlayer:UnloadNodeSequence(SequenceID)
  if not (self.SequenceManager and SequenceID) or SequenceID <= 0 then
    return
  end
  if self.NodeSequenceUnloadedIDs[SequenceID] then
    return
  end
  self.NodeSequenceStartedIDs[SequenceID] = nil
  if self.SequenceManager:IsSequencePlaying(SequenceID) then
    self.SequenceManager:StopSPSequence(SequenceID)
  end
  if self.SequenceManager:HasSPSequenceLoaded(SequenceID) or self.SequenceManager:IsSPSequenceLoading(SequenceID) then
    self.SequenceManager:UnLoadSPSequence(SequenceID)
  end
  self.NodeSequenceLoadedIDs[SequenceID] = nil
  self.NodeSequenceUnloadedIDs[SequenceID] = true
end

function CScenarioPlayer:PlayNodeSequence(SequenceEvent)
  if not self.SequenceManager or not SequenceEvent then
    return
  end
  local SequenceID = SequenceEvent.SequenceID
  if self.NodeSequenceStartedIDs[SequenceID] then
    return
  end
  if not self.SequenceManager:HasSPSequenceLoaded(SequenceID) then
    self:LogDetail(string.format("CScenarioPlayer:PlayNodeSequence skipped unloaded SequenceID: %s", tostring(SequenceID)), self.LogVerbosity.Warning, true)
    return
  end
  local UESequenceManager = self.SequenceManager:GetUESPSequenceManager()
  if UESequenceManager and UESequenceManager:IsSequencePlaying(SequenceID) then
    self:LogDetail(string.format("CScenarioPlayer:PlayNodeSequence skipped SequenceID already playing outside this node: %s", tostring(SequenceID)), self.LogVerbosity.Warning, true)
    return
  end
  self.SequenceManager:PlaySPSequence(SequenceID, SequenceEvent.Position, SequenceEvent.Rotation)
  if not UESequenceManager or UESequenceManager:IsSequencePlaying(SequenceID) then
    self.NodeSequenceStartedIDs[SequenceID] = true
  else
    self:LogDetail(string.format("CScenarioPlayer:PlayNodeSequence failed to start SequenceID: %s", tostring(SequenceID)), self.LogVerbosity.Warning, true)
  end
end

function CScenarioPlayer:OnNodeSequenceStopped(SequenceID)
  self.NodeSequenceStartedIDs[SequenceID] = nil
end

function CScenarioPlayer:OnDelayPlayNodeSequenceTimerEnd(Timer, bTimerInterrupt)
  local SequenceEvent = self.DelayNodeSequenceTimers[Timer]
  self.DelayNodeSequenceTimers[Timer] = nil
  if bTimerInterrupt then
    return
  end
  self:PlayNodeSequence(SequenceEvent)
end

function CScenarioPlayer:OnDelayUnloadNodeSequenceTimerEnd(Timer, bTimerInterrupt)
  local UnloadEvent = self.DelayNodeSequenceUnloadTimers[Timer]
  self.DelayNodeSequenceUnloadTimers[Timer] = nil
  if bTimerInterrupt or not UnloadEvent then
    return
  end
  self:UnloadNodeSequence(UnloadEvent.SequenceID)
end

function CScenarioPlayer:OnPlayNodeSequenceUnloads(NodeData)
  if not NodeData.SequenceUnloadEvents then
    return
  end
  for _, UnloadEvent in ipairs(NodeData.SequenceUnloadEvents) do
    if UnloadEvent.DelayTime > 0 then
      local DelayTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent).New()
      DelayTimer:Bind(self, self.OnDelayUnloadNodeSequenceTimerEnd, DelayTimer)
      DelayTimer:Start(false, UnloadEvent.DelayTime)
      self.DelayNodeSequenceUnloadTimers[DelayTimer] = UnloadEvent
    else
      self:UnloadNodeSequence(UnloadEvent.SequenceID)
    end
  end
end

function CScenarioPlayer:OnPlayNodeSequence(NodeData)
  if not NodeData.SequenceEvents then
    return
  end
  for _, SequenceEvent in ipairs(NodeData.SequenceEvents) do
    if SequenceEvent.DelayTime > 0 then
      local DelayTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent).New()
      DelayTimer:Bind(self, self.OnDelayPlayNodeSequenceTimerEnd, DelayTimer)
      DelayTimer:Start(false, SequenceEvent.DelayTime)
      self.DelayNodeSequenceTimers[DelayTimer] = SequenceEvent
    else
      self:PlayNodeSequence(SequenceEvent)
    end
  end
end

function CScenarioPlayer:StopCurrentNodeSequenceUnloads()
  local DelayNodeSequenceUnloadTimers = self.DelayNodeSequenceUnloadTimers
  if not DelayNodeSequenceUnloadTimers then
    return
  end
  local TimersToStop = {}
  for Timer, _ in pairs(DelayNodeSequenceUnloadTimers) do
    table.insert(TimersToStop, Timer)
  end
  for _, Timer in ipairs(TimersToStop) do
    Timer:Reset()
    Timer:UnBind()
    DelayNodeSequenceUnloadTimers[Timer] = nil
  end
end

function CScenarioPlayer:StopCurrentNodeSequences()
  self:StopCurrentNodeSequenceUnloads()
  local DelayNodeSequenceTimers = self.DelayNodeSequenceTimers
  if DelayNodeSequenceTimers then
    local TimersToStop = {}
    for Timer, _ in pairs(DelayNodeSequenceTimers) do
      table.insert(TimersToStop, Timer)
    end
    for _, Timer in ipairs(TimersToStop) do
      Timer:Reset()
      Timer:UnBind()
      DelayNodeSequenceTimers[Timer] = nil
    end
  end
  local NodeSequenceStartedIDs = self.NodeSequenceStartedIDs
  if NodeSequenceStartedIDs then
    local SequenceIDsToStop = {}
    for SequenceID, _ in pairs(NodeSequenceStartedIDs) do
      table.insert(SequenceIDsToStop, SequenceID)
    end
    if self.SequenceManager then
      for _, SequenceID in ipairs(SequenceIDsToStop) do
        self.SequenceManager:StopSPSequence(SequenceID)
      end
    end
    for _, SequenceID in ipairs(SequenceIDsToStop) do
      NodeSequenceStartedIDs[SequenceID] = nil
    end
  end
end

function CScenarioPlayer:OnPlayNormalNodeHandleTOD(NodeContent)
  local TODModule = _SP.ModuleManager.CurrentModule.SubModules.TODModule
  if nil == TODModule then
    _SP.UIManager:ShowErrorPanel(string.format("TODModule == nil\239\188\140%s", self.ScenarioInstanceID), "")
    return
  end
  if nil == NodeContent.TODPresetID or NodeContent.TODPresetID <= 0 then
    return
  end
  TODModule:SetTODByPreset(NodeContent.TODPresetID)
  self:OnSetTODByPreset(TODModule.SubSystems.TODSystem.TODPresetID)
  self:OnWaitProbeGIUpdate(true)
end

function CScenarioPlayer:OnEndBreath()
  if self.BreathTimer then
    self.BreathTimer:Reset()
    self.BreathTimer:UnBind()
    self.BreathTimer = nil
  end
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if ScenarioPlayerManager then
    ScenarioPlayerManager:OnEndBreath(self.ScenarioInstanceID)
  end
end

function CScenarioPlayer:OnDelayStartBreath(NodeContent)
  local ScenarioConfig = _SP.DataManager.DBConfig.TableType.C_ScenarioConfig
  local DelayBlendInBreath = tonumber(_SP.DataManager:GetTablePairValue(ScenarioConfig, "DelayBlendInBreath")) or 0.15
  local NodeContentTime = NodeContent and self:GetNodeContentTime(NodeContent) or 0
  self.BreathTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent).New()
  self.BreathTimer:Bind(self, self.OnStartBreath, self.BreathTimer)
  self.BreathTimer:Start(false, NodeContentTime - DelayBlendInBreath)
end

function CScenarioPlayer:OnPlayNormalNode(NodeContent, DisableTimer)
  self.bPlayingNewNode = true
  self:TryShowOneLine(NodeContent)
  self:PlayAudio(NodeContent)
  _SP.Logger.Log("CScenarioPlayer:OnPlayNormalNode: NodeID=" .. tostring(NodeContent.ID) .. ", NodeDriveType=" .. tostring(self.NodeTable[self.CurrentNode].NodeDriveType), self.LogVerbosity.Log)
  self:OnInterruptAnim(NodeContent)
  local NodeData = self:GetNodeContentData(NodeContent)
  self:OnPlayNormalNodeCamera(NodeData)
  self:OnPlayNormalNodeMouth(NodeContent)
  self:OnPlayNormalNodeShift(NodeData)
  self:OnPlayNormalNodeAnimation(NodeData)
  self:OnPlayStartBreath(NodeData, NodeContent)
  self:OnPlayNormalNodePupilMove(NodeData)
  self:OnPlayNormalNodeEmotion(NodeData)
  self:OnPlayNormalNodeEmotionAnimation(NodeData)
  self:OnPlayNormalNodeEmotionAction(NodeData)
  self:OnPlayPlotItem(NodeData)
  self:OnPlayNormalNodeLookAt(NodeData)
  self:OnPlayNormalNodeEmotionEdit(NodeData)
  self:OnPlayNormalNodeMIEffect(NodeData)
  self:OnPlayNormalNodeHandleTOD(NodeContent)
  self:OnPlayNormalNodePostProcessing(NodeContent)
  self:OnPlayNormalNodeCancelPostProcessing(NodeContent)
  self:OnPlayNormalNodeCameraPostProcessing(NodeContent)
  self:OnPlayNormalNodeCancelCameraPostProcessing(NodeContent)
  self:OnPlayNormalNodeCameraShake(NodeContent)
  self:OnPlayNormalNodeDisableCameraShake(NodeContent)
  self:OnPlayNormalNodeCameraPOV(NodeContent)
  self:OnPlayNormalNodeDisableCameraPOV(NodeContent)
  self:OnResetPhysics(NodeContent, NodeData)
  self:OnPlayNiagara(NodeContent, NodeData)
  self:OnPlayNodeSequence(NodeData)
  self:OnPlayNodeSequenceUnloads(NodeData)
  self:OnPlayNormalNodeLight(NodeData)
end

function CScenarioPlayer:OnPlayStartBreath(NodeData, NodeContent)
  local bNeedStartBreath = false
  local AnimActionHandle = NodeData.AnimActionHandles
  if nil ~= AnimActionHandle then
    local ScenarioPlayerManager = self:GetScenarioPlayerManager()
    for DelayTime, Handle in pairs(AnimActionHandle) do
      local DelayTimeData = self:GetCppObject(Handle)
      if DelayTimeData.AnimActionOnLastNodeContentTime:Num() > 0 then
        bNeedStartBreath = true
        break
      end
    end
  end
  local BodyAnimationHandles = NodeData.BodyAnimationHandles
  if nil ~= BodyAnimationHandles then
    for DelayTime, Handle in pairs(BodyAnimationHandles) do
      local DelayTimeData = self:GetCppObject(Handle)
      if DelayTimeData.BodyAnimOnLastNodeContentTime:Num() > 0 then
        bNeedStartBreath = true
        break
      end
    end
  end
  if bNeedStartBreath then
    self:OnDelayStartBreath(NodeContent)
  end
end

function CScenarioPlayer:IsProbeGIScrollingUpdateScenario()
  return ProbeGIScrollingUpdateScenarioInstanceIDs[self.ScenarioInstanceID] == true
end

function CScenarioPlayer:GetFirstOrbitalCameraID(nodeId)
  local CurNodeID = nodeId
  local VisitedNodeIDs = {}
  while CurNodeID do
    if VisitedNodeIDs[CurNodeID] then
      return nil
    end
    VisitedNodeIDs[CurNodeID] = true
    local NodeTable = self.NodeTable and self.NodeTable[CurNodeID]
    local NodeContent = NodeTable and self.NodeContentTable and self.NodeContentTable[NodeTable.NodeContent]
    if NodeContent and NodeContent.CameraCurveIDs and #NodeContent.CameraCurveIDs > 0 then
      local DelayTimes = NodeContent.CameraCurveDelayTimes
      local CurveCount = DelayTimes and #DelayTimes or 0
      if 0 == CurveCount then
        local OrbitalCameraID = NodeContent.CameraCurveIDs[1]
        if OrbitalCameraID and OrbitalCameraID > 0 then
          return OrbitalCameraID
        end
      else
        local FirstOrbitalCameraID, FirstDelayTime
        for i = 1, CurveCount do
          local OrbitalCameraID = NodeContent.CameraCurveIDs[i]
          if OrbitalCameraID and OrbitalCameraID > 0 then
            local DelayTime = self:FormatDelayTime(DelayTimes[i] or 0)
            if not FirstDelayTime or FirstDelayTime > DelayTime then
              FirstDelayTime = DelayTime
              FirstOrbitalCameraID = OrbitalCameraID
            end
          end
        end
        if FirstOrbitalCameraID then
          return FirstOrbitalCameraID
        end
      end
    end
    CurNodeID = NodeTable and NodeTable.NextNodes and NodeTable.NextNodes[1]
  end
  return nil
end

function CScenarioPlayer:FinalizePendingProbeGIScrollingUpdate(nodeId)
  local RequestId = self.ProbeGIScrollingUpdateRequestId
  if not RequestId or 0 == RequestId then
    return false
  end
  self.ProbeGIScrollingUpdateRequestId = nil
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if not ScenarioPlayerManager or not ScenarioPlayerManager:FinalizeProbeGIScrollingUpdate(RequestId) then
    self:LogDetail("CScenarioPlayer:FinalizePendingProbeGIScrollingUpdate failed, node:" .. tostring(nodeId) .. " request:" .. tostring(RequestId), self.LogVerbosity.Log)
    return false
  end
  return true
end

function CScenarioPlayer:TryRequestProbeGIScrollingUpdateForOrbitalCamera(OrbitalCameraID)
  if not OrbitalCameraID or not self:IsProbeGIScrollingUpdateScenario() then
    return
  end
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if not ScenarioPlayerManager then
    return
  end
  if self.ProbeGIScrollingUpdateRequestId then
    self:FinalizePendingProbeGIScrollingUpdate(self.CurrentNode)
  end
  if not self.ClapperPos or not self.ClapperRot then
    self:LogDetail("CScenarioPlayer:TryRequestProbeGIScrollingUpdateForOrbitalCamera ClapperPos/ClapperRot is nil", self.LogVerbosity.Log)
    return
  end
  local ClapperTransform = _SP.TypeConversion.NewTransform(self.ClapperPos, self.ClapperRot)
  local WorldPosition = ScenarioPlayerManager:GetCameraLocation(ClapperTransform, self.ScenarioInstanceID, OrbitalCameraID, 0)
  if not WorldPosition or 0 == WorldPosition.X and 0 == WorldPosition.Y and 0 == WorldPosition.Z or WorldPosition.X == self.ClapperPos.X and WorldPosition.Y == self.ClapperPos.Y and WorldPosition.Z == self.ClapperPos.Z then
    return
  end
  local bQueued, RequestId = ScenarioPlayerManager:RequestProbeGIScrollingUpdateOnce(WorldPosition)
  if bQueued and RequestId and 0 ~= RequestId then
    self.ProbeGIScrollingUpdateRequestId = RequestId
    self:LogDetail(string.format("CScenarioPlayer:TryRequestProbeGIScrollingUpdateForOrbitalCamera success, orbitalCameraID:%s, instance:%s, request:%s, position:%s", tostring(OrbitalCameraID), tostring(self.ScenarioInstanceID), tostring(RequestId), tostring(WorldPosition)), self.LogVerbosity.Log)
  else
    self:LogDetail(string.format("CScenarioPlayer:TryRequestProbeGIScrollingUpdateForOrbitalCamera failed, orbitalCameraID:%s, position:%s", tostring(OrbitalCameraID), tostring(WorldPosition)), self.LogVerbosity.Log)
  end
end

function CScenarioPlayer:OnProbeGICameraCurveStart(CameraData, NodeID)
  if not self:IsProbeGIScrollingUpdateScenario() then
    self.bProbeGIDeferNextCameraCurveStart = false
    self.PendingProbeGICameraCurveStartArgs = nil
    return
  end
  if not CameraData then
    return
  end
  if self.bProbeGIDeferNextCameraCurveStart then
    self.bProbeGIDeferNextCameraCurveStart = false
    self.PendingProbeGICameraCurveStartArgs = {
      CameraData = CameraData,
      NodeID = self.CurrentNode
    }
    return
  end
  self.PendingProbeGICameraCurveStartArgs = nil
  NodeID = NodeID or self.CurrentNode
  self:FinalizePendingProbeGIScrollingUpdate(NodeID)
  local NextOrbitalCameraID = CameraData.NextOrbitalCameraID
  if not NextOrbitalCameraID then
    local NodeTable = self.NodeTable and self.NodeTable[NodeID]
    local NextNodeID = NodeTable and NodeTable.NextNodes and NodeTable.NextNodes[1]
    NextOrbitalCameraID = self:GetFirstOrbitalCameraID(NextNodeID)
  end
  self:TryRequestProbeGIScrollingUpdateForOrbitalCamera(NextOrbitalCameraID)
end

function CScenarioPlayer:PlayNode(nodeId)
  if self:IsVariableBranchControlNode(nodeId) then
    local ResolvedNodeId = self:ResolveVariableBranchNode(nodeId, true)
    if not ResolvedNodeId or ResolvedNodeId == nodeId then
      self:LogDetail("CScenarioPlayer:PlayNode variable branch has no matched target, node:" .. tostring(nodeId), self.LogVerbosity.Warning, true)
      return
    end
    nodeId = ResolvedNodeId
  end
  local NodeData = self.NodeTable and self.NodeTable[nodeId]
  if NodeData and NodeData.NodeContentType ~= _SP.DataManager.DataEnumTypeConfig.NodeContentType.PlayerChoose then
    self:StopDefaultPupilMoveLoops()
  end
  self:CheckSectionStreamingSource(nodeId, true)
  self:CheckNodeStreamingSource(nodeId)
  CScenarioPlayer.Super.PlayNode(self, nodeId)
  self:CheckSkipState()
  self:CheckHideSkipState()
end

function CScenarioPlayer:CheckSkipState()
  if not (not self.bForbidSkip and self.bExistJumpNode) or self.Status ~= self.StatusEnum.Playing then
    return
  end
  local nextJumpNode = self:GetNextJumpNode(self.CurrentNode)
  if nextJumpNode < 0 then
    self:LogDetail("CScenarioPlayer:CheckSkipState Reason=NoNextJumpNode")
    self.bForbidSkip = true
    self.ScenarioUISys:SetSkipState(false, self.DefaultUIStyle)
  end
end

function CScenarioPlayer:CheckHideSkipState()
  if not self.ScenarioUISys then
    return
  end
  local NodeTable = self.CurrentNode and self.NodeTable and self.NodeTable[self.CurrentNode]
  if NodeTable and NodeTable.bHideSkip and self.ScenarioUISys:GetSkipState(self.DefaultUIStyle) then
    self:LogDetail("CScenarioPlayer:CheckHideSkipState Reason=NodeHideSkip KeepVisible=true")
    self.ScenarioUISys:SetSkipState(false, self.DefaultUIStyle, true)
    self.bPreHideSkipState = true
  end
end

function CScenarioPlayer:CheckNodeStreamingSource(nodeId)
  local NodeTable = self.NodeTable[nodeId]
  if not NodeTable then
    return
  end
  local NodeContent = self.NodeContentTable[NodeTable.NodeContent]
  if not NodeContent then
    return
  end
  if not self.NodeStreamingSource then
    self.NodeStreamingSource = {}
  end
  local CheckLength = 3
  if NodeContent.bAddStreamingSource then
    local ToRemove
    for k, _ in pairs(self.NodeStreamingSource) do
      self.AddNodeStreamingSourceVisited = {}
      if not self:IsValidRangeNodeStreamingSource(nodeId, k, CheckLength) then
        local ScenarioPlayerManager = self:GetScenarioPlayerManager()
        if ScenarioPlayerManager then
          ScenarioPlayerManager:DestroyScenarioNodeStreamingSource(self.ScenarioInstanceID, k)
          ToRemove = ToRemove or {}
          table.insert(ToRemove, k)
        end
      end
    end
    if ToRemove then
      for _, v in pairs(ToRemove) do
        self.NodeStreamingSource[v] = nil
      end
    end
  end
  self:AddNodeStreamingSource(NodeTable, CheckLength - 1)
end

function CScenarioPlayer:IsValidRangeNodeStreamingSource(curNodeID, targetNodeID, CheckLength)
  self.AddNodeStreamingSourceVisited[curNodeID] = true
  if curNodeID == targetNodeID then
    return true
  end
  if CheckLength <= 0 then
    return false
  end
  local NodeTable = self.NodeTable[curNodeID]
  if not (NodeTable and NodeTable.NextNodes) or #NodeTable.NextNodes < 1 then
    return false
  end
  CheckLength = CheckLength - 1
  for i = 1, #NodeTable.NextNodes do
    local nodeID = NodeTable.NextNodes[i]
    if CheckLength >= 0 and not self.AddNodeStreamingSourceVisited[nodeID] and self:IsValidRangeNodeStreamingSource(nodeID, targetNodeID, CheckLength) then
      return true
    end
  end
  return false
end

function CScenarioPlayer:AddNodeStreamingSource(NodeTable, CheckLength)
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if not (ScenarioPlayerManager and NodeTable and NodeTable.NextNodes) or #NodeTable.NextNodes < 1 then
    return
  end
  CheckLength = CheckLength - 1
  for i = 1, #NodeTable.NextNodes do
    local targetNodeID = NodeTable.NextNodes[i]
    local targetNodeTable = self.NodeTable[targetNodeID]
    local targetNodeContent = targetNodeTable and self.NodeContentTable[targetNodeTable.NodeContent]
    if targetNodeContent and targetNodeContent.bAddStreamingSource and targetNodeContent.CameraCurveIDs and #targetNodeContent.CameraCurveIDs > 0 and not self.NodeStreamingSource[targetNodeID] then
      local OrbitalCameraID = targetNodeContent.CameraCurveIDs[1]
      if OrbitalCameraID then
        local ClapperTransform = _SP.TypeConversion.NewTransform(self.ClapperPos, self.ClapperRot)
        local Location = ScenarioPlayerManager:GetCameraLocation(ClapperTransform, self.ScenarioInstanceID, OrbitalCameraID, 0)
        if Location and (Location.X ~= self.ClapperPos.X or Location.Y ~= self.ClapperPos.Y or Location.Z ~= self.ClapperPos.Z) then
          ScenarioPlayerManager:CreateScenarioNodeStreamingSource(self.ScenarioInstanceID, targetNodeID, Location, 3000)
          self.NodeStreamingSource[targetNodeID] = true
        end
      end
    end
    if CheckLength > 0 and targetNodeTable then
      self:AddNodeStreamingSource(targetNodeTable, CheckLength)
    end
  end
end

function CScenarioPlayer:GetSpeakerNameID(NodeContent)
  if NodeContent then
    if NodeContent.SpeakerName and NodeContent.SpeakerName > 0 then
      return NodeContent.SpeakerName
    end
    if NodeContent.SpeakerID and self.SpeakerID2SpeakerNameID then
      return self.SpeakerID2SpeakerNameID[NodeContent.SpeakerID] or 0
    end
  end
  return 0
end

function CScenarioPlayer:CanNodeEndByTimer()
  return self:GetIsAutoPlay()
end

function CScenarioPlayer:NodeTimerEnd(bAutoExecuteNextNode, FinishImmediately)
  local NodeID = self.CurrentNode
  local NodeData = self.NodeTable and self.NodeTable[NodeID]
  local bCanStartDefaultPupilMove = not FinishImmediately and not bAutoExecuteNextNode and NodeData and NodeData.NodeContentType == _SP.DataManager.DataEnumTypeConfig.NodeContentType.Normal
  CScenarioPlayer.Super.NodeTimerEnd(self, bAutoExecuteNextNode, FinishImmediately)
  if self.CurrentNode == NodeID then
    local ScenarioPlayerManager = self:GetScenarioPlayerManager()
    if ScenarioPlayerManager then
      ScenarioPlayerManager:SetScenarioEmotionEditTickEnabled(self.ScenarioInstanceID, false)
    end
  end
  if bCanStartDefaultPupilMove then
    local CurrentNodeData = self.NodeTable and self.NodeTable[self.CurrentNode]
    local bWaitingAtEndedNode = self.CurrentNode == NodeID
    local bWaitingForPlayerChoose = CurrentNodeData and CurrentNodeData.NodeContentType == _SP.DataManager.DataEnumTypeConfig.NodeContentType.PlayerChoose
    if bWaitingAtEndedNode or bWaitingForPlayerChoose then
      self:StartDefaultPupilMoveLoops(NodeID)
    end
  end
end

function CScenarioPlayer:CleanupNodeSequencesForUnload(bUnloadAllLoadedSequences)
  local NodeSequenceLoadCallbacks = self.NodeSequenceLoadCallbacks
  local NodeSequenceLoadedIDs = self.NodeSequenceLoadedIDs
  self:StopCurrentNodeSequences()
  if self.NodeSequencePrepareTimer then
    self.NodeSequencePrepareTimer:Reset()
    self.NodeSequencePrepareTimer:UnBind()
    self.NodeSequencePrepareTimer = nil
  end
  if self.SequenceManager then
    if self.NodeSequenceStopCallbackID then
      self.SequenceManager:UnRegisterSPSequenceStopedCallback(self.NodeSequenceStopCallbackID)
      self.NodeSequenceStopCallbackID = nil
    end
    if NodeSequenceLoadCallbacks then
      for SequenceID, CallbackID in pairs(NodeSequenceLoadCallbacks) do
        self.SequenceManager:UnRegisterSPSequenceLoadedCallback(SequenceID, CallbackID)
        NodeSequenceLoadCallbacks[SequenceID] = nil
        if self.NodeSequencePendingLoads then
          self.NodeSequencePendingLoads[SequenceID] = nil
        end
      end
    end
    if NodeSequenceLoadedIDs then
      for SequenceID, _ in pairs(NodeSequenceLoadedIDs) do
        if bUnloadAllLoadedSequences or self.NodeSequenceUnloadOnScenarioEndIDs[SequenceID] then
          self:UnloadNodeSequence(SequenceID)
        else
          NodeSequenceLoadedIDs[SequenceID] = nil
        end
      end
    end
  else
    if NodeSequenceLoadCallbacks then
      for SequenceID, _ in pairs(NodeSequenceLoadCallbacks) do
        NodeSequenceLoadCallbacks[SequenceID] = nil
        if self.NodeSequencePendingLoads then
          self.NodeSequencePendingLoads[SequenceID] = nil
        end
      end
    end
    if NodeSequenceLoadedIDs then
      for SequenceID, _ in pairs(NodeSequenceLoadedIDs) do
        NodeSequenceLoadedIDs[SequenceID] = nil
      end
    end
  end
end

function CScenarioPlayer:UnloadAssets()
  self:CleanupNodeSequencesForUnload(true)
  CScenarioPlayer.Super.UnloadAssets(self)
end

function CScenarioPlayer:OnExit()
  self:FinalizePendingProbeGIScrollingUpdate()
  self.PendingProbeGICameraCurveStartArgs = nil
  self.bProbeGIDeferNextCameraCurveStart = false
  self:UnRegisterSectionStreamingSourceEvent()
  self.SectionStreamingSourceState = nil
  self.bPlayingNewNode = false
  self:CleanupNodeSequencesForUnload(false)
  self.ScenarioSys.PostProcessManager:SetTargetPPVPriorityToBase()
  if self.ScenarioUISys:GetSkipUIOpenState() then
    self.ScenarioUISys:CloseSkipUI()
  end
  self.ScenarioUISys:SetCurrentNodeProtect(false)
  self.ScenarioSys.PostProcessManager:StopAllScenarioPostProcessingEffect(self.ScenarioInstanceID)
  self:DisableCameraShake()
  self:DisableCameraPOV()
  self:UnRegisterProbeGIUpdateEvent()
  if self.WinkActionTimers then
    for SpeakerID, _ in pairs(self.WinkActionTimers) do
      self.WinkActionTimers[SpeakerID] = nil
    end
  end
  self:StopDefaultPupilMoveLoops()
  self:ResetPupilMoveLoops()
  if self.DelayPupilMoveTimers then
    for Timer, _ in pairs(self.DelayPupilMoveTimers) do
      Timer:Reset()
      self.DelayPupilMoveTimers[Timer] = nil
    end
  end
  if self.OnAutoBtnClickBindId then
    self.ScenarioUISys:UnRegisterOnAutoBtnClickedEvent(self.OnAutoBtnClickBindId)
    self.OnAutoBtnClickBindId = nil
  end
  if self.OnNextLineClickBindId then
    self.ScenarioUISys:UnRegisterOnNextLineClickedEvent(self.OnNextLineClickBindId)
    self.OnNextLineClickBindId = nil
  end
  if self.OnQTEStateChanged_Handle then
    self.ScenarioUISys:UnRegisterQTEStateChangedEvent(self.OnQTEStateChanged_Handle)
    self.OnQTEStateChanged_Handle = nil
  end
  self.ScenarioSys.MultiCastDelegate_OnScenarioWorldStateChanged:Broadcast(false, self.ScenarioType)
  self:RemoveAllViewLocations()
  self:ReleaseAllCppObject()
  for _, NodeData in pairs(self.PlayerCachedData) do
    if NodeData.CameraDataTable then
      for _, paramTab in pairs(NodeData.CameraDataTable) do
        self:RecycleParamTable(paramTab)
      end
      self:RecycleParamTable(NodeData.CameraDataTable)
    end
    self:RecycleParamTable(NodeData.ShiftSpeakerDataHandles)
    self:RecycleParamTable(NodeData.AnimStateHandles)
    self:RecycleParamTable(NodeData.AnimActionHandles)
    self:RecycleParamTable(NodeData.BodyAnimationHandles)
    self:RecycleParamTable(NodeData.EmotionHandles)
    self:RecycleParamTable(NodeData.PlayEmotionHandles)
    for _, HandleInfos in pairs(NodeData.PlayEmotionLoopWinkHandles) do
      for _, HandleInfo in pairs(HandleInfos) do
        self:RecycleParamTable(HandleInfo)
      end
      self:RecycleParamTable(HandleInfos)
    end
    self:RecycleParamTable(NodeData.PlayEmotionLoopWinkHandles)
    for _, v in pairs(NodeData.PlayEmotionLoopWinkCancel) do
      self:RecycleParamTable(v)
    end
    self:RecycleParamTable(NodeData.PlayEmotionLoopWinkCancel)
    self:RecycleParamTable(NodeData.PlayLookAtHandles)
    self:RecycleParamTable(NodeData.PupilMoveHandles)
    if NodeData.PupilMoveInfos then
      for _, DelayInfos in pairs(NodeData.PupilMoveInfos) do
        for _, Info in ipairs(DelayInfos) do
          self:RecycleParamTable(Info)
        end
        self:RecycleParamTable(DelayInfos)
      end
      self:RecycleParamTable(NodeData.PupilMoveInfos)
    end
    self:RecycleParamTable(NodeData.PhysicsHandles)
    self:RecycleParamTable(NodeData.NiagaraHandles)
    if NodeData.SequenceEvents then
      for _, SequenceEvent in ipairs(NodeData.SequenceEvents) do
        self:RecycleParamTable(SequenceEvent)
      end
      self:RecycleParamTable(NodeData.SequenceEvents)
    end
    if NodeData.SequenceUnloadEvents then
      for _, UnloadEvent in ipairs(NodeData.SequenceUnloadEvents) do
        self:RecycleParamTable(UnloadEvent)
      end
      self:RecycleParamTable(NodeData.SequenceUnloadEvents)
    end
    self:RecycleParamTable(NodeData.PlotItemHandles)
    self:RecycleParamTable(NodeData.LightSpeakerHandles)
    self:RecycleParamTable(NodeData)
  end
  for k, v in pairs(self.PlayerCachedData) do
    self.PlayerCachedData[k] = nil
  end
end

function CScenarioPlayer:GetCurrentNodeSpeakerID()
  if not (self.CurrentNode and self.NodeContentTable and self.NodeTable) or not self.TextTable then
    return nil
  end
  local CurrentNodeContent = self.NodeContentTable[self.NodeTable[self.CurrentNode].NodeContent]
  return CurrentNodeContent and CurrentNodeContent.SpeakerID
end

function CScenarioPlayer:OnDelayAnimTimerEnd(Timer, bTimerInterrupt)
  do
    local ScenarioPlayerManager = self:GetScenarioPlayerManager()
    if ScenarioPlayerManager then
      local AnimData = self:GetCppObject(self.DelayAnimationTimers[Timer])
      self.DelayAnimationTimers[Timer] = nil
      if not AnimData then
        self:LogDetail("OnDelayAnimTimerEnd AnimData is nil", self.LogVerbosity.Warning)
      else
        if bTimerInterrupt then
          return
        end
        ScenarioPlayerManager:OnPlayAnimNode(self.ScenarioInstanceID, AnimData)
      end
    end
  end
end

function CScenarioPlayer:OnDelayAnimStateTimerEnd(Timer, bTimerInterrupt)
  do
    local ScenarioPlayerManager = self:GetScenarioPlayerManager()
    if ScenarioPlayerManager then
      local AnimData = self:GetCppObject(self.DelayAnimStateTimers[Timer])
      self.DelayAnimStateTimers[Timer] = nil
      if not AnimData then
        self:LogDetail("OnDelayAnimStateTimerEnd AnimData is nil", self.LogVerbosity.Warning)
      else
        ScenarioPlayerManager:OnPlayAnimNode(self.ScenarioInstanceID, AnimData)
      end
    end
  end
end

function CScenarioPlayer:OnDelayEmotionTimerEnd(Timer, bTimerInterrupt)
  do
    local ScenarioPlayerManager = self:GetScenarioPlayerManager()
    if ScenarioPlayerManager then
      local EmotionData = self:GetCppObject(self.DelayEmotionTimers[Timer])
      self.DelayEmotionTimers[Timer] = nil
      if not EmotionData then
        self:LogDetail("OnDelayEmotionTimerEnd EmotionData is nil", self.LogVerbosity.Warning)
      else
        ScenarioPlayerManager:OnDoEmotion(self.ScenarioInstanceID, EmotionData)
      end
    end
  end
end

function CScenarioPlayer:OnDelayEmotionAnimTimerEnd(Timer, bTimerInterrupt)
  do
    local ScenarioPlayerManager = self:GetScenarioPlayerManager()
    if ScenarioPlayerManager then
      local EmotionAnimationData = self:GetCppObject(self.DelayEmotionAnimationTimers[Timer])
      self.DelayEmotionAnimationTimers[Timer] = nil
      if not EmotionAnimationData then
        self:LogDetail("OnDelayEmotionAnimTimerEnd EmotionAnimationData is nil", self.LogVerbosity.Warning)
      else
        if bTimerInterrupt then
          return
        end
        ScenarioPlayerManager:OnPlayEmotionAnimation(self.ScenarioInstanceID, EmotionAnimationData)
      end
    end
  end
end

function CScenarioPlayer:OnDelayEmotionActionTimerEnd(Timer, bTimerInterrupt)
  do
    local ScenarioPlayerManager = self:GetScenarioPlayerManager()
    if ScenarioPlayerManager then
      local EmotionActionData = self:GetCppObject(self.DelayEmotionActionTimers[Timer])
      self.DelayEmotionActionTimers[Timer] = nil
      if not EmotionActionData then
        self:LogDetail("OnDelayEmotionActionTimerEnd EmotionActionData is nil", self.LogVerbosity.Warning)
      else
        if bTimerInterrupt then
          return
        end
        ScenarioPlayerManager:OnPlayEmotionAction(self.ScenarioInstanceID, EmotionActionData)
      end
    end
  end
end

function CScenarioPlayer:OnDelayEmotionLoopWinkTimerEnd(Timer, bTimerInterrupt)
  do
    local ScenarioPlayerManager = self:GetScenarioPlayerManager()
    if ScenarioPlayerManager then
      for SpeakerID, HandleInfo in pairs(self.DelayEmotionLoopWinkTimers[Timer]) do
        self:OnPlayEmotionLoopWink(self.ScenarioInstanceID, HandleInfo)
      end
      self.DelayEmotionLoopWinkTimers[Timer] = nil
    end
  end
end

function CScenarioPlayer:OnDelayEmotionLoopWinkCancelTimerEnd(SpeakerIDs, bTimerInterrupt)
  for _, SpeakerID in pairs(SpeakerIDs) do
    self.WinkActionTimers[SpeakerID] = nil
  end
end

function CScenarioPlayer:OnDelayLookAtCurveTimerEnd(Timer, bTimerInterrupt)
  do
    local ScenarioPlayerManager = self:GetScenarioPlayerManager()
    if ScenarioPlayerManager then
      local LookAtCurveData = self.DelayLookAtCurveTimers[Timer]
      self.DelayLookAtCurveTimers[Timer] = nil
      if not LookAtCurveData or 2 ~= #LookAtCurveData then
        self:LogDetail("OnDelayLookAtCurveTimerEnd LookAtCurveData is nil", self.LogVerbosity.Warning)
      else
        local CommonData = self:GetCppObject(LookAtCurveData[1])
        local LookAtData = self:GetCppObject(LookAtCurveData[2])
        local value = CommonData.NodeContentSpeedScale
        CommonData.NodeContentSpeedScale = value * (bTimerInterrupt and DelayTimerInterruptSpeedScale or 1)
        ScenarioPlayerManager:OnPlayLookAt(self.ScenarioInstanceID, CommonData, LookAtData)
        CommonData.NodeContentSpeedScale = value
        self:RecycleParamTable(LookAtCurveData)
      end
    end
  end
end

function CScenarioPlayer:OnDelayEmotionEditTimerEnd(Timer, bTimerInterrupt)
  do
    local ScenarioPlayerManager = self:GetScenarioPlayerManager()
    if ScenarioPlayerManager then
      local EmotionEditHandle = self.DelayEmotionEditTimers[Timer]
      self.DelayEmotionEditTimers[Timer] = nil
      local EmotionEditData = self:GetCppObject(EmotionEditHandle)
      if not EmotionEditData then
        self:LogDetail("OnDelayEmotionEditTimerEnd EmotionEditData is nil", self.LogVerbosity.Warning)
      else
        local value = EmotionEditData.NodeContentSpeedScale
        EmotionEditData.NodeContentSpeedScale = value * (bTimerInterrupt and DelayTimerInterruptSpeedScale or 1)
        ScenarioPlayerManager:OnPlayEmotionEdit(self.ScenarioInstanceID, EmotionEditData)
        EmotionEditData.NodeContentSpeedScale = value
      end
    end
  end
end

function CScenarioPlayer:OnDelayMIEffectTimerEnd(Timer, bTimerInterrupt)
  local Handle = self.DelayMIEffectTimers[Timer]
  self.DelayMIEffectTimers[Timer] = nil
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  local Data = Handle and self:GetCppObject(Handle)
  if not ScenarioPlayerManager or not Data then
    return
  end
  local SpeedScale = Data.NodeContentSpeedScale
  Data.NodeContentSpeedScale = SpeedScale * (bTimerInterrupt and DelayTimerInterruptSpeedScale or 1)
  ScenarioPlayerManager:OnPlayMIEffect(self.ScenarioInstanceID, Data)
  Data.NodeContentSpeedScale = SpeedScale
end

function CScenarioPlayer:OnDelayPostProcessingTimerEnd(Timer, bTimerInterrupt)
  local PostProcessingData = self.DelayPostProcessingTimers[Timer]
  if not PostProcessingData then
    return
  end
  self.DelayPostProcessingTimers[Timer] = nil
  self.ScenarioSys.PostProcessManager:RequestScenarioPostProcessingEffect(self.ScenarioInstanceID, PostProcessingData.PostProcessingProfileNameIDs, PostProcessingData.PostProcessingConfigIDs, PostProcessingData.NodeContentSpeedScale * (bTimerInterrupt and DelayTimerInterruptSpeedScale or 1))
end

function CScenarioPlayer:OnDelayCanceledPostProcessingTimerEnd(Timer, bTimerInterrupt)
  local CanceledPostProcessingData = self.DelayCanceledPostProcessingTimers[Timer]
  if not CanceledPostProcessingData then
    return
  end
  self.DelayCanceledPostProcessingTimers[Timer] = nil
  self.ScenarioSys.PostProcessManager:CancelScenarioPostProcessingEffect(self.ScenarioInstanceID, CanceledPostProcessingData.CanceledPostProcessingProfileNameIDs)
end

function CScenarioPlayer:OnDelayCameraPostProcessingTimerEnd(Timer, bTimerInterrupt)
  local CameraPostProcessingData = self.DelayCameraPostProcessingTimers[Timer]
  if not CameraPostProcessingData then
    return
  end
  self.DelayCameraPostProcessingTimers[Timer] = nil
  for i = 1, #CameraPostProcessingData.CameraPostProcessingConfigIDs do
    self.ScenarioSys.PostProcessManager:ActiveCameraPostProcessOffset(CameraPostProcessingData.CameraPostProcessingConfigIDs[i])
  end
end

function CScenarioPlayer:OnDelayCancelCameraPostProcessingTimerEnd(Timer, bTimerInterrupt)
  self.DelayCancelCameraPostProcessingTimers[Timer] = nil
  _SP.CameraSystem:DeactivatePostProcessOffset()
end

function CScenarioPlayer:OnDelayCameraCurveTimerEnd(Timer, bTimerInterrupt)
  local CameraCurveData = self.DelayCameraCurveTimers[Timer]
  if not CameraCurveData then
    return
  end
  self.DelayCameraCurveTimers[Timer] = nil
  local OrbitalCameraID = CameraCurveData.OrbitalCameraID
  local StartPercent = bTimerInterrupt and CameraCurveData.EndPercent or CameraCurveData.StartPercent
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if not ScenarioPlayerManager then
    return
  end
  ScenarioPlayerManager:ActiveForbidInputOrbitalCameraByDT(self.ScenarioInstanceID, OrbitalCameraID, CameraCurveData.ClapperTransform, StartPercent, CameraCurveData.EndPercent, CameraCurveData.bReverse, true, false, 0, CameraCurveData.PlayRate)
  if OrbitalCameraID then
    local Location = ScenarioPlayerManager:GetCameraLocation(CameraCurveData.ClapperTransform, self.ScenarioInstanceID, OrbitalCameraID, StartPercent)
    if Location and (0 ~= Location.X or 0 ~= Location.Y or 0 ~= Location.Z) and (Location.X ~= self.ClapperPos.X or Location.Y ~= self.ClapperPos.Y or Location.Z ~= self.ClapperPos.Z) and not self:IsProbeGIScrollingUpdateScenario() then
      self:OnWaitPlayerLITransition(Location, true)
    end
  end
  if not bTimerInterrupt then
    self:OnProbeGICameraCurveStart(CameraCurveData)
  elseif not CameraCurveData.NextOrbitalCameraID then
    self:OnProbeGICameraCurveStart(CameraCurveData)
    if self:IsProbeGIScrollingUpdateScenario() then
      self.bProbeGIDeferNextCameraCurveStart = true
    end
  end
end

function CScenarioPlayer:OnDelayResetPhysicsTimerEnd(Timer, bTimerInterrupt)
  do
    local PhysicsData = self:GetCppObject(self.DelayResetPhysicsTimers[Timer])
    self.DelayResetPhysicsTimers[Timer] = nil
    if not PhysicsData then
      self:LogDetail("CScenarioPlayer:OnDelayResetPhysicsTimerEnd PhysicsHandle is nil", self.LogVerbosity.Warning)
    else
      local ScenarioPlayerManager = self:GetScenarioPlayerManager()
      ScenarioPlayerManager:ResetPhysics(self.ScenarioInstanceID, PhysicsData)
    end
  end
end

function CScenarioPlayer:OnDelayPlayNiagaraTimerEnd(Timer, bTimerInterrupt)
  do
    local NiagaraData = self:GetCppObject(self.DelayNiagaraTimers[Timer])
    self.DelayNiagaraTimers[Timer] = nil
    if not NiagaraData then
      self:LogDetail("CScenarioPlayer:OnDelayPlayNiagaraTimerEnd NiagaraHandle is nil", self.LogVerbosity.Warning)
    else
      if bTimerInterrupt then
        return
      end
      local ScenarioPlayerManager = self:GetScenarioPlayerManager()
      ScenarioPlayerManager:OnPlayNiagara(self.ScenarioInstanceID, NiagaraData)
      self:ApplyAttachedNiagaraRate(NiagaraData)
    end
  end
end

function CScenarioPlayer:ResetAllSpeakerPhysics()
  if self.Status == self.StatusEnum.Playing then
    self:LogDetail("CScenarioPlayer:ResetAllSpeakerPhysics")
    local PhysicsHandle = self:CreateCppObject(ScenarioDataTypes.PhysicsData)
    local PhysicsData = self:GetCppObject(PhysicsHandle)
    for SpeakerID, _ in pairs(self.SpeakerID2InitSlotID) do
      PhysicsData.SpeakerIDs:Add(SpeakerID)
    end
    local ScenarioPlayerManager = self:GetScenarioPlayerManager()
    ScenarioPlayerManager:ResetPhysics(self.ScenarioInstanceID, PhysicsData)
    self:ReleaseCppObject(PhysicsHandle)
  end
end

function CScenarioPlayer:OnDelayShiftTimerEnd(Timer, bTimerInterrupt)
  local DelayTimeData = self:GetCppObject(self.DelayShiftTimers[Timer])
  self.DelayShiftTimers[Timer] = nil
  if not DelayTimeData then
    self:LogDetail("CScenarioPlayer:OnDelayShiftTimerEnd DelayTimeData is nil", self.LogVerbosity.Warning)
    return
  end
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if bTimerInterrupt then
    for i = 1, DelayTimeData.ShiftPositionModes:Length() do
      DelayTimeData.ShiftPositionModes[i] = _SP.DataManager.DataEnumTypeConfig.SPPlotPositionShiftMode.eShiftMode_NoShift
    end
  end
  local CurveBackups
  if EnableLuaShiftAnimRootSpeedScale then
    local InvSpeedScale = self:GetShiftAnimRootCurveInvSpeedScale()
    CurveBackups = self:ScaleShiftAnimRootCurveForSpeed(DelayTimeData, InvSpeedScale)
  end
  ScenarioPlayerManager:ShiftSpeakers(self.ScenarioInstanceID, DelayTimeData)
  if CurveBackups then
    self:RestoreShiftAnimRootCurveForSpeed(CurveBackups)
  end
end

function CScenarioPlayer:OnAutoBtnClick(isAuto)
  self:SetIsAutoPlay(isAuto)
  if isAuto then
    if self.NodeTimer and not self.NodeTimer:IsStart() and not self.IsInOption and self:GetIsAutoPlay() then
      self:OnCurrentNodeEnd()
    end
    if self.PlayerChooseNodeTimer and not self.PlayerChooseNodeTimer:IsStart() and self.IsInOption and self:CanAutoChooseOption() then
      self:PlayerChooseNodeTimerEnd()
    end
  end
end

function CScenarioPlayer:SetIsAutoPlay(bAutoPlay)
  if not self.ScenarioModule then
    return
  end
  self.IsAutoPlay = true == bAutoPlay
  self.ScenarioModule.SubSystems.ScenarioSys:SetIsCTypeAutoPlay(self.IsAutoPlay)
  self.ScenarioModule.SubSystems.ScenarioSys:SetIsCTypeAutoChoose(self.IsAutoPlay)
end

function CScenarioPlayer:GetIsAutoPlay()
  if not self.ScenarioModule then
    return false
  end
  if self.ScenarioUISys and self.ScenarioUISys.SimulateTest then
    return true
  end
  if self.CurrentNode and self.NodeTable and self.NodeTable[self.CurrentNode] and self.NodeTable[self.CurrentNode].bForbidAutoPlay then
    return false
  end
  if self.CurrentNode and self.NodeTable and self.NodeTable[self.CurrentNode] and self.NodeTable[self.CurrentNode].bAutoNext then
    return true
  end
  if self.ScenarioModule.SubSystems.ScenarioSys:GetIsCTypeAutoPlay() then
    return true
  end
  return false
end

function CScenarioPlayer:CanAutoChooseOption()
  if not self.ScenarioModule then
    return false
  end
  local ScenarioSys = self.ScenarioModule.SubSystems.ScenarioSys
  if not ScenarioSys or ScenarioSys:GetIsCTypeAutoChoose() ~= true then
    return false
  end
  local NodeTable = self.CurrentNode and self.NodeTable and self.NodeTable[self.CurrentNode]
  if NodeTable and NodeTable.bNotAutoChoose then
    return false
  end
  return true
end

function CScenarioPlayer:GetCurrentNodeAutoButtonVisible()
  return true
end

function CScenarioPlayer:GetAutoStateByNodeContentID(NodeContentID)
  local NodeTable
  if self.NodeTable then
    NodeTable = self.NodeTable[NodeContentID]
  end
  if NodeTable and NodeTable.bAutoNext == true then
    return true
  else
    return false
  end
end

function CScenarioPlayer:RefreshAutoButtonVisibilityByCurrentNode()
  if not self.ScenarioUISys then
    return
  end
  local bIsVisible = self:GetCurrentNodeAutoButtonVisible()
  self.ScenarioUISys:SetAutoButtonVisibility(bIsVisible)
end

function CScenarioPlayer:AddAsynLoadingTables()
  self:AddAsyncLoadingCommonBaseTables()
  self:AddAsyncLoadingLightTables()
  self:AddAsyncLoadingEmotionWeightTables()
end

function CScenarioPlayer:AddAsyncLoadingCommonBaseTables()
  if not self.bTextFree then
    self.AsynLoadingTables[_SP.DataManager.DBConfig.TableType[self.GraphName .. "_TextTable" .. self.MainCharacterGenderShortName]] = "TextTable"
  end
  local SpeakerConfig = _SP.DataManager.DBConfig.TableType[self.GraphName .. "_SpeakerConfig" .. self.MainCharacterGenderShortName]
  if SpeakerConfig then
    self.AsynLoadingTables[SpeakerConfig] = "SpeakerConfigTable"
  end
end

function CScenarioPlayer:AddAsyncLoadingLightTables()
  self.AsynLoadingTables[_SP.DataManager.DBConfig.TableType[self.GraphName .. "_Light_Dawn" .. self.MainCharacterGenderShortName]] = "LightDawnTable"
  self.AsynLoadingTables[_SP.DataManager.DBConfig.TableType[self.GraphName .. "_Light_Noon" .. self.MainCharacterGenderShortName]] = "LightNoonTable"
  self.AsynLoadingTables[_SP.DataManager.DBConfig.TableType[self.GraphName .. "_Light_Dusk" .. self.MainCharacterGenderShortName]] = "LightDuskTable"
  self.AsynLoadingTables[_SP.DataManager.DBConfig.TableType[self.GraphName .. "_Light_Night" .. self.MainCharacterGenderShortName]] = "LightNightTable"
  self.AsynLoadingTables[_SP.DataManager.DBConfig.TableType[self.GraphName .. "_Light_Dawn_PPS" .. self.MainCharacterGenderShortName]] = "LightDawnPostProcessTable"
  self.AsynLoadingTables[_SP.DataManager.DBConfig.TableType[self.GraphName .. "_Light_Noon_PPS" .. self.MainCharacterGenderShortName]] = "LightNoonPostProcessTable"
  self.AsynLoadingTables[_SP.DataManager.DBConfig.TableType[self.GraphName .. "_Light_Dusk_PPS" .. self.MainCharacterGenderShortName]] = "LightDuskPostProcessTable"
  self.AsynLoadingTables[_SP.DataManager.DBConfig.TableType[self.GraphName .. "_Light_Night_PPS" .. self.MainCharacterGenderShortName]] = "LightNightPostProcessTable"
end

function CScenarioPlayer:AddAsyncLoadingEmotionWeightTables()
  self.AsynLoadingTables[_SP.DataManager.DBConfig.TableType[self.GraphName .. "_Emotion_Weight" .. self.MainCharacterGenderShortName]] = "EmotionWeightTable"
end

function CScenarioPlayer:SwitchDisableStateNormal()
  if self.ScenarioSys then
    self.ScenarioSys:ResetPOIVisibility()
  end
  if self.InstanceConfigTable and self.InstanceConfigTable[1] and self.InstanceConfigTable[1].bOverrideNormalPOIVisible == true then
    self.ScenarioSys:SwitchPOIVisibility(_SP.DataManager.DataEnumTypeConfig.ScenarioPhasePOI.CNormal, self.InstanceConfigTable[1].NormalVisiblePOIs or {})
  else
    self.ScenarioSys:SwitchPOIVisibility(_SP.DataManager.DataEnumTypeConfig.ScenarioPhasePOI.CNormal)
  end
end

function CScenarioPlayer:SwitchDisableStateBigWorldNormal()
  self.ScenarioSys:SwitchPOIVisibility(_SP.DataManager.DataEnumTypeConfig.ScenarioPhasePOI.BigWorldNormal)
end

function CScenarioPlayer:PostJumpToNode(nodeId)
  self:ResetAllSpeakerPhysics()
end

function CScenarioPlayer:IsProtectTimeEnable()
  return true
end

function CScenarioPlayer:GetNodeContentByNodeID(NodeID)
  local Node = self.NodeTable[NodeID]
  if not Node then
    self:LogDetail("CScenarioPlayer:PreCurrentNodeStart Node is nil")
    return
  end
  local NodeContent = self.NodeContentTable[Node.NodeContent]
  if not NodeContent then
    self:LogDetail("CScenarioPlayer:GetNodeContent NodeContent is nil")
    return
  end
  return NodeContent
end

function CScenarioPlayer:AddOriginToViewLocation()
  if -1 ~= self.OriginViewLocationHandle then
    self:LogDetail("CScenarioPlayer:AddOriginToViewLocation already added")
    return
  end
  if not self.ClapperPos then
    self:LogDetail("CScenarioPlayer:AddOriginToViewLocation ClapperPos is nil")
    return
  end
  self.OriginViewLocationHandle = self:GetScenarioPlayerManager():AddViewLocation(self.ClapperPos.x, self.ClapperPos.y, self.ClapperPos.z)
  self:LogDetail(string.format("CScenarioPlayer:AddOriginToViewLocation, Handle: %s, ClapperPos: %s", self.OriginViewLocationHandle, self.ClapperPos))
end

function CScenarioPlayer:AddNodeViewLocation(NodeID)
  if not self.bEnableViewLocation then
    return
  end
  do
    local ViewLocationCache = self.ViewLocationCaches[NodeID]
    if nil ~= ViewLocationCache then
      self:LogDetail("CScenarioPlayer:AddNodeViewLocation already added")
    else
      local NodeContent = self:GetNodeContentByNodeID(NodeID)
      if NodeContent then
        local NodeData = self:GetNodeContentData(NodeContent)
        if not NodeData then
          self:LogDetail("CScenarioPlayer:AddNodeViewLocation NodeData is nil")
        elseif not NodeData.CameraDataTable then
          self:LogDetail("CScenarioPlayer:AddNodeViewLocation CameraDataTable is nil")
        else
          local ScenarioMgr = self:GetScenarioPlayerManager()
          ViewLocationCache = self:GetParamTable()
          local ClapperTransform = _SP.TypeConversion.NewTransform(self.ClapperPos, self.ClapperRot)
          for _, CameraData in pairs(NodeData.CameraDataTable) do
            local Handle = ScenarioMgr:AddViewCurve(ClapperTransform, self.ScenarioInstanceID, CameraData.OrbitalCameraID)
            if nil ~= Handle and -1 ~= Handle then
              self:LogDetail(string.format("CScenarioPlayer:AddNodeViewLocation AddViewCurve Succeed: NodeID: %s, Handle: %s, OrbitalCameraID: %s", NodeID, Handle, CameraData.OrbitalCameraID))
              table.insert(ViewLocationCache, Handle)
            else
              self:LogDetail("CScenarioPlayer:AddNodeViewLocation AddViewCurve Failed")
            end
          end
          self.ViewLocationCaches[NodeID] = ViewLocationCache
        end
      end
    end
  end
end

function CScenarioPlayer:RemoveNodeViewLocation(NodeID)
  if not self.bEnableViewLocation then
    return
  end
  do
    local ViewLocationCache = self.ViewLocationCaches[NodeID]
    if not ViewLocationCache then
      self:LogDetail("CScenarioPlayer:RemoveNodeViewLocation ViewLocationCache is nil")
    else
      local ScenarioMgr = self:GetScenarioPlayerManager()
      for _, Handle in ipairs(ViewLocationCache) do
        ScenarioMgr:RemoveViewLocation(Handle)
        self:LogDetail(string.format("CScenarioPlayer:RemoveNodeViewLocation RemoveViewLocation Succeed: NodeID: %s, Handle: %s", NodeID, Handle))
      end
      self.ViewLocationCaches[NodeID] = self:RecycleParamTable(ViewLocationCache)
    end
  end
end

function CScenarioPlayer:RemoveAllViewLocations()
  self:LogDetail("CScenarioPlayer:RemoveAllViewLocations")
  local ScenarioMgr = self:GetScenarioPlayerManager()
  for NodeID, ViewLocationCache in pairs(self.ViewLocationCaches) do
    for _, Handle in ipairs(ViewLocationCache) do
      self:LogDetail(string.format("CScenarioPlayer:RemoveAllViewLocations RemoveViewLocation Succeed: NodeID: %s, Handle: %s", NodeID, Handle))
      ScenarioMgr:RemoveViewLocation(Handle)
    end
    self:RecycleParamTable(ViewLocationCache)
  end
  self.ViewLocationCaches = {}
  if -1 ~= self.OriginViewLocationHandle then
    ScenarioMgr:RemoveViewLocation(self.OriginViewLocationHandle)
    self.OriginViewLocationHandle = -1
  end
end

function CScenarioPlayer:PreCurrentNodeStart()
  CScenarioPlayer.Super.PreCurrentNodeStart(self)
  if self.PlayerChooseEmotionEditTimer then
    self.PlayerChooseEmotionEditTimer:Reset()
    self.PlayerChooseEmotionEditTimers[self.PlayerChooseEmotionEditTimer] = nil
    self.PlayerChooseEmotionEditTimer = nil
  end
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if ScenarioPlayerManager then
    ScenarioPlayerManager:SetScenarioEmotionEditTickEnabled(self.ScenarioInstanceID, true)
  end
  local NodeData = self.CurrentNode and self.NodeTable and self.NodeTable[self.CurrentNode]
  if NodeData and NodeData.NodeContentType == _SP.DataManager.DataEnumTypeConfig.NodeContentType.PlayerChoose then
    local NodeContent = self.NodeContentTable and self.NodeContentTable[NodeData.NodeContent]
    local NodeContentTime = NodeContent and self:GetNodeContentTime(NodeContent) or 0
    if NodeContentTime and NodeContentTime > 0.001 then
      local DelayTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent).New()
      DelayTimer:Bind(self, self.OnPlayerChooseEmotionEditTimerEnd, DelayTimer, self.CurrentNode)
      DelayTimer:Start(false, NodeContentTime)
      self.PlayerChooseEmotionEditTimers[DelayTimer] = true
      self.PlayerChooseEmotionEditTimer = DelayTimer
    end
  end
  self:RefreshAutoButtonVisibilityByCurrentNode()
  self:SetNodePlotGlobalPlayRate(true)
  self:SetForbidInputOrbitalCameraPlayRate(true)
  self:OneShotOutPreStart()
  if not self.bEnableViewLocation then
    return
  end
  local NextNodeID = self:GetNextNode()
  if not NextNodeID then
    self:LogDetail("CScenarioPlayer:PreCurrentNodeStart NextNodeID is nil")
    return
  end
  self:AddNodeViewLocation(NextNodeID)
end

function CScenarioPlayer:OnPlayerChooseEmotionEditTimerEnd(Timer, NodeID)
  self.PlayerChooseEmotionEditTimers[Timer] = nil
  if self.PlayerChooseEmotionEditTimer == Timer then
    self.PlayerChooseEmotionEditTimer = nil
  end
  if self.CurrentNode == NodeID then
    local ScenarioPlayerManager = self:GetScenarioPlayerManager()
    if ScenarioPlayerManager then
      ScenarioPlayerManager:SetScenarioEmotionEditTickEnabled(self.ScenarioInstanceID, false)
    end
  end
end

function CScenarioPlayer:ExecuteDelayTimerOnNodeEnd(Timer)
  local CallbackInfo = Timer.callbackinfo
  if not (CallbackInfo and CallbackInfo.callback) or not CallbackInfo.luaobject then
    return
  end
  local CallArgs = {}
  local BindArgs = CallbackInfo.args
  if nil ~= BindArgs then
    for i = 1, #BindArgs do
      table.insert(CallArgs, BindArgs[i])
    end
  end
  table.insert(CallArgs, true)
  CallbackInfo.callback(CallbackInfo.luaobject, table.unpack(CallArgs))
end

function CScenarioPlayer:PostCurrentNodeEnd(bIsJump)
  CScenarioPlayer.Super.PostCurrentNodeEnd(self, bIsJump)
  if bIsJump then
    self:StopDefaultPupilMoveLoops()
  end
  self:SetNodePlotGlobalPlayRate(false)
  self:SetForbidInputOrbitalCameraPlayRate(false)
  self.bPreNodeAutoNext = true
  if self.NodeTable and self.CurrentNode then
    local NodeTable = self.NodeTable[self.CurrentNode]
    if NodeTable then
      self.bPreNodeAutoNext = NodeTable.bAutoNext
    end
  end
  if self.AnimActionOverNodeData then
    for NodeContentID, NodeContentInfo in pairs(self.AnimActionOverNodeData) do
      if NodeContentID == self.CurrentNode then
        NodeContentInfo.Played = not bIsJump
        for _, SpeakerInfo in pairs(NodeContentInfo.SpeakersInfo) do
          SpeakerInfo.ReminLength = SpeakerInfo.FirstReminLength
        end
      end
    end
  end
  if self.BodyAnimationOverNodeData then
    for NodeContentID, NodeContentInfo in pairs(self.BodyAnimationOverNodeData) do
      if NodeContentID == self.CurrentNode then
        NodeContentInfo.Played = not bIsJump
        for _, SpeakerInfo in pairs(NodeContentInfo.SpeakersInfo) do
          SpeakerInfo.ReminLength = SpeakerInfo.FirstReminLength
        end
      end
    end
  end
  local NodeTable = self.NodeTable and self.NodeTable[self.CurrentNode]
  local NodeContent = NodeTable and self.NodeContentTable[NodeTable.NodeContent]
  local NodeContentTime = NodeContent and self:GetNodeContentTime(NodeContent) or 0
  self:StopCurrentNodeSequences()
  for _, DelayTimers in ipairs(self.DelayTimers) do
    for Timer, _ in pairs(DelayTimers) do
      if Timer:IsStart() and NodeContentTime > Timer.Time then
        self:ExecuteDelayTimerOnNodeEnd(Timer)
      end
      DelayTimers[Timer] = nil
    end
  end
  if self.bPreHideSkipState then
    self.bPreHideSkipState = false
    if not self.bForbidSkip and not self.ScenarioUISys:GetSkipState(self.DefaultUIStyle) then
      self:LogDetail("CScenarioPlayer:PostCurrentNodeEnd Reason=RestoreNodeSkip")
      self.ScenarioUISys:SetSkipState(true, self.DefaultUIStyle)
    end
  end
  if not self.bEnableViewLocation then
    return
  end
  self:RemoveNodeViewLocation(self.CurrentNode)
end

function CScenarioPlayer:SwitchDisableStateCOneShotOut()
  if self.InstanceConfigTable and self.InstanceConfigTable[1] and self.InstanceConfigTable[1].bOverrideOneShotOutPOIVisible == true then
    self.ScenarioSys:SwitchPOIVisibility(_SP.DataManager.DataEnumTypeConfig.ScenarioPhasePOI.COneShotOut, self.InstanceConfigTable[1].OneShotOutVisiblePOIs or {})
  else
    self.ScenarioSys:SwitchPOIVisibility(_SP.DataManager.DataEnumTypeConfig.ScenarioPhasePOI.COneShotOut)
  end
end

function CScenarioPlayer:OneShotOutPreStart(bForce)
  if self.CameraTransitionOutCurveID == nil or 0 == self.CameraTransitionOutCurveID then
    return
  end
  if self.OneShotOutPreStartFinished == true then
    return
  end
  if nil == self.LastNormalNodeID then
    self.LastNormalNodeID = self:GetNodeIDBeforeScenarioEnd()
  end
  if (nil == self.CurrentNode or self.LastNormalNodeID ~= self.CurrentNode) and (nil == bForce or false == bForce) then
    return
  end
  local NodeContent = self:GetNodeContentByScenarioStart()
  if nil == NodeContent then
    return
  end
  if nil == NodeContent.CharacterPosition or nil == NodeContent.CharacterRotation then
    return
  end
  if NodeContent.CharacterPosition:IsNearlyZero() then
    return
  end
  self.ScenarioSys:RoleInScenarioStatusChange(self.ScenarioSys.RoleInScenarioStatus.OneShotOutPreStart, false, false, NodeContent.CharacterPosition, NodeContent.CharacterRotation)
  self.OneShotOutPreStartFinished = true
end

function CScenarioPlayer:OneShotOutEnd()
  self.ScenarioSys:RoleInScenarioStatusChange(self.ScenarioSys.RoleInScenarioStatus.OneShotOutEnd)
end

function CScenarioPlayer:GetNodeContentByScenarioStart()
  if self.NodeContentTable == nil or nil == self.NodeTable then
    return nil
  end
  for _, NodeContent in pairs(self.NodeContentTable) do
    local ID = NodeContent.ID
    if self.NodeTable[ID] and self.NodeTable[ID].NodeDriveType == _SP.DataManager.DataEnumTypeConfig.NodeDriveType.ScenarioStart then
      return NodeContent
    end
  end
  return nil
end

function CScenarioPlayer:GetNodeIDBeforeScenarioEnd()
  if not self.NodeTable then
    return nil
  end
  for NodeID, Node in pairs(self.NodeTable) do
    if Node.NodeContentType == _SP.DataManager.DataEnumTypeConfig.NodeContentType.Normal then
      local NextNodes = Node.NextNodes
      if NextNodes then
        for _, NextNodeID in ipairs(NextNodes) do
          local NextNode = self.NodeTable[NextNodeID]
          if NextNode and NextNode.NodeContentType == _SP.DataManager.DataEnumTypeConfig.NodeContentType.ScenarioEnd then
            return NodeID
          end
        end
      end
    end
  end
  return nil
end

return CScenarioPlayer
