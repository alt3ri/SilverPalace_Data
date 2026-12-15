local c_UMG_SkinMysteryBox_StingerFrame = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_SkinMysteryBox_StingerFrame:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    MoviePlayerPanel_Quality_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MoviePlayerPanel_SSR_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.BindIDMovieLoadFinishQuality = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.MoviePlayerPanel_Quality.OnMovieLoadFinish, self, self.OnMovieLoadFinishQuality)
  self.BindIDMovieStartPlayQuality = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.MoviePlayerPanel_Quality.OnMovieStartPlay, self, self.OnMovieStartPlayQuality)
  self.BindIDMoviePlayOverQuality = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.MoviePlayerPanel_Quality.OnMoviePlayOver, self, self.OnMoviePlayOverQuality)
  self.BindIDMovieLoadFinishSSR = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.MoviePlayerPanel_SSR.OnMovieLoadFinish, self, self.OnMovieLoadFinishSSR)
  self.BindIDMovieStartPlaySSR = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.MoviePlayerPanel_SSR.OnMovieStartPlay, self, self.OnMovieStartPlaySSR)
  self.BindIDMoviePlayOverSSR = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.MoviePlayerPanel_SSR.OnMoviePlayOver, self, self.OnMoviePlayOverSSR)
end

function c_UMG_SkinMysteryBox_StingerFrame:OnUnInitialize()
  if self.BindIDMovieLoadFinishQuality then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindIDMovieLoadFinishQuality)
    self.BindIDMovieLoadFinishQuality = nil
  end
  if self.BindIDMovieStartPlayQuality then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindIDMovieStartPlayQuality)
    self.BindIDMovieStartPlayQuality = nil
  end
  if self.BindIDMoviePlayOverQuality then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindIDMoviePlayOverQuality)
    self.BindIDMoviePlayOverQuality = nil
  end
  if self.BindIDMovieLoadFinishSSR then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindIDMovieLoadFinishSSR)
    self.BindIDMovieLoadFinishSSR = nil
  end
  if self.BindIDMovieStartPlaySSR then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindIDMovieStartPlaySSR)
    self.BindIDMovieStartPlaySSR = nil
  end
  if self.BindIDMoviePlayOverSSR then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindIDMoviePlayOverSSR)
    self.BindIDMoviePlayOverSSR = nil
  end
end

function c_UMG_SkinMysteryBox_StingerFrame:GetTierVideoPath(TierType)
  local C_BlindBoxConstConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BlindBoxConstConfig)
  if C_BlindBoxConstConfig then
    local TierTypeEnum = _SP.DataManager.DataEnumTypeConfig.TierType
    if TierType == TierTypeEnum.TierType_Gold then
      return C_BlindBoxConstConfig.BlindBox_Golden
    elseif TierType == TierTypeEnum.TierType_Purple then
      return C_BlindBoxConstConfig.BlindBox_Purple
    else
      return C_BlindBoxConstConfig.BlindBox_White
    end
  end
end

function c_UMG_SkinMysteryBox_StingerFrame:GetQualityAudio(TierType)
  local C_BlindBoxConstConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BlindBoxConstConfig)
  if C_BlindBoxConstConfig then
    local TierTypeEnum = _SP.DataManager.DataEnumTypeConfig.TierType
    if TierType == TierTypeEnum.TierType_Gold then
      return C_BlindBoxConstConfig.BlindBox_Auido_Golden
    elseif TierType == TierTypeEnum.TierType_Purple then
      return C_BlindBoxConstConfig.BlindBox_Auido_Purple
    else
      return C_BlindBoxConstConfig.BlindBox_Auido_White
    end
  end
end

