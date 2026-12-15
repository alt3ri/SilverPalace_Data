local c_UMG_GachaUI_Bg_Newbie_Character_Common = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GachaUI_Bg_Newbie_Character_Common:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_GachaUI_Title_Common_Text_TagName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_GachaUI_Title_Common_Text_TagName_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_GachaUI_Title_Common_Text_PoolName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_GachaUI_Title_Common_UMG_Common_Countdown_Txt_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_GachaUI_Title_Common_Text_PoolDes_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Img_Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Limit_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_Limit_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Remain_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RemainTimes_Newbie_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MoviePlayerPanel_BG_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NameCard_Item01_Txt_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NameCard_Item01_Img_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NameCard_Item01_Txt_Identity_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NameCard_Item02_Txt_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NameCard_Item02_Img_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NameCard_Item02_Txt_Identity_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NameCard_Item03_Txt_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NameCard_Item03_Img_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NameCard_Item03_Txt_Identity_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NameCard_Item04_Txt_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NameCard_Item04_Img_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NameCard_Item04_Txt_Identity_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NameCard_Item05_Txt_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NameCard_Item05_Img_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NameCard_Item05_Txt_Identity_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NameCard_Item01_Img_ElementIcon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NameCard_Item01_Txt_Type_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NameCard_Item02_Img_ElementIcon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NameCard_Item02_Txt_Type_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NameCard_Item03_Img_ElementIcon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NameCard_Item03_Txt_Type_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NameCard_Item04_Img_ElementIcon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NameCard_Item04_Txt_Type_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NameCard_Item05_Img_ElementIcon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NameCard_Item05_Txt_Type_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.PopupModule = self:GetOtherSubModule("Popup")
  if not self.PopupModule then
    _SP.Logger.LogError("c_UMG_GachaUI_Bg_Newbie_Character_Common:OnInitialize PopupModule is nil!")
    return
  end
  self.GachaUIModule = self.ParentSubModule
  self.GachaUISystem = self.ParentSubModule:GetGachaUISystem()
  if not self.GachaUISystem then
    _SP.Logger.LogError("c_UMG_GachaUI_Bg_Newbie_Character_Common:OnInitialize GachaUISystem is nil!")
    return
  end
  self._PoolBackgroundPauseHandle = self.GachaUISystem:RegisterOnPoolBackgroundPauseChangedDelegate(self, self._OnPoolBackgroundPauseChanged)
  self.BindIDMovieLoadFinish = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.MoviePlayerPanel_BG.OnMovieLoadFinish, self, self.OnMovieLoadFinish)
  self.BindIDMovieStartPlay = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.MoviePlayerPanel_BG.OnMovieStartPlay, self, self.OnMovieStartPlay)
  self.BindIDMoviePlayOver = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.MoviePlayerPanel_BG.OnMoviePlayOver, self, self.OnMoviePlayOver)
  self.StartTime = 0
  self.EndTime = 0
  self.RefreshTime = 0
  self._OpepartionPromptEntryInitHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UMG_GachaUI_Title_Common.List_PoolContent.BP_OnEntryInitialized, self, self.OnOpepartionPromptInitialized)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.CurPoolID = 0
  self.BGDisplayType = 0
  self.PoolType = 0
  self.SRUpItemList = {}
  self.GachaResultModule = self:GetOtherSubModule("GachaResult")
  self.StarListHandle1 = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.NameCard_Item01.List_Level.BP_OnEntryInitialized, self, self.OnEntryStarInitialized)
  self.StarListHandle2 = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.NameCard_Item02.List_Level.BP_OnEntryInitialized, self, self.OnEntryStarInitialized)
  self.StarListHandle3 = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.NameCard_Item03.List_Level.BP_OnEntryInitialized, self, self.OnEntryStarInitialized)
  self.StarListHandle4 = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.NameCard_Item04.List_Level.BP_OnEntryInitialized, self, self.OnEntryStarInitialized)
  self.StarListHandle5 = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.NameCard_Item05.List_Level.BP_OnEntryInitialized, self, self.OnEntryStarInitialized)
  self.WidgetBinding.RemainTimes_Newbie_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.Panel_Limit_1_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self:SetWidgetLuaBindingLocalizedText("Text_Remain_Text", 1971000018)
end

