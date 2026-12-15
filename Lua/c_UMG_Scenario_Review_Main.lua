local c_UMG_Scenario_Review_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Scenario_Review_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.ScenarioUISys = self:GetSubModuleSystem("ScenarioUISys")
  self.ScenarioDialogue = self.ScenarioUISys.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_Scenario_Dialogue")
  self.ScenarioHistory = {}
  self.PlayingAudioID = nil
  self.PlayingPlayID = 0
  self.PlayingAudioIDChangedEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.ReviewBtnClickedBindID = self.ScenarioUISys:RegisterOnReviewBtnClickedEvent(self, self.OnReviewBtnClicked)
  self.LastLineScrollTimerID = nil
  self.ListScrolledHandle = nil
  self.ListFinishedScrollingHandle = nil
  self.bScrollInteractionReset = false
  self.LastScrollBeginFrame = nil
  self:InitTransText()
  self:InitColonString()
  self:InitAudioTimer()
  self.HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_Scenario_Review_Main:OnUnInitialize()
  self:UnRegisterListEvents()
  local ReviewPausePlayer = self.ReviewPausePlayer
  self.ReviewPausePlayer = nil
  if ReviewPausePlayer then
    self.ScenarioUISys:ContinueScenario(ReviewPausePlayer)
  end
  self.RequestedReviewPlayer = nil
  if self.ReviewBtnClickedBindID then
    self.ScenarioUISys:UnRegisterOnReviewBtnClickedEvent(self.ReviewBtnClickedBindID)
    self.ReviewBtnClickedBindID = nil
  end
  self:UnRegisterCoreTickHandle()
  self:ClearLastLineScrollTimer()
  self:SetPlayingAudioID(nil, 0)
  if self.AudioTimer then
    self.AudioTimer:UnBind()
    self.AudioTimer = nil
  end
  if self.HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.HandleInputDeviceChanged)
    self.HandleInputDeviceChanged = nil
  end
end

function c_UMG_Scenario_Review_Main:OnReviewBtnClicked()
  if self.bIsShow then
    return
  end
  self.RequestedReviewPlayer = self.ScenarioUISys:GetReviewPlayer()
  if not self.RequestedReviewPlayer then
    return
  end
  self.ViewModel:OpenWidget(self.WidgetName)
end

function c_UMG_Scenario_Review_Main:OnShow()
  _SP.Logger.LogFormat("c_UMG_Scenario_Review_Main:OnShow")
  self.bEnableReviewScrollGuard = true
  _SP.Logger.Log("c_UMG_Scenario_Review_Main:OnInitialize bEnableReviewScrollGuard:%s", tostring(self.bEnableReviewScrollGuard))
  local Player = self.ScenarioUISys:GetReviewPlayer()
  local RequestedPlayer = self.RequestedReviewPlayer
  self.RequestedReviewPlayer = nil
  if not Player or RequestedPlayer and RequestedPlayer ~= Player or not self.ScenarioUISys:PauseScenario(Player) then
    self.ViewModel:CloseWidget(self.WidgetName)
    return
  end
  self.ReviewPausePlayer = Player
  self:RegisterCoreTickHandle()
  self.ScenarioHistory = self.ScenarioUISys:GetScenarioHistory()
  self.ScenarioUISys:NotifyReviewOpenStateChanged(true)
  self.ScenarioUISys:UpdateMouseCursorState("ScenarioReview", true, true)
  self:PrecomputeSpeakerNames()
  self.WidgetBP.UniFallView_Text:BP_ResetItems(_SP.SPUtil.CountTableNum(self.ScenarioHistory))
  if self.bEnableReviewScrollGuard then
    self:RegisterListEvents()
  end
  if self.ScenarioDialogue then
    self.ScenarioDialogue:HideDragSurface()
  end
end

