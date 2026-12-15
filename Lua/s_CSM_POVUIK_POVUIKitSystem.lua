local s_CSM_POVUIK_POVUIKitSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_POVUIK_POVUIKitSystem:OnConstruct()
  self.ActiveTrackPanelMap = {}
  self.ActiveTrackPointMap = {}
  self.ActiveCrosshair = nil
  self.TotalTrackPointCount = 0
end

function s_CSM_POVUIK_POVUIKitSystem:OnDestruct()
  self.ActiveTrackPanelMap = {}
  self.ActiveTrackPointMap = {}
  self.ActiveCrosshair = nil
  self.TotalTrackPointCount = 0
end

function s_CSM_POVUIK_POVUIKitSystem:RegisterTrackPanel(PanelKey, TrackPanelRef)
  if not PanelKey then
    _SP.Logger.LogError("s_CSM_POVUIK_POVUIKitSystem:RegisterTrackPanel PanelKey is nil")
    return
  end
  _SP.Logger.Log("s_CSM_POVUIK_POVUIKitSystem:RegisterTrackPanel PanelKey: %s", PanelKey)
  self.ActiveTrackPanelMap[PanelKey] = TrackPanelRef
end

function s_CSM_POVUIK_POVUIKitSystem:UnRegisterTrackPanel(PanelKey)
  if not PanelKey then
    _SP.Logger.LogError("s_CSM_POVUIK_POVUIKitSystem:UnRegisterTrackPanel PanelKey is nil")
    return
  end
  _SP.Logger.Log("s_CSM_POVUIK_POVUIKitSystem:UnRegisterTrackPanel PanelKey: %s", PanelKey)
  self.ActiveTrackPanelMap[PanelKey] = nil
end

function s_CSM_POVUIK_POVUIKitSystem:GetTrackPanel(PanelKey)
  return self.ActiveTrackPanelMap[PanelKey]
end

function s_CSM_POVUIK_POVUIKitSystem:GetAllTrackPanels()
  return self.ActiveTrackPanelMap
end

function s_CSM_POVUIK_POVUIKitSystem:AddTrackPointCount(Count)
  self.TotalTrackPointCount = self.TotalTrackPointCount + Count
end

function s_CSM_POVUIK_POVUIKitSystem:SubTrackPointCount(Count)
  self.TotalTrackPointCount = math.max(0, self.TotalTrackPointCount - Count)
end

function s_CSM_POVUIK_POVUIKitSystem:GetTotalTrackPointCount()
  return self.TotalTrackPointCount
end

function s_CSM_POVUIK_POVUIKitSystem:CanCreateTrackPoint(Count)
  local MaxCount = self.SubModuleConfig.MaxTrackPointCount
  return MaxCount >= self.TotalTrackPointCount + Count
end

function s_CSM_POVUIK_POVUIKitSystem:RegisterTrackPoint(TrackID, TrackPointInstance)
  if not TrackID then
    _SP.Logger.LogError("s_CSM_POVUIK_POVUIKitSystem:RegisterTrackPoint TrackID is nil")
    return
  end
  self.ActiveTrackPointMap[TrackID] = TrackPointInstance
end

function s_CSM_POVUIK_POVUIKitSystem:UnRegisterTrackPoint(TrackID)
  if not TrackID then
    return
  end
  self.ActiveTrackPointMap[TrackID] = nil
end

function s_CSM_POVUIK_POVUIKitSystem:GetTrackPointByTrackID(TrackID)
  return self.ActiveTrackPointMap[TrackID]
end

function s_CSM_POVUIK_POVUIKitSystem:GetAllTrackPoints()
  return self.ActiveTrackPointMap
end

function s_CSM_POVUIK_POVUIKitSystem:RegisterCrosshair(CrosshairRef)
  self.ActiveCrosshair = CrosshairRef
end

function s_CSM_POVUIK_POVUIKitSystem:GetCrosshair()
  return self.ActiveCrosshair
end

function s_CSM_POVUIK_POVUIKitSystem:ClearCrosshair()
  self.ActiveCrosshair = nil
end

return s_CSM_POVUIK_POVUIKitSystem
