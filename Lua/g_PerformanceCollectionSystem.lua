local PerformanceCollectionSystem = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")

function PerformanceCollectionSystem:OnInitialize()
  _SP.Logger.Log("PerformanceCollectionSystem:OnInitialize")
  self.profileName = "PerformanceCollectionSystem"
  self.IsCollectPlayerLocation = false
  self.PlayerLocationCSVPath = nil
  self.PlayerLocationList = {}
  self.IsCollectLLMTimeStamp = false
  self.LLMTimeStampPath = nil
  self.LLMTimeStampStart = nil
  self.LLMTimeStampList = {}
  if _SP.IsShipping then
    return
  end
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_Global(self, self.OnCoreTick)
  self:InitLLMTimeStamp()
end

function PerformanceCollectionSystem:OnUnInitialize()
  _SP.Logger.Log("PerformanceCollectionSystem:OnUnInitialize")
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_Global(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  if self.IsCollectLLMTimeStamp then
    self:RecordLLMTimeStampEnd()
  end
end

function PerformanceCollectionSystem:OnCoreTick(delta)
  if not self.IsCollectPlayerLocation then
    return
  end
  self.TimeAccumulator = (self.TimeAccumulator or 0) + delta
  if self.TimeAccumulator < 1.0 then
    return
  end
  self.TimeAccumulator = 0
  local GameElapsedSeconds = UE.USPFunctionLibrary:GetGameElapsedSeconds()
  local Player = UE.UGameplayStatics.GetPlayerCharacter(_SP.GetWorld(), 0)
  if not Player then
    return
  end
  local PlayerLocation = Player:K2_GetActorLocation()
  local WorldID = 0
  local WorldRegionModule = _SP.ModuleManager.CurrentModule:GetSubModule("WorldRegionModule")
  if nil ~= WorldRegionModule then
    WorldID = WorldRegionModule:GetCurrentWorldID()
  end
  self.PlayerLocationList[#self.PlayerLocationList + 1] = string.format("%.2f,%d,\"%.1f,%.1f,%.1f\"\n", GameElapsedSeconds, WorldID, PlayerLocation.X, PlayerLocation.Y, PlayerLocation.Z)
end

function PerformanceCollectionSystem:StartCollectPlayerLocation(Date)
  _SP.Logger.Log("PerformanceCollectionSystem:StartCollectPlayerLocation")
  if self.IsCollectPlayerLocation then
    self:StopCollectPlayerLocation()
  end
  self.PlayerLocationCSVPath = string.format("PerformanceCollection/PlayerLocation_%s.csv", Date)
  self.IsCollectPlayerLocation = true
  self.PlayerLocationList[1] = "Time,WorldID,PlayerLocation\n"
  _SP.LoadManager:SaveStringToFile("Profiling", "profiling", _SP.PathUtil.DirectoryType.Saved)
end

function PerformanceCollectionSystem:StopCollectPlayerLocation()
  _SP.Logger.Log("PerformanceCollectionSystem:StopCollectPlayerLocation")
  if not self.IsCollectPlayerLocation then
    return
  end
  local content = table.concat(self.PlayerLocationList)
  _SP.LoadManager:SaveStringToFile(self.PlayerLocationCSVPath, content, _SP.PathUtil.DirectoryType.Saved)
  _SP.LoadManager:DeleteFile("Profiling", _SP.PathUtil.DirectoryType.Saved)
  self.PlayerLocationCSVPath = nil
  self.IsCollectPlayerLocation = false
  self.PlayerLocationList = {}
end

function PerformanceCollectionSystem:InitLLMTimeStamp()
  local Date = os.date("%Y%m%d_%H%M%S")
  self.LLMTimeStampPath = string.format("PerformanceCollection/LLMTimeStamp_%s.csv", Date)
  self.LLMTimeStampList[1] = "StartTime,EndTime\n"
end

function PerformanceCollectionSystem:RecordLLMTimeStampStart()
  if self.IsCollectLLMTimeStamp and self.LLMTimeStampStart ~= nil then
    _SP.Logger.LogFormat("RecordLLMTimeStampStart skipped: timestamp already active, starttime=%.2f", self.LLMTimeStampStart)
    return false
  end
  self.LLMTimeStampStart = UE.USPFunctionLibrary:GetGameElapsedSeconds()
  self.IsCollectLLMTimeStamp = true
  return true
end

function PerformanceCollectionSystem:RecordLLMTimeStampEnd()
  if not self.IsCollectLLMTimeStamp or type(self.LLMTimeStampStart) ~= "number" then
    _SP.Logger.Log("RecordLLMTimeStampEnd skipped: no active timestamp")
    self.IsCollectLLMTimeStamp = false
    self.LLMTimeStampStart = nil
    return false
  end
  local GameElapsedSeconds = UE.USPFunctionLibrary:GetGameElapsedSeconds()
  self.LLMTimeStampList[#self.LLMTimeStampList + 1] = string.format("%.2f,%.2f\n", self.LLMTimeStampStart, GameElapsedSeconds)
  _SP.Logger.LogFormat("RecordLLMTimeStamp: starttime=%.2f, endtime=%.2f", self.LLMTimeStampStart, GameElapsedSeconds)
  local content = table.concat(self.LLMTimeStampList)
  _SP.LoadManager:SaveStringToFile(self.LLMTimeStampPath, content, _SP.PathUtil.DirectoryType.Saved)
  self.IsCollectLLMTimeStamp = false
  self.LLMTimeStampStart = nil
  return true
end

return PerformanceCollectionSystem
