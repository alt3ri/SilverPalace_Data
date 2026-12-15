local c_UMG_GachaUI_ResultShow = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GachaUI_ResultShow:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    MoviePlayerPanel_BG_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MoviePlayerPanel_Quality_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Skip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MoviePlayerPanel_Start_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.GachaModule = self:GetOtherSubModule("Gacha")
  if not self.GachaModule then
    _SP.Logger.LogError("c_UMG_GachaUI_ResultShow:OnInitialize GachaModule is nil!")
    return
  end
  self.GachaResultModule = self.ParentSubModule
  self.GachaVideoCeremonySystem = self.GachaResultModule and self.GachaResultModule:GetGachaVideoCeremonySystem() or nil
  if not self.GachaVideoCeremonySystem then
    _SP.Logger.LogWarn("c_UMG_GachaUI_ResultShow:OnInitialize: [GaCha] Cant find GachaVideoCeremonySystem")
  end
  self.BindIDMovieLoadFinishStart = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.MoviePlayerPanel_Start.OnMovieLoadFinish, self, self.OnMovieLoadFinishStart)
  self.BindIDMoviePlayOverStart = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.MoviePlayerPanel_Start.OnMoviePlayOver, self, self.OnMoviePlayOverStart)
  self.BindIDMovieStartPlayStart = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.MoviePlayerPanel_Start.OnMovieStartPlay, self, self.OnMovieStartPlayStart)
  self.BindIDMovieLoadFinish = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.MoviePlayerPanel_BG.OnMovieLoadFinish, self, self.OnMovieLoadFinish)
  self.BindIDMoviePlayOver = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.MoviePlayerPanel_BG.OnMoviePlayOver, self, self.OnMoviePlayOver)
  self.BindIDMovieStartPlay = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.MoviePlayerPanel_BG.OnMovieStartPlay, self, self.OnMovieStartPlay)
  self.BindIDMovieLoadFinishQuality = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.MoviePlayerPanel_Quality.OnMovieLoadFinish, self, self.OnMovieLoadFinishQuality)
  self.BindIDMoviePlayOverQuality = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.MoviePlayerPanel_Quality.OnMoviePlayOver, self, self.OnMoviePlayOverQuality)
  self.BindIDMovieStartPlayQuality = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.MoviePlayerPanel_Quality.OnMovieStartPlay, self, self.OnMovieStartPlayQuality)
  self.TimerEvent_AnimFrameProcess = _SP.DeclarationUtil:LuaTimerEvent()
  self.TimerEvent_AnimFrameProcess:Bind(self, self.FindInProcess)
  self:SetWidgetLuaBindingLocalizedText("InputPrompt_Txt_Key_Text", 1000001009)
end

function c_UMG_GachaUI_ResultShow:OnUnInitialize()
  self.GachaResultModule = nil
  self.GachaVideoCeremonySystem = nil
  if self.BindIDMovieLoadFinishStart then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindIDMovieLoadFinishStart)
    self.BindIDMovieLoadFinishStart = nil
  end
  if self.BindIDMoviePlayOverStart then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindIDMoviePlayOverStart)
    self.BindIDMoviePlayOverStart = nil
  end
  if self.BindIDMovieStartPlayStart then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindIDMovieStartPlayStart)
    self.BindIDMovieStartPlayStart = nil
  end
  if self.BindIDMovieLoadFinish then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindIDMovieLoadFinish)
    self.BindIDMovieLoadFinish = nil
  end
  if self.BindIDMoviePlayOver then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindIDMoviePlayOver)
    self.BindIDMoviePlayOver = nil
  end
  if self.BindIDMovieStartPlay then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindIDMovieStartPlay)
    self.BindIDMovieStartPlay = nil
  end
  if self.BindIDMovieLoadFinishQuality then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindIDMovieLoadFinishQuality)
    self.BindIDMovieLoadFinishQuality = nil
  end
  if self.BindIDMoviePlayOverQuality then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindIDMoviePlayOverQuality)
    self.BindIDMoviePlayOverQuality = nil
  end
  if self.BindIDMovieStartPlayQuality then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindIDMovieStartPlayQuality)
    self.BindIDMovieStartPlayQuality = nil
  end
  if nil ~= self.TimerEvent_AnimFrameProcess then
    self.TimerEvent_AnimFrameProcess:UnBind()
    self.TimerEvent_AnimFrameProcess = nil
  end
end

