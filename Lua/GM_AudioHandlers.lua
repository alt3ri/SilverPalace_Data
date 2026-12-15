local SPGameSystemManagerClass = UE.USPGameSystemManager
local SPAudioSystemClass = UE.USPAudioSystem

local function GMAudio_GetAudioSystem()
  local SystemManager = SPGameSystemManagerClass.Get(_SP.OwningGameInstance)
  if not SystemManager then
    return nil
  end
  return SystemManager:GetGameSystem(SPAudioSystemClass.StaticClass())
end

local function GMAudio_Get3DAudioSystem()
  local CurrentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  local AudioModule = CurrentModule and CurrentModule.SubModules and CurrentModule.SubModules.AudioSystem
  if not AudioModule then
    return nil
  end
  return AudioModule:GetSubModuleSystem("3DAudioSystem")
end

local function GMAudio_SetVolumeRTPC(Param1, RTPC)
  local Value = tonumber(Param1 and Param1[1])
  if not Value then
    return
  end
  Value = math.max(0, math.min(100, Value))
  _SP.AudioUtil.SetRTPCValue(Value, RTPC)
  _SP.Logger.Log(string.format("[GMAudio] SetVolume %s = %.2f", RTPC, Value))
end

local function GMAudio_2DListFieldAfter(Line, Label)
  local StartIndex = string.find(Line, Label, 1, true)
  if nil == StartIndex then
    return ""
  end
  local Value = string.sub(Line, StartIndex + #Label)
  local SplitIndex = string.find(Value, "\239\188\140", 1, true)
  if nil ~= SplitIndex then
    Value = string.sub(Value, 1, SplitIndex - 1)
  end
  return Value
end

local function GMAudio_2DListContainsQuery(Line, Query)
  if "" == Query then
    return true
  end
  local EventName = string.lower(GMAudio_2DListFieldAfter(Line, "EventName\239\188\154"))
  local AudioID = string.lower(GMAudio_2DListFieldAfter(Line, "AudioEventID\239\188\154"))
  local PlayingID = string.lower(GMAudio_2DListFieldAfter(Line, "PlayingID\239\188\154"))
  return string.find(EventName, Query, 1, true) ~= nil or string.find(AudioID, Query, 1, true) ~= nil or string.find(PlayingID, Query, 1, true) ~= nil
end

local function GMAudio_2DListApplySearchEdits(State, SearchEdits)
  local bQueryChanged = false
  for Index = 1, #SearchEdits do
    local Code = string.byte(SearchEdits, Index)
    if 8 == Code then
      if #State.FilterText > 0 then
        State.FilterText = string.sub(State.FilterText, 1, #State.FilterText - 1)
        bQueryChanged = true
      end
    elseif 27 == Code then
      State.Focused = false
    elseif nil ~= Code and Code >= 32 and Code < 127 then
      State.FilterText = State.FilterText .. string.char(Code)
      bQueryChanged = true
    end
  end
  if bQueryChanged then
    State.ScrollOffset = 0
  end
end

local TwoDListDrawCache

local function GMAudio_Get2DListDrawCache()
  if nil == TwoDListDrawCache then
    TwoDListDrawCache = {
      White = UE.FLinearColor(1, 1, 1, 1),
      Black = UE.FLinearColor(0, 0, 0, 1),
      Background = UE.FLinearColor(0, 0, 0, 0.55),
      Placeholder = UE.FLinearColor(1, 1, 1, 0.45),
      SearchBorder = UE.FLinearColor(1, 1, 1, 0.25),
      Track = UE.FLinearColor(1, 1, 1, 0.18),
      Thumb = UE.FLinearColor(1, 1, 1, 0.75),
      Zero = UE.FVector2D(0, 0),
      One = UE.FVector2D(1, 1),
      Center = UE.FVector2D(0.5, 0.5),
      Position = UE.FVector2D(0, 0),
      Size = UE.FVector2D(0, 0)
    }
  end
  return TwoDListDrawCache
end

local function GMAudio_ParseBool(Value)
  if true == Value or 1 == Value then
    return true
  end
  if type(Value) ~= "string" then
    return false
  end
  Value = string.lower(Value)
  return "1" == Value or "true" == Value or "yes" == Value or "on" == Value
end

return function(GMSystem)
  function GMSystem:GMAudio_PlayAt2D(Param1, Param2)
    if not Param1 or "" == Param1[1] then
      return
    end
    local AudioID = tonumber(Param1[1])
    if not AudioID then
      return
    end
    local Tag = nil ~= Param1[2] and "" ~= Param1[2] and Param1[2] or "GM"
    _SP.AudioUtil.PlayAudioAt2DSync(AudioID, Tag)
  end
  
  function GMSystem:GMAudio_PlayAtES2D(Param1, Param2)
    local PlotID = tonumber(Param1 and Param1[1])
    if not PlotID or PlotID <= 0 then
      _SP.Logger.LogError("[GMAudio] AtES2D rejected: PlotID must be greater than 0")
      return
    end
    local Tag = Param1 and nil ~= Param1[2] and "" ~= Param1[2] and Param1[2] or "GM"
    local PlayingID = _SP.AudioUtil.PlayESAudioAt2DSync(PlotID, Tag)
    if PlayingID and PlayingID > 0 then
      _SP.Logger.Log(string.format("[GMAudio] AtES2D PlotID=%d Tag=%s PlayingID=%d", PlotID, Tag, PlayingID))
    else
      _SP.Logger.LogError(string.format("[GMAudio] AtES2D failed PlotID=%d Tag=%s PlayingID=%s", PlotID, Tag, tostring(PlayingID)))
    end
  end
  
  function GMSystem:GMAudio_PlayTaskControlledAudio(Param1, Param2)
    local instanceID = tonumber(Param1 and Param1[1])
    if not instanceID then
      _SP.Logger.LogError("[GMAudio] PlayTaskControlledAudio rejected: InstanceID must be a number")
      return
    end
    local audio3DSystem = GMAudio_Get3DAudioSystem()
    if not audio3DSystem then
      _SP.Logger.LogWarn("[GMAudio] 3DAudioSystem is not available")
      return
    end
    audio3DSystem:PlayTaskControlledAudio(instanceID)
  end
  
  function GMSystem:GMAudio_StopByPlayingID(Param1, Param2)
    if not Param1 or "" == Param1[1] then
      return
    end
    local PlayingID = tonumber(Param1[1])
    if not PlayingID then
      return
    end
    _SP.AudioUtil.StopPlayAudio(PlayingID, "GM")
  end
  
  function GMSystem:GMAudio_StopAll(Param1, Param2)
    _SP.AudioUtil.StopAllPlayAudio("GM_StopAll")
  end
  
  function GMSystem:GMAudio_SetRTPC(Param1, Param2)
    if not Param1 or "" == Param1[1] then
      return
    end
    local RTPC = Param1[1]
    local Value = tonumber(Param1[2]) or 0
    _SP.AudioUtil.SetRTPCValue(Value, RTPC)
  end
  
  function GMSystem:GMAudio_SetTickInterval(Param1, Param2)
    local Interval = tonumber(Param1 and Param1[1])
    if not Interval then
      return
    end
    _SP.AudioUtil.AudioTickInterval = Interval
  end
  
  function GMSystem:GMAudio_SetMusicVolume(Param1, Param2)
    GMAudio_SetVolumeRTPC(Param1, "Volume_Mus")
  end
  
  function GMSystem:GMAudio_SetVoiceVolume(Param1, Param2)
    GMAudio_SetVolumeRTPC(Param1, "Volume_VO")
  end
  
  function GMSystem:GMAudio_SetSFXVolume(Param1, Param2)
    GMAudio_SetVolumeRTPC(Param1, "Volume_SFX")
  end
  
  function GMSystem:GMAudio_ToggleFullLog(Param1, Param2)
    local Text = Param2.cmdInfo.Text
    local CurrentValue = self.currentCheckBoxValue[Text]
    if nil == CurrentValue then
      CurrentValue = Param2.CheckBoxSaveValue == true
    end
    local NewValue = not CurrentValue
    SPAudioSystemClass.SetAudioFullLog_CPP(NewValue)
    self.currentCheckBoxValue[Text] = NewValue
  end
  
  function GMSystem:GMAudio_ToggleDebugPanel(Param1, Param2)
    local Text = Param2.cmdInfo.Text
    local CurrentValue = self.currentCheckBoxValue[Text]
    if nil == CurrentValue then
      CurrentValue = Param2.CheckBoxSaveValue == true
    end
    local NewValue = not CurrentValue
    SPAudioSystemClass.SetShowDebugPanel_CPP(NewValue, _SP.GetWorld())
    self.currentCheckBoxValue[Text] = NewValue
  end
  
  function GMSystem:GMAudio_ToggleAudioInstanceVisualization(Param1, Param2)
    local NewValue = Param2.CheckBoxSaveValue ~= true
    local Text = Param2.cmdInfo and Param2.cmdInfo.Text or "\229\144\175\231\148\168\233\159\179\233\162\145\229\174\158\228\190\139\229\143\175\232\167\134\229\140\150"
    local Audio3DSystem = GMAudio_Get3DAudioSystem()
    if Audio3DSystem and Audio3DSystem.SetAudioInstanceVisualizationEnabled then
      Audio3DSystem:SetAudioInstanceVisualizationEnabled(NewValue)
    else
      _SP.Logger.LogWarn("3DAudioSystem is not available, audio instance visualization refresh stays off")
    end
    SPAudioSystemClass.SetShowAudioInstanceVisualization_CPP(NewValue, _SP.GetWorld())
    if not NewValue then
      self.AudioInstanceVisualizationSearchState = nil
      self.AudioInstanceVisualizationSearchFont = nil
    end
    self.currentCheckBoxValue = self.currentCheckBoxValue or {}
    self.currentCheckBoxValue[Text] = NewValue
  end
  
  function GMSystem:GMAudio_ToggleAudioInstanceAttenuation(Param1, Param2)
    local NewValue = Param2.CheckBoxSaveValue ~= true
    local Text = Param2.cmdInfo and Param2.cmdInfo.Text or "\230\152\190\231\164\186\233\159\179\233\162\145\229\174\158\228\190\139\229\143\175\232\167\134\229\140\150\232\161\176\229\135\143"
    local Audio3DSystem = GMAudio_Get3DAudioSystem()
    if Audio3DSystem and Audio3DSystem.SetAudioInstanceAttenuationEnabled then
      Audio3DSystem:SetAudioInstanceAttenuationEnabled(NewValue)
    end
    SPAudioSystemClass.SetShowAudioInstanceAttenuation_CPP(NewValue, _SP.GetWorld())
    self.currentCheckBoxValue = self.currentCheckBoxValue or {}
    self.currentCheckBoxValue[Text] = NewValue
  end
  
  function GMSystem:GMAudio_DrawAudioInstanceVisualizationSearch(HUD, Canvas)
    local Text = "\229\144\175\231\148\168\233\159\179\233\162\145\229\174\158\228\190\139\229\143\175\232\167\134\229\140\150"
    if self.currentCheckBoxValue == nil or self.currentCheckBoxValue[Text] ~= true or nil == Canvas then
      return
    end
    if nil == SPAudioSystemClass or nil == SPAudioSystemClass.CollectAudioInstanceVisualizationSearch_CPP then
      return
    end
    local Snapshot = SPAudioSystemClass.CollectAudioInstanceVisualizationSearch_CPP(_SP.GetWorld())
    if type(Snapshot) ~= "table" then
      return
    end
    local State = self.AudioInstanceVisualizationSearchState or {
      FilterText = "",
      Focused = false,
      MouseWasDown = false
    }
    State.FilterText = State.FilterText or ""
    State.Focused = true == State.Focused
    self.AudioInstanceVisualizationSearchState = State
    local PreviousFilter = State.FilterText
    GMAudio_2DListApplySearchEdits(State, tostring(Snapshot.SearchEdits or ""))
    if State.FilterText ~= PreviousFilter and nil ~= SPAudioSystemClass.SetAudioInstanceVisualizationSearchText_CPP then
      SPAudioSystemClass.SetAudioInstanceVisualizationSearchText_CPP(State.FilterText, _SP.GetWorld())
    end
    local DrawCache = GMAudio_Get2DListDrawCache()
    local Font = self.AudioInstanceVisualizationSearchFont
    if nil == Font then
      Font = UE.LoadObject("/Game/Font/Packs/ZH/SPUIFont_ZH_Default.SPUIFont_ZH_Default")
      self.AudioInstanceVisualizationSearchFont = Font
    end
    if nil == Font then
      return
    end
    local Margin = 24
    local Padding = 8
    local LineHeight = 22
    local PanelWidth = math.min(520, Canvas.SizeX - Margin * 2)
    local PanelHeight = Padding * 2 + LineHeight * 2
    local PanelX = Canvas.SizeX - Margin - PanelWidth
    local TwoDListHeight = Padding * 2 + LineHeight * 10
    local PanelY = Margin
    if true == self.currentCheckBoxValue["\230\152\190\231\164\1862D\233\159\179\233\162\145\229\174\158\228\190\139\229\136\151\232\161\168"] then
      PanelY = Margin + TwoDListHeight + 8
    end
    local Position = DrawCache.Position
    local Size = DrawCache.Size
    Position.X, Position.Y = PanelX, PanelY
    Size.X, Size.Y = PanelWidth, PanelHeight
    Canvas:K2_DrawTexture(nil, Position, Size, DrawCache.Zero, DrawCache.One, DrawCache.Background, UE.EBlendMode.BLEND_Translucent, 0, DrawCache.Center)
    Position.X, Position.Y = PanelX + Padding, PanelY + Padding
    Canvas:K2_DrawText(Font, "3D\233\159\179\233\162\145\229\174\158\228\190\139\231\173\155\233\128\137", Position, DrawCache.One, DrawCache.White, 0, DrawCache.Black, DrawCache.One, false, false, true, DrawCache.Black)
    local SearchTop = PanelY + Padding + LineHeight
    local SearchText = State.FilterText
    local SearchColor = DrawCache.White
    if "" == SearchText and not State.Focused then
      SearchText = "\231\173\155\233\128\137 PlayingID / AudioID / EventName / ConversionID"
      SearchColor = DrawCache.Placeholder
    elseif State.Focused then
      SearchText = SearchText .. "|"
    end
    Position.X, Position.Y = PanelX + Padding, SearchTop
    Size.X, Size.Y = PanelWidth - Padding * 2, LineHeight
    Canvas:K2_DrawBox(Position, Size, 1, DrawCache.SearchBorder)
    Position.X = PanelX + Padding + 4
    Canvas:K2_DrawText(Font, SearchText, Position, DrawCache.One, SearchColor, 0, DrawCache.Black, DrawCache.One, false, false, true, DrawCache.Black)
    local PlayerController = HUD and HUD.PlayerOwner or nil
    local bHasMouse, MouseX, MouseY = false, 0, 0
    if nil ~= PlayerController and nil ~= PlayerController.GetMousePosition then
      bHasMouse, MouseX, MouseY = PlayerController:GetMousePosition()
    end
    local bMouseInside = bHasMouse and PanelX <= MouseX and MouseX <= PanelX + PanelWidth and PanelY <= MouseY and MouseY <= PanelY + PanelHeight
    local bMouseDown = bHasMouse and PlayerController:IsInputKeyDown(UE.EKeys.LeftMouseButton)
    local bMousePressed = bMouseDown and not State.MouseWasDown
    State.MouseWasDown = bMouseDown
    if bMousePressed then
      local bOnSearch = bMouseInside and SearchTop <= MouseY and MouseY <= SearchTop + LineHeight and MouseX >= PanelX + Padding and MouseX <= PanelX + PanelWidth - Padding
      State.Focused = bOnSearch
    end
    if nil ~= SPAudioSystemClass.SetAudioInstanceVisualizationSearchFocused_CPP then
      SPAudioSystemClass.SetAudioInstanceVisualizationSearchFocused_CPP(true == State.Focused, _SP.GetWorld())
    end
  end
  
  function GMSystem:GMAudio_Toggle2DAudioInstanceList(Param1, Param2)
    local NewValue = Param2.CheckBoxSaveValue ~= true
    local Text = Param2.cmdInfo and Param2.cmdInfo.Text or "\230\152\190\231\164\1862D\233\159\179\233\162\145\229\174\158\228\190\139\229\136\151\232\161\168"
    SPAudioSystemClass.SetShow2DAudioInstanceList_CPP(NewValue, _SP.GetWorld())
    if not NewValue then
      self.TwoDAudioListDrawState = nil
      self.TwoDAudioListFont = nil
    end
    self.currentCheckBoxValue = self.currentCheckBoxValue or {}
    self.currentCheckBoxValue[Text] = NewValue
  end
  
  function GMSystem:GMAudio_Draw2DAudioInstanceList(HUD, Canvas)
    local Text = "\230\152\190\231\164\1862D\233\159\179\233\162\145\229\174\158\228\190\139\229\136\151\232\161\168"
    if self.currentCheckBoxValue == nil or self.currentCheckBoxValue[Text] ~= true then
      return
    end
    if nil == SPAudioSystemClass or nil == SPAudioSystemClass.Collect2DAudioInstanceList_CPP or nil == Canvas then
      return
    end
    local Snapshot = SPAudioSystemClass.Collect2DAudioInstanceList_CPP(_SP.GetWorld())
    if type(Snapshot) ~= "table" then
      return
    end
    local State = self.TwoDAudioListDrawState or {
      ScrollOffset = 0,
      Dragging = false,
      DragStartMouseY = 0,
      DragStartOffset = 0,
      FilterText = "",
      Focused = false,
      MouseWasDown = false
    }
    State.FilterText = State.FilterText or ""
    State.Focused = true == State.Focused
    self.TwoDAudioListDrawState = State
    GMAudio_2DListApplySearchEdits(State, tostring(Snapshot.SearchEdits or ""))
    local Lines = "table" == type(Snapshot.Lines) and Snapshot.Lines or {}
    local Query = string.lower(State.FilterText)
    local FilteredLines = {}
    for LineIndex = 1, #Lines do
      local Line = tostring(Lines[LineIndex] or "")
      if GMAudio_2DListContainsQuery(Line, Query) then
        FilteredLines[#FilteredLines + 1] = Line
      end
    end
    local VisibleRows = 8
    local Margin = 24
    local Padding = 8
    local ScrollbarWidth = 10
    local LineHeight = 22
    local PanelWidth = math.min(760, Canvas.SizeX - Margin * 2)
    local PanelHeight = Padding * 2 + LineHeight * (VisibleRows + 2)
    local PanelX = Canvas.SizeX - Margin - PanelWidth
    local PanelY = Margin
    local MaxOffset = math.max(0, #FilteredLines - VisibleRows)
    State.ScrollOffset = math.max(0, math.min(State.ScrollOffset, MaxOffset))
    local DrawCache = GMAudio_Get2DListDrawCache()
    local White = DrawCache.White
    local Black = DrawCache.Black
    local Position = DrawCache.Position
    local Size = DrawCache.Size
    local Font = self.TwoDAudioListFont
    if nil == Font then
      Font = UE.LoadObject("/Game/Font/Packs/ZH/SPUIFont_ZH_Default.SPUIFont_ZH_Default")
      self.TwoDAudioListFont = Font
    end
    if nil == Font then
      return
    end
    Position.X, Position.Y = PanelX, PanelY
    Size.X, Size.Y = PanelWidth, PanelHeight
    Canvas:K2_DrawTexture(nil, Position, Size, DrawCache.Zero, DrawCache.One, DrawCache.Background, UE.EBlendMode.BLEND_Translucent, 0, DrawCache.Center)
    Position.X, Position.Y = PanelX + Padding, PanelY + Padding
    Canvas:K2_DrawText(Font, tostring(Snapshot.Title or ""), Position, DrawCache.One, White, 0, Black, DrawCache.One, false, false, true, Black)
    local SearchTop = PanelY + Padding + LineHeight
    local SearchText = State.FilterText
    local SearchColor = White
    if "" == SearchText and not State.Focused then
      SearchText = "\231\173\155\233\128\137 PlayingID / AudioID / EventName"
      SearchColor = DrawCache.Placeholder
    elseif State.Focused then
      SearchText = SearchText .. "|"
    end
    Position.X, Position.Y = PanelX + Padding, SearchTop
    Size.X, Size.Y = PanelWidth - Padding * 2, LineHeight
    Canvas:K2_DrawBox(Position, Size, 1, DrawCache.SearchBorder)
    Position.X = PanelX + Padding + 4
    Canvas:K2_DrawText(Font, SearchText, Position, DrawCache.One, SearchColor, 0, Black, DrawCache.One, false, false, true, Black)
    local RowTop = SearchTop + LineHeight
    local ShownCount = math.min(VisibleRows, math.max(0, #FilteredLines - State.ScrollOffset))
    Position.X = PanelX + Padding
    for VisibleIndex = 1, ShownCount do
      local Line = tostring(FilteredLines[State.ScrollOffset + VisibleIndex] or "")
      Position.Y = RowTop + LineHeight * (VisibleIndex - 1)
      Canvas:K2_DrawText(Font, Line, Position, DrawCache.One, White, 0, Black, DrawCache.One, false, false, true, Black)
    end
    local TrackX = PanelX + PanelWidth - Padding - ScrollbarWidth
    local TrackHeight = LineHeight * VisibleRows
    Position.X, Position.Y = TrackX, RowTop
    Size.X, Size.Y = ScrollbarWidth, TrackHeight
    Canvas:K2_DrawBox(Position, Size, 1, DrawCache.Track)
    local ThumbHeight = TrackHeight * VisibleRows / math.max(#FilteredLines, VisibleRows)
    local ThumbTravel = math.max(0, TrackHeight - ThumbHeight)
    local ThumbY = MaxOffset > 0 and RowTop + ThumbTravel * State.ScrollOffset / MaxOffset or RowTop
    Position.Y = ThumbY
    Size.Y = ThumbHeight
    Canvas:K2_DrawBox(Position, Size, 1, DrawCache.Thumb)
    local PlayerController = HUD and HUD.PlayerOwner or nil
    local bHasMouse, MouseX, MouseY = false, 0, 0
    if nil ~= PlayerController and nil ~= PlayerController.GetMousePosition then
      bHasMouse, MouseX, MouseY = PlayerController:GetMousePosition()
    end
    local bMouseInside = bHasMouse and PanelX <= MouseX and MouseX <= PanelX + PanelWidth and PanelY <= MouseY and MouseY <= PanelY + PanelHeight
    local bMouseDown = bHasMouse and PlayerController:IsInputKeyDown(UE.EKeys.LeftMouseButton)
    local bMousePressed = bMouseDown and not State.MouseWasDown
    State.MouseWasDown = bMouseDown
    if bMousePressed and not bMouseInside then
      State.Focused = false
    elseif bMousePressed and bMouseInside then
      local bOnSearch = SearchTop <= MouseY and MouseY <= SearchTop + LineHeight and MouseX >= PanelX + Padding and MouseX <= PanelX + PanelWidth - Padding
      local bOnThumb = MaxOffset > 0 and TrackX <= MouseX and MouseX <= TrackX + ScrollbarWidth and ThumbY <= MouseY and MouseY <= ThumbY + ThumbHeight
      if bOnSearch then
        State.Focused = true
      elseif not bOnThumb then
        State.Focused = false
      end
    end
    if State.Dragging then
      if not bMouseDown or MaxOffset <= 0 or ThumbTravel <= 0.01 then
        State.Dragging = false
      else
        local OffsetDelta = (MouseY - State.DragStartMouseY) / ThumbTravel * MaxOffset
        State.ScrollOffset = math.max(0, math.min(MaxOffset, math.floor(State.DragStartOffset + OffsetDelta + 0.5)))
      end
    elseif bMousePressed and MaxOffset > 0 and TrackX <= MouseX and MouseX <= TrackX + ScrollbarWidth and ThumbY <= MouseY and MouseY <= ThumbY + ThumbHeight then
      State.Dragging = true
      State.DragStartMouseY = MouseY
      State.DragStartOffset = State.ScrollOffset
    end
    local WheelSteps = tonumber(Snapshot.WheelSteps) or 0
    if bMouseInside and not State.Dragging and MaxOffset > 0 and 0 ~= WheelSteps then
      State.ScrollOffset = math.max(0, math.min(MaxOffset, State.ScrollOffset - WheelSteps))
    end
    if nil ~= SPAudioSystemClass.Set2DAudioDebugSearchFocused_CPP then
      SPAudioSystemClass.Set2DAudioDebugSearchFocused_CPP(true == State.Focused, _SP.GetWorld())
    end
  end
  
  function GMSystem:GMAudio_Toggle3DPointPreview(Param1, Param2)
    local Text = Param2.cmdInfo.Text
    self.currentCheckBoxValue = self.currentCheckBoxValue or {}
    local NewValue = Param2.CheckBoxSaveValue ~= true
    local Audio3DSystem = GMAudio_Get3DAudioSystem()
    if Audio3DSystem and Audio3DSystem.SetPointPreviewEnabled then
      Audio3DSystem:SetPointPreviewEnabled(NewValue)
    else
      _SP.Logger.LogWarn("[GMAudio] 3DAudioSystem is not available")
    end
    self.currentCheckBoxValue[Text] = NewValue
  end
  
  function GMSystem:GMAudio_Toggle3DPointPreviewIgnoreDistance(Param1, Param2)
    local Text = Param2.cmdInfo.Text
    self.currentCheckBoxValue = self.currentCheckBoxValue or {}
    local NewValue = Param2.CheckBoxSaveValue ~= true
    local Audio3DSystem = GMAudio_Get3DAudioSystem()
    if Audio3DSystem and Audio3DSystem.SetPointPreviewIgnoreDistanceEnabled then
      Audio3DSystem:SetPointPreviewIgnoreDistanceEnabled(NewValue)
    else
      _SP.Logger.LogWarn("[GMAudio] 3DAudioSystem is not available")
    end
    self.currentCheckBoxValue[Text] = NewValue
  end
  
  function GMSystem:GMAudio_Set3DPointPreviewAudioID(Param1, Param2)
    local Audio3DSystem = GMAudio_Get3DAudioSystem()
    if Audio3DSystem and Audio3DSystem.SetPointPreviewAudioID then
      Audio3DSystem:SetPointPreviewAudioID(Param1 and Param1[1])
    else
      _SP.Logger.LogWarn("[GMAudio] 3DAudioSystem is not available")
    end
  end
  
  function GMSystem:GMAudio_Toggle3DPointPreviewAttenuation(Param1, Param2)
    local Text = Param2.cmdInfo.Text
    self.currentCheckBoxValue = self.currentCheckBoxValue or {}
    local NewValue = Param2.CheckBoxSaveValue ~= true
    local Audio3DSystem = GMAudio_Get3DAudioSystem()
    if Audio3DSystem and Audio3DSystem.SetPointPreviewShowAttenuationEnabled then
      Audio3DSystem:SetPointPreviewShowAttenuationEnabled(NewValue)
    else
      _SP.Logger.LogWarn("[GMAudio] 3DAudioSystem is not available")
    end
    self.currentCheckBoxValue[Text] = NewValue
  end
  
  local function Toggle3DPointPreviewMode(GM, Param2, Mode)
    local Text = Param2.cmdInfo.Text
    GM.currentCheckBoxValue = GM.currentCheckBoxValue or {}
    local NewValue = Param2.CheckBoxSaveValue ~= true
    local Audio3DSystem = GMAudio_Get3DAudioSystem()
    if Audio3DSystem and Audio3DSystem.SetPointPreviewModeEnabled then
      Audio3DSystem:SetPointPreviewModeEnabled(Mode, NewValue)
    else
      _SP.Logger.LogWarn("[GMAudio] 3DAudioSystem is not available")
    end
    GM.currentCheckBoxValue[Text] = NewValue
  end
  
  function GMSystem:GMAudio_Toggle3DPointPreviewDisabled(Param1, Param2)
    Toggle3DPointPreviewMode(self, Param2, 0)
  end
  
  function GMSystem:GMAudio_Toggle3DPointPreviewSources(Param1, Param2)
    Toggle3DPointPreviewMode(self, Param2, 1)
  end
  
  function GMSystem:GMAudio_Toggle3DPointPreviewDirections(Param1, Param2)
    Toggle3DPointPreviewMode(self, Param2, 2)
  end
  
  function GMSystem:GMAudio_DumpPlayingList(Param1, Param2)
    local AudioSystem = GMAudio_GetAudioSystem()
    if not AudioSystem then
      return
    end
    local SnapshotObject = AudioSystem:GetActiveAudioDebugSnapshot()
    if not SnapshotObject then
      return
    end
    local Snapshot = SnapshotObject:ToTable() or {}
    _SP.Logger.Log(string.format("[GMAudio] PlayingCount = %d", #Snapshot))
    for i = 1, #Snapshot do
      local Entry = Snapshot[i]
      _SP.Logger.Log(string.format("[GMAudio] [%d] AudioID:%d PlayingID:%d %s", i, Entry.AudioID or -1, Entry.PlayingID or 0, tostring(Entry.EventName)))
    end
  end
  
  function GMSystem:GMAudio_DumpStateList(Param1, Param2)
    local AudioSystem = GMAudio_GetAudioSystem()
    if not AudioSystem then
      return
    end
    local SnapshotObject = AudioSystem:GetAudioStateSnapshot()
    if not SnapshotObject then
      return
    end
    local Snapshot = SnapshotObject:ToTable() or {}
    _SP.Logger.Log(string.format("[GMAudio] StateCount = %d", #Snapshot))
    for i = 1, #Snapshot do
      local Entry = Snapshot[i]
      _SP.Logger.Log(string.format("[GMAudio] %s : %s", tostring(Entry.StateGroup), tostring(Entry.StateValue)))
    end
  end
  
  function GMSystem:GMAudio_PreloadEvent(Param1, Param2)
    if not Param1 or "" == Param1[1] then
      return
    end
    local AudioID = tonumber(Param1[1])
    if not AudioID then
      return
    end
    _SP.AudioUtil.LoadAudioEventAssetAsync(AudioID, "GM")
  end
  
  function GMSystem:GMAudio_LoadESTable(Param1, Param2)
    local Chapter = tonumber(Param1 and Param1[1])
    local Act = tonumber(Param1 and Param1[2])
    local TablePath = Param1 and Param1[3]
    if not (Chapter and Act and TablePath) or "" == TablePath then
      _SP.Logger.LogError("[GMAudio] Load ES table rejected: Chapter, Act and TablePath are required")
      return
    end
    local Tag = nil ~= Param1[4] and "" ~= Param1[4] and Param1[4] or "GM"
    local Gender = Param1[5] or ""
    local NeedCommonDT = GMAudio_ParseBool(Param1[6])
    local Handle = SPAudioSystemClass.LoadTableToESMediaAndCookieTableEx_CPP(Chapter, Act, TablePath, Tag, Gender, NeedCommonDT, _SP.GetWorld())
    if Handle and Handle > 0 then
      _SP.Logger.Log(string.format("[GMAudio] Load ES table started Chapter=%d Act=%d Path=%s Gender=%s NeedCommonDT=%s Handle=%d; wait for C++ terminal log", Chapter, Act, TablePath, Gender, tostring(NeedCommonDT), Handle))
    else
      _SP.Logger.LogError(string.format("[GMAudio] Load ES table failed Chapter=%d Act=%d Path=%s Handle=%s", Chapter, Act, TablePath, tostring(Handle)))
    end
  end
  
  function GMSystem:GMAudio_UnloadESTable(Param1, Param2)
    local Chapter = tonumber(Param1 and Param1[1])
    local Act = tonumber(Param1 and Param1[2])
    local TablePath = Param1 and Param1[3]
    if not (Chapter and Act and TablePath) or "" == TablePath then
      _SP.Logger.LogError("[GMAudio] Unload ES table rejected: Chapter, Act and TablePath are required")
      return
    end
    local Gender = Param1[4] or ""
    local NeedCommonDT = GMAudio_ParseBool(Param1[5])
    local Result = SPAudioSystemClass.UnloadTableFromESMediaAndCookieTableEx_CPP(Chapter, Act, TablePath, Gender, NeedCommonDT, _SP.GetWorld())
    if 0 == Result then
      _SP.Logger.Log(string.format("[GMAudio] Unload ES table succeeded Chapter=%d Act=%d Path=%s Gender=%s NeedCommonDT=%s", Chapter, Act, TablePath, Gender, tostring(NeedCommonDT)))
    else
      _SP.Logger.LogError(string.format("[GMAudio] Unload ES table failed Chapter=%d Act=%d Path=%s Gender=%s NeedCommonDT=%s Result=%s", Chapter, Act, TablePath, Gender, tostring(NeedCommonDT), tostring(Result)))
    end
  end
  
  function GMSystem:GMAudio_ReleaseEvent(Param1, Param2)
    if not Param1 or "" == Param1[1] then
      return
    end
    local AudioID = tonumber(Param1[1])
    if not AudioID then
      return
    end
    _SP.AudioUtil.ReleaseAudioEventAsset(AudioID)
  end
  
  function GMSystem:GMAudio_DumpCacheStatus(Param1, Param2)
    SPAudioSystemClass.DumpAudioCacheStatus_CPP(_SP.GetWorld())
  end
  
  function GMSystem:GMAudio_ShowProfilerPath(Param1, Param2)
    local Path = SPAudioSystemClass.GetProfilerCapturePath_CPP()
    _SP.Logger.Log(string.format("[GMAudio] Profiler .prof path = %s", tostring(Path)))
  end
  
  function GMSystem:StartProfilerCapture()
    SPAudioSystemClass.StartProfilerCapture_CPP()
  end
  
  function GMSystem:StopProfilerCapture()
    SPAudioSystemClass.StopProfilerCapture_CPP()
  end
end
