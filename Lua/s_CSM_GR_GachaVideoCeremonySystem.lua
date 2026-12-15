local s_CSM_GR_GachaVideoCeremonySystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GR_GachaVideoCeremonySystem:OnConstruct()
  self.CeremonyContext = nil
  self.CeremonyStartVideoPath = ""
  self.CeremonyMiddleVideoPath = ""
  self.CeremonyEndVideoPath = ""
  self.BtnDisplayTime = 0
end

function s_CSM_GR_GachaVideoCeremonySystem:OnInitialize()
  self:InitVideoConfigs()
end

function s_CSM_GR_GachaVideoCeremonySystem:OnUnInitialize()
  self:ClearCeremony()
end

function s_CSM_GR_GachaVideoCeremonySystem:InitVideoConfigs()
  local C_GachaConstConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GachaConstConfig)
  if not C_GachaConstConfig then
    _SP.Logger.LogCfgError("C_GachaConstConfig", nil, nil, "s_CSM_GR_GachaVideoCeremonySystem:InitVideoConfigs C_GachaConstConfig is nil")
    return
  end
  self.CeremonyStartMale5Star = tostring(C_GachaConstConfig.CeremonyStartMale5Star or "")
  self.CeremonyStartMale = tostring(C_GachaConstConfig.CeremonyStartMale or "")
  self.CeremonyStartFemale5Star = tostring(C_GachaConstConfig.CeremonyStartFemale5Star or "")
  self.CeremonyStartFemale = tostring(C_GachaConstConfig.CeremonyStartFemale or "")
  self.CeremonyMiddleMale = tostring(C_GachaConstConfig.CeremonyMiddleMale or "")
  self.CeremonyMiddleMaleMulti = tostring(C_GachaConstConfig.CeremonyMiddleMaleMulti or "")
  self.CeremonyMiddleFemale = tostring(C_GachaConstConfig.CeremonyMiddleFemale or "")
  self.CeremonyMiddleFemaleMulti = tostring(C_GachaConstConfig.CeremonyMiddleFemaleMulti or "")
  self.CeremonyEnd3Star = tostring(C_GachaConstConfig.CeremonyEnd3Star or "")
  self.CeremonyEnd4Star = tostring(C_GachaConstConfig.CeremonyEnd4Star or "")
  self.CeremonyEnd5Star = tostring(C_GachaConstConfig.CeremonyEnd5Star or "")
  self.BtnDisplayTime = tonumber(C_GachaConstConfig.BtnDisplayTime) or 0
  _SP.Logger.LogFormat("[GaCha][VideoCeremony] Config loaded BtnDisplayTime=%s", tostring(self.BtnDisplayTime))
end

function s_CSM_GR_GachaVideoCeremonySystem:LoadCeremony(CeremonyContext, WaitingList)
  self.CeremonyContext = CeremonyContext
  _SP.Logger.LogFormat("[GaCha][VideoCeremony] Load IsSingle=%s HighestRare=%s", tostring(CeremonyContext and CeremonyContext.IsSingle), tostring(CeremonyContext and CeremonyContext.HighestRare))
end

