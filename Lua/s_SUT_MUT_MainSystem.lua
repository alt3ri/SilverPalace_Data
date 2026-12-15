local s_SUT_MUT_MainSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local SequenceDebugTableId = 1

function s_SUT_MUT_MainSystem:OnConstruct()
  self.IsAssetPostLoadValidationEnabled = false
  self.SequenceManager = self.ParentSubModule.MainModule.SubModules.SPSequenceManager.SubSystems.SPSequenceManager
  if self.SequenceManager ~= nil then
    self.SequenceManager:EnableUnitTest()
  end
end

function s_SUT_MUT_MainSystem:OnInitialize()
  self.CurrentSequenceIdx = 0
  self.SPSequenceList = {}
  local NoonTimePeriod = 2
  local SunyWeather = 0
  self.ParentSubModule:GetOtherSubModule("TODModule"):SetTOD(NoonTimePeriod, SunyWeather)
  self.SequenceManager = self.ParentSubModule.MainModule.SubModules.SPSequenceManager.SubSystems.SPSequenceManager
  if self.SequenceManager ~= nil then
    self.OnSequenceStopBindID = self.SequenceManager:RegisterSPSequenceStopedCallback(self, self.OnSPSequenceStop)
    self.OnReceiveSequenceEventBindID = self.SequenceManager:RegisterSequenceEventDelegate_Deprecated(self, self.OnReceiveSPSequenceEvent)
  else
    _SP.Logger.LogWarn("[SequenceUnitTest] s_SUT_MUT_MainSystem:OnInitialize SequenceManager is nil!")
  end
  self.TestTBCharacter = {}
end

function s_SUT_MUT_MainSystem:OnUnInitialize()
  if self.SequenceManager ~= nil then
    if nil ~= self.LastLoadID and nil ~= self.LoadSequenceBindID then
      self.ParentSubModule.MainModule.SubModules.SPSequenceManager.SubSystems.SPSequenceManager:UnRegisterSPSequenceLoadedCallback(self.LastLoadID, self.LoadSequenceBindID)
      self.LastLoadID = nil
      self.LoadSequenceBindID = nil
    end
    self.ParentSubModule.MainModule.SubModules.SPSequenceManager.SubSystems.SPSequenceManager:UnRegisterSPSequenceStopedCallback()
    self.OnSequenceStopBindID = nil
    self.ParentSubModule.MainModule.SubModules.SPSequenceManager:UnRegisterSequenceEventDelegate_Deprecated(self.OnReceiveSequenceEventBindID)
    self.OnReceiveSequenceEventBindID = nil
  end
  self.SequenceManager = nil
end

function s_SUT_MUT_MainSystem:OnCoreTick()
  if self.PlaybackPosition ~= nil and self.ParentSubModule.MainModule.SubModules.SPSequenceManager.SubSystems.SPSequenceManager:GetCurrentPlayingExclusiveSPSequenceID() == self.CurrentSequenceIdx then
    local FrameNumber = tonumber(self.PlaybackPosition)
    if nil ~= FrameNumber and FrameNumber > 0 then
      _SP.Logger:Log(string.format("[SequenceUnitTest] PlaybackPosition: %d", FrameNumber))
      self.ParentSubModule.MainModule.SubModules.SPSequenceManager.SubSystems.SPSequenceManager:UnitTest_SetPlaybackPosition(FrameNumber)
    end
    self.PlaybackPosition = nil
  end
end

function s_SUT_MUT_MainSystem:GetTestCharacter(CharacterID)
  if self.TestTBCharacter ~= nil and self.TestTBCharacter[CharacterID] ~= nil then
    return self.TestTBCharacter[CharacterID]
  else
    local CharacterClass = UE.LoadClass(self.SubModuleConfig.TB_TestCharacterClass)
    local World = _SP.GetWorld()
    local tmpCharacter = World:SpawnActor(CharacterClass, nil, UE.ESpawnActorCollisionHandlingMethod.AlwaysSpawn, self, self)
    if nil ~= tmpCharacter and nil ~= tmpCharacter.Mesh then
      tmpCharacter.Mesh:SetShadowGroupId(CharacterID + 10000)
      tmpCharacter.Mesh.SeqLightMatchTag = tostring(CharacterID + 10000)
      tmpCharacter:SetID(CharacterID)
    end
    self.TestTBCharacter[CharacterID] = tmpCharacter
    return tmpCharacter
  end
