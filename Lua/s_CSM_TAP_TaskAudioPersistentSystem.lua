local s_CSM_TAP_TaskAudioPersistentSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

local function MakeTaskKey(TaskType, TaskID)
  return string.format("%s_%s", tostring(TaskType), tostring(TaskID))
end

local function MakeMusicKey(TaskType, TaskID, Index)
  return string.format("Task:Persistent:%s:%s:%s", tostring(TaskType), tostring(TaskID), tostring(Index))
end

function s_CSM_TAP_TaskAudioPersistentSystem:OnConstruct()
  self.TaskInfoSystem = nil
  self.CreateBindID = nil
  self.DestroyBindID = nil
  self.TrackTaskChangeBindID = nil
  self.TaskNavModule = nil
  self.AudioModule = nil
  self.ActiveAudioState = {}
  self.AcquiredMusicKeys = {}
  self.ActiveAudioEffect = {}
  self.TrackedTaskID = {}
  local TaskModule = self:GetOtherSubModule("GameTaskSystem")
  if nil ~= TaskModule then
    self.TaskInfoSystem = TaskModule:GetSubModuleSystem("TaskInfoSystem")
    if self.TaskInfoSystem ~= nil then
      self.CreateBindID = self.TaskInfoSystem.MultiCastDelegate_OnTaskPersistentCreate:Register(self, self._OnTaskPersistentCreate)
      self.DestroyBindID = self.TaskInfoSystem.MultiCastDelegate_OnTaskPersistentDestroy:Register(self, self._OnTaskPersistentDestroy)
    end
  end
end

function s_CSM_TAP_TaskAudioPersistentSystem:OnInitialize()
  self.AudioModule = self:GetOtherSubModule("AudioSystem")
  local TaskNavModule = self:GetOtherSubModule("TaskNavModule")
  if nil == TaskNavModule then
    return
  end
  self.TaskNavModule = TaskNavModule
  self.TrackTaskChangeBindID = TaskNavModule:RegisterOnTrackTaskChange_All(self, self._OnTrackTaskChange)
  local QuestMainType = _SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain
  local POIQuestType = _SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest
  self.TrackedTaskID[QuestMainType] = TaskNavModule:GetCurTrackTaskID()
  self.TrackedTaskID[POIQuestType] = TaskNavModule:GetCurTrackTaskID_POI()
  self:_PlayStartAudioOnTrack(QuestMainType, self.TrackedTaskID[QuestMainType])
  self:_PlayStartAudioOnTrack(POIQuestType, self.TrackedTaskID[POIQuestType])
end

function s_CSM_TAP_TaskAudioPersistentSystem:OnUnInitialize()
  for musicKey in pairs(self.AcquiredMusicKeys) do
    self:_ReleaseTaskMusic(musicKey, "ModuleUnload")
  end
  self:_PlayTaskAudioEffectEndOnUnload()
  if self.AudioModule ~= nil then
    self.AudioModule:StopAllTaskControlledAudio()
  end
  self.AudioModule = nil
  if nil ~= self.TaskInfoSystem then
    if nil ~= self.CreateBindID then
      self.TaskInfoSystem.MultiCastDelegate_OnTaskPersistentCreate:UnRegister(self.CreateBindID)
      self.CreateBindID = nil
    end
    if nil ~= self.DestroyBindID then
      self.TaskInfoSystem.MultiCastDelegate_OnTaskPersistentDestroy:UnRegister(self.DestroyBindID)
      self.DestroyBindID = nil
    end
    self.TaskInfoSystem = nil
  end
  if nil ~= self.TaskNavModule and nil ~= self.TrackTaskChangeBindID then
    self.TaskNavModule:UnRegisterOnTrackTaskChange_All(self.TrackTaskChangeBindID)
  end
  self.TrackTaskChangeBindID = nil
  self.TaskNavModule = nil
  self.ActiveAudioState = {}
  self.AcquiredMusicKeys = {}
  self.ActiveAudioEffect = {}
  self.TrackedTaskID = {}
end

