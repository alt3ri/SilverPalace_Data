local c_UMG_ClueBoardNew_CaseVideo = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ClueBoardNew_CaseVideo:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Clue_Describe_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_Text_Close_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Skip_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Continue_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Skip_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.BindIDList = {}
  self.bPlaying = false
  self.CurPerformID = nil
  self.PerformAudioPlayingIDs = nil
  self.OnCoreTickHandle = nil
  self.SkipDelayTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.SkipDelayTimer:Bind(self, self._OnSkipDelayTimeout)
end

function c_UMG_ClueBoardNew_CaseVideo:OnUnInitialize()
  if self._caseVideoOutBindHandle then
    self:UnRegisterCommonOutAnimationEndDelegate(self._caseVideoOutBindHandle)
    self._caseVideoOutBindHandle = nil
  end
  self:_StopSkipDelayTimer()
end

function c_UMG_ClueBoardNew_CaseVideo:OnHide_ControllerBase()
  local btoHide = self.bIsShow == true
  if btoHide then
    self.bIsShow = false
    _SP.UIManager:OnWidgetClosed(self.ControllerID, self.bExitFromKey)
    self._caseVideoOutBindHandle = self._caseVideoOutBindHandle or self:RegisterCommonOutAnimationEndDelegate(self, self._OnCaseVideoOutAnimEnd)
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
    local World = self.WidgetBP and self.WidgetBP:GetWorld() or nil
    local Wap = _SP.UIManager and _SP.UIManager.WidgetAnimationPlayer
    self:StopAnimation("Common_In")
    self:StopAnimation("Common_Loop")
    if nil ~= Wap then
      Wap:StopStateAnimationOnDescendantUserWidgets(World, self.WidgetBP, "Common_In")
      Wap:StopStateAnimationOnDescendantUserWidgets(World, self.WidgetBP, "Common_Loop")
    end
    self.CurrentInAnimationPlayState = "None"
    self:PlayCommonStateAnimation("Common_Out")
  end
end

function c_UMG_ClueBoardNew_CaseVideo:_OnCaseVideoOutAnimEnd()
  if self._caseVideoOutBindHandle then
    self:UnRegisterCommonOutAnimationEndDelegate(self._caseVideoOutBindHandle)
    self._caseVideoOutBindHandle = nil
  end
  self:OnHidden()
  self:CallSubControllerFunction("OnHide_ControllerBase")
end

function c_UMG_ClueBoardNew_CaseVideo:OnShow()
  self:_BindMovieCallbacks()
  self:SetWidgetLuaBindingValue("Btn_Continue_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_Common_ClosePrompt_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_Text_Close_Text", 1755100020)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_WBPText", 1000001002)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text", 1000002003)
  self:SetWidgetLuaBindingValue("UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingLocalizedText("Btn_Skip_UMG_InputPrompt_Txt_Key_Text", 1000001026)
  local sm = self.ParentSubModule
  local sys = sm and sm.GetSubModuleSystem and sm:GetSubModuleSystem("CaseVideo") or nil
  local performID = sys and sys.ConsumePendingPerformID and sys:ConsumePendingPerformID() or nil
  performID = performID or 0
  self.CurPerformID = performID
  if not performID or performID <= 0 then
    _SP.Logger.LogWarn("c_UMG_ClueBoardNew_CaseVideo:OnShow - PendingPerformID is nil/0, close immediately.")
    self:_CloseSelf()
    return
  end
  local casePerformTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CasePerform)
  local performData = casePerformTable and casePerformTable[performID] or nil
  if not performData then
    _SP.Logger.LogCfgError("C_CasePerform", nil, nil, "c_UMG_ClueBoardNew_CaseVideo:OnShow - Perform not found: %d", performID)
    self:_CloseSelf()
    return
  end
  self:_PlayMedia(performData)
end

