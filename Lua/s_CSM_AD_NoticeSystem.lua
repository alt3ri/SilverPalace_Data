local s_CSM_AD_NoticeSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_AD_NoticeSystem:OnConstruct()
end

s_CSM_AD_NoticeSystem.WidgetTable = {}
local json = require("Util/Json/dkjson")

function s_CSM_AD_NoticeSystem:OnInitialize()
  self.NoticeForcePopId = _SP.LocalCacheManager:GetLCUserSetting(1, _SP.LocalCacheManager.SystemType.Announcement, "NoticeForcePopId")
  self.LastLoginRefreshTime = _SP.LocalCacheManager:GetLCUserSetting(1, _SP.LocalCacheManager.SystemType.Announcement, "LastLoginTime")
  self.LastNoticeIDTableJsonStr = _SP.LocalCacheManager:GetLCUserSetting(1, _SP.LocalCacheManager.SystemType.Announcement, "LastNoticeTable")
  self.LastNoticeIDTableStr = json.decode(self.LastNoticeIDTableJsonStr)
  self.LastNoticeIDTable = {}
  if self.LastNoticeIDTableStr ~= nil then
    for k, v in pairs(self.LastNoticeIDTableStr) do
      self.LastNoticeIDTable[tonumber(k)] = v
    end
  end
  self.UpdateNoticeTime = 60
  self.AccUpdateTime = 0
  self.FirstLoadData = true
  self.AuthEnd = false
  if _SP.GEnv.AuthRequired then
    self.OnAuthenticDoneHandle = _SP.VersionUpdateManager.Authentic.OnAuthenticDone:Register(self, self.OnAuthenticDone)
  end
  self.LanguageType = _SP.MultiLanguageManager.LanguageType
  self.CurLanguageType = _SP.MultiLanguageManager.LanguageTable
  local MetaTable = getmetatable(self)
  if MetaTable then
    self.WidgetTable = MetaTable.Super.WidgetTable
  end
  self:OnLanguageChanged()
  self.MultiLanguateHandler = _SP.MultiLanguageManager:RegisterLanguageChangedDelegate(self, self.OnLanguageChanged)
  self:ReqAnnounceDataByHttp()
  self.RegisterNetHandlersID = {}
  self.RegisterNetHandlersID[#self.RegisterNetHandlersID + 1] = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_NOTICE_OPEN_NTF.cmd, self, self.OnSCReceiveNewNotice)
  self.FastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
  local authentic = _SP.VersionUpdateManager.Authentic
  local isAudit = authentic:IsInAudit()
  if true == isAudit and _SP.SystemFunctionController then
    _SP.SystemFunctionController:SetSystemFunctionUnlockState(_SP.SystemFunctionController.Config.SystemFunctionType.Announcement, 0, "Announcement")
  end
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.EstablishHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnNetEstablish)
end

function s_CSM_AD_NoticeSystem:OnUnInitialize()
  if self.MultiLanguateHandler and _SP.MultiLanguageManager then
    _SP.MultiLanguageManager:UnRegisterLanguageChangedDelegate(self.MultiLanguateHandler)
  end
  if self.OnAuthenticDoneHandle then
    _SP.VersionUpdateManager.Authentic.OnAuthenticDone:UnRegister(self.OnAuthenticDoneHandle)
  end
  self.OnAuthenticDoneHandle = nil
  if self.RegisterNetHandlersID then
    for i = 1, #self.RegisterNetHandlersID do
      _SP.NetWork:UnRegisterNetHandler(self.RegisterNetHandlersID[i])
    end
  end
  if nil ~= self.FastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastCoreTickHandle)
    self.FastCoreTickHandle = nil
  end
  if self.EstablishHandle then
    _SP.NetWork:UnRegisterNetHandler(self.EstablishHandle)
  end
end

function s_CSM_AD_NoticeSystem:OnNetEstablish()
  self:ReqAnnounceDataByHttp()
end

function s_CSM_AD_NoticeSystem:OnAuthenticDone()
  self.AuthEnd = true
  local MainModuleType = self.ParentSubModule.MainModule:GetModuleType()
  if MainModuleType == _SP.CommonDefine.ModuleType.LoginV1 or MainModuleType == _SP.CommonDefine.ModuleType.UINavigationTest then
    self:ReqAnnounceDataByHttp()
  end
end

function s_CSM_AD_NoticeSystem:OnLanguageChanged()
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if RedDotUIModule then
    RedDotUIModule:RemoveAllDynamicRedDot(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Announcement_Tab)
    RedDotUIModule:RemoveAllDynamicRedDot(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Announcement_Tab_Item)
  end
  self:ReqAnnounceDataByHttp()
