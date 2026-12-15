local C = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local ACTIONS = {
  "Fill",
  "Fit",
  "FitHeight",
  "FitWidth",
  "Auto",
  "PC",
  "Mobile",
  "ApplySizes",
  "Strict",
  "AreaFull",
  "Area16x9",
  "Area4x3",
  "Area21x9",
  "Area9x16",
  "ApplyArea",
  "Gacha",
  "LoadingA",
  "LoadingB",
  "Missing",
  "OpenPlay",
  "OpenOnly",
  "Play",
  "Pause",
  "Close",
  "Reopen",
  "Seek",
  "Rate",
  "Loop",
  "Audio",
  "ClearTexture",
  "AddMark",
  "RemoveMark",
  "ClearMarks",
  "HidePlayer",
  "HideParent",
  "Texture",
  "Material",
  "ClearLog"
}
local PRESETS = {
  Gacha = {
    "Gacha/Common/Gacha_Ceremony_10Time_female",
    2560,
    1080,
    1920,
    810
  },
  LoadingA = {
    "Loading/Loading_In_207001001001",
    2560,
    1080,
    1920,
    810
  },
  LoadingB = {
    "Loading/Loading_In_212001001001",
    2560,
    1080,
    1920,
    810
  },
  Missing = {
    "__MoviePlayerPanelTest_Missing__",
    2560,
    1080,
    1920,
    810
  }
}
local MATERIAL = "/Game/UI/Common/UIBP_P/MainModule_UnitTest/SM_UT_MoviePlayerPanelTest/M_MoviePlayerPanelTest.M_MoviePlayerPanelTest"
local MODES = {
  [0] = "Fill",
  [1] = "Fit",
  [2] = "FitHeight",
  [3] = "FitWidth"
}
local PLATFORMS = {
  [0] = "Auto",
  [1] = "PC",
  [2] = "Mobile"
}

local function yes(V)
  return V and "Yes" or "No"
end

local function vec(V)
  return V and string.format("%.1f x %.1f", V.X, V.Y) or "n/a"
end

function C:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.DelegateHandles = {}
  self.IsPanelShown = false
  self:_ResetHistory()
end

function C:_System()
  return self.ParentSubModule and self.ParentSubModule.SubSystems and self.ParentSubModule:GetSubModuleSystem("MoviePlayerPanelDiagnostics")
end

function C:_Player()
  return self.WidgetBP and self.WidgetBP.MoviePlayerPanel_Test
end

function C:_Text(Name, Value)
  if self.WidgetBP and self.WidgetBP[Name] then
    self.WidgetBP[Name]:SetText(tostring(Value))
  end
end

function C:_Input(Name)
  return tostring(self.WidgetBP[Name]:GetText())
end

function C:_Number(Name)
  local V = tonumber(self:_Input(Name))
  if nil == V or V ~= V or V == math.huge or V == -math.huge then
    self:_Record("INPUT", "Invalid number: " .. Name)
    return nil
  end
  return V
end

function C:_ResetHistory()
  self.Sequence = 0
  self.EventLog = {}
  self.Counts = {
    Opened = 0,
    Started = 0,
    Ended = 0,
    Mark = 0
  }
  self.LastOperation = "Waiting for input"
  self.LastResult = "n/a"
end

function C:_Record(Event, Detail)
  self.Sequence = self.Sequence + 1
  local Line = string.format("#%03d %s %s", self.Sequence, Event, tostring(Detail or ""))
  table.insert(self.EventLog, 1, Line)
  while #self.EventLog > 12 do
    table.remove(self.EventLog)
  end
  _SP.Logger.LogWithGFrameNumber("[MoviePlayerPanelTest] " .. Line)
  self:_Text("Text_Events", string.format([[
Opened %d | Started %d | Ended %d | Mark %d
%s]], self.Counts.Opened, self.Counts.Started, self.Counts.Ended, self.Counts.Mark, table.concat(self.EventLog, "\n")))
end