end

function s_SUT_MUT_MainSystem:TryGetSPSequenceAnchor(SequenceID)
  local Location, Rotation
  if self.NextAnchorLocation ~= nil and nil ~= self.NextAnchorRotation then
    Location = self.NextAnchorLocation
    Rotation = self.NextAnchorRotation
    self.NextAnchorLocation = nil
    self.NextAnchorRotation = nil
  else
    local SequenceDebugTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SequenceUnitTestDebugTable)
    if nil ~= SequenceDebugTable and nil ~= SequenceDebugTable[SequenceID] then
      Location = _SP.TypeConversion.toUEVector(SequenceDebugTable[SequenceID].AnchorPosition)
      Rotation = _SP.TypeConversion.toUERotator(SequenceDebugTable[SequenceID].AnchorRotation)
    else
      _SP.Logger:Log(string.format("[SequenceUnitTest] Found no debug data for Sequence %d", SequenceID))
    end
  end
  return Location, Rotation
end

function s_SUT_MUT_MainSystem:SetUpNextAnchor()
  local RoleManagerModule = self.ParentSubModule.MainModule.SubModules.RoleManager
  if nil == RoleManagerModule then
    _SP.Logger.LogWarn(string.format("s_SUT_MUT_MainSystem:SetUpNextAnchor RoleManagerModule is nil"))
    return
  end
  local FeetX, FeetY, FeetZ = RoleManagerModule:GetCurrentCharacterFeetLocation()
  local CharacterTransform = RoleManagerModule:GetCharacterTransform()
  if nil ~= CharacterTransform then
    self.NextAnchorLocation = UE.FVector(FeetX, FeetY, FeetZ)
    self.NextAnchorRotation = CharacterTransform.Rotation:ToRotator()
  end
end

function s_SUT_MUT_MainSystem:PlaySPSequence(SequenceID, PlaybackPosition)
  if self.CurrentSequenceIdx == SequenceID then
    return
  end
  self.CurrentSequenceIdx = SequenceID
  self.PlaybackPosition = PlaybackPosition
  self.RunningQTEHandle = -1
  if self:HasSPSequenceLoaded(SequenceID) then
    self:PlaySPSequenceInternal(SequenceID)
  else
    self:LoadSPSequence(SequenceID)
  end
end

function s_SUT_MUT_MainSystem:PlaySPEstatesSequence(SequenceID)
  self.PlayEstatesSequence = true
  self:PlaySPSequence(SequenceID)
end

function s_SUT_MUT_MainSystem:PauseSPSequence(SequenceID)
  self.ParentSubModule.MainModule.SubModules.SPSequenceManager.SubSystems.SPSequenceManager:PauseSPSequence(SequenceID)
end

function s_SUT_MUT_MainSystem:ResumeSPSequence(SequenceID)
  self.ParentSubModule.MainModule.SubModules.SPSequenceManager.SubSystems.SPSequenceManager:ResumeSPSequence(SequenceID)
end

function s_SUT_MUT_MainSystem:JumpToEvent(InSequenceID, EventID)
  self.ParentSubModule.MainModule.SubModules.SPSequenceManager:BScenario_JumpTo(InSequenceID, EventID, "UnitTest")
end

function s_SUT_MUT_MainSystem:BScenario_StartQTE(InSequenceID, QTEStartEventID, QTEFinishEventID)
  self.RunningQTEHandle = self.ParentSubModule.MainModule.SubModules.SPSequenceManager.SubSystems.SPSequenceManager:BScenario_StartQTE(InSequenceID, QTEStartEventID, QTEFinishEventID)