function c_UMG_Scenario_Review_Main:OnHidden()
  self:UnRegisterListEvents()
  self:UnRegisterCoreTickHandle()
  self:ClearLastLineScrollTimer()
  if self.AudioTimer then
    self.AudioTimer:Pause()
    self.AudioTimer:Reset()
  end
  self.ScenarioUISys:StopScenarioHistoryAudio()
  self.ScenarioUISys:UpdateMouseCursorState("ScenarioReview", false, false)
  if self.ScenarioUISys:GetLastMouseCursorState() == true then
    self.ScenarioUISys:RestartMouseCursorHideCountdown()
  end
  local ReviewPausePlayer = self.ReviewPausePlayer
  self.ReviewPausePlayer = nil
  if ReviewPausePlayer then
    self.ScenarioUISys:ContinueScenario(ReviewPausePlayer)
  end
  self.RequestedReviewPlayer = nil
  if self.ScenarioDialogue then
    self.ScenarioDialogue:RestoreDragSurface()
  end
  self:SetPlayingAudioID(nil, 0)
end

function c_UMG_Scenario_Review_Main:InitTransText()
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", 1012000099)
end

function c_UMG_Scenario_Review_Main:InitColonString()
  local LanguageType = _SP.GameSettingSystem:GetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingID.TextLanguage)
  self.ColonString = "\239\188\154"
  if LanguageType ~= _SP.DataManager.DataEnumTypeConfig.LanguageTypeEnum.c_zh or "c_zh" ~= _SP.MultiLanguageManager.LanguageTable then
    self.ColonString = ":"
  end
end

function c_UMG_Scenario_Review_Main:PrecomputeSpeakerNames()
  for _, Info in ipairs(self.ScenarioHistory) do
    Info.SpeakerName = self:_GetSpeakerName(Info.LineSpeakerID)
  end
end

function c_UMG_Scenario_Review_Main:_GetSpeakerName(SpeakerID)
  local SpeakerName = ""
  SpeakerID = tonumber(SpeakerID)
  if nil == SpeakerID then
    _SP.Logger.LogWarn("c_UMG_Scenario_Review_Main:_GetSpeakerName SpeakerID is nil!!!")
    return ""
  end
  if 0 == SpeakerID then
    local PlayerInfo, PlayerName = _SP.NetWork:GetPlayerInfo(), "Player"
    if PlayerInfo then
      PlayerName = PlayerInfo.role_name
    end
    _SP.Logger.Log("c_UMG_Scenario_Review_Main:_GetSpeakerName PlayerName:%s, ColonString:%s, SpeakerID:%s", PlayerName, self.ColonString, SpeakerID)
    SpeakerName = string.format("%s%s", PlayerName, self.ColonString)
  else
    local SpeakerNameConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ScenarioSpeakerNameConfig, SpeakerID)
    if SpeakerNameConfig and self.ScenarioUISys then
      local GeneralTransText = self.ScenarioUISys:GetGeneralTransFormatText(SpeakerNameConfig.TextID)
      if GeneralTransText then
        _SP.Logger.Log("c_UMG_Scenario_Review_Main:_GetSpeakerName GeneralTransText:%s, ColonString:%s, SpeakerID:%s", GeneralTransText, self.ColonString, SpeakerID)
        SpeakerName = string.format("%s%s", GeneralTransText, self.ColonString)
      else
        _SP.Logger.LogWarn("c_UMG_Scenario_Review_Main:_GetSpeakerName GeneralTransText is nil, SpeakerID:%s", SpeakerID)
      end
    end
  end
  return SpeakerName
end

function c_UMG_Scenario_Review_Main:InitAudioTimer()
  self.AudioTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.AudioTimer:Bind(self, self.RefreshPlayingAudio)
end

function c_UMG_Scenario_Review_Main:UnInitAudioTimer()
  if self.AudioTimer then
    self.AudioTimer:UnBind()
    self.AudioTimer = nil
  end
end

function c_UMG_Scenario_Review_Main:RefreshPlayingAudio()
  local PlayingAudioID, PlayingPlayID = self:GetPlayingAudioID()
  if (PlayingAudioID or 0) <= 0 or (PlayingPlayID or 0) <= 0 then
    return
  end
  if not _SP.AudioUtil.IsPlayingIDActive(PlayingPlayID) then
    self.ScenarioUISys:StopScenarioHistoryAudio()
    self:SetPlayingAudioID(nil, 0)
  end
