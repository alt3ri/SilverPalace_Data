local s_CSM_S_Report = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local JSON = require("Util/Json/dkjson")
local REPORT_CONFIG_SYSTEM = "SocializationReport"
local REPORT_COOLDOWN_CACHE_KEY = "ReportCDTimestamp"

local function ToPositiveInteger(Value)
  local NumberValue = tonumber(Value)
  if nil == NumberValue or NumberValue <= 0 or NumberValue ~= math.floor(NumberValue) then
    return nil
  end
  return math.floor(NumberValue)
end

local function ToNonEmptyString(Value)
  if type(Value) ~= "string" or "" == Value then
    return nil
  end
  return Value
end

local function GetRequestTargetUID(Request)
  if type(Request) ~= "table" then
    return nil
  end
  local Target = Request.Target or Request.target
  local TargetUID = Request.TargetUID or Request.target_uid
  if nil == TargetUID and type(Target) == "table" then
    TargetUID = Target.UID or Target.uid
  end
  return ToNonEmptyString(tostring(TargetUID or ""))
end

local function BuildFriendRoleJson(TargetProfile, bIsFriend)
  if type(TargetProfile) ~= "table" then
    return nil
  end
  local PlatformData = TargetProfile.PlatformData
  local FriendRoleData = {
    is_friend = true == bIsFriend,
    avatar_id = tonumber(TargetProfile.HeadIconID) or 0,
    frame_id = tonumber(TargetProfile.HeadFrameID) or 0,
    role_name = tostring(TargetProfile.Name or ""),
    user_level = tonumber(TargetProfile.Level) or 0,
    danger_level = tonumber(TargetProfile.WorldLevel) or 0,
    intel_center = tonumber(TargetProfile.IntelCenterLevel) or 0,
    house_level = tonumber(TargetProfile.RealtyLevel) or 0,
    user_platform = tostring(PlatformData and PlatformData.PlatID or ""),
    sub_platform = tostring(PlatformData and PlatformData.ChannelName or "")
  }
  local EncodedData = JSON.encode(FriendRoleData)
  return type(EncodedData) == "string" and EncodedData or nil
end

local function GetReportResponseID(Response)
  if type(Response) ~= "table" or "table" ~= type(Response.data) then
    return nil
  end
  local ReportID = Response.data.id
  if type(ReportID) == "number" then
    return ReportID > 0 and tostring(ReportID) or nil
  end
  if type(ReportID) == "string" and string.match(ReportID, "%S") ~= nil then
    return ReportID
  end
  return nil
end

local function GetField(Value, UpperName, LowerName)
  if type(Value) ~= "table" then
    return nil
  end
  return nil ~= Value[UpperName] and Value[UpperName] or Value[LowerName]
end