end

function s_CSM_AD_NoticeSystem:ReqAnnounceDataByHttp()
  local IsCNRegin = _SP.CPPUtil.IsCNRegion()
  local CNReginStr = "1"
  if false == IsCNRegin then
    CNReginStr = "0"
  end
  local Channel = _SP.VersionUpdateManager:GetLoginChannel()
  local ChannelStr = Channel
  if "Win64" == Channel or "IOS" == Channel or "Android" == Channel or "" == Channel then
    ChannelStr = "official"
  end
  local Platform = _SP.CPPUtil.TargetType()
  if "Editor" == Platform then
    Platform = "Win64"
  end
  self.CurLanguageType = _SP.MultiLanguageManager.LanguageTable
  local LanguageStr = "zh_CN"
  for k, v in pairs(self.LanguageType) do
    if v == self.CurLanguageType then
      LanguageStr = k
      break
    end
  end
  local PositionStr = "2"
  local MainModuleType = self.ParentSubModule.MainModule:GetModuleType()
  if MainModuleType == _SP.CommonDefine.ModuleType.LoginV1 or MainModuleType == _SP.CommonDefine.ModuleType.UINavigationTest then
    PositionStr = "1"
  end
  local CommonInfo = _SP.TrackSystem:GetDecodedCommonInfo()
  local UserPlatform = CommonInfo and CommonInfo.user_platform or ""
  local QueryFormat = "?areaType=%s&userPlatform=%s&channelFlag=%s&platform=%s&language=%s&showPosition=%s"
  local url = _SP.CPPUtil.GetAnnouncementUrl() .. string.format(QueryFormat, CNReginStr, UserPlatform, ChannelStr, Platform, LanguageStr, PositionStr)
  self.noticeID = UE.USPHttpHelper.GetInst():HttpGet_CPP(url, "66666", function(...)
    self:OnGetHttpNoticeData(...)
  end)
end

