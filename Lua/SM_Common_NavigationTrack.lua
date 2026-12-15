local SM_Common_NavigationTrack = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_NavigationTrack.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_NavigationTrack/SMC_Common_NavigationTrack"):New()
SM_Common_NavigationTrack.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_NavigationTrack/SL_Common_NavigationTrack"):New()

function SM_Common_NavigationTrack:OnConstruct(MainModuleConfig)
  self.bSystemFunctionActive = false
  self.bSystemFunctionDisabled = false
  self.IconLoader = _SP.UIManager:CreateIconLoader("NavigationTrackModule")
end

function SM_Common_NavigationTrack:OnInitialize(MainModuleConfig)
  self:CloseWidget("UMG_Navigation_TrackPanel")
  self.ProxyHandle = self:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.NavigationTrack,
    WidgetName = "UMG_Navigation_TrackPanel"
  })
  _SP.AudioUtil.LoadAudioEventAssetAsyncByTab(self.SubModuleConfig.AudioIDs, "NavigationTrackModule")
  self.LoadHandlers = {}
  self.LoadHandlers[#self.LoadHandlers + 1] = _SP.LoadManager:AsyncLoadAsset(self.SubModuleConfig.MediumPath, self, self.OnMediumIconLoaded, {}, "NavigationTrack")
  self.LoadHandlers[#self.LoadHandlers + 1] = _SP.LoadManager:AsyncLoadAsset(self.SubModuleConfig.SmallPath, self, self.OnSmallIconLoaded, {}, "NavigationTrack")
  self.LoadHandlers[#self.LoadHandlers + 1] = _SP.LoadManager:AsyncLoadAsset(self.SubModuleConfig.BigPath, self, self.OnBigIconLoaded, {}, "NavigationTrack")
end

function SM_Common_NavigationTrack:OnMediumIconLoaded(DelID, Asset)
  self.MediumIcon = Asset
end

function SM_Common_NavigationTrack:OnSmallIconLoaded(DelID, Asset)
  self.SmallIcon = Asset
end

function SM_Common_NavigationTrack:OnBigIconLoaded(DelID, Asset)
  self.BigIcon = Asset
end

function SM_Common_NavigationTrack:OnUnInitialize()
  _SP.AudioUtil.ReleaseAudioEventAssetByTab(self.SubModuleConfig.AudioIDs)
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  for i = 1, #self.LoadHandlers do
    _SP.LoadManager:ReleaseLoadHandle(self.LoadHandlers[i])
  end
  self.LoadHandlers = {}
end

function SM_Common_NavigationTrack:OnSystemFunctionActive(Params, SystemFunctionType)
  self.bSystemFunctionActive = true
  if self.bSystemFunctionDisabled then
    return
  end
  self:OpenWidget("UMG_Navigation_TrackPanel")
end

function SM_Common_NavigationTrack:OnSystemFunctionDeActive(Params, SystemFunctionType)
  self.bSystemFunctionActive = false
  self:CloseWidget("UMG_Navigation_TrackPanel")
end

function SM_Common_NavigationTrack:OnSystemFunctionEnable(Params, SystemFunctionType)
  self:UpdateSystemFunctionDisableState(false)
end

function SM_Common_NavigationTrack:OnSystemFunctionDisable(Params, SystemFunctionType)
  self:UpdateSystemFunctionDisableState(true)
end

function SM_Common_NavigationTrack:UpdateSystemFunctionDisableState(bDisable)
  if self.bSystemFunctionDisabled == bDisable then
    return
  end
  self.bSystemFunctionDisabled = bDisable
  if self.bSystemFunctionActive then
    if bDisable then
      self:CloseWidget("UMG_Navigation_TrackPanel")
    else
      self:OpenWidget("UMG_Navigation_TrackPanel")
    end
  end
end

function SM_Common_NavigationTrack:GetTrackStateByTrackStateType(TraceStateType)
  local TrackStateClassMap = self.SubModuleConfig.NavObjectType2TrackStateClass
  local DefaultClass = TrackStateClassMap[_SP.DataManager.DataEnumTypeConfig.TrackStateType.FunctionalNPC]
  if not TraceStateType then
    return DefaultClass
  end
  local TrackStateClass = TrackStateClassMap[TraceStateType]
  if not TrackStateClass then
    return DefaultClass
  end
  return TrackStateClass
end

function SM_Common_NavigationTrack:OpenTrackPanel()
  self:OpenWidget("UMG_Navigation_TrackPanel")
end

return SM_Common_NavigationTrack