function c_UMG_GachaUI_Bg_Newbie_Character_Common:OnUnInitialize()
  if self._PoolBackgroundPauseHandle then
    self.GachaUISystem:UnRegisterOnPoolBackgroundPauseChangedDelegate(self._PoolBackgroundPauseHandle)
    self._PoolBackgroundPauseHandle = nil
  end
  self:StopMovie()
  if self.BindIDMovieLoadFinish then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindIDMovieLoadFinish)
    self.BindIDMovieLoadFinish = nil
  end
  if self.BindIDMovieStartPlay then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindIDMovieStartPlay)
    self.BindIDMovieStartPlay = nil
  end
  if self.BindIDMoviePlayOver then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindIDMoviePlayOver)
    self.BindIDMoviePlayOver = nil
  end
  if self._OpepartionPromptEntryInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._OpepartionPromptEntryInitHandle)
    self._OpepartionPromptEntryInitHandle = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.StarListHandle1 then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.StarListHandle1)
    self.StarListHandle1 = nil
  end
  if self.StarListHandle2 then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.StarListHandle2)
    self.StarListHandle2 = nil
  end
  if self.StarListHandle3 then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.StarListHandle3)
    self.StarListHandle3 = nil
  end
  if self.StarListHandle4 then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.StarListHandle4)
    self.StarListHandle4 = nil
  end
  if self.StarListHandle5 then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.StarListHandle5)
    self.StarListHandle5 = nil
  end
end

function c_UMG_GachaUI_Bg_Newbie_Character_Common:BindParentBP(ParentBP)
  self.ParentBP = ParentBP
end

function c_UMG_GachaUI_Bg_Newbie_Character_Common:OnShow()
  self.bMoviePlaying = false
  self.bPendingMovieStart = false
  self.bPendingMovieEnd = false
  if self.GachaUISystem then
    self.bPoolBackgroundPaused = self.GachaUISystem:IsPoolBackgroundPaused()
  end
  _SP.Logger.LogWarn("c_UMG_GachaUI_Bg_Newbie_Character_Common:OnShow [GaCha] self.WidgetName:%s", self.WidgetName)
  if self.GachaUISystem then
    self.WidgetBP.UMG_GachaUI_Title_Common.Btn_Preview:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.RolePreview))
    self.CurPoolID = self.GachaUISystem:GetCurrentPoolID()
    self.BGDisplayType = self.GachaUISystem:GetBGDisplayType(self.CurPoolID)
    if self.BGDisplayType == self.ParentSubModule.SubModuleConfig.EBGDisplayType.Image then
      self.WidgetBinding.Img_Bg_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self.WidgetBinding.MoviePlayerPanel_BG_Visibility = UE.ESlateVisibility.Collapsed
    elseif self.BGDisplayType == self.ParentSubModule.SubModuleConfig.EBGDisplayType.Movie then
      self.WidgetBinding.Img_Bg_Visibility = UE.ESlateVisibility.Collapsed
      self.WidgetBinding.MoviePlayerPanel_BG_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self.MoivePath = self.GachaUISystem:GetMoivePath(self.CurPoolID)
      if self.MoivePath then
        self.IsMovieLooping = true
        self:OnStartLoadMovie(self.MoivePath)
      end
    elseif self.BGDisplayType == self.ParentSubModule.SubModuleConfig.EBGDisplayType.Both then
      self.WidgetBinding.Img_Bg_Visibility = UE.ESlateVisibility.Collapsed
      self.WidgetBinding.MoviePlayerPanel_BG_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self.MoivePath = self.GachaUISystem:GetMoivePath(self.CurPoolID)
      if self.MoivePath then
        self.IsMovieLooping = false
        self:OnStartLoadMovie(self.MoivePath)
        self.PlayVideoTimer = _SP.DeclarationUtil.LuaTimerEvent()
        self.ImageDisplayTime = self.GachaUISystem:GetImageDisplayTime()
        self.PlayVideoTimer:Bind(self, self.OnReOpenVideo)
      end
    else
      _SP.Logger.LogError("c_UMG_GachaUI_Bg_Newbie_Character_Common:OnShow BGDisplayType Error! BGDisplayType: %s", tostring(self.BGDisplayType))
    end
    local PoolData = self.GachaUISystem:GetCurPoolData()
    if PoolData then
      self.StartTime = tonumber(PoolData.StartTime) or 0
      self.EndTime = tonumber(PoolData.EndTime) or 0
    end
    self.OnRecvPoolListDelegateID = self.GachaUISystem:RegisterOnPoolListUpdateDelegate(self, self.PoolInfoChange)
  end
  _SP.Logger.LogWarn("c_UMG_GachaUI_Bg_Newbie_Character_Common:OnShow StartTime:%s EndTime:%s", tostring(self.StartTime), tostring(self.EndTime))
  if 0 ~= self.StartTime and 0 ~= self.EndTime then
    self:UpdateTime()
    self.RefreshTimer = _SP.DeclarationUtil.LuaTimerEvent()
    self.RefreshTimer:Bind(self, self.UpdateTime)
    self.RefreshTimer:Start(true, 1)
    self.WidgetBP.UMG_GachaUI_Title_Common.UMG_Common_Countdown:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBP.UMG_GachaUI_Title_Common.UMG_Common_Countdown:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self:ShowGachaTitleInfo()
  self:ShowGachaCharacterInfo()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self.WidgetBP.UMG_GachaUI_Title_Common.Btn_Preview.UMG_InputPrompt.Txt_Key:SetText("<img id=\"Gamepad_LeftThumbstick\"/>")
  if self.ParentBP then
    _SP.UIManager:AddSelfFocusObserverView(self.ParentBP.List_Tab, self.WidgetBP.UMG_GachaUI_Title_Common.Btn_Preview)
    _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_GachaUI_Title_Common.Btn_Preview, 1, false)
  end
  self:PoolInfoChange()
