local SMC_Common_TaskAudioPersistent = {}
SMC_Common_TaskAudioPersistent.SupportedSystemTypes = {
  [_SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType.TaskAudioState] = true,
  [_SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType.TaskAudio3D] = true,
  [_SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType.TaskAudioEffect] = true
}
SMC_Common_TaskAudioPersistent.AudioIDSeparator = "#"
SMC_Common_TaskAudioPersistent.AudioTagCreate = "TaskAudio_Create"
SMC_Common_TaskAudioPersistent.AudioTagDestroy = "TaskAudio_Destroy"
return SMC_Common_TaskAudioPersistent