function c_UMG_SkinMysteryBox_StingerFrame:OnShow()
  self.RewardItem = self.ParentSubModule:GetRewardItem()
  self.SkipAnim = self.ParentSubModule:GetSkipAnim()
  self.QualityVideoPath = nil
  self.SSRVideoPath = nil
  self.SSRAudioIDs = nil
  self.SSRAudioPlayingIDs = {}
  if self.RewardItem and type(self.RewardItem.TierType) == "number" then
    self.QualityVideoPath = self:GetTierVideoPath(self.RewardItem.TierType)
  end
  local SkinBlindBoxModule = self:GetOtherSubModule("SkinBlindBox")
  if SkinBlindBoxModule then
    if self.RewardItem and self.RewardItem.BlindBoxDropID then
      self.SSRVideoPath = SkinBlindBoxModule:GetRewardVideo(self.RewardItem.BlindBoxDropID)
      self.SSRAudioIDs = SkinBlindBoxModule:GetRewardAudios(self.RewardItem.BlindBoxDropID)
    end
  else
    _SP.Logger.LogError("c_UMG_SkinMysteryBox_StingerFrame:OnShow SkinBlindBoxModule is nil")
  end
  if not self.SSRAudioIDs then
    _SP.Logger.LogFormat("c_UMG_SkinMysteryBox_StingerFrame:OnShow SSRAudioIDs is nil, use default")
    self.SSRAudioIDs = {251019}
  end
  _SP.AudioUtil.LoadAudioEventAssetAsyncByTab(self.SSRAudioIDs, "SkinMysteryBox_StingerFrame")
  _SP.Logger.LogFormat("c_UMG_SkinMysteryBox_StingerFrame:OnShow self.QualityVideoPath:%s self.SSRVideoPath:%s", tostring(self.QualityVideoPath), tostring(self.SSRVideoPath))
  self.WidgetBinding.MoviePlayerPanel_Quality_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.MoviePlayerPanel_SSR_Visibility = UE.ESlateVisibility.Collapsed
  self:_ResetMovieState()
  if self.SkipAnim then
    self:OnMoviePlayOverQuality()
  else
    local QualityMovieFullPath = _SP.PathUtil.GetMoviePath(self.QualityVideoPath or "")
    if not _SP.SPUtil.IsNullOrEmpty(QualityMovieFullPath) then
      self.WidgetBP.MoviePlayerPanel_Quality:OpenSourceByPath(QualityMovieFullPath, false)
      _SP.Logger.LogFormat("c_UMG_SkinMysteryBox_StingerFrame:OnShow self.QualityVideoPath:%s QualityMovieFullPath:%s", tostring(self.QualityVideoPath), QualityMovieFullPath)
    else
      _SP.Logger.LogError("c_UMG_SkinMysteryBox_StingerFrame:OnShow QualityMovieFullPath is nil! self.QualityVideoPath:%s", tostring(self.QualityVideoPath))
      self:OnMoviePlayOverQuality()
    end
  end
end

function c_UMG_SkinMysteryBox_StingerFrame:OnHidden()
  self.WidgetBinding.MoviePlayerPanel_Quality_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.MoviePlayerPanel_SSR_Visibility = UE.ESlateVisibility.Collapsed
  self:_CloseMovies()
  self:_ResetMovieState()
  self:_StopAndReleaseSSRAudio()
  self.RewardItem = nil
  self.SkipAnim = nil
end

function c_UMG_SkinMysteryBox_StingerFrame:_ResetMovieState()
  self.IsLoadFinishSSR = false
  self.SSRVideoIsLoadding = false
  self.PlayOverSSRState = false
  self.PlayOverQualityState = false
end

function c_UMG_SkinMysteryBox_StingerFrame:_CloseMovies()
  self.WidgetBP.MoviePlayerPanel_Quality:Close()
  self.WidgetBP.MoviePlayerPanel_SSR:Close()
end

function c_UMG_SkinMysteryBox_StingerFrame:OnMovieLoadFinishQuality()
  _SP.Logger.LogFormat("c_UMG_SkinMysteryBox_StingerFrame:OnMovieLoadFinishQuality bIsShow:%s", tostring(self.bIsShow))
  if not self.bIsShow then
    return
  end
  self.WidgetBP.MoviePlayerPanel_Quality:SetLooping(false)
  self.WidgetBP.MoviePlayerPanel_Quality:Play()
end

function c_UMG_SkinMysteryBox_StingerFrame:OnMovieStartPlayQuality()
  _SP.Logger.LogFormat("c_UMG_SkinMysteryBox_StingerFrame:OnMovieStartPlayQuality bIsShow:%s", tostring(self.bIsShow))
  if not self.bIsShow then
    return
  end
  self.WidgetBinding.MoviePlayerPanel_Quality_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self:PlayAnimation("Start_In")
  self:_PlayQualityAudio()
end

