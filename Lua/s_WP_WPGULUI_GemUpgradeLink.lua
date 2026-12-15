local s_WP_WPGULUI_GemUpgradeLink = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_WP_WPGULUI_GemUpgradeLink:OnConstruct(waitingList)
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.SFT_GemLink,
    AudioID = 0
  })
  self.SelectedGemItemData = nil
  self.SelectGemItemChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.GemDataModule = self:GetOtherSubModule("WantedPosterGemSystem")
  if not self.GemDataModule then
    _SP.Logger.LogError("s_WP_WPGULUI_GemUpgradeLink:OnConstruct GemDataModule is nil pls check")
    return
  end
end

function s_WP_WPGULUI_GemUpgradeLink:GetWantedPosterGameplay()
  if not self.WantedPosterGameplay then
    self.WantedPosterGameplay = self:GetOtherSubModule("WantedPosterGameplay")
  end
  if not self.WantedPosterGameplay then
    _SP.Logger.LogError("s_WP_WPGULUI_GemUpgradeLink:GetWantedPosterGameplay WantedPosterGameplay is nil pls check")
    return
  end
  return self.WantedPosterGameplay
end

function s_WP_WPGULUI_GemUpgradeLink:SwitchDescBrief()
  local WantedPosterGameplay = self:GetWantedPosterGameplay()
  if not WantedPosterGameplay then
    return
  end
  WantedPosterGameplay:SwitchDescBrief(_SP.DataManager.DataEnumTypeConfig.EWPShopType.Gem)
end

function s_WP_WPGULUI_GemUpgradeLink:GetShowBriefDesc()
  local WantedPosterGameplay = self:GetWantedPosterGameplay()
  if not WantedPosterGameplay then
    return
  end
  return WantedPosterGameplay:IsGemDescBriefEnable()
end

function s_WP_WPGULUI_GemUpgradeLink:OnInitialize(waitingList)
end

function s_WP_WPGULUI_GemUpgradeLink:OnUnInitialize()
  self.HandleProxy = nil
  if self.SelectGemItemChangedDelegate then
    self.SelectGemItemChangedDelegate:RemoveAll()
    self.SelectGemItemChangedDelegate = nil
  end
end

function s_WP_WPGULUI_GemUpgradeLink:OnInitializeNetworkData(waitingList)
end

function s_WP_WPGULUI_GemUpgradeLink:OnActive()
end

function s_WP_WPGULUI_GemUpgradeLink:OnClear(waitingList)
end

function s_WP_WPGULUI_GemUpgradeLink:SelectGemItem(GemChainNodeViewData, bNotBroadCast)
  if not GemChainNodeViewData then
    _SP.Logger.LogError("s_WP_WPGULUI_GemUpgradeLink:SelectGemItem GemChainNodeViewData is nil pls check")
    return
  end
  self:SetCurrentSelectGemID(GemChainNodeViewData.GemID)
  if not bNotBroadCast then
    self.SelectGemItemChangedDelegate:Broadcast(GemChainNodeViewData)
  end
end

function s_WP_WPGULUI_GemUpgradeLink:RegisterSelectGemChangedDelegate(Obj, Callback)
  if self.SelectGemItemChangedDelegate then
    return self.SelectGemItemChangedDelegate:Register(Obj, Callback)
  end
end

function s_WP_WPGULUI_GemUpgradeLink:UnRegisterSelectGemChangedDelegate(RegisterHandle)
  if self.SelectGemItemChangedDelegate then
    self.SelectGemItemChangedDelegate:UnRegister(RegisterHandle)
  end
end

function s_WP_WPGULUI_GemUpgradeLink:OnGemChainChanged(Payload)
  if Payload.LoadState == "Failed" then
    _SP.Logger.LogError("s_WP_WPGULUI_GemUpgradeLink:OnGemChainChanged Payload.LoadState is Failed pls check" .. tostring(Payload.ErrorCode))
    self:ReRequestGemChainViewData()
    return
  end
  if Payload.LoadState ~= "Ready" then
    _SP.Logger.LogError("s_WP_WPGULUI_GemUpgradeLink:OnGemChainChanged Payload.LoadState is not Ready pls check" .. tostring(Payload.ErrorCode))
    return
  end
  if not self.GemLinkMain then
    return
  end
  self.LastChangedPayload = _SP.DeepCopyTable(Payload or {}, {})
  local OrgGemID = self:GetOrgGemID()
  local CurrentID = self:GetCurrentGemDataID()
  local bOrgEffected = false
  local bCurrentEffected = false
  for _, AffectedGemID in pairs(Payload.AffectedGemIDs) do
    if AffectedGemID == OrgGemID then
      bOrgEffected = true
    end
    if AffectedGemID == CurrentID then
      bCurrentEffected = true
    end
  end
  if bOrgEffected then
    self.OrgGemData = self:GetGemLinkData(OrgGemID)
  end
  if bCurrentEffected then
    if OrgGemID ~= CurrentID then
      self:SetCurrentSelectGemID(CurrentID, true)
    end
    self.GemLinkMain:InitGemUpgradeLinkMainUI()
  end
end