end

function c_UMG_GachaUI_Bg_Newbie_Character_Common:OnHidden()
  self:_LogPoolBackgroundMovie("Hidden", "OnHidden")
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  if self.RefreshTimer then
    self.RefreshTimer:UnBind()
    self.RefreshTimer = nil
  end
  if self.PlayVideoTimer then
    self.PlayVideoTimer:UnBind()
    self.PlayVideoTimer = nil
  end
  self:StopMovie()
  self:_PlayAudioMixOff()
  if self.ParentBP then
    _SP.UIManager:RemoveSelfFocusObserverView(self.ParentBP.List_Tab, self.WidgetBP.UMG_GachaUI_Title_Common.Btn_Preview)
    self.ParentBP = nil
  end
  if self.OnRecvPoolListDelegateID then
    self.GachaUISystem:UnRegisterOnPoolListUpdateDelegate(self.OnRecvPoolListDelegateID)
    self.OnRecvPoolListDelegateID = nil
  end
end

function c_UMG_GachaUI_Bg_Newbie_Character_Common:OnCoreTick(DeltaTime)
  if self.RefreshTimer and self.RefreshTimer:IsStart() then
    self.RefreshTimer:TickEvent(DeltaTime)
  end
  if self.bPoolBackgroundPaused then
    return
  end
  if self.PlayVideoTimer and self.PlayVideoTimer:IsStart() then
    self.PlayVideoTimer:TickEvent(DeltaTime)
  end
end

function c_UMG_GachaUI_Bg_Newbie_Character_Common:PoolInfoChange()
  local PoolData = self.GachaUISystem:GetCurPoolData()
  if not PoolData then
    return
  end
  local GachaType = self.GachaUISystem:GetGachaTypeShare(PoolData.PoolID)
  if GachaType == _SP.DataManager.DataEnumTypeConfig.GachaType.Newbie then
    local CurrentDrawCount = tonumber(PoolData.AccumulateDrawCount) or 0
    local MaxDrawCount = tonumber(PoolData.MaxDrawCount) or 0
    self:SetWidgetLuaBindingLocalizedText("Txt_Limit_1_Text", 1971000019, nil, MaxDrawCount - CurrentDrawCount, MaxDrawCount)
  end
end

function c_UMG_GachaUI_Bg_Newbie_Character_Common:OnInputDeviceChanged(DeviceType)
end

function c_UMG_GachaUI_Bg_Newbie_Character_Common:_PlayAudioMixOn()
  local AudioStateIDs = self.ParentSubModule.SubModuleConfig.AudioStateIDs
  if AudioStateIDs and AudioStateIDs.Audio_Mix_On and AudioStateIDs.Audio_Mix_On > 0 then
    _SP.AudioUtil.PlayAudioAt2DSync(AudioStateIDs.Audio_Mix_On)
  end
end

function c_UMG_GachaUI_Bg_Newbie_Character_Common:_PlayAudioMixOff()
  if self.GachaResultModule then
    local EnmGachaResultState = self.GachaResultModule.SubModuleConfig.EnmGachaResultState
    local State = self.GachaResultModule:GetGachaResultState()
    if State ~= EnmGachaResultState.None and State ~= EnmGachaResultState.EndPerformGacha then
      return
    end
  end
  local AudioStateIDs = self.ParentSubModule.SubModuleConfig.AudioStateIDs
  if AudioStateIDs and AudioStateIDs.Audio_Mix_Off and AudioStateIDs.Audio_Mix_Off > 0 then
    _SP.AudioUtil.PlayAudioAt2DAsync(AudioStateIDs.Audio_Mix_Off)
  end
end

function c_UMG_GachaUI_Bg_Newbie_Character_Common:_LogPoolBackgroundMovie(Action, Reason)
  local ImageRemaining = self.PlayVideoTimer and self.PlayVideoTimer:IsStart() and self.PlayVideoTimer:GetRemainingTime() or -1
  local StopRemaining = self.StopVideoTimer and self.StopVideoTimer:IsStart() and self.StopVideoTimer:GetRemainingTime() or -1
  _SP.Logger.LogWithGFrameNumber("[Gacha][MoviePlay] Action=%s Widget=%s PoolID=%s Reason=%s Paused=%s Playing=%s Loaded=%s PendingStart=%s PendingEnd=%s MovieTime=%.3f ImageRemaining=%.3f StopRemaining=%.3f", Action, tostring(self.WidgetName), tostring(self.CurPoolID), tostring(Reason), tostring(self.bPoolBackgroundPaused == true), tostring(true == self.bMoviePlaying), tostring(true == self.bMovieLoaded), tostring(true == self.bPendingMovieStart), tostring(true == self.bPendingMovieEnd), self.WidgetBP.MoviePlayerPanel_BG:GetTimeSeconds(), ImageRemaining, StopRemaining)