function C:_Bind(Delegate, Callback, ...)
  local H = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Delegate, self, Callback, ...)
  if H then
    self.DelegateHandles[#self.DelegateHandles + 1] = H
  end
end

function C:OnShow()
  if self.IsPanelShown then
    return
  end
  self.IsPanelShown = true
  self.AreaRatio = nil
  self.CustomArea = nil
  self.LastAreaKey = nil
  self.PlayerHidden = false
  self.ParentHidden = false
  self.OpenElapsed = nil
  self:_ResetHistory()
  _SP.SPUtil.ShowMouseCursor(true, "MoviePlayerPanelTest")
  local P = self:_Player()
  P:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.Overlay_PreviewParent:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  P:SetRequireExplicitVideoSize(true)
  P:SetLayoutPlatformOverride(UE.EMoviePlayerPanelLayoutPlatform.Auto)
  P:SetScaleMode(UE.EMoviePlayerPanelScaleMode.Fill)
  P:SetLooping(true)
  P:SetPlayAudio(true)
  P:SetAutoClearTexture(true)
  P:SetDisplayMaterial(nil)
  for _, A in ipairs(ACTIONS) do
    self:_Bind(self.WidgetBP["Button_" .. A].OnClicked, self._OnAction, A)
  end
  self:_Bind(P.OnMovieLoadFinish, self._OnMovieEvent, "Opened")
  self:_Bind(P.OnMovieStartPlay, self._OnMovieEvent, "Started")
  self:_Bind(P.OnMoviePlayOver, self._OnMovieEvent, "Ended")
  local H = _SP.DelegateEntry:RegisterCPPDelegate_IntParam(P.OnMarkPauseExecute, self, self._OnMark)
  if H then
    self.DelegateHandles[#self.DelegateHandles + 1] = H
  end
  self:_SelectPreset("LoadingA")
  local S = self:_System()
  if S then
    S:Attach(self)
  end
  self:_Record("SHOW", "Opened is NOT a first-frame-rendered notification.")
  self:SampleDiagnostics(0)
end

function C:_Cleanup()
  self.IsPanelShown = false
  local S = self:_System()
  if S then
    S:Detach(self)
  end
  for _, H in ipairs(self.DelegateHandles or {}) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(H)
  end
  self.DelegateHandles = {}
  local P = self:_Player()
  if P then
    P:ClearAllMarkPauses()
    P:Close()
  end
  self.OpenElapsed = nil
  _SP.SPUtil.ShowMouseCursor(false, "MoviePlayerPanelTest")
end

function C:OnHidden()
  self:_Cleanup()
end

function C:OnUnInitialize()
  self:_Cleanup()
end

function C:_ApplySizes()
  local W, H = self:_Number("Input_PCWidth"), self:_Number("Input_PCHeight")
  local MW, MH = self:_Number("Input_MobileWidth"), self:_Number("Input_MobileHeight")
  if nil == W or nil == H or nil == MW or nil == MH then
    return false
  end
  if math.abs(W) > 32768 or math.abs(H) > 32768 or math.abs(MW) > 32768 or math.abs(MH) > 32768 then
    self:_Record("INPUT", "Dimensions must be within +/-32768")
    return false
  end
  self:_Player():SetPCVideoSize(UE.FIntPoint(math.floor(W), math.floor(H)))
  self:_Player():SetMobileVideoSize(UE.FIntPoint(math.floor(MW), math.floor(MH)))
  return true
end

function C:_SelectPreset(Name)
  local V = PRESETS[Name]
  self:_Text("Input_Path", V[1])
  for I, K in ipairs({
    "Input_PCWidth",
    "Input_PCHeight",
    "Input_MobileWidth",
    "Input_MobileHeight"
  }) do
    self:_Text(K, V[I + 1])
  end
  self:_ApplySizes()
  self:_Record("PRESET", Name .. " (select only; press Open to change source)")
end

function C:_Open(AutoPlay)
  if not self:_ApplySizes() then
    return
  end
  local RelativePath = self:_Input("Input_Path")
  local Path = _SP.PathUtil.GetMoviePath(RelativePath)
  if RelativePath == PRESETS.Missing[1] then
    local Reference = _SP.PathUtil.GetMoviePath(PRESETS.LoadingA[1])
    local Start = Reference and string.find(Reference, PRESETS.LoadingA[1], 1, true)
    if Start then
      Path = string.sub(Reference, 1, Start - 1) .. RelativePath .. ".usm"
    end
    self:_Record("MISSING CASE", "Deliberately opening absent media: " .. tostring(Path))
  end
  if nil == Path or "" == Path then
    self:_Player():Close()
    self.OpenElapsed = nil
    self.LastResult = "PathUtil.GetMoviePath=empty (Open not called)"
    self:_Record("OPEN", "Path resolution failed; old source closed")
    return
  end
  self.OpenElapsed = 0
  local Accepted = self:_Player():OpenSourceByPath(Path, AutoPlay)
  self.LastResult = "OpenSourceByPath=" .. yes(Accepted) .. " (accepted, not playback success)"
  if not Accepted then
    self.OpenElapsed = nil
  end
  self:_Record("OPEN", "Accepted=" .. yes(Accepted) .. " AutoPlay=" .. yes(AutoPlay) .. " " .. Path)
end

function C:_OnMovieEvent(DelegateID, Event)
  if not self.IsPanelShown then
    return
  end
  self.Counts[Event] = self.Counts[Event] + 1
  if "Opened" == Event then
    self.OpenElapsed = nil
  end
  self:_Record(Event, string.format("time=%.3f", self:_Player():GetTimeSeconds()))
end

function C:_OnMark(DelegateID, ID)
  if not self.IsPanelShown then
    return
  end
  self.Counts.Mark = self.Counts.Mark + 1
  self:_Record("Mark", "ID=" .. tostring(ID))
end

function C:_OnAction(DelegateID, A)
  if not self.IsPanelShown then
    return
  end
  local P = self:_Player()
  self.LastOperation = A
  self.LastResult = "void / local command; observe live state"
  self:_Record("COMMAND", A)
  if "Fill" == A or "Fit" == A or "FitHeight" == A or "FitWidth" == A then
    P:SetScaleMode(UE.EMoviePlayerPanelScaleMode[A])
  elseif "Auto" == A or "PC" == A or "Mobile" == A then
    P:SetLayoutPlatformOverride(UE.EMoviePlayerPanelLayoutPlatform[A])
  elseif "ApplySizes" == A then
    self:_ApplySizes()
  elseif "Strict" == A then
    P:SetRequireExplicitVideoSize(not P.bRequireExplicitVideoSize)
  elseif PRESETS[A] then
    self:_SelectPreset(A)
  elseif "OpenPlay" == A then
    self:_Open(true)
  elseif "OpenOnly" == A then
    self:_Open(false)
  elseif "Play" == A then
    P:Play()
  elseif "Pause" == A then
    P:Pause()
  elseif "Close" == A then
    P:Close()
    self.OpenElapsed = nil
  elseif "Reopen" == A then
    P:Close()
    self:_Open(true)
  elseif "Loop" == A then
    P:SetLooping(not P:GetLooping())
  elseif "Audio" == A then
    P:SetPlayAudio(not P:GetPlayAudio())
  elseif "ClearTexture" == A then
    P:SetAutoClearTexture(not P:GetAutoClearTexture())
  elseif "Seek" == A then
    local V = self:_Number("Input_Seek")
    if V and V >= 0 then
      self.LastResult = "SeekSeconds=" .. yes(P:SeekSeconds(V))
      self:_Record("SEEK", self.LastResult)
    else
      self:_Record("INPUT", "Seek seconds must be non-negative")
    end
  elseif "Rate" == A then
    local V = self:_Number("Input_Rate")
    if V and V > 0 and V <= 8 then
      P:SetPlaybackRate(V)
      if P.PlayerHandle and P.PlayerHandle:GetBackend() == UE.ESPMediaSysBackend.Mana then
        self.LastResult = "SetPlaybackRate returned void; existing API does not forward rate to Mana"
        self:_Record("RATE LIMIT", self.LastResult)
      end
    else
      self:_Record("INPUT", "Rate must be > 0 and <= 8")
    end
  elseif "AddMark" == A then
    local V = self:_Number("Input_MarkTime")
    if V and V >= 0 then
      local ID = P:AddMarkPause(V)
      self:_Text("Input_MarkID", ID)
      self.LastResult = "AddMarkPause ID=" .. tostring(ID)
      self:_Record("ADD MARK", self.LastResult)
    end
  elseif "RemoveMark" == A then
    local V = self:_Number("Input_MarkID")
    if V then
      self.LastResult = "RemoveMarkPause=" .. yes(P:RemoveMarkPause(math.floor(V)))
      self:_Record("REMOVE MARK", self.LastResult)
    end
  elseif "ClearMarks" == A then
    P:ClearAllMarkPauses()
  elseif "HidePlayer" == A then
    self.PlayerHidden = not self.PlayerHidden
    P:SetVisibility(self.PlayerHidden and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  elseif "HideParent" == A then
    self.ParentHidden = not self.ParentHidden
    self.WidgetBP.Overlay_PreviewParent:SetVisibility(self.ParentHidden and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  elseif "Texture" == A then
    P:SetDisplayMaterial(nil)
  elseif "Material" == A then
    local M = UE.UObject.Load(MATERIAL)
    if M then
      P:SetDisplayMaterial(M)
    else
      self:_Record("MATERIAL", "Test material missing")
    end
  elseif "ClearLog" == A then
    self:_ResetHistory()
    self:_Record("HISTORY", "Cleared; live player unchanged")
  elseif "AreaFull" == A then
    self.AreaRatio = nil
    self.CustomArea = nil
  elseif "Area16x9" == A then
    self.AreaRatio = 1.7777777777777777
    self.CustomArea = nil
  elseif "Area4x3" == A then
    self.AreaRatio = 1.3333333333333333
    self.CustomArea = nil
  elseif "Area21x9" == A then
    self.AreaRatio = 2.3333333333333335
    self.CustomArea = nil
  elseif "Area9x16" == A then
    self.AreaRatio = 0.5625
    self.CustomArea = nil
  elseif "ApplyArea" == A then
    local W, H = self:_Number("Input_AreaWidth"), self:_Number("Input_AreaHeight")
    if W and H and W > 0 and H > 0 then
      self.CustomArea = {W, H}
    end
  end
  self:SampleDiagnostics(0)
end

function C:_RefreshArea()
  local B = self.WidgetBP
  local Size = UE.USlateBlueprintLibrary.GetLocalSize(B:GetCachedGeometry())
  if Size.X <= 0 or Size.Y <= 0 then
    return
  end
  local AreaKey = table.concat({
    Size.X,
    Size.Y,
    self.AreaRatio or 0,
    self.CustomArea and self.CustomArea[1] or 0,
    self.CustomArea and self.CustomArea[2] or 0
  }, ":")
  if self.LastAreaKey == AreaKey then
    return
  end
  self.LastAreaKey = AreaKey
  local Stage = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(B.Canvas_PreviewStage)
  local Controls = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(B.ScrollBox_Controls)
  local W, H
  if Size.X >= 1100 then
    W, H = Size.X * 0.67 - 24, Size.Y - 112
    Stage:SetPosition(UE.FVector2D(16, 64))
    Stage:SetSize(UE.FVector2D(W, H))
    Controls:SetPosition(UE.FVector2D(Size.X * 0.67, 64))
    Controls:SetSize(UE.FVector2D(Size.X * 0.33 - 16, Size.Y - 80))
  else
    W, H = Size.X - 32, math.max(120, Size.Y * 0.48 - 64)
    Stage:SetPosition(UE.FVector2D(16, 64))
    Stage:SetSize(UE.FVector2D(W, H))
    Controls:SetPosition(UE.FVector2D(16, H + 80))
    Controls:SetSize(UE.FVector2D(Size.X - 32, math.max(80, Size.Y - H - 96)))
  end
  W, H = math.max(1, W - 24), math.max(1, H - 24)
  if self.CustomArea then
    W, H = math.min(W, self.CustomArea[1]), math.min(H, self.CustomArea[2])
  elseif self.AreaRatio then
    if W / H > self.AreaRatio then
      W = H * self.AreaRatio
    else
      H = W / self.AreaRatio
    end
  end
  UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(B.Overlay_PreviewParent):SetSize(UE.FVector2D(W, H))
end

function C:SampleDiagnostics(Elapsed)
  if not self.IsPanelShown then
    return
  end
  self:_RefreshArea()
  local P = self:_Player()
  local I = P:GetLayoutInfo()
  local Playing = P.PlayerHandle ~= nil and P.PlayerHandle:IsPlaying()
  local Backend = P.PlayerHandle and ({
    [0] = "UE Native",
    [1] = "CriWare Mana"
  })[P.PlayerHandle:GetBackend()] or "none"
  if self.OpenElapsed then
    self.OpenElapsed = self.OpenElapsed + Elapsed
    if self.OpenElapsed >= 5 then
      self:_Record("WAIT", "No Opened callback after 5 visible seconds; diagnostic only")
      self.OpenElapsed = nil
    end
  end
  self:_Text("Text_State", string.format([[
Backend %s | Playing %s | HandleValid %s
Time %.3f / %.3f | Rate %.2f
Loop %s | Audio %s | AutoClear %s
Strict %s | Hidden player %s / parent %s
Last command: %s
API result: %s
Path: %s]], Backend, yes(Playing), yes(P:IsReady()), P:GetTimeSeconds(), P:GetDurationSeconds(), P:GetPlaybackRate(), yes(P:GetLooping()), yes(P:GetPlayAudio()), yes(P:GetAutoClearTexture()), yes(P.bRequireExplicitVideoSize), yes(self.PlayerHidden), yes(self.ParentHidden), self.LastOperation, self.LastResult, tostring(P.CurrentPlayPath)))
  self:_Text("Text_Layout", string.format([[
Mode %s | Draw via %s
Override %s -> Effective %s
Configured %s | Texture %s
Area %s | Draw %s | Offset %s
Layout valid %s | Compatibility size %s | Media opened %s
Configured ratio is authoritative. Platform override does NOT change source/backend.]], MODES[I.ScaleMode] or tostring(I.ScaleMode), P.MaterialForImage and "Material" or "Texture", PLATFORMS[P.LayoutPlatformOverride] or tostring(P.LayoutPlatformOverride), PLATFORMS[I.Platform] or tostring(I.Platform), vec(I.ConfiguredSize), vec(I.TextureSize), vec(I.AreaSize), vec(I.DrawSize), vec(I.DrawOffset), yes(I.bLayoutValid), yes(I.bUsingCompatibilitySize), yes(I.bMediaOpened)))
end

return C
