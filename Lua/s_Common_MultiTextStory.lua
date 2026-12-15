local s_Common_MultiTextStory = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_Common_MultiTextStory:OnConstruct(waitingList)
  self.MultiTextWidgetName = "UMG_Scenario_Story_3"
  self.FadeDuration = 0.5
  self.MultiTextDefaultFadeType = 1
end

function s_Common_MultiTextStory:OnInitialize(waitingList)
  _SP.Logger.Log("s_Common_MultiTextStory:OnInitialize")
  self:RegisterGameplaySystem()
end

function s_Common_MultiTextStory:OnUnInitialize()
  _SP.Logger.Log("s_Common_MultiTextStory:OnUnInitialize")
  self:UnRegisterGameplaySystem()
end

function s_Common_MultiTextStory:RegisterGameplaySystem()
  _SP.Logger.Log("s_Common_MultiTextStory:RegisterGameplaySystem")
  local GameplaySystemDispatcher = self.ParentSubModule.MainModule:GetSubModule("GameplaySystemDispatcher")
  if not GameplaySystemDispatcher then
    _SP.Logger.LogError("s_Common_MultiTextStory:RegisterGameplaySystem GameplaySystemDispatcher is nil")
    return
  end
  self.GameplaySystemHandle = GameplaySystemDispatcher:RequestSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.MultiTextStory)
  if not self.GameplaySystemHandle then
    _SP.Logger.LogError("s_Common_MultiTextStory:RegisterGameplaySystem GameplaySystemHandle is nil")
    return
  end
  self.GameplaySystemHandle:RegistSystemActivePrepare(self, self.OnGameSystemActivePrepare)
  self.GameplaySystemHandle:RegistSystemActiveStart(self, self.OnGameSystemActiveStart)
  self.GameplaySystemHandle:RegistSystemDeActivePrepare(self, self.OnGameSystemDeActivePrepare)
  self.GameplaySystemHandle:RegistSystemDeActiveStart(self, self.OnGameSystemDeActiveStart)
end

function s_Common_MultiTextStory:UnRegisterGameplaySystem()
  _SP.Logger.Log("s_Common_MultiTextStory:UnRegisterGameplaySystem")
  local GameplaySystemDispatcher = self.ParentSubModule.MainModule:GetSubModule("GameplaySystemDispatcher")
  if GameplaySystemDispatcher then
    GameplaySystemDispatcher:ReleaseSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.MultiTextStory)
  end
  self.GameplaySystemHandle = nil
end

function s_Common_MultiTextStory:OnGameSystemActivePrepare(Params, OutActivePrepareParams)
  _SP.Logger.Log("s_Common_MultiTextStory:OnGameSystemActivePrepare")
  OutActivePrepareParams.EnterWorldState = UE.EWorldState.EWS_UISystem
  OutActivePrepareParams.RequestGamePause = _SP.CommonDefine.PauseGameReason.UISystem
  OutActivePrepareParams.PlayFadeIn = true
  OutActivePrepareParams.FadeInDuration = self.FadeDuration
end

function s_Common_MultiTextStory:OnGameSystemActiveStart(Params)
  _SP.Logger.Log("s_Common_MultiTextStory:OnGameSystemActiveStart")
  local RealParams = Params and Params[1]
  if not RealParams then
    _SP.Logger.LogWarn("s_Common_MultiTextStory:OnGameSystemActiveStart Params is nil")
    if self.GameplaySystemHandle then
      self.GameplaySystemHandle:OnSystemActiveFinished({
        FadeOutDuration = self.FadeDuration
      })
      self:TryExitGameSystem()
    end
    return
  end
  self.MultiTextIDList = RealParams.MultiTextIDList or ""
  self.MultiTextTimeList = RealParams.MultiTextTimeList or ""
  self.FadeType = tonumber(RealParams.FadeType) or self.MultiTextDefaultFadeType
  local ViewModel = self.ParentSubModule:GetViewModel()
  if not ViewModel then
    _SP.Logger.LogError("s_Common_MultiTextStory:OnGameSystemActiveStart ViewModel is nil")
    if self.GameplaySystemHandle then
      self.GameplaySystemHandle:OnSystemActiveFinished({
        FadeOutDuration = self.FadeDuration
      })
      self:TryExitGameSystem()
    end
    return
  end
  ViewModel:OpenWidget(self.MultiTextWidgetName)
  local MultiTextWidget = ViewModel:GetWidgetLuaObject(self.MultiTextWidgetName)
  local bOpenSuccess = false
  if MultiTextWidget and MultiTextWidget.OpenScenarioWidget then
    local OpenData = {
      MultiTextIDList = self.MultiTextIDList,
      MultiTextTimeList = self.MultiTextTimeList,
      FadeType = self.FadeType
    }
    bOpenSuccess = MultiTextWidget:OpenScenarioWidget(OpenData) == true
  else
    _SP.Logger.LogError("s_Common_MultiTextStory:OnGameSystemActiveStart MultiTextWidget is nil")
  end
  if self.GameplaySystemHandle then
    self.GameplaySystemHandle:OnSystemActiveFinished({
      FadeOutDuration = self.FadeDuration
    })
  end
  if not bOpenSuccess and self.GameplaySystemHandle then
    self:TryExitGameSystem()
  end
end

function s_Common_MultiTextStory:OnGameSystemDeActivePrepare(Params, OutDeActivePrepareParams)
  _SP.Logger.Log("s_Common_MultiTextStory:OnGameSystemDeActivePrepare")
  OutDeActivePrepareParams.LeaveWorldState = UE.EWorldState.EWS_UISystem
  OutDeActivePrepareParams.CancelGamePause = _SP.CommonDefine.PauseGameReason.UISystem
  OutDeActivePrepareParams.PlayFadeIn = true
  OutDeActivePrepareParams.FadeInDuration = self.FadeDuration
end

function s_Common_MultiTextStory:OnGameSystemDeActiveStart(Params)
  _SP.Logger.Log("s_Common_MultiTextStory:OnGameSystemDeActiveStart")
  local ViewModel = self.ParentSubModule:GetViewModel()
  if ViewModel then
    local MultiTextWidget = ViewModel:GetWidgetLuaObject(self.MultiTextWidgetName)
    ViewModel:CloseWidget(self.MultiTextWidgetName)
    if MultiTextWidget and MultiTextWidget.CloseScenarioWidget then
      MultiTextWidget:CloseScenarioWidget()
    else
      _SP.Logger.Log("s_Common_MultiTextStory:OnGameSystemDeActiveStart MultiTextWidget is nil")
    end
  else
    _SP.Logger.LogError("s_Common_MultiTextStory:OnGameSystemDeActiveStart ViewModel is nil")
  end
  if self.GameplaySystemHandle then
    self.GameplaySystemHandle:OnSystemDeActiveFinished({
      FadeOutDuration = self.FadeDuration
    })
  end
end

function s_Common_MultiTextStory:TryExitGameSystem()
  _SP.Logger.Log("s_Common_MultiTextStory:TryExitGameSystem")
  if self.GameplaySystemHandle then
    return self.GameplaySystemHandle:TryExit()
  else
    _SP.Logger.LogError("s_Common_MultiTextStory:TryExitGameSystem GameplaySystemHandle is nil")
  end
end

function s_Common_MultiTextStory:OnSystemExit()
  self:TryExitGameSystem()
end

return s_Common_MultiTextStory
