local VersionQuery = {}
local json = require("Util/Json/dkjson")
local Utils = require("StartUpDev/MainModule_VersionUpdate/SM_VU_VersionUpdate/ModuleSystem/HotUpdateUtils")
VersionQuery.HttpRequestType = {QueryVerInfo = 3}
VersionQuery.RequestIntervalSec = 30
VersionQuery.TextId = {
  AreaInvalid = 1010000189,
  DataInvalid = 1010000015,
  OutOfDate = 1010000114,
  NetworkError = 1010000120
}

function VersionQuery:OnInitialize()
  self.httpRequestMap = {}
  self.lastQueryTime = -1
  self.bPassed = false
  self.TargetVersion = nil
  self.DelVersionChecked = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnRequestResponsedEventID = _SP.ThirdPartyCppEventCenter:RegisterCppEvent(UE.EThirdPartyLuaEvent.OnHttpRequestResponsed, self, self.OnHttpRequestResponsed)
end

function VersionQuery:OnUnInitialize()
  if self.OnRequestResponsedEventID then
    _SP.ThirdPartyCppEventCenter:UnRegisterCppEvent(self.OnRequestResponsedEventID)
    self.OnRequestResponsedEventID = nil
  end
  self.httpRequestMap = {}
  self.DelVersionChecked = nil
end

function VersionQuery:GetIdentity()
  local identity = {
    version = _SP.CPPUtil.GetLastestVersion(),
    plat = _SP.CPPUtil.TargetType(),
    env = _SP.CPPUtil.GetPackageType(),
    region = _SP.CPPUtil.GetRegionType()
  }
  if not _SP.IsShipping and _SP.VersionUpdateManager.Debug then
    identity.version = _SP.VersionUpdateManager.Debug_Version
    identity.plat = _SP.VersionUpdateManager.Debug_Plat
    identity.env = _SP.VersionUpdateManager.Debug_Env
    identity.region = _SP.VersionUpdateManager.Debug_Region
  end
  return identity
end

function VersionQuery:IsPassed()
  return self.bPassed == true
end

function VersionQuery:GetTargetVersion()
  return self.TargetVersion
end

function VersionQuery:Reset()
  self.bPassed = false
  self.TargetVersion = nil
  self.lastQueryTime = -1
  self.httpRequestMap = {}
end

function VersionQuery:Query(bForce)
  if not _SP.VersionUpdateManager.IsHotUpdate then
    _SP.Logger.Log("[LoginProcedure] VersionQuery:Query skip (not hot-update package), client_ver=" .. tostring(self:GetIdentity().version))
    self.bPassed = true
    return
  end
  local curTime = os.time()
  if not bForce and self.lastQueryTime >= 0 and curTime - self.lastQueryTime < VersionQuery.RequestIntervalSec then
    _SP.Logger.Log("[LoginProcedure] VersionQuery:Query throttled, lastQueryTime=" .. tostring(self.lastQueryTime) .. " curTime=" .. tostring(curTime) .. " interval=" .. tostring(VersionQuery.RequestIntervalSec))
    return
  end
  self.lastQueryTime = curTime
  local identity = self:GetIdentity()
  local hotUpdateUrl, reason = _SP.CPPUtil.GetHotUpdateUrl()
  if not hotUpdateUrl then
    _SP.Logger.LogError("VersionQuery:Query failed to get hot-update URL: " .. tostring(reason))
    self:BroadcastResult(false, VersionQuery.TextId.AreaInvalid)
    return
  end
  local url = Utils.BuildVersionQueryUrl(hotUpdateUrl, identity.version, identity.env, identity.plat, identity.region)
  _SP.Logger.Log(string.format("[LoginProcedure] VersionQuery:Query sending request, client_ver=%s bForce=%s url=%s", tostring(identity.version), tostring(bForce), tostring(url)))
  if not self:SendHttpRequest(url, 10, VersionQuery.HttpRequestType.QueryVerInfo) then
    self:BroadcastResult(false, VersionQuery.TextId.NetworkError)
  end
end

function VersionQuery:RegisterDelVersionChecked(luaObj, callback, ...)
  return self.DelVersionChecked:Register(luaObj, callback, ...)
end

function VersionQuery:UnregisterDelVersionChecked(bindId)
  if self.DelVersionChecked then
    self.DelVersionChecked:UnRegister(bindId)
  end
end

