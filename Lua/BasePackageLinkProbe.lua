local BasePackageLinkProbe = {}
BasePackageLinkProbe.TimeoutSeconds = 1.5
BasePackageLinkProbe.WatchdogSeconds = 2.5

function BasePackageLinkProbe.Now()
  local socket = _SP.socket
  if nil ~= socket and nil ~= socket.gettime then
    return socket.gettime()
  end
  return os.time()
end

function BasePackageLinkProbe.UsingOfficialAOSDownloadLink()
  return _SP.CPPUtil.GetPackageType() == "Release"
end

function BasePackageLinkProbe.OnInitialize()
  if BasePackageLinkProbe.UsingOfficialAOSDownloadLink() then
    BasePackageLinkProbe.MainBaseUrl = "https://apksilvercdn.leyuansu.com/apkv2/"
    BasePackageLinkProbe.BackupBaseUrl = nil
  else
    BasePackageLinkProbe.MainBaseUrl = "https://apksp.leyuansu.com/apk/"
    BasePackageLinkProbe.BackupBaseUrl = nil
  end
end

function BasePackageLinkProbe.HasBackup()
  if UE.USPHttpProbeLibrary == nil then
    return false
  end
  return nil ~= BasePackageLinkProbe.BackupBaseUrl
end

function BasePackageLinkProbe.RootOf(baseUrl)
  return string.match(baseUrl, "^(https?://[^/]+/)") or baseUrl
end

function BasePackageLinkProbe:StartOne(kind, baseUrl, onSettled)
  local settled = false
  
  local function Settle(reachable, milliseconds)
    if settled then
      return
    end
    settled = true
    onSettled(kind, true == reachable, milliseconds or 0)
  end
  
  local library = UE.USPHttpProbeLibrary
  if nil == library then
    _SP.Logger.LogWarn("[BasePackageLinkProbe] USPHttpProbeLibrary unavailable, kind=" .. tostring(kind))
    Settle(false, 0)
    return
  end
  local probeUrl = self.RootOf(baseUrl)
  _SP.Logger.Log("[BasePackageLinkProbe] send kind=" .. tostring(kind) .. " url=" .. tostring(probeUrl))
  local ok, err = pcall(library.Probe, probeUrl, self.TimeoutSeconds, function(_, bResponded, milliseconds)
    Settle(bResponded, tonumber(milliseconds) or 0)
  end)
  if not ok then
    _SP.Logger.LogWarn("[BasePackageLinkProbe] start failed, kind=" .. tostring(kind) .. ", err=" .. tostring(err))
    Settle(false, 0)
  end
end

function BasePackageLinkProbe:StartAll(onSettled)
  self:StartOne("main", self.MainBaseUrl, onSettled)
  self:StartOne("backup", self.BackupBaseUrl, onSettled)
end

return BasePackageLinkProbe