function c_UMG_SkinMysteryBox_StingerFrame:OnMoviePlayOverQuality()
  _SP.Logger.LogFormat("c_UMG_SkinMysteryBox_StingerFrame:OnMoviePlayOverQuality bIsShow:%s", tostring(self.bIsShow))
  if not self.bIsShow then
    return
  end
  self.PlayOverQualityState = true
  if self.IsLoadFinishSSR then
    self.WidgetBP.MoviePlayerPanel_SSR:SetLooping(false)
    self.WidgetBP.MoviePlayerPanel_SSR:Play()
  elseif not self.SSRVideoIsLoadding then
    local SSRMovieFullPath = _SP.PathUtil.GetMoviePath(self.SSRVideoPath or "")
    if not _SP.SPUtil.IsNullOrEmpty(SSRMovieFullPath) then
      self.WidgetBP.MoviePlayerPanel_SSR:OpenSourceByPath(SSRMovieFullPath, false)
      self.SSRVideoIsLoadding = true
    else
      self:OnMoviePlayOverSSR()
    end
  end
end

function c_UMG_SkinMysteryBox_StingerFrame:OnMovieLoadFinishSSR()
  _SP.Logger.LogFormat("c_UMG_SkinMysteryBox_StingerFrame:OnMovieLoadFinishSSR bIsShow:%s", tostring(self.bIsShow))
  if not self.bIsShow then
    return
  end
  self.IsLoadFinishSSR = true
  if self.PlayOverQualityState then
    self.WidgetBP.MoviePlayerPanel_SSR:SetLooping(false)
    self.WidgetBP.MoviePlayerPanel_SSR:Play()
  end
end

function c_UMG_SkinMysteryBox_StingerFrame:OnMovieStartPlaySSR()
  _SP.Logger.LogFormat("c_UMG_SkinMysteryBox_StingerFrame:OnMovieStartPlaySSR bIsShow:%s", tostring(self.bIsShow))
  if not self.bIsShow then
    return
  end
  self.WidgetBinding.MoviePlayerPanel_SSR_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.MoviePlayerPanel_Quality_Visibility = UE.ESlateVisibility.Collapsed
  if self.SkipAnim then
    self:PlayAnimation("Start_In")
  end
  self:_PlaySSRAudio()
end

function c_UMG_SkinMysteryBox_StingerFrame:OnMoviePlayOverSSR()
  _SP.Logger.LogFormat("c_UMG_SkinMysteryBox_StingerFrame:OnMoviePlayOverSSR bIsShow:%s", tostring(self.bIsShow))
  if not self.bIsShow then
    return
  end
  self.ParentSubModule:OnSkinBlindBoxVideoFinished()
end

function c_UMG_SkinMysteryBox_StingerFrame:_PlayQualityAudio()
  if self.RewardItem and type(self.RewardItem.TierType) == "number" then
    local QualityAudio = self:GetQualityAudio(self.RewardItem.TierType)
    _SP.Logger.LogFormat("c_UMG_SkinMysteryBox_StingerFrame:_PlayQualityAudio QualityAudio:%s", tostring(QualityAudio))
    if QualityAudio then
      _SP.AudioUtil.PlayAudioAt2DSync(QualityAudio)
    end
  end
end

function c_UMG_SkinMysteryBox_StingerFrame:_PlaySSRAudio()
  if not self.SSRAudioIDs then
    return
  end
  for _, AudioID in ipairs(self.SSRAudioIDs) do
    local PlayingID = _SP.AudioUtil.PlayAudioAt2DSync(AudioID, "SkinMysteryBox_StingerFrame")
    _SP.Logger.LogFormat("c_UMG_SkinMysteryBox_StingerFrame:_PlaySSRAudio AudioID:%s PlayingID:%s", tostring(AudioID), tostring(PlayingID))
    self.SSRAudioPlayingIDs[#self.SSRAudioPlayingIDs + 1] = PlayingID
  end
end

function c_UMG_SkinMysteryBox_StingerFrame:_StopAndReleaseSSRAudio()
  if self.SSRAudioPlayingIDs then
    for _, PlayingID in ipairs(self.SSRAudioPlayingIDs) do
      _SP.AudioUtil.StopPlayAudio(PlayingID, "SkinMysteryBox_StingerFrame")
    end
    self.SSRAudioPlayingIDs = nil
  end
  if self.SSRAudioIDs then
    _SP.AudioUtil.ReleaseAudioEventAssetByTab(self.SSRAudioIDs)
    self.SSRAudioIDs = nil
  end
end

return c_UMG_SkinMysteryBox_StingerFrame
