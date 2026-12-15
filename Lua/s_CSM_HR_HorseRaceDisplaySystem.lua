local s_CSM_HR_HorseRaceDisplaySystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_HR_HorseRaceDisplaySystem:OnConstruct()
  self.LoadedSequenceHandleID = nil
  self.WaitingListHandle_LoadSequence = nil
  self.UnLoadedSequenceHandleID = nil
  self.WaitingListHandle_UnLoadSequence = nil
  self.Delegate_HorseRaceDisplayEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.SequenceEventHandleID = nil
end

function s_CSM_HR_HorseRaceDisplaySystem:OnInitialize()
  local SPSequenceManager = self:GetOtherSubModule("SPSequenceManager")
  local SPSequenceSystem = SPSequenceManager:GetSubModuleSystem("SPSequenceManager")
  local SubModuleCfg = self.ParentSubModule.SubModuleConfig
  local SequenceID = SubModuleCfg.SequenceID
  self.SequenceEventHandleID = SPSequenceSystem:RegisterSequenceEventDelegate(SequenceID, self, self.OnSequenceEventCallback)
end

function s_CSM_HR_HorseRaceDisplaySystem:OnUnInitialize()
  if self.Delegate_HorseRaceDisplayEvent then
    self.Delegate_HorseRaceDisplayEvent:RemoveAll()
    self.Delegate_HorseRaceDisplayEvent = nil
  end
  if self.SequenceEventHandleID then
    local SPSequenceManager = self:GetOtherSubModule("SPSequenceManager")
    local SPSequenceSystem = SPSequenceManager:GetSubModuleSystem("SPSequenceManager")
    local SubModuleCfg = self.ParentSubModule.SubModuleConfig
    local SequenceID = SubModuleCfg.SequenceID
    SPSequenceSystem:UnRegisterSequenceEventDelegate(SequenceID, self.SequenceEventHandleID)
    self.SequenceEventHandleID = nil
  end
end

function s_CSM_HR_HorseRaceDisplaySystem:OnSequenceEventCallback(...)
  self.Delegate_HorseRaceDisplayEvent:Broadcast(...)
end

function s_CSM_HR_HorseRaceDisplaySystem:OnPreloadSequences(WaitingList)
  local SubModuleCfg = self.ParentSubModule.SubModuleConfig
  local SPSequenceManager = self:GetOtherSubModule("SPSequenceManager")
  local SPSequenceSystem = SPSequenceManager:GetSubModuleSystem("SPSequenceManager")
  local SequenceID = SubModuleCfg.SequenceID
  local SubModulePath = self.ParentSubModule.SubModulePath
  if SPSequenceSystem:LoadSPSequence(SequenceID, SubModulePath) then
    if self.LoadedSequenceHandleID == nil then
      self.LoadedSequenceHandleID = SPSequenceSystem:RegisterSPSequenceLoadedCallback(SubModuleCfg.SequenceID, self, self.OnSPSequenceLoaded)
      self.WaitingListHandle_LoadSequence = WaitingList:RegisterWaitingList(SubModulePath .. tostring("LoadSequence"))
    end
  else
    self:OnSPSequenceLoaded(SequenceID)
  end
end

function s_CSM_HR_HorseRaceDisplaySystem:OnSPSequenceLoaded(SeqID)
  if self.WaitingListHandle_LoadSequence ~= nil then
    self.WaitingListHandle_LoadSequence:OnWaitingOver()
    self.WaitingListHandle_LoadSequence = nil
  end
  local SPSequenceManager = self:GetOtherSubModule("SPSequenceManager")
  local SPSequenceSystem = SPSequenceManager:GetSubModuleSystem("SPSequenceManager")
  local HandleID = self.LoadedSequenceHandleID
  if HandleID then
    SPSequenceSystem:UnRegisterSPSequenceLoadedCallback(SeqID, HandleID)
    self.LoadedSequenceHandleID = nil
  end
end

function s_CSM_HR_HorseRaceDisplaySystem:OnClearSequences(WaitingList)
  local SPSequenceManager = self:GetOtherSubModule("SPSequenceManager")
  local SPSequenceSystem = SPSequenceManager:GetSubModuleSystem("SPSequenceManager")
  local SubModuleCfg = self.ParentSubModule.SubModuleConfig
  local SequenceID = SubModuleCfg.SequenceID
  if SPSequenceSystem:UnLoadSPSequence(SequenceID) then
    if self.UnLoadedSequenceHandleID == nil then
      self.UnLoadedSequenceHandleID = SPSequenceSystem:RegisterSPSequenceUnloadedCallback(SequenceID, self, self.OnSPSequenceUnLoaded)
      self.WaitingListHandle_UnLoadSequence = WaitingList:RegisterWaitingList(self.ParentSubModule.SubModulePath .. tostring("UnLoadSequence"))
    end
  else
    self:OnSPSequenceUnLoaded(SequenceID)
  end
  self.Delegate_HorseRaceDisplayEvent:RemoveAll()
end

function s_CSM_HR_HorseRaceDisplaySystem:OnSPSequenceUnLoaded(SeqID)
  if self.WaitingListHandle_UnLoadSequence ~= nil then
    self.WaitingListHandle_UnLoadSequence:OnWaitingOver()
    self.WaitingListHandle_UnLoadSequence = nil
  end
  local SPSequenceManager = self:GetOtherSubModule("SPSequenceManager")
  local SPSequenceSystem = SPSequenceManager:GetSubModuleSystem("SPSequenceManager")
  local HandleID = self.UnLoadedSequenceHandleID
  if HandleID then
    SPSequenceSystem:UnRegisterSPSequenceUnloadedCallback(SeqID, HandleID)
    self.UnLoadedSequenceHandleID = nil
  end
end

function s_CSM_HR_HorseRaceDisplaySystem:ChangeDisplayCharacter(CharacterID)
  if not CharacterID then
    _SP.Logger.LogWarn("s_CSM_HR_HorseRaceDisplaySystem:ChangeDisplayCharacter: CharacterID is nil")
    return
  end
  local HorseRaceActorManager = self.ParentSubModule:GetSubModuleSystem("HorseRaceActorManager")
  if HorseRaceActorManager then
    HorseRaceActorManager:SetHorseRaceCharacter(CharacterID)
  end
end

function s_CSM_HR_HorseRaceDisplaySystem:ChangeDisplayHorse(HorseID)
  if not HorseID then
    _SP.Logger.LogWarn("s_CSM_HR_HorseRaceDisplaySystem:ChangeDisplayHorse: HorseID is nil")
    return
  end
  _SP.Logger.LogWarn("s_CSM_HR_HorseRaceDisplaySystem:ChangeDisplayHorse not implement yet. HorseID: %s", HorseID)
end

return s_CSM_HR_HorseRaceDisplaySystem