function s_CSM_TAP_TaskAudioPersistentSystem:_OnTaskPersistentCreate(Data)
  if nil == Data or not self.SubModuleConfig.SupportedSystemTypes[Data.SystemType] then
    return
  end
  local SystemType = _SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType
  if Data.SystemType == SystemType.TaskAudioState then
    self:_OnTaskAudioStateCreate(Data)
  elseif Data.SystemType == SystemType.TaskAudioEffect then
    self:_OnTaskAudioEffectCreate(Data)
  elseif Data.SystemType == SystemType.TaskAudio3D then
    self:_StartTaskAudio3D(Data)
  end
end

function s_CSM_TAP_TaskAudioPersistentSystem:_OnTaskPersistentDestroy(Data, DestroyReason)
  if nil == Data or not self.SubModuleConfig.SupportedSystemTypes[Data.SystemType] then
    return
  end
  local SystemType = _SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType
  if Data.SystemType == SystemType.TaskAudioState then
    self:_OnTaskAudioStateDestroy(Data, DestroyReason)
  elseif Data.SystemType == SystemType.TaskAudioEffect then
    self:_OnTaskAudioEffectDestroy(Data, DestroyReason)
  elseif Data.SystemType == SystemType.TaskAudio3D then
    self:_StopTaskAudio3D(Data)
  end
end

function s_CSM_TAP_TaskAudioPersistentSystem:_OnTaskAudioStateCreate(Data)
  local TaskKey = MakeTaskKey(Data.TaskType, Data.TaskID)
  self.ActiveAudioState[TaskKey] = self.ActiveAudioState[TaskKey] or {}
  self.ActiveAudioState[TaskKey][Data.Index] = {
    ObjectParam = Data.ObjectParam,
    ObjectParam2 = Data.ObjectParam2
  }
  local bTaskTracked = self:_IsTaskTracked(Data.TaskType, Data.TaskID)
  if not bTaskTracked then
    _SP.Logger.Log(string.format("s_CSM_TAP_TaskAudioPersistentSystem:_OnTaskAudioStateCreate skip audio, TaskType=%s TaskID=%s Index=%s TaskTracked=%s", tostring(Data.TaskType), tostring(Data.TaskID), tostring(Data.Index), tostring(bTaskTracked)))
    return
  end
  self:_AcquireTaskMusic(MakeMusicKey(Data.TaskType, Data.TaskID, Data.Index), Data.ObjectParam)
end

function s_CSM_TAP_TaskAudioPersistentSystem:_OnTaskAudioStateDestroy(Data, DestroyReason)
  local TaskKey = MakeTaskKey(Data.TaskType, Data.TaskID)
  local ActiveParam = self.ActiveAudioState[TaskKey]
  if nil ~= ActiveParam then
    ActiveParam[Data.Index] = nil
    if nil == next(ActiveParam) then
      self.ActiveAudioState[TaskKey] = nil
    end
  end
  self:_ReleaseTaskMusic(MakeMusicKey(Data.TaskType, Data.TaskID, Data.Index), "ObjectDestroyed")
end

function s_CSM_TAP_TaskAudioPersistentSystem:_OnTaskAudioEffectCreate(Data)
  local TaskKey = MakeTaskKey(Data.TaskType, Data.TaskID)
  self.ActiveAudioEffect[TaskKey] = self.ActiveAudioEffect[TaskKey] or {}
  local AudioInfo = {
    ObjectParam = Data.ObjectParam,
    ObjectParam2 = Data.ObjectParam2,
    bEffectOn = false
  }
  self.ActiveAudioEffect[TaskKey][Data.Index] = AudioInfo
  local bTaskTracked = self:_IsTaskTracked(Data.TaskType, Data.TaskID)
  if not bTaskTracked then
    _SP.Logger.Log(string.format("s_CSM_TAP_TaskAudioPersistentSystem:_OnTaskAudioEffectCreate skip audio, TaskType=%s TaskID=%s Index=%s TaskTracked=%s", tostring(Data.TaskType), tostring(Data.TaskID), tostring(Data.Index), tostring(bTaskTracked)))
    return
  end
  self:_PlayTaskSfx(Data.ObjectParam, self.SubModuleConfig.AudioTagCreate)
  AudioInfo.bEffectOn = true