end

function c_UMG_GachaUI_Bg_Newbie_Character_Common:_OnPoolBackgroundPauseChanged(bPaused, Reason, bClear)
  if bClear then
    self:_LogPoolBackgroundMovie("ClearController", Reason)
    if self.PlayVideoTimer then
      self.PlayVideoTimer:Reset()
    end
    self:StopMovie()
    self:_LogPoolBackgroundMovie("Stopped", Reason)
    return
  end
  if not self.bIsShow or self.bPoolBackgroundPaused == bPaused then
    return
  end
  if bPaused then
    if self.bMoviePlaying then
      self.WidgetBP.MoviePlayerPanel_BG:Pause()
    end
    self.bPoolBackgroundPaused = true
    self:_LogPoolBackgroundMovie("Pause", Reason)
    return
  end
  if self.bPendingMovieEnd then
    self.bPoolBackgroundPaused = false
    self.bPendingMovieEnd = false
    self:_LogPoolBackgroundMovie("ResumePendingEnd", Reason)
    self:OnMoviePlayOver()
  elseif self.bMoviePlaying then
    local bResumed = self.WidgetBP.MoviePlayerPanel_BG:Resume()
    if not bResumed then
      _SP.Logger.LogError("[Gacha][MoviePlay] Action=ResumeMovieFailed Widget=%s PoolID=%s", tostring(self.WidgetName), tostring(self.CurPoolID))
      self:_OnPoolBackgroundPauseChanged(false, "ResumeMovieFailed", true)
      return
    end
    self.bMoviePlaying = true
    self.bPoolBackgroundPaused = false
    self:_LogPoolBackgroundMovie("ResumeMovie", Reason)
    if self.bPendingMovieStart then
      self.bPendingMovieStart = false
      self:OnMovieStartPlay()
    end
  elseif self.bPendingMovieStart and self.bMovieLoaded then
    self.bPoolBackgroundPaused = false
    self:_LogPoolBackgroundMovie("ResumePendingStart", Reason)
    self:PlayMovie()
  else
    self.bPoolBackgroundPaused = false
    self:_LogPoolBackgroundMovie(not (not self.bNeedPlayMovie or self.bMovieLoaded) and "ResumeWaitingLoad" or "ResumeImage", Reason)
  end
end

function c_UMG_GachaUI_Bg_Newbie_Character_Common:OnReOpenVideo()
  if not self.bIsShow or self.bPoolBackgroundPaused then
    self:_LogPoolBackgroundMovie("IgnoreReopen", "Timer")
    return
  end
  self.WidgetBinding.Img_Bg_Visibility = UE.ESlateVisibility.Collapsed
  self:OnStartLoadMovie(self.MoivePath)
end

function c_UMG_GachaUI_Bg_Newbie_Character_Common:OnStartLoadMovie(MoviePath)
  if not self.bIsShow then
    return
  end
  self.bMovieLoaded = false
  self.bMoviePlaying = false
  self.bPendingMovieStart = false
  self:_LogPoolBackgroundMovie("Load", "OpenSource")
  local MovieFullPath = _SP.PathUtil.GetMoviePath(MoviePath)
  _SP.Logger.LogWarn("c_UMG_GachaUI_Bg_Newbie_Character_Common:OnStartLoadMovie [GaCha] MoviePath: %s, MovieFullPath:%s", MoviePath, MovieFullPath)
  self.bNeedPlayMovie = true
  self.WidgetBP.MoviePlayerPanel_BG:OpenSourceByPath(MovieFullPath, false)
end

function c_UMG_GachaUI_Bg_Newbie_Character_Common:OnMovieLoadFinish()
  if not (self.bIsShow and self.bNeedPlayMovie) or self.bMovieLoaded then
    self:_LogPoolBackgroundMovie("IgnoreLoad", "MediaCallback")
    return
  end
  _SP.Logger.LogWarn("c_UMG_GachaUI_Bg_Newbie_Character_Common:OnMovieLoadFinish [GaCha]")
  self.bMovieLoaded = true
  if self.bNeedPlayMovie then
    self:PlayMovie()
  end
end

function c_UMG_GachaUI_Bg_Newbie_Character_Common:OnMovieStartPlay()
  if not self.bIsShow or not self.bNeedPlayMovie then
    self.WidgetBP.MoviePlayerPanel_BG:Pause()
    self:_LogPoolBackgroundMovie("IgnoreStart", "MediaCallback")
    return
  end
  if self.bPoolBackgroundPaused then
    self.bMoviePlaying = true
    self.bPendingMovieStart = true
    self.WidgetBP.MoviePlayerPanel_BG:Pause()
    self:_LogPoolBackgroundMovie("DeferStart", "MediaCallback")
    return
  end
  self:_LogPoolBackgroundMovie("Start", "MediaCallback")
  _SP.Logger.LogWarn("c_UMG_GachaUI_Bg_Newbie_Character_Common:OnMovieStartPlay [GaCha]")
  self.bMoviePlaying = true
  self:_PlayAudioMixOn()
