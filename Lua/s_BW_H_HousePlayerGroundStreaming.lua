local s_BW_H_HousePlayerGroundStreaming = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_H_HousePlayerGroundStreaming:OnConstruct()
  self._bRealtySessionActive = false
  self._PlayerStreamingAnchorLocation = nil
  self._streamingSourceLoadModule = nil
end

function s_BW_H_HousePlayerGroundStreaming:OnInitialize()
  self._streamingSourceLoadModule = self:GetOtherSubModule("StreamingSourceLoad")
end

function s_BW_H_HousePlayerGroundStreaming:OnUnInitialize()
  self:EndRealtySession("PlayerGroundSystemUnInitialize")
  self._streamingSourceLoadModule = nil
end

function s_BW_H_HousePlayerGroundStreaming:_GetCurrentPlayerLocation()
  local RoleManager = self:GetOtherSubModule("RoleManager")
  if not RoleManager then
    return nil
  end
  local X, Y, Z = RoleManager:GetCurrentCharacterLocation()
  if type(X) ~= "number" or type(Y) ~= "number" or type(Z) ~= "number" then
    return nil
  end
  return {
    x = X,
    y = Y,
    z = Z
  }
end

function s_BW_H_HousePlayerGroundStreaming:_CalculateDistance3D(LocationA, LocationB)
  local DeltaX = LocationA.x - LocationB.x
  local DeltaY = LocationA.y - LocationB.y
  local DeltaZ = LocationA.z - LocationB.z
  return math.sqrt(DeltaX * DeltaX + DeltaY * DeltaY + DeltaZ * DeltaZ)
end

function s_BW_H_HousePlayerGroundStreaming:_FormatLocation(Location)
  if not Location then
    return "nil"
  end
  return string.format("(%.3f,%.3f,%.3f)", Location.x, Location.y, Location.z)
end

function s_BW_H_HousePlayerGroundStreaming:_LogStreamingDecision(Event, Reason, Anchor, PlayerLocation, Distance3D, Radius, ReuseThreshold)
  _SP.Logger.LogWithGFrameNumber("[Realty][StreamingTrace] Source=PlayerGround Event=%s Reason=%s Anchor=%s PlayerLocation=%s Distance3D=%s Radius=%s ReuseThreshold=%s", Event, Reason, self:_FormatLocation(Anchor), self:_FormatLocation(PlayerLocation), tostring(Distance3D), tostring(Radius), tostring(ReuseThreshold))
end

function s_BW_H_HousePlayerGroundStreaming:BeginRealtySession()
  local PlayerRadius = self.ParentSubModule.SubModuleConfig.PlayerStreamingRadius
  local ReuseThreshold = PlayerRadius * 0.5
  if self._bRealtySessionActive then
    local Anchor = self._PlayerStreamingAnchorLocation
    if not Anchor then
      self:_LogStreamingDecision("Reuse", "MissingAnchor", nil, nil, nil, PlayerRadius, ReuseThreshold)
      return
    end
    local PlayerLocation = self:_GetCurrentPlayerLocation()
    if not PlayerLocation then
      self:_LogStreamingDecision("Reuse", "PlayerLocationUnavailable", Anchor, nil, nil, PlayerRadius, ReuseThreshold)
      return
    end
    local Distance3D = self:_CalculateDistance3D(Anchor, PlayerLocation)
    if ReuseThreshold >= Distance3D then
      return
    end
    if not self._streamingSourceLoadModule then
      self:_LogStreamingDecision("Reuse", "StreamingSourceLoadUnavailable", Anchor, PlayerLocation, Distance3D, PlayerRadius, ReuseThreshold)
      return
    end
    self:_LogStreamingDecision("Recreate", "BeyondReuseThreshold", Anchor, PlayerLocation, Distance3D, PlayerRadius, ReuseThreshold)
    self:_LogStreamingDecision("Destroy", "RecreateBeyondReuseThreshold", Anchor, PlayerLocation, Distance3D, PlayerRadius, ReuseThreshold)
    self._streamingSourceLoadModule:DisablePlayerFollowStreamingSource()
    self._streamingSourceLoadModule:EnablePlayerFollowStreamingSource(PlayerRadius)
    self._PlayerStreamingAnchorLocation = PlayerLocation
    self:_LogStreamingDecision("Create", "RecreateBeyondReuseThreshold", PlayerLocation, PlayerLocation, nil, PlayerRadius, ReuseThreshold)
    return
  end
  local PlayerLocation = self:_GetCurrentPlayerLocation()
  if not PlayerLocation then
    self._bRealtySessionActive = false
    self._PlayerStreamingAnchorLocation = nil
    self:_LogStreamingDecision("CreateFailed", "PlayerLocationUnavailable", nil, nil, nil, PlayerRadius, ReuseThreshold)
    return
  end
  if not self._streamingSourceLoadModule then
    self._bRealtySessionActive = false
    self._PlayerStreamingAnchorLocation = nil
    self:_LogStreamingDecision("CreateFailed", "StreamingSourceLoadUnavailable", nil, PlayerLocation, nil, PlayerRadius, ReuseThreshold)
    return
  end
  self._streamingSourceLoadModule:EnablePlayerFollowStreamingSource(PlayerRadius)
  self._bRealtySessionActive = true
  self._PlayerStreamingAnchorLocation = PlayerLocation
  self:_LogStreamingDecision("Create", "FirstBegin", PlayerLocation, PlayerLocation, nil, PlayerRadius, ReuseThreshold)
end

function s_BW_H_HousePlayerGroundStreaming:EndRealtySession(Reason)
  local bWasActive = self._bRealtySessionActive
  local Anchor = self._PlayerStreamingAnchorLocation
  self._bRealtySessionActive = false
  self._PlayerStreamingAnchorLocation = nil
  if not self._streamingSourceLoadModule then
    if bWasActive then
      local PlayerRadius = self.ParentSubModule.SubModuleConfig.PlayerStreamingRadius
      self:_LogStreamingDecision("DestroyFailed", "StreamingSourceLoadUnavailable", Anchor, nil, nil, PlayerRadius, PlayerRadius * 0.5)
    end
    return
  end
  if bWasActive then
    local PlayerRadius = self.ParentSubModule.SubModuleConfig.PlayerStreamingRadius
    self:_LogStreamingDecision("Destroy", Reason or "Unknown", Anchor, nil, nil, PlayerRadius, PlayerRadius * 0.5)
  end
  self._streamingSourceLoadModule:DisablePlayerFollowStreamingSource()
end

return s_BW_H_HousePlayerGroundStreaming