end

function s_CSM_TAP_TaskAudioPersistentSystem:_OnTaskAudioEffectDestroy(Data, DestroyReason)
  local TaskKey = MakeTaskKey(Data.TaskType, Data.TaskID)
  local ActiveParam = self.ActiveAudioEffect[TaskKey]
  local AudioInfo = ActiveParam and ActiveParam[Data.Index]
  if nil ~= ActiveParam then
    ActiveParam[Data.Index] = nil
    if nil == next(ActiveParam) then
      self.ActiveAudioEffect[TaskKey] = nil
    end
  end
  if nil ~= AudioInfo and AudioInfo.bEffectOn then
    self:_PlayTaskSfx(Data.ObjectParam2, self.SubModuleConfig.AudioTagDestroy)
    AudioInfo.bEffectOn = false
  end
end

function s_CSM_TAP_TaskAudioPersistentSystem:_OnTrackTaskChange(TaskType, TaskID)
  local OldTaskID = self.TrackedTaskID[TaskType]
  if nil ~= OldTaskID and OldTaskID ~= TaskID then
    self:_PlayEndAudioOnUntrack(TaskType, OldTaskID)
  end
  self.TrackedTaskID[TaskType] = TaskID
  if nil == TaskID or OldTaskID == TaskID then
    return
  end
  self:_PlayStartAudioOnTrack(TaskType, TaskID)
end

function s_CSM_TAP_TaskAudioPersistentSystem:_PlayStartAudioOnTrack(TaskType, TaskID)
  if nil == TaskID then
    return
  end
  local TaskKey = MakeTaskKey(TaskType, TaskID)
  local ActiveParam = self.ActiveAudioState[TaskKey]
  if nil ~= ActiveParam then
    for Index, AudioInfo in pairs(ActiveParam) do
      self:_AcquireTaskMusic(MakeMusicKey(TaskType, TaskID, Index), AudioInfo.ObjectParam)
    end
  end
  local EffectParam = self.ActiveAudioEffect[TaskKey]
  if nil ~= EffectParam then
    for _, AudioInfo in pairs(EffectParam) do
      self:_PlayTaskSfx(AudioInfo.ObjectParam, self.SubModuleConfig.AudioTagCreate)
      AudioInfo.bEffectOn = true
    end
  end
end

function s_CSM_TAP_TaskAudioPersistentSystem:_PlayEndAudioOnUntrack(TaskType, TaskID)
  local TaskKey = MakeTaskKey(TaskType, TaskID)
  local ActiveParam = self.ActiveAudioState[TaskKey]
  if nil ~= ActiveParam then
    for Index in pairs(ActiveParam) do
      self:_ReleaseTaskMusic(MakeMusicKey(TaskType, TaskID, Index), "TaskUntracked")
    end
  end
  local EffectParam = self.ActiveAudioEffect[TaskKey]
  if nil ~= EffectParam then
    for _, AudioInfo in pairs(EffectParam) do
      if AudioInfo.bEffectOn then
        self:_PlayTaskSfx(AudioInfo.ObjectParam2, self.SubModuleConfig.AudioTagDestroy)
        AudioInfo.bEffectOn = false
      end
    end
  end
end

function s_CSM_TAP_TaskAudioPersistentSystem:_PlayTaskAudioEffectEndOnUnload()
  for TaskKey, EffectParam in pairs(self.ActiveAudioEffect) do
    for Index, AudioInfo in pairs(EffectParam) do
      if AudioInfo.bEffectOn then
        _SP.Logger.Log(string.format("s_CSM_TAP_TaskAudioPersistentSystem:_PlayTaskAudioEffectEndOnUnload play destroy audio, TaskKey=%s Index=%s", tostring(TaskKey), tostring(Index)))
        self:_PlayTaskSfx(AudioInfo.ObjectParam2, self.SubModuleConfig.AudioTagDestroy)
        AudioInfo.bEffectOn = false
      end
    end
  end