end

function c_UMG_GachaUI_Bg_Newbie_Character_Common:OnMoviePlayOver()
  if not self.bIsShow or not self.bNeedPlayMovie then
    self:_LogPoolBackgroundMovie("IgnoreEnd", "MediaCallback")
    return
  end
  self.bMoviePlaying = self.IsMovieLooping == true
  if self.bPoolBackgroundPaused then
    self.bPendingMovieEnd = not self.IsMovieLooping
    self:_LogPoolBackgroundMovie(self.IsMovieLooping and "DeferLoopEnd" or "DeferEnd", "MediaCallback")
    return
  end
  self:_LogPoolBackgroundMovie("End", "MediaCallback")
  _SP.Logger.LogWarn("c_UMG_GachaUI_Bg_Newbie_Character_Common:OnMoviePlayOver [GaCha] self.IsMovieLooping:%s", tostring(self.IsMovieLooping))
  self:_PlayAudioMixOff()
  if self.BGDisplayType ~= self.ParentSubModule.SubModuleConfig.EBGDisplayType.Movie then
    self:StopMovie()
  end
  if self.BGDisplayType == self.ParentSubModule.SubModuleConfig.EBGDisplayType.Both then
    self.WidgetBinding.Img_Bg_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.PlayVideoTimer:Start(false, self.ImageDisplayTime)
  end
end

function c_UMG_GachaUI_Bg_Newbie_Character_Common:PlayMovie()
  if not self.bIsShow or not self.bNeedPlayMovie then
    return
  end
  if self.bPoolBackgroundPaused then
    self.bPendingMovieStart = true
    self:_LogPoolBackgroundMovie("DeferPlay", "PlayMovie")
    return
  end
  self.bPendingMovieStart = false
  _SP.Logger.LogWarn("c_UMG_GachaUI_Bg_Newbie_Character_Common:PlayMovie [GaCha] bMovieLoaded:%s", tostring(self.bMovieLoaded))
  if not self.bMovieLoaded then
    _SP.Logger.LogWarn("c_UMG_GachaUI_Bg_Newbie_Character_Common:PlayMovie: [GaCha] bMovieLoaded is false")
    return
  end
  self.WidgetBP.MoviePlayerPanel_BG:SetLooping(self.IsMovieLooping)
  self.WidgetBP.MoviePlayerPanel_BG:Play()
  self:SetWidgetLuaBindingValue("MoviePlayerPanel_BG_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_GachaUI_Bg_Newbie_Character_Common:StopMovie()
  self:_LogPoolBackgroundMovie("Stop", "StopMovie")
  self.bNeedPlayMovie = false
  self.WidgetBP.MoviePlayerPanel_BG:Close()
  self.bMoviePlaying = false
  self.bMovieLoaded = false
  self:SetWidgetLuaBindingValue("MoviePlayerPanel_BG_Visibility", UE.ESlateVisibility.Collapsed)
  self.bPoolBackgroundPaused = false
  self.bPendingMovieStart = false
  self.bPendingMovieEnd = false
end

function c_UMG_GachaUI_Bg_Newbie_Character_Common:ShowGachaTitleInfo()
  self.PoolType = self.GachaUISystem:GetPoolType(self.CurPoolID)
  local IsPermanent = self.GachaUISystem:GetIsPermanent(self.CurPoolID)
  local SlateColor = UE.FSlateColor()
  if IsPermanent then
    local BGColor = _SP.UIUtil.HexToFLinearColor("#4685E3FF")
    SlateColor.SpecifiedColor = BGColor
    self.WidgetBP.UMG_GachaUI_Title_Common.Img_TagBg:SetBrushTintColor(SlateColor)
  else
    local BGColor = _SP.UIUtil.HexToFLinearColor("#EAC763FF")
    SlateColor.SpecifiedColor = BGColor
    self.WidgetBP.UMG_GachaUI_Title_Common.Img_TagBg:SetBrushTintColor(SlateColor)
    if self.PoolType == self.ParentSubModule.SubModuleConfig.EPoolType.Character then
      local SRCharacters = self.GachaUISystem:GetSRCharacters(self.CurPoolID)
      if SRCharacters then
        self.SRUpItemList = {}
        for i = 1, #SRCharacters do
          local CharacterID = SRCharacters[i]
          local CharacterConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable, CharacterID)
          if CharacterConfig and CharacterConfig.ItemID then
            table.insert(self.SRUpItemList, CharacterConfig.ItemID)
          end
        end
      end
    elseif self.PoolType == self.ParentSubModule.SubModuleConfig.EPoolType.Motive then
      local SRMotives = self.GachaUISystem:GetSRMotives(self.CurPoolID)
      if SRMotives then
        self.SRUpItemList = SRMotives
      end
    end
    if #self.SRUpItemList > 0 then
      self.WidgetBP.UMG_GachaUI_Title_Common.List_PoolContent:BP_SetListItems(#self.SRUpItemList)
    end
  end
  local Name = self.GachaUISystem:GetName(self.CurPoolID)
  if Name then
    self:SetWidgetLuaBindingLocalizedText("UMG_GachaUI_Title_Common_Text_PoolName_Text", Name)
  end
  local Desc = self.GachaUISystem:GetDesc(self.CurPoolID)
  if Desc then
    self:SetWidgetLuaBindingLocalizedText("UMG_GachaUI_Title_Common_Text_PoolDes_Text", Desc)
  end
  local TypeDesc = self.GachaUISystem:GetTypeDesc(self.CurPoolID)
  if TypeDesc then
    self:SetWidgetLuaBindingLocalizedText("UMG_GachaUI_Title_Common_Text_TagName_Text", TypeDesc)
  end
end

function c_UMG_GachaUI_Bg_Newbie_Character_Common:OnOpepartionPromptInitialized(DeleID, Index, Widget)
  Index = Index + 1
  if not Widget then
    _SP.Logger.LogError("c_UMG_GachaUI_Bg_Newbie_Character_Common:OnOpepartionPromptInitialized Widgetis nil Index: %s", Index)
    return
  end
  if not self.SRUpItemList[Index] then
    _SP.Logger.LogError("c_UMG_GachaUI_Bg_Newbie_Character_Common:OnOpepartionPromptInitialized Widgetis nil Index: %s", Index)
    return
  end
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, self.SRUpItemList[Index], nil, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Equip, true)
  Widget.ItemContent.Img_Bg_Text:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