end

function c_UMG_Scenario_Review_Main:RegisterCoreTickHandle()
  if not self.OnCoreTickHandle then
    self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  end
end

function c_UMG_Scenario_Review_Main:UnRegisterCoreTickHandle()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function c_UMG_Scenario_Review_Main:OnCoreTick(DeltaTime)
  if self.AudioTimer then
    self.AudioTimer:TickEvent(DeltaTime)
  end
end

function c_UMG_Scenario_Review_Main:RegisterPlayingAudioIDChangedEvent(LuaObject, Callback, ...)
  if self.PlayingAudioIDChangedEvent then
    return self.PlayingAudioIDChangedEvent:Register(LuaObject, Callback, ...)
  end
  return nil
end

function c_UMG_Scenario_Review_Main:UnRegisterPlayingAudioIDChangedEvent(BindID)
  if self.PlayingAudioIDChangedEvent then
    self.PlayingAudioIDChangedEvent:UnRegister(BindID)
  end
end

function c_UMG_Scenario_Review_Main:BindEvent_UniFallView_Text_BP_OnEntryInitialized(Index, Widget, EntryWidgetControllerID)
end

function c_UMG_Scenario_Review_Main:BindEvent_UniFallView_Text_BP_OnEntryReleased()
end

function c_UMG_Scenario_Review_Main:BindEvent_UniFallView_Text_BP_OnListInitFinished()
  local List = self.WidgetBP.UniFallView_Text
  local ListItemNum = List:GetListItems()
  _SP.Logger.LogFormat("c_UMG_Scenario_Review_Main:BindEvent_UniFallView_Text_BP_OnListInitFinished ListItemNum:%s, ScenarioHistoryCount:%s", ListItemNum, _SP.SPUtil.CountTableNum(self.ScenarioHistory))
  if not ListItemNum or ListItemNum <= 0 then
    return
  end
  self:ClearLastLineScrollTimer()
  self.LastLineScrollTimerID = self.ViewModel:StartTimer_Callback(0.01, self, self.ScrollToLastLine)
end

function c_UMG_Scenario_Review_Main:ClearLastLineScrollTimer()
  if self.LastLineScrollTimerID ~= nil then
    self.ViewModel:ClearTimer(self.LastLineScrollTimerID)
    self.LastLineScrollTimerID = nil
  end
end

function c_UMG_Scenario_Review_Main:RegisterListEvents()
  if not self.ListScrolledHandle then
    self.ListScrolledHandle = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(self.WidgetBP.UniFallView_Text.BP_OnListViewScrolled, self, self.OnListScrolled)
  end
  if not self.ListFinishedScrollingHandle then
    self.ListFinishedScrollingHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView_Text.BP_OnFinishedScrolling, self, self.OnListFinishedScrolling)
  end
end

function c_UMG_Scenario_Review_Main:UnRegisterListEvents()
  if self.ListScrolledHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ListScrolledHandle)
    self.ListScrolledHandle = nil
  end
  if self.ListFinishedScrollingHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ListFinishedScrollingHandle)
    self.ListFinishedScrollingHandle = nil
  end
  self.bScrollInteractionReset = false
  self.LastScrollBeginFrame = nil
end

function c_UMG_Scenario_Review_Main:OnListFinishedScrolling()
  self.bScrollInteractionReset = false
end