end

function s_CSM_TAP_TaskAudioPersistentSystem:_StartTaskAudio3D(Data)
  if self.AudioModule == nil or nil == Data.ObjectParam or Data.ObjectParam == "" then
    return
  end
  local InstanceIDs = _SP.SPUtil.split(tostring(Data.ObjectParam), self.SubModuleConfig.AudioIDSeparator, true)
  for _, InstanceIDString in ipairs(InstanceIDs) do
    local InstanceID = tonumber(InstanceIDString)
    if InstanceID and InstanceID > 0 then
      self.AudioModule:PlayTaskControlledAudio(InstanceID)
    end
  end
end

function s_CSM_TAP_TaskAudioPersistentSystem:_StopTaskAudio3D(Data)
  if self.AudioModule == nil or nil == Data.ObjectParam or Data.ObjectParam == "" then
    return
  end
  local InstanceIDs = _SP.SPUtil.split(tostring(Data.ObjectParam), self.SubModuleConfig.AudioIDSeparator, true)
  for _, InstanceIDString in ipairs(InstanceIDs) do
    local InstanceID = tonumber(InstanceIDString)
    if InstanceID and InstanceID > 0 then
      self.AudioModule:StopTaskControlledAudio(InstanceID)
    end
  end
end

function s_CSM_TAP_TaskAudioPersistentSystem:_IsTaskTracked(TaskType, TaskID)
  local TaskNavSystem = self:_GetTaskNavSystem(TaskType)
  if nil == TaskNavSystem then
    return false
  end
  return TaskNavSystem:GetCurTrackTaskID() == TaskID
end

function s_CSM_TAP_TaskAudioPersistentSystem:_GetTaskNavSystem(TaskType)
  if self.TaskNavModule == nil then
    return nil
  end
  if TaskType == _SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest then
    return self.TaskNavModule:GetSubModuleSystem("TaskNavSystem_POI")
  end
  return self.TaskNavModule:GetSubModuleSystem("TaskNavSystem")
end

function s_CSM_TAP_TaskAudioPersistentSystem:_ParseAudioIDs(AudioParam)
  local AudioIDs = {}
  for _, AudioIDString in ipairs(_SP.SPUtil.split(tostring(AudioParam or ""), self.SubModuleConfig.AudioIDSeparator, true)) do
    local AudioID = tonumber(AudioIDString)
    if AudioID and AudioID > 0 then
      table.insert(AudioIDs, AudioID)
    end
  end
  return AudioIDs
end

function s_CSM_TAP_TaskAudioPersistentSystem:_PlayTaskSfx(AudioParam, Tag)
  for _, AudioID in ipairs(self:_ParseAudioIDs(AudioParam)) do
    _SP.AudioUtil.PlayAudioAt2DSync(AudioID, Tag)
  end
end

function s_CSM_TAP_TaskAudioPersistentSystem:_AcquireTaskMusic(MusicKey, AudioParam)
  local AudioIDs = self:_ParseAudioIDs(AudioParam)
  if #AudioIDs > 0 then
    _SP.MusicManager:Acquire(MusicKey, {State = AudioIDs}, self.SubModuleConfig.AudioTagCreate)
    self.AcquiredMusicKeys[MusicKey] = true
  end
end

function s_CSM_TAP_TaskAudioPersistentSystem:_ReleaseTaskMusic(MusicKey, Reason)
  _SP.Logger.Log(string.format("s_CSM_TAP_TaskAudioPersistentSystem:_ReleaseTaskMusic release music, MusicKey=%s Tag=%s Reason=%s", tostring(MusicKey), tostring(self.SubModuleConfig.AudioTagDestroy), tostring(Reason)))
  _SP.MusicManager:Release(MusicKey, self.SubModuleConfig.AudioTagDestroy, Reason)
  self.AcquiredMusicKeys[MusicKey] = nil
end

return s_CSM_TAP_TaskAudioPersistentSystem
