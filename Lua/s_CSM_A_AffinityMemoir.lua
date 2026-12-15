local s_CSM_A_AffinityMemoir = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_A_AffinityMemoir:OnConstruct()
  self.EventConfigByCharacterID = {}
  self.MemoirEventsByCharacterUID = {}
  self.MemoirEventIndex = {}
  self.OnMemoirEventsChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.bRequestedEventList = false
end

function s_CSM_A_AffinityMemoir:OnInitialize()
  self:_BuildEventConfigCache()
  local MsgType = _SP.MsgInfo.MsgType
  self.NetHandlerEventList = _SP.NetWork:RegisterNetHandler(MsgType.SC_RES_AFFINITY_MEMOIR_EVENT_LIST.cmd, self, self.OnRecvMemoirEventList)
  self.NetHandlerEventAdd = _SP.NetWork:RegisterNetHandler(MsgType.SC_AFFINITY_MEMOIR_EVENT_ADD_NTF.cmd, self, self.OnRecvMemoirEventAdd)
  self.NetHandlerReadEvent = _SP.NetWork:RegisterNetHandler(MsgType.SC_RES_AFFINITY_READ_MEMOIR_EVENT.cmd, self, self.OnRecvReadMemoirEvent)
  self.NetHandlerFavorite = _SP.NetWork:RegisterNetHandler(MsgType.SC_RES_AFFINITY_MEMOIR_FAVORITE.cmd, self, self.OnRecvMemoirFavorite)
  self.BindIDAllAffinityChanged = self.ParentSubModule:RegisterOnAllAffinityChanged(self, self.OnAllAffinityChanged)
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetHandlerReconnect = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.ReconnectAck, self, self.ReqMemoirEventList)
  local AffinityDataMap = self.ParentSubModule:GetAllAffinityDataMap()
  if AffinityDataMap then
    for _ in pairs(AffinityDataMap) do
      self:ReqMemoirEventList()
      break
    end
  end
end

function s_CSM_A_AffinityMemoir:OnUnInitialize()
  self.EventConfigByCharacterID = {}
  for _, Handle in pairs({
    self.NetHandlerEventList,
    self.NetHandlerEventAdd,
    self.NetHandlerReadEvent,
    self.NetHandlerFavorite,
    self.NetHandlerReconnect
  }) do
    if Handle then
      _SP.NetWork:UnRegisterNetHandler(Handle)
    end
  end
  self.NetHandlerEventList = nil
  self.NetHandlerEventAdd = nil
  self.NetHandlerReadEvent = nil
  self.NetHandlerFavorite = nil
  self.NetHandlerReconnect = nil
  if self.BindIDAllAffinityChanged then
    self.ParentSubModule:UnRegisterOnAllAffinityChanged(self.BindIDAllAffinityChanged)
    self.BindIDAllAffinityChanged = nil
  end
  self.MemoirEventsByCharacterUID = {}
  self.MemoirEventIndex = {}
  self.bRequestedEventList = false
  self.OnMemoirEventsChanged:RemoveAll()
end

function s_CSM_A_AffinityMemoir.CompareMemoirEvents(A, B)
  if A.CreateTime ~= B.CreateTime then
    return A.CreateTime > B.CreateTime
  end
  if A.EventType ~= B.EventType then
    return A.EventType < B.EventType
  end
  return A.RecordID < B.RecordID
end

function s_CSM_A_AffinityMemoir:_ParseEventTextConfig(ConfigRow, FieldName, EventType)
  local Value = tostring(ConfigRow[FieldName] or "")
  local ByParam = {}
  if string.find(Value, "=", 1, true) then
    for Segment in string.gmatch(Value .. "#", "(.-)#") do
      local ParamText, IDText = string.match(Segment, "^%s*(%d+)%s*=%s*(%d+)%s*$")
      local Param = tonumber(ParamText)
      local TextID = tonumber(IDText)
      if not (Param and not (Param <= 0) and TextID) or TextID <= 0 or ByParam[Param] then
        _SP.Logger.LogCfgError("C_AffinityEvent", ConfigRow.ID, FieldName, "[AffinityData][Memoir] invalid segment Event:%d Segment:%s", EventType, Segment)
      else
        ByParam[Param] = TextID
      end
    end
    return 0, ByParam
  end
  local TextID = tonumber(Value)
  if TextID and TextID > 0 and 0 == TextID % 1 then
    return TextID, ByParam
  end
  _SP.Logger.LogCfgError("C_AffinityEvent", ConfigRow.ID, FieldName, "[AffinityData][Memoir] invalid text ID Event:%d Value:%s", EventType, Value)
  return 0, ByParam