end

function c_UMG_GachaUI_Bg_Newbie_Character_Common:UpdateTime()
  self.RefreshTime = self.RefreshTime - 1
  if self.RefreshTime <= 0 then
    self:SetWidgetLuaBindingValue("UMG_GachaUI_Title_Common_UMG_Common_Countdown_Txt_Time_Text", self:GetTimeStr())
  end
end

function c_UMG_GachaUI_Bg_Newbie_Character_Common:GetTimeStr()
  local CurrTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  if not CurrTime then
    return ""
  end
  local TimeStr = ""
  local OneDayTime = 86400
  local OneHourTime = 3600
  local OneMinTime = 60
  if 0 == self.StartTime or 0 == self.EndTime then
    return "<H_Highlight22>" .. _SP.MultiLanguageManager:GetLanguageTransData(1030000221) .. "</>"
  end
  if CurrTime < self.StartTime then
    TimeStr = _SP.MultiLanguageManager:GetLanguageTransData(1030000301)
  elseif CurrTime > self.EndTime then
    TimeStr = _SP.MultiLanguageManager:GetLanguageTransData(1030000302)
  else
    local DiffSeconds = math.abs(os.difftime(self.EndTime, CurrTime))
    local Days = math.floor(DiffSeconds / OneDayTime)
    local RemainingSeconds = DiffSeconds % OneDayTime
    local Hours = math.floor(RemainingSeconds / OneHourTime)
    RemainingSeconds = RemainingSeconds % OneHourTime
    local Minutes = math.floor(RemainingSeconds / OneMinTime)
    local Seconds = RemainingSeconds % OneMinTime
    if Days > 0 then
      TimeStr = string.format("<Time d=%d h=%d></Time>", Days, Hours)
      self.RefreshTime = DiffSeconds % OneHourTime
    elseif Hours > 0 then
      TimeStr = string.format("<Time h=%d m=%d></Time>", Hours, Minutes)
      self.RefreshTime = DiffSeconds % OneMinTime
    elseif Minutes > 0 then
      TimeStr = string.format("<Time m=%d s=%d></Time>", Minutes, Seconds)
      self.RefreshTime = 1
    elseif Seconds > 0 then
      TimeStr = _SP.MultiLanguageManager:GetLanguageTransData(1030000303)
    end
    TimeStr = _SP.RichTextUtil.TryRichTextConversation(TimeStr)
    if OneHourTime <= DiffSeconds then
      TimeStr = "<H_Highlight22>" .. TimeStr .. "</>"
    else
      TimeStr = "<CommonItemMidWarn>" .. TimeStr .. "</>"
    end
  end
  return TimeStr
end

function c_UMG_GachaUI_Bg_Newbie_Character_Common:ShowGachaCharacterInfo()
  local SSRCharacters = self.GachaUISystem:GetSSRCharacters(self.CurPoolID)
  if not SSRCharacters then
    return
  end
  for i = 1, #SSRCharacters do
    self:_ShowGachaCharacterInfo(SSRCharacters[i], i)
  end
end