end

function s_SUT_MUT_MainSystem:BScenario_FinishQTE(InSequenceID)
  if self.ParentSubModule.MainModule.SubModules.SPSequenceManager.SubSystems.SPSequenceManager:BScenario_FinishQTE(InSequenceID, self.RunningQTEHandle) then
    self.RunningQTEHandle = -1
  end
end

function s_SUT_MUT_MainSystem:BScenario_BindCommonActor(InSequenceID, ActorID, BindID)
  local testCharacter = self:GetTestCharacter(ActorID)
  self.ParentSubModule.MainModule.SubModules.SPSequenceManager.SubSystems.SPSequenceManager:BScenario_BindCommonActor(InSequenceID, testCharacter, BindID)
end

function s_SUT_MUT_MainSystem:Unittest_Constellation_JumpTo(FromSlot, ToSlot)
  self.ParentSubModule.MainModule.SubModules.SPSequenceManager.SubSystems.SPSequenceManager:Constellation_JumpTo(FromSlot, ToSlot)
end

function s_SUT_MUT_MainSystem:BScenario_UnbindCommonActor(InSequenceID, BindID)
  self.ParentSubModule.MainModule.SubModules.SPSequenceManager.SubSystems.SPSequenceManager:BScenario_UnbindCommonActor(InSequenceID, BindID)
end

function s_SUT_MUT_MainSystem:OnSPSequenceLoaded(LoadedSequenceID)
  if self.SequenceManager ~= nil then
    local LoadBegin = self.SequenceManager:GetSPSequenceAsyncLoadBeginTime(LoadedSequenceID)
    local LoadEnd = self.SequenceManager:GetSPSequenceAsyncLoadEndTime(LoadedSequenceID)
    local LoadTime = self.SequenceManager:GetSPSequenceAsyncLoadTime(LoadedSequenceID)
    _SP.Logger:Log(string.format("[SequenceUnitTest] Load Sequence %d finished. StartTime: %f EndTime: %f TotalTime: %f", LoadedSequenceID, LoadBegin, LoadEnd, LoadTime))
    if self.IsAssetPostLoadValidationEnabled then
      self.SequenceManager:UnitTest_ValidateLoadedSequenceAsset(LoadedSequenceID)
    end
  end
  if self.CurrentSequenceIdx == LoadedSequenceID then
    self:PlaySPSequenceInternal(LoadedSequenceID)
  end
end

function s_SUT_MUT_MainSystem:OnSPSequenceStop(InSequenceID)
  self.CurrentSequenceIdx = 0
  self.RunningQTEHandle = -1
end

function s_SUT_MUT_MainSystem:OnReceiveSPSequenceEvent(EventID)
  _SP.Logger:Log(string.format("[SequenceUnitTest] Receive SPSequence Event [%d]", EventID))
end

function s_SUT_MUT_MainSystem:LoadSPSequence(SequenceID)
  self.ParentSubModule.MainModule.SubModules.SPSequenceManager.SubSystems.SPSequenceManager:LoadSPSequence(SequenceID, "UnitTest")
  if self.LastLoadID ~= nil and nil ~= self.LoadSequenceBindID then
    self.ParentSubModule.MainModule.SubModules.SPSequenceManager.SubSystems.SPSequenceManager:UnRegisterSPSequenceLoadedCallback(self.LastLoadID, self.LoadSequenceBindID)
  end
  self.LastLoadID = SequenceID
  self.LoadSequenceBindID = self.SequenceManager:RegisterSPSequenceLoadedCallback(SequenceID, self, self.OnSPSequenceLoaded)
end

function s_SUT_MUT_MainSystem:UnLoadSPSequence(SequenceID)
  self.ParentSubModule.MainModule.SubModules.SPSequenceManager.SubSystems.SPSequenceManager:UnLoadSPSequence(SequenceID)
end