end

function s_CSM_A_AffinityMemoir:_BuildEventConfigCache()
  self.EventConfigByCharacterID = {}
  local TableType = _SP.DataManager.DBConfig.TableType.C_AffinityEvent
  if not TableType then
    _SP.Logger.LogWarn("[AffinityData][Memoir] C_AffinityEvent is not exported")
    return
  end
  local ConfigTable = _SP.DataManager:GetTable(TableType)
  if not ConfigTable then
    _SP.Logger.LogCfgError("C_AffinityEvent", nil, nil, "[AffinityData][Memoir] C_AffinityEvent is nil")
    return
  end
  local bMissingCharacterIDColumn = false
  for _, ConfigRow in pairs(ConfigTable) do
    local CharacterID = tonumber(ConfigRow.CharacterID)
    local EventType = tonumber(ConfigRow.Event)
    if ConfigRow.CharacterID == nil then
      if not bMissingCharacterIDColumn then
        _SP.Logger.LogCfgError("C_AffinityEvent", ConfigRow.ID, "CharacterID", "[AffinityData][Memoir] CharacterID column is not exported")
        bMissingCharacterIDColumn = true
      end
    elseif not CharacterID or CharacterID <= 0 or 0 ~= CharacterID % 1 then
      _SP.Logger.LogCfgError("C_AffinityEvent", ConfigRow.ID, "CharacterID", "[AffinityData][Memoir] invalid CharacterID:%s", tostring(ConfigRow.CharacterID))
    elseif EventType and EventType > 0 then
      local ConfigByType = self.EventConfigByCharacterID[CharacterID]
      if not ConfigByType then
        ConfigByType = {}
        self.EventConfigByCharacterID[CharacterID] = ConfigByType
      end
      if nil ~= ConfigByType[EventType] then
        ConfigByType[EventType] = false
        _SP.Logger.LogCfgError("C_AffinityEvent", ConfigRow.ID, "Event", "[AffinityData][Memoir] duplicate CharacterID:%d Event:%d", CharacterID, EventType)
      else
        local Config = {
          ConfigID = ConfigRow.ID
        }
        Config.TitleID, Config.TitleByParam = self:_ParseEventTextConfig(ConfigRow, "Titles", EventType)
        Config.ContentID, Config.ContentByParam = self:_ParseEventTextConfig(ConfigRow, "Contents", EventType)
        ConfigByType[EventType] = Config
      end
    end
  end
end

function s_CSM_A_AffinityMemoir:_GetEventTextIDs(CharacterID, EventType, Param)
  if not CharacterID or CharacterID <= 0 then
    return 0, 0
  end
  local ConfigByType = self.EventConfigByCharacterID[CharacterID]
  local Config = ConfigByType and ConfigByType[EventType]
  if not Config then
    _SP.Logger.LogCfgError("C_AffinityEvent", nil, "Event", "[AffinityData][Memoir] missing event config CharacterID:%d EventType:%s Param:%s", CharacterID, tostring(EventType), tostring(Param))
    return 0, 0
  end
  local TitleID = Config.TitleID > 0 and Config.TitleID or Config.TitleByParam[Param]
  local ContentID = Config.ContentID > 0 and Config.ContentID or Config.ContentByParam[Param]
  if not TitleID or TitleID <= 0 then
    _SP.Logger.LogCfgError("C_AffinityEvent", Config.ConfigID, "Titles", "[AffinityData][Memoir] missing title CharacterID:%d EventType:%s Param:%s", CharacterID, tostring(EventType), tostring(Param))
  end
  if not ContentID or ContentID <= 0 then
    _SP.Logger.LogCfgError("C_AffinityEvent", Config.ConfigID, "Contents", "[AffinityData][Memoir] missing content CharacterID:%d EventType:%s Param:%s", CharacterID, tostring(EventType), tostring(Param))
  end
  return TitleID or 0, ContentID or 0