function VersionQuery:HasRequestTypeInFlight(requestType)
  for _, reqType in pairs(self.httpRequestMap) do
    if reqType == requestType then
      return true
    end
  end
  return false
end

function VersionQuery:SendHttpRequest(url, timeoutSec, requestType)
  if requestType == VersionQuery.HttpRequestType.QueryVerInfo and self:HasRequestTypeInFlight(requestType) then
    _SP.Logger.Log("[LoginProcedure] VersionQuery:SendHttpRequest ignore duplicate QueryVerInfo")
    return true
  end
  local httpExt = UE.UHttpExt.Get()
  if nil == httpExt then
    _SP.Logger.LogError("[LoginProcedure] VersionQuery:SendHttpRequest UHttpExt unavailable")
    return false
  end
  local uuid = httpExt:SendRequest(url, timeoutSec)
  if type(uuid) ~= "number" or uuid < 0 then
    _SP.Logger.LogError("[LoginProcedure] VersionQuery:SendHttpRequest failed for requestType " .. tostring(requestType))
    return false
  end
  self.httpRequestMap[uuid] = requestType
  return true
end

function VersionQuery:OnHttpRequestResponsed(UUID)
  local requestType = self.httpRequestMap[UUID]
  if not requestType then
    return
  end
  local state = UE.UHttpExt.Get():GetState(UUID)
  local content = UE.UHttpExt.Get():GetResponseContent(UUID)
  local bSucceeded = state == UE.EHttpState.Succeeded
  self.httpRequestMap[UUID] = nil
  if requestType == VersionQuery.HttpRequestType.QueryVerInfo then
    self:OnGetVerInfoRsp(content, bSucceeded, "")
  end
end

function VersionQuery:OnGetVerInfoRsp(MessageBody, bSucceeded, Cookie)
  local identity = self:GetIdentity()
  _SP.Logger.Log(string.format("[LoginProcedure] VersionQuery:OnGetVerInfoRsp bSucceeded=%s client_ver=%s", tostring(bSucceeded), tostring(identity.version)))
  if not bSucceeded then
    _SP.Logger.LogError(string.format("[LoginProcedure] VersionQuery:OnGetVerInfoRsp network error, client_ver=%s", tostring(identity.version)))
    self:BroadcastResult(false, VersionQuery.TextId.NetworkError)
    return
  end
  local data = json.decode(MessageBody)
  if nil == data then
    _SP.Logger.LogError("[LoginProcedure] VersionQuery:OnGetVerInfoRsp Version Info is nil")
    self:BroadcastResult(false, VersionQuery.TextId.DataInvalid)
    return
  end
  if nil == data.Data or 1 ~= #data.Data then
    _SP.Logger.LogError(string.format("[LoginProcedure] VersionQuery:OnGetVerInfoRsp data.Data invalid, client_ver=%s, resp=%s", tostring(identity.version), Utils.BuildRedactedVersionInfoLog(data)))
    self:BroadcastResult(false, VersionQuery.TextId.DataInvalid)
    return
  end
  self.TargetVersion = data.Data[1].ver
  _SP.Logger.Log(string.format("[LoginProcedure] VersionQuery:OnGetVerInfoRsp version compare: client=%s remote=%s", tostring(identity.version), tostring(self.TargetVersion)))
  local isOutOfDate
  if _SP.VersionUpdateManager.AuditNoDownload then
    isOutOfDate = Utils.IsNewApp(identity.version, self.TargetVersion)
  else
    isOutOfDate = Utils.IsNewVersion(identity.version, self.TargetVersion)
  end
  if isOutOfDate then
    _SP.Logger.LogError(string.format("[LoginProcedure] VersionQuery:OnGetVerInfoRsp client out of date, client=%s remote=%s", tostring(identity.version), tostring(self.TargetVersion)))
    self:BroadcastResult(false, VersionQuery.TextId.OutOfDate)
    return
  end
  _SP.Logger.Log(string.format("[LoginProcedure] VersionQuery:OnGetVerInfoRsp version check passed, client=%s remote=%s", tostring(identity.version), tostring(self.TargetVersion)))
  self.bPassed = true
  self:BroadcastResult(true, nil)
end

function VersionQuery:BroadcastResult(bPassed, textId)
  if self.DelVersionChecked then
    self.DelVersionChecked:Broadcast(bPassed, textId)
  end
end

return VersionQuery