function s_SUT_MUT_MainSystem:HideSPSequence(SequenceID)
  self.ParentSubModule.MainModule.SubModules.SPSequenceManager.SubSystems.SPSequenceManager:HideSPSequence(SequenceID)
end

function s_SUT_MUT_MainSystem:PlaySPSequenceInternal(SequenceID)
  if self.PlayEstatesSequence == true then
    local bFoundUIAnchor, NewWidgetLocation, NewWidgetRotation = self.ParentSubModule.MainModule.SubModules.SPSequenceManager.SubSystems.SPSequenceManager:PlaySPEstatesSequence(SequenceID)
    if bFoundUIAnchor then
      _SP.Logger:Log(string.format("[SequenceUnitTest] EState 3D UI Location is %s", tostring(NewWidgetLocation)))
      _SP.Logger:Log(string.format("[SequenceUnitTest] EState 3D UI Rotation is %s", tostring(NewWidgetRotation)))
    else
      _SP.Logger:LogError(string.format("[SequenceUnitTest] Can't find EState 3D UI Anchor in sequence [%d] ", SequenceID))
    end
    self.PlayEstatesSequence = nil
    self.HasBoughtEstate = nil
  else
    local Location, Rotation = self:TryGetSPSequenceAnchor(SequenceID)
    self.ParentSubModule.MainModule.SubModules.SPSequenceManager.SubSystems.SPSequenceManager:PlaySPSequence(SequenceID, Location, Rotation)
  end
end

function s_SUT_MUT_MainSystem:HasSPSequenceLoaded(SequenceID)
  return self.ParentSubModule.MainModule.SubModules.SPSequenceManager.SubSystems.SPSequenceManager:HasSPSequenceLoaded(SequenceID)
end

function s_SUT_MUT_MainSystem:ValidateSequenceConfigs()
  return self.ParentSubModule.MainModule.SubModules.SPSequenceManager.SubSystems.SPSequenceManager:UnitTest_ValidateSequenceConfigs()
end

function s_SUT_MUT_MainSystem:SetEnableAssetPostLoadValidation(Enabled)
  _SP.Logger:Log(string.format("[SequenceUnitTest] SetEnableAssetPostLoadValidation : %s", tostring(Enabled)))
  self.IsAssetPostLoadValidationEnabled = Enabled
end

function s_SUT_MUT_MainSystem:GetTeamBuilderAnchorLocations()
  if self.SequenceManager ~= nil then
    for SlotIndex = 1, 4 do
      local Location2D = self.SequenceManager:UnitTest_GetTeamBuilderAnchorLocation(SlotIndex)
      if nil ~= Location2D then
        _SP.Logger:Log(string.format("[SequenceUnitTest] Slot[%d] Location [%.2f,%.2f]", SlotIndex, Location2D.x, Location2D.y))
      end
    end
  end
end

function s_SUT_MUT_MainSystem:TeamBuilder_MainToSingle(SlotID, HeightID)
  _SP.Logger:Log(string.format("[SequenceUnitTest] TeamBuilder_MainToSingle to slot %s, height %s", tostring(SlotID), tostring(HeightID)))
  self.ParentSubModule.MainModule.SubModules.SPSequenceManager.SubSystems.SPSequenceManager:TeamBuilder_MainToSingle(SlotID, HeightID)
end

function s_SUT_MUT_MainSystem:TeamBuilder_SingleToMain(FromSlotID, FromHeightID)
  _SP.Logger:Log(string.format("[SequenceUnitTest] TeamBuilder_SingleToMain from Slot %s, Height %s", tostring(FromSlotID), tostring(FromHeightID)))
  self.ParentSubModule.MainModule.SubModules.SPSequenceManager.SubSystems.SPSequenceManager:TeamBuilder_SingleToMain(FromSlotID, FromHeightID)
end

function s_SUT_MUT_MainSystem:TeamBuilder_PlayIntro()
  _SP.Logger:Log(string.format("[SequenceUnitTest] TeamBuilder_PlayIntro"))
  self.ParentSubModule.MainModule.SubModules.SPSequenceManager.SubSystems.SPSequenceManager:TeamBuilder_PlayIntro()