function s_CSM_AD_NoticeSystem:OnGetHttpNoticeData(MessageBody, bSucceeded, Cookie)
  self.CurLanguageType = _SP.MultiLanguageManager.LanguageTable
  local json = require("Util/Json/dkjson")
  local data = json.decode(MessageBody)
  if nil == data then
    _SP.Logger.Log("AnnounceData MessageBody" .. MessageBody)
    self:HandleOriginNoticeDatas({})
    return
  end
  local OriginNoticeDatas = {}
  if data.ret and data.ret.data then
    OriginNoticeDatas = data.ret.data
  else
    _SP.Logger.Log("AnnounceData MessageBody" .. MessageBody)
  end
  local CurTime = os.time() * 1000
  local NoticeList = {}
  local NoticeIDTable = {}
  for i = 1, #OriginNoticeDatas do
    local OriginNotice = OriginNoticeDatas[i]
    if nil == OriginNotice.isDelete or nil == OriginNotice.endTime or nil == OriginNotice.pushTime then
    elseif 0 == OriginNotice.isDelete and (CurTime <= OriginNotice.endTime or OriginNotice.endTime <= 0) and CurTime >= OriginNotice.pushTime then
      local NewNotice = {}
      NewNotice.notice_type = OriginNotice.noticeType
      NewNotice.create_time = OriginNotice.createTime
      NewNotice.push_time = OriginNotice.pushTime
      NewNotice.priority = OriginNotice.priority
      NewNotice.channels = OriginNotice.channels
      if 1 == OriginNotice.noticeTimerType then
        NewNotice.push_time = OriginNotice.createTime
      end
      NewNotice.login_force_popup = OriginNotice.loginForcePopup
      NewNotice.notice_id = OriginNotice.noticeId
      NoticeIDTable[#NoticeIDTable + 1] = OriginNotice.noticeId
      local TargetLanguateContent = {}
      NewNotice.OriginContentList = OriginNotice.contentList
      for j = 1, #OriginNotice.contentList do
        OriginNotice.contentList[j].noticeContent = self:HandleLineBreak(OriginNotice.contentList[j].noticeContent)
        if 1 == j then
          TargetLanguateContent = OriginNotice.contentList[j]
        end
        if self.LanguageType[OriginNotice.contentList[j].languageType] == self.CurLanguageType then
          TargetLanguateContent = OriginNotice.contentList[j]
        end
      end
      if _SP.SPUtil.CountTableNum(TargetLanguateContent) > 0 then
        NewNotice.short_title = TargetLanguateContent.shortTitle
        NewNotice.long_title = TargetLanguateContent.longTitle
        NewNotice.content = TargetLanguateContent.noticeContent
        NoticeList[#NoticeList + 1] = NewNotice
      end
    end
  end
  self:HandleNoticeIDTable(NoticeIDTable, NoticeList)
  self:HandleOriginNoticeDatas(NoticeList)
end

function s_CSM_AD_NoticeSystem:HandleNoticeIDTable(NoticeIDTable, NoticeList)
  local IsDataDirty = false
  for i = 1, #NoticeIDTable do
    if self.LastNoticeIDTable[NoticeIDTable[i]] and self.LastNoticeIDTable[NoticeIDTable[i]].RedState == "Red" then
      local NoticeData
      for j = 1, #NoticeList do
        if NoticeList[j].notice_id == NoticeIDTable[i] then
          NoticeData = NoticeList[j]
          break
        end
      end
      if nil ~= NoticeData then
        local Index = 1
        if 1 == NoticeData.notice_type then
          Index = 2
        end
        local DynamicInfo = {
          {
            RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Announcement_Tab,
            DynamicId = Index
          },
          {
            RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Announcement_Tab_Item,
            DynamicId = NoticeIDTable[i]
          }
        }
        local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
        if RedDotUIModule then
          RedDotUIModule:AddMultiLayerDynamicRedDotNode(DynamicInfo)
          self:SetRedDotData(NoticeIDTable[i])
        end
      end
    end
    if self.LastNoticeIDTable[NoticeIDTable[i]] == nil or type(self.LastNoticeIDTable[NoticeIDTable[i]]) ~= "table" then
      self.LastNoticeIDTable[NoticeIDTable[i]] = {}
      self.LastNoticeIDTable[NoticeIDTable[i]].RedState = "Red"
      self.LastNoticeIDTable[NoticeIDTable[i]].PopState = "NeedPop"
      self:SetRedDotData(NoticeIDTable[i])
      IsDataDirty = true
      local NoticeData
      for j = 1, #NoticeList do
        if NoticeList[j].notice_id == NoticeIDTable[i] then
          NoticeData = NoticeList[j]
          break
        end
      end
      if nil ~= NoticeData then
        local Index = 1
        if 1 == NoticeData.notice_type then
          Index = 2
        end
        local DynamicInfo = {
          {
            RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Announcement_Tab,
            DynamicId = Index
          },
          {
            RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Announcement_Tab_Item,
            DynamicId = NoticeIDTable[i]
          }
        }
        local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
        if RedDotUIModule then
          RedDotUIModule:AddMultiLayerDynamicRedDotNode(DynamicInfo)
        end
      end
    end
  end
  if nil == next(self.LastNoticeIDTable) then
    IsDataDirty = true
  end
  if self.FirstLoadData == true then
    self.FirstLoadData = false
    self:FilterMapByList(self.LastNoticeIDTable, NoticeIDTable)
    for k, v in pairs(self.LastNoticeIDTable) do
      if v.RedState == "Red" then
        self:SetRedDotData(k)
      end
    end
  end
  if IsDataDirty then
    self:SaveNoticeIDTable()
  end
end

function s_CSM_AD_NoticeSystem:SetLastNoticeIDTableData(NoticeID, Str)
  if self.LastNoticeIDTable[NoticeID] then
    self.LastNoticeIDTable[NoticeID].RedState = Str
  end
end

function s_CSM_AD_NoticeSystem:OnSCReceiveNewNotice(msg)
  _SP.Logger.Log("ReceiveNewNotice")
  if msg then
    self:ReqAnnounceDataByHttp()
  end
end

function s_CSM_AD_NoticeSystem:SetRedDotData(NoticeID)
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if not RedDotUIModule then
    return
  end
  RedDotUIModule:SetRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Announcement_Tab_Item, tonumber(NoticeID), true)
end

function s_CSM_AD_NoticeSystem:SaveNoticeIDTable()
  local str = json.encode(self.LastNoticeIDTable)
  _SP.LocalCacheManager:SaveUserSetting(1, _SP.LocalCacheManager.SystemType.Announcement, "LastNoticeTable", str)
end

function s_CSM_AD_NoticeSystem:OnFastCoreTick(DeltaTime)
  self.AccUpdateTime = self.AccUpdateTime + DeltaTime
  local MainModuleType = self.ParentSubModule.MainModule:GetModuleType()
  if self.AccUpdateTime > self.UpdateNoticeTime and MainModuleType == _SP.CommonDefine.ModuleType.LoginV1 then
    self.AccUpdateTime = 0
    self:ReqAnnounceDataByHttp()
  end
end

function s_CSM_AD_NoticeSystem:FilterMapByList(map, list)
  local set = {}
  for _, v in ipairs(list) do
    set[v] = true
  end
  for k in pairs(map) do
    if not set[k] then
      map[k] = nil
    end
  end
end

function s_CSM_AD_NoticeSystem:json_escape(str)
  str = str:gsub("\\", "\\\\")
  str = str:gsub("\"", "\\\"")
  str = str:gsub("\b", "\\b")
  str = str:gsub("\f", "\\f")
  str = str:gsub("\n", "\\n")
  str = str:gsub("\r", "\\r")
  str = str:gsub("\t", "\\t")
  return str
end

function s_CSM_AD_NoticeSystem:HandleLineBreak(text)
  if text then
    local EscapeText = text
    local EscapeText = self:json_escape(EscapeText)
    local zeroWidthSpace = "<Blank>1</>"
    text = string.gsub(text, "\r\n", "\n")
    text = text:gsub([[
(
+)]], function(nl)
      local count = #nl
      local out = ""
      for i = 1, count - 1 do
        out = out .. "\n" .. zeroWidthSpace
      end
      return out .. "\n"
    end)
    if string.sub(text, 1, 1) == "\n" then
      text = zeroWidthSpace .. text
    end
    if string.sub(text, -1) == "\n" then
      text = text .. zeroWidthSpace
    end
  end
  return text
end

function s_CSM_AD_NoticeSystem:HandleOriginNoticeDatas(NoticeList)
  local Type1List = {}
  local Type2List = {}
  for i = 1, #NoticeList do
    if 1 == NoticeList[i].notice_type then
      Type1List[#Type1List + 1] = NoticeList[i]
    else
      Type2List[#Type2List + 1] = NoticeList[i]
    end
  end
  table.sort(Type1List, function(a, b)
    if a.push_time == b.push_time then
      return a.create_time > b.create_time
    else
      return a.push_time > b.push_time
    end
  end)
  table.sort(Type2List, function(a, b)
    if a.push_time == b.push_time then
      return a.create_time > b.create_time
    else
      return a.push_time > b.push_time
    end
  end)
  for i, v in ipairs(Type1List) do
    v.index = i
  end
  table.sort(Type1List, function(a, b)
    if a.priority == b.priority then
      return a.index < b.index
    end
    return a.priority > b.priority
  end)
  for i, v in ipairs(Type2List) do
    v.index = i
  end
  table.sort(Type2List, function(a, b)
    if a.priority == b.priority then
      return a.index < b.index
    end
    return a.priority > b.priority
  end)
  local subtab1 = {}
  for i = 1, #Type1List do
    subtab1[#subtab1 + 1] = {
      name = Type1List[i].short_title or Type1List[i].long_title,
      context = Type1List[i].content,
      notice_id = Type1List[i].notice_id,
      OriginContentList = Type1List[i].OriginContentList
    }
  end
  local subtab2 = {}
  for i = 1, #Type2List do
    subtab2[#subtab2 + 1] = {
      name = Type2List[i].short_title or Type2List[i].long_title,
      context = Type2List[i].content,
      notice_id = Type2List[i].notice_id,
      OriginContentList = Type2List[i].OriginContentList
    }
  end
  local MetaTable = getmetatable(self)
  if MetaTable then
    MetaTable.Super.WidgetTable = {
      maintab = {
        {
          name = {},
          subtab = subtab2
        },
        {
          name = {},
          subtab = subtab1
        }
      }
    }
    self.WidgetTable = MetaTable.Super.WidgetTable
  end
  self.NoticeForcePopId = _SP.LocalCacheManager:GetLCUserSetting(1, _SP.LocalCacheManager.SystemType.Announcement, "NoticeForcePopId")
  self.LastLoginRefreshTime = _SP.LocalCacheManager:GetLCUserSetting(1, _SP.LocalCacheManager.SystemType.Announcement, "LastLoginTime")
  local IsNeedPop, NewSavedId = self:IsNeedForcePopUpNotice(NoticeList)
  local IsFirstLogin = self:IsFirstLoginToday()
  local MainModuleType = self.ParentSubModule.MainModule:GetModuleType()
  if true == IsNeedPop and _SP.GEnv.AuthRequired and MainModuleType == _SP.CommonDefine.ModuleType.LoginV1 and _SP.VersionUpdateManager.Authentic.IsLoggedIn then
    for k, v in pairs(self.LastNoticeIDTable) do
      v.PopState = "NoNeedPop"
    end
    self:SaveNoticeIDTable()
    local CurRestrshTime = self:GetDayRefreshTimestamp()
    local CurDateTime = os.date("%Y-%m-%d %H:%M:%S", CurRestrshTime)
    self:OpenAnnouncePanel()
    _SP.Logger.Log("s_CSM_AD_NoticeSystem: CurDateTime: " .. CurDateTime)
    _SP.TrackSystem:ActiveAppLifecycleTrack({}, 163)
    _SP.LocalCacheManager:SaveUserSetting(1, _SP.LocalCacheManager.SystemType.Announcement, "NoticeForcePopId", tostring(NewSavedId))
    _SP.LocalCacheManager:SaveUserSetting(1, _SP.LocalCacheManager.SystemType.Announcement, "LastLoginTime", tostring(CurRestrshTime))
  end
end

function s_CSM_AD_NoticeSystem:CSReqAnnounceData()
  if _SP.NetWork:IsNetMode() then
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_NOTICE_LIST, {}, false)
  else
    self.noticeID = UE.USPHttpHelper.GetInst():HttpGet_CPP("http://10.160.32.5:8086/api/noticeV2/listApi?project=silver", "66666", self.OnGetHttpNoticeData)
  end
end

function s_CSM_AD_NoticeSystem:IsNeedForcePopUpNotice(NoticeList)
  local IsNeedPop = false
  local PopId = tonumber(self.NoticeForcePopId)
  if nil == PopId then
    PopId = -1
  end
  local NewSaveId = PopId
  for i = 1, #NoticeList do
    if 1 == NoticeList[i].login_force_popup and (nil == self.LastNoticeIDTable[NoticeList[i].notice_id] or self.LastNoticeIDTable[NoticeList[i].notice_id].PopState == "NeedPop") then
      NewSaveId = NoticeList[i].notice_id
      IsNeedPop = true
      _SP.Logger.Log("s_CSM_AD_NoticeSystem : PopupID: " .. NewSaveId)
      break
    end
  end
  return IsNeedPop, NewSaveId
end

function s_CSM_AD_NoticeSystem:IsFirstLoginToday()
  local LastLoginTimeStamp = tonumber(self.LastLoginRefreshTime)
  if nil == LastLoginTimeStamp then
    return true
  end
  local LastNewDay = LastLoginTimeStamp
  local CurNewDay = self:GetDayRefreshTimestamp()
  if LastNewDay == CurNewDay then
    local CurTimeStamp = math.floor(os.time())
    local CurTime = os.date("%Y-%m-%d %H:%M:%S", CurTimeStamp)
    local LastDateTime = os.date("%Y-%m-%d %H:%M:%S", LastNewDay)
    local CurDateTime = os.date("%Y-%m-%d %H:%M:%S", CurNewDay)
    _SP.Logger.Log("s_CSM_AD_NoticeSystem: LastNewDay == CurNewDay LastDateTime: " .. LastDateTime .. " CurDataTime: " .. CurDateTime .. " CurTime: " .. CurTime)
    return false
  elseif LastNewDay < CurNewDay then
    local CurTimeStamp = math.floor(os.time())
    local CurTime = os.date("%Y-%m-%d %H:%M:%S", CurTimeStamp)
    local LastDateTime = os.date("%Y-%m-%d %H:%M:%S", LastNewDay)
    local CurDateTime = os.date("%Y-%m-%d %H:%M:%S", CurNewDay)
    _SP.Logger.Log("s_CSM_AD_NoticeSystem: LastNewDay < CurNewDay LastDateTime:  " .. LastDateTime .. " CurDataTime: " .. CurDateTime .. " CurTime: " .. CurTime)
    return true
  end
end

function s_CSM_AD_NoticeSystem:GetDayRefreshTimestamp()
  local timeNow = os.time()
  timeNow = math.floor(timeNow)
  local dateTime = os.date("*t", timeNow)
  local fourAmToday = {
    year = dateTime.year,
    month = dateTime.month,
    day = dateTime.day,
    hour = 4,
    min = 0,
    sec = 0
  }
  if dateTime.hour < 4 then
    return os.time(fourAmToday)
  else
    local fourAmNextDay = {
      year = dateTime.year,
      month = dateTime.month,
      day = dateTime.day + 1,
      hour = 4,
      min = 0,
      sec = 0
    }
    return os.time(fourAmNextDay)
  end
end

function s_CSM_AD_NoticeSystem:OpenAnnouncePanel()
  local AnnouncementModule = self:GetOtherSubModule("Announcement")
  if not AnnouncementModule then
    return
  end
  AnnouncementModule:OpenAnnouncePanel()
end

return s_CSM_AD_NoticeSystem
