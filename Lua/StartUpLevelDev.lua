local StartUpLevelDev = UnLua.Class()

function StartUpLevelDev:ReceiveGameStart()
  print("StartUpLevelDev:ReceiveGameStart")
  if _SP ~= nil and _SP.StartUpFinished then
    self:BeginVersionUpdate()
  else
    UE.USPStartupUpdate.Get():EndDownloadStartUpPak(false)
    if _SP.IsEditor then
      _SP.Logger.Log("[StartupUpdate] editor update timeout, continue startup")
    else
      _SP.Logger.LogWarn("[StartupUpdate] update timeout, force enter game")
    end
    self:BeginVersionUpdate()
  end
end

function StartUpLevelDev:ReceiveTick(deltaSeconds)
  if self.UMGLogoShower ~= nil and (not self.CorpLogoVisibilitySetup or nil == self.FilingClickHandle) then
    self:SetupFilingVisible()
  end
end

function StartUpLevelDev:BeginVersionUpdate()
  _SP.Logger.Log("StartUpLevelDev:BeginVersionUpdate")
  if _SP.UIManager == nil then
    _SP.Logger.LogWarn("StartUpLevelDev:ReceiveGameStart UIManager is nil")
    return
  end
  self.SwitchedToVersionUpdate = true
  _SP.UIManager:CreateCommonUI()
  if nil == _SP.ModuleManager then
    _SP.Logger.LogWarn("StartUpLevelDev:ReceiveGameStart ModuleManager is nil")
    return
  end
  _SP.StartTime = _SP.StartTime + 1
  _SP.ModuleManager:SwitchMainModule(_SP.CommonDefine.ModuleType.VersionUpdate)
end

function StartUpLevelDev:SetupFilingVisible()
  local corpLogo = self.UMGLogoShower
  if nil == corpLogo then
    return
  end
  if not self.CorpLogoVisibilitySetup then
    local isFiling = false
    corpLogo:BPShowFiling(isFiling)
    self.CorpLogoVisibilitySetup = true
  end
  if nil ~= self.FilingClickHandle or nil == _SP or nil == _SP.DelegateEntry then
    return
  end
  local filingButton = corpLogo.Btn_Filing
  if nil == filingButton then
    return
  end
  self.FilingClickHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(filingButton.OnClicked, self, self.OnCorpLogoFilingClicked)
end

function StartUpLevelDev:OnCorpLogoFilingClicked()
  UE.USPUIFunctionLibrary.LaunchURLByHeSDK("https://beian.miit.gov.cn/")
end

return StartUpLevelDev