function c_UMG_ClueBoardNew_CaseVideo:OnHidden()
  self:_StopSkipDelayTimer()
  self.CurPerformID = nil
  local bp = self.WidgetBP
  local mp = bp and bp.MoviePlayer_Panel or nil
  if mp and mp.Close then
    mp:Close()
  end
  if self.PerformAudioPlayingIDs then
    for _, playingID in ipairs(self.PerformAudioPlayingIDs) do
      _SP.AudioUtil.StopPlayAudio(playingID)
    end
    self.PerformAudioPlayingIDs = nil
  end
  local cfg = self.ParentSubModule.SubModuleConfig
  local audioID = cfg and cfg.State_Video_CaseVideoExit or 0
  if audioID > 0 then
    _SP.AudioUtil.PlayAudioAt2DSync(audioID)
  end
  for _, bindID in ipairs(self.BindIDList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(bindID)
  end
  self.BindIDList = {}
end

function c_UMG_ClueBoardNew_CaseVideo:_BindMovieCallbacks()
  local bp = self.WidgetBP
  local mp = bp and bp.MoviePlayer_Panel or nil
  if not mp then
    return
  end
  if mp.OnMovieLoadFinish then
    self.BindIDList[#self.BindIDList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(mp.OnMovieLoadFinish, self, self._OnMovieLoadFinish)
  end
  if mp.OnMovieStartPlay then
    self.BindIDList[#self.BindIDList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(mp.OnMovieStartPlay, self, self._OnMovieStartPlay)
  end
  if mp.OnMoviePlayOver then
    self.BindIDList[#self.BindIDList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(mp.OnMoviePlayOver, self, self._OnMoviePlayOver)
  end
end

function c_UMG_ClueBoardNew_CaseVideo:BindEvent_Btn_Skip_Btn_Skip_OnClicked()
  self:_CloseSelf()
end

function c_UMG_ClueBoardNew_CaseVideo:_PlayMedia(PerformData)
  local bp = self.WidgetBP
  local mp = bp and bp.MoviePlayer_Panel or nil
  if not (mp and PerformData) or not PerformData.Path then
    self:_CloseSelf()
    return
  end
  local audioList = PerformData.AudioIdList
  if audioList then
    self.PerformAudioPlayingIDs = {}
    for _, audioID in ipairs(audioList) do
      local id = tonumber(audioID)
      if id and id > 0 then
        self.PerformAudioPlayingIDs[#self.PerformAudioPlayingIDs + 1] = _SP.AudioUtil.PlayAudioAt2DSync(id)
      end
    end
  end
  mp:OpenSourceByPath(_SP.PathUtil.GetMoviePath(PerformData.Path), true)
  mp:SetLooping(false)
  if PerformData.NameID then
    self:SetWidgetLuaBindingLocalizedText("Txt_Clue_Describe_Text", PerformData.NameID)
  end
  self:_StartSkipDelayTimer(PerformData)
end

function c_UMG_ClueBoardNew_CaseVideo:_StartSkipDelayTimer(PerformData)
  local delay = PerformData and PerformData.SkipDelay or 0
  delay = delay and tonumber(delay) or 0
  local bp = self.WidgetBP
  if bp and bp.Panel_Skip and bp.Panel_Skip.SetVisibility then
    bp.Panel_Skip:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if delay > 0 then
    self.SkipDelayTimer:Start(false, delay)
    self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  else
    self:_OnSkipDelayTimeout()
  end
end

function c_UMG_ClueBoardNew_CaseVideo:OnCoreTick(DeltaTime)
  if self.SkipDelayTimer and self.SkipDelayTimer.IsStart and self.SkipDelayTimer:IsStart() then
    self.SkipDelayTimer:TickEvent(DeltaTime)
  end
end

function c_UMG_ClueBoardNew_CaseVideo:_OnSkipDelayTimeout()
  self:_StopSkipDelayTimer()
  local bp = self.WidgetBP
  if bp and bp.Panel_Skip and bp.Panel_Skip.SetVisibility then
    bp.Panel_Skip:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  local bIsGamepad = _SP.GameSettingSystem:GetCurrentInputDevice() == UE.EHardwareDevicePrimaryType.Gamepad
  self:SetWidgetLuaBindingValue("Btn_Skip_UMG_InputPrompt_Visibility", bIsGamepad and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_ClueBoardNew_CaseVideo:_StopSkipDelayTimer()
  if self.SkipDelayTimer and self.SkipDelayTimer.Reset then
    self.SkipDelayTimer:Reset()
  end
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function c_UMG_ClueBoardNew_CaseVideo:_OnMovieLoadFinish()
  local bp = self.WidgetBP
  local mp = bp and bp.MoviePlayer_Panel or nil
  if mp and mp.Play then
    mp:Play()
  end
end

function c_UMG_ClueBoardNew_CaseVideo:_OnMovieStartPlay()
  self.bPlaying = true
  local cfg = self.ParentSubModule.SubModuleConfig
  local audioID = cfg and cfg.State_Video_CaseVideo or 0
  if audioID > 0 then
    _SP.AudioUtil.PlayAudioAt2DSync(audioID)
  end
end

function c_UMG_ClueBoardNew_CaseVideo:_OnMoviePlayOver()
  self.bPlaying = false
  self:_ShowContinue()
end

function c_UMG_ClueBoardNew_CaseVideo:_ShowContinue()
  self:SetWidgetLuaBindingValue("Btn_Continue_Visibility", UE.ESlateVisibility.Visible)
  self:SetWidgetLuaBindingValue("UMG_Common_ClosePrompt_Visibility", UE.ESlateVisibility.HitTestInvisible)
  self:SetWidgetLuaBindingValue("UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Visibility", UE.ESlateVisibility.HitTestInvisible)
end

function c_UMG_ClueBoardNew_CaseVideo:BindEvent_Btn_Continue_OnClicked()
  self:_CloseSelf()
end

function c_UMG_ClueBoardNew_CaseVideo:_CloseSelf()
  local sm = self.ParentSubModule
  if sm and sm.Delegate_ExitDramaState then
    sm.Delegate_ExitDramaState:Broadcast()
  end
end

return c_UMG_ClueBoardNew_CaseVideo