end

function s_CSM_A_AffinityMemoir:_BuildMemoirEventData(Msg)
  if not (Msg and Msg.char_uid and not (Msg.char_uid <= 0) and Msg.id) or Msg.id <= 0 then
    _SP.Logger.LogWarn("[AffinityData][Memoir] invalid event record CharacterUID:%s RecordID:%s", tostring(Msg and Msg.char_uid), tostring(Msg and Msg.id))
    return nil
  end
  local AffinityData = self.ParentSubModule:GetAffinityData(Msg.char_uid)
  local CharacterID = AffinityData and AffinityData.CharacterID or 0
  local EventType = Msg.event_type or 0
  local Param = Msg.param or 0
  local TitleID, ContentID = self:_GetEventTextIDs(CharacterID, EventType, Param)
  local Event = {
    CharacterUID = Msg.char_uid,
    CharacterID = CharacterID,
    RecordID = Msg.id,
    EventType = EventType,
    Param = Param,
    CreateTime = Msg.create_ts or 0,
    CompanionDays = Msg.companion_days or 0,
    TitleID = TitleID,
    ContentID = ContentID,
    bFavorite = Msg.is_favorite == true,
    bRead = true == Msg.is_read
  }
  return Event
end

function s_CSM_A_AffinityMemoir:_UpsertMemoirEvent(Event)
  local CharacterUID = Event.CharacterUID
  local Events = self.MemoirEventsByCharacterUID[CharacterUID]
  local Index = self.MemoirEventIndex[CharacterUID]
  if not Events then
    Events = {}
    Index = {}
    self.MemoirEventsByCharacterUID[CharacterUID] = Events
    self.MemoirEventIndex[CharacterUID] = Index
  end
  if Index[Event.RecordID] then
    for Position, OldEvent in ipairs(Events) do
      if OldEvent.RecordID == Event.RecordID then
        Events[Position] = Event
        break
      end
    end
  else
    Events[#Events + 1] = Event
  end
  Index[Event.RecordID] = Event
  table.sort(Events, s_CSM_A_AffinityMemoir.CompareMemoirEvents)
end

function s_CSM_A_AffinityMemoir:OnAllAffinityChanged()
  for CharacterUID, Events in pairs(self.MemoirEventsByCharacterUID) do
    local AffinityData = self.ParentSubModule:GetAffinityData(CharacterUID)
    if AffinityData then
      for _, Event in ipairs(Events) do
        Event.CharacterID = AffinityData.CharacterID or 0
        Event.TitleID, Event.ContentID = self:_GetEventTextIDs(Event.CharacterID, Event.EventType, Event.Param)
      end
      self.OnMemoirEventsChanged:Broadcast(CharacterUID)
    end
  end
  if not self.bRequestedEventList then
    local AffinityDataMap = self.ParentSubModule:GetAllAffinityDataMap()
    if AffinityDataMap then
      for _ in pairs(AffinityDataMap) do
        self:ReqMemoirEventList()
        break
      end
    end
  end
end

function s_CSM_A_AffinityMemoir:GetCurrentPlayerGender()
  local PlayerInfo = _SP.NetWork:GetPlayerInfo()
  return PlayerInfo and PlayerInfo.gender or nil
end

function s_CSM_A_AffinityMemoir:GetMemoirIconPathByGender(ConfigRow)
  if not ConfigRow then
    _SP.Logger.LogWarn("[AffinityData][Memoir] s_CSM_A_AffinityMemoir:GetMemoirIconPathByGender ConfigRow is nil")
    return ""
  end
  local PlayerGender = self:GetCurrentPlayerGender()
  if nil == PlayerGender then
    _SP.Logger.LogWarn("[AffinityData][Memoir] s_CSM_A_AffinityMemoir:GetMemoirIconPathByGender PlayerGender is nil")
    return ""
  elseif PlayerGender == _SP.MsgEnum.EnmGender.ENM_GENDER_FEMALE then
    return ConfigRow.FemaleIconPath or ""
  elseif PlayerGender == _SP.MsgEnum.EnmGender.ENM_GENDER_MALE then
    return ConfigRow.MaleIconPath or ""
  else
    _SP.Logger.LogWarn("[AffinityData][Memoir] s_CSM_A_AffinityMemoir:GetMemoirIconPathByGender PlayerGender is invalid:%s", tostring(PlayerGender))
    return ""
  end
end

function s_CSM_A_AffinityMemoir:RegisterOnMemoirEventsChanged(LuaObject, Callback, ...)
  return self.OnMemoirEventsChanged:Register(LuaObject, Callback, ...)
end

function s_CSM_A_AffinityMemoir:UnRegisterOnMemoirEventsChanged(BindID)
  self.OnMemoirEventsChanged:UnRegister(BindID)
end

function s_CSM_A_AffinityMemoir:ReqMemoirEventList()
  self.bRequestedEventList = true
  _SP.Logger.LogFormat("[AffinityData][Memoir] C->S CS_REQ_AFFINITY_MEMOIR_EVENT_LIST")
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_AFFINITY_MEMOIR_EVENT_LIST, {}, false, false, nil)
end

