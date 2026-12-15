local c_UMG_SkinMysteryBox_MoviePlayer = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local ICON_PATH_PAUSE = "/Game/UI/Common/Atlas/Sprites/Common/Icon/S/T_Common_Icon_S_VideoPause.T_Common_Icon_S_VideoPause"
local ICON_PATH_PLAY = "/Game/UI/Common/Atlas/Sprites/Common/Icon/S/T_Common_Icon_S_VideoPlay.T_Common_Icon_S_VideoPlay"

function c_UMG_SkinMysteryBox_MoviePlayer:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ProgressBar_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Btn_Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture
  }
  self.MysteryBoxUISystem = self.ParentSubModule:GetActivitySkinMysteryBoxUISystem()
  if not self.MysteryBoxUISystem then
    _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_MoviePlayer:OnInitialize() MysteryBoxUISystem is nil")
    return
  end
  self.MovieLoadFinishHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.MoviePlayerPanel_BG.OnMovieLoadFinish, self, self.OnMovieLoadFinish)
  self.MovieStartPlayHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.MoviePlayerPanel_BG.OnMovieStartPlay, self, self.OnMovieStartPlay)
  self.MoviePlayOverHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.MoviePlayerPanel_BG.OnMoviePlayOver, self, self.OnMoviePlayOver)
  self.MoviePlaySeekCompleteHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.MoviePlayerPanel_BG.OnSeekCompleted, self, self.OnMovieSeekComplete)
  self:ResetParam()
end

function c_UMG_SkinMysteryBox_MoviePlayer:OnUnInitialize()
  if self.MovieLoadFinishHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MovieLoadFinishHandle)
    self.MovieLoadFinishHandle = nil
  end
  if self.MovieStartPlayHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MovieStartPlayHandle)
    self.MovieStartPlayHandle = nil
  end
  if self.MoviePlayOverHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MoviePlayOverHandle)
    self.MoviePlayOverHandle = nil
  end
  if self.MoviePlaySeekCompleteHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MoviePlaySeekCompleteHandle)
    self.MoviePlaySeekCompleteHandle = nil
  end
end

function c_UMG_SkinMysteryBox_MoviePlayer:OnShow()
  self:ResetParam()
  self:PlayShowCaseVideo()
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function c_UMG_SkinMysteryBox_MoviePlayer:OnHidden()
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  self:ResetParam()
  local MainController = self.ViewModel:GetWidgetLuaObject("UMG_SkinMysteryBox_Main")
  if MainController and MainController.ReopenBackgroundVideo then
    MainController:ReopenBackgroundVideo()
  end
end

function c_UMG_SkinMysteryBox_MoviePlayer:ResetParam()
  if self.ShowCaseVideo then
    self.WidgetBP.MoviePlayerPanel_BG:Close()
  end
  self.ShowCaseVideo = nil
  self.bMovieLoaded = false
  self.bPlaying = false
  self.bDragging = false
  self.MovieDuration = 0
  self.bPlaybackEnded = false
end

function c_UMG_SkinMysteryBox_MoviePlayer:PlayShowCaseVideo()
  local ShowCaseVideo = self.MysteryBoxUISystem:GetShowCaseVideo()
  if _SP.SPUtil.IsNullOrEmpty(ShowCaseVideo) then
    ShowCaseVideo = self.ParentSubModule.SubModuleConfig.PopupVideoPath
  end
  if _SP.SPUtil.IsNullOrEmpty(ShowCaseVideo) then
    _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_MoviePlayer:PlayShowCaseVideo() ShowCaseVideo is nil")
    return
  end
  self.ShowCaseVideo = ShowCaseVideo
  self.bMovieLoaded = false
  self:UpdatePlayProgress(0)
  local MoviePath = _SP.PathUtil.GetMoviePath(ShowCaseVideo)
  if _SP.SPUtil.IsNullOrEmpty(MoviePath) then
    _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_MoviePlayer:PlayShowCaseVideo() MoviePath is empty, path:%s", tostring(ShowCaseVideo))
    return
  end
  self.WidgetBP.MoviePlayerPanel_BG:OpenSourceByPath(MoviePath, true)
end

function c_UMG_SkinMysteryBox_MoviePlayer:OnMovieLoadFinish()
  self.bMovieLoaded = true
  self.MovieDuration = self.WidgetBP.MoviePlayerPanel_BG:GetDurationSeconds() or 0
end

function c_UMG_SkinMysteryBox_MoviePlayer:OnMovieStartPlay()
  self.bPlaybackEnded = false
  self.bPlaying = true
  self:RefreshPlayBtnIcon()
end

function c_UMG_SkinMysteryBox_MoviePlayer:OnMoviePlayOver()
  self.bPlaybackEnded = true
  self.bPlaying = false
  self:RefreshPlayBtnIcon()
