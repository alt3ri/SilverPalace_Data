local s_CSM_HRUI_RiderUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_HRUI_RiderUI:OnConstruct(waitingList)
  self.hasPreloadSequences = false
end

function s_CSM_HRUI_RiderUI:OnInitialize(waitingList)
  self.SystemFunctionHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.HorseRaceRiderUI)
  if self.SystemFunctionHandle then
    self.SystemFunctionHandle:RegisterOnSystemFunctionActive(self, self.OnSystemFuncActive)
    self.SystemFunctionHandle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFuncDeActive)
    self.SystemFunctionHandle:RegisterOnSystemFunctionLoad(self, self.OnSystemFunctionLoad)
    self.SystemFunctionHandle:RegisterOnSystemFunctionUnLoad(self, self.OnSystemFunctionUnLoad)
  end
  self.Data_Module = self:GetOtherSubModule("HorseRace")
end

function s_CSM_HRUI_RiderUI:InitData()
  self.CurListTypeIndex = -1
  self.CurRiderCharacterId = self.Data_Module:GetLastRiderCharacterID() or 0
  self.CurRiderCharacterIndex = 0
  self.CurHorseId = 0
  self.CurHorseIndex = 0
  self.CurSaddleId = 0
  self.CurSaddleIndex = 0
  self:InitLimitCharacterIDList()
  self:InitCharacterList()
  self:InitHorseList()
  self:InitSaddleList()
end

function s_CSM_HRUI_RiderUI:OnInitializeNetworkData(waitingList)
end

function s_CSM_HRUI_RiderUI:OnActive()
end

function s_CSM_HRUI_RiderUI:OnClear(waitingList)
  self:ClearAsset(waitingList)
end

function s_CSM_HRUI_RiderUI:OnUnInitialize()
  if self.SystemFunctionHandle then
    self.SystemFunctionHandle:UnRegisterOnSystemFunctionActive()
    self.SystemFunctionHandle:UnRegisterOnSystemFunctionDeActive()
    self.SystemFunctionHandle:UnRegisterOnSystemFunctionLoad()
    self.SystemFunctionHandle:UnRegisterOnSystemFunctionUnLoad()
    self.SystemFunctionHandle = nil
  end
end

function s_CSM_HRUI_RiderUI:OnSystemFuncActive(Params)
  self.SwitcherHandle = Params.SwitcherHandle
  _SP.Logger.Log("s_CSM_HRUI_RiderUI:OnSystemFuncActive")
  self.Data_Module:PlayHorseRaceSequence()
  self:ChangeDisplayCharacterByCharID(self.CurRiderCharacterId)
  self.ParentSubModule:OpenWidget("SelectRider")
end

function s_CSM_HRUI_RiderUI:OnSystemFuncDeActive(Params)
  _SP.Logger.Log("s_CSM_HRUI_RiderUI:OnSystemFuncDeActive")
  self.ParentSubModule:CloseWidget("SelectRider")
  self.Data_Module:SaveLastRiderCharacterID(self.CurRiderCharacterId)
end

function s_CSM_HRUI_RiderUI:OnSystemFunctionLoad(Params, waitingList)
  self:InitData()
  self:InitAsset(waitingList)
end

function s_CSM_HRUI_RiderUI:OnSystemFunctionUnLoad(Params)
  self.Data_Module:StopHorseRaceSequence()
  self.hasPreloadSequences = false
end

function s_CSM_HRUI_RiderUI:TryExitSystem()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