function c_UMG_GachaUI_Bg_Newbie_Character_Common:_ShowGachaCharacterInfo(SSRCharacters, Index)
  local P_CharacterConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterTable, SSRCharacters)
  if not P_CharacterConfig then
    return
  end
  local CharacterConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable, SSRCharacters)
  if not CharacterConfig then
    return
  end
  local IdentityInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_IdentityTable, P_CharacterConfig.Identity_Type)
  if not IdentityInfo then
    return
  end
  if CharacterConfig.Title then
    if 1 == Index then
      self:SetWidgetLuaBindingLocalizedText("NameCard_Item01_Txt_Type_Text", CharacterConfig.Title, nil)
    elseif 2 == Index then
      self:SetWidgetLuaBindingLocalizedText("NameCard_Item02_Txt_Type_Text", CharacterConfig.Title, nil)
    elseif 3 == Index then
      self:SetWidgetLuaBindingLocalizedText("NameCard_Item03_Txt_Type_Text", CharacterConfig.Title, nil)
    elseif 4 == Index then
      self:SetWidgetLuaBindingLocalizedText("NameCard_Item04_Txt_Type_Text", CharacterConfig.Title, nil)
    elseif 5 == Index then
      self:SetWidgetLuaBindingLocalizedText("NameCard_Item05_Txt_Type_Text", CharacterConfig.Title, nil)
    end
  end
  if CharacterConfig.Name then
    if 1 == Index then
      self:SetWidgetLuaBindingLocalizedText("NameCard_Item01_Txt_Name_Text", CharacterConfig.Name, nil)
    elseif 2 == Index then
      self:SetWidgetLuaBindingLocalizedText("NameCard_Item02_Txt_Name_Text", CharacterConfig.Name, nil)
    elseif 3 == Index then
      self:SetWidgetLuaBindingLocalizedText("NameCard_Item03_Txt_Name_Text", CharacterConfig.Name, nil)
    elseif 4 == Index then
      self:SetWidgetLuaBindingLocalizedText("NameCard_Item04_Txt_Name_Text", CharacterConfig.Name, nil)
    elseif 5 == Index then
      self:SetWidgetLuaBindingLocalizedText("NameCard_Item05_Txt_Name_Text", CharacterConfig.Name, nil)
    end
  end
  local RareType = P_CharacterConfig.Rare_Type
  if 5 == RareType then
    if 1 == Index then
      self.WidgetBP.NameCard_Item01.List_Level:BP_SetListItems(RareType)
    elseif 2 == Index then
      self.WidgetBP.NameCard_Item02.List_Level:BP_SetListItems(RareType)
    elseif 3 == Index then
      self.WidgetBP.NameCard_Item03.List_Level:BP_SetListItems(RareType)
    elseif 4 == Index then
      self.WidgetBP.NameCard_Item04.List_Level:BP_SetListItems(RareType)
    elseif 5 == Index then
      self.WidgetBP.NameCard_Item05.List_Level:BP_SetListItems(RareType)
    end
  end
  if 1 == Index then
    self.WidgetBinding.NameCard_Item01_Img_Icon_Visibility = UE.ESlateVisibility.Collapsed
    if IdentityInfo.IconPath then
      self.IconLoader:LoadIcon(IdentityInfo.IconPath, self, self.OnLoadIconFinish, self.WidgetBP.NameCard_Item01.Img_Icon)
    end
  elseif 2 == Index then
    self.WidgetBinding.NameCard_Item02_Img_Icon_Visibility = UE.ESlateVisibility.Collapsed
    if IdentityInfo.IconPath then
      self.IconLoader:LoadIcon(IdentityInfo.IconPath, self, self.OnLoadIconFinish, self.WidgetBP.NameCard_Item02.Img_Icon)
    end
  elseif 3 == Index then
    self.WidgetBinding.NameCard_Item03_Img_Icon_Visibility = UE.ESlateVisibility.Collapsed
    if IdentityInfo.IconPath then
      self.IconLoader:LoadIcon(IdentityInfo.IconPath, self, self.OnLoadIconFinish, self.WidgetBP.NameCard_Item03.Img_Icon)
    end
  elseif 4 == Index then
    self.WidgetBinding.NameCard_Item04_Img_Icon_Visibility = UE.ESlateVisibility.Collapsed
    if IdentityInfo.IconPath then
      self.IconLoader:LoadIcon(IdentityInfo.IconPath, self, self.OnLoadIconFinish, self.WidgetBP.NameCard_Item04.Img_Icon)
    end
  elseif 5 == Index then
    self.WidgetBinding.NameCard_Item05_Img_Icon_Visibility = UE.ESlateVisibility.Collapsed
    if IdentityInfo.IconPath then
      self.IconLoader:LoadIcon(IdentityInfo.IconPath, self, self.OnLoadIconFinish, self.WidgetBP.NameCard_Item05.Img_Icon)
    end
  end
  if IdentityInfo.Name then
    if 1 == Index then
      self:SetWidgetLuaBindingLocalizedText("NameCard_Item01_Txt_Identity_Text", IdentityInfo.Name, nil)
    elseif 2 == Index then
      self:SetWidgetLuaBindingLocalizedText("NameCard_Item02_Txt_Identity_Text", IdentityInfo.Name, nil)
    elseif 3 == Index then
      self:SetWidgetLuaBindingLocalizedText("NameCard_Item03_Txt_Identity_Text", IdentityInfo.Name, nil)
    elseif 4 == Index then
      self:SetWidgetLuaBindingLocalizedText("NameCard_Item04_Txt_Identity_Text", IdentityInfo.Name, nil)
    elseif 5 == Index then
      self:SetWidgetLuaBindingLocalizedText("NameCard_Item05_Txt_Identity_Text", IdentityInfo.Name, nil)
    end
  end
  local Element_Type = P_CharacterConfig.Element_Type
  local ElementInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, Element_Type)
  if ElementInfo and ElementInfo.ElementIconColor then
    if 1 == Index then
      self.WidgetBinding.NameCard_Item01_Img_ElementIcon_Visibility = UE.ESlateVisibility.Collapsed
      self.IconLoader:LoadIcon(ElementInfo.ElementIconColor, self, self.OnLoadIconFinish, self.WidgetBP.NameCard_Item01.Img_ElementIcon)
    elseif 2 == Index then
      self.WidgetBinding.NameCard_Item02_Img_ElementIcon_Visibility = UE.ESlateVisibility.Collapsed
      self.IconLoader:LoadIcon(ElementInfo.ElementIconColor, self, self.OnLoadIconFinish, self.WidgetBP.NameCard_Item02.Img_ElementIcon)
    elseif 3 == Index then
      self.WidgetBinding.NameCard_Item03_Img_ElementIcon_Visibility = UE.ESlateVisibility.Collapsed
      self.IconLoader:LoadIcon(ElementInfo.ElementIconColor, self, self.OnLoadIconFinish, self.WidgetBP.NameCard_Item03.Img_ElementIcon)
    elseif 4 == Index then
      self.WidgetBinding.NameCard_Item04_Img_ElementIcon_Visibility = UE.ESlateVisibility.Collapsed
      self.IconLoader:LoadIcon(ElementInfo.ElementIconColor, self, self.OnLoadIconFinish, self.WidgetBP.NameCard_Item04.Img_ElementIcon)
    elseif 5 == Index then
      self.WidgetBinding.NameCard_Item05_Img_ElementIcon_Visibility = UE.ESlateVisibility.Collapsed
      self.IconLoader:LoadIcon(ElementInfo.ElementIconColor, self, self.OnLoadIconFinish, self.WidgetBP.NameCard_Item05.Img_ElementIcon)
    end
  end
