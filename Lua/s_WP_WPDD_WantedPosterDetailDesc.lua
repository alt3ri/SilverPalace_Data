local s_WP_WPDD_WantedPosterDetailDesc = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_WP_WPDD_WantedPosterDetailDesc:OnConstruct(waitingList)
  self.CurDetailDescType = "Normal"
  self.AudioIdTab = {14042}
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.LoadAudioEventAssetAsync(audioId)
  end
end

function s_WP_WPDD_WantedPosterDetailDesc:OnInitialize(waitingList)
  self.Normal_Lua = self.ViewModel:GetWidgetLuaObject("UMG_WP_WPDD_Normal")
  self.Bond_Lua = self.ViewModel:GetWidgetLuaObject("UMG_WP_WPDD_Bond")
  self.Gem_Lua = self.ViewModel:GetWidgetLuaObject("UMG_WP_WPDD_Gem")
  self.EDetailDescType = self.ParentSubModule.SubModuleConfig.EDetailDescType
  self.ProxyHandle = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterDetailDesc
  })
end

function s_WP_WPDD_WantedPosterDetailDesc:OnUnInitialize()
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.ReleaseAudioEventAsset(audioId)
  end
end

function s_WP_WPDD_WantedPosterDetailDesc:OnInitializeNetworkData(waitingList)
end

function s_WP_WPDD_WantedPosterDetailDesc:OnActive()
end

function s_WP_WPDD_WantedPosterDetailDesc:OnClear(waitingList)
end

function s_WP_WPDD_WantedPosterDetailDesc:OnSystemFunctionLoad(Params, WaitingList, SystemFunctionType)
end

function s_WP_WPDD_WantedPosterDetailDesc:OnSystemFunctionActive(Params, SystemFunctionType)
  self.SwitcherHandle = Params.SwitcherHandle
  if Params.ActiveParams.Bless then
    local ParamTable = Params.ActiveParams.Bless
    local BlessID = ParamTable[1]
    self.CurDetailDescType = "Normal"
    if not BlessID or not self.Normal_Lua then
      self:Exit()
      return
    end
    self.Normal_Lua:Open(self.EDetailDescType.Bless, BlessID)
  elseif Params.ActiveParams.Bond then
    self.CurDetailDescType = "Bond"
    local ParamTable = Params.ActiveParams.Bond
    local BondID = ParamTable[1]
    local CurPoint = ParamTable[2]
    if not (BondID and CurPoint) or not self.Bond_Lua then
      self:Exit()
      return
    end
    self.Bond_Lua:Open(BondID, CurPoint)
  elseif Params.ActiveParams.Relic then
    self.CurDetailDescType = "Normal"
    local ParamTable = Params.ActiveParams.Relic
    local RelicID = ParamTable[1]
    if not RelicID or not self.Normal_Lua then
      self:Exit()
      return
    end
    self.Normal_Lua:Open(self.EDetailDescType.Relic, RelicID)
  elseif Params.ActiveParams.Creature then
    self.CurDetailDescType = "Normal"
    local ParamTable = Params.ActiveParams.Creature
    local CreatureID = ParamTable[1]
    if not CreatureID or not self.Normal_Lua then
      self:Exit()
      return
    end
    self.Normal_Lua:Open(self.EDetailDescType.Creature, CreatureID)
  elseif Params.ActiveParams.Gem then
    self.CurDetailDescType = "Gem"
    local ID = Params.ActiveParams.Gem[1] or 101
    local Level = Params.ActiveParams.Gem[2] or 1
    self.Gem_Lua:Open(ID, Level)
  else
    self:Exit()
  end
end

function s_WP_WPDD_WantedPosterDetailDesc:OnSystemFunctionUpdate(Params)
  self:OnSystemFunctionActive(Params)
end

function s_WP_WPDD_WantedPosterDetailDesc:OnSystemFunctionDeActive(Params)
  if self.CurDetailDescType == "Gem" then
    self.ViewModel:CloseWidget("UMG_WP_WPDD_Gem")
  elseif self.CurDetailDescType == "Normal" then
    self.ViewModel:CloseWidget("UMG_WP_WPDD_Normal")
  elseif self.CurDetailDescType == "Bond" then
    self.ViewModel:CloseWidget("UMG_WP_WPDD_Bond")
  end
end

function s_WP_WPDD_WantedPosterDetailDesc:Exit()
  if self.ProxyHandle then
    self.ProxyHandle:TryExitSystem()
  end
end

return s_WP_WPDD_WantedPosterDetailDesc
