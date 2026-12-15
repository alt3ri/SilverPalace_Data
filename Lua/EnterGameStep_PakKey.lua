local EnterGameDefines = require("Module/MainModule_LoginV1/SM_LoginV1_LoginV1/ModuleSystem/EnterGame/EnterGameDefines")
local EnterGameStep_PakKey = {}
EnterGameStep_PakKey.__index = EnterGameStep_PakKey
local ZERO_GUID = "00000000000000000000000000000000"

local function ExtractPakChunkNumber(filename)
  if type(filename) ~= "string" then
    return -1
  end
  local chunk = string.match(string.lower(filename), "^pakchunk(%d+)")
  if nil == chunk then
    return -1
  end
  return tonumber(chunk)
end

local function ShouldExcludeFromMatch(pakInfo)
  local filename = pakInfo.filename or ""
  local lowerFilename = string.lower(filename)
  local languageTag = pakInfo.languageTag
  local chunk = ExtractPakChunkNumber(filename)
  if chunk < 0 then
    _SP.Logger.LogError("[LoginProcedure] EnterGameStep_PakKey pak filename without pakchunk prefix, excluded: " .. filename)
    return true
  end
  if chunk < 2 then
    return true
  end
  if string.find(lowerFilename, "shaderbytecode", 1, true) then
    return true
  end
  if "SO" == languageTag or "StartUp" == languageTag then
    return true
  end
  if pakInfo.tag == "BaseResource" or pakInfo.tag == "BaseResource_PSO" then
    return true
  end
  if string.find(lowerFilename, "-base-", 1, true) then
    return true
  end
  return false
end

function EnterGameStep_PakKey.IsEnabled()
  if not _SP.VersionUpdateManager.IsHotUpdate then
    return false
  end
  if _SP.NetWork.IsStandAlone then
    return false
  end
  if not _SP.NetWork.ConnectLogin then
    return false
  end
  local pakMountExt = UE.UPakMountExt.Get()
  if nil == pakMountExt or not pakMountExt:IsRemotePakKeyEnabled() then
    return false
  end
  return true
end

function EnterGameStep_PakKey.New()
  local self = setmetatable({}, EnterGameStep_PakKey)
  self.Name = EnterGameDefines.StepName.PakKey
  self.chain = nil
  self:ResetRound()
  return self
end

function EnterGameStep_PakKey:IsPending()
  return self.pending == true
end

function EnterGameStep_PakKey:ResetRound()
  self.cache = {}
  self.pending = false
  self.closed = false
  self.rolledBack = false
  self:StopWaitTimer()
end

function EnterGameStep_PakKey:TryPass(chain)
  if self.closed and not self.rolledBack then
    return true
  end
  if not EnterGameStep_PakKey.IsEnabled() then
    self.closed = true
    _SP.Logger.Log("[LoginProcedure] EnterGameStep_PakKey skipped")
    return true
  end
  if self.pending then
    return false
  end
  self.chain = chain
  self:Send()
  return false
end

function EnterGameStep_PakKey:Cancel()
  self.chain = nil
  self:ResetRound()
end

function EnterGameStep_PakKey:Tick(deltaTime)
  if self.waitTimer ~= nil then
    self.waitTimer:TickEvent(deltaTime)
  end
end

function EnterGameStep_PakKey:OnReconnecting()
  if not self.pending then
    return
  end
  _SP.Logger.LogWarn("[LoginProcedure] EnterGameStep_PakKey:OnReconnecting drop in-flight round")
  self:ResetRound()
end

function EnterGameStep_PakKey:OnReestablished(chain)
  if self.closed then
    return
  end
  _SP.Logger.Log("[LoginProcedure] EnterGameStep_PakKey:OnReestablished resend query")
  self.chain = chain
  self:Send()
end

function EnterGameStep_PakKey:Send()
  self.cache = {}
  self.pending = true
  self.closed = false
  self.rolledBack = false
  local commonInfo = _SP.TrackSystem:GetDecodedCommonInfo()
  local identity = _SP.VersionUpdateManager.VersionQuery:GetIdentity()
  local body = {
    env = identity.env,
    plat = identity.plat,
    region = identity.region,
    version = identity.version,
    platform = commonInfo and commonInfo.user_platform
  }
  _SP.Logger.Log(string.format("[LoginProcedure] EnterGameStep_PakKey:Send env=%s plat=%s region=%s version=%s platform=%s", tostring(body.env), tostring(body.plat), tostring(body.region), tostring(body.version), tostring(body.platform)))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_PAK_KEY_QUERY, body, false)
  self:RestartWaitTimer()
end