end

function c_UMG_GachaUI_Bg_Newbie_Character_Common:OnLoadIconFinish(Texture, Widget)
  if not Texture then
    return
  end
  Widget:SetBrushFromTexture(Texture)
  Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_GachaUI_Bg_Newbie_Character_Common:CanOperate()
  return 2 ~= self.GachaUISystem:GetDrawCardState()
end

function c_UMG_GachaUI_Bg_Newbie_Character_Common:BindEvent_UMG_GachaUI_Title_Common_Btn_Preview_ButtonClickedEvent()
  if not self:CanOperate() then
    _SP.Logger.LogFormat("[Gacha] c_UMG_GachaUI_Bg_Newbie_Character_Common:BindEvent_UMG_GachaUI_Title_Common_Btn_Preview_ButtonClickedEvent CanOperate is false")
    return
  end
  local GachaUMGLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_GachaUI_Main")
  if GachaUMGLuaObject and GachaUMGLuaObject.CheckPoolValid and not GachaUMGLuaObject:CheckPoolValid() then
    return
  end
  self.GachaUISystem:TrackDataReport_Gacha_GachaPreview({
    gacha_id = self.CurPoolID,
    gacha_type = self.GachaUISystem:GetGachaTypeShare(self.CurPoolID)
  })
  local SSRCharacters = {}
  _SP.CopyTable(self.GachaUISystem:GetSSRCharacters(self.CurPoolID), SSRCharacters)
  if SSRCharacters and #SSRCharacters > 0 then
    local CharacterIDList = {}
    for _, v in ipairs(SSRCharacters) do
      CharacterIDList[#CharacterIDList + 1] = v
    end
    local SRCharacters = {}
    _SP.CopyTable(self.GachaUISystem:GetSRCharacters(self.CurPoolID), SRCharacters)
    for _, v in ipairs(SRCharacters or {}) do
      CharacterIDList[#CharacterIDList + 1] = v
    end
    _SP.SystemFunctionController:SwitchGroupByUserOperation("MainHUD_CharacterShow", {
      CharacterID = SSRCharacters[1],
      CharacterIDList = CharacterIDList
    }, "Preview")
  end
end

function c_UMG_GachaUI_Bg_Newbie_Character_Common:OnEntryStarInitialized(DelegateID, Index, Widget)
end

return c_UMG_GachaUI_Bg_Newbie_Character_Common