function s_CSM_GR_GachaVideoCeremonySystem:StartCeremony(CeremonyContext)
  self.CeremonyContext = CeremonyContext or self.CeremonyContext
  if not self.CeremonyContext then
    _SP.Logger.LogError("[GaCha] s_CSM_GR_GachaVideoCeremonySystem:StartCeremony CeremonyContext is nil")
    self:_NotifyCeremonyFinished(false)
    return
  end
  local IsMale = true
  local PlayerInfo = _SP.NetWork:GetPlayerInfo()
  if nil == PlayerInfo then
    _SP.Logger.LogError("[GaCha] s_CSM_GR_GachaVideoCeremonySystem:StartCeremony PlayerInfo not found")
  elseif PlayerInfo.gender ~= _SP.MsgEnum.EnmGender.ENM_GENDER_MALE and PlayerInfo.gender ~= _SP.MsgEnum.EnmGender.ENM_GENDER_FEMALE then
    _SP.Logger.LogError("[GaCha] s_CSM_GR_GachaVideoCeremonySystem:StartCeremony invalid role gender=%s", tostring(PlayerInfo.gender))
  else
    IsMale = PlayerInfo.gender == _SP.MsgEnum.EnmGender.ENM_GENDER_MALE
  end
  local EItemLevelType = self.ParentSubModule.SubModuleConfig.EItemLevelType
  local HighestRare = tonumber(self.CeremonyContext.HighestRare) or 0
  if not _SP.SPUtil.TableContains(EItemLevelType, HighestRare) then
    _SP.Logger.LogError("[GaCha] s_CSM_GR_GachaVideoCeremonySystem:StartCeremony invalid HighestRare=%s", tostring(HighestRare))
    HighestRare = EItemLevelType.R
  end
  if HighestRare == EItemLevelType.R then
    self.CeremonyEndVideoPath = self.CeremonyEnd3Star
  elseif HighestRare == EItemLevelType.SR then
    self.CeremonyEndVideoPath = self.CeremonyEnd4Star
  else
    self.CeremonyEndVideoPath = self.CeremonyEnd5Star
  end
  if IsMale then
    self.CeremonyStartVideoPath = HighestRare >= EItemLevelType.SSR and self.CeremonyStartMale5Star or self.CeremonyStartMale
    self.CeremonyMiddleVideoPath = self.CeremonyContext.IsSingle and self.CeremonyMiddleMale or self.CeremonyMiddleMaleMulti
  else
    self.CeremonyStartVideoPath = HighestRare >= EItemLevelType.SSR and self.CeremonyStartFemale5Star or self.CeremonyStartFemale
    self.CeremonyMiddleVideoPath = self.CeremonyContext.IsSingle and self.CeremonyMiddleFemale or self.CeremonyMiddleFemaleMulti
  end
  _SP.Logger.LogFormat("[GaCha][VideoCeremony] Start IsSingle=%s HighestRare=%s Start=%s Middle=%s End=%s", tostring(self.CeremonyContext.IsSingle), tostring(HighestRare), self.CeremonyStartVideoPath, self.CeremonyMiddleVideoPath, self.CeremonyEndVideoPath)
  self.ViewModel:OpenWidget("UMG_GachaUI_ResultShow")
end

function s_CSM_GR_GachaVideoCeremonySystem:SkipCeremony()
  _SP.Logger.Log("[GaCha][VideoCeremony] Skip requested")
  local Controller = self.ViewModel:GetWidgetLuaObject("UMG_GachaUI_ResultShow")
  if Controller then
    Controller:OnEndPerformGachaCeremony(true)
  else
    self:_NotifyCeremonyFinished(true)
  end
end

function s_CSM_GR_GachaVideoCeremonySystem:ClearCeremony()
  if self.CeremonyContext then
    _SP.Logger.Log("[GaCha][VideoCeremony] Clear")
  end
  self.CeremonyContext = nil
  self.CeremonyStartVideoPath = ""
  self.CeremonyMiddleVideoPath = ""
  self.CeremonyEndVideoPath = ""
end

function s_CSM_GR_GachaVideoCeremonySystem:OnVideoCeremonyFinished(bSkip)
  self:_NotifyCeremonyFinished(true == bSkip)
end

function s_CSM_GR_GachaVideoCeremonySystem:_NotifyCeremonyFinished(bSkip)
  _SP.Logger.LogFormat("[GaCha][VideoCeremony] Finished bSkip=%s", tostring(bSkip))
  local GachaResultSystem = self.ParentSubModule:GetGachaResultSystem()
  if GachaResultSystem then
    GachaResultSystem:OnCeremonyFinished(bSkip)
  end
end

function s_CSM_GR_GachaVideoCeremonySystem:ShowSpecialTopSkipUI()
  local GachaResultSystem = self.ParentSubModule:GetGachaResultSystem()
  if GachaResultSystem then
    GachaResultSystem:ShowSpecialTopSkipUI()
  end
end

function s_CSM_GR_GachaVideoCeremonySystem:GetCeremonyStartVideoPath()
  return self.CeremonyStartVideoPath
end

function s_CSM_GR_GachaVideoCeremonySystem:GetCeremonyMiddleVideoPath()
  return self.CeremonyMiddleVideoPath
end

function s_CSM_GR_GachaVideoCeremonySystem:GetCeremonyEndVideoPath()
  return self.CeremonyEndVideoPath
end

function s_CSM_GR_GachaVideoCeremonySystem:GetBtnDisplayTime()
  return self.BtnDisplayTime
end

function s_CSM_GR_GachaVideoCeremonySystem:IsSingleGacha()
  return self.CeremonyContext and self.CeremonyContext.IsSingle == true
end

function s_CSM_GR_GachaVideoCeremonySystem:GetGachaHighestRare()
  return self.CeremonyContext and self.CeremonyContext.HighestRare or 0
end

function s_CSM_GR_GachaVideoCeremonySystem:GetGachaHighestMotiveRare()
  return self.CeremonyContext and self.CeremonyContext.HighestMotiveRare or 0
end

return s_CSM_GR_GachaVideoCeremonySystem
