local c_UMG_Scenario_Review_Item = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)
local EAudioPlayState = {NotPlayed = 0, Playing = 1}

function c_UMG_Scenario_Review_Item:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Deailt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Switcher_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Ol_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Switch_Icon_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_Deailt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Option_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Name_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Option_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Play_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.ScenarioHistory = {}
  self.CurrScenarioInfo = nil
  local Main_Lua = self.ViewModel:GetWidgetLuaObject("UMG_Scenario_Review_Main")
  if not Main_Lua then
    _SP.Logger.LogWarn("c_UMG_Scenario_Review_Item:OnInitialize c_UMG_Scenario_Review_Main is nil")
    return
  end
  self.Main_Lua = Main_Lua
  self.ScenarioUISys = self:GetSubModuleSystem("ScenarioUISys")
  self:InitColonString()
end

function c_UMG_Scenario_Review_Item:OnUnInitialize()
  self:UnRegisterDelegateEvents()
end

function c_UMG_Scenario_Review_Item:OnEntryWidgetInitialized(EntryIndex, EntryWidget)
  self:ResetEntryInteractionState(EntryWidget, false)
  self:RefreshEntryWidget(EntryIndex)
  self:RegisterDelegateEvents()
end

function c_UMG_Scenario_Review_Item:OnEntryWidgetReleased(EntryIndex, EntryWidget)
  self:ResetEntryInteractionState(EntryWidget, true)
  self:UnRegisterDelegateEvents()
end

function c_UMG_Scenario_Review_Item:ResetEntryInteractionState(WidgetBP, bForce)
  if not (WidgetBP and self.Main_Lua) or not self.Main_Lua:IsReviewScrollGuardEnabled() then
    return
  end
  local BtnPlay = WidgetBP.Btn_Play
  if BtnPlay then
    local bPressed = BtnPlay.IsPressed and BtnPlay:IsPressed()
    if (bForce or bPressed) and BtnPlay.ResetPressedState then
      if bPressed then
        _SP.Logger.LogWithGFrameNumber("c_UMG_Scenario_Review_Item:ResetEntryInteractionState Press Reset EntryIndex:%s", tostring(self.EntryWidgetIndex))
      end
      BtnPlay:ResetPressedState()
    end
    if BtnPlay.IsHovered and BtnPlay:IsHovered() and BtnPlay.OnUnhovered_ForAnim then
      _SP.Logger.LogWithGFrameNumber("c_UMG_Scenario_Review_Item:ResetEntryInteractionState Unhovered Broadcast EntryIndex:%s", tostring(self.EntryWidgetIndex))
      BtnPlay.OnUnhovered_ForAnim:Broadcast()
    end
  end
  if WidgetBP.Hover and WidgetBP.Hover.Img_Hover then
    local ImgHover = WidgetBP.Hover.Img_Hover
    if ImgHover:GetRenderOpacity() > 0 then
      _SP.Logger.LogWithGFrameNumber("c_UMG_Scenario_Review_Item:ResetEntryInteractionState Hover Reset Opacity:%s EntryIndex:%s", tostring(ImgHover:GetRenderOpacity()), tostring(self.EntryWidgetIndex))
      if WidgetBP.Hover.Hover then
        WidgetBP.Hover:StopAnimation(WidgetBP.Hover.Hover)
      end
      ImgHover:SetRenderOpacity(0)
    end
  end
  if bForce and WidgetBP.Focus and WidgetBP.Focus.WBPSetFocusState then
    WidgetBP.Focus:WBPSetFocusState(false)
  end
end

function c_UMG_Scenario_Review_Item:OnPlayingAudioIDChanged(PlayingAudioID)
  if self.EntryWidgetIndex ~= nil then
    self:RefreshEntryWidget(self.EntryWidgetIndex)
  end
end

function c_UMG_Scenario_Review_Item:InitColonString()
  self.LanguageType = _SP.GameSettingSystem:GetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingID.TextLanguage)
  self.ColonString = "\239\188\154"
  if self.LanguageType ~= _SP.DataManager.DataEnumTypeConfig.LanguageTypeEnum.c_zh then
    self.ColonString = ":"
  elseif "c_zh" ~= _SP.MultiLanguageManager.LanguageTable then
    self.ColonString = ":"
  end
end

function c_UMG_Scenario_Review_Item:RegisterDelegateEvents()
  self:UnRegisterDelegateEvents()
  if not self.PlayingAudioIDChangedBindID and self.Main_Lua then
    self.PlayingAudioIDChangedBindID = self.Main_Lua:RegisterPlayingAudioIDChangedEvent(self, self.OnPlayingAudioIDChanged)
  end
  if not self.BtnPlayPressedBindID and self.WidgetBP and self.WidgetBP.Btn_Play and self.Main_Lua and self.Main_Lua:IsReviewScrollGuardEnabled() then
    self.BtnPlayPressedBindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_Play.OnPressed, self, self.OnBtnPlayPressed)
  end
end

function c_UMG_Scenario_Review_Item:UnRegisterDelegateEvents()
  if self.PlayingAudioIDChangedBindID then
    self.Main_Lua:UnRegisterPlayingAudioIDChangedEvent(self.PlayingAudioIDChangedBindID)
    self.PlayingAudioIDChangedBindID = nil
  end
  if self.BtnPlayPressedBindID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BtnPlayPressedBindID)
    self.BtnPlayPressedBindID = nil
  end
  self.PressBeginFrame = nil
end

function c_UMG_Scenario_Review_Item:OnBtnPlayPressed()
  self.PressBeginFrame = UE.USPGameLuaFunctionLibrary.FrameNumber()
end