function s_CSM_HRUI_RiderUI:InitCharacterList()
  self.CharacterIdListSort = {}
  self.CharacterInfoList = {}
  local IndexN = 0
  local HorseRaceTrackUISys = self.ParentSubModule:GetSubModuleSystem("HorseRaceTrackUISys")
  local IsTaskTrack = HorseRaceTrackUISys:GetIsTaskTrack()
  if IsTaskTrack then
    local CliTrackInfo = HorseRaceTrackUISys:GetCliTrackInfoByCurID()
    self:InitCharacterListWithTask(CliTrackInfo)
    return
  end
  local CharacterInfoList = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.CharacterData:GetCharacterList()
  for key, data in pairs(CharacterInfoList) do
    if not self.CharacterInfoList[data.character_id] then
      self.CharacterInfoList[data.character_id] = {
        character_id = data.character_id,
        level = data.level,
        element_type = data.Element_Type,
        rare_type = data.Rare_Type
      }
      IndexN = IndexN + 1
      self.CharacterIdListSort[IndexN] = data.character_id
    end
  end
  table.sort(self.CharacterIdListSort, function(a, b)
    if self.CharacterInfoList[a].level == self.CharacterInfoList[b].level then
      if self.CharacterInfoList[a].rare_type == self.CharacterInfoList[b].rare_type then
        if self.CharacterInfoList[a].element_type == self.CharacterInfoList[b].element_type then
          return self.CharacterInfoList[a].character_id < self.CharacterInfoList[b].character_id
        else
          return self.CharacterInfoList[a].element_type > self.CharacterInfoList[b].element_type
        end
      else
        return self.CharacterInfoList[a].rare_type > self.CharacterInfoList[b].rare_type
      end
    else
      return self.CharacterInfoList[a].level > self.CharacterInfoList[b].level
    end
  end)
  for k, v in pairs(self.CharacterIdListSort) do
    if v == self.CurRiderCharacterId then
      self.CurRiderCharacterIndex = k
      break
    end
  end
end

function s_CSM_HRUI_RiderUI:InitCharacterListWithTask(CliTrackInfo)
  if CliTrackInfo then
    local CharacterId = self.CurRiderCharacterId
    if CliTrackInfo.DefaultRider then
      CharacterId = tonumber(CliTrackInfo.DefaultRider)
      CharacterId = math.floor(CharacterId)
    end
    local CharacterInfo = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.CharacterData:GetCharacterDataByTID(CharacterId)
    if CharacterInfo then
      self.CharacterInfoList[CharacterId] = {
        character_id = CharacterId,
        level = CharacterInfo.level,
        element_type = CharacterInfo.Element_Type,
        rare_type = CharacterInfo.Rare_Type
      }
    else
      local P_CharacterTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterTable, CharacterId)
      self.CharacterInfoList[CharacterId] = {
        character_id = CharacterId,
        level = 0,
        element_type = P_CharacterTableInfo.Element_Type,
        rare_type = P_CharacterTableInfo.Rare_Type
      }
    end
    self.CharacterIdListSort[1] = CharacterId
    self.CurRiderCharacterId = CharacterId
    self.CurRiderCharacterIndex = 1
  end
end

function s_CSM_HRUI_RiderUI:InitHorseList()
  self.HorseIdListSort = {}
end

function s_CSM_HRUI_RiderUI:InitSaddleList()
  self.SaddleIdListSort = {}
end

function s_CSM_HRUI_RiderUI:GetCharactersCount()
  return #self.CharacterIdListSort
end

function s_CSM_HRUI_RiderUI:GetCharacterInfoByIndexN(ListIndexN)
  local CharacterID = self.CharacterIdListSort[ListIndexN]
  return self.CharacterInfoList[CharacterID]
end

function s_CSM_HRUI_RiderUI:ChangeDisplayCharacter(ListIndexN)
  local CharacterID = self.CharacterIdListSort[ListIndexN]
  if CharacterID then
    _SP.Logger.LogFormat("s_CSM_HRUI_RiderUI:ChangeDisplayCharacter ~  CharacterID: %q", CharacterID)
    self.CurRiderCharacterId = CharacterID
    self.CurRiderCharacterIndex = ListIndexN
    self:ChangeDisplayCharacterByCharID(CharacterID)
  end
end