function c_UMG_Scenario_Review_Main:OnListScrolled(DelegateID, ItemOffset, DistanceRemaining)
  if not self.bEnableReviewScrollGuard then
    return
  end
  if self.bScrollInteractionReset then
    return
  end
  self.bScrollInteractionReset = true
  self.LastScrollBeginFrame = UE.USPGameLuaFunctionLibrary.FrameNumber()
  local DisplayedEntries = self.WidgetBP.UniFallView_Text:GetDisplayedEntryWidgets()
  local bTouch = _SP.GameSettingSystem:GetCurrentInputDevice() == UE.EHardwareDevicePrimaryType.Touch
  for _, Entry in pairs(DisplayedEntries) do
    if Entry then
      local BtnPlay = Entry.Btn_Play
      if BtnPlay and BtnPlay.ResetPressedState and BtnPlay.IsPressed and BtnPlay:IsPressed() then
        BtnPlay:ResetPressedState()
      end
      local Hover = Entry.Hover
      if bTouch and Hover and Hover.Img_Hover and Hover.Img_Hover:GetRenderOpacity() > 0 then
        if Hover.Hover then
          Hover:StopAnimation(Hover.Hover)
        end
        Hover.Img_Hover:SetRenderOpacity(0)
      end
    end
  end
end

function c_UMG_Scenario_Review_Main:ScrollToLastLine()
  self.LastLineScrollTimerID = nil
  local List = self.WidgetBP and self.WidgetBP.UniFallView_Text
  if not List then
    return
  end
  local ListItemNum = List:GetListItems()
  if not ListItemNum or ListItemNum <= 0 then
    return
  end
  List:BP_SetSelectedItem(ListItemNum - 1)
  _SP.UIManager:SetCurrentNavigationChild(self.WidgetBP, List)
  _SP.UIManager:SwitchFocus(List)
  List:ScrollToBottom(false)
end

function c_UMG_Scenario_Review_Main:OnInputDeviceChanged(DeviceType)
  if not self.bIsShow then
    return
  end
  if 2 == DeviceType then
    self:ScrollToLastLine()
  end
end

function c_UMG_Scenario_Review_Main:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_Scenario_Review_Main:GetScenarioHistory()
  return self.ScenarioHistory
end

function c_UMG_Scenario_Review_Main:SetPlayingAudioID(AudioID, PlayID)
  AudioID = AudioID or 0
  PlayID = PlayID or 0
  self.PlayingAudioID = AudioID > 0 and AudioID or nil
  self.PlayingPlayID = PlayID > 0 and PlayID or 0
  self.PlayingAudioIDChangedEvent:Broadcast(self.PlayingAudioID)
  if self.AudioTimer then
    if self.PlayingAudioID and self.PlayingPlayID > 0 then
      self.AudioTimer:Reset()
      self.AudioTimer:Start(true, 0.1)
    else
      self.AudioTimer:Pause()
      self.AudioTimer:Reset()
    end
  end
end

function c_UMG_Scenario_Review_Main:GetPlayingAudioID()
  return self.PlayingAudioID, self.PlayingPlayID
end

function c_UMG_Scenario_Review_Main:GetLastScrollBeginFrame()
  return self.LastScrollBeginFrame
end

function c_UMG_Scenario_Review_Main:IsReviewScrollGuardEnabled()
  return self.bEnableReviewScrollGuard == true
end

function c_UMG_Scenario_Review_Main:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  return true
end

function c_UMG_Scenario_Review_Main:OnKeyHappened_UIManager(IsPressed, UIInputEvent)
  local LogicKey = _SP.DataManager.DataEnumTypeConfig.InputLogicKey
  if UIInputEvent.InputLogicKey == LogicKey.LK_Key_Escape or UIInputEvent.InputLogicKey == LogicKey.LK_Gamepad_B or UIInputEvent.InputLogicKey == LogicKey.LK_Key_Mouse1 then
    return false
  end
  if UIInputEvent.InputLogicKey == LogicKey.LK_Key_W or UIInputEvent.InputLogicKey == LogicKey.LK_Key_S then
    return true
  end
  if false == IsPressed then
    return true
  end
  if UIInputEvent.InputLogicKey == LogicKey.LK_Key_F and 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
    return true
  end
  if UIInputEvent.InputLogicKey == LogicKey.LK_Key_Space then
    return true
  end
  if UIInputEvent.InputLogicKey == LogicKey.LK_Key_MouseWheel then
    return true
  end
  return true
end

return c_UMG_Scenario_Review_Main