function s_CSM_A_AffinityMemoir:OnRecvMemoirEventList(Msg)
  if 0 ~= Msg.result then
    _SP.Logger.LogError("[AffinityData][Memoir] S->C SC_RES_AFFINITY_MEMOIR_EVENT_LIST Result:%d Count:%d", Msg.result, #(Msg.memoir_events or {}))
    self.ParentSubModule.AffinitySystem:ShowErrorCodeToast(Msg.result)
    return
  end
  _SP.Logger.LogFormat("[AffinityData][Memoir] S->C SC_RES_AFFINITY_MEMOIR_EVENT_LIST Result:0 Count:%d", #(Msg.memoir_events or {}))
  local OldEvents = self.MemoirEventsByCharacterUID
  self.MemoirEventsByCharacterUID = {}
  self.MemoirEventIndex = {}
  for _, EventMsg in ipairs(Msg.memoir_events or {}) do
    local Event = self:_BuildMemoirEventData(EventMsg)
    if Event then
      self:_UpsertMemoirEvent(Event)
    end
  end
  local ChangedUIDs = {}
  for CharacterUID in pairs(OldEvents) do
    ChangedUIDs[CharacterUID] = true
  end
  for CharacterUID in pairs(self.MemoirEventsByCharacterUID) do
    ChangedUIDs[CharacterUID] = true
  end
  for CharacterUID in pairs(ChangedUIDs) do
    self.OnMemoirEventsChanged:Broadcast(CharacterUID)
  end
end

function s_CSM_A_AffinityMemoir:OnRecvMemoirEventAdd(Msg)
  local EventMsg = Msg.memoir_event
  _SP.Logger.LogFormat("[AffinityData][Memoir] S->C SC_AFFINITY_MEMOIR_EVENT_ADD_NTF CharacterUID:%s RecordID:%s EventType:%s Param:%s", tostring(EventMsg and EventMsg.char_uid), tostring(EventMsg and EventMsg.id), tostring(EventMsg and EventMsg.event_type), tostring(EventMsg and EventMsg.param))
  local Event = self:_BuildMemoirEventData(EventMsg)
  if not Event then
    return
  end
  self:_UpsertMemoirEvent(Event)
  self.OnMemoirEventsChanged:Broadcast(Event.CharacterUID)
end

function s_CSM_A_AffinityMemoir:ReqReadMemoirEvent(CharacterUID, RecordIDs)
  if type(CharacterUID) ~= "number" or CharacterUID <= 0 or type(RecordIDs) ~= "table" or 0 == #RecordIDs then
    _SP.Logger.LogWarn("[AffinityData][Memoir] invalid read request CharacterUID:%s", tostring(CharacterUID))
    return false
  end
  for _, RecordID in ipairs(RecordIDs) do
    if type(RecordID) ~= "number" or RecordID <= 0 or 0 ~= RecordID % 1 then
      _SP.Logger.LogWarn("[AffinityData][Memoir] invalid read RecordID:%s", tostring(RecordID))
      return false
    end
  end
  _SP.Logger.LogFormat("[AffinityData][Memoir] C->S CS_REQ_AFFINITY_READ_MEMOIR_EVENT CharacterUID:%d RecordIDs:%s", CharacterUID, table.concat(RecordIDs, ","))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_AFFINITY_READ_MEMOIR_EVENT, {char_uid = CharacterUID, ids = RecordIDs}, false, false, nil)
  return true
end

function s_CSM_A_AffinityMemoir:OnRecvReadMemoirEvent(Msg)
  if 0 ~= Msg.result then
    _SP.Logger.LogError("[AffinityData][Memoir] S->C SC_RES_AFFINITY_READ_MEMOIR_EVENT Result:%d CharacterUID:%s ReadCount:%d", Msg.result, tostring(Msg.char_uid), #(Msg.read_ids or {}))
    self.ParentSubModule.AffinitySystem:ShowErrorCodeToast(Msg.result)
    return
  end
  local CharacterUID = Msg.char_uid
  local ReadIDs = Msg.read_ids or {}
  _SP.Logger.LogFormat("[AffinityData][Memoir] S->C SC_RES_AFFINITY_READ_MEMOIR_EVENT Result:0 CharacterUID:%s ReadIDs:%s", tostring(CharacterUID), table.concat(ReadIDs, ","))
  if not self.ParentSubModule.AffinitySystem:UpdateReadMemoirEvents(CharacterUID, ReadIDs) then
    return
  end
  local ReadSet = {}
  for _, RecordID in ipairs(ReadIDs) do
    ReadSet[RecordID] = true
  end
  for _, Event in ipairs(self.MemoirEventsByCharacterUID[CharacterUID] or {}) do
    Event.bRead = true == ReadSet[Event.RecordID]
  end
  self.OnMemoirEventsChanged:Broadcast(CharacterUID)
end

function s_CSM_A_AffinityMemoir:ReqMemoirFavorite(CharacterUID, RecordID, bFavorite)
  if type(CharacterUID) ~= "number" or CharacterUID <= 0 or type(RecordID) ~= "number" or RecordID <= 0 or 0 ~= RecordID % 1 or type(bFavorite) ~= "boolean" then
    _SP.Logger.LogWarn("[AffinityData][Memoir] invalid favorite request CharacterUID:%s RecordID:%s Favorite:%s", tostring(CharacterUID), tostring(RecordID), tostring(bFavorite))
    return false
  end
  _SP.Logger.LogFormat("[AffinityData][Memoir] C->S CS_REQ_AFFINITY_MEMOIR_FAVORITE CharacterUID:%d RecordID:%d Favorite:%s", CharacterUID, RecordID, tostring(bFavorite))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_AFFINITY_MEMOIR_FAVORITE, {
    char_uid = CharacterUID,
    id = RecordID,
    is_favorite = bFavorite
  }, false, false, nil)
  return true
end

function s_CSM_A_AffinityMemoir:OnRecvMemoirFavorite(Msg)
  if 0 ~= Msg.result then
    _SP.Logger.LogError("[AffinityData][Memoir] S->C SC_RES_AFFINITY_MEMOIR_FAVORITE Result:%d CharacterUID:%s RecordID:%s Favorite:%s", Msg.result, tostring(Msg.char_uid), tostring(Msg.id), tostring(Msg.is_favorite))
    self.ParentSubModule.AffinitySystem:ShowErrorCodeToast(Msg.result)
    return
  end
  _SP.Logger.LogFormat("[AffinityData][Memoir] S->C SC_RES_AFFINITY_MEMOIR_FAVORITE Result:0 CharacterUID:%s RecordID:%s Favorite:%s", tostring(Msg.char_uid), tostring(Msg.id), tostring(Msg.is_favorite))
  local Index = self.MemoirEventIndex[Msg.char_uid]
  local Event = Index and Index[Msg.id]
  if Event then
    Event.bFavorite = Msg.is_favorite == true
    self.OnMemoirEventsChanged:Broadcast(Msg.char_uid)
  end
end

function s_CSM_A_AffinityMemoir:GetMemoirEventsByCharacterUID(CharacterUID)
  local Events = self.MemoirEventsByCharacterUID[CharacterUID] or {}
  local Snapshot = {}
  for _, Event in ipairs(Events) do
    Snapshot[#Snapshot + 1] = _SP.CopyTable(Event, {})
  end
  return Snapshot
end

function s_CSM_A_AffinityMemoir:GetMemoirEvent(CharacterUID, RecordID)
  local Index = self.MemoirEventIndex[CharacterUID]
  local Event = Index and Index[RecordID]
  return Event and _SP.CopyTable(Event, {}) or nil
end

function s_CSM_A_AffinityMemoir:HasUnreadMemoirEvent(CharacterUID)
  local AffinityData = self.ParentSubModule:GetAffinityData(CharacterUID)
  local ReadIDs = AffinityData and AffinityData.RedPointInfo and AffinityData.RedPointInfo.ReadMemoirEvents or {}
  local ReadSet = {}
  for _, RecordID in ipairs(ReadIDs) do
    ReadSet[RecordID] = true
  end
  for _, Event in ipairs(self.MemoirEventsByCharacterUID[CharacterUID] or {}) do
    if not ReadSet[Event.RecordID] then
      return true
    end
  end
  return false
end

function s_CSM_A_AffinityMemoir:GetMemoirListByCharacterID(CharacterID)
  CharacterID = CharacterID or 0
  if CharacterID <= 0 then
    _SP.Logger.LogWarn("[AffinityData][Memoir] s_CSM_A_AffinityMemoir:GetMemoirListByCharacterID CharacterID is invalid:%d", CharacterID)
    return nil
  end
  local AffinitySystem = self.ParentSubModule and self.ParentSubModule.AffinitySystem
  if not AffinitySystem then
    _SP.Logger.LogWarn("[AffinityData][Memoir] s_CSM_A_AffinityMemoir:GetMemoirListByCharacterID AffinitySystem is nil CharacterID:%d", CharacterID)
    return nil
  end
  local AffinityData = AffinitySystem:GetAffinityDataByCharacterID(CharacterID)
  if not AffinityData then
    _SP.Logger.LogWarn("[AffinityData][Memoir] s_CSM_A_AffinityMemoir:GetMemoirListByCharacterID cant find AffinityData CharacterID:%d", CharacterID)
    return nil
  end
  local UnlockedSet = {}
  if AffinityData.UnlockedMemoirPhotos then
    for _, PhotoID in pairs(AffinityData.UnlockedMemoirPhotos) do
      UnlockedSet[PhotoID] = true
    end
  end
  local C_AffinityMemoir = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AffinityMemoir)
  local Photos = {}
  if not C_AffinityMemoir then
    _SP.Logger.LogCfgError("C_AffinityMemoir", nil, nil, "[AffinityData][Memoir] s_CSM_A_AffinityMemoir:GetMemoirListByCharacterID C_AffinityMemoir is nil CharacterID:%d", CharacterID)
  else
    for _, ConfigRow in pairs(C_AffinityMemoir) do
      if ConfigRow.CharacterID == CharacterID then
        local PhotoData = {
          ID = ConfigRow.ID or 0,
          IconPath = self:GetMemoirIconPathByGender(ConfigRow),
          Priority = ConfigRow.Priority or 0,
          bUnlock = true == UnlockedSet[ConfigRow.ID],
          bCoverPhotoID = AffinityData.CoverPhotoID == ConfigRow.ID
        }
        Photos[#Photos + 1] = PhotoData
      end
    end
  end
  table.sort(Photos, function(A, B)
    if A.bUnlock ~= B.bUnlock then
      return A.bUnlock
    elseif A.Priority ~= B.Priority then
      return A.Priority > B.Priority
    else
      return A.ID < B.ID
    end
  end)
  local MemoirData = {
    CharacterUID = AffinityData.UniqueID or 0,
    CharacterID = AffinityData.CharacterID or CharacterID,
    TotalCompanionDays = AffinityData.TotalCompanionDays or 0,
    TotalGiftCount = AffinityData.TotalGiftCount or 0,
    Photos = Photos,
    CoverPhotoID = AffinityData.CoverPhotoID or 0
  }
  return MemoirData
end

return s_CSM_A_AffinityMemoir