function c_UMG_GachaUI_ResultShow:OnShow()
  if not self.GachaVideoCeremonySystem then
    _SP.Logger.LogError("c_UMG_GachaUI_ResultShow:OnShow GachaVideoCeremonySystem is not valid")
    return
  end
  self.CeremonyStartVideoPath = self.GachaVideoCeremonySystem:GetCeremonyStartVideoPath()
  self.CeremonyVideoPath = self.GachaVideoCeremonySystem:GetCeremonyMiddleVideoPath()
  self.QualityVideoPath = self.GachaVideoCeremonySystem:GetCeremonyEndVideoPath()
  self.BtnDisplayTime = self.GachaVideoCeremonySystem:GetBtnDisplayTime()
  self._bCeremonyVideoLoaded = false
  self._bQualityVideoLoaded = false
  self._bStartPlayOver = false
  self._bCeremonyPlayOver = false
  self.WidgetBinding.MoviePlayerPanel_Start_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.MoviePlayerPanel_BG_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.MoviePlayerPanel_Quality_Visibility = UE.ESlateVisibility.Collapsed
  self:OnStartLoadMovieStart()
  local CeremonyFullPath = _SP.PathUtil.GetMoviePath(self.CeremonyVideoPath)
  if not _SP.SPUtil.IsNullOrEmpty(CeremonyFullPath) then
    self.WidgetBP.MoviePlayerPanel_BG:OpenSourceByPath(CeremonyFullPath, false)
    _SP.Logger.LogWarn("[GaCha] c_UMG_GachaUI_ResultShow:Preload CeremonyVideoPath:%s", self.CeremonyVideoPath)
  else
    self._bCeremonyVideoLoaded = true
  end
  local QualityFullPath = _SP.PathUtil.GetMoviePath(self.QualityVideoPath)
  if _SP.SPUtil.IsNullOrEmpty(QualityFullPath) then
    self._bQualityVideoLoaded = true
  end
  if self.CoreTickHandle == nil then
    self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  end
  self.WidgetBinding.Btn_Skip_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.InputPrompt_Visibility = UE.ESlateVisibility.Collapsed
end

function c_UMG_GachaUI_ResultShow:OnHidden()
  self:StopMovie()
  if self.CoreTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
end

function c_UMG_GachaUI_ResultShow:_PlayAudioMixOn()
  local AudioStateIDs = self.ParentSubModule.SubModuleConfig.AudioStateIDs
  if AudioStateIDs and AudioStateIDs.Audio_Mix_On and AudioStateIDs.Audio_Mix_On > 0 then
    _SP.AudioUtil.PlayAudioAt2DSync(AudioStateIDs.Audio_Mix_On)
  end
end

function c_UMG_GachaUI_ResultShow:_PlayAudioMixOff()
  local AudioStateIDs = self.ParentSubModule.SubModuleConfig.AudioStateIDs
  if AudioStateIDs and AudioStateIDs.Audio_Mix_Off and AudioStateIDs.Audio_Mix_Off > 0 then
    _SP.AudioUtil.PlayAudioAt2DSync(AudioStateIDs.Audio_Mix_Off)
  end
end

function c_UMG_GachaUI_ResultShow:_PlayCeremonyStartAudio()
  local SMC = self.ParentSubModule.SubModuleConfig
  local AudioIDs = SMC.AudioIDs
  if not AudioIDs then
    return
  end
  local IsSingleGacha = self.GachaVideoCeremonySystem:IsSingleGacha()
  local HasSSR = false
  local GachaHighestRare = self.GachaVideoCeremonySystem:GetGachaHighestRare()
  if GachaHighestRare and GachaHighestRare >= SMC.EItemLevelType.SSR then
    HasSSR = true
  end
  if HasSSR then
    local AudioId = IsSingleGacha and AudioIDs.Audio_Ceremony_SSR_Single or AudioIDs.Audio_Ceremony_SSR_Multi
    if AudioId and AudioId > 0 then
      _SP.AudioUtil.PlayAudioAt2DSync(AudioId)
    end
  else
    local AudioId = IsSingleGacha and AudioIDs.Audio_Ceremony_Single or AudioIDs.Audio_Ceremony_Multi
    if AudioId and AudioId > 0 then
      _SP.AudioUtil.PlayAudioAt2DSync(AudioId)
    end
  end
end

function c_UMG_GachaUI_ResultShow:_PlayQualityStartAudio()
  if not self.GachaVideoCeremonySystem then
    return
  end
  local SMC = self.ParentSubModule.SubModuleConfig
  local AudioIDs = SMC.AudioIDs
  if not AudioIDs then
    return
  end
  local GachaHighestRare = self.GachaVideoCeremonySystem:GetGachaHighestRare()
  local EItemLevelType = SMC.EItemLevelType
  local AudioId
  if GachaHighestRare >= EItemLevelType.SSR then
    AudioId = AudioIDs.Audio_Quality_SSR
  elseif GachaHighestRare >= EItemLevelType.SR then
    AudioId = AudioIDs.Audio_Quality_SR
  else
    AudioId = AudioIDs.Audio_Quality_R
  end
  if AudioId and AudioId > 0 then
    _SP.AudioUtil.PlayAudioAt2DSync(AudioId)
  end