end

function c_UMG_SkinMysteryBox_MoviePlayer:OnMovieSeekComplete()
end

function c_UMG_SkinMysteryBox_MoviePlayer:OnCoreTick(DeltaTime)
  if not (self.bMovieLoaded and self.bPlaying) or self.bDragging then
    return
  end
  local VideoWidget = self.WidgetBP.MoviePlayerPanel_BG
  if not VideoWidget:IsSeeking() then
    local Duration = self:GetMovieDurationSeconds()
    if not Duration or Duration <= 0 then
      return
    end
    local Percent = math.min(VideoWidget:GetTimeSeconds() / Duration, 1)
    self:UpdatePlayProgress(Percent)
  else
    local Percent = self.WidgetBP.Slider:GetValue()
    self:SetWidgetLuaBindingValue("ProgressBar_Percent", Percent)
  end
end

function c_UMG_SkinMysteryBox_MoviePlayer:UpdatePlayProgress(Percent)
  Percent = math.max(Percent or 0, 0)
  self:SetWidgetLuaBindingValue("ProgressBar_Percent", Percent)
  self.WidgetBP.Slider:SetValue(Percent)
end

function c_UMG_SkinMysteryBox_MoviePlayer:RefreshPlayBtnIcon()
  local IconPath = self.bPlaying and ICON_PATH_PAUSE or ICON_PATH_PLAY
  _SP.UIManager.UIIconManager:AsyncLoadImageFromPath(IconPath, self, self.OnLoadPlayBtnIcon)
end

function c_UMG_SkinMysteryBox_MoviePlayer:OnLoadPlayBtnIcon(Texture)
  if Texture then
    self:SetWidgetLuaBindingValue("UMG_Btn_Img_Icon_SetBrushFromTexture", Texture)
  end
end

function c_UMG_SkinMysteryBox_MoviePlayer:BindEvent_UMG_Btn_Close_ButtonClickedEvent()
  self.ViewModel:CloseWidget("UMG_SkinMysteryBox_MoviePlayer")
end

function c_UMG_SkinMysteryBox_MoviePlayer:BindEvent_UMG_Btn_ButtonClickedEvent()
  if not self.bMovieLoaded then
    return
  end
  local VideoWidget = self.WidgetBP.MoviePlayerPanel_BG
  if self.bPlaying then
    VideoWidget:Pause()
    self.bPlaying = false
  else
    local bAccepted
    if self.bPlaybackEnded then
      bAccepted = VideoWidget:Replay()
    else
      bAccepted = VideoWidget:Resume()
    end
    if not bAccepted then
      _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_MoviePlayer: resume/replay request rejected")
      return
    end
    self.bPlaying = true
  end
  self:RefreshPlayBtnIcon()
end

function c_UMG_SkinMysteryBox_MoviePlayer:BindEvent_Slider_OnValueChanged(fValue)
  if not self.bMovieLoaded or not self.bDragging then
    return
  end
  local Percent = tonumber(fValue) or self.WidgetBP.Slider:GetValue() or 0
  self:SetWidgetLuaBindingValue("ProgressBar_Percent", Percent)
end

function c_UMG_SkinMysteryBox_MoviePlayer:BindEvent_Slider_OnMouseCaptureBegin()
  self.bDragging = true
end

function c_UMG_SkinMysteryBox_MoviePlayer:BindEvent_Slider_OnMouseCaptureEnd()
  self:OnSliderDragEnd()
end

function c_UMG_SkinMysteryBox_MoviePlayer:BindEvent_Slider_OnControllerCaptureBegin()
  self.bDragging = true
end

function c_UMG_SkinMysteryBox_MoviePlayer:BindEvent_Slider_OnControllerCaptureEnd()
  self:OnSliderDragEnd()
end

function c_UMG_SkinMysteryBox_MoviePlayer:OnSliderDragEnd()
  self.bDragging = false
  self:SeekBySlider()
end

function c_UMG_SkinMysteryBox_MoviePlayer:SeekBySlider()
  local Percent = self.WidgetBP.Slider:GetValue() or 0
  local Duration = self:GetMovieDurationSeconds()
  if Duration > 0 then
    if not self.WidgetBP.MoviePlayerPanel_BG:SeekSeconds(Percent * Duration) then
      _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_MoviePlayer: seek request rejected")
      return
    end
    self.bPlaybackEnded = false
  end
  self:SetWidgetLuaBindingValue("ProgressBar_Percent", Percent)
end

function c_UMG_SkinMysteryBox_MoviePlayer:GetMovieDurationSeconds()
  local Duration = 0 == self.MovieDuration and self.WidgetBP.MoviePlayerPanel_BG:GetDurationSeconds() or self.MovieDuration
  return Duration
end

return c_UMG_SkinMysteryBox_MoviePlayer