function EnterGameStep_PakKey:OnNtf(msgInfo)
  if self.closed or self.rolledBack then
    _SP.Logger.LogWarn("[LoginProcedure] EnterGameStep_PakKey:OnNtf dropped as out-of-round")
    return
  end
  if not self.pending then
    _SP.Logger.LogWarn("[LoginProcedure] EnterGameStep_PakKey:OnNtf dropped, query not pending")
    return
  end
  if type(msgInfo) ~= "table" then
    return
  end
  local errorCode = msgInfo.result
  if type(errorCode) == "number" and 0 ~= errorCode then
    local textId = errorCode
    self:Fail(textId, errorCode)
    return
  end
  local pakKeys = msgInfo.pak_keys
  self:CacheEntries(pakKeys)
  _SP.Logger.Log(string.format("[LoginProcedure] EnterGameStep_PakKey:OnNtf received %d pak keys, is_finished=%s", #pakKeys, tostring(msgInfo.is_finished)))
  if msgInfo.is_finished ~= true then
    self:RestartWaitTimer()
    return
  end
  self:StopWaitTimer()
  if not self:Apply() then
    self:Fail(EnterGameDefines.TextId.PakKeyIncomplete)
    return
  end
  self.pending = false
  self.closed = true
  _SP.Logger.Log("[LoginProcedure] EnterGameStep_PakKey applied")
  if self.chain ~= nil then
    self.chain:OnStepPassed(self)
  end
end

function EnterGameStep_PakKey:Fail(textId, errorCode)
  if self.rolledBack then
    return
  end
  self.rolledBack = true
  self.closed = true
  self.pending = false
  self.cache = {}
  self:StopWaitTimer()
  _SP.Logger.LogError("[LoginProcedure] EnterGameStep_PakKey:Fail textId=" .. tostring(textId))
  if self.chain ~= nil then
    self.chain:OnStepFailed(self, textId, errorCode)
  end
end

function EnterGameStep_PakKey:StopWaitTimer()
  if self.waitTimer ~= nil then
    self.waitTimer:UnBind()
    self.waitTimer = nil
  end
end

function EnterGameStep_PakKey:RestartWaitTimer()
  self:StopWaitTimer()
  self.waitTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.waitTimer:Bind(self, self.OnWaitTimeout)
  self.waitTimer:Start(false, EnterGameDefines.PakKeyWaitTimeoutSec)
end

function EnterGameStep_PakKey:OnWaitTimeout()
  if not self.pending or self.closed then
    return
  end
  _SP.Logger.LogWarn("[LoginProcedure] EnterGameStep_PakKey:OnWaitTimeout")
  self:Fail(EnterGameDefines.TextId.PakKeyIncomplete)
end

function EnterGameStep_PakKey:CacheEntries(pakKeys)
  if type(pakKeys) ~= "table" then
    return
  end
  for _, pakKey in ipairs(pakKeys) do
    if type(pakKey) ~= "table" then
      _SP.Logger.LogError("[LoginProcedure] EnterGameStep_PakKey dirty pak key entry skipped")
    else
      local id = pakKey.id
      local key = pakKey.key
      if type(id) ~= "number" or type(key) ~= "string" or "" == key then
        _SP.Logger.LogError("[LoginProcedure] EnterGameStep_PakKey dirty pak key entry skipped id=" .. tostring(id))
      elseif self.cache[id] ~= nil then
        _SP.Logger.LogWarn("[LoginProcedure] EnterGameStep_PakKey duplicate pak key id skipped id=" .. tostring(id))
      else
        self.cache[id] = key
      end
    end
  end
end

function EnterGameStep_PakKey:CollectMatchSet()
  local paksInfo = _SP.VersionUpdateManager.PaksInfo
  if type(paksInfo) ~= "table" then
    return {}, false
  end
  local pakMountExt = UE.UPakMountExt.Get()
  local versionExt = UE.UVersionUpdateExt.Get()
  if nil == pakMountExt or nil == versionExt then
    _SP.Logger.LogError(string.format("[LoginProcedure] EnterGameStep_PakKey cpp ext unavailable, refuse to pass: pakMountExt=%s versionExt=%s", tostring(nil ~= pakMountExt), tostring(nil ~= versionExt)))
    return nil, false
  end
  local matchSet = {}
  local missingId = false
  for _, pakInfo in pairs(paksInfo) do
    local filename = pakInfo.filename or ""
    if string.sub(string.lower(filename), -4) == ".pak" and not ShouldExcludeFromMatch(pakInfo) then
      if versionExt:GetFileSize(pakInfo.localPath) <= 0 then
        _SP.Logger.LogWarn("[LoginProcedure] EnterGameStep_PakKey fileinfo pak missing on disk, skip id=" .. tostring(pakInfo.id))
      else
        local guid = pakMountExt:ReadPakEncryptionGuidDigits(pakInfo.localPath)
        if guid ~= ZERO_GUID and nil == pakInfo.id then
          missingId = true
        elseif nil == guid or "" == guid then
          _SP.Logger.LogError("[LoginProcedure] EnterGameStep_PakKey footer unreadable: " .. tostring(pakInfo.localPath))
          matchSet[pakInfo.id] = {failed = true, pakInfo = pakInfo}
        elseif guid ~= ZERO_GUID then
          matchSet[pakInfo.id] = {
            guid = guid,
            pakInfo = pakInfo,
            key = self.cache[pakInfo.id]
          }
        end
      end
    end
  end
  return matchSet, missingId
end

function EnterGameStep_PakKey:Apply()
  local matchSet, missingId = self:CollectMatchSet()
  if nil == matchSet then
    return false
  end
  if missingId and _SP.VersionUpdateManager.AuditNoDownload then
    _SP.Logger.LogError("[LoginProcedure] EnterGameStep_PakKey present audit pak has no id")
    return false
  end
  if missingId then
    _SP.Logger.LogWarn("[LoginProcedure] EnterGameStep_PakKey fileinfo has no id, skip match")
    self.cache = {}
    return true
  end
  local pakMountExt = UE.UPakMountExt.Get()
  if nil == pakMountExt then
    _SP.Logger.LogError("[LoginProcedure] EnterGameStep_PakKey pakMountExt unavailable at register time")
    return false
  end
  for id, entry in pairs(matchSet) do
    if entry.failed then
      return false
    end
    if nil == entry.key then
      _SP.Logger.LogError("[LoginProcedure] EnterGameStep_PakKey missing key for id=" .. tostring(id))
      return false
    end
    if not pakMountExt:RegisterPakKey(entry.guid, entry.key) then
      _SP.Logger.LogError("[LoginProcedure] EnterGameStep_PakKey register failed id=" .. tostring(id))
      return false
    end
  end
  return true
end

return EnterGameStep_PakKey
