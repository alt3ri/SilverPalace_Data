local DataReportManager = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")

function DataReportManager:OnInitialize()
  self.profileName = "g_DataReportManager"
  self.CurData = {
    Device = {},
    User = {},
    Error = {}
  }
  self:InitDeviceData()
  local report_ok, report_error = pcall(function()
    self.DungeonTestReporter = _SP.MakeClass("Global/GlobalSystem/DungeonTestReport/g_DungeonTestReportSystem"):New()
    self.DungeonTestReporter:OnInitialize()
    _SP.DungeonTestReportSystem = self.DungeonTestReporter
  end)
  if not report_ok then
    if self.DungeonTestReporter ~= nil then
      pcall(self.DungeonTestReporter.OnUnInitialize, self.DungeonTestReporter)
    end
    self.DungeonTestReporter = nil
    _SP.Logger.LogWarn("[DungeonTestHighScore] Reporter initialization failed: %s", tostring(report_error))
  end
end

function DataReportManager:OnPostInitialize()
  _SP.Logger.Log("DataReportManager:OnPostInitialize")
  if self.DungeonTestReporter ~= nil then
    local ok, error_message = pcall(self.DungeonTestReporter.OnPostInitialize, self.DungeonTestReporter)
    if not ok then
      _SP.Logger.LogWarn("[DungeonTestHighScore] Reporter restore failed: %s", tostring(error_message))
    end
  end
end

function DataReportManager:OnUnInitialize()
  if self.DungeonTestReporter ~= nil then
    local ok, error_message = pcall(self.DungeonTestReporter.OnUnInitialize, self.DungeonTestReporter)
    if _SP.DungeonTestReportSystem == self.DungeonTestReporter then
      _SP.DungeonTestReportSystem = nil
    end
    self.DungeonTestReporter = nil
    if not ok then
      _SP.Logger.LogWarn("[DungeonTestHighScore] Reporter shutdown failed: %s", tostring(error_message))
    end
  end
end

function DataReportManager:InitDeviceData()
  self.CurData.Device.Udid = UE.FTrackLibrary.GetDeviceUdid()
  self.CurData.Device.CPU = UE.FCollInfoExtension.GetCPU_CPP()
  self.CurData.Device.GPU = UE.FCollInfoExtension.GetGPU_CPP()
  self.CurData.Device.SystemVersion = UE.FCollInfoExtension.GetSystemVersion_CPP()
  self.CurData.Device.BuildVersion = UE.FCollInfoExtension.GetBuildVersion_CPP()
  self.CurData.Device.PackageEnv = _SP.CPPUtil.GetPackageType()
end

function DataReportManager:GetCurData()
  self.CurData.User = _SP.NetWork:GetPlayerInfo()
  self.CurData.LogContent = _SP.SPUtil.GetLogInfo(300)
  return self.CurData
end

function DataReportManager:CopyDataToBoard()
  self.CurData.User = _SP.NetWork:GetPlayerInfo()
  self.CurData.LogContent = _SP.SPUtil.GetLogInfo(300)
  UE.USPFunctionLibrary.ClipboardCopy(self:TableToStr(self.CurData))
end

function DataReportManager:ToStringEx(value)
  if type(value) == "table" then
    return self:TableToStr(value)
  elseif type(value) == "string" then
    return "'" .. value .. "'"
  else
    return tostring(value)
  end
end

function DataReportManager:TableToStr(t)
  if nil == t then
    return ""
  end
  local retstr = "{"
  local i = 1
  for key, value in pairs(t) do
    local signal = ","
    if 1 == i then
      signal = ""
    end
    if key == i then
      retstr = retstr .. signal .. self:ToStringEx(value)
    elseif type(key) == "number" or type(key) == "string" then
      retstr = retstr .. signal .. "[" .. self:ToStringEx(key) .. "]=" .. self:ToStringEx(value)
    elseif type(key) == "userdata" then
      retstr = retstr .. signal .. "*s" .. self:TableToStr(getmetatable(key)) .. "*e" .. "=" .. self:ToStringEx(value)
    else
      retstr = retstr .. signal .. key .. "=" .. self:ToStringEx(value)
    end
    i = i + 1
  end
  retstr = retstr .. "}"
  return retstr
end

return DataReportManager