function s_WP_WPGULUI_GemUpgradeLink:OnSystemFunctionActive(Params, SystemFunctionType)
  self.OriginGemID = nil
  local AimGemID = Params.ActiveParams.GemLinkUI.GemID
  if not AimGemID then
    _SP.Logger.LogError("s_WP_WPGULUI_GemUpgradeLink:OnSystemFunctionActive AimGemID is nil pls check")
    return
  end
  AimGemID = tonumber(AimGemID)
  self.OrgGemData = self:SetCurrentSelectGemID(AimGemID, true)
  self.OriginGemID = AimGemID
  self.GemChainChangeHandleID = self.GemDataModule:RegisterGemChainChangedEvent(self, self.OnGemChainChanged)
  local GemLinkMain = self.ViewModel:GetWidgetLuaObject("UMG_WP_GemLink_Main")
  self.GemLinkMain = GemLinkMain
  GemLinkMain:InitGemUpgradeLinkMainUI()
  self.ParentSubModule:OpenWidget("UMG_WP_GemLink_Main")
end

function s_WP_WPGULUI_GemUpgradeLink:GetGemChainGemModule()
  if not self.GemDataModule then
    self.GemDataModule = self:GetOtherSubModule("WantedPosterGemSystem")
  end
  return self.GemDataModule
end

function s_WP_WPGULUI_GemUpgradeLink:IsCurrentDataGemSelected()
  return self.CurrentSelectGemID == self.CurrentGemDataID
end

function s_WP_WPGULUI_GemUpgradeLink:SetCurrentSelectGemID(GemID, bGetGemLinkData)
  self.CurrentSelectGemID = tonumber(GemID)
  if bGetGemLinkData then
    return self:RequestNewGemLinkData()
  end
end

function s_WP_WPGULUI_GemUpgradeLink:_SetCurrentGemDataID(GemID)
  self.CurrentGemDataID = GemID
end

function s_WP_WPGULUI_GemUpgradeLink:GetCurrentGemDataID()
  return self.CurrentGemDataID
end

function s_WP_WPGULUI_GemUpgradeLink:GetOrgGemID()
  return self.OriginGemID
end

function s_WP_WPGULUI_GemUpgradeLink:GetOrgGemData()
  return self.OrgGemData
end

function s_WP_WPGULUI_GemUpgradeLink:IsShowOrgGemData()
  return self:GetCurrentGemDataID() == self:GetOrgGemID()
end

function s_WP_WPGULUI_GemUpgradeLink:GetOrgGemNodeData()
  if not self.OrgGemData then
    _SP.Logger.LogError("s_WP_WPGULUI_GemUpgradeLink:GetOrgGemNodeData CurrentGemData is nil pls check")
    return
  end
  return self.OrgGemData.CurrentGem
end

function s_WP_WPGULUI_GemUpgradeLink:GetCurrentGemNodeData()
  if not self.CurrentGemData then
    _SP.Logger.LogError("s_WP_WPGULUI_GemUpgradeLink:CurrentGemData CurrentGemData is nil pls check")
    return
  end
  return self.CurrentGemData.CurrentGem
end

function s_WP_WPGULUI_GemUpgradeLink:GetCurrentGemData()
  return self.CurrentGemData
end

function s_WP_WPGULUI_GemUpgradeLink:RequestNewGemLinkData(GemID)
  GemID = GemID or self.CurrentSelectGemID
  self:_SetCurrentGemDataID(self.CurrentSelectGemID)
  if self.CurrentSelectGemID == self.OriginGemID then
    self.CurrentGemData = self.OrgGemData
    return self.CurrentGemData
  end
  local GemModule = self:GetGemChainGemModule()
  if not GemModule then
    _SP.Logger.LogError("s_WP_WPGULUI_GemUpgradeLink:RequestNewGemLinkData GemModule is nil pls check")
    return
  end
  local GemData = GemModule:GetGemChainViewData(self.CurrentGemDataID)
  self.CurrentGemData = GemData
  return self.CurrentGemData
end

function s_WP_WPGULUI_GemUpgradeLink:GetGemLinkData()
  if self.CurrentGemData then
    return self.CurrentGemData
  end
  _SP.Logger.LogError("s_WP_WPGULUI_GemUpgradeLink:GetGemLinkData GemModule is nil pls check")
  return nil
end

function s_WP_WPGULUI_GemUpgradeLink:ReRequestGemChainViewData()
  local GemModule = self:GetGemChainGemModule()
  return GemModule and GemModule:RequestGemChainIfNeed(true)
end

function s_WP_WPGULUI_GemUpgradeLink:OnSystemFunctionDeActive(Params)
  self.ParentSubModule:CloseWidget("UMG_WP_GemLink_Main")
  self.GemLinkMain = nil
  if self.GemChainChangeHandleID then
    self.GemDataModule:UnRegisterGemChainChangedEvent(self.GemChainChangeHandleID)
    self.GemChainChangeHandleID = nil
  end
end

function s_WP_WPGULUI_GemUpgradeLink:TryExitSystem()
  if self.HandleProxy then
    self.HandleProxy:TryExitSystem()
    self.HandleProxy = nil
  end
end

function s_WP_WPGULUI_GemUpgradeLink:GetGemMaxLevelByGemID(GemID)
  if not GemID then
    _SP.Logger.LogError("s_WP_WPGULUI_GemUpgradeLink:GetGemMaxLevelByGemID GemID is nil pls check")
    return
  end
  local GemDataConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WPGem, GemID)
  if not GemDataConfig then
    _SP.Logger.LogError("s_WP_WPGULUI_GemUpgradeLink:GetGemMaxLevelByGemID GemDataConfig is nil pls check")
    return
  end
  return GemDataConfig.GemLevelMax
end

return s_WP_WPGULUI_GemUpgradeLink