end

function c_UMG_GachaUI_ResultShow:OnCoreTick(DeltaTime)
  self.TimerEvent_AnimFrameProcess:TickEvent(DeltaTime)
  if self._bWaitBGFirstFrame and self.WidgetBP.MoviePlayerPanel_BG:GetTimeSeconds() > 0 then
    self._bWaitBGFirstFrame = false
    self.WidgetBinding.MoviePlayerPanel_BG_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.MoviePlayerPanel_Start_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBP.MoviePlayerPanel_Start:Close()
  end
  if self._bWaitQualityFirstFrame and self.WidgetBP.MoviePlayerPanel_Quality:GetTimeSeconds() > 0 then
    self._bWaitQualityFirstFrame = false
    self.WidgetBinding.MoviePlayerPanel_Quality_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.MoviePlayerPanel_BG_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBP.MoviePlayerPanel_BG:Close()
  end
end

function c_UMG_GachaUI_ResultShow:FindInProcess()
  self.GachaVideoCeremonySystem:ShowSpecialTopSkipUI()
end

function c_UMG_GachaUI_ResultShow:OnStartLoadMovieStart()
  local MovieFullPath = _SP.PathUtil.GetMoviePath(self.CeremonyStartVideoPath)
  if not _SP.SPUtil.IsNullOrEmpty(MovieFullPath) then
    self.WidgetBP.MoviePlayerPanel_Start:OpenSourceByPath(MovieFullPath, false)
    _SP.Logger.LogWarn("[GaCha] c_UMG_GachaUI_ResultShow:OnStartLoadMovieStart self.CeremonyStartVideoPath:%s MovieFullPath:%s", self.CeremonyStartVideoPath, MovieFullPath)
  else
    _SP.Logger.LogError("[GaCha] c_UMG_GachaUI_ResultShow:OnStartLoadMovieStart MovieFullPath is nil! self.CeremonyStartVideoPath:%s", self.CeremonyStartVideoPath)
    self:OnMovieStartPlayStart()
    self:OnMoviePlayOverStart()
  end
end

function c_UMG_GachaUI_ResultShow:OnMovieLoadFinishStart()
  _SP.Logger.LogWarn("[GaCha] c_UMG_GachaUI_ResultShow:OnMovieLoadFinishStart")
  self:PlayMovieStart()
end

function c_UMG_GachaUI_ResultShow:PlayMovieStart()
  _SP.Logger.LogWarn("[GaCha] c_UMG_GachaUI_ResultShow:PlayMovieStart")
  self.WidgetBP.MoviePlayerPanel_Start:SetLooping(false)
  self.WidgetBP.MoviePlayerPanel_Start:Play()
end

function c_UMG_GachaUI_ResultShow:OnMovieStartPlayStart()
  _SP.Logger.LogWarn("[GaCha] c_UMG_GachaUI_ResultShow:OnMovieStartPlayStart")
  self:_PlayCeremonyStartAudio()
  local IsSingleGacha = self.GachaVideoCeremonySystem:IsSingleGacha()
  if IsSingleGacha then
    local IsFirstGacha = self.GachaModule:IsFirstGacha()
    if not IsFirstGacha then
      self.TimerEvent_AnimFrameProcess:Start(false, self.BtnDisplayTime)
    end
  else
    local IsFirstMultiGacha = self.GachaModule:IsFirstMultiGacha()
    if not IsFirstMultiGacha then
      self.TimerEvent_AnimFrameProcess:Start(false, self.BtnDisplayTime)
    end
  end
end

function c_UMG_GachaUI_ResultShow:OnMoviePlayOverStart()
  _SP.Logger.LogWarn("[GaCha] c_UMG_GachaUI_ResultShow:OnMoviePlayOverStart")
  self._bStartPlayOver = true
  if self._bCeremonyVideoLoaded then
    local CeremonyFullPath = _SP.PathUtil.GetMoviePath(self.CeremonyVideoPath)
    if not _SP.SPUtil.IsNullOrEmpty(CeremonyFullPath) then
      self:PlayMovie()
    else
      self.WidgetBinding.MoviePlayerPanel_Start_Visibility = UE.ESlateVisibility.Collapsed
      self:OnMoviePlayOver()
    end
  end