function s_CSM_HRUI_RiderUI:ChangeDisplayCharacterByCharID(CharacterID)
  if not self.Data_Module or not CharacterID then
    _SP.Logger.LogWarn("s_CSM_HRUI_RiderUI:ChangeDisplayCharacterByCharID ~ Data_Module or CharacterID is nil")
    return
  end
  if self:IsBannedCharacter(CharacterID) then
    self.Data_Module:ChangeDisplayCharacter(0)
  else
    self.Data_Module:ChangeDisplayCharacter(CharacterID)
  end
end

function s_CSM_HRUI_RiderUI:ChangeDisplayHorse(ListIndexN)
  local HorseID = self.HorseIdListSort[ListIndexN]
  if HorseID then
    _SP.Logger.LogFormat("s_CSM_HRUI_RiderUI:ChangeDisplayHorse ~HorseID:%q", HorseID)
    self.CurHorseId = HorseID
    self.CurHorseIndex = ListIndexN
    self.Data_Module:ChangeDisplayHorse(HorseID)
  end
end

function s_CSM_HRUI_RiderUI:ChangeDisplaySaddle(ListIndexN)
  local SaddleId = self.SaddleIdListSort[ListIndexN]
  if SaddleId then
    _SP.Logger.LogFormat("s_CSM_HRUI_RiderUI:ChangeDisplaySaddle ~ SaddleId:%q ", SaddleId)
    self.CurSaddleId = 0
    self.CurSaddleIndex = 0
  end
end

function s_CSM_HRUI_RiderUI:SetCurListTypeIndex(ListTypeIndex)
  self.CurListTypeIndex = ListTypeIndex
end

function s_CSM_HRUI_RiderUI:GetCurListTypeIndex()
  return self.CurListTypeIndex
end

function s_CSM_HRUI_RiderUI:GetCurRiderCharacterId()
  return self.CurRiderCharacterId
end

function s_CSM_HRUI_RiderUI:GetCurRiderCharacterIndex()
  return self.CurRiderCharacterIndex
end

function s_CSM_HRUI_RiderUI:InitLimitCharacterIDList()
  self.BannedCharacterIDMap = {}
  local BannedCharacters = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HorseRaceConstConfig).BannedCharacters
  local arr = _SP.SPUtil.split(BannedCharacters, "#")
  for _, CharacterID in pairs(arr) do
    self.BannedCharacterIDMap[tonumber(CharacterID)] = true
  end
  return self.BannedCharacterIDMap
end

function s_CSM_HRUI_RiderUI:IsBannedCharacter(CharacterID)
  return self.BannedCharacterIDMap[CharacterID]
end

function s_CSM_HRUI_RiderUI:RequestJoinHorseTrack()
  if self.CurRiderCharacterId > 0 then
    local HorseRaceTrackUISys = self.ParentSubModule:GetSubModuleSystem("HorseRaceTrackUISys")
    local CurTrackID = HorseRaceTrackUISys:GetCurTrackID()
    self.Data_Module:RequestJoinHorseTrack(CurTrackID, self.CurRiderCharacterId)
    self:TrackDataReport_HorseRace_TrackChoice({track_id = CurTrackID})
  end
end

function s_CSM_HRUI_RiderUI:InitAsset(waitingList)
  if waitingList and not self.hasPreloadSequences then
    self.hasPreloadSequences = true
    self.Data_Module:OnPreloadSequences(waitingList)
  end
end

function s_CSM_HRUI_RiderUI:ClearAsset(waitingList)
  if waitingList then
    self.Data_Module:StopHorseRaceSequence()
    self.Data_Module:OnClearSequences(waitingList)
    self.hasPreloadSequences = false
  end
end

function s_CSM_HRUI_RiderUI:TrackDataReport_HorseRace_TrackChoice(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.track_id = tostring(Params.track_id or "")
  event_data.character_id = tostring(self.CurRiderCharacterId or "")
  local CharacterData = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.CharacterData
  local character_data = CharacterData:GetCharacterDataByTID(self.CurRiderCharacterId)
  if character_data then
    event_data.character_uid = tostring(character_data.inst_id)
  end
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Horse_Challenge, config.SubCategoryType.Track_Choice, event_data)
end

return s_CSM_HRUI_RiderUI