local function NormalizeIDList(Value)
  if type(Value) ~= "table" then
    return nil
  end
  local IDList = {}
  for _, RawID in pairs(Value) do
    local ID = ToPositiveInteger(RawID)
    if nil == ID then
      return nil
    end
    IDList[#IDList + 1] = ID
  end
  return IDList
end

local function SortByID(left, right)
  return left.ID < right.ID
end

local function SortEvidence(left, right)
  if left.SendTime ~= right.SendTime then
    return left.SendTime > right.SendTime
  end
  return left.Seq > right.Seq
end

function s_CSM_S_Report:OnConstruct()
  self._ReportTypeMap = {}
  self._ReportReasonMap = {}
  self._ReportReasonNameByID = {}
  self._ReportTypeNameByID = {}
  self._ReasonIDsByType = {}
  self._Config = {}
  self._bConfigValid = false
  self._ReportTransport = nil
  self._bRequestInFlight = false
  self._RequestUID = nil
  self._RequestGeneration = 0
  self._PendingReportRequest = nil
  self._CurrentUID = nil
  self._LastReportSuccessTimestamp = nil
  self._UserChangedBindID = nil
  self.OnReportResult = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_S_Report:OnInitialize()
  self:_LoadReportConfig()
  self:_BindUserChange()
  self:_ReloadCurrentAccountState()
end

function s_CSM_S_Report:OnUnInitialize()
  self:_UnbindUserChange()
  self._ReportTransport = nil
  self._bRequestInFlight = false
  self._RequestUID = nil
  self._PendingReportRequest = nil
  self._RequestGeneration = self._RequestGeneration + 1
  if nil ~= self.OnReportResult then
    self.OnReportResult:RemoveAll()
  end
end

function s_CSM_S_Report:_LoadReportConfig()
  local DataManager = _SP.DataManager
  local TableType = DataManager.DBConfig.TableType
  local ReportTypeEnum = DataManager.DataEnumTypeConfig.ReportType
  local ReportReasonEnum = DataManager.DataEnumTypeConfig.ReportReason
  local TypeTable = DataManager:GetTable(TableType.C_ReportTypeTable)
  local ReasonTable = DataManager:GetTable(TableType.C_ReportReasonTable)
  local UIConfigTable = DataManager:GetTable(TableType.C_ReportUIConfig)
  if nil == TypeTable or nil == ReasonTable or nil == UIConfigTable then
    _SP.Logger.LogError("s_CSM_S_Report:_LoadReportConfig: report table data is unavailable")
    return
  end
  for Name, ID in pairs(ReportTypeEnum) do
    local NormalizedID = ToPositiveInteger(ID)
    if nil == NormalizedID or nil ~= self._ReportTypeNameByID[NormalizedID] then
      _SP.Logger.LogError("s_CSM_S_Report:_LoadReportConfig: invalid ReportType enum")
      return
    end
    self._ReportTypeNameByID[NormalizedID] = Name
  end
  for Name, ID in pairs(ReportReasonEnum) do
    local NormalizedID = ToPositiveInteger(ID)
    if nil == NormalizedID or nil ~= self._ReportReasonNameByID[NormalizedID] then
      _SP.Logger.LogError("s_CSM_S_Report:_LoadReportConfig: invalid ReportReason enum")
      return
    end
    self._ReportReasonNameByID[NormalizedID] = Name
  end
  for _, Row in pairs(TypeTable) do
    local ID = ToPositiveInteger(Row.ID)
    local NameTextID = ToPositiveInteger(Row.NameTextID)
    if nil == ID or nil == NameTextID or nil == self._ReportTypeNameByID[ID] or nil ~= self._ReportTypeMap[ID] then
      _SP.Logger.LogError("s_CSM_S_Report:_LoadReportConfig: invalid report type row")
      return
    end
    self._ReportTypeMap[ID] = {
      ID = ID,
      Name = self._ReportTypeNameByID[ID],
      NameTextID = NameTextID
    }
  end
  for _, Row in pairs(ReasonTable) do
    local ID = ToPositiveInteger(Row.ID)
    local NameTextID = ToPositiveInteger(Row.NameTextID)
    if nil == ID or nil == NameTextID or nil == self._ReportReasonNameByID[ID] or nil ~= self._ReportReasonMap[ID] then
      _SP.Logger.LogError("s_CSM_S_Report:_LoadReportConfig: invalid report reason row")
      return
    end
    self._ReportReasonMap[ID] = {
      ID = ID,
      Name = self._ReportReasonNameByID[ID],
      NameTextID = NameTextID
    }
  end
  for _, Row in pairs(UIConfigTable) do
    local TypeID = ToPositiveInteger(Row.ReportType)
    local ReasonIDs = NormalizeIDList(Row.ReportReasons)
    if nil == TypeID or nil == self._ReportTypeMap[TypeID] or nil == ReasonIDs or nil ~= self._ReasonIDsByType[TypeID] or 0 == #ReasonIDs then
      _SP.Logger.LogError("s_CSM_S_Report:_LoadReportConfig: invalid type-to-reason association")
      return
    end
    local ReasonSet = {}
    for _, ReasonID in ipairs(ReasonIDs) do
      if nil == self._ReportReasonMap[ReasonID] or ReasonSet[ReasonID] then
        _SP.Logger.LogError("s_CSM_S_Report:_LoadReportConfig: invalid reason association, type=%s reason=%s", tostring(TypeID), tostring(ReasonID))
        return
      end
      ReasonSet[ReasonID] = true
    end
    self._ReasonIDsByType[TypeID] = ReasonIDs
  end
  for TypeID in pairs(self._ReportTypeMap) do
    if nil == self._ReasonIDsByType[TypeID] then
      _SP.Logger.LogError("s_CSM_S_Report:_LoadReportConfig: report type has no reason association, type=%s", tostring(TypeID))
      return
    end
  end
  local ConstTable = DataManager:GetTable(TableType.C_ReportConstConfig)
  if nil == ConstTable then
    _SP.Logger.LogError("s_CSM_S_Report:_LoadReportConfig: C_ReportConstConfig is unavailable")
    return
  end
  local RequiredConstants = {
    "DescriptionMinLength",
    "DescriptionMaxLength",
    "ChatEvidenceHistoryDays",
    "ChatEvidenceMaxSelectCount",
    "ChatEvidenceMaxCandidateCount",
    "ReportCD"
  }
  for _, Key in ipairs(RequiredConstants) do
    local Value = ToPositiveInteger(ConstTable[Key])
    if nil == Value then
      _SP.Logger.LogError("s_CSM_S_Report:_LoadReportConfig: invalid report constant, key=%s", Key)
      return
    end
    self._Config[Key] = Value
  end
  if self._Config.DescriptionMinLength > self._Config.DescriptionMaxLength then
    _SP.Logger.LogError("s_CSM_S_Report:_LoadReportConfig: description length range is invalid")
    return
  end
  self._bConfigValid = true
end

function s_CSM_S_Report:GetReportTypeList()
  local Result = {}
  if not self._bConfigValid then
    return Result
  end
  local bHideSignature = self.ParentSubModule ~= nil and self.ParentSubModule:IsPSCommunicationRestricted() == true
  local SignatureTypeID = _SP.DataManager.DataEnumTypeConfig.ReportType.Signature
  for _, Row in pairs(self._ReportTypeMap) do
    if not bHideSignature or Row.ID ~= SignatureTypeID then
      Result[#Result + 1] = {
        ID = Row.ID,
        Name = Row.Name,
        NameTextID = Row.NameTextID
      }
    end
  end
  table.sort(Result, SortByID)
  return _SP.SPUtil.MakeConst(Result)
end

function s_CSM_S_Report:GetReportReasonList(ReportTypeID)
  local Result = {}
  local ReasonIDs = self._ReasonIDsByType[ToPositiveInteger(ReportTypeID) or 0]
  if not self._bConfigValid or nil == ReasonIDs then
    return Result
  end
  for _, ReasonID in ipairs(ReasonIDs) do
    local Row = self._ReportReasonMap[ReasonID]
    Result[#Result + 1] = {
      ID = Row.ID,
      Name = Row.Name,
      NameTextID = Row.NameTextID
    }
  end
  return _SP.SPUtil.MakeConst(Result)
end

function s_CSM_S_Report:GetReportConfigValue(Key)
  return self._bConfigValid and self._Config[Key] or nil
end

function s_CSM_S_Report:_GetCurrentTimestamp()
  local Clock = _SP.GameTimeClockSystem
  if nil == Clock then
    return nil
  end
  if Clock:IsServerTimeValid() then
    local ServerTimestamp = Clock:GetGameServerTimeInSeconds()
    return math.floor(tonumber(ServerTimestamp) or 0)
  end
  local LocalTimestamp = Clock:GetCurrentTimeInSeconds()
  return math.floor(tonumber(LocalTimestamp) or 0)
end

function s_CSM_S_Report:_GetEligibleChatEvidenceIdentity(Message, TargetRoleID, LocalRoleID, HistoryStart, CurrentTime)
  if type(Message) ~= "table" or nil == TargetRoleID or nil == LocalRoleID or TargetRoleID == LocalRoleID or nil == self.ParentSubModule then
    return nil
  end
  if Message.MessageType ~= self.ParentSubModule.SubModuleConfig.ChatMessageDataClass.MESSAGE_TYPE_TEXT or ToPositiveInteger(Message.SenderRoleID) ~= TargetRoleID then
    return nil
  end
  local Seq = ToPositiveInteger(Message.Seq)
  local SendTime = ToPositiveInteger(Message.SendTime)
  if nil == Seq or nil == SendTime or HistoryStart > SendTime or CurrentTime < SendTime then
    return nil
  end
  return Seq, SendTime
end

function s_CSM_S_Report:GetChatEvidenceCandidates(TargetUID)
  local Result = {}
  if not self._bConfigValid or self.ParentSubModule == nil or nil == self.ParentSubModule._chat_system then
    return Result
  end
  local TargetRoleID = ToPositiveInteger(TargetUID)
  if nil == TargetRoleID then
    return Result
  end
  local CurrentTime = self:_GetCurrentTimestamp()
  if nil == CurrentTime or CurrentTime <= 0 then
    return Result
  end
  local HistoryStart = CurrentTime - self._Config.ChatEvidenceHistoryDays * 86400
  local LocalRoleID = ToPositiveInteger(self.ParentSubModule:GetPlayerUID())
  local ChatSystem = self.ParentSubModule._chat_system
  local MessageList = ChatSystem:GetChatMessageList(TargetRoleID) or {}
  for _, Message in ipairs(MessageList) do
    local Seq, SendTime = self:_GetEligibleChatEvidenceIdentity(Message, TargetRoleID, LocalRoleID, HistoryStart, CurrentTime)
    if nil ~= Seq then
      Result[#Result + 1] = {
        Seq = Seq,
        MessageType = Message.MessageType,
        Content = type(Message.Content) == "string" and Message.Content or "",
        SendTime = SendTime
      }
    end
  end
  table.sort(Result, SortEvidence)
  while #Result > self._Config.ChatEvidenceMaxCandidateCount do
    Result[#Result] = nil
  end
  return _SP.SPUtil.MakeConst(Result)
end

function s_CSM_S_Report:RequestChatEvidenceCandidates(TargetUID)
  if self.ParentSubModule == nil or nil == self.ParentSubModule._chat_system then
    _SP.Logger.LogWarn("s_CSM_S_Report:RequestChatEvidenceCandidates: chat system is unavailable")
    return false
  end
  local TargetRoleID = ToPositiveInteger(TargetUID)
  if nil == TargetRoleID then
    _SP.Logger.LogWarn("s_CSM_S_Report:RequestChatEvidenceCandidates: invalid target uid=%s", tostring(TargetUID))
    return false
  end
  local bAccepted = self.ParentSubModule._chat_system:Request_ChatMessageList(TargetRoleID, 0, self._Config.ChatEvidenceMaxCandidateCount)
  _SP.Logger.LogFormat("s_CSM_S_Report:RequestChatEvidenceCandidates: target_uid=%s accepted=%s", tostring(TargetRoleID), tostring(bAccepted))
  return bAccepted
end

function s_CSM_S_Report:_BuildChatEvidence(Request, ReportTypeID, CurrentTime)
  local RawEvidence = Request.ChatEvidence or Request.chat_evidence or {}
  if type(RawEvidence) ~= "table" then
    return nil, "InvalidChatEvidence"
  end
  local bIsChat = self._ReportTypeNameByID[ReportTypeID] == "Chat"
  if not bIsChat then
    if next(RawEvidence) ~= nil then
      return nil, "ChatEvidenceOnlyForChatReport"
    end
    return {}, nil
  end
  if #RawEvidence > self._Config.ChatEvidenceMaxSelectCount then
    return nil, "ChatEvidenceSelectionLimitExceeded"
  end
  local TargetRoleID = ToPositiveInteger(GetRequestTargetUID(Request))
  if nil == TargetRoleID then
    return nil, "InvalidTarget"
  end
  local HistoryStart = CurrentTime - self._Config.ChatEvidenceHistoryDays * 86400
  local LocalRoleID = nil ~= self.ParentSubModule and ToPositiveInteger(self.ParentSubModule:GetPlayerUID()) or nil
  local ChatSystem = self.ParentSubModule and self.ParentSubModule._chat_system
  local MessageBySeq = {}
  if nil ~= ChatSystem then
    for _, Message in ipairs(ChatSystem:GetChatMessageList(TargetRoleID) or {}) do
      local Seq = ToPositiveInteger(Message.Seq)
      if nil ~= Seq then
        MessageBySeq[Seq] = Message
      end
    end
  end
  local Evidence = {}
  local SeenSeq = {}
  for _, RawMessage in ipairs(RawEvidence) do
    local Seq = ToPositiveInteger(GetField(RawMessage, "Seq", "seq"))
    local SendTime = ToPositiveInteger(GetField(RawMessage, "SendTime", "send_time"))
    local CachedMessage = nil ~= Seq and MessageBySeq[Seq] or nil
    local CachedSeq, CachedSendTime = self:_GetEligibleChatEvidenceIdentity(CachedMessage, TargetRoleID, LocalRoleID, HistoryStart, CurrentTime)
    if nil == Seq or nil == SendTime or HistoryStart > SendTime or CurrentTime < SendTime or SeenSeq[Seq] or CachedSeq ~= Seq or CachedSendTime ~= SendTime then
      return nil, "InvalidChatEvidence"
    end
    SeenSeq[Seq] = true
    Evidence[#Evidence + 1] = {
      seq = Seq,
      msg_type = CachedMessage.MessageType,
      content = type(CachedMessage.Content) == "string" and CachedMessage.Content or "",
      send_time = CachedSendTime
    }
  end
  return Evidence, nil
end

function s_CSM_S_Report:_GetUID()
  if _SP.NetWork == nil or nil == _SP.NetWork.GetPlayerUID then
    return nil
  end
  return ToNonEmptyString(tostring(_SP.NetWork:GetPlayerUID() or ""))
end

function s_CSM_S_Report:_LoadCooldownTimestamp()
  local LocalCacheManager = _SP.LocalCacheManager
  if nil == LocalCacheManager or nil == LocalCacheManager.GetLCUserSetting then
    _SP.Logger.LogWarn("s_CSM_S_Report:_LoadCooldownTimestamp: local cache manager is unavailable")
    return nil
  end
  local RawValue = LocalCacheManager:GetLCUserSetting(1, REPORT_CONFIG_SYSTEM, REPORT_COOLDOWN_CACHE_KEY)
  local Timestamp = ToPositiveInteger(RawValue)
  if nil ~= RawValue and "" ~= RawValue and nil == Timestamp then
    _SP.Logger.LogWarn("s_CSM_S_Report:_LoadCooldownTimestamp: invalid cached timestamp=%s", tostring(RawValue))
  end
  return Timestamp
end

function s_CSM_S_Report:_SaveCooldownTimestamp(Timestamp)
  local LocalCacheManager = _SP.LocalCacheManager
  if nil == LocalCacheManager or nil == LocalCacheManager.SaveUserSetting then
    _SP.Logger.LogError("s_CSM_S_Report:_SaveCooldownTimestamp: local cache manager is unavailable")
    return false
  end
  local bSaved = LocalCacheManager:SaveUserSetting(1, REPORT_CONFIG_SYSTEM, REPORT_COOLDOWN_CACHE_KEY, tostring(Timestamp))
  if not bSaved then
    _SP.Logger.LogError("s_CSM_S_Report:_SaveCooldownTimestamp: save failed")
  end
  return bSaved
end

function s_CSM_S_Report:_BindUserChange()
  local LocalCacheManager = _SP.LocalCacheManager
  if nil ~= LocalCacheManager and nil ~= LocalCacheManager.RegisterOnUserChgDelegate then
    self._UserChangedBindID = LocalCacheManager:RegisterOnUserChgDelegate(self, self._OnUserChanged)
  end
end

function s_CSM_S_Report:_UnbindUserChange()
  local LocalCacheManager = _SP.LocalCacheManager
  if self._UserChangedBindID ~= nil and nil ~= LocalCacheManager and nil ~= LocalCacheManager.UnRegisterOnUserChgDelegate then
    LocalCacheManager:UnRegisterOnUserChgDelegate(self._UserChangedBindID)
  end
  self._UserChangedBindID = nil
end

function s_CSM_S_Report:_ReloadCurrentAccountState()
  self._CurrentUID = self:_GetUID()
  self._LastReportSuccessTimestamp = self._CurrentUID ~= nil and self:_LoadCooldownTimestamp() or nil
end

function s_CSM_S_Report:_OnUserChanged()
  if self._bRequestInFlight and self._PendingReportRequest ~= nil then
    self.ParentSubModule:CancelRequest_QueryProfile(self, self._OnTargetProfileQueryResult)
  end
  self._bRequestInFlight = false
  self._RequestUID = nil
  self._PendingReportRequest = nil
  self._RequestGeneration = self._RequestGeneration + 1
  self:_ReloadCurrentAccountState()
end

function s_CSM_S_Report:SetReportTransport(Transport)
  if type(Transport) ~= "table" and type(Transport) ~= "function" then
    _SP.Logger.LogError("s_CSM_S_Report:SetReportTransport: invalid transport")
    return false
  end
  self._ReportTransport = Transport
  return true
end

function s_CSM_S_Report:_SubmitReportByHESDKExt(Payload, RequestGeneration)
  if _SP.HESDKExt == nil or type(_SP.HESDKExt.SubmitPlayerReport) ~= "function" then
    _SP.Logger.LogError("s_CSM_S_Report:_SubmitReportByHESDKExt: HESDKExt is unavailable")
    return false
  end
  
  local function OnReportCompleted(Succeeded, Response, ErrorMessage)
    _SP.Logger.LogFormat("s_CSM_S_Report:_SubmitReportByHESDKExt: callback succeeded=%s error=%s", tostring(Succeeded), tostring(ErrorMessage))
    _SP.Logger.LogTable("s_CSM_S_Report:_SubmitReportByHESDKExt: response=", Response)
    self:OnReportTransportResult(Succeeded, ErrorMessage, Response, RequestGeneration)
  end
  
  local RequestID, ErrorMessage = _SP.HESDKExt:SubmitPlayerReport(Payload, OnReportCompleted)
  if nil == RequestID or 0 == RequestID then
    _SP.Logger.LogError("s_CSM_S_Report:_SubmitReportByHESDKExt: start failed, error=%s", tostring(ErrorMessage))
    return false
  end
  _SP.Logger.LogFormat("s_CSM_S_Report:_SubmitReportByHESDKExt: request started id=%s", tostring(RequestID))
  return true
end

function s_CSM_S_Report:GetReportCooldownRemaining()
  if not self._bConfigValid or self._LastReportSuccessTimestamp == nil then
    return 0
  end
  local CurrentTime = self:_GetCurrentTimestamp()
  if nil == CurrentTime then
    return 0
  end
  local CooldownSeconds = self._Config.ReportCD * 60
  if CurrentTime < self._LastReportSuccessTimestamp then
    _SP.Logger.LogWarn("s_CSM_S_Report:GetReportCooldownRemaining: local time moved backwards")
    return CooldownSeconds
  end
  return math.max(0, CooldownSeconds - (CurrentTime - self._LastReportSuccessTimestamp))
end

function s_CSM_S_Report:IsReportRequestInFlight()
  return self._bRequestInFlight
end

local function ParseReportReasonIDsForGM(RawReasonIDs)
  if nil == RawReasonIDs or tostring(RawReasonIDs) == "" then
    return nil
  end
  local ReasonIDs = {}
  local ReasonIDSet = {}
  for RawReasonID in string.gmatch(tostring(RawReasonIDs), "[^,]+") do
    local ReasonID = ToPositiveInteger(RawReasonID)
    if nil == ReasonID or ReasonIDSet[ReasonID] then
      return nil
    end
    ReasonIDSet[ReasonID] = true
    ReasonIDs[#ReasonIDs + 1] = ReasonID
  end
  return #ReasonIDs > 0 and ReasonIDs or nil
end

local function LogReportPayloadForGM(Payload)
  _SP.Logger.LogFormat("[Socialization][Report][GM] payload uid=%s target_uid=%s target_pf=%s sdk_channel_uid=%s report_type=%s report_reasons=%s content=%s chat_logs=%s", tostring(Payload.uid), tostring(Payload.target_uid), tostring(Payload.target_pf), tostring(Payload.sdk_channel_uid), tostring(Payload.report_type), tostring(Payload.report_reasons), tostring(Payload.content), tostring(Payload.chat_logs))
end

local function SubmitReportMockSuccess(Payload, CallbackObject, Callback, RequestGeneration)
  LogReportPayloadForGM(Payload)
  Callback(CallbackObject, true, nil, {mock = true}, RequestGeneration)
  return true
end

local function SubmitReportMockFailure(Payload, CallbackObject, Callback, RequestGeneration)
  LogReportPayloadForGM(Payload)
  Callback(CallbackObject, false, "MockRejected", {mock = true}, RequestGeneration)
  return true
end

function s_CSM_S_Report:GM_PrintConfig()
  _SP.Logger.LogFormat("[Socialization][Report][GM] Config DescriptionMin=%s DescriptionMax=%s HistoryDays=%s SelectMax=%s CandidateMax=%s CDMinutes=%s", tostring(self:GetReportConfigValue("DescriptionMinLength")), tostring(self:GetReportConfigValue("DescriptionMaxLength")), tostring(self:GetReportConfigValue("ChatEvidenceHistoryDays")), tostring(self:GetReportConfigValue("ChatEvidenceMaxSelectCount")), tostring(self:GetReportConfigValue("ChatEvidenceMaxCandidateCount")), tostring(self:GetReportConfigValue("ReportCD")))
  for _, TypeData in ipairs(self:GetReportTypeList()) do
    _SP.Logger.LogFormat("[Socialization][Report][GM] Type id=%s name=%s text_id=%s", tostring(TypeData.ID), tostring(TypeData.Name), tostring(TypeData.NameTextID))
    for _, ReasonData in ipairs(self:GetReportReasonList(TypeData.ID)) do
      _SP.Logger.LogFormat("[Socialization][Report][GM] Reason type=%s id=%s name=%s text_id=%s", tostring(TypeData.ID), tostring(ReasonData.ID), tostring(ReasonData.Name), tostring(ReasonData.NameTextID))
    end
  end
end

function s_CSM_S_Report:GM_PrintState()
  _SP.Logger.LogFormat("[Socialization][Report][GM] State uid=%s cooldown_remaining=%s request_in_flight=%s", tostring(self:_GetUID()), tostring(self:GetReportCooldownRemaining()), tostring(self:IsReportRequestInFlight()))
end

function s_CSM_S_Report:GM_PrintEvidenceCandidates(Param1)
  local TargetUID = ToPositiveInteger(type(Param1) == "table" and Param1[1] or nil)
  local PrintCount = tonumber(type(Param1) == "table" and Param1[2] or nil) or 100
  if nil == TargetUID then
    _SP.Logger.LogWarn("s_CSM_S_Report:GM_PrintEvidenceCandidates: Target UID must be a positive integer")
    return
  end
  if PrintCount <= 0 or PrintCount ~= math.floor(PrintCount) then
    _SP.Logger.LogWarn("s_CSM_S_Report:GM_PrintEvidenceCandidates: Count must be a positive integer")
    return
  end
  local Candidates = self:GetChatEvidenceCandidates(TargetUID)
  PrintCount = math.min(PrintCount, #Candidates)
  _SP.Logger.LogFormat("[Socialization][Report][GM] EvidenceCandidates target_uid=%s count=%d print_count=%d", tostring(TargetUID), #Candidates, PrintCount)
  for Index = 1, PrintCount do
    local Candidate = Candidates[Index]
    _SP.Logger.LogFormat("[Socialization][Report][GM] Evidence[%d] seq=%s msg_type=%s send_time=%s content=%s", Index, tostring(Candidate.Seq), tostring(Candidate.MessageType), tostring(Candidate.SendTime), tostring(Candidate.Content))
  end
end

function s_CSM_S_Report:GM_SetMockTransport(Param1)
  local Mode = tostring(type(Param1) == "table" and Param1[1] or "success")
  if "success" ~= Mode and "failure" ~= Mode then
    _SP.Logger.LogWarn("s_CSM_S_Report:GM_SetMockTransport: Mode must be success or failure")
    return
  end
  local Transport = "failure" == Mode and SubmitReportMockFailure or SubmitReportMockSuccess
  local bSet = self:SetReportTransport(Transport)
  _SP.Logger.LogFormat("[Socialization][Report][GM] SetMockTransport mode=%s accepted=%s", Mode, tostring(bSet))
end

function s_CSM_S_Report:GM_Submit(Param1)
  local TargetUID = type(Param1) == "table" and Param1[1] or nil
  local ReportTypeID = ToPositiveInteger(type(Param1) == "table" and Param1[2] or nil)
  local ReasonIDs = ParseReportReasonIDsForGM(type(Param1) == "table" and Param1[3] or nil)
  local Description = type(Param1) == "table" and Param1[4] or nil
  if nil == TargetUID or tostring(TargetUID) == "" or nil == ReportTypeID or nil == ReasonIDs then
    _SP.Logger.LogWarn("s_CSM_S_Report:GM_Submit: invalid target, report type, or reasons")
    return
  end
  if nil == Description or tostring(Description) == "" then
    _SP.Logger.LogWarn("s_CSM_S_Report:GM_Submit: Description is required")
    return
  end
  local Request = {
    TargetUID = tostring(TargetUID),
    ReportType = ReportTypeID,
    ReasonIDs = ReasonIDs,
    Description = tostring(Description),
    _GMForceTargetPlatform = true
  }
  local bAccepted = self:Request_Report(Request)
  _SP.Logger.LogFormat("[Socialization][Report][GM] Submit target_uid=%s type=%s accepted=%s cooldown_remaining=%s", tostring(TargetUID), tostring(ReportTypeID), tostring(bAccepted), tostring(self:GetReportCooldownRemaining()))
end

function s_CSM_S_Report:_ValidateDescription(Description)
  if type(Description) ~= "string" then
    return false
  end
  local TrimmedDescription = string.gsub(Description, "%s", "")
  if "" == TrimmedDescription then
    return false
  end
  local StringLength = self.ParentSubModule:GetStringLength(TrimmedDescription)
  return StringLength >= self._Config.DescriptionMinLength and StringLength <= self._Config.DescriptionMaxLength
end

function s_CSM_S_Report:_BuildPayload(Request, UID, CurrentTime, ReporterProfile, TargetProfile)
  if type(Request) ~= "table" then
    return nil, "InvalidRequest"
  end
  local ReporterName = ToNonEmptyString(tostring(ReporterProfile and ReporterProfile.Name or ""))
  local ReporterLevel = ToPositiveInteger(ReporterProfile and ReporterProfile.Level)
  local TargetName = ToNonEmptyString(tostring(TargetProfile and TargetProfile.Name or ""))
  local TargetLevel = ToPositiveInteger(TargetProfile and TargetProfile.Level)
  local TargetPlatformData = TargetProfile and TargetProfile.PlatformData
  local TargetPlatform = ToNonEmptyString(TargetPlatformData and TargetPlatformData.ChannelName)
  local SDKChannelUID = ToNonEmptyString(TargetPlatformData and TargetPlatformData.ChannelUsername)
  if nil == TargetPlatform and Request._GMForceTargetPlatform then
    TargetPlatform = "GM"
  end
  if nil == ReporterName or nil == ReporterLevel then
    return nil, "InvalidReporterProfile"
  end
  if nil == TargetName or nil == TargetLevel or nil == TargetPlatform then
    return nil, "InvalidTargetProfile"
  end
  local ReportTypeID = ToPositiveInteger(Request.ReportType or Request.report_type)
  local ReportTypeRow = nil ~= ReportTypeID and self._ReportTypeMap[ReportTypeID] or nil
  if nil == ReportTypeRow then
    return nil, "InvalidReportType"
  end
  local Target = Request.Target or Request.target
  local TargetUID = Request.TargetUID or Request.target_uid
  if nil == TargetUID and type(Target) == "table" then
    TargetUID = Target.UID or Target.uid
  end
  TargetUID = ToNonEmptyString(tostring(TargetUID or ""))
  if nil == TargetUID then
    return nil, "InvalidTarget"
  end
  local Description = Request.Description or Request.description
  if not self:_ValidateDescription(Description) then
    return nil, "InvalidDescription"
  end
  local RawReasonIDs = Request.ReasonIDs or Request.reason_ids or Request.Reasons or Request.reasons
  local ReasonIDs = NormalizeIDList(RawReasonIDs)
  local AllowedReasonSet = {}
  for _, ReasonID in ipairs(self._ReasonIDsByType[ReportTypeID] or {}) do
    AllowedReasonSet[ReasonID] = true
  end
  if nil == ReasonIDs or 0 == #ReasonIDs then
    return nil, "InvalidReportReasons"
  end
  local ReasonNames = {}
  local SeenReasonIDs = {}
  for _, ReasonID in ipairs(ReasonIDs) do
    if not AllowedReasonSet[ReasonID] or SeenReasonIDs[ReasonID] then
      return nil, "InvalidReportReasons"
    end
    SeenReasonIDs[ReasonID] = true
    ReasonNames[#ReasonNames + 1] = self._ReportReasonNameByID[ReasonID]
  end
  local ReasonJSON = JSON.encode(ReasonNames)
  if type(ReasonJSON) ~= "string" then
    return nil, "ReasonEncodingFailed"
  end
  local ChatEvidence, EvidenceError = self:_BuildChatEvidence(Request, ReportTypeID, CurrentTime)
  if nil == ChatEvidence then
    return nil, EvidenceError
  end
  local ChatLogs
  if #ChatEvidence > 0 then
    ChatLogs = JSON.encode(ChatEvidence)
    if type(ChatLogs) ~= "string" then
      return nil, "EvidenceEncodingFailed"
    end
  end
  return {
    ts = CurrentTime,
    uid = UID,
    name = ReporterName,
    level = ReporterLevel,
    target_uid = TargetUID,
    target_name = TargetName,
    target_level = TargetLevel,
    target_pf = TargetPlatform,
    sdk_channel_uid = SDKChannelUID,
    report_type = self._ReportTypeNameByID[ReportTypeID],
    report_reasons = ReasonJSON,
    content = Description,
    chat_logs = ChatLogs
  }, nil
end

function s_CSM_S_Report:TrackDataReport_Friend_FriendReport(Params)
  Params = Params or {}
  local TrackSystem = _SP.TrackSystem
  local Config = TrackSystem.Config
  local EventData = TrackSystem:GetEventDataFromPool()
  EventData.action_id = Params.action_id
  EventData.friend_role_id = tostring(Params.friend_role_id or "")
  EventData.report_type = tostring(Params.report_type or "")
  EventData.violate_type = tostring(Params.violate_type or "")
  EventData.friend_role_json = tostring(Params.friend_role_json or "")
  EventData.report_content = tostring(Params.report_content or "")
  TrackSystem:ActiveFunctionalTrack(Config.Event_ID.Click, Config.CategoryType.Friend, Config.SubCategoryType.Friend_Report, EventData)
end

function s_CSM_S_Report:TrackDataReport_Friend_FriendReportResult(Params)
  Params = Params or {}
  local TrackSystem = _SP.TrackSystem
  local Config = TrackSystem.Config
  local EventData = TrackSystem:GetEventDataFromPool()
  EventData.action_id = Params.action_id
  EventData.report_id = tostring(Params.report_id or "")
  EventData.friend_role_id = tostring(Params.friend_role_id or "")
  EventData.result = tostring(Params.result or "")
  TrackSystem:ActiveFunctionalTrack(Config.Event_ID.Click, Config.CategoryType.Friend, Config.SubCategoryType.Friend_Report_Result, EventData)
end

function s_CSM_S_Report:_SubmitReportWithProfiles(ReporterProfile, TargetProfile)
  local RequestGeneration = self._RequestGeneration
  local CurrentTime = self:_GetCurrentTimestamp()
  if nil == CurrentTime or CurrentTime <= 0 then
    self:_FinishReport(false, "InvalidTime", RequestGeneration)
    return false
  end
  local Payload, ErrorCode = self:_BuildPayload(self._PendingReportRequest, self._RequestUID, CurrentTime, ReporterProfile, TargetProfile)
  if nil == Payload then
    _SP.Logger.LogWarn("s_CSM_S_Report:Request_Report: validation failed, reason=%s", tostring(ErrorCode))
    self:_FinishReport(false, ErrorCode, RequestGeneration)
    return false
  end
  local ReportRequest = self._PendingReportRequest
  local ReportTypeID = ToPositiveInteger(ReportRequest and (ReportRequest.ReportType or ReportRequest.report_type))
  local RawReasonIDs = ReportRequest and (ReportRequest.ReasonIDs or ReportRequest.reason_ids or ReportRequest.Reasons or ReportRequest.reasons)
  local ReasonIDs = NormalizeIDList(RawReasonIDs) or {}
  local ReasonIDStrings = {}
  for _, ReasonID in ipairs(ReasonIDs) do
    ReasonIDStrings[#ReasonIDStrings + 1] = tostring(ReasonID)
  end
  local TargetUID = tonumber(Payload.target_uid)
  local FriendData = nil ~= TargetUID and self.ParentSubModule:GetFriendData(TargetUID) or nil
  local FriendRoleJson = BuildFriendRoleJson(TargetProfile, nil ~= FriendData)
  if nil ~= FriendRoleJson then
    local ActionID = _SP.TrackSystem:UpdateActionID("FriendReport")
    self:TrackDataReport_Friend_FriendReport({
      action_id = ActionID,
      friend_role_id = Payload.target_uid,
      report_type = tostring(ReportTypeID or ""),
      violate_type = table.concat(ReasonIDStrings, "_"),
      friend_role_json = FriendRoleJson,
      report_content = Payload.content
    })
  else
    _SP.Logger.LogWarn("s_CSM_S_Report:Request_Report: friend role track data encoding failed")
  end
  local bAccepted
  if nil == self._ReportTransport then
    bAccepted = self:_SubmitReportByHESDKExt(Payload, RequestGeneration)
  elseif type(self._ReportTransport) == "function" then
    bAccepted = self._ReportTransport(Payload, self, self.OnReportTransportResult, RequestGeneration)
  else
    local SubmitReport = self._ReportTransport.SubmitReport
    if type(SubmitReport) == "function" then
      bAccepted = SubmitReport(self._ReportTransport, Payload, self, self.OnReportTransportResult, RequestGeneration)
    end
  end
  if true ~= bAccepted then
    self:_FinishReport(false, "TransportRejected", RequestGeneration)
    return false
  end
  return true
end

function s_CSM_S_Report:_OnTargetProfileQueryResult(Result, QueryResultList)
  if not self._bRequestInFlight or self._PendingReportRequest == nil then
    return
  end
  local QueryResult = type(QueryResultList) == "table" and QueryResultList[1] or nil
  local TargetProfile = 0 == Result and nil ~= QueryResult and 0 == QueryResult.result and QueryResult.profile_data or nil
  if nil == TargetProfile then
    self:_FinishReport(false, "TargetProfileUnavailable", self._RequestGeneration, QueryResult)
    return
  end
  self:_SubmitReportWithProfiles(self.ParentSubModule:GetPlayerProfile(), TargetProfile)
end

function s_CSM_S_Report:Request_Report(Request)
  if not self._bConfigValid then
    _SP.Logger.LogError("s_CSM_S_Report:Request_Report: report configuration is invalid")
    return false
  end
  if self._bRequestInFlight then
    return false
  end
  if type(Request) ~= "table" then
    return false
  end
  local UID = self:_GetUID()
  local Target = Request.Target or Request.target
  local TargetUIDValue = Request.TargetUID or Request.target_uid
  if nil == TargetUIDValue and type(Target) == "table" then
    TargetUIDValue = Target.UID or Target.uid
  end
  local TargetUID = ToPositiveInteger(TargetUIDValue)
  if nil == UID or nil == TargetUID then
    return false
  end
  if UID ~= self._CurrentUID then
    self:_ReloadCurrentAccountState()
  end
  if self:GetReportCooldownRemaining() > 0 then
    return false
  end
  self._bRequestInFlight = true
  self._RequestUID = UID
  self._PendingReportRequest = Request
  self._RequestGeneration = self._RequestGeneration + 1
  local bAccepted = self.ParentSubModule:Request_QueryProfile({TargetUID}, self, self._OnTargetProfileQueryResult)
  if true ~= bAccepted then
    self:_FinishReport(false, "ProfileQueryRejected", self._RequestGeneration, Request)
    return false
  end
  return true
end

function s_CSM_S_Report:OnReportTransportResult(bSuccess, ErrorCode, Response, RequestGeneration)
  _SP.Logger.LogFormat("s_CSM_S_Report:OnReportTransportResult: success=%s error=%s generation=%s current_generation=%s", tostring(bSuccess), tostring(ErrorCode), tostring(RequestGeneration), tostring(self._RequestGeneration))
  if nil ~= RequestGeneration and RequestGeneration ~= self._RequestGeneration then
    return
  end
  local bCurrentTransportResponse = nil ~= RequestGeneration and RequestGeneration == self._RequestGeneration and self._bRequestInFlight and nil ~= self._PendingReportRequest
  if bCurrentTransportResponse and true == bSuccess then
    local ReportID = GetReportResponseID(Response)
    local FriendRoleID = GetRequestTargetUID(self._PendingReportRequest)
    local ActionID = nil ~= ReportID and nil ~= FriendRoleID and _SP.TrackSystem:GetActionID("FriendReport") or nil
    if nil ~= ReportID and nil ~= FriendRoleID and nil ~= ActionID then
      self:TrackDataReport_Friend_FriendReportResult({
        action_id = ActionID,
        report_id = ReportID,
        friend_role_id = FriendRoleID,
        result = Response.result
      })
    end
  end
  self:_FinishReport(true == bSuccess, ErrorCode, self._RequestGeneration, Response)
end

function s_CSM_S_Report:_FinishReport(bSuccess, ErrorCode, RequestGeneration, Response)
  if not self._bRequestInFlight or RequestGeneration ~= self._RequestGeneration then
    return
  end
  self._bRequestInFlight = false
  if bSuccess and self._RequestUID == self:_GetUID() then
    local CurrentTime = self:_GetCurrentTimestamp()
    if nil ~= CurrentTime and CurrentTime > 0 then
      self._LastReportSuccessTimestamp = CurrentTime
      self:_SaveCooldownTimestamp(CurrentTime)
    end
  end
  self._RequestUID = nil
  self._PendingReportRequest = nil
  local PopupModule = self.ParentSubModule.PopupModule
  if nil ~= PopupModule then
    PopupModule:ShowToastWidgetByID(bSuccess and self.ParentSubModule.SubModuleConfig.LocIDs.ReportSuccess or self.ParentSubModule.SubModuleConfig.LocIDs.ReportFailed)
  end
  self.OnReportResult:Broadcast(bSuccess, ErrorCode, Response)
end

return s_CSM_S_Report