end

function c_UMG_GachaUI_ResultShow:OnMovieLoadFinish()
  _SP.Logger.LogWarn("[GaCha] c_UMG_GachaUI_ResultShow:OnMovieLoadFinish")
  self._bCeremonyVideoLoaded = true
  if self._bStartPlayOver then
    self:PlayMovie()
  end
end

function c_UMG_GachaUI_ResultShow:PlayMovie()
  _SP.Logger.LogWarn("[GaCha] c_UMG_GachaUI_ResultShow:PlayMovie")
  self.WidgetBP.MoviePlayerPanel_BG:SetLooping(false)
  self.WidgetBP.MoviePlayerPanel_BG:Play()
  self._bWaitBGFirstFrame = true
end

function c_UMG_GachaUI_ResultShow:OnMovieStartPlay()
  _SP.Logger.LogWarn("[GaCha] c_UMG_GachaUI_ResultShow:OnMovieStartPlay")
  if not self._bQualityVideoLoaded then
    local QualityFullPath = _SP.PathUtil.GetMoviePath(self.QualityVideoPath)
    if not _SP.SPUtil.IsNullOrEmpty(QualityFullPath) then
      self.WidgetBP.MoviePlayerPanel_Quality:OpenSourceByPath(QualityFullPath, false)
      _SP.Logger.LogWarn("[GaCha] c_UMG_GachaUI_ResultShow:Preload QualityVideoPath:%s", self.QualityVideoPath)
    end
  end
end

function c_UMG_GachaUI_ResultShow:OnMoviePlayOver()
  _SP.Logger.LogWarn("[GaCha] c_UMG_GachaUI_ResultShow:OnMoviePlayOver")
  self._bCeremonyPlayOver = true
  if self._bQualityVideoLoaded then
    local QualityFullPath = _SP.PathUtil.GetMoviePath(self.QualityVideoPath)
    if not _SP.SPUtil.IsNullOrEmpty(QualityFullPath) then
      self:PlayMovieQuality()
    else
      self:_PlayQualityStartAudio()
      self:OnEndPerformGachaCeremony(false)
    end
  end
end

function c_UMG_GachaUI_ResultShow:OnMovieLoadFinishQuality()
  _SP.Logger.LogWarn("[GaCha] c_UMG_GachaUI_ResultShow:OnMovieLoadFinishQuality")
  self._bQualityVideoLoaded = true
  if self._bCeremonyPlayOver then
    self:PlayMovieQuality()
  end
end

function c_UMG_GachaUI_ResultShow:PlayMovieQuality()
  _SP.Logger.LogWarn("[GaCha] c_UMG_GachaUI_ResultShow:PlayMovieQuality")
  self.WidgetBP.MoviePlayerPanel_Quality:SetLooping(false)
  self.WidgetBP.MoviePlayerPanel_Quality:Play()
  self._bWaitQualityFirstFrame = true
end

function c_UMG_GachaUI_ResultShow:OnMovieStartPlayQuality()
  _SP.Logger.LogWarn("[GaCha] c_UMG_GachaUI_ResultShow:OnMovieStartPlayQuality")
  self:_PlayQualityStartAudio()
end

function c_UMG_GachaUI_ResultShow:OnMoviePlayOverQuality()
  _SP.Logger.LogWarn("[GaCha] c_UMG_GachaUI_ResultShow:OnMoviePlayOverQuality")
  self:OnEndPerformGachaCeremony(false)
end

function c_UMG_GachaUI_ResultShow:OnEndPerformGachaCeremony(bSkip)
  self:StopMovie()
  self:_PlayAudioMixOff()
  self.GachaVideoCeremonySystem:OnVideoCeremonyFinished(bSkip)
end

function c_UMG_GachaUI_ResultShow:StopMovie()
  self.WidgetBP.MoviePlayerPanel_BG:Close()
  self.WidgetBP.MoviePlayerPanel_Quality:Close()
  self.WidgetBP.MoviePlayerPanel_Start:Close()
  self.WidgetBinding.MoviePlayerPanel_BG_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.MoviePlayerPanel_Quality_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.MoviePlayerPanel_Start_Visibility = UE.ESlateVisibility.Collapsed
  self._bCeremonyVideoLoaded = false
  self._bQualityVideoLoaded = false
end

function c_UMG_GachaUI_ResultShow:BindEvent_Btn_Skip_ButtonClickedEvent()
  self:OnEndPerformGachaCeremony(true)
end

function c_UMG_GachaUI_ResultShow:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Escape or UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
    return true
  end
  return false
end

return c_UMG_GachaUI_ResultShow
