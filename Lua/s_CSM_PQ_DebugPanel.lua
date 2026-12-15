local s_CSM_PQ_DebugPanel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_PQ_DebugPanel:OnConstruct()
  self._scheduler = self:GetSubModuleOtherSystem("Scheduler")
  self._text_frame_number = {
    "PopupQueue",
    "Frame ",
    _SP.GEnv.GameFrameNumber
  }
  self._text_full_screen = {
    "PopupQueue",
    "FullScreen: ",
    "None"
  }
  self._text_level_a = {
    "PopupQueue",
    "LevelA: ",
    "None"
  }
  self._text_level_b = {
    "PopupQueue",
    "LevelB: ",
    "None"
  }
  self._text_level_c = {
    "PopupQueue",
    "LevelC waiting:",
    "0"
  }
end

function s_CSM_PQ_DebugPanel:OnInitialize()
  self:ApplyPanelData()
end

function s_CSM_PQ_DebugPanel:OnUnInitialize()
end

function s_CSM_PQ_DebugPanel:OnCoreTick(DeltaTime)
  if not self.ParentSubModule:IsDebug() then
    return
  end
  self:UpdatePanelData()
end

function s_CSM_PQ_DebugPanel:_FormatLevelStatus(req, queueLen)
  local activePart = req and string.format("Active(Type=%s,Order=%d)", tostring(req.PopupType), req.Order) or "Active=None"
  return string.format("%s waiting=%d", activePart, queueLen)
end

function s_CSM_PQ_DebugPanel:UpdatePanelData()
  self._text_frame_number[3] = _SP.GEnv.GameFrameNumber
  if not self._scheduler then
    return
  end
  self._text_full_screen[3] = self:_FormatLevelStatus(self._scheduler.ActiveFullScreen, self._scheduler.FullScreenQueue:Length())
  self._text_level_a[3] = self:_FormatLevelStatus(self._scheduler.ActiveA, self._scheduler.LevelAQueue:Length())
  self._text_level_b[3] = self:_FormatLevelStatus(self._scheduler.ActiveB, self._scheduler.LevelBQueue:Length())
  self._text_level_c[3] = tostring(self._scheduler.LevelCQueue:Length())
  self:ApplyPanelData()
end

function s_CSM_PQ_DebugPanel:ApplyPanelData()
end

function s_CSM_PQ_DebugPanel:DumpQueues()
  if self._scheduler then
    self._scheduler:DumpQueues()
  end
end

return s_CSM_PQ_DebugPanel
