local c_UMG_GuideTips_Movie_Slot = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GuideTips_Movie_Slot:OnInitialize()
  self.OnMovieLoadFinishHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Movie.OnMovieLoadFinish, self, self.OnMovieLoadFinish)
  self:ResetParam()
end

function c_UMG_GuideTips_Movie_Slot:OnUnInitialize()
  if self.OnMovieLoadFinishHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnMovieLoadFinishHandle)
    self.OnMovieLoadFinishHandle = nil
  end
end

function c_UMG_GuideTips_Movie_Slot:OnShow()
end

function c_UMG_GuideTips_Movie_Slot:OnHidden()
  self:ResetParam()
end

function c_UMG_GuideTips_Movie_Slot:ResetParam()
  self.IsLoadMovie = false
  self.GuidePageIndex = 1
  self.bActive = false
  self.WidgetBP.Movie:Close()
end

function c_UMG_GuideTips_Movie_Slot:UpdateGuideInfo(Index, CurrentPageData)
  self.GuidePageIndex = Index
  self.GuideVideo = CurrentPageData.GuideVideo
  if self.GuideVideo == nil or self.GuideVideo == "" then
    _SP.Logger.LogWarn("[GuideTips][Res] \232\167\134\233\162\145\232\183\175\229\190\132\228\184\186\231\169\186 page=%s", tostring(Index))
  end
end

function c_UMG_GuideTips_Movie_Slot:OnMovieLoadFinish()
  self.IsLoadMovie = true
  self.WidgetBP.Movie:SetLooping(true)
end

function c_UMG_GuideTips_Movie_Slot:SetActive(bActive)
  if self.bActive == bActive then
    return
  end
  if not bActive then
    self.bActive = false
    self.WidgetBP.Movie:Pause()
    return
  end
  if self.IsLoadMovie then
    self.bActive = true
    self.WidgetBP.Movie:Play()
    self.WidgetBP.Movie:SetLooping(true)
    return
  end
  local MoviePath = _SP.PathUtil.GetMoviePath(self.GuideVideo)
  if nil == MoviePath or "" == MoviePath then
    _SP.Logger.LogWarn("[GuideTips][Res] \232\167\134\233\162\145\232\183\175\229\190\132\232\167\163\230\158\144\229\164\177\232\180\165 page=%s video=%s", tostring(self.GuidePageIndex), tostring(self.GuideVideo))
    return
  end
  if not self.WidgetBP.Movie:OpenSourceByPath(MoviePath, true) then
    _SP.Logger.LogWarn("[GuideTips][Res] \232\167\134\233\162\145\230\137\147\229\188\128\229\164\177\232\180\165 page=%s video=%s", tostring(self.GuidePageIndex), tostring(self.GuideVideo))
    return
  end
  self.bActive = true
end

return c_UMG_GuideTips_Movie_Slot