function c_UMG_Scenario_Review_Item:RefreshEntryWidget(EntryIndex)
  local ItemIndex = EntryIndex + 1
  local ScenarioHistory = self.Main_Lua:GetScenarioHistory()
  local CurrScenarioInfo = ScenarioHistory[ItemIndex]
  if not CurrScenarioInfo then
    _SP.Logger.LogWarn("c_UMG_Scenario_Review_Item:RefreshEntryWidget ScenarioHistory is nil, EntryIndex:%s", EntryIndex)
    return
  end
  if CurrScenarioInfo.bIsOption then
    self:SetWidgetLuaBindingValue("Deailt_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Option_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    local OptionText = self:_GetOptionText()
    self:SetWidgetLuaBindingValue("Text_Name_1_Text", OptionText)
    self:SetWidgetLuaBindingScenarioLocalized("Text_Option_Text", CurrScenarioInfo.LineTextID)
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 2, false, false)
  else
    local PlayingAudioID, PlayingPlayID = self.Main_Lua:GetPlayingAudioID()
    local bIsPlaying = PlayingAudioID == CurrScenarioInfo.AudioID and (PlayingPlayID or 0) > 0 and _SP.AudioUtil.IsPlayingIDActive(PlayingPlayID)
    local bIsValidAudio = 0 ~= (CurrScenarioInfo.AudioID or 0)
    self:SetWidgetLuaBindingValue("Deailt_Visibility", bIsValidAudio and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.HitTestInvisible)
    self:SetWidgetLuaBindingValue("Option_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Ol_Icon_Visibility", bIsValidAudio and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Switcher_Bg_ActiveWidgetIndex", bIsPlaying and EAudioPlayState.Playing or EAudioPlayState.NotPlayed)
    self:SetWidgetLuaBindingValue("Switch_Icon_ActiveWidgetIndex", bIsPlaying and EAudioPlayState.Playing or EAudioPlayState.NotPlayed)
    if bIsPlaying then
      self.WidgetBP:PlayAnimation(self.WidgetBP.PlayIconAnim_Loop, 0, 0)
      _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, false, false)
    else
      self.WidgetBP:StopAnimation(self.WidgetBP.PlayIconAnim_Loop)
      _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, false, false)
    end
    if not bIsValidAudio then
      _SP.UIManager:SetNavigationContextId(self.WidgetBP, 3, false, false)
    end
    local SpeakerName = CurrScenarioInfo.SpeakerName or ""
    self:SetWidgetLuaBindingValue("Text_Name_Text", SpeakerName)
    self:SetWidgetLuaBindingScenarioLocalized("Text_Deailt_Text", CurrScenarioInfo.LineTextID)
    if self.WidgetBP and self.WidgetBP.Text_Name then
      self.WidgetBP.Text_Name:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      local LastScenarioInfo = ScenarioHistory[ItemIndex - 1]
      if LastScenarioInfo and LastScenarioInfo.LineSpeakerID == CurrScenarioInfo.LineSpeakerID then
        self.WidgetBP.Text_Name:SetVisibility(UE.ESlateVisibility.Hidden)
      end
    end
  end
  self.CurrScenarioInfo = CurrScenarioInfo
end

function c_UMG_Scenario_Review_Item:BindEvent_Btn_Play_OnClicked()
  if self.PressBeginFrame and self.Main_Lua and self.Main_Lua:IsReviewScrollGuardEnabled() then
    local ScrollBeginFrame = self.Main_Lua:GetLastScrollBeginFrame()
    if ScrollBeginFrame and ScrollBeginFrame > self.PressBeginFrame then
      _SP.Logger.LogWithGFrameNumber("c_UMG_Scenario_Review_Item:BindEvent_Btn_Play_OnClicked Click Canceled PressBeginFrame:%s ScrollBeginFrame:%s EntryIndex:%s", tostring(self.PressBeginFrame), tostring(ScrollBeginFrame), tostring(self.EntryWidgetIndex))
      self.PressBeginFrame = nil
      return
    end
  end
  self.PressBeginFrame = nil
  if self.ScenarioUISys then
    local AudioID = self.CurrScenarioInfo and self.CurrScenarioInfo.AudioID or 0
    _SP.Logger.LogFormat("c_UMG_Scenario_Review_Item:BindEvent_Btn_Play_OnClicked \229\189\147\229\137\141\231\130\185\229\135\187\230\146\173\230\148\190\231\154\132AudioID\230\152\175%s", AudioID)
    if AudioID > 0 then
      local PlayingAudioID, PlayingPlayID = self.Main_Lua:GetPlayingAudioID()
      local bIsCurrentAudioPlaying = PlayingAudioID == AudioID and (PlayingPlayID or 0) > 0 and _SP.AudioUtil.IsPlayingIDActive(PlayingPlayID)
      if bIsCurrentAudioPlaying then
        self.ScenarioUISys:StopScenarioHistoryAudio()
        self.Main_Lua:SetPlayingAudioID(nil, 0)
      else
        local PlayingID = self.ScenarioUISys:PlayScenarioHistoryAudio(AudioID)
        self.Main_Lua:SetPlayingAudioID(AudioID, PlayingID)
      end
      self:RefreshEntryWidget(self.EntryWidgetIndex)
    else
      _SP.Logger.LogWarn("c_UMG_Scenario_Review_Item:BindEvent_Btn_Play_OnClicked \229\189\147\229\137\141\231\130\185\229\135\187\230\146\173\230\148\190\231\154\132AudioID\230\151\160\230\149\136")
    end
  end
end

function c_UMG_Scenario_Review_Item:_GetOptionText()
  return string.format("%s%s", _SP.MultiLanguageManager:GetLanguageTransData(1000008044), self.ColonString)
end

return c_UMG_Scenario_Review_Item