end

function s_SUT_MUT_MainSystem:TeamBuilder_PlaySwitch()
  _SP.Logger:Log(string.format("[SequenceUnitTest] TeamBuilder_PlaySwitch"))
  self.ParentSubModule.MainModule.SubModules.SPSequenceManager.SubSystems.SPSequenceManager:TeamBuilder_PlaySwitch()
end

function s_SUT_MUT_MainSystem:TeamBuilder_ChangeHeight(SlotID, FromHeightID, ToHeightID)
  _SP.Logger:Log(string.format("[SequenceUnitTest] TeamBuilder_ChangeHeight"))
  self.ParentSubModule.MainModule.SubModules.SPSequenceManager.SubSystems.SPSequenceManager:TeamBuilder_ChangeHeight(SlotID, FromHeightID, ToHeightID)
end

function s_SUT_MUT_MainSystem:GMTeamBuilder_ChangeCharacter(CharacterID, SlotID)
  _SP.Logger:Log(string.format("[SequenceUnitTest] GMTeamBuilder_ChangeCharacter"))
  local tmpCharacter = self:GetTestCharacter(CharacterID)
  self.ParentSubModule.MainModule.SubModules.SPSequenceManager.SubSystems.SPSequenceManager:TeamBuilder_ChangeCharacter(tmpCharacter, SlotID)
end

function s_SUT_MUT_MainSystem:GMTeamBuilder_RemoveCharacter(SlotID)
  _SP.Logger:Log(string.format("[SequenceUnitTest] GMTeamBuilder_RemoveCharacter"))
  self.ParentSubModule.MainModule.SubModules.SPSequenceManager.SubSystems.SPSequenceManager:TeamBuilder_ChangeCharacter(nil, SlotID)
end

function s_SUT_MUT_MainSystem:HorseTeam_ObserveToMain()
  _SP.Logger:Log(string.format("[SequenceUnitTest] HorseTeam_ObserveToMain"))
  self.ParentSubModule.MainModule.SubModules.SPSequenceManager.SubSystems.SPSequenceManager:HorseTeam_ObserveToMain()
end

function s_SUT_MUT_MainSystem:HorseTeam_MainToObserve()
  _SP.Logger:Log(string.format("[SequenceUnitTest] HorseTeam_MainToObserve"))
  self.ParentSubModule.MainModule.SubModules.SPSequenceManager.SubSystems.SPSequenceManager:HorseTeam_MainToObserve()
end

function s_SUT_MUT_MainSystem:HorseTeam_SetPlayer()
  _SP.Logger:Log(string.format("[SequenceUnitTest] HorseTeam_SetPlayer"))
  local RoleManager = self.ParentSubModule.MainModule.SubModules.RoleManager.SubSystems.CharacterOperatorSystem.RoleManager
  if nil ~= RoleManager then
    local Character = RoleManager:Ca_GetCurrentCharacter()
    if nil ~= Character then
      Character:SetActorHiddenInGame(false)
    end
    self.ParentSubModule.MainModule.SubModules.SPSequenceManager.SubSystems.SPSequenceManager:HorseTeam_SetPlayer(Character)
  end
end

function s_SUT_MUT_MainSystem:HorseTeam_SetHorse()
  _SP.Logger:Log(string.format("[SequenceUnitTest] HorseTeam_SetHorse"))
  local RoleManager = self.ParentSubModule.MainModule.SubModules.RoleManager.SubSystems.CharacterOperatorSystem.RoleManager
  if nil ~= RoleManager then
    local Character = RoleManager:Ca_GetCurrentCharacter()
    if nil ~= Character then
      Character:SetActorHiddenInGame(false)
    end
    self.ParentSubModule.MainModule.SubModules.SPSequenceManager.SubSystems.SPSequenceManager:HorseTeam_SetHorse(Character)
  end
end

return s_SUT_MUT_MainSystem
